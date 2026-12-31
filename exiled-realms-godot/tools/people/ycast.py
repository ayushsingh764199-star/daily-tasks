"""The people and creatures of the Frozen Sea: Eira Vintersang who would not stop, Sigrid, Tor, Lumi, the ice wraith, the salvage guardian, and the seal. The townspeople are those of the Frost Peaks (w00 to w07): it is the same coast."""
import sys,math
from bcast import *
from beasts import sculpt,bones,coat,nose
import fcast
from fcast import furhat,furhood,mitts,boots,parka,frosted,trim,big_hands
fist=(.95,1.15)
def spike(p,o,d,L,r,bone,cols=('bfe2f2','d8f0fa','9accE4'.lower()),k=0): o=np.array(o,float); p.rod(o,o+un(np.array(d,float))*L,r,.002,bone,cols[k%3],'bone',5,rough=.10)
def who14(n):
    if n=='eira': # fifty: a singer in a sea-blue coat that was once a wedding coat. The ice has grown out of her collar like a flower; long grey hair, a tuning staff with two forks
        p=Person('female',old=.62,fat=-.4,muscle=.2,curl=fist,shape={**FEM,'mouth/mouth-angles-down':.2}); p.face('middleage_caucasian_female','bluegreen',4,'8a929a','long01','9aa2aa',tone=(.96,.95,.98),lash=1); hairback(p,.05); dress(p,'5a7a94','wool','2a3a4c','20262e',tail=.0,belt='8a98a8'); p.skirt(1.03,.04,.17,.030,11,.028,.10,0,None,'24425e','wool',rows=18,seed=14); p.skirt(1.03,.30,.15,.046,9,.024,.12,.5,None,'3e6480','wool',rows=14,seed=6)
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.86)&(V[:,1]<1.40),.024,6,'2c4e6e','wool',hang=1); p.cloak(.10,1.42,'5e7a90','wool',.62,seed=17,flare=.20); p.mantle(1.30,'b4bcc4','fur',.07,.040,.034); trim(p,1.02,.040,'c8d4de',.016)
        g_=np.random.default_rng(14); e=p.eye[0]
        for k in range(46): a=g_.uniform(1.0,5.28); o=np.array([np.sin(a),0,np.cos(a)]); spike(p,o*.12+[0,1.42,-.02],o*1.0+[0,g_.uniform(.7,1.5),-.15],g_.uniform(.12,.34),g_.uniform(.012,.024),'chest',k=k)
        for k in range(16): spike(p,p.j['uaL' if k%2 else 'uaR']+[0,.05,0],[(1 if (p.j['uaL'][0]>0)==bool(k%2) else -1)*g_.uniform(.2,.8),1,g_.uniform(-.6,.2)],g_.uniform(.08,.20),.016,'uaL' if k%2 else 'uaR',k=k)
        for S in 'LR': bracer(p,S,'2c4e6e','wool',.0,.90,.040); bracer(p,S,'d8dee4','fur',.84,1.0,.046)
        p.lathe([(.098,-.010),(.104,0),(.098,.010)],(0,e[1]+.066,-.012),'head','c8d4de','steel',26,axr(np.array([1.,0,0]),-.12),sq=(1.,1.14),**STEEL); [spike(p,[math.sin(a)*.10,e[1]+.07,math.cos(a)*.112-.012],[math.sin(a)*.4,1,math.cos(a)*.4],.05+.05*max(0,math.cos(a)),.008,'head',k=i) for i,a in enumerate(np.linspace(-1.5,1.5,9))]
        [p.blob(q+[0,0,.0085],(.0125,.0085,.008),'head','c8f0ff',glow=.55,rough=.6,n=10) for q in(p.eye[0],p.eye[0]*[-1,1,1])]
        g=grip(p); p.rod(g+[0,-.92,0],g+[0,.66,0],.017,.015,'haR','4a5664','bark',9); [p.lathe([(.022,-.02),(.030,0),(.022,.02)],g+[0,y,0],'haR','c8d4de','steel',12,**STEEL) for y in(-.5,.2,.62)]
        for s in(1,-1): P_=[g+[0,.64,0],g+[s*.075,.72,0],g+[s*.085,.84,0],g+[s*.085,1.10,0]]; [p.rod(P_[i],P_[i+1],.014,.013,'haR','d8e4ee','steel',8,**STEEL) for i in range(3)]; spike(p,P_[3],[0,1,0],.12,.013,'haR')
    elif n=='sigrid': # kit: dark blond hair under a wool cap, a fur-lined grey coat, leather trousers, rope, heavy gloves, snow boots, a side spool, a pack
        p=Person('female',old=.36,fat=.0,muscle=.6,curl=(.6,.7),shape={**FEM}); p.face('middleage_caucasian_female','bluegreen',3,'9a7a4a','ponytail01','a88654',tone=(1.04,.93,.88),lash=1); hairback(p,.05); dress(p,'6a4e38','leather','5a4230','2a221a',tail=.0,belt='4a3422'); parka(p,'7a8088','c8bca8',.92); boots(p,'5a4636','c8bca8'); mitts(p,'5a4030','c8bca8'); e=p.eye[0]
        p.lathe([(.0,.135),(.05,.128),(.090,.092),(.104,.040),(.106,.004)],(0,e[1]+.040,-.014),'head','a83c34','wool',26,axr(np.array([1.,0,0]),-.10),sq=(1.02,1.15)); p.lathe([(.104,-.020),(.116,-.004),(.106,.018)],(0,e[1]+.048,-.014),'head','c04a3c','wool',26,axr(np.array([1.,0,0]),-.10),sq=(1.02,1.15)); p.blob((0,e[1]+.185,-.028),(.030,.030,.030),'head','d8ccb8','fur',n=10)
        [p.lathe([(.075,-.02),(.095,0),(.075,.02)],(-.235,.90,.02+.028*k),'hips','c8a870','linen',18,axr(np.array([1.,0,0]),1.57)) for k in(-1,0,1)]; p.rod((-.235,.90,-.06),(-.235,.90,.10),.030,.030,'hips','6a4a30','bark',8)
        p.blob((0,1.20,-.25),(.155,.20,.095),'chest','6a5a40','leather',None,16,4.); p.blob((0,1.40,-.24),(.17,.050,.055),'chest','8a7a5a','wool',None,14,3.); [p.rod((s*.12,1.42,-.10),(s*.115,1.12,.15),.017,.015,'chest','4a3422','leather',6) for s in(1,-1)]; [p.rod((-.16+.02*k,1.40,.10),(.17,1.02+.02*k,.16),.012,.012,'chest','c8a870','linen',6) for k in range(3)]
        g=grip(p); d=un(np.array([0,-.05,1.])); p.rod(g-d*.55,g+d*.80,.017,.015,'haR','8a6a44','bark',8); p.rod(g+d*.80,g+d*.98,.014,.003,'haR','8a9098','steel',7,**STEEL); p.rod(g+d*.82,g+d*.88+[0,.12,0],.011,.009,'haR','8a9098','steel',7,**STEEL); p.rod(g+d*.88+[0,.12,0],g+d*.80+[0,.15,0],.009,.003,'haR','8a9098','steel',7,**STEEL)
    elif n=='tor': # the ice guide: long, thin, sixty, red flags in a quiver on his back, a sounding pole, goggles of bone
        p=Person(muscle=.2,fat=-.7,old=.60,curl=(.6,.7),shape={}); p.face('old_caucasian_male','bluegreen',6,'d0ccc4','short01','c8c4bc',tone=(1.06,.92,.86)); p.beard('d8d4cc',.012,.12); dress(p,'4a5a5e','wool','3a4244','2a221a',tail=.0,belt='4a3422'); parka(p,'3e6a6e','b8ac98',.74); boots(p); mitts(p,'5a4636','b8ac98'); e=p.eye[0]; furhat(p,'a89c88','3e5a5e')
        p.blob((0,e[1]+.055,.105),(.070,.018,.012),'head','e0d8c4','bone',None,14,4.); [p.blob((s*.032,e[1]+.055,.118),(.020,.003,.004),'head','1a1614',rough=1,n=8) for s in(1,-1)]
        p.lathe([(.050,-.24),(.056,.0),(.060,.24)],(.06,1.18,-.21),'chest','6a4a30','leather',16,axr(np.array([0,0,1.]),-.25)); [(p.rod((.06+.02*k,1.30,-.21),(.15+.035*k,1.86-.03*(k%2),-.24),.006,.005,'chest','a88454','bark',5),p.blob((.15+.035*k+.055,1.80-.03*(k%2),-.24),(.058,.040,.004),'chest','d0382c','linen',None,8,4.)) for k in range(-2,3)]
        g=grip(p); p.rod(g+[0,-.93,.0],g+[0,1.05,.0],.014,.012,'haR','c8a468','bark',8); [p.lathe([(.013,-.03),(.0155,0),(.013,.03)],g+[0,y,0],'haR','d0382c','linen',10) for y in(-.6,-.3,.35,.65,.95)]; p.rod(g+[0,-.93,0],g+[0,-1.0,0],.012,.002,'haR','8a9098','steel',6,**STEEL)
    elif n=='lumi': # the collector: young, round, a coat with forty pockets and something in every one; a lens, a yellow scarf, a satchel of maps
        p=Person('female',old=.18,fat=.5,muscle=.1,curl=(.5,.6),shape={**FEM}); p.face('young_caucasian_female','brown',2,'6a3a20','ponytail01','8a4a28',tone=(1.06,.95,.92),lash=1); hairback(p,.045); dress(p,'5a3e5a','wool','4a3a34','2a221a',tail=.0,belt='6a4426'); parka(p,'6a466e','d8c8b0',.70); boots(p,'6a4a34','d8c8b0'); e=p.eye[0]; furhood(p,'6a466e','d8c8b0')
        p.mantle(1.32,'e0b040','wool',.03,.026,.020); [p.rod((.05,1.36,.13),(.07+.02*k,1.02-.05*k,.185),.024,.020,'chest','e0b040','wool',7) for k in(0,1)]
        cs=['c8a050','8ab0c0','b04a38','e0d8c4','7a9a6a']; G_=np.random.default_rng(4)
        for k in range(18): a=(k%9-4)*.33+(.16 if k>8 else 0); y=.80+.17*(k//9)+.03*(k%2); r=p.hullr(y)[int((a%6.283)/6.283*72)%72]+.075; o=np.array([np.sin(a),0,np.cos(a)]); p.blob(o*r+[0,y,0],(.036,.044,.016),'hips','8a5e8a','wool',axr(np.array([0,1.,0]),a),10,4.); p.blob(o*(r+.004)+[0,y+.05,0],(.014,.024,.012),'hips',cs[k%5],'steel' if k%5==0 else 'bone',n=7)
        p.blob((.24,.88,.0),(.050,.105,.125),'hips','7a5636','leather',None,14,5.); [p.rod((.24,.94,-.06+.04*k),(.25,1.12+.02*(k%2),-.07+.045*k),.015,.015,'hips','e8dcc0','linen',8) for k in range(4)]; p.rod((-.15,1.38,.06),(.20,.98,.10),.013,.013,'chest','5a3e28','leather',7)
        g=grip(p); d=un(np.array([0,.35,.9])); p.rod(g-d*.06,g+d*.12,.012,.010,'haR','5a3e28','bark',8); p.lathe([(.050,-.006),(.058,0),(.050,.006)],g+d*.18,'haR','c8a050','steel',20,axr(np.array([1.,0,0]),-.4),**GOLD); p.blob(g+d*.18,(.049,.004,.049),'haR','c8e8f4','steel',axr(np.array([1.,0,0]),-.4),14,rough=.08)
    elif n=='icewraith': # a shout that froze before anybody heard it. It is still looking for whoever it was meant for
        p=Person(muscle=-.2,fat=-1.,old=.3,curl=(.2,.3),shape={'head/head-rectangular':.3}); p.face('young_caucasian_male','grey',1,'a8c8dc',None,tone=(.60,.86,1.14),bald=True,arms=True); big_hands(p,1.7); g=np.random.default_rng(22); e=p.eye[0]
        for q in p.S:
            if q['skin']: m=q['C'].mean(1,keepdims=True); q['C']=hexc('86b8d4')*(.40+.9*m)
        dress(p,'4a7a98','linen','3a6480','3a6480',tail=.0,belt=None); p.skirt(1.03,.02,.10,.034,8,.040,.95,0,None,'6a9ab8','linen',rows=18,seed=9); rags(p,'9cc4dc',26,(.5,1.40),(.25,.8),7,'linen',.20)
        for k in range(110): a=g.uniform(-3.1,3.1); y=g.uniform(.70,1.46); R_=p.hullr(y)[int((a%6.283)/6.283*72)%72]+.01; o=np.array([np.sin(a),0,np.cos(a)]); u=1.8 if(y>1.22 and o[2]<.2) else .8; p.rod(o*R_+[0,y,0],o*(R_+.10*u)+[0,y-g.uniform(.05,.24)*u*(1 if y<1.2 else -1),0],g.uniform(.012,.030),.002,'chest' if y>1.04 else 'hips',['bfe2f2','9accde','e0f4fc'][k%3],'bone',5,rough=.10)
        for k in range(26): a=g.uniform(-2.9,2.9); o=np.array([np.sin(a),0,np.cos(a)]); abs(a)>.6 and p.rod(o*.075+[0,e[1]+.05,-.01],o*.10+[0,e[1]+g.uniform(.12,.34),-.16],.020,.001,'head','bfe2f2','bone',5,rough=.1)
        [p.blob(q+[0,-.002,.010],(.017,.013,.010),'head','aef0ff',glow=1.,rough=1,n=10) for q in(p.eye[0],p.eye[0]*[-1,1,1])]; p.blob((0,e[1]-.088,e[2]+.012),(.024,.044,.018),'head','0a1c28',rough=1,n=14)
        for S in 'LR': [p.rod(p.j['ha'+S]+np.array([.012*(k-2),0,0]),p.j['ha'+S]+un(p.j['ha'+S]-p.j['fa'+S])*(.24+.04*(k%2))+np.array([.032*(k-2),0,.02]),.012,.001,'ha'+S,'d0ecf8','bone',6,rough=.1) for k in range(5)]
    elif n=='salvor': # an order that froze: KEEP OFF. It has put on whatever the wreck had to give: ribs, rope, a porthole, an anchor
        p=Person(muscle=1.,fat=1.,old=.4,curl=fist,shape={'torso/torso-scale-horiz-incr':1.2}); p.face('middleage_caucasian_male','grey',1,'3a4a54',None,tone=(.40,.52,.62),bald=True,arms=True); g=np.random.default_rng(31); e=p.eye[0]
        for q in p.S:
            if q['skin']: m=q['C'].mean(1,keepdims=True); q['C']=hexc('4a6a7c')*(.40+.8*m)
        dress(p,'4a3e32','leather','3a3026','2a221a',tail=.0,belt='8a7048'); rags(p,'7a6a4a',14,(.6,1.2),(.2,.5),5,'linen',.24)
        for k in range(9): y=.92+.062*k; s_=1 if k%2 else -1; R_=p.hullr(min(y,1.36)); [p.rod([math.sin(a)*(R_[int((a%6.283)/6.283*72)%72]+.05),y+.01*s_,math.cos(a)*(R_[int((a%6.283)/6.283*72)%72]+.05)],[math.sin(a+.55)*(R_[int(((a+.55)%6.283)/6.283*72)%72]+.05),y-.01*s_,math.cos(a+.55)*(R_[int(((a+.55)%6.283)/6.283*72)%72]+.05)],.032,.032,'chest' if y>1.04 else 'hips',['6a5238','5a442e','7a6040'][k%3],'bark',6) for a in np.arange(12)*.5236 if g.random()<.86]
        c=np.array([0,1.22,p.hullr(1.22)[0]+.085]); p.lathe([(.095,-.014),(.115,0),(.095,.014)],c,'chest','b08a48','steel',24,axr(np.array([1.,0,0]),1.57),**BRONZE); p.blob(c,(.092,.092,.012),'chest','8ae8ff',glow=.85,rough=.3,n=18)
        for S in 'LR': s=1 if p.j['ua'+S][0]>0 else -1; [p.rod(p.j['ua'+S]+[s*(-.02+.04*k),.10-.01*k,-.12],p.j['ua'+S]+[s*(.03+.05*k),.06-.05*k,.14],.034,.030,'ua'+S,['7a6040','5a442e'][k%2],'bark',6) for k in range(4)]; bracer(p,S,'5a442e','bark',.1,.9,.052); [bracer(p,S,'c8a870','linen',a,a+.10,.062) for a in(.2,.45,.7)]; bracer(p,S,'5a442e','bark',.05,.95,.044,'sh')
        for k in range(50): a=g.uniform(-3.1,3.1); y=g.uniform(.80,1.46); o=np.array([np.sin(a),0,np.cos(a)]); R_=p.hullr(min(y,1.36))[int((a%6.283)/6.283*72)%72]+.05; p.rod(o*R_+[0,y,0],o*(R_+.05)+[0,y-g.uniform(.06,.2),0],g.uniform(.012,.024),.002,'chest' if y>1.04 else 'hips','cfeaf6','bone',5,rough=.1)
        p.lathe([(.0,.150),(.07,.140),(.112,.090),(.124,.02),(.128,-.06)],(0,e[1]+.02,-.014),'head','8a6a3a','steel',26,sq=(1.02,1.12),**BRONZE); [p.lathe([(.034,-.010),(.044,0),(.034,.010)],(s*.040,e[1]+.002,.120),'head','b08a48','steel',14,axr(np.array([1.,0,0]),1.57),**BRONZE) for s in(1,-1)]; [p.blob((s*.040,e[1]+.002,.122),(.030,.030,.010),'head','8ae8ff',glow=1.,rough=1,n=12) for s in(1,-1)]
        g_=grip(p); d=un(np.array([0,-.05,1.])); p.rod(g_-d*.55,g_+d*.72,.030,.030,'haR','5a5650','steel',9,rough=.6,metal=.7); up=np.array([0,1.,0]); H_=g_+d*.70
        for s in(1,-1): P_=[H_,H_+up*s*.17-d*.02,H_+up*s*.30-d*.12,H_+up*s*.34-d*.26]; [p.rod(P_[i],P_[i+1],[.034,.030,.034][i],[.030,.034,.004][i],'haR','5a5650','steel',8,rough=.6,metal=.7) for i in range(3)]
        p.lathe([(.044,-.010),(.056,0),(.044,.010)],g_-d*.60,'haR','5a5650','steel',14,**STEEL)
    return p
def seal(): # she is only looking at you because you are in the way of her fish
    h=.26; f,b=.26,-.34; B=bones(h,1,[0,.30,.34],[0,.52,.50],.09,f,b,[0,.20,-.52])
    C=[([0,.24,-.34],[0,.30,.04],.170,.265,'hips'),([0,.30,.04],[0,.33,.30],.265,.200,'chest'),([0,.36,.34],[0,.50,.46],.165,.120,'neck'),([0,.54,.50],[0,.53,.58],.118,.092,'head'),([0,.50,.60],[0,.485,.66],.062,.046,'head'),([0,.18,-.44],[0,.10,-.72],.130,.055,'tail'),([.03,.09,-.72],[.12,.05,-.92],.046,.014,'tail'),([-.03,.09,-.72],[-.12,.05,-.92],.046,.014,'tail'),
       ([.17,.20,.22],[.26,.10,.20],.058,.046,'fuL'),([.26,.10,.20],[.34,.05,.14],.044,.032,'fmL'),([.34,.05,.14],[.42,.03,.06],.030,.012,'fdL'),([.10,.14,-.34],[.12,.08,-.40],.07,.05,'buL'),([.12,.08,-.40],[.13,.06,-.44],.05,.04,'bmL'),([.13,.06,-.44],[.13,.05,-.48],.04,.03,'bdL')]
    def col(V,N,g): s=np.clip((np.sin(V[:,0]*33+V[:,1]*21)*np.sin(V[:,2]*29+1)*np.sin(V[:,1]*37)-.10)*5,0,1)[:,None]; c=hexc('8e979e')*(1-s*.55)+hexc('4a525a')*s*.55; q=np.clip(-N[:,1]*1.2,0,1)[:,None]; c=c*(1-q)+hexc('d0d4d4')*q; m=np.clip((V[:,2]-.60)*12,0,1)[:,None]; c=c*(1-m*.4)+hexc('c0c4c4')*m*.4; return np.clip(c*g.uniform(.95,1.05,(len(V),1)),0,1)
    def ex(T,g):
        T.blob((0,.512,.700),(.022,.015,.012),'head','14161a','fur',None,8)
        for s in(-1,1): [T.rod((s*.030,.490-.010*k,.680),(s*.150,.488-.030*k,.665),.0030,.001,'head','f0f0ec','bone',4) for k in range(4)]
    return sculpt('seal',B,C,.034,.0120,col,.002,ex,[(.058,.565,.590,.0185,'0c0e12')],8)
if __name__=='__main__':
    B_={'seal':seal}
    for n in sys.argv[1:]:
        p=B_[n]() if n in B_ else who14(n)
        if n not in B_:
            p.S[:]=[q for q in p.S if len(q['K'])]
            if n in('sigrid','tor','lumi'): fcast.snowy(p)
        p.save(n,OUT); print(n,sum(len(q['F']) for q in p.S))
