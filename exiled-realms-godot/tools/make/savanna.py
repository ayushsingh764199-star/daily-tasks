"""The Golden Savanna: a plain of yellow grass under a wide sky, Sunward Camp with its round clay houses, the watering hole, three rocky hills, and the Standing Tree, which ten thousand animals are looking at.
Written to /home/claude/praw. Tools come from valley.py, caldera.py, underworld.py, swamp.py, grove.py and badlands.py. It lies at x - 26000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); rd=lambda n:open(HERE+'/%s.py'%n).read(); SRC,USRC,BSRC,GSRC,CSRC,KSRC=rd('valley'),rd('underworld'),rd('swamp'),rd('grove'),rd('caldera'),rd('badlands')
exec(SRC[:SRC.index('STREAM=curve')]); GX=-26000; OUT='/home/claude/praw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(131); rnd=random.Random(131)
STREAM=curve([(150,-176),(142,-150),(120,-122),(128,-92),(160,-70),(214,-60),(262,-30),(345,-8)])
LAKES=[(120,-128,24,1.9),(-150,110,9,.9)]
ROADS=[curve([(0,196),(-8,156),(4,124),(0,102),(0,30),(0,-36),(-4,-70),(8,-112),(-8,-156),(4,-200),(0,-236),(0,-262),(0,-290)]),
 curve([(8,-112),(44,-104),(78,-108),(90,-122)]),curve([(-8,-156),(-58,-150),(-104,-138),(-140,-146)]),curve([(6,41),(24,41),(52,42),(78,52),(112,62),(152,66)]),curve([(-6,45),(-24,45),(-52,46),(-78,58),(-116,78),(-158,86)]),
 curve([(152,66),(186,40),(206,6)]),curve([(-140,-146),(-168,-180),(-186,-204)]),curve([(78,-108),(96,-168),(150,-206),(184,-212)]),curve([(4,-200),(-44,-212),(-80,-222)]),curve([(-78,58),(-84,104),(-70,142)]),curve([(112,62),(104,96),(98,120)])]
CAT=(0,-300); HOLE=(88,-126,.9); CART=(-146,-150,.7); DEN=(160,66,-1.5); WELL2=(-166,88,1.7); GRAVE=(-68,150,2.5); LOOK=[(212,2,-2.),(190,-218,-1.),(-192,-210,.9)]; NEST=(-86,-226); CAMP2=(98,126)
KOPJE=[(212,2,30,13),(190,-218,30,14),(-192,-210,30,13),(-236,-40,26,12),(64,186,20,7),(-120,176,22,8),(246,120,28,13),(-90,-60,16,6),(76,-44,13,5)]
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def terrain():
    e=np.hypot(X/302,(Z+128)/320)+(fb(5,1340)-.5)*.26; b=fb(6,1303,4); h=2.0+(b-.45)*5.5+(fb(22,1309,3)-.5)*1.1
    m=ss(.84,1.02,e); cl=20+22*fb(8,1321,4); h=h*(1-m)+(h+cl*(.35+.65*ss(.18,.5,fb(14,1322,3)*m+.25*m)))*m # a long blue escarpment all round
    for x,z,r,A in KOPJE: # hills of round boulders
        q=np.hypot(X-x,Z-z)+(fb(19,1350+int(abs(x)),3)-.5)*r*.6; h+=A*(1-ss(r*.30,r*1.05,q))
    h=np.maximum(h,.9+.3*b)
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,186,12,20,1.6); flat(*GRAVE[:2],12,12,1.8); flat(*NEST,10,10,min(4,gy(h,*NEST))); flat(*CAMP2,10,10,min(4,gy(h,*CAMP2)))
    for x,z,_ in(CART,DEN,WELL2): flat(x,z,14,14,min(4.,max(1.4,gy(h,x,z))))
    for x,z,_ in LOOK: flat(x,z,6.5,7,min(17,gy(h,x,z)))
    x,z,yw=DEN; fx,fz=math.sin(yw),math.cos(yw); d=-((X-x)*fx+(Z-z)*fz); l=np.abs((X-x)*fz-(Z-z)*fx); k=(1-ss(14,24,l))*(1-ss(30,46,d)); h=np.where((d>7)&(k>.02),np.maximum(h,1.2+(10+3*fb(20,1355,3))*ss(7,14,d)*k),h) # the den: a hollow under a rock
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),7); w=(1-ss(3.5,9,road)); h=h*(1-w)+np.clip(hb,1.,14)*w
    n=(fb(30,1377,2)-.5)*2.4; s=np.full(X.shape,400.,np.float32)
    q=seg(STREAM)+n*.5; bank=1-ss(3.0,16,q); h=h*(1-bank)+np.minimum(h,.6)*bank; k=(1-ss(1.2,3.0,q))*np.where(road<5,ss(1.5,4.5,road),1); h=h*(1-k)+(-1.0)*k; s=np.minimum(s,q)
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,(Z-z)*1.1)+n*1.6; bank=1-ss(r+2,r+22,q); h=h*(1-bank)+np.minimum(h,.55)*bank; k=1-ss(r*.6,r+1.6,q); h=h*(1-k)+(-d)*k; s=np.minimum(s,np.maximum(q-r,0))
    flat(HOLE[0]-3,HOLE[1]-1,7,5,.7)
    a=np.abs(X); w=(1-ss(50,64,a))*(1-ss(0,12,np.maximum(Z-102,-38-Z))); h=h*(1-w)+1.4*w # Sunward Camp
    q=np.hypot(X,Z+298); w=1-ss(76,104,q+n); h=h*(1-w)+(1.2+1.2*ss(38,70,q))*w; k=(1-ss(3.5,8,road))*w; h=h*(1-k)+np.minimum(h,1.4)*k # the plain round the tree
    return h,road,s
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'slab':.5,'sandst':.40,'adobe':.42,'adobe2':.42,'reed':.6,'bark':.5,'banner':.5,'reed':.62,'cinder':.5})
i=CSRC.index('# ------------------------------------------------------------- Emberforge'); exec(CSRC[i:CSRC.index('def brazier(')].replace("'basalt'","'adobe'").replace("'dstone'","'sandst'").replace("'iron'","'timber'"))
i=USRC.index('def beam('); exec(USRC[i:USRC.index('def headframe(')])
i=BSRC.index('def cloth('); exec(BSRC[i:BSRC.index('def deck(')].replace("mat='reed',cz=0.,wall='wood'","mat='reed',cz=0.,wall='adobe'"))
_g=gable; gable=lambda t,y,a,b,Hr,cz=0.: _g(t,y,a+.35,b+.35,Hr*1.15,'reed',cz)
i=GSRC.index('def planks('); exec(GSRC[i:GSRC.index('# ------------------------------------------------------------- Glowfen')])
def rock_(t,c,s,mat='sandst'): box(t,mat,c,s,rot('y',rnd.random()*3)@rot('x',rnd.uniform(-.3,.3)))
Q=lambda t,a,b:[float(q) for q in t.go(np.array([[a,0,b]]))[0][[0,2]]]
def boulder(x,z,r,y=None,mat='sandst',sq=.75): # round, because ten thousand backs have rubbed on it
    t=At(x,z,rnd.random()*6,(gh(x,z) if y is None else y)-r*.28); a,b,c=rnd.random()*9,rnd.random()*9,rnd.uniform(.8,1.25)
    grid(t,mat,lambda u,v:[math.sin(u*math.tau)*r*c*math.sin(.12+v*2.9)*(1+.10*math.sin(u*12.566+a)),r*sq*(-math.cos(.12+v*2.9))*(1+.06*math.sin(u*6.283+b))+r*.3,math.cos(u*math.tau)*r*math.sin(.12+v*2.9)*(1+.09*math.sin(u*18.85+b))],14,7,flip=False); ring_(x,z,r*.9)
def lamp_(x,z,s=1.): # a gourd with a light in it, on a crooked stick
    t=At(x,z,rnd.random()*6); beam(t,'timber',(0,-.2,0),(.06,1.5*s,.05),.10); beam(t,'timber',(.06,1.5*s,.05),(-.10,2.7*s,0),.085); beam(t,'timber',(-.10,2.7*s,0),(.55,2.85*s,.05),.07); beam(t,'hay',(.5,2.82*s,.05),(.5,2.5*s,.05),.02); cyl(t,'adobe2',(.5,2.42*s,.05),.09,.05,.12,9); cyl(t,'lit',(.5,2.20*s,.05),.14,.10,.22,9); cyl(t,'adobe2',(.5,2.10*s,.05),.08,.14,.10,9); ring_(x,z,.16); q=Q(t,.5,.05); PLACES.append(['lamp',q[0]+GX,2.3*s,q[1]])
def rond(x,z,yaw,w,d,fl=1,kind='home'): # a round house of clay with a painted band, and a high hat of grass
    t=At(x,z,yaw); F=.26; hw,hd=w/2,d/2; m=rnd.choice(['adobe','adobe','adobe2']); el=lambda a,k=1.:(math.sin(a)*hw*k,math.cos(a)*hd*k); T=F+2.55
    R1=lambda mt,k,y0,y1,k1=None,n=24: grid(t,mt,lambda u,v:[el(u*math.tau,k+((k1 or k)-k)*v)[0],y0+(y1-y0)*v,el(u*math.tau,k+((k1 or k)-k)*v)[1]],n,1)
    R1('sandst',1.06,-.6,F+.35,1.04); R1(m,1.,F+.35,T,.97); R1(rnd.choice(['ochre','red','dark']),1.012,F+1.95,F+2.17,1.008); grid(t,'sandst',lambda u,v:[el(u*math.tau,.95+.11*v)[0],F+.35,el(u*math.tau,.95+.11*v)[1]],24,1,flip=True)
    for i in range(1,12): # small windows, and drawings between them
        a=i/12*math.tau; p=el(a); rr=rot('y',math.atan2(p[0]/hw**2,p[1]/hd**2)); q=lambda c:tuple(np.array([p[0],F+1.35,p[1]])+rr@np.array(c))
        if i%3==0: box(t,'lit',q((0,0,0)),(.55,.62,.10),rr); box(t,'timber',q((0,.36,.04)),(.78,.10,.14),rr); box(t,'timber',q((0,-.36,.05)),(.78,.10,.18),rr); box(t,'timber',q((0,0,.06)),(.06,.62,.06),rr)
        else: [box(t,'linenw' if i%2 else 'ochre',q((b,-.05+.18*(j%2),.03)),(.10,.34,.03),rr@rot('z',.6*(1 if j%2 else -1))) for j,b in enumerate((-.24,-.08,.08,.24))]
    box(t,m,(0,F+1.2,hd-.05),(2.0,2.5,.66)); box(t,'dark',(0,F+1.05,hd+.24),(1.24,2.1,.08)); box(t,'timber',(0,F+2.18,hd+.28),(1.7,.16,.2)); [box(t,'timber',(s*.72,F+1.05,hd+.28),(.13,2.2,.16)) for s in(1,-1)]; box(t,'sandst',(0,.04,hd+.95),(2.2,.40,1.5))
    Rw,Rd=hw+1.15,hd+1.15; Hr=1.9+max(hw,hd)*.55; [grid(t,'reed',lambda u,v,k=k:[math.sin(u*math.tau)*Rw*(1-v)*(1+.02*math.sin(u*70)),T-.42+k*.0+(Hr+.42)*(v**.92),math.cos(u*math.tau)*Rd*(1-v)*(1+.02*math.sin(u*70))],30,7,flip=True,two='timber') for k in(0,)]
    for f_ in(.0,.36,.68): grid(t,'reed',lambda u,v:[math.sin(u*math.tau)*Rw*(1.03-f_+.04*v),T-.60+(Hr+.42)*(f_**.92)+.30*v*0-.26*(1-v)*0+.24*v,math.cos(u*math.tau)*Rd*(1.03-f_+.04*v)],30,1,two='reed')
    cyl(t,'hay',(0,T+Hr-.35,0),.34,.12,.8,9); beam(t,'timber',(0,T+Hr,0),(.05,T+Hr+.9,0),.07)
    for i in range(10): a=(i+.5)/10*math.tau; b=el(a,1.0); beam(t,'timber',(b[0]*1.0,T-.05,b[1]*1.0),(math.sin(a)*Rw*.98,T-.42,math.cos(a)*Rd*.98),.08)
    solid(t,0,0,hw*.99,hd*.72); solid(t,0,0,hw*.72,hd*.99); top(t,0,hd+.9,1.1,.8,lambda a,b:np.full(a.shape,F)); top(t,0,0,Rw,Rd,lambda lx,lz:np.where(np.hypot(lx/Rw,lz/Rd)<.96,T-.4+Hr*(1-np.hypot(lx/Rw,lz/Rd)),0))
    f=np.array([math.sin(yaw),0,math.cos(yaw)]); p=np.array([x,0,z])+f*(hd+.32); DOORS.append([round(p[0]+GX,3),round(t.y+F,3),round(p[2],3),round(yaw,4)]); q=p+f*.85; PLACES.append([kind,q[0]+GX,0.,q[2],yaw]); 
    for _ in range(rnd.randrange(1,4)): a=rnd.uniform(1.,5.2); c=el(a,1.0); u=np.array([math.sin(a),math.cos(a)])*.42; cyl(t,'adobe2',(c[0]+u[0],.0,c[1]+u[1]),.13,.21,.30,10); cyl(t,'adobe2',(c[0]+u[0],.30,c[1]+u[1]),.21,.10,.18,10)
    return t
def tent(x,z,yaw,w=4.6,d=3.6,m='cloth_r'): # a trader's tent, open to the street
    t=At(x,z,yaw); [beam(t,'timber',(a*w/2,-.2,b*d/2),(a*w/2,2.2 if b>0 else 1.7,b*d/2),.11) for a in(1,-1) for b in(1,-1)]; [beam(t,'timber',(a*w/2,-.2,0),(a*w/2,3.0,0),.12) for a in(1,-1)]; beam(t,'timber',(-w/2-.4,3.0,0),(w/2+.4,3.0,0),.11)
    for s in(1,-1): grid(t,m,lambda u,v:[(u*2-1)*(w/2+.5),3.02-(.85 if s>0 else 1.35)*v-.16*math.sin(u*3.14*3)**2*v,s*v*(d/2+.4)],12,4,two=m)
    grid(t,'hay',lambda u,v:[(u*2-1)*w/2,.02,(v*2-1)*d/2],4,4,flip=True); [box(t,rnd.choice(['wood','hay','red','ochre']),(-w/2+.7+k*1.0,.3,-d/2+.6),(.7,.55,.6),rot('y',rnd.random())) for k in range(int(w)-1)]; solid(t,0,-d/2+.6,w/2-.3,.5); [ring_(*Q(t,a*w/2,0),.15) for a in(1,-1)]
def kraal(x,z,r,yaw=0.): # a fence of thorn and poles, with a gap
    n=int(r*3.0)
    for k in range(n):
        a=yaw+.35+k/n*(math.tau-.7); X_,Z_=x+math.sin(a)*r,z+math.cos(a)*r; t=At(X_,Z_,a); beam(t,'timber',(0,-.2,0),(rnd.uniform(-.1,.1),rnd.uniform(1.1,1.5),0),.09); k<n-1 and [beam(t,'timber',(0,h_,0),(r*(math.tau-.7)/n,h_+rnd.uniform(-.08,.08),-.06),.06) for h_ in(.5,1.0)]; ring_(X_,Z_,.45)
# ------------------------------------------------------------- Sunward Camp
HOUSES=[(-14.5,68,math.pi/2,7.6,7.0),(14.5,70,-math.pi/2,7.4,6.8),(-14.5,54,math.pi/2,7.2,6.6),(15.5,53,-math.pi/2,11,7.2,2,'map'),(-16.5,30,math.pi/2,13,8.2,2,'inn14'),(-14.5,12,math.pi/2,7.6,7.0),(14.5,20,-math.pi/2,7.2,6.6),(14.5,5,-math.pi/2,7.2,6.6),(-14.5,-4,math.pi/2,7.2,6.6),(-14.5,-19,math.pi/2,7.2,6.6),(14.5,-12,-math.pi/2,7.4,6.8),
 (-40,68,1.75,7.6,7.0),(-41,28,1.57,7.2,6.6),(-41,13,1.5,7.6,7.0),(-40,-3,1.4,7.2,6.6),(40,70,-1.8,7.6,7.0),(41,55,-1.65,7.2,6.6),(41,14,-1.5,7.6,7.0),(12.5,89.5,2.75,7.4,6.8),(-25,87,2.7,7.2,6.6),(25,88,-2.75,7.4,6.8),(41,29,-1.57,7.2,6.6),(-12.5,90,-2.75,7.2,6.6),(40,-1,-1.4,7.2,6.6),(-40,-19,1.3,7.2,6.6),(40,-17,-1.3,7.2,6.6)]
for k,q in enumerate(HOUSES): (bhouse if len(q)>5 else rond)(*q[:5],*(q[5:]))
for x,z in((-4.6,60),(4.6,45),(-4.6,40),(4.6,13),(-4.6,-8),(4.6,-20),(-4.6,-31),(4.6,78),(-31,50),(31.5,50),(-31,6),(31.5,8),(6,122),(-8,-80),(12,-108),(-12,-150),(8,-190),(-5,-216),(5,-246)): lamp_(x,z)
STALLS=[(8.2,36,-1.7),(8.4,29.,-1.5),(-8.2,40.5,1.6),(-8,20,1.4)]
for n_,(x,z,yw) in enumerate(STALLS): tent(x,z,yw,3.8,2.8,['cloth_r','cloth_b','ochre','cloth_r'][n_])
t=At(0,36,0); grid(t,'sandst',lambda u,v:[math.sin(u*math.tau)*(1.75+.25*v),-.2+1.05*(1-v) if False else -.2+1.05*v,math.cos(u*math.tau)*(1.75+.25*v)],20,2,flip=True); cyl(t,'dark',(0,.35,0),1.6,1.6,.06,18); grid(t,'sandst',lambda u,v:[math.sin(u*math.tau)*(1.6+.42*v),.86,math.cos(u*math.tau)*(1.6+.42*v)],20,1); [beam(t,'timber',(s*1.9,-.2,0),(s*1.5,3.1,0),.16) for s in(1,-1)]; beam(t,'timber',(-1.7,3.0,0),(1.7,3.0,0),.14); beam(t,'hay',(0,3.,0),(0,1.3,0),.04); cyl(t,'wood',(0,1.0,0),.20,.24,.36,10); ring_(0,36,2.1) # the well. It is dry
kraal(26,30,6.4,-1.57); kraal(-27,58,5.8,1.57); cask=lambda t,x,z:cyl(t,'adobe2',(x,0,z),.2,.32,.7,10)
for x,z in((-25,72),(26,72),(-26,-12),(26,-6),(26,48),(-27,20)): t=At(x,z,rnd.random()*3); [beam(t,'timber',(a*1.2,-.1,0),(a*1.2,1.6,0),.09) for a in(1,-1)]; beam(t,'timber',(-1.3,1.6,0),(1.3,1.6,0),.07); grid(t,rnd.choice(['cloth_r','cloth_b','ochre']),lambda u,v:[-1.1+2.2*u,1.6-1.2*v,.08*math.sin(u*9+v*3)],8,3,two='linenw'); [cask(t,1.9+.7*k,.2) for k in range(2)]
# ------------------------------------------------------------- the places
x,z,yw=HOLE; t=At(x,z,yw) # the watering hole: logs to sit on, a drinking trough, and a great many hoof prints
[beam(t,'bark',(-4+2.4*k,.18,-3.5-.4*(k%2)),(-2.2+2.4*k,.22,-4.-.4*(k%2)),.42) for k in range(3)]; box(t,'timber',(5.4,.35,-2.6),(3.6,.7,1.1)); box(t,'dark',(5.4,.70,-2.6),(3.2,.04,.8)); solid(t,5.4,-2.6,1.9,.6); lamp_(*Q(t,-6.,-1.5))
for k in range(9): a=k*.7; boulder(120+math.cos(a)*(28+3*(k%3)),-128+math.sin(a)*(26+2*(k%2)),rnd.uniform(.7,1.8)) if ROAD[int(-128+math.sin(a)*28+OZ),int(120+math.cos(a)*30+OX)]>6 else None
def wagon(x,z,yaw,m='cloth_r',tip=0.,wh=True):
    t=At(x,z,yaw); r_=rot('z',tip); f=lambda p:tuple(r_@np.array(p,float)); box(t,'wood',f((0,1.0,0)),(1.9,.16,3.6),r_); [box(t,'wood',f((s*.95,1.35,0)),(.10,.6,3.6),r_) for s in(1,-1)]; [box(t,'wood',f((0,1.35,s*1.78)),(1.9,.6,.10),r_) for s in(1,-1)]
    grid(t,m,lambda u,v:list(f((math.cos(v*math.pi)*1.02,1.6+math.sin(v*math.pi)*1.15,(u*2-1)*1.8))),6,9,two=m); [wheel(At(*Q(t,s*1.12,b),yaw+math.pi/2),(0,.62,0),.62,'timber') for s in(1,-1) for b in(1.15,-1.15)] if wh else None; beam(t,'timber',f((0,.9,1.8)),f((0,.5,3.8)),.10); solid(t,0,0,1.1,1.9)
x,z,yw=CART; t=At(x,z,yw) # a caravan that is waiting for its road
for k,(a,b,yy,m) in enumerate(((-4,-4,.3,'cloth_r'),(1.5,-5.5,-.1,'cloth_b'),(6.6,-3.6,-.5,'ochre'))): wagon(*Q(t,a,b),yw+yy,m)
cyl(t,'sandst',(0,-.05,3),.8,.8,.16,12); [box(t,'flame',(rnd.uniform(-.2,.2),.35,3+rnd.uniform(-.2,.2)),(.12,rnd.uniform(.3,.6),.12),rot('y',rnd.random())) for _ in range(5)]; [beam(t,'bark',(math.sin(a)*2.4-.7,.18,3+math.cos(a)*2.4),(math.sin(a)*2.4+.7,.18,3+math.cos(a)*2.4+.3),.36) for a in(1.4,3.1,4.6)]; tent(*Q(t,-7.5,3.),yw+1.2,4.4,3.4,'cloth_b'); q=Q(t,0,3); PLACES.append(['lamp',q[0]+GX,1.2,q[1]])
x,z,yw=DEN; t=At(x,z,yw) # the den
box(t,'dark',(0,1.5,-8.4),(6.4,3.6,.6)); [boulder(*Q(t,a,b),r,None) for a,b,r in((-4.4,-7.6,2.4),(4.6,-7.4,2.6),(-7.5,-5.,1.9),(7.6,-4.8,1.7),(9.,-1.,1.2),(-9.,0.,1.3))]; [boulder(*Q(t,a,-8.2),2.3,gh(*Q(t,a,-6.))+3.6) for a in(-2.6,0,2.7)]; solid(t,0,-8.4,3.6,.8); [beam(At(*Q(t,rnd.uniform(-5,5),rnd.uniform(-4,4)),rnd.random()*6),'bone',(0,.05,0),(rnd.uniform(.5,1.1),.10,0),.07) for _ in range(12)]
x,z,yw=WELL2; t=At(x,z,yw) # the old pump, from before the camp
grid(t,'sandst',lambda u,v:[math.sin(u*math.tau)*1.6,-.2+.95*v,math.cos(u*math.tau)*1.6],18,2,flip=True); cyl(t,'dark',(0,.35,0),1.5,1.5,.06,16); wheel(t,(0,2.2,0),1.4); [beam(t,'timber',(s*1.8,-.2,0),(s*.5,2.4,0),.16) for s in(1,-1)]; ring_(*Q(t,0,0),1.8); [box(t,'adobe',(a,.8,b),s_) for a,b,s_ in((-6.5,-4,(5,1.9,.5)),(-9,-1.5,(.5,2.5,5)),(6.8,-4.6,(4,1.3,.5)))]; solid(t,-6.5,-4,2.6,.4); solid(t,-9,-1.5,.4,2.6); solid(t,6.8,-4.6,2.1,.4); lamp_(*Q(t,3.6,3.6))
x,z,yw=GRAVE; t=At(x,z,yw) # the counting stones: a pebble for every animal that was ever born
for k in range(150): a=k*2.4; r=.42*math.sqrt(k); q=Q(t,math.sin(a)*r,math.cos(a)*r-1); y=gh(*q); box(At(*q,a,y),rnd.choice(['sandst','stone','bone']),(0,.08,0),(.24,.20,.20))
[cyl(t,'timber',(s*5.6,-.3,-1),.16,.12,3.2,8) for s in(1,-1)]; [cyl(t,'red',(s*5.6,2.0+.35*k,-1),.17,.17,.12,8) for s in(1,-1) for k in range(3)]; [boulder(*Q(t,a,b),r) for a,b,r in((-6.5,-5,1.5),(6.8,-5.4,1.8),(0,-8,2.0))]
for x,z,yw in LOOK: t=At(x,z,yw); [beam(t,'timber',(a*2.0,-.6,b*2.0),(a*2.2,2.9,b*2.2),.16) for a in(1,-1) for b in(1,-1)]; grid(t,'reed',lambda u,v:[math.sin(u*math.tau)*3.5*(1-v),2.7+1.7*v,math.cos(u*math.tau)*3.5*(1-v)],20,3,flip=True,two='timber'); [boulder(*Q(t,math.sin(a)*5.6,math.cos(a)*5.6),rnd.uniform(.8,1.6)) for a in(1.9,2.8,3.7,4.5)]; lamp_(x+3.6*math.sin(yw+.8),z+3.6*math.cos(yw+.8),1.)
for x,z,r,A in KOPJE: # boulders all over the hills
    for k in range(int(r*1.1)):
        a=rnd.random()*6.28; q=rnd.uniform(.25,1.05)*r; X_,Z_=x+math.sin(a)*q,z+math.cos(a)*q; ro=ROAD[int(Z_+OZ),int(X_+OX)]; s=rnd.uniform(.9,3.4)*(1.1-.4*q/r); 
        if ro>s+3.4 and all(math.hypot(X_-lx,Z_-lz)>8.6 for lx,lz,_ in LOOK): boulder(X_,Z_,s,None,rnd.choice(['sandst','sandst','stone']),rnd.uniform(.6,1.))
# ------------------------------------------------------------- the Standing Tree
TX,TZ=0,-332; t=At(TX,TZ,0) # it was not here twenty years ago
def limb(pts,rad,n=11):
    P_=[np.array(p,float) for p in pts]
    def f(u,v):
        k=min(int(v*(len(P_)-1)),len(P_)-2); w=v*(len(P_)-1)-k; c=P_[k]*(1-w)+P_[k+1]*w; r=rad[k]*(1-w)+rad[k+1]*w; d=P_[k+1]-P_[k]; d/=np.linalg.norm(d); a=np.cross(d,[.13,.2,.97]); a/=np.linalg.norm(a); b=np.cross(d,a); g_=1+.13*math.sin(u*math.tau*5+v*3)+.07*math.sin(u*math.tau*9); return list(c+(a*math.cos(u*math.tau)+b*math.sin(u*math.tau))*r*g_)
    grid(t,'bark',f,n*2,(len(pts)-1)*3,uvs=(3,4))
limb([(0,-1,0),(.3,3,0),(-.2,7,.3),(.2,11,0),(0,13.4,0)],[4.6,3.5,3.0,2.7,2.0],13)
for k in range(9): a=k*.698+.2; limb([(math.sin(a)*2.,2.4,math.cos(a)*2.),(math.sin(a)*4.6,.7,math.cos(a)*4.6),(math.sin(a+.2)*8.,-.35,math.cos(a+.2)*8.)],[1.2,.75,.2],5) if abs(((a+3.14)%6.28)-3.14)>.5 else None
CROWN=[]
for k in range(10):
    a=k*.628; R_=rnd.uniform(7.,11.5); y=rnd.uniform(15.5,19.); e=(math.sin(a)*R_,y,math.cos(a)*R_); limb([(math.sin(a)*.8,11.5,math.cos(a)*.8),(math.sin(a)*R_*.55,14.2,math.cos(a)*R_*.55),e],[1.15,.62,.25],5); CROWN.append((TX+e[0],e[1],TZ+e[2]))
CROWN+=[(TX,18.5,TZ),(TX+4,20,TZ-3),(TX-4,19.6,TZ+3)]
SC['crown']=1
def leaves(p,a,L,w_,up,col): # one flat spray, turned to the light
    d=np.array([math.sin(a)*math.cos(up),math.sin(up),math.cos(a)*math.cos(up)]); o=np.array([math.cos(a),0,-math.sin(a)]); nn=np.array([0,1.,0])+d*.3; nn/=np.linalg.norm(nn); p=np.array(p,float); P=np.array([p-o*w_,p+o*w_,p+d*L-o*w_,p+d*L+o*w_]); put('crown',P,np.array([nn]*4),np.array([[.02,.99],[.48,.99],[.02,.02],[.48,.02]]),[0,1,2,1,3,2],np.array([col*.78,col*.78,col,col]))
for x,y,z in CROWN:
    for j in range(34): b_=j*2.4; q=4.6*math.sqrt((j+.5)/34); leaves((x+math.sin(b_)*q*.62,y+rnd.uniform(-.5,.9)-.05*q*q*.5,z+math.cos(b_)*q*.62),b_+rnd.uniform(-.5,.5),rnd.uniform(2.6,3.7),rnd.uniform(1.6,2.1),rnd.uniform(-.12,.42),rnd.uniform(.66,1.))
ring_(TX,TZ,4.6); [ring_(TX+math.sin(k*.698+.2)*5.4,TZ+math.cos(k*.698+.2)*5.4,.9) for k in range(9) if abs(((k*.698+.2+3.14)%6.28)-3.14)>.5]
for k in range(26): # beads on threads, and small bells of clay
    a=k*2.4; r=rnd.uniform(4.6,10.5); y=rnd.uniform(5.5,9.5); beam(t,'hay',(math.sin(a)*r,15.2,math.cos(a)*r),(math.sin(a)*r,y,math.cos(a)*r),.03); cyl(t,rnd.choice(['red','ochre','gold','linenw']),(math.sin(a)*r,y-.24,math.cos(a)*r),.16,.08,.26,8)
for k in range(24): # the ring of standing stones: whoever led the herd put one here
    a=k/24*math.tau
    if abs(math.sin(a)*39)<8 and math.cos(a)>0: continue
    h_=rnd.uniform(2.2,4.4); t2=At(math.sin(a)*39,-298+math.cos(a)*39,a+rnd.uniform(-.2,.2)); grid(t2,'sandst',lambda u,v:[math.sin(u*math.tau)*(.85-.35*v**2),-.4+(h_+.4)*v,math.cos(u*math.tau)*(.52-.22*v**2)],10,5,flip=True); box(t2,'red',(0,h_*.62,0),(1.36,.14,.86)); solid(t2,0,0,.8,.5)
# two hollows under the tree: a small one, and a very large one that lies round it
HOLLOW=(-6.6,-320.5); t=At(*HOLLOW,.4); [boulder(*Q(t,math.sin(a)*3.5,math.cos(a)*3.5),.35) for a in np.linspace(0,5.4,12)]; grid(t,'earth',lambda u,v:[math.sin(u*math.tau)*3.*v,.03+.10*v*v,math.cos(u*math.tau)*2.5*v],20,3,flip=False,two='earth')
FALL=[]
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-298,44),(0,-332,20),(0,-256,12)]+[(x,z,17) for x,z,_ in(HOLE,CART,DEN,WELL2)]+[(x,z,8) for x,z,_ in LOOK]+[(x,z,3.2) for x,z,_ in STALLS]+[(-86,-226,9),(98,126,9)]+[(-68,150,11),(-4,172,8)]+[(120,-128,30)]
i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
for x,z in((-23,42),(22,60),(-23,-10),(24,14),(-47,56),(47,41),(-47,4),(47,-8),(-26,8)): tree(0,x,z,rnd.uniform(.8,1.05),4)
den=fb(9,1360,3)
for _ in range(7600):
    x,z=rnd.uniform(-345,345),rnd.uniform(-475,220); i,j=int(x+OX),int(z+OZ); q=math.hypot(x,z+298)
    if rnd.random()>(den[j,i]-.30)*1.35 or not ok(x,z,2.0,5.0,.5) or (abs(x)<58 and -46<z<108) or q<96: continue
    k=rnd.random(); k=0 if k<.40 else 1 if k<.46 else 2; tree(k,x,z,rnd.uniform(.75,1.35) if k!=1 else rnd.uniform(.9,1.3),8. if k<2 else 3.4)
ROCKS=[]
for _ in range(4200):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ)
    if -.4<H[j,i]<34 and rnd.random()<.10 and ROAD[j,i]>3.6 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<56 and -44<z<104): s=rnd.uniform(.4,2.6)*rnd.uniform(.5,1.2); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.22*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,1190,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.55,.95,sl+(fb(20,1191,3)-.5)*.3); town=((np.abs(X)<50)&(Z>-38)&(Z<100)).astype(np.float32); path=1-ss(1.8,3.8,ROAD+(n-.5)*2.4); cob=np.clip((np.abs(X)<4.6+n*1.6)*town*(.35+n)*.9,0,1).astype(np.float32); green=np.clip(1-ss(2,14,STR),0,1)*(H>-.3)*(1-path); trod=1-ss(40,58,np.hypot(X,Z+298)); ringw=ss(66,78,np.hypot(X,Z+298))*(1-ss(92,104,np.hypot(X,Z+298))) # the circle that they have walked since the world began
rock=rock*(1-cob); left=np.clip(1-rock-cob,0,1); gr_=np.clip(.45*(1-path)*(1-.8*town)*(1-.85*trod)*(1-.7*ringw),0,1); W=np.stack([left*gr_,rock,cob,left*(1-gr_)],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
v=fb(9,1193,4); base_=np.stack([.74+.10*v,.60+.10*v,.42+.08*v],2)*(.72+.26*n[:,:,None]); base_*=(1+.10*path[:,:,None]); r_=rock[:,:,None]; tint=base_*(1-r_)+np.array([.80,.62,.46])*r_*(.68+.4*n[:,:,None]); c_=cob[:,:,None]; tint=tint*(1-c_)+np.array([.70,.60,.48])*c_*(.8+.3*n[:,:,None]); g_=(gr_*(1-rock)*.8)[:,:,None]; gold=np.stack([.80+.10*v,.70+.10*v,.36+.05*v],2)*(.80+.24*n[:,:,None]); tint=tint*(1-g_)+gold*g_; g_=(green*.8)[:,:,None]; tint=tint*(1-g_)+np.array([.44,.52,.20])*g_
dep=np.clip((-.55-H)/1.2,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.4,0,1))*(1-rock)*(H>-.1)*(1-.92*town)*(1-.94*trod)*(1-.8*ringw)
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-4 if 5<c<20 else 1.5)**2]=0
CNT=520000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); keep=(R.random(CNT)<clear[j,i]*(green[j,i]*.9+.62*ss(.30,.52,fb(24,1395,3)[j,i])*(1-rock[j,i])))&(H[j,i]<24); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); gr=green[j,i]; kd=np.where(gr>.4,np.where(u<.6,0,6),np.where(u<.20,0,np.where(u<.62,1,7))); S=R.uniform(.42,.95,m); warm=np.clip(1.-.7*gr+R.uniform(-.1,.1,m),0,1); br=R.uniform(.78,1.0,m); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'spots':g3([HOLE,CART,DEN,WELL2,GRAVE]),'looks':g3(LOOK),'falls':[],'kopje':[[x+GX,z,r] for x,z,r,_ in KOPJE],'tree':[TX+GX,TZ],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::3]],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'savanna.json','w'),separators=(',',':'))
v=lambda x,z:round(gh(x,z),2); print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); print('street',v(0,36),'hall',v(0,-300),'gate',v(0,-250),'spots',[v(x,z) for x,z,_ in(HOLE,CART,DEN,WELL2,GRAVE)],'looks',[v(x,z) for x,z,_ in LOOK],'road low',min(gh(*p) for r in ROADS for p in r))
pass
