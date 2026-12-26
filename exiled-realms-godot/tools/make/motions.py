from mocap import *
import json
OUT={}
def put(n,c,loop,v=0.,win=None):
    c.ground(win); L=c.local(); OUT[n]={'loop':loop,'len':(len(c)-(1 if loop else 1))/30,'v':round(float(v),3),'rot':{k:np.round(q,4).reshape(-1).tolist() for k,q in L.items()},'hips':np.round(c.hp,4).reshape(-1).tolist()}; print(n,c.n,'%.2fs v=%.2f'%(OUT[n]['len'],v))
STEADY=('r_walk','r_walk2','r_jog','r_run2','r_sprint','r_sneak')
def cyc(n,src,lo,hi,a=0,b=None,win=None,turn=True):
    c=Clip(src,a,b); hi=min(hi,len(c)/30-.4); lo=min(lo,hi*.7); e,i,j=c.loop(lo,hi); c=c.cut(i,j+1)
    d=c.hp[-1]-c.hp[0]; 
    if np.hypot(d[0],d[2])>.3 and turn: c.turn(-np.arctan2(d[0],d[2]))
    v=c.still(); c.close(.25)
    if n in STEADY: # a trained fighter carries his trunk and head level; the legs do the work
        for k,a in(('hips',.55),('chest',.42),('head',.25)): c.damp(k,a)
        m=c.hp.mean(0); c.hp[:,0]=(c.hp[:,0]-m[0])*.35; c.hp[:,2]=(c.hp[:,2]-m[2])*.4; c.hp[:,1]=m[1]+(c.hp[:,1]-m[1])*.8
        for k in('hips','chest','head'): # no lean to one side
            e=c.W[k].mean().as_euler('YXZ'); c.W[k]=Ro.from_euler('YXZ',[e[0],0,0]).inv()*c.W[k]; e=c.W[k].mean().as_euler('XYZ'); c.W[k]=c.W[k]*Ro.from_euler('Z',-c.W[k].mean().as_euler('YXZ')[2])
    put(n,c,True,v,win); return c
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
# --- swimming: real strokes, lying along the way he swims ---
def swim(n,src,a,b,lo,hi):
    c=Clip(src,a,b,0.); u=c.W['chest'].apply([0,1,0]).mean(0); c.turn(-np.arctan2(u[0],u[2])); e,i,j=c.loop(lo,hi); c=c.cut(i,j+1); c.still(); c.close(.3); u=c.W['chest'].apply([0,1,0]).mean(0); c.turn(-np.arctan2(u[0],u[2]))
    for k,q in(('hips',.6),('chest',.6),('head',.4)): c.damp(k,q)
    c.hp-=c.hp.mean(0); L=c.local(); OUT[n]={'loop':True,'len':(len(c)-1)/30,'v':1.,'rot':{k:np.round(q,4).reshape(-1).tolist() for k,q in L.items()},'hips':np.round(c.hp+[0,.96,0],4).reshape(-1).tolist()}; print(n,src,round(OUT[n]['len'],2))
swim('s_crawl','126_12',3,18,1.2,2.4); swim('s_breast','126_06',3,18,1.2,2.6)
# --- climbing: key poses, joined with smooth curves ---
from scipy.interpolate import PchipInterpolator
def keys(n,T,K,loop=False):
    t=np.linspace(0,T[-1],int(round(T[-1]*30))+1); O={}; get=lambda k,i:np.array(K[i].get(k,(0,0,0)),float)
    for k in ORDER+['pos']:
        P=np.array([get(k,i) for i in range(len(T))])
        V=PchipInterpolator(T,P)(t)
        if k=='pos': hp=V+[0,.96,0]
        else:
            q=Ro.from_euler('YXZ',V[:,[1,0,2]]).as_quat()
            for i in range(1,len(q)):
                if q[i]@q[i-1]<0: q[i]*=-1
            O[k]=np.round(q,4).reshape(-1).tolist()
    OUT[n]={'loop':loop,'len':T[-1],'v':0,'rot':O,'hips':np.round(hp,4).reshape(-1).tolist()}; print(n,T[-1])
hang={'uaL':(-2.75,0,.12),'uaR':(-2.75,0,-.12),'faL':(-.35,0,0),'faR':(-.35,0,0),'haL':(-.5,0,0),'haR':(-.5,0,0),'thL':(-.35,0,.05),'shL':(.75,0,0),'ftL':(-.2,0,0),'thR':(-.12,0,-.05),'shR':(.45,0,0),'ftR':(-.2,0,0),'head':(-.35,0,0),'chest':(.05,0,0)}
pull={'uaL':(-1.55,0,.35),'uaR':(-1.55,0,-.35),'faL':(-2.0,0,0),'faR':(-2.0,0,0),'haL':(-.3,0,0),'haR':(-.3,0,0),'thL':(-.9,0,.1),'shL':(1.3,0,0),'ftL':(.1,0,0),'thR':(-.2,0,-.05),'shR':(.5,0,0),'head':(-.25,0,0),'chest':(.25,0,0)}
press={'hips':(.55,0,0),'uaL':(-.35,0,.25),'uaR':(-.35,0,-.25),'faL':(-.45,0,0),'faR':(-.45,0,0),'haL':(-.9,0,0),'haR':(-.9,0,0),'thL':(-2.0,0,.25),'shL':(1.9,0,0),'ftL':(.1,0,0),'thR':(-.35,0,-.05),'shR':(.6,0,0),'head':(-.5,0,0),'chest':(.35,0,0),'pos':(0,-.05,0)}
kneel={'hips':(.35,0,0),'uaL':(-.6,0,.15),'uaR':(-.1,0,-.2),'faL':(-.6,0,0),'faR':(-.7,0,0),'thL':(-1.75,0,.12),'shL':(1.75,0,0),'ftL':(-.3,0,0),'thR':(-.9,0,-.1),'shR':(1.65,0,0),'ftR':(-.5,0,0),'head':(-.35,0,0),'chest':(.3,0,0),'pos':(0,-.42,0)}
rise={'uaL':(.05,0,.12),'uaR':(.05,0,-.12),'faL':(-.3,0,0),'faR':(-.3,0,0),'thL':(-.25,0,.04),'shL':(.35,0,0),'ftL':(-.1,0,0),'thR':(-.05,0,-.04),'shR':(.2,0,0),'ftR':(-.1,0,0),'chest':(.08,0,0),'pos':(0,-.03,0)}
keys('c_mantle',[0,.14,.42,.66,.92,1.2],[hang,hang,pull,press,kneel,rise])
keys('c_vault',[0,.16,.36,.62],[press,press,kneel,rise])
def up(a): # one arm and the other leg reach up, then change over
    o=dict(hang); A,B=('L','R') if a else ('R','L'); g=1 if a else -1
    o['ua'+A]=(-2.95,0,.10*(1 if A=='L' else -1)); o['fa'+A]=(-.15,0,0); o['ua'+B]=(-2.0,0,.25*(1 if B=='L' else -1)); o['fa'+B]=(-1.45,0,0); o['th'+B]=(-1.35,0,.22*(1 if B=='L' else -1)); o['sh'+B]=(1.65,0,0); o['ft'+B]=(.1,0,0); o['th'+A]=(-.15,0,.08*(1 if A=='L' else -1)); o['sh'+A]=(.35,0,0); o['hips']=(0,0,.05*g); o['chest']=(.08,.08*g,-.05*g); o['pos']=(.03*g,0,0); return o
keys('c_climb',[0,.25,.5,.75,1.],[up(1),hang,up(0),hang,up(1)],True); keys('c_hang',[0,1.5,3.],[hang,{**hang,'chest':(.02,.05,0),'thL':(-.42,0,.05)},hang],True)
json.dump(OUT,open('/tmp/motions.json','w'))
