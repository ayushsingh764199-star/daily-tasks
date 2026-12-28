"""Two original pieces: the swamp (low bowed drone, slow harp, a lonely reed pipe, water, 63 BPM) and the Puppeteer (a music box that is out of tune, plucked strings, a small drum and sudden silences, 92 BPM). Both loop."""
import os
S_=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); g=np.random.default_rng(31)
def drip(m): n=int(.45*SR); t=np.arange(n)/SR; return np.sin(2*np.pi*(f(m)*t+f(m)*.06*(1-np.exp(-t*38))))*np.exp(-t*15)*np.clip(t/.002,0,1)
def frog(F,d=.16): t=np.arange(int(d*SR))/SR; return np.sin(2*np.pi*F*t+1.6*np.sin(2*np.pi*F*.5*t))*(.5+.5*np.sin(2*np.pi*34*t))*np.sin(np.pi*t/d)**.7
def pipe(m,d): t=np.arange(int(d*SR))/SR; v=1+.008*np.sin(2*np.pi*4.4*t)*np.clip(t-.35,0,1); ph=2*np.pi*np.cumsum(f(m)*v)/SR; return (np.sin(ph)+.42*np.sin(3*ph)+.16*np.sin(5*ph)+.05*g.normal(size=len(t)))*np.clip(t/.09,0,1)*np.clip((d-t)/.22,0,1)
def mbox(m,d=2.6,off=0.): t=np.arange(int(d*SR))/SR; F=f(m+off); return (np.sin(2*np.pi*F*t)+.5*np.sin(2*np.pi*F*2.004*t)*np.exp(-t*2)+.34*np.sin(2*np.pi*F*5.43*t)*np.exp(-t*9)+.12*np.sin(2*np.pi*F*8.9*t)*np.exp(-t*22))*np.exp(-t*2.3)*np.clip(t/.0015,0,1)
def pizz(m,d=.9): t=np.arange(int(d*SR))/SR; return pluck(m,d,.6)[:len(t)]*np.exp(-t*5.)*1.2+np.sin(2*np.pi*f(m)*t)*np.exp(-t*9)*.5
def tick(h=1.): n=int(.05*SR); t=np.arange(n)/SR; return sosfilt(butter(2,[1500*h,6000*min(1.,h)+2200],'band',fs=SR,output='sos'),g.normal(size=n))*np.exp(-t*110)
def tom(F=70): t=np.arange(int(.6*SR))/SR; return np.sin(2*np.pi*(F*t+F*(1-np.exp(-t*26))/26*2))*np.exp(-t*9)
# --- the swamp: A minor that keeps leaning on its sixth, 63 BPM, 20 bars of 4
q=60/63; B=loop(int(q*80*SR)); ch=[(33,45,52),(33,45,53),(29,41,48),(31,43,50),(33,45,52),(38,45,53),(28,40,47),(33,45,52),(29,41,48),(28,40,44)]
for i in range(20):
    c=ch[i%10]; T=i*4*q
    for n,v,p in zip(c,(.13,.08,.06),(-.2,.25,.0)): put(B,bow(n,4*q+1.9,3.8,540),T,p,v)
    pat=[c[1],c[2],c[1]+12,c[2]+12,c[1]+15 if i%10!=9 else c[1]+16,c[2]+12]
    for k,n in enumerate(pat): (g.random()<.86) and put(B,pluck(n,3.4,.34),T+(k*.66+.02)*q+g.uniform(0,.03),[-.5,.4,-.2,.5,.1,-.4][k],.115)
for b,m,d in((8,69,2.5),(10.5,71,.5),(11,72,3),(15,71,1),(16,69,3),(20,65,2),(22,64,4),(32,76,2.5),(34.5,74,.5),(35,72,3),(39,71,1),(40,69,2),(42,68,4),(52,72,2),(54,71,1),(55,69,1),(56,64,5),(68,69,2),(70,65,2),(72,64,2),(74,62,1),(75,64,4)): put(B,pipe(m,d*q+.2),b*q,.2,.050)
for _ in range(34): put(B,drip(g.choice([81,84,86,88,91])),g.uniform(0,80*q),g.uniform(-.9,.9),g.uniform(.010,.032))
for _ in range(22):
    T=g.uniform(0,78*q); F=g.choice([96,118,141,170]); p=g.uniform(-.9,.9); [put(B,frog(F*(1+.01*k)),T+k*.27,p,.030) for k in range(g.integers(1,4))]
save(B,'swamp',.64)
# --- the Puppeteer: E flat minor in three, 92 BPM, 48 bars. It stops when it likes.
q=60/92; N=48; B=loop(int(q*3*N*SR)); H=[(39,54,58,63),(39,54,58,63),(35,54,59,63),(34,53,58,62),(39,54,58,66),(44,56,59,63),(34,53,56,62),(34,53,58,62)]; stop={15,23,31,39,47}
tune=[[(0,75,1),(1,78,1),(2,77,1)],[(0,75,2),(2,70,1)],[(0,71,1),(1,75,1),(2,74,1)],[(0,70,3)],[(0,75,1),(1,78,1),(2,82,1)],[(0,80,2),(2,78,1)],[(0,77,1),(1,74,1),(2,71,1)],[(0,70,3)]]
for i in range(N):
    T=i*3*q; c=H[i%8]
    if i in stop: put(B,mbox(tune[i%8][0][1]+12,3.,.12),T+.02,.1,.05); continue
    for b,m,d in tune[i%8]:
        off=g.choice([0,.16,-.12,.08]) ; put(B,mbox(m+12,2.6,off),T+b*q+g.uniform(0,.012),.18,.17 if i<16 else .15); i>=16 and put(B,mbox(m+24,1.6,off+.2),T+b*q+.03,-.3,.035)
    put(B,pizz(c[0]-12 if c[0]>38 else c[0]),T,-.1,.44)
    for b in(1,2): [put(B,pizz(n),T+b*q+g.uniform(0,.008),[-.4,.1,.45][k],.15) for k,n in enumerate(c[1:])]
    if i>=8: put(B,tom(62),T,0,.34); i%4==3 and [put(B,tom(80),T+(2+k*.33)*q,.2,.16) for k in range(3)]
    for b in range(6): g.random()<(.35 if i<16 else .6) and put(B,tick(g.uniform(.6,1.4)),T+b*q/2+g.uniform(0,.006),g.uniform(-.8,.8),g.uniform(.03,.09))
    if i>=16 and i%2==0: put(B,bow(c[1]-12,6*q+.4,5.6,700),T,-.3,.09); put(B,bow([75,71,75,74][i//2%4],6*q+.4,6.4,1700),T,.35,.040)
    if i>=32: put(B,bow([63,66,63,62,63,68,65,62][i%8],3*q+.3,6.2,1500),T,0,.085); put(B,tom(48),T,0,.26)
save(B,'puppeteer',.88)
