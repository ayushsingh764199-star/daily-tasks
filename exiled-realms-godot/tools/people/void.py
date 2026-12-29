"""The Unborn God, from the approved panel: a hanging mass of dark cloth and stone, a crown of horns that are not horns, eight arms that have never held anything. And the ash scavenger."""
import sys; from beasts import *
from heroes import ribbon as _rib
def hide(V,N,g):
    s=np.sin(V[:,1]*21+7*np.sin(V[:,0]*6+V[:,2]*4))*.5+.5; f=np.sin(np.arctan2(V[:,0],V[:,2])*17+3*np.sin(V[:,1]*5))*.5+.5; s=.5*s+.5*f; c=hexc('0e0e14')*(1-s[:,None])+hexc('3e4048')*s[:,None]; t=np.clip(N[:,1],0,1)[:,None]*.5; c=c*(1-t)+hexc('666a74')*t
    r=np.linalg.norm(V-np.array([0,.02,.62]),axis=1); k=(np.exp(-((r-.30)/.24)**2)*np.clip(N[:,2]*.7+.5,0,1))[:,None]*.75; c=c*(1-k)+hexc('c8682a')*k # lit by its own middle
    return np.clip(c*g.uniform(.82,1.12,(len(V),1)),0,1)
ARMS=[(.62,.72,-.05,1.20,1.55),(.86,.28,.10,1.75,.85),(.80,-.24,.06,1.75,-.40),(.52,-.70,.02,1.20,-1.35)] # root x y z, tip x y
def unborn():
    B=[['hips',None,[0,0,0]],['chest','hips',[0,.1,0]],['head','chest',[0,.5,0]],['tail','hips',[0,-.7,0]],['tip','tail',[0,-1.7,0]]]; C=[([0,.05,-.05],[0,.45,-.02],.70,.62,'chest'),([.30,.20,.05],[.50,.45,.0],.42,.34,'chest'),([.28,-.20,.05],[.34,-.50,.0],.44,.38,'hips'),([0,-.5,-.02],[0,-1.2,0],.56,.40,'hips'),([0,-1.2,0],[0,-2.1,.02],.38,.20,'tail'),([0,-2.1,.02],[.0,-3.0,.05],.20,.02,'tip'),([.22,-1.0,.08],[.30,-1.9,.12],.20,.03,'tail'),([.10,-1.1,-.2],[.16,-2.5,-.24],.18,.02,'tail')]
    for i,(x,y,z,X_,Y_) in enumerate(ARMS):
        P=[np.array([x,y,z]),np.array([x+(X_-x)*.42,y+(Y_-y)*.30+.10,z+.12]),np.array([x+(X_-x)*.80,y+(Y_-y)*.72+.06,z+.30]),np.array([X_*1.04,Y_+.10*np.sign(Y_),z+.42]),np.array([X_*.96,Y_+.36*np.sign(Y_),z+.44])]; w=[.21,.150,.100,.058,.012]
        B+=[['a%dL'%i,'chest' if i<2 else 'hips',list(P[0])],['b%dL'%i,'a%dL'%i,list(P[1])],['c%dL'%i,'b%dL'%i,list(P[2])]]; B+=[['a%dR'%i,'chest' if i<2 else 'hips',[-P[0][0],*P[0][1:]]],['b%dR'%i,'a%dR'%i,[-P[1][0],*P[1][1:]]],['c%dR'%i,'b%dR'%i,[-P[2][0],*P[2][1:]]]]
        for k,b in enumerate(('a','b','c','c')): C.append((list(P[k]),list(P[k+1]),w[k],w[k+1],'%s%dL'%(b,i)))
    B=[b for b in B if not b[0][0] in 'abc' or b[0]=='chest']+sorted([b for b in B if b[0][0] in 'abc' and b[0]!='chest'],key=lambda b:(b[0][0]))
    for i,(x0,X_,Y_,w) in enumerate(((.10,.16,1.75,.13),(.32,.58,1.62,.13),(.52,1.02,1.30,.12),(.66,1.30,.98,.09))): m=[(x0+X_)/2+.10*(i%2),.78+(Y_-.78)*.5,-.10]; C+=[([x0,.62,-.05],m,w*1.3,w*.8,'head'),(m,[X_,Y_,.02],w*.8,.012,'head')] # the crown
    def ex(T,g):
        T.blob((0,.02,.56),(.44,.44,.20),'chest','040306',rough=1,n=26) # the hole in the middle
        for i in range(16): a=i/16*6.283; r=.50+.05*np.sin(i*2.3); T.rod((np.sin(a)*r,.02+np.cos(a)*r,.50),(np.sin(a+.25)*(r+.16),.02+np.cos(a+.25)*(r+.16),.62+.05*(i%3)),.050,.003,'chest','2a2830','bone',6,rough=.8)
        for i in range(120): # void folds: cloth that has forgotten whose it was
            a=g.uniform(-3.1,3.1); y=g.uniform(-1.3,.25); r=np.interp(y,[-1.3,-.6,.3],[.36,.62,.74]); L=g.uniform(.5,1.5); p=np.array([np.sin(a)*r,y,np.cos(a)*r*.95]); 
            if p[2]>.35 and y>-.55: continue
            o=np.array([np.sin(a),0,np.cos(a)]); _rib(T,p,[[0,0,0],list(o*.10+[0,-L*.3,0]),list(o*.05+[g.normal(0,.05),-L*.7,0]),list(-o*.06+[g.normal(0,.08),-L,0])],(g.uniform(.05,.12)*np.linspace(1,.12,26))[:,None],'hips' if y>-.8 else 'tail',['14141c','1e1c26','2a2630','0e0d14'][i%4],'linen',rough=.95)
        for i in range(60): a=g.uniform(-3.1,3.1); y=g.uniform(-.8,.9); r=np.interp(y,[-.8,0,.9],[.58,.74,.55]); T.blob((np.sin(a)*r,y,np.cos(a)*r*.9-.04),tuple(g.uniform(.04,.13,3)),'chest' if y>-.2 else 'hips',['4a4a52','34343c','5a5a62'][i%3],'bone',axr(un(g.normal(size=3)),g.uniform(0,3)),7,6.,rough=.95) if not(np.cos(a)>.55 and abs(y)<.55) else None
    return sculpt('unborn',B,C,.085,.036,hide,.018,ex,None,17)
def scav(): # an ash-grey fox with too many tails, more smoke than fur
    base=wolf('scav',('6e6a70','4a464e','2c2a30'))
    g=np.random.default_rng(9)
    for i in range(46): a=g.uniform(-1,1); _rib(base,(.03*a,.66,-.50),[[0,0,0],[.10*a,.04+g.uniform(0,.10),-.18],[.20*a,.02+g.uniform(0,.22),-.40],[.26*a,g.uniform(0,.30),-.62]],(.030*np.linspace(1,.1,26))[:,None],'tail',['5a565e','8a868c','3a363e'][i%3],'fur',rough=.95)
    for s in(-1,1): base.blob((s*.066,1.052,.775),(.016,.012,.012),'head','ffc890',glow=.8,rough=1,n=8)
    return base
if __name__=='__main__':
    for n in sys.argv[1:]: t=globals()[n](); t.save(n,OUT); print(n,sum(len(q['F']) for q in t.S))
