"""One original piece for the Azure Archipelago, and two sounds that never stop: the inside of a shell, and a sea that has come home. A concertina, a plucked guitar, glass, a slow swell. 6/8 at 58 dotted beats, G major with a borrowed minor fourth. It loops."""
import os,subprocess,math
D_=os.path.dirname(os.path.abspath(__file__)); S_=open(os.path.join(D_,'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); E_=open(os.path.join(D_,'ember_music.py')).read(); g=np.random.default_rng(38); exec(E_[E_.index('def bell('):E_.index('# --- the caldera')]); U_=open(os.path.join(D_,'under_music.py')).read(); exec(U_[U_.index('def bglass'):U_.index('def click')]); J_=open(os.path.join(D_,'jungle_music.py')).read(); f=lambda m:440*2**((m-69)/12)
def slide(a,b,d): # a steel string: it starts a little too low, and it finds the note
    t=np.arange(int(d*SR))/SR; m=b+(a-b)*np.exp(-t*7); fr=440*2**((m-69)/12)*(1+.004*np.sin(6.2832*5*t)*np.clip(t-.5,0,1)); ph=6.2832*np.cumsum(fr)/SR; return sum(np.sin(ph*k)/k**1.25*np.exp(-t*(.55+.42*k)) for k in range(1,9))*np.clip(t/.006,0,1)*np.clip((d-t)/.2,0,1)
def brush(d=.35): n=int(d*SR); t=np.arange(n)/SR; return sosfilt(butter(2,[2600,8500],'band',fs=SR,output='sos'),g.normal(size=n))*np.exp(-t*13)*np.clip(t/.012,0,1)
def reedy(m,d,v=1.): # a concertina: two reeds that do not quite agree
    t=np.arange(int(d*SR))/SR; e=np.clip(t/.09,0,1)*np.clip((d-t)/.16,0,1)*(1+.10*np.sin(6.2832*4.6*t)); fr=440*2**((m-69)/12); return sum(np.sin(6.2832*fr*k*x*t)*[1,.55,.62,.30,.28,.16,.12][k-1] for k in range(1,8) for x in(1.,1.0042))*e*.5*v
q=60/58/3; BARS=32; B=loop(int(q*6*BARS*SR)); ch=[(43,55,59,62,67),(40,52,59,64,67),(36,55,60,64,67),(38,54,57,62,66),(43,55,59,62,67),(36,55,60,63,67),(43,55,58,62,67),(38,54,57,60,66)]
for i in range(BARS):
    c=ch[i%8]; T=i*6*q
    for n,v,p in zip(c,(.10,.040,.036,.030),(-.2,.3,.45,-.45)): put(B,bow(n,6*q+1.4,3.,520),T,p,v*(.75+.25*math.sin(i*math.pi/4)))
    put(B,pizz(c[0],1.6),T,0,.15); put(B,pizz(c[0]+12,1.2),T+3*q,0,.08)
    if i>=2: [put(B,pizz(c[1+k%4]+12*(k in(2,3)),.9),T+k*q+g.uniform(0,.012),-.35+.12*k,.060) for k in range(6)]
    if i>=16 and i%2: put(B,bglass(c[3]+24,2.4),T+4*q,.5,.018)
mel=[(4,74,3),(4.5,71,1.5),(5,72,3),(5.5,69,3),(6,71,4),(7,67,3),(8,74,3),(8.5,76,1.5),(9,79,3),(9.5,76,3),(10,74,4),(11,71,2),(12,72,3),(12.5,75,3),(13,74,5),(14,70,3),(14.5,69,3),(15,66,4),(16,67,6)]
for rep,(off,inst,vol) in enumerate(((0,'r',.052),(14,'h',.080))):
    for b,m,d in mel:
        T=(b+off)*6*q
        if T>=BARS*6*q: continue
        put(B,(reedy(m,d*q*1.1+.1) if inst=='r' else horn(m-12,d*q*1.1+.3)),T,-.1 if inst=='r' else .2,vol); d>=4 and put(B,bglass(m+12,2.2),T+.04,.35,.014)
save(B,'atoll',.60)
i=J_.index('OUT_='); exec(J_[i:J_.index("n=int(12*SR)")])
n=int(24*SR); m=n+SR; t=np.arange(m)/SR; sw=.5+.5*np.sin(6.2832*t/8); x=band(m,140,520,21)*.11*(.4+.6*sw)+band(m,520,1100,22)*.03*(.3+.7*np.sin(6.2832*t/12)**2) # the sound in a shell
for o in g.uniform(1,22,5): o=int(o*SR); d=np.arange(int(.7*SR))/SR; x[o:o+len(d)]+=band(len(d),300,900,int(o)%91)*np.interp(d,[0,.05,.3,.7],[0,.10,.05,0])*np.sign(np.sin(6.2832*17*d))*.5 # a rope that creaks
write(ring(x,n),'x_shell',.42)
x=np.zeros(m)
for k in range(5): # waves: the run up, the break, and the long pull back over the stones
    o=k*4.8+g.uniform(0,.5); e=np.interp((t-o)%24.,[0,1.6,2.0,2.7,6.2,7.0,24],[0,.35,1.,.62,.05,0,0]); x+=band(m,250,2600,31+k)*.15*e+band(m,2600,8200,41+k)*.05*e**1.4
for o in g.uniform(0,22,11): # gulls
    o=int(o*SR); d=np.arange(int(.42*SR))/SR; f0=g.uniform(1150,1500); v=g.uniform(.012,.035)
    for r_ in range(g.integers(1,4)): p=o+int(r_*.36*SR); ph=6.2832*np.cumsum(f0*(1.25-.75*d+.25*np.sin(d*9)))/SR; s_=(np.sin(ph)+.5*np.sin(2*ph)+.25*np.sin(3*ph))*np.interp(d,[0,.04,.25,.42],[0,1,.7,0])*v; x[p:p+len(d)]+=s_[:max(0,m-p)]
write(ring(x,n),'x_waves',.50)
