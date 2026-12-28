"""Two original pieces: the desert (plucked lute, frame drum, breathy flute over a drone, 84 BPM) and the Forgotten King (slow brass, low organ, marching frame drums, mournful strings, 88 BPM). Both loop."""
import os
S_=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); g=np.random.default_rng(23)
def frame(h=1.,d=.5): t=np.arange(int(d*SR))/SR; F=78*h; return np.sin(2*np.pi*(F*t+F*.6*(1-np.exp(-t*34))/34))*np.exp(-t*(9 if h<1.3 else 18))+.30*sosfilt(butter(2,[500*h,2600*h],'band',fs=SR,output='sos'),g.normal(size=len(t)))*np.exp(-t*42)
def jing(d=.16): t=np.arange(int(d*SR))/SR; return sosfilt(butter(2,[5200,9500],'band',fs=SR,output='sos'),g.normal(size=len(t)))*np.exp(-t*30)
def lute(m,d=1.4): t=np.arange(int(d*SR))/SR; a=pluck(m,d,.5)[:len(t)]; b=pluck(m+.06,d,.42)[:len(t)]; return (a+.7*b)*np.exp(-t*2.6)
def brass(m,d,c=900): # many slightly wrong horns, opening slowly
    t=np.arange(int(d*SR))/SR; o=np.zeros(len(t))
    for k in range(4): ph=2*np.pi*f(m+g.uniform(-.06,.06))*(t+.0016*np.sin(2*np.pi*4.6*t+k))+k; o+=sum(np.sin(ph*n)/n**1.15 for n in range(1,9))
    return sosfilt(butter(2,c,fs=SR,output='sos'),o)*np.clip(t/.22,0,1)**1.3*np.clip((d-t)/.5,0,1)/4
def organ(m,d): t=np.arange(int(d*SR))/SR; return sum(a*np.sin(2*np.pi*f(m)*n*t+n) for n,a in((.5,.6),(1,1.),(2,.45),(3,.20),(4,.18)))*np.clip(t/.4,0,1)*np.clip((d-t)/.6,0,1)
def orn(B,m,T,d,p,v): put(B,flute(m+1,.13),T,p,v*.7); put(B,flute(m,d),T+.10,p,v)
# --- the desert: D with a flat second and a raised third, 84 BPM, 24 bars of 4
q=60/84; B=loop(int(q*96*SR)); sc=[50,51,54,55,57,58,60,62,63,66,67,69,70,72,74]
for i in range(24):
    T=i*4*q; r=[38,38,43,38,36,38,39,38][i%8]
    put(B,bow(r,4*q+1.6,3.9,520),T,-.2,.10); put(B,bow(r+7,4*q+1.6,4.3,620),T,.3,.05)
    if i%12>1:
        for b,h,v in((0,1.,.30),(1.5,1.7,.13),(2,1.,.20),(2.5,1.7,.12),(3.5,1.7,.16)): put(B,frame(h),T+b*q+g.uniform(0,.008),.1,v)
        for b in range(8): g.random()<.55 and put(B,jing(),T+b*q/2+g.uniform(0,.01),.45,g.uniform(.02,.05))
    pat=[[0,2,4,2,5,4,2,1],[4,5,7,5,4,2,1,0],[3,4,6,7,6,4,3,2],[2,1,0,1,2,4,2,0]][i%4]
    for k,n in enumerate(pat): (k in(0,3,4,6) or g.random()<.55) and put(B,lute(sc[n]+(0 if i%8<4 else 12 if k%3==0 else 0)),T+k*q/2+g.uniform(0,.014),[-.35,.25][k%2],.17 if k in(0,4) else .11)
for b,n,d in((8,9,2),(10.5,8,1),(11.5,7,3),(16,10,2),(18,9,1),(19,8,1),(20,7,3.5),(32,11,2),(34.5,10,1),(36,9,3),(40,12,1.5),(42,11,1),(43,9,1),(44,8,1),(45,7,3),(56,9,2),(58,10,1),(59,11,1),(60,13,3),(64,12,1.5),(66,11,1),(67,10,1),(68,9,3.5),(80,8,2),(82,9,1),(84,7,4)): orn(B,sc[n]+12,b*q,d*q+.4,.1,.062)
save(B,'desert',.68)
# --- the king: C minor, 88 BPM, 32 bars. The march never quite arrives.
q=60/88; B=loop(int(q*128*SR)); ch=[(36,48,51,55),(36,48,51,55),(32,44,51,56),(34,46,53,55),(36,48,51,55),(41,48,53,56),(43,47,50,55),(43,47,53,56)]
for i in range(32):
    T=i*4*q; c=ch[i%8]
    put(B,organ(c[0]-12 if c[0]>40 else c[0],4*q+.7),T,0,.17); put(B,organ(c[1],4*q+.7),T,-.25,.05)
    for b,h,v in((0,.72,.52),(1,1.15,.16),(1.5,1.15,.15),(2,.72,.40),(3,1.15,.20),(3.25,1.15,.12),(3.5,1.15,.20)): (i>=4 or b in(0,2)) and put(B,frame(h,.8),T+b*q+g.uniform(0,.006),[-.15,.2][int(b*2)%2],v)
    if i>=4:
        for k,n in enumerate(c[1:]): put(B,brass(n,4*q+.2 if i%2 else 3*q,760 if i<16 else 1150),T,[-.4,.1,.4][k],.060 if i<16 else .078)
    if i>=8:
        for k in range(8): put(B,bow(c[1+k%3]+12,q*.62,6.2,1500),T+k*q/2,[-.5,.5][k%2],.055)
for b,m,d in((16,63,3),(19,62,1),(20,60,4),(24,63,2),(26,65,1),(27,67,1),(28,62,4),(32,67,3),(35,68,1),(36,67,2),(38,65,2),(40,63,3),(43,62,1),(44,59,4),(64,72,3),(67,70,1),(68,68,4),(72,67,2),(74,68,1),(75,70,1),(76,67,4),(80,75,3),(83,74,1),(84,72,4),(88,71,2),(90,72,2),(92,67,4),(96,72,3),(99,74,1),(100,75,4),(104,72,2),(106,70,2),(108,68,4),(112,67,3),(115,65,1),(116,63,4),(120,62,4),(124,59,4)): put(B,bow(m,d*q+.5,5.4,1700),b*q,-.1,.115); b>=64 and put(B,brass(m-12,d*q+.3,1300),b*q,.2,.085)
for i in(0,8,16,24): put(B,organ(24,8*q),i*4*q,0,.16)
save(B,'king',.86)
