"""Blackwater Swamp: black channels, cypress and reeds, Reedhaven on its planks, the ferry, seven poison pools and the Drowned Theatre.
Written to /home/claude/braw. Tools come from valley.py, caldera.py, underworld.py and desert.py. It lies at x - 10000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=open(HERE+'/valley.py').read(); CSRC=open(HERE+'/caldera.py').read(); USRC=open(HERE+'/underworld.py').read()
exec(SRC[:SRC.index('STREAM=curve')]); GX=-10000; OUT='/home/claude/braw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(41); rnd=random.Random(41)
STREAM=curve([(-360,-40),(-250,-66),(-150,-44),(-70,-62),(0,-60),(70,-54),(140,-74),(230,-50),(360,-70)])
LAKES=[(150,-14,34,2.6),(-156,24,25,2.2),(-76,-206,19,2.0),(96,124,15,1.6),(150,-236,17,1.8)]
POOL=[(-60,-112,5),(52,-132,5.4),(-98,66,5),(92,66,5),(34,-188,4.6),(-124,-184,5.4),(188,-108,5.4)]
ROADS=[curve([(0,196),(7,150),(-5,114),(0,84),(0,30),(0,-36),(0,-60),(0,-86),(10,-118),(-7,-150),(0,-190),(0,-228),(0,-250),(0,-284)]),
 curve([(10,-118),(60,-110),(108,-124),(140,-148)]),curve([(-7,-150),(-60,-150),(-110,-134),(-144,-130)]),curve([(-34,40),(-84,70),(-128,92),(-150,96)]),curve([(34,40),(84,44),(126,60),(176,52),(206,24)]),
 curve([(0,-86),(-50,-92),(-104,-86),(-146,-60)]),curve([(140,-148),(176,-190),(190,-222)]),curve([(-144,-130),(-176,-170),(-184,-206)]),curve([(-150,96),(-190,84),(-206,74)]),curve([(34,-6),(66,-18),(92,-30)])]
CAT=(0,-300); PROP=[(-146,-132,.9),(144,-152,-.8),(-152,98,2.2)]; LOOK=[(-208,72,1.9),(210,20,-2.),(-188,-212,.9)]; PLANK=[(66,-20),(95,-32),(-86,73)]; DOOR4=[(-13,-234,.35),(-6.6,-239,.12),(6.6,-239,-.12),(13,-234,-.35)]; FERRY=(18,-52)
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def terrain():
    e=np.hypot(X/298,(Z+128)/316)+(fb(5,540)-.5)*.30; v=fb(26,503,3)*.6+fb(11,504,3)*.4; h=-1.25+2.2*ss(.45,.60,v)+1.4*ss(.60,.76,v)
    h+=ss(.84,1.14,e)*(9+26*fb(9,521,4)); 
    for x,z,r,A in((-208,72,26,9),(210,20,26,9),(-188,-212,26,9)): h+=A*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r))
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,186,12,20,1.0); flat(*CAT,50,16,.55); flat(0,-240,17,14,.7)
    # Reedhaven: an island of mud with a lagoon round it
    q=np.maximum(np.abs(X)-46,np.maximum(Z-94,-30-Z)); n=(fb(30,577,2)-.5)*3.; w=1-ss(0,5,q+n); m=1-ss(16,30,q); h=h*(1-m)+np.minimum(h,-1.1)*m; h=h*(1-w)+.8*w
    for x,z,_ in PROP: flat(x,z,11,10,.8)
    for x,z,_ in LOOK: flat(x,z,6,8,gy(h,x,z))
    road=np.minimum.reduce([seg(r) for r in ROADS]); s=seg(STREAM); q=s+n; bank=1-ss(9,24,q); h=h*(1-bank)+np.minimum(h,.35)*bank; k=1-ss(5.5,11,q); h=h*(1-k)+(-2.7)*k
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,Z-z)+n*1.6; bank=1-ss(r+3,r+15,q); h=h*(1-bank)+np.minimum(h,.4)*bank; k=1-ss(r*.7,r+2,q); h=h*(1-k)+(-d)*k; s=np.minimum(s,np.maximum(q-r,0))
    for x,z,r in POOL: w=1-ss(r+3,r+9,np.hypot(X-x,Z-z)); h=h*(1-w)+.55*w; k=1-ss(r*.7,r+.8,np.hypot(X-x,Z-z)+n*.3); h=h*(1-k)+.05*k
    hb=cv2.GaussianBlur(h,(0,0),8); w=1-ss(2.6,6.5,road); h=h*(1-w)+np.clip(hb,.55,9)*w # the roads are banks of earth and plank
    # the theatre: boards in the middle, black water in the galleries, one way in
    q=np.hypot(X-CAT[0],Z-CAT[1]); w=ss(18.6,20.2,q)*(1-ss(24.6,26,q))*np.where(Z>-300,ss(5.4,6.4,np.abs(X)),1); h=h*(1-w)+(-1.25)*w
    return h,road,np.minimum(s,np.where(h<-.55,0,60))
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'slab':.5,'banner':.5,'marble':.45,'reed':.62})
i=CSRC.index('# ------------------------------------------------------------- Emberforge'); exec(CSRC[i:CSRC.index('HOUSES=[')])
put0=put; MAP={'magma':'lit','basalt':'dstone'}
def put(mat,*a,**k): put0(MAP.get(mat,mat),*a,**k)
i=USRC.index('def beam('); exec(USRC[i:USRC.index('def headframe(')])
def cloth(t,mat,x0,x1,z0,z1,y0,y1,sag=.4): # a shade sail between four points
    grid(t,mat,lambda u,v:[x0+(x1-x0)*u,y0+(y1-y0)*v-sag*4*u*(1-u)*.6-sag*4*v*(1-v)*.5,z0+(z1-z0)*v],6,6,two=mat)

def gable(t,y,a,b,Hr,mat='reed',cz=0.,wall='wood'): # a steep reed roof: ridge along x, eaves half a by half b
    for s in(1,-1):
        grid(t,mat,lambda u,v:[(u*2-1)*(a+.10*math.sin(v*9)),y+Hr*(v**.94)+.09*math.sin(u*31)*(1-v),cz+s*b*(1-v)],10,5,flip=s<0,two='timber')
        for k in range(int(a*2/.46)): box(t,mat,(-a+.22+k*.46,y-.10,cz+s*(b-.02)),(.36,.30+.13*(k*7%3),.16),rot('x',-s*.5),shade=False)
    for e in(1,-1): [grid(t,wall,lambda u,v:[e*(a-.55),y-.05+(Hr*.96)*v,cz+(u*2-1)*(b-.45)*(1-v)],4,3,flip=f) for f in(False,True)]; beam(t,'timber',(e*(a-.02),y-.15,cz+b),(e*(a-.02),y+Hr+.55,cz-.35),.11); beam(t,'timber',(e*(a-.02),y-.15,cz-b),(e*(a-.02),y+Hr+.55,cz+.35),.11)
    box(t,mat,(0,y+Hr+.04,cz),(a*2+.1,.34,.56),shade=False); [box(t,'timber',(-a+.5+k*1.3,y+Hr+.20,cz),(.09,.09,1.1)) for k in range(int(a*2/1.3))]
    top(t,0,cz,a,b,lambda lx,lz:y+Hr*np.clip(1-np.abs(lz-cz)/b,0,1))
def deck(x0,z0,x1,z1,w=2.6,y=None,rail=0,lift=.10): # a walk of loose planks on posts
    L=math.hypot(x1-x0,z1-z0); yw=math.atan2(x1-x0,z1-z0); n=max(1,int(L/.52)); 
    for k in range(n):
        f=(k+.5)/n; x,z=x0+(x1-x0)*f,z0+(z1-z0)*f; g=gh(x,z) if y is None else y; t=At(x,z,yw+rnd.uniform(-.03,.03),g); box(t,rnd.choice(['wood','wood','timber']),(rnd.uniform(-.07,.07),lift-.02+rnd.uniform(-.015,.015),0),(w+rnd.uniform(-.2,.2),.07,.45),ao=rnd.uniform(.75,1.))
        if k%5==0:
            for s in(1,-1):
                h=1.15 if rail else rnd.uniform(.25,.6); cyl(t,'timber',(s*(w/2+.02),-1.6,0),.10,.09,1.6+h,7)
                if rail and k+5<n: beam(t,'hay',(s*(w/2+.02),.95,0),(s*(w/2+.02),.80,1.3),.035); beam(t,'hay',(s*(w/2+.02),.80,1.3),(s*(w/2+.02),.95,2.6),.035)
def shouse(x,z,yaw,w,d,fl=1,kind='home',col='wood'): # boards on piles, a porch, a reed roof, lanterns
    t=At(x,z,yaw); F=.42; h=2.7*fl; hw,hd=w/2,d/2; V=1.7
    for a in np.linspace(-hw,hw,max(3,int(w/2.6))):
        for b in(-hd,0,hd,hd+V): cyl(t,'timber',(a,-1.5,b),.15,.13,1.5+F-.05,7)
    box(t,'wood',(0,F-.07,V/2),(w+.5,.14,d+V+.2)); box(t,'timber',(0,F-.22,hd+V+.05),(w+.5,.2,.12)); box(t,'wood',(0,.16,hd+V+.5),(1.8,.14,.7))
    for e in(1,-1): box(t,col,(e*(w/4+.36),F+h/2,hd-.10),(w/2-.72,h,.20)); box(t,col,(e*(hw-.10),F+h/2,0),(.20,h,d)); [box(t,'timber',(e*hw,F+h/2,b),(.22,h+.1,.22)) for b in(hd,-hd)]
    box(t,col,(0,F+h/2,-hd+.10),(w,h,.20)); box(t,col,(0,F+2.2+(h-2.2)/2,hd-.10),(1.46,h-2.2,.20)); box(t,'dark',(0,F+1.08,hd-.13),(1.3,2.16,.08)); [box(t,'timber',(e*.78,F+1.1,hd+.02),(.16,2.3,.16)) for e in(1,-1)]; box(t,'timber',(0,F+2.28,hd+.02),(1.8,.18,.18))
    for f_ in range(fl): box(t,'timber',(0,F+2.7*(f_+1)-.05,hd+.03),(w+.1,.16,.14)); box(t,'timber',(0,F+2.7*(f_+1)-.05,-hd-.03),(w+.1,.16,.14))
    for ax,sg,L in((0,1,w),(0,-1,w),(1,1,d),(1,-1,d)):
        c=hd if ax==0 else hw; o=lambda a,b,q:(a,b,sg*q) if ax==0 else (sg*q,b,a); s_=lambda a,b,q:(a,b,q) if ax==0 else (q,b,a); n=max(2,int(L/2.7))
        for f_ in range(fl):
            for i in range(n):
                a=-L/2+L*(i+.5)/n
                if ax==0 and sg==1 and abs(a)<1.7 and f_==0: continue
                if rnd.random()<.7: box(t,'lit',o(a,F+1.5+f_*2.7,c+.005),s_(.7,.8,.05)); [box(t,'timber',o(a+q*.38,F+1.5+f_*2.7,c+.04),s_(.08,1.,.09)) for q in(-1,0,1)]; [box(t,'timber',o(a,F+1.5+q*.46+f_*2.7,c+.05),s_(.95,.10,.12)) for q in(-1,1)]
    k=max(3,int(w/2.4))
    for i in range(k+1): q=-hw+.05+(w-.1)*i/k; box(t,'timber',(q,F+1.25,hd+V-.1),(.13,2.5,.13)); i<k and abs(q+(w-.1)/k/2)>1.1 and beam(t,'timber',(q,F+.85,hd+V-.1),(q+(w-.1)/k,F+.80,hd+V-.1),.07)
    solid(t,0,0,hw+.05,hd+.05); top(t,0,V/2,hw+.25,hd+V/2+.1,lambda a,b:np.full(a.shape,F)); gable(t,F+h-.06,hw+.75,hd+V/2+.75,2.5+d*.26,'reed',V/2-.2)
    f=np.array([math.sin(yaw),0,math.cos(yaw)]); p=np.array([x,0,z])+f*(hd+.08); DOORS.append([round(p[0]+GX,3),round(t.y+F,3),round(p[2],3),round(yaw,4)]); q=p+f*.95; PLACES.append([kind,q[0]+GX,0.,q[2],yaw])
    for s in(1,-1): lx=s*(hw-.25); box(t,'iron',(lx,F+2.25,hd+V+.10),(.03,.35,.03)); cyl(t,'lit',(lx,F+1.68,hd+V+.10),.12,.14,.36,8); cyl(t,'iron',(lx,F+2.03,hd+V+.10),.17,.03,.12,8)
    if rnd.random()<.6: [cyl(t,'hay',(hw+.35+.02*j,.1,-hd*.4+j*.5),.17,.13,rnd.uniform(1.2,1.9),7) for j in range(3)]
    if kind in('home','inn7') and rnd.random()<.6: p=t.go(np.array([[w*.3,F+h+2.9,-d*.1]]))[0]; PLACES.append(['smoke',p[0]+GX,p[1]+.6,p[2]])
    return t
def lamp_(x,z,s=1.,y=None): # a crooked pole with a lantern on a hook
    t=At(x,z,rnd.random()*6.28,y); cyl(t,'timber',(0,-1.,0),.10*s,.07*s,1.+2.9*s,7); beam(t,'timber',(0,2.7*s,0),(0,2.95*s,.75*s),.07*s); box(t,'iron',(0,2.72*s,.70*s),(.02,.4*s,.02)); cyl(t,'lit',(0,2.10*s,.70*s),.13*s,.15*s,.38*s,8); cyl(t,'iron',(0,2.47*s,.70*s),.20*s,.03*s,.16*s,8); cyl(t,'iron',(0,2.03*s,.70*s),.16*s,.16*s,.06*s,8); ring_(x,z,.2*s); q=t.go(np.array([[0,2.2*s,.7*s]]))[0]; PLACES.append(['lamp',q[0]+GX,2.3*s,q[2]])
def boat(x,z,yaw,L=4.2,y=None,tilt=0.):
    t=At(x,z,yaw,(-.62 if y is None else y)); n=lambda v:math.sin(min(1,.12+v*1.0)*math.pi)**.55
    for s in(1,-1): grid(t,'wood',lambda u,v:[s*(.62*n(u)*(.55+.45*v)),.05+.50*v+.32*(2*u-1)**4+tilt*(u-.5),(u-.5)*L],12,3,flip=s>0,two='timber')
    grid(t,'timber',lambda u,v:[(v*2-1)*.36*n(u),.10+.25*(2*u-1)**4+tilt*(u-.5),(u-.5)*L*.96],12,2,flip=True); [box(t,'wood',(0,.42+tilt*q/L,q),(1.05,.06,.26)) for q in(-L*.2,L*.18)]; ring_(x,z,.9)
# ------------------------------------------------------------- Reedhaven
HOUSES=[(-14,66,math.pi/2,9,6.0),(14,68,-math.pi/2,8.4,6.0),(-14,52,math.pi/2,8,5.8),(15.5,50,-math.pi/2,11,7.2,2,'stagehand'),(-16.5,30,math.pi/2,13,8.2,2,'inn7'),(-14,12,math.pi/2,8.6,6.0),(14.5,20,-math.pi/2,8,6.0),(14.5,5,-math.pi/2,8,5.8),(-14,-4,math.pi/2,8,5.8),(-14,-18,math.pi/2,8,5.8),(14,-12,-math.pi/2,8.4,5.8),
 (-37,62,1.75,8.4,6.0),(-39,48,1.6,8,5.8),(-39,14,1.5,8.4,6.0),(-36,0,1.2,8,5.8),(37,64,-1.8,8.4,6.0),(39,50,-1.65,8,5.8),(39,18,-1.5,8.6,6.0),(0,84,math.pi,10,6.2,2),(-26,82,2.7,8,5.8),(26,83,-2.75,8.4,6.0),(39,33,-1.57,8,5.8),(-39,31,1.57,8,5.8)]
for q in HOUSES: shouse(*q[:5],*(q[5:] or (1,)),**({'col':rnd.choice(['wood','timber'])}))
deck(0,79,0,41,4.4); deck(0,31,0,-34,4.4); deck(6,94,2,104,3.6)
for x0,z0,x1,z1 in((-2,40,-30,40),(2,40,30,40),(-30,40,-32,60),(30,40,31,62),(-30,40,-31,4),(30,40,32,20),(-2,8,-29,3)): deck(x0,z0,x1,z1,2.0)
for x,z in((-4.6,58),(4.6,44),(-4.6,42),(4.6,14),(-4.6,-6),(4.6,-20),(-4.6,-31),(4.6,74),(-31,41.6),(31,41.6),(-30,6),(33,8),(5,100),(-5,-52),(5,-70),(-6,-92),(16,-120),(-13,-150),(-6,-186),(7,-206)): lamp_(x,z)
STALLS=[(7.2,34,-1.9),(7.6,28,-1.3),(-7,38.5,1.5),(7.8,40.5,-2.2),(-7.2,22,1.2)]
for n_,(x,z,yw) in enumerate(STALLS): # the dock market
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.6,.1,1.2)); box(t,'timber',(0,.4,.5),(2.5,.75,.06)); [box(t,'timber',(a*1.3,1.25+.2*(b<0),b*.6),(.09,2.5+.4*(b<0),.09)) for a in(1,-1) for b in(1,-1)]; cloth(t,['cloth_b','hay','cloth_r'][n_%3],-1.6,1.6,-1.0,1.2,2.95,2.4,.18); solid(t,0,0,1.3,.65); [cyl(t,rnd.choice(['moss','ochre','hay','red']),(-1.05+i%5*.52,.85,-.25+(i//5)*.45),.20,.18,.12,9) for i in range(10)]
    [beam(t,'iron',(-1.1+k*.45,2.45,.95),(-1.1+k*.45,2.02,.95),.02) or box(t,'linenw',(-1.1+k*.45,1.9,.95),(.05,.36,.16)) for k in range(6)] # fish on hooks
# the square: a covered well with a reed hat, and a boat turned into a bench
t=At(0,36,0); cyl(t,'dstone',(0,-.1,0),1.5,1.4,.9,14); cyl(t,'dark',(0,.72,0),1.1,1.1,.08,14); [box(t,'timber',(s*1.4,1.7,0),(.16,2.6,.16)) for s in(1,-1)]; gable(t,2.7,2.0,1.4,1.3); cyl(t,'wood',(0,1.2,0),.2,.24,.36,10); beam(t,'hay',(0,2.9,0),(0,1.5,0),.04); ring_(0,36,1.55)
for z,s in((102,1),(-36,1)): # gates of driftwood and rope
    t=At(0,z,0); [cyl(t,'timber',(a*4.4,-1,0),.34,.26,7.4,9) or ring_(a*4.4,z,.42) for a in(1,-1)]; beam(t,'timber',(-5.6,5.9,0),(5.6,6.2,0),.34); [beam(t,'hay',(-4.4+k*.98,5.9,0),(-4.4+k*.98,5.0-.5*(k%3),0),.03) or box(t,['linenw','cloth_r','hay'][k%3],(-4.4+k*.98,4.7-.5*(k%3),0),(.34,.5,.04)) for k in range(10)]
for x,z,yw in((-50,40,1.2),(-51,20,1.7),(51,58,-1.3),(50,24,-1.9),(-12,-40,.3),(12,-41,-.5),(18,102,1.),(-20,104,-.8)): boat(x,z,yw)
for a,b in(((-41,56),(-50,56)),((-43,40),(-53,40)),((43,40),(53,40)),((42,26),(52,26)),((-12,-28),(-12,-38)),((12,-28),(12,-39))): deck(*a,*b,1.8,.72,0,.12)
# the north crossing: three spans of it have rotted away
deck(0,-36,0,-86,3.4,.55,1,.14)
t=At(FERRY[0],FERRY[1],.2,-.6); box(t,'wood',(0,.22,0),(4.6,.26,7.4)); [box(t,'timber',(s*2.2,.72,0),(.12,.12,7.2)) for s in(1,-1)]; [cyl(t,'timber',(s*2.2,.2,b*3.4),.10,.09,1.1,7) for s in(1,-1) for b in(1,0,-1)]; cyl(t,'timber',(1.2,.3,-2.6),.07,.05,4.6,7); box(t,'iron',(0,3.6,0),(.03,.5,.03)); solid(t,0,0,2.4,3.8) # the ferry
deck(3,-38,16,-45,2.2,.55,0,.12)
# ------------------------------------------------------------- three places where the theatre washed up
SCR=[]
for i,(x,z,yw) in enumerate(PROP):
    t=At(x,z,yw)
    if i==0: # the prop wagon
        box(t,'wood',(0,1.3,0),(5.4,.2,2.5),rot('z',.12)); [box(t,'red' if s>0 else 'wood',(0,2.35,s*1.15),(5.2,2.0,.12),rot('z',.12)) for s in(1,-1)]; grid(t,'cloth_r',lambda u,v:[(u-.5)*5.6,3.2+.8*math.sin(v*math.pi)+.12*(u-.5)*5,(v-.5)*2.7],8,8,two='cloth_r'); [wheel(t,(a*1.7,.8,s*1.35),.8,'timber') for a in(1,-1) for s in(1,-1)]; solid(t,0,0,2.8,1.4)
    elif i==1: # the costume barge
        box(t,'wood',(0,.5,0),(3.4,1.0,8.),rot('x',.06)); box(t,'timber',(0,1.05,0),(3.7,.12,8.3),rot('x',.06)); [cyl(t,'timber',(0,1.,b),.08,.08,2.6,7) for b in(-2.6,2.6)]; beam(t,'timber',(0,3.4,-2.6),(0,3.4,2.6),.08); [box(t,['cloth_r','linenw','cloth_b','red','hay'][k%5],(0,2.6-.1*(k%2),-2.2+k*.5),(.75,1.4,.10)) for k in range(9)]; solid(t,0,0,1.8,4.1)
    else: # three dressing tents
        for a in(-3.6,0,3.6): cyl(t,['cloth_r','hay','cloth_b'][int((a+3.6)/3.6)],(a,-.1,-abs(a)*.3),1.9,.05,3.6,10); q=t.go(np.array([[a,0,-abs(a)*.3]]))[0]; ring_(q[0],q[2],1.7)
    q=t.go(np.array([[2.6,0,3.4]]))[0]; b_=At(float(q[0]),float(q[2]),yw+.4); box(b_,'timber',(0,.32,0),(1.1,.6,.7)); cyl(b_,'timber',(0,.62,0),.33,.33,.02,3); solid(b_,0,0,.55,.35); q2=b_.go(np.array([[0,0,.9]]))[0]; SCR.append([float(q2[0]),float(q2[2])]); q=t.go(np.array([[-3.4,0,3.4]]))[0]; lamp_(float(q[0]),float(q[2]),.95)
    for k in range(7): a=k*.9+i; q=(x+math.sin(a)*rnd.uniform(6,9),z+math.cos(a)*rnd.uniform(6,9)); b_=At(*q,rnd.random()*6); box(b_,rnd.choice(['wood','timber','red']),(0,.2,0),(rnd.uniform(.5,1.2),rnd.uniform(.3,.7),rnd.uniform(.4,.8)),rot('z',rnd.uniform(-.3,.3)))
# ------------------------------------------------------------- four doors that stand in the swamp, and nothing round them
for x,z,yw in DOOR4:
    t=At(x,z,yw); [box(t,'timber',(s*.86,1.35,0),(.22,2.9,.34)) for s in(1,-1)]; box(t,'timber',(0,2.85,0),(2.1,.24,.40)); box(t,'red',(0,1.32,0),(1.5,2.6,.12)); [box(t,'timber',(0,1.32+q,.075),(1.3,.08,.03)) for q in(-.8,.1,.9)]; cyl(t,'gold',(.55,1.25,.08),.05,.05,.06,8); box(t,'dstone',(0,.02,.2),(2.4,.2,1.4)); solid(t,0,0,1.0,.16)
# ------------------------------------------------------------- the Drowned Theatre
cx,cz=CAT; base=.55; t=At(cx,cz,0,base)
for k in range(66): # the boards of the great stage
    x=-18.2+k*.56; L=math.sqrt(max(0,18.6**2-x*x)); L>1 and [box(t,rnd.choice(['wood','wood','timber']),(x,.02+rnd.uniform(-.012,.012),(q-.5)*L),(.53,.08,L-.05),ao=rnd.uniform(.7,1.)) for q in(0,1)]
[box(t,'wood',(x,.03,24+k*.0),(.6,.08,12)) for k,x in enumerate(np.arange(-3.3,3.5,.62))]
for i in range(26): # two tiers of drowned boxes, with columns and gilded fronts
    a=(i+.5)/26*math.tau
    if abs(math.sin(a)*27)<7: continue # the way in, and the stage
    x,z=cx+math.sin(a)*27.5,cz+math.cos(a)*27.5; q=At(x,z,a+math.pi,-.8); ru=i%6==4
    box(q,'dstone',(0,1.5,-1.6),(6.9,5.6,.7)); [cyl(q,'marble',(s*3.2,-.6,.8),.42,.36,5.0,12,flute=.08) for s in(1,)]
    for f_ in(0,1):
        if f_ and ru: continue
        y=4.2+f_*4.6; box(q,'wood',(0,y,.1),(6.8,.3,3.2)); box(q,'red' if f_ else 'marble',(0,y+.6,1.65),(6.8,.9,.22)); [box(q,'gold',(-2.7+k*.9,y+.62,1.79),(.5,.5,.05),rot('z',.78)) for k in range(7)]; box(q,'gold',(0,y+1.1,1.66),(6.9,.09,.32)); cyl(q,'marble',(3.2,y+.2,.8),.34,.30,4.2,10); box(q,'dark',(0,y+2.2,-1.4),(6.6,3.9,.3)); 
        [grid(q,'cloth_r',lambda u,v,s=s:[s*(3.2-(1.5-.9*math.sin(v*2.6))*u),y+4.0-3.6*v,1.0+.12*math.sin(u*22)],7,4,two='cloth_r') for s in(1,-1)]
    not ru and box(q,'timber',(0,13.6,0),(7.0,.5,3.6)); solid(q,0,-1.4,3.5,.9)
t=At(cx,cz-24,0,base) # the proscenium, the curtain, the shell of footlights
for s in(1,-1):
    cyl(t,'marble',(s*10.5,-.6,1.),1.15,1.0,14,18,flute=.08); box(t,'gold',(s*10.5,13.6,1.),(3.0,.6,3.0)); solid(t,s*10.5,1.,1.2,1.2); box(t,'dstone',(s*15,6,-1),(8,14,1.2)); solid(t,s*15,-1,4,.8)
    grid(t,'cloth_r',lambda u,v:[s*(9.6-(6.2-3.6*math.sin(v*2.4))*u),13.2-12.6*v,.5+.42*math.sin(u*26)*(.4+.6*v)],30,7,two='cloth_r'); [box(t,'gold',(s*(9.4-k*.42),.75+.03*(k%2),.9),(.10,.42,.10)) for k in range(12)]
grid(t,'cloth_r',lambda u,v:[(u-.5)*20.6,14.4-(3.4+1.1*abs(math.sin(u*math.pi*5)))*v,1.25+.22*math.sin(u*90)],60,3,two='cloth_r'); [box(t,'gold',((k/46-.5)*20.4,14.4-(3.5+1.1*abs(math.sin(k/46*math.pi*5))),1.3),(.34,.34,.10)) for k in range(47)]
box(t,'timber',(0,15.2,.6),(25,1.6,2.4)); box(t,'gold',(0,15.2,1.9),(24,.22,.12)); grid(t,'dark',lambda u,v:[(u-.5)*22,14-14.4*v,-2.4],4,4,flip=True); solid(t,0,-2.4,11,.6)
for k in range(3): box(t,'wood',(0,.2+.26*k,1.6-k*.6),(17,.28,2.0)); top(t,0,1.6-k*.6,8.5,1.0,lambda a,b,k=k:np.full(a.shape,.34+k*.26))
for k in range(9): q=(k-4)*1.7; grid(t,'gold',lambda u,v:[q+math.cos(u*math.pi)*.34*(1-.3*v),.55+math.sin(u*math.pi)*.40*1.,3.0-.35*v],8,2,two='gold'); box(t,'flame',(q,.62,2.75),(.08,.2,.08))
for i in range(6): a=i/6*math.tau+.9; hh=[9,7,12,8,11,6.5][i]; beam(At(cx,cz,0,base),'timber',(math.sin(a)*27,14,math.cos(a)*27),(math.sin(a+.5)*(27-hh),16.5-hh*.10,math.cos(a+.5)*(27-hh)),.5) # what is left of the roof
CSB=SRC.index('def candles(t,x'); exec(SRC[CSB:SRC.index('candles(t,0,1.4,3.5,14,1.8)')])
for a,r in((.75,15.6),(2.2,16),(4.1,16),(5.5,15.6)): # tall branched candle stands
    t=At(cx+math.sin(a)*r,cz+math.cos(a)*r,a,base); cyl(t,'iron',(0,0,0),.34,.10,.3,10); cyl(t,'iron',(0,.2,0),.06,.05,1.5,8)
    for k in(-1,0,1): beam(t,'iron',(0,1.3,0),(k*.42,1.55+.2*(k==0),0),.05); cyl(t,'plaster',(k*.42,1.58+.2*(k==0),0),.075,.07,.34,8); box(t,'flame',(k*.42,2.02+.2*(k==0),0),(.06,.18,.06))
    ring_(t.x,t.z,.4); PLACES.append(['lamp',t.x+GX,base+2.,t.z])
for s in(1,-1): lamp_(s*4.6,-262,1.1); lamp_(s*4.6,-276,1.1)
for i,(hx,hz) in enumerate(((-22,-292),(21,-312),(16,-280),(-19,-318))): boat(hx,hz,i*1.3,3.6,-.75,.4) if i<2 else [box(At(hx+k*1.1,hz,.2*k,-.7),'red',(0,.3,0),(.8,.9,.7),rot('z',.3*k)) for k in(-1,0,1)]
for x,z,yw in LOOK: # watch platforms in the trees
    t=At(x,z,yw); [cyl(t,'timber',(a*2.2,-.6,b*2.2),.16,.13,5.4,7) for a in(1,-1) for b in(1,-1)]; box(t,'wood',(0,.30,0),(5.2,.16,5.2)); gable(t,4.2,3.0,3.0,1.9); top(t,0,0,2.6,2.6,lambda a,b:np.full(a.shape,.4)); lamp_(x+3.6*math.sin(yw+.8),z+3.6*math.cos(yw+.8),1.)
for x,z,yw in((136,8,.4),(172,-30,1.3),(-140,36,2.),(-90,-200,.7),(90,-58,1.5),(-110,-46,1.7),(150,-232,.3)): boat(x,z,yw)
for x,z,yw,L in((146,14,-.4,9),(118,-14,1.5,8),(-134,18,-1.5,7)): deck(x,z,x+math.sin(yw+math.pi)*0+math.cos(yw)*L,z-math.sin(yw)*L,1.8,.45,0,.1)
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-300,46),(0,-262,14),(0,-238,17),(*FERRY,8)]+[(x,z,12) for x,z,_ in PROP]+[(x,z,7) for x,z,_ in LOOK]+[(x,z,5) for x,z in PLANK]+[(x,z,3.2) for x,z,_ in STALLS]+[(x,z,r+3) for x,z,r in POOL]
i=SRC.index('def ok(x,z,r'); OKS=SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')]; exec(OKS)
def wok(x,z): i,j=int(x+OX),int(z+OZ); return 0<i<767 and 0<j<767 and -1.35<H[j,i]<12 and ROAD[j,i]>4.6 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<44 and -34<z<96)
for x,z in((-23,40),(23,36),(-24,-8),(25,-2),(-27,68),(29,72),(-26,20),(24,-24)): tree(rnd.choice([0,1]),x,z,rnd.uniform(.6,.8),4)
den=fb(14,560,3)
for _ in range(9000):
    x,z=rnd.uniform(-345,345),rnd.uniform(-475,215); i,j=int(x+OX),int(z+OZ); far=math.hypot(x/298,(z+128)/316)
    if rnd.random()>(den[j,i]-.30)*(2.6 if far>.8 else 1.35) or not (wok(x,z) or (far>.95 and ok(x,z,2,5,.95))): continue
    k=rnd.random(); tree(0 if k<.50 else 1 if k<.82 else 2,x,z,rnd.uniform(.75,1.25),6.4 if far<.9 else 5.4)
ROCKS=[]
for _ in range(1500):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ)
    if -.9<H[j,i]<20 and rnd.random()<.20 and ROAD[j,i]>3.8 and wok(x,z): s=rnd.uniform(.3,1.5); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.25*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,590,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.8,1.2,sl+(fb(20,591,3)-.5)*.3)*(H>2)
isl=1-ss(0,4,np.maximum(np.abs(X)-46,np.maximum(Z-94,-30-Z))); al=((1-ss(16,20,np.hypot(X,Z+300)))*.2).astype(np.float32); cob=np.clip(al,0,1); mud=np.clip(ss(.25,-.35,H)+isl*.75*(.6+n)+(1-ss(1.8,4.2,ROAD+(n-.5)*2.4))*.9,0,1)*(1-cob)
left=np.clip(1-rock-cob-mud,0,1); leafy=ss(.42,.60,fb(28,595,3)); W=np.stack([left*(.35+.65*leafy),rock*(1-cob)*(1-mud),cob,mud],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
v=fb(9,593,4); base_=np.stack([.50+.10*v,.56+.10*v,.40+.08*v],2)*(.80+.30*n[:,:,None]); m_=mud[:,:,None]; base_=base_*(1-m_)+np.array([.46,.40,.32])*m_*(.85+.25*n[:,:,None]); tint=base_
for x,z,r in POOL: q=(1-ss(r*.8,r+3.4,np.hypot(X-x,Z-z)+(n-.5)*3))[:,:,None]; tint=tint*(1-q)+np.array([.42,.62,.12])*q
dep=np.clip((-.55-H)/1.2,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.4,0,1))*(1-rock)*(H>-1.3)*(1-.0*cob)
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-3.6 if c>5 else 1.5)**2]=0
clear[(np.abs(X)<3.2)&(Z>-34)&(Z<84)]=0; clear[np.hypot(X,Z+300)<19]=0; clear[np.hypot(X,Z-36)<4]=0
shore=np.exp(-((H+.50)/.45)**2); CNT=1100000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); keep=(R.random(CNT)<clear[j,i]*np.clip(.32*(H[j,i]>-.3)*(1-.5*mud[j,i])+.95*shore[j,i]*ss(.40,.58,fb(40,597,2)[j,i]),0,1))&(H[j,i]<16); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); wet=H[j,i]<-.05; kd=np.where(wet,np.where(u<.86,6,0),np.where(u<.50,0,np.where(u<.72,4,np.where(u<.84,1,np.where(u<.95,6,2))))); S=np.where(kd==6,R.uniform(.95,1.75,m),R.uniform(.45,.80,m)); br=R.uniform(.74,.98,m); warm=np.clip(.35+R.uniform(-.2,.3,m),0,1); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'props':g3(PROP),'looks':g3(LOOK),'scripts':[[round(x+GX,2),round(z,2)] for x,z in SCR],'planks':[[x+GX,z] for x,z in PLANK],'four':g3(DOOR4),'pools':[[x+GX,z,r] for x,z,r in POOL],'ferry':[FERRY[0]+GX,FERRY[1]],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::3]],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'swamp.json','w'),separators=(',',':'))
v=lambda x,z:round(gh(x,z),2); print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max(),'wet',round(float((H[50:700,60:700]<-.55).mean()),2)); print('street',v(0,36),'side',v(39,50),'hall',v(0,-300),'moat',v(22,-300),'bridge',v(0,-60),'planks',[v(*q) for q in PLANK],'props',[v(x,z) for x,z,_ in PROP],'looks',[v(x,z) for x,z,_ in LOOK],'scripts',SCR)
from collections import Counter
c=Counter(); [c.update({q['mat']:q['I'][1]//3}) for q in L]; print(c)
