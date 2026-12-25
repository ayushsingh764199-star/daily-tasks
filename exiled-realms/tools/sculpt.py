"""Sculpts every hero, villain and villager from smooth shapes (signed distance fields) into small 3D files."""
import numpy as np, sys, json, struct, math, os
from multiprocessing import Pool
from skimage.measure import marching_cubes
import fast_simplification as fs
A=np.array
def rgb(h): return A([int(h[i:i+2],16) for i in(0,2,4)],float)
class M:  # material
    def __init__(s,c,r=.7,m=0,e=0,s_=0,bump=0,freq=20,paint=None): s.c=rgb(c);s.r=r;s.m=m;s.e=e;s.s=s_;s.b=bump;s.f=freq;s.p=paint
def rot(rx=0,ry=0,rz=0):
    c,s=math.cos,math.sin
    return A([[c(rz),-s(rz),0],[s(rz),c(rz),0],[0,0,1]])@A([[c(ry),0,s(ry)],[0,1,0],[-s(ry),0,c(ry)]])@A([[1,0,0],[0,c(rx),-s(rx)],[0,s(rx),c(rx)]])
class Part:
    def __init__(s,res,tris): s.res=res;s.t=tris;s.p=[];s.bn=None
    def on(s,*b): s.bn=b; return s
    def add(s,f,lo,hi,m,k=.02,op=0): s.p.append((f,A(lo,float),A(hi,float),m,k,op,s.bn)); return s
    def ell(s,c,r,m,k=.02,R=None,op=0):
        c=A(c,float);r=A(r,float) if np.ndim(r) else A([r]*3,float); Q=None if R is None else R.T; q=r.max()
        def f(x,y,z):
            x,y,z=x-c[0],y-c[1],z-c[2]
            if Q is not None: x,y,z=(Q[i,0]*x+Q[i,1]*y+Q[i,2]*z for i in range(3))
            a=np.sqrt((x/r[0])**2+(y/r[1])**2+(z/r[2])**2); b=np.sqrt((x/r[0]**2)**2+(y/r[1]**2)**2+(z/r[2]**2)**2)+1e-9
            return np.where(a<.05,-r.min(),a*(a-1)/b)
        e=q if R is not None else r; return s.add(f,c-e,c+e,m,k,op)
    def cap(s,a,b,r0,m,r1=None,k=.02,op=0):
        a=A(a,float);b=A(b,float);r1=r0 if r1 is None else r1;d=b-a;L=d@d+1e-12;q=max(r0,r1)
        def f(x,y,z):
            t=np.clip(((x-a[0])*d[0]+(y-a[1])*d[1]+(z-a[2])*d[2])/L,0,1)
            return np.sqrt((x-a[0]-t*d[0])**2+(y-a[1]-t*d[1])**2+(z-a[2]-t*d[2])**2)-(r0+(r1-r0)*t)
        return s.add(f,np.minimum(a,b)-q,np.maximum(a,b)+q,m,k,op)
    def box(s,c,h,m,rd=.01,k=.01,R=None,op=0,taper=0):
        c=A(c,float);h=A(h,float);Q=None if R is None else R.T;q=np.linalg.norm(h)
        def f(x,y,z):
            x,y,z=x-c[0],y-c[1],z-c[2]
            if Q is not None: x,y,z=(Q[i,0]*x+Q[i,1]*y+Q[i,2]*z for i in range(3))
            w=1-taper*np.clip((y/h[1]+1)/2,0,1)
            X,Y,Z=abs(x)-(h[0]*w-rd),abs(y)-(h[1]-rd),abs(z)-(h[2]*w-rd)
            return np.sqrt(np.maximum(X,0)**2+np.maximum(Y,0)**2+np.maximum(Z,0)**2)+np.minimum(np.maximum(X,np.maximum(Y,Z)),0)-rd
        e=A([q]*3) if R is not None else h; return s.add(f,c-e,c+e,m,k,op)
    def ring(s,c,R0,r,m,R=None,k=.005,sq=1,op=0):
        c=A(c,float);Q=None if R is None else R.T;q=R0+r
        def f(x,y,z):
            x,y,z=x-c[0],y-c[1],z-c[2]
            if Q is not None: x,y,z=(Q[i,0]*x+Q[i,1]*y+Q[i,2]*z for i in range(3))
            return np.sqrt((np.sqrt(x*x+z*z)-R0)**2+(y*sq)**2)-r
        return s.add(f,c-q,c+q,m,k,op)
    def cloth(s,c,yt,yb,r0,r1,m,n=9,amp=.03,th=.009,gap=0,back=0,rag=0,p=1.2,zs=.8,ph=0,k=.006):
        """A hanging shell with folds. gap: opening at the front (radians); back: only this much at the back."""
        c=A(c,float);q=r1+amp+.02
        def f(x,y,z):
            x,z=x-c[0],(z-c[1])/zs; an=np.arctan2(x,z); rho=np.sqrt(x*x+z*z); t=np.clip((yt-y)/(yt-yb),0,1)
            R=r0+(r1-r0)*t**p+amp*t*(np.sin(n*an+ph)+.45*np.sin((2*n+1)*an+ph*2+y*5)); low=yb+rag*(.5+.5*np.sin(an*13+ph))*(.6+.4*np.sin(an*31))
            d=np.maximum((abs(rho-R)-th*(1.4-.5*t))*.62,np.maximum(y-yt,low-y))
            if gap: d=np.maximum(d,(gap/2*(.35+.65*t)-abs(an))*np.maximum(rho,.03))
            if back: d=np.maximum(d,(abs(an)*-1+math.pi-back/2)*np.maximum(rho,.03))
            return d
        return s.add(f,(c[0]-q,yb,c[1]-q*zs),(c[0]+q,yt,c[1]+q*zs),m,k)
    def tube(s,pts,r0,r1,m,k=.01,n=14,op=0):
        P=A(pts,float); u=np.linspace(0,len(P)-1,n+1); i=np.clip(u.astype(int),0,len(P)-2); t=(u-i)[:,None]
        g=lambda j:P[np.clip(j,0,len(P)-1)]; a,b,c,d=g(i-1),g(i),g(i+1),g(i+2)
        Q=.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3); r=np.linspace(r0,r1,n+1)
        for j in range(n): s.cap(Q[j],Q[j+1],r[j],m,r[j+1],k,op)
        return s
    def field(s,x,y,z,own=False):
        D=np.full(np.shape(x),9.,np.float32)
        for q in s.p: D=blend(D,q,x,y,z)
        return D
def noise(m,x,y,z):
    f=m.f; return m.b*(np.sin(f*x+1.3*np.sin(f*.7*y))*np.sin(f*1.1*y+1.7*np.sin(f*.6*z))*np.sin(f*.9*z+1.1*np.sin(f*.8*x))+.4*np.sin(f*2.3*x+f*z)*np.sin(f*2.1*y-f*x))
def prim(q,x,y,z):
    d=q[0](x,y,z); return d+noise(q[3],x,y,z) if q[3].b else d
def blend(D,q,x,y,z):
    d=prim(q,x,y,z);k=q[4]
    if q[5]:
        d=-d
        if k<=0: return np.maximum(D,d)
        h=np.maximum(k-abs(D-d),0)/k; return np.maximum(D,d)+h*h*k*.25
    if k<=0: return np.minimum(D,d)
    h=np.maximum(k-abs(D-d),0)/k; return np.minimum(D,d)-h*h*k*.25
def mesh(pt,all_parts):
    if sum(not q[5] for q in pt.p)==1: pt.p.append(pt.p[0])
    r=pt.res; add=[q for q in pt.p if not q[5]]
    lo=np.min([q[1] for q in add],0)-r*4; hi=np.max([q[2] for q in add],0)+r*4; n=np.ceil((hi-lo)/r).astype(int)+1
    ax=[(lo[i]+np.arange(n[i])*r).astype(np.float32) for i in range(3)]; D=np.full(n,.4,np.float32)
    for q in pt.p:
        g=q[4]+r*4+q[3].b*1.5; a=np.maximum(((q[1]-g-lo)/r).astype(int),0); b=np.minimum(np.ceil((q[2]+g-lo)/r).astype(int)+1,n)
        if (b<=a).any(): continue
        sl=tuple(slice(a[i],b[i]) for i in range(3)); X,Y,Z=np.meshgrid(*(ax[i][a[i]:b[i]] for i in range(3)),indexing='ij',sparse=True)
        D[sl]=blend(D[sl],q,X,Y,Z)
    V,F,_,_=marching_cubes(D,0.); V=V*r+lo; F=F[:,::-1]
    if len(F)>pt.t: V,F=fs.simplify(V.astype(np.float32),F.astype(np.int32),target_count=pt.t,agg=5)
    x,y,z=V.T.astype(float); e=r*.8
    N=np.stack([pt.field(x+e,y,z)-pt.field(x-e,y,z),pt.field(x,y+e,z)-pt.field(x,y-e,z),pt.field(x,y,z+e)-pt.field(x,y,z-e)],1); N/=np.linalg.norm(N,axis=1)[:,None]+1e-9
    # keep winding outward
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); 
    if (np.einsum('ij,ij->i',fn,N[F[:,0]])<0).mean()>.5: F=F[:,::-1]
    ds=np.stack([prim(q,x,y,z) for q in pt.p if not q[5]]); mats=[q[3] for q in add]
    o=np.argsort(ds,0)[:2]; w=np.clip(.5+(ds[o[1],np.arange(len(x))]-ds[o[0],np.arange(len(x))])/(r*1.2),.5,1)[:,None]
    C=A([m.c for m in mats]); Pm=A([[m.r,m.m,m.e,m.s] for m in mats]); col=C[o[0]]*w+C[o[1]]*(1-w); pr=Pm[o[0]]*w+Pm[o[1]]*(1-w)
    for i,m in enumerate(mats):
        if m.p is not None:
            s=o[0]==i
            if s.any(): col[s],pr[s]=m.p(x[s],y[s],z[s],col[s],pr[s])
    ao=np.ones(len(x))
    for dist,wt in((.02,.32),(.05,.28),(.11,.22),(.22,.16)):
        P=V+N*dist; d=np.min([q.field(*P.T) for q in all_parts],0); ao-=wt*np.clip(1-d/dist,0,1)
    v=(np.sin(x*37+y*11)*np.sin(y*41+z*17)*np.sin(z*29+x*7))[:,None]; col=np.clip(col*(1+.055*v),0,255)
    if RIG:
        names=list(RIG); W=np.zeros((len(x),len(names))); w2=w[:,0]
        for j,ww in ((0,w2),(1,1-w2)):
            for i,q in enumerate(add):
                s=o[j]==i
                if not s.any(): continue
                bs=q[6] or (names[0],); X=V[s]; d=[]
                for b in bs:
                    a,e=A(RIG[b][1],float),A(RIG[b][2],float); u=e-a; t=np.clip(((X-a)@u)/(u@u+1e-9),0,1); d.append(np.linalg.norm(X-a-t[:,None]*u,axis=1)+.012)
                d=A(d)**-5.; d/=d.sum(0)
                for b,dd in zip(bs,d): W[s,names.index(b)]+=dd*ww[s]
        J=np.argsort(-W,1)[:,:4]; w4=np.take_along_axis(W,J,1); w4/=w4.sum(1)[:,None]; w4=np.round(w4*255).astype(int); w4[:,0]+=255-w4.sum(1)
        return V,N,np.c_[col,np.clip(ao,.08,1)*255].astype(np.uint8),(np.clip(pr,0,1)*255).astype(np.uint8),F,J.astype(np.uint8),w4.astype(np.uint8)
    return V,N,np.c_[col,np.clip(ao,.08,1)*255].astype(np.uint8),(np.clip(pr,0,1)*255).astype(np.uint8),F
RIG={}
def set_rig(r): RIG.clear(); RIG.update(r)
def save(name,parts,out):
    R=[mesh(p,parts) for p in parts]; off=0;Fs=[]
    for r in R: Fs.append(r[4]+off); off+=len(r[0])
    V=np.concatenate([r[0] for r in R]);N=np.concatenate([r[1] for r in R]);C=np.concatenate([r[2] for r in R]);P=np.concatenate([r[3] for r in R]);F=np.concatenate(Fs)
    lo=V.min(0);sz=(V.max(0)-lo).max(); q=np.zeros((len(V),4),np.uint16); q[:,:3]=np.round((V-lo)/sz*65535); n=np.zeros((len(V),4),np.int8); n[:,:3]=np.round(N*127)
    ex=b''
    if RIG: ex=np.concatenate([r[5] for r in R]).tobytes()+np.concatenate([r[6] for r in R]).tobytes()
    big=len(V)>65535; head=struct.pack('<4sIIIffff',b'SCLP',len(V),F.size,int(big),*lo,sz)
    open(f'{out}/{name}.bin','wb').write(head+q.tobytes()+n.tobytes()+C.tobytes()+P.tobytes()+ex+F.astype(np.uint32 if big else np.uint16).tobytes())
    print(name,len(V),len(F),'height %.2f'%(V[:,1].max()-V[:,1].min()),flush=True)
