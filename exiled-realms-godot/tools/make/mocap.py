"""Real human motion (CMU motion capture, free to use) fitted to the game's skeleton. Data: mocap.cs.cmu.edu, created with funding from NSF EIA-0196217."""
import numpy as np, sys
from scipy.spatial.transform import Rotation as Ro
B='/tmp/cmu/b/'
REST={'hips':(0,.96,0),'chest':(0,1.12,0),'head':(0,1.501,.019),'uaL':(.204,1.397,.025),'faL':(.283,1.159,-.003),'haL':(.321,.922,.102),'thL':(.109,.94,0),'shL':(.129,.511,.03),'ftL':(.145,.072,-.022)}
for k in list(REST):
    if k[-1]=='L': x,y,z=REST[k]; REST[k[:-1]+'R']=(-x,y,z)
REST={k:np.array(v,float) for k,v in REST.items()}
PAR={'chest':'hips','head':'chest','uaL':'chest','faL':'uaL','haL':'faL','uaR':'chest','faR':'uaR','haR':'faR','thL':'hips','shL':'thL','ftL':'shL','thR':'hips','shR':'thR','ftR':'shR'}
ORDER=['hips','chest','head','uaL','faL','haL','uaR','faR','haR','thL','shL','ftL','thR','shR','ftR']
KID={'uaL':'faL','faL':'haL','thL':'shL','shL':'ftL','uaR':'faR','faR':'haR','thR':'shR','shR':'ftR'}
def bvh(n):
    L=open(B+n+'.bvh').read().split('MOTION'); T=L[0].split('\n'); st=[]; J=[]
    for l in T:
        w=l.split()
        if not w: continue
        if w[0] in('ROOT','JOINT'): J.append({'n':w[1],'p':st[-1] if st else -1,'ch':[]}); st.append(len(J)-1)
        elif w[0]=='End': J.append({'n':J[st[-1]]['n']+'_end','p':st[-1],'ch':[]}); st.append(len(J)-1)
        elif w[0]=='OFFSET': J[st[-1]]['o']=np.array(list(map(float,w[1:4])))
        elif w[0]=='CHANNELS': J[st[-1]]['ch']=w[2:]
        elif w[0]=='}': st.pop()
    M=L[1].strip().split('\n'); dt=float(M[1].split()[-1]); D=np.array([list(map(float,x.split())) for x in M[2:] if x.strip()])
    return J,D,dt
def world(n):
    J,D,dt=bvh(n); G={};P={};i=0;ix={}
    for k,j in enumerate(J):
        ix[j['n']]=k; ch=j['ch']; V=D[:,i:i+len(ch)]; i+=len(ch); off=np.repeat(j['o'][None],len(D),0)
        if len(ch)==6: off=V[:,:3]; V=V[:,3:]; ch=ch[3:]
        r=Ro.from_euler(''.join(c[0] for c in ch).upper(),V,degrees=True) if ch else Ro.identity(len(D))
        if j['p']<0: G[k]=r; P[k]=off
        else: G[k]=G[j['p']]*r; P[k]=P[j['p']]+G[j['p']].apply(off)
    return J,ix,G,P,dt
def between(a,b):
    a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); v=np.cross(a,b); c=a@b; s=np.linalg.norm(v)
    return Ro.from_rotvec(v/s*np.arctan2(s,c)) if s>1e-6 else Ro.identity()
SRC={'hips':'Hips','chest':'Spine1','head':'Head','uaL':'LeftArm','faL':'LeftForeArm','haL':'LeftHand','uaR':'RightArm','faR':'RightForeArm','haR':'RightHand','thL':'LeftUpLeg','shL':'LeftLeg','ftL':'LeftFoot','thR':'RightUpLeg','shR':'RightLeg','ftR':'RightFoot'}
NEXT={'uaL':'LeftForeArm','faL':'LeftHand','thL':'LeftLeg','shL':'LeftFoot','uaR':'RightForeArm','faR':'RightHand','thR':'RightLeg','shR':'RightFoot'}
class Clip:
    """W: world rotation of each game bone, one per frame at 30 a second; hp: hips position in metres."""
    def __init__(s,n,a=0,b=None,face=None):
        J,ix,G,P,dt=world(n); step=max(1,round(1/30/dt)); fr=slice(max(1,int(a/dt)),int(b/dt) if b else None,step); s.n=n
        leg=np.linalg.norm(J[ix['LeftLeg']]['o'])+np.linalg.norm(J[ix['LeftFoot']]['o']); k=(.429+.442)/leg
        s.hp=P[0][fr]*k; s.W={}; from_pos={x:P[ix[SRC[x]]][fr]*k for x in ORDER}
        for x in ORDER:
            A=Ro.identity()
            if x in KID: A=between(REST[KID[x]]-REST[x],J[ix[NEXT[x]]]['o'])
            elif x[:2]=='ha': A=between(REST[x]-REST['fa'+x[2]],J[ix[{'haL':'LeftHand','haR':'RightHand'}[x]]]['o'])
            s.W[x]=G[ix[SRC[x]]][fr]*A
        f=s.W['hips'].apply([0,0,1]); y=np.arctan2(f[:,0],f[:,2]); s.yaw=np.unwrap(y)
        d=s.hp[-1]-s.hp[0]; s.travel=np.hypot(d[0],d[2]); a_=face if face is not None else (np.arctan2(d[0],d[2]) if s.travel>1.2 else np.arctan2(np.sin(s.yaw).mean(),np.cos(s.yaw).mean()))
        s.turn(-a_)
    def turn(s,a): r=Ro.from_euler('Y',a); s.hp=r.apply(s.hp); s.W={k:r*v for k,v in s.W.items()}; s.yaw=s.yaw+a
    def __len__(s): return len(s.hp)
    def cut(s,i,j):
        c=object.__new__(Clip); c.n=s.n; c.hp=s.hp[i:j].copy(); c.W={k:v[i:j] for k,v in s.W.items()}; c.yaw=s.yaw[i:j]; return c
    def feet(s):
        """ankle positions on our own skeleton"""
        o={}
        for S in 'LR':
            p=s.hp+s.W['hips'].apply(REST['th'+S]-REST['hips']); p=p+s.W['th'+S].apply(REST['sh'+S]-REST['th'+S]); o[S]=p+s.W['sh'+S].apply(REST['ft'+S]-REST['sh'+S])
        return o
    def ground(s,win=None):
        f=s.feet(); lo=np.minimum(f['L'][:,1],f['R'][:,1])
        if win: # keep the lower foot on the floor all the time (no jumps in these clips)
            from scipy.ndimage import uniform_filter1d
            s.hp[:,1]-=uniform_filter1d(lo,win,mode='nearest')-REST['ftL'][1]
        else: s.hp[:,1]-=np.percentile(lo,8)-REST['ftL'][1]
    def feat(s):
        v=[s.W[k].apply([0,1,0]) for k in ORDER]+[s.W[k].apply([0,0,1]) for k in('hips','chest')]; X=np.concatenate(v,1); return np.concatenate([X,np.gradient(X,axis=0)*4],1)
    def loop(s,lo,hi,k=5):
        """best cycle of lo..hi seconds: (start,end)"""
        X=s.feat(); n=len(X); best=(9e9,0,0)
        for L in range(int(lo*30),min(int(hi*30),n-k-1)):
            d=((X[:n-L]-X[L:])**2).sum(1)
            i=int(d.argmin())
            if d[i]<best[0]: best=(d[i],i,i+L)
        return best
    def close(s,bl=.2):
        """bend the end into the start so the loop has no jump"""
        n=len(s); m=max(2,int(n*bl)); w=np.zeros(n); t=np.linspace(0,1,m); w[-m:]=t*t*(3-2*t)
        for k in ORDER:
            q=s.W[k]; d=(q[0]*q[-1].inv()).as_rotvec(); s.W[k]=Ro.from_rotvec(d[None]*w[:,None])*q
        s.hp[:,1]+=w*(s.hp[0,1]-s.hp[-1,1]); return s
    def still(s,z=False):
        """take the travel out; returns the speed it had (m/s)"""
        n=len(s); t=np.arange(n)/max(1,n-1); d=s.hp[-1]-s.hp[0]; v=np.hypot(d[0],d[2])/((n-1)/30)
        for a in(0,2): s.hp[:,a]-=s.hp[0,a]+t*d[a]; s.hp[:,a]-=s.hp[:,a].mean()
        return v
    def flip(s):
        c=s.cut(0,len(s)); 
        def m(r): q=r.as_quat(); q[:,1]*=-1; q[:,2]*=-1; return Ro.from_quat(q)
        for k in ORDER: o=k if k[-1] not in 'LR' or k in('hips',) else k[:-1]+('R' if k[-1]=='L' else 'L'); c.W[k]=m(s.W[o])
        c.hp[:,0]*=-1; return c
    def damp(s,k,a,ref=None):
        """calm a bone (a<1) around its mean"""
        q=s.W[k]; c=q.mean(); s.W[k]=c*Ro.from_rotvec((c.inv()*q).as_rotvec()*a)
    def local(s):
        o={}
        for k in ORDER: o[k]=(s.W[PAR[k]].inv()*s.W[k] if k in PAR else s.W[k]).as_quat()
        for k in o:
            q=o[k]
            for i in range(1,len(q)):
                if q[i]@q[i-1]<0: q[i]*=-1
        return o
if __name__=='__main__':
    for n in sys.argv[1:]:
        c=Clip(n); v=np.linalg.norm(np.diff(c.hp[:,[0,2]],axis=0),axis=1)*30; hd=[np.linalg.norm(np.diff(c.hp+c.W['chest'].apply([0,.3,0])+0,axis=0),axis=1)]
        def hand(S): p=c.W['chest'].apply(REST['ua'+S]-REST['chest'])+c.W['ua'+S].apply(REST['fa'+S]-REST['ua'+S]); p=p+c.W['fa'+S].apply(REST['ha'+S]-REST['fa'+S]); return np.linalg.norm(np.diff(p,axis=0),axis=1)*30
        hL,hR=hand('L'),hand('R'); print(n,'%.1fs'%(len(c)/30),'travel %.1f'%c.travel,'speed med %.2f max %.2f'%(np.median(v),v.max()),'hands',' '.join('%.0f'%max(hL[i:i+15].max(),hR[i:i+15].max()) for i in range(0,len(hL),15))[:150])
