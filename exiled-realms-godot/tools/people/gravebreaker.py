"""Kael's Gravebreaker, tiers 3 to 5: Oath of the Fallen, Gravebreaker Ascendant, Heaven's Ruin. Shaped after the approved sheet: a wide dark blade with a burning heart, then splinters that float round it, then white and gold."""
import sys; from cast import *; from heroes import crescent,crystal,hoop,mixc
D=un(np.array([0,-.28,.96])); S=np.array([1.,0,0]); N_=np.cross(D,S)
def slab(T,z0,z1,w0,w1,th,col,tip=0.,off=0.,sx=0.,**k):
    """a flat piece of blade from z0 to z1 with bevelled edges; tip: how far its middle runs out to a point"""
    V=[];F=[]
    for z,w in((z0,w0),(z1,w1)): c=D*z+N_*off+S*sx; V+=[c+N_*w,c+N_*w*.55+S*th,c-N_*w*.55+S*th,c-N_*w,c-N_*w*.55-S*th,c+N_*w*.55-S*th]
    for q in range(6): r=(q+1)%6; F+=[[q,6+q,6+r],[q,6+r,r]]
    a=len(V); V+=[D*(z0-abs(tip)*.35)+N_*off+S*sx,D*(z1+tip)+N_*off+S*sx]
    for q in range(6): r=(q+1)%6; F+=[[a,q,r],[a+1,6+r,6+q]]
    V=np.array(V)[np.array(F).ravel()]; F=np.arange(len(V)).reshape(-1,3); n=normals(V,F); c=V.mean(0); m=((n*(V-c)).sum(1).reshape(-1,3).mean(1)<0); F[m]=F[m][:,::-1]; W=np.zeros((len(V),len(T.R))); W[:,0]=1; T.add(V,F,W,col,'steel',**{**dict(rough=.34,metal=1),**k})
def blade(t):
    T=Thing([['g',None,[0,0,0]]]); k=(t-3)/2; dark=['4a4550','3a3640','e6e0d2'][t-3]; edge=['8e8a94','a8a2b0','ffffff'][t-3]; go=['a8763a','b8803c','e8c060'][t-3]; fire=['ff8a30','ff5a30','ffd870'][t-3]; gl=[.55,.7,.75][t-3]; L=[1.22,1.30,1.38][t-3]
    T.rod(-D*.16,D*.10,.0155,.0165,'g','2c211a' if t<5 else '6a5636','leather')
    for i in range(6): T.rod(D*(-.13+.04*i)-S*.0,D*(-.122+.04*i),.0185,.0185,'g',go,'steel',12,rough=.4,metal=1)
    T.blob(-D*.185,(.030,.034,.030),'g',go,'steel',rough=.35,metal=1); crystal(T,-D*.225,-D,.075,.017,'g',fire,gl*.7,2,5)
    # the guard: two horns that sweep forward, more of them with every tier
    for q in(-1,1):
        crescent(T,D*.13+N_*q*.02,D,N_*q,.150,.55,1.75,.050,.013,'g',go,sharp=.35,rough=.35,metal=1)
        if t>3: crescent(T,D*.17+N_*q*.02,D,N_*q,.215,.75,1.55,.030,.009,'g',go,sharp=.4,rough=.35,metal=1)
        T.rod(D*.12,D*.12+N_*q*.125,.017,.012,'g',go,'steel',10,rough=.4,metal=1)
    T.blob(D*.135,(.034,.040,.040),'g',go,'steel',rough=.35,metal=1); T.blob(D*.135+S*.026,(.012,.020,.020),'g',fire,'steel',glow=gl,rough=.2); T.blob(D*.135-S*.026,(.012,.020,.020),'g',fire,'steel',glow=gl,rough=.2)
    # the blade is two halves with fire between them
    z0,z1=.17,L*.80
    for q in(-1,1):
        slab(T,z0,z1,.030,.022,.0125,dark,.02,q*.036); slab(T,z0+.02,z1+.02,.012,.009,.0065,edge,.03,q*.070 if q>0 else q*.070,rough=.18)
    slab(T,z0,z1+.05,.0085,.0065,.0085,fire,.03,0,glow=gl,rough=.9,metal=0)
    slab(T,z1+.012,z1+.10,.062,.044,.0125,dark,L-z1-.10,0); slab(T,z1+.02,z1+.10,.072,.052,.0055,edge,L-z1-.085,0,rough=.18)
    for i in range(4): z=z0+.12+i*(z1-z0-.2)/3; T.rod(D*z-N_*.052+S*.0125,D*(z+.030)+N_*.0+S*.0135,.003,.003,'g',fire,'steel',5,glow=gl*.8,rough=1); T.rod(D*(z+.030)+S*.0135,D*z+N_*.052+S*.0125,.003,.003,'g',fire,'steel',5,glow=gl*.8,rough=1); T.rod(D*z-N_*.052-S*.0125,D*(z+.030)-S*.0135,.003,.003,'g',fire,'steel',5,glow=gl*.8,rough=1); T.rod(D*(z+.030)-S*.0135,D*z+N_*.052-S*.0125,.003,.003,'g',fire,'steel',5,glow=gl*.8,rough=1)
    # splinters that never fell to the ground
    g=np.random.default_rng(4)
    for i in range([0,9,13][t-3]):
        z=.34+(L-.42)*((i+.5)/[1,9,13][t-3]); q=1 if i%2 else -1; o=N_*q*(.112+g.uniform(0,.030)); T_=D+N_*q*g.uniform(.1,.5); crystal(T,D*z+o+S*g.uniform(-.02,.02),T_,.10+g.uniform(0,.05),.012,'g',dark if i%3 else go,0 if i%3 else gl*.35,i,4)
    if t==5: # a broken halo behind the guard
        for a0 in(-2.7,-1.1,.5): crescent(T,D*.26,D,N_,.175,a0,a0+1.15,.018,.006,'g','fff0c0',glow=.5,sharp=.5,rough=.5)
    return T
if __name__=='__main__':
    for t in(3,4,5): b=blade(t); b.save('w%d'%t,OUT); print(t,sum(len(q['F']) for q in b.S))
