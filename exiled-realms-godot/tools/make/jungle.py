"""The Emerald Jungle: a green roof, a river gorge, Canopy Crossing on its pillars, ruins that the trees have eaten, three waterfalls and the Sunken Sanctuary.
Written to /home/claude/jraw. Tools come from valley.py, underworld.py and swamp.py. It lies at x - 20000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=open(HERE+'/valley.py').read(); USRC=open(HERE+'/underworld.py').read(); BSRC=open(HERE+'/swamp.py').read(); GSRC=open(HERE+'/grove.py').read()
exec(SRC[:SRC.index('STREAM=curve')]); GX=-20000; OUT='/home/claude/jraw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(107); rnd=random.Random(107)
VY=3.2; BZ=-49
STREAM=curve([(-345,-20),(-250,-46),(-160,-38),(-84,-56),(0,-54),(70,-52),(140,-30),(230,-52),(345,-30)])
CREEK=[curve([(-150,-120),(-120,-92),(-96,-72),(-84,-56)]),curve([(150,-146),(132,-108),(104,-84),(74,-54)]),curve([(140,-30),(120,0),(124,40),(110,92),(98,128)]),curve([(-160,-38),(-140,8),(-116,26)])]
LAKES=[(-112,26,17,1.8),(-104,-216,17,1.6),(98,130,15,1.5),(-196,-60,15,1.6)]
ROADS=[curve([(0,196),(-6,150),(5,122),(0,102),(0,30),(0,-36),(0,-66),(-8,-104),(6,-146),(-6,-192),(0,-232),(0,-262),(0,-288)]),
 curve([(-8,-104),(-44,-112),(-88,-126),(-124,-128)]),curve([(6,-146),(56,-142),(104,-140),(140,-150)]),curve([(34,40),(52,42),(70,48),(104,56),(152,64)]),curve([(-34,44),(-52,46),(-70,54),(-112,80),(-160,92)]),
 curve([(152,64),(186,34),(206,-2)]),curve([(-124,-128),(-160,-154),(-176,-190)]),curve([(104,-140),(150,-190),(188,-206)]),curve([(-6,-192),(-44,-206),(-72,-212)]),curve([(-112,80),(-96,122),(-70,146)]),curve([(104,56),(100,84),(112,106)])]
CAT=(0,-300); CAMP=(-130,-130,1.2); FALLS=(158,-158,-2.2); ARCH=(158,66,-1.6); NEST=(-168,94,1.9); LOOK=[(212,-10,-2.),(194,-210,-1.2),(-180,-198,.9)]
BRIDGE=[((0,99.),(0,117.),VY,1.7),((0,-37.),(0,-62.),VY,1.5),((51.,42.),(68.,47.5),VY,1.6),((-51.,46.),(-68.,53.),VY,1.6)] # from the village outwards
FALL=[(158,-158,-2.2,11.,12.5),(0,-346,0.,13.,15.),(-24,-344,.25,5.,14.),(24,-344,-.25,5.,14.)] # x, z, the way it looks, half its width, its height
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def sdist(a,b): # distance to a stretch, and how far along
    ax,az=a; dx,dz=b[0]-ax,b[1]-az; t=np.clip(((X-ax)*dx+(Z-az)*dz)/(dx*dx+dz*dz),0,1); return np.hypot(X-ax-dx*t,Z-az-dz*t),t
def terrain():
    e=np.hypot(X/298,(Z+128)/316)+(fb(5,1040)-.5)*.32; b=fb(7,1003,4); h=2.0+(b-.42)*12+(fb(26,1009,3)-.5)*2.4; r2=1-np.abs(fb(11,1031,4)*2-1)
    h+=ss(.76,.95,r2)*8*ss(66,110,np.hypot(X,Z-34))*ss(56,96,np.hypot(X,Z+300)); h+=ss(.84,1.16,e)*(20+34*fb(9,1021,4))
    for x,z,r,A in((212,-10,28,14),(194,-210,28,14),(-180,-198,28,14),(-60,-280,24,6),(66,-262,24,6)): h+=A*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r))
    h=np.maximum(h,.9+.3*b)
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,186,12,20,1.6); flat(*CAT,44,20,1.2); flat(0,-240,10,14,1.3); flat(-68,150,12,12,1.8)
    for x,z,_ in(CAMP,ARCH,NEST): flat(x,z,14,14,min(4.5,max(1.4,gy(h,x,z))))
    flat(FALLS[0]-9,FALLS[1]-6,24,12,1.4)
    for x,z,_ in LOOK: flat(x,z,6,8,gy(h,x,z))
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),7); w=(1-ss(3.5,11,road)); h=h*(1-w)+np.clip(hb,1.,14)*w
    s=seg(STREAM); n=(fb(30,1077,2)-.5)*3.; bank=1-ss(6,20,s+n); h=h*(1-bank)+np.minimum(h,.8)*bank; k=1-ss(3.4,7.4,s+n); h=h*(1-k)+(-1.9)*k
    for c in CREEK: q=seg(c)+n*.5; bank=1-ss(2.4,11,q); h=h*(1-bank)+np.minimum(h,.6)*bank; k=(1-ss(.9,2.6,q))*np.where(road<5,ss(1.5,4.5,road),1); h=h*(1-k)+(-.95)*k; s=np.minimum(s,q+3)
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,Z-z)+n*1.3; bank=1-ss(r+2,r+13,q); h=h*(1-bank)+np.minimum(h,.6)*bank; k=1-ss(r*.7,r+1.6,q); h=h*(1-k)+(-d)*k
    # Canopy Crossing: a level place on pillars, with the river all round it
    q=np.maximum(np.abs(X)-50,np.maximum(Z-97,-35-Z)); m=1-ss(13,26,q+n); h=h*(1-m)+np.minimum(h,-1.5)*m; w=1-ss(0,1.6,q); h=h*(1-w)+VY*w
    for a,b,y0,y1 in BRIDGE: d,t=sdist(a,b); w=1-ss(2.2,3.4,d); y=y0+(y1-y0)*t-.55*np.sin(t*math.pi); h=h*(1-w)+np.maximum(h,y)*w
    # cliffs with water over them, and a dry ledge behind the water
    for x,z,yw,W,A in FALL[:2]:
        fx,fz=math.sin(yw),math.cos(yw); d=-((X-x)*fx+(Z-z)*fz); l=np.abs((X-x)*fz-(Z-z)*fx); W_=W+9 if z>-300 else 42; side=1-ss(W_,W_+15,l)
        up=(A+3*fb(20,1055,3)-1.5)*ss(0,2.6,d)*side; back=1-ss(20,44,d); h=np.where((d>0)&(side*back>.02),np.maximum(h,1.2*np.minimum(1,side*4)+up*back),h)
        if z>-300: k=(1-ss(9.,11.,np.hypot((d+13.5)*1.15,l*.85)+n*.4)); h=h*(1-k)+(-1.4)*k; k=(1-ss(4.2,5.2,-d))*(d<0)*(1-ss(W,W+5,l)); h=h*(1-k)+1.2*k
    # the Sanctuary: a square basin, a causeway, and the place where the wheel stands
    k=(1-ss(14.,15.,np.abs(X)))*(1-ss(12.,13.,np.abs(Z+319.))); h=h*(1-k)+(-1.3)*k; w=1-ss(1.9,2.8,np.where((Z>-334)&(Z<-304),np.abs(X),99)); h=h*(1-w)+np.maximum(h,1.)*w
    return h,road,s
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'slab':.5,'reed':.62,'vine':1,'fall':1})
i=USRC.index('def beam('); exec(USRC[i:USRC.index('def headframe(')])
i=BSRC.index('def gable('); exec(BSRC[i:BSRC.index('def boat(')].replace("'inn7'","'inn11'").replace("'reed',V/2-.2","ROOF[0],V/2-.2")); ROOF=['thatch']
i=GSRC.index('def planks('); exec(GSRC[i:GSRC.index('# ------------------------------------------------------------- Glowfen')])
def vine(t,c,w,L,yaw=0.,cross=True): # a curtain of lianas
    for a in((yaw,yaw+1.5) if cross else (yaw,)):
        o=np.array([math.cos(a),0,-math.sin(a)]); P=[];U=[]
        for v in(0,.5,1): 
            for q in(-1,1): P.append(np.array(c,float)+o*q*w/2+[0,-L*v,0]); U.append([.75+q*.235,.01+v*.97])
        n=np.tile(np.array([math.sin(a),.4,math.cos(a)]),(6,1)); n/=np.linalg.norm(n[0]); put('vine',t.go(np.array(P)),t.dr(n),np.array(U),[0,1,2,1,3,2,2,3,4,3,5,4],np.array([.62,.62,.52,.52,.42,.42]))
def fall(t,c,w,L,out=.7,mat='fall'): # a sheet of water: it leaves the lip and bends down
    nu,nv=max(6,int(w/1.1)),10; P=[];U=[];A=[]
    for j in range(nv+1):
        v=j/nv
        for i in range(nu+1): u=i/nu; e=min(1,min(u,1-u)*5); P.append([c[0]+(u-.5)*w*(1+.05*v),c[1]-L*v**1.15,c[2]+out*(1-(1-min(1,v*3))**2)+.25*math.sin(u*9)*v]); U.append([(u-.5)*w,v*L]); A.append(e)
    I=[]
    for j in range(nv):
        for i in range(nu): a=j*(nu+1)+i; I+=[a,a+1,a+nu+1,a+1,a+nu+2,a+nu+1]
    put(mat,t.go(np.array(P)),t.dr(np.tile([0,.2,.98],(len(P),1))),np.array(U),I,np.array(A))
def rock_(t,c,s,mat='dstone'): box(t,mat,c,s,rot('y',rnd.random()*3)@rot('x',rnd.uniform(-.3,.3)))
def ruin(t,x,z,w,h,yaw=0.,arch=True,mat='dstone'): # a piece of the old wall: two piers, an arch, and what grows on it
    b=At(*[float(q) for q in t.go(np.array([[x,0,z]]))[0][[0,2]]],t.yaw+yaw); r=w*.30 # pier width
    for s in(1,-1): box(b,mat,(s*(w/2-r/2),h*.40-.3,0),(r,h*.8+.6,1.3)); box(b,mat,(s*(w/2-r/2),h*.8+.1,0),(r+.25,.3,1.6)); solid(b,s*(w/2-r/2),0,r/2,.7)
    q=w/2-r
    for k in range(9): a=(k+.5)/9*math.pi; box(b,mat,(math.cos(a)*(q+.28),h*.8+.15+math.sin(a)*(q+.28),0),(.62,q*.42,1.25),rot('z',a-0))
    if arch: box(b,mat,(0,h*.8+q+.95,0),(w+.4,.75,1.4)); [box(b,mat,(-w/2+.6+k*1.25,h*.8+q+1.6,0),(.75,.65,1.2),rot('y',rnd.uniform(-.1,.1))) for k in range(int(w/1.25)) if rnd.random()<.7]
    for _ in range(int(w/1.5)): vine(b,(rnd.uniform(-w/2,w/2),h*.8+q+1.2,rnd.choice([.75,-.75])),rnd.uniform(1.,2.),rnd.uniform(1.4,h*.75),0,False)
    return b
# ------------------------------------------------------------- Canopy Crossing
HOUSES=[(-14,68,math.pi/2,9,6.0),(14,70,-math.pi/2,8.4,6.0),(-14,54,math.pi/2,8,5.8),(15.5,51,-math.pi/2,11,7.2,2,'herbclinic'),(-16.5,30,math.pi/2,13,8.2,2,'inn11'),(-14,12,math.pi/2,8.6,6.0),(14.5,20,-math.pi/2,8,6.0),(14.5,5,-math.pi/2,8,5.8),(-14,-4,math.pi/2,8,5.8),(-14,-18,math.pi/2,8,5.8),(14,-12,-math.pi/2,8.4,5.8),
 (-37,66,1.75,8.4,6.0),(-40,28,1.57,8,5.8),(-40,14,1.5,8.4,6.0),(-37,0,1.2,8,5.8),(37,68,-1.8,8.4,6.0),(40,54,-1.65,8,5.8),(39,16,-1.5,8.6,6.0),(12,88,2.75,8.4,5.6),(-26,85,2.7,8,5.8),(27,87,-2.75,8.4,6.0),(40,28,-1.57,8,5.8),(-12.5,88,-2.75,8.0,5.6),(36,1,-1.2,8,5.8),(-31,-17,.8,8,5.8)]
for q in HOUSES: ROOF[0]=rnd.choice(['thatch','thatch','reed']); t=shouse(*q[:5],*(q[5:] or (1,)),**({'col':rnd.choice(['wood','timber'])})); [vine(t,(s*(q[3]/2+.72),.42+2.7*(q[5] if len(q)>5 else 1)+rnd.uniform(.1,.8),rnd.uniform(-1.5,2.)),rnd.uniform(1.2,2.2),rnd.uniform(1.,2.3),1.57,False) for s in(1,-1) if rnd.random()<.75]
def edge(k): # a point on the rim of the platform
    pts=[(50,97),(50,-35),(-50,-35),(-50,97),(50,97)]
    for a,b in zip(pts[:-1],pts[1:]):
        L=math.hypot(b[0]-a[0],b[1]-a[1])
        if k<=L: return a[0]+(b[0]-a[0])*k/L,a[1]+(b[1]-a[1])*k/L,math.atan2(b[0]-a[0],b[1]-a[1])
        k-=L
gates=[(0,97),(0,-35),(50,42),(-50,46)]; k=0.
while k<464: # the pillars that carry it, a beam along the top, and a rail
    x,z,yw=edge(k); t=At(x,z,yw,0.); big=int(k/1.7)%4==0; g_=any(math.hypot(x-a,z-b)<3.6 for a,b in gates); cyl(t,'timber',(rnd.uniform(-.1,.1),-3.0,0),.42 if big else .30,.36 if big else .27,3.0+VY-.05+(1.15 if big and not g_ else 0),8 if big else 7)
    if int(k/1.7)%3==0: box(t,'timber',(0,VY-.22,2.5),(.5,.34,5.2)); not g_ and rnd.random()<.6 and vine(t,(.35 if x*0==0 else 0,VY-.1,1.),2.2,rnd.uniform(2.,3.4),1.57,False)
    if big and not g_ and not any(math.hypot(edge(min(463.9,k+6.8))[0]-a,edge(min(463.9,k+6.8))[1]-b)<3.6 for a,b in gates): beam(t,'hay',(0,VY+.95,0),(0,VY+.72,3.4),.045); beam(t,'hay',(0,VY+.72,3.4),(0,VY+.95,6.8),.045)
    k+=1.7
for a,b in(((50,97),(50,45.6)),((50,38.4),(50,-35)),((50,-35),(3.8,-35)),((-3.8,-35),(-50,-35)),((-50,-35),(-50,42.4)),((-50,49.6),(-50,97)),((-50,97),(-3.8,97)),((3.8,97),(50,97))): mx,mz=(a[0]+b[0])/2,(a[1]+b[1])/2; L=math.hypot(a[0]-b[0],a[1]-b[1]); solid(At(mx,mz,0),0,0,L/2 if a[1]==b[1] else .2,.2 if a[1]==b[1] else L/2) # so that nobody walks off it in the dark
for (ax,az),(bx,bz),y0,y1 in BRIDGE: # old stone piers below, planks and rope above
    L=math.hypot(bx-ax,bz-az); yw=math.atan2(bx-ax,bz-az); n=int(L/.5); Y=lambda f:y0+(y1-y0)*f-.55*math.sin(f*math.pi)
    for k in range(n): f=(k+.5)/n; t=At(ax+(bx-ax)*f,az+(bz-az)*f,yw+rnd.uniform(-.03,.03),Y(f)); box(t,rnd.choice(['wood','wood','timber']),(rnd.uniform(-.06,.06),.05,0),(4.2+rnd.uniform(-.2,.2),.08,.44),ao=rnd.uniform(.75,1.))
    for s in(1,-1):
        for k in range(7):
            f=k/6; t=At(ax+(bx-ax)*f,az+(bz-az)*f,yw,Y(f)); cyl(t,'timber',(s*2.15,-.3,0),.12 if k%6 else .24,.10 if k%6 else .20,1.45 if k%6 else 2.6,7)
            if k<6: g_=Y((k+1)/6)-Y(f); [beam(t,'hay',(s*2.15,h_,0),(s*2.15,h_+g_-.12*(k%2==0)+.0,L/6),.04) for h_ in(1.05,.62)]
        t=At((ax+bx)/2,(az+bz)/2,yw,0.); [box(t,'dstone',(s*2.75,(Y(.5+q/L)-3.0)/2-.1,q),(.75,Y(.5+q/L)+3.0,2.2)) for q in np.arange(-L/2+1.4,L/2-1,3.4)]; [box(t,'dark',(s*2.62,-.6,q),(.4,3.2,1.6)) for q in np.arange(-L/2+3.1,L/2-2,3.4)]
        for q in np.arange(-L/2+1.5,L/2-1,2.8): vine(t,(s*3.2,Y(.5+q/L)-.1,q),2.4,rnd.uniform(1.8,3.2),1.57,False)
GARDEN=[(-25,56),(25,58),(-25,-10),(25,-6),(-46,58),(46,78),(-27,22),(26,30),(46,-14),(-46,-24),(24,-26)]
for i_ in range(20): # the floor of the whole town: broad boards, with holes left for what was growing there
    for j_ in range(22):
        x,z=-47.5+i_*5,-32+j_*6; t=At(x,z,0,VY)
        if any(math.hypot(x-a,z-b)<4.4 for a,b in GARDEN) or math.hypot(x,z-36)<1: continue
        s=rnd.uniform(.72,1.); P=np.array([[-2.5,.035,-3],[2.5,.035,-3],[2.5,.035,3],[-2.5,.035,3]],float); P[:,1]+=rnd.uniform(-.008,.008); put('wood',t.go(P),np.tile([0,1.,0],(4,1)),np.stack([P[:,0]+rnd.random()*4,P[:,2]+rnd.random()*4],1),[0,1,2,0,2,3],np.full(4,s))
for a,b in GARDEN: cyl(At(a,b,0),'timber',(0,-.1,0),3.6,3.6,.02,3) if 0 else [beam(At(a,b,0,VY),'timber',(math.sin(k*.785)*3.4,.10,math.cos(k*.785)*3.4),(math.sin(k*.785+.785)*3.4,.10,math.cos(k*.785+.785)*3.4),.22) for k in range(8)]
deck(0,94,0,42,4.4); deck(0,30,0,-33,4.4)
for x0,z0,x1,z1 in((-2,44,-48,46),(2,42,48,42),(-30,46,-31,66),(31,42,32,66),(-30,42,-31,4),(31,40,32,8),(-2,7,-29,2)): deck(x0,z0,x1,z1,2.0)
for x,z in((-4.6,60),(4.6,45),(-4.6,41),(4.6,13),(-4.6,-8),(4.6,-20),(-4.6,-31),(4.6,78),(-31,48),(33,44),(-29,8),(29,9),(6,122),(-6,-66),(5,-86),(-13,-108),(12,-140),(-11,-176),(5,-214),(-5,-246)): lamp_(x,z)
STALLS=[(8.2,36,-1.7),(8.4,29.5,-1.5),(-8.2,39.5,1.6),(-8,20,1.4)]
for n_,(x,z,yw) in enumerate(STALLS): # the covered market
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.6,.1,1.2)); box(t,'timber',(0,.4,.5),(2.5,.75,.06)); [box(t,'timber',(a*1.45,1.3,b*1.0),(.12,2.7,.12)) for a in(1,-1) for b in(1,-1)]; gable(t,2.6,2.1,1.6,1.1,'thatch'); solid(t,0,0,1.3,.65); [cyl(t,rnd.choice(['moss','ochre','hay','red']),(-1.05+i%5*.52,.85,-.25+(i//5)*.45),.20,.16,.16,9) for i in range(10)]; vine(t,(1.9,3.,.9),1.4,1.5,0,False)
# the square: a tree that was here first. The platform was built round it
t=At(0,36,0); pts=[(.0,-.6,0),(.1,2.,.1),(-.2,5.,.0),(.2,8.4,.2),(.1,11.6,0)]; rr_=[1.5,.95,.78,.66,.4]
for (p,q),(a,b) in zip(zip(pts[:-1],pts[1:]),zip(rr_[:-1],rr_[1:])): grid(t,'timber',lambda u,v:[p[0]+(q[0]-p[0])*v+math.sin(u*math.tau)*(a+(b-a)*v)*(1+.10*math.sin(5*u*math.tau)),p[1]+(q[1]-p[1])*v,p[2]+(q[2]-p[2])*v+math.cos(u*math.tau)*(a+(b-a)*v)*(1+.10*math.sin(5*u*math.tau))],16,3)
for k in range(7): a=k*.9; beam(t,'timber',(math.sin(a)*.9,1.6,math.cos(a)*.9),(math.sin(a)*2.0,-.2,math.cos(a)*2.0),.30)
cyl(t,'wood',(0,.36,0),2.5,2.5,.10,18); top(t,0,0,2.4,2.4,lambda a,b:np.where(np.hypot(a,b)<2.4,.46,0)); ring_(0,36,1.6)
for k in range(9): a=k*.7+.2; L=rnd.uniform(3.4,5.6); e=(math.sin(a)*L,rnd.uniform(9.6,12.6),math.cos(a)*L); beam(t,'timber',(0,8.2+.3*(k%3),0),e,.26); vine(t,(e[0],e[1]+.2,e[2]),2.6,rnd.uniform(2.6,4.6),a)
TREETOP=[(math.sin(k*.7+.2)*4.,11.,math.cos(k*.7+.2)*4.) for k in range(9)]
CROSS=[]
for c in CREEK:
    for r in ROADS:
        for (ax,az),(bx,bz) in zip(r[:-1],r[1:]):
            d=[math.hypot((ax+bx)/2-x,(az+bz)/2-z) for x,z in c]; k=int(np.argmin(d))
            if d[k]<3.6 and all(math.hypot(ax-x,az-z)>14 for x,z in CROSS):
                CROSS.append((ax,az)); L=math.hypot(bx-ax,bz-az); u=((bx-ax)/L,(bz-az)/L); mx,mz=(ax+bx)/2,(az+bz)/2; y=max(gh(mx+u[0]*q,mz+u[1]*q) for q in(-4,0,4)); planks(mx-u[0]*4.2,mz-u[1]*4.2,mx+u[0]*4.2,mz+u[1]*4.2,3.4,y,True,.10,.22)
# ------------------------------------------------------------- the four places
x,z,yw=CAMP; t=At(x,z,yw) # the supply camp of the bridge builders: coils of rope as high as a man
for a,b in((-4.6,-2.4),(4.6,-2.8)): q=t.go(np.array([[a,0,b]]))[0]; c_=At(float(q[0]),float(q[2]),yw); [box(c_,'timber',(i*1.8,1.2,j*1.2),(.14,2.6,.14)) for i in(1,-1) for j in(1,-1)]; gable(c_,2.4,2.5,1.9,1.2,'thatch'); [cyl(c_,'hay',(-1.1+k*1.1,-.05,0),.52,.46,rnd.uniform(.7,1.5),12) for k in range(3)]; solid(c_,0,0,1.8,.7)
box(t,'timber',(0,.45,-5.4),(6.4,.9,1.4)); [cyl(t,'timber',(-2.6+k*.9,.9,-5.4),.22,.22,.02,3) for k in range(1)]; [beam(t,'wood',(-3.2,1.0+.3*k,-5.4+.25*(k%2)),(3.2,1.0+.3*k,-5.4+.25*(k%2)),.26) for k in range(3)]; solid(t,0,-5.4,3.2,.8); q=t.go(np.array([[3.4,0,3.4]]))[0]; lamp_(float(q[0]),float(q[2]))
x,z,yw=ARCH; t=At(x,z,yw) # what the forest left of the old waterway
for k,(a,b,w_,h_) in enumerate(((-9,-6,6.4,6.),(-2.4,-6.4,6.4,6.6),(4.4,-6.2,6.4,6.),(10.6,-4.4,5.4,4.4))): ruin(t,a,b,w_,h_,.06*k,k<3)
for k in range(12): rock_(t,(rnd.uniform(-10,11),.2,rnd.uniform(-3,5)),(rnd.uniform(.6,1.6),rnd.uniform(.4,1.),rnd.uniform(.5,1.2)))
x,z,yw=NEST; t=At(x,z,yw) # the nesting tree: a stump as wide as a house
grid(t,'timber',lambda u,v:[math.sin(u*math.tau)*(1.75+.45*(1-v)+1.7*(1-min(1,v*2.6))**2.2)*(1+.11*math.sin(5*u*math.tau)+.05*math.sin(11*u*math.tau)),-2.4+11.4*v+(1.1*math.sin(u*math.tau*2)+.5*math.sin(u*math.tau*5) if v>.93 else 0),-4+math.cos(u*math.tau)*(1.75+.45*(1-v)+1.7*(1-min(1,v*2.6))**2.2)*(1+.11*math.sin(5*u*math.tau)+.05*math.sin(11*u*math.tau))],30,14,two='dark')
for k in range(8): a=k*.785+.3; L_=rnd.uniform(3.6,5.6); beam(t,'timber',(math.sin(a)*1.5,1.5,-4+math.cos(a)*1.5),(math.sin(a)*L_,-.5,-4+math.cos(a)*L_),.62); 
for k in range(5): a=k*1.26+.9; e=(math.sin(a)*3.6,7.+.5*k,-4+math.cos(a)*3.6); beam(t,'timber',(math.sin(a)*1.4,5.8+.5*k,-4+math.cos(a)*1.4),e,.34); vine(t,(e[0],e[1]+.2,e[2]),2.2,rnd.uniform(2.4,4.),a); ring_(*[float(q) for q in t.go(np.array([[0,0,-4]]))[0][[0,2]]],2.7)
for k in range(6): a=k*1.05+.4; q=(math.sin(a)*2.3,1.6+.8*k,-4+math.cos(a)*2.3); cyl(t,'hay',q,.35,.62,.34,10); cyl(t,'linenw',(q[0],q[1]+.30,q[2]),.12,.05,.18,7); k%2 and vine(t,(q[0]*1.1,q[1]+2,q[2]),1.6,2.6,a)
for x,z,yw,W,A in FALL: # the water, a lip of rock above it, and boulders below
    y0=max(gh(x-math.sin(yw)*3.,z-math.cos(yw)*3.),A*.8); t=At(x,z,yw,0.); fall(t,(0,y0+.15,1.6),W*1.1,y0+1.0,1.6); fall(t,(W*.1,y0+.05,2.3),W*.6,y0+1.0,1.5); [box(t,'dstone',(a,y0-.15+rnd.uniform(-.2,.2),rnd.uniform(-.2,.5)),(rnd.uniform(2.2,3.2),rnd.uniform(1.,1.6),4.4),rot('y',rnd.uniform(-.2,.2))) for a in np.arange(-W*.75,W*.76,2.1)]
    for s in(1,-1): [rock_(t,(s*(W*.62+1.2*k),y0*(.12+.22*k),1.8+.4*(k%2)),(2.6,2.8,2.2)) for k in range(4)]; vine(t,(s*W*.72,y0+.3,2.2),3.,min(6.,y0*.6),0,False)
x,z,yw,W,A=FALL[0]; t=At(x,z,yw,1.2); box(t,'dstone',(0,.75,.9),(3.2,1.5,.6)); box(t,'dstone',(0,1.6,.9),(3.6,.25,.9)); solid(t,0,.9,1.7,.4); box(t,'gold',(0,1.0,1.22),(1.3,.8,.06)) # the place behind the water where a tablet belongs
# ------------------------------------------------------------- the Sunken Sanctuary
t=At(0,-319,0,1.2)
for s in(1,-1): box(t,'dstone',(s*14.6,-.6,0),(1.4,2.2,26)); [box(t,'dstone',(s*8.4,-.6,b),(12.2,2.2,1.4)) for b in(12.6,-12.6)]
for k in range(16): box(t,'dstone',(0,-.10,14-k*1.9),(3.9,.34,1.84),rot('y',rnd.uniform(-.02,.02)))
for a in np.arange(0,math.tau,math.tau/18): # pillars round the court, most of them broken
    x,z=math.sin(a)*31,-286+math.cos(a)*31
    if abs(x)<6 or z<-306: continue
    h_=rnd.choice([7.4,7.4,3.2,5.]); c_=At(x,z,a+math.pi); cyl(c_,'dstone',(0,-.3,0),.95,.85,.7,10); cyl(c_,'dstone',(0,.3,0),.66,.56,h_,12,flute=.07); h_>7 and box(c_,'dstone',(0,h_+.5,0),(1.7,.5,1.7)); ring_(x,z,.85); vine(c_,(.5,h_*.95,.3),1.3,h_*.5,rnd.random()*3)
t=At(0,-252,0); ruin(t,0,0,11.,7.6); [ruin(t,s*11.6,-2.4,7.4,5.4,-s*.35,s>0) for s in(1,-1)]
for s in(1,-1): # steps of a pyramid on both sides of the falls
    for k in range(5): box(At(s*32,-338,0,1.2),'dstone',(0,.9+1.8*k,-1.6*k),(17-2.6*k,1.9,9-1.2*k)); 
    solid(At(s*32,-338,0),0,0,8.6,4.6); [vine(At(s*32,-338,0,1.2),(a,1.8*(1+k),4.6-2.2*k),2.6,1.7,0,False) for k in range(4) for a in(-5.+k,0,5.-k)]
W_=At(0,-337.5,0,1.2) # the wheel that lifts the gate, and the gate
for s in(1,-1): box(W_,'dstone',(s*2.6,2.,0),(1.,4.,1.6)); solid(W_,s*2.6,0,.55,.85)
for k in range(16): a=k/16*math.tau; box(W_,'timber',(math.sin(a)*1.75,2.2+math.cos(a)*1.75,0),(.72,.24,.34),rot('z',-a)); 
for k in range(8): a=k/8*math.tau; beam(W_,'timber',(0,2.2,0),(math.sin(a)*2.35,2.2+math.cos(a)*2.35,0),.13)
beam(W_,'iron',(-2.4,2.2,0),(2.4,2.2,0),.24); solid(W_,0,0,1.6,.4); beam(W_,'hay',(1.6,3.2,.1),(5.6,6.4,-3.),.07); beam(W_,'hay',(-1.6,3.2,.1),(-5.6,6.4,-3.),.07)
SLU=[(-9.5,-303.5),(-17.5,-312.),(17.5,-312.),(9.5,-303.5)] # four stones that turn the water
for i,(x,z) in enumerate(SLU): t=At(x,z,0); cyl(t,'dstone',(0,-.3,0),1.1,1.0,.42,12)
for x,z,yw in LOOK: # jungle lookouts: a deck on four high posts, with steps up
    t=At(x,z,yw); [cyl(t,'timber',(a*2.2,-.8,b*2.2),.18,.14,5.4,7) for a in(1,-1) for b in(1,-1)]; box(t,'wood',(0,.32,0),(5.2,.16,5.2)); gable(t,4.2,3.0,3.0,1.7,'thatch'); top(t,0,0,2.6,2.6,lambda a,b:np.full(a.shape,.42)); lamp_(x+3.8*math.sin(yw+.8),z+3.8*math.cos(yw+.8),1.); vine(t,(2.4,4.2,-2.4),1.8,2.6)
RUINS=[(9,-124,1.2,6.4,5.2),(-15,-168,-1.3,6.8,5.6),(12,-196,1.5,7.,6.),(-8.5,-222,-1.5,6.,4.6),(-66,-128,.2,6.4,5.2),(66,-133,.1,6.8,5.6),(-88,56,.3,6.,4.8),(88,46,-.2,6.4,5.2),(-13,134,1.4,6.,4.8)] # the old wall, wherever a tree has left a piece of it standing
for x,z,yw,w_,h_ in RUINS: t=At(x,z,yw); ruin(t,0,0,w_,h_,0,rnd.random()<.6); [rock_(t,(rnd.uniform(-5,5),.15,rnd.uniform(1.4,3.4)*rnd.choice([1,-1])),(rnd.uniform(.5,1.3),rnd.uniform(.4,.8),rnd.uniform(.5,1.))) for _ in range(5)]
t=At(-68,150,2.6); box(t,'dstone',(0,.2,-1.),(5.4,.7,4.)); [box(t,'timber',(s*1.9,1.6,-2.2),(.18,2.6,.18)) for s in(1,-1)]; box(t,'dstone',(0,1.5,-2.6),(1.8,2.4,.5)); cyl(t,'dstone',(0,2.5,-2.6),.62,.62,.6,12); solid(t,0,-2.2,2.4,1.); [cyl(t,'linenw',(-1.6+k*.8,.55,.2),.09,.06,.14,7) for k in range(5)] # a small shrine: somebody still brings it cups
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-300,46),(0,-242,12),(0,-334,30)]+[(x,z,16) for x,z,_ in(CAMP,ARCH,NEST)]+[(FALLS[0]-9,FALLS[1]-6,24)]+[(x,z,8) for x,z,_ in LOOK]+[(x,z,3.2) for x,z,_ in STALLS]+[(x,z,7) for x,z in CROSS]+[(-68,150,11),(2,168,6)]+[(x,z,7) for x,z,_,_,_ in RUINS]+[((a[0]+b[0])/2,(a[1]+b[1])/2,14) for a,b,_,_ in BRIDGE]
i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
for x,z in GARDEN: tree(rnd.choice([1,2,1]),x,z,rnd.uniform(.7,.95),4)
den=fb(13,1060,3)
for _ in range(22000):
    x,z=rnd.uniform(-360,360),rnd.uniform(-490,232); i,j=int(x+OX),int(z+OZ); far=math.hypot(x/298,(z+128)/316)
    if rnd.random()>(den[j,i]-.22)*(2.8 if far>.8 else 2.5) or not ok(x,z,2.2,4.6,.95 if far>.8 else .7) or (max(abs(x)-50,max(z-97,-35-z))<15): continue
    k=rnd.random(); k=0 if k<.36 else 1 if k<.72 else 2; tree(k,x,z,rnd.uniform(.72,1.2) if k==0 else rnd.uniform(.75,1.45),6.0 if k==0 else 3.0)
ROCKS=[]
for _ in range(1500):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ)
    if -.6<H[j,i]<26 and rnd.random()<.24 and ok(x,z,1.5,3.8,1.2) and max(abs(x)-50,max(z-97,-35-z))>4: s=rnd.uniform(.3,1.7); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.25*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,1090,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.70,1.15,sl+(fb(20,1091,3)-.5)*.3); isl=1-ss(-1,.5,np.maximum(np.abs(X)-50,np.maximum(Z-97,-35-Z))); court=1-ss(33,37,np.hypot(X,Z+286)); path=(1-ss(1.6,3.4,ROAD+(n-.5)*2.2)); cob=np.clip(court*(.35+.6*ss(.40,.55,fb(34,1094,3)))+path*ss(.42,.55,fb(22,1096,2))*.95*(1-isl),0,1).astype(np.float32); mud=np.clip(ss(.35,-.4,H)*.8+path*.9+isl*(.30+.5*n),0,1)*(1-cob)
left=np.clip(1-rock-cob-mud,0,1); leafy=ss(.36,.56,fb(28,1095,3)); W=np.stack([left*(.35+.65*leafy),rock*(1-cob)*(1-mud),cob,mud],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
v=fb(9,1093,4); base_=np.stack([.42+.12*v,.47+.12*v,.32+.08*v],2)*(.74+.32*n[:,:,None]); m_=mud[:,:,None]; tint=base_*(1-m_)+np.array([.46,.40,.30])*m_*(.85+.25*n[:,:,None]); c_=cob[:,:,None]*.6; tint=tint*(1-c_)+np.array([.50,.54,.44])*c_
dep=np.clip((-.55-H)/1.2,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.0,0,1))*(1-rock)*(H>-1.2)*(1-.75*court)
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-4 if 5<c<20 else 1.5)**2]=0
clear[(np.abs(X)<3.2)&(Z>-34)&(Z<98)]=0
shore=np.exp(-((H+.50)/.45)**2); CNT=1300000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); keep=(R.random(CNT)<clear[j,i]*np.clip(.46*(H[j,i]>-.3)*(.40+.60*leafy[j,i])*(1-.6*mud[j,i])*(1-.88*isl[j,i])+.85*shore[j,i]*ss(.40,.58,fb(40,1097,2)[j,i]),0,1))&(H[j,i]<22); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); wet=H[j,i]<-.05; kd=np.where(wet,np.where(u<.8,6,0),np.where(u<.34,0,np.where(u<.39,1,np.where(u<.86,4,np.where(u<.96,3,2))))); S=np.where(kd==6,R.uniform(.8,1.3,m),np.where(kd==1,R.uniform(.6,1.15,m),R.uniform(.42,.80,m))); br=R.uniform(.74,.98,m); warm=np.clip(.10+R.uniform(-.1,.2,m),0,1); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'spots':g3([CAMP,FALLS,ARCH,NEST]),'looks':g3(LOOK),'falls':[[x+GX,z,yw,W,A] for x,z,yw,W,A in FALL],'sluices':[[x+GX,z] for x,z in SLU],'bridges':[[a[0]+GX,a[1],b[0]+GX,b[1]] for a,b,_,_ in BRIDGE],'cross':[[round(x+GX,1),round(z,1)] for x,z in CROSS],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::3]],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'jungle.json','w'),separators=(',',':'))
v=lambda x,z:round(gh(x,z),2); print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); print('street',v(0,36),'moat',v(56,0),'bridges',[v((a[0]+b[0])/2,(a[1]+b[1])/2) for a,b,_,_ in BRIDGE],'basin',v(8,-319),'way',v(0,-319),'wheel',v(0,-337),'behind',v(158+math.sin(-2.2)*2.2,-158+math.cos(-2.2)*2.2),'pond',v(158+math.sin(-2.2)*13,-158+math.cos(-2.2)*13),'spots',[v(x,z) for x,z,_ in(CAMP,FALLS,ARCH,NEST)],'looks',[v(x,z) for x,z,_ in LOOK],'cross',len(CROSS))
from collections import Counter
c=Counter(); [c.update({q['mat']:q['I'][1]//3}) for q in L]; print(c)
