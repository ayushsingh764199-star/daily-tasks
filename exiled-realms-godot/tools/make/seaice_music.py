"""One original piece for the Frozen Sea, and two sounds that never stop: the wind on the ice with the water moving under it, and one single note that nobody will let go of. A shanty in 6/8, very slow, E dorian: the shore sings the first half of every line, and then there is a gap where the boats should answer. It loops."""
import os,subprocess,math
D_=os.path.dirname(os.path.abspath(__file__)); S_=open(os.path.join(D_,'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); F_=open(os.path.join(D_,'frost_music.py')).read(); g=np.random.default_rng(44); exec(F_[F_.index('def drip'):F_.index('def drum(')]); f=lambda m:440*2**((m-69)/12); U_=open(os.path.join(D_,'under_music.py')).read(); exec(U_[U_.index('def bglass'):U_.index('def drop')]); J_=open(os.path.join(D_,'jungle_music.py')).read()
def sing(m,d,v=1.,m0=None): # one woman, a long way off
    t=np.arange(int(d*SR))/SR; a=f(m0 if m0 else m-.35); fr=f(m)+(a-f(m))*np.exp(-t*9); fr*=1+.0065*np.sin(6.2832*5.1*t)*np.clip(t-.45,0,1); ph=6.2832*np.cumsum(fr)/SR; x=np.zeros(len(t))
    for k in range(1,16): F=f(m)*k; A=sum(h*np.exp(-((F-c)/w)**2) for c,w,h in((620,190,1.),(1150,220,.55),(2850,480,.20)))+.05/k; x+=A*np.sin(ph*k+k*.7)
    x+=.03*sosfilt(butter(2,[1800,5200],'band',fs=SR,output='sos'),g.normal(size=len(t))); return x*np.clip(t/.16,0,1)*np.clip((d-t)/.35,0,1)*v
q=60/46/3; BARS=20; B=loop(int(q*6*BARS*2*SR)); ch=[(40,52,59,64,67),(40,52,59,62,67),(45,52,57,61,64),(38,50,57,62,66),(43,50,59,62,67),(42,54,57,62,66),(47,54,59,62,66),(40,52,59,64,67),(36,52,55,60,64),(38,54,57,62,66)]
for b in range(BARS): # two bars of 6/8 each
    T=b*12*q; c=ch[b%10]
    for k,j in enumerate((1,2,3,4,3,2,1,2,3,4,3,2)): put(B,mbox(c[j]+12,2.4)*(.9 if k%6==0 else .6),T+k*q+g.uniform(0,.012),-.35+.07*k,.042)
    put(B,bow(c[0]-(12 if c[0]>44 else 0),12*q+.6),T,0,.050); put(B,bow(c[1],12*q+.6),T,-.3,.022); b%2 or put(B,bglass(c[3]+12,12*q*2),T,.3,.016)
    if b>=4: put(B,tom(52),T,0,.14); put(B,tom(52),T+6*q,0,.09); put(B,tom(70),T+5*q,.2,.05)
    if b%5==3: put(B,wind(5.,300,1400),T,.5,.10)
for b,m,d in((1,64,3),(1.25,67,2),(1.42,69,1),(1.5,71,5),(2,69,2),(2.17,67,1),(2.25,66,3),(2.5,64,8),(5,64,3),(5.25,67,2),(5.42,69,1),(5.5,74,5),(6,73,2),(6.17,71,1),(6.25,69,3),(6.5,71,9),(9,76,5),(9.42,74,1),(9.5,73,3),(9.75,71,3),(10,69,3),(10.25,71,2),(10.42,69,1),(10.5,66,8),(13,64,3),(13.25,67,2),(13.42,69,1),(13.5,71,5),(14,69,2),(14.17,67,1),(14.25,66,3),(14.5,64,10)): put(B,sing(m,d*q+.25),b*12*q,-.08,.105)
for b,m,d in((17,59,3),(17.25,62,2),(17.42,64,1),(17.5,66,5),(18,64,2),(18.17,62,1),(18.25,61,3),(18.5,59,9)): put(B,voice(m,d*q+.4),b*12*q,.45,.030) # and once, very far away, an answer
save(B,'seaice',.60)
i=J_.index('OUT_='); exec(J_[i:J_.index("n=int(12*SR)")])
n=int(26*SR); m=n+SR; t=np.arange(m)/SR; gu=.4+.6*np.clip(np.sin(t*6.2832/13)+.5*np.sin(t*6.2832/8.6667+2),0,1.4); x=band(m,240,1100,71)*.055*gu+band(m,1800,5200,72)*.016*gu**2+band(m,40,130,73)*(.030+.020*np.sin(t*6.2832/6.5))
for o in g.uniform(0,24,6): # the ice talks: a long bend downwards, like a string as long as a street
    o=int(o*SR); L_=g.uniform(.9,1.9); d=np.arange(int(L_*SR))/SR; F0=g.uniform(170,420); ph=6.2832*np.cumsum(F0*np.exp(-d*g.uniform(.7,1.6))+18*np.exp(-d*30)*40)/SR; y=(np.sin(ph)+.4*np.sin(2.01*ph))*np.exp(-d*2.4)*np.clip(d/.004,0,1)*g.uniform(.02,.05); k=min(len(y),m-o); x[o:o+k]+=y[:k]
for o in g.uniform(0,24,9): o=int(o*SR); d=np.arange(int(.05*SR))/SR; x[o:o+len(d)]+=g.normal(size=len(d))*np.exp(-d*140)*g.uniform(.02,.06)
write(ring(x,n),'x_icewind',.45)
n=int(16*SR); m=n+SR; t=np.arange(m)/SR; F=round(f(71)*16)/16; x=np.zeros(m) # a whole number of waves, so that it never ends
for k in range(1,12): A=sum(h*np.exp(-((F*k-c)/w)**2) for c,w,h in((620,190,1.),(1150,220,.5),(2850,480,.16))); x+=A*np.sin(6.2832*F*k*t+k)+A*.35*np.sin(6.2832*(F*k+round(16*.375)/16)*t+k*2)
x*=.8+.2*np.sin(6.2832*t/8); write(ring(x,n),'x_note',.40)
n=int(1.4*SR); t=np.arange(n)/SR; x=g.normal(size=n)*np.exp(-t*60)*.5; ph=6.2832*np.cumsum(90+620*np.exp(-t*7))/SR; x+=np.sin(ph)*np.exp(-t*4)*.6; x[int(.16*SR):]+=(g.normal(size=n)*np.exp(-t*34))[:n-int(.16*SR)]*.4; write(x*np.clip((1.4-t)/.2,0,1),'x_crack',.8)
