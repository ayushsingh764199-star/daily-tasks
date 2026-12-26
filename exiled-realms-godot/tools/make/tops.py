# From the buildings and rocks: what is on top of every 25 cm of land (for climbing), and where walls are missing from the list of solid things.
import json,numpy as np,ctypes,cv2
J=json.load(open('/home/claude/er_raw/world.json')); B=np.fromfile('/home/claude/er_raw/world.bin',np.uint8); D=json.load(open('/home/claude/er/game/data.json')); N=3072
def arr(q,t,c): a=B[q[0]:q[0]+q[1]*4].view(t); return a.reshape(-1,c) if c>1 else a
print({k:J[k] if not isinstance(J[k],(list,dict)) else (len(J[k])) for k in('h','w','grid')}); m=J['meshes'][0]; print(m['P'],m.get('I'))
H=np.fromfile('/tmp/h.f32','<f4').reshape(768,768); x=(np.arange(N)+.5)/4; a=np.clip(x,0,766.99); i=a.astype(int); f=(a-i).astype('f4')
R=H[:,i]*(1-f)+H[:,np.minimum(i+1,767)]*f; G=(R[i]*(1-f)[:,None]+R[np.minimum(i+1,767)]*f[:,None]).astype('f4'); G=np.ascontiguousarray(G)
L=ctypes.CDLL('/tmp/tops.so'); p=lambda v:v.ctypes.data_as(ctypes.c_void_p)
def ras(names,T=None):
    top=G.copy(); body=np.zeros((N,N),np.uint8)
    for m in J['meshes']:
        w=m['name'].split('|')
        if w[0]!='B' or w[1].split('.')[0] not in names: continue
        V=arr(m['P'],'<f4',3); 
        if m.get('I'): V=V[B[m['I'][0]:m['I'][0]+m['I'][1]*4].view('<u4')]
        V=np.ascontiguousarray(V.reshape(-1,9)); L.tri(p(V),len(V),p(G),p(top),p(body))
    return top,body
HARD='stone dwall timber droof ridge wood door door2 moss log roof plaster ochre thatch hay earth dstone bone'.split(); SOFT='red green cloth'.split()
t,b=ras(HARD); t2,_=ras(SOFT)
rk=np.fromfile('/tmp/rock.f32','<f4').reshape(-1,3); r=G.copy(); rb=np.zeros((N,N),np.uint8)
for q in D['rocks']:
    c,s=np.cos(q[3]),np.sin(q[3]); V=np.stack([rk[:,0]*c+rk[:,2]*s,rk[:,1],-rk[:,0]*s+rk[:,2]*c],1)*q[4]+np.array(q[:3]); V=np.ascontiguousarray(V.astype('f4').reshape(-1,9)); L.tri(p(V),len(V),p(G),p(r),p(rb))
hs=(t2-G); k=np.ones((5,5),np.uint8); hs=cv2.morphologyEx(hs,cv2.MORPH_OPEN,k)   # washing lines and flags are not roofs
h=np.maximum(np.maximum(t-G,r-G),hs); h[h<.18]=0
one=cv2.morphologyEx(h,cv2.MORPH_OPEN,np.ones((2,2),np.uint8)); h=np.where((h>2.6)&(one<h*.5),one,h) # thin poles and ropes high up
np.save('/tmp/toph.npy',h); np.save('/tmp/body.npy',b|rb); print('tops',(h>0).mean(),h.max())
# solids as a picture
S=np.zeros((N,N),np.uint8); P=lambda x,z:((x+384)*4,(z+512)*4)
for s in D['solids']:
    if s[2]>0: cv2.circle(S,tuple(int(round(v)) for v in P(s[0],s[1])),max(1,int(round(s[2]*4))),1,-1)
    else:
        c,q=s[5],s[6]; pts=[]
        for u,v in((-1,-1),(1,-1),(1,1),(-1,1)): X,Z=s[3]*u,s[4]*v; pts.append(P(s[0]+X*c-Z*q,s[1]+X*q+Z*c))
        cv2.fillPoly(S,[np.round(np.array(pts)).astype(int)],1)
near=cv2.dilate(S,np.ones((5,5),np.uint8)); miss=((b|rb)>0)&(near==0); print('body cells',int((b|rb).sum()),'not solid',int(miss.sum())); np.save('/tmp/miss.npy',miss)
def pic(x0,z0,w,f):
    X,Z=P(x0,z0); X,Z,W=int(X),int(Z),int(w*4); I=np.zeros((W,W,3),np.uint8)+40; e=h[Z:Z+W,X:X+W]; I[...]=np.clip(40+e*18,0,200)[...,None]; I[S[Z:Z+W,X:X+W]>0,2]=np.maximum(I[S[Z:Z+W,X:X+W]>0,2],150); I[(b|rb)[Z:Z+W,X:X+W]>0]=(90,220,90); I[miss[Z:Z+W,X:X+W]]=(0,0,255) ; cv2.imwrite(f,cv2.resize(I,(1000,1000),interpolation=0))
pic(-52,-45,100,'/tmp/s/t1.png'); pic(-45,-145,90,'/tmp/s/t2.png')
# --- what the game loads: tops (decimetres above the ground) and small round posts for fences that had no wall
import subprocess
u8=np.clip(np.round(h*10),0,255).astype(np.uint8); cv2.imwrite('/tmp/tops.png',u8); n,lab,st,_=cv2.connectedComponentsWithStats(cv2.dilate(miss.astype(np.uint8),np.ones((3,3),np.uint8))); posts=[]
occ=np.zeros((N,N),bool)
for Z,X in np.argwhere(miss):
    if st[lab[Z,X],4]<30: continue
    if occ[max(0,Z-1):Z+2,max(0,X-1):X+2].any(): continue
    occ[Z,X]=True; posts.append([round((X+.5)/4-384,2),round((Z+.5)/4-512,2),.16])
print('posts',len(posts)); D['posts']=posts; json.dump(D,open('/home/claude/er/game/data.json','w'),separators=(',',':'),ensure_ascii=False)
