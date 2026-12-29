"""Two original pieces: the Cursed Wasteland (a low string pedal, distant bells that never finish their tune, resonating stone, 54 BPM) and the Unborn God (unstable low strings, glass drones, bass glissando, muted percussion, bars of 5 and 4, a wordless choir, 76 BPM). Both loop."""
import os
S_=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); g=np.random.default_rng(59)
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
def stone(m,d=6.): t=np.arange(int(d*SR))/SR; F=f(m); return sum(a*np.sin(2*np.pi*F*r*t*(1+.0007*np.sin(2*np.pi*.23*t+r)))*np.exp(-t*k) for r,a,k in((1,1,.5),(1.503,.5,.7),(2.41,.32,1.1),(3.93,.16,1.8)))*np.clip(t/.35,0,1)*np.clip((d-t)/.8,0,1)
def slide(m0,m1,d): t=np.arange(int(d*SR))/SR; ph=2*np.pi*np.cumsum(f(m0+(m1-m0)*np.clip(t/d,0,1)**1.6))/SR; return (np.sin(ph)+.5*np.sin(2*ph)+.3*np.sin(3*ph))*np.sin(np.pi*t/d)**.6
# --- the wasteland: E flat minor, 54 BPM, 20 bars of 4. The bells play the first half of a lullaby and never the second.
q=60/54; B=loop(int(q*80*SR)); ch=[(39,46,54),(39,46,54),(35,47,54),(42,49,58),(37,44,53),(39,46,54),(35,47,51),(34,46,53),(42,49,54),(39,46,54)]
for i in range(20):
    c=ch[i%10]; T=i*4*q
    for n,v,p in zip(c,(.14,.075,.05),(-.2,.25,.0)): put(B,bow(n,4*q+2.2,3.2,380),T,p,v)
    i%3==1 and put(B,stone(c[1]-12,7.),T+q,g.uniform(-.7,.7),.05); i%2==0 and put(B,wind(8*q+2,180,620),T,g.uniform(-.6,.6),.085)
    if i%10 in(4,5,9): [put(B,voice(n+12,4*q+.8),T+.02,p,.034) for n,p in((c[1],-.3),(c[2],.3))]
for b,m in((0,78),(1,77),(2,75),(3.5,70),(16,78),(17,77),(18,75),(19.5,73),(21,70),(32,82),(33,80),(34,78),(35.5,77),(37,75),(48,78),(49,77),(50,75),(64,78),(65,77),(66,75),(67.5,70)): put(B,mbox(m,3.4,-.05),b*q+g.uniform(0,.03),g.uniform(-.4,.4),.060); put(B,glass(m-12,4.),b*q,g.uniform(-.6,.6),.014)
save(B,'waste',.60)
# --- the Unborn God: B flat, 76 BPM, 32 bars that go 5, 4, 5, 4. It is learning how a song goes.
q=60/76; N=32; L_=[5 if i%2==0 else 4 for i in range(N)]; at=np.cumsum([0]+L_); B=loop(int(q*at[-1]*SR)); R=[22,22,23,22,25,23,21,22]
for i in range(N):
    T=at[i]*q; c=R[i%8]; n=L_[i]
    put(B,bow(c,n*q+.6,5.4,260),T,-.15,.42); put(B,bow(c+12+.18*(i%3-1),n*q+.4,5.8,480),T,.2,.17); put(B,glass(70+[0,1,0,3,6,5,1,0][i%8],6.),T,.4,.040); put(B,glass(77+[0,0,1,1,-1,-1,0,0][i%8]+.12,6.),T+q,-.5,.022)
    i%4==3 and put(B,slide(c+24,c+10,n*q*.95),T,.1,.10); i%4==1 and put(B,slide(c+12,c+22,n*q*.9),T,-.2,.07); i%8==7 and put(B,stone(c+24,5.),T,0,.12)
    if i>=4: [put(B,drum(g.choice([38,42,46])),T+b*q+g.uniform(0,.008),g.uniform(-.3,.3),v*.42) for b,v in ([(0,1.),(1.5,.55),(3,.8),(4.5,.5)] if n==5 else [(0,1.),(.75,.5),(2.,.8),(3.25,.6),(3.5,.7)])]
    if i>=8: [put(B,tick(g.uniform(.4,.9)),T+b*q/2+g.uniform(0,.01),g.uniform(-.8,.8),g.uniform(.03,.08)) for b in range(n*2) if g.random()<.45]
    if i>=12: [put(B,voice([58,58,59,58,61,59,57,58][i%8]+d_,n*q+.5),T,p,.055) for d_,p in((0,-.3),(7,.3))]
    if i>=20: [put(B,mbox([78,77,75,70,73][k%5],2.2,-.08*k),T+k*q,g.uniform(-.3,.3),.045) for k in range(n)] # the lullaby from outside: it was listening
save(B,'unborn',.90)
