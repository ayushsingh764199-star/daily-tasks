"""The Frozen Sea: a rocky shore, Iceharbor with its thick stone cabins, a harbour full of boats that cannot leave, the pack ice, the Frozen Wreck, a field of old masts, and the Singing Rock, round which one single note hangs in the air as ice.
Written to /home/claude/yraw. Tools come from valley.py, caldera.py, underworld.py and peaks.py. It lies at x - 28000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); rd=lambda n:open(HERE+'/%s.py'%n).read(); SRC,USRC,CSRC,PSRC=rd('valley'),rd('underworld'),rd('caldera'),rd('peaks')
exec(SRC[:SRC.index('STREAM=curve')]); GX=-28000; OUT='/home/claude/yraw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(141); rnd=random.Random(141)
STREAM=curve([(-352,-150),(-262,-128),(-196,-96),(-120,-84),(-44,-92),(30,-88),(96,-74),(150,-92),(222,-70),(352,-98)]) # the Long Lead: a crack of black water right across the ice
LAKES=[(-104,-136,11,1.6),(-212,40,17,1.6),(206,-14,14,1.6),(66,-236,9,1.4)]
ROADS=[curve([(0,196),(9,158),(-5,126),(0,102),(0,30),(0,-36),(3,-64),(-7,-104),(9,-150),(-4,-198),(0,-236),(0,-262),(0,-290)]),
 curve([(-7,-104),(-40,-112),(-68,-116),(-84,-124)]),curve([(9,-150),(52,-160),(96,-164),(124,-176)]),curve([(-6,41),(-24,41),(-54,40),(-92,48),(-130,44),(-172,52)]),curve([(6,45),(24,45),(54,50),(84,66),(120,82),(156,88)]),
 curve([(-172,52),(-206,84),(-222,120)]),curve([(124,-176),(168,-204),(196,-226)]),curve([(-84,-124),(-86,-150),(-120,-168),(-146,-196),(-160,-212)]),curve([(-4,-198),(38,-210),(82,-224)]),curve([(84,66),(82,108),(70,142)]),curve([(-92,48),(-98,92),(-100,122)]),curve([(-160,-212),(-196,-222),(-218,-240)])]
CAT=(0,-300); NETS=(-88,-128,-.9); WRECK=(136,-184,-.7); MAST=(-152,-206,.8); LIGHT=(166,90,-1.7); STONES=(68,150,-2.5); LOOK=[(-226,128,2.2),(202,-232,-.9),(-224,-246,.8)]; HUT=(88,-226); SEAL=(-186,48); CAMP2=(-100,128)
CRAG=[(-226,128,30,13),(202,-232,28,13),(-224,-246,28,13),(120,160,26,10),(-60,170,24,9),(236,60,30,14),(-240,20,16,7),(150,30,20,8),(-150,110,22,9)]
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def terrain():
    e=np.hypot(X/302,(Z+128)/320)+(fb(5,1440)-.5)*.26; b=fb(7,1403,4); shore=ss(-52,-30,Z+(fb(14,1404,3)-.5)*46+10*np.sin(X*.021)); shore=np.where(np.abs(X)<62,np.maximum(shore,ss(-50,-40,Z)),shore)
    land=2.2+(b-.42)*7+(fb(22,1409,3)-.5)*1.4; rg=1-abs(2*fb(26,1411,3)-1); ice=.42+.10*fb(30,1412,2)+2.3*ss(.80,.97,rg)*ss(.45,.70,fb(6,1413,2)) # flat, with ridges where two plates have met
    h=ice*(1-shore)+land*shore; m=ss(.84,1.02,e); cl=(18+24*fb(9,1421,4))*(.55+.45*shore); h=h*(1-m)+(h+cl*(.35+.65*ss(.18,.5,fb(14,1422,3)*m+.25*m)))*m
    for x,z,r,A in CRAG: q=np.hypot(X-x,Z-z)+(fb(19,1450+int(abs(x)),3)-.5)*r*.6; h+=A*(1-ss(r*.30,r*1.05,q))
    h=np.maximum(h,.36)
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,186,12,20,2.2); flat(*STONES[:2],12,12,2.6); flat(*CAMP2,11,10,2.6); flat(*LIGHT[:2],13,14,5.0); flat(*SEAL,14,12,1.0); flat(*HUT,9,9,.5); flat(*NETS[:2],12,10,.46); flat(*WRECK[:2],24,14,.46); flat(*MAST[:2],22,14,.46)
    for x,z,_ in LOOK: flat(x,z,6.5,7,min(16,gy(h,x,z)))
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),7); w=(1-ss(3.5,9,road)); h=h*(1-w)+np.clip(hb,.44,14)*w
    n=(fb(30,1477,2)-.5)*2.4; s=np.full(X.shape,400.,np.float32)
    q=seg(STREAM)+n*.9; k=(1-ss(1.6,3.4,q+(fb(9,1478,2)-.5)*2.2))*np.where(road<6,ss(2.4,5.5,road),1)*(e<.93); bank=1-ss(3,14,q); h=h*(1-bank)+np.minimum(h,.42)*bank; h=h*(1-k)+(-1.5)*k; s=np.minimum(s,q)
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,(Z-z)*1.1)+n*1.4; bank=1-ss(r+2,r+12,q); h=h*(1-bank)+np.minimum(h,.44)*bank; k=1-ss(r-1.2,r+.8,q); h=h*(1-k)+(-d)*k; s=np.minimum(s,np.maximum(q-r,0))
    a=np.abs(X); w=(1-ss(50,64,a))*(1-ss(0,9,np.maximum(Z-102,-38-Z))); h=h*(1-w)+1.7*w # Iceharbor
    q=np.hypot(X,Z+298); w=1-ss(74,102,q+n); h=h*(1-w)+.46*w # the still place round the rock
    return h,road,s,shore
H,ROAD,STR,SHORE=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'slab':.5,'banner':.5,'marble':.45,'snow':.34,'ice':.22,'glac':.12,'held':.12,'deepice':.16,'web':.8,'bark':.5})
i=CSRC.index('# ------------------------------------------------------------- Emberforge'); exec(CSRC[i:CSRC.index('HOUSES=[')])
put0=put; MAP={'magma':'lit','basalt':'dstone'}
def put(mat,*a,**k): put0(MAP.get(mat,mat),*a,**k)
i=USRC.index('def beam('); exec(USRC[i:USRC.index('def headframe(')])
i=PSRC.index('def cloth(t'); exec(PSRC[i:PSRC.index('# ------------------------------------------------------------- Snowwatch')].replace("'inn8'","'inn15'").replace("4.2,7) for","4.2,7) for"))
Q=lambda t,a,b:[float(q) for q in t.go(np.array([[a,0,b]]))[0][[0,2]]]
def dory(x,z,yaw,L=2.6,tilt=.0,snow_=1): # a small boat, frozen in where it was tied up
    t=At(x,z,yaw,max(gh(x,z),.40)-.12); R_=rot('z',tilt); hl=lambda v:max(0,1-abs(2*v-1)**2.4)**.7; m=rnd.choice(['cloth_b','red','green','wood'])
    for s in(1,-1):
        for f in(False,True): grid(t,m if not f else 'wood',lambda u,v:list(R_@np.array([s*1.0*hl(v)*(.45+.55*u**.7),.95*u+.30*(2*v-1)**4,(v-.5)*2*L])),4,14,flip=(s>0)^f)
    snow_ and grid(t,'snow',lambda u,v:list(R_@np.array([(u*2-1)*.93*hl(v),.70+.16*math.sin(u*3.14),(v-.5)*2*L*.95])),5,10,flip=True); [box(t,'timber',tuple(R_@np.array([0,.86,b])),(1.7,.07,.26),R_) for b in(-.9,.7)]; solid(t,0,0,.95,L*.85)
def rack(x,z,yaw,n=3): # nets, hung up to dry, and frozen like that
    t=At(x,z,yaw)
    for k in range(n+1): a=(k-n/2)*2.2; [beam(t,'timber',(a,-.4,s*.55),(a,2.5,-s*.12),.10) for s in(1,-1)]; ring_(*Q(t,a,0),.45)
    beam(t,'timber',(-n*1.1-.4,2.3,0),(n*1.1+.4,2.3,0),.09); box(t,'snow',(0,2.40,0),(n*2.2+.7,.08,.16))
    for k in range(n): a=(k-n/2+.5)*2.2; nt=lambda u,v:(a+(u*2-1)*1.05,2.28-1.75*v-.12*math.sin(u*3.14)*v,.10*math.sin(u*6+v*4+k)); [put('hay',np.array([t.go(np.array([p]))[0] for p in (np.array(nt(u0,v0))-o_,np.array(nt(u0,v0))+o_,np.array(nt(u1,v1))-o_,np.array(nt(u1,v1))+o_)]),np.array([t.go(np.array([[0,0,1.]]))[0]-t.go(np.array([[0,0,0.]]))[0]]*4),np.array([[0,0],[.1,0],[0,1],[.1,1]]),[0,1,2,1,3,2,2,1,0,2,3,1],np.ones(4)*.95) for (u0,v0,u1,v1,o_) in [(j/9,0,j/9,1,np.array([.026,0,0])) for j in range(10)]+[(0,j/8,1,j/8,np.array([0,.026,0])) for j in range(9)]]; icicles(t,a-.9,a+.9,.62,.05,5,.35); [cyl(t,rnd.choice(['red','ochre','bone']),(a-.8+.4*j,2.18-.06*(j%2),.10),.08,.08,.14,7) for j in range(5)]
def ship(x,z,yaw,R_,S=1.,masts=(0.,),wreck=True,y=.35): # a big one. Ribs show where the ice has taken the planks
    t=At(x,z,yaw,y); Lh=11.*S; hull=lambda v:(max(0,1-abs(2*v-1)**2.6))**.62; W=2.9*S; g=random.Random(int(x))
    p_=lambda s,u,v:tuple(R_@np.array([s*W*1.03*hull(v)*(.34+.66*u**.6),-1.6*S+5.0*S*u+1.6*S*(2*v-1)**4,(v-.5)*2*Lh]))
    for s in(1,-1):
        for f in(False,True):
            for a,b in(((0,.40),(.60,1.)) if s==1 and wreck else ((0,1.),)): grid(t,'wood',lambda u,v:list(R_@np.array([s*W*hull(a+(b-a)*v)*(.34+.66*u**.6),-1.6*S+5.0*S*u+1.6*S*(2*(a+(b-a)*v)-1)**4,(a+(b-a)*v-.5)*2*Lh])),7,int(26*(b-a)),flip=(s>0)^f,two='timber')
        for k in range(17): v=.09+k*.051; beam(t,'timber',p_(s,.2,v),p_(s,.6,v),.13*S); beam(t,'timber',p_(s,.6,v),p_(s,1.,v),.13*S)
        for k in range(20): v0,v1=.04+k*.046,.04+(k+1)*.046; beam(t,'timber',p_(s,1.0,v0),p_(s,1.0,v1),.16*S); beam(t,'red' if k%7 else 'ochre',p_(s,.80,v0),p_(s,.80,v1),.07*S)
    grid(t,'wood',lambda u,v:list(R_@np.array([(u*2-1)*2.7*S*hull(v),2.2*S,(v-.5)*2*Lh*.96])),6,20,flip=True); grid(t,'snow',lambda u,v:list(R_@np.array([(u*2-1)*2.4*S*hull(v),2.32*S+.22*S*math.sin(u*3.14)*(1+.4*math.sin(v*17)),(v-.5)*2*Lh*.92])),8,20,flip=True)
    box(t,'dark',tuple(R_@np.array([0,1.2*S,0])),(2.2*S,1.6*S,Lh*1.3),R_)
    for k,b in enumerate(masts): # yards, a torn sail, ropes of ice
        q=lambda c:tuple(R_@np.array(c,float)); H_=(13.5-1.6*abs(k-1))*S; beam(t,'timber',q((0,1.,b*Lh)),q((.4,H_,b*Lh-.8)),.24*S); [beam(t,'timber',q((-w_,h_*S,b*Lh+.2)),q((w_,(h_-.6)*S,b*Lh)),.12*S) for w_,h_ in((3.6*S,8.8),(2.4*S,11.6))]
        grid(t,'linenw',lambda u,v:list(R_@np.array([(-3.2+5.0*u*(1-.35*v))*S,(8.6-5.2*v*(.5+.5*u))*S,b*Lh+.3+.8*math.sin(u*3+k)*math.sin(v*3)])),8,8,two='linenw'); [beam(t,'ice',q((s*W*.95,2.8*S,b*Lh+c)),q((.3,(H_-1.4),b*Lh-.5)),.035*S) for s in(1,-1) for c in(-1.6,.0,1.6)]; icicles(At(x,z,yaw,y),-.1,.1,H_*.5,0,1,.1)
    beam(t,'timber',tuple(R_@np.array([0,3.6*S,Lh*.98])),tuple(R_@np.array([0,6.2*S,Lh+4.4*S])),.17*S)
    for v in np.linspace(.08,.92,30):
        for s in(1,-1): q=p_(s,.98,v); cyl(t,'ice',(q[0]*1.02,q[1]-.05,q[2]),.09*S,.0,-g.uniform(.5,1.9)*S,5); g.random()<.8 and box(t,'snow',(q[0],q[1]+.12*S,q[2]),(.5,.16,1.1),R_)
    [solid(t,0,q*Lh*.30,(2.7-abs(q)*.6)*S,Lh*.15) for q in(-2.4,-1.2,0,1.2,2.4)]; return t
# ------------------------------------------------------------- Iceharbor
HOUSES=[(-14.5,68,math.pi/2,8.6,6.2),(14.5,70,-math.pi/2,8.0,6.2),(-14.5,53,math.pi/2,8,6),(15.5,52,-math.pi/2,10.4,7.0,2,'chart'),(-16.5,30,math.pi/2,12.8,8.0,2,'inn15'),(-14.5,11,math.pi/2,8.4,6.0),(14.5,20,-math.pi/2,8,6.0),(14.5,4,-math.pi/2,8,6),(-14.5,-5,math.pi/2,8,6),(-14.5,-21,math.pi/2,8,6),(14.5,-13,-math.pi/2,8.4,6),
 (-38,64,1.75,8.2,6.0),(-41,20,1.55,8,6),(-41,5,1.5,8.2,6.0),(-40,-11,1.4,8,6),(39,66,-1.8,8.2,6.0),(41,19,-1.6,8,6),(41,4,-1.5,8.4,6.0),(12.5,88,2.75,8,6),(-26,85,2.7,8,6),(26,86,-2.75,8.2,6.0),(40,33,-1.57,8,6),(-12.5,89,-2.75,8,6),(39,-12,-1.4,8,6)]
for q in HOUSES: shouse(*q[:5],*(q[5:] or (1,)),**({'col':rnd.choice(['dstone','dstone','dstone','wood'])}))
LP=[(-4.6,59),(4.6,44),(-4.6,40),(4.6,13),(-4.6,-8),(4.6,-20),(-4.6,-33),(4.6,78),(-30,46),(31,40),(-28,4),(28,10),(6,122),(5,160),(9,-62),(-12,-88),(3,-116),(13,-148),(-1,-176),(5,-204),(-5,-232),(5,-252),(-36,-108),(-66,-111),(44,-155),(84,-159),(-66,48),(-104,42),(-142,49),(68,60),(108,82),(-98,-132),(-116,-161),(-136,-190),(28,-203),(60,-221),(82,124),(-92,86),(150,-198),(182,-212),(-186,-226),(-204,92)]
for x,z in LP: lamp_(x,z)
STALLS=[(7.2,35,-1.9),(7.6,28.5,-1.3),(-7,39.5,1.5),(-7.4,20.5,1.2)]
for n_,(x,z,yw) in enumerate(STALLS):
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.6,.1,1.2)); box(t,'timber',(0,.4,.5),(2.5,.75,.06)); [box(t,'timber',(a*1.3,1.25+.2*(b<0),b*.6),(.09,2.5+.4*(b<0),.09)) for a in(1,-1) for b in(1,-1)]; cloth(t,['cloth_b','hay','cloth_r'][n_%3],-1.6,1.6,-1.0,1.2,2.95,2.4,.10); grid(t,'snow',lambda u,v:[(u-.5)*2.9,2.98-.5*v+.16*math.sin(u*3.14)*math.sin(v*3.14),-.95+2.0*v],7,5); solid(t,0,0,1.3,.65); [cyl(t,rnd.choice(['silver','silver','red','bone']),(-1.05+i%5*.52,.85,-.25+(i//5)*.45),.20,.18,.12,9) for i in range(10)]
t=At(0,36,0) # the square: the ship’s bell on two whale bones. It has not rung since the autumn
cyl(t,'dstone',(0,-.2,0),2.0,1.8,.5,16); [beam(t,'bone',(s*(1.5-.15*k*k*.4),.2+.8*k,0),(s*(1.5-.15*(k+1)**2*.4),.2+.8*(k+1),0),.17-.02*k) for s in(1,-1) for k in range(4)]; beam(t,'timber',(-1.,3.0,0),(1.,3.0,0),.12); grid(t,'gold',lambda u,v:[math.sin(u*math.tau)*(.16+.36*v**1.7),2.85-.9*v,math.cos(u*math.tau)*(.16+.36*v**1.7)],18,7); icicles(t,-.4,.4,1.95,0,5,.5); ring_(0,36,1.7)
for z in(103,-37): # two jaw bones of a whale make a gate
    t=At(0,z,0)
    for s in(1,-1): P=[np.array([s*(5.0-4.6*(1-math.cos(q*1.5))*.62),-.6+8.4*math.sin(q*1.5),0]) for q in np.linspace(0,1,8)]; [beam(t,'bone',tuple(P[k]),tuple(P[k+1]),.40-.030*k) for k in range(7)]; ring_(s*5.0,z,.6); beam(t,'snow',tuple(P[4]+[0,.36,0]),tuple(P[7]+[0,.26,0]),.16)
    icicles(t,-2.2,2.2,7.4,0,9,.8)
for x,z,yw in((-26,70,.1),(26,70,-.1),(-27,-14,1.4),(27,-10,1.7),(25,51,.2),(-28,33,1.6)): rack(x,z,yw,2)
# the quay, and everybody’s boats
deck(-46,-41.5,-6.5,-41.5,3.4,1.5); deck(6.5,-41.5,46,-41.5,3.4,1.5); [deck(x,-43,x,-60,2.2,1.0) for x in(-36,-20,20,36)]
top(At(0,-41.5,0,1.5),-26,0,20,1.7,lambda a,b:np.full(a.shape,.12)); top(At(0,-41.5,0,1.5),26,0,20,1.7,lambda a,b:np.full(a.shape,.12)); [top(At(x,-51.5,0,1.0),0,0,1.1,8.5,lambda a,b:np.full(a.shape,.12)) for x in(-36,-20,20,36)]
for k,(x,z) in enumerate([(-32.6,-50),(-39.5,-54),(-23.4,-56),(-16.4,-49),(16.4,-55),(23.4,-50),(32.4,-56),(39.6,-50),(-52,-58),(54,-62),(-14,-68),(-44,-70),(30,-70)]): dory(x,z,rnd.uniform(-.25,.25),rnd.uniform(2.3,3.1),rnd.uniform(-.25,.25))
t=At(37,48,-1.5); [cyl(t,'timber',(a*3,-.5,b*2.2),.16,.14,4.2,7) for a in(1,-1) for b in(1,-1)]; gable(t,3.6,3.8,3.0,1.8); box(t,'wood',(0,1.5,-2.2),(6,3,.14)); solid(t,0,-2.2,3.,.2); box(t,'timber',(0,.8,-.9),(4.4,.14,1.1)); solid(t,0,-.9,2.2,.6); [ring_(*Q(t,a*3,b*2.2),.25) for a in(1,-1) for b in(1,-1)] # the salvage workshop
[box(t,rnd.choice(['wood','timber','red']),(-1.8+k*.9,1.1,-.9),(.6,.5,.5),rot('y',rnd.random())) for k in range(5)]; [beam(t,'iron',(2.0,.1,1.),(2.0,2.4,.2),.09),beam(t,'iron',(1.3,.35,1.),(2.7,.35,1.),.10),beam(t,'iron',(1.6,2.2,.25),(2.4,2.2,.25),.07)]
# ------------------------------------------------------------- the places
x,z,yw=NETS; t=At(x,z,yw) # the fishing holes
for a,b in((-4,-5),(2,-7),(6,-3)): q=Q(t,a,b); s=At(*q,0,.43); grid(s,'dark',lambda u,v:[math.cos(-u*math.tau)*.62*v,.05,math.sin(-u*math.tau)*.62*v],14,2); [box(s,'glac',(math.cos(k*.785)*.86,.10,math.sin(k*.785)*.86),(.42,rnd.uniform(.2,.5),.34),rot('y',k)) for k in range(8)]
rack(*Q(t,-8,1),yw+1.2,2); rack(*Q(t,9,3),yw-.9,2); box(t,'wood',(4.4,.28,-1.4),(1.5,.5,.5)); [heap(*Q(t,a,b),1.6,1.,.9,yw) for a,b in((-6,-9),(9,-7))]
x,z,yw=WRECK; W_=rot('z',.22)@rot('x',-.07); ship(x,z,yw,W_,1.75,(-.45,.08,.52)) # the Good Morning
g=random.Random(4); [crag(x+math.cos(a)*q,z+math.sin(a)*q*.9,g.uniform(.8,1.7),g.uniform(1.,4.2),'glac',k,.4,g.uniform(-.4,.4)) for k,(a,q) in enumerate([(g.random()*6.28,g.uniform(22,29)) for _ in range(22)]) if ROAD[int(z+math.sin(a)*q*.9+OZ),int(x+math.cos(a)*q+OX)]>6]
[box(At(x+a,z+b,rnd.random()*3,.42),rnd.choice(['wood','timber']),(0,.3,0),(rnd.uniform(.6,1.1),.7,.7),rot('z',rnd.uniform(-.3,.3))) for a,b in((-14,10),(-17,6),(-9,15),(3,18),(-20,-3),(12,16))]
x,z,yw=MAST; g=random.Random(9) # the Forest: masts of ships that went down before anybody wrote it down
for k in range(17):
    a=k*2.4; r=3.2+4.6*math.sqrt(k); X_,Z_=x+math.sin(a)*r,z+math.cos(a)*r
    if ROAD[int(Z_+OZ),int(X_+OX)]<3.2: continue
    t=At(X_,Z_,g.random()*6,.4); h_=g.uniform(6,13); e=(g.uniform(-2.2,2.2),h_,g.uniform(-2.2,2.2)); beam(t,'timber',(0,-1,0),e,.24); m=np.array(e)*.72; beam(t,'timber',tuple(m+[-2.2,.2,.3]),tuple(m+[2.2,-.2,-.3]),.10); ring_(X_,Z_,.45); [box(t,'glac',(math.sin(j*1.6)*.7,.25,math.cos(j*1.6)*.7),(.8,g.uniform(.5,1.2),.6),rot('y',j)) for j in range(4)]; [cyl(t,'ice',tuple(m+[-1.8+.6*j,-.1,.1]),.05,.0,-g.uniform(.4,1.4),5) for j in range(6)]
    k%3==0 and grid(t,'linenw',lambda u,v:list(m+np.array([-1.7+2.8*u*(1-.5*v),.05-2.6*v*(.4+.6*u),.2*math.sin(u*5)])),6,5,two='linenw'); k%4==1 and [cyl(t,'timber',tuple(np.array(e)*.86+[0,-.4,0]),.7,.8,.8,10)]; k%5==2 and box(t,'red',tuple(np.array(e)+[.6,-.4,0]),(1.1,.5,.03))
x,z,yw=LIGHT; t=At(x,z,yw); grid(t,'dstone',lambda u,v:[math.sin(u*math.tau)*(3.0-.9*v),-1+13*v,-4+math.cos(u*math.tau)*(3.0-.9*v)],22,12,flip=True) # the old light. They stopped lighting it when the women began to sing
[grid(t,'red',lambda u,v:[math.sin(u*math.tau)*(3.04-.9*(y+v*.12)),-1+13*(y+v*.12),-4+math.cos(u*math.tau)*(3.04-.9*(y+v*.12))],22,2,flip=True) for y in(.35,.65)]; cyl(t,'wood',(0,12,-4),2.9,2.9,.2,20); grid(t,'pane',lambda u,v:[math.sin(u*math.tau)*1.5,12.2+2.0*v,-4+math.cos(u*math.tau)*1.5],12,1,flip=True); cyl(t,'iron',(0,14.2,-4),2.1,.2,1.3,14); cyl(t,'snow',(0,14.45,-4),1.8,.2,1.15,14); [beam(t,'iron',(math.sin(a)*2.7,12.2,-4+math.cos(a)*2.7),(math.sin(a)*2.7,13.1,-4+math.cos(a)*2.7),.04) for a in np.arange(12)*.5236]; box(t,'dark',(0,1.2,-1.12),(1.3,2.4,.2)); box(t,'timber',(0,2.5,-1.05),(1.7,.2,.3)); solid(t,0,-4,2.7,2.7); [box(t,'lit',(0,y,-1.75+.075*y),(.5,.8,.12)) for y in(5.,8.4)]
heap(*Q(t,4.6,-3),2.4,1.6,1.5,.3); rack(*Q(t,-7,1),yw+1.4,2)
x,z,yw=STONES; t=At(x,z,yw) # an oar for every boat that has not come home
for k in range(26): a=-1.25+(k%9)*.3125; r=5.+3.2*(k//9); q=Q(t,math.sin(a)*r,-math.cos(a)*r+2); o=At(*q,yw+a*.4,gh(*q)); beam(o,'timber',(0,-.3,0),(rnd.uniform(-.12,.12),2.1,0),.05); box(o,'wood',(0,2.3,0),(.22,.8,.05)); box(o,'snow',(0,2.72,0),(.24,.06,.09)); box(o,rnd.choice(['red','cloth_b','ochre','linenw']),(0,1.5,.05),(.15,.12,.12)); ring_(*q,.12)
[crag(*Q(t,a,b),1.6,2.6,'dstone',k) for k,(a,b) in enumerate(((-8,-9),(8.4,-8.4),(0,-13)))]
x,z=SEAL; [crag(x+a,z+b,r,h_,'dstone',k) for k,(a,b,r,h_) in enumerate(((-6,14,2.2,3.6),(8,15,1.6,2.),(-17,9,2.,2.8),(14,12,1.5,2.4)))]; [crag(x+a,z+b,1.1,.8,'glac',k) for k,(a,b) in enumerate(((-9,-13),(4,-15)))]
hx,hz=HUT; shouse(hx+4,hz-5,-.5,6.4,5.,1,'hut'); DOORS.pop(); PLACES[:]=[p for p in PLACES if p[0]!='hut']; rack(hx-6,hz-3,1.1,1) # a hut on the ice, for whoever is caught by the weather
x,z=CAMP2; [beam(At(x,z,a),'bone',(0,-.2,5.4),(0,3.6,3.2),.18) or beam(At(x,z,a),'bone',(0,3.6,3.2),(0,4.8,.4),.13) for a in np.arange(8)*.785+.2 if abs(((a-3.14+3.14)%6.28)-3.14)>.5]; [ring_(x+math.sin(a)*5.4,z+math.cos(a)*5.4,.3) for a in np.arange(8)*.785+.2 if abs(((a-3.14+3.14)%6.28)-3.14)>.5]; cyl(At(x,z,0),'dstone',(0,-.05,0),.8,.8,.16,12); [box(At(x,z,0),'flame',(rnd.uniform(-.2,.2),.35,rnd.uniform(-.2,.2)),(.12,rnd.uniform(.3,.6),.12),rot('y',rnd.random())) for _ in range(5)]; PLACES.append(['lamp',x+GX,1.2,z])
for x,z,yw in LOOK: t=At(x,z,yw); [cyl(t,'timber',(a*2.1,-.6,b*2.1),.16,.13,4.2,7) for a in(1,-1) for b in(1,-1)]; box(t,'wood',(0,.18,0),(5.0,.16,5.0)); box(t,'wood',(0,1.6,-2.1),(4.4,2.8,.14)); gable(t,3.4,2.9,2.9,2.0); top(t,0,0,2.5,2.5,lambda a,b:np.full(a.shape,.26)); solid(t,0,-2.1,2.2,.15); lamp_(x+3.8*math.sin(yw+.8),z+3.8*math.cos(yw+.8),1.)
g=random.Random(77) # icebergs that were on their way somewhere, and broken plates along the ridges
BERG=[(-64,-168,6,9),(58,-128,5,7),(-196,-150,8,13),(214,-150,9,15),(-46,-232,5,8),(104,-262,8,13),(-120,-262,9,15),(168,-128,5,7),(34,-186,3.4,4.6),(-214,-186,7,10),(246,-196,8,12),(-60,-62,3.,3.6),(84,-52,3.4,4.)]
for k,(x,z,w,h_) in enumerate(BERG): crag(x,z,w,h_,'glac',k,.3,g.uniform(-.15,.15)); crag(x+w*.7,z+w*.4,w*.55,h_*.5,'glac',k+30,.3,.1); heap(x-w*.5,z+w*.5,w*.8,w*.5,1.2,g.random()*3)
for _ in range(260):
    x,z=g.uniform(-300,300),g.uniform(-440,-60); i,j=int(x+OX),int(z+OZ)
    if H[j,i]>.95 and H[j,i]<4 and ROAD[j,i]>5 and STR[j,i]>4 and math.hypot(x,z+298)>84: t=At(x,z,g.random()*6); box(t,'glac',(0,.3,0),(g.uniform(1.4,3.4),g.uniform(.25,.5),g.uniform(1.,2.4)),rot('z',g.uniform(-.8,.8))@rot('x',g.uniform(-.4,.4))); ring_(x,z,.9)
for r in ROADS: # Tor's flags: where they stand, it holds
    for k,(x,z) in enumerate(r[2::7]):
        if z>-46 or (abs(x)<9 and z<-240): continue
        a=1 if k%2 else -1; b=r[min(len(r)-1,k*7+3)]; d=np.array([b[0]-x,b[1]-z],float); d/=max(1e-3,np.linalg.norm(d)); X_,Z_=x-d[1]*2.6*a,z+d[0]*2.6*a
        if STR[int(Z_+OZ),int(X_+OX)]<3: continue
        t=At(X_,Z_,math.atan2(d[0],d[1])); beam(t,'timber',(0,-.3,0),(rnd.uniform(-.1,.1),1.75,0),.035); box(t,'red',(.24,1.52,0),(.46,.30,.02),rot('y',rnd.uniform(-.4,.4)))
# clear windows in the ice. You can see how deep it is
CLEAR=[(-22,-128,7,5),(22,-172,8,5),(-16,-218,6,5),(30,-116,5,7),(-52,-140,7,6),(74,-178,8,6),(-122,-184,6,7),(0,-262,9,6),(-30,-296,8,10),(30,-300,8,10),(46,-210,5,5)]
for x,z,a,b in CLEAR: t=At(x,z,rnd.random()*.6,.0); grid(t,'deepice',lambda u,v:[math.cos(-u*math.tau)*a*v*(1+.08*math.sin(u*19)),.03+gh(*Q(t,math.cos(-u*math.tau)*a*v,math.sin(-u*math.tau)*b*v)),math.sin(-u*math.tau)*b*v*(1+.08*math.sin(u*25))],26,5)
# ------------------------------------------------------------- the Singing Rock
TX,TZ=0,-332
for k,(a,b,w,h_) in enumerate(((0,0,7.6,15),(-6,3,4.,8.5),(6.5,2.5,4.4,9.5),(-3,7.5,2.8,4.),(9,-5,3.4,7),(-9,-5,3.6,7.6),(4,8,2.2,2.8))): crag(TX+a,TZ+b,w,h_,'dstone',k+3,.3,.0)
t=At(TX,TZ,0,.4); beam(t,'timber',(0,13,0),(0,19.5,0),.16); beam(t,'timber',(-1.4,18.4,0),(1.4,18.4,0),.09); [cyl(t,'lit',(s*1.2,17.6,0),.18,.20,.5,8) or cyl(t,'iron',(s*1.2,18.1,0),.26,.04,.2,8) for s in(1,-1)]; PLACES.append(['lamp',TX+GX,18,TZ])
[box(t,'dstone',(-1.8+.35*k,.2+.36*k,11.6-.46*k),(2.4,.4,.6)) for k in range(7)]; [cyl(t,'glac',(math.sin(k*.9)*7.4,-.4,math.cos(k*.9)*7.4),1.4,.2,rnd.uniform(1.5,4.),6) for k in range(7) if math.cos(k*.9)<.8]
CY=-318. # her note, as it left her: ring behind ring, held in the air
for k in range(6):
    r=17+9.5*k; y=3.4+1.05*k; n_=64
    for a0,a1 in((.40-.03*k,1.62),(1.70,2.98),(3.30,4.58),(4.66,math.tau-.40+.03*k),(-.30+.03*k,.30-.03*k)):
        up=3.4 if a0<0 else 0.; m_=max(12,int(n_*1.5*(a1-a0)/6.28)); th=.20+.05*k; tp=lambda u:(max(0,1-abs(2*u-1)**5))**.6
        def f(u,v): a=a0+(a1-a0)*u; b=v*math.tau; w=tp(u); r_=r+math.cos(b)*th*w+.35*math.sin(a*9+k); return [math.sin(a)*r_,y+up+math.sin(b)*(.42+.10*k)*w*(1+.30*math.sin(a*11+k*2))+(.55*math.cos(b)*w if math.sin(b)>0 else 0)*0+.55*math.sin(a*5+k),CY-TZ+math.cos(a)*r_]
        grid(t,'held',f,m_,7,flip=True)
        [cyl(t,'held',(math.sin(a)*(r+.35*math.sin(a*9+k)),y+up-.25+.55*math.sin(a*5+k),CY-TZ+math.cos(a)*(r+.35*math.sin(a*9+k))),.10,.0,-rnd.uniform(.5,2.0),5) for a in np.linspace(a0+.09,a1-.09,max(3,int(m_*.6)))]
for k in range(24): # posts of ice in a ring, thin as fingers: the sea stood up to listen
    a=k/24*math.tau
    if abs(math.sin(a)*46)<9 and math.cos(a)>0: continue
    crag(math.sin(a)*46,-298+math.cos(a)*46,.9,rnd.uniform(2.6,5.4),'glac',k,.4,rnd.uniform(-.1,.1))
FALL=[]
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-298,46),(0,-332,20),(0,-256,12)]+[(NETS[0],NETS[1],15),(WRECK[0],WRECK[1],31),(MAST[0],MAST[1],25),(LIGHT[0],LIGHT[1],15),(STONES[0],STONES[1],15)]+[(x,z,8) for x,z,_ in LOOK]+[(x,z,3.2) for x,z,_ in STALLS]+[(HUT[0],HUT[1],12),(CAMP2[0],CAMP2[1],10),(SEAL[0],SEAL[1],16),(37,48,6),(4,172,8)]+[(x,z,r+4) for x,z,r,_ in LAKES]+[(x,z,w*1.6) for x,z,w,_ in BERG]+[(a+b,c,4) for a,c in((-32,-52),(32,-52)) for b in(-8,8)]
i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
for x,z in((-24,42),(22,60),(-25,-26),(26,24),(-49,40),(49,52),(-49,-2),(50,-8)): tree(rnd.choice([0,1]),x,z,rnd.uniform(.55,.75),4)
den=fb(13,1460,3)
for _ in range(9000):
    x,z=rnd.uniform(-345,345),rnd.uniform(-60,218); i,j=int(x+OX),int(z+OZ)
    if SHORE[j,i]<.9 or rnd.random()>(den[j,i]-.36)*2.0 or not ok(x,z,2.0,5.0,.8) or (abs(x)<56 and -46<z<108): continue
    k=rnd.random(); tree(0 if k<.42 else 1 if k<.86 else 2,x,z,rnd.uniform(.55,.95),5.6)
ROCKS=[]
for _ in range(2600):
    x,z=rnd.uniform(-335,335),rnd.uniform(-60,205); i,j=int(x+OX),int(z+OZ)
    if .5<H[j,i]<34 and rnd.random()<.16 and ROAD[j,i]>3.8 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<54 and -48<z<104): s=rnd.uniform(.4,1.9)*rnd.uniform(.5,1.2); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.22*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,1490,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.80,1.2,sl+(fb(20,1491,3)-.5)*.35)*(H>1)*ss(.2,.8,SHORE); al=(1-ss(1.0,3.2,ROAD+(n-.5)*2.2))*.62*SHORE; cob=np.clip(al*(1-rock),0,1); snow=np.clip(1-rock-cob,0,1)
W=np.stack([snow*0,rock,cob,snow],2); W/=np.maximum(1e-3,W.sum(2,keepdims=True)); layers=(W*255.).astype(np.uint8)
v=fb(9,1493,4); base_=np.stack([.78+.07*v,.84+.06*v,.93+.03*v],2)*(.90+.12*n[:,:,None]); q=(cob+.35*(1-ss(2,6,ROAD))*SHORE)[:,:,None].clip(0,1); base_=base_*(1-q)+np.array([.62,.64,.68])*q*(.85+.25*n[:,:,None]); q=rock[:,:,None]; tint=base_*(1-q)+np.array([.54,.57,.64])*q
pat=ss(.50,.66,fb(12,1494,3)+.10*(n-.5)); bl=((1-SHORE)*(.18+.62*pat)*(1-ss(.8,1.6,H)))[:,:,None]; tint=tint*(1-bl)+np.stack([.50+.08*v,.70+.06*v,.82+.05*v],2)*bl # blue ice where the wind has swept
q=((1-ss(1.2,3.0,ROAD))*(1-SHORE)*.55)[:,:,None]; tint=tint*(1-q)+np.array([.86,.90,.95])*q; q=((1-ss(1.,5.,STR))*(H>-.5)*.5)[:,:,None]; tint=tint*(1-q)+np.array([.44,.66,.78])*q
cr=np.exp(-(np.abs(fb(11,1495,3)-.5)/.006)**2)*(1-SHORE)*(H<1.2)*(H>.2); tint=tint*(1-.45*cr[:,:,None])+np.array([.24,.44,.60])*.45*cr[:,:,None] # thin dark cracks
dep=np.clip((-.55-H)/1.2,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.8,0,1))*(1-rock)*(H>.9)*SHORE
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-3.6 if c>5 else 1.5)**2]=0
clear[(np.abs(X)<50)&(Z>-44)&(Z<98)]=0
CNT=60000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); pt=ss(.50,.68,fb(34,1497,2)); keep=(R.random(CNT)<clear[j,i]*(.04+.46*pt[j,i]))&(H[j,i]<22); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); kd=np.zeros(m,int); S=R.uniform(.24,.46,m); br=R.uniform(.72,.86,m); warm=np.clip(.9+R.uniform(-.1,.1,m),0,1); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'spots':g3([NETS,WRECK,MAST,LIGHT,STONES,(*SEAL,0),(*HUT,0),(*CAMP2,0)]),'looks':g3(LOOK),'falls':[],'bergs':[[x+GX,z,w] for x,z,w,_ in BERG],'rock':[TX+GX,TZ],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::3]],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'seaice.json','w'),separators=(',',':'))
v=lambda x,z:round(gh(x,z),2); print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); print('street',v(0,36),'hall',v(0,-300),'gate',v(0,-250),'spots',[v(q[0],q[1]) for q in(NETS,WRECK,MAST,LIGHT,STONES,SEAL,HUT,CAMP2)],'looks',[v(x,z) for x,z,_ in LOOK],'road low',min(gh(*p) for r in ROADS for p in r))
from collections import Counter
c=Counter(); [c.update({q['mat']:q['I'][1]//3}) for q in L]; print(c)
