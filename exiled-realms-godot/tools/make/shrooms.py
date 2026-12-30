"""Three growths of the Luminous Mushroom Grove: a tall parasol, a broad family of three, and thin bells. 'trunk' is stem, 'leaves' are caps (see mat/mushroom.gdshader for what the UVs mean)."""
import numpy as np, math, random, json
OUT='/home/claude/graw/'; f=open(OUT+'trees.bin','wb'); off=0; J=[]
def w(a,t):
    global off; b=np.asarray(a,t).tobytes(); f.write(b); q=[off,len(b)//4]; off+=len(b); return q
def norm(P,I):
    P=np.array(P);F=np.array(I).reshape(-1,3); n=np.zeros_like(P); c=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]); [np.add.at(n,F[:,k],c) for k in range(3)]; return n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-9)
def profile(r,h,bell=0.): # out over the top, round the rim, and back under to the stem: (radius, height, v)
    T=[(0,h,0)]+[(r*math.sin(v*math.pi/2)**(.92+.5*bell),h*(math.cos(v*math.pi/2)**(.85-.3*bell))-.10*h*v**6,v) for v in (.18,.38,.58,.76,.90,1.)]
    return T,[(r*1.0,-.10*h,1.02),(r*.90,.02*h,1.2),(r*.5,.16*h,1.6),(r*.12,.20*h,2.)]
for k in range(3):
    r=random.Random(80+k); P=[];U=[];I=[];A=[]; LP=[];LN=[];LU=[];LC=[];LI=[]
    def stem(pts,rad,seg=8):
        b=len(P)
        for i,(p,q) in enumerate(zip(pts,rad)):
            for j in range(seg+1): a=j/seg*math.tau; z=q*(1+.06*math.sin(3*a+i)); P.append([p[0]+math.sin(a)*z,p[1],p[2]+math.cos(a)*z]);U.append([j/seg*2,-p[1]*.5]);A.append(.55+.45*min(1,max(0,p[1])/2.5))
        for i in range(len(pts)-1):
            for j in range(seg): x=b+i*(seg+1)+j; I.extend([x,x+1,x+seg+1,x+1,x+seg+2,x+seg+1])
    def cap(c,rr,h,hue,seg=16,tilt=0.,bell=0.,turn=0.):
        ct,st=math.cos(tilt),math.sin(tilt); R=np.array([[math.cos(turn),0,math.sin(turn)],[0,1,0],[-math.sin(turn),0,math.cos(turn)]])@np.array([[1,0,0],[0,ct,-st],[0,st,ct]])
        for part in profile(rr,h,bell):
            b=len(LP); Q=[]; F=[]
            for i,(q,y,v) in enumerate(part):
                for j in range(seg+1): a=j/seg*math.tau; Q.append(R@np.array([math.sin(a)*q*(1+.03*math.sin(3*a)),y,math.cos(a)*q*(1+.03*math.cos(2*a))])); LU.append([j/seg,v]); s=.72+.28*min(1,v) if v<=1.001 else .9-.35*(v-1); LC.append([s,s,s,hue])
            for i in range(len(part)-1):
                for j in range(seg): x=i*(seg+1)+j; F+=[x,x+seg+1,x+1,x+1,x+seg+1,x+seg+2]
            n=norm(Q,F); up=np.mean(n[:seg+1]@(R@np.array([0,1.,0]))); want=1 if part[0][2]==0 else -1
            if up*want<0: F=[F[q] for t in range(0,len(F),3) for q in(t,t+2,t+1)]; n=norm(Q,F)
            for i in range(len(part)): n[i*(seg+1)+seg]=n[i*(seg+1)]=(lambda z:z/np.linalg.norm(z))(n[i*(seg+1)+seg]+n[i*(seg+1)])
            LP.extend([p+np.array(c) for p in Q]); LN.extend(n); LI.extend([b+F[q] for t in range(0,len(F),3) for q in(t,t+2,t+1)]) # the engine wants the other turn
    def one(x,z,H,rr,h,q,hue,bend=.4,seg=16,bell=0.,sg=8):
        a=r.random()*6.28; pts=[(x+math.sin(a)*bend*t*t,H*t if t else -.5,z+math.cos(a)*bend*t*t) for t in(0,.12,.4,.7,1.)]; stem(pts,[q*1.7,q*1.25,q*.95,q*.8,q*.85],sg); p=pts[-1]; cap((p[0],p[1]-.18*h,p[2]),rr,h,hue,seg,r.uniform(.03,.10),bell,a)
        if q>.24: # a ring of skirt under the cap
            b=len(P); y=H*.80
            for q0,yy in((q*.8,y),(q*2.1,y-.35)):
                for j in range(11): e=j/10*math.tau; P.append([x+math.sin(a)*bend*.64+math.sin(e)*q0,yy+.05*math.sin(5*e),z+math.cos(a)*bend*.64+math.cos(e)*q0]);U.append([j/5,yy]);A.append(.9)
            for j in range(10): x_=b+j; I.extend([x_,x_+11,x_+1,x_+1,x_+11,x_+12]); I.extend([x_,x_+1,x_+11,x_+1,x_+12,x_+11])
    if k==0: one(0,0,9.2,3.7,1.9,.36,.05,.7,20); one(.8,.5,2.2,.9,.6,.13,.25,.2,12,0.,6)
    elif k==1: one(0,0,4.4,2.6,1.5,.42,1.,.3,18); one(1.5,.6,2.9,1.6,1.,.27,.85,.4,14); one(-1.1,1.2,1.9,1.1,.75,.20,.9,.3,12,0.,6); one(.3,-1.5,1.2,.7,.5,.13,1.,.1,10,0.,6)
    else: one(0,0,6.2,1.0,1.7,.13,.5,.9,12,1.,6); one(.7,.4,4.6,.8,1.4,.11,.45,.7,12,1.,6); one(-.6,.5,3.4,.7,1.2,.10,.6,.6,10,1.,6); one(.1,-.8,2.2,.5,.9,.08,.5,.3,10,1.,6)
    print(k,len(I)//3,len(LI)//3,np.array(LP)[:,1].max()); J.append({'P':w(P,np.float32),'N':w(norm(P,I),np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
