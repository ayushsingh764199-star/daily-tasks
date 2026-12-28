"""The Crystal Underworld: a limestone cave with a rock ceiling, Prismhold on its terraces, the gorge bridge, three lift engines, Prismwater and the Hanging Labyrinth.
Written to /home/claude/uraw. Tools come from valley.py and caldera.py. It lies at x - 6000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); SRC=open(HERE+'/valley.py').read(); CSRC=open(HERE+'/caldera.py').read()
exec(SRC[:SRC.index('STREAM=curve')]); GX=-6000; OUT='/home/claude/uraw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(27); rnd=random.Random(27)
BZ=-58
STREAM=curve([(-345,-20),(-240,-52),(-160,-24),(-84,-66),(0,BZ),(86,-70),(158,-36),(240,-72),(345,-52)])
LAKES=[(-104,22,18,2.6),(108,-6,21,3.0),(-92,-182,20,2.8),(150,-196,26,3.0),(0,-214,0.1,0.)][:4]
ROADS=[curve([(0,196),(6,150),(-5,112),(0,84),(0,30),(0,BZ),(0,-84),(8,-112),(-6,-146),(0,-178)]),curve([(0,-178),(-10,-204),(6,-230),(0,-250),(0,-284)]),
 curve([(8,-112),(-46,-100),(-110,-100)]),curve([(-6,-146),(44,-140),(92,-128)]),curve([(34,40),(80,60),(130,66)]),curve([(-34,44),(-84,74),(-140,96),(-198,90)]),
 curve([(130,66),(176,40),(206,-10)]),curve([(-110,-100),(-146,-134),(-152,-176)]),curve([(92,-128),(84,-170),(64,-204)]),curve([(92,-128),(150,-110),(196,-128)]),curve([(-84,74),(-76,110),(-70,140)])]
CAT=(0,-300); LIFT=[(-110,-100,1.1),(92,-128,-1.2),(130,66,-2.0)]; LOOK=[(-204,90,1.9),(212,-14,-2.),(200,-134,-1.4)]; MINERS=[(-152,-182),(62,-210),(-68,146)]
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def ceil_(x,z): # the rock overhead
    x=np.asarray(x,float); z=np.asarray(z,float); q=33+7*np.sin(x*.021+1.3)*np.cos(z*.017)+4*np.sin(x*.057+z*.043)+2.4*np.sin(x*.131-z*.097); v=np.exp(-((x)**2+(z-36)**2)/(2*62**2))*12+sum(17*np.exp(-((x-a)**2+(z-b)**2)/(2*26**2)) for a,b,_ in LOOK); d=np.hypot(x-CAT[0],z-CAT[1]); k=np.clip((58-d)/22,0,1); k=k*k*(3-2*k); return (q+v)*(1-k)+(21+1.6*np.sin(x*.3)*np.cos(z*.27)+.010*(30**2-np.minimum(d,30)**2)*.8)*k
def terrain():
    e=np.hypot(X/298,(Z+128)/316)+(fb(5,240)-.5)*.32; b=fb(7,203,4); h=1.2+(b-.42)*11+(fb(26,209,3)-.5)*2.; r2=1-np.abs(fb(13,231,4)*2-1)
    h+=ss(.80,.97,r2)*13*ss(34,84,np.hypot(X,Z-34))*ss(44,90,np.hypot(X,Z+300)); h+=ss(.82,1.12,e)*66
    for x,z,r,A in((-204,90,28,13),(212,-14,30,14),(200,-134,28,12),(-120,-268,34,15),(112,-262,36,15)): h+=A*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r))
    h=np.maximum(h,.6+.2*b); t=3.2; q=h/t; f=np.floor(q); h=np.where(h>3,(f+ss(.34,.70,q-f))*t*.62+h*.38,h) # shelves in the limestone
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    # Prismhold stands on two levels: the street below, the terraces above, with ramps between
    w=1-ss(64,92,np.hypot(X,Z-34)); lev=1.0+3.4*ss(23.5,30.5,np.abs(X)+(fb(20,250,2)-.5)*1.5); ramp=1-ss(3.2,6.5,np.minimum.reduce([np.abs(Z-z) for z in(40,-2,70)])); lev=lev*(1-ramp)+(1.0+3.4*ss(20,37,np.abs(X)))*ramp; h=h*(1-w)+lev*w
    flat(0,186,12,20,1.4); flat(*CAT,50,16,1.6); flat(0,-242,10,14,1.6); flat(0,-214,22,14,1.6)
    for x,z,_ in LIFT: flat(x,z,9,12,min(5.,gy(h,x,z)))
    for x,z in MINERS: flat(x,z,8,10,min(5.,gy(h,x,z)))
    for x,z,_ in LOOK: flat(x,z,6,8,gy(h,x,z))
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),7); w=(1-ss(3.5,11,road))*ss(58,92,np.hypot(X,Z-34)); h=h*(1-w)+np.minimum(hb,14)*w
    s=seg(STREAM); n=(fb(30,277,2)-.5)*3.; bank=1-ss(6,15,s+n); h=h*(1-bank)+np.minimum(h,.9)*bank; k=1-ss(3.4,6.4,s+n); h=h*(1-k)+(-3.4)*k
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,Z-z)+n*1.4; bank=1-ss(r+3,r+16,q); h=h*(1-bank)+np.minimum(h,.6)*bank; k=1-ss(r*.7,r+2,q); h=h*(1-k)+(-d)*k
    for i in range(7): # rimstone pools before the labyrinth
        a=i/7*math.tau+.4; x,z=math.sin(a)*15,-214+math.cos(a)*13
        if abs(x)<7: continue
        k=1-ss(2.6,4.4,np.hypot(X-x,Z-z)); h=h*(1-k)+(-1.1)*k
    # solid rock behind the vault, with one way in
    q=np.hypot(X-CAT[0],Z-CAT[1])+n*.4; w=ss(33,38,q)*(1-ss(58,70,q))*ss(4.8,13.,np.where(Z>-300,np.abs(X),99)); h=h*(1-w)+np.maximum(h,27)*w
    nk=(np.abs(X)<2.6)&(np.abs(Z-BZ)<13); h=np.where(nk,.55+1.15*np.cos(np.clip((Z-BZ)/12.5,-1,1)*math.pi/2),h)
    return h,road,s
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'lime':.40,'lroof':.5,'cave':.085,'crys_v':1,'crys_c':1,'crys_r':1,'web':1,'slab':.5,'timber':.95})
i=CSRC.index('# ------------------------------------------------------------- Emberforge'); exec(CSRC[i:CSRC.index('HOUSES=[')])
put0=put; MAP={'basalt':'lime','slate':'lroof','magma':'crys_c'}
def put(mat,*a,**k): put0(MAP.get(mat,mat),*a,**k)
def shard(t,c,L,r,mat='crys_v',tilt=0.,turn=0.,n=6): # one crystal: six sides and a point
    Rm=rot('y',turn)@rot('x',tilt); P=[];Nn=[];U=[];I=[];A=[]
    rings=[(r*.82,0,.45),(r,.62*L,.8),(0.,L,1.)]
    for k in range(n):
        a0,a1=k/n*math.tau,(k+1)/n*math.tau
        for (r0,y0,s0),(r1,y1,s1) in zip(rings[:-1],rings[1:]):
            q=np.array([[math.sin(a0)*r0,y0,math.cos(a0)*r0],[math.sin(a1)*r0,y0,math.cos(a1)*r0],[math.sin(a1)*r1,y1,math.cos(a1)*r1],[math.sin(a0)*r1,y1,math.cos(a0)*r1]]); nn=np.cross(q[1]-q[0],(q[3] if r1 else q[2])-q[0]); nn/=np.linalg.norm(nn)+1e-9; b=len(P); f=.86+.14*(k%2)
            for p,s in zip(q,(s0,s0,s1,s1)): P.append(p);Nn.append(nn);U.append([k/n,p[1]/L]);A.append(s*f)
            I+=[b,b+2,b+1,b,b+3,b+2] if r1 else [b,b+2,b+1]
    P=np.array(P)@Rm.T; put(mat,t.go(P+np.array(c)),t.dr(np.array(Nn)@Rm.T),np.array(U),I,np.array(A))
def cluster(x,z,s=1.,mat=None,n=6,y=None,hang=False,wall=False):
    t=At(x,z,rnd.random()*6.28,y); m=mat or rnd.choice(['crys_v','crys_v','crys_c','crys_r'])
    for i in range(n): a=i/n*math.tau+rnd.uniform(-.4,.4); q=0 if i==0 else rnd.uniform(.25,.5)*s; shard(t,(math.sin(a)*q,-.25*s*(-1 if hang else 1),math.cos(a)*q),(2.4 if i==0 else rnd.uniform(.9,1.8))*s,(.34 if i==0 else rnd.uniform(.14,.26))*s,m,(math.pi if hang else 0)+(0 if i==0 else rnd.uniform(.25,.75)),a)
    if not hang: ring_(x,z,.62*s)
def gable(t,y,a,b,Hr,cz=0.): # a vaulted roof of cut stone with iron ribs, instead of the slate roofs above ground
    Hr=min(Hr,b*.72); f=lambda u,v:[(u*2-1)*a,y+Hr*math.sin(v*math.pi),cz+b*math.cos(v*math.pi)]
    grid(t,'lroof',f,4,12,two='timber')
    for e in(-1,-.34,.34,1): grid(t,'iron',lambda u,v:[e*(a-.14)+(u-.5)*.22,y+.05+(Hr+.05)*math.sin(v*math.pi),cz+(b+.06)*math.cos(v*math.pi)],1,12)
    for s in(1,-1):
        n=10; P=[[s*(a-.4),y,cz]]+[[s*(a-.4),y+Hr*.98*math.sin(i/n*math.pi),cz+b*.97*math.cos(i/n*math.pi)] for i in range(n+1)]; P=np.array(P,float); I=[]
        for i in range(n): I+=[0,i+1,i+2] if s<0 else [0,i+2,i+1]
        put('lime',t.go(P),t.dr(np.array([[s,0,0.]]*len(P))),P[:,[2,1]]*np.array([1,-1]),I)
    top(t,0,cz,a,b,lambda lx,lz:y+Hr*np.sqrt(np.clip(1-((lz-cz)/b)**2,0,1)))
def lamp_(x,z,s=1.,mat='crys_c'): # a crystal lamp on a bent iron post
    t=At(x,z,rnd.random()*.4); cyl(t,'dstone',(0,-.1,0),.30*s,.24*s,.34*s,8); cyl(t,'iron',(0,.2,0),.06*s,.05*s,1.9*s,6); [box(t,'iron',(math.sin(a)*.16*s,2.28*s,math.cos(a)*.16*s),(.03,.42*s,.03)) for a in np.arange(4)*math.pi/2]; cyl(t,'iron',(0,2.06*s,0),.10*s,.22*s,.06,8); cyl(t,'iron',(0,2.48*s,0),.24*s,.04*s,.16*s,8); shard(t,(0,2.10*s,0),.36*s,.10*s,mat); ring_(x,z,.3*s); PLACES.append(['lamp',x+GX,2.3*s,z])
brazier=lambda x,z,s=1.: lamp_(x,z,s)
# ------------------------------------------------------------- Prismhold
HOUSES=[(-13.5,66,math.pi/2,9,6.4),(13.5,68,-math.pi/2,8.4,6.2),(-13.5,52,math.pi/2,8,6),(15,50,-math.pi/2,11,7.4,2,'guild'),(-15.5,26,math.pi/2,13,8.4,2,'inn5'),(-13.5,10,math.pi/2,8.6,6.4),(13.5,20,-math.pi/2,8,6.4),(-13.5,-14,math.pi/2,8,6),(-13.5,-27,math.pi/2,8,6),(13.5,-26,-math.pi/2,8.4,6),
 (-44,62,1.75,8.4,6.2),(-47,50,1.6,8,6),(-46,18,1.5,8.4,6.4),(-44,4,1.35,8,6),(44,62,-1.8,8.4,6.2),(47,50,-1.65,8,6),(46,18,-1.5,8.6,6.4),(43,6,-1.3,8,6),(0,82,math.pi,10,6.4),(-26,86,2.7,8,6),(26,87,-2.75,8.4,6.2),(47,32,-1.57,8,6),(-47,32,1.57,8,6)]
for q in HOUSES: bhouse(*q[:5],*(q[5:]))
for x,z in((-4.6,58),(4.6,44),(-4.6,36),(4.6,12),(-4.6,-6),(4.6,-20),(-4.6,-32),(4.6,72),(-34,40),(34,40),(-34,-2),(34,-2),(-34,66),(34,66)): lamp_(x,z,1.1,['crys_c','crys_v'][abs(x)>9])
def beam(t,mat,a,b,w): a,b=np.array(a,float),np.array(b,float); d=b-a; L=np.linalg.norm(d); box(t,mat,(a+b)/2,(w,w,L),rot('y',math.atan2(d[0],d[2]))@rot('x',-math.asin(d[1]/L)),shade=False)
def wheel(t,c,r,mat='iron'):
    for k in range(18): a,b=k/18*math.tau,(k+1)/18*math.tau; beam(t,mat,(c[0],c[1]+math.sin(a)*r,c[2]+math.cos(a)*r),(c[0],c[1]+math.sin(b)*r,c[2]+math.cos(b)*r),.14)
    for k in range(6): a=k/6*math.tau; beam(t,mat,c,(c[0],c[1]+math.sin(a)*r,c[2]+math.cos(a)*r),.08)
def headframe(x,z,yaw,h=9.,cage=True): # the tower over a shaft
    t=At(x,z,yaw); box(t,'slab',(0,.02,0),(6.6,.5,6.6))
    for a in(1,-1):
        for b in(1,-1): beam(t,'timber',(a*2.6,.2,b*2.6),(a*1.1,h,b*1.1),.34); p=t.go(np.array([[a*2.6,0,b*2.6]]))[0]; ring_(p[0],p[2],.4)
        for y in(.36,.68): w=2.6-1.5*y; beam(t,'iron',(a*w,h*y,-w),(a*w,h*y,w),.14); beam(t,'iron',(-w,h*y,a*w),(w,h*y,a*w),.14)
    box(t,'timber',(0,h,0),(2.9,.3,2.9)); wheel(t,(0,h+1.1,0),1.1); [beam(t,'iron',(s*.5,h,0),(0,h+1.1,0),.12) for s in(1,-1)]
    if cage: [box(t,'iron',(a*.95,1.7,b*.95),(.09,2.9,.09)) for a in(1,-1) for b in(1,-1)]; box(t,'iron',(0,3.15,0),(2.1,.12,2.1)); box(t,'wood',(0,.36,0),(2.0,.12,2.0)); beam(t,'iron',(0,3.2,0),(0,h+.6,.0),.05)
    top(t,0,0,3.3,3.3,lambda a,b:np.full(a.shape,.27)); return t
# the lift station: a hall open to the street, with the great cage
t=headframe(17,1,-math.pi/2,12.); [box(t,'lime',(s*4.6,2.2,-2.6),(1.,4.4,3.6)) for s in(1,-1)]; [solid(t,s*4.6,-2.6,.55,1.85) for s in(1,-1)]; gable(t,4.4,5.6,3.0,1.8,-3.4); box(t,'lime',(0,2.2,-4.6),(9.4,4.4,.6)); solid(t,0,-4.6,4.8,.4); box(t,'iron',(-3.2,1.0,2.9),(.5,1.1,.4)); [beam(t,'iron',(-3.2+d,1.5,2.9),(-3.2+d*1.5,2.1,3.1),.06) for d in(-.14,0,.14)]; solid(t,-3.2,2.9,.35,.3)
STALLS=[(6.4,34,-1.9),(6.8,28,-1.3),(-6.6,40,1.5)]
for x,z,yw in STALLS:
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.4,.1,1.1)); box(t,'timber',(0,.4,.45),(2.3,.75,.06)); [box(t,'timber',(a*1.15,1.25,b*.5),(.09,2.5,.09)) for a in(1,-1) for b in(1,-1)]; grid(t,'cloth_b',lambda u,v:[(u*2-1)*1.45,2.62-.55*abs(v*2-1)**1.4,(v*2-1)*1.0],6,8); solid(t,0,0,1.2,.6); [shard(t,(-1+i%5*.5,.82,-.2+(i//5)*.4),rnd.uniform(.2,.4),.06,rnd.choice(['crys_v','crys_c','crys_r']),rnd.uniform(-.3,.3)) for i in range(10)]
# the square: the first crystal the town was built round
t=At(0,36,0); cyl(t,'lime',(0,-.1,0),2.1,1.9,.7,14); cyl(t,'dark',(0,.55,0),1.7,1.7,.06,14); shard(t,(0,.5,0),4.6,.62,'crys_c'); [shard(t,(math.sin(a)*.7,.5,math.cos(a)*.7),1.6+k%2*.8,.26,['crys_v','crys_c'][k%2],.32,a) for k,a in enumerate(np.arange(6)/6*math.tau)]; ring_(0,36,2.1); PLACES.append(['lamp',GX,3.2,36+2.4])
i=CSRC.index('def wall_(x0'); exec(CSRC[i:CSRC.index("for q in((-52,72")])
for s in(1,-1): tower(s*7.4,102,0,1.7,6.2); tower(s*7,-40,0,1.5,5.4); wall_(s*20,-39,s*9,-40)
t=At(0,102,0); box(t,'timber',(0,6.4,0),(13,.5,.6)); box(t,'iron',(0,5.7,0),(3.2,.9,.12))
# the vault: a round iron door in the cave wall, high over the terraces
t=At(-56,-26,1.1); cyl(t,'lime',(0,0,-1.6),3.4,3.1,5.4,16); wheel(t,(0,2.4,1.75),1.5); ring_(-56,-26,3.4)
# the gorge bridge, stone arches with iron rails
t=At(0,BZ,0,0.); f=lambda z:.55+1.15*math.cos(max(-1,min(1,z/12.5))*math.pi/2)
for i in range(24):
    z=-12+i; y=(f(z)+f(z+1))/2; a=math.atan2(f(z+1)-f(z),1); box(t,'slab',(0,y+.03,z+.5),(5.4,.2,1.02),rot('x',-a))
    for s in(1,-1): box(t,'lime',(s*2.7,(y-4.2)/2,z+.5),(.6,y+4.2,1.02)); box(t,'iron',(s*2.7,y+1.05,z+.5),(.09,.09,1.06),rot('x',-a)); box(t,'iron',(s*2.7,y+.6,z+.5),(.06,.06,1.06),rot('x',-a)); i%3==0 and box(t,'iron',(s*2.7,y+.55,z),(.11,1.1,.11))
for s in(1,-1): solid(t,s*2.75,0,.3,12); lamp_(s*3.6,BZ+14.4,1.1); lamp_(s*3.6,BZ-14.4,1.1,'crys_v')
for s in(1,-1):
    for zz in(-4.2,0,4.2): grid(t,'dark',lambda u,v:[s*3.03,-3.6+v*3.75*math.sqrt(max(0,1-(u*2-1)**2)),zz+(u*2-1)*1.55],12,3,flip=s>0)
# ------------------------------------------------------------- three lift engines, each with its own tower; and three fallen galleries
for x,z,yw in LIFT:
    t=headframe(x,z,yw,8.,False); box(t,'iron',(0,1.1,0),(1.5,1.5,1.2)); cyl(t,'iron',(0,1.1,.75),.5,.5,.5,12); wheel(t,(1.1,1.3,0),.95); solid(t,0,0,1.,.8); lamp_(x+math.sin(yw)*5.2,z+math.cos(yw)*5.2,1.1,'crys_r')
for i,(x,z) in enumerate(MINERS):
    yw=[.5,-.6,2.6][i]; t=At(x-math.sin(yw)*6,z-math.cos(yw)*6,yw)
    for a in(1,-1): box(t,'timber',(a*2.2,1.8,0),(.4,3.8,.4)); p=t.go(np.array([[a*2.2,0,0]]))[0]; ring_(p[0],p[2],.4)
    box(t,'timber',(0,3.8,0),(5.4,.42,.46),rot('z',.05)); box(t,'dark',(0,1.7,-.6),(4,3.6,.1)); solid(t,0,-.8,2.2,.4)
    for _ in range(9): q=rnd.uniform(-2.4,2.4); box(t,'lime',(q,rnd.uniform(.1,1.6)*(1-abs(q)/3.2),rnd.uniform(-.4,.7)),(rnd.uniform(.5,1.2),)*3,rot('y',rnd.random()*3)@rot('x',rnd.random()))
    lamp_(x+3.2*math.cos(yw),z-3.2*math.sin(yw),.9)
# ------------------------------------------------------------- the Hanging Labyrinth: a vault of threads
cx,cz=CAT; base=1.6
def strand(p0,p1,sag=1.,w=.035,n=9): # a thread that hangs
    p0,p1=np.array(p0,float),np.array(p1,float); q=[p0+(p1-p0)*k/n-np.array([0,sag*4*(k/n)*(1-k/n),0]) for k in range(n+1)]; t=At(0,0,0,0.); [beam(t,'web',a,b,w) for a,b in zip(q[:-1],q[1:])]
for i in range(6): # pillars of flowstone for cover, floor to ceiling
    a=i/6*math.tau+math.pi/6; x,z=cx+math.sin(a)*13.4,cz+math.cos(a)*13.4; t=At(x,z,a,base); c=float(ceil_(x,z))-base; cyl(t,'cave',(0,-.4,0),1.25,.62,2.6,11,flute=.12); cyl(t,'cave',(0,2.2,0),.62,.55,c*.45,11,flute=.12); cyl(t,'cave',(0,2.2+c*.45,0),.55,1.6,c*.55-1.6,11,flute=.12,cap=False); ring_(x,z,1.)
for i in range(16):
    a=(i+.5)/16*math.tau; r=29+rnd.uniform(-1,3)
    if abs(math.sin(a)*r)<8 and math.cos(a)>0: continue
    cluster(cx+math.sin(a)*r,cz+math.cos(a)*r,rnd.uniform(1.2,2.4),['crys_v','crys_v','crys_r'][i%3],5,base)
P_=lambda a,r,y:(cx+math.sin(a)*r,y,cz+math.cos(a)*r)
for i in range(22): # the great web under the vault
    a=i/22*math.tau; strand(P_(a,31,rnd.uniform(9,15)),P_(a+math.pi+rnd.uniform(-.5,.5),31,rnd.uniform(9,16)),rnd.uniform(.3,2.),.045)
for r,y in((5,13.2),(9,12.8),(13,12.4),(18,12.2),(23,12.)): [strand(P_(k/18*math.tau,r,y+math.sin(k*2.1)*.5),P_((k+1)/18*math.tau,r,y+math.sin((k+1)*2.1)*.5),.35,.04,4) for k in range(18)]
for i in range(26): a=rnd.random()*6.28; r=rnd.uniform(8,27); x,_,z=P_(a,r,0); L=rnd.uniform(3,9); strand((x,float(ceil_(x,z)),z),(x+rnd.uniform(-.6,.6),float(ceil_(x,z))-L,z+rnd.uniform(-.6,.6)),0,.03,2); t=At(x,z,0,float(ceil_(x,z))-L-1.1); i%2 and [cyl(t,'web',(0,y,0),a_,b_,h_,8) for y,a_,b_,h_ in((0,.02,.30,.5),(.5,.30,.24,.8),(1.3,.24,.03,.4))] # bundles that used to be somebody’s lamp, or somebody
for z in range(-268,-236,7): # threads across the way in, high enough to walk under
    for k in range(4): strand((-6.5,rnd.uniform(4.5,8.5),z+rnd.uniform(-2,2)),(6.5,rnd.uniform(4.5,8.5),z+rnd.uniform(-2,2)),rnd.uniform(.2,1.3),.03)
for s in(1,-1): t=At(s*6.2,-268,0,base); cyl(t,'cave',(0,-.5,0),1.9,1.1,4.6,11,flute=.12); cyl(t,'cave',(0,4.,0),1.1,1.7,14,11,flute=.12,cap=False); ring_(s*6.2,-268,1.6); lamp_(s*3.6,-246,1.1,'crys_r')
# five signal crystals before it, in the pool cavern
SIGN=[(math.sin(a)*8.4,-214+math.cos(a)*9.4) for a in(-1.9,-.95,0.6,1.35,2.2)]; SIGN=[(-9.2,-205),(-10.4,-219),(9.4,-203),(10.8,-214),(8.6,-226)]
for i,(x,z) in enumerate(SIGN): cluster(x,z,1.5,'crys_v',4); strand((x,gh(x,z)+3.2,z),(x*.5,float(ceil_(x*.5,z-6))-1,z-6),1.5,.04)
# lookouts, with a rail and a spyglass
for x,z,yw in LOOK: t=At(x,z,yw); box(t,'slab',(0,.1,0),(5.4,.6,5.4)); [box(t,'iron',(a*2.5,.95,0),(.08,.08,5.2)) for a in(1,-1)]; [box(t,'iron',(a*2.5,.6,b*2.4),(.12,1.2,.12)) for a in(1,-1) for b in(1,0,-1)]; top(t,0,0,2.7,2.7,lambda a,b:np.full(a.shape,.4)); lamp_(x+3.4*math.sin(yw+.8),z+3.4*math.cos(yw+.8),1.)
# ------------------------------------------------------------- the ceiling, and what hangs from it
g_=24
for bx in range(-360,360,120):
    for bz in range(-500,260,120): grid(At(0,0,0,0.),'cave',lambda u,v:(lambda x,z:[x,float(ceil_(x,z)),z])(bx+u*120,bz+v*120),12,12,flip=True)
for _ in range(900):
    x,z=rnd.uniform(-300,300),rnd.uniform(-430,190); y=float(ceil_(x,z)); g=gh(x,z)
    if y-g<9 or math.hypot(x,z+300)<27: continue
    L=min(rnd.uniform(1.5,8.5),(y-g)*.4); t=At(x,z,0,y+.6)
    if rnd.random()<.20: cluster(x,z,rnd.uniform(1.,2.6),None,5,y+.4,True)
    else: r=L*rnd.uniform(.10,.17); P=[];q=At(x,z,rnd.random()*6,y+.8-L); cyl(q,'cave',(0,L*.45,0),r*.42,r,L*.55,6,cap=False,ao0=1); cyl(q,'cave',(0,0,0),.01,r*.42,L*.45,6,cap=False,ao0=1)
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(17,1,8),(-56,-26,6),(0,-300,48),(0,-262,14),(0,-240,9),(0,-214,24)]+[(x,z,8) for x,z,_ in LIFT]+[(x,z,7) for x,z,_ in LOOK]+[(x,z,8) for x,z in MINERS]+[(x,z,3.2) for x,z,_ in STALLS]
i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
den=fb(12,260,3)
for _ in range(9000):
    x,z=rnd.uniform(-340,340),rnd.uniform(-470,214); i,j=int(x+OX),int(z+OZ)
    if rnd.random()>(den[j,i]-.30)*1.4 or not ok(x,z,2,5,.9): continue
    if abs(x)<62 and -46<z<104 and rnd.random()<.85 or H[j,i]>24: continue
    tree(rnd.choice([0,0,1,2,2]),x,z,rnd.uniform(.7,1.35),7.5)
ROCKS=[]
for _ in range(3600):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ); near=STR[j,i]<13
    if -.4<H[j,i]<26 and rnd.random()<(.8 if near else .30) and ROAD[j,i]>3.6 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<58 and -40<z<100): s=rnd.uniform(.4,1.4) if near else rnd.uniform(.4,2.4)*rnd.uniform(.6,1.2); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.15*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,290,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.30,.70,sl+(fb(20,291,3)-.5)*.9)
street=((np.abs(X)<4.6+n*1.4)&(Z>-44)&(Z<104)).astype(np.float32); street=cv2.GaussianBlur(street,(0,0),1.); sq=1-ss(9,12.5,np.hypot(X,Z-36)+n*3); st=1-ss(6,9,np.hypot(X-16,Z-1)); terr=np.maximum.reduce([((np.abs(Z-z)<2.6)&(np.abs(X)<40)).astype(np.float32) for z in(40,-2,70)]); terr=cv2.GaussianBlur(terr,(0,0),1.); bl=np.maximum.reduce([1-ss(4,6,np.hypot(X-x,Z-z)) for x,z,_ in LIFT])
cat=(1-ss(24,31,np.hypot(X-CAT[0],Z-CAT[1])))*.35; al=np.maximum.reduce([street,sq,st,bl,terr,cat]); cob=np.clip(al*(.55+(n-.42)*3).clip(.3,1),0,1); earth=(1-ss(1.6,3.4,ROAD+(n-.5)*2.4))*(1-cob)*(1-np.clip(al*1.6,0,1)); wetb=(1-ss(8,18,STR)); steep=ss(.65,1.05,sl); cob=cob*(1-steep); earth=earth*(1-steep)
rock=np.clip(np.maximum.reduce([rock,.35+.4*fb(18,297,3),steep]),0,1)*(1-cob)*(1-earth); left=np.clip(1-rock-cob-earth,0,1); W=np.stack([left*.10,rock+left*.35,cob,np.maximum(earth,left*.55)],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
v=fb(9,293,4); vein=1-ss(.0,.035,np.abs(fb(11,299,4)-.5)); base_=np.stack([.56+.12*v,.54+.12*v,.60+.14*v],2)*(.82+.32*n[:,:,None]); base_=base_*(1-.22*rock[:,:,None]); base_=base_*(1-cob[:,:,None])+np.array([.70,.68,.70])*cob[:,:,None]*(.86+.2*n[:,:,None]); mos=(wetb*.5*(fb(30,301,2)>.5))[:,:,None]; base_=base_*(1-mos)+np.array([.40,.52,.50])*mos; vn=(vein*(1-cob)*.55)[:,:,None]; tint=base_*(1-vn)+np.array([.62,.46,.95])*vn
dep=np.clip((-.55-H)/1.6,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
# pale ferns by the water, and nowhere else
clear=(1-np.clip(ROAD<2.8,0,1))*(1-cob)*(H>-.1)*np.maximum(1-ss(6,20,STR),np.maximum.reduce([1-ss(r+3,r+14,np.hypot(X-x,Z-z)) for x,z,r,_ in LAKES]))
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-3.6 if c>5 else 1.5)**2]=0
CNT=420000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); keep=(R.random(CNT)<clear[j,i]*(.2+.8*fb(26,305,2)[j,i]))&(H[j,i]<12); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); kd=np.where(u<.45,0,np.where(u<.8,6,7)); S=R.uniform(.30,.58,m); warm=R.uniform(.15,.4,m); br=R.uniform(.80,1.0,m); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'lifts':g3(LIFT),'looks':g3(LOOK),'miners':[[x+GX,z] for x,z in MINERS],'signs':[[x+GX,z] for x,z in SIGN],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::4]],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'under.json','w'),separators=(',',':'))
print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); v=lambda x,z:round(gh(x,z),2); print('street',v(0,36),'terrace',v(44,50),v(-46,18),'bridge',v(0,BZ),'hall',v(0,-300),'door',v(0,-272),'lifts',[v(x,z) for x,z,_ in LIFT],'miners',[v(*q) for q in MINERS],'looks',[v(x,z) for x,z,_ in LOOK])
sh_=np.clip(.75+(gx*-.6+gz*-.6),.35,1.25)[:,:,None]; im=np.where((H<-.55)[:,:,None],np.array([.2,.5,.62]),tint*.9)*sh_; im=(im.clip(0,1)*255).astype(np.uint8)[:,:,::-1].copy()
for t_ in TREES: cv2.circle(im,(int(t_[1]-GX+OX),int(t_[3]+OZ)),1,[(200,80,150),(200,180,80),(120,120,120)][t_[0]],-1)
big=TOP.reshape(768,4,768,4).max((1,3)); im[big>5]=(90,110,130); im[(ROAD<1.5)&(H>-.5)]=(120,170,200); cv2.imwrite('/tmp/s/umap.png',im)
from collections import Counter
c=Counter(); [c.update({q['mat']:q['I'][1]//3}) for q in L]; print(c)
