"""One original piece for the Golden Savanna, and two sounds that never stop: wind in dry grass, and forty thousand feet. A thumb piano, a low flute, hand drums that wait for a bigger one. 12/8 at 60 dotted beats, D mixolydian. It loops."""
import os,subprocess,math
D_=os.path.dirname(os.path.abspath(__file__)); S_=open(os.path.join(D_,'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); E_=open(os.path.join(D_,'ember_music.py')).read(); g=np.random.default_rng(39); exec(E_[E_.index('def bell('):E_.index('# --- the caldera')]); U_=open(os.path.join(D_,'under_music.py')).read(); exec(U_[U_.index('def bglass'):U_.index('def click')]); J_=open(os.path.join(D_,'jungle_music.py')).read(); f=lambda m:440*2**((m-69)/12)
def slide(a,b,d): # a steel string: it starts a little too low, and it finds the note
    t=np.arange(int(d*SR))/SR; m=b+(a-b)*np.exp(-t*7); fr=440*2**((m-69)/12)*(1+.004*np.sin(6.2832*5*t)*np.clip(t-.5,0,1)); ph=6.2832*np.cumsum(fr)/SR; return sum(np.sin(ph*k)/k**1.25*np.exp(-t*(.55+.42*k)) for k in range(1,9))*np.clip(t/.006,0,1)*np.clip((d-t)/.2,0,1)
def brush(d=.35): n=int(d*SR); t=np.arange(n)/SR; return sosfilt(butter(2,[2600,8500],'band',fs=SR,output='sos'),g.normal(size=n))*np.exp(-t*13)*np.clip(t/.012,0,1)
def kal(m,d=1.6,v=1.): t=np.arange(int(d*SR))/SR; fr=440*2**((m-69)/12); return (np.sin(6.2832*fr*t)*np.exp(-t*3.4)+.32*np.sin(6.2832*fr*5.4*t)*np.exp(-t*19)+.16*np.sin(6.2832*fr*2*t)*np.exp(-t*7))*np.clip(t/.003,0,1)*v # a thumb on a strip of iron
def breath(m,d): t=np.arange(int(d*SR))/SR; n=len(t); e=np.clip(t/.14,0,1)*np.clip((d-t)/.25,0,1); fr=440*2**((m-69)/12); v=1+.005*np.sin(6.2832*4.8*t)*np.clip(t-.4,0,1); ph=6.2832*np.cumsum(fr*v)/SR; return (np.sin(ph)+.22*np.sin(2*ph)+.07*np.sin(3*ph)+.05*sosfilt(butter(2,[fr*.9,min(fr*3,9000)],'band',fs=SR,output='sos'),g.normal(size=n)))*e
q=60/60/3; BARS=20; B=loop(int(q*12*BARS*SR)); ch=[(38,50,57,62,66),(38,50,57,60,64),(43,50,55,59,62),(38,50,57,62,66),(45,52,57,60,64),(43,50,55,59,62),(36,48,55,60,64),(38,50,57,62,66)]
P1=[0,3,1,4,2,3,0,4,1,3,2,4]; P2=[4,None,2,None,3,None,4,1,None,2,None,3]
for i in range(BARS):
    c=ch[i%8]; T=i*12*q
    for n,v,p in zip(c,(.10,.040,.034,.028),(-.2,.3,.45,-.45)): put(B,bow(n,12*q+1.4,4.,480),T,p,v)
    for k in range(12): put(B,kal(c[P1[k]]+12,1.5,.8+.2*(k%3==0)),T+k*q+g.uniform(0,.010),-.38,.050)
    if i>=4: [put(B,kal(c[P2[k]]+24,1.2),T+k*q+g.uniform(0,.010),.42,.030) for k in range(12) if P2[k] is not None]
    if i>=2: # small drums that keep a place free for a large one
        for k,v in((0,.13),(4,.05),(6,.09),(9,.07),(10,.05)): put(B,drum(98 if k in(4,10) else 74,.5,16,.18),T+k*q,.2 if k in(4,10) else -.15,v)
        [put(B,sosfilt(butter(2,[4200,9500],'band',fs=SR,output='sos'),g.normal(size=int(.09*SR)))*np.exp(-np.arange(int(.09*SR))/SR*46),T+k*q,.5,.020*(1.6 if k%3==0 else 1)) for k in range(12)]
    if i>=12: put(B,drum(46,1.6,7,.12),T,0,.20); put(B,drum(46,1.4,8,.12),T+6*q,0,.13)
for b,m,d in((2,69,6),(2.5,66,3),(2.75,64,3),(3,62,9),(4,64,4),(4.33,67,4),(4.67,66,4),(5,62,10),(8,69,4),(8.33,71,2),(8.5,72,4),(8.84,71,2),(9,69,9),(10,67,6),(10.5,66,3),(10.75,64,3),(11,62,10),(13,74,8),(13.67,72,4),(14,71,6),(14.5,69,6),(15,67,9),(16,69,4),(16.33,72,4),(16.67,71,4),(17,69,6),(17.5,66,6),(18,64,6),(18.5,60,6),(19,62,11)): put(B,breath(m,d*q+.2),b*12*q,.12,.070)
save(B,'savanna',.60)
i=J_.index('OUT_='); exec(J_[i:J_.index("n=int(12*SR)")])
n=int(24*SR); m=n+SR; t=np.arange(m)/SR; gu=.35+.65*np.clip(np.sin(t*6.2832/12)+.5*np.sin(t*6.2832/8+2),0,1.4); x=band(m,1400,6500,51)*.040*gu*(1+.4*np.sin(6.2832*t*3.1)*gu)+band(m,200,700,52)*.035*gu
for o in g.uniform(0,22,13): # crickets and one bird
    o=int(o*SR); d=np.arange(int(.5*SR))/SR; x[o:o+len(d)]+=np.sin(6.2832*g.uniform(3900,4700)*d)*(np.sin(6.2832*27*d)>0)*np.interp(d,[0,.06,.4,.5],[0,1,1,0])*g.uniform(.004,.011)
for o in(4.2,15.6): o=int(o*SR); d=np.arange(int(.9*SR))/SR; ph=6.2832*np.cumsum(620*(1+.22*np.sin(d*7)))/SR; x[o:o+len(d)]+=np.sin(ph)*np.interp(d,[0,.08,.6,.9],[0,1,.6,0])*.035
write(ring(x,n),'x_breeze',.42)
n=int(12*SR); m=n+SR; x=np.zeros(m)
for _ in range(1500): # forty thousand feet, a few at a time
    o=g.integers(0,m-SR//3); d=np.arange(int(.16*SR))/SR; f0=g.uniform(48,92); x[o:o+len(d)]+=np.sin(6.2832*np.cumsum(f0*(1+.8*np.exp(-d*40)))/SR)*np.exp(-d*g.uniform(22,40))*g.uniform(.01,.05)
x+=band(m,60,300,61)*.05+band(m,900,3000,62)*.012
write(ring(x,n),'x_hooves',.55)
