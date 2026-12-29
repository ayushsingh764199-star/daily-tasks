"""The people of Frost Peaks: Torvald Grimm, Sunniva Holt, Halvard Kold, the echoes, the rime walkers, Eirik, Inga, Bjorne, and the villagers of Snowwatch."""
from bcast import *
def furhat(p,col='8a7a68',top='5a3a30',r=1.,flaps=1): # a round fur hat with ear flaps
    e=p.eye[0]; p.lathe([(.0,.120),(.060,.115),(.092,.085),(.100,.045),(.0,.0)],(0,e[1]+.036,-.014),'head',top,'wool',24,sq=(1.03,1.16)); g=np.random.default_rng(3)
    for k in range(3): p.lathe([(.098*r,-.024),(.122*r,-.010),(.124*r,.012),(.100*r,.026)],(0,e[1]+.038+.018*k,-.014),'head',col,'fur',30,axr(np.array([1.,0,0]),.03*(k-1)),sq=(1.03,1.16),rough=.95)
    if flaps: [p.blob((s*.098,e[1]-.005,-.020),(.020,.062,.050),'head',col,'fur',None,12) for s in(-1,1)]
def furhood(p,col,fur,lay='wool'): 
    p.hood(col,lay,.035); e=p.eye[0]; [p.blob((np.sin(a)*.112,e[1]+.022+np.cos(a)*.128,.052-.030*np.cos(a)),(.026,.026,.026),'head',fur,'fur',None,8) for a in np.linspace(-2.5,2.5,26)]
def mitts(p,c='4a3a30',fur='c8bca8'): 
    for S in 'LR': p.blob(p.j['ha'+S]+un(p.j['ha'+S]-p.j['fa'+S])*.055,(.054,.062,.070),'ha'+S,c,'leather',None,12); bracer(p,S,fur,'fur',.86,1.04,.048)
def boots(p,c='5a4636',fur='b8a890'):
    for S in 'LR': bracer(p,S,c,'leather',.0,.96,.040,'sh'); bracer(p,S,fur,'fur',.0,.16,.055,'sh')
def parka(p,c,fur,y0=.62,trim_=True): # a long quilted coat
    p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>y0+.18)&(V[:,1]<1.42),.036,6,c,'wool',hang=1); p.skirt(1.0,y0-.26,.09,.040,8,.016,.02,.16,None,c,'wool',rows=14,seed=3)
    for S in 'LR': bracer(p,S,c,'wool',.0,.96,.046); bracer(p,S,c,'wool',.10,1.06,.052,'ua')
    p.mantle(1.33,fur,'fur',.05,.040,.034); trim_ and trim(p,.86,.060,fur,.024,lay='fur')
def frosted(p,k=1.,seed=5,top=1.0): # ice in everything
    g=np.random.default_rng(seed); e=p.eye[0]
    for i in range(int(40*k)): a=g.uniform(-2.9,2.9); y=g.uniform(1.18,1.44); R=p.hullr(y)[int((a%6.283)/6.283*72)%72]+.05; o=np.array([np.sin(a),0,np.cos(a)]); q=o*R+[0,y,0]; p.rod(q,q+o*.03+[0,g.uniform(.05,.16),0],.013,.001,'chest','cfeaf6','bone',5,rough=.12)
def trim(p,y,off,col,w=.01,lay='steel',**k): p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(abs(V[:,1]-y)<w*1.6),off,0,col,lay,**k)
def who8(n):
    fist=(.95,1.15)
    if n=='torvald': # the man who blew the horn: thin, frozen lips, a horn longer than himself
        p=Person(muscle=-.3,fat=-.7,old=.72,curl=fist,shape={'nose/nose-scale-vert-incr':.5}); p.face('old_caucasian_male','grey',4,'b8b4ac','short02','c8c4bc',tone=(.78,.84,.92),arms=True); p.beard('d8dce0',.012,.13)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0112,.0085,.008),'head','a8e0ff',glow=.45,rough=1,n=10)
        dress(p,'26364e','wool','202a38','1a1512',tail=.0,belt='3a2a1c'); parka(p,'2c405c','c8ccd0',.70); boots(p,'3a3028','a8a8a4'); [p.blob((s*.070,1.28-.10*k,p.hullr(1.28-.10*k)[0]+.062),(.013,.013,.007),'chest' if k<3 else 'hips','b8904a','steel',None,8,**GOLD) for s in(-1,1) for k in range(5)]
        e=p.eye[0]; furhat(p,'9a9a98','26364e'); frosted(p,1.,4); [p.rod((x,e[1]-.105-.02*(k%2),e[2]+.012),(x*1.2,e[1]-.20-.05*((k*7)%5)/5,e[2]+.004),.008,.001,'head','d8f0fa','bone',5,rough=.1) for k,x in enumerate(np.linspace(-.045,.045,9))]
        g=grip(p); d=un(np.array([0,.06,1.])); P=[g-d*.62+[0,0,0]]; 
        for k in range(1,17): t=k/16; q0=g+d*(-.62+1.95*t)+np.array([0,.55*max(0,t-.62)**1.4*3.2,0]); P.append(q0)
        for k in range(16): w0=.020+.050*(k/15)**1.6; p.rod(P[k],P[k+1]+(P[k+1]-P[k])*.1,w0,w0+.004,'haR','6a4a2c','bark',11); k%4==1 and p.rod(P[k],P[k]+(P[k+1]-P[k])*.35,w0+.008,w0+.008,'haR','b8904a','steel',11,**GOLD)
        v=un(P[-1]-P[-2]); p.lathe([(.062,-.02),(.085,.06),(.125,.13),(.128,.135),(.080,.07),(.05,.0)],P[-1],'haR','b8904a','steel',22,axr(un(np.cross([0,1.,0],v)),float(np.arccos(np.clip(v[1],-1,1)))),**GOLD)
    elif n=='sunniva': # the teacher: very upright, a scarf over her mouth, a white cane, small mittens on a string
        p=Person('female',old=.5,fat=-.6,muscle=-.1,curl=(.8,1.0),shape={**FEM,'nose/nose-scale-vert-incr':.3}); p.face('middleage_caucasian_female','bluegreen',4,'8a8070','rehmanpolanski_hair_bun_brown','a89c88',tone=(.84,.88,.96),lash=1,arms=True)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0108,.0078,.008),'head','c8f0ff',glow=.40,rough=1,n=10)
        dress(p,'3c4450','wool','2c323c','1c1a1a',tail=.0,belt=None); p.skirt(1.03,.02,.13,.034,16,.016,.02,0,None,'3c4450','wool',rows=20,seed=4); p.mantle(1.20,'c8d0d8','wool',.10,.026,.018); p.mantle(1.31,'e4e8ea','fur',.04,.030,.022)
        for S in 'LR': bracer(p,S,'3c4450','wool',.0,.94,.030); bracer(p,S,'e4e8ea','fur',.82,.97,.034)
        e=p.eye[0]; m=p.shell(lambda V,d:(d==RI['head'])&(V[:,1]<e[1]-.030)&(V[:,1]>e[1]-.20),.016,3,'8a3a40','wool',0); [p.lathe([(.088,-.016),(.100,0),(.088,.018)],(0,e[1]-.075-.030*k,-.004),'head','8a3a40' if k%2 else '7a3038','wool',26,axr(np.array([1.,0,0]),.18),sq=(.92,1.16)) for k in range(3)]; ribbon(p,(.06,e[1]-.16,.10),[[0,0,0],[.02,-.18,.05],[.03,-.42,.05],[.02,-.62,.03]],.045*np.ones(26)[:,None],'chest','8a3a40','wool')
        z=p.hullr(1.16)[0]+.05; p.rod((-.10,1.36,.07),(-.075,1.17,z),.004,.004,'chest','c8b080','linen',5); p.rod((.10,1.36,.07),(.075,1.17,z),.004,.004,'chest','c8b080','linen',5); [p.blob((s*.075,1.13,z+.012),(.030,.042,.018),'chest','c03a3a','wool',None,12) or p.blob((s*.075-s*.030,1.14,z+.012),(.012,.020,.012),'chest','c03a3a','wool',None,8) or p.lathe([(.022,-.008),(.028,0),(.022,.008)],(s*.075,1.172,z+.010),'chest','e8e4dc','fur',12) for s in(-1,1)] # a child's mittens
        [p.blob((np.sin(a)*(p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.05),.93,np.cos(a)*(p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.05)),(.028,.034,.028),'hips','b8b0a0','wool',None,10) for a in(-1.3,-1.0,-.7,.8,1.1,1.4)] # bells, wrapped in wool
        g=grip(p); d=un(np.array([0,-.12,1.])); p.rod(g-d*.35,g+d*1.30,.014,.007,'haR','e8e8e4','bone',8); p.blob(g-d*.36,(.024,.024,.024),'haR','b8c0c8','steel',**STEEL)
    elif n=='halvard': # the guide: enormous, rope all over him, an ice axe, a cut end trailing
        p=Person(muscle=1.,fat=.3,old=.45,curl=fist,shape={'torso/torso-scale-horiz-incr':.9,'head/head-square':.6}); p.face('middleage_caucasian_male','grey',7,'6a4a30','short02','7a5636',tone=(.80,.86,.92),arms=True); p.beard('6a4a30',.016,.10)
        dress(p,'4a3a34','wool','2c2a2c','1a1512',tail=.0,belt='3a2a1c'); parka(p,'5a2e28','8a8078',.78); boots(p,'2c2620','7a7068'); mitts(p,'3a2c22','8a8078'); furhood(p,'5a2e28','a89c90'); frosted(p,1.6,9)
        e=p.eye[0]; p.lathe([(.086,-.018),(.098,0),(.086,.018)],(0,e[1]+.004,-.004),'head','2a2018','leather',26,sq=(.90,1.20)); [p.blob(q+[0,0,.022],(.030,.020,.010),'head','c8b898','bone',None,12,3.) for q in p.eye]; [p.blob(q+[0,0,.032],(.024,.0035,.004),'head','a8e8ff',glow=.8,rough=1,n=8) for q in p.eye] # bone goggles with a slit
        [p.lathe([(.235,-.018),(.262,0),(.235,.018)],(0,1.16+.012*k,-.01),'chest','b8a070','linen',30,axr(np.array([0,0,1.]),(.80 if k<4 else -.80))@axr(np.array([1.,0,0]),.05*k),sq=(1.02,.86)) for k in range(7)]
        ribbon(p,(.16,.96,-.16),[[0,0,0],[.05,-.30,-.10],[.10,-.60,-.18],[.14,-.86,-.40]],.017*np.ones(26)[:,None],'hips','b8a070','linen'); [p.rod((.30+.01*k,.10,-.56),(.30+.03*(k-2),.03,-.66),.006,.001,'hips','d8c89a','linen',4) for k in range(5)]
        g=grip(p); d=un(np.array([0,.05,1.])); p.rod(g-d*.55,g+d*.85,.022,.026,'haR','7a5a36','bark',9); c=g+d*.86; [p.rod(c+np.array([0,.075*k,-.018*k*k]),c+np.array([0,.075*(k+1),-.018*(k+1)**2]),.030-.005*k,.025-.005*k,'haR','8a9098','steel',7,**STEEL) for k in range(5)]; p.blob(c+[0,-.12,0],(.008,.09,.060),'haR','8a9098','steel',None,10,4.,**STEEL); p.rod(g-d*.55,g-d*.68,.018,.001,'haR','8a9098','steel',7,**STEEL)
    elif n=='wail': # what is left of a sound: thin, pale, and the mouth is always open
        p=Person('female',old=.2,fat=-.9,muscle=-.8,curl=(.3,.4),shape={**FEM}); p.face('young_caucasian_female','grey',1,'c8dcea','long01','d8e8f4',tone=(.72,.90,1.12),lash=0,arms=True); hairback(p,.07); big_hands(p,1.5)
        dress(p,'a8c0d4','linen','8aa4bc','7a94ac',tail=.0,belt=None); p.skirt(1.03,-.04,.16,.040,9,.030,.75,0,None,'b8d0e2','linen',rows=18,seed=7); rags(p,'c8dcec',30,(.6,1.38),(.3,.9),8,'linen',.20); p.mantle(1.26,'d8e8f4','linen',.14,.018,.012); e=p.eye[0]
        [p.blob(q+[0,-.004,.012],(.018,.021,.010),'head','0a1420',rough=1,n=12) for q in p.eye]; p.blob((0,e[1]-.082,e[2]+.018),(.018,.034,.014),'head','0a1420',rough=1,n=14); [p.blob(q+[0,-.004,.0215],(.0045,.0045,.003),'head','c8f4ff',glow=1.,rough=1,n=8) for q in p.eye]
        for S in 'LR': bracer(p,S,'b8d0e2','linen',.0,.80,.030,noise=.010)
    elif n=='rime': # a man that the mountain grew over
        p=Person(muscle=1.,fat=.9,old=.4,curl=fist,shape={'torso/torso-scale-horiz-incr':1.}); p.face('middleage_caucasian_male','grey',1,'a8c8dc','short01','a8c8dc',tone=(.55,.78,1.0),bald=True,arms=True); g=np.random.default_rng(8)
        for q in p.S:
            if q['skin']: m=q['C'].mean(1,keepdims=True); q['C']=hexc('8ab4cc')*(.45+.8*m)
        dress(p,'3a4a58','wool','2c3a48','202a34',tail=.0,belt='2a2420'); rags(p,'4a5a68',18,(.6,1.3),(.2,.5),5,'wool',.24); e=p.eye[0]
        for k in range(120): a=g.uniform(-3.1,3.1); y=g.uniform(.80,1.46); R=p.hullr(y)[int((a%6.283)/6.283*72)%72]+.02; o=np.array([np.sin(a),0,np.cos(a)]); q=o*R+[0,y,0]; u=1.4 if(y>1.25 and o[2]<.3) else .7; p.rod(q,q+o*.10*u+[0,g.uniform(.02,.20)*u,0],g.uniform(.020,.050),.002,'chest' if y>1.04 else 'hips',['bfe2f2','9accE4'.lower(),'d8f0fa'][k%3],'bone',5,rough=.10)
        for S in 'LR': bracer(p,S,'9ac8e0','bone',.0,.95,.050,rough=.12,noise=.016); bracer(p,S,'9ac8e0','bone',.1,.95,.036,'sh',rough=.12,noise=.012); [p.rod(p.j['ha'+S]+np.array([.012*(k-2),0,0]),p.j['ha'+S]+un(p.j['ha'+S]-p.j['fa'+S])*(.26+.03*(k%2))+np.array([.030*(k-2),0,.02]),.020,.001,'ha'+S,'bfe2f2','bone',6,rough=.1) for k in range(5)]
        for k in range(26): a=g.uniform(-2.9,2.9); o=np.array([np.sin(a),0,np.cos(a)]); abs(a)>.7 and p.rod(o*.075+[0,e[1]+.05,-.01],o*.12+[0,e[1]+g.uniform(.10,.26),-.03],.026,.001,'head','bfe2f2','bone',5,rough=.1)
        [p.blob(q+[0,0,.010],(.014,.010,.008),'head','7ae8ff',glow=1.,rough=1,n=8) for q in p.eye]; [p.rod((x,e[1]-.07,e[2]+.02),(x,e[1]-.17-.05*(k%2),e[2]+.02),.010,.001,'head','d8f0fa','bone',5,rough=.1) for k,x in enumerate(np.linspace(-.05,.05,8))]
    elif n=='eirik': # the ranger: skis on his back, a staff, an old scar
        p=Person(muscle=.4,fat=-.2,old=.62,curl=fist); p.face('old_caucasian_male','bluegreen',6,'c8c4bc','short01','c0bcb4',tone=(1.0,.92,.88)); p.beard('d0ccc4',.010,.08); dress(p,'5a5244','wool','3e3a32','2a221a',tail=.0,belt='4a3422'); parka(p,'5c5648','a89c8a',.86); boots(p); mitts(p,'5a4636','a89c8a'); e=p.eye[0]; furhat(p,'8a7c6a','4a4236')
        for s in(-1,1): p.rod((s*.07,.55,-.24),(s*.16,1.95,-.20),.020,.016,'chest','a87a44','bark',6); p.rod((s*.16,1.95,-.20),(s*.17,2.08,-.14),.016,.008,'chest','a87a44','bark',6)
        g=grip(p); p.rod(g+[0,-.95,.03],g+[0,.62,-.02],.014,.013,'haR','8a6a40','bark',8); p.lathe([(.055,-.006),(.066,0),(.055,.006)],g+[0,-.80,.026],'haR','5a4028','leather',14)
    elif n=='inga': # the medic
        p=Person('female',old=.35,fat=.1,muscle=.2,curl=(.5,.6),shape={**FEM}); p.face('middleage_caucasian_female','bluegreen',2,'b88a4a','ponytail01','c89a58',tone=(1.02,.94,.92),lash=1); hairback(p,.045); dress(p,'8a3a34','wool','4a3a34','2a221a',tail=.0,belt=None); parka(p,'8e3c36','e0d8c8',.74); p.skirt(1.02,.30,.13,.078,7,.008,.02,0,(-1.0,1.0),'e4ddcc','linen',rows=10,seed=2); boots(p,'6a4a34','e0d8c8')
        e=p.eye[0]; furhat(p,'e0d8c8','8e3c36'); [p.blob((.075+.010*np.sin(k*2),e[1]-.12-.045*k,.085-.004*k),(.022,.028,.020),'chest','c89a58','fur',n=8) for k in range(6)]; p.blob((-.21,.92,.02),(.052,.090,.105),'hips','6a4a2e','leather',None,14,5.); p.blob((-.262,.92,.02),(.006,.045,.014),'hips','c03a3a','wool',None,8,5.); p.blob((-.262,.92,.02),(.006,.014,.045),'hips','c03a3a','wool',None,8,5.)
    elif n=='bjorne': # the pass keeper: a door of a man, with a red beard and a crowbar
        p=Person(muscle=.9,fat=.9,old=.42,curl=fist,shape={'torso/torso-scale-horiz-incr':.6}); p.face('middleage_caucasian_male','brown',7,'a84a24','short01','a84a24',tone=(1.08,.94,.86)); p.beard('a84a24',.016,.10); dress(p,'6a5a44','wool','3e3630','2a221a',tail=.0,belt='4a3422'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.80)&(V[:,1]<1.40)&~((abs(V[:,0])<.04)&(V[:,2]>0)),.056,7,'d8ccb0','fur',hang=1); p.skirt(1.0,.56,.08,.045,7,.016,.04,.30,None,'d8ccb0','fur',rows=9,seed=3); boots(p,'5a4636','d8ccb0'); mitts(p,'6a4a30','d8ccb0'); furhat(p,'6a5442','7a3a2a',1.04)
        for S in 'LR': bracer(p,S,'6a5a44','wool',.0,.90,.036)
        g=grip(p); p.rod(g+[0,-.55,-.10],g+[0,.75,.12],.018,.018,'haR','6a6a70','steel',8,**STEEL); [p.lathe([(.040,-.006),(.050,0),(.040,.006)],(.16,.84-.02*k,.18+.01*k),'hips','7a7060','steel',14,axr(np.array([0,1.,0]),.5*k)@axr(np.array([1.,0,0]),1.57),**BRONZE) for k in range(3)]
    else: # villagers: w00 to w07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+290); C=[('4a5a72','3a3a40','c8bca4'),('8a3e3a','4a3a3a','e4dccc'),('6a5a48','40382e','a89c8a'),('3e5a50','30383a','d8d0c0'),('7a4a30','3a3430','8a7c6a'),('4a4a78','34344a','e8e4dc'),('5a5a5e','38383c','b8b0a0'),('6a4458','3e303a','d0c4b0')][k]; old=[.35,.15,.80,.55,.12,.28,.62,.9][k]; race=['caucasian','caucasian','caucasian','asian','caucasian','african','caucasian','caucasian'][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.1,1.),muscle=g.uniform(.0,.7),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.6)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+f'_{race}_'+('female' if w else 'male'); hr=['short01','ponytail01','short01','rehmanpolanski_hair_bun_brown','short01','long01','short01','rehmanpolanski_hair_bun_brown'][k]; hc=['b88a4a','d8b06a','c8c4bc','14100e','8a4a24','18120e','5a4636','d0ccc4'][k]
        p.face(sk,['bluegreen','bluegreen','grey','brown'][k%4],[5,2,6,3,2,3,7,4][k],hc,hr,hc,tone=[(1.02,.92,.90),(1.03,.93,.92),(1.0,.92,.90),(1.0,.92,.84),(1.04,.92,.88),(1.08,.98,.9),(1.,.93,.9),(1.0,.92,.92)][k],lash=w); dress(p,C[0],'wool',C[1],'2a221a',tail=.0,belt=None if w else '4a3422')
        if w: hairback(p,.045); p.skirt(1.03,.14,.11,.030,10,.018,.02,0,None,C[1],'wool',rows=15,seed=k)
        parka(p,C[0],C[2],.90 if not w else .94,k%3!=2); boots(p,'5a4636',C[2])
        if k in(0,3,6): furhat(p,C[2],C[0])
        elif k in(1,5): furhood(p,C[0],C[2])
        elif k==7: e=p.eye[0]; p.lathe([(.0,.10),(.07,.095),(.104,.045),(.108,.0),(.100,-.02),(.0,.0)],(0,e[1]+.052,-.014),'head',C[0],'wool',24,sq=(1.03,1.18)); p.blob((0,e[1]+.17,-.014),(.034,.034,.034),'head',C[2],'fur')
        else: furhat(p,C[2],C[1],1.0,0)
        k%4==1 and [p.lathe([(.078,-.018),(.098,0),(.080,.020)],(0,p.eye[0,1]-.125-.026*j,-.004),'head',C[2],'wool',22,sq=(1.,1.12)) for j in range(2)]
        if k in(0,2,4,6): p.beard(hc,.012,[.05,.13,.07,.04][k//2])
    return p
def snowy(p): # snow on hats and shoulders, and up to the shins
    p.S[:]=[q for q in p.S if len(q['K'])]
    for q in p.S:
        if q['skin'] or q['K'][0,2]>.1 or q['K'][0,1]>.5: continue
        V=q['V']; N=q.get('N'); h=(1-np.clip(V[:,1]/.34,0,1))[:,None]*.42
        C0=q['C']; q['C']=C0*(.60 if C0.mean()>.55 else .74)
        if N is not None and len(N)==len(V): n=np.sin(V[:,0:1]*61)*np.sin(V[:,2:3]*57); h=np.maximum(h,np.clip((N[:,1:2]-.72)*3.2+.35*n,0,1)*.55*(V[:,1:2]>1.2))
        q['C']=np.clip(q['C']*(1-h)+hexc('e4ecf2')*h,0,1)
if __name__=='__main__':
    for n in sys.argv[1:]: p=who8(n); snowy(p); p.save(n,OUT); print(n,'height',p.eye[0].round(3))
