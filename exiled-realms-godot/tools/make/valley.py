"""Cherry Blossom Valley: land, water, village, shrine, cathedral, trees and plants, all made here. Everything is written to /home/claude/vraw.
The valley lies at x - 2000, so it never touches the first land. North is -z."""
import numpy as np, cv2, json, math, random
R=np.random.default_rng(7); rnd=random.Random(7); N=768; OX,OZ=384,512; GX=-2000; OUT='/home/claude/vraw/'
def noise(cells,seed,n=N):
    r=np.random.default_rng(seed); a=r.random((cells+3,cells+3)).astype(np.float32); m=cv2.resize(a,(int(n*(cells+3)/cells),)*2,interpolation=cv2.INTER_CUBIC); return m[:n,:n]
def fbm(cells,seed,o=4): s=0;w=0
def fb(c,seed,o=4,n=N):
    s=np.zeros((n,n),np.float32); a=1.;t=0.
    for i in range(o): s+=a*noise(c*2**i,seed+i,n); t+=a; a*=.5
    return s/t
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
X,Z=np.meshgrid(np.arange(N)-OX,np.arange(N)-OZ); X=X.astype(np.float32);Z=Z.astype(np.float32)
def seg(pts,X=X,Z=Z):
    d=np.full(X.shape,1e9,np.float32)
    for (ax,az),(bx,bz) in zip(pts[:-1],pts[1:]):
        vx,vz=bx-ax,bz-az; t=np.clip(((X-ax)*vx+(Z-az)*vz)/(vx*vx+vz*vz),0,1); d=np.minimum(d,np.hypot(X-ax-vx*t,Z-az-vz*t))
    return d
def curve(p,n=8): # smooth line through points
    p=[p[0]]+p+[p[-1]]; o=[]
    for i in range(1,len(p)-2):
        a,b,c,d=[np.array(q,float) for q in p[i-1:i+3]]
        for k in range(n): t=k/n; o.append(tuple(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)))
    return o+[tuple(map(float,p[-1]))]
STREAM=curve([(-345,-120),(-240,-96),(-160,-60),(-70,-44),(0,-36),(74,-46),(150,-20),(240,8),(345,46)])
LAKES=[(-128,-6,19,2.1),(104,-104,21,2.3),(-76,-196,18,2.0),(168,62,34,3.4)] # three mirror ponds, and the big hidden lake
ROADS=[curve([(0,196),(6,150),(-5,112),(0,84),(0,30),(0,-36),(0,-62),(0,-92),(0,-124),(0,-150)]),
 curve([(0,-150),(-14,-186),(8,-220),(0,-252),(0,-282)]), curve([(-30,26),(-70,18),(-104,8)]), curve([(0,-90),(44,-94),(82,-98)]), curve([(-10,-176),(-34,-188),(-56,-194)]),
 curve([(34,30),(80,48),(118,60)]), curve([(80,48),(130,110),(196,126)]), curve([(-70,18),(-130,62),(-196,92)]), curve([(44,-94),(90,-160),(150,-196)])]
VIL=(0,36); SHR=(0,-140); CAT=(0,-300)
def terrain():
    e=np.hypot(X/300,(Z+128)/318)+ (fb(5,40)-.5)*.34; b=fb(7,3,4); h=1.0+ (b-.42)*9+(fb(24,9,3)-.5)*1.6
    ridge=1-np.abs(fb(9,21,5)*2-1); h+=ss(.86,1.28,e)*(34+52*ridge)
    hill=lambda x,z,r,H: H*np.exp(-((X-x)**2+(Z-z)**2)/(2*r*r)); h+=hill(200,128,34,20)+hill(-204,96,32,16)+hill(154,-200,30,13)+hill(-150,-130,34,12)+hill(96,-250,40,15)+hill(-120,-290,40,16)
    h=np.maximum(h,.55+.2*b)
    def flat(x,z,r,f,y): # a level place with a soft edge
        nonlocal h; w=1-ss(r,r+f,np.hypot(X-x,Z-z)); h=h*(1-w)+y*w
    flat(*VIL,64,26,1.0); flat(*SHR,26,20,2.2); flat(*CAT,30,22,1.6); flat(0,186,12,20,1.4)
    road=np.minimum.reduce([seg(r) for r in ROADS]); hb=cv2.GaussianBlur(h,(0,0),7); w=1-ss(3.5,11,road); h=h*(1-w)+hb*w
    s=seg(STREAM); n=(fb(30,77,2)-.5)*2.4; bank=1-ss(6,24,s+n); h=h*(1-bank)+np.minimum(h,.5)*bank; k=1-ss(3.0,8.5,s+n); h=h*(1-k)+(-2.0)*k
    for x,z,r,d in LAKES:
        q=np.hypot(X-x,Z-z)+n*1.4; bank=1-ss(r+3,r+20,q); h=h*(1-bank)+np.minimum(h,.55)*bank; k=1-ss(r*.55,r+4,q); h=h*(1-k)+(-d)*k
    nk=(np.abs(X)<2.6)&(np.abs(Z+37)<13); arch=.55+1.15*np.cos(np.clip((Z+37)/12.5,-1,1)*math.pi/2); h=np.where(nk,arch,h) # the neck of land inside the bridge
    return h,road,s
H,ROAD,STR=terrain(); H=H.astype(np.float32)
def gh(x,z): a=np.clip(x+OX,0,N-1.01);b=np.clip(z+OZ,0,N-1.01);i=int(a);j=int(b);u=a-i;v=b-j; return float((H[j,i]*(1-u)+H[j,i+1]*u)*(1-v)+(H[j+1,i]*(1-u)+H[j+1,i+1]*u)*v)
# ---------------------------------------------------------------- meshes
M={} # (material, tile) -> lists
SC={'stone':.55,'dstone':.45,'timber':.95,'lattice':.95,'wood':.75,'jroof':.50,'plaster':.36,'jplast':.3,'lacq':.95,'lit':1,'flame':1,'iron':1,'dark':1,'moonw':1,'thatch':.62,'linenw':1,'gold':1}
def put(mat,P,Nn,UV,I,A=None):
    c=P.mean(0); k=(mat,int(c[0]//64),int(c[2]//64)); m=M.setdefault(k,{'P':[],'N':[],'U':[],'A':[],'I':[],'n':0}); m['P'].append(P);m['N'].append(Nn);m['U'].append(UV*SC.get(mat,1));m['A'].append(np.ones(len(P)) if A is None else A);m['I'].append(np.asarray(I)+m['n']);m['n']+=len(P)
class At: # a place with a turn
    def __init__(s,x,z,yaw,y=None,k=1.): s.x,s.z,s.yaw=x,z,yaw; s.y=gh(x,z) if y is None else y; c,q=math.cos(yaw),math.sin(yaw); s.B=np.array([[c,0,q],[0,1,0],[-q,0,c]]); s.k=k
    def go(s,P): return (P*s.k)@s.B.T+np.array([s.x,s.y,s.z])
    def dr(s,V): return V@s.B.T
def rot(ax,a): c,s=math.cos(a),math.sin(a); return {'x':np.array([[1,0,0],[0,c,-s],[0,s,c]]),'y':np.array([[c,0,s],[0,1,0],[-s,0,c]]),'z':np.array([[c,-s,0],[s,c,0],[0,0,1]])}[ax]
def box(t,mat,c,s,r=None,ao=1.,shade=True):
    P=[];Nn=[];U=[];I=[];A=[]; h=np.array(s)/2
    for ax in range(3):
        for sg in(-1,1):
            n=np.zeros(3);n[ax]=sg;u=np.zeros(3);u[(ax+1)%3]=1;v=np.cross(n,u); 
            if ax==0: u,v=np.array([0,0,1.]),np.array([0,1.,0])
            elif ax==2: u,v=np.array([1.,0,0]),np.array([0,1.,0])
            else: u,v=np.array([1.,0,0]),np.array([0,0,1.])
            if mat in('timber','lattice','lacq','wood') and s[1]>=max(s[0],s[2]) and ax!=1: pass
            b=len(P)
            for a,q in((-1,-1),(1,-1),(1,1),(-1,1)): p=(n+u*a+v*q)*h; P.append(p);Nn.append(n);U.append([p@u+c[0]*.37,-(p@v)+c[1]]) ; A.append(ao*(.72+.28*np.clip((p[1]+h[1])/(2*h[1]+1e-6),0,1)) if shade and ax!=1 else ao)
            I+= [b,b+1,b+2,b,b+2,b+3] if np.dot(np.cross(u,v),n)<0 else [b,b+2,b+1,b,b+3,b+2]
    P=np.array(P);Nn=np.array(Nn)
    if r is not None: P=P@r.T;Nn=Nn@r.T
    put(mat,t.go(P+np.array(c)),t.dr(Nn),np.array(U),I,np.array(A))
def cyl(t,mat,c,r0,r1,h,n=10,cap=True,flute=0,ao0=.7):
    P=[];Nn=[];U=[];I=[];A=[]
    for i in range(n+1):
        a=i/n*math.tau
        for k,(r,y) in enumerate(((r0,0),(r1,h))): f=1-flute*(i%2); P.append([math.sin(a)*r*f,y,math.cos(a)*r*f]);Nn.append([math.sin(a),(r0-r1)/h,math.cos(a)]);U.append([a*max(r0,.15),-y]);A.append(ao0 if k==0 else 1)
    for i in range(n): b=i*2; I+=[b,b+1,b+2,b+1,b+3,b+2]
    if cap:
        for y,r,s in((h,r1,1),(0,r0,-1)):
            b=len(P); P.append([0,y,0]);Nn.append([0,s,0]);U.append([0,0]);A.append(1)
            for i in range(n+1): a=i/n*math.tau; P.append([math.sin(a)*r,y,math.cos(a)*r]);Nn.append([0,s,0]);U.append([math.sin(a)*r,math.cos(a)*r]);A.append(1)
            for i in range(n): I+=[b,b+2+i,b+1+i] if s>0 else [b,b+1+i,b+2+i]
    Nn=np.array(Nn,float); Nn/=np.linalg.norm(Nn,axis=1,keepdims=True); put(mat,t.go(np.array(P)+np.array(c)),t.dr(Nn),np.array(U),I,np.array(A))
def grid(t,mat,f,nu,nv,flip=False,two=None,uvs=(1,1)): # a curved sheet: f(u,v) -> point, u and v from 0 to 1
    P=np.array([[f(i/nu,j/nv) for i in range(nu+1)] for j in range(nv+1)]); du=np.gradient(P,axis=1);dv=np.gradient(P,axis=0);n=np.cross(du,dv); n/=np.linalg.norm(n,axis=2,keepdims=True)+1e-9; 
    if flip:n=-n
    lu=np.concatenate([np.zeros((nv+1,1)),np.cumsum(np.linalg.norm(np.diff(P,axis=1),axis=2),1)],1); lu-=lu[:,-1:]/2; lv=np.concatenate([np.zeros((1,nu+1)),np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=2),0)],0); U=np.stack([lu,-lv],2); I=[]
    for j in range(nv):
        for i in range(nu):
            a=j*(nu+1)+i; q=[a,a+1,a+nu+1,a+1,a+nu+2,a+nu+1]; I+=q if flip else [q[0],q[2],q[1],q[3],q[5],q[4]]
    put(mat,t.go(P.reshape(-1,3)),t.dr(n.reshape(-1,3)),U.reshape(-1,2),I)
    if two: put(two,t.go(P.reshape(-1,3)-np.array([0,.1,0])),-t.dr(n.reshape(-1,3)),U.reshape(-1,2),[I[k] for q in range(0,len(I),3) for k in(q,q+2,q+1)],np.full(P.shape[0]*P.shape[1],.55))
SOL=[];PLACES=[];DOORS=[];TOP=np.zeros((3072,3072),np.uint8)
def solid(t,cx,cz,hx,hz): p=t.go(np.array([[cx,0,cz]]))[0]; SOL.append([p[0]+GX,p[2],0,hx,hz,math.cos(t.yaw),-math.sin(t.yaw)])
def ring_(x,z,r): SOL.append([x+GX,z,r])
def top(t,cx,cz,hx,hz,fn): # heights on a turned rectangle; fn(local x, local z) metres above the ground
    p=t.go(np.array([[cx,0,cz]]))[0]; r=math.hypot(hx,hz)+.5; i0,i1=int((p[0]-r+OX)*4),int((p[0]+r+OX)*4)+1; j0,j1=int((p[2]-r+OZ)*4),int((p[2]+r+OZ)*4)+1
    xs=(np.arange(i0,i1)+.5)/4-OX-t.x; zs=(np.arange(j0,j1)+.5)/4-OZ-t.z; A,B=np.meshgrid(xs,zs); c,s=math.cos(t.yaw),math.sin(t.yaw); lx=A*c-B*s; lz=A*s+B*c; m=(np.abs(lx-cx)<=hx)&(np.abs(lz-cz)<=hz); v=np.clip(fn(lx,lz)*10,0,255).astype(np.uint8); q=TOP[j0:j1,i0:i1]; q[m]=np.maximum(q[m],v[m])
def roof(t,y,a,b,Hr,k,cz=0.,up=.5,mat='jroof'): # the swept roof: eaves half a by half b, ridge Hr higher
    pr=lambda v:.42*v+.58*v*v; q=6
    for s in(1,-1):
        grid(t,mat,lambda u,v:[(u*2-1)*(a-k*b*v),y+Hr*pr(v)+up*abs(u*2-1)**q*(1-v)**2.4,cz+s*b*(1-v)],14,7,flip=s<0,two='timber')
        grid(t,mat,lambda u,v:[s*(a-k*b*v),y+Hr*pr(v)+up*abs(u*2-1)**q*(1-v)**2.4,cz+(u*2-1)*b*(1-v)],10,7,flip=s>0,two='timber')
        for e in(1,-1): # hip ribs, turned up at the corner
            pts=[np.array([s*(a-k*b*v),y+Hr*pr(v)+up*(1-v)**2.4+.08,cz+e*b*(1-v)]) for v in np.linspace(0,1,6)]
            for p0,p1 in zip(pts[:-1],pts[1:]):
                d=p1-p0;L=np.linalg.norm(d);yw=math.atan2(d[0],d[2]);pt=-math.asin(d[1]/L); box(t,'jroof',(p0+p1)/2,(.2,.17,L+.05),rot('y',yw)@rot('x',pt))
            box(t,'dark',pts[0]+np.array([s*.05,.1,e*.05]),(.24,.3,.24),rot('y',.78))
    r=a-k*b; box(t,'jroof',(0,y+Hr+.14,cz),(r*2+.5,.34,.34)); box(t,'dark',(0,y+Hr+.34,cz),(r*2+.7,.09,.44))
    for s in(1,-1): box(t,'dark',(s*(r+.3),y+Hr+.36,cz),(.18,.62,.42)); 
    for s in(1,-1): box(t,'timber',(0,y-.12,cz+s*(b-.1)),(a*2-1.2,.13,.1)); box(t,'timber',(s*(a-.1),y-.12,cz),(.1,.13,b*2-1.2))
    n=int(a*2/.7)
    for i in range(n+1):
        x=-a+.4+(2*a-.8)*i/n
        for s in(1,-1): box(t,'timber',(x,y-.05,cz+s*(b-.42)),(.09,.11,.8),rot('x',s*.28),shade=False)
    top(t,0,cz,a,b,lambda lx,lz:(lambda v:y+Hr*pr(v))(np.clip(np.minimum((a-np.abs(lx))/(k*b),(b-np.abs(lz-cz))/b),0,1)))
def frame(t,w,d,y0,y1,door=True,shop=False,red=False,win=1.): # posts, panels and paper windows of one floor
    P='lacq' if red else 'timber'; hw,hd=w/2,d/2; h=y1-y0
    def side(n,c,ax,sg,front): # n bays along this side
        L=(w if ax==0 else d)/n
        for i in range(n):
            o=-(w if ax==0 else d)/2+L*(i+.5); mid=front and i==n//2
            put_=lambda m,a,y,s,q: box(t,m,(a,y,sg*c+sg*q) if ax==0 else (sg*c+sg*q,y,a),(s[0],s[1],s[2]) if ax==0 else (s[2],s[1],s[0]))
            if mid and door: put_('dark',o,y0+1.05,(1.16,2.1,.1),-.02); put_('jplast',o,y0+2.1+(h-2.1)/2,(L,h-2.1,.12),0); [put_('jplast',o+e*(L/4+.29),y0+1.05,(L/2-.58,2.1,.12),0) for e in(1,-1) if L/2-.58>.05]; [put_(P,o+e*.62,y0+1.08,(.1,2.16,.17),.03) for e in(1,-1)]; put_(P,o,y0+2.18,(1.4,.13,.18),.03); continue
            put_('wood',o,y0+.42,(L,.84,.13),0); put_('jplast',o,y0+h-.24,(L,.48,.12),0)
            if rnd.random()<win: # paper window with a lattice
                put_('lit',o,y0+.84+(h-1.32)/2,(L-.1,h-1.32,.05),-.02)
                m=max(2,int(L/.42)); [put_('lattice',o-L/2+L*(q+.5)/m,y0+.84+(h-1.32)/2,(.035,h-1.32,.05),.03) for q in range(m)]; [put_('lattice',o,y0+.84+(h-1.32)*e,(L,.04,.055),.03) for e in(.02,.34,.66,.98)]
            else: put_('jplast',o,y0+.84+(h-1.32)/2,(L,h-1.32,.11),0)
        for i in range(n+1): o=-(w if ax==0 else d)/2+L*i; box(t,P,(o,y0+h/2,sg*c) if ax==0 else (sg*c,y0+h/2,o),(.19,h,.19))
        box(t,P,(0,y1-.09,sg*c) if ax==0 else (sg*c,y1-.09,0),(w+.2,.18,.22) if ax==0 else (.22,.18,d+.2)); box(t,P,(0,y0+.88,sg*c) if ax==0 else (sg*c,y0+.88,0),(w,.09,.17) if ax==0 else (.17,.09,d))
    n=max(3,int(w/1.9))|1; m=max(2,int(d/1.9)); side(n,hd,0,1,True); side(n,hd,0,-1,False); side(m,hw,1,1,False); side(m,hw,1,-1,False)
def house(x,z,yaw,w,d,fl=1,kind='home',red=False):
    t=At(x,z,yaw); F=.42; h=2.75; V=1.5 # ground floor F above the ground, a porch V deep along the front
    box(t,'stone',(0,.02,V/2),(w+.9,.56,d+V+.5),ao=.8); box(t,'wood',(0,F-.06,V/2),(w+.7,.13,d+V+.3)); box(t,'stone',(0,.12,d/2+V+.42),(1.9,.24,.6))
    frame(t,w,d,F,F+h,red=red,win=.62 if kind=='home' else .85); P='lacq' if red else 'timber'
    k=max(3,int(w/2.4))
    for i in range(k+1):
        q=-w/2+.05+(w-.1)*i/k; box(t,P,(q,F+1.3,d/2+V-.1),(.15,2.6,.15))
        if i<k and abs(q+(w-.1)/k/2)>1.1: box(t,P,(q+(w-.1)/k/2,F+.72,d/2+V-.1),(w/k,.07,.07)); box(t,P,(q+(w-.1)/k/2,F+.36,d/2+V-.1),(w/k,.05,.05))
    solid(t,0,0,w/2+.1,d/2+.1); top(t,0,V/2,w/2+.35,d/2+V/2+.15,lambda a,b:np.full(a.shape,F))
    cz=V/2-.1; y=F+h+.02
    if fl==1: roof(t,y-.1,w/2+1.25,d/2+V/2+1.15,1.9+d*.17,.62,cz)
    else:
        roof(t,y-.1,w/2+1.3,d/2+V/2+1.2,1.25,.45,cz); w2,d2=w*.74,d*.72; frame(t,w2,d2,y+.8,y+3.3,door=False,red=red,win=.8); roof(t,y+3.25,w2/2+1.15,d2/2+1.1,1.7+d2*.18,.62,0,.55); top(t,0,0,w2/2,d2/2,lambda a,b:np.full(a.shape,y+3.3))
    f=np.array([math.sin(yaw),0,math.cos(yaw)]); p=np.array([x,0,z])+f*(d/2+.08); g=t.y; DOORS.append([round(p[0]+GX,3),round(g+F,3),round(p[2],3),round(yaw,4)]); q=p+f*.85; PLACES.append([kind,q[0]+GX,0.,q[2],yaw])
    for s in(1,-1): # paper lanterns on the porch
        lx=s*(w/2-.2); box(t,'iron',(lx,F+2.3,d/2+V+.12),(.03,.3,.03)); cyl(t,'lit',(lx,F+1.72,d/2+V+.12),.15,.15,.42,8)
    if kind in('home','inn3','tea') : p=t.go(np.array([[w*.3,y+1.2 if fl==1 else y+4.2,-d*.18]]))[0]; PLACES.append(['smoke',p[0]+GX,p[1]+.9,p[2]])
    return t
def lantern(x,z,yaw=0.,s=1.): # a stone lantern
    t=At(x,z,yaw); 
    for r0,r1,y,h in((.36,.3,0,.18),(.14,.13,.18,.82),(.30,.34,1.0,.14)): cyl(t,'dstone',(0,y*s,0),r0*s,r1*s,h*s,6)
    box(t,'lit',(0,1.30*s,0),(.26*s,.30*s,.26*s)); [box(t,'dstone',(a*.17*s,1.30*s,b*.17*s),(.08*s,.32*s,.08*s)) for a in(1,-1) for b in(1,-1)]
    cyl(t,'dstone',(0,1.46*s,0),.46*s,.12*s,.26*s,6); cyl(t,'dstone',(0,1.72*s,0),.09*s,.03*s,.16*s,6); ring_(x,z,.32*s); PLACES.append(['lamp',x+GX,1.4*s,z])
def torii(x,z,yaw,w=5.,h=5.2):
    t=At(x,z,yaw,min(gh(x+math.cos(yaw)*w/2,z-math.sin(yaw)*w/2),gh(x-math.cos(yaw)*w/2,z+math.sin(yaw)*w/2)))
    for s in(1,-1): cyl(t,'lacq',(s*w/2,0,0),.27,.22,h,12); cyl(t,'dstone',(s*w/2,-.2,0),.44,.38,.5,10); p=t.go(np.array([[s*w/2,0,0]]))[0]; ring_(p[0],p[2],.42)
    box(t,'lacq',(0,h-.95,0),(w+1.2,.3,.22)); box(t,'lacq',(0,h-.45,0),(.4,.8,.16))
    for m,y,q,th in(('lacq',h+.05,.42,.3),('dark',h+.28,.62,.17)):
        L=w+2.2; k=9
        for i in range(k): a=(i+.5)/k*2-1; y0=.5*(abs((i)/k*2-1))**2.6; y1=.5*(abs((i+1)/k*2-1))**2.6; box(t,m,(a*L/2,y+(y0+y1)/2,0),(L/k+.05,th,q),rot('z',math.atan2(y1-y0,L/k)))
def fence(x0,z0,x1,z1):
    L=math.hypot(x1-x0,z1-z0); t=At((x0+x1)/2,(z0+z1)/2,math.atan2(-(z1-z0),x1-x0)); n=max(1,round(L/1.7)); box(t,'timber',(0,.78,0),(L,.08,.07)); box(t,'timber',(0,.40,0),(L,.06,.06)); [box(t,'timber',(-L/2+L*i/n,.5,0),(.12,1.05,.12)) for i in range(n+1)]; solid(t,0,0,L/2,.09); top(t,0,0,L/2,.2,lambda a,b:np.full(a.shape,.95))
# ------------------------------------------------------------- the village of Moonpetal
HOUSES=[(-13,64,math.pi/2,8,6),(13,66,-math.pi/2,8.4,6),(-13,52,math.pi/2,7.4,5.6),(14.5,50,-math.pi/2,10.5,7,2,'tea'),(-15.5,36,math.pi/2,12.5,8,2,'inn3'),(-14,18,math.pi/2,8,6),(14,20,-math.pi/2,8,6.2),(-13,6,math.pi/2,7.4,5.6),(13,7,-math.pi/2,8,6),(-13,-7,math.pi/2,7,5.6),(13,-7,-math.pi/2,8.4,6,1,'smith'),
 (-34,60,2.0,8,6),(-39,46,1.6,7.4,5.6),(-41,12,1.4,8,6),(-34,-2,.9,7.2,5.8),(34,66,-2.2,8,6),(41,50,-1.7,7.6,5.8),(42,14,-1.35,8,6),(35,0,-.9,7.4,5.6),(0,80,math.pi,9,6),(-24,76,2.6,7.4,5.6),(26,80,-2.7,8,6)]
for q in HOUSES: house(*q[:5],*(q[5:]))
for x,z in((-4.5,58),(4.5,44),(-4.5,28),(4.5,12),(-4.5,-2),(4.5,-14),(-4.5,-20),(20,34),(-24,30),(28,40)): lantern(x,z)
torii(0,104,0,6.4,6.2); torii(0,-24,0,5.4,5.4)
STALLS=[(6.2,33,-1.9),(6.6,27,-1.3),(-6.4,24,1.5)]
for x,z,yw in STALLS:
    t=At(x,z,yw); box(t,'wood',(0,.8,0),(2.4,.1,1.1)); box(t,'timber',(0,.4,.45),(2.3,.75,.06)); [box(t,'timber',(a*1.15,1.25,b*.5),(.09,2.5,.09)) for a in(1,-1) for b in(1,-1)]; grid(t,'cloth_r' if x>0 else 'cloth_b',lambda u,v:[(u*2-1)*1.45,2.62-.55*abs(v*2-1)**1.4,(v*2-1)*1.0],6,8); solid(t,0,0,1.2,.6)
    for i in range(10): cyl(t,rnd.choice(['gold','lacq','plaster']),(-1+i%5*.5,.85,-.2+(i//5)*.4),.10,.07,.16,8)
t=At(0,36,0); cyl(t,'stone',(0,0,0),1.35,1.25,.85,14); cyl(t,'dark',(0,.80,0),1.05,1.05,.08,14); [box(t,'timber',(s*1.15,1.5,0),(.14,2.2,.14)) for s in(1,-1)]; roof(t,2.5,1.9,1.2,.75,.5,0,.18); ring_(0,36,1.4)
for a in((-20,70,-24,66),(20,58,26,60),(-21,10,-21,2),(21,14,21,4),(-22,-12,-30,-12),(22,-12,30,-10),(-46,30,-46,20),(47,34,47,24)): fence(*a)
# the bridge over the stream, on its neck of land
t=At(0,-37,0,0.); f=lambda z:.55+1.15*math.cos(max(-1,min(1,z/12.5))*math.pi/2)
for i in range(24):
    z=-12+i; y=(f(z)+f(z+1))/2; a=math.atan2(f(z+1)-f(z),1); box(t,'wood',(0,y+.05,z+.5),(5.0,.12,.94),rot('x',-a))
    for s in(1,-1): box(t,'stone',(s*2.62,(y-3.2)/2,z+.5),(.42,y+3.2,1.02)); box(t,'lacq',(s*2.45,y+1.0,z+.5),(.12,.12,1.06),rot('x',-a)); box(t,'lacq',(s*2.45,y+.62,z+.5),(.07,.07,1.06),rot('x',-a))
    if i%3==0:
        for s in(1,-1): box(t,'lacq',(s*2.45,y+.62,z),(.16,1.2,.16)); box(t,'gold',(s*2.45,y+1.28,z),(.2,.12,.2))
for s in(1,-1):
    solid(t,s*2.55,0,.2,12)
    for zz in(-4.2,0,4.2): grid(t,'dark',lambda u,v:[s*2.86,-2.6+v*2.75*math.sqrt(max(0,1-(u*2-1)**2)),zz+(u*2-1)*1.55],12,3,flip=s>0)
# ------------------------------------------------------------- Moonblossom Shrine
for i in range(5): torii(0+ (1.2 if i%2 else -1.2)*.0,-70-i*9,0,5.0,4.9)
for z in(-66,-78,-92,-106,-118): lantern(-4.2,z); lantern(4.2,z)
house(0,-150,0,13,8,1,'chapel',True)
for s in(1,-1): lantern(s*7,-138,0,1.35); house(s*20,-142,-s*1.2,6.6,5,1,'home',True)
t=At(0,-131,0); [cyl(t,'dstone',(0,.22*i,0),1.7-.42*i,1.62-.42*i,.24,8) for i in range(3)]; box(t,'dstone',(0,1.5,0),(.9,1.7,.24)); ring_(0,-131,1.5) # the vow stone
# mirror stones at the three ponds
POND=[]
for i,(x,z,r,d) in enumerate(LAKES[:3]):
    a=[1.2,-1.9,.9][i]; px,pz=x+math.sin(a)*(r+4.6),z+math.cos(a)*(r+4.6); t=At(px,pz,a+math.pi); cyl(t,'dstone',(0,0,0),.95,.85,.3,8); box(t,'dstone',(0,1.25,0),(1.5,2.0,.22)); box(t,'silver',(0,1.35,.125),(1.16,1.6,.02)); box(t,'dstone',(0,2.35,0),(1.8,.22,.4)); solid(t,0,0,.9,.4); POND.append([px+GX,pz,a+math.pi]); torii(x-math.sin(a)*(r+7),z-math.cos(a)*(r+7),a,4.,4.); lantern(px+2*math.cos(a),pz-2*math.sin(a))
# ------------------------------------------------------------- Moonveil Cathedral, open to the sky
def column(x,z,h,r=.62,broken=False):
    t=At(x,z,0); y=min(gh(x,z),1.6); t.y=y; box(t,'dstone',(0,.2,0),(1.9,.5,1.9)); cyl(t,'dstone',(0,.4,0),r,r*.9,h,16,flute=.10); ring_(x,z,.95)
    if not broken: cyl(t,'dstone',(0,h+.35,0),r*.9,r*1.5,.5,12); box(t,'dstone',(0,h+.98,0),(1.9,.3,1.9))
    else: cyl(t,'dstone',(0,h+.38,0),r*.9,r*.35,.7,7)
def arch(p0,p1,y,rise,th=.7): # a pointed arch between two columns
    p0=np.array(p0,float);p1=np.array(p1,float); L=np.linalg.norm(p1-p0); t=At((p0[0]+p1[0])/2,(p0[1]+p1[1])/2,math.atan2(-(p1[1]-p0[1]),p1[0]-p0[0]),1.6); n=9
    for s in(1,-1):
        pts=[np.array([s*(L/2)*(1-k/n)**.62 if k<n else 0,y+rise*math.sin(k/n*math.pi/2)]) for k in range(n+1)]
        for a,b in zip(pts[:-1],pts[1:]): d=b-a;q=np.hypot(*d); box(t,'dstone',((a[0]+b[0])/2,(a[1]+b[1])/2,0),(q+.14,.62,th),rot('z',math.atan2(d[1],d[0])))
cx,cz=CAT; ring=[]
for i in range(16):
    a=i/16*math.tau; x,z=cx+math.sin(a)*20.5,cz+math.cos(a)*20.5; ring.append((x,z))
    if i==0: continue
    column(x,z,12.5 if i not in(3,6,13) else [0,0,0,4.2,0,0,6.1,0,0,0,0,0,0,3.1][i],broken=i in(3,6,13))
for i in range(1,15):
    if i in(2,3,5,6,12,13): continue
    arch(ring[i],ring[i+1],13.6,4.2)
for i in(1,15): t=At(*ring[i],0,1.6)
# the end wall with the round window, the altar and its candles
t=At(cx,cz-26,0,1.6,1.45)
for s in(1,-1): box(t,'dstone',(s*8.6,7.5,0),(6.2,15,1.3)); box(t,'dstone',(s*12.2,8.6,.3),(1.6,17.2,2.0)); cyl(t,'dstone',(s*12.2,17.2,.3),1.0,.05,4.2,4)
box(t,'dstone',(0,2.2,0),(11.4,4.4,1.3)); n=26
for k in range(n):
    a=k/n*math.tau; box(t,'dstone',(math.cos(a)*5.0,9.6+math.sin(a)*5.0,0),(1.5,1.1,1.5),rot('z',a+math.pi/2))
    if k%2==0: box(t,'dstone',(math.cos(a)*3.1,9.6+math.sin(a)*3.1,0),(3.0,.14,.22),rot('z',a))
for q in(1.6,3.3):
    for k in range(20): a=k/20*math.tau; box(t,'dstone',(math.cos(a)*q,9.6+math.sin(a)*q,0),(q*.33,.16,.24),rot('z',a+math.pi/2))
for s in(1,-1):
    for k in range(6): box(t,'dstone',(s*(1.0+k*.95),15.6+2.2-k*.42,0),(1.1,.8,1.3),rot('z',-s*.42))
    box(t,'dstone',(s*4.7,14.4,0),(2.6,2.4,1.25)); box(t,'dstone',(s*5.0,5.0,0),(1.6,1.8,1.25))
grid(t,'moonw',lambda u,v:[(v*4.7)*math.cos(u*math.tau),9.6+(v*4.7)*math.sin(u*math.tau),-.3],28,4,flip=True)
solid(t,0,0,18.4,1.2); t=At(cx,cz-25,0,1.6); box(t,'dstone',(0,.25,4.0),(8,.5,3.4)); box(t,'dstone',(0,.95,3.6),(4.2,.9,1.3)); solid(t,0,3.7,2.2,.8); top(t,0,4.0,4,1.7,lambda a,b:np.full(a.shape,.5))
def candles(t,x,y,z,n,sp):
    for _ in range(n): a,b,h=rnd.uniform(-sp,sp),rnd.uniform(-sp*.4,sp*.4),rnd.uniform(.15,.5); cyl(t,'plaster',(x+a,y,z+b),.05,.045,h,6); box(t,'flame',(x+a,y+h+.06,z+b),(.035,.10,.035))
candles(t,0,1.4,3.5,14,1.8)
for s in(1,-1): candles(t,s*3.4,.5,4.2,8,.5)
for i in(2,5,8,11,14): t=At(cx+math.sin(i/16*math.tau+.2)*18.6,cz+math.cos(i/16*math.tau+.2)*18.6,0,1.6); candles(t,0,0,0,7,.5)
for s in(1,-1): # the long nave leading in, half fallen
    for k in range(4):
        z=-272+k*7.5; column(s*6.5,z,10.5 if (k+(s>0))%3 else 3.4,.5,(k+(s>0))%3==0)
torii(0,-256,0,5.2,5.4); lantern(-5,-252,0,1.2); lantern(5,-252,0,1.2)
# overlook shelters and small ruins, each with its own thing to find
for x,z,yw in((200,128,-2.0),(-204,96,1.9),(154,-200,-1.)):
    t=At(x,z,yw); box(t,'stone',(0,.1,0),(5.2,.5,5.2)); box(t,'wood',(0,.38,0),(5,.1,5)); [box(t,'lacq',(a*2.2,1.7,b*2.2),(.2,2.7,.2)) for a in(1,-1) for b in(1,-1)]; roof(t,3.05,3.4,3.4,2.1,.92,0,.5); [ring_(*(t.go(np.array([[a*2.2,0,b*2.2]]))[0][[0,2]]),.18) for a in(1,-1) for b in(1,-1)]; top(t,0,0,2.6,2.6,lambda a,b:np.full(a.shape,.42)); TOP_=0
# ------------------------------------------------------------- where things may grow
free=np.minimum(ROAD/4.5,1)
KEEP=[(q[0],q[1],max(q[3],q[4])*.5+4.5) for q in HOUSES]+[(0,-150,11),(20,-142,8),(-20,-142,8),(0,-300,29),(0,-262,12),(0,-131,6),(200,128,6),(-204,96,6),(154,-200,6)]+[(p[0]-GX,p[1],5) for p in POND]+[(x,z,3.2) for x,z,_ in STALLS]
def ok(x,z,r,road=3.6,slope=.55):
    i,j=int(x+OX),int(z+OZ)
    if not(6<i<N-6 and 6<j<N-6) or ROAD[j,i]<road or H[j,i]<.12: return False
    if math.hypot(H[j,i+2]-H[j,i-2],H[j+2,i]-H[j-2,i])/4>slope: return False
    return all(math.hypot(x-a,z-b)>c+r*.35 for a,b,c in KEEP)
TREES=[];cells={}
def tree(k,x,z,s,gap):
    c=(int(x//8),int(z//8))
    for a in range(c[0]-1,c[0]+2):
        for b in range(c[1]-1,c[1]+2):
            for t_ in cells.get((a,b),()):
                if math.hypot(t_[0]-x,t_[1]-z)<gap: return False
    cells.setdefault(c,[]).append((x,z)); TREES.append([k,round(x+GX,2),round(gh(x,z)-.12,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); ring_(x,z,(.34 if k<3 else .38)*s); return True
for r in ROADS[:1]: # blossom avenue along the main road
    for i,(x,z) in enumerate(r):
        for s in(1,-1):
            a=x+s*rnd.uniform(7.0,8.6); 
            if ok(a,z,2,5.5): tree(rnd.randrange(3),a,z+rnd.uniform(-1,1),rnd.uniform(.85,1.12),7)
for x,z,r,_ in LAKES:
    for i in range(26): a=rnd.random()*6.28; q=r+rnd.uniform(4,16); px,pz=x+math.sin(a)*q,z+math.cos(a)*q; ok(px,pz,2) and tree(rnd.randrange(3),px,pz,rnd.uniform(.85,1.25),6.5)
den=fb(12,60,3)
for _ in range(16000):
    x,z=rnd.uniform(-372,372),rnd.uniform(-500,244); i,j=int(x+OX),int(z+OZ); y=H[j,i]; far=math.hypot(x/300,(z+128)/318)
    if rnd.random()>(den[j,i]-.22)*2.3*(1. if far>.55 else .55) or not ok(x,z,2,5,.95 if y>14 else .6): continue
    k=rnd.randrange(3) if y<9+rnd.uniform(-3,8) and rnd.random()<.72 else (rnd.choice([3,4]) if y<16 else rnd.choice([5,6,7])); tree(k,x,z,rnd.uniform(.8,1.3),5.2 if k<3 else 4.6)
ROCKS=[]
for _ in range(1500):
    x,z=rnd.uniform(-340,340),rnd.uniform(-470,215); i,j=int(x+OX),int(z+OZ); near=STR[j,i]<13 or min(abs(math.hypot(x-a,z-b)-r) for a,b,r,_ in LAKES)<7
    if rnd.random()<(.9 if near else .22) and ROAD[j,i]>3.5 and all(math.hypot(x-a,z-b)>c for a,b,c in KEEP): s=rnd.uniform(.3,1.1) if near else rnd.uniform(.4,1.9); ROCKS.append([round(x+GX,2),round(float(gh(x,z))-.15*s,2),round(z,2),round(rnd.random()*6.28,2),round(s,3)]); s>.7 and ring_(x,z,.7*s)
# ------------------------------------------------------------- the three ground pictures
n=fb(60,90,3); gx=np.gradient(H,axis=1);gz=np.gradient(H,axis=0);sl=np.hypot(gx,gz); rock=ss(.72,1.12,sl); vil=1-ss(14,20,np.abs(X))  
street=((np.abs(X)<4.3+n*1.4)&(Z>-26)&(Z<100)).astype(np.float32); street=cv2.GaussianBlur(street,(0,0),1.0)
sq=1-ss(9,12.5,np.hypot(X,Z-36)+n*3); shr=np.maximum(1-ss(10,13,np.hypot(X,Z+136)+n*3),((np.abs(X)<2.4+n)&(Z<-60)&(Z>-128)).astype(np.float32)); cat=1-ss(19,23,np.hypot(X-CAT[0],Z-CAT[1])+n*5); nave=((np.abs(X)<4.2+n*2)&(Z<-250)&(Z>-282)).astype(np.float32)
cob=np.clip(np.maximum.reduce([street,sq,shr,cat,nave])*(.55+(n-.42)*3).clip(.3,1),0,1); earth=(1-ss(1.6,3.4,ROAD+(n-.5)*2.4))*(1-cob); earth*=1-np.clip(np.maximum.reduce([street,sq,shr,cat,nave])*1.6,0,1); earth=np.maximum(earth,ss(.35,-.25,H)); 
petal=np.zeros((N,N),np.float32)
for k,x,_,z,_,s in TREES:
    if k<3: i,j=int(x-GX+OX),int(z+OZ); cv2.circle(petal,(i,j),int(4.6*s),1.,-1)
petal=cv2.GaussianBlur(petal,(0,0),1.6)*(.45+.55*ss(.3,.6,fb(90,91,2))); pine=cv2.GaussianBlur((H>15).astype(np.float32),(0,0),4)
W=np.stack([pine*(1-rock)*.8,rock,cob*(1-rock),earth*(1-rock)],2); W/=np.maximum(1,W.sum(2,keepdims=True)); layers=(W*255).astype(np.uint8)
tn=.62+.30*n; tint=np.stack([tn,tn,tn],2); pk=np.stack([np.ones((N,N)),np.full((N,N),.66),np.full((N,N),.76)],2)*(.86+.14*n[:,:,None]); q=(petal*(H>-.4)*(1-rock)*.72)[:,:,None]; tint=tint*(1-q)+pk*q
dep=np.clip((-.55-H)/1.9,0,1); T4=np.concatenate([tint.clip(0,1),dep[:,:,None]],2); (T4*255).astype(np.uint8).tofile(OUT+'tint.bin'); layers.tofile(OUT+'layers.bin'); H.tofile(OUT+'heights.bin')
# plants: eight bytes each, in squares of 16 metres
clear=(1-np.clip(ROAD<2.8,0,1))*(1-cob)*(1-rock)*(H>-.75); 
for a,b,c in KEEP: clear[(X-a)**2+(Z-b)**2<(c-3.6 if c>5 else 1.5)**2]=0
CNT=1900000; px=R.uniform(0,767,CNT);pz=R.uniform(0,767,CNT);i=px.astype(int);j=pz.astype(int); d=np.hypot((px-OX)/300,(pz-OZ+128)/318); keep=(R.random(CNT)<clear[j,i]*(1-.6*petal[j,i]))&(d<1.12)&(H[j,i]<34); px,pz,i,j=px[keep],pz[keep],i[keep],j[keep]; m=len(px)
a=(fb(42,55,2)[j,i]-.5)*2;b=(fb(84,56,2)[j,i]-.5)*2;u=R.random(m); kd=np.zeros(m,int);S=R.uniform(.44,.70,m)*(1+.25*a)
def st(c,k,lo,hi): kd[c]=k;S[c]=R.uniform(lo,hi,c.sum())
free_=np.ones(m,bool)
for c,k,lo,hi in(((a>.18)&(u<.16),3,.5,.64),((a<-.2)&(u<.15),7,.52,.70),((b>.18)&(u<.36),2,.42,.6),((u>.955),1,.55,.8)): c=c&free_; st(c,k,lo,hi); free_&=~c
sh=(H[j,i]<.35); c=sh&(u<.6); st(c,6,.85,1.3); kd[sh&~c]=0
warm=np.clip(.3+a*1.2+R.uniform(-.2,.2,m),0,1); br=R.uniform(.82,1.14,m); cell=(j//16)*48+(i//16)
P8=np.stack([(px%16)/16*255,(pz%16)/16*255,R.uniform(0,255,m),np.clip(S/.0066667,0,255),R.uniform(0,255,m),kd,np.clip((br-.7)/.00196,0,255),warm*255],1).astype(np.uint8); o=R.permutation(m); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32); open(OUT+'plants.bin','wb').write(cnt.tobytes()+P8[o].tobytes())
TOP.tofile(OUT+'tops.bin')
f=open(OUT+'mesh.bin','wb'); L=[];off=0
def w(a,t):
    global off; b=np.asarray(a,t).tobytes(); f.write(b); r=[off,len(b)//4]; off+=len(b); return r
for (mat,tx,tz),m_ in sorted(M.items()): P=np.concatenate(m_['P'])+np.array([GX,0,0]); L.append({'mat':mat,'P':w(P,np.float32),'N':w(np.concatenate(m_['N']),np.float32),'U':w(np.concatenate(m_['U']),np.float32),'A':w(np.concatenate(m_['A']),np.float32),'I':w(np.concatenate(m_['I']),np.int32)})
f.close(); rr=lambda q:[round(float(v),3) if not isinstance(v,str) else v for v in q]
json.dump({'meshes':L},open(OUT+'mesh.json','w')); json.dump({'solids':[rr(q) for q in SOL],'trees':TREES,'rocks':ROCKS,'places':[rr(q) for q in PLACES],'doors':DOORS,'ponds':[rr(q) for q in POND],'roads':[[[round(x+GX,1),round(z,1)] for x,z in r[::4]+[r[-1]]] for r in ROADS],'lakes':[[x+GX,z,r,d] for x,z,r,d in LAKES],'stream':[[round(x+GX,1),round(z,1)] for x,z in STREAM[::4]],'stalls':[[x+GX,z,y] for x,z,y in STALLS]},open(OUT+'valley.json','w'),separators=(',',':'))
print('trees',len(TREES),'blossom',sum(t[0]<3 for t in TREES),'rocks',len(ROCKS),'plants',m,'solids',len(SOL),'doors',len(DOORS),'meshes',len(L),'tris',sum(q['I'][1] for q in L)//3,'height',H.min(),H.max()); v=lambda x,z:round(gh(x,z),2); print('village',v(0,36),'bridge',v(0,-37),'shrine',v(0,-140),'cathedral',v(0,-300))
# a first look from above
sh_=np.clip(.75+(gx*-.6+gz*-.6),.35,1.25)[:,:,None]; g=np.array([.42,.52,.28]); im=np.where((H<-.55)[:,:,None],np.array([.25,.45,.55]),g*W[:,:,:1]*.6+np.array([.5,.48,.45])*W[:,:,1:2]+np.array([.6,.58,.55])*W[:,:,2:3]+np.array([.5,.4,.3])*W[:,:,3:4]+g*(1-W.sum(2,keepdims=True)))*sh_; im=(im.clip(0,1)*255).astype(np.uint8)[:,:,::-1].copy()
for t_ in TREES: cv2.circle(im,(int(t_[1]-GX+OX),int(t_[3]+OZ)),2,(200,150,240) if t_[0]<3 else (40,90,40),-1)
big=TOP.reshape(768,4,768,4).max((1,3)); im[big>5]=(60,50,70); cv2.imwrite('/tmp/s/vmap.png',im)
