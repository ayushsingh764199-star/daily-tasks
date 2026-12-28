"""The Lava Caldera: basalt land, rivers of lava, Emberforge, three bell towers, Ashen Falls and the Basalt Citadel. Written to /home/claude/craw.
It borrows its tools (noise, boxes, roofs, the search for free places) from valley.py and lies at x - 4000. North is -z."""
import os,re
SRC=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'valley.py')).read()
exec(SRC[:SRC.index('STREAM=curve')]); GX=-4000; OUT='/home/claude/craw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(17); rnd=random.Random(17)
STREAM=curve([(-345,-60),(-250,-84),(-170,-40),(-84,-54),(0,-37),(82,-28),(160,-64),(240,-40),(345,-90)])
LAKES=[(-118,30,17,2.6),(116,-118,20,2.8),(-96,-206,19,2.6),(186,58,26,3.0)]
ROADS=[curve([(0,196),(-7,150),(6,112),(0,84),(0,30),(0,-36),(0,-62),(-9,-96),(6,-134),(0,-170)]),curve([(0,-170),(12,-200),(-6,-228),(0,-248),(0,-284)]),
 curve([(-9,-96),(-48,-104),(-86,-118)]),curve([(6,-134),(52,-150),(92,-162)]),curve([(34,30),(78,44),(118,72)]),curve([(-34,24),(-72,60),(-128,86),(-196,96)]),
 curve([(78,44),(120,8),(168,-6),(206,2)]),curve([(-86,-118),(-120,-150),(-166,-168)]),curve([(92,-162),(140,-196),(168,-236)])]
CAT=(0,-300); BELLS=[(-92,-122,.9),(98,-166,-.8),(124,76,-2.2)]; LOOK=[(-204,98,1.9),(212,2,-2.),(172,-242,-1.)]; FALL=(-181,-196); VENT=[(-46,-82),(38,-112),(-64,-150),(70,-74),(-150,60),(146,24),(-34,120),(44,132),(60,-196),(-130,-104)]
def terrain():
    e=np.hypot(X/300,(Z+128)/318)+(fb(5,140)-.5)*.34; b=fb(7,103,4); h=1.4+(b-.42)*13+(fb(26,109,3)-.5)*2.4
    ridge=1-np.abs(fb(9,121,5)*2-1); r2=1-np.abs(fb(14,131,4)*2-1); h+=ss(.80,.97,r2)*7*ss(30,80,np.hypot(X,Z-30))*ss(40,90,np.hypot(X,Z+300)); h+=ss(.84,1.26,e)*(40+62*ridge)
    for x,z,r,A in((-204,98,30,18),(212,2,32,20),(172,-242,30,15),(FALL[0]-26,FALL[1]-6,30,30),(96,-250,36,14),(-120,-290,40,20)): h+=A*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r))
    h=np.maximum(h,.6+.2*b); t=2.6; q=h/t; f=np.floor(q); h=np.where(h>4,(f+ss(.30,.72,q-f))*t*.55+h*.45,h) # steps in the basalt
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,36,64,26,1.0); flat(0,186,12,20,1.4); flat(*CAT,48,20,1.6); flat(0,-240,10,14,1.6)
    for x,z,_ in BELLS: flat(x,z,8,12,gy(h,x,z))
    for x,z,_ in LOOK: flat(x,z,6,8,gy(h,x,z))
    w=1-ss(9,13,np.hypot(X-(FALL[0]+9),Z-FALL[1])); h=h*(1-w)+4.*w
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),7); w=1-ss(3.5,11,road); h=h*(1-w)+hb*w
    s=seg(STREAM); n=(fb(30,177,2)-.5)*3.; bank=1-ss(7,22,s+n); h=h*(1-bank)+np.minimum(h,.6)*bank; k=1-ss(4.4,7.4,s+n); h=h*(1-k)+(-2.2)*k
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,Z-z)+n*1.4; bank=1-ss(r+3,r+18,q); h=h*(1-bank)+np.minimum(h,.6)*bank; k=1-ss(r*.7,r+2,q); h=h*(1-k)+(-d)*k
    q=np.hypot(X-(FALL[0]+4),Z-FALL[1]); k=1-ss(3.4,5,q); h=h*(1-k)+(-1.6)*k # the pool under the falls
    m=np.abs(np.hypot(X-CAT[0],Z-CAT[1])-35.)+n*.5; k=1-ss(4.5,7.,m); h=h*(1-k)+(-2.4)*k # the moat
    nk=(np.abs(X)<2.6)&(np.abs(Z+37)<13); arch=.55+1.15*np.cos(np.clip((Z+37)/12.5,-1,1)*math.pi/2); h=np.where(nk,arch,h)
    nk=(np.abs(X)<3.1)&(Z<-252)&(Z>-278); h=np.where(nk,1.6,h) # under the drawbridge
    return h,road,np.minimum(s,m)
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'basalt':.42,'slate':.55,'magma':.3,'slab':.5,'banner':.5})
# ------------------------------------------------------------- Emberforge
def gable(t,y,a,b,Hr,cz=0.): # a steep slate roof, ridge along x
    L=math.hypot(b,Hr); p=math.atan2(Hr,b)
    for s in(1,-1):
        grid(t,'slate',lambda u,v:[(u*2-1)*a,y+Hr*v,cz+s*b*(1-v)],6,4,flip=s<0,two='timber'); box(t,'dark',(0,y-.06,cz+s*b),(a*2+.1,.16,.12))
        for e in(1,-1): box(t,'dark',(e*a,y+Hr/2+.03,cz+s*b/2),(.16,.16,L+.1),rot('x',s*p))
        P=np.array([[s*(a-.45),y,cz-b+.3],[s*(a-.45),y,cz+b-.3],[s*(a-.45),y+Hr*(1-.3/b),cz]],float); n=np.array([[s,0,0.]]*3); put('basalt',t.go(P),t.dr(n),P[:,[2,1]]*np.array([1,-1]),[0,1,2] if s<0 else [0,2,1])
    box(t,'dark',(0,y+Hr+.05,cz),(a*2+.2,.18,.3)); top(t,0,cz,a,b,lambda lx,lz:y+Hr*(1-np.abs(lz-cz)/b))
def window(t,x,y,z,ax,w=1.,h=1.2,sg=1,shut=True):
    s=lambda a,b,c:(a,b,c) if ax==0 else (c,b,a); o=lambda a,b,c:(x+a,y+b,z+sg*c) if ax==0 else (x+sg*c,y+b,z+a)
    box(t,'lit',o(0,0,.02),s(w,h,.08)); box(t,'iron',o(0,0,.06),s(.05,h,.06)); box(t,'iron',o(0,0,.06),s(w,.05,.06)); box(t,'dstone',o(0,h/2+.13,.08),s(w+.5,.24,.26)); box(t,'dstone',o(0,-h/2-.09,.1),s(w+.36,.16,.3))
    if shut:
        for e in(1,-1): box(t,'dark',o(e*(w/2+w/4+.03),0,.08),s(w/2,h+.06,.07)); [box(t,'iron',o(e*(w/2+w/4+.03),q*h*.3,.13),s(w/2,.07,.03)) for q in(1,-1)]
def bhouse(x,z,yaw,w,d,fl=1,kind='home'):
    t=At(x,z,yaw); F=.30; h=2.9*fl+.1; hw,hd=w/2,d/2; th=.42
    box(t,'dstone',(0,-.1,0),(w+.5,.9,d+.5),ao=.7); box(t,'dstone',(0,.10,hd+.75),(2.2,.36,1.3))
    for ax,sg,L in((0,1,w),(0,-1,w),(1,1,d),(1,-1,d)):
        c=hd if ax==0 else hw
        if ax==0 and sg==1: # the front, with its door
            for e in(1,-1): box(t,'basalt',(e*(w/4+.36),F+h/2,c-th/2),(w/2-.72,h,th))
            box(t,'basalt',(0,F+2.2+(h-2.2)/2,c-th/2),(1.46,h-2.2,th)); box(t,'dark',(0,F+1.08,c-.22),(1.3,2.16,.12)); box(t,'timber',(0,F+2.28,c+.02),(2.0,.28,.4))
            for e in(1,-1): box(t,'dstone',(e*.78,F+1.1,c+.03),(.26,2.2,.36))
        else: box(t,'basalt',(0,F+h/2,sg*(c-th/2)) if ax==0 else (sg*(c-th/2),F+h/2,0),(L,h,th) if ax==0 else (th,h,L))
        n=max(1,int(L/3.0))
        for f_ in range(fl):
            for i in range(n+ (n%2 if ax==0 and sg==1 else 0)):
                o=-L/2+L*(i+.5)/(n+(n%2 if ax==0 and sg==1 else 0))
                if ax==0 and sg==1 and abs(o)<1.7 and f_==0: continue
                if rnd.random()<.8: window(t,o if ax==0 else sg*hw,F+1.45+f_*2.9,sg*hd if ax==0 else o,ax,sg=sg)
        if fl>1: box(t,'dstone',(0,F+2.95,sg*c) if ax==0 else (sg*c,F+2.95,0),(L+.2,.2,.22) if ax==0 else (.22,.2,L+.2))
    for a in(1,-1):
        for b in(1,-1): [box(t,'dstone',(a*hw,F+.25+k*.5,b*hd),(.62 if k%2 else .44,.46,.44 if k%2 else .62)) for k in range(int(h/.5))]
    y=F+h; gable(t,y,hw+.55,hd+.6,1.5+d*.30)
    cx_=hw*.55; cy=y+.4; Hc=2.9+d*.2; box(t,'basalt',(cx_,cy+Hc/2,-hd*.45),(1.1,Hc,1.1)); box(t,'dstone',(cx_,cy+Hc,-hd*.45),(1.4,.26,1.4)); box(t,'dark',(cx_,cy+Hc+.2,-hd*.45),(.7,.3,.7)); p=t.go(np.array([[cx_,cy+Hc+.4,-hd*.45]]))[0]; PLACES.append(['smoke',p[0]+GX,p[1],p[2]])
    solid(t,0,0,hw+.1,hd+.1); f=np.array([math.sin(yaw),0,math.cos(yaw)]); p=np.array([x,0,z])+f*(hd+.08); DOORS.append([round(p[0]+GX,3),round(t.y+F,3),round(p[2],3),round(yaw,4)]); q=p+f*.95; PLACES.append([kind,q[0]+GX,0.,q[2],yaw]); top(t,0,hd+.75,1.1,.65,lambda a,b:np.full(a.shape,.28)); return t
def brazier(x,z,s=1.):
    t=At(x,z,0); cyl(t,'iron',(0,0,0),.30*s,.10*s,.12,8); cyl(t,'iron',(0,.1,0),.05*s,.05*s,.95*s,6); cyl(t,'dark',(0,1.0*s,0),.16*s,.36*s,.28*s,10); [box(t,'flame',(rnd.uniform(-.12,.12)*s,1.38*s,rnd.uniform(-.12,.12)*s),(.09*s,rnd.uniform(.2,.42)*s,.09*s),rot('y',rnd.random())) for _ in range(5)]; ring_(x,z,.34*s); PLACES.append(['lamp',x+GX,1.5*s,z])
def tower(x,z,yaw,r,h,ruined=False,bell=None):
    t=At(x,z,yaw); cyl(t,'basalt',(0,-.4,0),r*1.12,r,h+.4,16,flute=.03); cyl(t,'dstone',(0,.0,0),r*1.3,r*1.18,.7,16); cyl(t,'dstone',(0,h,0),r*1.05,r*1.18,.5,16)
    for i in range(12):
        if ruined and rnd.random()<.4: continue
        a=i/12*math.tau; box(t,'basalt',(math.sin(a)*r*1.02,h+.95,math.cos(a)*r*1.02),(.62,.95,.42),rot('y',a))
    ring_(x,z,r*1.25); return t
HOUSES=[(-14,66,math.pi/2,9,6.4),(14,68,-math.pi/2,8.4,6.2),(-14.5,52,math.pi/2,8,6),(15.5,50,-math.pi/2,11,7.4,2,'wardhall'),(-16.5,34,math.pi/2,13,8.4,2,'inn4'),(-14.5,16,math.pi/2,8.6,6.4),(14.5,20,-math.pi/2,8,6.4),(-13.5,2,math.pi/2,8,6),(-14,-12,math.pi/2,8,6),(14,-13,-math.pi/2,8.4,6),
 (-36,62,2.0,8.4,6.2),(-41,47,1.6,8,6),(-43,10,1.4,8.4,6.4),(-37,-6,.9,8,6),(36,68,-2.2,8.4,6.2),(43,51,-1.7,8,6),(44,14,-1.35,8.6,6.4),(38,-2,-.9,8,6),(0,82,math.pi,10,6.4),(-25,78,2.6,8,6),(27,82,-2.7,8.4,6.2),(30,36,-1.57,8,6)]
for q in HOUSES: bhouse(*q[:5],*(q[5:]))
for x,z in((-4.6,58),(4.6,44),(-4.6,26),(4.6,10),(-4.6,-6),(4.6,-20),(-4.6,-22),(21,32),(-25,28)): brazier(x,z)
# the great forge, open to the street
t=At(16,3,-math.pi/2); box(t,'slab',(0,.05,0),(11,.5,9)); 
for a in(1,-1):
    for b in(1,-1): box(t,'basalt',(a*4.9,2.2,b*3.8),(.9,4.4,.9)); p=t.go(np.array([[a*4.9,0,b*3.8]]))[0]; ring_(p[0],p[2],.62)
gable(t,4.4,6.2,5.2,2.6); box(t,'basalt',(0,2.2,-3.9),(9,4.4,.6)); solid(t,0,-3.9,4.8,.4); box(t,'basalt',(0,.9,-2.6),(3.4,1.8,1.9)); box(t,'magma',(0,1.45,-1.7),(2.0,.7,.2)); box(t,'magma',(0,1.82,-2.6),(2.4,.08,1.2)); solid(t,0,-2.6,1.8,1.); box(t,'dark',(0,3.4,-2.8),(3.0,1.4,1.6)); box(t,'basalt',(0,7,-2.8),(1.5,6,1.5)); p=t.go(np.array([[0,10.2,-2.8]]))[0]; PLACES.append(['smoke',p[0]+GX,p[1],p[2]]); PLACES.append(['lamp',16+GX+2.,2.2,3])
box(t,'log' if 0 else 'timber',(2.6,.62,.6),(.7,.9,.7)); box(t,'iron',(2.6,1.2,.6),(1.1,.28,.42)); box(t,'iron',(3.3,1.24,.6),(.5,.16,.2)); solid(t,2.6,.6,.6,.45); cyl(t,'wood',(-3.2,.3,.4),.55,.6,.9,12); solid(t,-3.2,.4,.5,.5); [box(t,'iron',(-4.2+i*.35,2.2,-3.5),(.06,1.1,.06)) for i in range(9)]; top(t,0,0,5.5,4.5,lambda a,b:np.full(a.shape,.28))
for x,z in((50,-22),(56,-14)): # cooling towers
    t=At(x,z,0); [cyl(t,'basalt',(0,k*1.5-.3,0),3.2*(1-.30*math.sin(k/5*2.2)),3.2*(1-.30*math.sin((k+1)/5*2.2)),1.55,18,cap=False) for k in range(5)]; cyl(t,'dstone',(0,7.1,0),2.5,2.6,.4,18,cap=False); ring_(x,z,3.4); PLACES.append(['smoke',x+GX,gh(x,z)+7.8,z])
STALLS=[(6.4,34,-1.9),(6.8,27.4,-1.3),(-6.6,22,1.5)]
for x,z,yw in STALLS:
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.4,.1,1.1)); box(t,'timber',(0,.4,.45),(2.3,.75,.06)); [box(t,'timber',(a*1.15,1.25,b*.5),(.09,2.5,.09)) for a in(1,-1) for b in(1,-1)]; grid(t,'cloth_r',lambda u,v:[(u*2-1)*1.45,2.62-.55*abs(v*2-1)**1.4,(v*2-1)*1.0],6,8); solid(t,0,0,1.2,.6); [cyl(t,rnd.choice(['gold','iron','lacq']),(-1+i%5*.5,.85,-.2+(i//5)*.4),.10,.07,.16,8) for i in range(10)]
# the square: a cooled fountain with the shift bell over it
t=At(0,36,0); cyl(t,'basalt',(0,0,0),1.7,1.6,.8,14); cyl(t,'dark',(0,.75,0),1.3,1.3,.08,14); [box(t,'timber',(s*1.5,2.1,0),(.3,4.2,.3)) for s in(1,-1)]; box(t,'timber',(0,4.2,0),(3.9,.34,.34)); [cyl(t,'gold',(0,y,0),a,b,h_,14) for a,b,h_,y in((.62,.52,.3,2.9),(.52,.38,.5,3.2),(.38,.14,.24,3.7))]; ring_(0,36,1.75)
def wall_(x0,z0,x1,z1,h=1.5):
    L=math.hypot(x1-x0,z1-z0); t=At((x0+x1)/2,(z0+z1)/2,math.atan2(-(z1-z0),x1-x0)); box(t,'basalt',(0,h/2-.3,0),(L,h+.6,.6)); box(t,'dstone',(0,h+.06,0),(L+.1,.18,.8)); solid(t,0,0,L/2,.35); top(t,0,0,L/2,.4,lambda a,b:np.full(a.shape,h+.1))
for q in((-52,72,-52,34),(-52,26,-52,-8),(54,72,54,30),(-20,-22,-7,-22),(7,-22,20,-22),(-44,88,-14,96),(14,96,44,88)): wall_(*q)
for s in(1,-1): tower(s*7.4,102,0,1.7,6.2); tower(s*7,-23,0,1.5,5.4)
t=At(0,102,0); box(t,'timber',(0,6.4,0),(13,.5,.6)); box(t,'dark',(0,5.7,0),(3.2,.9,.12))
# the basalt bridge over the river
t=At(0,-37,0,0.); f=lambda z:.55+1.15*math.cos(max(-1,min(1,z/12.5))*math.pi/2)
for i in range(24):
    z=-12+i; y=(f(z)+f(z+1))/2; a=math.atan2(f(z+1)-f(z),1); box(t,'dstone',(0,y+.03,z+.5),(5.4,.2,1.02),rot('x',-a))
    for s in(1,-1): box(t,'basalt',(s*2.7,(y-3.2)/2,z+.5),(.6,y+3.2,1.02)); box(t,'basalt',(s*2.7,y+.45,z+.5),(.42,.9,1.04),rot('x',-a)); box(t,'dstone',(s*2.7,y+.95,z+.5),(.6,.16,1.06),rot('x',-a))
for s in(1,-1): solid(t,s*2.75,0,.3,12); brazier(s*3.4,-22.8,.9); brazier(s*3.4,-51.4,.9)
for s in(1,-1):
    for zz in(-4.2,0,4.2): grid(t,'dark',lambda u,v:[s*3.03,-2.6+v*2.75*math.sqrt(max(0,1-(u*2-1)**2)),zz+(u*2-1)*1.55],12,3,flip=s>0)
# ------------------------------------------------------------- three bell towers of the old mine watch
for x,z,yw in BELLS:
    t=At(x,z,yw); box(t,'dstone',(0,.1,0),(6.4,.7,6.4)); y0=.4
    for a in(1,-1):
        for b in(1,-1): box(t,'basalt',(a*2.2,y0+3,b*2.2),(1.,6,1.)); p=t.go(np.array([[a*2.2,0,b*2.2]]))[0]; ring_(p[0],p[2],.72)
    box(t,'dstone',(0,6.6,0),(5.8,.5,5.8)); gable(t,6.8,3.3,3.3,2.8); box(t,'timber',(0,5.9,0),(4.2,.34,.34)); [cyl(t,'iron',(0,y,0),a,b,h_,16) for a,b,h_,y in((.95,.80,.4,3.9),(.80,.55,.8,4.3),(.55,.2,.35,5.1))]; top(t,0,0,3.2,3.2,lambda a,b:np.where((np.abs(a)<3.2)&(np.abs(b)<3.2),.42,0)); brazier(x+math.sin(yw)*5,z+math.cos(yw)*5)
# ------------------------------------------------------------- Ashen Falls
fx,fz=FALL; g0=-.6; g1=gh(fx-15,fz); t=At(0,0,0,0.); f_=lambda u,v:(lambda x,z:[x,max(-.5,gh(x,z)+.28),z])(fx+3-20*v,fz+(u-.5)*(6.-1.*v)+math.sin(v*7)*.8); grid(t,'magma',f_,8,34); [box(t,'basalt',(fx+1-18*k/6,gh(fx+1-18*k/6,fz+s*(4.2+k%2*.5))+.5,fz+s*(4.2+k%2*.5)),(2.6,2.2+k%3*.5,2.0),rot('y',k*.7)) for s in(1,-1) for k in range(6)]
# ------------------------------------------------------------- the Basalt Citadel: a ring of safe stone, lava beyond
cx,cz=CAT; base=1.6
for i in range(24): # the outer wall, broken in places, with a gap to the south for the gate
    a=(i+.5)/24*math.tau; 
    if i in(0,23): continue
    x,z=cx+math.sin(a)*25.5,cz+math.cos(a)*25.5; t=At(x,z,a,base); hh=[9,9.6,8.4,9,5.2,9,9.4,3.2,8.8,9,9.6,9][i%12]; box(t,'basalt',(0,hh/2-1.5,0),(6.9,hh+3,1.6)); solid(t,0,0,3.4,.9); [box(t,'basalt',(q,hh+.5,.3),(1.1,1.0,.8)) for q in(-2.4,0,2.4) if hh>8]; box(t,'dstone',(0,1.0,-.86),(6.9,.4,.2)); hh>8 and box(t,'dstone',(0,hh-1.2,-.86),(6.9,.36,.24))
    if i%4==2: t2=At(cx+math.sin(a)*24.2,cz+math.cos(a)*24.2,a,base); box(t2,'banner',(0,5.4,-.1),(1.8,4.6,.06))
for i in range(8):
    a=(i+.5)/8*math.tau; t=At(cx+math.sin(a)*27,cz+math.cos(a)*27,a,base); H_=[17,14,18,12][i%4]; cyl(t,'basalt',(0,-2,0),3.0,2.5,H_+2,12,flute=.03); cyl(t,'dstone',(0,H_,0),2.6,3.0,.7,12); [box(t,'basalt',(math.sin(b)*2.7,H_+1.3,math.cos(b)*2.7),(.9,1.3,.5),rot('y',b)) for b in np.arange(8)/8*math.tau]; ring_(t.x,t.z,3.); 
    for q in(5,9): box(t,'magma',(0,q,-2.75),(.34,1.5,.2))
for i in range(6): # pillars for cover
    a=i/6*math.tau+math.pi/6; x,z=cx+math.sin(a)*13.4,cz+math.cos(a)*13.4; t=At(x,z,a,base); box(t,'dstone',(0,.2,0),(1.9,.5,1.9)); cyl(t,'basalt',(0,.4,0),.72,.62,5.4 if i%2 else 7.4,10,flute=.08); box(t,'dstone',(0,6. if i%2 else 8.,0),(1.8,.5,1.8)); ring_(x,z,1.)
t=At(cx,cz-24.4,0,base); box(t,'basalt',(0,6,0),(12,15,2)); box(t,'dark',(0,4.2,1.02),(3.2,7.4,.1)); [box(t,'magma',(q*.93,y_,1.09),(.10,1.5,.04)) for q in(-1,0,1) for y_ in(2.2,4.4,6.6)]; [box(t,'dstone',(s*2.1,4.2,1.1),(1.0,8.4,.5)) for s in(1,-1)]; box(t,'dstone',(0,8.6,1.1),(5.6,1.,.6)); [box(t,'iron',(q*.62,4.2,1.2),(.12,7.4,.1)) for q in(-2,-1,0,1,2)]; solid(t,0,.3,6,1.4)
for i in(0,1,2,3): a=[.9,2.2,4.1,5.4][i]; brazier(cx+math.sin(a)*17.6,cz+math.cos(a)*17.6,1.3)
# the gatehouse and the drawbridge
for s in(1,-1): tower(s*5.4,-272.5,0,2.,11); tower(s*4.6,-250.5,0,1.3,5); brazier(s*3.4,-246)
t=At(0,-272.5,0,base); box(t,'basalt',(0,8.3,0),(8.6,4.4,2.2)); box(t,'dstone',(0,6.0,0),(7.6,.5,2.5)); [box(t,'iron',(q*.7,5.2,.5),(.12,1.6,.12)) for q in range(-4,5)]
t=At(0,-263,0,base); [box(t,'wood',(0,.04,-7+k*.7+.35),(5.6,.14,.64)) for k in range(20)]; [box(t,'iron',(s*2.7,.14,0),(.16,.12,14)) for s in(1,-1)]
for s in(1,-1): solid(t,s*2.95,0,.15,7.5); [box(t,'iron',(s*2.75,.6+q*.33,6.2-q*.78),(.09,.09,.9),rot('x',.40)) for q in range(16)]
# lookouts
for x,z,yw in LOOK: t=At(x,z,yw); box(t,'dstone',(0,.1,0),(5.4,.6,5.4)); [box(t,'basalt',(a*2.1,1.7,b*2.1),(.6,2.9,.6)) for a in(1,-1) for b in(1,-1)]; gable(t,3.1,3.2,3.2,2.); [ring_(*(t.go(np.array([[a*2.1,0,b*2.1]]))[0][[0,2]]),.45) for a in(1,-1) for b in(1,-1)]; top(t,0,0,2.7,2.7,lambda a,b:np.full(a.shape,.4))
for x,z in VENT: t=At(x,z,0); [box(t,'basalt',(math.sin(a)*1.1,.12,math.cos(a)*1.1),(.62,rnd.uniform(.3,.7),.44),rot('y',a)) for a in np.arange(9)/9*math.tau]; cyl(t,'magma',(0,-.1,0),.8,.7,.14,10)
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(16,3,9),(53,-18,9),(0,-300,46),(0,-262,14),(0,-240,9),(fx,fz,12)]+[(x,z,7) for x,z,_ in BELLS+LOOK]+[(x,z,3.) for x,z in VENT]+[(x,z,3.2) for x,z,_ in STALLS]
i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
den=fb(12,160,3)
for _ in range(9000):
    x,z=rnd.uniform(-372,372),rnd.uniform(-500,244); i,j=int(x+OX),int(z+OZ)
    if rnd.random()>(den[j,i]-.30)*1.5 or not ok(x,z,2,5,.8): continue
    if abs(x)<50 and -30<z<100 and rnd.random()<.8: continue
    tree(rnd.randrange(3),x,z,rnd.uniform(.75,1.3),6.5)
ROCKS=[]
for _ in range(4200):
    x,z=rnd.uniform(-345,345),rnd.uniform(-475,215); i,j=int(x+OX),int(z+OZ); near=STR[j,i]<15
    if H[j,i]>-.4 and rnd.random()<(.8 if near else .32) and ROAD[j,i]>3.6 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<54 and -24<z<100): s=rnd.uniform(.4,1.5) if near else rnd.uniform(.4,2.6)*rnd.uniform(.6,1.2); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.15*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,190,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.38,.75,sl+(fb(20,191,3)-.5)*.9)
street=((np.abs(X)<4.6+n*1.4)&(Z>-26)&(Z<104)).astype(np.float32); street=cv2.GaussianBlur(street,(0,0),1.); sq=1-ss(9,12.5,np.hypot(X,Z-36)+n*3); cat=1-ss(24,27,np.hypot(X-CAT[0],Z-CAT[1])); nave=((np.abs(X)<4.2+n*2)&(Z<-236)&(Z>-256)).astype(np.float32); fo=1-ss(6,9,np.hypot(X-14,Z-3)); bl=np.maximum.reduce([1-ss(4,6,np.hypot(X-x,Z-z)) for x,z,_ in BELLS])
al=np.maximum.reduce([street,sq,cat,nave,fo,bl]); cob=np.clip(al*(.55+(n-.42)*3).clip(.3,1),0,1); earth=(1-ss(1.6,3.4,ROAD+(n-.5)*2.4))*(1-cob)*(1-np.clip(al*1.6,0,1)); dry=ss(.52,.70,fb(16,192,3))*(1-ss(4,16,H))*ss(8,20,STR)
rock=np.clip(rock,0,1)*(1-cob)*(1-earth); left=np.clip(1-rock-cob-earth,0,1); W=np.stack([left*(.55-.2*dry),rock,cob,np.maximum(earth,left*.45*(1-dry))],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
ash=fb(40,193,3); base_=np.stack([.50+.16*ash,.43+.15*ash,.42+.15*ash],2)*(.86+.3*n[:,:,None]); base_=base_*(1-.35*rock[:,:,None]); base_=base_*(1-cob[:,:,None])+np.array([.74,.68,.66])*cob[:,:,None]*(.86+.2*n[:,:,None])
hot=(1-ss(-.55,.55,H))*(STR<30); hot=np.maximum(hot,np.maximum.reduce([(1-ss(r-1,r+3.5,np.hypot(X-x,Z-z))) for x,z,r,_ in LAKES])); hot=cv2.GaussianBlur(hot.astype(np.float32),(0,0),.9)[:,:,None]; tint=base_*(1-hot)+np.array([1.,.40,.20])*hot
dep=np.clip((-.55-H)/1.2,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
# a little dry growth
clear=(1-np.clip(ROAD<2.8,0,1))*(1-cob)*(1-rock)*(H>-.1)*ss(3,9,STR)
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-3.6 if c>5 else 1.5)**2]=0
CNT=520000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); d=np.hypot((px-OX)/300,(pz-OZ+128)/318); keep=(R.random(CNT)<clear[j,i]*(.10+.9*dry[j,i]))&(d<1.12)&(H[j,i]<34); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); kd=np.where(u<.72,0,np.where(u<.9,6,7)); S=R.uniform(.34,.62,m); warm=R.uniform(.85,1.,m); br=R.uniform(.80,1.0,m); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'vents':[[x+GX,z] for x,z in VENT],'bells':[[x+GX,z,y] for x,z,y in BELLS],'looks':[[x+GX,z,y] for x,z,y in LOOK],'fall':[FALL[0]+GX,FALL[1]],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::4]],'stalls':[[x+GX,z,y] for x,z,y in STALLS]},open(OUT+'caldera.json','w'),separators=(',',':'))
print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); v=lambda x,z:round(gh(x,z),2); print('village',v(0,36),'bridge',v(0,-37),'citadel',v(0,-300),'gate',v(0,-250),'draw',v(0,-263),'bells',[v(x,z) for x,z,_ in BELLS],'looks',[v(x,z) for x,z,_ in LOOK],'fall',g0,g1)
sh_=np.clip(.75+(gx*-.6+gz*-.6),.35,1.25)[:,:,None]; im=np.where((H<-.55)[:,:,None],np.array([1.,.42,.08]),tint*.7)*np.where((H<-.55)[:,:,None],1,sh_); im=(im.clip(0,1)*255).astype(np.uint8)[:,:,::-1].copy()
for t_ in TREES: cv2.circle(im,(int(t_[1]-GX+OX),int(t_[3]+OZ)),1,(30,30,40),-1)
big=TOP.reshape(768,4,768,4).max((1,3)); im[big>5]=(150,130,130); im[(ROAD<1.5)&(H>-.5)]=(120,150,180); cv2.imwrite('/tmp/s/cmap.png',im)
