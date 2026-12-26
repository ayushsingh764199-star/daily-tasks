from mocap import *
import json
OUT={}
def put(n,c,loop,v=0.,win=None):
    c.ground(win); L=c.local(); OUT[n]={'loop':loop,'len':(len(c)-(1 if loop else 1))/30,'v':round(float(v),3),'rot':{k:np.round(q,4).reshape(-1).tolist() for k,q in L.items()},'hips':np.round(c.hp,4).reshape(-1).tolist()}; print(n,c.n,'%.2fs v=%.2f'%(OUT[n]['len'],v))
def cyc(n,src,lo,hi,a=0,b=None,win=None,turn=True):
    c=Clip(src,a,b); hi=min(hi,len(c)/30-.4); lo=min(lo,hi*.7); e,i,j=c.loop(lo,hi); c=c.cut(i,j+1)
    d=c.hp[-1]-c.hp[0]; 
    if np.hypot(d[0],d[2])>.3 and turn: c.turn(-np.arctan2(d[0],d[2]))
    v=c.still(); c.close(.25); put(n,c,True,v,win); return c
cyc('r_walk','35_01',.8,1.4); cyc('r_walk2','07_01',.8,1.4); cyc('r_jog','35_17',.55,1.0); cyc('r_jog2','16_35',.5,1.0); cyc('r_run','09_01',.5,.9); cyc('r_run2','127_06',.5,.9); cyc('r_sprint','09_06',.5,.8)
cyc('r_back','111_01',.8,1.6,1,7,turn=False); cyc('r_sneak','136_09',.9,1.8,1,8)
cyc('r_dead','104_41',1.0,3.2,3,12.5,15); cyc('r_dead2','120_22',1.0,3.0,1,10.5,15); cyc('r_limp','91_25',1.0,2.2,3,24,15)
for n,s,a,b in(('r_idle','137_41',2,40),('r_wait','137_28',1,30),('r_lady','137_23',1,36),('r_old','137_32',1,40),('r_wait2','140_06',1,28),('r_wait3','113_21',.5,11)): cyc(n,s,6,10,a,b,31,False)
for n,s,a,b in(('r_talk','18_08',9,17),('r_talk2','19_08',.5,17),('r_angry','18_10',2,13),('r_angry2','80_48',1,8.5)): cyc(n,s,4,7.5,a,b,31,False)
# boxing: a guard loop and the single blows
def reach(c,S):
    f=Ro.from_euler('Y',-np.unwrap(c.yaw)[:,None]); p=c.W['chest'].apply(REST['ua'+S]-REST['chest'])+c.W['ua'+S].apply(REST['fa'+S]-REST['ua'+S]); p=p+c.W['fa'+S].apply(REST['ha'+S]-REST['fa'+S]); return f.apply(p)
def blow(n,src,S,pk,a,b):
    c=Clip(src,0,None,0.); p=reach_w(c,S)[int(pk*30)]; c=c.cut(int((pk-a)*30),int((pk+b)*30)); c.turn(-np.arctan2(p[0],p[2])); c.still(); f=c.feet(); put(n,c,False)
def reach_w(c,S):
    p=c.W['chest'].apply(REST['ua'+S]-REST['chest'])+c.W['ua'+S].apply(REST['fa'+S]-REST['ua'+S]); return p+c.W['fa'+S].apply(REST['ha'+S]-REST['fa'+S])
blow('p_jab','14_02','L',6.3,.24,.34); blow('p_cross','14_01','R',37.4,.34,.36); blow('p_hook','14_02','L',16.57,.34,.36); blow('p_over','14_03','R',25.3,.62,.46); blow('p_body','14_03','R',27.37,.30,.36)

cyc('r_idle','111_28',4,9,1,15,31,False); cyc('r_angry','18_11',3,6.5,1,14,31,False)
def calm(n,src,L,want=0.,a=.5):
    """the quietest L seconds of a standing clip, looking straight ahead"""
    c=Clip(src,a,None,0.); f=c.W['head'].apply([0,0,1]); hy=np.arctan2(f[:,0],f[:,2]); X=c.feat(); m=np.linalg.norm(X[:,51:],axis=1); W=int(L*30); best=None
    for i in range(0,len(c)-W-1,5):
        off=np.abs(np.angle(np.exp(1j*(hy[i:i+W]-c.yaw[i:i+W])))).max(); yd=np.ptp(c.yaw[i:i+W]); sc=abs(m[i:i+W].mean()-want)+off*2.+yd*3+((X[i]-X[i+W])**2).sum()*.6
        if best is None or sc<best[0]: best=(sc,i)
    i=best[1]; c=c.cut(i,i+W+1); c.turn(-c.yaw.mean()); c.still(); c.close(.3); print(' calm',src,round(best[0],2),round(i/30+a,1)); put(n,c,True,0,31)
for n,q,L,w in(('p_guard','14_01',1.6,1.6),('r_idle','111_28',4,0),('r_wait','137_28',5,.3),('r_lady','137_23',5,.3),('r_old','137_32',5,.2),('r_wait2','140_06',5,.2),('r_wait3','113_21',5,0),('r_wait4','77_02',5,0),('r_strong','137_41',6,.1)): calm(n,q,L,w)
def kick(n,src):
    c=Clip(src,0,None,0.); f=c.feet(); best=None
    for S in 'LR':
        r=(f[S]-c.hp)*[1,0,1]; e=np.hypot(r[:,0],r[:,2])*(f[S][:,1]-c.hp[:,1]>-.45); i=int(e[20:-20].argmax())+20
        if best is None or e[i]>best[0]: best=(e[i],i,S,r[i])
    print('kick',src,best); e,i,S,r=best; c=c.cut(max(0,i-14),i+16); c.turn(-np.arctan2(r[0],r[2])); c.still(); put(n,c,False)
kick('p_kick','144_05'); kick('p_kick2','143_24'); kick('p_kick3','111_19')
json.dump(OUT,open('/tmp/motions.json','w'))
