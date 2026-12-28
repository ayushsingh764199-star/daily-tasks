"""Two original pieces: the cave (glass, slow bowed fifths, drops of water, 66 BPM) and Nyx (plucked low strings, brittle clicks, bowed glass, 7/8 at 100 BPM). Both loop."""
import os
S_=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); g=np.random.default_rng(12)
def bglass(m,d): t=np.arange(int(d*SR))/SR; ph=2*np.pi*f(m)*t; tr=1+.25*np.sin(2*np.pi*(4.1+.6*np.sin(t*.7))*t); return (np.sin(ph)+.45*np.sin(2.76*ph+.4)+.18*np.sin(5.4*ph)+.5*np.sin(ph*1.004))*tr*np.clip(t/(d*.35),0,1)**1.5*np.clip((d-t)/(d*.35),0,1)**1.2
def drop(m): n=int(.5*SR); t=np.arange(n)/SR; return np.sin(2*np.pi*(f(m)*t+f(m)*.05*(1-np.exp(-t*40))))*np.exp(-t*16)*np.clip(t/.002,0,1)
def pizz(m,d=1.1): t=np.arange(int(d*SR))/SR; return pluck(m,d,.62)[:len(t)]*np.exp(-t*4.2)*1.2+np.sin(2*np.pi*f(m)*t)*np.exp(-t*8)*.5
def click(h=1.): n=int(.06*SR); t=np.arange(n)/SR; return sosfilt(butter(2,[1800*h,6500*min(1.,h)+2500],'band',fs=SR,output='sos'),g.normal(size=n))*np.exp(-t*95)
def thump(F=48): t=np.arange(int(.9*SR))/SR; return np.sin(2*np.pi*(F*t+F*(1-np.exp(-t*22))/22*3))*np.exp(-t*6)
# --- the cave: F sharp minor with an added second, 66 BPM, 20 bars of 4
q=60/66; B=loop(int(q*80*SR)); ch=[(42,49,56),(42,49,57),(38,45,54),(40,47,56),(42,49,56),(35,47,54),(38,45,52),(37,44,52),(42,49,56),(40,47,54)]
for i in range(20):
    c=ch[i%10]; T=i*4*q
    for n,v,p in zip(c,(.12,.07,.05),(-.25,.2,.35)): put(B,bow(n,4*q+1.8,4.1,620),T,p,v)
    for k,b in enumerate((0,1.5,2.5,3)): (i%2==0 or k%2) and put(B,glass([c[2]+12,c[1]+24,c[2]+17,c[1]+19][k],3.4),T+b*q+g.uniform(0,.02),[-.6,.5,-.2,.7][k],.030)
for b,m,d in((8,73,3),(11,71,1),(12,69,4),(20,68,2),(22,69,2),(24,66,4),(36,73,2),(38,76,2),(40,74,3),(43,73,1),(44,71,4),(56,69,2),(58,68,1),(59,66,1),(60,64,3),(64,66,5)): put(B,flute(m,d*q+.5),b*q,.15,.070); put(B,bglass(m+12,d*q+1.),b*q,-.3,.020)
for _ in range(46): put(B,drop(g.choice([85,88,90,92,95,97])),g.uniform(0,80*q),g.uniform(-.9,.9),g.uniform(.012,.040))
save(B,'under',.66)
# --- Nyx: E minor with a flat second, 7/8, eighth = 0.3 s (100 BPM feel), 32 bars. 2+2+3.
e=60/100/2; N=32; B=loop(int(e*7*N*SR)); low=[28,28,29,28,28,31,29,27]
for i in range(N):
    T=i*7*e; r=low[i%8]
    for b,n,v in((0,r,.42),(1,r+12,.20),(2,r+7,.30),(3,r+12,.18),(4,r,.36),(5,r+13 if i%4==3 else r+10,.24),(6,r+7,.24)):
        if i<4 and b in(1,3,5): continue
        put(B,pizz(n+(0 if n>=31 else 12) if b in(1,3,5) else n+12),T+b*e+g.uniform(0,.006),[-.3,.35,-.1,.4,0,-.4,.2][b],v); b in(0,4) and put(B,pizz(n,1.5),T+b*e,0,.34)
    for b in range(14): g.random()<(.30 if i<8 else .62) and put(B,click(g.uniform(.6,1.5)),T+b*e/2+g.uniform(0,.008),g.uniform(-.9,.9),g.uniform(.03,.10)*(1.5 if b in(0,4,8) else 1))
    if i>=4: put(B,thump(47),T,0,.42); put(B,thump(52),T+4*e,0,.30); i%2 and put(B,thump(58),T+6*e,.1,.22)
    if i%2==0: put(B,bglass([76,77,75,79,76,72,71,70][i//2%8],14*e+.8),T,g.uniform(-.6,.6),.034); put(B,bow(r+12,14*e+.6,4.8,560),T,-.2,.08)
    if i>=16: put(B,bow([52,53,52,55,52,50,51,47][i%8]+12,7*e+.35,5.6,1500),T,.25,.075)
for i,m in((8,64),(9,65),(10,64),(11,60),(12,59),(14,57),(15,58),(20,71),(21,72),(22,71),(23,67),(24,65),(26,64),(27,63),(28,64)): put(B,bow(m,7*e+.5,5.9,1700),i*7*e,-.15,.11); put(B,glass(m+24,3.),i*7*e+2*e,.5,.022)
save(B,'nyx',.86)
