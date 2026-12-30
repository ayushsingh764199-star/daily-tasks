"""The Luminous Mushroom Grove: soft hills, small streams, Glowfen with its round huts under mushroom roofs, the glass kiln, the fox's refuge, the moth hollow and the Sporepool.
Written to /home/claude/graw. Tools come from valley.py, caldera.py and underworld.py. It lies at x - 18000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=open(HERE+'/valley.py').read(); CSRC=open(HERE+'/caldera.py').read(); USRC=open(HERE+'/underworld.py').read()
exec(SRC[:SRC.index('STREAM=curve')]); GX=-18000; OUT='/home/claude/graw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(83); rnd=random.Random(83)
BZ=-58
STREAM=curve([(-345,-34),(-240,-60),(-160,-34),(-84,-62),(0,BZ),(86,-64),(158,-40),(240,-66),(345,-46)])
CREEK=[curve([(-60,-60),(-74,-100),(-60,-140),(-84,-176),(-100,-206)]),curve([(120,-54),(124,-90),(150,-120),(144,-170),(176,-214),(230,-250)]),curve([(86,-64),(70,-20),(92,24),(96,84),(96,130)]),curve([(-160,-34),(-150,10),(-112,40),(-108,14)])]
LAKES=[(-108,14,19,1.7),(118,-22,17,1.8),(-100,-206,18,1.6),(96,130,14,1.5),(0,-306,15,1.0)]
ROADS=[curve([(0,196),(6,150),(-5,112),(0,84),(0,30),(0,BZ),(0,-84),(8,-112),(-6,-150),(6,-196),(0,-236),(0,-262),(0,-284)]),
 curve([(8,-112),(-36,-104),(-84,-112),(-124,-110)]),curve([(-6,-150),(44,-140),(108,-130)]),curve([(34,40),(76,54),(120,60),(150,62)]),curve([(-34,44),(-84,70),(-136,88),(-164,90)]),
 curve([(150,62),(184,30),(206,-6)]),curve([(-124,-110),(-160,-140),(-172,-184)]),curve([(108,-130),(168,-134),(200,-128)]),curve([(6,-196),(-40,-214),(-62,-232)]),curve([(6,-196),(56,-204),(88,-224)]),curve([(-84,70),(-80,110),(-66,146)])]
CAT=(0,-300); KILN=(154,64,-1.6); LAB=(-130,-112,1.2); HOLLOW=(114,-132,-1.1); DEN=(-170,92,1.9); LOOK=[(212,-12,-2.),(206,-130,-1.4),(-176,-192,.9)]; STONES=[(-66+(k-5)*2.1,158.4-((k-5)/5)**2*3.4) for k in range(11)]; TWELVE=(7.6,-344.6); GIANT=[(-26,-292,3.1),(27,-296,3.0),(-19,-326,3.3),(20,-328,2.8),(0,-342,3.6),(-32,-314,2.4),(34,-318,2.5)]; NURSE=[(math.sin(a)*21.,-306+math.cos(a)*21.) for a in np.linspace(1.15,5.13,11)]
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def terrain():
    e=np.hypot(X/298,(Z+128)/316)+(fb(5,840)-.5)*.32; b=fb(7,803,4); h=1.2+(b-.42)*10+(fb(26,809,3)-.5)*2.2; r2=1-np.abs(fb(12,831,4)*2-1)
    h+=ss(.78,.95,r2)*7*ss(50,96,np.hypot(X,Z-34))*ss(50,90,np.hypot(X,Z+300)); h+=ss(.84,1.16,e)*(18+34*fb(9,821,4))
    for x,z,r,A in((212,-12,28,13),(206,-130,28,12),(-176,-192,28,13),(-122,-272,34,10),(116,-272,36,11)): h+=A*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r))
    h=np.maximum(h,.7+.25*b)
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,34,64,28,1.0); flat(0,186,12,20,1.3); flat(*CAT,44,22,1.2); flat(0,-240,10,14,1.3)
    for x,z,_ in(KILN,LAB,HOLLOW,DEN): flat(x,z,14,14,min(4.5,max(1.2,gy(h,x,z))))
    flat(-66,153,13,12,1.6)
    for x,z,_ in LOOK: flat(x,z,6,8,gy(h,x,z))
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),7); w=(1-ss(3.5,11,road))*ss(58,92,np.hypot(X,Z-34)); h=h*(1-w)+np.clip(hb,1.,14)*w
    s=seg(STREAM); n=(fb(30,877,2)-.5)*3.; bank=1-ss(6,20,s+n); h=h*(1-bank)+np.minimum(h,.7)*bank; k=1-ss(3.0,7.,s+n); h=h*(1-k)+(-1.9)*k
    for c in CREEK: q=seg(c)+n*.5; bank=1-ss(2.4,11,q); h=h*(1-bank)+np.minimum(h,.6)*bank; k=(1-ss(.9,2.6,q))*np.where(road<5,ss(1.5,4.5,road),1); h=h*(1-k)+(-.95)*k; s=np.minimum(s,q+3)
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,Z-z)+n*(1.3 if z>-300 else .3); bank=1-ss(r+2,r+13,q); h=h*(1-bank)+np.minimum(h,.6 if z>-300 else 1.2)*bank; k=1-ss(r*.7,r+1.6,q); h=h*(1-k)+(-d)*k
    w=1-ss(3.2,4.6,np.hypot(X,Z+306)); h=h*(1-w)+.7*w # the little island in the Sporepool
    w=1-ss(1.3,2.4,np.where((Z<-280)&(Z>-306),np.abs(X),99)); h=h*(1-w)+np.maximum(h,.62)*w # and the way over to it
    nk=(np.abs(X)<2.6)&(np.abs(Z-BZ)<11); h=np.where(nk,.55+.75*np.cos(np.clip((Z-BZ)/10.5,-1,1)*math.pi/2),h)
    return h,road,s
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'slab':.5,'stem':.5,'cap_v':1,'cap_t':1,'cap_r':1,'cap_g':1,'reed':.62})
i=USRC.index('def beam('); exec(USRC[i:USRC.index('def headframe(')])
def cap(t,mat,c,r,h,seg=20,tilt=0.,turn=0.,bell=0.,under=True): # one mushroom cap; the UVs are explained in mat/mushroom.gdshader
    Rm=rot('y',turn)@rot('x',tilt); T=[(0,h,0)]+[(r*math.sin(v*math.pi/2)**(.92+.5*bell),h*(math.cos(v*math.pi/2)**(.85-.3*bell))-.10*h*v**6,v) for v in((.18,.38,.58,.76,.90,1.) if seg>10 else (.35,.7,1.))]
    for part,sg in((T,1),([(r,-.10*h,1.02),(r*.90,.02*h,1.2),(r*.5,.16*h,1.6),(r*.10,.20*h,2.)] if seg>10 else [(r,-.10*h,1.02),(r*.5,.14*h,1.6),(r*.10,.18*h,2.)],-1)):
        if sg<0 and not under: continue
        P=np.array([[[math.sin(j/seg*math.tau)*q*(1+.03*math.sin(3*j/seg*math.tau)),y,math.cos(j/seg*math.tau)*q*(1+.03*math.cos(2*j/seg*math.tau))] for j in range(seg+1)] for q,y,v in part]); U=np.array([[[j/seg,v] for j in range(seg+1)] for q,y,v in part])
        du=np.concatenate([P[:,1:]-P[:,:-1],(P[:,1:]-P[:,:-1])[:,:1]],1); dv=np.gradient(P,axis=0); n=np.cross(dv,du); n[0]=n[0]*0+[0,1,0] if sg>0 else n[0]; n/=np.linalg.norm(n,axis=2,keepdims=True)+1e-9
        if (n[1:,:,1].mean()>0)!=(sg>0): n[1 if sg>0 else 0:]*=-1
        I=[]
        for a in range(len(part)-1):
            for j in range(seg): x=a*(seg+1)+j; q=[x,x+1,x+seg+1,x+1,x+seg+2,x+seg+1]; I+=q if sg>0 else [q[0],q[2],q[1],q[3],q[5],q[4]]
        # which way round is the outside? measured, not guessed
        F=P.reshape(-1,3); m=len(I)//6*3; g=np.cross(F[I[m+1]]-F[I[m]],F[I[m+2]]-F[I[m]]); 
        if np.dot(g,n.reshape(-1,3)[I[m]])>0: I=[I[k] for q in range(0,len(I),3) for k in(q,q+2,q+1)]
        A=np.array([[.72+.28*min(1,v) if v<=1.001 else .9-.35*(v-1)]*(seg+1) for q,y,v in part]).reshape(-1); put(mat,t.go(F@Rm.T+np.array(c)),t.dr(n.reshape(-1,3)@Rm.T),U.reshape(-1,2),I,A)
CAPS=['cap_v','cap_t','cap_v','cap_r','cap_t']
def shroom(x,z,H_,r,h=None,mat=None,q=None,seg=20,bend=0.,solid_=True,y=None,bell=0.):
    t=At(x,z,rnd.random()*6.28,y); q=q or H_*.05+.05; h=h or r*.55; n=5; c=np.array([0,-.3,0.]); pts=[(bend*(k/n)**2,-.4+(H_+.4)*k/n) for k in range(n+1)]
    for (b0,y0),(b1,y1),r0,r1 in zip(pts[:-1],pts[1:],[1.7,1.2,1.,.9,.85],[1.2,1.,.9,.85,.95]): L=y1-y0; grid(t,'stem',lambda u,v:[b0+(b1-b0)*v+math.sin(u*math.tau)*q*(r0+(r1-r0)*v),y0+L*v,math.cos(u*math.tau)*q*(r0+(r1-r0)*v)],max(6,seg//2),1)
    cap(t,mat or rnd.choice(CAPS),(bend,H_-.18*h,0),r,h,seg,rnd.uniform(.02,.09),rnd.random()*6.28,bell); solid_ and ring_(x,z,q*1.4); return t
def patch(x,z,n=5,s=1.,mat=None): # a small family by the way
    m=mat or rnd.choice(CAPS)
    for i in range(n): a=i/n*math.tau+rnd.random(); d=0 if i==0 else rnd.uniform(.3,.8)*s; k=(1. if i==0 else rnd.uniform(.35,.75))*s; shroom(x+math.sin(a)*d,z+math.cos(a)*d,.75*k,.42*k,None,m,.05*k+.01,10,.06*k,False)
def lamp_(x,z,s=1.,mat='cap_t'): # a lantern of phosphor glass on a bent root
    t=At(x,z,rnd.random()*6.28); cyl(t,'timber',(0,-.4,0),.10*s,.06*s,.4+2.5*s,7); beam(t,'timber',(0,2.4*s,0),(0,2.72*s,.55*s),.07*s); box(t,'iron',(0,2.5*s,.55*s),(.02,.34*s,.02)); cyl(t,'lit',(0,1.98*s,.55*s),.13*s,.15*s,.34*s,8); cap(t,mat,(0,2.30*s,.55*s),.30*s,.20*s,10); cyl(t,'iron',(0,1.92*s,.55*s),.15*s,.15*s,.06*s,8); ring_(x,z,.2*s); q=t.go(np.array([[0,2.1*s,.55*s]]))[0]; PLACES.append(['lamp',q[0]+GX,2.2*s,q[2]])
def hut(x,z,yaw,w,d,fl=1,kind='home',mat=None): # a round wall of stone and timber, grown round a stem, with the cap for a roof
    t=At(x,z,yaw); F=.42; hw,hd=w/2,d/2; m=mat or rnd.choice(CAPS); el=lambda a,k=1.:(math.sin(a)*hw*k,math.cos(a)*hd*k); W1=F+1.0; TOPY=F+2.65*fl
    ring=lambda mt,k,y0,y1,k1=None,n=22: grid(t,mt,lambda u,v:[el(u*math.tau,k+((k1 or k)-k)*v)[0],y0+(y1-y0)*v,el(u*math.tau,k+((k1 or k)-k)*v)[1]],n,1)
    ring('dstone',1.05,-.6,W1,1.02); ring('plaster',.985,W1,TOPY); cyl(t,'wood',(0,F-.55,0),min(hw,hd)*.99,min(hw,hd)*.99,.55,20) if abs(hw-hd)<.4 else box(t,'wood',(0,F-.3,0),(w*.72,.6,d*.72))
    grid(t,'dstone',lambda u,v:[el(u*math.tau,.95+.11*v)[0],W1,el(u*math.tau,.95+.11*v)[1]],22,1,flip=True)
    n=12
    for i in range(n): # curved posts, and windows between them
        a=(i+.5)/n*math.tau; p=el(a); rr=rot('y',math.atan2(p[0]/hw**2,p[1]/hd**2)); box(t,'timber',(p[0]*1.0,(W1+TOPY)/2,p[1]*1.0),(.17,TOPY-W1,.20),rr)
        a=i/n*math.tau
        if i==0: continue
        p=el(a); rr=rot('y',math.atan2(p[0]/hw**2,p[1]/hd**2))
        for f_ in range(fl):
            if (i+f_)%2==0 or rnd.random()<.35: box(t,'lit',(p[0],W1+.75+f_*2.65,p[1]),(.66,.74,.10),rr); [box(t,'timber',tuple(np.array([p[0],W1+.75+f_*2.65,p[1]])+rr@np.array(q)),s,rr) for q,s in(((0,.42,.04),(.90,.10,.14)),((0,-.42,.05),(.96,.10,.20)),((.38,0,.04),(.09,.84,.14)),((-.38,0,.04),(.09,.84,.14)),((0,0,.06),(.05,.8,.05)))]
    for f_ in range(1,fl+1): ring('timber',1.035,F+2.65*f_-.16,F+2.65*f_+.06)
    # a porch with a small cap of its own, and the door
    box(t,'dstone',(0,F-.28,hd+.75),(2.4,.56,1.9)); box(t,'dstone',(0,.10,hd+1.95),(1.8,.24,.6)); box(t,'timber',(0,F+1.12,hd-.02),(1.72,2.4,.34)); box(t,'dark',(0,F+1.05,hd+.16),(1.24,2.1,.06)); [box(t,'timber',(s*.98,F+1.2,hd+1.35),(.14,2.4,.14)) for s in(1,-1)]; cap(t,m,(0,F+2.42,hd+.72),1.62,.62,14,.05)
    solid(t,0,0,hw*.99,hd*.72); solid(t,0,0,hw*.72,hd*.99); top(t,0,hd+.75,1.2,.95,lambda a,b:np.full(a.shape,F))
    R_=max(hw,hd)+1.55; hh=1.7+R_*.36; cap(t,m,(0,TOPY+.10,0),R_,hh,28,rnd.uniform(.0,.05),rnd.random()*6); cyl(t,'stem',(0,TOPY-.2,0),min(hw,hd)*.6,.5,hh*.3,12)
    top(t,0,0,R_,R_,lambda lx,lz:np.where(np.hypot(lx,lz)<R_*.96,TOPY+hh*np.sqrt(np.clip(1-(np.hypot(lx,lz)/R_)**2,0,1)),0))
    f=np.array([math.sin(yaw),0,math.cos(yaw)]); p=np.array([x,0,z])+f*(hd+.24); DOORS.append([round(p[0]+GX,3),round(t.y+F,3),round(p[2],3),round(yaw,4)]); q=p+f*.80; PLACES.append([kind,q[0]+GX,0.,q[2],yaw])
    s=rnd.choice([1,-1]); lx=s*.98; box(t,'iron',(lx,F+2.0,hd+1.52),(.03,.3,.03)); cyl(t,'lit',(lx,F+1.55,hd+1.52),.10,.12,.30,8)
    for _ in range(3): a=rnd.uniform(1.0,5.2); p=t.go(np.array([[math.sin(a)*(hw+.5),0,math.cos(a)*(hd+.5)]]))[0]; k=rnd.uniform(.7,1.5); shroom(p[0],p[2],.9*k,.5*k,None,rnd.choice(CAPS),.07*k,10,.1,False)
    if kind in('home','inn10') and rnd.random()<.6: a=t.go(np.array([[hw*.5,TOPY+hh*.95,-hd*.4]]))[0]; cyl(t,'iron',(hw*.5,TOPY+hh*.5,-hd*.4),.14,.13,hh*.55,8); PLACES.append(['smoke',a[0]+GX,a[1]+.5,a[2]])
    return t
def planks(x0,z0,x1,z1,w=2.4,y=None,rail=True,lift=.10,arch=0.):
    L=math.hypot(x1-x0,z1-z0); yw=math.atan2(x1-x0,z1-z0); n=max(1,int(L/.5))
    for k in range(n):
        f=(k+.5)/n; x,z=x0+(x1-x0)*f,z0+(z1-z0)*f; g=(gh(x,z) if y is None else y)+arch*math.sin(f*math.pi); t=At(x,z,yw+rnd.uniform(-.02,.02),g); box(t,rnd.choice(['wood','wood','timber']),(rnd.uniform(-.05,.05),lift-.03,0),(w+rnd.uniform(-.15,.15),.08,.44),ao=rnd.uniform(.78,1.))
        if k%4==0:
            for s in(1,-1):
                cyl(t,'timber',(s*(w/2+.02),-1.8,0),.10,.08,1.8+(1.05 if rail else .3),7)
                if rail and k+4<n: g2=arch*(math.sin((k+4.5)/n*math.pi)-math.sin(f*math.pi)); beam(t,'timber',(s*(w/2+.02),.95,0),(s*(w/2+.02),.95+g2,2.0),.07)
# ------------------------------------------------------------- Glowfen
HOUSES=[(-14,66,math.pi/2,7.6,6.8),(14,68,-math.pi/2,7.4,6.6),(-14,52,math.pi/2,7.2,6.4),(15.5,50,-math.pi/2,9.4,8.2,2,'herblab','cap_t'),(-16.5,29,math.pi/2,11,9.4,2,'inn10','cap_v'),(-14,10,math.pi/2,7.4,6.6),(14.5,21,-math.pi/2,7.4,6.4),(14.5,3,-math.pi/2,8.4,7.2,1,'lampshop','cap_r'),(-14,-9,math.pi/2,7.2,6.4),(-14,-26,math.pi/2,7.2,6.4),(14,-16,-math.pi/2,7.4,6.6),
 (-38,63,1.75,7.4,6.6),(-41,48,1.6,7.2,6.4),(-41,17,1.5,7.4,6.6),(-38,1,1.2,7.2,6.4),(38,65,-1.8,7.4,6.6),(41,50,-1.65,7.2,6.4),(41,18,-1.5,7.6,6.8),(0,86,math.pi,8.6,7.4,2),(-25,85,2.7,7.2,6.4),(25,86,-2.75,7.4,6.6),(41,33,-1.57,7.2,6.4),(-41,32,1.57,7.2,6.4),(36,-2,-1.2,7.2,6.4)]
for q in HOUSES: hut(*q[:5],*(q[5:]))
for x,z in((-4.6,58),(4.6,43),(-4.8,41),(4.6,13),(-4.6,-6),(4.6,-20),(-4.6,-32),(4.8,74),(-30,41),(30,41),(-28,8),(28,-12),(4.6,104),(-4.6,-47),(4.6,-70),(-5,-94),(13,-118),(-11,-150),(10,-186),(-5,-220),(5,-246)): lamp_(x,z,1.05,rnd.choice(['cap_t','cap_v']))
STALLS=[(7.2,35,-1.9),(7.6,29,-1.3),(-7.2,38.5,1.5),(-7.2,20,1.2)]
for n_,(x,z,yw) in enumerate(STALLS):
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.4,.1,1.1)); box(t,'timber',(0,.4,.45),(2.3,.75,.06)); cyl(t,'stem',(0,0,-.9),.16,.12,2.6,9); cap(t,CAPS[n_],(0,2.45,-.3),1.9,.8,20,-.12); solid(t,0,0,1.2,.6)
    for i in range(10): bx=(-1.+i%5*.5,.86,-.25+(i//5)*.42); (cyl(t,'lit',bx,.09,.10,.24,8),cyl(t,'iron',(bx[0],1.10,bx[2]),.10,.03,.08,8)) if n_%2 else cap(t,CAPS[i%5],(bx[0],.98,bx[2]),.17,.12,10)
# the square: the oldest mushroom of the town, with a bench round its stem
shroom(0,36,6.4,4.2,1.9,'cap_t',.62,30,.0); t=At(0,36,0); cyl(t,'wood',(0,.36,0),1.75,1.75,.10,16); cyl(t,'dstone',(0,-.1,0),1.45,1.4,.48,16); ring_(0,36,1.75); top(t,0,0,1.7,1.7,lambda a,b:np.where(np.hypot(a,b)<1.7,.46,0)); [patch(math.sin(a)*3.0,36+math.cos(a)*3.0,3,.7) for a in(.9,2.5,4.0,5.5)]; PLACES.append(['lamp',GX+.9,3.4,36+2.6])
for z in(106,-40): # two leaning stems that meet over the road
    for s in(1,-1): x=s*5.6; t=At(x,z,0); [beam(t,'stem',(-s*(k/6)**2*4.6,k*1.05-.3,0),(-s*((k+1)/6)**2*4.6,(k+1)*1.05-.3,0),.62-.05*k) for k in range(6)]; cap(t,['cap_v','cap_t'][s>0],(-s*4.7,6.0,0),2.5,1.2,20,.10*s,1.57); ring_(x,z,.6)
planks(0,-46.5,0,-69.5,4.6,None,True,.16) # the bridge
for a,b in(((-66,-100),(-80,-100)),):
    pass
CROSS=[]
for c in CREEK: # little bridges, wherever a road meets a creek
    for r in ROADS:
        for (ax,az),(bx,bz) in zip(r[:-1],r[1:]):
            d=[math.hypot((ax+bx)/2-x,(az+bz)/2-z) for x,z in c]; k=int(np.argmin(d))
            if d[k]<3.6 and all(math.hypot(ax-x,az-z)>14 for x,z in CROSS):
                CROSS.append((ax,az)); L=math.hypot(bx-ax,bz-az); u=((bx-ax)/L,(bz-az)/L); mx,mz=(ax+bx)/2,(az+bz)/2; y=max(gh(mx+u[0]*q,mz+u[1]*q) for q in(-4,0,4)); planks(mx-u[0]*4.2,mz-u[1]*4.2,mx+u[0]*4.2,mz+u[1]*4.2,3.4,y,True,.10,.22)
# ------------------------------------------------------------- the four places of the grove
def rock_(t,c,s,mat='dstone'): box(t,mat,c,s,rot('y',rnd.random()*3)@rot('x',rnd.uniform(-.3,.3)))
x,z,yw=KILN; t=At(x,z,yw) # the old glass kiln: a cold brick beehive and broken shelves of glass
grid(t,'stone',lambda u,v:[math.sin(u*math.tau)*3.1*math.cos(v*1.35),-.2+4.6*math.sin(v*1.45),-2+math.cos(u*math.tau)*3.1*math.cos(v*1.35)],20,8); cyl(t,'stone',(0,3.9,-2),.8,.6,2.4,10); box(t,'dark',(0,.95,1.0),(1.5,1.9,.35)); box(t,'dstone',(0,2.0,1.05),(2.2,.34,.6)); solid(t,0,-2,3.0,3.0)
for s in(1,-1): box(t,'timber',(s*5.2,.9,.5),(2.6,.10,.7)); box(t,'timber',(s*5.2,1.6,.5),(2.6,.10,.7)); [box(t,'timber',(s*5.2+a*1.25,1.0,.5),(.10,2.2,.7)) for a in(1,-1)]; [cyl(t,'lit',(s*5.2-1+k*.5,.95+.7*(k%2),.5),.12,.09,.26,8) for k in range(5) if rnd.random()<.75]; solid(t,s*5.2,.5,1.35,.4)
for k in range(8): q=t.go(np.array([[rnd.uniform(-6,6),0,rnd.uniform(3,7)]]))[0]; patch(q[0],q[2],4,.9)
x,z,yw=LAB; t=At(x,z,yw) # Myra's garden of samples: rows of beds with stakes, and one glass house
for r_ in range(3):
    for c_ in range(3):
        a,b=(c_-1)*3.6,-3+r_*3.0
        if r_==0 and c_==1: continue
        box(t,'timber',(a,.16,b),(2.8,.36,1.5)); box(t,'dark',(a,.35,b),(2.6,.04,1.3)); [cap(t,CAPS[(r_+c_)%5],(a-1+k*.5,.72+.1*(k%2),b+.3*(-1)**k),.26,.17,10) or cyl(t,'stem',(a-1+k*.5,.34,b+.3*(-1)**k),.05,.04,.42+.1*(k%2),6) for k in range(5)]; solid(t,a,b,1.4,.75)
for a in(1,-1): box(t,'timber',(a*1.5,1.2,-4.4),(.12,2.4,.12)); box(t,'timber',(a*1.5,1.2,-2.0),(.12,2.4,.12))
cap(t,'cap_t',(0,2.5,-3.2),2.6,1.0,20); box(t,'wood',(0,.85,-3.2),(2.2,.1,.9)); solid(t,0,-3.2,1.1,.5); [cyl(t,'lit',(-.8+k*.4,.90,-3.2),.08,.06,.26,8) for k in range(5)]
x,z,yw=HOLLOW # the moth hollow: tall bells in a ring
for k in range(9): a=k/9*math.tau+.2; r=rnd.uniform(10.5,13); abs(a-yw%math.tau)>.5 and shroom(x+math.sin(a)*r,z+math.cos(a)*r,rnd.uniform(6,10),rnd.uniform(1.3,2.0),2.4,['cap_r','cap_v'][k%2],.24,16,rnd.uniform(-.8,.8),True,None,1.)
x,z,yw=DEN; t=At(x,z,yw) # the fox's refuge: a fallen stem you could sleep in
grid(t,'stem',lambda u,v:[(v-.5)*7.5,.95+math.sin(u*math.tau)*1.25,-2.5+math.cos(u*math.tau)*1.25],14,5,two='dark'); cap(t,'cap_t',(5.2,1.6,-2.5),2.9,1.5,24,1.25,1.4); solid(t,0,-2.5,3.8,1.2); top(t,0,-2.5,3.7,1.0,lambda a,b:.95+1.25*np.sqrt(np.clip(1-((b+2.5)/1.25)**2,0,1))); [rock_(t,(math.sin(a)*4.6,.2,1+math.cos(a)*3.2),(.9,.7,.8)) for a in(1.2,2.4,4.6,5.4)]
# ------------------------------------------------------------- the Sporepool: seven giants round a glowing water, and eleven small beds
for x,z,k in GIANT: shroom(x,z,6.0*k,3.5*k,1.55*k,rnd.choice(['cap_t','cap_v','cap_t','cap_r']),.30*k,32,rnd.uniform(-1.4,1.4))
for i,(x,z) in enumerate(NURSE): # a mattress of moss under a cap, one for each of them
    a=math.atan2(-x,-306-z); t=At(x,z,a); box(t,'timber',(0,.16,0),(1.15,.30,1.9)); grid(t,'moss',lambda u,v:[(u-.5)*1.1,.32+.10*math.sin(u*math.pi)*math.sin(v*math.pi),(v-.5)*1.85],6,6,flip=True,two=None); grid(t,'moss',lambda u,v:[(u-.5)*1.1,.32+.10*math.sin(u*math.pi)*math.sin(v*math.pi),(v-.5)*1.85],6,6); cyl(t,'stem',(0,-.1,-1.25),.12,.08,1.9,8); cap(t,CAPS[i%5],(0,1.72,-.75),.95,.5,14,-.18); solid(t,0,-.1,.6,1.05)
for i,(x,z) in enumerate(STONES): t=At(x,z,math.pi+(i-5)*.07); box(t,'dstone',(0,.42,0),(.62,.95,.16),rot('x',rnd.uniform(-.06,.06))); cyl(t,'dstone',(0,.86,-.08),.31,.31,.16,14) if 0 else box(t,'dstone',(0,.92,0),(.44,.16,.16)); solid(t,0,0,.34,.14); patch(x+.45,z-.5,3,.35,'cap_t')
x,z=TWELVE; t=At(x,z,-2.2); box(t,'timber',(0,.16,0),(1.15,.30,2.3)); [grid(t,'moss',lambda u,v:[(u-.5)*1.1,.34-.05*math.sin(u*math.pi)*math.sin(v*math.pi),(v-.5)*2.2],6,6,flip=f) for f in(False,True)]; solid(t,0,0,.6,1.2)
t=At(0,-306,0); cyl(t,'dstone',(0,-.2,0),.62,.5,.9,12); cyl(t,'dark',(0,.68,0),.42,.42,.04,12); ring_(0,-306,.6) # the pot that he cooks in
for s in(1,-1): [patch(s*(2.6+.5*(k%2)),-286-k*3.2,4,.9,'cap_t') for k in range(4)]
for x,z,yw in LOOK: # lookouts: a deck round a tall stem
    shroom(x,z,8.6,3.6,1.6,'cap_v',.42,24,.0); t=At(x,z,yw); cyl(t,'wood',(0,.34,0),2.7,2.7,.14,14); cyl(t,'dstone',(0,-.8,0),1.6,1.4,1.2,12); [cyl(t,'timber',(math.sin(a)*2.55,.3,math.cos(a)*2.55),.07,.07,1.1,7) for a in np.arange(9)/9*math.tau+.5]; top(t,0,0,2.7,2.7,lambda a,b:np.where(np.hypot(a,b)<2.7,.48,0)); lamp_(x+4.4*math.sin(yw+.8),z+4.4*math.cos(yw+.8))
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-300,46),(0,-242,12)]+[(x,z,16) for x,z,_ in(KILN,LAB,HOLLOW,DEN)]+[(x,z,8) for x,z,_ in LOOK]+[(x,z,3.2) for x,z,_ in STALLS]+[(0,BZ,14)]+[(x,z,7) for x,z in CROSS]+[(-66,153,15),(2,168,6)]
i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
for x,z in((-24,38),(24,33),(-25,-6),(25,8),(-27,70),(27,72),(-26,22),(24,-24),(-30,-20)): tree(rnd.choice([1,2]),x,z,rnd.uniform(.6,.85),4)
den=fb(13,860,3); hue=fb(6,861,2)
for _ in range(11000):
    x,z=rnd.uniform(-360,360),rnd.uniform(-490,232); i,j=int(x+OX),int(z+OZ); far=math.hypot(x/298,(z+128)/316)
    if rnd.random()>(den[j,i]-.28)*(2.6 if far>.8 else 1.5) or not ok(x,z,2.4,4.6,.95 if far>.8 else .6): continue
    k=rnd.random(); k=0 if k<.46 else 1 if k<.76 else 2; tree(k,x,z,rnd.uniform(.75,1.35) if k else rnd.uniform(.7,1.5),6.2 if k==0 else 5.0)
for r in ROADS: # and the small ones that show the way
    for n_,(x,z) in enumerate(r[::3]):
        for s in(1,-1):
            a=x+s*rnd.uniform(3.4,5.2); b=z+rnd.uniform(-2,2); i,j=int(a+OX),int(b+OZ)
            if 0<i<767 and 0<j<767 and ROAD[j,i]>3. and H[j,i]>.2 and rnd.random()<.8 and all(math.hypot(a-p,b-q)>c-2 for p,q,c in KEEP[:len(HOUSES)]): patch(a,b,rnd.choice([3,4,5]),rnd.uniform(.6,1.2))
ROCKS=[]
for _ in range(1500):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ)
    if -.6<H[j,i]<26 and rnd.random()<.22 and ok(x,z,1.5,3.8,1.2): s=rnd.uniform(.3,1.6); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.25*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,890,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.62,1.05,sl+(fb(20,891,3)-.5)*.3); vil=1-ss(0,5,np.maximum(np.abs(X)-3.2,np.maximum(Z-92,-34-Z))); cob=np.clip(vil*.9+(1-ss(6,8,np.hypot(X,Z-36)))*.9,0,1).astype(np.float32); mud=np.clip(ss(.35,-.4,H)*.8+(1-ss(1.6,3.8,ROAD+(n-.5)*2.4))*.95,0,1)*(1-cob)
left=np.clip(1-rock-cob-mud,0,1); leafy=ss(.38,.58,fb(28,895,3)); W=np.stack([left*(.45+.55*leafy),rock*(1-cob)*(1-mud),cob,mud],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
v=fb(9,893,4); base_=np.stack([.44+.10*v,.52+.10*v,.62+.10*v],2)*(.80+.30*n[:,:,None]); q=ss(.45,.66,hue)[:,:,None]; base_=base_*(1-q*.5)+np.array([.60,.46,.72])*q*.5; m_=mud[:,:,None]; tint=base_*(1-m_)+np.array([.50,.44,.48])*m_*(.85+.25*n[:,:,None])
dep=np.clip((-.55-H)/1.2,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.2,0,1))*(1-rock)*(H>-1.2)*(1-cob)
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-4 if c>5 else 1.5)**2]=0
clear[np.hypot(X,Z+306)<18]=0
shore=np.exp(-((H+.50)/.45)**2); CNT=1100000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); keep=(R.random(CNT)<clear[j,i]*np.clip(.38*(H[j,i]>-.3)*(.35+.65*leafy[j,i])*(1-.6*mud[j,i])+.8*shore[j,i]*ss(.42,.60,fb(40,897,2)[j,i]),0,1))&(H[j,i]<22); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); wet=H[j,i]<-.05; kd=np.where(wet,np.where(u<.8,6,0),np.where(u<.42,0,np.where(u<.72,4,np.where(u<.84,1,np.where(u<.95,3,2))))); S=np.where(kd==6,R.uniform(.7,1.2,m),R.uniform(.38,.72,m)); br=R.uniform(.72,.96,m); warm=np.clip(.18+R.uniform(-.15,.2,m),0,1); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'spots':g3([KILN,LAB,HOLLOW,DEN]),'looks':g3(LOOK),'giants':g3(GIANT),'beds':[[round(x+GX,2),round(z,2),round(math.atan2(-x,-306-z),3)] for x,z in NURSE],'cross':[[round(x+GX,1),round(z,1)] for x,z in CROSS],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::3]],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'grove.json','w'),separators=(',',':'))
v=lambda x,z:round(gh(x,z),2); print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max(),'cross',CROSS); print('street',v(0,36),'pool',v(8,-306),'isle',v(0,-303),'path',v(0,-292),'bridge',v(0,BZ),'spots',[v(x,z) for x,z,_ in(KILN,LAB,HOLLOW,DEN)],'looks',[v(x,z) for x,z,_ in LOOK])
from collections import Counter
c=Counter(); [c.update({q['mat']:q['I'][1]//3}) for q in L]; print(c)
