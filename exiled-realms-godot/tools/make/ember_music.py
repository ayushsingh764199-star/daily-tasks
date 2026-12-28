"""Two original pieces: the caldera (low strings, far hammers, a lonely horn, 72 BPM) and the Bellkeeper (great bells, ritual drums, scraped metal, growling bass, 82 BPM). Both loop."""
import os
S_=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); g=np.random.default_rng(8)
def bell(m,d=7.,hard=1.): t=np.arange(int(d*SR))/SR; F=f(m); return sum(a*np.sin(2*np.pi*F*r*t+g.random()*6)*np.exp(-t*q) for r,a,q in((.5,.9,.35),(1,1,.55),(1.183,.55,.8),(1.506,.45,1.),(2.,.7,1.2),(2.51,.3*hard,2.),(3.01,.22*hard,2.6),(4.17,.16*hard,4.),(5.43,.10*hard,6.)))*np.clip(t/.003,0,1)
def drum(F=58,d=1.5,k=9.,n_=.22): t=np.arange(int(d*SR))/SR; x=np.sin(2*np.pi*(F*t+F*.9*(1-np.exp(-t*16))/16*4))*np.exp(-t*4.2); y=sosfilt(butter(2,[90,900],'band',fs=SR,output='sos'),g.normal(size=len(t)))*np.exp(-t*k*3); return x+y*n_*3
def anvil(m=91,d=1.6): t=np.arange(int(d*SR))/SR; return sum(a*np.sin(2*np.pi*f(m)*r*t)*np.exp(-t*q) for r,a,q in((1,1,5),(1.47,.6,7),(2.09,.5,8),(2.93,.3,12)))*np.clip(t/.001,0,1)
def scrape(d=2.4,lo=900,hi=4200): n=int(d*SR); t=np.arange(n)/SR; x=sosfilt(butter(3,[lo,hi],'band',fs=SR,output='sos'),g.normal(size=n)); m=(.55+.45*np.sin(2*np.pi*(17*t+6*t*t))); return x*m*np.sin(np.pi*t/d)**1.6
def growl(m,d): t=np.arange(int(d*SR))/SR; ph=2*np.pi*f(m)*t; x=np.tanh(2.6*(np.sin(ph)+.5*np.sin(2*ph+.3)+.3*np.sin(3.01*ph))*(1+.35*np.sin(2*np.pi*5.4*t))); x=sosfilt(butter(2,700,'low',fs=SR,output='sos'),x); return x*np.clip(t/.05,0,1)*np.clip((d-t)/.3,0,1)
def horn(m,d): t=np.arange(int(d*SR))/SR; ph=2*np.pi*np.cumsum(f(m)*(1+.003*np.sin(2*np.pi*4.4*t)*np.clip(t-.5,0,1)))/SR; b=np.clip(t/.25,0,1)*np.clip((d-t)/.5,0,1); return sum(np.sin(ph*k)/k*np.exp(-k*(1.15-.55*b)) for k in range(1,9))*b
# --- the caldera: E minor with a low second, 72 BPM, 18 bars of 4
q=60/72; B=loop(int(q*72*SR)); ch=[(40,47,55),(40,47,55),(36,48,55),(38,45,54),(40,47,55),(33,45,52),(41,48,57),(40,47,55),(40,47,52)]
for i in range(18):
    c=ch[i%9]
    for n,v,p in zip(c,(.15,.06,.045),(-.2,.25,-.35)): put(B,bow(n,4*q+1.5,4.3,650 if n<44 else 900),i*4*q,p,v)
    if i%2==0: put(B,drum(50,1.8,8,.12),i*4*q,0,.30)
    for b in((0,1.5,2) if i%3 else (0,)): put(B,anvil(g.choice([88,91]),1.4),(i*4+b+.5)*q+g.uniform(0,.02),g.choice([-.6,.55]),.018)
for b,m,d in((8,64,3),(11,67,1),(12,66,2),(14,62,2),(16,64,4),(24,59,2),(26,60,2),(28,59,4),(40,67,3),(43,71,1),(44,69,2),(46,65,2),(48,64,4),(56,64,2),(58,62,1),(59,60,1),(60,59,4)): put(B,horn(m,d*q+.4),b*q,.12,.11)
for b,m in((3,76),(21,71),(35,79),(53,76),(66,71)): put(B,bell(m,5.,.5),b*q,g.uniform(-.6,.6),.022)
save(B,'caldera',.68)
# --- the Bellkeeper: C minor, 82 BPM, 20 bars of 4. The great bell falls on every fourth bar, and everything else waits for it.
q=60/82; B=loop(int(q*80*SR)); base=[36,36,34,36,32,32,31,31,36,36,37,36,32,34,31,31,36,34,32,31]
for i,m in enumerate(base):
    T=i*4*q
    if i%4==0: put(B,bell(36,9.,1.),T,0,.34); put(B,bell(48,6.,1.),T,.2,.09)
    elif i%2==0: put(B,bell(43 if i%8==2 else 39,6.,.8),T,-.3,.13)
    for b,v in((0,.5),(1.5,.24),(2,.34),(2.75,.22),(3,.30)) if i%4!=3 else ((0,.5),(1,.26),(1.5,.28),(2,.34),(2.5,.30),(3,.4),(3.33,.32),(3.66,.36)): put(B,drum(g.uniform(50,56),1.5),T+b*q+g.uniform(0,.008),g.uniform(-.35,.35),v)
    for b in(0,1,1.5,2.5,3) if i>=4 else (0,2): put(B,growl(m-0,.62*q if b not in(0,) else .9*q),T+b*q,0,.12)
    put(B,bow(m+12,4*q+.8,5.,900),T,-.25,.055); put(B,bow(m+19 if m!=37 else m+18,4*q+.8,4.7,1000),T,.3,.045)
    if i%5==3: put(B,scrape(g.uniform(1.8,2.8)),T+2*q,g.uniform(-.7,.7),.06)
    if i>=8:
        for b in(.5,1.75,3.5): put(B,anvil(g.choice([84,85,79]),1.),T+b*q,g.choice([-.7,.7]),.030)
for b,m,d in((16,55,3),(19,56,1),(20,55,2),(22,51,2),(24,48,4),(32,60,3),(35,63,1),(36,61,2),(38,58,2),(40,60,4),(48,56,2),(50,58,2),(52,55,4),(64,60,2),(66,58,2),(68,56,2),(70,55,2),(72,51,3),(75,50,1),(76,48,4)): put(B,horn(m,d*q+.35),b*q,-.1,.13); put(B,horn(m-12,d*q+.35),b*q,.15,.10)
save(B,'bell',.86)
