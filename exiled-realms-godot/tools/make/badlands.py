"""The Shattered Badlands: red canyons in layers, Copperledge on its two shelves of rock, old rails, a new river that fell from the sky, and the Broken Quarry.
Written to /home/claude/kraw. Tools come from valley.py, caldera.py, underworld.py, swamp.py and grove.py. It lies at x - 22000. North is -z."""
import os
HERE=os.path.dirname(os.path.abspath(__file__)); rd=lambda n:open(HERE+'/%s.py'%n).read(); SRC,USRC,BSRC,GSRC,CSRC=rd('valley'),rd('underworld'),rd('swamp'),rd('grove'),rd('caldera'); JSRC=rd('jungle')
exec(SRC[:SRC.index('STREAM=curve')]); GX=-22000; OUT='/home/claude/kraw/'; os.makedirs(OUT,exist_ok=True); R=np.random.default_rng(113); rnd=random.Random(113)
Y0,Y1=1.4,4.2 # the street, and the shelf
STREAM=curve([(-118,-200),(-122,-160),(-104,-110),(-70,-74),(0,-64),(70,-72),(140,-54),(230,-66),(345,-40)])
CREEK=[STREAM]; LAKES=[(-116,-224,20,1.9),(96,128,9,1.0)]
ROADS=[curve([(0,196),(-6,150),(5,122),(0,102),(0,30),(0,-36),(0,-66),(-8,-104),(6,-146),(-6,-192),(0,-232),(0,-262),(0,-288)]),
 curve([(-8,-104),(-44,-118),(-88,-136),(-128,-134)]),curve([(6,-146),(56,-142),(104,-140),(140,-150)]),curve([(6,41),(24,41),(52,42),(70,48),(104,56),(152,64)]),curve([(-6,45),(-24,45),(-52,46),(-70,54),(-112,80),(-160,92)]),
 curve([(152,64),(186,34),(206,-2)]),curve([(-128,-134),(-160,-158),(-176,-190)]),curve([(104,-140),(150,-190),(188,-206)]),curve([(-6,-192),(-44,-206),(-78,-214)]),curve([(-112,80),(-96,122),(-70,146)]),curve([(104,56),(100,84),(104,112)])]
CAT=(0,-300); YARD=(-134,-130,1.2); LIFT=(158,-158,-2.2); SEAM=(158,66,-1.6); GALL=(-168,94,1.9); CHAPEL=(-68,150,2.6); LOOK=[(212,-10,-2.),(194,-210,-1.2),(-180,-198,.9)]
EARS=[(-30,-128),(64,-136),(-14,-214),(96,62),(-96,66),(164,-184)] # stones that listen
def gy(h,x,z): return float(h[int(z+OZ),int(x+OX)])
def strata(h,lay,lo,hi): q=h/lay; f=np.floor(q); return (f+ss(lo,hi,q-f))*lay
def terrain():
    e=np.hypot(X/298,(Z+128)/316)+(fb(5,1140)-.5)*.32; b=fb(7,1103,4); far=ss(64,104,np.hypot(X,Z-34))*ss(60,104,np.hypot(X,Z+298)); h=2.0+(b-.42)*10+(fb(26,1109,3)-.5)*1.8
    mes=ss(.555,.60,fb(9,1137,3))*far; mh=9+13*fb(18,1139,2); h+=mes*strata(mh,3.6,0,.28); r2=1-np.abs(fb(10,1131,4)*2-1); h+=ss(.80,.93,r2)*far*strata(6+6*fb(24,1133,2),3.2,0,.3) # tables of rock, and long fins
    m=ss(.80,1.0,e); cl=24+32*fb(9,1121,4); h=h*(1-m)+(h+strata(cl,6.2,0,.24))*m # the walls of the canyon, in layers
    for x,z,r,A in((212,-10,28,13),(194,-210,28,13),(-180,-198,28,13)): h+=A*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r))
    h=np.maximum(h,.9+.3*b)
    def flat(x,z,r,f_,y):
        nonlocal h; w=1-ss(r,r+f_,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(0,186,12,20,1.6); flat(*CHAPEL[:2],12,12,1.8)
    for x,z,_ in(YARD,LIFT,SEAM,GALL): flat(x,z,14,14,min(4.5,max(1.4,gy(h,x,z))))
    for x,z,_ in LOOK: flat(x,z,6,8,min(24,gy(h,x,z)))
    for x,z in EARS: flat(x,z,5,9,min(4.,gy(h,x,z)))
    for (x,z,yw),W_,A in((LIFT,13,15),(GALL,14,11),(SEAM,15,9),(YARD,12,8)): # a cliff behind each of these
        fx,fz=math.sin(yw),math.cos(yw); d=-((X-x)*fx+(Z-z)*fz); l=np.abs((X-x)*fz-(Z-z)*fx); k=(1-ss(W_,W_+9,l))*(1-ss(30,46,d)); h=np.where((d>7)&(k>.02),np.maximum(h,1.2+strata((A+3*fb(20,1155,3))*ss(7,14,d),3.,0,.3)*k),h)
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),7); w=(1-ss(3.5,9,road)); h=h*(1-w)+np.clip(hb,1.,14)*w
    n=(fb(30,1177,2)-.5)*2.4; s=np.full(X.shape,400.,np.float32)
    q=seg(STREAM)+n*.5; bank=1-ss(3.4,13,q); h=h*(1-bank)+np.minimum(h,.7)*bank; k=(1-ss(1.6,3.6,q))*np.where(road<5,ss(1.5,4.5,road),1); h=h*(1-k)+(-1.35)*k; s=np.minimum(s,q)
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,Z-z)+n*1.3; bank=1-ss(r+2,r+13,q); h=h*(1-bank)+np.minimum(h,.6)*bank; k=1-ss(r*.7,r+1.6,q); h=h*(1-k)+(-d)*k; s=np.minimum(s,np.maximum(q-r,0))
    d=-(Z+242); l=np.abs(X+118); side=1-ss(20,34,l); k=side*(1-ss(24,44,d)); h=np.where((d>0)&(k>.02),np.maximum(h,.8+(27+5*fb(20,1156,3))*ss(0,2.4,d)*k),h) # where the river comes down
    # Copperledge: a street, and a shelf of rock on both sides
    a=np.abs(X); w=(1-ss(48,62,a))*(1-ss(0,12,np.maximum(Z-100,-38-Z))); zr=np.where(X>0,41,45); rp=1-ss(2.8,4.4,np.abs(Z-zr)); y=Y0+(Y1-Y0)*(ss(27.2,31.2,a)*(1-rp)+ss(18,33,a)*rp); h=h*(1-w)+y*w
    # the quarry: a floor, and steps as high as a house
    q=np.hypot(X,(Z+298)*1.05)+n*.4; st=1.2+3.5*np.clip(np.floor((q-37)/8.5)+ss(0,.16,((q-37)/8.5)%1.),0,6); w=(1-ss(80,104,q)); cor=np.where(Z>-298,ss(8,13,a),1); y=1.2+(st-1.2)*cor; h=h*(1-w)+np.where(q<37,1.2,y)*w; k=(1-ss(3.5,8,road))*w; h=h*(1-k)+np.minimum(h,1.3)*k
    return h,road,s
H,ROAD,STR=terrain(); H=H.astype(np.float32)
i=SRC.index('def gh(x,z)'); exec(SRC[i:SRC.index('# ------------------------------------------------------------- the village of Moonpetal')])
SC.update({'slab':.5,'redst':.42,'sandst':.40,'copper':.55,'fall':1,'crys_c':.4,'crys_v':.4,'crys_r':.4,'bark':.6,'banner':.5})
i=CSRC.index('# ------------------------------------------------------------- Emberforge'); exec(CSRC[i:CSRC.index('def brazier(')].replace('gable(','cgable(').replace("'basalt'","'redst'").replace("'dstone'","'sandst'").replace("'slate'","'copper'"))
i=USRC.index('def shard('); exec(USRC[i:USRC.index('def gable(')]); i=USRC.index('def beam('); exec(USRC[i:USRC.index('# the lift station')].replace("'slab'","'wood'"))
i=BSRC.index('def gable('); exec(BSRC[i:BSRC.index('def boat(')].replace("'reed',V/2-.2","'copper',V/2-.2"))
i=GSRC.index('def planks('); exec(GSRC[i:GSRC.index('# ------------------------------------------------------------- Glowfen')])
i=JSRC.index('def fall('); exec(JSRC[i:JSRC.index('def ruin(')].replace("mat='dstone'","mat='redst'"))
Q=lambda t,a,b:[float(q) for q in t.go(np.array([[a,0,b]]))[0][[0,2]]]
def rails(pts,mat='iron',skip=lambda x,z:False): # two rails on sleepers; here and there one is missing
    d=0.; L_=0.
    for (ax,az),(bx,bz) in zip(pts[:-1],pts[1:]):
        L=math.hypot(bx-ax,bz-az); u=((bx-ax)/L,(bz-az)/L); yw=math.atan2(*u)
        while d<L:
            x,z=ax+u[0]*d,az+u[1]*d
            if not skip(x,z): box(At(x,z,yw+rnd.uniform(-.05,.05)),rnd.choice(['timber','wood']),(0,.03,0),(1.75,.11,.24),ao=rnd.uniform(.7,1.))
            d+=.95
        d-=L; k=max(1,round(L/3.2))
        for i in range(k):
            p,q=[(ax+u[0]*L*j/k,az+u[1]*L*j/k) for j in(i,i+1)]
            if skip(*p) or skip(*q): continue
            for s in(1,-1): a=(p[0]+u[1]*s*.52,p[1]-u[0]*s*.52); b=(q[0]+u[1]*s*.52,q[1]-u[0]*s*.52); t=At(0,0,0,0.); beam(t,mat,(a[0],gh(*a)+.14,a[1]),(b[0],gh(*b)+.14,b[1]),.075)
def cart(x,z,yaw,load=None,tip=0.):
    t=At(x,z,yaw); r_=rot('z',tip); [cyl(t,'iron',(a*.56,.34,b*.5),.05,.05,.02,3) for a in(1,-1) for b in(1,-1)]
    for a in(1,-1):
        for b in(1,-1): grid(t,'iron',lambda u,v:[a*(.50+.10*v),.36+math.sin(u*math.tau)*.26*(1-0*v),b*.5+math.cos(u*math.tau)*.26],10,1,two='iron')
    box(t,'iron',(0,.50,0),(.9,.12,1.5),r_); [box(t,'timber',(a*.56,.92,0),(.10,.75,1.6),r_@rot('z',-a*.16)) for a in(1,-1)]; [box(t,'timber',(0,.92,b*.78),(1.1,.75,.10),r_) for b in(1,-1)]; [box(t,'iron',(0,y_,0),(1.30,.06,1.72),r_) for y_ in(.64,1.24)]; solid(t,0,0,.65,.85)
    if load: [shard(t,(rnd.uniform(-.35,.35),1.0,rnd.uniform(-.5,.5)),rnd.uniform(.35,.7),.13,load,rnd.uniform(-.7,.7),rnd.random()*6) if load.startswith('crys') else rock_(t,(rnd.uniform(-.35,.35),1.15,rnd.uniform(-.5,.5)),(.45,.35,.5)) for _ in range(6)]
def adit(x,z,yaw,w=3.2,h=3.,y=None,lit=True): # a door into the mountain
    t=At(x,z,yaw,y); box(t,'dark',(0,h/2-.2,-.5),(w,h+.4,.3)); 
    for k in range(3): d=.9-k*.7; [box(t,'timber',(s*(w/2+.12*k*0),h/2-.2,d),(.34,h+.4,.34),rot('z',s*.05)) for s in(1,-1)]; box(t,'timber',(0,h+.1,d),(w+.9,.38,.38),rot('z',rnd.uniform(-.03,.03)))
    [box(t,'wood',(rnd.uniform(-.1,.1),h+.40,1.0-k*.34),(w+.5,.08,.3)) for k in range(5)]; [rock_(t,(s*(w/2+1.0),rnd.uniform(.2,h),rnd.uniform(-.4,.5)),(1.6,1.5,1.5)) for s in(1,-1) for _ in range(3)]; rock_(t,(0,h+1.1,-.2),(w+1.6,1.6,2.)); solid(t,0,-.4,w/2+1.4,.5); [solid(t,s*w/2,.4,.2,.9) for s in(1,-1)]
    if lit: box(t,'iron',(w/2-.1,h-.35,1.15),(.03,.4,.03)); cyl(t,'lit',(w/2-.1,h-.95,1.15),.12,.14,.36,8); q=Q(t,w/2-.1,1.6); PLACES.append(['lamp',q[0]+GX,2.2,q[1]])
def ear(x,z): # a man of stone who has only ears
    a=math.atan2(-x,-z-120); t=At(x,z,a); cyl(t,'redst',(0,-.4,0),.72,.52,1.7,9); cyl(t,'redst',(0,1.2,0),.52,.66,1.0,9); cyl(t,'redst',(0,2.15,0),.26,.30,.3,8); grid(t,'redst',lambda u,v:[math.sin(u*math.tau)*.40*math.sin(v*math.pi),2.82-.48*math.cos(v*math.pi)*-1,math.cos(u*math.tau)*.38*math.sin(v*math.pi)],12,8)
    for s in(1,-1): cyl_=[(.10,.40),(.34,.52),(.46,.72)]; grid(t,'copper',lambda u,v:[s*(.34+.55*v),2.85+math.sin(u*math.tau)*(.07+.42*v**1.6),math.cos(u*math.tau)*(.07+.42*v**1.6)],12,4,two='dark')
    ring_(x,z,.75)
# ------------------------------------------------------------- Copperledge
HOUSES=[(-14,68,math.pi/2,9,6.0),(14,70,-math.pi/2,8.4,6.0),(-14,54,math.pi/2,8,5.8),(15.5,53,-math.pi/2,11,7.2,2,'gemhouse'),(-16.5,30,math.pi/2,13,8.2,2,'inn12'),(-14,12,math.pi/2,8.6,6.0),(14.5,20,-math.pi/2,8,6.0),(14.5,5,-math.pi/2,8,5.8),(-14,-4,math.pi/2,8,5.8),(-14,-18,math.pi/2,8,5.8),(14,-12,-math.pi/2,8.4,5.8),
 (-40,66,1.75,8.4,6.0),(-41,28,1.57,8,5.8),(-41,13,1.5,8.4,6.0),(-40,-2,1.4,8,5.8),(40,68,-1.8,8.4,6.0),(41,55,-1.65,8,5.8),(41,14,-1.5,8.6,6.0),(12,88,2.75,8.4,5.6),(-22.5,86,2.7,8,5.8),(22.5,87,-2.75,8.2,6.0),(41,28,-1.57,8,5.8),(-12.5,88,-2.75,8.0,5.6),(40,0,-1.4,8,5.8),(-40,-17,1.3,8,5.8),(40,-14,-1.3,8,5.8)]
for k,q in enumerate(HOUSES):
    if len(q)>5 or k in(0,6,9,13,17,20): bhouse(*q[:5],*(q[5:] or (1,)))
    else: shouse(*q[:5],**({'col':rnd.choice(['wood','timber'])}))
for s in(1,-1): # logs that hold the shelf up
    for z0,z1 in((-34,(41 if s>0 else 45)-5.6),((41 if s>0 else 45)+5.6,98)):
        n_=max(1,round((z1-z0)/5.)); 
        for i in range(n_):
            a,b=z0+(z1-z0)*i/n_,z0+(z1-z0)*(i+1)/n_
            for xx in(28.2,29.4,30.6): beam(At(0,0,0,0.),'timber',(s*xx,gh(s*xx,a)+.16,a),(s*xx,gh(s*xx,b)+.16,b),.36)
            cyl(At(s*28.0,a,0),'timber',(0,-.6,0),.17,.15,1.7,7); cyl(At(s*31.4,a,0),'timber',(0,-.4,0),.12,.10,1.5,7); beam(At(0,0,0,0.),'timber',(s*31.4,gh(s*31.4,a)+.95,a),(s*31.4,gh(s*31.4,b)+.95,b),.10) if i%3 else None
for x,z in((-4.6,60),(4.6,45),(-4.6,40),(4.6,13),(-4.6,-8),(4.6,-20),(-4.6,-31),(4.6,78),(-34,50),(34.5,46),(-34,6),(34.5,8),(6,122),(-6,-80),(-13,-108),(12,-140),(-11,-176),(5,-206),(-5,-246)): lamp_(x,z)
STALLS=[(8.2,36,-1.7),(8.4,29.5,-1.5),(-8.2,39.5,1.6),(-8,20,1.4)]
for n_,(x,z,yw) in enumerate(STALLS): # gems, tools, and felt for boots
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.6,.1,1.2)); box(t,'timber',(0,.4,.5),(2.5,.75,.06)); [box(t,'timber',(a*1.45,1.3,b*1.0),(.12,2.7,.12)) for a in(1,-1) for b in(1,-1)]; gable(t,2.6,2.1,1.6,1.1,'copper'); solid(t,0,0,1.3,.65); [shard(t,(-1.05+i%5*.52,.85,-.25+(i//5)*.45),rnd.uniform(.2,.4),.07,['crys_c','crys_v','crys_r'][i%3],rnd.uniform(-.3,.3)) if n_<2 else cyl(t,rnd.choice(['hay','red','ochre']),(-1.05+i%5*.52,.85,-.25+(i//5)*.45),.18,.15,.14,8) for i in range(10)]
t=headframe(0,36,0,11.,True); ring_(0,36,2.6) # the square: the first shaft, shut
box(t,'wood',(0,.36,0),(4.6,.10,4.6)); cyl(t,'gold',(0,5.0,0),.62,.34,.75,12); cyl(t,'linenw',(0,4.7,0),.40,.52,.4,10) # its bell, stuffed with wool
HEAD=[[x+GX,z] for x,z in((0,36),(0,-330),(158,-158))]
main=ROADS[0]; rails([p for p in main if -286<p[1]<-36],skip=lambda x,z:abs(z+64)<6 or -122<z<-112) # from the shaft to the quarry; ten metres are gone
rails([(p[0],p[1]) for p in ROADS[1] if p[0]<-12]); rails([p for p in ROADS[2] if p[0]>12]); rails([(20,-30),(8,-33),(2.5,-38)])
cart(2.6,-42,.2,'crys_c'); cart(-6.4,-116,1.2,'rock',.5); cart(10.6,-150,.4,'crys_r'); cart(-60,-126.5,1.3); cart(76,-138.6,1.6,'rock')
CROSS=[]
for c in CREEK:
    for r in ROADS:
        for (ax,az),(bx,bz) in zip(r[:-1],r[1:]):
            d=[math.hypot((ax+bx)/2-x,(az+bz)/2-z) for x,z in c]; k=int(np.argmin(d))
            if d[k]<4.2 and all(math.hypot(ax-x,az-z)>14 for x,z in CROSS):
                CROSS.append((ax,az)); L=math.hypot(bx-ax,bz-az); u=((bx-ax)/L,(bz-az)/L); mx,mz=(ax+bx)/2,(az+bz)/2; y=max(gh(mx+u[0]*q,mz+u[1]*q) for q in(-5.4,0,5.4)); planks(mx-u[0]*5.6,mz-u[1]*5.6,mx+u[0]*5.6,mz+u[1]*5.6,3.6,y,True,.10,.22); yw=math.atan2(*u); t=At(mx,mz,yw,y); [beam(t,'timber',(s*1.9,-2.6,q),(s*1.5,.0,q),.24) for s in(1,-1) for q in(-3.2,0,3.2)]; [beam(t,'timber',(s*1.75,-1.6,q),(s*1.55,-.1,q+3.),.14) for s in(1,-1) for q in(-3.2,0)]
def rarch(x,z,yaw,w,h,th=2.6): # an arch that only the wind has built
    t=At(x,z,yaw,gh(x,z)-1.2); s_=[rnd.uniform(.82,1.2) for _ in range(40)]
    def f(u,v): a=v*math.pi; k=th*(.62+.38*abs(math.cos(a))**1.5)*s_[int(v*24)]*(1+.12*math.sin(5*u*math.tau+v*9)); c=(-math.cos(a)*w/2,math.sin(a)**.75*h,.5*math.sin(v*7)); n_=(-math.cos(a),math.sin(a)); return [c[0]+n_[0]*math.sin(u*math.tau)*k*.6,c[1]+n_[1]*math.sin(u*math.tau)*k*.6,c[2]+math.cos(u*math.tau)*k*.62]
    grid(t,'redst',f,14,24,uvs=(1,1)); [ring_(*Q(t,s*w/2,0),th*.8) for s in(1,-1)]
ARCHES=[(-7,146,.1,15,11),(5,-140,1.7,16,10),(-60,-126,1.75,15,10),(128,60,1.3,15,11),(-90,66,-1.1,15,10),(96,-140,1.55,14,11)]
for a in ARCHES: rarch(*a)
# ------------------------------------------------------------- the four places
x,z,yw=YARD; t=At(x,z,yw) # the timber yard
for k in range(3):
    for i in range(5-k): beam(t,'timber',(-7.6+i*.62+k*.3,.3+.52*k,-5.),(-7.6+i*.62+k*.3,.3+.52*k,.6),.50)
solid(t,-6.4,-2.2,1.8,3.); adit(*Q(t,1.,-7.2),yw); [box(t,'timber',(a*2.0+5.6,1.4,b*1.6-2.),(.16,2.9,.16)) for a in(1,-1) for b in(1,-1)]; q=Q(t,5.6,-2.); c_=At(*q,yw); gable(c_,2.7,2.7,2.2,1.2,'copper'); box(c_,'wood',(0,.8,0),(3.2,.12,1.1)); solid(c_,0,0,1.7,.6); lamp_(*Q(t,2.8,4.6)); cart(*Q(t,-1.6,3.6),yw+1.3,'rock')
x,z,yw=LIFT; t=headframe(*Q(At(x,z,yw),0,-3.),yw,14.); t=At(x,z,yw) # the hanging lift: a tower against the cliff, and a ledge above
adit(*Q(t,-7.,-7.),yw); box(t,'iron',(4.4,.7,.8),(.7,1.4,.5)); [beam(t,'iron',(4.4+d,1.3,.8),(4.4+d*1.6,2.0,1.05),.06) for d in(-.18,0,.18)]; solid(t,4.4,.8,.4,.3); lamp_(*Q(t,-3.6,4.4)); cart(*Q(t,7.4,3.),yw+.4)
x,z,yw=SEAM; t=At(x,z,yw) # the blue seam: the cliff has crystals in it
for k in range(16): a=rnd.uniform(-13,13); q=Q(t,a,-8.4-rnd.random()*1.6); cluster(q[0],q[1],rnd.uniform(.7,1.7),['crys_c','crys_c','crys_v'][k%3],5)
adit(*Q(t,3.,-7.4),yw); cart(*Q(t,-4.,2.),yw+1.7,'crys_c'); [rock_(t,(rnd.uniform(-10,11),.2,rnd.uniform(-5,5)),(rnd.uniform(.6,1.6),rnd.uniform(.4,1.),rnd.uniform(.5,1.2))) for _ in range(9)]
x,z,yw=GALL; t=At(x,z,yw) # the old gallery, opened too late: twenty-six rows of marks
adit(*Q(t,0,-7.2),yw,4.2,3.6); box(t,'sandst',(-6.2,1.3,-5.6),(4.6,2.9,.7)); box(t,'sandst',(-6.2,2.85,-5.6),(5.,.25,.9)); solid(t,-6.2,-5.6,2.4,.45); [box(t,'dark',(-8.1+.155*k,1.9-.42*(k//26 if False else 0)-(k%3)*.0,-5.23),(.035,.52,.03)) for k in range(26)]; [box(t,'dark',(-8.1+.155*k,1.15,-5.23),(.035,.42,.03)) for k in range(0,26,2)]
for k in range(7): a=(k-3)*1.25; cyl(t,'copper',(a,0,-3.+.5*abs(k-3)*.6),.34,.05,.34,10); cyl(t,'lit',(a,.34,-3.+.5*abs(k-3)*.6),.05,.04,.10,6); 
lamp_(*Q(t,5.,2.))
x,z,yw=CHAPEL; t=At(x,z,yw) # a small stone room without a roof, where people go to make noise
[box(t,'sandst',(s*3.4,1.1,0),(.6,2.4,6.4)) for s in(1,-1)]; box(t,'sandst',(0,1.5,-3.2),(7.4,3.2,.6)); [solid(t,s*3.4,0,.35,3.2) for s in(1,-1)]; solid(t,0,-3.2,3.7,.35); [box(t,'wood',(0,.45,b),(3.4,.12,.45)) for b in(-.6,.8,2.2)]; beam(t,'timber',(-3.4,3.2,-1.4),(3.4,3.2,-1.4),.24); cyl(t,'gold',(0,2.2,-1.4),.42,.22,.55,12); cyl(t,'linenw',(0,2.0,-1.4),.26,.34,.3,9)
yb=max(gh(-118,-247),20); t=At(-118,-242,0.,0.); fall(t,(0,yb+.15,1.6),17,yb+1.0,2.2); fall(t,(2.,yb+.05,2.4),9,yb+1.0,2.); [box(t,'redst',(a,yb-.2+rnd.uniform(-.2,.2),rnd.uniform(-.2,.5)),(rnd.uniform(2.2,3.2),rnd.uniform(1.,1.7),4.6),rot('y',rnd.uniform(-.2,.2))) for a in np.arange(-13,13.1,2.2)]; [rock_(t,(s*(9.6+1.2*k),yb*(.12+.22*k),1.8+.4*(k%2)),(2.8,3.2,2.6)) for s in(1,-1) for k in range(4)]
FALL=[(-118,-242,0.,8.5,yb)]
# ------------------------------------------------------------- the Broken Quarry
t=headframe(0,-330,0,19.); t2=At(0,-330,0); [beam(t2,'timber',(s*2.6,.2,2.6),(s*1.6,9.5,2.0),.22) for s in(1,-1)]; [beam(t2,'timber',(-s*2.5,.8,2.7),(s*2.0,6.5,2.3),.16) for s in(1,-1)]; [solid(t2,s*3.1,0,.3,3.) for s in(1,-1)]; solid(t2,0,-2.6,2.6,.3)
box(t2,'iron',(4.9,.7,1.6),(.8,1.4,.6)); [beam(t2,'iron',(4.9+d,1.3,1.6),(4.9+d*1.6,2.1,1.9),.07) for d in(-.2,0,.2)]; solid(t2,4.9,1.6,.45,.35)
f_=At(-24,-306,.6); [beam(f_,'timber',(a*1.8,.4+.5*(b+1),-6),(a*.9,.9+.5*(b+1),7.),.36) for a in(1,-1) for b in(1,-1)]; [beam(f_,'timber',(-1.7+.25*k,.6+.12*k,-4+3*k),(1.7-.2*k,1.6,-3.4+3*k),.18) for k in range(4)]; wheel(f_,(0,1.5,8.2),1.5); solid(f_,0,0,1.9,7.) # the first tower, as it fell
for a,r_ in((-1.05,36.5),(1.0,36.8),(-1.9,36.6),(1.85,36.6)): adit(math.sin(a)*r_,-298+math.cos(a)*r_/1.05,a+math.pi,3.4,3.1,1.2,abs(a)<1.5)
for k in range(9): a=k*.7+.35; q=(math.sin(a)*33,-298+math.cos(a)*31); abs(q[0])>9 and q[1]<-262+20 and cluster(q[0],q[1],rnd.uniform(.6,1.2),rnd.choice(['crys_c','crys_v','crys_r']),4)
cart(13,-292,.7,'rock',.4); cart(-14,-272,2.,'crys_v'); cart(17,-312,1.1)
t=At(0,-250,0); [box(t,'timber',(s*5.4,2.6,0),(.55,6.4,.55)) for s in(1,-1)]; box(t,'timber',(0,5.9,0),(12.6,.6,.6)); box(t,'wood',(0,4.9,.1),(7.6,1.2,.16)); [solid(t,s*5.4,0,.3,.3) for s in(1,-1)]; [box(t,'dark',(-2.6+.75*k,4.9,.2),(.42 if k not in(3,4,5) else .20,.18,.04)) for k in range(8)] # the board over the gate says it in knocks
for x,z,yw in LOOK: t=At(x,z,yw); [cyl(t,'timber',(a*2.2,-.8,b*2.2),.18,.14,5.4,7) for a in(1,-1) for b in(1,-1)]; box(t,'wood',(0,.32,0),(5.2,.16,5.2)); gable(t,4.2,3.0,3.0,1.5,'copper'); top(t,0,0,2.6,2.6,lambda a,b:np.full(a.shape,.42)); lamp_(x+3.8*math.sin(yw+.8),z+3.8*math.cos(yw+.8),1.)
for x,z in EARS: ear(x,z)
# ------------------------------------------------------------- where things may stand
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-298,46),(0,-250,12),(0,-330,12)]+[(x,z,17) for x,z,_ in(YARD,LIFT,SEAM,GALL)]+[(x,z,8) for x,z,_ in LOOK]+[(x,z,3.2) for x,z,_ in STALLS]+[(x,z,8) for x,z in CROSS]+[(-68,150,11),(2,168,6)]+[(x,z,11) for x,z,*_ in ARCHES]+[(x,z,6) for x,z in EARS]+[(-118,-230,16),(0,-117,9)]
i=SRC.index('def ok(x,z,r'); exec(SRC[i:SRC.index('for r in ROADS[:1]: # blossom avenue')])
for x,z in((-22,50),(22,40),(-22,-10),(23,-4),(-47,46),(47,34),(-47,4),(22,30),(47,-6)): tree(rnd.choice([0,0,1]),x,z,rnd.uniform(.7,.95),4)
den=fb(13,1160,3)
for _ in range(9000):
    x,z=rnd.uniform(-345,345),rnd.uniform(-475,220); i,j=int(x+OX),int(z+OZ)
    if rnd.random()>(den[j,i]-.34)*1.7 or not ok(x,z,1.8,4.6,.5) or (abs(x)<56 and -44<z<104): continue
    k=rnd.random(); k=0 if k<.34 else 1 if k<.52 else 2; tree(k,x,z,rnd.uniform(.75,1.35),7. if k<2 else 3.4)
ROCKS=[]
for _ in range(4200):
    x,z=rnd.uniform(-335,335),rnd.uniform(-465,205); i,j=int(x+OX),int(z+OZ)
    if -.5<H[j,i]<40 and rnd.random()<.26 and ROAD[j,i]>3.6 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP) and not(abs(x)<56 and -44<z<104): s=rnd.uniform(.4,2.6)*rnd.uniform(.5,1.2); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.22*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
n=fb(60,1190,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.55,.95,sl+(fb(20,1191,3)-.5)*.3); town=((np.abs(X)<50)&(Z>-38)&(Z<100)).astype(np.float32); path=1-ss(1.8,3.8,ROAD+(n-.5)*2.4); cob=np.clip((np.abs(X)<4.6+n*1.6)*town*(.35+n)*.9,0,1).astype(np.float32); green=np.clip(1-ss(1,9,STR),0,1)*(H>-.3)*(1-path)
rock=rock*(1-cob); left=np.clip(1-rock-cob,0,1); W=np.stack([left*.30*green,rock,cob,left*(1-.30*green)],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
v=fb(9,1193,4); warp=(fb(8,1194,3)-.5)*5; lay_=.5+.5*np.sin((H+warp)*2.1)*np.sin((H+warp)*.83+1); base_=np.stack([.80+.10*v,.50+.10*v,.36+.08*v],2)*(.80+.26*n[:,:,None]); base_*=(1+.10*path[:,:,None]); rc=np.array([.72,.33,.22])*(1-lay_[:,:,None])+np.array([.98,.62,.44])*lay_[:,:,None]; r_=rock[:,:,None]; tint=base_*(1-r_)+rc*r_*(.80+.3*n[:,:,None]); c_=cob[:,:,None]; tint=tint*(1-c_)+np.array([.80,.62,.50])*c_*(.8+.3*n[:,:,None]); g_=(green*.7)[:,:,None]; tint=tint*(1-g_)+np.array([.46,.46,.26])*g_
dep=np.clip((-.55-H)/1.2,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
clear=(1-np.clip(ROAD<2.4,0,1))*(1-rock)*(H>-.1)*(1-.9*town)
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-4 if 5<c<20 else 1.5)**2]=0
CNT=620000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); keep=(R.random(CNT)<clear[j,i]*np.maximum(green[j,i]*.95,.16*ss(.46,.66,fb(28,1195,2)[j,i])))&(H[j,i]<24); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px); u=R.random(m); gr=green[j,i]; kd=np.where(gr>.4,np.where(u<.6,0,6),np.where(u<.66,0,np.where(u<.9,1,7))); S=R.uniform(.34,.72,m); warm=np.clip(1.-.7*gr+R.uniform(-.1,.1,m),0,1); br=R.uniform(.78,1.0,m); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes()); TOP.tofile(OUT+'tops.bin')
POND=[]; i=SRC.index("f=open(OUT+'mesh.bin'"); exec(SRC[i:SRC.index("json.dump({'meshes':L}")])
json.dump({'meshes':L},open(OUT+'mesh.json','w')); g3=lambda l:[[x+GX,z,y] for x,z,y in l]
json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'spots':g3([YARD,LIFT,SEAM,GALL]),'looks':g3(LOOK),'falls':[[x+GX,z,yw,W,A] for x,z,yw,W,A in FALL],'ears':[[x+GX,z] for x,z in EARS],'heads':HEAD,'cross':[[round(x+GX,1),round(z,1)] for x,z in CROSS],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::3]],'stalls':g3(STALLS),'houses':[[q[0]+GX,q[1],q[2],q[3],q[4]] for q in HOUSES]},open(OUT+'badland.json','w'),separators=(',',':'))
v=lambda x,z:round(gh(x,z),2); print('trees',len(TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); print('street',v(0,36),'shelf',v(38,20),v(-38,20),'ramp',v(26,41),'hall',v(0,-300),'gate',v(0,-250),'river',v(0,-64),'spots',[v(x,z) for x,z,_ in(YARD,LIFT,SEAM,GALL)],'looks',[v(x,z) for x,z,_ in LOOK],'cross',CROSS,'fall',yb,'ears',[v(*q) for q in EARS])
from collections import Counter
c=Counter(); [c.update({q['mat']:q['I'][1]//3}) for q in L]; print(c)
