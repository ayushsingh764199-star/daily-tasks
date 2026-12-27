"""People for The Exiled Realms, made from the CC0 MakeHuman body: shape, relaxed pose on our skeleton, fitted clothes, one picture atlas each."""
from scipy.spatial import ConvexHull
import numpy as np, json, os, struct, cv2
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from pack import pack, A as DIR
Bm,Ba=pack('base.pack'); Tm,Ta=pack('targets.pack')
P0=Ba['positions'].reshape(-1,3).astype(float); Q=Ba['faceVerts'].reshape(-1,4).astype(int); QU=Ba['faceUVs'].reshape(-1,4).astype(int); UV=Ba['uvs'].reshape(-1,2).astype(float)
NV=13380; BN=[b['name'] for b in Bm['bones']]; BI={n:i for i,n in enumerate(BN)}; PAR=[BI.get(b['parent'],-1) if b['parent'] else -1 for b in Bm['bones']]
WM=np.zeros((len(P0),len(BN)))
for v in range(len(P0)): s=slice(Ba['wOff'][v],Ba['wOff'][v+1]); WM[v,Ba['wBone'][s]]=Ba['wVal'][s]
WM/=np.maximum(WM.sum(1,keepdims=True),1e-9)
R=['hips','chest','head','uaL','faL','haL','uaR','faR','haR','thL','shL','thR','shR','cp1','cp2','sk','ftL','ftR']; RI={n:i for i,n in enumerate(R)}
RP=[None,'hips','chest','chest','uaL','faL','chest','uaR','faR','hips','thL','hips','thR','chest','cp1','hips','shL','shR']
def grp(n):
    s='L' if n.endswith('.L') else 'R'
    if n.startswith(('upperarm','shoulder')): return 'ua'+s if n.startswith('upperarm') else 'chest'
    if n.startswith('lowerarm'): return 'fa'+s
    if n.startswith(('wrist','metacarpal','finger')): return 'ha'+s
    if n.startswith('upperleg'): return 'th'+s
    if n.startswith('lowerleg'): return 'sh'+s
    if n.startswith(('foot','toe')): return 'ft'+s
    if n in('root','spine05') or n.startswith('pelvis'): return 'hips'
    if n.startswith(('spine','clavicle','breast')): return 'chest'
    return 'head'
G=np.array([RI[grp(n)] for n in BN])
def target(V,n,k):
    if k==0: return
    a,c,sc=Tm['targets'][n]; i=np.cumsum(Ta['idx'][a:a+c].astype(np.int64))
    if not hasattr(target,'c'): target.c={}
    if n not in target.c:
        d=[]
        for q in 'xyz': r=(Ta[q+'lo'][a:a+c].astype(np.int64)|(Ta[q+'hi'][a:a+c].astype(np.int64)<<8)); r=np.cumsum(r)&65535; d.append(np.where(r>32767,r-65536,r)*sc)
        target.c[n]=np.stack(d,1)
    V[i]+=target.c[n]*k
def arc(a,b):
    a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); v=np.cross(a,b); c=a@b
    if c>.99999: return np.eye(3)
    if c<-.99999: return np.diag([1.,-1.,-1.]) if abs(a[0])<.5 else np.diag([-1.,-1.,1.])
    K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+K+K@K/(1+c)
def axr(u,t):
    u=u/np.linalg.norm(u); K=np.array([[0,-u[2],u[1]],[u[2],0,-u[0]],[-u[1],u[0],0]]); return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
def tm(Rm=np.eye(3),frm=0,to=0): m=np.eye(4); m[:3,:3]=Rm; m[:3,3]=np.asarray(to)-Rm@np.asarray(frm) if np.ndim(frm) else 0; return m
un=lambda v:v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def normals(V,F):
    n=np.zeros_like(V); f=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); [np.add.at(n,F[:,i],f) for i in range(3)]; return un(n)
tri=lambda q:np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]])
def hexc(h): return np.array([int(h[i:i+2],16) for i in(0,2,4)])/255
LAY=dict(linen=0,wool=1,leather=2,steel=3,mail=4,fur=5,bone=6,bark=7)
class Person:
    def __init__(s,sex='male',old=0,child=0,muscle=0,fat=0,race=None,shape=None,curl=(.5,.5),slim=0):
        s.S=[]; s.R,s.RI,s.RP=R,RI,RP; V=P0.copy(); race=race or {'caucasian':1}; ages=dict(old=old,child=child,young=max(0,1-old-child)); mu='maxmuscle' if muscle>0 else 'minmuscle'; fa='maxweight' if fat>0 else 'minweight'; m=abs(muscle); f=abs(fat)
        for a,k in ages.items():
            if k<=0: continue
            for r,q in race.items(): target(V,f'macrodetails/{r}-{sex}-{a}',k*q)
            for mn,mk in((mu,m),('averagemuscle',1-m)):
                for wn,wk in((fa,f),('averageweight',1-f)): target(V,f'macrodetails/universal-{sex}-{a}-{mn}-{wn}',k*mk*wk); target(V,f'macrodetails/proportions/{sex}-{a}-{mn}-{wn}-idealproportions',k*mk*wk*(.6 if a!='child' else 0))
        shape=dict(shape or {}); (sex=='male') and shape.setdefault('torso/torso-muscle-pectoral-decr',.8)
        for n,k in shape.items():
            if n[0]=='*': target(V,n.replace('*','l',1).replace('/','/',1) if 0 else n[1:].replace('/','/l-',1),k); target(V,n[1:].replace('/','/r-',1),k)
            else: target(V,n,k)
        s.raw=V.copy(); J=lambda n,e='head':V[Bm['joints'][f'{n}____{e}']].mean(0)
        # curl the fingers
        TF=[np.eye(4) for _ in BN]
        def order(i,done):
            if i in done: return
            if PAR[i]>=0: order(PAR[i],done); TF[i]=TF[PAR[i]]@L[i]
            else: TF[i]=L[i]
            done.add(i)
        L=[np.eye(4) for _ in BN]
        for S,c in(('L',curl[0]),('R',curl[1])):
            w=J('wrist.'+S); f3=J('finger3-1.'+S); pn=np.cross(f3-w,J('finger5-1.'+S)-J('finger2-1.'+S)); pn/=np.linalg.norm(pn); pn=pn if pn[1]<0 else -pn
            for i in range(2,6):
                for j in range(1,4): n=f'finger{i}-{j}.{S}'; h=J(n); t=J(n,'tail'); L[BI[n]]=tm(axr(np.cross(t-h,pn),c*(1.0 if j==1 else 1.25)*(.85+.06*i)),h,h)
            for j in range(1,4): n=f'finger1-{j}.{S}'; h=J(n); t=J(n,'tail'); L[BI[n]]=tm(axr(np.cross(t-h,(J('finger3-2.'+S)-h)),c*.45),h,h)
        d=set(); [order(i,d) for i in range(len(BN))]
        # turn the limbs to our resting pose
        GM=[np.eye(4) for _ in R]; j={'hips':J('spine05'),'chest':J('spine04'),'head':J('neck01')}
        dd=lambda *v:np.array(v)/np.linalg.norm(v)
        for S,q in(('L',1),('R',-1)):
            a,e,w,h=J('upperarm01.'+S),J('lowerarm01.'+S),J('wrist.'+S),J('finger3-1.'+S); u=dd(q*.085,-.255,-.03); l=dd(q*.04,-.25,.11); R1=arc(e-a,u); e2=a+u*np.linalg.norm(e-a); R2=arc(R1@(w-e),l)@R1; w2=e2+l*np.linalg.norm(w-e); R3=arc(R2@(h-w),l*.7+un(R2@(h-w))*.3)@R2
            GM[RI['ua'+S]]=tm(R1,a,a); GM[RI['fa'+S]]=tm(R2,e,e2); GM[RI['ha'+S]]=tm(R3,w,w2); j['ua'+S],j['fa'+S],j['ha'+S]=a,e2,w2
            a,k,f=J('upperleg01.'+S),J('lowerleg01.'+S),J('foot.'+S); u=dd(q*.02,-.43,.03); l=dd(q*.015,-.42,-.05); R1=arc(k-a,u); k2=a+u*np.linalg.norm(k-a); R2=arc(R1@(f-k),l)@R1; f2=k2+l*np.linalg.norm(f-k); GM[RI['th'+S]]=tm(R1,a,a); GM[RI['sh'+S]]=tm(R2,k,k2); GM[RI['ft'+S]]=tm(np.eye(3),f,f2); j['th'+S],j['sh'+S],j['ft'+S]=a,k2,f2
        M=np.stack([GM[G[i]]@TF[i] for i in range(len(BN))]); H=np.c_[V,np.ones(len(V))]; s.pose=lambda X,W:np.einsum('vb,bij,vj->vi',W,M[:,:3],np.c_[X,np.ones(len(X))],optimize=True)
        V=np.einsum('vb,bij,vj->vi',WM,M[:,:3],H,optimize=True); y0=V[:NV,1].min(); k=.94/(j['thL'][1]-y0); z0=(j['thL'][2]+j['thR'][2])/2+.0
        s.k=k; s.fix=lambda X:(np.asarray(X)-[0,y0,z0])*k; s.V=s.fix(V); s.j={n:s.fix(v) for n,v in j.items()}; s.j['hips']=np.array([0,.96,0.]); s.j['chest']=np.array([0,1.12,0.]); s.j['cp1']=np.array([0,s.j['head'][1]-.06,-.10]); s.j['cp2']=np.array([0,.95,-.20]); s.j['sk']=np.array([0,.98,.10])
        s.W=np.zeros((len(P0),len(R))); [np.add.at(s.W,(slice(None),G[i]),WM[:,i]) for i in range(len(BN))]; s.dom=s.W.argmax(1); s.F=tri(Q); s.N=normals(s.V,s.F); s.top=s.V[:NV,1].max(); s.eye=s.fix(s.pose(np.stack([(s.raw[Bm['joints']['eye.%s____head'%q]].mean(0)) for q in 'LR']),np.repeat((np.arange(len(BN))==BI['head'])[None].astype(float),2,0)))
        s.sup={}; s.loose=.988 if sex=='male' else .974
    def hullr(s,y,arms=False,n=72,h=.03):
        k=('h',round(y,3),arms,n)
        if k in s.sup: return s.sup[k]
        S=s.ring(y,arms,n,h); a=np.arange(n)/n*2*np.pi; c=np.cos(a[:,None]-a[None]); r=np.where(c>.05,S[None]/np.maximum(c,.05),9).min(1); s.sup[k]=r; return r
    def straight(s,V,k=.9,top=1.40):
        """cloth hangs from the chest instead of clinging to every hollow"""
        ys=np.arange(.84,1.46,.02); H=np.array([s.hullr(y) for y in ys]); H=np.array([np.convolve(np.r_[q[-3:],q,q[:3]],np.ones(7)/7,'valid') for q in H]); K=np.exp(-((ys[:,None]-ys[None])/.075)**2); H=(K/K.sum(1,keepdims=True))@H
        for i in range(int((1.28-.84)/.02),-1,-1): H[i]=np.maximum(H[i],H[i+1]*s.loose)
        a=np.arctan2(V[:,0],V[:,2])%(2*np.pi); fi=a/(2*np.pi)*72; i0=fi.astype(int)%72; f=fi-fi.astype(int); yi=np.clip((V[:,1]-.84)/.02,0,len(ys)-1.001); j=yi.astype(int); g=yi-j; r=((H[j,i0]*(1-f)+H[j,(i0+1)%72]*f)*(1-g)+(H[j+1,i0]*(1-f)+H[j+1,(i0+1)%72]*f)*g); R0=np.hypot(V[:,0],V[:,2]); return r,R0
    def onhull(s,V,m,k):
        P=V[m]; c=P.mean(0); H=ConvexHull(P).equations; d=P-c; L=np.linalg.norm(d,axis=1,keepdims=True); u=d/np.maximum(L,1e-9); t=(-(H[:,3]+H[:,:3]@c))[None]/np.maximum(u@H[:,:3].T,1e-6); t=np.where(u@H[:,:3].T>1e-6,t,9).min(1); V[m]=c+u*(L*(1-k)+t[:,None]*k); return V
    def top_at(s,x,z):
        """height of the shoulders under a point"""
        if not hasattr(s,'_sh'):
            p=s.V[:NV][(s.dom[:NV]!=RI['head'])&(s.V[:NV,1]>1.0)&~np.isin(s.dom[:NV],[RI['haL'],RI['haR'],RI['faL'],RI['faR']])]; s._sh=(p,cKDTree(p[:,[0,2]]))
        p,t=s._sh; o=[]
        for q in t.query_ball_point(np.stack([x,z],-1).reshape(-1,2),.028): o.append(p[q,1].max() if q else np.nan)
        return np.array(o).reshape(np.shape(x))
    # ---- parts ----
    def add(s,V,F,W,col,lay='linen',rough=.85,metal=0,glow=0,N=None,uv=None,skin=False,soft=0,ao=None):
        V=np.asarray(V,float); F=np.asarray(F,int); c=np.repeat(hexc(col)[None],len(V),0) if isinstance(col,str) else np.asarray(col); s.S.append(dict(V=V,F=np.asarray(F,int),W=W,N=normals(V,F) if N is None else N,C=c,K=np.repeat(np.array([[rough,metal,glow,soft]]),len(V),0),L=LAY.get(lay,0) if not isinstance(lay,int) else lay,uv=uv,skin=skin,ao=ao)); return s.S[-1]
    def shell(s,mask,off=.012,smooth=4,col='888888',lay='linen',noise=0,rim=True,keep=.5,puff=None,hang=0,shoe=0,**k):
        """A fitted garment: a smoothed copy of part of the body, a little outside the skin. mask: function of (V, dominant bone) per vertex."""
        m=mask(s.V,s.dom); q=Q[m[Q].all(1)]; q=q[(q<NV).all(1)]; u,inv=np.unique(q,return_inverse=True); q=inv.reshape(-1,4); F=tri(q); V=s.V[u].copy(); n=len(u)
        E=np.concatenate([q[:,[i,(i+1)%4]] for i in range(4)]); A=coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(n,n)).tocsr(); A.data[:]=1; dg=np.maximum(np.asarray(A.sum(1)).ravel(),1)[:,None]
        N=s.N[u]; N0=N.copy(); base=V.copy()
        for _ in range(smooth): V=V*(1-keep)+keep*(A@V)/dg; N=un(N+(A@N)/dg)
        ek=np.sort(E,1); ek=ek[:,0]*n+ek[:,1]; uq_,ct_=np.unique(ek,return_counts=True); be=E[np.isin(ek,uq_[ct_==1])]; Ab=coo_matrix((np.ones(len(be)*2),(np.r_[be[:,0],be[:,1]],np.r_[be[:,1],be[:,0]])),(n,n)).tocsr(); db=np.asarray(Ab.sum(1)).ravel(); bi_=db>0
        for _ in range(6): V[bi_]=V[bi_]*.4+.6*((Ab@V)[bi_]/db[bi_][:,None])
        inside=((V-base)*N0).sum(1,keepdims=True); V=V-N0*np.minimum(inside,0); o=np.full((n,1),off)
        if puff is not None: o=o+puff(base)[:,None]
        V=V+N*o
        if noise: V=V+N*(noise*(np.sin(V[:,1:2]*41+3*np.sin(V[:,0:1]*23))*.5+np.sin(V[:,0:1]*57+V[:,1:2]*31+V[:,2:]*47)*.5))
        if hang:
            r,R0=s.straight(V); w=(s.W[u][:,RI['chest']]+s.W[u][:,RI['hips']]); w=np.clip(w*1.5-.5,0,1)*np.clip((1.40-V[:,1])/.10,0,1)*np.clip((V[:,1]-.84)/.03,0,1)*hang; t=np.maximum(r+off,R0*.0); f=(R0*(1-w)+(t+.004*np.sin(V[:,1]*70+6*np.sin(V[:,0]*22)))*w)/np.maximum(R0,1e-6); V[:,0]*=f; V[:,2]*=f; N=normals(V,F)
        if shoe:
            for S in 'LR': m_=(s.dom[u]==RI['ft'+S])&(V[:,1]<.10); V=s.onhull(V,m_,shoe) if m_.sum()>8 else V
            for _ in range(2): V=np.where((V[:,1:2]<.10),V*.5+.5*(A@V)/dg,V)
            N=normals(V,F)
        W=s.W[u].copy()
        if rim:
            e=np.sort(E,1); key=e[:,0]*n+e[:,1]; uq,ct=np.unique(key,return_counts=True); b=E[np.isin(key,uq[ct==1])]; bv=np.unique(b); mp=-np.ones(n,int); mp[bv]=n+np.arange(len(bv)); V=np.r_[V,V[bv]-N[bv]*(o[bv]*1.1+.004)]; W=np.r_[W,W[bv]]; F=np.r_[F,np.stack([b[:,1],b[:,0],mp[b[:,0]]],1),np.stack([b[:,1],mp[b[:,0]],mp[b[:,1]]],1)]
        return s.add(V,F,W,col,lay,**k)
    def ring(s,y,arms=False,n=72,h=.035):
        """How far the body reaches in every direction at one height."""
        key=(round(y,3),arms,n)
        if key in s.sup: return s.sup[key]
        ok=(abs(s.V[:NV,1]-y)<h)&(True if arms else np.isin(s.dom[:NV],[RI[x] for x in('hips','chest','thL','thR','shL','shR','head')])); p=s.V[:NV][ok][:,[0,2]]; a=np.arange(n)/n*2*np.pi; d=np.stack([np.sin(a),np.cos(a)],1); r=(p@d.T).max(0) if len(p) else np.full(n,.1); r=np.maximum(r,.05); s.sup[key]=r; return r
    def skirt(s,yt=1.0,yb=.5,flare=.06,off=.014,folds=9,amp=.014,rag=.0,gap=0,only=None,col='666666',lay='wool',rows=14,n=72,bone=1.,seed=0,thick=.006,**k):
        a=np.arange(n)/n*2*np.pi; ys=np.linspace(yt,yb,rows); r=np.array([s.ring(max(y,.42),n=n) for y in ys]); r=np.maximum.accumulate(r,0); r=np.array([np.convolve(np.r_[q[-4:],q,q[:4]],np.ones(9)/9,'valid') for q in r])*.6+r*.4; t=np.linspace(0,1,rows)[:,None]; g=np.random.default_rng(seed)
        ph=g.random()*6; w=np.sin(folds*a+ph+.6*np.sin(3*a+ph))+.45*np.sin((2*folds+1)*a+2*ph); r=r+off+flare*t+amp*t**.8*w
        yy=np.repeat(ys[:,None],n,1); yy=yy-t**6*rag*(.5+.5*np.sin(a*13+ph))*(.5+.5*np.sin(a*29+ph*2)); aa=np.where(a>np.pi,a-2*np.pi,a)
        return s.sheet(r,yy,a,gap,only,aa,lambda t_,x:s.legw(t_,x,bone),col,lay,thick,**k)
    def legw(s,t,x,b):
        W=np.zeros((len(t),len(R))); k=np.clip(t*1.25,0,1)*.85*b; l=np.clip(.5+x/.16,0,1); W[:,RI['hips']]=1-k; W[:,RI['thL']]=k*l*.75; W[:,RI['thR']]=k*(1-l)*.75; W[:,RI['sk']]=k*.25; return W
    def sheet(s,r,yy,a,gap,only,aa,wf,col,lay,thick,**k):
        rows,n=r.shape; V=np.stack([np.sin(a)[None]*r,yy,np.cos(a)[None]*r],2).reshape(-1,3); t=np.repeat(np.linspace(0,1,rows),n); F=[]; hole=np.zeros((rows-1,n),bool)
        for i in range(rows-1):
            for q in range(n):
                p=(q+1)%n; am=aa[q]; tt=i/rows
                if gap and abs(am)<gap/2*(.35+.65*tt): continue
                if only and not(only[0]<=am<=only[1]): continue
                F+=[[i*n+q,(i+1)*n+q,(i+1)*n+p],[i*n+q,(i+1)*n+p,i*n+p]]
        F=np.array(F); N=normals(V,F); m=len(V); V2=np.r_[V,V-N*thick]; F2=np.r_[F,F[:,::-1]+m]; W=wf(t,V[:,0]); return s.add(V2,F2,np.r_[W,W],col,lay,N=np.r_[N,-N],ao=np.r_[np.ones(m),np.full(m,.45)],**k)
    def cloak(s,yb=.35,spread=2.2,col='444444',lay='wool',rag=.0,flare=.16,folds=8,amp=.03,n=72,rows=18,seed=1,top=None,off=.02,**k):
        return s._drape(yb,spread,col,lay,rag,flare,folds,amp,n,rows,seed,off,k)
        top=top or s.j['head'][1]-.015; a=np.arange(n)/n*2*np.pi; aa=np.where(a>np.pi,a-2*np.pi,a); back=np.pi-abs(aa); ys=np.r_[top,np.linspace(top-.02,yb,rows-1)]; r=[]
        for y in ys: r.append(np.maximum(s.ring(min(max(y,.45),top-.01),arms=y>1.0,n=n),.07))
        r=np.array(r); r[0]=np.minimum(r[0],.085); r=np.maximum.accumulate(r,0); r=np.array([np.convolve(np.r_[q[-5:],q,q[:5]],np.ones(11)/11,'valid') for q in r]); t=np.linspace(0,1,rows)[:,None]; g=np.random.default_rng(seed); ph=g.random()*6
        r=r+off+flare*t**1.3+amp*np.clip(t*1.6,0,1)*(np.sin(folds*2*a/2+ph+.5*np.sin(3*a))+.4*np.sin(19*a+ph)); yy=np.repeat(ys[:,None],n,1); yy=yy-t**8*rag*(.5+.5*np.sin(a*17+ph))*(.4+.6*np.sin(a*41+ph)**2)
        def wf(t_,x):
            W=np.zeros((len(t_),len(R))); c=np.clip((t_-.10)/.22,0,1); d=np.clip((t_-.45)/.3,0,1); W[:,RI['chest']]=1-c; W[:,RI['cp1']]=c*(1-d); W[:,RI['cp2']]=c*d; return W
        return s.sheet(r,yy,a,0,None,np.where(back<spread/2+.0,0,9.),wf,col,lay,.008,**k) if 0 else s._cl(r,yy,a,back,spread,wf,col,lay,k)
    def _drape(s,yb,spread,col,lay,rag,flare,folds,amp,n,rows,seed,off,k,mant=False,puff=0,thick=.008):
        a=np.arange(n)/n*2*np.pi; aa=np.where(a>np.pi,a-2*np.pi,a); back=np.pi-abs(aa); g=np.random.default_rng(seed); ph=g.random()*6; ys=1.24; sm=lambda q,m:np.array([np.convolve(np.r_[w[-m:],w,w[:m]],np.ones(2*m+1)/(2*m+1),'valid') for w in np.atleast_2d(q)])
        rs=sm(s.hullr(1.30,True,n),3)[0]+off+.012; nr=np.full(n,.068)+.012*abs(np.sin(a)); T=np.linspace(0,1,7); Rr=nr[None]+(rs-nr)[None]*T[:,None]; H=s.top_at(np.sin(a)*np.minimum(Rr,rs-off-.012),np.cos(a)*np.minimum(Rr,rs-off-.012)-.0); nk=s.j['head'][1]
        for i in range(7): H[i]=np.where(np.isnan(H[i]),np.nanmean(H[i]) if np.isfinite(H[i]).any() else nk-.05*i,H[i])
        H[0]=nk+.012-.045*np.clip(np.cos(a),0,1); H=np.minimum(H,H[0]); H=np.minimum.accumulate(H,0); H=sm(H,4)+off+.012; H[0]+=.012; H[-1]-=.02
        low=np.linspace(0,1,rows)[1:,None]; y1=H[-1]; Y=y1[None]+(yb-y1)[None]*low; base=np.array([np.maximum(s.hullr(min(max(q,.45),1.3),q>.95 and not mant or mant,n),0) for q in np.linspace(y1.mean(),yb,rows)[1:]]); base=np.maximum.accumulate(np.r_[rs[None]-off,base],0)[1:]; base=sm(base,5)
        w=np.sin(folds*a+ph+.5*np.sin(3*a))+.4*np.sin((folds*2+3)*a+2*ph); Rl=np.maximum(rs[None],base*(.6 if not mant else 1)+rs[None]*(.4 if not mant else 0)+off*.5)+flare*low**1.2+amp*np.clip(low*1.8,0,1)*w[None]+puff*np.sin(np.pi*np.clip(low,0,1)); Y=Y-low**6*rag*(.5+.5*np.sin(a*17+ph))*(.35+.65*np.sin(a*41+ph)**2)
        r=np.r_[Rr+puff*T[:,None],Rl]; yy=np.r_[H,Y]; nrw=len(r)
        def wf(t_,x):
            W=np.zeros((len(t_),len(R))); q=np.clip((t_*(nrw-1)-6)/(nrw-7),0,1)
            if mant: c=np.clip((abs(x)-.12)/.10,0,1)*.6; W[:,RI['chest']]=1-c; W[:,RI['uaL']]=c*(x>0); W[:,RI['uaR']]=c*(x<=0); return W
            c=np.clip((q-.04)/.25,0,1); d=np.clip((q-.40)/.3,0,1); sh=np.clip((abs(x)-.13)/.09,0,1)*.35*(1-c); W[:,RI['chest']]=(1-c)*(1-sh/np.maximum(1-c,1e-6)*(1-c)) if 0 else (1-c)-sh; W[:,RI['uaL']]=sh*(x>0); W[:,RI['uaR']]=sh*(x<=0); W[:,RI['cp1']]=c*(1-d); W[:,RI['cp2']]=c*d; return W
        AA=np.repeat(a[None],nrw,0); ring=mant
        if not mant: # every row runs from one front edge to the other, so the edge is clean
            u=np.linspace(-1,1,n); lims=np.array([spread/2 if i>7 else min(spread/2+(np.pi-spread/2)*max(0,1-i/7)**.6*.85,2.85) for i in range(nrw)]); lims=np.convolve(np.r_[lims[0],lims,lims[-1]],[.25,.5,.25],'valid')
            r2=[];y2=[];A2=[]
            for i in range(nrw): q=(np.pi+u*lims[i])%(2*np.pi); A2.append(q); r2.append(np.interp(q,np.r_[a,2*np.pi],np.r_[r[i],r[i][0]])); y2.append(np.interp(q,np.r_[a,2*np.pi],np.r_[yy[i],yy[i][0]]))
            r,yy,AA=map(np.array,(r2,y2,A2))
        V=np.stack([np.sin(AA)*r,yy,np.cos(AA)*r],2).reshape(-1,3); t=np.repeat(np.linspace(0,1,nrw),n); F=[]
        for i in range(nrw-1):
            for q in range(n if ring else n-1): p=(q+1)%n; F+=[[i*n+q,(i+1)*n+q,(i+1)*n+p],[i*n+q,(i+1)*n+p,i*n+p]]
        F=np.array(F); N=normals(V,F); m=len(V); W=wf(t,V[:,0]); return s.add(np.r_[V,V-N*thick],np.r_[F,F[:,::-1]+m],np.r_[W,W],col,lay,N=np.r_[N,-N],ao=np.r_[np.ones(m),np.full(m,.4)],**k)
    def hood(s,col='3d4038',lay='wool',deep=.05,wide=1.,**k):
        e=s.eye[0]; cy=e[1]+.012; n=40; a=np.arange(n)/n*2*np.pi; z0=e[2]+.018+deep*.4; prof=[(0,1.0,1.0),(.012,1.07,1.05),(.06,1.12,1.08),(.12,1.10,1.06),(.17,.98,.95),(.21,.75,.74),(.24,.42,.45),(.25,.0,.05)]
        rows=[]; 
        for d,w,h in prof:
            c,sn=np.cos(a),np.sin(a); up=np.where(c>0,.150,.185); fold=1+.02*np.sin(a*7+d*30); rows.append(np.stack([sn*.112*w*wide*fold,cy+c*up*h*fold-.03*d/.25+.02*(d/.25)*(c>0),z0-d*1.05+(.030*np.clip(c,0,1)-.045*np.clip(-c,0,1))*(1-d/.25)],1))
        V=np.concatenate(rows); F=[]; m0=len(prof)
        for i in range(m0-1):
            for q in range(n): p=(q+1)%n; F+=[[i*n+q,(i+1)*n+p,(i+1)*n+q],[i*n+q,i*n+p,(i+1)*n+p]]
        F=np.array(F); N=normals(V,F); 
        if (N*(V-V.mean(0))).sum()<0: F=F[:,::-1]; N=-N
        m=len(V); W=np.zeros((m,len(R))); lo=np.clip((cy-.12-V[:,1])/.06,0,1)*.7; W[:,RI['head']]=1-lo; W[:,RI['chest']]=lo; s.add(np.r_[V,V-N*.010],np.r_[F,F[:,::-1]+m],np.r_[W,W],col,lay,N=np.r_[N,-N],ao=np.r_[np.ones(m),np.full(m,.30)],**k)
    def _cl(s,r,yy,a,back,spread,wf,col,lay,k):
        rows,n=r.shape; V=np.stack([np.sin(a)[None]*r,yy,np.cos(a)[None]*r],2).reshape(-1,3); t=np.repeat(np.linspace(0,1,rows),n); F=[]
        for i in range(rows-1):
            for q in range(n):
                p=(q+1)%n
                if i>1 and back[q]>spread/2*(1.25-.25*i/rows): continue
                F+=[[i*n+q,(i+1)*n+q,(i+1)*n+p],[i*n+q,(i+1)*n+p,i*n+p]]
        F=np.array(F); N=normals(V,F); m=len(V); W=wf(t,V[:,0]); return s.add(np.r_[V,V-N*.008],np.r_[F,F[:,::-1]+m],np.r_[W,W],col,lay,N=np.r_[N,-N],ao=np.r_[np.ones(m),np.full(m,.4)],**k)
    def mantle(s,yb=1.25,col='665544',lay='fur',rag=.05,off=.03,puff=.03,n=80,rows=9,**k):
        return s._drape(yb,6.3,col,lay,rag,.0,11,.006,n,rows,3,off,k,True,puff,.02)
        top=s.j['head'][1]+.015; a=np.arange(n)/n*2*np.pi; ys=np.linspace(top,yb,rows); r=np.array([np.maximum(s.ring(min(y,top-.03),arms=True,n=n),.075) for y in ys]); r[0]=np.minimum(r[0],.09); r=np.maximum.accumulate(r,0); r=np.array([np.convolve(np.r_[q[-4:],q,q[:4]],np.ones(9)/9,'valid') for q in r]); t=np.linspace(0,1,rows)[:,None]; r=r+off+puff*np.sin(np.pi*np.clip(t*1.1,0,1))+.010*np.sin(a*11+t*9); yy=np.repeat(ys[:,None],n,1)-t**3*rag*(.5+.5*np.sin(a*15))*(.4+.6*np.sin(a*37)**2)
        def wf(t_,x): W=np.zeros((len(t_),len(R))); c=np.clip((abs(x)-.13)/.10,0,1)*.55; W[:,RI['chest']]=1-c; W[:,RI['uaL']]=c*(x>0); W[:,RI['uaR']]=c*(x<=0); return W
        return s.sheet(r,yy,a,0,None,a*0,wf,col,lay,.02,**k)
    def lathe(s,prof,c,bone,col,lay='steel',n=28,R_=None,sq=(1,1),**k):
        p=np.array(prof,float); a=np.arange(n)/n*2*np.pi; V=np.stack([np.sin(a)[None]*p[:,:1]*sq[0],np.repeat(p[:,1:],n,1),np.cos(a)[None]*p[:,:1]*sq[1]],2).reshape(-1,3); F=[]
        for i in range(len(p)-1):
            for q in range(n): z=(q+1)%n; F+=[[i*n+q,(i+1)*n+z,(i+1)*n+q],[i*n+q,i*n+z,(i+1)*n+z]]
        V=(V if R_ is None else V@np.asarray(R_).T)+np.asarray(c); F=np.array(F); nn=normals(V,F)
        if (nn*(V-V.mean(0))).sum()<0: F=F[:,::-1]
        W=np.zeros((len(V),len(s.R))); [W.__setitem__((slice(None),s.RI[b]),w) for b,w in ([(bone,1)] if isinstance(bone,str) else bone)]; return s.add(V,F,W,col,lay,**k)
    def blob(s,c,r,bone,col,lay='leather',R_=None,n=16,p=2.,**k):
        t=np.linspace(-np.pi/2,np.pi/2,n//2+1); sg=lambda v,e:np.sign(v)*abs(v)**e; e=2/p; return s.lathe([(sg(np.cos(x),e),sg(np.sin(x),e)) for x in t],(0,0,0),bone,col,lay,n,None,**k) if 0 else s._bl(c,r,bone,col,lay,R_,n,e,k)
    def _bl(s,c,r,bone,col,lay,R_,n,e,k):
        sg=lambda v:np.sign(v)*abs(v)**e; t=np.linspace(-np.pi/2,np.pi/2,n//2+1); a=np.arange(n)/n*2*np.pi; V=np.stack([sg(np.cos(t))[:,None]*sg(np.sin(a))[None],np.repeat(sg(np.sin(t))[:,None],n,1),sg(np.cos(t))[:,None]*sg(np.cos(a))[None]],2).reshape(-1,3)*np.asarray(r); F=[]
        for i in range(len(t)-1):
            for q in range(n): z=(q+1)%n; F+=[[i*n+q,(i+1)*n+z,(i+1)*n+q],[i*n+q,i*n+z,(i+1)*n+z]]
        V=(V if R_ is None else V@np.asarray(R_).T)+np.asarray(c); W=np.zeros((len(V),len(s.R)))
        if isinstance(bone,str): W[:,s.RI[bone]]=1
        else: [W.__setitem__((slice(None),s.RI[b]),w) for b,w in bone]
        F=np.array(F); F=F if (normals(V,F)*(V-V.mean(0))).sum()>0 else F[:,::-1]; return s.add(V,F,W,col,lay,**k)
    def rod(s,a,b,r0,r1,bone,col,lay='leather',n=10,**k):
        a=np.asarray(a,float);b=np.asarray(b,float);L=np.linalg.norm(b-a); return s.lathe([(0,0),(r0,0),((r0+r1)/2,L/2),(r1,L),(0,L)],a,bone,col,lay,n,arc(np.array([0,1.,0]),(b-a)/L),**k)
    def near(s,pt,bone=None):
        """closest skin weights, for things worn on the body"""
        i=cKDTree(s.V[:NV]).query(pt)[1]; return s.W[i]
    # ---- skin, eyes, brows, hair in one picture ----
    def face(s,skin,eye='brown',brow=1,browc='3a2a20',hair=None,hairc='4a3020',sleeves=True,tone=(1,1,1),bald=False,stub=0,arms=False,feet=False,chest=False,cap=False,lash=0,lip=None):
        nk=s.j['head'][1]; keep=(s.dom==RI['head'])|((s.V[:,1]>nk-.09)&(s.dom==RI['chest'])&(abs(s.V[:,0])<.13)) ; h=(s.dom==RI['haL'])|(s.dom==RI['haR'])
        if arms: h|=np.isin(s.dom,[RI[x] for x in('faL','faR','uaL','uaR')])
        if chest: keep|=(s.dom==RI['chest'])
        for S in 'LR': d=s.j['ha'+S]-s.j['fa'+S]; L=np.linalg.norm(d); h|=(s.dom==RI['fa'+S])&(((s.V-s.j['fa'+S])@(d/L))>L*.78)
        if feet: h|=np.isin(s.dom,[RI[x] for x in('shL','shR','ftL','ftR')])
        s.atlas=np.zeros((1024,1024,4),np.uint8); s.atlas[...,3]=255; tx=cv2.imread(DIR+f'textures/skin_{skin}.jpg').astype(np.float32); g_=tx.mean(2,keepdims=True); tx=np.clip((g_+(tx-g_)*.74)*np.array(tone)[::-1]*.80,0,255); sz=tx.shape[0]; s.atlas[...,:3]=tx.reshape(-1,3)[::97].mean(0)
        def region(mask,x,y,w,hh,q0=None):
            m=mask[Q].all(1)&(Q<NV).all(1); 
            if q0 is not None: m&=q0
            qs=Q[m]; us=QU[m]; uv=UV[us.ravel()]; lo=uv.min(0)-.004; hi=uv.max(0)+.004; a=cv2.resize(tx[int((1-hi[1])*sz):int((1-lo[1])*sz),int(lo[0]*sz):int(hi[0]*sz)],(w,hh),interpolation=cv2.INTER_AREA); s.atlas[y:y+hh,x:x+w,:3]=a
            pair=np.stack([qs.ravel(),us.ravel()],1); up,inv=np.unique(pair,axis=0,return_inverse=True); q=inv.reshape(-1,4); v=up[:,0]; t=UV[up[:,1]]; t=np.stack([(x+(t[:,0]-lo[0])/(hi[0]-lo[0])*w)/1024,(y+(hi[1]-t[:,1])/(hi[1]-lo[1])*hh)/1024],1); s.add(s.V[v],tri(q),s.W[v],'ffffff','leather',.52,N=s.N[v],uv=t,skin=True,soft=1); return lo,hi
        if hair or cap:
            up=(s.dom==RI['head'])&(s.V[:,1]>s.eye[0,1]+.030)&((s.V[:,2]<s.eye[0,2]-.035)|(s.V[:,1]>s.eye[0,1]+.075)); k_=np.clip((s.V[:,1]-s.eye[0,1]-.03)/.03,0,1)[:,None]; s.V0=s.V.copy(); s.V=np.where(up[:,None],s.V-s.N*.009*k_,s.V)
        hd=UV[QU].mean(1); region(keep|h,0,0,540,1024,(hd[:,0]>.62)&(hd[:,1]>.12)) if not chest else region(keep,0,0,540,1024)
        if not chest:
            hm=(keep|h); rest=~((hd[:,0]>.62)&(hd[:,1]>.12)); hand=rest&(hd[:,1]<.2); region(hm,540,0,484,240,hand)
            tors=rest&(hd[:,1]>=.2); 
            if (hm[Q].all(1)&tors).any(): region(hm,540,240,484,130,tors)
        if hasattr(s,'V0'): s.V=s.V0
        def prox(f,img,x,y,w,hh,tint=None,cut=True,gain=1.):
            m,a=pack('proxies/'+f); r=a['refs'].reshape(-1,3).astype(int); wt=a['weights'].reshape(-1,3); of=a['offsets'].reshape(-1,3); sc=np.array([abs(s.raw[p,i]-s.raw[q,i])/d for i,(p,q,d) in enumerate(m['scale'])]); X=(s.raw[r]*wt[...,None]).sum(1)+of*sc; Wb=(WM[r]*wt[...,None]).sum(1); Wb/=Wb.sum(1,keepdims=True); X=s.fix(s.pose(X,Wb)); Wr=np.zeros((len(X),len(R))); [np.add.at(Wr,(slice(None),G[i]),Wb[:,i]) for i in range(len(BN)) if Wb[:,i].any()]
            fs=a['faceSizes']; fv=a['faceVerts'].astype(int).reshape(-1,4); fu=a['faceUVs'].astype(int).reshape(-1,4); uv=a['uvs'].reshape(-1,2); T3=fs==3
            F=np.concatenate([fv[:,:3],fv[~T3][:,[0,2,3]]]); U=np.concatenate([fu[:,:3],fu[~T3][:,[0,2,3]]]); pr=np.stack([F.ravel(),U.ravel()],1); up,inv=np.unique(pr,axis=0,return_inverse=True); F=inv.reshape(-1,3); t=uv[up[:,1]]; t=np.clip(t,0.002,.998)
            im=cv2.imread(DIR+'textures/'+img,-1); 
            if im.ndim==2: im=np.dstack([im]*3)
            if im.shape[2]==3: im=np.dstack([im,np.full(im.shape[:2],255,np.uint8)])
            im=im.astype(np.float32)
            if tint is not None: g=im[...,:3].mean(2,keepdims=True)/255; im[...,:3]=np.clip(hexc(tint)[::-1]*255*(.10+.95*g)*gain,0,255)
            im=cv2.resize(im,(w,hh),interpolation=cv2.INTER_AREA); s.atlas[y:y+hh,x:x+w]=im.astype(np.uint8); P=X[up[:,0]]; W_=Wr[up[:,0]]; N=normals(X,np.concatenate([fv[:,:3],fv[~T3][:,[0,2,3]]]))[up[:,0]]; s.add(P,F,W_,'ffffff','fur',.6,N=N,uv=np.stack([(x+t[:,0]*w)/1024,(y+(1-t[:,1])*hh)/1024],1),skin=True,soft=.3 if cut else 0); s.S[-1]['fine']=not f.startswith('hair'); return P
        prox('eyes_low-poly.pack',f'eyes_{eye}.png',800,890,134,134,cut=False); s.S[-1]['K'][:,0]=.12
        if brow: prox(f'eyebrows_eyebrow{brow:03d}.pack',f'eyebrows_eyebrow{brow:03d}.png',540,890,256,134,browc,gain=1.4)
        if lash: prox(f'eyelashes_eyelashes{lash:02d}.pack',f'eyelashes_eyelashes{lash:02d}.png',934,890,90,134,'120e0e')
        if hair:
            c=json.load(open(DIR+'catalog.json')); m=next(o for o in c['hair'] if o['id']==hair)['material']; prox(f'hair_{hair}.pack',m.get('dye') or m['diffuse'],540,374,484,512,hairc); hx=s.S[-1]['V']; s.S[-1]['N']=un(un(hx-np.array([0,s.eye[0,1]+.03,-.01]))*.6+s.S[-1]['N']*.4)
        if hair or stub: # darken the scalp under the hair
            m=s.S[-(1+(1 if brow else 0)+(1 if hair else 0)+0)]
    def beard(s,col='4a3526',n=.010,long=0,mous=True):
        ey=s.eye[0,1]; mz=s.V[(s.dom==RI['head'])&(abs(s.V[:,0])<.02)][:,2].max(); m=lambda V,d:(d==RI['head'])&(V[:,1]<ey-.052-.0*abs(V[:,0]))&(V[:,1]>ey-.135)&(V[:,2]>s.eye[0,2]-.055)&~((abs(V[:,0])<.027)&(V[:,1]<ey-.066)&(V[:,1]>ey-.088)&(V[:,2]>mz-.05))&((V[:,1]<ey-.062)|(abs(V[:,0])>.045)|(V[:,1]<ey-.054)&(abs(V[:,0])<.03))
        def puff(V): d=np.clip((ey-.085-V[:,1])/.04,0,1); return n*.6*d+long*d*np.clip((V[:,2]-s.eye[0,2]+.03)/.06,0,1)
        r=s.shell(m,.0035,1,col,'fur',.0012,False,.4,puff,rough=.85)
        if long: V=r['V']; d=np.clip((ey-.10-V[:,1])/.035,0,1); V[:,1]-=long*1.6*d; r['N']=normals(V,r['F'])
        return r
    # ---- save ----
    def save(s,name,out):
        allv=np.concatenate([p['V'] for p in s.S]); alln=np.concatenate([p['N'] for p in s.S]); g=np.random.default_rng(1); pick=g.permutation(len(allv))[:9000]; t=cKDTree(allv[pick]); B=b''; J=dict(name=name,bones=[[n,s.RP[i],[round(float(x),4) for x in s.j[n]]] for i,n in enumerate(s.R)],surf=[],eye=float(s.eye[0,1]),top=float(allv[:,1].max()))
        for kind in(False,True):
            ps=[p for p in s.S if p['skin']==kind]
            if not ps: continue
            V=np.concatenate([p['V'] for p in ps]); N=np.concatenate([p['N'] for p in ps]); C=np.concatenate([p['C'] for p in ps]); K=np.concatenate([p['K'] for p in ps]); L=np.concatenate([np.full(len(p['V']),p['L']) for p in ps]); W=np.concatenate([p['W'] for p in ps]); UVs=np.concatenate([p['uv'] if p['uv'] is not None else np.zeros((len(p['V']),2)) for p in ps]); F=[];o=0
            keepf=[]; nf=0
            ps_=ps
            for p in ps: F.append(p['F']+o); o+=len(p['V']); (keepf.extend([nf,nf+len(p['F'])]) if p.get('fine') else 0); nf+=len(p['F'])
            F=np.concatenate(F); d,i=t.query(V+N*.02,k=24,distance_upper_bound=.13); ok=np.isfinite(d); X=np.where(ok[...,None],allv[pick][np.minimum(i,len(pick)-1)]-V[:,None],0); l=np.linalg.norm(X,axis=2)+1e-6; c=np.clip((X*N[:,None]).sum(2)/l-.15,0,1)*np.clip(1-l/.14,0,1)*ok; ao=np.clip(1.08-c.sum(1)*.30,.30,1); ao*=np.concatenate([p['ao'] if p['ao'] is not None else np.ones(len(p['V'])) for p in ps])
            if kind and getattr(s,'soft_face',0): ao=1-(1-ao)*s.soft_face
            W=np.c_[W,np.zeros((len(V),max(0,4-W.shape[1])))]; idx=np.argsort(-W,1)[:,:4]; idx=np.minimum(idx,len(s.R)-1) if W.shape[1]>len(s.R) else idx; w=np.take_along_axis(W,idx,1); w/=w.sum(1,keepdims=True); F=F[:,[0,2,1]] # Godot winds the other way
            r={}; n=len(V)
            for k,a in dict(P=V.astype('f4'),N=N.astype('f4'),C=np.c_[C,ao].astype('f4'),K=np.clip(K*255,0,255).astype('u1'),R=np.c_[V,L].astype('f4'),UV=UVs.astype('f4'),BI=idx.astype('i4'),BW=w.astype('f4'),I=F.astype('i4')).items(): b=a.tobytes(); r[k]=[len(B),len(b)]; B+=b
            J['surf'].append(dict(skin=kind,n=n,t=len(F),keep=[int(x) for x in keepf],**r))
        open(f'{out}/{name}.bin','wb').write(B); json.dump(J,open(f'{out}/{name}.json','w'))
        if hasattr(s,'atlas'): cv2.imwrite(f'{out}/{name}.png',cv2.resize(s.atlas,(512,512),interpolation=cv2.INTER_AREA) if name[1:].isdigit() else s.atlas)
        print(name,[(x['n'],x['t']) for x in J['surf']],'height %.2f'%J['top'],'eye %.2f'%J['eye'])
