"""Nyx, the Ceiling Dweller, and her threadlings: eight limbs each. Nyx keeps a human face and human hands (CC0 MakeHuman), everything else is sculpted here."""
from beasts import *; from heroes import ribbon
import cv2
def limbs(k,sh,el,wr,z): # bones of eight limbs; sh/el/wr: (x,y) of shoulder, elbow, wrist
    B=[]
    for i in range(4):
        for s,x in(('L',1),('R',-1)):
            q=z[i]; B+=[[f'l{i}a'+s,'hips' if i>1 else 'chest',[x*sh[i][0],sh[i][1],q[0]]],[f'l{i}b'+s,f'l{i}a'+s,[x*el[i][0],el[i][1],q[1]]],[f'l{i}c'+s,f'l{i}b'+s,[x*wr[i][0],wr[i][1],q[2]]]]
    return B
def nyx():
    Z=[(.62,1.55,2.35),(.28,.62,.95),(-.10,-.55,-.85),(-.42,-1.45,-2.2)]; SH=[(.34,2.30),(.42,2.34),(.42,2.34),(.34,2.30)]; EL=[(1.05,3.25),(1.62,3.35),(1.66,3.30),(1.15,3.15)]; WR=[(1.45,.52),(2.38,.52),(2.40,.52),(1.65,.52)]
    B=[['hips',None,[0,2.35,-.15]],['chest','hips',[0,2.35,.35]],['neck','chest',[0,2.18,.72]],['head','neck',[0,1.90,.98]],['ab','hips',[0,2.42,-.50]],['ab2','ab',[0,2.30,-1.25]]]+limbs(0,SH,EL,WR,Z)
    C=[([0,2.36,-.42],[0,2.36,.40],.36,.33,'hips'),([0,2.36,.30],[0,2.28,.66],.33,.22,'chest'),([0,2.26,.66],[0,2.02,.90],.17,.115,'neck'),([0,2.44,-.62],[0,2.46,-1.25],.34,.52,'ab'),([0,2.46,-1.25],[0,2.22,-1.95],.52,.18,'ab2'),([0,2.20,-1.95],[0,2.10,-2.16],.13,.05,'ab2')]
    for i in range(4):
        z=Z[i]; a=[SH[i][0],SH[i][1],z[0]]; e=[EL[i][0],EL[i][1],z[1]]; w=[WR[i][0],WR[i][1],z[2]]; m=lambda p,q,t:[p[k]+(q[k]-p[k])*t for k in range(3)]
        C+=[(a,m(a,e,.45),.120,.098,f'l{i}aL'),(m(a,e,.45),e,.098,.070,f'l{i}aL'),(e,m(e,w,.30),.082,.088,f'l{i}bL'),(m(e,w,.30),w,.088,.056,f'l{i}bL')]
    def col(V,N,g):
        r=np.hypot(V[:,0],(V[:,2]-.1)*.55); t=np.clip((r-.38)/.55,0,1)[:,None]; ph=np.sin(V[:,0]*9+np.sin(V[:,1]*7)*2)*np.sin(V[:,1]*11+V[:,2]*5); vein=np.exp(-(ph/.09)**2)[:,None]
        dark=hexc('171215')*(1+.35*np.sin(V[:,2:3]*22)*np.sin(V[:,0:1]*17)); pale=hexc('857875')*(1+.10*np.sin(V[:,1:2]*41+V[:,0:1]*29)); c=dark*(1-t)+pale*t; c=c*(1-.42*vein*t)+hexc('3a1e22')*.42*vein*t; b=np.clip((V[:,2]+.45)/-.6,0,1)[:,None]*(1-t); return np.clip(c*(1-.2*b)*g.uniform(.94,1.06,(len(V),1)),0,1)
    T=sculpt('nyx',B,C,.10,.030,col,.010,None,None,5); T.S[0]['L']=LAY['leather']; T.S[0]['K'][:,0]=.42
    g=np.random.default_rng(4)
    for i in range(4): # knuckles, sinews
        z=Z[i]
        for s in(-1,1):
            S='L' if s>0 else 'R'; e=np.array([s*EL[i][0],EL[i][1],z[1]]); w=np.array([s*WR[i][0],WR[i][1],z[2]]); T.blob(e+[0,.03,0],(.085,.075,.09),f'l{i}b'+S,'94847b','bone',None,12,rough=.5)
            for k in range(3): o=np.array([np.sin(k*2.1)*.055,0,np.cos(k*2.1)*.055]); T.rod(e+(w-e)*.10+o,e+(w-e)*.88+o*.55,.012,.008,f'l{i}b'+S,'6e5c58','leather',5,rough=.5)
    for i in range(9): # the ridge of her back, and the thread she makes
        t=i/8; T.blob((0,2.70-.02*i+.18*np.sin(t*3.1),-.05-1.75*t),(.05,.045+.03*np.sin(t*3),.10),'hips' if t<.25 else 'ab' if t<.6 else 'ab2','5a4a4a','bone',None,10,rough=.4)
    for i in range(22): # eight pale marks on the abdomen, like hands
        a=g.uniform(0,6.28); z=g.uniform(-1.7,-.8); T.blob((np.sin(a)*.47*np.sin(np.clip((z+2.1)/1.7,0,1)*2.6),2.42+np.cos(a)*.46,z),(.03,.018,.05),'ab','4a3a48','leather',None,8,rough=.4)
    T.blob((0,1.98,-1.35),(.10,.06,.16),'ab2','c04a5a',glow=.55,rough=.5,n=12) # the soft place underneath
    # the face
    p=Person('female',old=.10,fat=-.55,curl=(.05,.10),shape={'*cheek/cheek-inner-incr':.5,'*cheek/cheek-bones-incr':.8,'mouth/mouth-angles-down':.7,'mouth/mouth-scale-vert-incr':.2,'expression/units/caucasian/mouth-open':.30,'expression/units/caucasian/eyebrows-left-inner-up':.9,'expression/units/caucasian/eyebrows-right-inner-up':.9,'expression/units/caucasian/eye-left-closure':.50,'expression/units/caucasian/eye-right-closure':.28,'nose/nose-scale-horiz-decr':.3}); p.face('young_caucasian_female','grey',0,'2a2424','long01','0c090b',tone=(.98,.97,1.0),lash=1)
    A=p.atlas.astype(np.float32); m=A[...,:3].mean(2,keepdims=True); A[...,:3]=np.clip((m+(A[...,:3]-m)*.14)*np.array([.99,.93,.92])*.92,0,255); r=random_=np.random.default_rng(9); cr=np.zeros((1024,1024),np.uint8)
    for k in range(15): # cracks in the porcelain
        x,y=r.uniform(60,480),r.uniform(120,900); a=r.uniform(0,6.28)
        for j in range(16): nx,ny=x+np.cos(a)*16,y+np.sin(a)*16; cv2.line(cr,(int(x),int(y)),(int(nx),int(ny)),255,2 if j<7 else 1,cv2.LINE_AA); x,y=nx,ny; a+=r.normal(0,.45)
    cr[:,540:]=0; yy,xx=np.mgrid[0:1024,0:1024]; k=(cr/255.)[...,None]; A[...,:3]=A[...,:3]*(1-.72*k)+np.array([30,22,34])*.72*k; T.atlas=A.astype(np.uint8); T.soft_face=.4
    e=p.eye[0]; c0=np.array([0,e[1]-.02,-.02]); K=2.15; Rm=axr(np.array([1.,0,0]),.16); W0=T.RI; hands=[]
    def graft(q,keepv,f,bone):
        F=q['F']; F=F[keepv[F].all(1)]; 
        if not len(F): return
        u,inv=np.unique(F,return_inverse=True); n={k_:(v[u] if isinstance(v,np.ndarray) and len(v)==len(q['V']) and k_!='F' else v) for k_,v in q.items()}; n['F']=inv.reshape(-1,3); n['V'],n['N']=f(q['V'][u],q['N'][u]); W=np.zeros((len(u),len(T.R))); W[:,T.RI[bone]]=1; n['W']=W; T.S.append(n)
    for q in p.S:
        if not q['skin'] and q['K'][0,2]<.01 and len(q['V'])>50000: continue
        V=q['V']; graft(q,(V[:,1]>e[1]-.150)&(abs(V[:,0])<.14),lambda v,n:(((v-c0)*K)@Rm.T+np.array([0,1.86,1.06]),n@Rm.T),'head')
        if q['skin']:
            for S,s in(('L',1),('R',-1)):
                j=p.j['ha'+S]
                for i in range(4):
                    ang=[.5,1.2,1.9,2.6][i]*s-s*1.57; Rh=axr(np.array([0,1.,0]),ang); w=np.array([s*WR[i][0],WR[i][1],Z[i][2]]); graft(q,(V[:,1]<j[1]+.035)&(s*V[:,0]>.08)&(V[:,1]>j[1]-.30),lambda v,n:(((v-j)*np.array([2.0,2.55,2.0]))@Rh.T+w,n@Rh.T),f'l{i}c'+S)
    h=np.array([0,1.86,1.06]) # the long dark hair
    for i in range(96): # strands from the crown, down over the ears and a little over the face
        a=-3.05+6.1*(i%48)/47; row=i//48; th=[.55,.95][row]+g.normal(0,.06); R_=np.array([.215,.285,.245]); q=np.array([np.sin(a)*np.sin(th),np.cos(th),-.12-np.cos(a)*np.sin(th)*-1]); q=np.array([np.sin(a)*np.sin(th),np.cos(th),np.cos(a)*np.sin(th)]); c1=h+np.array([0,.02,-.07]); a0=c1+q*R_*1.06
        front=np.cos(a)>.72; out=np.array([np.sin(a),0,np.cos(a)]); side=np.sign(np.sin(a) or 1.); L=g.uniform(1.0,1.9); 
        if front: out=np.array([side*.95,0,.35])
        d1=out*.235-np.array([a0[0]-c1[0],0,a0[2]-c1[2]])*(.9 if front else .75)+np.array([0,-.20,.02 if front else 0]); d2=out*(.27 if not front else .24)-np.array([a0[0]-c1[0],0,a0[2]-c1[2]])*.95+np.array([0,-.62*L*.6,0]); d3=d2+np.array([g.normal(0,.10),-.5*L,g.normal(0,.10)])
        ribbon(T,a0,[[0,0,0],list(d1),list(d2),list(d3)],.052*np.linspace(1,.12,26)[:,None],'head',['0b080a','120e11','171216'][i%3],'fur',rough=.5)
    T.blob(h+[0,.09,-.13],(.215,.235,.215),'head','0b080a','fur',None,20,2.2,rough=.6); T.blob(h+[0,-.30,-.12],(.13,.20,.12),'head','1a1417','fur',None,14,2.2,rough=.7)
    T.eye=np.array([[0,2.9,0]]); return T
def threadling():
    Z=[(.16,.42,.62),(.06,.16,.24),(-.04,-.14,-.22),(-.14,-.40,-.60)]; SH=[(.10,.42)]*4; EL=[(.30,.74),(.44,.76),(.44,.74),(.32,.70)]; WR=[(.42,.10),(.66,.10),(.66,.10),(.46,.10)]
    B=[['hips',None,[0,.42,-.02]],['chest','hips',[0,.42,.10]],['neck','chest',[0,.42,.20]],['head','neck',[0,.41,.28]],['ab','hips',[0,.44,-.14]],['ab2','ab',[0,.46,-.36]]]+limbs(0,SH,EL,WR,Z)
    C=[([0,.42,-.08],[0,.42,.12],.105,.10,'hips'),([0,.42,.12],[0,.41,.24],.10,.085,'chest'),([0,.40,.27],[0,.39,.33],.075,.055,'head'),([0,.45,-.20],[0,.48,-.40],.12,.185,'ab'),([0,.48,-.40],[0,.42,-.62],.18,.05,'ab2')]
    for i in range(4): z=Z[i]; a=[SH[i][0],SH[i][1],z[0]]; e=[EL[i][0],EL[i][1],z[1]]; w=[WR[i][0],WR[i][1],z[2]]; C+=[(a,e,.034,.021,f'l{i}aL'),(e,w,.026,.012,f'l{i}bL'),(w,[w[0]*1.05,.0,w[2]*1.04],.012,.004,f'l{i}cL')]
    def col(V,N,g): t=np.clip((np.abs(V[:,0])-.16)/.3,0,1)[:,None]; c=hexc('241d26')*(1-t)+hexc('6e6068')*t; c=c*(1+.25*np.sin(V[:,2:3]*60)*np.sin(V[:,0:1]*50)); return np.clip(c,0,1)
    def ex(T,g):
        for s in(-1,1): [T.blob((s*x,y,z),(r,)*3,'head','e8c8ff',glow=.85,rough=1,n=8) for x,y,z,r in((.022,.415,.375,.012),(.045,.43,.355,.008),(.030,.445,.345,.006))]; T.rod((s*.022,.375,.36),(s*.012,.31,.40),.012,.002,'head','c9b8b0','bone',6)
        T.blob((0,.405,.36),(.05,.055,.022),'head','a89c9c','bone',None,12,2.4,rough=.35)
        for i in range(9): a=g.uniform(-1.3,1.3); z=g.uniform(-.55,-.22); T.rod((np.sin(a)*.14,.48+np.cos(a)*.13,z),(np.sin(a)*.24,.48+np.cos(a)*g.uniform(.22,.30),z-.05),.020,.002,'ab','8a5cf0','steel',5,glow=.45,rough=.2)
    T=sculpt('threadling',B,C,.035,.0125,col,.006,ex,None,7); return T
def cwolf(): # a pale cave wolf; crystal has grown through its back
    T=wolf('cwolf',('5e5c68','4a4854','85808c'),0); g=np.random.default_rng(6)
    for i in range(26):
        t=i/25; z=.62-1.05*t; y=.94+.10*np.sin(min(1,(1-t)*1.6)*1.5)-(.03 if t>.5 else 0); s=g.uniform(-1,1); L=g.uniform(.09,.24)*(1.15-.5*abs(s)); bn='neck' if z>.38 else 'chest' if z>.0 else 'hips'; a=np.array([s*.10,y-.05-abs(s)*.03,z]); T.rod(a,a+[s*L*.7,L,-L*.45],.026,.002,bn,['8a5cf0','a77cf5','58b4f0'][i%3],'steel',6,glow=.42,rough=.15)
    for q in(-1,1): T.blob((q*.066,1.052,.775),(.012,.010,.012),'head','d8c8ff',glow=.9,rough=1,n=8)
    return T
if __name__=='__main__':
    for n in sys.argv[1:]: t=globals()[n](); t.save(n,'/home/claude/er_src/out')
