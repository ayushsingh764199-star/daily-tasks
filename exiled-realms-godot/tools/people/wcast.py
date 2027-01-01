"""Animals that the kit names and that were missing: the crane (also the heron of the swamp), the hare and the frog. python3 wcast.py crane hare frog"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from icast import *
def crane(): # she has danced with the same one for twenty years
    h=.62; f,b=.03,-.03; B=bones(h,1,[0,.86,.14],[0,1.22,.20],.045,f,b,[0,.70,-.22])
    C=[([0,.70,-.14],[0,.76,.06],.095,.110,'hips'),([0,.76,.05],[0,.83,.13],.102,.060,'chest'),([0,.84,.14],[0,1.00,.215],.040,.026,'neck'),([0,1.00,.215],[0,1.20,.195],.026,.024,'neck'),([0,1.235,.20],[0,1.235,.235],.038,.028,'head'),([0,.68,-.20],[0,.56,-.34],.070,.030,'tail'),([.085,.78,.05],[.090,.68,-.18],.042,.034,'chest'),([.090,.68,-.18],[.040,.58,-.33],.034,.012,'chest'),
       ([.045,.62,.0],[.048,.44,-.01],.030,.013,'buL'),([.048,.44,-.01],[.048,.22,.01],.012,.0105,'bmL'),([.048,.22,.01],[.048,.016,.02],.0105,.0105,'bdL')]
    def col(V,N,g):
        c=np.tile(hexc('f4f3ee'),(len(V),1)); k=lambda q:np.clip(q,0,1)[:,None]
        d=k((-.20-V[:,2])*18)*k((.66-V[:,1])*14)*k((V[:,1]-.45)*20); c=c*(1-d)+hexc('1e2024')*d
        n=k((V[:,1]-.90)*14)*k((1.19-V[:,1])*20); c=c*(1-n)+hexc('2a2c30')*n
        r=k((V[:,1]-1.248)*60); c=c*(1-r)+hexc('c02820')*r; l=k((.50-V[:,1])*24)*k((V[:,2]+.1)*30); c=c*(1-l)+hexc('3a3a3c')*l
        return np.clip(c*g.uniform(.96,1.04,(len(V),1)),0,1)
    def ex(T,g):
        T.rod((0,1.234,.25),(0,1.215,.385),.013,.004,'head','8a8660','bone',7)
        for s in(-1,1): [T.rod((s*.048,.014,.02),(s*(.048+.030*q),.008,.095),.007,.004,'bdL' if s>0 else 'bdR','3a3a3c','bone',5) for q in(-1,0,1)]
    return sculpt('crane',B,C,.026,.0085,col,.002,ex,[(.027,1.243,.226,.0058,'e8b030')],11)
def hare(): # he heard you before you thought of coming
    h=.20; f,b=.10,-.10; B=bones(h,1,[0,.25,.14],[0,.31,.20],.05,f,b,[0,.22,-.18])
    C=[([0,.20,-.11],[0,.21,.06],.098,.082,'hips'),([0,.21,.05],[0,.24,.14],.082,.058,'chest'),([0,.25,.15],[0,.30,.19],.050,.046,'neck'),([0,.315,.20],[0,.295,.262],.050,.030,'head'),([0,.25,-.20],[0,.27,-.225],.036,.030,'tail'),([.022,.35,.185],[.034,.455,.150],.018,.020,'head'),([.034,.455,.150],[.038,.515,.130],.020,.008,'head'),
       ([.050,.18,.10],[.052,.10,.11],.030,.018,'fuL'),([.052,.10,.11],[.050,.045,.10],.017,.014,'fmL'),([.050,.045,.10],[.050,.018,.135],.015,.014,'fdL'),([.062,.19,-.10],[.072,.11,-.06],.064,.034,'buL'),([.072,.10,-.06],[.068,.040,-.13],.028,.017,'bmL'),([.068,.034,-.13],[.066,.018,-.02],.018,.016,'bdL')]
    def col(V,N,g):
        s=(.5+.5*np.sin(V[:,0]*90+V[:,2]*70)*np.sin(V[:,1]*80))[:,None]; c=hexc('8a6a44')*(1-.35*s)+hexc('5e452c')*.35*s; q=np.clip(-N[:,1]*1.4-.1,0,1)[:,None]; c=c*(1-q)+hexc('e8dcc4')*q; t=np.clip((-.19-V[:,2])*40,0,1)[:,None]; c=c*(1-t)+hexc('f0ece0')*t; e=np.clip((V[:,1]-.485)*40,0,1)[:,None]; c=c*(1-e)+hexc('1c1612')*e; return np.clip(c*g.uniform(.92,1.08,(len(V),1)),0,1)
    def ex(T,g): T.blob((0,.300,.290),(.010,.008,.008),'head','3a2822','bone',None,6)
    return sculpt('hare',B,C,.026,.0078,col,.006,ex,[(.036,.322,.222,.0095,'1a100a')],5)
def frog(): # lids
    h=.07; f,b=.05,-.05; B=bones(h,1,[0,.090,.05],[0,.105,.08],.04,f,b,[0,.06,-.10])
    C=[([0,.062,-.07],[0,.080,.03],.050,.060,'hips'),([0,.080,.03],[0,.092,.075],.060,.046,'chest'),([0,.092,.085],[0,.086,.110],.048,.036,'head'),([.032,.128,.078],[.032,.130,.080],.019,.019,'head'),
       ([.050,.065,.05],[.078,.040,.07],.018,.012,'fuL'),([.078,.040,.07],[.074,.012,.09],.011,.010,'fdL'),([.050,.055,-.05],[.105,.060,.0],.030,.020,'buL'),([.105,.055,.0],[.085,.020,-.075],.019,.012,'bmL'),([.085,.015,-.075],[.112,.010,.0],.012,.010,'bdL')]
    def col(V,N,g):
        s=np.clip((np.sin(V[:,0]*120+2)*np.sin(V[:,2]*95)-.35)*5,0,1)[:,None]; c=hexc('5a8a34')*(1-s)+hexc('2e4a1e')*s; q=np.clip(-N[:,1]*1.5,0,1)[:,None]; c=c*(1-q)+hexc('dcd89a')*q; return np.clip(c*g.uniform(.93,1.07,(len(V),1)),0,1)
    return sculpt('frog',B,C,.018,.0052,col,.001,None,[(.039,.134,.086,.0125,'e0b030')],6)
def redfox(): # the fox of the grove, in an ordinary coat
    import gcast; p=gcast.fox(); p.S[:]=[q for q in p.S if q['L']!=0] # without the points of light
    for q in p.S:
        if q['L']!=5: continue
        C=np.array(q['C'],float); V=np.array(q['V'],float); l=C[...,:3].mean(-1,keepdims=True); l=l/max(1e-6,np.percentile(l,90)); y=V[:,1:2]; n=np.clip((l-.72)*3.2,0,1); legs=np.clip((.20-y)*9,0,1)
        c=(hexc('7a3a16')*(1-l)+hexc('d07a34')*l); c=c*(1-n*.75)+hexc('f2e6d2')*n*.75; c=c*(1-legs)+hexc('2a1c16')*legs; C[...,:3]=np.clip(c,0,1); q['C']=C
    return p
if __name__=='__main__':
    B_={'crane':crane,'hare':hare,'frog':frog,'redfox':redfox}
    for n in sys.argv[1:]: p=B_[n](); p.save(n,OUT); print(n,sum(len(q['F']) for q in p.S))
