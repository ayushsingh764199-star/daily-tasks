"""The Sunscorched Desert: dunes, sandstone, the Oasis of the Buried Sun, Saffron Court, three ruins, the sundial and the Buried Dominion.
Written to /home/claude/draw. Tools come from valley.py, caldera.py and underworld.py. It lies at x - 8000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=open(HERE+'/valley.py').read(); CSRC=open(HERE+'/caldera.py').read(); USRC=open(HERE+'/underworld.py').read()
exec(SRC[:SRC.index('STREAM=curve')]); GX=-8000; OUT='/home/claude/draw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(37); rnd=random.Random(37)
STREAM=[(345,200),(346,201)] # no river: this is a desert
LAKES=[(104,-26,27,3.2),(-116,40,11,2.0),(-60,-196,9,1.8)]
ROADS=[curve([(0,196),(-7,150),(5,114),(0,84),(0,30),(0,-40),(0,-84),(-9,-118),(6,-150),(0,-184)]),curve([(0,-184),(0,-206),(9,-228),(0,-250),(0,-284)]),
 curve([(-9,-118),(-60,-106),(-110,-120),(-142,-126)]),curve([(6,-150),(56,-150),(104,-160),(136,-172)]),curve([(34,40),(84,66),(142,92)]),curve([(34,-2),(58,-10),(72,-20)]),curve([(-34,40),(-84,60),(-140,92),(-196,88)]),
 curve([(142,92),(186,60),(212,10)]),curve([(-142,-126),(-150,-176),(-168,-214)]),curve([(136,-172),(170,-206),(186,-232)]),curve([(0,-84),(50,-76),(78,-52)])]
CAT=(0,-300); RUIN=[(-146,-130,.9),(142,-178,-.8),(148,96,-2.2)]; LOOK=[(-204,86,1.9),(214,2,-2.),(-172,-222,.9)]; PUMP=[(70,-14),(80,-56),(136,-12)]; DIAL=(0,-206)
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def terrain():
    e=np.hypot(X/298,(Z+128)/316)+(fb(5,340)-.5)*.30; b=fb(6,303,4); far=ss(50,110,np.hypot(X,Z-34))*ss(56,110,np.hypot(X,Z+300)); h=1.4+(b-.42)*9
    # dunes: long, soft on the windward side, steep in the lee
    ph=(X*.55+Z*.84)*.062+(fb(7,311,3)-.5)*9; t=(ph/math.tau)%1.; saw=np.where(t<.72,ss(0,.72,t),1-ss(.72,1.,t)); h+=saw*(3.+7.5*fb(8,321,3))*far; ph2=(X*.8-Z*.5)*.15+(fb(14,325,2)-.5)*8; h+=.5*np.sin(ph2)*far
    m=ss(.83,1.02,e); cl=(18+40*fb(9,331,4)); lay=5.2; q=cl/lay; f=np.floor(q); cl=(f+ss(.0,.22,q-f))*lay; h=h*(1-m)+(h+cl)*m # sandstone cliffs, in layers
    mes=ss(.62,.66,fb(9,337,3))*far*(1-m); mh=9+9*fb(20,339,2); q=mh/3.4; f=np.floor(q); h+=mes*(f+ss(0,.3,q-f))*3.4 # lone mesas
    h=np.maximum(h,.6+.2*b)
    for x,z,r,A in((-204,86,30,13),(214,2,32,14),(-172,-222,30,12)): h+=A*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r))
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,34,66,28,1.0); flat(0,186,12,20,1.4); flat(*CAT,44,22,1.6); flat(0,-242,11,16,1.6); flat(*DIAL,17,16,1.6); flat(104,-26,36,22,.9)
    for x,z,_ in RUIN: flat(x,z,13,14,min(6.,gy(h,x,z)))
    for x,z,_ in LOOK: flat(x,z,6,8,gy(h,x,z))
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),8); w=(1-ss(3.5,13,road))*ss(60,92,np.hypot(X,Z-34)); h=h*(1-w)+np.minimum(hb,12)*w
    n=(fb(30,377,2)-.5)*3.; s=np.full(X.shape,400.,np.float32)
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,Z-z)+n*1.4; bank=1-ss(r+3,r+15,q); h=h*(1-bank)+np.minimum(h,.6)*bank; k=1-ss(r*.7,r+2,q); h=h*(1-k)+(-d)*k; s=np.minimum(s,np.maximum(q-r,0))
    # the throne room lies in a bowl of sand, with one way in
    q=np.hypot(X-CAT[0],Z-CAT[1])+n*.5; w=ss(31,48,q)*(1-ss(64,86,q))*ss(6.,20.,np.where(Z>-300,np.abs(X),99)); h=h*(1-w)+np.maximum(h,17+3*saw)*w
    return h,road,s
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'adobe':.30,'adobe2':.30,'sandst':.40,'slab':.5,'banner':.5,'timber':.95,'marble':.45})
i=CSRC.index('# ------------------------------------------------------------- Emberforge'); exec(CSRC[i:CSRC.index('HOUSES=[')])
put0=put; MAP={'basalt':'sandst','dstone':'sandst','slate':'adobe2','magma':'lit'}
def put(mat,*a,**k): put0(MAP.get(mat,mat),*a,**k)
i=USRC.index('def beam('); exec(USRC[i:USRC.index('def headframe(')])
def cloth(t,mat,x0,x1,z0,z1,y0,y1,sag=.4): # a shade sail between four points
    grid(t,mat,lambda u,v:[x0+(x1-x0)*u,y0+(y1-y0)*v-sag*4*u*(1-u)*.6-sag*4*v*(1-v)*.5,z0+(z1-z0)*v],6,6,two=mat)
def dome(t,x,y,z,r,mat='adobe2'): grid(t,mat,lambda u,v:[x+math.sin(u*math.tau)*r*math.cos(v*math.pi/2),y+r*1.05*math.sin(v*math.pi/2)**.85,z+math.cos(u*math.tau)*r*math.cos(v*math.pi/2)],18,7,flip=True); cyl(t,'gold',(x,y+r*1.02,z),.05,.02,.6,6)
def ahouse(x,z,yaw,w,d,fl=1,kind='home',top_=None): # adobe: thick walls, flat roof with a low wall round it, beams that stick out, a sail over the door
    t=At(x,z,yaw); F=.24; h=3.0*fl; hw,hd=w/2,d/2; m=rnd.choice(['adobe','adobe','adobe2']); box(t,'sandst',(0,-.15,0),(w+.4,.8,d+.4),ao=.75); box(t,'sandst',(0,.06,hd+.7),(2.2,.34,1.2))
    for e in(1,-1): box(t,m,(e*(w/4+.36),F+h/2,hd-.24),(w/2-.72,h,.48)); box(t,m,(e*(hw-.24),F+h/2,0),(.48,h,d)); 
    box(t,m,(0,F+h/2,-hd+.24),(w,h,.48)); box(t,m,(0,F+2.2+(h-2.2)/2,hd-.24),(1.46,h-2.2,.48)); box(t,'dark',(0,F+1.08,hd-.26),(1.3,2.16,.12))
    for k in range(7): a=(k+.5)/7*math.pi; box(t,'sandst',(math.cos(a)*.84,F+2.1+math.sin(a)*.42,hd+.02),(.34,.26,.30),rot('z',a-math.pi/2))
    for e in(1,-1): box(t,'sandst',(e*.84,F+1.0,hd+.02),(.26,2.1,.30))
    y=F+h
    for ax,sg,L in((0,1,w),(0,-1,w),(1,1,d),(1,-1,d)):
        c=(hd if ax==0 else hw); o=lambda a,b,q:(a,b,sg*q) if ax==0 else (sg*q,b,a); s_=lambda a,b,q:(a,b,q) if ax==0 else (q,b,a)
        box(t,m,o(0,y+.36,c-.16),s_(L,.72,.32)); box(t,'sandst',o(0,y+.76,c-.16),s_(L+.1,.10,.42)); n=max(2,int(L/2.6))
        for f_ in range(fl):
            for i in range(n):
                a=-L/2+L*(i+.5)/n
                if ax==0 and sg==1 and abs(a)<1.7 and f_==0: continue
                if rnd.random()<.72: box(t,'lit',o(a,F+1.6+f_*3.,c+.005),s_(.62,.9,.06)); box(t,'timber',o(a,F+2.14+f_*3.,c+.08),s_(.95,.14,.2)); [box(t,'timber',o(a+q*.2,F+1.6+f_*3.,c+.05),s_(.05,.9,.05)) for q in(-1,0,1)]
        if ax==0 and sg==1:
            for i in range(int(w/1.0)): box(t,'timber',(-hw+.5+i*1.0,y-.28,hd+.18),(.15,.15,.7))
    box(t,m,(0,y-.05,0),(w-.6,.14,d-.6)); top(t,0,0,hw,hd,lambda a,b:np.where((np.abs(a)>hw-.34)|(np.abs(b)>hd-.34),y+.8,y))
    if top_=='dome': dome(t,0,y+.1,0,min(hw,hd)*.62)
    if fl==1 and rnd.random()<.5: # steps to the roof
        for k in range(10): box(t,m,(hw+.55,(k+1)*.33/2-.05,hd-.4-k*.42),(1.0,(k+1)*.33,.44)); top(t,hw+.55,hd-.4-k*.42,.5,.24,lambda a,b,k=k:np.full(a.shape,(k+1)*.33))
        solid(t,hw+.55,hd-2.3,.45,2.1)
    c_=rnd.choice(['cloth_r','cloth_b','hay']); [box(t,'timber',(e*min(hw-.3,2.4),1.25,hd+2.4),(.10,2.6,.10)) for e in(1,-1)]; cloth(t,c_,-min(hw-.3,2.4),min(hw-.3,2.4),hd+.1,hd+2.5,F+2.75,2.5,.25)
    for _ in range(rnd.randrange(1,4)): q=rnd.uniform(1.5,hw-.3)*rnd.choice([1,-1]); cyl(t,'adobe2',(q,.02,hd+.5),.13,.20,.32,10); cyl(t,'adobe2',(q,.34,hd+.5),.20,.10,.20,10)
    solid(t,0,0,hw+.05,hd+.05); f=np.array([math.sin(yaw),0,math.cos(yaw)]); p=np.array([x,0,z])+f*(hd+.08); DOORS.append([round(p[0]+GX,3),round(t.y+F,3),round(p[2],3),round(yaw,4)]); q=p+f*.95; PLACES.append([kind,q[0]+GX,0.,q[2],yaw]); return t
def lamp_(x,z,s=1.): # a brass lamp on a stone foot
    t=At(x,z,rnd.random()); cyl(t,'sandst',(0,-.1,0),.34*s,.26*s,.5*s,8); cyl(t,'iron',(0,.4,0),.05*s,.04*s,1.7*s,6); cyl(t,'gold',(0,2.05*s,0),.10*s,.20*s,.10*s,8); cyl(t,'lit',(0,2.15*s,0),.15*s,.15*s,.32*s,8); cyl(t,'gold',(0,2.47*s,0),.22*s,.03*s,.26*s,8); ring_(x,z,.32*s); PLACES.append(['lamp',x+GX,2.3*s,z])
def column(x,z,h,r=.7,broken=False,y=None,mat='marble'):
    t=At(x,z,rnd.random()*.3,y); box(t,mat,(0,.2,0),(r*2.9,.5,r*2.9)); cyl(t,mat,(0,.4,0),r,r*.88,h,16,flute=.10); ring_(x,z,r*1.35)
    if broken: cyl(t,mat,(0,h+.38,0),r*.88,r*.3,.7,7); a=rnd.random()*6; q=At(x+math.sin(a)*2.6,z+math.cos(a)*2.6,a,(y if y is not None else gh(x,z))+r*.8); cyl(q,mat,(0,0,-1.2),r*.88,r*.88,2.2,12) if False else box(q,mat,(0,0,0),(r*1.7,r*1.5,2.4),rot('z',.5))
    else: cyl(t,mat,(0,h+.35,0),r*.88,r*1.5,.5,12); box(t,mat,(0,h+.98,0),(r*3.,.34,r*3.))
def statue(x,z,yaw,s=1.,y=None,head=True): # a robed figure with folded hands and a smooth face
    t=At(x,z,yaw,y,s); box(t,'marble',(0,.25,0),(1.3,.7,1.3)); prof=[(.52,.6),(.46,.9),(.36,1.6),(.33,2.0),(.38,2.35),(.30,2.62),(.12,2.74)]
    grid(t,'marble',lambda u,v:(lambda k,f:[math.sin(u*math.tau)*(np.interp(k,range(7),[p[0] for p in prof]))*(1+f)*(1.12),np.interp(k,range(7),[p[1] for p in prof]),math.cos(u*math.tau)*np.interp(k,range(7),[p[0] for p in prof])*(1+f)*.86])(v*6,.07*math.sin(u*math.tau*9)*max(0,1-v*1.5)),36,12,flip=True)
    for e in(1,-1): beam(t,'marble',(e*.36,2.42,.02),(e*.34,1.95,.20),.17); beam(t,'marble',(e*.34,1.95,.20),(e*.04,2.10,.44),.14)
    if head: grid(t,'marble',lambda u,v:[math.sin(u*math.tau)*math.sin(v*math.pi)*.17,2.92-math.cos(v*math.pi)*.23,.05+math.cos(u*math.tau)*math.sin(v*math.pi)*.20],12,8,flip=True); grid(t,'marble',lambda u,v:[math.sin((u-.5)*4.4+math.pi)*(.21+.12*v),3.14-.62*v,.03+math.cos((u-.5)*4.4+math.pi)*(.23+.05*v)],12,5,two='marble')
    ring_(x,z,.75*s)
# ------------------------------------------------------------- Saffron Court
HOUSES=[(-14,66,math.pi/2,9,6.4),(14,68,-math.pi/2,8.4,6.4,1,'home','dome'),(-14,52,math.pi/2,8,6),(15.5,50,-math.pi/2,11,7.6,2,'archive','dome'),(-16.5,30,math.pi/2,13,8.6,2,'inn6'),(-14,12,math.pi/2,8.6,6.4),(14.5,20,-math.pi/2,8,6.4),(14.5,5,-math.pi/2,8,6),(-14,-4,math.pi/2,8,6,1,'home','dome'),(-14,-18,math.pi/2,8,6),(14,-12,-math.pi/2,8.4,6),
 (-40,62,1.75,8.4,6.2),(-43,48,1.6,8,6),(-43,14,1.5,8.4,6.4),(-39,0,1.2,8,6),(40,64,-1.8,8.4,6.2),(43,50,-1.65,8,6,1,'home','dome'),(43,18,-1.5,8.6,6.4),(0,82,math.pi,10,6.6,2),(-26,84,2.7,8,6),(26,85,-2.75,8.4,6.2),(43,33,-1.57,8,6),(-43,31,1.57,8,6)]
for q in HOUSES: ahouse(*q[:5],*(q[5:]))
for x,z in((-4.8,58),(4.8,44),(-4.8,40),(4.8,12),(-4.8,-6),(4.8,-22),(-4.8,-36),(4.8,74),(-32,38),(32,40),(-31,4),(32,6)): lamp_(x,z)
STALLS=[(7.0,34,-1.9),(7.4,28,-1.3),(-7,38.5,1.5),(7.6,40,-2.2),(-7.4,22,1.2),(7.2,-2,-1.5)]
for n_,(x,z,yw) in enumerate(STALLS): # the bazaar
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.6,.1,1.2)); box(t,'timber',(0,.4,.5),(2.5,.75,.06)); [box(t,'timber',(a*1.3,1.25+.2*(b<0),b*.6),(.09,2.5+.4*(b<0),.09)) for a in(1,-1) for b in(1,-1)]; cloth(t,['cloth_r','cloth_b','hay'][n_%3],-1.6,1.6,-1.0,1.2,2.95,2.4,.18); solid(t,0,0,1.3,.65); [cyl(t,rnd.choice(['gold','red','ochre','hay','moss']),(-1.05+i%5*.52,.85,-.25+(i//5)*.45),.20,.20,.05,10) or cyl(t,rnd.choice(['ochre','hay','red']),(-1.05+i%5*.52,.90,-.25+(i//5)*.45),.18,.01,.16,8) for i in range(10)]
# the square: the well, and sails over the street
t=At(0,36,0); cyl(t,'sandst',(0,-.1,0),1.8,1.7,.9,14); cyl(t,'dark',(0,.72,0),1.35,1.35,.08,14); [box(t,'timber',(s*1.5,1.9,0),(.2,2.6,.2)) for s in(1,-1)]; box(t,'timber',(0,3.2,0),(3.6,.2,.2)); cyl(t,'wood',(0,1.2,0),.2,.24,.36,10); beam(t,'hay',(0,3.1,0),(0,1.5,0),.04); ring_(0,36,1.85)
for z,c_ in((62,'cloth_r'),(48,'hay'),(22,'cloth_b'),(-10,'cloth_r')): t=At(0,z,0); cloth(t,c_,-10.0,10.0,-2.2,2.2,4.9,5.2,1.1)
i=CSRC.index('def wall_(x0'); exec(CSRC[i:CSRC.index("for q in((-52,72")])
def twall(x0,z0,x1,z1,h=3.4): # the town wall, with teeth
    wall_(x0,z0,x1,z1,h); L=math.hypot(x1-x0,z1-z0); t=At((x0+x1)/2,(z0+z1)/2,math.atan2(-(z1-z0),x1-x0)); [box(t,'sandst',(-L/2+.6+i*1.5,h+.4,0),(.8,.6,.6)) for i in range(int(L/1.5))]
for q in((-54,70,-54,44),(-54,34,-54,-6),(54,72,54,44),(54,30,54,-8),(-52,-14,-24,-34),(52,-16,24,-34),(-24,-35,-8,-36),(24,-35,8,-36),(-50,78,-18,96),(18,96,50,80)): twall(*q)
for s in(1,-1): tower(s*7.6,102,0,1.9,7.2); tower(s*7.6,-37,0,1.8,7.0)
for z in(102,-37):
    t=At(0,z,0)
    for k in range(13): a=k/12*math.pi; box(t,'sandst',(math.cos(a)*5.6,3.6+math.sin(a)*4.4,0),(1.3,1.6,1.7),rot('z',a-math.pi/2))
    box(t,'banner',(0,5.6,0),(2.2,3.,.06))
# a natural arch over the north road, and others in the dunes
def narch(x,z,yaw,w,h,th=2.2):
    t=At(x,z,yaw,min(gh(x+math.cos(yaw)*w/2,z-math.sin(yaw)*w/2),gh(x-math.cos(yaw)*w/2,z+math.sin(yaw)*w/2)))
    n=16; 
    def f(u,v): a=u*math.pi; k=th*(1.25-.45*math.sin(a))*(1+.16*math.sin(u*23+v*5)+.10*math.sin(v*17+u*9)); b=v*math.tau; r=w/2+math.cos(b)*k; hh=h+math.cos(b)*k*.8; return [math.cos(a)*r,-1.5+math.sin(a)*(hh+1.5),math.sin(b)*k*1.15]
    grid(t,'cliff',f,20,12,flip=False,two=None); [ring_(*(t.go(np.array([[s*w/2,0,0]]))[0][[0,2]]),th*1.2) for s in(1,-1)]
SC['cliff']=.12
narch(1,-100,.1,17,11); narch(-88,64,1.2,14,9,1.8); narch(100,74,-1.1,13,8,1.7); narch(-60,-150,.6,20,13,2.4); narch(70,-206,-.5,16,10,2.); narch(176,-110,.9,22,14,2.6)
# ------------------------------------------------------------- the oasis: three pump houses, a stone gate, channels
for x,z in PUMP:
    t=At(x,z,math.atan2(104-x,-26-z)); box(t,'sandst',(0,.1,0),(3.6,.7,3.2)); box(t,'sandst',(0,1.0,-.6),(1.8,1.5,.9)); wheel(t,(1.15,1.5,-.1),.8); cyl(t,'iron',(0,1.7,-.6),.22,.22,1.2,8); [box(t,'timber',(a*1.5,1.6,b*1.3),(.12,2.9,.12)) for a in(1,-1) for b in(1,-1)]; cloth(t,'cloth_b',-1.7,1.7,-1.5,1.5,3.2,2.9,.15); solid(t,0,-.5,1.1,.6); [box(t,'sandst',(a*.45,.35,2.6),(.22,.5,3.)) for a in(1,-1)]; lamp_(x+2.8,z+2.4,.9)
t=At(104,-58,0); [box(t,'sandst',(s*2.6,2.,0),(1.2,4.6,1.4)) for s in(1,-1)]; box(t,'sandst',(0,4.5,0),(7.,.8,1.6)); cyl(t,'gold',(0,5.0,.0),.0,.0,.01,3); [solid(t,s*2.6,0,.65,.75) for s in(1,-1)]
for k in range(16): a=k/16*math.tau; box(t,'gold',(math.cos(a)*.62,5.9+math.sin(a)*.62,0),(.34,.10,.12),rot('z',a))
# ------------------------------------------------------------- three ruins, each with a stone table for its tablet
TAB=[]
for i,(x,z,yw) in enumerate(RUIN):
    for k in range(9):
        a=k/9*math.tau+.2; px,pz=x+math.sin(a)*9.5,z+math.cos(a)*9.5
        if abs(((a-yw+math.pi)%math.tau)-math.pi)<.55: continue
        column(px,pz,rnd.choice([5.6,5.6,2.4,1.6,4.2]),.55,rnd.random()<.55)
    t=At(x,z,yw); box(t,'slab',(0,-.04,0),(15,.3,15)); box(t,'marble',(0,.55,-2),(2.2,1.0,1.2)); box(t,'marble',(0,1.1,-2),(2.6,.16,1.6)); solid(t,0,-2,1.2,.7); q=t.go(np.array([[0,0,-.3]]))[0]; TAB.append([float(q[0]),float(q[2])])
    for s in(1,-1): q=t.go(np.array([[s*4.4,0,-4.6]]))[0]; statue(float(q[0]),float(q[2]),yw,1.05,None,i!=1 or s>0)
    q=t.go(np.array([[2.4,0,1.5]]))[0]; lamp_(float(q[0]),float(q[2]),.9)
# the sundial: a round floor with a tall pointer, and three sun stones
x,z=DIAL; t=At(x,z,0); cyl(t,'slab',(0,-.2,0),12.5,12.3,.34,40); [box(t,'marble',(math.sin(a)*10.6,.18,math.cos(a)*10.6),(.5,.08,1.8),rot('y',a)) for a in np.arange(12)/12*math.tau]; box(t,'marble',(0,.5,0),(2.2,1.1,2.2)); beam(t,'gold',(0,1.,-.6),(0,6.4,2.6),.34); beam(t,'gold',(0,1.,1.4),(0,6.4,2.6),.18); ring_(x,z,1.5)
SUN=[(x+math.sin(a)*8.4,z+math.cos(a)*8.4) for a in(-1.35,3.0,1.35)]
for (px,pz),k in zip(SUN,(0,1,2)): # small sun, whole sun, half sun
    yw=math.atan2(x-px,z-pz); t=At(px,pz,yw); box(t,'marble',(0,.95,0),(1.5,1.9,.5)); solid(t,0,0,.8,.35)
    n=16; r=[.24,.42,.42][k]
    for j in range(n):
        a=j/n*math.tau
        if k==2 and math.sin(a)<-.05: continue
        box(t,'gold',(math.cos(a)*r,1.25+math.sin(a)*r,.27),(.16,.08,.05),rot('z',a+math.pi/2)); box(t,'gold',(math.cos(a)*(r+.16),1.25+math.sin(a)*(r+.16),.27),(.13,.04,.05),rot('z',a))
# ------------------------------------------------------------- the Buried Dominion: a throne room that the dunes have half swallowed
cx,cz=CAT; base=1.6
for i in range(28):
    a=(i+.5)/28*math.tau
    if abs(math.sin(a)*27)<6 and math.cos(a)>0: continue
    x,z=cx+math.sin(a)*27,cz+math.cos(a)*27; t=At(x,z,a+math.pi,base); hh=[11,13,7,13.4,4.2,12,9,14][i%8]; 
    if i%2: # a tall broken window
        [box(t,'marble',(s*2.5,hh/2,0),(1.0,hh,1.3)) for s in(1,-1)]; box(t,'marble',(0,1.6,0),(4.4,3.2,1.2)); [box(t,'iron',(q,3.2+(hh-4)/2,0),(.10,max(.5,hh-4)*.9,.12)) for q in(-.9,0,.9)]
        for k in range(7): b=k/6*math.pi; hh>9 and box(t,'marble',(math.cos(b)*1.9,hh-1.2+math.sin(b)*1.9,0),(.8,1.0,1.1),rot('z',b-math.pi/2))
    else: box(t,'marble',(0,hh/2-1,0),(6.1,hh+2,1.4)); box(t,'marble',(0,hh+.1,0),(6.4,.4,1.8)); i%4==0 and hh>8 and box(t,'banner',(0,hh*.55,.86),(2.0,hh*.66,.06))
    solid(t,0,0,3.05,.85)
for i in range(6): a=i/6*math.tau+math.pi/6; column(cx+math.sin(a)*13.4,cz+math.cos(a)*13.4,[11,5.2,11,9.5,3.6,11][i],.78,i in(1,4),base)
for s in(1,-1): # rows of sealed statues, facing the aisle
    for k in range(6): z=cz+15-k*6.0; statue(cx+s*20.5,z,-s*math.pi/2,1.25,base,(k+s)%4!=0)
    for k in range(3): column(s*5.6,-272+k*8,8.4 if (k+(s>0))%2 else 3.2,.6,(k+(s>0))%2==0,base)
t=At(cx,cz-19.5,0,base) # the throne
for k in range(4): box(t,'marble',(0,.17+k*.34,-.4*k),(9-k*1.2,.36,5.4-k*.8)); top(t,0,-.4*k,4.5-k*.6,2.7-k*.4,lambda a,b,k=k:np.full(a.shape,(k+1)*.34))
box(t,'marble',(0,2.2,-1.6),(2.6,1.0,1.8)); [box(t,'marble',(s*1.55,2.7,-1.4),(.7,2.4,2.2)) for s in(1,-1)]; box(t,'marble',(0,5.2,-2.5),(3.6,7.4,.8)); [box(t,'marble',(s*1.9,5.8,-2.5),(.7,9.2,1.)) or cyl(t,'gold',(s*1.9,10.4,-2.5),.34,.02,1.3,6) for s in(1,-1)]; [box(t,'gold',(math.cos(a)*1.1,7.2+math.sin(a)*1.1,-2.05),(.5,.12,.12),rot('z',a)) for a in np.arange(14)/14*math.tau]; solid(t,0,-1.9,2.2,1.4)
i=SRC.index('def candles(t,x'); exec(SRC[i:SRC.index('candles(t,0,1.4,3.5,14,1.8)')])
for a,r in((.6,17),(1.3,22),(2.5,17),(3.8,17),(4.9,22),(5.7,17)): t=At(cx+math.sin(a)*r,cz+math.cos(a)*r,a,base); box(t,'marble',(0,.4,0),(1.2,.9,1.0)); candles(t,0,.86,0,9,.45); ring_(t.x,t.z,.8); PLACES.append(['lamp',t.x+GX,base+1.6,t.z])
for (hx,hz,s) in((15,-288,1.5),(-19,-316,1.2)): t=At(hx,hz,.7,base+.3*s,s); grid(t,'marble',lambda u,v:[math.sin(u*math.tau)*math.sin(v*math.pi)*1.,.5-math.cos(v*math.pi)*1.25,math.cos(u*math.tau)*math.sin(v*math.pi)*1.15+(.14 if abs(u-.0)<.05 else 0)],22,14,flip=True); ring_(hx,hz,1.2*s) # a fallen stone head
for s in(1,-1): lamp_(s*3.8,-246,1.1); statue(s*7.2,-250,0 if 0 else -s*.5,1.7)
for x,z,yw in LOOK: t=At(x,z,yw); box(t,'slab',(0,.1,0),(5.4,.6,5.4)); [box(t,'timber',(a*2.2,1.7,b*2.2),(.16,2.9,.16)) for a in(1,-1) for b in(1,-1)]; cloth(t,'cloth_r',-2.6,2.6,-2.6,2.6,3.3,3.0,.3); top(t,0,0,2.7,2.7,lambda a,b:np.full(a.shape,.4)); lamp_(x+3.4*math.sin(yw+.8),z+3.4*math.cos(yw+.8),1.)
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-300,44),(0,-262,16),(0,-240,11),(*DIAL,17)]+[(x,z,14) for x,z,_ in RUIN]+[(x,z,7) for x,z,_ in LOOK]+[(x,z,5) for x,z in PUMP]+[(x,z,3.2) for x,z,_ in STALLS]+[(104,-58,5),(1,-100,12)]
i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
for x,z,r,_ in LAKES:
    for i in range(int(r*3.4)): a=rnd.random()*6.28; q=r+rnd.uniform(3,15 if r>20 else 7); px,pz=x+math.sin(a)*q,z+math.cos(a)*q; ok(px,pz,2,3.4) and tree(rnd.randrange(2),px,pz,rnd.uniform(.8,1.25),4.2)
for x,z in((-22,40),(22,38),(-24,-8),(25,-4),(-6.8,46),(7,18),(-28,70),(30,72),(33,24),(-33,22)): ok(x,z,1,3,.6) or True; tree(rnd.randrange(2),x,z,rnd.uniform(.8,1.05),4)
den=fb(12,360,3)
for _ in range(5200):
    x,z=rnd.uniform(-340,340),rnd.uniform(-470,214); i,j=int(x+OX),int(z+OZ)
    if rnd.random()>(den[j,i]-.42)*1.2 or not ok(x,z,2,5,.6) or (abs(x)<62 and -46<z<104) or H[j,i]>22: continue
    tree(2 if rnd.random()<.86 else rnd.randrange(2),x,z,rnd.uniform(.7,1.3),9)
ROCKS=[]
for _ in range(3000):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ)
    if -.4<H[j,i]<26 and rnd.random()<.26 and ROAD[j,i]>3.8 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<58 and -44<z<100): s=rnd.uniform(.4,2.6)*rnd.uniform(.5,1.2); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.22*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,390,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.62,1.0,sl+(fb(20,391,3)-.5)*.3)
street=((np.abs(X)<4.8+n*1.4)&(Z>-40)&(Z<104)).astype(np.float32); street=cv2.GaussianBlur(street,(0,0),1.); sq=1-ss(9,12.5,np.hypot(X,Z-36)+n*3); cat=(1-ss(24,30,np.hypot(X-CAT[0],Z-CAT[1])))*(.35+.65*ss(.42,.6,fb(24,395,3))); nave=((np.abs(X)<4.6+n*2)&(Z<-236)&(Z>-280)).astype(np.float32)*.7
al=np.maximum.reduce([street*.75,sq*.9,cat,nave]); cob=np.clip(al*(.55+(n-.42)*3).clip(.2,1),0,1); earth=np.clip((1-ss(1.6,4,ROAD+(n-.5)*2.4))*.55,0,1)*(1-cob); green=np.clip(1-ss(1,13,STR),0,1)*(H>-.3)
rock=rock*(1-cob)*(1-earth); left=np.clip(1-rock-cob-earth,0,1); W=np.stack([left*.25*green,rock,cob,earth+left*(1-.25*green)],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
v=fb(9,393,4); rip=.5+.5*np.sin((X*.55+Z*.84)*1.5+(fb(26,397,3)-.5)*16); base_=np.stack([.90+.04*v,.83+.05*v,.70+.07*v],2)*(.84+.18*n[:,:,None]+.04*rip[:,:,None])*(1-.16*earth[:,:,None]); lay_=(.5+.5*np.sin(H*1.7+n*3))[:,:,None]; rc=np.array([.98,.50,.34])*(1-lay_)+np.array([1.,.66,.46])*lay_; base_=base_*(1-rock[:,:,None])+rc*rock[:,:,None]*(.85+.2*n[:,:,None]); base_=base_*(1-cob[:,:,None])+np.array([.94,.80,.62])*cob[:,:,None]*(.86+.2*n[:,:,None]); g_=(green*(1-cob)*.75)[:,:,None]; tint=base_*(1-g_)+np.array([.50,.56,.26])*g_
dep=np.clip((-.55-H)/1.6,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.8,0,1))*(1-cob)*(1-rock)*(H>-.1); 
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-3.6 if c>5 else 1.5)**2]=0
CNT=460000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); keep=(R.random(CNT)<clear[j,i]*np.maximum(green[j,i]*.95,.035*ss(.5,.7,fb(24,405,2)[j,i])))&(H[j,i]<20); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); kd=np.where(u<.62,0,np.where(u<.84,6,7)); S=R.uniform(.34,.66,m); gr=green[j,i]; warm=np.clip(1.-.75*gr+R.uniform(-.1,.1,m),0,1); br=R.uniform(.80,1.0,m); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'ruins':g3(RUIN),'looks':g3(LOOK),'tabs':[[round(x+GX,2),round(z,2)] for x,z in TAB],'pumps':[[x+GX,z] for x,z in PUMP],'suns':[[round(x+GX,2),round(z,2)] for x,z in SUN],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'desert.json','w'),separators=(',',':'))
print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); v=lambda x,z:round(gh(x,z),2); print('street',v(0,36),'side',v(43,50),'hall',v(0,-300),'door',v(0,-272),'ruins',[v(x,z) for x,z,_ in RUIN],'pumps',[v(*q) for q in PUMP],'looks',[v(x,z) for x,z,_ in LOOK],'tabs',TAB,'suns',[(round(a,1),round(b,1)) for a,b in SUN])
from collections import Counter
c=Counter(); [c.update({q['mat']:q['I'][1]//3}) for q in L]; print(c)
