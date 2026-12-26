import sys; from human import *
OUT='/home/claude/er_src/out'; os.makedirs(OUT,exist_ok=True)
tors=lambda lo=0,sl=1.:(lambda V,d:np.isin(d,[RI[x] for x in('chest','hips')])&(V[:,1]>lo)|np.isin(d,[RI['uaL'],RI['uaR']])|(np.isin(d,[RI['faL'],RI['faR']]) if sl>0 else False))
def dress(p,top='8a7a62',topl='linen',legs='4a4038',boots='3a2a20',sl=1.,tail=.0,tailc=None,belt='3a2418',boot=.42,taill=None,collar=True):
    j=p.j; nk=j['head'][1]
    def shirt(V,d):
        m=np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.90)&(V[:,1]<nk+.012)&((V[:,1]<nk-.035)|(abs(V[:,0])>.055)|(V[:,2]<.02))
        m|=(d==RI['head'])&(V[:,1]<nk+.012)&(V[:,2]<.03)
        for S in 'LR':
            a=j['fa'+S]; b=j['ha'+S]; u=(b-a)/np.linalg.norm(b-a); t=(V-a)@u/np.linalg.norm(b-a); m|=(d==RI['fa'+S])&(t<sl*.93)
            if sl<=0: a=j['ua'+S]; b=j['fa'+S]; u=(b-a)/np.linalg.norm(b-a); m&=~((d==RI['ua'+S])&((V-a)@u/np.linalg.norm(b-a)>1+sl))
        return m
    p.shell(shirt,.013,5,top,topl,.0015,hang=1,puff=lambda V:.006+.010*np.clip((1.12-abs(V[:,1]-1.02)*4),0,1)*.5)
    p.shell(lambda V,d:np.isin(d,[RI[x] for x in('hips','thL','thR','shL','shR')])&(V[:,1]<1.03)&(V[:,1]>boot-.20),.009,4,legs,'wool',.003)
    p.shell(lambda V,d:np.isin(d,[RI[x] for x in('shL','shR','ftL','ftR')])&(V[:,1]<boot),.012,5,boots,'leather',.001,shoe=.95,puff=lambda V:.008*np.clip((V[:,1]-boot+.08)/.05,0,1),rough=.6)
    for S in 'LR': f=j['ft'+S]; p.blob(f+[.004 if S=='L' else -.004,-f[1]+.012,.055],(.050,.014,.135),'ft'+S,'201813','leather',p=3)
    if tail: p.skirt(1.0,tail,.05,.022,9,.012,.01,0,None,tailc or top,taill or topl)
    if belt: y=1.0; r=p.ring(y); a=np.arange(72)/72*2*np.pi; c=lambda q,h:np.stack([np.sin(a)*(r+q),np.full(72,y+h),np.cos(a)*(r+q)],1); V=np.concatenate([c(.022,.026),c(.036,.022),c(.036,-.022),c(.022,-.026)]); F=[]; [F.extend([[i*72+q,(i+1)*72+q,(i+1)*72+(q+1)%72],[i*72+q,(i+1)*72+(q+1)%72,i*72+(q+1)%72]]) for i in range(3) for q in range(72)]; W=np.zeros((len(V),len(R))); W[:,0]=1; p.add(V,F,W,belt,'leather',.55); p.blob((0,y,r[0]+.036),(.026,.024,.007),'hips','9a7f4a','steel',p=4,rough=.4,metal=1)
def apron(p,col='6b4630',lay='leather',yt=1.28,yb=.42):
    p.skirt(1.03,yb,.03,.036,5,.008,.0,0,(-.95,.95),col,lay,bone=.9); n=p.j['head'][1]
    p.shell(lambda V,d:(d==RI['chest'])&(V[:,1]<yt)&(V[:,1]>.98)&(V[:,2]>.03)&(abs(V[:,0])<.115),.034,6,col,lay,hang=1)
def who(n):
    C='caucasian'
    if n=='rowan':
        p=Person(old=.75,fat=.35,shape={'nose/nose-scale-horiz-incr':.4,'*cheek/cheek-volume-incr':.3,'*eyes/eye-bag-incr':.4}); p.face('old_caucasian_male','blue',2,'b9b2a6','short02','8f877b'); p.beard('6f685e',.012); dress(p,'857b63','linen','3d3a36','32241a'); apron(p,'5b3a27')
    if n=='iona':
        p=Person('female',shape={'*cheek/cheek-bones-incr':.3}); p.face('young_caucasian_female','green',5,'6a3a22','braid01','5a2f1a'); dress(p,'3a4a34','wool','4a3c2e','4a3020',tail=.62); p.cloak(.72,2.0,'6b5a41','wool')
    if n=='bram':
        p=Person(muscle=.9,fat=.35,shape={'chin/chin-width-incr':.6,'head/head-square':.5,'nose/nose-hump-incr':.4}); p.face('middleage_caucasian_male','brown',3,'1f1814','short01','1c1612',arms=True); p.beard('17110e',.016,.012); dress(p,'5c4232','linen','33302e','2c2019',sl=-.55); apron(p,'4a3326')
    if n=='silas':
        p=Person(old=.9,fat=-.5,shape={'*cheek/cheek-inner-incr':.6,'nose/nose-scale-vert-incr':.5,'head/head-triangular':.3}); p.face('old_caucasian_male','grey',4,'9a938a',None,tone=(.92,.93,.95)); p.beard('6a655c',.012,.03); dress(p,'4b4a45','wool','35322e','2a211a',tail=.55); hood(p,'3d4038'); p.cloak(.40,2.4,'3d4038','wool',.05)
    if n=='mara':
        p=Person('female',old=.45,shape={'*cheek/cheek-bones-incr':.4,'nose/nose-hump-incr':.3}); p.face('middleage_caucasian_female','brownlight',7,'2a211d','rehmanpolanski_hair_bun_brown','2e2420'); dress(p,'453a47','wool','3a332e','33241b',tail=.12); apron(p,'7a725e','linen',1.2,.35)
    if n=='traveler':
        p=Person(fat=-.4,shape={'head/head-oval':.4}); p.face('young_caucasian_male','bluegreen',1,'4a3322','short04','6b4a2c',stub=1); dress(p,'56605f','wool','4b4036','3a2a1e',tail=.66); p.cloak(.55,1.9,'5a4b39','wool',.06)
    return p
def hood(p,col='3d4038',lay='wool',off=.02): p.hood(col,lay); p.mantle(1.27,col,lay,.03,.012,.006)
if __name__=='__main__':
    for n in sys.argv[1:]: who(n).save(n,OUT)
