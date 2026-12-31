"""Puts the 300 steps of the Stair right: lets the test player try each one a few times, and makes a step weaker or stronger until it costs him what it should. Writes game/stair.json.
python3 tools/stair_tune.py <rounds> [tries=3] [jobs=2]   (about 20 minutes for one round)"""
import sys,json,re,subprocess,os
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); F=R+'/game/stair.json'; N=300
want=lambda n:.42+.36*(n-1)/(N-1) # the share of his health that a step should cost: from a little to nearly all of it
def play(tries,jobs):
    out={}; P=[]
    for j in range(jobs*4): # small parts, so that nobody waits long
        P.append([1+j,])
    k=jobs*4; run=[]; todo=[(1+N*j//k,N*(j+1)//k) for j in range(k)]
    def start(a,b): return subprocess.Popen(['godot','--headless','--audio-driver','Dummy','--fixed-fps','60','--path',R,'-s','tools/stair_bot.gd','--','--test',str(a),str(b),'tries=%d'%tries,'need=%d'%tries],stdout=open('/tmp/stair_%d.log'%a,'w'),stderr=subprocess.STDOUT),a
    while todo or run:
        while todo and len(run)<jobs: run.append(start(*todo.pop(0)))
        run[0][0].wait(); run=[q for q in run if q[0].poll() is None]
    for a in [1+N*j//k for j in range(k)]:
        for l in open('/tmp/stair_%d.log'%a):
            m=re.match(r'STEP (\d+) .*? in \d+ \| (.*?) \|',l)
            if m: out[int(m[1])]=[(q[0]=='+',int(q.split(':')[1])/100) for q in m[2].split()]
    return out
if __name__=='__main__':
    rounds=int(sys.argv[1]); tries=int(sys.argv[2]) if len(sys.argv)>2 else 3; jobs=int(sys.argv[3]) if len(sys.argv)>3 else 2; f=json.load(open(F)) if os.path.exists(F) else [1.]*N
    for r in range(rounds):
        o=play(tries,jobs); bad=0; wins=0
        for n,l in o.items():
            s=sum((1-b) if w else 1.+.6*b for w,b in l)/len(l); wins+=sum(w for w,_ in l); bad+=not any(w for w,_ in l); f[n-1]=round(f[n-1]*min(1.6,max(.6,(want(n)/max(.12,s))**.55)),4)
        json.dump(f,open(F,'w')); print('round',r,'steps',len(o),'won %d of %d'%(wins,sum(map(len,o.values()))),'never',bad,'fix',min(f),max(f),flush=True)
