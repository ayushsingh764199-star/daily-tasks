"""The other seven heroes of the kit and their weapon families (six tiers each)."""
import sys; from cast import *
def tilt(p,sc=1.): return p
def trim(p,y,off,col,h=.012,**k):
    """a thin raised band round the body"""
    r=p.ring(y); a=np.arange(72)/72*2*np.pi; c=lambda q,z:np.stack([np.sin(a)*(r+q),np.full(72,y+z),np.cos(a)*(r+q)],1); V=np.concatenate([c(off,h),c(off+.010,h*.7),c(off+.010,-h*.7),c(off,-h)]); F=[]; [F.extend([[i*72+q,(i+1)*72+q,(i+1)*72+(q+1)%72],[i*72+q,(i+1)*72+(q+1)%72,i*72+(q+1)%72]]) for i in range(3) for q in range(72)]; W=np.zeros((len(V),len(R))); W[:,RI['chest' if y>1.06 else 'hips']]=1; p.add(V,F,W,col,'steel',**{**dict(rough=.42,metal=.9),**k})
def strap(p,a,b,col='2e2119',w=.022,off=.03,n=16,front=True,buck=None):
    """a belt across the chest, from a=(angle,height) to b"""
    t=np.linspace(0,1,n); A=a[0]+(b[0]-a[0])*t; Y=a[1]+(b[1]-a[1])*t; P=[]
    for x,y in zip(A,Y): r=np.interp(x%(2*np.pi),np.arange(73)/72*2*np.pi,np.r_[p.hullr(min(y,1.32)),p.hullr(min(y,1.32))[0]])+off; P.append([np.sin(x)*r,y,np.cos(x)*r])
    P=np.array(P); d=un(np.gradient(P,axis=0)); o=un(P*[1,0,1]); s_=np.cross(d,o); V=np.r_[P-s_*w,P+s_*w,P-s_*w-o*.012,P+s_*w-o*.012]; F=[]
    for i in range(n-1): F+=[[i,i+n,i+n+1],[i,i+n+1,i+1],[i,i+1,i+1+2*n],[i,i+1+2*n,i+2*n],[i+n,i+3*n,i+3*n+1],[i+n,i+3*n+1,i+n+1]]
    F=np.array(F); N=normals(V,F)
    if (N[:n]*o).sum()<0: F=F[:,::-1]
    W=np.array([p.near(q) for q in V]); W=np.zeros((len(V),len(R))); k=np.clip((V[:,1]-1.0)/.1,0,1); W[:,RI['chest']]=k; W[:,RI['hips']]=1-k; p.add(V,F,W,col,'leather',.6)
    if buck is not None: q=P[int(buck*(n-1))]; p.blob(q+un(q*[1,0,1])*.008,(.020,.022,.010),'chest' if q[1]>1.05 else 'hips','8a7446','steel',p=4,rough=.4,metal=1)
def pouch(p,a,y=.96,s=1.,col='3a2a1e'):
    r=np.interp(a%(2*np.pi),np.arange(73)/72*2*np.pi,np.r_[p.hullr(y),p.hullr(y)[0]])+.045; c=[np.sin(a)*r,y,np.cos(a)*r]; Rm=axr(np.array([0,1.,0]),a); p.blob(c,np.array([.050,.052,.026])*s,'hips',col,'leather',Rm,14,4,rough=.6); p.blob(np.array(c)+Rm@np.array([0,.022,.006])*s,np.array([.053,.026,.027])*s,'hips',col,'leather',Rm,14,4,rough=.55)
def emblem(p,y,off,r=.040,col='9a8048',kind='sun',glow=0,gc='ffd070'):
    c=np.array([0,y,p.hullr(y)[0]+off]); T=arc(np.array([0,1.,0]),np.array([0,0,1.])); p.lathe([(0,.008),(r*.8,.008),(r,0),(r*.85,-.006),(0,-.006)],c,'chest',col,'steel',20,T,rough=.35,metal=1)
    n={'sun':12,'snow':6,'rose':5,'rune':4}[kind]
    for i in range(n): a=i/n*2*np.pi; d=np.array([np.sin(a),np.cos(a),0]); p.rod(c+d*r*.7+[0,0,.004],c+d*r*(1.55 if i%2 else 1.9)+[0,0,.0],.0055,.001,'chest',col,'steel',6,rough=.35,metal=1)
    if glow: p.blob(c+[0,0,.010],(r*.36,)*3,'chest',gc,'steel',glow=glow,rough=.4)
def glove(p,S,col,lay='leather',**k): p.shell(lambda V,d:(d==RI['ha'+S]),.006,3,col,lay,**k)
def circlet(p,col,gem=None,up=.052):
    e=p.eye[0]; h=(0,e[1]+up,-.022); p.lathe([(.0835,.007),(.0885,.004),(.0885,-.004),(.0835,-.007)],h,'head',col,'steel',36,axr(np.array([1.,0,0]),-.10),sq=(1,1.24),rough=.3,metal=1)
    if gem: p.blob((0,e[1]+up+.010,e[2]+.030),(.007,.013,.006),'head',gem,'steel',glow=.4,rough=.2)
def scales(p,col,y0,y1,a0,a1,rows=6,s=.030,off=.030,col2=None):
    g=np.random.default_rng(4)
    for i in range(rows):
        y=y1-(y1-y0)*i/(rows-1); r=p.hullr(min(max(y,.86),1.3)); m=int((a1-a0)*.17/s*.62)
        for k in range(m):
            a=a0+(a1-a0)*(k+.5*(i%2)+.25)/m; q=np.interp(a%(2*np.pi),np.arange(73)/72*2*np.pi,np.r_[r,r[0]])+off+.004*(i%2); Rm=axr(np.array([0,1.,0]),a)@axr(np.array([1.,0,0]),-.16); b='chest' if y>1.06 else 'hips'
            co=hexc(col)*g.uniform(.75,1.15); V0=len(p.S); p.blob([np.sin(a)*q,y,np.cos(a)*q],(s*.98,s*1.18,.0075),b,'%02x%02x%02x'%tuple(int(min(255,c*255)) for c in co),'steel',Rm,8,2.6,rough=.45,metal=.85)
def ribbon(p,a,dirs,w,bone,col,lay='linen',thick=1,seed=0,**k):
    """a free band of cloth through points"""
    P=np.asarray(dirs,float)+np.asarray(a); t=np.linspace(0,1,len(P)); T=np.linspace(0,1,26); P=np.stack([np.interp(T,t,P[:,i]) for i in range(3)],1); P=np.array([np.convolve(np.r_[[c[0]]*3,c,[c[-1]]*3],np.ones(7)/7,'valid') for c in P.T]).T; d=un(np.gradient(P,axis=0)); s_=un(np.cross(d,[.2,.15,1.])); n=len(P); V=np.r_[P-s_*w,P+s_*w]; F=np.array([[q,q+1,q+1+n] for q in range(n-1)]+[[q,q+1+n,q+n] for q in range(n-1)]); N=normals(V,F); W=np.zeros((2*n,len(p.R))); ks=bone if isinstance(bone,list) else [(bone,1.)]
    for b_,w_ in ks: W[:,p.RI[b_]]=w_
    if ('cp1' in p.RI) and not isinstance(bone,list): f=np.clip(np.r_[T,T]*1.4-.3,0,1); W[:]=0; W[:,p.RI[bone]]=1-f; W[:,p.RI['cp1']]=f*.5; W[:,p.RI['cp2']]=f*.5
    p.add(np.r_[V,V],np.r_[F,F[:,::-1]+2*n],np.r_[W,W],col,lay,N=np.r_[N,-N],**k)
def keep(p,f):
    """throw away the faces of the last part where f(points) is not true"""
    q=p.S[-1]; m=f(q['V']); q['F']=q['F'][m[q['F']].all(1)]
def hairback(p,d=.085,y1=.03):
    """long hair falls outside the clothes"""
    hs=[q for q in p.S if q['skin'] and not q.get('fine') and q['uv'] is not None and q['uv'][:,0].min()>.52 and q['uv'][:,1].min()>.35 and q['uv'][:,1].max()<.88]
    nk=p.j['head'][1]
    for q in hs: V=q['V']; k=np.clip((nk+y1-V[:,1])/.10,0,1)*np.clip((.03-V[:,2])/.05,0,1); V[:,2]-=d*k; b=np.clip((nk-.06-V[:,1])/.16,0,1); W=q['W']; W[:]=W*(1-b)[:,None]; W[:,RI['chest']]+=b
FEM={'*eyes/eye-scale-incr':.45,'*eyes/eye-height2-incr':.35,'mouth/mouth-lowerlip-volume-incr':.6,'mouth/mouth-upperlip-volume-incr':.5,'mouth/mouth-scale-horiz-decr':.15,'nose/nose-scale-horiz-decr':.45,'nose/nose-volume-decr':.35,'nose/nose-point-up':.25,'chin/chin-width-decr':.45,'chin/chin-bones-decr':.4,'head/head-invertedtriangular':.3,'eyebrows/eyebrows-trans-up':.55,'eyebrows/eyebrows-angle-up':.35,'mouth/mouth-angles-up':.25}
def lips(p,col,k=.45):
    """a little colour on the lips, found on the skin picture from the mouth's place on the face"""
    q=next(q for q in p.S if q['skin']); V=q['V']; ey=p.eye[0]; m=(abs(V[:,0])<.024)&(V[:,1]<ey[1]-.064)&(V[:,1]>ey[1]-.086)&(V[:,2]>ey[2]+.012); uv=(q['uv'][m]*1024); 
    if len(uv)<4: return
    c=uv.mean(0); r=np.abs(uv-c).max(0)+1; y,x=np.mgrid[0:1024,0:1024]; w=np.clip(1.25-np.hypot((x-c[0])/r[0],(y-c[1])/r[1]),0,1)*1.6; w=cv2.GaussianBlur(np.clip(w,0,1).astype('f4'),(0,0),2.0)[...,None]*k; a=p.atlas[...,:3].astype('f4'); p.atlas[...,:3]=np.clip(a*(1-w)+(a.mean(2,keepdims=True)/255*np.array(hexc(col))[::-1]*255*1.9)*w,0,255).astype(np.uint8)
def hero(n):
    p=hero_(n); p.soft_face=.45; return p
def hero_(n):
    if n=='draven':
        p=Person(muscle=.25,fat=-.35,curl=(1.05,1.1),shape={'head/head-oval':.3,'*cheek/cheek-bones-incr':.5,'eyebrows/eyebrows-angle-down':.6,'chin/chin-width-incr':.2}); p.face('young_caucasian_male','darkbrown',8,'18120f','short04','1a1412',tone=(.90,.86,.84)); p.beard('241a16',.0022,0)
        dress(p,'2a272c','linen','25232a','2a2019',tail=.0,belt='32241b'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.96)&(V[:,1]<p.j['head'][1]-.03),.021,5,'4c4d53','mail',hang=1,rough=.5,metal=.7)
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>1.02)&(V[:,1]<p.j['head'][1]-.04)&((abs(V[:,0])>.030)|(V[:,2]<0)|(V[:,1]>1.24)),.030,6,'2b272d','leather',hang=1,rough=.72)
        p.skirt(1.03,.40,.10,.034,7,.018,.10,1.15,None,'29262c','wool',rows=16,seed=5); p.skirt(1.03,.62,.04,.022,8,.006,0,0,None,'4c4d53','mail',rough=.5,metal=.7)
        strap(p,(-1.0,1.36),(.95,1.04),buck=.62); strap(p,(1.0,1.36),(-.95,1.02),buck=.4); strap(p,(np.pi-1.,1.36),(np.pi+1.,1.04)); strap(p,(-3.1,1.0),(3.1,.955),'33251b',.020,.045,40,buck=.44); pouch(p,1.05); pouch(p,-1.15,.95,.8); pouch(p,np.pi-.5,.97,1.1)
        for S in 'LR': bracer(p,S,'33261e','leather',.30,.95,.030); glove(p,S,'231b17'); bracer(p,S,'2f231b','leather',.06,.62,.030,'sh'); p.blob(p.j['sh'+S]+[0,0,.050],(.048,.055,.030),'sh'+S,'3a2c23','leather',rough=.6)
        pauldron(p,'L','37303a','leather',r=(.092,.066,.10),n=3,metal=0,rough=.62)
        p.mantle(1.25,'262329','wool',.11,.022,.024); # the hood lies folded on his shoulders
        nk=p.j['head'][1]; p.lathe([(.070,.02),(.098,.030),(.118,.008),(.122,-.028),(.104,-.055)],(0,nk-.004,-.012),[('chest',.75),('head',.25)],'2a272d','wool',36,axr(np.array([1.,0,0]),.18),sq=(1.05,1.12)); p.blob((0,nk-.02,-.115),(.095,.070,.052),'chest','28252b','wool',None,18,2.2)
        p.cloak(.36,1.5,'252228','wool',.34,seed=9,flare=.12); rags(p,'29262c',6,(.95,1.1),(.3,.5),5)
        p.rod([-.115,1.02,.115],[-.120,.90,.125],.019,.019,'hips','8d8a86','steel',12,rough=.35,metal=1) # the courier's flask
    elif n=='ragnar':
        p=Person(muscle=1,fat=.30,race={'african':1} if 0 else {'african':1.},curl=(1.0,1.0),shape={'head/head-square':.7,'chin/chin-width-incr':.6,'torso/torso-vshape-incr':.7} if 0 else {'head/head-square':.7,'chin/chin-width-incr':.6}); p.face('middleage_african_male' if os.path.exists(DIR+'textures/skin_middleage_african_male.jpg') else 'young_african_male','darkbrown',3,'120d0b',None,arms=True,tone=(1.0,.95,.92)); p.beard('14100d',.016,.020)
        dress(p,'3c332b','linen','2a2622','2f2219',sl=-.85,tail=.0,belt='3a281c'); p.skirt(1.0,.46,.09,.030,8,.018,.14,0,None,'4a4237','wool',rows=14,seed=3)
        scales(p,'a07a44',.94,1.30,-1.35,1.35,8,.031,.034); scales(p,'8c6a3c',.98,1.28,np.pi-1.1,np.pi+1.1,6,.033,.032); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.98)&(V[:,1]<1.33)&(abs(V[:,0])<.2),.020,6,'4a3827','leather',hang=1,rough=.6)
        p.skirt(1.0,.40,.055,.066,3,.010,.05,0,(-.36,.36),'4a2423','wool',bone=.9,seed=6); strap(p,(-3.1,1.0),(3.1,1.0),'35251a',.034,.050,48); emblem(p,1.0,.060,.052,'b08a4c','rune')
        for i in range(4): a=.55+.20*i; r=.20; p.rod([np.sin(a)*r,.985,np.cos(a)*r],[np.sin(a)*(r+.02),.86,np.cos(a)*(r+.035)],.013,.002,'hips','cdbf9e','bone',8)
        fur(p,'6a6055',1.20,seed=0) if 0 else p.mantle(1.285,'463d34','fur',.07,.026,.034); p.mantle(1.345,'5a5044','fur',.04,.034,.022); p.blob((.135,1.33,.150),(.035,.035,.012),'chest','b08a4c','steel',None,18,2.4,rough=.35,metal=1); p.cloak(.62,1.8,'463d33','wool',.24,seed=8,flare=.10)
        for S in 'LR': bracer(p,S,'33261c','leather',.05,.98,.020); bracer(p,S,'3a2b20','leather',.05,.78,.036,'sh'); [p.lathe([(.080-.004*i,-.010),(.088-.004*i,0),(.080-.004*i,.010)],p.j['sh'+S]*[1,0,1]+[0,.38-.075*i,-.012*i],'sh'+S,'2a1e16','leather',18,rot_x(.10+.12*(i%2)),rough=.6) for i in range(4)]; p.blob(p.j['sh'+S]+[0,0,.055],(.072,.075,.045),'sh'+S,'9a7543','steel',None,16,2.8,rough=.42,metal=.9)
        e=p.eye[0]
        for q in(-1,1):
            for i in range(3): a=np.array([q*(.076-.006*i),e[1]+.004-.012*i,.0-.030*i]); p.rod(a,a+[q*.012,-.16-.02*i,.018],.0085,.006,[('head',.7),('chest',.3)],'17110e','fur',8); p.lathe([(.0095,-.010),(.012,0),(.0095,.010)],a+[q*.008,-.10-.02*i,.012],'head','b08a4c','steel',10,rough=.35,metal=1)
        # carved clan marks on scalp and arms, painted, never glowing
        at=p.atlas[...,:3].astype('f4'); 
    elif n=='azrael':
        p=Person(old=.55,fat=-.45,curl=(.35,.35),shape={'head/head-oval':.4,'*cheek/cheek-inner-incr':.4,'nose/nose-scale-vert-incr':.3}); p.face('middleage_caucasian_male','grey',4,'8f8f92','culturalibre_hair_02','a8a8ac',tone=(.93,.92,.95)); p.beard('8f8c8a',.0025,0)
        dress(p,'2a2d40','linen','23242e','241d1a',tail=.0,belt='3a2a1e'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.03),.022,6,'3a2f2a','leather',hang=1,rough=.6)
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.02)&((abs(V[:,0])>.052)|(V[:,2]<0)),.032,6,'262b42','wool',hang=1); p.skirt(1.02,.14,.12,.034,9,.022,.02,.42,None,'262b42','wool',rows=18,seed=4)
        for q in(-1,1): p.skirt(1.02,.15,.12,.046,9,.022,.0,0,(q*.30-.075,q*.30+.075),'8f7a4c','linen',rows=18,seed=4,rough=.6) # gold woven edges
        p.skirt(1.0,.26,.12,.052,2,.006,.03,0,(-.20,.20),'30354e','wool',bone=.9,seed=2); p.skirt(1.0,.28,.12,.057,2,.006,.03,0,(-.10,.10),'8f7a4c','linen',bone=.9,seed=2,rough=.6)
        trim(p,1.035,.040,'8f7a4c',.010,metal=.5); strap(p,(-3.1,1.0),(3.1,.985),'35261c',.020,.048,40,buck=.5); strap(p,(1.1,1.36),(-1.25,1.0),'35261c',.018,.040)
        nk=p.j['head'][1]; p.lathe([(.078,-.040),(.083,.0),(.092,.040),(.087,.042),(.075,.0)],(0,nk+.002,-.010),[('chest',.7),('head',.3)],'262b42','wool',32,axr(np.array([1.,0,0]),.22),sq=(1.02,1.12)); p.lathe([(.090,.036),(.0955,.040),(.0955,.046),(.088,.046)],(0,nk+.002,-.010),[('chest',.7),('head',.3)],'8f7a4c','linen',32,axr(np.array([1.,0,0]),.22),sq=(1.02,1.12))
        for S in 'LR': pauldron(p,S,'6a6c74',r=(.090,.060,.098),n=3,rough=.42); bracer(p,S,'2c3048','wool',.35,1.0,.034,puff=lambda V:.0*V[:,0]); bracer(p,S,'8f7a4c','linen',.90,1.02,.038,rough=.6); bracer(p,S,'2a211c','leather',.05,.8,.030,'sh')
        p.cloak(.12,2.5,'222740','wool',.05,seed=6,flare=.24); p.mantle(1.30,'222740','wool',.03,.022,.012)
        # a book satchel, scroll tubes and a key
        r=.215; p.blob((-r+.01,.86,.055),(.036,.075,.090),'hips','4a3524','leather',None,16,5,rough=.55); p.blob((-r-.022,.875,.055),(.012,.060,.082),'hips','5a4230','leather',None,16,5,rough=.55); [p.blob((-r-.036,.85,.055+z),(.006,.014,.010),'hips','a08650','steel',p=4,rough=.35,metal=1) for z in(-.045,.045)]
        for i in range(2): p.rod([.185+.035*i,1.0,.075-.05*i],[.205+.035*i,.76,.085-.05*i],.017,.017,'hips','7a6040','leather',12); p.rod([.186+.035*i,1.005,.075-.05*i],[.188+.035*i,.985,.076-.05*i],.020,.020,'hips','a08650','steel',12,rough=.35,metal=1)
        g=np.random.default_rng(2)
        for i in range(5): a=np.pi+(i-2)*.30; y=1.05+.05*(i%2); p.blob([np.sin(a)*.245,y+.05,np.cos(a)*.245],(.009,.009,.004),'cp1','a08a55','steel',rough=.4,metal=.9)
    elif n=='seraphina':
        p=Person('female',muscle=.25,fat=-.3,curl=(.75,1.1),shape={**FEM,'*cheek/cheek-bones-incr':.45}); p.face('young_caucasian_female','ice',5,'6d6a68','long01','858992',tone=(.98,.96,.96),lash=2); lips(p,'a85a5c',.35); hairback(p); c='b9c4d2'; st=dict(rough=.28,metal=.95)
        dress(p,'27364f','wool','222a3a','2a2c33',tail=.0,belt=None); cuirass(p,c,y0=1.03,off=.024,**st); trim(p,1.05,.030,'8fa3bd',.013); trim(p,1.20,.026,'dfe6ee',.006); emblem(p,1.27,.034,.026,'dfe8f2','snow',.35,'9ad4ff')
        p.lathe([(.062,-.030),(.066,0),(.074,.030),(.068,.032),(.058,0)],(0,p.j['head'][1]-.004,-.012),[('chest',.75),('head',.25)],c,'steel',28,axr(np.array([1.,0,0]),.18),sq=(1.02,1.1),**st)
        p.skirt(1.02,.10,.14,.022,9,.024,.02,.62,None,'2b3d5a','wool',rows=18,seed=7); p.skirt(1.02,.11,.14,.030,9,.024,.0,0,(.33,.42),'c9d2de','linen',rows=18,seed=7,rough=.5); p.skirt(1.02,.11,.14,.030,9,.024,.0,0,(-.42,-.33),'c9d2de','linen',rows=18,seed=7,rough=.5); p.skirt(1.02,.10,.14,.034,9,.024,.02,.62,None,'7d8da6','linen',rows=18,seed=7,rough=.6); keep(p,lambda V:V[:,1]>.60+.10*np.cos(np.arctan2(V[:,0],V[:,2])*4)); tassets(p,c,.80,**st)
        for S in 'LR':
            pauldron(p,S,c,r=(.092,.066,.100),n=3,**st); bracer(p,S,c,'steel',.12,.97,.026,**st); p.blob(p.j['fa'+S]+[0,0,-.026],(.042,.044,.034),'fa'+S,'cfd8e4','steel',**st); glove(p,S,'8f9cb0','steel',**st); bracer(p,S,c,'steel',.02,.95,.026,'sh',**st); p.blob(p.j['sh'+S]+[0,0,.044],(.046,.056,.034),'sh'+S,'d5dde8','steel',**st); p.blob(p.j['ft'+S]*[1,0,1]+[0,.042,.052],(.049,.044,.128),'ft'+S,c,'steel',**st); bracer(p,S,c,'steel',.55,.98,.022,'th',**st)
        circlet(p,'dfe6ef','9adfff'); e=p.eye[0]; [p.rod((x,e[1]+.060-.25*abs(x),e[2]+.022-abs(x)*.55),(x*1.25,e[1]+.100-.5*abs(x),e[2]+.004-abs(x)*.6),.0045,.001,'head','e6f2ff','steel',6,rough=.2,metal=.6) for x in(-.050,-.026,0,.026,.050)]
        p.cloak(.14,1.9,'2b3d5a','wool',.04,seed=13,flare=.20); p.blob((.120,1.365,.105),(.028,.028,.010),'chest','dfe8f2','steel',**st)
    elif n=='lyra':
        p=Person('female',muscle=.35,fat=-.25,race={'caucasian':.6,'asian':.0,'african':.4} if 0 else {'caucasian':.7,'african':.3},curl=(1.1,.55),shape={**FEM,'*cheek/cheek-bones-incr':.35}); p.face('young_caucasian_female','green',7,'1e1511','braid01','2c1e16',tone=(.92,.80,.70),arms=True,lash=2); lips(p,'93504a',.3); hairback(p,.06)
        dress(p,'3a3326','linen','3a2e24','3a281b',sl=-.75,tail=.0,belt='3d2a1c',boot=.50); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.055)&(abs(V[:,0])<.17),.022,6,'3e4a30','leather',hang=1,rough=.6); trim(p,1.335 if 0 else 1.24,.026,'8f8450',.006,metal=.4); trim(p,1.08,.028,'5a4430',.016,metal=0,rough=.6)
        for i in range(6): y=1.10+.024*i; p.rod([-.016,y,p.hullr(y)[0]+.028],[.016,y+.014,p.hullr(y+.014)[0]+.028],.0035,.0035,'chest','a89a62','linen',6)
        p.skirt(1.02,.54,.08,.034,7,.018,.08,0,(-2.9,-.45),'46553a','wool',rows=12,seed=4); p.skirt(1.02,.62,.07,.034,6,.016,.08,0,(.5,2.9),'46553a','wool',rows=12,seed=5); p.skirt(1.0,.48,.05,.046,2,.006,.10,0,(-.18,.18),'4f6040','wool',bone=.9,seed=1); p.skirt(1.0,.50,.05,.050,2,.006,.08,0,(-.05,.05),'a8985a','linen',bone=.9,seed=1)
        strap(p,(-3.1,1.0),(3.1,.96),'4a3322',.022,.046,40,buck=.5); strap(p,(1.0,1.36),(-1.1,1.0),'4a3322',.017,.036,buck=.55); pouch(p,-1.0,.95,1.15,'4a3322'); pouch(p,1.35,.94,1.,'4a3322')
        p.mantle(1.285,'3c4a30','wool',.07,.018,.010); keep(p,lambda V:(V[:,0]>-.02+.5*np.clip(.02-V[:,2],0,.2))|(V[:,2]<-.03)); 0 # hood folded back
        nk=p.j['head'][1]; p.lathe([(.060,.012),(.084,.022),(.104,.004),(.110,-.030),(.095,-.050)],(0,nk-.006,-.014),[('chest',.8),('head',.2)],'3c4a30','wool',32,axr(np.array([1.,0,0]),.2),sq=(1.05,1.12)); p.cloak(.50,1.35,'3f4e33','wool',.26,seed=21,flare=.10); p.blob((.095,1.36,.105),(.016,.026,.008),'chest','a5894c','steel',axr(np.array([0,0,1.]),-.5),rough=.35,metal=1)
        pauldron(p,'L','4c5a3a','leather',r=(.080,.056,.086),n=3,metal=0,rough=.62)
        for S in 'LR': bracer(p,S,'4a3322','leather',.28,.96,.026); [p.lathe([(.040,-.006),(.045,0),(.040,.006)],p.j['fa'+S]+(p.j['ha'+S]-p.j['fa'+S])*(.42+.2*i),'fa'+S,'2e2017','leather',14,arc(np.array([0,1.,0]),un(p.j['ha'+S]-p.j['fa'+S])),rough=.6) for i in range(3)]; bracer(p,S,'4a3322','leather',.0,.45,.034,'sh'); p.blob(p.j['sh'+S]+[0,0,.044],(.044,.052,.026),'sh'+S,'5a4029','leather',rough=.55)
        glove(p,'R','4a3322')
        # quiver on the right hip, behind
        a=np.array([-.150,.86,-.125]); b=np.array([-.205,1.16,-.205]); p.rod(a,b,.040,.048,[('hips',.6),('chest',.4)],'4a3221','leather',16); d=un(b-a)
        for i in range(7): o=np.array([.022*np.sin(i*2.1),0,.022*np.cos(i*2.1)]); p.rod(b+o-d*.05,b+o+d*(.13+.02*(i%3)),.0035,.0035,[('hips',.6),('chest',.4)],'8a6f48','bark',6); p.blob(b+o+d*(.115+.02*(i%3)),(.009,.030,.003),[('hips',.6),('chest',.4)],'d8d0b0','linen',arc(np.array([0,1.,0]),d),8)
    elif n=='ravenna':
        p=Person('female',muscle=.05,fat=-.3,curl=(.45,.35),shape={**FEM,'*cheek/cheek-bones-incr':.55,'eyebrows/eyebrows-angle-up':.6}); p.face('young_caucasian_female','darkbrown',6,'120d0d','long01','17111a',tone=(.97,.92,.91),lash=3); lips(p,'8c2434',.5); hairback(p); st=dict(rough=.38,metal=.9)
        dress(p,'211e28','linen','1e1b22','1d191d',tail=.0,belt=None,boot=.52); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.050)&(abs(V[:,0])<.165),.022,6,'42172a','wool',hang=1); cuirass(p,'302b38',y0=1.02,off=.018 if 0 else .024,**st) if 0 else p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>1.0)&(V[:,1]<1.24)&((abs(V[:,0])>.040)|(V[:,2]<0)),.030,6,'2c2733','steel',hang=1,**st)
        for i in range(6): y=1.03+.034*i; p.rod([-.040,y,p.hullr(y)[0]+.030],[.040,y,p.hullr(y)[0]+.030],.0038,.0038,'chest' if y>1.06 else 'hips','8c8792','steel',6,**st)
        trim(p,1.245 if 0 else 1.235,.030,'8c8792',.005,**st); emblem(p,1.285,.030,.018,'8c8792','rose',.4,'ff3a58'); trim(p,1.0,.040,'2c2733',.022,**st)
        p.skirt(1.02,.06,.17,.022,10,.028,.02,.55,None,'451826','wool',rows=18,seed=8); p.skirt(1.02,.16,.12,.012,8,.016,.02,.30,None,'221f29','linen',rows=16,seed=3); p.skirt(1.0,.34,.09,.044,2,.006,.10,0,(-.17,.17),'28232e','wool',bone=.9,seed=1); p.skirt(1.0,.37,.09,.048,2,.006,.08,0,(-.045,.045),'8c7f8a','linen',bone=.9,seed=1,rough=.5)
        nk=p.j['head'][1]; p.lathe([(.060,-.030),(.064,.0),(.080,.050),(.074,.052),(.056,0)],(0,nk-.002,-.016),[('chest',.7),('head',.3)],'3a1824','wool',30,axr(np.array([1.,0,0]),.26),sq=(1.02,1.12))
        for S in 'LR': pauldron(p,S,'2f2a37',r=(.082,.058,.090),n=3,**st); bracer(p,S,'2c2733','steel',.30,.98,.024,**st); glove(p,S,'221e26'); bracer(p,S,'28232c','leather',.0,.92,.026,'sh',rough=.5); p.blob(p.j['sh'+S]+[0,0,.042],(.042,.052,.028),'sh'+S,'3a3542','steel',**st); [p.rod(p.j['ha'+S]+(p.j['ha'+S]-p.j['fa'+S])*.0+[q*.018,.02,.022],p.j['ha'+S]+[q*.030,.055,.040],.004,.001,'fa'+S,'8c8792','steel',6,**st) for q in(-1,1)]
        p.cloak(.06,2.4,'421624','wool',.10,seed=17,flare=.20)
        e=p.eye[0]
        for i in range(6): a=i/6*2*np.pi; p.blob(np.array([.088,e[1]+.070,-.010])+np.array([.0,np.cos(a)*.018,np.sin(a)*.018]),(.006,.015,.010),'head','7a1626','linen',axr(np.array([1.,0,0]),a),8,2,rough=.6)
        for i in range(5): a=-1.2+.22*i; r=.215; chain(p,[np.sin(a)*r,.985,np.cos(a)*r],[np.sin(a)*(r+.012),.90-.03*(i%2),np.cos(a)*(r+.012)],'hips',.006,0,'8c8792',4); p.blob([np.sin(a)*(r+.012),.885-.03*(i%2),np.cos(a)*(r+.012)],(.010,.018,.008),'hips','b8a8c0','bone',glow=.12)
    elif n=='celestia':
        p=Person('female',muscle=.1,fat=-.2,curl=(.55,.75),shape={**FEM,'*cheek/cheek-volume-incr':.15,'eyebrows/eyebrows-angle-up':.5}); p.face('young_caucasian_female','blue',2,'7a5a38','elvs_french_braid_variation','a67f48',tone=(1.0,.96,.93),lash=1); lips(p,'b0605a',.35); hairback(p,.05); c='b9ae98'; st=dict(rough=.36,metal=.7); gd='b78f48'; g_=dict(rough=.3,metal=1)
        dress(p,'b5aa95','linen','7f766a','7d7468',tail=.0,belt=None); cuirass(p,c,y0=1.03,off=.024,**st); trim(p,1.05,.030,gd,.013,**g_); trim(p,1.20,.027,gd,.005,**g_); emblem(p,1.265,.034,.026,gd,'sun',.45,'ffdf90'); trim(p,1.0,.038,'a8844a',.012,**g_)
        p.skirt(1.02,.08,.15,.022,10,.026,.02,.60,None,'b8ad99','linen',rows=18,seed=9); p.skirt(1.02,.09,.15,.030,10,.026,.0,0,(.32,.40),gd,'linen',rows=18,seed=9,rough=.5); p.skirt(1.02,.09,.15,.030,10,.026,.0,0,(-.40,-.32),gd,'linen',rows=18,seed=9,rough=.5); p.skirt(1.02,.08,.15,.036,10,.026,.02,.60,None,'cbc1ad','linen',rows=18,seed=9); keep(p,lambda V:V[:,1]>.56+.11*np.sin(np.arctan2(V[:,0],V[:,2])*3+.8)); tassets(p,c,.82,**st)
        for S in 'LR':
            pauldron(p,S,c,r=(.084,.060,.092),n=3,**st); q=1 if S=='L' else -1; p.lathe([(.040,-.004),(.046,0),(.040,.004)],p.j['ua'+S]+[q*.060,.055,.02],'ua'+S,gd,'steel',18,axr(np.array([0,0,1.]),-q*.7),**g_); bracer(p,S,c,'steel',.25,.97,.025,**st); bracer(p,S,gd,'steel',.88,.98,.028,**g_); glove(p,S,'b8ab94'); bracer(p,S,c,'steel',.02,.95,.026,'sh',**st); p.blob(p.j['sh'+S]+[0,0,.043],(.044,.054,.032),'sh'+S,gd,'steel',**g_); p.blob(p.j['ft'+S]*[1,0,1]+[0,.042,.052],(.048,.043,.126),'ft'+S,c,'steel',**st)
        circlet(p,gd,'ffe9a8'); e=p.eye[0]; [p.blob((q*(.050+.012*i),e[1]+.066-.010*i,e[2]-.010-.022*i),(.012,.006,.004),'head','c9a45a','steel',axr(np.array([0,0,1.]),q*(.5+.2*i)),8,2,**g_) for q in(-1,1) for i in range(4)]
        p.cloak(.16,1.8,'bfb49f','linen',.05,seed=23,flare=.16)
        for q in(-1,1): ribbon(p,[q*.12,1.30,-.10],[[0,0,0],[q*.14,-.10,-.14],[q*.24,-.34,-.16],[q*.18,-.60,-.26],[q*.32,-.86,-.24],[q*.26,-1.06,-.36]],.030,'chest','c9bea8','linen',rough=.6); ribbon(p,[q*.09,1.30,-.115],[[0,0,0],[q*.08,-.16,-.20],[q*.16,-.42,-.28],[q*.08,-.74,-.34],[q*.18,-1.0,-.42]],.022,'chest',gd,'linen',rough=.5)
    return p
# ------------------------------------------------------------------ weapons
mixc=lambda a,b,t:'%02x%02x%02x'%tuple(int(255*x) for x in np.clip(hexc(a)*(1-t)+hexc(b)*t,0,1))
def crescent(T,c,u,v,Rr,a0,a1,w,th,bone,col,glow=0,m=26,edge=None,sharp=.5,**k):
    """a curved blade: u,v span its plane, w is the widest part, both ends run to a point (sharp: where it is widest)"""
    c=np.asarray(c,float); u=un(np.asarray(u,float)); v=un(np.asarray(v,float)); n=np.cross(u,v); t=np.linspace(0,1,m); a=a0+(a1-a0)*t; W_=w*np.clip(np.where(t<sharp,t/sharp,(1-t)/(1-sharp)),0,1)**.62+.0015; d=u*np.cos(a)[:,None]+v*np.sin(a)[:,None]; O=c+d*(Rr+W_*.35)[:,None]; I=c+d*(Rr-W_*.65)[:,None]; M=c+d*(Rr+W_*.0)[:,None]; h=(th*np.clip(W_/w,.12,1))[:,None]; V=np.r_[O,M+n*h,I,M-n*h]; F=[]
    for i in range(m-1):
        for q in range(4): z=(q+1)%4; F+=[[q*m+i,q*m+i+1,z*m+i+1],[q*m+i,z*m+i+1,z*m+i]]
    F=np.array(F); V=V[F.ravel()]; F=np.arange(len(V)).reshape(-1,3); N=normals(V,F); C_=np.repeat(np.r_[M,M,M,M][None],1,0)[0]; 
    fc=V.reshape(-1,3,3).mean(1); fn=N.reshape(-1,3,3)[:,0]; q=np.argmin(((fc[:,None]-M[None])**2).sum(2),1); bad=(fn*(fc-M[q])).sum(1)<0; F[bad]=F[bad][:,::-1]; W=np.zeros((len(V),len(T.R))); W[:,T.RI[bone]]=1; T.add(V,F,W,col,'steel',**{**dict(rough=.3,metal=1,glow=glow),**k})
def crystal(T,c,d,L,r,bone,col,glow=.4,seed=0,n=6):
    c=np.asarray(c,float); d=un(np.asarray(d,float)); g=np.random.default_rng(seed); s_=un(np.cross(d,[.31,.52,.8])); w=np.cross(d,s_); a=np.arange(n)/n*2*np.pi; q=1+g.uniform(-.18,.18,n); ring=lambda z,k:c+d*z+(s_*np.cos(a)[:,None]+w*np.sin(a)[:,None])*(r*k*q)[:,None]; P=np.r_[ring(-L*.18,1.),ring(L*.22,.92),[c-d*L*.5],[c+d*L*.5]]; F=[]
    for i in range(n): z=(i+1)%n; F+=[[i,z,n+z],[i,n+z,n+i],[2*n,z,i],[2*n+1,n+i,n+z]]
    V=P[np.array(F).ravel()]; F=np.arange(len(V)).reshape(-1,3); N=normals(V,F); 
    if (N*(V-c)).sum()<0: F=F[:,::-1]
    m=(normals(V,F)*(V-c)).sum(1).reshape(-1,3).mean(1)<0; F[m]=F[m][:,::-1]; W=np.zeros((len(V),len(T.R))); W[:,T.RI[bone]]=1; T.add(V,F,W,col,'steel',.16,.1,glow)
def hoop(T,c,ax,Rr,r,col,bone='g',n=40,**k):
    a=np.linspace(-np.pi,np.pi,9)[:-1]; T.lathe([(Rr+r*np.cos(x),r*np.sin(x)) for x in np.r_[a,a[0]]],c,bone,col,'steel',n,arc(np.array([0,1.,0]),un(np.asarray(ax,float))),**{**dict(rough=.35,metal=1),**k})
D_=un(np.array([0,-.28,.96])); L_=un(np.array([0,-.25,.11]))
def weapon2(fam,t,part=''):
    T=Thing([['g',None,[0,0,0]]]); k=t/5.; sc=1+.035*t; gl=[0,.10,.30,.42,.55,.62][t]; st=dict(rough=.45-.18*k,metal=1)
    if fam=='nighthooks':
        m=mixc('6f6a72','c9c3d0',k); vi='9a5aff'; q=1 if part=='L' else -1; up=np.cross(D_,[1.,0,0]); up=up if up[1]<0 else -up # the hook curls down and forward
        T.rod(-D_*.10,D_*.13,.016,.018,'g','2a2028','leather'); T.blob(-D_*.115,(.022,)*3,'g','4c4650','steel',**st); T.blob(D_*.145,(.026,.030,.034),'g','4c4650','steel',**st); T.blob(D_*.145+np.array([q*.024,0,0]),(.010,.014,.014),'g','cfd2da' if t<2 else vi,'steel',glow=gl,rough=.2)
        c=D_*(.17+.17*sc)-up*(.0)+up*.02; crescent(T,D_*.17+up*.165*sc,-up,D_,.165*sc,-.15,2.75,.050*sc,.0085,'g',m,sharp=.32,**st)
        if t: crescent(T,D_*.17+up*.165*sc,-up,D_,.172*sc,.1,2.55,.010,.0098,'g',vi,glow=gl,sharp=.3,rough=.6,metal=0)
        for i in range(t): crescent(T,D_*(.20+.03*i)+up*(.09+.012*i),-up,D_,.050+.006*i,.2,2.2,.013,.004,'g',m,m=10,**st)
        r=np.random.default_rng(1); [T.add(*(lambda V,F:(np.r_[V,V],np.r_[F,F[:,::-1]+len(V)],np.ones((2*len(V),1))))(np.array([[x,0,0] for x in(-.012,.012)]+[[x*.6+.01*i,-.14-.02*i,-.02] for x in(-.012,.012)])-D_*.11+np.array([.012*i,0,0]),np.array([[0,1,3],[0,3,2]])),'3a2c42','wool') for i in range(2)]
    elif fam=='worldheart': # a stone gauntlet over the forearm and fist, built round the wrist
        q=1 if part=='L' else -1; ax=un(np.array([q*.04,-.25,.11])); s_=np.array([1.,0,0]); f=un(np.cross(s_,ax)); f=f if f[2]>0 else -f; br=mixc('7a5c34','d8a758',k); stone=mixc('3a3632','565055',k); Rm=arc(np.array([0,1.,0]),ax); am='ff9a2c'
        T.lathe([(.056,-.225),(.082,-.215),(.092,-.16),(.082,-.08),(.070,-.015),(.060,-.010)],(0,0,0),'g',stone,'bark',9,Rm,sq=(1.05,1.1),rough=.8)
        for z,r in((-.205,.092),(-.115,.094),(-.022,.076)): T.lathe([(r-.010,-.013),(r,-.010),(r,.010),(r-.010,.013)],ax*z,'g',br,'steel',18,Rm,sq=(1.05,1.1),**st)
        T.blob(ax*.045+f*.020,(.058,.055,.040),'g',stone,'bark',Rm,10,4,rough=.8)
        for i in range(4): x=(-.036+.024*i); T.blob(ax*.082+s_*x+f*.026,(.0135,.026,.022),'g',stone,'bark',Rm,8,4,rough=.7); T.blob(ax*.066+s_*x+f*.040,(.0140,.008,.012),'g',br,'steel',Rm,8,3,**st)
        for i in range(5): a=i/5*2*np.pi; o=(s_*np.cos(a)+f*np.sin(a)); T.blob(ax*(-.115)+o*.090,(.018,.045,.012),'g',stone,'bark',Rm@axr(np.array([0,1.,0]),np.pi/2-a) if 0 else Rm,8,4,rough=.8)
        for a in(.4,1.57,2.75): # carved runes with the fire of the stone behind them
            o=(s_*np.cos(a)+f*np.sin(a)); w_=np.cross(ax,o); P=ax*-.16+o*.0935
            for u0,u1 in(((0,.0),(0,.075)),((-.014,.045),(0,.075)),((.014,.045),(0,.075)),((-.012,.018),(.012,.018))): T.rod(P+w_*u0[0]+ax*u0[1],P+w_*u1[0]+ax*u1[1],.0036,.0036,'g',am,'steel',6,glow=max(gl,.16),rough=.8)
        if t>=2:
            for i in range(3+t): a=i/(3+t)*2*np.pi+.3; o=(s_*np.cos(a)+f*np.sin(a)); crystal(T,ax*(-.19+.03*(i%2))+o*(.125+.02*(i%3)),o+ax*.4,.05+.008*t,.011,'g',mixc(stone,am,.35*k),gl*.4,i,5)
        if t>=3: hoop(T,ax*-.115,ax,.125,.006,br,**st)
    elif fam=='aether': # the prison: a crystal in turning rings, it floats over his palm
        br=mixc('6c5f4c','c9a860',k); pu=mixc('6f86c8','8f6cff',k); crystal(T,(0,0,0),(0,1,0),.21*sc,.045*sc,'g',pu,.30+.32*k,3,7); [crystal(T,(.022*np.cos(i*2.1),-.02,.022*np.sin(i*2.1)),(np.cos(i*2.1)*.5,1,np.sin(i*2.1)*.5),.11*sc,.018,'g',pu,.25+.3*k,i,5) for i in range(3)]
        if part!='core':
            for i in range(2+(t>=1)+(t>=4)): ax=[(0,1,.25),(1,.2,.3),(.3,.25,1),(1,-.6,.2)][i]; hoop(T,(0,0,0),ax,(.150+.012*i)*sc,.0052,br,**st); u=un(np.cross(ax,[.2,1,.4])); [T.rod(u*q*(.148+.012*i)*sc,u*q*(.195+.012*i)*sc,.009,.001,'g',br,'steel',8,**st) for q in(-1,1)]
            T.rod((0,-.16*sc,0),(0,-.24*sc,0),.010,.001,'g',br,'steel',8,**st); T.rod((0,.16*sc,0),(0,.21*sc,0),.008,.002,'g',br,'steel',8,**st)
            for i in range(3+t): a=i/(3+t)*2*np.pi; P=np.array([np.cos(a)*.15*sc,-.03,np.sin(a)*.15*sc]); T.rod(P,P-[0,.07+.02*(i%2),0],.0022,.0022,'g',br,'steel',5,**st); T.blob(P-[0,.095+.02*(i%2),0],(.008,.020,.003),'g',br,'steel',p=4,**st)
    elif fam=='verdict':
        wd=mixc('3a3842','4c5468',k); si=mixc('9aa6b6','e4edf8',k); ic=mixc('b4d0ea','8ad0ff',k); up=np.cross(D_,[1.,0,0]); up=up if up[1]<0 else -up
        T.rod(-D_*.72,D_*.70,.0135,.0145,'g',wd,'steel',12,rough=.5,metal=.6)
        for z in(-.60,-.30,.22,.45,.66): T.rod(D_*(z-.018),D_*(z+.018),.0195,.0195,'g',si,'steel',12,**st)
        crystal(T,-D_*.80,-D_,.20*sc,.022,'g',ic,.16+.3*k,2,5); T.blob(D_*.72,(.030,.034,.040),'g',si,'steel',**st); T.blob(D_*.72+[.022,0,0],(.010,.014,.014),'g','7ac8ff','steel',glow=.25+.35*k,rough=.15); T.blob(D_*.72-[.022,0,0],(.010,.014,.014),'g','7ac8ff','steel',glow=.25+.35*k,rough=.15)
        crystal(T,D_*(.92+.02*t),D_,.42*sc,.036*sc,'g',ic,.18+.28*k,4,4); crescent(T,D_*.80+up*-.02,D_,-up,.150*sc,-1.35,1.05,.075*sc,.010,'g',ic,glow=.10+.25*k,sharp=.45,rough=.16,metal=.2); crescent(T,D_*.74,D_,up,.105*sc,-.7,1.5,.050*sc,.008,'g',si,sharp=.5,**st)
        for i in range(t): crystal(T,D_*(.74+.03*i)+up*(.05+.012*i)*(1 if i%2 else -1),D_+up*(1.2 if i%2 else -1.2),.10+.012*i,.012,'g',ic,.2+.3*k,10+i,4)
    elif fam=='thornheart': # held in the left hand; the limbs lie across the forearm
        U=un(np.cross([1.,0,0],L_)); U=U if U[2]>0 else -U; F_=L_; br=mixc('5a4430','8a6a42',k); go=mixc('b8c860','ffd860',k); g=np.random.default_rng(3); H=.62*sc
        for q in(-1,1):
            s=np.linspace(0,1,12); P=U*q*(H*np.sin(s*1.35)/np.sin(1.35))[:,None]+F_*(.085-.02*s-.21*s**2.2+.07*np.clip(s-.86,0,1)/.14)[:,None]
            for b in range(2):
                tw=np.array([[.007*np.cos(i*1.3+b*np.pi),0,0] for i in range(12)])+F_*np.array([.007*np.sin(i*1.3+b*np.pi) for i in range(12)])[:,None]; [T.rod(P[i]+tw[i],P[i+1]+tw[i+1],.013*(1-.75*s[i]),.013*(1-.75*s[i+1]),'g',br,'bark',7) for i in range(11)]
            for i in range(2,11,2 if t<3 else 1): d=un(F_*g.uniform(.4,1)+U*q*.6+np.array([g.uniform(-.8,.8),0,0])); T.rod(P[i],P[i]+d*(.04+.006*t),.005,.0008,'g',br,'bark',5)
            for i in range(3+t): j=int(g.integers(2,11)); d=un(F_*g.uniform(.2,1)+np.array([g.uniform(-1,1),g.uniform(-.3,.3),0])); T.blob(P[j]+d*.024,(.009,.021,.0025),'g',mixc('4a6a34',go,.25+.6*k*(i%2)),'linen',arc(np.array([0,1.,0]),d),8,2,glow=gl*.5*(i%2),rough=.7)
            tip=P[-1]; T.rod(tip,-F_*.075,.0016,.0016,'g',go,'linen',5,glow=max(.12,gl*.8),rough=1)
            if t>=2: # a line of light grows through the wood
                [T.rod(P[i]+F_*.012,P[i+1]+F_*.012,.0035,.0035,'g',go,'steel',5,glow=gl,rough=1) for i in range(1,10)]
        T.rod(-U*.07,U*.07,.017,.017,'g','3a281a','leather'); T.blob(F_*.10,(.016,.026,.018),'g','ffc860','steel',arc(np.array([0,1.,0]),U),glow=.25+.35*k,rough=.2)
        for i in range(2+t): a=i*2.1; c=U*(.16+.09*i)*(1 if i%2 else -1)+F_*.05; [T.blob(c+(np.array([1,0,0])*np.cos(a+x)+U*np.sin(a+x))*.012+F_*.006,(.0065,.013,.003),'g','efeadb','linen',axr(F_,x+a),6,2,rough=.7) for x in np.arange(5)/5*2*np.pi] if t>=1 else 0
    elif fam=='souleater': # a black crescent with a small lantern hanging in it
        m=mixc('38353f','6a6578',k); re=mixc('a03048','ff4a68',k); u,v=np.array([0,1.,0]),np.array([0,0,1.]); crescent(T,(0,0,0),u,v,.215*sc,.55,5.75,.090*sc,.017,'g',m,m=40,**st); crescent(T,(0,0,0),u,v,.222*sc,.8,5.5,.012,.0195,'g',re if t else '6a6578',glow=gl,m=30,rough=.7,metal=0 if t else 1)
        for i in range(7+t): a=1.0+i*(4.3/(6+t)); d=u*np.cos(a)+v*np.sin(a); T.rod(d*.235*sc,d*(.275+.014*(i%2)+.004*t)*sc,.011,.001,'g',m,'steel',7,**st)
        top=u*.19*sc; chain(T,top,top-[0,.10,0],'g',.0045,0,'8c8792',7); hoop(T,(0,.055,0),(1,0,0),.030,.0025,'8c8792',**st); hoop(T,(0,.055,0),(0,0,1),.030,.0025,'8c8792',**st); T.blob((0,.055,0),(.015,.022,.015),'g',re if t>1 else 'e8e4f4','steel',glow=.40+.22*k,rough=.2); T.rod((0,.025,0),(0,-.01,0),.004,.001,'g','8c8792','steel',6,**st)
        for i in range(t): a=2.2+i*.9; d=u*np.cos(a)+v*np.sin(a); crystal(T,d*(.34+.02*i)+np.array([.03*(-1)**i,0,0]),d+u*.4,.055,.010,'g',m,gl*.3,i,4)
    elif fam=='dawnbinders': # linked golden blades, hanging from the wrist in one long curve
        go=mixc('9a7c46','ffd890',k); iv=mixc('bdb6a6','f4eee0',k); q=1 if part=='L' else -1; n=6+t//2; P=[]; d=un(np.array([q*.18,-.75,.55])); c=np.zeros(3)
        hoop(T,(0,.0,0),L_,.046,.0065,go,**st)
        for i in range(n+1): P.append(c.copy()); c=c+d*(.098-.004*i); d=un(d+np.array([q*.12*np.cos(i*.9),.30 if i>2 else -.02,-.26 if i<3 else .10]))
        P=np.array(P)
        for i in range(n):
            a,b=P[i],P[i+1]; x=un(b-a); w_=.017+.010*np.sin(np.pi*(i+.7)/n); last=i==n-1; Rm=arc(np.array([0,1.,0]),x); L=np.linalg.norm(b-a); T.lathe([(.001,0),(w_,L*.22),(w_*1.05,L*.55),(.001,L*(1.5 if last else .96))],a,'g',iv if i%2 else go,'steel',4,Rm,sq=(1,.22),**st); T.blob(a,(.009,)*3,'g',go,'steel',**st); T.blob(a+x*L*.42,(w_*.36,w_*.36,w_*.34),'g','ffdf90','steel',Rm,8,glow=max(.10,gl),rough=.3)
        for i in range(1,n,2): T.rod(P[i],P[i]-[0,.045,0],.0018,.0018,'g',go,'steel',5,**st); T.blob(P[i]-[0,.062,0],(.006,.016,.003),'g',go,'steel',p=4,**st)
    return T
FAMS=dict(nighthooks='LR',worldheart='LR',aether=' ',verdict=' ',thornheart=' ',souleater=' ',dawnbinders='LR')
HEROES=['draven','ragnar','azrael','seraphina','lyra','ravenna','celestia']
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n in HEROES: p=hero(n); p.save(n,OUT); print(n,'grip',grip(p).round(3)-p.j['haR'].round(3))
        else:
            for t in range(6):
                for q in FAMS[n]: weapon2(n,t,q.strip()).save(f'{n}{t}{q.strip().lower()}',OUT)
