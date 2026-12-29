"""Aurevon, from the approved picture: a pale mask with one golden seam, plates of obsidian, a robe that goes away into ash, open hands. And one of his broken rose windows. And the Echo."""
import sys; from beasts import *
from heroes import ribbon as _rib, hoop
STEEL=dict(rough=.34,metal=.85); GOLD=dict(rough=.32,metal=1)
BO=[['hips',None,[0,2.0,0]],['chest','hips',[0,2.75,0]],['head','chest',[0,3.62,.04]],['low','hips',[0,1.05,0]],['tip','low',[0,.45,0]]]
for s,q in(('L',1),('R',-1)): BO+=[['ua'+s,'chest',[q*.62,3.18,0]],['fa'+s,'ua'+s,[q*1.12,2.72,.10]],['ha'+s,'fa'+s,[q*1.62,2.62,.42]],['ck'+s,'hips',[q*.9,1.5,-.2]]]
def wts(T,d):
    W=np.zeros((len(next(iter(d.values()))),len(T.R)))
    for k,v in d.items(): W[:,T.RI[k]]=v
    return W/np.maximum(W.sum(1,keepdims=True),1e-6)
def robe(T,prof,folds,amp,col,rag=0,gap=0,seed=0,n=80,rows=15,lay='linen',edge=None,hem=None,back=False,**k):
    """cloth round a body. prof: rows of (y, half width, half depth, z). gap: the opening in front, in radians."""
    g=np.random.default_rng(seed); P=np.array(prof,float)[::-1]; t=np.linspace(0,1,rows); y=np.interp(t,[0,1],[P[-1][0],P[0][0]]); a=np.linspace(gap,2*np.pi-gap,n); f=lambda c:np.interp(y,P[:,0],P[:,c])[:,None]
    ph=g.uniform(0,6.28,6); w=sum(np.sin(a*q+ph[i]+1.2*np.sin(a*2+ph[5]))/(1+i*.5) for i,q in enumerate(folds))/1.6; A=amp*np.clip(t*1.25,.1,1)[:,None]
    cut=np.zeros(n) if not rag else rag*(.5+.5*np.sin(a*9+ph[1]))*(.4+.6*g.random(n)); cut=np.convolve(np.r_[cut[-3:],cut,cut[:3]],np.ones(3)/3,'same')[3:-3] if rag else cut
    Y=y[:,None]+(cut[None]*np.clip((t-.72)/.28,0,1)[:,None]); rx=f(1)+A*w; rz=f(2)+A*w; V=np.stack([np.sin(a)[None]*rx,Y*np.ones((1,n)),np.cos(a)[None]*rz+f(3)],2).reshape(-1,3)
    F=[]; 
    for i in range(rows-1):
        for j in range(n-1): p=i*n+j; F+=[[p,p+n,p+1],[p+1,p+n,p+n+1]]
    F=np.array(F); N=normals(V,F); o=V-np.array([0,0,0]); 
    if (N[:,0]*V[:,0]+N[:,2]*V[:,2]).sum()<0: F=F[:,::-1]; N=-N
    h=V[:,1]; W=wts(T,{'chest':np.clip((h-2.3)/.5,0,1),'hips':np.clip(1-abs(h-2.0)/.8,0,1),'low':np.clip(1-abs(h-1.05)/.7,0,1),'tip':np.clip((.9-h)/.6,0,1),'ckL':np.clip((V[:,0]-.75)/.5,0,1)*np.clip((2.2-h)/.8,0,1),'ckR':np.clip((-V[:,0]-.75)/.5,0,1)*np.clip((2.2-h)/.8,0,1)})
    c=hexc(col)*np.clip(.62+.55*(w[None]*.5+.5),.3,1.4).repeat(rows,0).reshape(-1,1)*g.uniform(.93,1.07,(len(V),1)); b=np.clip((.75-h)/.75,0,1)[:,None]*.55; c=c*(1-b)+hexc('5a5450')*b
    if edge: q=np.tile(np.minimum(np.arange(n),n-1-np.arange(n))<1,rows)[:,None]; c=np.where(q,hexc(edge),c)
    if hem: q=(np.repeat(np.arange(rows),n)>=rows-2)[:,None]; c=np.where(q,hexc(hem),c)
    T.add(np.r_[V,V],np.r_[F,F[:,::-1]+len(V)],np.r_[W,W],np.r_[c,c*.55],lay,N=np.r_[N,-N],**{**dict(rough=.72),**k})
def leaf(T,c,d,u,L,w,bone,col='26262e',lift=.10,gold=True,m=10,n=7):
    """one plate of armour: broad at the root, a point at the end, a ridge down the middle, a gold edge"""
    c=np.asarray(c,float); d=un(np.asarray(d,float)); u=np.asarray(u,float); u=un(u-d*(u@d)); s_=np.cross(d,u); V=[]; t=np.linspace(0,1,m); v=np.linspace(-1,1,n)
    W_=w*np.where(t<.35,.80+.20*np.sin(t/.35*1.57),1-np.clip((t-.35)/.65,0,1)**1.5*.97); tooth=1+.10*np.sin(t*19)*(t>.25)
    for i in range(m):
        for j in range(n): V.append(c+d*t[i]*L+s_*v[j]*W_[i]*tooth[i]+u*(lift*np.sin(t[i]*2.4)+(.26*(1-abs(v[j]))**.8-.45*v[j]**2)*W_[i]))
    V=np.array(V); F=[]; [F.extend([[i*n+j,(i+1)*n+j,i*n+j+1],[i*n+j+1,(i+1)*n+j,(i+1)*n+j+1]]) for i in range(m-1) for j in range(n-1)]; F=np.array(F); N=normals(V,F)
    if (N@u).sum()<0: F=F[:,::-1]; N=-N
    W=np.zeros((len(V),len(T.R))); W[:,T.RI[bone]]=1; g=np.random.default_rng(int(abs(c.sum()*977))); q=np.tile(abs(v)>.9,m)[:,None]; r=np.tile(abs(v)<.01,m)[:,None]; C=hexc(col)*g.uniform(.8,1.25,(len(V),1)); C=np.where(r,hexc('4e4e58'),C); C=np.where(q&gold,hexc('9a7c42'),C)
    T.add(np.r_[V,V-u*.02],np.r_[F,F[:,::-1]+len(V)],np.r_[W,W],np.r_[C,C*.6],'steel',N=np.r_[N,-N],**STEEL)
def hand(T,s,b): # an open palm, turned up, as if he had just finished explaining
    q=1 if s=='L' else -1; o=np.array(b,float); X=np.array([q*.55,.02,.83]); X=un(X); U=np.array([0,1.,0]); S_=un(np.cross(U,X))*q; col='8c8a90'
    T.blob(o+X*.13,(.105,.050,.15),'ha'+s,col,'steel',axr(U,q*.58),16,3.,**STEEL)
    for i,(a,l) in enumerate(((-.42,.27),(-.14,.33),(.10,.34),(.34,.29))): d=un(X+S_*a*.9); p0=o+X*.23+S_*(a*.22); p1=p0+d*l*.42+U*.035; p2=p1+d*l*.34+U*.075; p3=p2+d*l*.26+U*.10; [T.rod(u_,v_,r0,r1,'ha'+s,col,'steel',8,**STEEL) for u_,v_,r0,r1 in((p0,p1,.030,.026),(p1,p2,.026,.021),(p2,p3,.021,.006))]; [T.blob(z,(.030,)*3,'ha'+s,'a8925a','steel',None,8,**GOLD) for z in(p0,p1)]
    d=un(X*.6-S_*.9); p0=o+X*.07-S_*.09; p1=p0+d*.13+U*.03; p2=p1+un(X-S_*.3)*.12+U*.05; T.rod(p0,p1,.034,.028,'ha'+s,col,'steel',8,**STEEL); T.rod(p1,p2,.028,.008,'ha'+s,col,'steel',8,**STEEL)
def aurevon():
    T=Thing(BO); g=np.random.default_rng(3)
    robe(T,[(3.20,.40,.26,0),(2.9,.46,.33,0),(2.3,.40,.32,0),(1.8,.55,.46,.02),(1.0,.92,.80,.05),(.35,1.30,1.10,.05),(.0,1.62,1.30,.02)],(7,13,19),.060,'24242c',rag=.40,seed=1)
    robe(T,[(3.28,.60,.30,-.05),(2.8,.80,.36,-.10),(2.1,.98,.52,-.14),(1.3,1.42,.86,-.20),(.55,2.05,1.20,-.30),(.05,2.60,1.55,-.40)],(5,9,17),.110,'1a1a21',rag=.65,gap=.62,seed=2,edge='54462c')
    robe(T,[(3.30,.52,.29,-.03),(2.95,.74,.36,-.05),(2.4,.92,.48,-.08),(1.7,1.16,.70,-.10)],(6,11,21),.075,'2a2a33',rag=.55,gap=.80,seed=4,edge='5c4c2e')
    # the front: a long plate with a circle in it, and the seam that runs all the way down
    for y0,y1,w0,w1,c in((3.10,2.62,.30,.25,'34343e'),(2.62,2.20,.25,.21,'2c2c35'),(2.20,1.55,.21,.24,'34343e'),(1.55,.80,.24,.30,'2c2c35')):
        z=lambda y:np.interp(y,[.35,.8,1.2,1.8,2.3,2.9,3.2],[1.19,.98,.80,.53,.365,.375,.30])
        for q in(-1,1): Q=np.array([[q*.012,y0,z(y0)+.050],[q*w0,y0,z(y0)-.035],[q*w1,y1,z(y1)-.035],[q*.012,y1-.05,z(y1)+.050]]); F=np.array([[0,1,2],[0,2,3]]) if q>0 else np.array([[0,2,1],[0,3,2]]); F=F if normals(Q,F)[0][2]>0 else F[:,::-1]; T.add(Q,F,wts(T,{'chest':np.clip((Q[:,1]-2.3)/.4,0,1)+.01,'hips':np.clip(1-abs(Q[:,1]-1.9)/.8,0,1),'low':np.clip((1.6-Q[:,1])/.6,0,1)}),c,'steel',**STEEL); T.rod(Q[1]+[0,0,.02],Q[2]+[0,0,.02],.014,.014,'chest' if y1>2.3 else 'hips' if y1>1.4 else 'low','9a7c42','steel',6,**GOLD)
    ys=np.linspace(3.16,.55,18); [T.rod((0,a,z(a)+.056),(0,b,z(b)+.056),.013,.013,'chest' if a>2.4 else 'hips' if a>1.5 else 'low','ffc860','steel',6,glow=.85,rough=.4) for a,b in zip(ys[:-1],ys[1:])]
    for r,y in((.17,2.62),(.10,2.62)): hoop(T,(0,y,z(y)+.05),(0,.05,1.),r,.012,'b08e4a','chest',28,**GOLD)
    for k in range(8): a=k*.785; T.rod((np.sin(a)*.10,2.62+np.cos(a)*.10,z(2.62)+.05),(np.sin(a)*.17,2.62+np.cos(a)*.17,z(2.62)+.05),.007,.007,'chest','b08e4a','steel',5,**GOLD)
    for s,q in(('L',1),('R',-1)): # shoulders like the roof of a cathedral
        for L_,w,up,fw,h_,z_ in((1.12,.36,-.06,.02,3.36,.00),(1.02,.33,-.30,.34,3.26,.14),(.98,.34,-.28,-.42,3.26,-.12),(.84,.30,-.75,.26,3.10,.14),(.62,.24,.50,-.05,3.36,-.06),(.80,.28,-.85,-.30,3.10,-.10)): leaf(T,(q*.20,h_,z_),(q*1.,up,fw),(q*.25,1.,.12),L_,w,'chest' if L_>.6 else 'ua'+s,lift=.07)
        for k in range(3): leaf(T,(q*(.10+.13*k),3.28-.06*k,.18),(q*.35,-1.,.20),(0,.25,1.),.42-.05*k,.13,'chest','2e2e38',.03)
        a,b,c=np.array([q*.62,3.18,0]),np.array([q*1.12,2.72,.10]),np.array([q*1.62,2.62,.42])
        for u_,v_,bn,r0,r1 in((a-np.array([q*.16,-.04,0]),b,'ua'+s,.20,.185),(b,c,'fa'+s,.185,.27)): # the sleeve, wide at the wrist
            d=un(v_-u_); L_=np.linalg.norm(v_-u_); T.lathe([(r0+(r1-r0)*t+.014*np.sin(t*17+q),L_*t) for t in np.linspace(0,1.02,9)],u_,bn,'24242c','linen',18,arc(np.array([0,1.,0]),d),rough=.8)
        T.blob(b,(.195,.195,.195),'fa'+s,'24242c','linen',None,14,rough=.8)
        for t,r in((.35,.215),(.62,.215),(.90,.205)): d=un(c-b); T.lathe([(r*.85,-.10),(r*1.08,-.04),(r*1.10,.03),(r*.9,.08)],b+(c-b)*t,'fa'+s,'34343e','steel',18,arc(np.array([0,1.,0]),d),**STEEL); hoop(T,b+(c-b)*(t+.03),d,r*1.10,.010,'9a7c42','fa'+s,24,**GOLD)
        for k in range(12): # cloth hanging from the wrist
            p=b+(c-b)*g.uniform(.05,1.); l=g.uniform(.5,1.15); _rib(T,p+[0,-.14,0],[[0,0,0],[q*.03,-l*.35,-.03],[q*.10,-l*.7,-.10],[q*.22,-l,-.20]],(g.uniform(.06,.11)*np.linspace(1,.15,26))[:,None],'fa'+s,['1a1a21','24242c','2a2a33'][k%3],'linen',rough=.85)
        hand(T,s,c)
    for k in range(34): # the hem goes away into ash
        a=g.uniform(-2.7,2.7)+(3.14 if k%3 else 0); r=g.uniform(1.2,2.2); p=np.array([np.sin(a)*r*1.1,g.uniform(.25,.95),np.cos(a)*r*.7-.25]); o=np.array([np.sin(a),0,np.cos(a)*.7]); l=g.uniform(.6,1.7); _rib(T,p,[[0,0,0],list(o*l*.35+[0,-.12,0]),list(o*l*.7+[0,-.10+g.uniform(-.1,.12),0]),list(o*l+[0,g.uniform(-.2,.35),0])],(g.uniform(.05,.15)*np.linspace(1,.08,26))[:,None],'tip' if abs(o[0])<.6 else ('ckL' if o[0]>0 else 'ckR'),['1a1a21','24242c','3a3636','2a2a33'][k%4],'linen',rough=.9)
    # neck, and the mask
    T.lathe([(.20,-.24),(.150,-.12),(.125,.0),(.130,.12),(.15,.20)],(0,3.42,.0),'head','1c1c22','leather',20,rough=.6); [T.rod((np.sin(a)*.20,3.20,np.cos(a)*.17),(np.sin(a+.5)*.13,3.60,np.cos(a+.5)*.12),.020,.012,'head','34343e','steel',6,**STEEL) for a in np.arange(12)*.5236]
    c=np.array([0,3.90,.06]); n=30; u=np.linspace(0,np.pi,20); a=np.linspace(0,2*np.pi,n+1); R_=lambda q:np.stack([np.sin(u)[:,None]*np.sin(a)*(.232*(1-.20*np.clip(np.cos(u+np.pi)*1.,0,1)[:,None])),np.cos(u)[:,None]*np.ones(n+1)*.345,np.sin(u)[:,None]*np.cos(a)*.250],2)
    V=R_(0).reshape(-1,3); V[:,2]+=.035*np.exp(-(V[:,0]/.05)**2)*(V[:,2]>0); F=[]; [F.extend([[i*(n+1)+j,(i+1)*(n+1)+j,i*(n+1)+j+1],[i*(n+1)+j+1,(i+1)*(n+1)+j,(i+1)*(n+1)+j+1]]) for i in range(19) for j in range(n)]; F=np.array(F); N=normals(V,F)
    if (N*V).sum()<0: F=F[:,::-1]; N=-N
    C=hexc('d2ccc4')*(1+.05*np.sin(V[:,1:2]*60)*np.sin(V[:,0:1]*45))*np.clip(1.02-.30*np.clip(-V[:,1:2]/.35,0,1),0,1); C=np.where((abs(V[:,0:1])<.022)&(V[:,2:3]>0),hexc('8a7040'),C); T.add(V+c,F,wts(T,{'head':np.ones(len(V))}),C,'steel',N=N,rough=.30,metal=.55)
    e=np.linspace(-1.32,1.40,16); [T.rod(c+[0,np.sin(p)*.345,np.cos(p)*.250+.036],c+[0,np.sin(q)*.345,np.cos(q)*.250+.036],.0105,.0105,'head','ffd070','steel',6,glow=1.,rough=.4) for p,q in zip(e[:-1],e[1:])]
    for s in(-1,1): leaf(T,(s*.10,3.52,-.12),(s*.42,1.,-.18),(0,.2,-1.),.40,.13,'head','2e2e38',.03)
    T.eye=np.array([[0,4.25,0]]); return T
def rosewin(): # a broken rose window that flies: stone, gold in the cracks. Centre at 0, two metres wide, and a long torn wing towards +x
    T=Thing([['g',None,[0,0,0]]]); g=np.random.default_rng(8); st=['6e6c74','62606a','7a7880','56545e']
    def slab(P,z=.10,c=None): # a flat piece of stone from its outline
        P=np.array(P,float); m=len(P); q=P.mean(0); V=np.r_[np.c_[P,np.full(m,z)],np.c_[P,np.full(m,-z)],[[*q,z*1.25],[*q,-z*1.25]]]; F=[]; [F.extend([[i,(i+1)%m,2*m],[(i+1)%m+m,i+m,2*m+1],[i+m,(i+1)%m+m,i],[(i+1)%m+m,(i+1)%m,i]]) for i in range(m)]; F=np.array(F); V=V[F.ravel()]; F=np.arange(len(V)).reshape(-1,3); N=normals(V,F); o=(N*(V-np.r_[q,0])).sum(1).reshape(-1,3).mean(1)<0; F[o]=F[o][:,::-1]; T.add(V,F,np.ones((len(V),1)),c or st[g.integers(4)],'bone',rough=.9)
    n=26
    for i in range(n): # the frame: outside torn, inside round
        a,b=i/n*6.283,(i+1)/n*6.283-.012; f=lambda t:1.36+.10*np.sin(t*7)+.9*np.clip(np.cos(t),0,1)**2.2+.5*np.clip(np.cos(t-2.6),0,1)**6; r0,r1=f(a)*g.uniform(.95,1.05),f(b)*g.uniform(.95,1.05); slab([[np.cos(a),np.sin(a)],[np.cos(a)*r0,np.sin(a)*r0*.86],[np.cos(b)*r1,np.sin(b)*r1*.86],[np.cos(b),np.sin(b)]],g.uniform(.09,.15))
    for r,w,c in((1.,.045,'8a8890'),(.93,.018,'c89a48'),(.30,.035,'8a8890'),(.24,.014,'c89a48')): hoop(T,(0,0,0),(0,0,1.),r,w,c,'g',44,**(GOLD if c[0]=='c' else dict(rough=.8,metal=0)))
    for k in range(8):
        a=k*.7854
        if k==5: continue
        p=np.array([np.cos(a),np.sin(a),0]); s_=np.array([-np.sin(a),np.cos(a),0]); T.rod(p*.30,p*.98,.032,.040,'g','7a7880','bone',6,rough=.9); T.rod(p*.30+[0,0,.03],p*.98+[0,0,.03],.010,.010,'g','ffc050','steel',5,glow=.5,rough=.4); m=p*0+np.array([np.cos(a+.3927),np.sin(a+.3927),0])*.70; k!=4 and hoop(T,m,(0,0,1.),.20,.022,'8a8890','g',22,rough=.8,metal=0); k!=4 and hoop(T,m+[0,0,.02],(0,0,1.),.175,.008,'c89a48','g',22,**GOLD)
    for i in range(16): a=g.uniform(0,6.28); r=g.uniform(1.05,1.25+.9*np.clip(np.cos(a),0,1)); p=np.array([np.cos(a)*r,np.sin(a)*r*.86,.15]); d=np.array([np.cos(a+g.uniform(-1,1)),np.sin(a+g.uniform(-1,1)),0]); T.rod(p,p+d*g.uniform(.12,.35),.010,.004,'g','ffb040','steel',5,glow=.8,rough=.4) # gold runs in the cracks
    for i in range(9): a=-1.57+g.uniform(-.9,.9); r=1.22; p=np.array([np.cos(a)*r,np.sin(a)*r*.86,.0]); T.rod(p,p-[0,g.uniform(.15,.5),0],.018,.002,'g','ffc050','steel',5,glow=.7,rough=.4) # and drips
    T.eye=np.array([[0,1.,0]]); return T
def witness(): # the Echo: an old woman in a hood, made of what light remembers of her
    from fcast import FEM,dress,RI,boots,rags,bracer
    p=Person('female',old=.92,fat=-.3,muscle=-.3,curl=(.5,.6),shape={**FEM}); p.face('old_caucasian_female','grey',4,'cfcac0','short01','d8d4ca',tone=(.80,.80,.84),lash=0); dress(p,'b8b4ae','linen','a09c98','8a8682',tail=.0,belt=None)
    p.skirt(1.03,.02,.17,.036,14,.020,.05,0,None,'8e8c8c','linen',rows=20,seed=6); p.skirt(1.03,.30,.15,.060,11,.016,.08,0,None,'9c9a98','linen',rows=14,seed=8); p.mantle(1.10,'96948f','linen',.20,.040,.028); p.mantle(1.30,'a6a49e','linen',.10,.034,.026); p.hood('a6a49e','linen',.040)
    for S in 'LR': bracer(p,S,'96948f','linen',.0,.94,.030)
    g=np.random.default_rng(5)
    for k in range(46): a=g.uniform(-3.1,3.1); y=[1.10,.30,.06,1.30][k%4]+g.uniform(-.02,.02); r=p.hullr(min(max(y,.35),1.36))[int((a%6.283)/6.283*72)%72]+[.09,.22,.26,.06][k%4]; q=np.array([np.sin(a)*r,y,np.cos(a)*r]); p.blob(q,(.008,.012,.008),'chest' if y>1.04 else 'hips','ffd890','steel',None,6,glow=1.,rough=.4)
    p.S[:]=[q for q in p.S if len(q['K'])]; return p
if __name__=='__main__':
    for n in sys.argv[1:]: t=globals()[n](); t.save(n,OUT); print(n,sum(len(q['F']) for q in t.S))
