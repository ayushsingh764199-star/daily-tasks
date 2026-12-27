"""Two original pieces: the valley (plucked strings, soft pad, a flute) and the Mourning Bride (cello, glass chimes, breath, 64 BPM). Both loop."""
import numpy as np, soundfile as sf, sys
from scipy.signal import lfilter, butter, sosfilt
SR=32000; g=np.random.default_rng(3); OUT=sys.argv[1]
f=lambda m:440*2**((m-69)/12)
def loop(L): return np.zeros((L,2))
def put(b,x,t,pan=0.,v=1.):
    i=int(t*SR)%len(b); n=np.arange(i,i+len(x))%len(b); np.add.at(b[:,0],n,x*v*np.sqrt((1-pan)/2)); np.add.at(b[:,1],n,x*v*np.sqrt((1+pan)/2))
def pluck(m,d=3.2,br=.5):
    n=int(d*SR); p=SR/f(m); N=int(p); e=g.uniform(-1,1,N); e=lfilter([br],[1,-(1-br)],e); x=np.zeros(n); x[:N]=e; a=np.zeros(N+2); a[0]=1; k=.5*.9965; a[N]=-k; a[N+1]=-k; y=lfilter([1],a,x); return y*np.exp(-np.arange(n)/SR*1.1)*np.minimum(1,np.arange(n)/60)
def bow(m,d,vib=5.1,br=1400): # cello or pad: many harmonics, slow attack
    t=np.arange(int(d*SR))/SR; ph=2*np.pi*np.cumsum(f(m)*(1+.0045*np.sin(2*np.pi*vib*t)*np.clip(t-.4,0,1)))/SR; x=sum(np.sin(ph*k)/k**1.25*np.exp(-f(m)*k/br) for k in range(1,14)); nz=sosfilt(butter(2,[500,2600],'band',fs=SR,output='sos'),g.normal(size=len(t)))*.05; env=np.clip(t/.7,0,1)**1.5*np.clip((d-t)/1.0,0,1)**1.4; return (x+nz)*env
def flute(m,d): t=np.arange(int(d*SR))/SR; ph=2*np.pi*np.cumsum(f(m)*(1+.006*np.sin(2*np.pi*4.8*t)*np.clip(t-.3,0,1)))/SR; nz=sosfilt(butter(2,[f(m)*.8,f(m)*2.4],'band',fs=SR,output='sos'),g.normal(size=len(t)))*.22; return (np.sin(ph)+.22*np.sin(2*ph)+.08*np.sin(3*ph)+nz)*np.clip(t/.12,0,1)*np.clip((d-t)/.35,0,1)
def glass(m,d=5.): t=np.arange(int(d*SR))/SR; return sum(a*np.sin(2*np.pi*f(m)*r*t+g.random())*np.exp(-t*q) for r,a,q in((1,1,.8),(2.76,.35,1.7),(5.4,.15,3.1),(1.003,.6,.8)))*np.clip(t/.006,0,1)
def room(b,s=.33):
    out=b.copy()
    for d,k in((.031,.5),(.047,.42),(.071,.36),(.113,.3),(.173,.25),(.263,.2),(.397,.15),(.61,.1)): n=int(d*SR); out+=np.roll(b[:,::-1] if int(d*1000)%2 else b,n,0)*k*s*1.6
    return out
def save(b,name,pk=.75): b=room(b); b=b/np.abs(b).max()*pk; sf.write('/tmp/m.wav',b,SR); import subprocess; subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/m.wav','-c:a','libvorbis','-q:a','3',OUT+name+'.ogg'],check=True); print(name,len(b)/SR)
# --- the valley: D major pentatonic, 76 BPM, 20 bars of 4
q=60/76; B=loop(int(q*80*SR)); ch=[(50,57,62,66),(47,54,59,62),(43,50,59,62),(45,52,57,64),(50,57,62,66),(54,57,61,66),(43,50,55,62),(45,52,59,64),(47,54,59,66),(43,50,59,62)]
for i in range(20):
    c=ch[i%10]; T=i*4*q
    for n,v in zip(c[:3],(.5,.35,.3)): put(B,bow(n,4*q+1.4,4.2,900),T,g.uniform(-.4,.4),.055*v*2)
    for k,(b,n) in enumerate(((0,c[0]),(.5,c[1]),(1,c[2]),(1.5,c[3]),(2,c[1]+12),(2.5,c[2]),(3,c[3]),(3.5,c[1]))):
        if i>=2 or k%2==0: put(B,pluck(n,3.4,.42),T+b*q+g.uniform(0,.012),[-.35,.3][k%2],.20*(1.2 if k==0 else .8))
mel=[(8,74,1.5),(9.5,76,.5),(10,78,2),(12,81,1),(13,78,1),(14,76,2),(16,74,1),(17,71,1),(18,69,2),(20,71,1.5),(21.5,74,.5),(22,76,2),(24,78,3),(28,76,1),(29,74,1),(30,71,2),(40,81,1.5),(41.5,83,.5),(42,86,2),(44,83,1),(45,81,1),(46,78,2),(48,76,1),(49,78,1),(50,81,2),(52,78,1.5),(53.5,76,.5),(54,74,2),(56,71,1),(57,74,1),(58,76,2),(60,74,4)]
for b,m,d in mel: put(B,flute(m,d*q+.25),b*q,.12,.085); put(B,pluck(m,2.6,.6),b*q,-.1,.13)
for b in(6,26,35,38,64,67,71,75): put(B,glass(g.choice([86,88,90,93])),b*q,g.uniform(-.7,.7),.022)
save(B,'valley',.70)
# --- the Mourning Bride: D minor, 64 BPM, 16 bars of 3
q=60/64; B=loop(int(q*48*SR)); base=[38,38,34,34,31,31,33,33,38,36,34,34,31,31,33,33]
for i,m in enumerate(base):
    put(B,bow(m,3*q+1.3,4.6,700),i*3*q,-.15,.17); put(B,bow(m+7 if m not in(33,) else m+4,3*q+1.3,4.4,800),i*3*q,.2,.07)
cel=[(0,62,3),(3,65,2),(5,64,1),(6,62,4),(10,58,2),(12,55,3),(15,57,2),(17,58,1),(18,57,3),(21,52,3),(24,62,2),(26,69,4),(30,67,2),(32,65,1),(33,62,3),(36,58,2),(38,55,4),(42,57,3),(45,49,3)]
for b,m,d in cel: put(B,bow(m,d*q+.8,5.4,1500),b*q,.05,.15)
for b in(1,4,7.5,11,13,16,19.5,22,25,28,31,34.5,37,40,43.5,46): m=g.choice([74,77,81,86,89]); put(B,glass(m),b*q,g.uniform(-.8,.8),.040); 
for i in range(8): # breath
    n=int(4.5*SR); t=np.arange(n)/SR; x=sosfilt(butter(2,[500,1500],'band',fs=SR,output='sos'),g.normal(size=n))*np.sin(np.pi*t/4.5)**2; put(B,x,i*6*q,g.uniform(-.5,.5),.09)
for i in range(48): # a soft, far drum
    if i%3==0 or i%6==5: n=int(1.1*SR); t=np.arange(n)/SR; put(B,np.sin(2*np.pi*(46*t+9*(1-np.exp(-t*18))/18*6))*np.exp(-t*5.5),i*q,0,.30 if i%3==0 else .15)
save(B,'bride',.80)
