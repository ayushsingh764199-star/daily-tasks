"""One original piece for the Emerald Jungle, and three sounds that never stop: rain on leaves, a jungle that is glad, and falling water. Wooden bars, a low flute, plucked strings, hand drums. 6/8 at 58 BPM, E dorian. It loops."""
import os,subprocess
D_=os.path.dirname(os.path.abspath(__file__)); S_=open(os.path.join(D_,'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); U_=open(os.path.join(D_,'under_music.py')).read(); g=np.random.default_rng(31); exec(U_[U_.index('def bglass'):U_.index('def click')])
f_=lambda m:440*2**((m-69)/12)
def bar(m,d=1.1): t=np.arange(int(d*SR))/SR; f=f_(m); return (np.sin(6.2832*f*t)*np.exp(-t*4.2)+.32*np.sin(6.2832*f*3.98*t)*np.exp(-t*13)+.10*np.sin(6.2832*f*9.4*t)*np.exp(-t*34))*np.minimum(1,t*700)
def skin(f=92,d=.5): t=np.arange(int(d*SR))/SR; return np.sin(6.2832*(f*t+14*(1-np.exp(-t*26))/26))*np.exp(-t*10)+.12*g.normal(size=len(t))*np.exp(-t*90)
q=60/58/3; BARS=32; B=loop(int(q*6*BARS*SR)); ch=[(40,52,59,67),(45,52,57,66),(38,50,57,66),(40,52,59,64),(43,50,59,67),(45,52,61,66),(47,54,59,66),(40,52,59,67)]
for i in range(BARS):
    c=ch[i%8]; T=i*6*q
    for n,v,p in zip(c,(.12,.055,.045,.030),(-.2,.25,.4,-.4)): put(B,bow(n,6*q+1.6,3.6,620),T,p,v)
    for k,b in enumerate((0,2,3,5) if i%2 else (0,1,3,4)):
        if i>=2: put(B,bar([c[1],c[2],c[3],c[2]][k]+12),T+b*q+g.uniform(0,.018),[-.5,.35,-.2,.55][k],.050)
    if i>=8 or i%4==3: put(B,skin(),T,0,.13); put(B,skin(150,.3),T+3*q,.25,.045); i%2 and put(B,skin(150,.3),T+5*q,-.25,.035)
    i%2==0 and put(B,pizz(c[0],1.5),T,0,.15)
M=((4,71,3),(4.5,74,2),(4.83,73,1),(5,71,2),(5.5,69,3),(6,66,4),(6.83,67,1),(7,69,6),(8,71,3),(8.5,76,3),(9,74,2),(9.33,73,1),(9.5,71,3),(10,69,2),(10.5,67,3),(11,66,6),(12,67,2),(12.5,71,3),(13,73,3),(13.5,74,3),(14,76,6),(15,71,6),(20,78,4),(20.83,76,1),(21,74,6),(22,76,3),(22.5,73,3),(23,71,6),(24,74,3),(24.5,71,3),(25,69,4),(25.83,67,1),(26,66,6),(27,67,3),(27.5,69,3),(28,71,6),(29,69,3),(29.5,66,3),(30,64,8))
for b,m,d in M: put(B,flute(m-5+5,d*q+.4),b*6*q,.12,.066); d>=3 and put(B,bar(m+12,1.6),b*6*q+.02,-.3,.022)
for _ in range(90): put(B,drop(g.choice([76,78,79,83,85,88,90])),g.uniform(0,BARS*6*q),g.uniform(-.9,.9),g.uniform(.006,.022))
save(B,'jungle',.60)
# --- sounds that never stop (mono, they turn round without a seam)
OUT_=os.path.join(os.path.dirname(D_.rstrip('/')),'..','audio','sfx')
def ring(x,n): y=x[:n].copy(); k=len(x)-n; w=np.linspace(0,1,k); y[:k]=y[:k]*np.sqrt(w)+x[n:]*np.sqrt(1-w); return y
def band(n,a,b,s=0): F=np.fft.rfft(np.random.default_rng(s).normal(size=n)); fr=np.fft.rfftfreq(n,1/SR); F*=np.exp(-(np.log(np.maximum(fr,1)/np.sqrt(a*b))/np.log(b/a)*1.8)**2); x=np.fft.irfft(F,n); return x/x.std()
def write(x,name,v):
    x=x/np.abs(x).max()*v; raw=(np.clip(x,-1,1)*32767).astype('<i2').tobytes(); subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','1','-i','-','-c:a','libvorbis','-q:a','2',os.path.join(OUT_,name+'.ogg')],input=raw,check=True)
n=int(12*SR); m=n+SR; t=np.arange(m)/SR; x=band(m,700,5200,1)*.10*(1+.15*np.sin(t*.52*6.2832/6))+band(m,140,500,2)*.05
for _ in range(1500): k=g.integers(0,m-3000); f=g.uniform(900,3600); d=np.arange(2600)/SR; x[k:k+2600]+=np.sin(6.2832*(f*d+f*2.2*d*d))*np.exp(-d*g.uniform(60,160))*g.uniform(.02,.20)
write(ring(x,n),'x_rain',.55)
n=int(20*SR); m=n+SR; t=np.arange(m)/SR; x=band(m,3800,5200,3)*.030*(.55+.45*np.sin(t*6.2832*13)**2)*(.6+.4*np.sin(t*6.2832/5))+band(m,200,900,4)*.012
for _ in range(34): # birds
    k=g.integers(0,m-SR); f=g.uniform(1500,3600); a=g.uniform(.03,.13); 
    for j in range(g.integers(1,6)): L=int(g.uniform(.06,.2)*SR); d=np.arange(L)/SR; o=k+int(j*g.uniform(.11,.17)*SR); s=np.sin(6.2832*(f*d+g.uniform(-3000,4000)*d*d+9*np.sin(d*6.28*30)*.01))*np.sin(np.linspace(0,np.pi,L))**2*a; L=min(L,m-o); L>0 and x.__setitem__(slice(o,o+L),x[o:o+L]+s[:L])
write(ring(x,n),'x_jungle',.42)
n=int(8*SR); m=n+SR; t=np.arange(m)/SR; x=band(m,90,700,5)*.12+band(m,900,5000,6)*.05*(1+.3*np.sin(t*6.2832*.9)); write(ring(x,n),'x_falls',.6)
