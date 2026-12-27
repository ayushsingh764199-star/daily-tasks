import sys; from folk import *; import human as Hm
rng=np.random.default_rng(7)
def grip(p,S='R'): m=p.dom[:NV]==RI['ha'+S]; return p.V[:NV][m].mean(0)
def oldpart(name,mask,p,off=(0,0,0),bone='head',scale=1.,lay='steel',tol=.7,col=None):
    """The helm and other approved pieces, taken from the earlier sculpts."""
    f=open(f'/home/claude/game/play/m/{name}.bin','rb').read(); n,ni,big=np.frombuffer(f,'<u4',3,4); lo=np.frombuffer(f,'<f4',3,16); sz=np.frombuffer(f,'<f4',1,28)[0]; o=32
    q=np.frombuffer(f,'<u2',n*4,o).reshape(-1,4)[:,:3]/65535.*sz+lo; o+=n*8; N=np.frombuffer(f,'i1',n*4,o).reshape(-1,4)[:,:3]/127.; o+=n*4; C=np.frombuffer(f,'u1',n*4,o).reshape(-1,4)/255.; o+=n*4; K=np.frombuffer(f,'u1',n*4,o).reshape(-1,4)/255.; o+=n*4; bi=np.frombuffer(f,'u1',n*4,o).reshape(-1,4); o+=n*4; bw=np.frombuffer(f,'u1',n*4,o).reshape(-1,4)/255.; o+=n*4; I=np.frombuffer(f,'<u4' if big else '<u2',ni,o).reshape(-1,3).astype(int)
    m=mask(q,bi[np.arange(n),bw.argmax(1)],K,C); t=I[m[I].all(1)]; u,iv=np.unique(t,return_inverse=True); return q[u]*scale+np.asarray(off),iv.reshape(-1,3),N[u],C[u],K[u],bi[u],bw[u]
def helm(p):
    c=p.eye[0]; V,F,N,C,K,_,_=oldpart('kael',lambda q,b,K,C:(b==2)&(q[:,1]>1.50),p); d=np.array([0,p.eye[0,1]-1.66,.0]); col=C[:,:3].copy(); g=(col[:,0]>col[:,2]*1.35)&(K[:,1]>.35)&(K[:,2]<.24); col[g]=hexc('4a4a50'); W=np.zeros((len(V),len(R))); W[:,RI['head']]=1
    c_=V.mean(0)*[0,1,1]; e=p.add((V-c_)*1.07+c_+d,F,W,np.clip(col*1.15,0,1),'steel',.45,.9,N=un(N)); e['K']=np.c_[K[:,0],K[:,1],K[:,2],np.zeros(len(K))]; return e
def bracer(p,S,col,lay,a=.35,b=.92,off=.022,bone='fa',**k):
    c={'fa':'ha','sh':'ft','ua':'fa','th':'sh'}[bone]; A=p.j[bone+S]; B=p.j[c+S]; d=B-A; L=d@d; p.shell(lambda V,D:(D==RI[bone+S])&(((V-A)@d/L)>a)&(((V-A)@d/L)<b),off,6,col,lay,**k)
def pauldron(p,S,col='4b4d54',lay='steel',r=(.105,.075,.115),n=3,off=.0,**k):
    q=1 if S=='L' else -1; c=p.j['ua'+S]+[q*.022,.012,0]; k={**dict(rough=.42,metal=1),**k}
    for i in range(n): Rm=axr(np.array([0,0,1.]),-q*(.25+.34*i)); p.blob(c+[q*(.012*i+off),-.045*i,0],np.array(r)*(1-.05*i),[('ua'+S,.75),('chest',.25)] if i<2 else 'ua'+S,col,lay,Rm,20,2.4,**k)
def cuirass(p,col='4b4d54',lay='steel',y0=1.02,off=.030,**k):
    k={**dict(rough=.42,metal=1),**k}; nk=p.j['head'][1]; p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>y0)&(V[:,1]<nk-.05)&(abs(V[:,0])<.185),off,6,col,lay,hang=1,**k)
def tassets(p,col='4b4d54',yb=.74,lay='steel',**k):
    k={**dict(rough=.45,metal=1),**k}
    for a0 in(-1.05,-.05,2.1,-2.95): p.skirt(1.01,yb,.045,.040,3,.006,0,0,(a0,a0+1.0),col,lay,rows=7,**k)
def fur(p,col='4a4038',yb=1.27,**k): p.mantle(yb,col,'fur',.07,.035,.035,**k)
def rags(p,col,n=14,y0=(.9,1.3),L=(.25,.6),seed=2,lay='wool',R0=.17):
    g=np.random.default_rng(seed)
    for i in range(n):
        a=g.uniform(0,2*np.pi); y=g.uniform(*y0); r=np.interp(a,np.arange(73)/72*2*np.pi,np.r_[p.hullr(min(y,1.3)),p.hullr(min(y,1.3))[0]])+.03; l=g.uniform(*L); w=g.uniform(.03,.07); m=8; t=np.linspace(0,1,m); c=np.stack([np.sin(a)*(r+.05*t),y-l*t,np.cos(a)*(r+.05*t)],1); s_=np.array([np.cos(a),0,-np.sin(a)])*w/2; wd=(1-.7*t**3)[:,None]; V=np.r_[c-s_*wd+.01*np.sin(t*9+i)[:,None]*[1,0,1],c+s_*wd]; F=np.array([[q,q+1,q+1+m] for q in range(m-1)]+[[q,q+1+m,q+m] for q in range(m-1)]); W=p.legw(np.r_[t,t]*.8,V[:,0],1.); N=normals(V,F); p.add(np.r_[V,V],np.r_[F,F[:,::-1]+2*m],np.r_[W,W],col,lay,N=np.r_[N,-N])
def bell(T,c,s,bone,col='57503f'): T.lathe([(.01,.0),(.03,-.005),(.045,-.03),(.055,-.08),(.075,-.12),(.092,-.135),(.085,-.14),(.06,-.12),(.0,-.10)],(0,0,0),bone,col,'steel',14,rough=.55,metal=.9); q=T.S[-1]; q['V']=q['V']*s+np.asarray(c)
def chain(T,a,b,bone,r=.018,sag=.2,col='3a3a3e',n=None):
    a=np.asarray(a,float);b=np.asarray(b,float); L=np.linalg.norm(b-a)+sag*1.2; n=n or int(L/(r*2.6)); t=np.linspace(0,1,n); P=a+(b-a)*t[:,None]; P[:,1]-=sag*4*t*(1-t); D=np.gradient(P,axis=0); u=np.arange(8)/8*2*np.pi; v=np.arange(4)/4*2*np.pi; V=[];F=[];N=[]
    for i in range(n):
        d=D[i]/np.linalg.norm(D[i]); s_=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]); s_/=np.linalg.norm(s_); w=np.cross(d,s_); s_,w=(s_,w) if i%2 else (w,s_); o=len(V)*32
        ce=P[i]+(d*np.cos(u)[:,None]*1.5+s_*np.sin(u)[:,None])*r; ra=d*np.cos(u)[:,None]+s_*np.sin(u)[:,None]; q=(ce[:,None]+(ra[:,None]*np.cos(v)[None,:,None]+w[None,None]*np.sin(v)[None,:,None])*r*.33).reshape(-1,3); V.append(q); N.append((ra[:,None]*np.cos(v)[None,:,None]+w[None,None]*np.sin(v)[None,:,None]).reshape(-1,3))
        for x in range(8):
            for y in range(4): A=o+x*4+y; B=o+((x+1)%8)*4+y; C_=o+((x+1)%8)*4+(y+1)%4; E_=o+x*4+(y+1)%4; F+=[[A,B,C_],[A,C_,E_]]
    V=np.concatenate(V); N=np.concatenate(N); F=np.array(F); 
    if (normals(V,F)*N).sum()<0: F=F[:,::-1]
    W=np.zeros((len(V),len(T.R))); ks=bone if isinstance(bone,list) else [(bone,1.)]
    for b_,w_ in ks: W[:,T.RI[b_]]=w_
    T.add(V,F,W,col,'steel',.5,.9,N=N); return P
def branch(T,a,d,L,r,bone,col='4a4038',lay='bark',depth=2,seed=0,curl=(0,.5,0),n=7,kids=3,spread=.8,taper=.8,g=None,**k):
    """a gnarled branch, horn or root"""
    g=g or np.random.default_rng(seed); a=np.asarray(a,float); d=un(np.asarray(d,float)); t=np.linspace(0,1,n); P=[a]; D=[d]
    for i in range(1,n): d=un(d+np.asarray(curl)/n+g.normal(0,.10,3)); P.append(P[-1]+d*L/(n-1)); D.append(d)
    P=np.array(P); m=8; V=[];F=[]
    for i in range(n):
        d=D[i]; s_=un(np.cross(d,[.3,1,.2])); w=np.cross(d,s_); rr=r*(1-taper*t[i])*(1+.12*np.sin(i*2.3+seed)); x=np.arange(m)/m*2*np.pi; V.append(P[i]+rr*(s_*np.cos(x)[:,None]+w*np.sin(x)[:,None])*(1+.10*np.sin(x*3+i))[:,None])
    V=np.concatenate(V)
    for i in range(n-1):
        for q in range(m): z=(q+1)%m; F+=[[i*m+q,(i+1)*m+q,(i+1)*m+z],[i*m+q,(i+1)*m+z,i*m+z]]
    F=np.array(F+[[(n-1)*m+q,(n-1)*m+(q+2)%m,(n-1)*m+(q+1)%m] for q in range(0,m,2)]); N=normals(V,F); out=V-np.repeat(P,m,0)
    if (N*out).sum()<0: F=F[:,::-1]
    W=np.zeros((len(V),len(T.R))); ks=bone if isinstance(bone,list) else [(bone,1.)]
    for b_,w_ in ks: W[:,T.RI[b_]]=w_
    T.add(V,F,W,col,lay,.9,**k)
    if depth>1:
        for c in range(kids): i=int(g.integers(n//3,n-1)); branch(T,P[i],un(D[i]+g.normal(0,spread,3)+np.array([0,.35,0])),L*g.uniform(.3,.55),r*(1-taper*t[i])*.75,bone,col,lay,depth-1,seed+c+1,curl,max(4,n-2),max(1,kids-1),spread,.92,g,**k)
class Thing(Person):
    def __init__(s,bones): s.S=[]; s.R=[b[0] for b in bones]; s.RI={b[0]:i for i,b in enumerate(bones)}; s.RP=[b[1] for b in bones]; s.j={b[0]:np.array(b[2],float) for b in bones}; s.eye=np.array([[0,1.6,.1]]); s.sup={}
def sword(T,o,bone,L=1.0,w=.05,col='8d9299',gold='6a5840',grip_=.10,d=(0,-.28,.96),glow=0,rust=0,big=1.):
    d=un(np.array(d)); s_=np.array([1.,0,0]); n_=np.cross(d,s_); o=np.asarray(o,float); prof=[(grip_,w*1.0),(grip_+L*.25,w*.95),(grip_+L*.7,w*.82),(grip_+L*.93,w*.6),(grip_+L,.002)]; V=[];F=[]
    for z,h in prof: c=o+d*z; th=.0085*big; V+=[c+n_*h/1,c+s_*th,c-n_*h/1,c-s_*th]
    for i in range(len(prof)-1):
        for q in range(4): z=(q+1)%4; F+=[[i*4+q,(i+1)*4+q,(i+1)*4+z],[i*4+q,(i+1)*4+z,i*4+z]]
    V=np.array(V);F=np.array(F); V=V[F.ravel()]; F=np.arange(len(V)).reshape(-1,3); N=normals(V,F); 
    if (N*(V-(o+d*((V-o)@d)[:,None]))).sum()<0: F=F[:,::-1]; N=-N
    W=np.zeros((len(V),len(T.R))); W[:,T.RI[bone]]=1; T.add(V,F,W,col,'steel',.32+.3*rust,1,glow,N=N)
    T.rod(o+d*(grip_-.012),o+d*(grip_+.018),.014,.014,bone,gold,'steel',rough=.5,metal=.9); a=o+d*grip_
    for q in(-1,1): T.rod(a,a+n_*q*.115*big+d*.02,.013*big,.010*big,bone,gold,'steel',rough=.5,metal=.9)
    T.rod(o-d*.10*big,o+d*grip_,.014,.015,bone,'2c211a','leather'); T.blob(o-d*.115*big,(.024*big,)*3,bone,gold,'steel',rough=.5,metal=.9)
def axe(T,o,bone,L=.62,s=1.,col='70757c'):
    d=un(np.array([0,-.28,.96])); n_=np.cross(d,[1.,0,0]); o=np.asarray(o,float); T.rod(o-d*.16,o+d*L,.016,.018,bone,'4a3422','bark'); c=o+d*(L-.09); q=-n_ if n_[1]>0 else n_; pts=np.array([[-.03,0],[-.05,.05],[-.10,.15],[-.02,.17],[.07,.16],[.12,.13],[.05,.05],[.03,0],[.02,-.05],[-.02,-.05]])*s
    P=c+pts[:,:1]*d+pts[:,1:]*q; th=np.where(abs(pts[:,1:]-.15*s)<.03*s,.001,.016*s); x=np.array([1.,0,0]); V=np.r_[P+x*th,P-x*th,[c+x*.016*s],[c-x*.016*s]]; n=len(P); F=[]
    for i in range(n): z=(i+1)%n; F+=[[2*n,i,z],[2*n+1,n+z,n+i],[i,n+i,n+z],[i,n+z,z]]
    V=V[np.array(F).ravel()]; F=np.arange(len(V)).reshape(-1,3); N=normals(V,F); m=(N*(V-c)).sum(1)<0; m=m.reshape(-1,3).any(1)
    F=np.where(m[:,None],F[:,::-1],F); W=np.zeros((len(V),len(T.R))); W[:,T.RI[bone]]=1; T.add(V,F,W,col,'steel',.4,1)
def who2(n):
    fist=(.55,1.15)
    if n.startswith('kael'):
        t=int(n[-1]); p=Person(muscle=.5,curl=(.9,1.15)); p.face('young_caucasian_male','brown',1,'2a201a',None); p.S=[q for q in p.S if not q.get('fine')]
        for q in p.S: q['F']=q['F'][(q['V'][q['F']][:,:,1]<p.eye[0,1]-.165).all(1)]
        p.S=[q for q in p.S if len(q['F'])]
        # only the hands and throat show: the helm never comes off
        dress(p,['6b6152','2b2a2d','232327'][t],'linen' if t<1 else 'wool',['3b352e','2a2826','232226'][t],['4a3a2b','2f241c','26211e'][t],tail=[.70,.60,.62][t],tailc=['6b6152','2b2a2d','232327'][t],belt='30221a'); helm(p)
        nk=p.j['head'][1]; p.mantle(1.36,['5a5044','33312f','2c2a2d'][t],'wool',.02,.02,.02)
        if t==0:
            for S in 'LR': bracer(p,S,'8a7f6c','linen',.35,.9,.028,noise=.004)
            p.skirt(1.0,.60,.05,.046,3,.008,.05,0,(-.42,.42),'4a2224','wool',bone=.9,seed=4); p.cloak(.82,1.7,'34322f','wool',.16,seed=3)
        if t>0:
            p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>1.0)&(V[:,1]<nk-.02),.020,5,'5a5d63','mail',hang=1,rough=.5,metal=.8); p.skirt(1.0,.70,.05,.026,6,.008,.0,0,None,'5a5d63','mail',rough=.5,metal=.8)
            p.skirt(1.24,1.0,.0,.040,2,.002,0,0,(-.42,.42),'4a1d21','wool',bone=0); p.S[-1]['V']+=[0,0,[0,.012,.030][t]]; p.skirt(1.0,.44,.055,[0,.058,.076][t],3,.010,.05,0,(-.46,.46),'4a1d21','wool',bone=.9,seed=4); p.lathe([(0,.006),(.040,.006),(.048,0),(.040,-.004),(0,-.004)],(0,1.16,p.hullr(1.16)[0]+[0,.066,.084][t]),'chest','7a6644','steel',20,arc(np.array([0,1.,0]),np.array([0,0,1.])),rough=.4,metal=.9)
            for S in 'LR': bracer(p,S,'3a2a20','leather',.25,.94,.032); bracer(p,S,'33251c','leather',.1,.75,.034,'sh')
            p.cloak([0,.42,.30][t],[0,2.1,2.3][t],'2c2a2d','wool',.14,seed=5)
        if t==1: pauldron(p,'R','3b2c22','leather',metal=0,rough=.6)
        if t==2:
            cuirass(p,'3f4147',off=.034); tassets(p,'3f4147')
            for S in 'LR': pauldron(p,S,'44464d',r=(.115,.082,.125)); bracer(p,S,'3f4147','steel',.12,.96,.036,rough=.42,metal=1); bracer(p,S,'3f4147','steel',.06,.80,.040,'sh',rough=.42,metal=1); p.blob(p.j['sh'+S]+[0,0,.05],(.058,.062,.040),'sh'+S,'4a4c53','steel',rough=.4,metal=1); p.blob(p.j['fa'+S]+[0,0,-.03],(.052,.05,.045),'fa'+S,'4a4c53','steel',rough=.4,metal=1)
            fur(p,'2e2b2b',1.30); 0
    elif n.startswith('raider'):
        t=n[-1]; p=Person(muscle=.7,fat=-.2,old=.2,curl=fist,shape={'nose/nose-hump-incr':.5,'head/head-square':.4,'eyebrows/eyebrows-angle-down':.8}); sk=['middleage_caucasian_male','young_caucasian_male'][t=='2']
        p.face(sk,'brown',{'r':6,'2':3,'3':8}[t],'1c1612',{'r':None,'2':'short01','3':None}[t],'1b1511',tone=(.86,.82,.78),cap=True); dress(p,{'r':'4a3f33','2':'3b4038','3':'51382c'}[t],'linen','2d2a27','221a15',tail=.70,sl=1. if t!='3' else -.4)
        p.shell(lambda V,d:(np.isin(d,[RI['chest'],RI['hips']]))&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.05)&(abs(V[:,0])<.17),.026,6,{'r':'3a291e','2':'2f2722','3':'443022'}[t],'leather',hang=1,rough=.6)
        for S in 'LR': bracer(p,S,'33241b','leather',.25,.95,.031); bracer(p,S,'38291f','leather',.1,.6,.033,'sh')
        pauldron(p,'R','5a5550','steel',rough=.62,metal=.8); p.blob(p.j['uaR']+[-.06,.09,0],(.012,.045,.012),'uaR','6a655c','bone')
        if t in 'r3': p.hood({'r':'2f2b28','3':'3a2e25'}[t],'wool',.02)
        if t!='2': e=p.eye[0]; p.shell(lambda V,d:(d==RI['head'])&(V[:,1]<e[1]-.030)&(V[:,1]>e[1]-.16)&(V[:,2]>e[2]-.12),.006,3,{'r':'4a2420','3':'26282b'}[t],'linen')
        else: p.beard('15110e',.014,.01)
        fur(p,{'r':'3a3129','2':'52483c','3':'2b2623'}[t],1.30); p.cloak(.62,1.6,{'r':'3a2522','2':'2b2d29','3':'35302a'}[t],'wool',.22,seed=ord(t)); rags(p,'3a2d26',7,(.85,1.0),(.2,.4),ord(t))
        (sword(p,grip(p),'haR',.72,.034,'777a7d','4a3f33') if t=='2' else axe(p,grip(p),'haR'))
    elif n=='revenant':
        p=Person(old=.9,fat=-1,muscle=-.6,curl=(.35,1.15),shape={'*cheek/cheek-inner-incr':1,'*cheek/cheek-volume-decr':1,'*eyes/eye-push1-in':.8,'mouth/mouth-scale-vert-incr':.6,'nose/nose-scale-depth-decr':1,'nose/nose-volume-decr':.8}); p.face('old_caucasian_male','grey',0,'000000',None,tone=(.60,.62,.60),arms=True)
        for e in p.eye: p.blob(e+[0,0,.006],(.013,.010,.010),'head','7dffb0',glow=.62,rough=1)
        dress(p,'2b2e2b','linen','232523','1d1a17',sl=-.6,tail=.55,belt='2a231d'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL']])&(V[:,1]>1.0)&(V[:,1]<p.j['head'][1]-.03),.020,5,'4c4338','mail',hang=.8,rough=.7,metal=.7,noise=.003); cuirass(p,'4b4338',y0=1.10,rough=.68,metal=.75); pauldron(p,'L','4b4338',rough=.7,metal=.75); rags(p,'2a2d2c',16,(.8,1.25),(.3,.7),5); p.cloak(.45,2.0,'232728','wool',.35,seed=8)
        for S in 'LR': bracer(p,S,'473f35','steel',.45,.92,.022,rough=.7,metal=.7); bracer(p,S,'473f35','steel',.1,.7,.034,'sh',rough=.7,metal=.7)
        for i in range(9): a=rng.uniform(-2.6,2.6); branch(p,[np.sin(a)*.13,rng.uniform(1.1,1.42),np.cos(a)*.10],[np.sin(a),.7,np.cos(a)],rng.uniform(.16,.34),.014,'chest','3a3026',depth=2,seed=i,kids=2)
        for i in range(4): branch(p,p.eye[0]*[0,1,0]+[rng.uniform(-.07,.07),.10,-.02],[rng.uniform(-.8,.8),1,-.4],.17,.010,'head','3a3026',depth=2,seed=20+i,kids=2)
        sword(p,grip(p),'haR',.92,.045,'6a645c','43392d',rust=1)
    elif n in('z1','z2','z3','z4'):
        k=int(n[1]); p=Person(old=[.7,.4,.5,.9][k-1],fat=[-.7,-1,1.1,-.8][k-1],muscle=[-.5,-.3,.6,.4][k-1],curl=(.3,.35),shape={'*cheek/cheek-inner-incr':1,'*cheek/cheek-volume-decr':1 if k!=3 else 0,'*eyes/eye-push1-in':.7,'mouth/mouth-scale-vert-incr':[.6,1,.8,.5][k-1],'nose/nose-volume-decr':.7})
        p.face(['middleage_caucasian_male','young_caucasian_male','middleage_caucasian_male','old_caucasian_male'][k-1],'grey',0,'000000',[None,'short01',None,None][k-1],'1a1714',tone=[(.44,.58,.44),(.46,.52,.52),(.50,.58,.38),(.34,.36,.48)][k-1],arms=True)
        g_=cv2.GaussianBlur(np.random.default_rng(k).normal(size=(1024,1024)).astype('f4'),(0,0),9); g_/=g_.std(); g2=cv2.GaussianBlur(np.random.default_rng(k+9).normal(size=(1024,1024)).astype('f4'),(0,0),3); g2/=g2.std(); a=p.atlas[...,:3].astype('f4'); eye=np.zeros((1024,1024),bool); eye[860:,790:]=True
        m=np.clip((g_-.6)*1.3,0,1)[...,None]*.8; m2=np.clip((g_+g2*.6-1.9)*2,0,1)[...,None]*.8; b=a*(1-m)+a*np.array([.45,.55,.50])*m; b=b*(1-m2)+np.array([14,13,34],'f4')*m2; b[eye]=a[eye]; p.atlas[...,:3]=np.clip(b,0,255).astype(np.uint8)
        for e in p.eye: p.blob(e+[0,0,.007],(.0125,.0095,.009),'head',['d8e08a','ffb050','c8f070','c07aff'][k-1],glow=[.30,.42,.34,.66][k-1],rough=1)
        dress(p,['5a5140','3d3f42','56463a','26232e'][k-1],'linen',['37342c','2c2d30','2f2a26','1d1b24'][k-1],['2a231c','1f1c1a','2a211a','17151b'][k-1],sl=[-.5,-.65,-.7,-.4][k-1],tail=[.25,.10,.18,.6][k-1],belt=[None,'2a231d','3a2a1e','2a2430'][k-1]); rags(p,['4a4335','34363a','4a3b30','211e2a'][k-1],[12,9,12,20][k-1],(.75,1.28),(.2,.5),k+3)
        for i in range([5,4,7,3][k-1]): t_=rng.uniform(-1.4,1.4); y_=rng.uniform(1.02,1.36); r_=np.interp(t_%(2*np.pi),np.arange(72)/72*2*np.pi,p.hullr(min(y_,1.3))); p.blob([np.sin(t_)*(r_+.012),y_,np.cos(t_)*(r_+.012)],(.030,.022,.012),'chest','3a0f0d','leather',rough=.35)
        if k==1: p.cloak(.62,1.2,'433c30','linen',.4,seed=4)
        if k==2:
            for S in 'LR': bracer(p,S,'5a5246','linen',.3,.9,.024)
        if k==3:
            p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.98)&(V[:,1]<1.30)&(V[:,2]>.02),.020,5,'3a2a1f','leather',hang=1,rough=.7); chain(p,[-.17,1.34,.10],[.17,1.02,.16],[('chest',1.)],.016,.10,'4a453e')
            for S in 'LR': p.blob(p.j['ua'+S]+[0,.02,-.03],(.10,.085,.10),[('ua'+S,.5),('chest',.5)],'3e4232','leather',rough=.8)
        if k==4:
            p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaR']])&(V[:,1]>1.0)&(V[:,1]<p.j['head'][1]-.03),.020,5,'34323c','mail',hang=.8,rough=.7,metal=.7,noise=.003); pauldron(p,'L','3a3844',rough=.6,metal=.8,r=(.12,.09,.13)); tassets(p,'3a3844'); p.cloak(.35,2.3,'1e1a28','wool',.35,seed=11); p.hood('1b1824','wool',.03); p.mantle(1.27,'1b1824','wool',.05,.02,.02)
            chain(p,[-.18,1.36,.08],[.16,1.05,.17],[('chest',1.)],.018,.14,'4a4654'); chain(p,[.19,1.36,.08],[-.14,.98,.17],[('chest',1.)],.018,.16,'4a4654')
            for i in range(7): a_=-2.2+i*.72; p.blob([np.sin(a_)*.16,1.38+.02*(i%2),np.cos(a_)*.12-.02],(.013,.06,.013),'chest','9a6aff',glow=.5,rough=1)
            for S in 'LR': bracer(p,S,'3a3844','steel',.3,.94,.028,rough=.6,metal=.8); bracer(p,S,'3a3844','steel',.1,.75,.036,'sh',rough=.6,metal=.8)
    elif n=='wisp':
        p=Person('female',old=.6,fat=-1,curl=(.25,.25)); p.face('old_caucasian_female','grey',0,'000000',None,tone=(.45,.60,.68)); p.S=[q for q in p.S if q['V'][:,1].max()<1.6]
        dress(p,'33424c','linen','20282e','1b2126',tail=.20,belt=None); p.S=[q for q in p.S if not (q['V'][:,1].max()<.5)]; p.hood('2c3a44','wool',.045); p.mantle(1.18,'2c3a44','wool',.16,.02,.02); p.cloak(.10,3.4,'2a3740','wool',.45,flare=.24); rags(p,'45606e',22,(.5,1.25),(.4,.8),9,'linen')
        p.blob(p.eye[0]*[0,1,1]+[0,-.02,-.03],(.075,.10,.06),'head','05080a','wool',rough=1)
        for e in p.eye: p.blob(e+[0,-.01,.030],(.013,.009,.008),'head','8ae8ff',glow=.62,rough=1)
    elif n=='garrick':
        p=Person(muscle=1,old=.35,curl=fist,shape={'head/head-square':.8,'chin/chin-width-incr':.7,'nose/nose-hump-incr':.7,'eyebrows/eyebrows-angle-down':.9,'*eyes/eye-bag-incr':.6}); p.face('middleage_caucasian_male','greyblue' if os.path.exists(DIR+'textures/eyes_greyblue.png') else 'grey',9,'3a2e26','short03' if 0 else 'short02','4a4038',tone=(.90,.84,.80)); p.beard('3a3029',.013,.008)
        e=p.eye[1]; # the scar across his right eye
        dress(p,'2c3440','wool','2b2927','241c17',tail=.60); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>1.0)&(V[:,1]<p.j['head'][1]-.03),.020,5,'55585c','mail',hang=1,rough=.55,metal=.8); p.skirt(1.0,.68,.05,.026,6,.008,.0,0,None,'55585c','mail',rough=.5,metal=.8); cuirass(p,'5a5852',off=.036,rough=.5); tassets(p,'5a5852')
        for S in 'LR': pauldron(p,S,'5a5852',r=(.125,.09,.13),rough=.5); bracer(p,S,'55534e','steel',.15,.95,.036,rough=.5,metal=1); bracer(p,S,'55534e','steel',.06,.8,.040,'sh',rough=.5,metal=1); [p.blob(p.j['ua'+S]+[(1 if S=='L' else -1)*(.03+.05*i),.10-.03*i,0],(.012,.05-.008*i,.012),'ua'+S,'6a655c','bone') for i in range(3)]
        p.skirt(1.0,.40,.055,.072,3,.010,.09,0,(-.5,.5),'29323f','wool',bone=.9,seed=3); fur(p,'4d4438',1.24); p.cloak(.22,2.4,'29323f','wool',.26,seed=6); chain(p,[-.10,1.30,.16],[.10,1.30,.16],'chest',.010,.06); T=p; k=grip(p,'L'); sword(p,grip(p),'haR',1.18,.062,'8a8c8e','5b4c34',big=1.35)
        for i in range(3): p.rod([.16+.012*i,.99,.10],[.17+.015*i,.86,.12+.01*i],.005,.005,'hips','6a5a3a','steel',metal=.9,rough=.5) # the gate keys
    elif n=='orsa':
        p=Person('female',old=.55,fat=-.7,curl=(.3,1.15),shape={'*cheek/cheek-bones-incr':.8,'*cheek/cheek-inner-incr':.6,'eyebrows/eyebrows-angle-up':.8,'mouth/mouth-angles-down':.7}); p.face('middleage_caucasian_female','grey',4,'1a1818','long01','8f9296',tone=(.74,.78,.82)); dress(p,'1d1c21','wool','17171a','141316',tail=.03,belt='2a2420'); p.skirt(1.0,.02,.30,.03,12,.034,.10,0,None,'1d1c21','wool',rows=18,seed=6); rags(p,'2c2b31',14,(.7,1.2),(.4,.8),4,'linen')
        # mourning veil, thrown back over the head
        p.hood('17161a','linen',.0); p.cloak(.10,2.5,'17161a','linen',.30,seed=12,flare=.22); p.mantle(1.30,'17161a','linen',.06,.02,.008)
        r=p.ring(.98)
        for i in range(11): a=i/11*2*np.pi; c=np.array([np.sin(a)*(r[int(i/11*72)]+.045),.93-.05*(i%3),np.cos(a)*(r[int(i/11*72)]+.045)]); chain(p,[c[0],1.0,c[2]],c,'hips',.007,.0,n=4); bell(p,c,.42+.1*(i%2),'hips')
        for i in range(5): c=np.array([-.10+.05*i,1.25-.05*(2-abs(i-2)),p.hullr(1.25)[0]+.05]); bell(p,c,.35,'chest')
        g=grip(p); a=g+[0,.95,.10]; b=g+[0,-.80,-.06]; p.rod(b,a,.015,.018,'haR','2b241e','bark'); branch(p,a,[0,1,.4],.35,.017,'haR','2b241e',depth=2,seed=3,curl=(0,-1.6,1.6),kids=2); chain(p,a+[0,.20,.22],a+[0,.05,.24],'haR',.010,0,n=6); bell(p,a+[0,.05,.24],1.5,'haR','7a6640')
    elif n=='aldric':
        p=Person(muscle=1,curl=(.9,1.15)); p.face('old_caucasian_male','grey',0,'0',None,tone=(.45,.5,.45)); p.S=[]; dress(p,'262824','wool','20211e','191815',tail=.50,belt='2a251e'); st=dict(rough=.62,metal=.85); c='4e5148'
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>1.0)&(V[:,1]<p.j['head'][1]),.022,5,'43443e','mail',hang=1,rough=.7,metal=.7); cuirass(p,c,off=.042,**st); tassets(p,c,.68,**st)
        for S in 'LR': pauldron(p,S,c,r=(.145,.10,.15),n=4,**st); bracer(p,S,c,'steel',.05,.97,.034,**st); bracer(p,S,c,'steel',.05,.9,.034,'sh',**st); bracer(p,S,c,'steel',.3,.95,.032,'th',**st); p.blob(p.j['sh'+S]+[0,0,.055],(.070,.075,.05),'sh'+S,c,'steel',**st); p.blob(p.j['fa'+S]+[0,0,-.035],(.065,.062,.055),'fa'+S,c,'steel',**st); p.blob(p.j['ft'+S]*[1,0,1]+[0,.045,.06],(.062,.052,.15),'ft'+S,c,'steel',**st); p.shell(lambda V,d,S=S:(d==RI['ha'+S]),.010,3,'3b3d37','steel',**st)
        e=p.eye[0]; h=(0,e[1]-.01,.015); p.lathe([(.0,.170),(.05,.160),(.095,.115),(.112,.05),(.116,-.02),(.112,-.09),(.098,-.15),(.13,-.185),(.12,-.19)],h,'head',c,'steel',28,sq=(1,1.18),**st); p.blob((0,e[1]+.0,.145),(.088,.009,.012),'head','ffb060',glow=.62,rough=1); p.rod((0,e[1]+.15,.10),(0,e[1]-.15,.150),.010,.010,'head','3d3f38','steel',**st)
        g=np.random.default_rng(5)
        for i in range(16):
            y=g.uniform(.25,1.42); a=g.uniform(-3.1,3.1); b='chest' if y>1.08 else 'hips' if y>.9 else ('shL' if a>0 else 'shR'); r=.19 if y>.9 else .10; cx=0 if y>.9 else (.13 if a>0 else -.13); branch(p,[cx+np.sin(a)*r,y,np.cos(a)*r],[np.cos(a),.5,-np.sin(a)],g.uniform(.35,.6),.022,b,'3d3428',depth=2,seed=30+i,curl=(-np.sin(a)*2.2,.3,-np.cos(a)*2.2),kids=3,spread=.4)
        for q in(-1,1): branch(p,[q*.07,e[1]+.12,0],[q*.8,1,-.2],.42,.020,'head','3d3428',depth=3,seed=50+q,curl=(q*.2,.8,0),kids=3)
        branch(p,p.j['uaL']+[.05,.08,0],[.6,1,-.2],.40,.024,'uaL','3d3428',depth=2,seed=61,kids=3); p.cloak(.16,2.3,'2b3126','wool',.40,seed=15); p.mantle(1.26,'33382a','fur',.12,.05,.02); rags(p,'33382a',9,(.9,1.25),(.2,.5),7,'fur'); sword(p,grip(p),'haR',1.45,.075,'6f7168','4a4335',rust=1,big=1.6)
    return p
def morthael():
    rig=json.load(open('/home/claude/game/play/m/rigs.json'))['morthael']; T=Thing(rig); g=np.random.default_rng(11); n=len(T.R); RI2=T.RI
    def cloth(prof,wf,col,rag=0,seed=0,nn=120,amp=.05,sq=(1.,.72),lay='wool',gap=None,c=(0,0,0)):
        """one hanging layer of the shroud, torn at the hem; prof = (y, radius)"""
        g=np.random.default_rng(seed); a=np.arange(nn)/nn*2*np.pi; pr=np.array(prof); rows=len(pr)*3; t=np.linspace(0,1,rows); ys=np.interp(t,np.linspace(0,1,len(pr)),pr[:,0]); rs=np.interp(t,np.linspace(0,1,len(pr)),pr[:,1]); ph=g.random(4)*6; fo=np.sin(17*a+ph[0]+1.2*np.sin(3*a))+.6*np.sin(29*a+ph[1])+.5*np.sin(7*a+ph[2]); r=rs[:,None]*(1+.0*fo)+amp*np.clip(t*1.8,0,1)[:,None]*fo
        cut=g.random(nn); cut=np.convolve(np.r_[cut[-2:],cut,cut[:2]],[.1,.2,.4,.2,.1],'valid')**1.3; hem=(np.clip((t-.35)/.65,0,1)[:,None])*rag*(cut-.2); y=ys[:,None]+hem; r=r+.012*np.sin(61*a+9*t[:,None]+seed)+.014*np.sin(43*a-13*t[:,None])*np.sin(t[:,None]*23+a*5); V=np.stack([np.sin(a)[None]*r*sq[0]+c[0],y+c[1],np.cos(a)[None]*r*sq[1]+c[2]],2).reshape(-1,3); F=[]; slit=(g.random(nn)<.20)
        for i in range(rows-1):
            for q in range(nn):
                p=(q+1)%nn; tt=i/rows
                if tt>.45 and slit[q] and rag: continue
                if gap and gap(a[q],tt): continue
                F+=[[i*nn+q,(i+1)*nn+q,(i+1)*nn+p],[i*nn+q,(i+1)*nn+p,i*nn+p]]
        F=np.array(F); N=normals(V,F); m=len(V); W=wf(np.repeat(t,nn),V); co=hexc(col)[None]*(.75+.5*np.repeat(g.random(nn)[None],rows,0).reshape(-1,1)*.6)*(1.05-.35*np.repeat(t,nn)[:,None]); T.add(np.r_[V,V-N*.02],np.r_[F,F[:,::-1]+m],np.r_[W,W],np.r_[co,co],lay,.95,N=np.r_[N,-N],ao=np.r_[np.ones(m),np.full(m,.25)])
    def low(t,V):
        W=np.zeros((len(V),n)); k=np.clip((2.1-V[:,1])/1.0,0,1); c=np.clip((1.3-V[:,1])/.9,0,1)*k; W[:,RI2['chest']]=1-k; W[:,RI2['hips']]=k-c*.8; W[:,RI2['cp1']]=c*.45; W[:,RI2['cp2']]=c*.35; return W
    cloth([(3.18,.30),(3.08,.62),(2.75,.80),(2.2,.86),(1.6,.98),(.9,1.14),(.1,1.36)],low,'1d1f1f',.5,1); cloth([(3.24,.26),(3.14,.66),(2.80,.88),(2.3,.95),(1.7,1.08),(1.0,1.24)],low,'282a28',1.0,2,amp=.06); cloth([(3.28,.24),(3.20,.60),(3.02,.88),(2.7,.98),(2.2,1.02)],low,'36362f',1.1,3,amp=.05)
    # long pale strips down the front, like the picture
    for i in range(30):
        a=g.uniform(-1.35,1.35) if i<22 else g.uniform(1.6,4.6); L=g.uniform(1.2,2.5); y=g.uniform(2.5,3.0); w=g.uniform(.05,.15); m=16; t=np.linspace(0,1,m); r=np.interp(y-L*t,[0,.9,1.7,2.3,2.9,3.3],[1.42,1.30,1.14,1.02,.94,.55])+.05; c=np.stack([np.sin(a+.05*np.sin(t*5+i))*r,y-L*t,np.cos(a)*r*.74],1); s_=np.array([np.cos(a),0,-np.sin(a)])*w/2; wd=(1-.75*t**4*g.random())[:,None]; k=.5+.5*np.sin(t*(7+i%5)+i)[:,None]; V=np.r_[c-s_*wd+[0,0,.02]*k,c+[0,0,.03]*(1-k),c+s_*wd]; F=[]
        for q in range(m-1):
            for b in(0,m): F+=[[b+q,b+q+1,b+q+1+m],[b+q,b+q+1+m,b+q+m]]
        F=np.array(F); N=normals(V,F); tt=np.r_[t,t,t]; col=hexc(['68645a','504d46','43413b','767163'][i%4])[None]*(1.05-.55*tt[:,None]); T.add(np.r_[V,V],np.r_[F,F[:,::-1]+3*m],np.r_[low(tt,V),low(tt,V)],np.r_[col,col],'linen',.95,N=np.r_[N,-N],ao=np.r_[np.ones(3*m),np.full(3*m,.4)])
    # shoulders of dead fur and moss, sleeves that hang in tatters
    cloth([(3.42,.20),(3.34,.50),(3.16,.92),(2.92,1.05)],lambda t,V:low(t,V),'2f2c25',.75,9,amp=.05,lay='fur')
    from human import Person as PP
    H_=PP(old=1,fat=-1,muscle=-.5,curl=(.42,.30))
    for S,q in(('L',1),('R',-1)):
        A,B,C_=T.j['ua'+S],T.j['fa'+S],T.j['ha'+S]
        def sleeve(a,b,r0,r1,bone,col,rag,seed,nn=40,rows=14):
            g=np.random.default_rng(seed); d=un(b-a); L=np.linalg.norm(b-a); s_=un(np.cross(d,[0,0,1.])); w_=np.cross(d,s_); x=np.arange(nn)/nn*2*np.pi; t=np.linspace(-.12,1,rows); r=(r0+(r1-r0)*np.clip(t,0,1))[:,None]*(1+.10*np.sin(5*x+seed)+.07*np.sin(11*x))+.0; P=a+d*(t[:,None]*L); V=(P[:,None]+(s_*np.cos(x)[:,None]+w_*np.sin(x)[:,None])[None]*r[...,None]); dn=np.clip(-(V[...,1]-P[:,None,1])/.2,0,1); cut=np.convolve(np.r_[g.random(2),g.random(nn),g.random(2)],[.1,.2,.4,.2,.1],'valid'); V[...,1]-=dn*rag*(.3+cut)*np.clip(t[:,None]+.25,0,1.2); V=V.reshape(-1,3); F=[]
            for i in range(rows-1):
                for k in range(nn): z=(k+1)%nn; F+=[[i*nn+k,(i+1)*nn+k,(i+1)*nn+z],[i*nn+k,(i+1)*nn+z,i*nn+z]]
            F=np.array(F); N=normals(V,F)
            if (N*(V-np.repeat(P,nn,0))).sum()<0: F=F[:,::-1]; N=-N
            W=np.zeros((len(V),n)); tt=np.repeat(np.clip(t,0,1),nn); W[:,RI2[bone[0]]]=1
            if len(bone)>1: k=np.clip((tt-.75)/.5,0,.5); W[:,RI2[bone[0]]]=1-k; W[:,RI2[bone[1]]]=k
            m=len(V); T.add(np.r_[V,V-N*.02],np.r_[F,F[:,::-1]+m],np.r_[W,W],col,'wool',.95,N=np.r_[N,-N],ao=np.r_[np.ones(m),np.full(m,.3)])
        sleeve(A,B,.36,.27,['ua'+S,'fa'+S],'222421',.75,3+q); sleeve(A,B,.40,.33,['ua'+S,'fa'+S],'34342d',1.25,13+q); sleeve(B,B+(C_-B)*.80,.27,.20,['fa'+S],'2b2b27',1.1,23+q)
        # a real old hand, five times life size
        m=(H_.dom[:NV]==RI['ha'+S]); m2=m.copy(); d=H_.j['ha'+S]-H_.j['fa'+S]; m2|=(H_.dom[:NV]==RI['fa'+S])&(((H_.V[:NV]-H_.j['fa'+S])@d/(d@d))>.35); q_=Q[(Q<NV).all(1)]; q_=q_[m2[q_].all(1)]; u,iv=np.unique(q_,return_inverse=True); V=(H_.V[u]-H_.j['ha'+S]); sc=4.7; fr=un(d); al=V@fr; V=V+fr*(np.clip(al,0,None)*.42)[:,None]; Rm=arc(fr,un(C_-B)); V=V*sc@Rm.T+C_; F=tri(iv.reshape(-1,4)); N=H_.N[u]@Rm.T; W=np.zeros((len(V),n)); W[:,RI2['ha'+S]]=H_.W[u][:,RI['ha'+S]]; W[:,RI2['fa'+S]]=1-W[:,RI2['ha'+S]]
        # sink the flesh between the bones
        E=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]); A_=coo_matrix((np.ones(len(E)),(E[:,0],E[:,1])),(len(V),)*2).tocsr(); dg=np.maximum(np.asarray(A_.sum(1)).ravel(),1)[:,None]; sm=V.copy(); [sm.__setitem__(slice(None),(A_@sm)/dg) for _ in range(6)]; cv=((V-sm)*N).sum(1); V=V+N*np.clip(cv*1.2,-.05,.04)[:,None]; k=np.clip(cv/.03,-1,1)[:,None]; dist=np.linalg.norm(V-C_,axis=1)[:,None]; tip=np.clip((dist-.62)/.25,0,1); co=hexc('6f6a5f')*(.62+.42*k)*(1-.55*tip)+hexc('241d1a')*.35*tip; T.add(V,F,W,np.clip(co,0,1),'bone',.75)
    # neck of twisted roots
    for i in range(14): a=i/14*2*np.pi; branch(T,[np.sin(a)*.34,2.98,np.cos(a)*.26-.02],[-np.sin(a)*.55,1,-np.cos(a)*.4+.15],.62,.055,[('chest',.6),('head',.4)],'3b3227',depth=1,seed=i,n=8,curl=(0,.5,.2))
    # the skull from the approved sculpt, and antlers of old bark
    V,F,N,C,K,b,w=oldpart('morthael',lambda q,b,K,C:(b==2)&(q[:,1]<4.05)&(abs(q[:,0])<.36)&(C[:,:3].mean(1)>.28)|(b==2)&(K[:,2]>.24),None)
    if len(V): W=np.zeros((len(V),n)); W[:,RI2['head']]=1; l=C[:,:3].mean(1,keepdims=True); co=np.where(K[:,2:3]>.24,C[:,:3],hexc('857c6b')*(.20+1.0*l)*np.clip((V[:,1:2]-3.0)/.9,.45,1)); e=T.add(V,F,W,np.clip(co,0,1),'bone',.7,N=un(N)); e['K'][:,2]=np.where(K[:,2]>.24,K[:,2],0)
    print('skull',len(V),V.min(0) if len(V) else 0,V.max(0) if len(V) else 0); top=V[:,1].max() if len(V) else 3.9
    for q in(-1,1):
        P=np.array([[.12,top-.16,.05],[.42,top-.06,.0],[.80,top-.02,-.02],[1.18,top+.10,.02],[1.50,top+.36,.06],[1.70,top+.72,.10],[1.78,top+1.05,.12]])*[q,1,1]
        for i in range(len(P)-1): d=P[i+1]-P[i]; branch(T,P[i]-d*.06,d,np.linalg.norm(d)*1.14,.125*(1-.13*i),'head','3f362b',depth=1,seed=70+i+q,n=5,curl=(0,0,0),taper=.13)
        for i,(k,L,up) in enumerate([(1,.55,1),(1,.35,-.7),(2,.80,1),(2,.4,.3),(3,.75,1),(3,.45,-.5),(4,.70,.5),(4,.5,1),(5,.5,1),(5,.45,.2),(6,.35,.6)]): branch(T,P[k],[q*(.55 if k>3 else g.uniform(-.25,.45)),up*1.1,g.uniform(-.35,.45)],L,.062*(1-.09*k),'head','3f362b',depth=2,seed=90+i*3+q,n=7,curl=(q*.1,.9*up,0),kids=2,spread=.5)
        for i,(k,L) in enumerate([(2,.45),(3,.62),(4,.38)]): a=P[k]+[0,-.09,0]; chain(T,a,a-[0,L,0],'head',.016,0); bell(T,a-[0,L,0],1.35,'head')
        for i in range(9): k=g.integers(1,5); a=P[k]+[g.uniform(-.2,.2),-.05,0]; branch(T,a,[g.uniform(-.2,.2),-1,g.uniform(-.2,.2)],g.uniform(.25,.7),.012,'head','2b251d',depth=1,seed=140+i,n=6,curl=(0,-.4,0)) # hanging roots
    # chains and bells across the chest
    for (a,b,s) in[((-.85,2.95,.40),(.35,2.85,.74),.45),((-.55,3.05,.52),(.80,2.90,.45),.75),((-.90,2.75,.42),(.10,2.60,.82),.40),((.20,2.92,.72),(.95,2.55,.30),.35)]:
        P=chain(T,a,b,'chest',.032,s); [bell(T,P[int(len(P)*f)]-[0,.05,-.03],z*.75,'chest') for f,z in((.3,1.8),(.52,2.7),(.75,2.0))]
    for x,y,s,z in((.35,2.15,3.4,.92),(.62,1.75,2.6,.88),(-.30,1.95,2.4,.95),(.10,2.45,2.0,.92),(-.62,2.25,2.2,.82)): s*=.78; chain(T,(x,y+.55,z-.10),(x,y,z),'chest',.024,0); bell(T,(x,y,z),s,'chest')
    for i in range(26): a=g.uniform(0,6.28); y=g.uniform(1.0,3.0); r=np.interp(y,[.9,1.7,2.9],[1.2,1.05,.85]); branch(T,[np.sin(a)*r,y,np.cos(a)*r*.72],[np.sin(a)*.5+np.cos(a),-.3,np.cos(a)*.5-np.sin(a)],g.uniform(.5,1.1),.035,'chest' if y>1.9 else 'hips','3b3227',depth=2,seed=200+i,curl=(-np.sin(a)*1.6,-1.2,-np.cos(a)*1.6),kids=2,spread=.4)
    return T
def crowd():
    """twenty townsfolk"""
    M='male';Fm='female'; C=[]
    top=['6f6a58','54432f','4d5648','6b4a3a','5a5f66','7a7058','4a3f3a','665040','3f4a4c','726044']; leg=['37322c','2f3033','3f362c','2b2926']; 
    hm=['short01','short02','short04','short03']; hf=['braid01','ponytail01','rehmanpolanski_hair_bun_brown','bob01','long01']; hc=['3a2a1e','1f1813','6a4a2c','5a3018','7d6a48','2a211c','857d72']
    ids={c['id'] for c in json.load(open(DIR+'catalog.json'))['hair']}; hm=[h for h in hm if h in ids]; hf=[h for h in hf if h in ids]
    for i in range(20):
        g=np.random.default_rng(100+i); kid=i in(16,17,18,19); s=Fm if i%2 else M; old=[0,.1,.4,.2,.85,.9,0,.3,.5,0,.2,.6,.1,0,.9,.35][i] if i<16 else 0
        C.append((f'f{i:02d}',s,old,kid,g,hm,hf,hc,top,leg))
    return C
def mkcrowd(n):
    _,s,old,kid,g,hm,hf,hc,top,leg=next(c for c in crowd() if c[0]==n); i=int(n[1:]); m=s=='male'; pick=lambda a:a[int(g.integers(len(a)))]
    rc=[{'caucasian':1},{'caucasian':.6,'asian':.4},{'african':1},{'caucasian':1},{'asian':1}][i%5]; rn=max(rc,key=rc.get)
    sh={k:float(g.uniform(0,.7)) for k in g.choice(['nose/nose-scale-horiz-incr','nose/nose-scale-vert-incr','nose/nose-hump-incr','nose/nose-point-up','chin/chin-width-incr','chin/chin-height-incr','head/head-round','head/head-oval','head/head-square','*cheek/cheek-volume-incr','*cheek/cheek-bones-incr','mouth/mouth-scale-horiz-incr','mouth/mouth-lowerlip-volume-incr','mouth/mouth-angles-up'],5,False)}; sh={k:v for k,v in sh.items() if (k[1:].replace('/','/l-') if k[0]=='*' else k) in Tm['targets']}
    p=Person(s,old=0 if kid else old,child=.85 if kid else 0,muscle=float(g.uniform(-.2,.7)) if m else 0,fat=float(g.uniform(-.4,.7)),race=rc,shape=sh); age='old' if old>.7 else 'middleage' if old>.3 else 'young'; skin=f'{age}_{rn}_{s}'
    if not os.path.exists(DIR+f'textures/skin_{skin}.jpg'): skin=f'young_{rn}_{s}'
    hair='857d72' if old>.7 else pick(hc[:6]) if rn=='caucasian' else pick(['1b1512','2a1f18']); st=pick(hm if m else hf); capd=i in(3,8,11,14); t=pick(top); 
    if not m: t=['4a5a4c','6b5a42','455362','7a6a4a','5c3f3a','57524a','4d4256','66604e','3f4f55','6a4f38'][i//2]
    p.face(skin,pick(['brown','blue','green','darkbrown','grey']),1+i%9,hair,None if (capd and m) or i==12 else st,hair,cap=capd,arms=not i%4 and i!=12); bd=m and not kid and i%4!=2
    if bd: p.beard(''.join('%02x'%int(c*200) for c in hexc(hair)),.008+.006*(i%3),.02*(old>.7))
    if m: dress(p,t,pick(['linen','wool']),pick(leg),pick(['33251b','2a2019','40301f']),sl=1. if i%4 or i==12 else -.45,tail=[0,.66,.6,.55][i%4])
    else: dress(p,t,'wool',pick(leg),'33251b',tail=.12 if not kid else .40)
    if not m and i%4==1: apron(p,pick(['8a8370','77705e','6a5f50']),'linen',1.22,.36)
    if m and i in(4,10): apron(p,'55392a')
    if m and i in(0,6): p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.05)&(abs(V[:,0])<.17)&((abs(V[:,0])>.03)|(V[:,2]<0)),.024,6,pick(['3c2e23','33352f','4a3a2a']),'leather',hang=1)
    if capd: e=p.eye[0]; p.shell(lambda V,d:(d==RI['head'])&((V[:,1]>e[1]+.050)|((V[:,2]<e[2]-.09)&(V[:,1]>e[1]-(.02 if m else .12)))),.016,9,pick(['6a5f4c','57493a','8a8370']),'wool' if m else 'linen',puff=lambda V:.018*np.clip((V[:,1]-e[1]-.05)/.05,0,1))
    if i in(2,5,9,14): p.cloak(.60 if i!=9 else .95,2.0 if i!=9 else 3.6,pick(['4a443a','3d4642','54402f']),'wool',.05,seed=i)
    if i in(12,): # gate guard
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>1.0)&(V[:,1]<p.j['head'][1]-.02),.034,5,'5a5d63','mail',hang=1,rough=.5,metal=.8); p.skirt(1.24,1.0,.0,.052,2,.002,0,0,(-1.2,1.2),'29323f','wool',bone=0); p.skirt(1.0,.55,.05,.050,4,.008,0,0,(-.6,.6),'29323f','wool'); e=p.eye[0]; p.lathe([(0,.185),(.055,.175),(.10,.14),(.124,.075),(.128,.058),(.180,.040),(.181,.036),(.126,.046)],(0,e[1]+.0,.005),'head','6a6d72','steel',28,sq=(1,1.14),rough=.4,metal=1); g_=grip(p); p.rod(g_+[0,-.85,-.05],g_+[0,1.25,.07],.015,.015,'haR','4a3626','bark'); p.lathe([(0,0),(.018,.02),(.035,.09),(.012,.20),(0,.30)],g_+[0,1.25,.07],'haR','8a8d92','steel',6,sq=(1,.3),rough=.35,metal=1)
    return p
def beast(n):
    """horse and deer: the sculpted body with a fur coat, mane and tack"""
    rig=json.load(open('/home/claude/game/play/m/rigs.json'))[n]; T=Thing(rig); V,F,N,C,K,bi,bw=oldpart(n,lambda q,b,K,C:np.ones(len(q),bool),None); W=np.zeros((len(V),len(T.R))); [np.add.at(W,(np.arange(len(V)),bi[:,k]),bw[:,k]) for k in range(4)]; e=T.add(V,F,W,C[:,:3],'fur',.7,N=un(N)); e['K']=np.c_[np.clip(K[:,0],.1,1),K[:,1],K[:,2],K[:,3]*0]
    T.eye=np.array([[0,1.87,1.05]])
    if n=='deer': return T
    g=np.random.default_rng(3); black='15100d'
    def lock(a,d,L,w,bone,seed):
        m=6; t=np.linspace(0,1,m); d=un(np.asarray(d,float)); c=np.asarray(a)+d*(t*L)[:,None]*[1,.55,1]; c[:,1]-=L*.75*t**1.5; s_=un(np.cross(d,[0,1,0]))*w/2 if abs(d[0])<.9 else np.array([0,0,w/2]); wd=(1-.85*t**2)[:,None]; V=np.r_[c-s_*wd,c+s_*wd]; F=np.array([[q,q+1,q+1+m] for q in range(m-1)]+[[q,q+1+m,q+m] for q in range(m-1)]); W=np.zeros((2*m,len(T.R))); W[:,T.RI[bone]]=1; N_=normals(V,F); T.add(np.r_[V,V],np.r_[F,F[:,::-1]+2*m],np.r_[W,W],hexc(black)[None]*g.uniform(.7,1.7)+np.zeros((4*m,3)),'fur',.7,N=un(np.r_[N_,-N_]+[0,.6,0]))
    for i in range(70): t=i/69; y=1.52+(2.00-1.52)*t; z=.44+(.90-.44)*t; lock([.015,y+.07-.05*(t-.5)**2,z-.10+.06*t],[g.uniform(.6,1),.25,g.uniform(-.3,.2)],g.uniform(.20,.34),.055,'neck',i)
    for i in range(10): lock([g.uniform(-.03,.03),2.0,.96],[g.uniform(-.25,.25),.2,1],g.uniform(.12,.22),.04,'head',i)
    for i in range(46): a=g.uniform(0,6.28); lock([.035*np.sin(a),1.45-.02*np.cos(a),-.82],[np.sin(a)*.25,.55,-1],g.uniform(.6,.95),.05,'hips',i)
    lth='3a2417'; back=['chest','hips']; mx=[('chest',.6),('hips',.4)]
    for q in(-1,1): # saddle cloth following the barrel
        pass
    m=9;k=13; A_=np.linspace(-1.9,1.9,k); Z=np.linspace(-.36,.30,m); ov=[]
    for z in Z:
        r=np.array([.275,.335]) ; ov.append(np.stack([np.sin(A_)*(r[0]+.03),1.265+np.cos(A_)*(r[1]+.03)+(.02 if z>.1 else 0),np.full(k,z)],1))
    V=np.concatenate(ov); F=np.array([[i*k+q,(i+1)*k+q,(i+1)*k+q+1] for i in range(m-1) for q in range(k-1)]+[[i*k+q,(i+1)*k+q+1,i*k+q+1] for i in range(m-1) for q in range(k-1)]); N_=normals(V,F)
    if N_[:,1].sum()<0: F=F[:,::-1]; N_=-N_
    W=np.zeros((len(V),len(T.R))); W[:,T.RI['chest']]=.6; W[:,T.RI['hips']]=.4; T.add(np.r_[V,V-N_*.015],np.r_[F,F[:,::-1]+len(V)],np.r_[W,W],'4a1f20','wool',.9,N=np.r_[N_,-N_])
    T.blob((0,1.635,-.03),(.17,.05,.27),mx,lth,"leather",None,20,2.6,rough=.5); T.blob((0,1.70,.20),(.06,.08,.05),mx,lth,'leather',rough=.5); T.blob((0,1.70,-.27),(.15,.085,.05),mx,lth,'leather',rough=.5)
    for q in(-1,1):
        T.blob((q*.285,1.40,.0),(.022,.22,.15),mx,lth,'leather',None,16,3,rough=.55); T.rod((q*.315,1.45,.02),(q*.335,1.02,.06),.011,.011,mx,'2a1a11','leather'); chain(T,(q*.335,1.02,.02),(q*.335,1.02,.10),mx,.012,.07,'5a5a5e',6)
        T.blob((q*.30,1.42,-.42),(.10,.13,.13),'hips','5a4330','leather',None,14,3.5); T.rod((q*.085,1.70,1.18),(q*.19,1.52,.36),.008,.008,[('neck',.6),('chest',.4)],'2a1a11','leather')
        T.rod((q*.088,1.93,1.0),(q*.074,1.70,1.19),.010,.010,'head','2a1a11','leather')
    T.rod((-.22,1.60,-.42),(.22,1.60,-.42),.085,.085,'hips','6a5a44','wool',14); T.lathe([(.083,-.01),(.088,0),(.083,.01)],(0,1.735,1.15),'head','2a1a11','leather',16,rot_x(-.85)); T.lathe([(.298,-.02),(.306,0),(.298,.02)],(0,1.27,.14),'chest','2a1a11','leather',28,rot_x(1.57),sq=(1,1.12))
    return T
def rot_x(a): return np.array([[1,0,0],[0,np.cos(a),-np.sin(a)],[0,np.sin(a),np.cos(a)]])
WEAPONS={'w0':dict(L=.92,w=.036,col='8d9299',gold='6a5840'),'w1':dict(L=1.02,w=.046,col='9da3ab',gold='7a6644'),'w2':dict(L=1.16,w=.055,col='4f5258',gold='8a7046',glow=0)}
def weapon(n):
    T=Thing([['g',None,[0,0,0]]]); o=(0,0,0)
    if n=='stick': T.rod((0,.16*.28,-.16),(0,-.28*.9,.9*.96),.020,.026,'g','6a5038','bark'); return T
    sword(T,o,'g',**WEAPONS[n],big=1.0+.12*int(n[1]))
    if n=='w2': d=un(np.array([0,-.28,.96])); T.rod(d*.16,d*1.05,.0095,.004,'g','ff7a30',glow=.62,rough=1)
    return T
if __name__=='__main__':
    for n in sys.argv[1:]:
        p=beast(n) if n in('horse','deer') else morthael() if n=='morthael' else mkcrowd(n) if n[0]=='f' and n[1:].isdigit() else weapon(n) if n in WEAPONS or n=='stick' else who(n) if n in('rowan','iona','bram','silas','mara','traveler') else who2(n)
        if n[:4]=='kael' or n[:6]=='raider': print(n,'grip',grip(p).round(3)-p.j['haR'].round(3))
        p.save(n,OUT)
