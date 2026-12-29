"""Sovereign's Exile: pieces of stolen worlds over a sea of cloud. The Last Sanctuary, the Eclipse Bridge with its eight platforms, and the terrace under the shattered gate.
Written to /home/claude/xraw. Tools come from waste.py and the lands before it. It lies at x - 16000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); WSRC=open(HERE+'/waste.py').read(); SRC=open(HERE+'/valley.py').read(); CSRC=open(HERE+'/caldera.py').read(); USRC=open(HERE+'/underworld.py').read(); PSRC=open(HERE+'/peaks.py').read()
exec(SRC[:SRC.index('STREAM=curve')]); GX=-16000; OUT='/home/claude/xraw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(91); rnd=random.Random(91)
DEEP=-15.; TY=6.
#        x, z, radius x, radius z, height
ISL=[(0,182,26,24,3.),(0,58,42,40,4.),(82,44,15,14,7.),(-84,74,16,14,5.),(0,-300,33,33,TY),(0,-346,26,14,TY+1.)]
DISC=[(0,-74),(0,-118),(0,-162),(0,-206)]
PAD=[(-34,-68),(34,-82),(-36,-112),(36,-126),(-36,-156),(36,-170),(-34,-200),(34,-214)] # one platform for each of the eight
ISL+=[(x,z,11,11,4.6) for x,z in DISC]+[(x,z,9.4,9.4,5.4) for x,z in PAD]
WAY=[(0,168,0,88,2.9),(0,26,0,-272,3.4),(34,54,74,46,2.6),(-34,64,-76,72,2.6)]+[(0,DISC[i//2][1],x*.82,z,2.6) for i,(x,z) in enumerate(PAD)]
ROADS=[curve([(0,196),(0,170),(0,120),(0,84),(0,30)]),curve([(0,26),(0,-60),(0,-140),(0,-230),(0,-284)])]
def terrain():
    n=(fb(26,640,3)-.5); h=DEEP+2*fb(20,641,2)+0*X; road=np.minimum.reduce([seg(r) for r in ROADS])
    def put_(w,y): 
        nonlocal h; h=np.maximum(h,h*(1-w)+y*w)
    for x0,z0,x1,z1,hw in WAY:
        d=seg([(x0,z0),(x1,z1)]); L=math.hypot(x1-x0,z1-z0); t=np.clip(((X-x0)*(x1-x0)+(Z-z0)*(z1-z0))/L**2,0,1); a=next(y for x,z,_,_,y in sorted(ISL,key=lambda q:math.hypot(q[0]-x0,q[1]-z0))[:1]); b=next(y for x,z,_,_,y in sorted(ISL,key=lambda q:math.hypot(q[0]-x1,q[1]-z1))[:1]); put_(1-ss(hw,hw+1.7,d),a+(b-a)*ss(.12,.88,t))
    for x,z,rx,rz,y in ISL:
        q=np.hypot((X-x)/rx,(Z-z)/rz); r=min(rx,rz); big=r>12; e=q+(n*.55 if big and (x,z)!=(0,-300) else n*.10); w=1-ss(1.,1.+2.4/r,e); put_(w,y+(.55*(fb(40,int(abs(x*3+z)),2)-.5)+1.6*ss(.72,1.,e)*np.clip(fb(30,650,2)*2-.9,0,1) if big and z>-280 else 0))
    w=(1-ss(4.5,9,np.abs(X)))*(Z<-262)*(Z>-284); h=np.where(w>0,np.maximum(h,h*(1-w)+(4.6+(TY-4.6)*ss(-262,-272,Z))*w),h)
    w=1-ss(27,30,np.hypot(X,Z+300)); h=h*(1-w)+TY*w; w=1-ss(6.4,8,np.hypot(X,Z-58)); h=h*(1-w)+4.*w
    return h,road
H,ROAD=terrain(); H=H.astype(np.float32); STR=X*0+999
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
i=WSRC.index("i=SRC.index('def gh(x,z)')"); exec(WSRC[i:WSRC.index('# ------------------------------------------------------------- Lastlight')])
def tooth(x,z,w,h,seed=0): crag(x,z,w,h,'dstone',seed,None,rnd.uniform(-.1,.1),0,False)
def tower(t,h,w,broke=0): # a tower of a world that is not here any more
    n=int(h/4); [box(t,'dstone',(0,4*k+2,0),(w*(1-.05*k),4.05,w*(1-.05*k)),ao=rnd.uniform(.8,1.)) for k in range(n)]
    for k in range(n):
        q=w*(1-.05*k)/2; [box(t,'dstone',(a*q,4*k+2,b*q),(.5,4.4,.5)) for a in(1,-1) for b in(1,-1)]; [box(t,'dark' if rnd.random()<.75 else 'lit',(0,4*k+2.2,s*(q+.02)),(w*.16,2.,.08)) for s in(1,-1)]; [box(t,'dark',(s*(q+.02),4*k+2.2,0),(.08,2.,w*.16)) for s in(1,-1)]
    q=w*(1-.05*n)/2; [cyl(t,'dstone',(a*q,4*n,b*q),.45,.02,rnd.uniform(1.5,4.),4) for a in(1,-1) for b in(1,-1)]; broke or cyl(t,'dstone',(0,4*n,0),q*1.05,.05,w*1.5,8)
def ruin_isle(x,z,y,r,k): # far away: a hanging rock with half a cathedral on it
    isle(x,z,y,r,k); t=At(x,z,rnd.random()*6,y); [tower(At(x+math.sin(a)*r*.35,z+math.cos(a)*r*.35,a,y-.4),rnd.uniform(1.0,2.4)*r,r*.22,rnd.random()<.5) for a in(rnd.random()*6,rnd.random()*6)]
    [parch(At(x+math.sin(a)*r*.6,z+math.cos(a)*r*.6,a+.7,y-.4),0,r*.35,0,r*.5,r*.25,r*.05) for a in np.arange(3)*2.1+k]
# ------------------------------------------------------------- the causeways: paved, with walls that have come down here and there
def causeway(x0,z0,x1,z1,hw,seed):
    g=random.Random(seed); L=math.hypot(x1-x0,z1-z0); yw=math.atan2(x1-x0,z1-z0); n=int(L/2.2); on=lambda x,z:any(math.hypot((x-a)/b,(z-c)/d)<.96 for a,c,b,d,_ in ISL)
    for k in range(n):
        f=(k+.5)/n; x,z=x0+(x1-x0)*f,z0+(z1-z0)*f
        if on(x,z): continue
        y=gy(H,x,z); t=At(x,z,yw,y); box(t,'slab',(0,.02,0),(hw*2+.7,.24,L/n+.16)); box(t,'dstone',(0,-1.3,0),(hw*2+1.1,2.4,L/n+.14),ao=g.uniform(.7,1.))
        for s in(1,-1):
            c=g.random(); u=(hw+.25)*s
            if c<.70: box(t,'dstone',(u,.45,0),(.5,.95,2.2)); solid(t,u,0,.28,1.12)
            elif c<.84: box(t,'dstone',(u,.22,.3),(.5,.5,1.1),rot('y',.15)); solid(t,u,.0,.28,1.12)
            else: solid(t,u,0,.12,1.12) # a gap you can see through, but not fall through
            k%6==0 and (box(t,'dstone',(u,1.05,0),(.8,2.3,.8)) or cyl(t,'dstone',(u,2.2,0),.42,.03,1.3,4))
        if k%6==3: [parch(t,0,-6.2,0,0,0) if False else box(t,'dstone',(s*(hw+.4),-4.2,0),(1.2,7.,1.5)) for s in(1,-1)]
for k,q in enumerate(WAY): causeway(*q,k)
# ------------------------------------------------------------- where you come in
t=At(0,196,math.pi,gy(H,0,192)); [box(t,'dstone',(math.sin(a)*4.4,3.6+math.cos(a)*4.4,0),(1.3,1.1,1.1),rot('z',-a)) for a in np.arange(20)*.314 if not 2.6<a<3.7]; solid(t,0,0,4.,.6)
[tooth(x,z,w,h,int(x)) for x,z,w,h in((-19,184,2.4,7.),(18,190,2.6,8.),(-14,199,2.,5.),(20,172,1.8,4.))]; [lamp_(s*3.6,170,1.) for s in(1,-1)]; rubble(0,186,14,17)
# ------------------------------------------------------------- the Last Sanctuary: an apse without a church, an altar, the circle of eight, a bench for blades
cx,cz=0,58; disc(At(cx,cz,0,4.),'slab',7.2,.06); [box(At(math.sin(a)*7.4,cz+math.cos(a)*7.4,a,4.),'marble',(0,.05,0),(1.55,.14,.35)) for a in np.arange(30)*.2094]
RING=[]
for k in range(8): a=k*math.tau/8+math.pi/8; x,z=math.sin(a)*4.9,cz+math.cos(a)*4.9; RING.append([x,z,a+math.pi]); t=At(x,z,a,4.); cyl(t,'marble',(0,.02,0),.92,.88,.12,20); cyl(t,'gold',(0,.10,0),.62,.62,.05,20); cyl(t,'slab',(0,.12,0),.52,.52,.05,20)
def apse(x,z,r,h,a0,a1,n,broke): # a round of tall arches
    for k in range(n+1):
        a=a0+(a1-a0)*k/n; hh=h*(1 if (k*7)%5>broke else .45); t=At(x+math.sin(a)*r,z+math.cos(a)*r,a,4.); box(t,'dstone',(0,hh/2-1,0),(1.4,hh+2,1.8)); solid(t,0,0,.7,.9); hh==h and cyl(t,'dstone',(0,hh,0),.8,.04,3.4,4); [box(t,'dstone',(s*.5,hh*.35,.7),(.3,hh*.8,.5)) for s in(1,-1)]
        if k<n and (k*5)%7!=2: b=a0+(a1-a0)*(k+.5)/n; w=2*r*math.sin((a1-a0)/n/2)-1.; t=At(x+math.sin(b)*r*.985,z+math.cos(b)*r*.985,b,4.); parch(t,0,h*.55,0,w,h*.34,.62,cut=1. if hh==h else .6); parch(t,0,h*.50,.2,w*.8,h*.28,.30); [box(t,'dstone',(0,h*.55+h*.30,0),(.18,h*.5*0+.6,.18))]
apse(0,40,21,13,math.pi*.62,math.pi*1.38,9,1); apse(0,62,30,9,-1.35,-.35,5,2); apse(0,62,30,9,.35,1.35,5,2)
t=At(0,31.5,0,4.); [box(t,'marble',(0,.16+.22*k,0),(6.4-1.2*k,.24,3.6-.9*k)) for k in range(3)]; box(t,'dstone',(0,1.15,0),(3.0,1.,1.3)); box(t,'marble',(0,1.70,0),(3.3,.14,1.5)); solid(t,0,0,2.4,1.2); [cyl(t,'plaster',(-1.2+.4*k,1.78,.2*(k%2)-.1),.05,.05,.2+.1*(k%3),6) or cyl(t,'lit',(-1.2+.4*k,2.0+.1*(k%3),.2*(k%2)-.1),.03,.0,.12,5) for k in range(7)]; PLACES.append(['glow',GX,7.2,32.])
t=At(-17,54,1.2,gy(H,-17,54)); box(t,'timber',(0,.9,0),(3.,.16,1.1)); [box(t,'timber',(a*1.35,.42,b*.4),(.14,.9,.14)) for a in(1,-1) for b in(1,-1)]; box(t,'iron',(.7,1.10,0),(.7,.26,.32)); box(t,'iron',(.7,1.28,0),(1.0,.12,.40)); cyl(t,'lit',(-.9,1.0,.1),.16,.10,.34,8); solid(t,0,0,1.6,.7); PLACES.append(['glow',GX-17,6.2,54.4])
TABLE=(17.5,56); t=At(*TABLE,-.35,gy(H,*TABLE)); box(t,'timber',(0,.78,0),(1.5,.12,6.4)); [box(t,'timber',(a*.6,.38,b*2.9),(.14,.78,.14)) for a in(1,-1) for b in(1,-1)]; solid(t,0,0,.8,3.2) # nine chairs. He laid it himself
CH=[(s*1.15,-2.4+1.6*k,s) for s in(1,-1) for k in range(4)]+[(0,-3.9,0)]
for k,(a,b,s) in enumerate(CH): r_=rot('y',0 if s==0 else -s*math.pi/2); [box(t,'wood',tuple(np.array([a,0,b])+r_@np.array(c)),q_,r_) for c,q_ in(((0,.46,0),(.46,.06,.46)),((0,.86,-.21),(.46,.8,.06)),((-.18,.23,-.18),(.06,.46,.06)),((.18,.23,-.18),(.06,.46,.06)),((-.18,.23,.18),(.06,.46,.06)),((.18,.23,.18),(.06,.46,.06)))]
[cyl(t,'plaster',(s*.45,.84,-2.4+1.6*k),.17,.20,.03,12) for s in(1,-1) for k in range(4)]; [cyl(t,'lit',(0,.86,z),.05,.04,.26,6) for z in(-1.6,.2,2.)]; PLACES.append(['glow',GX+TABLE[0],7.0,TABLE[1]*1.])
for x,z in((-6,86),(6,86),(-9,46),(9,46),(-6,20),(6,20),(74,46),(-76,72)): lamp_(x,z)
[tooth(x,z,w,h,int(x*3+z)) for x,z,w,h in((-36,74,2.2,6.),(35,76,2.4,7.),(-37,44,2.,5.),(37,38,2.2,6.),(22,28,1.8,4.6),(-24,28,2.,5.))]; rubble(0,60,30,34)
# the two side islands: a watch post, and a drowned bell tower
t=At(84,44,-1.9,gy(H,84,44)); [box(t,'dstone',(a*2.6,1.5,-.6),(.7,4.2,4.2)) or solid(t,a*2.6,-.6,.4,2.1) for a in(1,-1)]; box(t,'dstone',(0,1.5,-2.6),(5.6,4.2,.7)); solid(t,0,-2.6,2.7,.4); parch(t,0,3.4,1.3,5.4,2.2,.5); PLACES.append(['glow',GX+84,10.,44.])
t=At(-88,76,.5,gy(H,-88,76)); tower(t,16,5.4,1); solid(t,0,0,2.9,2.9); fly(-88,76,12,5,18,28,.9)
# ------------------------------------------------------------- the Eclipse Bridge: four rounds, eight platforms
for x,z in DISC: disc(At(x,z,0,4.6),'slab',9.,.05); [box(At(x+math.sin(a)*8.8,z+math.cos(a)*8.8,a,4.6),'dstone',(0,.06,0),(1.9,.2,.6)) for a in np.arange(30)*.2094]
PADS=[]
for k,(x,z) in enumerate(PAD):
    t=At(x,z,0,5.4); disc(t,'slab',8.,.05,40); [box(At(x+math.sin(a)*4.,z+math.cos(a)*4.,a,5.4),'marble',(0,.06,0),(1.0,.12,.22)) for a in np.arange(24)*.2618]; cyl(t,'marble',(0,.0,0),2.0,1.9,.30,24); cyl(t,'gold',(0,.29,0),1.35,1.35,.05,24); cyl(t,'slab',(0,.31,0),1.18,1.18,.05,24); PADS.append([x,z,0.])
    s=1 if x>0 else -1
    for j in range(5): a=s*(math.pi/2+(j-2)*.42); q=[9,5,11,4,8][(j+k)%5]; u=At(x+math.sin(a)*7.4,z+math.cos(a)*7.4,a,5.4); box(u,'dstone',(0,q/2-1,0),(1.1,q+2,1.1)); q>8 and cyl(u,'dstone',(0,q,0),.7,.03,2.6,4); solid(u,0,0,.6,.6); j in(1,2) and parch(At(x+math.sin(a+s*.21)*7.4,z+math.cos(a+s*.21)*7.4,a+s*.21,5.4),0,4.2,0,3.,2.,.42,cut=.75)
    lamp_(x-s*7.2,z+2.6,.9)
[lamp_(s*4.6,z+7.6,1.) for x,z in DISC for s in(1,-1)]
fly(0,-140,60,46,12,30,1.3)
# ------------------------------------------------------------- the terrace, and the gate that was broken from the inside
cx,cz=0,-300; disc(At(cx,cz,0,TY),'slab',22.,.05); [box(At(math.sin(a)*22.6,cz+math.cos(a)*22.6,a,TY),'dstone',(0,.08,0),(2.42,.3,1.4)) for a in np.arange(60)*math.tau/60]
for r_ in(7.,13.,18.): [box(At(math.sin(a)*r_,cz+math.cos(a)*r_,a,TY),'marble',(0,.03,0),(r_*.105,.07,.20)) for a in np.arange(60)*math.tau/60]
ANCH=[]
for k in range(8): a=k*math.tau/8+math.pi/8; x,z=math.sin(a)*15.4,cz+math.cos(a)*15.4; ANCH.append([x,z,a]); t=At(x,z,a,TY); cyl(t,'marble',(0,.01,0),1.5,1.45,.10,20); cyl(t,'gold',(0,.08,0),1.0,1.0,.04,20); cyl(t,'slab',(0,.09,0),.86,.86,.04,20)
for i in range(18):
    a=(i+.5)/18*math.tau; x,z=math.sin(a)*27,cz+math.cos(a)*27
    if abs(x)<8 and z>cz or z<cz-20: continue
    q=[12,5,9,13,4,8][i%6]; t=At(x,z,a,TY); box(t,'dstone',(0,q/2-1,0),(1.9,q+2,2.2)); q>8 and cyl(t,'dstone',(0,q,0),1.,.04,4.2,4); solid(t,0,0,1.,1.1); i%3==0 and parch(At(math.sin(a+.175)*27,cz+math.cos(a+.175)*27,a+.175,TY),0,q*.5,0,7.2,4.,.8,cut=.8)
G0=-343.; GR=15.; GYC=TY+12. # the shattered gate, thirty metres across
for k in range(46):
    a=k/46*math.tau
    if 2.55<a<3.75 or k in(5,6,33): continue
    t=At(0,G0,0,0); box(t,'dstone',(math.sin(a)*GR,GYC+math.cos(a)*GR,0),(2.25,3.0,3.2),rot('z',-a),ao=rnd.uniform(.8,1.)); box(t,'dstone',(math.sin(a)*(GR-1.5),GYC+math.cos(a)*(GR-1.5),1.),(1.9,.7,1.8),rot('z',-a)); k%5==0 and cyl(t,'dstone',(math.sin(a)*(GR+1.4),GYC+math.cos(a)*(GR+1.4),0),.7,.03,3.,4)
SOCK=[]
for k in range(8): a=-2.0+k*4.0/7; x,y=math.sin(a)*GR,GYC+math.cos(a)*GR; SOCK.append([x+GX,y,G0+2.]); t=At(0,G0,0,0); [beam(t,'gold',(x+math.sin(b)*1.15,y+math.cos(b)*1.15,1.7),(x+math.sin(b+.42)*1.15,y+math.cos(b+.42)*1.15,1.7),.20) for b in np.arange(15)*.419]
for s in(1,-1): # what is left of the west front, on both sides of it
    for j,(x,h_) in enumerate(((19,20),(25,13),(31,17),(37,9),(43,6))): t=At(s*x,G0+2+1.4*j,0,-6.); box(t,'dstone',(0,(h_+12)/2,0),(3.0,h_+12,3.4)); h_>10 and cyl(t,'dstone',(0,h_+12,0),1.7,.05,6.,6); j<4 and parch(At(s*(x+3),G0+2+1.4*j+.7,0,TY),0,h_*.35,0,4.2,3.,.8)
rubble(0,-336,20,16,1.5); fly(0,-330,70,26,TY+10,TY+36,1.7); [lamp_(s*5.,-270,1.,float(gh(s*5.,-270))) for s in(1,-1)]
# ------------------------------------------------------------- what he took: islands, near and far
for k,(x,z,y,r_) in enumerate(((-66,-20,8,8.),(70,-34,14,10.),(-88,-90,20,12.),(92,-104,10,11.),(-100,-170,26,14.),(104,-190,22,13.),(-78,-250,12,10.),(82,-262,18,11.),(-60,130,16,8.),(62,128,10,9.),(120,20,20,13.),(-130,20,24,14.))): ruin_isle(x,z,y,r_,k)
for k in range(26): a=rnd.uniform(0,6.28); q=rnd.uniform(170,330); ruin_isle(math.sin(a)*q,-120+math.cos(a)*q*.95,rnd.uniform(-6,60),rnd.uniform(9,24),k+40)
# ------------------------------------------------------------- where things may stand
TREES=[]; ROCKS=[]
for _ in range(2600):
    x,z=rnd.uniform(-110,110),rnd.uniform(-345,205); y=float(gh(x,z))
    if y<2.4 or ROAD[int(z+OZ),int(x+OX)]<4.5 or any(math.hypot(x-a,z-b)<c for a,b,c in((0,58,17),(0,-300,31),(0,32,9))) or any(math.hypot(x-a,z-b)<9 for a,b in PAD+DISC) or min(gy(H,x+3,z),gy(H,x-3,z),gy(H,x,z+3),gy(H,x,z-3))<2.: continue
    if rnd.random()<.25: s=rnd.uniform(.3,1.2); ROCKS.append([round(x+GX,2),round(y-.25*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
KEEP=[]; i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
for x,z,s in((-26,70,1.),(28,68,.9),(-29,48,.8),(26,42,.85),(76,54,.9),(-78,82,.8),(-14,180,.9),(16,180,.8),(-20,190,.7)): tree(rnd.choice([0,1]),x,z,s,2)
n=fb(60,690,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.7,1.2,sl)
al=(1-ss(1.,3.,ROAD+(n-.5)*2.4))*.7; al=np.maximum(al,(1-ss(14,22,np.hypot(X,Z-56)))*.6); al=np.maximum(al,(Z<-20)*.75); cob=np.clip(al*(1-rock),0,1); ash=np.clip(1-rock-cob,0,1)
W=np.stack([ash*0,rock,cob,ash],2); W/=np.maximum(1e-3,W.sum(2,keepdims=True)); (W*255.).astype(np.uint8).tofile(OUT+'layers.bin')
v=fb(9,693,4); base_=np.stack([.60+.12*v,.60+.12*v,.66+.13*v],2)*(.84+.22*n[:,:,None]); q=rock[:,:,None]; tint=base_*(1-q)+np.array([.46,.45,.50])*q; q=cob[:,:,None]; tint=tint*(1-q*.6)+np.array([.58,.57,.60])*q*.6
T4=np.concatenate([tint.clip(0,1),0*tint[:,:,:1]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); H.tofile(OUT+'heights.bin')
P8=np.zeros((0,8),np.uint8); cnt=np.zeros(2304,np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8.tobytes()); TOP.tofile(OUT+'tops.bin'); m=0
i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':[],'pads':g3(PADS),'ring':g3(RING),'anchors':g3(ANCH),'sock':SOCK,'gate':[GX,GYC,G0],'table':[TABLE[0]+GX,TABLE[1]],'isl':[[x+GX,z,a,b] for x,z,a,b,_ in ISL],'ways':[[a+GX,b,c+GX,d,w] for a,b,c,d,w in WAY],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[],'stream':[],'houses':[]},open(OUT+'exile.json','w'),separators=(',',':'))
vv=lambda x,z:round(float(gh(x,z)),2); print('trees',len(TREES),'rocks',len(ROCKS),'solids',len(SOL),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); print('gate',vv(0,178),'way',vv(0,130),'sanct',vv(0,58),vv(0,34),'bridge',vv(0,0),vv(0,-74),vv(0,-96),'pads',[vv(x,z) for x,z in PAD],'mid',vv(-18,-71),'arena',vv(0,-262),vv(0,-274),vv(0,-300),vv(0,-326),'side',vv(82,44),vv(-84,74),vv(55,50))
