"""Cursed Wasteland: ash plains, dead trees, Lastlight inside an old abbey wall, the Fallen Archive, three leaning towers, the Waiting Abbey, the seven seals, the Street of Doors and the Hollow Sky Terrace.
Written to /home/claude/araw. Tools come from valley.py, caldera.py, underworld.py and peaks.py. It lies at x - 14000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=open(HERE+'/valley.py').read(); CSRC=open(HERE+'/caldera.py').read(); USRC=open(HERE+'/underworld.py').read(); PSRC=open(HERE+'/peaks.py').read()
exec(SRC[:SRC.index('STREAM=curve')]); GX=-14000; OUT='/home/claude/araw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(81); rnd=random.Random(81)
STREAM=curve([(-360,-64),(-250,-48),(-150,-72),(-70,-52),(0,-56),(70,-66),(140,-46),(230,-70),(360,-52)])
TARNS=[(158,28,17),(-84,-210,12)]
ARCH=(-150,-14); ABBEY=(150,-118); TOWERS=[(-134,-156,9.),(140,108,8.),(-196,104,8.)]; POSTS=[(66,-104),(-66,-112),(92,56)]
LOOK=[(212,60,-1.9),(-206,-226,2.2),(206,-194,-.9)]; SEALS=(0,-146); FIELD=(-122,96)
ROADS=[curve([(0,196),(7,150),(-6,114),(0,84),(0,30),(0,-36),(0,-60),(0,-86),(8,-112),(0,-134),(0,-160),(0,-186),(0,-228),(0,-254),(0,-272),(0,-284)]),
 curve([(8,-112),(60,-108),(108,-124),(142,-108)]),curve([(0,-134),(-56,-142),(-100,-158),(-128,-148)]),curve([(-34,40),(-74,64),(-100,84),(-122,92)]),curve([(-34,30),(-74,28),(-104,8),(-124,-10)]),
 curve([(34,50),(84,60),(116,90),(134,102)]),curve([(142,-108),(184,-146),(202,-188)]),curve([(-128,-148),(-176,-186),(-202,-220)]),curve([(134,102),(186,92),(208,64)]),curve([(-122,92),(-160,104),(-188,102)])]
CAT=(0,-300); TY=8.6
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def terrain():
    e=np.hypot(X/298,(Z+128)/316)+(fb(5,740)-.5)*.34; rg=1-abs(2*fb(7,703,4)-1); v=fb(16,704,3); h=2.3+1.1*fb(30,705,3)+9*ss(.55,.80,v)*(.5+.5*rg)+.35*np.sin(X*.16+Z*.09+4*fb(6,706,2))
    h+=ss(.80,1.22,e)*(8+44*rg*fb(9,721,4)+16*fb(24,722,3))
    for x,z,r,A in((212,60,24,11),(-206,-226,24,12),(206,-194,24,11),(-88,-60,26,9),(96,-26,24,8),(70,-168,18,7),(-64,-206,20,6),(60,-216,24,10),(-92,150,26,9),(98,150,26,10),(-226,40,30,13),(44,-92,14,5)): h+=A*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r))
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,186,12,20,2.4); flat(*ARCH,30,14,3.2); flat(*ABBEY,26,14,3.4); flat(*SEALS,15,9,3.); flat(*FIELD,22,16,2.6)
    for x,z,r in TOWERS: flat(x,z,r+4,10,4.)
    q=np.maximum(np.abs(X)-46,np.maximum(Z-94,-30-Z)); n=(fb(30,577,2)-.5)*3.; w=1-ss(0,12,q+n); h=h*(1-w)+2.6*w
    for x,z in POSTS: flat(x,z,5,8,3.)
    for x,z,_ in LOOK: flat(x,z,6,8,gy(h,x,z))
    road=np.minimum.reduce([seg(r) for r in ROADS]); s=seg(STREAM); q=s+n; bank=1-ss(8,30,q); h=h*(1-bank)+np.minimum(h,1.6)*bank; k=1-ss(4.,9.,q); h=h*(1-k)+(-2.4)*k
    for x,z,r in TARNS: q=np.hypot(X-x,Z-z)+n*1.2; bank=1-ss(r+2,r+22,q); h=h*(1-bank)+np.minimum(h,1.8)*bank; k=1-ss(r-3,r+3,q); h=h*(1-k)-1.9*k
    hb=cv2.GaussianBlur(h,(0,0),8); w=1-ss(2.6,6.5,road); h=h*(1-w)+np.where(s<11,1.9,np.clip(hb,1.5,44))*w; w=1-ss(4.8,8.5,road); w=w*(np.abs(Z+218)<34); h=h*(1-w)+3.0*w
    q=ss(6.8,11.5,np.abs(X))*(1-ss(16,44,np.abs(X)+(fb(12,741,2)-.5)*14))*(1-ss(26,40,np.abs(Z+218))); h=h+q*(9+6*rg) # the walls of the street
    q=np.hypot(X-CAT[0],Z-CAT[1]); w=1-ss(29,33.5,q+n*.2); w2=(1-ss(6,12,np.abs(X)))*(Z>-300)*(Z<-252); ramp=3.+(TY-3.)*ss(-253,-272,Z); hole=(1-ss(48,84,q))*np.where(Z>-268,0,1); h=h*(1-hole)+(.9+.8*fb(40,744,2))*hole; h=h*(1-w)+TY*w; h=h*(1-w2)+ramp*w2 # a terrace that stands alone
    return h,road,s
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'astone':.45,'slab':.5,'banner':.5,'marble':.45,'moss':.4,'slate':.55})
i=CSRC.index('# ------------------------------------------------------------- Emberforge'); exec(CSRC[i:CSRC.index('HOUSES=[')])
put0=put; MAP={'magma':'lit','basalt':'astone','dstone':'astone','stone':'astone','snow':None,'ice':None,'glac':None}
def put(mat,*a,**k):
    m=MAP.get(mat,mat)
    if m: put0(m,*a,**k)
i=USRC.index('def beam('); exec(USRC[i:USRC.index('def headframe(')])
i=PSRC.index('def cloth('); exec(PSRC[i:PSRC.index('def icicles(')])
def icicles(*a,**k): pass
i=PSRC.index('def deck('); exec(PSRC[i:PSRC.index('def heap(')]); i=PSRC.index('def lamp_('); exec(PSRC[i:PSRC.index('def glacier(')])
def parch(t,x,y,z,w,rise,th=.5,d=.7,mat='dstone',cut=1.,n=6,ax=0): # a pointed arch; cut<1: the right half has fallen
    for s in(-1,1):
        P=[]
        for k in range(n+1): u=k/n*(1. if s<0 else cut); a=u*1.05; X_=-s*0+s*(w/2)*(1-math.sin(a)/math.sin(1.05)*1.)+0; Y_=y+rise*(1-math.cos(a*1.5))/(1-math.cos(1.05*1.5))*.0+rise*math.sin(u*1.5708)**.9; P.append((x+X_,Y_,z) if ax==0 else (x,Y_,z+X_))
        [beam(t,mat,P[k],tuple(np.array(P[k+1])+(np.array(P[k+1])-np.array(P[k]))*.12),th) for k in range(len(P)-1)]
def rubble(x,z,n,r,s=1.): [box(At(x+rnd.uniform(-r,r),z+rnd.uniform(-r,r),rnd.random()*6),rnd.choice(['dstone','dstone','stone']),(0,.12*s,0),(rnd.uniform(.4,1.3)*s,rnd.uniform(.3,.7)*s,rnd.uniform(.4,.9)*s),rot('z',rnd.uniform(-.4,.4))) for _ in range(n)]
def rwall(x0,z0,x1,z1,h,th=1.1,win=0,step=4.2,broke=.5,sol=1,seed=0): # a wall of an old abbey: piers, pointed windows, and a top that has come down
    L=math.hypot(x1-x0,z1-z0); yw=math.atan2(x1-x0,z1-z0); n=max(1,int(round(L/step))); g=random.Random(seed+int(x0*3+z0)); b=L/n
    hs=[h*(1-broke*g.random()**1.5) for _ in range(n+1)]
    for k in range(n+1): f=k/n; t=At(x0+(x1-x0)*f,z0+(z1-z0)*f,yw); box(t,'dstone',(0,hs[k]/2-1,0),(th*1.35,hs[k]+2,1.0)); box(t,'dstone',(th*.95,hs[k]*.28-1,0),(th*.9,hs[k]*.56+2,.8)); hs[k]>h*.8 and cyl(t,'dstone',(0,hs[k],0),.42,.02,1.9,4)
    for k in range(n):
        f=(k+.5)/n; t=At(x0+(x1-x0)*f,z0+(z1-z0)*f,yw); m=min(hs[k],hs[k+1]); s=b*1.02
        if win and m>h*.52: box(t,'dstone',(0,.45,0),(th,2.9,s)); parch(t,0,m*.55,0,b-1.2,m*.30,.42,ax=1); [box(t,'dstone',(0,m*.42,q*(b/2-.65)),(th*.8,m*.5,.5)) for q in(1,-1)]; box(t,'dstone',(0,m*.92,0),(th,m*.14,s)); beam(t,'dstone',(0,1.6,0),(0,m*.8,0),.16)
        else: q=m*g.uniform(.45,1.); box(t,'dstone',(0,q/2-1,0),(th,q+2,s)); box(t,'dstone',(0,q+.1,s*.2),(th*.9,.7,s*.4),rot('x',.1))
    t=At((x0+x1)/2,(z0+z1)/2,yw); sol and solid(t,0,0,th*.75,L/2)
def facade(x,z,yaw,w,h,broke=.8,rose=True): # the west front: a great arch, a round window with nothing in it
    t=At(x,z,yaw); [box(t,'dstone',(s*w*.40,h*.5*q-1,0),(w*.17,h*q+2,2.0)) or cyl(t,'dstone',(s*w*.40,h*q,0),w*.07,.05,h*.30*q,6) for s,q in((-1,1.),(1,broke))]; [solid(t,s*w*.40,0,w*.09,1.1) for s in(-1,1)]; [box(t,'dstone',(s*w*.255,h*.24-1,0),(w*.13,h*.48+2,1.4)) or solid(t,s*w*.255,0,w*.07,.8) for s in(-1,1)]
    parch(t,0,h*.30,0,w*.36,h*.24,.62); parch(t,0,h*.30,.5,w*.30,h*.20,.36); box(t,'dstone',(-w*.05,h*.60,0),(w*.62,h*.10,1.3))
    if rose:
        c=h*.80; r=h*.155
        for k in range(20): a=k/20*math.tau; (a<4.4 or a>5.5) and beam(t,'dstone',(math.sin(a)*r,c+math.cos(a)*r,0),(math.sin(a+.36)*r,c+math.cos(a+.36)*r,0),.42)
        for k in range(8): a=k/8*math.tau; k not in(6,) and beam(t,'dstone',(0,c,0),(math.sin(a)*r,c+math.cos(a)*r,0),.12)
        [box(t,'dstone',(s*(r+w*.05),h*.78,0),(w*.09,h*.32,1.2)) for s in(-1,)]
    rubble(x,z+3,9,w*.4,1.1)
def rhouse(x,z,yaw,w,d,fl=1,kind='home',col=0): # reused masonry below, planks above, a patched roof that leans
    t=At(x,z,yaw); F=.35; hw,hd=w/2,d/2; h=2.9*fl; V=1.4; g=random.Random(int(x*7+z))
    box(t,'dstone',(0,F/2-.6,0),(w+.3,F+1.2,d+.3)); box(t,'dstone',(0,F+1.35,0),(w,2.7,d)); fl>1 and box(t,'wood',(0,F+2.7+1.45,0),(w+.25,2.9,d+.25)); 
    for a in(1,-1):
        for b in(1,-1): box(t,'dstone',(a*(hw+.10),F+1.15,b*(hd+.10)),(.75,2.7+g.uniform(-.4,.6),.75)); box(t,'stone',(a*(hw+.18),F+.45,b*(hd+.18)),(1.0,1.0,1.0))
    box(t,'dark',(0,F+1.1,hd+.02),(1.3,2.2,.08)); [box(t,'dstone',(s*.86,F+1.1,hd+.10),(.34,2.2,.42)) for s in(1,-1)]; parch(t,0,F+2.05,hd+.12,1.9,.9,.30); box(t,'wood',(0,F-.04,hd+V/2),(2.4,.12,V))
    for ax,sg,L in((0,1,w),(0,-1,w),(1,1,d),(1,-1,d)):
        c=hd if ax==0 else hw; o=lambda a,b,q:(a,b,sg*q) if ax==0 else (sg*q,b,a); s_=lambda a,b,q:(a,b,q) if ax==0 else (q,b,a); n=max(2,int(L/3.))
        for f_ in range(fl):
            for i in range(n):
                a=-L/2+L*(i+.5)/n
                if ax==0 and sg==1 and abs(a)<1.8 and f_==0: continue
                if g.random()<.72: box(t,'lit',o(a,F+1.6+f_*2.8,c+.10),s_(.62,1.1,.05)); [box(t,'dstone' if f_==0 else 'timber',o(a+q*.42,F+1.6+f_*2.8,c+.12),s_(.20,1.3,.22)) for q in(1,-1)]; box(t,'dstone' if f_==0 else 'timber',o(a,F+2.28+f_*2.8,c+.12),s_(1.0,.22,.24)); box(t,'timber',o(a,F+1.6+f_*2.8,c+.14),s_(.05,1.1,.05)); box(t,'dstone' if f_==0 else 'timber',o(a,F+.95+f_*2.8,c+.14),s_(1.0,.14,.30))
    solid(t,0,0,hw+.15,hd+.15); top(t,0,hd+V/2,1.2,V/2+.1,lambda a,b:np.full(a.shape,F)); Hr=1.9+d*.22; y=F+h-.05; a_,b_=hw+.65,hd+.75
    for s in(1,-1):
        grid(t,'slate' if s*col>=0 else 'wood',lambda u,v:[(u*2-1)*a_,y+Hr*v-.10*math.sin(u*3.1)*(1-v),s*b_*(1-v)],9,5,flip=s<0,two='timber')
        for k in range(4): u=g.uniform(.1,.9); v=g.uniform(.12,.75); box(t,g.choice(['wood','timber','hay']),((u*2-1)*a_,y+Hr*v+.09,s*b_*(1-v)),(g.uniform(.8,1.8),.07,g.uniform(.7,1.3)),rot('x',s*math.atan2(Hr,b_)))
    for e in(1,-1): [grid(t,'wood',lambda u,v:[e*(hw+.1),y-.05+(Hr*.96)*v,(u*2-1)*(hd+.1)*(1-v)],4,3,flip=f) for f in(False,True)]; [beam(t,'timber',(e*(a_-.02),y-.10,q*b_),(e*(a_-.02),y+Hr+.35,-q*.3),.13) for q in(1,-1)]
    top(t,0,0,a_,b_,lambda lx,lz:y+.1+Hr*np.clip(1-np.abs(lz)/b_,0,1))
    [box(t,'timber',(s*1.5,1.25,hd+V+.1),(.13,2.5+F,.13)) for s in(1,-1)]; grid(t,'wood',lambda u,v:[(u*2-1)*1.8,F+2.75-.45*v,hd+(V+.35)*v],4,2,two='timber') if fl<2 or 1 else None
    cx_=hw*.5; box(t,'dstone',(cx_,y+Hr*.6,-d*.15),(.95,Hr*1.2+1.,.95)); box(t,'dstone',(cx_,y+Hr*1.2+.5,-d*.15),(1.15,.2,1.15))
    if g.random()<.5: s=g.choice([1,-1]); q=y-.2; grid(t,'banner' if col>=0 else 'cloth_r',lambda u,v:[s*hw*.62+(u-.5)*.95,q-2.1*v-.12*math.sin(u*9)*v,hd+.32+.08*math.sin(v*5)],4,6,two='banner'); beam(t,'timber',(s*hw*.62-.6,q+.03,hd+.32),(s*hw*.62+.6,q+.03,hd+.32),.08)
    f=np.array([math.sin(yaw),0,math.cos(yaw)]); p=np.array([x,0,z])+f*(hd+.08); DOORS.append([round(p[0]+GX,3),round(t.y+F,3),round(p[2],3),round(yaw,4)]); q=p+f*.95; PLACES.append([kind,q[0]+GX,0.,q[2],yaw])
    for s in(1,-1): lx=s*1.5; cyl(t,'lit',(lx,F+1.75,hd+V+.24),.11,.13,.32,8); cyl(t,'iron',(lx,F+2.07,hd+V+.24),.16,.03,.12,8)
    if rnd.random()<.6: s=rnd.choice([1,-1]); [box(t,'wood',(s*(hw+.75),.32+.6*(k//2),-hd*.4+.75*(k%2)),(.62,.6,.62),rot('y',.2*k)) for k in range(3)]
    if kind in('home','inn9') and rnd.random()<.8: p=t.go(np.array([[cx_,y+Hr*1.2+.9,-d*.15]]))[0]; PLACES.append(['smoke',p[0]+GX,p[1],p[2]])
    return t
def isle(x,z,y,r,k=0): # a piece of ground that forgot to fall
    g=random.Random(k*13+int(x)); t=At(x,z,g.random()*6,y); q=[g.uniform(.75,1.2) for _ in range(9)]; grid(t,'dstone',lambda u,v:[math.cos(-u*math.tau)*r*q[int(u*9)%9]*(1-v)**.6,-v*r*1.5*(1+.2*math.sin(u*25)),math.sin(-u*math.tau)*r*q[int(u*9)%9]*(1-v)**.6],9,5,flip=True); grid(t,'dstone',lambda u,v:[math.cos(-u*math.tau)*r*q[int(u*9)%9]*v,.02,math.sin(-u*math.tau)*r*q[int(u*9)%9]*v],9,2,flip=True); g.random()<.5 and [box(t,'dstone',(s*r*.3,1.2,0),(.6,2.6+s*.5,.6)) for s in(1,-1)]
def fly(x,z,n,r,y0,y1,s=1.): # stones that hang in the air
    for _ in range(n): t=At(x+rnd.gauss(0,r),z+rnd.gauss(0,r),rnd.random()*6,rnd.uniform(y0,y1)); box(t,'dstone',(0,0,0),(rnd.uniform(.4,2.)*s,rnd.uniform(.3,1.1)*s,rnd.uniform(.4,1.5)*s),rot('z',rnd.uniform(-1.,1.))@rot('x',rnd.uniform(-1.,1.)))
def disc(t,mat,r,y,n=56): # a paved circle, laid in straight rows
    P=[[0,y,0]]+[[math.sin(i/n*math.tau)*r*k,y,math.cos(i/n*math.tau)*r*k] for k in(.33,.66,1.) for i in range(n+1)]; I=[q for i in range(n) for q in(0,2+i,1+i)]
    for k in range(2): a=1+k*(n+1); b=a+n+1; I+=[q for i in range(n) for q in(a+i,a+i+1,b+i,a+i+1,b+i+1,b+i)]
    P=np.array(P,float); put(mat,t.go(P),np.tile([0,1.,0],(len(P),1)),P[:,[0,2]],I)
# ------------------------------------------------------------- Lastlight: a village inside a wall that was once a church
HOUSES=[(-14,66,math.pi/2,8.6,6.0),(14,68,-math.pi/2,8.0,6.0),(-14.5,51,math.pi/2,8,5.8),(15.5,50,-math.pi/2,10,7.0,2,'names'),(-16.5,30,math.pi/2,12.6,8.0,2,'inn9'),(-14.5,11,math.pi/2,8.4,6.0),(14.5,20,-math.pi/2,8,6.0),(14.5,4,-math.pi/2,8,5.8),(-14.5,-5,math.pi/2,8,5.8),(-14.5,-20,math.pi/2,8,5.8),(14.5,-13,-math.pi/2,8.2,5.8),
 (-37,62,1.75,8.2,6.0),(-39,48,1.6,8,5.8),(-39,14,1.5,8.2,6.0),(-36,-2,1.2,8,5.8),(37,64,-1.8,8.2,6.0),(39,50,-1.65,8,5.8),(39,18,-1.5,8.4,6.0),(0,85,math.pi,9.6,6.2,2),(-26,83,2.7,8,5.8),(26,84,-2.75,8.2,6.0),(39,33,-1.57,8,5.8),(-39,31,1.57,8,5.8),(36,0,-1.3,8,5.8)]
for q in HOUSES: rhouse(*q[:5],*(q[5:] or (1,)),**({'col':rnd.choice([-1,0,1])}))
for x,z in((-4.6,58),(4.6,46),(-4.6,44),(4.6,14),(-4.6,-6),(4.6,-22),(-4.6,-32),(4.6,74),(-30,41.6),(30,41.6),(-28,6),(28,10),(6,102),(-5,-46),(5,-70),(-5,-92),(14,-112),(-6,-128),(6,-172),(10,150),(62,-104),(106,-118),(-60,-148),(-98,-152),(-74,58),(-74,34),(-104,14),(82,64),(112,84),(-150,98)): lamp_(x,z)
STALLS=[(7.6,28,-1.3),(-7.4,20,1.2),(8.,14,-1.5),(-8,56,1.6)]
for n_,(x,z,yw) in enumerate(STALLS):
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.6,.1,1.2)); box(t,'timber',(0,.4,.5),(2.5,.75,.06)); [box(t,'timber',(a*1.3,1.25+.2*(b<0),b*.6),(.09,2.5+.4*(b<0),.09)) for a in(1,-1) for b in(1,-1)]; cloth(t,['banner','hay','linenw'][n_%3],-1.6,1.6,-1.0,1.2,2.95,2.4,.22); solid(t,0,0,1.3,.65); [cyl(t,rnd.choice(['ochre','hay','red','plaster']),(-1.05+i%5*.52,.85,-.25+(i//5)*.45),.20,.18,.12,9) for i in range(10)]
# the Last Light: a tall lantern that has never been out
t=At(0,36,0); [cyl(t,'dstone',(0,-.2+.34*k,0),2.3-.42*k,2.2-.42*k,.42,12) for k in range(3)]; cyl(t,'dstone',(0,.8,0),.62,.42,4.6,8); cyl(t,'iron',(0,5.3,0),.9,1.0,.14,8); [beam(t,'iron',(math.sin(a)*.86,5.4,math.cos(a)*.86),(math.sin(a)*.62,7.3,math.cos(a)*.62),.08) for a in np.arange(8)*.7854]; cyl(t,'lit',(0,5.45,0),.55,.42,1.6,10); cyl(t,'iron',(0,7.3,0),.98,.06,.95,8); ring_(0,36,2.1); PLACES.append(['glow',GX,8.2,36.])
[box(At(math.sin(a)*3.1,36+math.cos(a)*3.1,a),'stone',(0,.25,0),(.42,.5,.42)) for a in np.arange(12)*.5236+.2] # small stones, one for everybody they wait for
# the wall round it, with teeth missing, and two gates
for a0,b0,a1,b1 in((-6,-37.5,-47,-37.5),(6,-37.5,47,-37.5),(-52,-36,-52,25),(-52,46,-52,96),(52,-36,52,44),(52,54,52,96),(-6,104,-46,104),(6,104,46,104)): rwall(a0,b0,a1,b1,6.6,1.3,(a0+int(b0))%2==0,4.6,.55,seed=5)
for z in(104,-37.5):
    t=At(0,z,0); [box(t,'dstone',(a*5.2,3.4,0),(1.9,8.8,2.2)) or cyl(t,'dstone',(a*5.2,7.7,0),1.15,.05,2.8,4) or solid(t,a*5.2,0,1.,1.15) for a in(1,-1)]; parch(t,0,4.6,0,8.8,2.6,.95); box(t,'iron',(0,7.0,0),(6.,.10,.10)); [cyl(t,'iron',(-3.1+.62*k,5.6,0),.05,.05,1.9,5) for k in range(11)]; [grid(t,'banner',lambda u,v:[s*5.2+(u-.5)*1.1,6.2-3.*v,1.2+.10*math.sin(v*6+u*4)],4,6,two='banner') for s in(1,-1)]
facade(0,-34.5,0,1,.1,1.,False) if False else None
# the chapel that is the clinic: three arches still standing behind the northern houses
for z in(-26,-22,-18): t=At(27,z,0); [box(t,'dstone',(s*4.2,2.6,0),(.9,6.4,.9)) or solid(t,s*4.2,0,.5,.5) for s in(1,-1)]; parch(t,0,5.4,0,8.4,3.6,.6,cut=1. if z<-20 else .55)
t=At(27,-28.6,0); box(t,'dstone',(0,.5,0),(3.2,1.,1.2)); solid(t,0,0,1.6,.6); [cyl(t,'plaster',(-1.2+.3*k,1.0,.1*(k%2)),.05,.05,.22+.1*(k%3),6) or cyl(t,'lit',(-1.2+.3*k,1.24+.1*(k%3),.1*(k%2)),.03,.0,.10,5) for k in range(9)]; PLACES.append(['glow',27+GX,3.9,-27.])
# the bridge: two arches of the old aqueduct, and planks where the third was
for k in range(26): z=-48-k*.62; t=At(0,z,0,1.9); (k<9 or k>17) and box(t,'dstone',(0,-.02,0),(5.6,.30,.66)) or box(t,rnd.choice(['wood','timber']),(rnd.uniform(-.1,.1),.08,0),(5.2,.12,.54),rot('y',rnd.uniform(-.05,.05)))
for s in(1,-1): t=At(0,-56,0,1.9); [box(t,'dstone',(s*2.75,.45,q),(.4,1.1,3.)) for q in(-6.4,6.4)]; beam(t,'hay',(s*2.6,1.,4.8),(s*2.6,.8,0),.06); beam(t,'hay',(s*2.6,.8,0),(s*2.6,1.,-4.8),.06); solid(t,s*2.8,0,.14,8.2)
[box(At(0,z,0,1.9),'dstone',(0,-2.6,0),(5.,5.,1.6)) for z in(-52,-60)]; top(At(0,-56,0,1.9),0,0,2.6,8.4,lambda a,b:np.full(a.shape,.15))
# ------------------------------------------------------------- the Fallen Archive
ax_,az_=ARCH; facade(ax_+17,az_,math.pi/2,17,17,.72); rwall(ax_+15,az_-9,ax_-19,az_-9,10,1.3,1,5.,.5,seed=2); rwall(ax_+15,az_+9,ax_-19,az_+9,10,1.3,1,5.,.75,seed=4); rwall(ax_-20,az_-9,ax_-20,az_+9,11,1.3,1,4.5,.4,seed=9)
SH=[(-10,-5.6),(-3,-5.6),(4,-5.6),(-13,5.4),(-6,5.4),(8,5.2)]
for k,(a,b) in enumerate(SH): # shelves, and the books that did not run
    t=At(ax_+a,az_+b,0); L_=k in(2,4); r_=rot('z',.0) if not L_ else rot('x',.5); box(t,'timber',(0,1.5-.4*L_,0),(4.6,.10,.9),r_); 
    if not L_: [box(t,'timber',(s*2.3,1.6,0),(.12,3.4,.9)) for s in(1,-1)]; [box(t,'wood',(0,.3+.85*j,0),(4.5,.08,.85)) for j in range(4)]; [box(t,rnd.choice(['red','green','ochre','timber','hay']),(-2.1+.21*i,.60+.85*j,.1),(.15,rnd.uniform(.4,.62),.5),rot('z',rnd.uniform(-.12,.12))) for j in range(4) for i in range(21) if rnd.random()<.55]; solid(t,0,0,2.3,.5)
    else: [box(t,rnd.choice(['red','green','ochre','hay']),(rnd.uniform(-2.4,2.4),.10,rnd.uniform(.4,2.)),(.3,.10,.44),rot('y',rnd.random()*3)) for _ in range(16)]
PAGES=[(ax_-15.5,az_-1),(ax_+.5,az_+1.5),(ax_+10,az_-2.5)]; fly(ax_,az_,22,8,7,19,.8); rubble(ax_,az_,16,13); [lamp_(ax_+a,az_+b,1.) for a,b in((12,3.6),(-8,1.2),(-17,5))]
# ------------------------------------------------------------- the Waiting Abbey: beds, and nobody in them
bx,bz=ABBEY; facade(bx-15,bz,-math.pi/2,15,15,.9); rwall(bx-13,bz-8,bx+17,bz-8,9,1.3,1,5.,.4,seed=12); rwall(bx-13,bz+8,bx+17,bz+8,9,1.3,1,5.,.6,seed=14); rwall(bx+18,bz-8,bx+18,bz+8,12,1.3,0,4.,.35,seed=15)
for i in range(6):
    for s in(1,-1): t=At(bx-8+i*4.2,bz+s*5.2,0); box(t,'timber',(0,.35,0),(1.2,.18,2.1)); box(t,'linenw',(0,.50,0),(1.1,.16,2.)); box(t,'plaster',(0,.62,-s*-.75),(.7,.16,.4)); box(t,'timber',(0,.6,s*1.05),(1.25,.9,.08)); solid(t,0,0,.6,1.05)
t=At(bx+14,bz,-math.pi/2); box(t,'dstone',(0,.55,0),(3.2,1.1,1.1)); solid(t,0,0,1.6,.6); lamp_(bx+11,bz-3,1.); lamp_(bx-10,bz+2.6,1.); fly(bx,bz,12,8,9,17,.8)
# ------------------------------------------------------------- three towers that lean, with something growing in them
for i,(x,z,r_) in enumerate(TOWERS):
    hh=[24,17,20][i]; t=At(x,z,i*2.); ln=rot('z',[.10,-.13,.08][i]); r0=4.4
    for j in range(7):
        y0=j/7*hh; k=1-.05*j
        for m in range(14):
            a=m/14*math.tau; (j<5 or (m+j*2)%14<9) and box(t,'dstone',tuple(ln@np.array([math.sin(a)*r0*k,y0+hh/14,math.cos(a)*r0*k])),(2.05*k,hh/7+.05,.9),ln@rot('y',a),ao=rnd.uniform(.75,1.))
    [cyl(t,'crys_r',tuple(ln@np.array([math.sin(a)*(r0-.1),y,math.cos(a)*(r0-.1)])),.34,.02,rnd.uniform(1.2,2.8),5) for a,y in[(rnd.random()*6.28,rnd.uniform(0,hh*.8)) for _ in range(14)]]; ring_(x,z,5.); box(t,'dark',(0,1.4,4.75),(1.9,3.,.5)); parch(t,0,2.6,4.9,2.6,1.4,.42); fly(x,z,14,5,hh*.6,hh*1.5,.9); rubble(x,z,14,9); PLACES.append(['ember',x+GX+math.sin(i*2.)*6,4.,z+math.cos(i*2.)*6])
# ------------------------------------------------------------- the Waving Field: two hundred pairs of shoes, and one frame
fx,fz=FIELD; g=random.Random(3)
for k in range(110): a=g.random()*6.28; q=6+13*g.random()**.6; x,z=fx+math.cos(a)*q,fz+math.sin(a)*q; t=At(x,z,math.atan2(fx-x,fz-z)+g.uniform(-.2,.2)); [box(t,g.choice(['timber','bark','red','ochre']) if False else g.choice(['timber','wood','red']),(s*.10,.05,0),(.11,.10,.27)) for s in(1,-1)]
t=At(fx,fz-1,0); [box(t,'timber',(s*1.05,1.5,0),(.26,3.4,.4)) for s in(1,-1)]; box(t,'timber',(0,3.2,0),(2.6,.28,.44)); [solid(t,s*1.05,0,.16,.22) for s in(1,-1)]; [box(t,'dstone',(0,-.02-.12*k,0),(3.2+.7*k,.14,2.4+.7*k)) for k in range(2)]
for a in range(7): b=a/7*6.28+.4; lamp_(fx+math.sin(b)*17,fz+math.cos(b)*17,.8)
# ------------------------------------------------------------- the seven seals
SEAL=[]
for i in range(7):
    a=math.pi+(i-3)*.80; x,z=SEALS[0]+math.sin(a)*10.6,SEALS[1]+math.cos(a)*10.6; t=At(x,z,a+math.pi); SEAL.append([x+math.sin(a+math.pi)*1.6,z+math.cos(a+math.pi)*1.6,a+math.pi]) 
    if abs(x)<4.2: # the middle one stands in the road: it is a ring in the ground
        cyl(t,'dstone',(0,-.1,0),1.7,1.6,.16,16); continue
    grid(t,'dstone',lambda u,v:[math.cos(-u*math.tau)*(1.1-.35*v)*(1+.06*math.sin(u*25+v*5)),-1+(4.6+.3*(i%3))*v,math.sin(-u*math.tau)*(.6-.2*v)],14,8); [box(t,'dark',(math.sin(b)*.40,2.2+math.cos(b)*.40,.46),(.17,.08,.10),rot('z',-b)) for b in np.arange(16)*.3927]; solid(t,0,0,1.05,.65)
cyl(At(*SEALS,0),'dstone',(0,-.06,0),5.,4.9,.10,30); [box(At(SEALS[0]+math.sin(a)*7.6,SEALS[1]+math.cos(a)*7.6,a),'dstone',(0,-.02,0),(2.2,.10,.5)) for a in np.arange(18)*.349]
# ------------------------------------------------------------- the Street of Doors
DOOR=[[-6.2,-198,1],[6.2,-211,-1],[-6.2,-224,1],[6.2,-237,-1]]
for x,z,s in DOOR: t=At(x,z,s*math.pi/2); [box(t,'dstone',(q*1.35,1.6,-.1),(.5,3.9,.9)) for q in(1,-1)]; parch(t,0,3.3,-.1,3.2,1.2,.46); [solid(t,q*1.35,0,.26,.5) for q in(1,-1)]
SAFE=[(3.6,-198),(-3.6,-211),(3.6,-224),(-3.6,-237)]; [cyl(At(x,z,0),'dstone',(0,-.8,0),.62,.50,2.2,8) or ring_(x,z,.62) for x,z in SAFE] # posts to hold on to
for z in range(-190,-250,-7): [crag(s*10.4+rnd.uniform(-.6,.6),z+rnd.uniform(-2,2),rnd.uniform(1.4,2.2),rnd.uniform(6,11),'dstone',z+s,None,-.05*s,0,False) for s in(1,-1)]
fly(0,-218,40,14,12,26,1.)
# ------------------------------------------------------------- the Hollow Sky Terrace
cx,cz=CAT; t=At(cx,cz,0,TY)
disc(t,'slab',20.6,.05); [box(At(cx+math.sin(a)*21.4,cz+math.cos(a)*21.4,a,TY),'dstone',(0,.06,0),(2.35,.26,1.5)) for a in np.arange(60)*math.tau/60]
for r_ in(8.,14.5): [box(At(cx+math.sin(a)*r_,cz+math.cos(a)*r_,a,TY),'marble',(0,.03,0),(r_*.105,.07,.22)) for a in np.arange(60)*math.tau/60]
for i in range(16): # columns on the rim, some of them broken, some of them only half remembered
    a=(i+.5)/16*math.tau; x,z=cx+math.sin(a)*26,cz+math.cos(a)*26
    if abs(math.sin(a)*26)<7 and math.cos(a)>0: continue
    q=[11,4.5,9.5,11,3,7,11,11][i%8]; t=At(x,z,a,TY); box(t,'dstone',(0,.3,0),(2.4,1.4,2.4)); cyl(t,'dstone',(0,1.,0),.95,.80,q,12,flute=.06); q>10 and (box(t,'dstone',(0,q+1.2,0),(2.3,.5,2.3)) or fly(x,z,2,1.5,TY+q+3,TY+q+7,1.)); ring_(x,z,1.3); q<8 and box(t,'dstone',(1.5,q+2.6+.4*(i%3),0),(1.6,2.2,1.5),rot('z',.5)@rot('x',.3)) # the rest of it hangs above
    b=(i+1)/16*math.tau; X_,Z_=cx+math.sin(b)*26,cz+math.cos(b)*26; (abs(X_)<7.6 and Z_>cz) or (box(At(X_,Z_,b,TY),'dstone',(0,.5,0),(7.6,1.2,.7)) or solid(At(X_,Z_,b,TY),0,0,3.9,.5))
gx_,gz_=cx,cz-23.4; t=At(gx_,gz_,0,TY) # the gate: a ring of stone with eight empty places
for k in range(28): a=k/28*math.tau; r_=6.6; k not in(4,5,11) and box(t,'dstone',(math.sin(a)*r_,6.4+math.cos(a)*r_,0),(1.62,1.35,1.5),rot('z',-a),ao=rnd.uniform(.8,1.))
for k in range(8): a=k/8*math.tau+.3927; cyl(t,'gold',(math.sin(a)*6.6,6.4+math.cos(a)*6.6-.0,.72),.40,.40,.10,10) if False else box(t,'gold',(math.sin(a)*6.6,6.4+math.cos(a)*6.6,.80),(.62,.62,.12),rot('z',-a+.785))
[box(t,'dstone',(0,.12+.0*k-.0,1.5+.8*k),(7.-1.2*k,.42-.14*k,.9)) for k in range(3)]; solid(t,0,-.3,6.,.8)
for k in range(26): a=rnd.random()*6.28; q=rnd.uniform(34,74); (math.cos(a)<.75) and isle(cx+math.sin(a)*q,cz+math.cos(a)*q,TY+rnd.uniform(-7,16),rnd.uniform(1.6,6.),k)
fly(cx,cz-6,60,22,TY+13,TY+30,1.4); [lamp_(s*5.6,-266,1.,float(gh(s*5.6,-266))) for s in(1,-1)]
for x,z,yw in LOOK: # watch rooms on the heights: three walls and a view
    t=At(x,z,yw); [box(t,'dstone',(a*2.6,1.5,-.6),(.7,4.2,4.2)) or solid(t,a*2.6,-.6,.4,2.1) for a in(1,-1)]; box(t,'dstone',(0,1.5,-2.6),(5.6,4.2,.7)); solid(t,0,-2.6,2.7,.4); parch(t,0,3.4,1.3,5.4,2.2,.5); box(t,'wood',(0,.10,0),(4.6,.14,4.6)); top(t,0,0,2.3,2.3,lambda a,b:np.full(a.shape,.18)); lamp_(x+3.9*math.sin(yw+.8),z+3.9*math.cos(yw+.8),1.)
for i,(x,z) in enumerate(POSTS): t=At(x,z,i*1.3); box(t,'dstone',(0,.9,0),(.7,2.9,.7)); cyl(t,'iron',(0,2.35,0),.5,.55,.12,8); cyl(t,'dstone',(0,2.5,0),.30,.03,.9,4); ring_(x,z,.5)
g=random.Random(77) # graves, and pieces of other houses, along the roads
for k in range(150):
    r_=ROADS[g.randrange(len(ROADS))]; p=r_[g.randrange(len(r_))]; a=g.random()*6.28; q=g.uniform(6,15); x,z=p[0]+math.cos(a)*q,p[1]+math.sin(a)*q; i,j=int(x+OX),int(z+OZ)
    if ROAD[j,i]<5 or abs(x)<56 and -44<z<110 or H[j,i]<1. or z<-180: continue
    t=At(x,z,g.random()*6); c_=g.random()
    if c_<.6: box(t,'dstone',(0,.5,0),(.75,1.4,.2),rot('z',g.uniform(-.2,.2))@rot('x',g.uniform(-.2,.2)))
    elif c_<.75: beam(t,'timber',(0,-.4,0),(.2,3.6,.3),.12); grid(t,'banner',lambda u,v:[.2+u*.9,3.3-1.5*v+.2*math.sin(u*5+v*4),.3+.1*math.sin(v*7)],4,5,two='banner')
    else: h_=g.uniform(2,5); box(t,'dstone',(0,h_/2-.5,0),(1.1,h_+1,1.1)); ring_(x,z,.8); rubble(x,z,3,2.)
for x,z,w,h in((34,-84,2.2,4.),(-30,-96,2.6,5.),(44,-136,2.4,4.6),(-40,-128,2.,3.4),(112,-86,2.8,5.),(-88,-124,2.6,5.),(172,-84,3.,6.),(-176,-126,3.,6.),(104,128,2.6,5.),(170,130,3.,6.),(-62,82,2.2,4.),(-112,-44,2.4,5.),(-190,-40,2.8,6.),(120,38,2.2,4.),(190,18,2.8,6.),(-16,136,2.2,4.),(28,122,2.4,4.6)): crag(x,z,w,h,'dstone',int(x))
fly(0,60,30,90,26,48,1.6); [isle(x,z,y,r_,k+50) for k,(x,z,y,r_) in enumerate(((-70,120,30,5.),(86,10,34,6.),(-96,-90,28,4.),(50,-180,32,6.),(-30,150,38,7.),(180,-30,40,8.),(-210,-80,42,9.),(120,-210,36,7.)))]
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-300,40),(0,-262,13),(0,-218,16),(*ARCH,26),(*ABBEY,24),(*SEALS,17),(*FIELD,23)]+[(x,z,11) for x,z,_ in TOWERS]+[(x,z,7) for x,z,_ in LOOK]+[(x,z,3.2) for x,z,_ in STALLS]+[(x,z,r+4) for x,z,r in TARNS]+[(x,z,4) for x,z in POSTS]
i=SRC.index('def ok(x,z,r'); OKS=SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')]; exec(OKS)
def wok(x,z): i,j=int(x+OX),int(z+OZ); return 0<i<767 and 0<j<767 and 1.0<H[j,i]<34 and ROAD[j,i]>4.6 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<56 and -42<z<110)
for x,z in((-23,40),(23,36),(-24,-8),(-27,68),(29,72),(24,56)): tree(1,x,z,rnd.uniform(.7,.9),4)
den=fb(14,760,3)
for _ in range(5200):
    x,z=rnd.uniform(-345,345),rnd.uniform(-475,215); i,j=int(x+OX),int(z+OZ); far=math.hypot(x/298,(z+128)/316)
    if rnd.random()>(den[j,i]-.36)*(1.7 if far>.8 else .95) or not (wok(x,z) or (far>.95 and ok(x,z,2,5,.95))): continue
    k=rnd.random(); tree(0 if k<.45 else 1 if k<.8 else 2,x,z,rnd.uniform(.75,1.3),6.5)
ROCKS=[]
for _ in range(2000):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ)
    if 1.<H[j,i]<40 and rnd.random()<.24 and ROAD[j,i]>3.8 and wok(x,z): s=rnd.uniform(.3,1.5); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.25*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,690,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.80,1.2,sl+(fb(20,691,3)-.5)*.35)*(H>1)
al=(1-ss(1.0,3.2,ROAD+(n-.5)*2.6))*.62; [al.__setitem__(slice(None),np.maximum(al,(1-ss(r_*.5,r_,np.hypot(X-x,Z-z)))*.5)) for x,z,r_ in((*ARCH,26),(*ABBEY,24),(*SEALS,14),(0,36,20))]; cob=np.clip(al*(1-rock),0,1); ash=np.clip(1-rock-cob,0,1)
W=np.stack([ash*0,rock,cob,ash],2); W/=np.maximum(1e-3,W.sum(2,keepdims=True)); layers=(W*255.).astype(np.uint8)
v=fb(9,693,4); v2=fb(22,694,3); q=ss(.52,.72,v2)[:,:,None]; base_=np.stack([.70+.10*v,.70+.10*v,.72+.11*v],2)*(.86+.22*n[:,:,None]); base_=base_*(1-q*.55)+np.array([.64,.52,.49])*q*.45 # rust where the red scrub grows
q=(cob+.35*(1-ss(2,6,ROAD)))[:,:,None].clip(0,1); base_=base_*(1-q)+np.array([.62,.60,.60])*q*(.85+.25*n[:,:,None]); q=rock[:,:,None]; tint=base_*(1-q)+np.array([.50,.49,.52])*q
dep=np.clip((-.55-H)/1.2,0,1)*(H<0); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.8,0,1))*(1-rock)*(H>.6)
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-3.6 if c>5 else 1.5)**2]=0
clear[(np.abs(X)<3.2)&(Z>-34)&(Z<84)]=0; clear[np.hypot(X,Z+300)<34]=0; clear[np.hypot(X,Z-36)<5]=0
CNT=110000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); pat=ss(.46,.68,v2); keep=(R.random(CNT)<clear[j,i]*(.001+.010*pat[j,i]))&(H[j,i]<22); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); kd=np.zeros(m,int); S=R.uniform(.24,.50,m); br=R.uniform(.70,.84,m); warm=np.clip(1.+R.uniform(-.1,.0,m),0,1); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]; g2=lambda l:[[round(x+GX,2),z] for x,z in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'seals':g3(SEAL),'looks':g3(LOOK),'pages':g2(PAGES),'open':g3(DOOR),'safe':g2(SAFE),'mends':g2(POSTS),'tarns':[[x+GX,z,r] for x,z,r in TARNS],'gate':[GX,TY+6.4,gz_],'archive':[ARCH[0]+GX,ARCH[1]],'abbey':[ABBEY[0]+GX,ABBEY[1]],'field':[FIELD[0]+GX,FIELD[1]],'towers':g3(TOWERS),'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::3]],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'waste.json','w'),separators=(',',':'))
v=lambda x,z:round(gh(x,z),2); print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); print('street',v(0,36),'hall',v(0,-300),v(0,-272),v(0,-260),v(0,-250),v(0,-335),v(36,-300),'pass',v(0,-218),v(12,-218),'bridge',v(0,-56),v(0,-46),v(0,-66),'arch',v(*ARCH),'abbey',v(*ABBEY),'towers',[v(x,z) for x,z,_ in TOWERS],'looks',[v(x,z) for x,z,_ in LOOK],'field',v(*FIELD))
from collections import Counter
c=Counter(); [c.update({q['mat']:q['I'][1]//3}) for q in L]; print(c)
