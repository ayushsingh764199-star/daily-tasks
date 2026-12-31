"""One original piece for the Shattered Badlands, and two sounds that never stop: a canyon that holds its breath, and a mine that is glad. Slide strings, a lonely horn, plucked bass, brushed metal. 4/4 at 66 BPM, D dorian with a flat second now and then. It loops."""
import os,subprocess
D_=os.path.dirname(os.path.abspath(__file__)); S_=open(os.path.join(D_,'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); E_=open(os.path.join(D_,'ember_music.py')).read(); g=np.random.default_rng(37); exec(E_[E_.index('def bell('):E_.index('# --- the caldera')]); U_=open(os.path.join(D_,'under_music.py')).read(); exec(U_[U_.index('def bglass'):U_.index('def click')]); J_=open(os.path.join(D_,'jungle_music.py')).read(); f=lambda m:440*2**((m-69)/12)
def slide(a,b,d): # a steel string: it starts a little too low, and it finds the note
    t=np.arange(int(d*SR))/SR; m=b+(a-b)*np.exp(-t*7); fr=440*2**((m-69)/12)*(1+.004*np.sin(6.2832*5*t)*np.clip(t-.5,0,1)); ph=6.2832*np.cumsum(fr)/SR; return sum(np.sin(ph*k)/k**1.25*np.exp(-t*(.55+.42*k)) for k in range(1,9))*np.clip(t/.006,0,1)*np.clip((d-t)/.2,0,1)
def brush(d=.35): n=int(d*SR); t=np.arange(n)/SR; return sosfilt(butter(2,[2600,8500],'band',fs=SR,output='sos'),g.normal(size=n))*np.exp(-t*13)*np.clip(t/.012,0,1)
q=60/66; BARS=24; B=loop(int(q*4*BARS*SR)); ch=[(38,50,57,65),(38,50,57,64),(36,48,55,64),(43,50,59,67),(38,50,57,65),(34,46,53,62),(39,51,58,63),(38,50,57,62)]
for i in range(BARS):
    c=ch[i%8]; T=i*4*q
    for n,v,p in zip(c,(.12,.055,.042,.028),(-.2,.25,.4,-.4)): put(B,bow(n,4*q+1.6,4.,560),T,p,v)
    put(B,pizz(c[0],1.8),T,0,.17); put(B,pizz(c[0]+7,1.4),T+2.5*q,0,.09)
    if i>=4: [put(B,slide(c[k]-1,c[k]+12,1.8),T+b*q+g.uniform(0,.02),[-.45,.4,-.3][j],.040) for j,(b,k) in enumerate(((.5,1),(1.5,2),(3,3)) if i%2 else ((0,2),(1,3),(2.5,2)))]
    if i>=8: put(B,brush(),T+q,.3,.05); put(B,brush(),T+3*q,.3,.05); i%2==0 and put(B,drum(52,1.4,8,.1),T,0,.16)
    if i%8 in(3,7): [put(B,anvil(86,1.0)*.5,T+(k*.75+(0 if k<3 else .25))*q,-.65,.020) for k in range(3)] # somebody, a long way down
for b,m,d in((16,69,3),(19,72,1),(20,71,2),(22,67,2),(24,69,4),(28,65,2),(30,63,2),(32,62,6),(48,74,3),(51,72,1),(52,69,2),(54,71,2),(56,67,4),(60,70,2),(62,67,1),(63,65,1),(64,69,4),(68,72,2),(70,71,1),(71,69,1),(72,65,2),(74,63,2),(76,62,8)): put(B,horn(m-5+5,d*q+.4),b*q,.12,.075); d>=3 and put(B,slide(m+10,m+12,2.6),b*q+.05,-.35,.030)
save(B,'badland',.60)
i=J_.index('OUT_='); exec(J_[i:J_.index("n=int(12*SR)")])
n=int(24*SR); m=n+SR; t=np.arange(m)/SR; gust=(.35+.65*np.clip(np.sin(t*6.2832/12)+.4*np.sin(t*6.2832/8+1),0,1.4)); x=band(m,180,900,11)*.09*gust+band(m,1800,5200,12)*.014*gust**2
for _ in range(46): k=g.integers(0,m-SR); L=int(.05*SR); d=np.arange(L)/SR; fr=g.uniform(900,2600); [x.__setitem__(slice(k+int(j*g.uniform(.05,.12)*SR),k+int(j*g.uniform(.05,.12)*SR)),0) for j in ()]; x[k:k+L]+=np.sin(6.2832*fr*d)*np.exp(-d*g.uniform(90,200))*g.uniform(.02,.10)
write(ring(x,n),'x_canyon',.5)
n=int(16*SR); m=n+SR; t=np.arange(m)/SR; x=band(m,200,900,13)*.012 # hammers, carts, a pick, and somebody who drops a pan
for k,b in enumerate(np.arange(0,16,.62)): a=anvil(g.choice([84,86,91]),.8)*g.uniform(.05,.16); o=int((b+g.uniform(0,.05))*SR); x[o:o+len(a)]+=a[:max(0,m-o)]
for _ in range(20): o=g.integers(0,m-SR); d=np.arange(int(.12*SR))/SR; x[o:o+len(d)]+=band(len(d),300,2400,int(o)%97)*np.exp(-d*38)*g.uniform(.03,.09)
for o in(3.1,11.4): o=int(o*SR); d=np.arange(int(.9*SR))/SR; x[o:o+len(d)]+=sum(np.sin(6.2832*F*d)*np.exp(-d*k) for F,k in((740,5),(1210,7),(1985,9),(3120,12)))*.07
write(ring(x,n),'x_tools',.45)
