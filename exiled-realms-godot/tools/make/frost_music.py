"""Two original pieces: Frost Peaks (wind, one glass note at a time, a low choir that hardly dares, 58 BPM) and Abaddon (deep bowed bass, breath, sudden drums and deliberate silence, 72 BPM). Both loop."""
import os
S_=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); g=np.random.default_rng(47)
def drip(m): n=int(.45*SR); t=np.arange(n)/SR; return np.sin(2*np.pi*(f(m)*t+f(m)*.06*(1-np.exp(-t*38))))*np.exp(-t*15)*np.clip(t/.002,0,1)
def frog(F,d=.16): t=np.arange(int(d*SR))/SR; return np.sin(2*np.pi*F*t+1.6*np.sin(2*np.pi*F*.5*t))*(.5+.5*np.sin(2*np.pi*34*t))*np.sin(np.pi*t/d)**.7
def pipe(m,d): t=np.arange(int(d*SR))/SR; v=1+.008*np.sin(2*np.pi*4.4*t)*np.clip(t-.35,0,1); ph=2*np.pi*np.cumsum(f(m)*v)/SR; return (np.sin(ph)+.42*np.sin(3*ph)+.16*np.sin(5*ph)+.05*g.normal(size=len(t)))*np.clip(t/.09,0,1)*np.clip((d-t)/.22,0,1)
def mbox(m,d=2.6,off=0.): t=np.arange(int(d*SR))/SR; F=f(m+off); return (np.sin(2*np.pi*F*t)+.5*np.sin(2*np.pi*F*2.004*t)*np.exp(-t*2)+.34*np.sin(2*np.pi*F*5.43*t)*np.exp(-t*9)+.12*np.sin(2*np.pi*F*8.9*t)*np.exp(-t*22))*np.exp(-t*2.3)*np.clip(t/.0015,0,1)
def pizz(m,d=.9): t=np.arange(int(d*SR))/SR; return pluck(m,d,.6)[:len(t)]*np.exp(-t*5.)*1.2+np.sin(2*np.pi*f(m)*t)*np.exp(-t*9)*.5
def tick(h=1.): n=int(.05*SR); t=np.arange(n)/SR; return sosfilt(butter(2,[1500*h,6000*min(1.,h)+2200],'band',fs=SR,output='sos'),g.normal(size=n))*np.exp(-t*110)
def tom(F=70): t=np.arange(int(.6*SR))/SR; return np.sin(2*np.pi*(F*t+F*(1-np.exp(-t*26))/26*2))*np.exp(-t*9)
def glass(m,d=5.): t=np.arange(int(d*SR))/SR; F=f(m); return (np.sin(2*np.pi*F*t)+.35*np.sin(2*np.pi*F*2.756*t)*np.exp(-t*2.2)+.16*np.sin(2*np.pi*F*5.4*t)*np.exp(-t*5))*np.exp(-t*.95)*np.clip(t/.004,0,1)*np.clip((d-t)/.5,0,1)
def wind(d,lo,hi,k=1.): n=int(d*SR); t=np.arange(n)/SR; x=sosfilt(butter(2,[lo,hi],'band',fs=SR,output='sos'),g.normal(size=n)); return x*np.sin(np.pi*t/d)**1.6*(.75+.25*np.sin(2*np.pi*.7*t+g.uniform(0,6)))*k
def voice(m,d): # a few people humming, not quite together
    t=np.arange(int(d*SR))/SR; o=0
    for q in range(4): F=f(m+g.uniform(-.07,.07)); ph=2*np.pi*np.cumsum(F*(1+.006*np.sin(2*np.pi*g.uniform(4.2,5.4)*t+q)))/SR; o=o+(np.sin(ph)+.5*np.sin(2*ph)+.22*np.sin(3*ph)+.07*np.sin(4*ph))*np.clip((t-.06*q)/.7,0,1)
    return o/4*np.clip((d-t)/.9,0,1)
def drum(F=44,d=1.1): t=np.arange(int(d*SR))/SR; return (np.sin(2*np.pi*(F*t+F*(1-np.exp(-t*20))/20*2.4))*np.exp(-t*4.6)+.25*sosfilt(butter(2,900,'low',fs=SR,output='sos'),g.normal(size=len(t)))*np.exp(-t*26))
# --- the mountains: D dorian, 58 BPM, 20 bars of 4
q=60/58; B=loop(int(q*80*SR)); ch=[(38,50,57),(38,50,57),(36,48,55),(43,50,59),(41,48,57),(38,50,57),(36,48,52),(45,52,57),(41,48,55),(38,50,57)]
for i in range(20):
    c=ch[i%10]; T=i*4*q
    for n,v,p in zip(c,(.12,.07,.05),(-.2,.25,.0)): put(B,bow(n,4*q+2.2,3.,420),T,p,v)
    i%2==0 and put(B,wind(8*q+2,260,900),T,g.uniform(-.6,.6),.10); i%4==2 and put(B,wind(4*q,1200,3400),T,g.uniform(-.8,.8),.030)
    if i%10 in(3,4,8,9): [put(B,voice(n+12,4*q+.8),T+.02,p,.052) for n,p in((c[1],-.3),(c[2],.3))]
for b,m,d in((0,81,1),(3,77,1),(6,76,1),(10,74,1),(16,79,1),(18,76,1),(22,72,1),(24,74,1),(28,69,1),(32,77,1),(33,76,1),(36,74,1),(40,81,1),(43,84,1),(46,83,1),(50,79,1),(56,76,1),(58,77,1),(62,74,1),(64,72,1),(68,74,1),(72,69,1),(75,72,1),(77,74,1)): put(B,glass(m),b*q+g.uniform(0,.04),g.uniform(-.5,.5),.075); g.random()<.4 and put(B,glass(m+12,3.),b*q+.5*q,g.uniform(-.7,.7),.020)
save(B,'frost',.60)
# --- Abaddon: C sharp, 72 BPM, 40 bars of 4. It keeps stopping, to listen.
q=60/72; N=40; B=loop(int(q*4*N*SR)); R=[25,25,26,25,28,26,24,25]; hush={7,15,23,31,39}
for i in range(N):
    T=i*4*q; c=R[i%8]
    if i in hush: put(B,wind(3.4*q,300,1100),T+.2,0,.16); put(B,glass(73 if i%16==7 else 74,3.5),T+2.2*q,.2,.035); continue
    put(B,bow(c,4*q+.5,5.2,300),T,-.15,.42); put(B,bow(c+12,4*q+.4,5.6,520),T,.2,.18); put(B,wind(1.7*q,200,760),T+2*q,-.3,.13); put(B,wind(1.2*q,420,1500),T+3.1*q,.3,.08)
    pat=[(0,1.),(.5,.5),(1.75,.7),(3.,.6)] if i%4!=3 else [(0,1.),(.25,.6),(.5,.8),(1.,.5),(2.5,.9),(2.75,.7),(3.,1.),(3.5,.8)]
    if i>=4: [put(B,drum(g.choice([40,44,48])),T+b*q+g.uniform(0,.008),g.uniform(-.3,.3),v*.46) for b,v in pat]
    if i>=8: [put(B,tick(g.uniform(.5,1.1)),T+b*q/2+g.uniform(0,.01),g.uniform(-.8,.8),g.uniform(.03,.09)) for b in range(8) if g.random()<.5]
    if i>=16: put(B,bow([49,50,49,52,53,52,49,48][i%8],4*q+.3,6.,1300),T,.35,.085); i%2 and put(B,bow([56,57,55,56][i//2%4],4*q,6.4,1700),T,-.4,.05)
    if i>=24: put(B,voice([61,62,61,64,65,64,61,60][i%8],4*q+.3),T,.0,.06)
save(B,'abaddon',.90)
