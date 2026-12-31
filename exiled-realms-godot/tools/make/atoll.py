"""The Azure Archipelago: a sea that went out and did not come back. Saltwind Harbor, stranded boats, reefs that stand in the air, the Lost Galleon, and the Vault of the Tide.
Written to /home/claude/iraw. Tools come from valley.py, caldera.py, underworld.py, swamp.py, grove.py and badlands.py. It lies at x - 24000. North is -z. The water stands at -.55 when the tide is in, and 3.2 m lower while it is kept away: every road and every place that matters lies above -.45."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); rd=lambda n:open(HERE+'/%s.py'%n).read(); SRC,USRC,BSRC,GSRC,CSRC,KSRC=rd('valley'),rd('underworld'),rd('swamp'),rd('grove'),rd('caldera'),rd('badlands')
exec(SRC[:SRC.index('STREAM=curve')]); GX=-24000; OUT='/home/claude/iraw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(127); rnd=random.Random(127)
ROADS=[curve([(0,196),(5,160),(-5,126),(0,102),(0,30),(0,-36),(0,-66),(9,-104),(-7,-146),(5,-192),(0,-232),(0,-262),(0,-288)]),
 curve([(9,-104),(44,-112),(88,-120),(126,-120)]),curve([(-7,-146),(-56,-140),(-104,-134),(-138,-140)]),curve([(-6,41),(-24,41),(-52,42),(-74,50),(-108,60),(-150,64)]),curve([(6,45),(24,45),(52,46),(74,56),(114,82),(154,92)]),
 curve([(-150,64),(-186,34),(-204,0)]),curve([(126,-120),(160,-152),(176,-188)]),curve([(-138,-140),(-160,-180),(-190,-206)]),curve([(5,-192),(44,-208),(76,-216)]),curve([(114,82),(98,122),(72,146)]),curve([(-108,60),(-102,86),(-104,114)])]
CAT=(0,-300); YARD=(134,-124,-1.4); WRECK=(-156,-150,.9); TOWER=(-158,66,1.6); CAVE=(166,94,-1.9); POST=(70,150,-2.6); LOOK=[(-212,-8,2.),(-194,-210,1.2),(180,-198,-.9)]; FISH=(78,-224); COVE=(-104,124)
POOLS=[(96,-240,11),(58,-88,10),(-46,-104,9),(-116,16,10),(110,-72,9),(-34,124,9),(104,46,9),(-104,-172,10),(40,-176,9)]
ISLES=[(0,170,34,20,1.7),(134,-124,24,18,1.2),(-158,66,26,18,3.2),(166,94,24,18,2.0),(70,150,20,16,1.7),(-212,-8,18,16,12.),(-194,-210,18,16,13.),(180,-198,18,16,12.),(78,-224,13,12,.9),(-104,124,15,14,1.1),(-156,-150,24,16,.1),(-96,-60,15,12,2.6),(92,-40,14,13,3.4),(110,18,12,12,1.8),(-60,-206,13,13,2.4),(-236,110,24,22,9.),(236,150,26,22,10.),(248,-70,24,24,12.),(-250,-120,26,24,11.),(120,-300,24,22,9.),(-120,-306,26,22,10.),(-96,176,18,16,5.),(130,-62,9,9,.8),(-128,-10,9,9,.7)]
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def terrain():
    e=np.hypot(X/306,(Z+128)/322)+(fb(5,1240)-.5)*.16; b=fb(14,1203,4); n=(fb(30,1277,2)-.5)*2.4
    h=-1.95+(b-.5)*1.9+(fb(46,1209,3)-.5)*.7; bar=ss(.60,.74,fb(9,1211,3)); h=h*(1-bar)+(-.95+.35*b)*bar # sand banks
    reef=ss(.62,.68,fb(34,1215,3))*(1-ss(.8,.95,e)); h+=reef*(.8+1.1*b)*.7 # coral heads
    h-=ss(.80,1.08,e)*(5.2+3*b) # the real sea begins here
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    for x,z,r,f_,y in ISLES: # pale islands with steep, soft sides; the high ones have terraces
        q=np.hypot(X-x,Z-z)+(fb(17,1220+int(abs(x)),3)-.5)*r*.7; w=1-ss(r*.55,r+f_,q); t=y+.3; k=t*(w**(1.0 if y<4 else 1.25)); k=k if y<4 else np.floor(k/2.6)*2.6+2.6*ss(.10,.62,(k/2.6)%1.); h=np.where(w>0,np.maximum(h*(1-w)+k*w,h*(1-w)+min(y,1.2)*w*(w>.6)),h)
    for x,z,yw in(CAVE,TOWER): # a cliff behind each of these
        fx,fz=math.sin(yw),math.cos(yw); d=-((X-x)*fx+(Z-z)*fz); l=np.abs((X-x)*fz-(Z-z)*fx); k=(1-ss(13,22,l))*(1-ss(26,40,d)); h=np.where((d>7)&(k>.02),np.maximum(h,1.2+(13+3*fb(20,1255,3))*ss(7,13,d)*k),h) if (x,z)==CAVE[:2] else h
    flat(0,186,12,14,1.7); flat(*POST[:2],11,8,1.8); flat(*YARD[:2],15,8,1.2); flat(*WRECK[:2],17,9,.1); flat(*TOWER[:2],14,9,3.2); flat(*CAVE[:2],13,8,2.0); flat(*FISH,7,6,.8); flat(*COVE,7,7,1.)
    for x,z,_ in LOOK: flat(x,z,7,8,min(15,gy(h,x,z)))
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),6); w=1-ss(2.8,8.5,road); h=h*(1-w)+np.clip(hb,-.12,16)*w # causeways: always dry
    for x,z,q_ in POOLS: q=np.hypot(X-x,Z-z)+n*.8; k=(1-ss(q_*.45,q_+1.5,q))*np.where(road<9,ss(5,9,road),1); h=h*(1-k)+(-5.0)*k # deep holes that still have water in them
    # Saltwind Harbor stands on a quay
    q=np.maximum(np.abs(X)-53,np.maximum(Z-104,-37-Z)); w=1-ss(0,5.5,q+n*.5); m=1-ss(8,26,q); far=ss(7,14,road); h=h*(1-m*far)+np.minimum(h,-1.5)*m*far; h=h*(1-w)+1.4*w; w2=(1-ss(3.4,7,road))*(q>0)*(q<12); h=h*(1-w2)+np.maximum(h,1.4-1.5*np.clip(q/12,0,1))*w2
    # the Vault: an island of cut stone
    q=np.hypot(X,(Z+300)*1.02); w=1-ss(45,56,q+n*.4); h=h*(1-w)+.7*w; q2=np.hypot(X,Z+298); w=1-ss(35,36.5,q2); h=h*(1-w)+.7*w
    return h,road,np.where(h<-.55,0,60.)
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'slab':.5,'sandst':.40,'palest':.42,'azure':.55,'coral':.8,'bark':.6,'banner':.5,'hull':.6,'hullup':.6,'plaster':.4})
i=CSRC.index('# ------------------------------------------------------------- Emberforge'); exec(CSRC[i:CSRC.index('def brazier(')].replace("'basalt'","'plaster'").replace("'dstone'","'palest'").replace("'slate'","'azure'").replace("box(t,'dark',o(e*(w/2","box(t,'shutb',o(e*(w/2"))
i=USRC.index('def beam('); exec(USRC[i:USRC.index('def headframe(')])
i=BSRC.index('def lamp_('); exec(BSRC[i:BSRC.index('# ------------------------------------------------------------- Reedhaven')])
i=GSRC.index('def planks('); exec(GSRC[i:GSRC.index('# ------------------------------------------------------------- Glowfen')])
i=CSRC.index('def tower('); 
def rock_(t,c,s,mat='palest'): box(t,mat,c,s,rot('y',rnd.random()*3)@rot('x',rnd.uniform(-.3,.3)))
exec(KSRC[KSRC.index('def rarch('):KSRC.index('ARCHES=[')].replace("'redst'","'palest'"))
Q=lambda t,a,b:[float(q) for q in t.go(np.array([[a,0,b]]))[0][[0,2]]]
def hullf(L,B,D,roll,pitch,y0): # the skin of a boat, already tilted: side s, along u, up v
    c_,s_=math.cos(roll),math.sin(roll)
    def f(s,u,v,k=1.): # u 0 stern .. 1 bow
        n=(math.sin(min(1.,.20+u*.62)*math.pi)**.62)*(1-.98*max(0,(u-.72)/.28)**2.2); x=s*B/2*n*k*(math.sin(min(1.,v*1.15)*math.pi/2)**.62); y=D*v+D*.42*abs(2*u-1)**3*(.3+.7*v); z=(u-.5)*L
        x,y=x*c_-y*s_,x*s_+y*c_; return [x,y0+y+z*pitch,z]
    return f
def skiff(x,z,yaw,L=4.6,roll=.45,up=True): # one lies on the sand, the other one floats; the game shows only one of them
    for mat,y,rl in(('hull',gh(x,z)-.05,roll),)+((('hullup',-.72,0.),) if up else ()):
        t=At(x,z,yaw,y); f=hullf(L,L*.36,.72,rl,0.,.0)
        for s in(1,-1): [grid(t,mat,lambda u,v,s=s:f(s,u,v,k),12,4,flip=(s>0)^(k<1),two=mat) for k in(1.,)]
        grid(t,mat,lambda u,v:f(v*2-1,.06+.88*u,.34),10,3,two=mat); [box(t,mat,f(0,u,.62),(L*.33,.06,.26),rot('z',rl)) for u in(.3,.55)]
        for s in(1,-1): P_=[f(s,k/10,1.) for k in range(11)]; [beam(t,mat,P_[k],P_[k+1],.075) for k in range(10)]
    ring_(x,z,L*.24)
def sloop(x,z,yaw,L=9.5,roll=.5): # with a mast and a sail that waits
    for mat,sl,y,rl in(('hull','sailc',gh(x,z)-.12,roll),('hullup','sailup',-1.15,.03)):
        t=At(x,z,yaw,y); f=hullf(L,L*.33,1.7,rl,0.,0.); [grid(t,mat,lambda u,v,s=s:f(s,u,v),14,5,flip=s>0,two=mat) for s in(1,-1)]; grid(t,mat,lambda u,v:f(v*2-1,.04+.90*u,.78),12,3,two=mat)
        for s in(1,-1): P_=[f(s,k/12,1.) for k in range(13)]; [beam(t,mat,P_[k],P_[k+1],.11) for k in range(12)]
        a=np.array(f(0,.58,.8)); up=np.array([-math.sin(rl),math.cos(rl),0]); beam(t,mat,a,a+up*7.6,.17); beam(t,mat,a+up*1.5,a+up*1.5+[0,0,-L*.44],.10); grid(t,sl,lambda u,v:list(a+up*(1.6+5.6*v)+np.array([.35*math.sin(u*3.1)*(1-v),0,-L*.42*u*(1-v)])),7,7,two=sl); grid(t,sl,lambda u,v:list(a+up*(1.0+5.8*v)+np.array([.25*math.sin(u*3.1)*(1-v),0,L*.34*u*(1-v)])),5,6,two=sl); beam(t,mat,a+up*7.3,np.array(f(0,.98,1.05)),.03)
    ring_(x,z,L*.17); q=At(x,z,yaw); [ring_(*Q(q,0,b*L*.28),L*.12) for b in(1,-1)]
def coral(x,z,s=1.,mat=None): # fans, horns and brains
    t=At(x,z,rnd.random()*6,gh(x,z)-.08); k=rnd.randrange(3); m=mat or rnd.choice(['coral','coral','ochre'])
    if k==0: [beam(t,m,(0,0,0),(math.sin(a)*h*.55,h,math.cos(a)*.16),.10*s) or beam(t,m,(math.sin(a)*h*.3,h*.55,0),(math.sin(a+.5)*h*.62,h*.95,.1),.06*s) for a,h in((q*.42-1.05+rnd.uniform(-.1,.1),rnd.uniform(.7,1.35)*s) for q in range(6))]
    elif k==1: [cyl(t,m,(rnd.uniform(-.5,.5)*s,0,rnd.uniform(-.5,.5)*s),.13*s,.19*s,rnd.uniform(.3,1.0)*s,8) for _ in range(7)]
    else: r=.62*s; grid(t,m,lambda u,v:[math.sin(u*math.tau)*r*math.cos(v*1.57)*(1+.09*math.sin(u*50)),r*.72*math.sin(v*1.57)*(1+.06*math.sin(u*44+v*9)),math.cos(u*math.tau)*r*math.cos(v*1.57)*(1+.09*math.sin(u*50))],22,7,flip=True)
def cask(t,x,z,y=0.,mat='wood',s=1.): cyl(t,mat,(x,y,z),.30*s,.36*s,.45*s,10); cyl(t,mat,(x,y+.45*s,z),.36*s,.30*s,.45*s,10); [cyl(t,'iron',(x,y+q*s,z),.355*s,.355*s,.05,10) for q in(.18,.66)]
def net(t,x,z,w=2.6,h=1.7): [cyl(t,'timber',(x+a*w/2,-.2,z),.07,.06,h+.35,6) for a in(1,-1)]; beam(t,'timber',(x-w/2,h,z),(x+w/2,h,z),.07); grid(t,'web',lambda u,v:[x-w/2+w*u,h-h*.86*v-.22*math.sin(u*3.14)*(1-v),z+.25*math.sin(v*2.6)],6,4,two='web'); [cyl(t,'coral',(x-w/2+w*(k+.5)/5,h*.12,z+.12),.09,.09,.12,7) for k in range(5)]
# ------------------------------------------------------------- Saltwind Harbor
HOUSES=[(-14,68,math.pi/2,9,6.0),(14,70,-math.pi/2,8.4,6.0),(-14,54,math.pi/2,8,5.8),(15.5,53,-math.pi/2,11,7.2,2,'chart'),(-16.5,30,math.pi/2,13,8.2,2,'inn13'),(-14,12,math.pi/2,8.6,6.0),(14.5,20,-math.pi/2,8,6.0),(14.5,5,-math.pi/2,8,5.8),(-14,-4,math.pi/2,8,5.8),(-14,-19,math.pi/2,8,5.8),(14,-12,-math.pi/2,8.4,5.8),
 (-40,68,1.75,8.4,6.0),(-41,28,1.57,8,5.8),(-41,13,1.5,8.4,6.0),(-40,-3,1.4,8,5.8),(40,70,-1.8,8.4,6.0),(41,55,-1.65,8,5.8),(41,14,-1.5,8.6,6.0),(12.5,89,2.75,8.4,5.6),(-24,87,2.7,8,5.8),(24,88,-2.75,8.2,6.0),(41,29,-1.57,8,5.8),(-12,89.5,-2.75,8.0,5.6),(40,-1,-1.4,8,5.8),(-40,-19,1.3,8,5.8),(40,-17,-1.3,8,5.8)]
for k,q in enumerate(HOUSES): bhouse(*q[:5],*(q[5:] or ((2,) if k in(1,6,9,13,17,20) else (1,))))
for x,z in((-4.6,60),(4.6,45),(-4.6,40),(4.6,13),(-4.6,-8),(4.6,-20),(-4.6,-31),(4.6,78),(-31,50),(31.5,50),(-31,6),(31.5,8),(6,122),(-6,-80),(13,-108),(-11,-140),(9,-176),(-5,-206),(5,-246),(60,48),(-62,46)): lamp_(x,z)
STALLS=[(8.2,36,-1.7),(8.4,29.5,-1.5),(-8.2,40.5,1.6),(-8,20,1.4)]
for n_,(x,z,yw) in enumerate(STALLS): # the fish market, without fish: rope, shells, salt, and one very old lobster
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.6,.1,1.2)); box(t,'shutb',(0,.4,.5),(2.5,.75,.06)); [box(t,'timber',(a*1.45,1.3,b*1.0),(.12,2.7,.12)) for a in(1,-1) for b in(1,-1)]; grid(t,'linenw' if n_%2 else 'shutb',lambda u,v:[(u*2-1)*1.75,2.75-.16*math.sin(u*3.14)-.75*v,-1.2+2.5*v],8,5,two='linenw'); solid(t,0,0,1.3,.65); [cyl(t,rnd.choice(['coral','linenw']),(-1.05+i%5*.52,.85,-.25+(i//5)*.45),.17,.13,rnd.uniform(.08,.2),8) for i in range(10)]
t=At(0,36,0); cyl(t,'palest',(0,-.2,0),2.3,2.2,.75,20); cyl(t,'dark',(0,.50,0),1.9,1.9,.07,20); cyl(t,'palest',(0,.3,0),.55,.42,2.2,12); cyl(t,'palest',(0,2.5,0),1.05,.30,.35,14); [beam(t,'azure',(0,2.8,0),(math.sin(a)*.55,3.7+.2*(k%2),math.cos(a)*.55),.13) for k,a in enumerate(np.linspace(0,6.28,7)[:-1])]; cyl(t,'gold',(0,2.8,0),.24,.12,1.15,8); ring_(0,36,2.35) # a fountain that has nothing to say
for a in np.arange(-34,104,6.9): # bollards and rope along the quay
    for s in(1,-1):
        if abs(a-43)<7: continue
        cyl(At(s*51.4,a,0),'palest',(0,0,0),.22,.18,.75,9); beam(At(0,0,0,0.),'timber',(s*51.4,2.05,a),(s*51.4,2.05,min(a+6.9,103)),.05)
def pier(x0,z0,x1,z1): planks(x0,z0,x1,z1,3.0,1.25,True,.10); L=math.hypot(x1-x0,z1-z0); yw=math.atan2(x1-x0,z1-z0); t=At((x0+x1)/2,(z0+z1)/2,yw,0.); top(t,0,0,1.5,L/2,lambda a,b:np.full(a.shape,1.33-0*gh((x0+x1)/2,(z0+z1)/2))) if 0 else [top(At(x0+(x1-x0)*k/8,z0+(z1-z0)*k/8,yw),0,0,1.5,L/14,lambda a,b,k=k:np.full(a.shape,1.33-gh(x0+(x1-x0)*k/8,z0+(z1-z0)*k/8))) for k in range(9)]
PIERS=[(53,22,78,18),(53,-14,80,-22),(-53,20,-79,14),(-53,-16,-76,-28),(26,-38,30,-62),(-28,-38,-34,-60),(54,78,76,86)]
for p in PIERS: pier(*p); t=At(p[2],p[3],math.atan2(p[2]-p[0],p[3]-p[1]),1.25); cask(t,1.,-.8,.1); lamp_(p[2]-.2,p[3],1.,1.25) if 0 else None
for x,z,yw,L in((70,30,1.2,10),(72,6,1.9,8.6),(-70,2,-1.3,10.4),(-66,30,-1.9,9),(40,-56,.5,9.6),(-44,-54,-.4,9),(68,96,1.9,9),(88,-6,.7,11)): sloop(x,z,yw,L,rnd.choice([-.5,.5,.42]))
SK=[(62,-32,.6),(-62,-36,2.),(-86,18,1.),(16,-58,2.4),(-14,-66,.4),(60,62,2.2),(-68,74,.3),(26,122,1.1),(-30,120,2.),(100,-96,.8),(-90,-116,1.9),(30,-164,.2),(-34,-170,2.6),(120,40,1.),(-130,90,2.2),(-60,-100,.9),(52,-82,2.),(144,116,.4),(-118,-168,1.4),(96,-176,2.2)]
for x,z,yw in SK: skiff(x,z,yw,rnd.uniform(4.,5.6),rnd.choice([-.5,.46,.55]))
for x,z in((-25,58),(25,38),(-25,-12),(26,-6),(45,42),(-46,50),(-25,72)): t=At(x,z,rnd.random()*3); net(t,0,0); cask(t,1.9,.4); cask(t,2.5,.1)
ARCHES=[(6,150,.1,16,11),(-6,-130,1.6,17,11),(60,-114,1.75,16,10),(-128,62,1.3,16,11),(94,68,-1.1,16,10),(-88,-136,1.55,15,11),(150,-138,.7,15,12),(-30,-250,.9,18,12),(34,-256,-.8,16,10)]
for a in ARCHES: rarch(*a)
# ------------------------------------------------------------- the places
x,z,yw=YARD; t=At(x,z,yw) # the boatyard: a ferry on its slip, with no sail and nowhere to go
for a in(-3,-1,1,3): [beam(t,'timber',(s*2.6,0,a*1.7-1),(s*1.2,1.5,a*1.7-1),.24) for s in(1,-1)]
f=hullf(13,4.4,2.5,0.,0.,1.0); tt=At(*Q(t,0,-1),yw); [grid(tt,'wood',lambda u,v,s=s:f(s,u,v),16,6,flip=s>0,two='timber') for s in(1,-1)]; grid(tt,'wood',lambda u,v:f(v*2-1,.04+.9*u,.8),12,3,two='timber'); P_=lambda s:[f(s,k/14,1.) for k in range(15)]; [beam(tt,'azure',P_(s)[k],P_(s)[k+1],.16) for s in(1,-1) for k in range(14)]; beam(tt,'timber',(0,2.6,1.4),(0,12.2,1.4),.26); beam(tt,'timber',(-2.6,9.6,1.4),(2.6,9.6,1.4),.16); solid(tt,0,0,2.2,6.2)
for s in(1,-1): box(t,'timber',(s*7.4,2.2,-4),(.24,4.6,.24)); box(t,'timber',(s*7.4,2.2,1.4),(.24,4.6,.24)); box(t,'wood',(s*7.4,1.0,-1.3),(.18,1.9,5.4)); solid(t,s*7.4,-1.3,.3,2.9)
[cask(t,-5.6+.8*k,5.2+.3*(k%2)) for k in range(4)]; [beam(t,'wood',(4.2+.35*k,.2+.3*(k%2),4.),(4.2+.35*k,.2+.3*(k%2),8.6),.28) for k in range(6)]; solid(t,5.1,6.3,1.2,2.4); lamp_(*Q(t,-3.4,7.4))
x,z,yw=WRECK; t=At(x,z,yw) # the Lost Galleon: she lies on her side with her back broken
f=hullf(34,10,8.2,.24,.03,-1.2)
for s in(1,-1):
    for a,b in(((0.,.47),(.545,1.)) if s>0 else ((0.,.40),(.40,.47),(.545,1.))): grid(t,'wood',lambda u,v,s=s,a=a,b=b:f(s,a+(b-a)*u,v),14,8,flip=s>0,two='timber',uvs=(4,3))
[beam(t,'timber',f(s,u,v0/8),f(s,u,(v0+1)/8),.34) for u in(.475,.50,.525,.545) for s in(1,-1) for v0 in range(1,8 if u<.49 or u>.53 else 6)]; [grid(t,'wood',lambda u,v,a=a,b=b:f(v*2-1,a+(b-a)*u,.80),10,4,two='timber') for a,b in((.03,.47),(.55,.94))]
for s in(1,-1): PP=[f(s,k/24,1.02) for k in range(25)]; [beam(t,'timber',PP[k],PP[k+1],.30) for k in range(24) if not 10<k<14]; [beam(t,'timber',f(s,k/24,1.02),f(s,k/24,1.14),.12) for k in range(25) if not 10<k<14]
def hut_(u0,u1,h): # the stern castle, two floors of windows that nobody lights
    A=[f(-1,u0,.95,.9),f(1,u0,.95,.9),f(1,u1,.95,.9),f(-1,u1,.95,.9)]; A=[np.array(q) for q in A]; up=np.array([-math.sin(.24),math.cos(.24),0])*h
    for i in range(4): p,q=A[i],A[(i+1)%4]; [grid(t,'wood',lambda u,v,p=p,q=q:list(p+(q-p)*u+up*v),6,4,flip=fl,two='timber') for fl in(0,1)]; beam(t,'timber',p,p+up*1.08,.26); beam(t,'azure',p+up,q+up,.24)
    grid(t,'wood',lambda u,v:list(A[0]+(A[1]-A[0])*u+(A[3]-A[0])*v+up),5,5,two='timber'); [box(t,'dark',list(A[0]+(A[1]-A[0])*k+up*.5+np.array([0,0,-.08])),(.75,.95,.12),rot('z',.24)) for k in(.2,.5,.8)]
hut_(.02,.20,3.0); up=np.array([-math.sin(.24),math.cos(.24),0])
for u,h,brk in((.32,13.,1),(.66,15.,0)): a=np.array(f(0,u,.8)); beam(t,'timber',a,a+up*h*(.62 if brk else 1),.42); brk or [beam(t,'timber',a+up*q+[-w_,-.24*w_,0],a+up*q+[w_,.24*w_,0],.20) for q,w_ in((6.,4.2),(11.,3.))]; brk or [grid(t,'linenw',lambda u_,v,q=q,w_=w_:list(a+up*(q-3.6*v*(1-.28*abs(math.sin(u_*17))))+np.array([(u_*2-1)*w_*.95,(u_*2-1)*w_*.23,.7*math.sin(v*2.8)])),12,6,two='linenw') for q,w_ in((6.,4.2),(11.,3.))]
b_=np.array(f(0,.99,1.05)); beam(t,'timber',b_,b_+[0,2.2,6.],.26); q=Q(t,6.5,2.); beam(At(*q,yw+.7),'timber',(0,.3,-5),(0,.7,6),.36); [solid(t,-1.0,b,3.6,6.2) for b in(-10.4,9.4)]; solid(t,-1.6,0,1.2,3.)
[cask(At(*Q(t,a,b),0),0,0) for a,b in((6.,-6),(6.9,-5.3),(5.6,7.),(8.,9.))]; [rock_(t,(rnd.uniform(5,12),.1,rnd.uniform(-10,10)),(rnd.uniform(.4,1.),.4,rnd.uniform(.4,1.)),'wood') for _ in range(9)]; lamp_(*Q(t,9.5,-3.))
x,z,yw=TOWER; t=At(*Q(At(x,z,yw),0,-5.),yw) # the navigation tower, white and blue; its lamp has burned for eleven years
for r0,r1,y,h,m in((4.4,3.7,-.6,5.6,'plaster'),(3.7,3.35,5.0,3.2,'azure'),(3.35,2.75,8.2,5.6,'plaster'),(2.75,2.55,13.8,2.6,'azure'),(2.55,2.3,16.4,3.2,'plaster'),(3.3,3.4,19.6,.35,'palest')): cyl(t,m,(0,y,0),r0,r1,h,22)
cyl(t,'lit',(0,20.2,0),1.35,1.35,2.1,14); [beam(t,'iron',(math.sin(a)*1.7,19.9,math.cos(a)*1.7),(math.sin(a)*1.7,22.5,math.cos(a)*1.7),.10) for a in np.linspace(0,6.28,9)[:-1]]; cyl(t,'azure',(0,22.4,0),2.3,.2,1.7,16); [beam(t,'iron',(math.sin(a)*3.2,19.9,math.cos(a)*3.2),(math.sin(a)*3.2,20.9,math.cos(a)*3.2),.07) for a in np.linspace(0,6.28,15)[:-1]]
box(t,'dark',(0,1.1,4.15),(1.5,2.4,.5)); box(t,'palest',(0,2.5,4.2),(2.3,.35,.7)); [box(t,'palest',(s*.95,1.1,4.2),(.3,2.5,.7)) for s in(1,-1)]; ring_(*Q(t,0,0),4.5); [box(t,'dark',(math.sin(a)*(3.55-.03*k),6.8+3.2*k,math.cos(a)*(3.55-.18*k)),(.6,1.,.6),rot('y',a)) for k,a in((0,.8),(1,-.5),(2,.3),(3,1.))]; lamp_(*Q(t,3.8,7.)); q=Q(t,0,0); PLACES.append(['lamp',q[0]+GX,23,q[1]])
x,z,yw=CAVE; t=At(x,z,yw) # a sea cave, dry for the first time
box(t,'dark',(0,2.0,-8.6),(7.,5.2,.6)); [rock_(t,(math.sin(a)*4.6,1.6+3.6*math.cos(a),-8.+rnd.uniform(-.4,.6)),(2.7,2.4,2.8)) for a in np.linspace(-1.8,1.8,11)]; solid(t,0,-8.6,5.4,.9)
for k in range(5): c=At(*Q(t,-6+3*k,-3.+1.2*(k%2)),k*.8); box(c,'timber',(0,.35,0),(1.1,.7,.7)); box(c,'iron',(0,.36,0),(1.14,.10,.74)); box(c,'timber',(0,.75,0),(1.1,.14,.7)); solid(c,0,0,.6,.4)
[coral(*Q(t,rnd.uniform(-9,9),rnd.uniform(-6,5)),rnd.uniform(.5,1.)) for _ in range(9)]; lamp_(*Q(t,5.,3.))
x,z,yw=POST; t=At(x,z,yw) # the last letter box: letters come here that nobody has opened
[box(t,'palest',(s*3.0,1.2,-.6),(.5,2.6,4.2)) for s in(1,-1)]; box(t,'palest',(0,1.2,-2.7),(6.5,2.6,.5)); [solid(t,s*3.,-.6,.3,2.1) for s in(1,-1)]; solid(t,0,-2.7,3.2,.3); gable(t,2.4,3.9,2.8,1.6,-.6); [box(t,'timber',(-2.2+.63*(k%8),.45+.55*(k//8),-2.3),(.58,.50,.45)) for k in range(24)]; [box(t,'linenw',(-2.2+.63*(k%8)+rnd.uniform(-.1,.1),.40+.55*(k//8),-2.05),(.34,.22,.05),rot('z',rnd.uniform(-.3,.3))) for k in range(24) if k%5!=3]; lamp_(*Q(t,4.2,2.4))
c=At(*Q(t,-4.6,2.6),yw+.3); box(c,'shutb',(0,.75,0),(.62,1.5,.5)); cyl(c,'shutb',(0,1.5,0),.33,.24,.2,10); box(c,'dark',(0,1.18,.26),(.38,.07,.03)); solid(c,0,0,.35,.3)
for x,z,yw in LOOK: t=At(x,z,yw); [cyl(t,'palest',(a*2.2,-.8,b*2.2),.24,.20,4.6,9) for a in(1,-1) for b in(1,-1)]; box(t,'palest',(0,.10,0),(5.6,.5,5.6)); cyl(t,'azure',(0,3.7,0),3.9,.3,2.0,18); top(t,0,0,2.8,2.8,lambda a,b:np.full(a.shape,.35)); lamp_(x+3.9*math.sin(yw+.8),z+3.9*math.cos(yw+.8),1.)
# ------------------------------------------------------------- the Vault of the Tide
q_=39.
for k in range(48): # a ring of cut stone, broken in places; there is one gate
    a=k/48*math.tau
    if abs(math.sin(a)*q_)<6.6 and math.cos(a)>0: continue
    h=rnd.choice([5.2,6.4,6.4,3.4,7.2]); t=At(math.sin(a)*q_,-298+math.cos(a)*q_,a,.3); box(t,'palest',(0,h/2-.3,0),(5.35,h,1.7)); box(t,'sandst',(0,h-.2,0),(5.5,.4,2.0)); k%4==0 and [cyl(t,'palest',(0,-.3,-1.5),.75,.62,8.2,12),cyl(t,'azure',(0,7.9,-1.5),1.0,.75,.5,12)]; solid(t,0,-.3,2.75,1.2)
t=At(0,-256.5,0); [cyl(t,'palest',(s*5.6,-.4,0),1.25,1.05,9.4,14) for s in(1,-1)]; [ring_(s*5.6,-256.5,1.3) for s in(1,-1)]; box(t,'palest',(0,9.2,0),(14.6,1.2,2.4)); box(t,'azure',(0,10.0,0),(13.4,.4,2.2)); [cyl(t,'gold',(-3+2*k,8.1,1.25),.42,.42,.12,14) for k in range(4)]
t=At(0,-329,0); r=9.2 # the round door of bronze, and behind it, the sea
grid(t,'palest',lambda u,v:[math.cos(u*math.pi)*(r+1.6*v),max(-.4,math.sin(u*math.pi)*(r+1.6*v)),1.2-2.8*v],30,4,two='palest'); grid(t,'copper',lambda u,v:[math.cos(u*math.pi)*r*v,math.sin(u*math.pi)*r*v,.55+.35*(1-v*v)],30,8,two='copper'); [box(t,'gold',(math.cos(a)*r*.52,math.sin(a)*r*.52,.95),(r*.9,.36,.30),rot('z',a)) for a in(.35,.96,1.57,2.18,2.79)]; [cyl(t,'gold',(math.cos(a)*r*.86,math.sin(a)*r*.86-.3,.75),.5,.5,.6,10) for a in np.linspace(.2,2.94,9)]
wheel(t,(0,3.4,1.9),1.9,'gold'); solid(t,0,-.8,10.4,1.9); [box(t,'palest',(s*(12.2+1.*k),1.6-.35*k,2-1.2*k),(2.2,4.2-.7*k,2.2)) for s in(1,-1) for k in range(3)]
FALL=[]
for k in range(3): a=-.5+.5*k; [box(At(math.sin(a+math.pi)*22,-298+math.cos(a+math.pi)*22,0),'sandst',(0,.05,0),(2.4,.3,2.4)) for _ in(0,)]
for k,a in enumerate((.9,-.9,2.0,-2.0)): x,z=math.sin(a)*27,-298+math.cos(a)*27; t=At(x,z,a+math.pi); cyl(t,'palest',(0,-.2,0),1.4,1.2,.9,14); cyl(t,'azure',(0,.7,0),.55,.4,1.6,10); cyl(t,'gold',(0,2.3,0),.2,.75,.5,12); ring_(x,z,1.3); PLACES.append(['lamp',x+GX,2.9,z])
for _ in range(1300): # reefs that stand in the air
    x,z=rnd.uniform(-300,300),rnd.uniform(-430,205); y=gh(x,z); y<-.75 and y>-3.4 and ROAD[int(z+OZ),int(x+OX)]>7 and not(abs(x)<84 and -66<z<106 and rnd.random()<.6) and coral(x,z,rnd.uniform(.8,2.3))
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-298,50),(0,-256,14)]+[(x,z,17) for x,z,_ in(YARD,WRECK,TOWER,CAVE)]+[(x,z,8) for x,z,_ in LOOK]+[(x,z,3.2) for x,z,_ in STALLS]+[(x,z,5) for x,z,_ in SK]+[(70,150,11),(2,172,8),(78,-224,8),(-104,124,8)]+[(x,z,11) for x,z,*_ in ARCHES]
i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
for x,z in((-23,46),(23,46),(-23,-10),(24,14),(-47,56),(47,38),(-47,4),(-26,20),(47,-8),(7,98),(-7,99)): tree(rnd.choice([0,1]),x,z,rnd.uniform(.7,.95),4)
for _ in range(16000):
    x,z=rnd.uniform(-300,300),rnd.uniform(-400,205); i,j=int(x+OX),int(z+OZ); y=H[j,i]
    if not(.55<y<17) or not ok(x,z,1.6,4.2,.7) or (abs(x)<56 and -44<z<106): continue
    k=rnd.random(); k=0 if k<.42 else 1 if k<.72 else 2; tree(k,x,z,rnd.uniform(.75,1.25),5.2 if k<2 else 3.)
ROCKS=[]
for _ in range(4200):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ)
    if -3.<H[j,i]<17 and rnd.random()<.16 and ROAD[j,i]>3.6 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<56 and -44<z<104): s=rnd.uniform(.4,2.6)*rnd.uniform(.5,1.2); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.22*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,1190,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.55,.95,sl+(fb(20,1191,3)-.5)*.3); town=((np.abs(X)<50)&(Z>-38)&(Z<100)).astype(np.float32); path=1-ss(1.8,3.8,ROAD+(n-.5)*2.4); cob=np.clip((np.abs(X)<4.6+n*1.6)*town*(.35+n)*.9,0,1).astype(np.float32); green=ss(.75,1.5,H+(n-.5)*.9)*(1-path)*(1-.7*town)*(1-rock)
rock=rock*(1-cob); left=np.clip(1-rock-cob,0,1); W=np.stack([left*.85*green,rock,cob,left*(1-.85*green)],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
v=fb(9,1193,4); wet_=1-ss(-1.4,-.2,H); rib=.5+.5*np.sin((X*.35+Z*.9+(fb(12,1198,3)-.5)*34)*1.1); base_=np.stack([.84+.05*v,.74+.06*v,.56+.08*v],2)*(.80+.22*n[:,:,None]); sea=np.stack([.46+.10*v,.54+.10*v,.45+.10*v],2)*(.74+.16*rib[:,:,None]+.12*n[:,:,None]); q=wet_[:,:,None]; tint=base_*(1-q)+sea*q; al=(ss(.52,.66,fb(26,1199,3))*wet_)[:,:,None]*.75; tint=tint*(1-al)+np.array([.20,.36,.22])*al
r_=rock[:,:,None]; tint=tint*(1-r_)+np.array([.80,.72,.60])*r_*(.66+.4*n[:,:,None]); c_=cob[:,:,None]; tint=tint*(1-c_)+np.array([.80,.74,.64])*c_*(.8+.3*n[:,:,None]); g_=(green*.75)[:,:,None]; tint=tint*(1-g_)+np.array([.50,.66,.32])*g_
dep=np.clip((-.55-H)/1.2,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.4,0,1))*(1-rock)*(H>.6)*(1-.9*town)
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-4 if 5<c<20 else 1.5)**2]=0
CNT=620000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); keep=(R.random(CNT)<clear[j,i]*green[j,i]*.95)&(H[j,i]<17); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); gr=green[j,i]; kd=np.where(gr>.4,np.where(u<.6,0,6),np.where(u<.66,0,np.where(u<.9,1,7))); S=R.uniform(.34,.72,m); warm=np.clip(.45-.2*gr+R.uniform(-.1,.1,m),0,1); br=R.uniform(.78,1.0,m); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'spots':g3([YARD,WRECK,TOWER,CAVE,POST]),'looks':g3(LOOK),'falls':[],'isles':[[x+GX,z,r,y] for x,z,r,_,y in ISLES],'arches':[[x+GX,z,a_,w] for x,z,a_,w,_ in ARCHES],'skiffs':g3(SK),'piers':[[a+GX,b,c+GX,d] for a,b,c,d in PIERS],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'atoll.json','w'),separators=(',',':'))
v=lambda x,z:round(gh(x,z),2); print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); print('street',v(0,36),'hall',v(0,-300),'gate',v(0,-250),'spots',[v(x,z) for x,z,_ in(YARD,WRECK,TOWER,CAVE,POST)],'looks',[v(x,z) for x,z,_ in LOOK],'road low',min(gh(*p) for r in ROADS for p in r),'bed',v(66,-40),v(-60,-90))
pass
