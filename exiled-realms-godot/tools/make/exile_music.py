"""Two original pieces: Sovereign's Exile (a far resonance, a table being laid, almost nothing, 50 BPM) and Aurevon (slow monumental low strings, massive brass, restrained choir drones, rising offbeat drums, then stark silence, 88 BPM). Both loop."""
import os
S_=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'waste_music.py')).read(); exec(S_[:S_.index('# --- the wasteland')]); g=np.random.default_rng(88)
def brass(m,d,b=1.): # a wall of horns: it grows, and it opens
    t=np.arange(int(d*SR))/SR; o=0
    for q in(-.06,.0,.05):
        F=f(m+q); ph=2*np.pi*np.cumsum(F*(1+.0035*np.sin(2*np.pi*4.6*t+q*40)*np.clip(t-.5,0,1)))/SR; env=np.clip(t/.16,0,1)*(.65+.35*np.clip(t/(d*.6),0,1)); o=o+sum(np.sin(k*ph)*(1/k)*np.exp(-(k-1)*.34*(1.6-b*env)) for k in range(1,11))
    return o/3*np.clip(t/.12,0,1)*np.clip((d-t)/.35,0,1)
def anvil(): t=np.arange(int(1.1*SR))/SR; return sum(a*np.sin(2*np.pi*F*t)*np.exp(-t*k) for F,a,k in((412,1,7),(1130,.6,9),(1873,.4,12),(2750,.25,17)))*np.clip(t/.001,0,1)
def plate(m): t=np.arange(int(1.6*SR))/SR; F=f(m); return (np.sin(2*np.pi*F*t)*np.exp(-t*4)+.6*np.sin(2*np.pi*F*2.74*t)*np.exp(-t*7)+.3*np.sin(2*np.pi*F*5.2*t)*np.exp(-t*13))*np.clip(t/.001,0,1)
# --- the exile: D, 50 BPM, 18 bars of 4. Somebody is laying a table, a long way off, and humming.
q=60/50; B=loop(int(q*72*SR)); ch=[(38,45,57),(38,45,60),(34,46,58),(36,43,55),(38,45,57),(41,48,57),(34,46,62),(33,45,61),(38,45,57)]
for i in range(18):
    c=ch[i%9]; T=i*4*q
    for n,v,p in zip(c,(.13,.055,.04),(-.2,.25,.0)): put(B,bow(n,4*q+2.4,3.,340),T,p,v)
    i%2==0 and put(B,stone(c[1],8.),T+q*.5,g.uniform(-.8,.8),.05); i%3==0 and put(B,wind(9*q,140,420),T,g.uniform(-.6,.6),.075)
    if i%9 in(3,4,8): [put(B,voice(n+12,4*q+.8),T+.02,p,.026) for n,p in((c[1],-.3),(c[2],.3))]
    for b in range(4):
        if g.random()<.34: put(B,plate(g.choice([84,86,89,91,81])),T+b*q+g.uniform(0,.5),g.uniform(-.8,.8),g.uniform(.008,.018))
for b,m in((8,69),(9,67),(10,65),(11.5,62),(24,69),(25,72),(26,70),(27.5,69),(29,65),(44,69),(45,67),(46,65),(47.5,62),(49,61),(50.5,62),(62,74),(63,72),(64,69),(65.5,67),(67,65)): put(B,mbox(m,3.6,.02),b*q+g.uniform(0,.04),g.uniform(-.3,.3),.040)
save(B,'exile',.52)
# --- Aurevon: D minor, 88 BPM, 48 bars of 4. It is built like a cathedral: floor, pillars, roof; and twice the light goes out.
q=60/88; N=48; B=loop(int(q*4*N*SR)); pr=[(26,50,53,57),(26,50,53,57),(22,46,53,58),(22,46,50,58),(24,48,52,55),(24,48,55,60),(21,45,52,61),(21,45,49,57)]
hush={22,23,46,47}
for i in range(N):
    T=i*4*q; c=pr[(i//2*2//2)%8] if i<24 else pr[(i//2)%8]; k=0 if i<8 else 1 if i<16 else 2 if i<24 else 1 if i<28 else 3
    if i in hush: # stark silence, and one plate
        i in(22,46) and put(B,plate(81),T+2*q,.2,.05); i in(23,47) and put(B,stone(38,6.),T,0,.06); continue
    put(B,bow(c[0],4*q+.5,5.6,300),T,-.1,.46); put(B,bow(c[0]+12,4*q+.4,5.2,520),T,.15,.24); put(B,bow(c[1],4*q+.4,4.6,700),T,-.35,.10)
    if k>=1: [put(B,voice(n+(12 if n<52 else 0),4*q+.7),T,p,.050) for n,p in((c[2],-.4),(c[3],.4))]
    if k>=1 and i%2==0: [put(B,brass(n,7.4*q,.7+.12*k),T,p,v) for n,p,v in((c[0]+12,-.15,.125),(c[1],.2,.075))]
    if k>=2 and i%2==0: [put(B,brass(n,3.6*q,1.0),T+4*q*(j%2),p,.055) for j,(n,p) in enumerate(((c[2],-.4),(c[3],.4)))]
    if k>=1: [put(B,drum(g.choice([36,40])),T+b*q+g.uniform(0,.006),g.uniform(-.2,.2),v*.55) for b,v in((0,1.),(2.5,.7))]
    if k>=2: [put(B,tom(g.choice([62,74,88])),T+b*q,g.uniform(-.6,.6),.20) for b in((1.5,2.5,3.5) if i%2 else (.5,1.5,3.5))]; put(B,anvil(),T+2*q,.3,.030)
    if k>=3: [put(B,pizz(c[0]+24+d_,.5),T+b*q/2,(-.5 if b%2 else .5),.10) for b,d_ in enumerate((0,12,7,12,3,12,7,12))]; i%4==3 and [put(B,drum(44),T+(3+j/4)*q,-.4+.25*j,.36+.1*j) for j in range(4)]
for b0 in(64,112,144): # the theme: five notes that go up, and one that will not come down
    for b,m,d in((0,62,1.8),(2,65,1.8),(4,69,2.8),(7,70,1.),(8,74,5.),(14,73,2.),(16,69,4.),(20,65,1.8),(22,67,1.8),(24,69,6.)):
        if b0+b<184: put(B,brass(m,d*q,1.1),(b0+b)*q,-.05,.085); put(B,voice(m+12,d*q+.4),(b0+b)*q,.2,.035)
save(B,'aurevon',.92)
