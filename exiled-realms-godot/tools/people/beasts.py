"""Wolf, sheepdog, sheep and boar: sculpted from soft shapes that melt into each other, then given a coat. python3 beasts.py wolf …"""
import sys,numpy as np
from skimage.measure import marching_cubes
from cast import Thing,OUT
from human import *
def sculpt(name,B,C,k,res,col,fur=.012,extra=None,eyes=None,seed=1):
    """B: bones. C: capsules (a,b,ra,rb,bone,squash) in one half; mirrored if |x|>0."""
    T=Thing(B); caps=[]
    for c in C:
        a,b,ra,rb,bn=c[:5]; a,b=np.array(a,float),np.array(b,float); caps.append((a,b,ra,rb,bn))
        if abs(a[0])+abs(b[0])>1e-6: caps.append((a*[-1,1,1],b*[-1,1,1],ra,rb,bn[:-1]+('R' if bn[-1]=='L' else bn[-1]) if bn[-1]=='L' else bn))
    P=np.array([[c[0]-c[2],c[1]-c[3]] for c in caps]).reshape(-1,3); Q=np.array([[c[0]+c[2],c[1]+c[3]] for c in caps]).reshape(-1,3); lo=P.min(0)-.06; hi=Q.max(0)+.06
    X=[np.arange(lo[i],hi[i],res) for i in range(3)]; G=np.stack(np.meshgrid(*X,indexing='ij'),-1).astype(np.float32); D=None
    def dist(p,c):
        a,b,ra,rb,_=c; ab=b-a; t=np.clip(((p-a)@ab)/max(ab@ab,1e-9),0,1); return np.linalg.norm(p-a-t[...,None]*ab,axis=-1)-(ra+(rb-ra)*t)
    for c in caps:
        d=dist(G,c); kk=min(k,1.2*max(c[2],c[3]))
        if D is None: D=d
        else: h=np.clip(.5+.5*(D-d)/kk,0,1); D=D*(1-h)+d*h-kk*h*(1-h)
    g=np.random.default_rng(seed); n=np.zeros(G.shape[:3],np.float32)
    ph=g.uniform(0,6.28,(14,)); K=g.normal(size=(14,3))*[60,30,34]; 
    for i in range(14): n+=np.sin(G@K[i].astype(np.float32)+ph[i])
    D=D-fur*n/14*2.2; V,F,N,_=marching_cubes(D,0,spacing=(res,)*3); V=V+lo; F=F if (V[F[:,0]]*np.cross(V[F[:,1]],V[F[:,2]])).sum()>0 else F[:,::-1]
    N=normals(V,F); d=np.stack([dist(V,c) for c in caps],1); W=np.zeros((len(V),len(T.R))); w=np.exp(-np.maximum(d,0)/.022)*np.exp(-np.maximum(-d*0,0)); w=np.exp(-(d-d.min(1,keepdims=True))/.028)
    for i,c in enumerate(caps): W[:,T.RI[c[4]]]+=w[:,i]
    W[W<.04*W.max(1,keepdims=True)]=0; o=np.argsort(-W,1)[:,4:]; np.put_along_axis(W,o,0,1); W/=W.sum(1,keepdims=True)
    T.add(V,F,W,col(V,N,g),'fur',.8,N=N)
    if extra: extra(T,g)
    for e in eyes or []:
        for s in(-1,1): T.blob((s*e[0],e[1],e[2]),(e[3],)*3,'head',e[4],'steel',None,12,2,rough=.15); T.blob((s*(e[0]+e[3]*.25),e[1],e[2]+e[3]*.62),(e[3]*.55,)*3,'head','080706','steel',None,8,2,rough=.1)
    T.eye=np.array([[0,V[:,1].max(),0]]); return T
def bones(h,L,nk,hd,lx,f,b,tail):
    """h hip height, z of front and back legs, neck and head joints"""
    B=[['hips',None,[0,h*1.05,b]],['chest','hips',[0,h*1.05,(f+b)/2]],['neck','chest',nk],['head','neck',hd]]
    for s,x in(('L',lx),('R',-lx)):
        B+=[['fu'+s,'chest',[x,h*.86,f]],['fm'+s,'fu'+s,[x,h*.50,f+.01]],['fd'+s,'fm'+s,[x,h*.20,f]],['bu'+s,'hips',[x,h*.88,b]],['bm'+s,'bu'+s,[x,h*.52,b+.05]],['bd'+s,'bm'+s,[x,h*.26,b-.10]]]
    return B+[['tail','hips',tail]]
def coat(top,side,belly,face=None,mix=.5):
    def f(V,N,g):
        t=np.clip((N[:,1]*.6+.4*np.sin(V[:,2]*9)*.3)+.35,0,1)[:,None]; c=hexc(side)*(1-t)+hexc(top)*t; b=np.clip(-N[:,1]*1.3-.1,0,1)[:,None]; c=c*(1-b)+hexc(belly)*b
        if face: q=face(V,N)[:,None]; c=c*(1-q)+hexc(belly)*q
        s=np.sin(V[:,2]*70+V[:,1]*31)*np.sin(V[:,0]*83+V[:,1]*57); return np.clip(c*(1+.16*s[:,None])*g.uniform(.92,1.08,(len(V),1)),0,1)
    return f
def nose(p,r,c='141012'): return lambda T,g:T.blob(p,r,'head',c,'leather',None,12,2.4,rough=.35)
def wolf(name,c,floppy=0,k=1.):
    h=.74; f,b=.30,-.38; B=bones(h,1,[0,.84,.40],[0,1.0,.66],.095,f,b,[0,.80,-.52])
    C=[([0,.76,-.36],[0,.78,.06],.130,.140,'hips'),([0,.78,.06],[0,.75,.32],.150,.172,'chest'),([0,.70,.26],[0,.66,.34],.120,.10,'chest'),([0,.80,.38],[0,.98,.60],.135,.092,'neck'),([0,.72,.42],[0,.88,.58],.10,.075,'neck'),([0,1.01,.66],[0,1.02,.73],.092,.082,'head'),([0,.985,.78],[0,.955,.97],.054,.033,'head'),([0,.945,.76],[0,.925,.90],.040,.024,'head'),([.045,1.0,.70],[.05,.98,.72],.055,.05,'head'),
       ([.09,.70,.30],[.10,.50,.27],.082,.056,'fuL'),([.10,.44,.28],[.10,.20,.30],.042,.030,'fmL'),([.10,.18,.30],[.10,.045,.315],.030,.034,'fdL'),([.10,.035,.33],[.10,.030,.37],.036,.030,'fdL'),
       ([.085,.74,-.40],[.10,.52,-.32],.108,.074,'buL'),([.10,.48,-.34],[.10,.27,-.48],.056,.034,'bmL'),([.10,.25,-.48],[.10,.05,-.42],.032,.032,'bdL'),([.10,.035,-.40],[.10,.030,-.36],.036,.030,'bdL'),
       ([0,.80,-.50],[0,.62,-.72],.050,.075,'tail'),([0,.62,-.72],[0,.40,-.82],.075,.022,'tail')]
    C+=[([.062,1.07,.66],[.088,1.18,.64],.034,.010,'head')] if not floppy else [([.075,1.07,.66],[.118,1.04,.68],.028,.026,'head'),([.118,1.04,.68],[.125,.97,.70],.026,.014,'head')]
    def ex(T,g): nose((0,.968,.985),(.021,.016,.016))(T,g); [T.rod((s*.018,.942,.955),(s*.017,.922,.958),.005,.001,'head','e8e0cc','bone') for s in(-1,1)] if not floppy else None
    face=lambda V,N:np.clip((V[:,2]-.72)/.12,0,1)*np.clip((1.0-V[:,1])/.05,0,1)
    return sculpt(name,B,C,.075,.0135,coat(*c,face),.013,ex,[(.062,1.050,.768,.0150,'c98a24' if not floppy else '4a2a14')],3)
def sheep():
    h=.66; f,b=.26,-.32; B=bones(h,1,[0,.86,.34],[0,.98,.50],.10,f,b,[0,.80,-.50]); g=np.random.default_rng(5); C=[([0,.76,-.28],[0,.78,.16],.235,.225,'hips'),([0,.78,.02],[0,.78,.24],.22,.20,'chest'),([0,.84,.28],[0,.97,.44],.15,.115,'neck'),([0,1.0,.48],[0,.90,.68],.082,.048,'head'),([.07,1.03,.50],[.17,.99,.48],.030,.016,'head'),
       ([.11,.60,.24],[.11,.40,.25],.075,.042,'fuL'),([.11,.38,.25],[.11,.17,.26],.032,.024,'fmL'),([.11,.17,.26],[.11,.035,.27],.026,.032,'fdL'),([.11,.62,-.30],[.12,.42,-.27],.085,.046,'buL'),([.12,.40,-.28],[.12,.20,-.36],.036,.026,'bmL'),([.12,.20,-.36],[.12,.035,-.33],.026,.032,'bdL'),([0,.84,-.48],[0,.62,-.56],.045,.03,'tail')]
    for i in range(90): # curls of wool
        a,z=g.uniform(-2.5,2.5),g.uniform(-.46,.36); r=.225*np.sqrt(max(.1,1-(z+.05)**2/.30)); p=[np.sin(a)*r,.77+np.cos(a)*r*1.02,z]; C.append((p,p,.052,.052,'hips' if z<-.02 else 'chest')) if p[0]>=0 else None
    def col(V,N,g):
        dark=((V[:,1]<.50)|((V[:,2]>.50)&(V[:,1]<1.09))|(abs(V[:,0])>.125)&(V[:,2]>.42)); c=np.where(dark[:,None],hexc('2a2522'),hexc('cfc6b2')); n=np.sin(V[:,0]*60)*np.sin(V[:,1]*55+1)*np.sin(V[:,2]*58); return np.clip(c*(1+.16*n[:,None])*g.uniform(.94,1.05,(len(V),1)),0,1)
    return sculpt('sheep',B,C,.045,.0135,col,.010,nose((0,.895,.722),(.022,.014,.010),'0c0a0a'),[(.060,.985,.575,.013,'8a6a2a')],5)
def boar():
    h=.62; f,b=.30,-.34; B=bones(h,1,[0,.74,.40],[0,.74,.58],.11,f,b,[0,.78,-.50])
    C=[([0,.66,-.32],[0,.72,.05],.19,.215,'hips'),([0,.72,.05],[0,.74,.30],.225,.215,'chest'),([0,.88,.12],[0,.86,.34],.10,.10,'chest'),([0,.76,.38],[0,.72,.56],.19,.145,'neck'),([0,.70,.60],[0,.60,.88],.125,.058,'head'),([0,.59,.86],[0,.575,.93],.055,.052,'head'),([.07,.84,.56],[.11,.97,.52],.042,.012,'head'),
       ([.11,.56,.28],[.12,.36,.27],.095,.052,'fuL'),([.12,.34,.27],[.12,.16,.28],.040,.028,'fmL'),([.12,.16,.28],[.12,.035,.30],.030,.036,'fdL'),([.11,.58,-.32],[.12,.38,-.28],.115,.060,'buL'),([.12,.36,-.29],[.12,.19,-.38],.044,.030,'bmL'),([.12,.19,-.38],[.12,.035,-.34],.030,.036,'bdL'),([0,.76,-.50],[0,.56,-.58],.022,.014,'tail')]
    def ex(T,g):
        nose((0,.575,.968),(.046,.040,.014),'3a2a28')(T,g)
        for s in(-1,1): p=[(s*.052,.555,.86),(s*.085,.585,.88),(s*.095,.65,.87),(s*.082,.70,.845)]; [T.rod(p[i],p[i+1],.013-.004*i,.010-.0035*i,'head','ddd2b4','bone',rough=.4) for i in range(3)]
    def lock(T,g):
        ex(T,g)
        for i in range(60): # bristles along the back
            t=i/59; z=.52-.9*t; y=.93+.05*np.sin(t*3.1)-.10*t; a=np.array([g.uniform(-.02,.02),y-.02,z]); e=a+np.array([g.uniform(-.03,.03),.10*(1-.6*t)*g.uniform(.7,1.2),-.05]); T.rod(a,e,.008,.001,'neck' if z>.40 else 'chest' if z>-.05 else 'hips','1a1512','fur')
    return sculpt('boar',B,C,.08,.014,coat('2c2420','4a3a2e','5a4838'),.016,lock,[(.080,.722,.722,.013,'5a2a12')],8)
if __name__=='__main__':
    for n in sys.argv[1:]: T={'wolf':lambda:wolf('wolf',('35343a','6a6660','a49c8c')),'wolf2':lambda:wolf('wolf2',('17171c','2a2a30','44444a')),'dog':lambda:wolf('dog',('1e1a18','3a2a20','d8cbb2'),1),'sheep':sheep,'boar':boar}[n](); T.save(n,OUT); print(n,sum(len(q['F']) for q in T.S))
