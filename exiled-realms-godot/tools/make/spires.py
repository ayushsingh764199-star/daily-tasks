"""Three growths of the Crystal Underworld: a tall violet cluster, a wide blue one, and a stalagmite. 'trunk' is stone, 'leaves' are crystal."""
import numpy as np, math, random, json
OUT='/home/claude/uraw/'; f=open(OUT+'trees.bin','wb'); off=0; J=[]
def w(a,t):
    global off; b=np.asarray(a,t).tobytes(); f.write(b); q=[off,len(b)//4]; off+=len(b); return q
rot=lambda t,a:np.array([[math.cos(a),0,math.sin(a)],[0,1,0],[-math.sin(a),0,math.cos(a)]])@np.array([[1,0,0],[0,math.cos(t),-math.sin(t)],[0,math.sin(t),math.cos(t)]])
def norm(P,I):
    P=np.array(P);F=np.array(I).reshape(-1,3); n=np.zeros_like(P); c=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]); [np.add.at(n,F[:,k],c) for k in range(3)]; return n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-9)
for v in range(3):
    r=random.Random(60+v); P=[];U=[];I=[];A=[]
    def lump(pts,rad,seg=9): # stone, a ring at a time
        b=len(P)
        for i,(p,q) in enumerate(zip(pts,rad)):
            for k in range(seg+1): a=k/seg*math.tau; z=q*(1+.22*math.sin(3*a+i*1.1+v)+.10*math.sin(5*a+i*2.3)); P.append([p[0]+math.sin(a)*z,p[1],p[2]+math.cos(a)*z]);U.append([k/seg*2,-p[1]*.6]);A.append(.45+.55*min(1,p[1]/2))
        for i in range(len(pts)-1):
            for k in range(seg): x=b+i*(seg+1)+k; I.extend([x,x+1,x+seg+1,x+1,x+seg+2,x+seg+1])
    if v<2: lump([(0,-.4,0),(0,.25,0),(.05,.62,.05),(.1,.8,.1)],[[1.0,1.7][v],[.9,1.5][v],[.55,1.0][v],.05])
    else: lump([(0,-.4,0),(0,.5,0),(.06,1.4,0),(.02,2.6,.04),(-.04,3.8,.02),(0,5.0,0),(0,5.7,0)],[1.15,.95,.62,.50,.33,.20,.02],11)
    LP=[];LN=[];LU=[];LC=[];LI=[]
    def shard(c,L,q,t,a,hue):
        Rm=rot(t,a); n=6
        for k in range(n):
            a0,a1=k/n*math.tau,(k+1)/n*math.tau
            for (r0,y0,s0),(r1,y1,s1) in(((q*.8,0,.4),(q,.64*L,.85)),((q,.64*L,.85),(0,L,1.))):
                z=np.array([[math.sin(a0)*r0,y0,math.cos(a0)*r0],[math.sin(a1)*r0,y0,math.cos(a1)*r0],[math.sin(a1)*r1,y1,math.cos(a1)*r1],[math.sin(a0)*r1,y1,math.cos(a0)*r1]]); n_=np.cross(z[1]-z[0],(z[3] if r1 else z[2])-z[0]); n_=Rm@(n_/(np.linalg.norm(n_)+1e-9)); b=len(LP); g=.84+.16*(k%2)
                for p,s in zip(z,(s0,s0,s1,s1)): LP.append(Rm@p+np.array(c));LN.append(n_);LU.append([k/n,p[1]/L]);LC.append([s*g,s*g,s*g,hue])
                LI.extend([b,b+2,b+1,b,b+3,b+2] if r1 else [b,b+2,b+1])
    if v==0: [shard((math.sin(a)*q,.2,math.cos(a)*q),L,z,t,a,.0) for a,q,L,z,t in [(0,0,5.6,.52,.05)]+[(i*1.05+r.uniform(-.3,.3),.45,r.uniform(1.8,4.),r.uniform(.2,.36),r.uniform(.22,.6)) for i in range(6)]]
    elif v==1: [shard((math.sin(a)*q,.1,math.cos(a)*q),L,z,t,a,1.) for a,q,L,z,t in [(1,.1,3.2,.46,.12),(3.6,.4,2.7,.4,.3)]+[(i*.78+r.uniform(-.3,.3),r.uniform(.6,1.),r.uniform(1.,2.5),r.uniform(.16,.34),r.uniform(.4,1.05)) for i in range(8)]]
    else: [shard((math.sin(i*2.4)*.5,.4+i*.55,math.cos(i*2.4)*.5),r.uniform(.6,1.1),r.uniform(.10,.17),r.uniform(.7,1.2),i*2.4,.5) for i in range(5)]
    P_=np.array(P); print(v,len(I)//3,len(LI)//3,P_[:,1].max(),np.array(LP)[:,1].max())
    J.append({'P':w(P,np.float32),'N':w(norm(P,I),np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
