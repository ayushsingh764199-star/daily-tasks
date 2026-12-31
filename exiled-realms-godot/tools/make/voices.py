# Speaks every line in /tmp/lines.json with Kokoro (Apache 2.0) and shapes each voice: helmets, a hollow skull, small rooms.
import re,json,sys,os,numpy as np,subprocess,hashlib,time
import onnxruntime as ort
from kokoro_onnx import Kokoro
import soundfile as sf
from scipy.signal import resample_poly,butter,sosfilt,fftconvolve
SH,N=int(sys.argv[1]),int(sys.argv[2]); LV=[int(x) for x in sys.argv[3].split(',')]; only=sys.argv[4:] 
O='/tmp/vo/'; R=24000
so=ort.SessionOptions(); so.intra_op_num_threads=1
K=Kokoro.from_session(ort.InferenceSession('/tmp/tts/kokoro-v1.0.int8.onnx',so,providers=['CPUExecutionProvider']),'/tmp/tts/voices-v1.0.bin')
# voice, pace, pitch, effect
CAST={'Eira Vintersang':('bf_emma',.86,.94,'open'),'Sigrid':('af_nova',.98,.94,''),'Tor':('bm_fable',.94,.92,''),'Lumi':('af_bella',1.08,1.08,''),'Jorunn Falk':('af_kore',.98,.94,'fog'),'Elias Vintersang':('bm_george',1.02,1.0,'fog'),'Sefu Amani':('bm_lewis',.90,.90,'open'),'Jabari':('am_onyx',1.0,1.02,''),'Amara':('af_sarah',.98,.98,''),'Kito':('am_puck',1.03,1.04,''),'Marisol Quay':('bf_isabella',.88,.92,'open'),'Captain Neris':('af_nova',.96,1.0,''),'Odo':('bm_george',.96,.98,''),'Leena':('af_kore',1.02,1.02,''),'Jem Quay':('am_puck',1.0,.98,''),'Ephraim Coll':('bm_lewis',.86,.92,'open'),'Old Garrick':('am_michael',.94,.88,''),'Vela':('af_nova',1.0,.98,''),'Daven':('bm_daniel',1.04,1.04,''),'Briony Coll':('bf_lily',1.0,1.02,''),'Teague Marlow':('am_onyx',.88,.94,'open'),'Tala':('af_bella',1.0,.97,''),'Jori':('am_puck',1.02,1.04,''),'Mina':('bf_emma',1.06,1.05,''),'Robin Marlow':('af_sky',1.0,1.10,''),'Osmund Thale':('bm_george',.90,.96,'open'),'Myra':('bf_isabella',1.04,1.03,''),'Pell':('am_onyx',.90,.90,''),'Neve':('af_sky',1.08,1.02,''),'Bertram Ode':('bm_fable',.86,.90,''),'Ada Hollis':('af_sky',.94,1.18,''),'The Voice of the King':('bm_lewis',.86,.84,'grave'),'Corporal Hesse':('am_echo',.96,.96,'fog'),'Ott Pennick':('bm_fable',.90,1.02,''),'Ilse':('bf_lily',.92,1.0,'fog'),'Magnus Reed':('am_liam',1.06,1.0,''),'Dagna':('af_kore',1.04,.98,'room'),'The Echo':('bf_isabella',.84,1.04,'fog'),'Tam':('af_sky',1.04,1.18,''),'The Unborn God':('af_nicole',.80,.86,'twin'),'Corvin Ashe':('am_onyx',.84,.88,'open'),'Isaura Penn':('bf_emma',.92,1.0,'open'),'Ser Caldor':('bm_daniel',.98,1.0,'open'),'Elara':('bf_isabella',.94,.94,''),'Sister Elara':('bf_isabella',.94,.94,''),'Varric':('bm_fable',1.0,.88,''),'Tessa':('af_heart',1.06,1.05,''),'Aurevon':('bm_george',.84,.86,'room'),'Abaddon':('af_sky',.88,1.16,'fog'),'Torvald Grimm':('bm_george',.84,.94,'open'),'Sunniva Holt':('bf_isabella',.88,.98,'room'),'Halvard Kold':('am_fenrir',.88,.86,'open'),'Eirik':('bm_lewis',.92,.94,''),'Inga':('af_heart',.98,1.02,''),'Bjorne':('am_adam',.92,.88,''),'The Puppeteer':('bm_fable',.80,.90,'fog'),'Lorcan Pike':('bm_lewis',.90,1.04,'room'),'Delphine Arrow':('bf_emma',.86,1.02,'open'),'Hobb Carrow':('am_onyx',.78,.80,'open'),'Mirela':('bf_isabella',1.02,1.02,''),'Halen':('bm_george',.95,.95,''),'Edda':('bf_alice',.92,.96,''),'Ned Barlow':('am_michael',.92,.96,''),'Lettice Moor':('af_nova',.88,1.06,''),'Jem Askew':('am_liam',.98,1.02,''),'The Forgotten King':('bm_daniel',.80,.79,'grave'),'Kasim Vell':('am_puck',.92,.93,'open'),'Orhan Sool':('bm_fable',.88,.86,'open'),'Samira Dane':('bf_lily',.86,.94,'open'),'Nadira':('af_bella',1.03,1.0,''),'Farid':('am_echo',1.05,.96,''),'Zara':('af_sky',1.0,1.03,''),'Nyx':('af_nicole',.80,.93,'twin'),'Bastian Quill':('bm_daniel',1.0,.98,'open'),'Radek Thorne':('am_onyx',.96,.88,'open'),'Isolde Marl':('bf_isabella',.88,.99,'open'),'Orin':('am_michael',.92,.88,''),'Nell':('bf_alice',1.02,.95,''),'Irik':('am_puck',1.04,1.0,''),'Story':('bm_george',.88,.97,'room'),'Kael':('bm_lewis',.92,.90,'helm'),'Garrick Vane':('am_onyx',.90,.93,'open'),'Orsa':('af_nicole',.92,.96,'fog'),'Ser Aldric':('am_fenrir',.84,.82,'iron'),'Morthael':('bm_george',.86,.79,'grave'),
'Rowan':('bm_fable',.95,.94,''),'Bram':('am_michael',.95,.86,''),'Iona':('bf_alice',.96,.98,''),'Mara':('bf_isabella',.90,.96,''),'Silas':('bm_daniel',.86,.88,''),'Draven':('am_puck',.96,.92,''),'Ragnar':('am_onyx',.93,.92,''),'Azrael':('bm_daniel',.90,.95,''),'Seraphina':('bf_emma',.92,.95,''),'Lyra':('af_heart',1.0,1.01,''),'Ravenna':('bf_isabella',.90,.90,''),'Celestia':('af_bella',.96,1.02,''),'Vespera':('af_nicole',.86,1.0,'fog'),'Tobin Wray':('am_puck',1.02,1.03,'open'),'Odile':('bf_lily',.90,.90,'room'),'Lucan':('bm_lewis',.90,1.02,'fog'),'Maeve':('bf_emma',.92,.94,''),'Ren':('am_michael',.98,.98,''),'Asha':('af_heart',1.0,1.06,''),'The Hundred and Thirteenth':('bm_daniel',.90,.98,'fog'),'Halvard Holm':('bm_fable',.84,.90,''),'Lost traveller':('am_liam',1.05,1.04,''),'Sergeant Holt Brannick':('am_eric',.94,.93,'')}
MEN=['am_adam','am_echo','am_eric','am_liam','am_michael','am_puck','am_onyx','bm_daniel','bm_fable','bm_george','bm_lewis','am_fenrir']; WOM=['af_alloy','af_aoede','af_bella','af_heart','af_jessica','af_kore','af_nova','af_river','af_sarah','bf_alice','bf_emma','bf_isabella','bf_lily']
def cast(l):
    w=l['who']
    if w in CAST: return CAST[w]
    h=int(hashlib.md5(w.encode()).hexdigest(),16)
    if l['sort']=='kid': return (['af_sky','bf_lily','af_jessica'][h%3],1.0,[1.16,1.22,1.13][h//7%3],'')
    old=any(x in w for x in ['Old','Maud','Brother','Sister','Nan ','Master'])
    v=(MEN if l['sex']=='m' else WOM)[h%(12 if l['sex']=='m' else 13)]; p=[.94,.97,1.,1.03][h//13%4]
    return (v,(.86 if old else [.93,.97,1.0][h//31%3]),p*(.95 if old else 1.),'')
rg=np.random.default_rng(4)
def ir(sec,lo,hi,pre=.012):
    n=int(R*sec); x=rg.standard_normal(n)*np.exp(-np.arange(n)/R*6.9/sec); x=sosfilt(butter(2,[lo,hi],'band',fs=R,output='sos'),x); x=np.r_[np.zeros(int(R*pre)),x]; return x/np.sqrt((x**2).sum())
IR={'room':ir(.9,200,5000),'open':ir(.7,250,4500),'fog':ir(1.8,350,5500,.03),'iron':ir(.9,250,3500),'grave':ir(2.6,90,3800,.03),'helm':ir(.22,300,3500,.002)}
bp=lambda x,lo,hi:sosfilt(butter(2,[lo,hi],'band',fs=R,output='sos'),x)
def pitch(x,p):
    if abs(p-1)<.004: return x
    a=int(round(1000/p)); return resample_poly(x,a,1000)
def wet(x,k,m):
    y=fftconvolve(np.r_[x,np.zeros(len(IR[k]))],IR[k])[:len(x)+len(IR[k])]; d=np.r_[x,np.zeros(len(y)-len(x))]; y*=np.abs(x).max()/(np.abs(y).max()+1e-9); return d+y*m
def fx(x,e):
    if e=='': return x
    if e=='helm': return wet(x*.75+bp(x,350,2600)*.7+np.r_[np.zeros(26),x[:-26]]*.25,'helm',.35)
    if e=='iron': y=x*.6+bp(x,280,2200)*.9+np.r_[np.zeros(41),x[:-41]]*.35+np.r_[np.zeros(97),x[:-97]]*.22; return wet(y,'iron',.45)
    if e=='grave':
        n=len(x); lo=pitch(x,.5); lo=resample_poly(lo,1,2)[:n]; lo=np.r_[lo,np.zeros(n-len(lo))] if len(lo)<n else lo
        t=np.arange(n)/R; low=x*np.cos(2*np.pi*46*t); air=bp(rg.standard_normal(n),900,5200); env=np.sqrt(np.maximum(0,sosfilt(butter(1,14,fs=R,output='sos'),x*x))); y=x+bp(low,45,420)*.42+air*env*.16+bp(x,1500,4500)*.5; return wet(y,'grave',.24)
    if e=='twin': # two voices in one mouth: the second lower, a breath behind
        n=len(x); t=np.arange(n)/R; low=bp(x*np.cos(2*np.pi*58*t),60,1500)*1.1; low=np.r_[np.zeros(1100),low][:n]; air=bp(x,2200,6500)*.7; return wet(x*.85+low+air,'fog',.30)
    if e=='fog': return wet(x+bp(x,1500,5000)*.4,'fog',.22)
    return wet(x,e,.22)
def hush(x): # a whisper: the breath of a voice, and very little of the voice
    n=len(x); env=np.sqrt(np.maximum(0,sosfilt(butter(1,18,fs=R,output='sos'),x*x))); return bp(x,1100,7000)*1.1+bp(rg.standard_normal(n),1200,7000)*env*.38+x*.10
def words(t):
    t=re.sub(r'\([^)]*\)','',t).strip()
    t=t.replace('’',"'").replace('‘','').replace('…','... ' if not t.startswith('…') else '').replace('“','').replace('”','')
    return ' '.join(w.lower() if len([c for c in w if c.isalpha()])>1 and w.upper()==w else w for w in t.split()).strip()
L=sorted([l for l in json.load(open('/tmp/lines.json')) if l['first'] in LV and (not only or l['who'] in only)],key=lambda l:l['first'])[SH::N]; t0=time.time(); sec=0
for n,l in enumerate(L):
    f=O+l['k']
    if os.path.exists(f+'.txt'): continue
    v,sp,p,e=cast(l); tx=words(l['t'])
    if not any(c.isalpha() for c in tx): continue
    try: a,_=K.create(tx,voice=v,speed=float(np.clip(sp/p,.55,1.6)),lang='en-gb' if v[0]=='b' or l['who'] in ('Garrick Vane','Orsa','Ser Aldric') else 'en-us')
    except Exception as x: print('ERR',l['who'],tx,x,flush=True); continue
    a=pitch(a.astype('f8'),p); a=hush(a) if '(whispering' in l['t'] else a; a=fx(a,e); q=np.where(np.abs(a)>.004*np.abs(a).max())[0]; a=a[max(0,q[0]-600):q[-1]+1800]
    r=np.sqrt((a**2)[np.abs(a)>.05*np.abs(a).max()].mean()); a=np.tanh(a*(.17/r)*1.1)/1.1*1.0; a[:200]*=np.linspace(0,1,200); a[-900:]*=np.linspace(1,0,900); sec+=len(a)/R
    w=int(R/25); m=len(a)//w; env=np.sqrt((bp(a,150,3500)[:m*w].reshape(m,w)**2).mean(1)); env=np.clip((env/np.percentile(env,92)-.10)/.9,0,1)**.8
    sf.write(f+'.wav',a.astype('f4'),R); subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f+'.wav','-c:a','libvorbis','-q:a','1' if l['first']==0 else '0','-ac','1',f+'.ogg'],check=True); os.remove(f+'.wav')
    open(f+'.txt','w').write(''.join(str(int(round(x*9))) for x in env))
    if n%25==0: print(SH,n,len(L),round(time.time()-t0),round(sec),flush=True)
print('DONE',SH,len(L),round(time.time()-t0),round(sec))
