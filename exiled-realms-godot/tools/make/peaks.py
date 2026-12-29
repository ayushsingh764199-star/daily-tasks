"""Frost Peaks: white ridges, snow-bent firs, Snowwatch with its chalets, the ship in the Frozen Mirror, three ward stones, the avalanche, the Silent Pass and the Silent Maw.
Written to /home/claude/fraw. Tools come from valley.py, caldera.py and underworld.py. It lies at x - 12000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=open(HERE+'/valley.py').read(); CSRC=open(HERE+'/caldera.py').read(); USRC=open(HERE+'/underworld.py').read()
exec(SRC[:SRC.index('STREAM=curve')]); GX=-12000; OUT='/home/claude/fraw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(61); rnd=random.Random(61)
STREAM=curve([(-360,-40),(-250,-66),(-150,-44),(-70,-62),(0,-60),(70,-54),(140,-74),(230,-50),(360,-70)])
MIRROR=(150,-14,34); TARNS=[MIRROR,(-156,24,20),(-76,-206,15)]
WARD=[(-150,-118,.9),(134,-156,-.8),(-140,106,2.2)]; LOOK=[(-212,60,1.9),(206,-226,-2.2),(-206,-194,.9)]; FALL=(196,100); TRACK=[(-20,-112),(-78,-118),(62,-150)]
ROADS=[curve([(0,196),(-8,150),(6,114),(0,84),(0,30),(0,-36),(0,-60),(0,-86),(-12,-118),(8,-150),(0,-186),(0,-228),(0,-250),(0,-284)]),
 curve([(-12,-118),(-60,-112),(-108,-126),(-146,-114)]),curve([(8,-150),(60,-146),(100,-164),(130,-152)]),curve([(-34,40),(-84,64),(-118,90),(-136,102)]),curve([(34,40),(74,42),(96,24),(114,4)]),
 curve([(34,60),(90,96),(150,114),(190,104)]),curve([(-150,-118),(-190,-150),(-202,-188)]),curve([(134,-156),(180,-190),(202,-220)]),curve([(-140,106),(-190,96),(-208,64)])]
CAT=(0,-300)
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def terrain():
    e=np.hypot(X/298,(Z+128)/316)+(fb(5,640)-.5)*.30; rg=1-abs(2*fb(7,603,4)-1); v=fb(16,604,3); h=2.6+1.6*fb(30,605,3)+15*ss(.52,.80,v)*(.55+.45*rg)
    h+=ss(.80,1.22,e)*(14+66*rg*fb(9,621,4)+18*fb(24,622,3))
    for x,z,r,A in((-212,60,24,13),(206,-226,24,14),(-206,-194,24,13),(84,-60,26,13),(-92,-26,24,12),(-70,-160,20,11),(60,-206,22,13),(-58,-214,24,14),(92,150,26,12),(-96,150,26,12),(226,40,30,16)): h+=A*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r))
    # the avalanche: a bare slope, and what came down it
    q=np.hypot((X-226)/40,(Z-118)/60); h+=20*np.exp(-q*q); lob=np.exp(-(((X-190)/26)**2+((Z-102)/22)**2)); h=h*(1-.55*lob)+(3.+2.6*fb(70,631,2))*.55*lob
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,186,12,20,2.4); flat(*CAT,33,15,3.); flat(0,-240,10,8,3.0)
    # Snowwatch: a shelf under the pass
    q=np.maximum(np.abs(X)-46,np.maximum(Z-94,-30-Z)); n=(fb(30,577,2)-.5)*3.; w=1-ss(0,12,q+n); h=h*(1-w)+2.6*w
    for x,z,_ in WARD: flat(x,z,9,10,5.)
    flat(*FALL,9,9,4.)
    for x,z,_ in LOOK: flat(x,z,6,8,gy(h,x,z))
    road=np.minimum.reduce([seg(r) for r in ROADS]); s=seg(STREAM); q=s+n; bank=1-ss(8,30,q); h=h*(1-bank)+np.minimum(h,1.6)*bank; k=1-ss(4.,9.,q); h=h*(1-k)+(-2.4)*k
    for x,z,r in TARNS: q=np.hypot(X-x,Z-z)+n*1.2; bank=1-ss(r+2,r+26,q); h=h*(1-bank)+np.minimum(h,2.8)*bank; k=1-ss(r-.5,r+3,q); h=h*(1-k)+2.0*k
    hb=cv2.GaussianBlur(h,(0,0),8); w=1-ss(2.6,6.5,road); h=h*(1-w)+np.where(s<11,1.9,np.clip(hb,1.5,44))*w; w=1-ss(4.8,8.5,road); w=w*(np.abs(Z+218)<34); h=h*(1-w)+3.0*w # the pass
    q=ss(6.5,12.5,np.abs(X))*(1-ss(16,50,np.abs(X)+(fb(12,641,2)-.5)*14))*(1-ss(26,40,np.abs(Z+218))); h=h+q*(17+9*rg) # walls of the Silent Pass
    q=np.hypot(X-CAT[0],Z-CAT[1]); w=ss(26,38,q)*(1-ss(60,86,q))*np.where(Z>-300,ss(7,16,np.abs(X)),1); h=h+w*(24+12*rg) # the mountain over the Maw
    return h,road,s
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'slab':.5,'banner':.5,'marble':.45,'snow':.34,'ice':.22,'glac':.12})
i=CSRC.index('# ------------------------------------------------------------- Emberforge'); exec(CSRC[i:CSRC.index('HOUSES=[')])
put0=put; MAP={'magma':'lit','basalt':'dstone'}
def put(mat,*a,**k): put0(MAP.get(mat,mat),*a,**k)
i=USRC.index('def beam('); exec(USRC[i:USRC.index('def headframe(')])
def cloth(t,mat,x0,x1,z0,z1,y0,y1,sag=.4): # a shade sail between four points
    grid(t,mat,lambda u,v:[x0+(x1-x0)*u,y0+(y1-y0)*v-sag*4*u*(1-u)*.6-sag*4*v*(1-v)*.5,z0+(z1-z0)*v],6,6,two=mat)

def icicles(t,x0,x1,y,z,n,L=.5): [cyl(t,'ice',(x0+(x1-x0)*(k+rnd.random())/n,y,z),.045,.0,-L*rnd.uniform(.3,1.2),5) for k in range(n)]
def gable(t,y,a,b,Hr,mat='slate',cz=0.,wall='wood'): # a steep roof with a winter on it
    for s in(1,-1):
        grid(t,mat,lambda u,v:[(u*2-1)*a,y+Hr*v,cz+s*b*(1-v)],8,4,flip=s<0,two='timber')
        grid(t,'snow',lambda u,v:[(u*2-1)*(a-.05+.10*math.sin(v*8)),y+.10+Hr*v+(.36+.07*math.sin(u*17+v*6))*min(1,(1-abs(2*u-1))*7+.25)*min(1,v*5+.45),cz+s*(b+.12)*(1-v)],14,7,flip=s<0); grid(t,'snow',lambda u,v:[(u*2-1)*(a-.05),y+.02+.27*v*min(1,(1-abs(2*u-1))*7+.25),cz+s*(b+.12-.04*v)],14,1,flip=s<0)
        icicles(t,-a+.3,a-.3,y+.02,cz+s*(b+.02),int(a*2.6),.55)
    for e in(1,-1): [grid(t,wall,lambda u,v:[e*(a-.55),y-.05+(Hr*.96)*v,cz+(u*2-1)*(b-.45)*(1-v)],4,3,flip=f) for f in(False,True)]; [beam(t,'timber',(e*(a-.02),y-.10,cz+q*b),(e*(a-.02),y+Hr+.55,cz-q*.35),.12) for q in(1,-1)]; grid(t,'snow',lambda u,v:[e*(a-.05),y+Hr*min(u,1-u)*2+.12+(.30*v),cz+(u*2-1)*b],12,1,flip=e<0,two='snow')
    top(t,0,cz,a,b,lambda lx,lz:y+.3+Hr*np.clip(1-np.abs(lz-cz)/b,0,1))
def deck(x0,z0,x1,z1,w=2.6,y=None,rail=0,lift=.10): # a walk of loose planks on posts
    L=math.hypot(x1-x0,z1-z0); yw=math.atan2(x1-x0,z1-z0); n=max(1,int(L/.52)); 
    for k in range(n):
        f=(k+.5)/n; x,z=x0+(x1-x0)*f,z0+(z1-z0)*f; g=gh(x,z) if y is None else y; t=At(x,z,yw+rnd.uniform(-.03,.03),g); box(t,rnd.choice(['wood','wood','timber']),(rnd.uniform(-.07,.07),lift-.02+rnd.uniform(-.015,.015),0),(w+rnd.uniform(-.2,.2),.07,.45),ao=rnd.uniform(.75,1.))
        if k%5==0:
            for s in(1,-1):
                h=1.15 if rail else rnd.uniform(.25,.6); cyl(t,'timber',(s*(w/2+.02),-1.6,0),.10,.09,1.6+h,7)
                if rail and k+5<n: beam(t,'hay',(s*(w/2+.02),.95,0),(s*(w/2+.02),.80,1.3),.035); beam(t,'hay',(s*(w/2+.02),.80,1.3),(s*(w/2+.02),.95,2.6),.035)
def heap(x,z,w,d,h,yaw=0.): t=At(x,z,yaw); grid(t,'snow',lambda u,v:[(u*2-1)*w*math.sqrt(1-(2*v-1)**2*.96),h*math.sin(u*math.pi)*math.sin(v*math.pi)-.06,(v*2-1)*d],8,6)
def shouse(x,z,yaw,w,d,fl=1,kind='home',col='wood'): # a stone foot, log walls, a porch, a steep roof, a big chimney
    t=At(x,z,yaw); F=.55; h=2.7*fl; hw,hd=w/2,d/2; V=1.6
    box(t,'dstone',(0,F/2-.6,0),(w+.36,F+1.2,d+.36)); box(t,'wood',(0,F-.06,hd+V/2),(w*.62,.14,V)); [box(t,'dstone',(0,F-.24-.2*k,hd+V+.2+.3*k),(1.9,.2,.5)) for k in(0,1)]; [cyl(t,'timber',(s*w*.29,-.6,hd+V-.12),.13,.12,3.2+F,8) for s in(1,-1)]
    def wall(ax,sg,L,c,holes): # round logs, one on the other
        n=int(h/.30)
        for k in range(n):
            y=F+.15+k*.30; gap=[g_ for g_ in holes if g_[2]<y<g_[3]]; P=[-L/2-.22]+[q for g_ in gap for q in(g_[0],g_[1])]+[L/2+.22]
            for i in range(0,len(P),2):
                if P[i+1]-P[i]>.1: a_,b_=P[i],P[i+1]; p0,p1=((a_,y,sg*c),(b_,y,sg*c)) if ax==0 else ((sg*c,y+.0,a_),(sg*c,y,b_)); beam(t,col if (k*7+int(x))%5 else 'timber',p0,p1,.165)
    wall(0,1,w,hd-.10,[(-.70,.70,0,F+2.25)]); wall(0,-1,w,hd-.10,[]); wall(1,1,d,hw-.10,[]); wall(1,-1,d,hw-.10,[])
    box(t,'dark',(0,F+h/2,0),(w-.34,h-.05,d-.34)); [box(t,'timber',(e*.78,F+1.12,hd+.02),(.18,2.3,.26)) for e in(1,-1)]; box(t,'timber',(0,F+2.32,hd+.02),(1.9,.20,.28))
    for ax,sg,L in((0,1,w),(0,-1,w),(1,1,d),(1,-1,d)):
        c=hd if ax==0 else hw; o=lambda a,b,q:(a,b,sg*q) if ax==0 else (sg*q,b,a); s_=lambda a,b,q:(a,b,q) if ax==0 else (q,b,a); n=max(2,int(L/2.9))
        for f_ in range(fl):
            for i in range(n):
                a=-L/2+L*(i+.5)/n
                if ax==0 and sg==1 and abs(a)<1.7 and f_==0: continue
                if rnd.random()<.75: box(t,'lit',o(a,F+1.5+f_*2.7,c+.075),s_(.74,.84,.05)); [box(t,'timber',o(a+q*.40,F+1.5+f_*2.7,c+.11),s_(.10,1.04,.10)) for q in(-1,1)]; box(t,'timber',o(a,F+1.5+f_*2.7,c+.11),s_(.05,.9,.06)); [box(t,'timber',o(a,F+1.5+q*.48+f_*2.7,c+.12),s_(1.0,.11,.14)) for q in(-1,1)]; box(t,'snow',o(a,F+1.10+f_*2.7,c+.17),s_(.96,.10,.20)); [box(t,'red' if int(x+z)%3 else 'green',o(a+q*.66,F+1.5+f_*2.7,c+.10),s_(.36,1.0,.07)) for q in(-1,1)]
    solid(t,0,0,hw+.12,hd+.12); top(t,0,hd+V/2,w*.31,V/2+.1,lambda a,b:np.full(a.shape,F)); Hr=2.6+d*.30; gable(t,F+h-.02,hw+.70,hd+V*.55+.55,Hr,'slate',V*.45-.1)
    cx_=hw*.45; box(t,'dstone',(cx_,F+h+Hr*.55,-d*.12),(1.1,Hr*1.3+1.,1.1)); box(t,'dstone',(cx_,F+h+Hr*1.2+.55,-d*.12),(1.3,.22,1.3)); box(t,'snow',(cx_,F+h+Hr*1.2+.70,-d*.12),(1.2,.12,1.2))
    f=np.array([math.sin(yaw),0,math.cos(yaw)]); p=np.array([x,0,z])+f*(hd+.08); DOORS.append([round(p[0]+GX,3),round(t.y+F,3),round(p[2],3),round(yaw,4)]); q=p+f*.95; PLACES.append([kind,q[0]+GX,0.,q[2],yaw])
    for s in(1,-1): lx=s*w*.29; cyl(t,'lit',(lx*.86,F+1.70,hd+V-.10),.12,.14,.36,8); cyl(t,'iron',(lx*.86,F+2.05,hd+V-.10),.17,.03,.12,8); box(t,'iron',(lx*.86,F+2.4,hd+V-.10),(.03,.6,.03))
    for s in(1,-1): q=t.go(np.array([[s*(hw+.2),0,rnd.uniform(-.2,.2)*d]]))[0]; heap(float(q[0]),float(q[2]),rnd.uniform(.8,1.3),d*.42,rnd.uniform(.5,1.),yaw)
    if rnd.random()<.7: [cyl(t,'wood',(-hw-.62-.0*i,.18+.27*j,-hd*.6+i*.30),.14,.14,.02,8) or beam(t,'timber',(-hw-.95,.18+.27*j,-hd*.6+i*.30),(-hw-.25,.18+.27*j,-hd*.6+i*.30),.14) for i in range(6) for j in range(4)] # firewood
    if kind in('home','inn8') and rnd.random()<.8: p=t.go(np.array([[cx_,F+h+Hr*1.2+.9,-d*.12]]))[0]; PLACES.append(['smoke',p[0]+GX,p[1],p[2]])
    return t
def lamp_(x,z,s=1.,y=None): # a crooked pole with a lantern on a hook
    t=At(x,z,rnd.random()*6.28,y); cyl(t,'timber',(0,-1.,0),.10*s,.07*s,1.+2.9*s,7); beam(t,'timber',(0,2.7*s,0),(0,2.95*s,.75*s),.07*s); box(t,'iron',(0,2.72*s,.70*s),(.02,.4*s,.02)); cyl(t,'lit',(0,2.10*s,.70*s),.13*s,.15*s,.38*s,8); cyl(t,'iron',(0,2.47*s,.70*s),.20*s,.03*s,.16*s,8); cyl(t,'iron',(0,2.03*s,.70*s),.16*s,.16*s,.06*s,8); cyl(t,'snow',(0,2.60*s,.70*s),.14*s,.05*s,.09*s,8); ring_(x,z,.2*s); q=t.go(np.array([[0,2.2*s,.7*s]]))[0]; PLACES.append(['lamp',q[0]+GX,2.3*s,q[2]])
def crag(x,z,w,h,mat='dstone',seed=0,y=None,lean=0.,yaw=None,solid_=True): # a tooth of rock or ice
    t=At(x,z,rnd.random()*6.28 if yaw is None else yaw,y); g=random.Random(seed*7+int(x*3+z)); k=[g.uniform(.72,1.2) for _ in range(9)]; N=9
    grid(t,mat,lambda u,v:[math.cos(-u*math.tau)*w*k[int(u*N)%N]*(1-v)**.72*(1+.12*math.sin(v*9+u*20)),-1.2+(h+1.2)*v,math.sin(-u*math.tau)*w*.86*k[int(u*N+3)%N]*(1-v)**.72*(1+.12*math.sin(v*11+u*13))+lean*v*v*h],N,6); mat=='dstone' and grid(t,'snow',lambda u,v:[math.cos(-u*math.tau)*w*1.04*k[int(u*N)%N]*(1-(.42+.58*v))**.72,-1.2+(h+1.25)*(.42+.58*v),math.sin(-u*math.tau)*w*.90*k[int(u*N+3)%N]*(1-(.42+.58*v))**.72+lean*(.42+.58*v)**2*h],N,4); solid_ and solid(t,0,0,w*.72,w*.62)
def glacier(P,h,mat='glac',th=3.,seed=1): # a broken wall of blue ice along a line
    g=random.Random(seed)
    for (x0,z0),(x1,z1) in zip(P,P[1:]):
        L=math.hypot(x1-x0,z1-z0); n=max(1,int(L/2.4)); yw=math.atan2(x1-x0,z1-z0)
        for i in range(n): f=(i+.5)/n; q=h*g.uniform(.62,1.12); t=At(x0+(x1-x0)*f+g.uniform(-.5,.5),z0+(z1-z0)*f,yw+g.uniform(-.2,.2)); w=th*g.uniform(.8,1.3); box(t,mat,(0,q/2-1,0),(w,q+2,2.9),rot('z',g.uniform(-.07,.07))@rot('x',g.uniform(-.05,.05)),ao=g.uniform(.82,1.)); box(t,'snow',(0,q+.06,0),(w*1.02,.34,3.),rot('z',g.uniform(-.05,.05))); solid(t,0,0,w/2,1.5)
# ------------------------------------------------------------- Snowwatch
HOUSES=[(-14,66,math.pi/2,8.6,6.0),(14,68,-math.pi/2,8.0,6.0),(-14.5,51,math.pi/2,8,5.8),(15.5,50,-math.pi/2,10,7.0,2,'watchhouse'),(-16.5,30,math.pi/2,12.6,8.0,2,'inn8'),(-14.5,11,math.pi/2,8.4,6.0),(14.5,20,-math.pi/2,8,6.0),(14.5,4,-math.pi/2,8,5.8),(-14.5,-5,math.pi/2,8,5.8),(-14.5,-20,math.pi/2,8,5.8),(14.5,-13,-math.pi/2,8.2,5.8),
 (-37,62,1.75,8.2,6.0),(-39,48,1.6,8,5.8),(-39,14,1.5,8.2,6.0),(-36,-2,1.2,8,5.8),(37,64,-1.8,8.2,6.0),(39,50,-1.65,8,5.8),(39,18,-1.5,8.4,6.0),(0,85,math.pi,9.6,6.2,2),(-26,83,2.7,8,5.8),(26,84,-2.75,8.2,6.0),(39,33,-1.57,8,5.8),(-39,31,1.57,8,5.8),(36,0,-1.3,8,5.8)]
for q in HOUSES: shouse(*q[:5],*(q[5:] or (1,)),**({'col':rnd.choice(['wood','wood','timber'])}))
for x,z in((-4.6,58),(4.6,44),(-4.6,42),(4.6,14),(-4.6,-6),(4.6,-22),(-4.6,-32),(4.6,74),(-30,41.6),(30,41.6),(-28,6),(28,10),(6,102),(-4,-50),(4,-72),(-5,-92),(-18,-120),(14,-148),(-5,-178),(-10,150),(-62,-116),(-106,-130),(60,-150),(98,-168),(-84,60),(74,46),(98,20),(92,92),(148,110)): lamp_(x,z)
STALLS=[(7.2,35,-1.9),(7.6,28.5,-1.3),(-7,38.5,1.5),(7.8,41,-2.2),(-7.4,21,1.2)]
for n_,(x,z,yw) in enumerate(STALLS):
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.6,.1,1.2)); box(t,'timber',(0,.4,.5),(2.5,.75,.06)); [box(t,'timber',(a*1.3,1.25+.2*(b<0),b*.6),(.09,2.5+.4*(b<0),.09)) for a in(1,-1) for b in(1,-1)]; cloth(t,['cloth_r','hay','cloth_b'][n_%3],-1.6,1.6,-1.0,1.2,2.95,2.4,.10); grid(t,'snow',lambda u,v:[(u-.5)*2.9,2.98-.5*v+.16*math.sin(u*3.14)*math.sin(v*3.14),-.95+2.0*v],7,5); solid(t,0,0,1.3,.65); [cyl(t,rnd.choice(['ochre','hay','red','plaster']),(-1.05+i%5*.52,.85,-.25+(i//5)*.45),.20,.18,.12,9) for i in range(10)]
# the square: the horn post, where the great horn used to hang, and a covered well
t=At(0,36,0); cyl(t,'dstone',(0,-.1,0),1.5,1.4,.9,14); cyl(t,'ice',(0,.72,0),1.1,1.1,.08,14); [box(t,'timber',(s*1.4,1.7,0),(.18,2.6,.18)) for s in(1,-1)]; gable(t,2.7,2.0,1.4,1.4); ring_(0,36,1.55)
t=At(-7.4,47,.5); [cyl(t,'timber',(s*1.5,-.6,0),.15,.13,4.8,8) for s in(1,-1)]; beam(t,'timber',(-1.9,4.0,0),(1.9,4.0,0),.15); box(t,'snow',(0,4.2,0),(3.9,.16,.36)); [beam(t,'hay',(s*.9,4.,0),(s*.9,2.9,0),.025) for s in(1,-1)]; [ring_(-7.4+s*1.4,47-s*.7,.3) for s in(1,-1)]
for z in(103,-36): # gates of whole trunks
    t=At(0,z,0); [cyl(t,'timber',(a*4.6,-1,0),.42,.34,8.2,9) or ring_(a*4.6,z,.5) for a in(1,-1)]; beam(t,'timber',(-5.8,6.6,0),(5.8,6.6,0),.36); box(t,'snow',(0,7.02,0),(11.2,.24,.62)); beam(t,'timber',(-4.8,5.5,0),(4.8,5.5,0),.22); icicles(t,-4.3,4.3,5.3,0,16,.7); [box(t,['cloth_r','linenw','cloth_b'][k%3],(-3.4+k*.97,4.95,.05),(.42,.8,.03)) for k in range(8)]
for a0,a1 in((-1,1),): # a palisade on the north side, and the watchtower
    for k in range(122): a=k/121; x=-47+94*a; abs(x)>5.4 and [cyl(At(x,-37.5+rnd.uniform(-.15,.15),0),'timber',(0,-1,0),.38,.32,3.9+rnd.uniform(-.2,.3),6),cyl(At(x,-37.5,0),'snow',(0,2.95,0),.34,.05,.24,6),k%2 or ring_(x,-37.5,.8)]
t=At(9.6,-30.5,0); [beam(t,'timber',(a*1.9,-1,b*1.9),(a*1.4,8.6,b*1.4),.20) for a in(1,-1) for b in(1,-1)]; [beam(t,'timber',(a*1.8,y,-1.8),(a*1.5,y+2.4,1.5),.09) for a in(1,-1) for y in(.6,3.4)]; box(t,'wood',(0,8.6,0),(4.2,.2,4.2)); [box(t,'wood',(a*2.,9.2,0),(.12,1.0,4.1)) or box(t,'wood',(0,9.2,a*2.),(4.1,1.0,.12)) for a in(1,-1)]; [cyl(t,'timber',(a*1.8,8.6,b*1.8),.1,.1,2.6,7) for a in(1,-1) for b in(1,-1)]; gable(t,11.1,2.7,2.5,1.9); solid(t,0,0,2.,2.)
# the bridge over the Aune
for k in range(26): z=-46-k*.62; t=At(0,z,0,1.9); box(t,rnd.choice(['wood','timber']),(rnd.uniform(-.04,.04),.10,0),(5.2,.14,.56)); k%5==0 and [cyl(t,'timber',(s*2.6,-4,0),.20,.16,5.3,8) for s in(1,-1)]
for s in(1,-1): t=At(0,-54,0,1.9); beam(t,'timber',(s*2.6,1.15,8.4),(s*2.6,1.15,-8.4),.12); beam(t,'snow',(s*2.6,1.28,8.3),(s*2.6,1.28,-8.3),.11); solid(t,s*2.7,0,.14,8.4)
top(At(0,-54,0,1.9),0,0,2.6,8.4,lambda a,b:np.full(a.shape,.17))
# ------------------------------------------------------------- the Frozen Mirror, and the ship that is stuck in it
for i,(x,z,r) in enumerate(TARNS): t=At(x,z,0,2.0); grid(t,'ice',lambda u,v:[math.cos(-u*math.tau)*(r+1.6)*v,.16,math.sin(-u*math.tau)*(r+1.6)*v],44,5); g=random.Random(i); [box(t,'snow',(math.cos(a)*q,.17,math.sin(a)*q),(g.uniform(1.,4.),.05,g.uniform(.4,1.4)),rot('y',g.random()*3)) for a,q in[(g.random()*6.28,r*g.random()**.5*.95) for _ in range(int(r*1.1))]]
mx,mz,mr=MIRROR; t=At(mx+6,mz-4,.55,1.9); Lh=11.; hull=lambda v:(max(0,1-abs(2*v-1)**2.6))**.62; R_=rot('z',.26)@rot('x',-.10)
for s in(1,-1): # her sides, with ribs showing where the ice took the planks
    for f in(False,True): grid(t,'wood',lambda u,v:list(R_@np.array([s*(2.9*hull(v)*(.34+.66*u**.6)),-1.6+4.6*u+1.5*(2*v-1)**4,(v-.5)*2*Lh])),7,26,flip=(s>0)^f,two='timber')
    for k in range(13): v=.12+k*.063; p=lambda u:tuple(R_@np.array([s*(3.0*hull(v)*(.34+.66*u**.6)),-1.4+5.4*u,(v-.5)*2*Lh])); beam(t,'timber',p(.2),p(.6),.13); beam(t,'timber',p(.6),p(1.),.13)
grid(t,'wood',lambda u,v:list(R_@np.array([(u*2-1)*2.7*hull(v),2.2,(v-.5)*2*Lh*.96])),6,20,flip=True); beam(t,'timber',tuple(R_@np.array([0,1.,1.5])),tuple(R_@np.array([.4,13.5,.5])),.26); beam(t,'timber',tuple(R_@np.array([-3.4,9.4,1.])),tuple(R_@np.array([3.8,8.6,1.2])),.13); beam(t,'timber',tuple(R_@np.array([0,1.6,-5.])),tuple(R_@np.array([1.6,7.,-6.4])),.20); beam(t,'timber',tuple(R_@np.array([0,3.6,Lh])),tuple(R_@np.array([0,6.2,Lh+4.4])),.17)
grid(t,'linenw',lambda u,v:list(R_@np.array([-3.2+4.6*u*(1-.35*v),9.2-5.6*v*(.5+.5*u),1.1+.9*math.sin(u*3)*math.sin(v*3)])),8,8,two='linenw'); icl=lambda v,s:t.go((R_@np.array([s*3.0*hull(v),2.9+1.5*(2*v-1)**4,(v-.5)*2*Lh]))[None])[0]
for v in np.linspace(.08,.92,26):
    for s in(1,-1): q=R_@np.array([s*3.05*hull(v),2.9+1.5*(2*v-1)**4,(v-.5)*2*Lh]); cyl(t,'ice',(q[0],q[1],q[2]),.09,.0,-rnd.uniform(.5,1.9),5); box(t,'snow',(q[0],q[1]+.07,q[2]),(.5,.16,.95),rot('z',.26))
[solid(t,0,q*Lh*.30,2.7-abs(q)*.6,Lh*.15) for q in(-2.4,-1.2,0,1.2,2.4)]
g=random.Random(4); [crag(mx+6+math.cos(a)*q,mz-4+math.sin(a)*q,g.uniform(.6,1.3),g.uniform(1.,3.2),'glac',k,2.0,g.uniform(-.4,.4)) for k,(a,q) in enumerate([(g.random()*6.28,g.uniform(8.5,13.)) for _ in range(16)])]
WRECK=[(mx-10,mz+6),(mx+2,mz-19),(mx+20,mz+6)]
for x,z in WRECK: [box(At(x+rnd.uniform(1.5,3.),z+rnd.uniform(-2,2),rnd.random()*3,2.1),rnd.choice(['wood','timber']),(0,.3,0),(rnd.uniform(.6,1.1),.7,.7),rot('z',rnd.uniform(-.3,.3))) for _ in range(3)]
# ------------------------------------------------------------- three ward stones: one ring, two rings, three rings
for i,(x,z,yw) in enumerate(WARD):
    t=At(x,z,yw); hh=5.4; grid(t,'dstone',lambda u,v:[math.cos(-u*math.tau)*(1.15-.38*v)*(1+.06*math.sin(u*25+v*5)),-1+(hh+1)*v,math.sin(-u*math.tau)*(.62-.20*v)],14,8); cyl(t,'snow',(0,hh-.02,0),.80,.18,.42,12); solid(t,0,0,1.15,.7)
    for k in range(i+1): # the rings that are cut into it
        y=3.6-k*1.15; [box(t,'crys_c',(math.sin(a)*.42,y+math.cos(a)*.42,.60-.04*y+.10),(.17,.075,.10),rot('z',-a)) for a in np.arange(16)*.3927]
    for k in range(9): a=k*.698+.3; q=(x+math.sin(a)*6.4,z+math.cos(a)*6.4); abs(((a-yw+3.14)%6.28)-3.14)>.5 and crag(*q,.55,rnd.uniform(1.1,2.2),'dstone',k)
    lamp_(x+4.2*math.sin(yw+.9),z+4.2*math.cos(yw+.9),1.)
# ------------------------------------------------------------- where the mountain came down
fx,fz=FALL; g=random.Random(8); shouse(fx+6,fz+7,-2.6,8,5.8,1,'buried'); DOORS.pop(); PLACES[:]=[p for p in PLACES if p[0]!='buried']
heap(fx+9.5,fz+7.5,6.2,5.0,5.0,.4); heap(fx+4,fz+11.5,5.,3.6,3.4,1.); heap(fx+12,fz+1.,4.,4.5,3.,.2)
for k in range(26): a=g.random()*6.28; q=g.uniform(9,30); x,z=fx+8+math.cos(a)*q,fz+6+math.sin(a)*q*.8; gx_=g.random(); (gx_<.45 and heap(x,z,g.uniform(1.,2.6),g.uniform(.8,2.),g.uniform(.6,1.7),a)) or (gx_<.75 and crag(x,z,g.uniform(.5,1.2),g.uniform(.7,2.),'glac',k)) or beam(At(x,z,a),'timber',(-2.5,.1,0),(2.6,g.uniform(.3,1.6),.6),.20)
# ------------------------------------------------------------- the Silent Pass: walls of blue ice, and stones to stand behind
glacier([(-8.4,-188),(-7.4,-206),(-9.,-222),(-7.6,-240),(-8.8,-250)],9.5,seed=2); glacier([(8.4,-188),(9.2,-204),(7.6,-220),(9.,-238),(8.2,-250)],10.5,seed=5)
COVER=[(-3.4,-199),(3.2,-212),(-2.8,-226),(3.4,-238)]
for i,(x,z) in enumerate(COVER): crag(x,z,1.25,2.5,'dstone',i+3)
for z in(-190,-248): [cyl(At(s*6.,z,0),'timber',(0,-1,0),.16,.12,4.4,7) for s in(1,-1)]; t=At(0,z,0); beam(t,'hay',(-6,3.2,0),(6,3.2,0),.03); [box(t,['red','linenw'][k%2],(-5.2+k*1.05,2.9,0),(.34,.5,.03)) for k in range(11)]
# ------------------------------------------------------------- the Silent Maw
cx,cz=CAT; base=3.
for i in range(30): # the walls of the cave: rock behind, ice in front
    a=(i+.5)/30*math.tau; x,z=cx+math.sin(a)*28,cz+math.cos(a)*28
    if abs(math.sin(a)*28)<7 and math.cos(a)>0: continue
    crag(x,z,rnd.uniform(3.6,4.6),rnd.uniform(15,21),'dstone',i,base,-.22,a+math.pi+math.pi) ; q=(cx+math.sin(a+.1)*24.4,cz+math.cos(a+.1)*24.4); i%2==0 and crag(*q,rnd.uniform(1.,1.7),rnd.uniform(4,9),'glac',i+40,base,-.05,a+math.pi)
for i in range(11): # ribs over the hall, like the roof of a mouth
    a=-1.35+i*.27+math.pi; p0=(cx+math.sin(a)*27,cz+math.cos(a)*27); t=At(cx,cz,0,base); P=[np.array([math.sin(a)*27*(1-q*.80),13.+8.5*math.sin(q*1.45),math.cos(a)*27*(1-q*.80)]) for q in np.linspace(0,1,7)]; [beam(t,'dstone',tuple(P[k]),tuple(P[k+1]),1.7-.18*k) for k in range(6)]; [cyl(t,'ice',tuple(P[k]+np.array([rnd.uniform(-.6,.6),-1.0,0])),.34,.0,-rnd.uniform(2.,4.6),7) for k in range(1,7)]
PIL=[]
for i in range(6): # six pillars of old ice: he cannot see them
    a=(i+.5)/6*math.tau; x,z=cx+math.sin(a)*13.2,cz+math.cos(a)*13.2; PIL.append([x,z]) 
for i in range(9): s=-1 if i%2 else 1; crag(cx+(-7.+i*1.75)*1.15,-271.5+abs(i-4)*-.35,.85,0.1,'ice',i,base,0.,0,False) if False else None
t=At(0,-271,0,base) # the teeth over the way in
for k in range(9): q=(k-4)*1.75; cyl(t,'ice',(q,11.4-.16*q*q*.5,0),.62,.0,-(5.2-.45*abs(q))*rnd.uniform(.85,1.1),8)
beam(t,'dstone',(-9.5,10.,0),(0,12.6,0),2.2); beam(t,'dstone',(0,12.6,0),(9.5,10.,0),2.2); beam(t,'snow',(-9.5,11.4,0),(0,14.,0),1.5); beam(t,'snow',(0,14.,0),(9.5,11.4,0),1.5)
for s in(1,-1): crag(s*9.6,-271,3.0,11.5,'dstone',3+s,base); crag(s*7.2,-268,.9,2.6,'ice',9+s,base,0,0)
CRY=[(cx+math.sin(a)*17.4,cz+math.cos(a)*17.4) for a in(.52,1.8,2.62,3.66,4.48,5.76)]
for i,(x,z) in enumerate(CRY): # blue light in the walls
    t=At(x,z,i*1.1,base); [cyl(t,'crys_c',(math.sin(k*2.1)*.5,-.2,math.cos(k*2.1)*.5),.26,.02,rnd.uniform(.9,2.1),6) for k in range(4)]; PLACES.append(['glow',x+GX,base+1.6,z])
g=random.Random(14) # what he has collected: horns, bells, drums, pushed into a corner like toys
for k in range(16): a=math.pi+g.uniform(-.5,.5); q=g.uniform(19,22.5); t=At(cx+math.sin(a)*q,cz+math.cos(a)*q,g.random()*6,base); [lambda:cyl(t,'gold',(0,0,0),.34,.10,.42,12),lambda:cyl(t,'wood',(0,0,0),.42,.42,.36,14) or cyl(t,'linenw',(0,.36,0),.42,.42,.02,14),lambda:beam(t,'timber',(-.9,.08,0),(.9,.3,.2),.10)][k%3]()
for s in(1,-1): lamp_(s*5.2,-262,1.1,base)
for x,z,yw in LOOK: # shelters on the heights
    t=At(x,z,yw); [cyl(t,'timber',(a*2.1,-.6,b*2.1),.16,.13,4.2,7) for a in(1,-1) for b in(1,-1)]; box(t,'wood',(0,.18,0),(5.0,.16,5.0)); box(t,'wood',(0,1.6,-2.1),(4.4,2.8,.14)); gable(t,3.4,2.9,2.9,2.0); top(t,0,0,2.5,2.5,lambda a,b:np.full(a.shape,.26)); solid(t,0,-2.1,2.2,.15); lamp_(x+3.8*math.sin(yw+.8),z+3.8*math.cos(yw+.8),1.)
for x,z,w,h in((-34,-84,2.2,4.),(30,-96,2.6,5.),(-44,-136,2.4,4.6),(40,-128,2.,3.4),(-112,-92,2.8,6.),(88,-128,2.6,5.),(-168,-84,3.,7.),(170,-130,3.,6.4),(-104,116,2.6,5.),(-168,128,3.,6.),(62,72,2.2,4.),(120,84,2.4,4.4),(116,-44,2.4,5.),(186,-40,2.8,6.),(-120,46,2.2,4.),(-190,20,2.8,6.),(16,136,2.2,4.),(-28,122,2.4,4.6)): crag(x,z,w,h,'dstone',int(x))
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-300,40),(0,-262,13),(0,-218,16)]+[(x,z,12) for x,z,_ in WARD]+[(x,z,7) for x,z,_ in LOOK]+[(x,z,3.2) for x,z,_ in STALLS]+[(x,z,r+4) for x,z,r in TARNS]+[(fx+6,fz+6,19)]+[(x,z,6) for x,z in TRACK]
i=SRC.index('def ok(x,z,r'); OKS=SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')]; exec(OKS)
def wok(x,z): i,j=int(x+OX),int(z+OZ); return 0<i<767 and 0<j<767 and 1.0<H[j,i]<34 and ROAD[j,i]>4.6 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<44 and -34<z<96)
for x,z in((-23,40),(23,36),(-24,-8),(25,-2),(-27,68),(29,72),(-26,20),(24,-24)): tree(rnd.choice([0,1]),x,z,rnd.uniform(.6,.8),4)
den=fb(14,660,3)
for _ in range(9000):
    x,z=rnd.uniform(-345,345),rnd.uniform(-475,215); i,j=int(x+OX),int(z+OZ); far=math.hypot(x/298,(z+128)/316)
    if rnd.random()>(den[j,i]-.30)*(2.6 if far>.8 else 1.35) or not (wok(x,z) or (far>.95 and ok(x,z,2,5,.95))): continue
    k=rnd.random(); tree(0 if k<.62 else 1 if k<.93 else 2,x,z,rnd.uniform(.72,1.25),5.6 if far<.9 else 5.)
ROCKS=[]
for _ in range(1500):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ)
    if 1.<H[j,i]<40 and rnd.random()<.20 and ROAD[j,i]>3.8 and wok(x,z): s=rnd.uniform(.3,1.5); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.25*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,590,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.95,1.35,sl+(fb(20,591,3)-.5)*.35)*(H>1)
al=(1-ss(1.0,3.2,ROAD+(n-.5)*2.2))*.55; al=np.maximum(al,(1-ss(8,24,np.hypot(X,Z+300)))*.25); cob=np.clip(al*(1-rock),0,1); snow=np.clip(1-rock-cob,0,1)
W=np.stack([snow*0,rock,cob,snow],2); W/=np.maximum(1e-3,W.sum(2,keepdims=True)); layers=(W*255.).astype(np.uint8)
v=fb(9,593,4); base_=np.stack([.80+.07*v,.86+.06*v,.95+.03*v],2)*(.92+.12*n[:,:,None]); q=(cob+.35*(1-ss(2,6,ROAD)))[:,:,None].clip(0,1); base_=base_*(1-q)+np.array([.66,.68,.72])*q*(.85+.25*n[:,:,None]); q=rock[:,:,None]; tint=base_*(1-q)+np.array([.62,.66,.76])*q
dep=np.clip((-.55-H)/1.2,0,1)*(H<0); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.8,0,1))*(1-rock)*(H>.6)
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-3.6 if c>5 else 1.5)**2]=0
clear[(np.abs(X)<3.2)&(Z>-34)&(Z<84)]=0; clear[np.hypot(X,Z+300)<19]=0; clear[np.hypot(X,Z-36)<4]=0
CNT=70000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); pat=ss(.50,.68,fb(34,597,2)); keep=(R.random(CNT)<clear[j,i]*(.02+.42*pat[j,i]))&(H[j,i]<22); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); kd=np.zeros(m,int); S=R.uniform(.22,.42,m); br=R.uniform(.72,.86,m); warm=np.clip(.9+R.uniform(-.1,.1,m),0,1); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'wards':g3(WARD),'looks':g3(LOOK),'wreck':[[x+GX,z] for x,z in WRECK],'tracks':[[x+GX,z] for x,z in TRACK],'cover':[[x+GX,z] for x,z in COVER],'pillars':[[round(x+GX,2),round(z,2)] for x,z in PIL],'tarns':[[x+GX,z,r] for x,z,r in TARNS],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::3]],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'frost.json','w'),separators=(',',':'))
v=lambda x,z:round(gh(x,z),2); print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); print('street',v(0,36),'side',v(39,50),'hall',v(0,-300),'pass',v(0,-218),v(12,-218),'bridge',v(0,-54),v(0,-44),v(0,-64),'wards',[v(x,z) for x,z,_ in WARD],'looks',[v(x,z) for x,z,_ in LOOK],'wreck',[v(*q) for q in WRECK],'tracks',[v(*q) for q in TRACK],'fall',v(*FALL))
from collections import Counter
c=Counter(); [c.update({q['mat']:q['I'][1]//3}) for q in L]; print(c)
