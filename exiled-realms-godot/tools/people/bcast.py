"""The people of Blackwater Swamp: the Puppeteer, Lorcan Pike, Delphine Arrow, Hobb Carrow, the marionettes, the drowned, Mirela, Halen, Edda, and the townspeople."""
from dcast import *
def wood_(p,col='a07a50',face=(96,128,168.)): # turned out of wood, painted once
    for q in p.S:
        if q['skin']: m=q['C'].mean(1,keepdims=True); q['C']=hexc(col)*(.6+.6*m)*(.9+.2*np.sin(q['V'][:,1:2]*140+3*np.sin(q['V'][:,0:1]*30)))
    A=p.atlas.astype(np.float32); m=A[...,:3].mean(2,keepdims=True); A[...,:3]=np.clip(np.array(face)*(.55+.50*m/128),0,255); p.atlas=A.astype(np.uint8)
def joints_(p,c='6a4a2a',r=1.): 
    for S in 'LR': [p.blob(p.j[b+S],np.array(s)*r,b+S,c,'bark',None,12) for b,s in(('fa',(.050,.050,.050)),('ha',(.036,.036,.036)),('sh',(.070,.068,.070)),('ft',(.050,.050,.050)))]
def big_hands(p,k=1.8,col=None): # long, patient fingers
    for q in p.S:
        if not q['skin'] or not len(q['V']): continue
        for S,s in(('L',1),('R',-1)):
            j=p.j['ha'+S]; d=un(j-p.j['fa'+S]); V=q['V']; t=(V-j)@d; m=(t>-.02)&(np.linalg.norm(V-j,axis=1)<.30); a=np.clip((t[m]+.02)/.07,0,1)[:,None]; o=V[m]-j; al=(o@d)[:,None]*d; q['V'][m]=j+al*(1+(k-1)*a)+(o-al)*(1+(k*.52-.52)*a)
def reedhat(p,r=.30,h=.12,col='b8a468',y=.075,tilt=.05):
    e=p.eye[0]; T_=axr(np.array([1.,0,0]),tilt); g=np.random.default_rng(3); p.lathe([(.0,h+.02),(.07,h),(.100,.045),(.112,.012),(r*.7,-.012),(r,-.045),(r*.98,-.053),(r*.7,-.026),(.108,.0),(.092,.02),(.0,.05)],(0,e[1]+y,-.012),'head',col,'linen',36,T_,sq=(1.,1.08),rough=.95); p.lathe([(.104,.012),(.114,.024),(.106,.040)],(0,e[1]+y,-.012),'head','4a3a28','leather',28,T_,sq=(1.,1.08))
def who7(n):
    fist=(.95,1.15)
    if n=='puppeteer':
        p=Person(muscle=-.6,fat=-.9,old=.7,curl=(.25,.35),shape={'torso/torso-scale-horiz-incr':.25}); p.face('old_caucasian_male','grey',1,'14120f',None,tone=(.78,.72,.72),bald=True,arms=True)
        behead(p); big_hands(p,1.95)
        for q in p.S:
            if q['skin']: m=q['C'].mean(1,keepdims=True); q['C']=hexc('8e8088')*(.45+.75*m)
        dress(p,'121012','linen','0e0c0e','0c0a0a',tail=.0,belt=None); p.blob((0,p.eye[0,1]-.13,-.03),(.036,.09,.036),'head','171316','linen',None,10)
        p.skirt(1.03,-.10,.15,.050,9,.030,.60,.0,None,'141014','wool',bone=.8,rows=18,seed=3); p.skirt(1.03,.10,.18,.075,7,.030,.55,.36,None,'1c1618','wool',bone=.8,rows=16,seed=5)
        for k,(c,rg) in enumerate((('17131a',.10),('241b18',.16),('120f12',.12))): p.mantle(1.30-.13*k,c,'wool',rg,.050+.022*k,.030)
        p.cloak(.0,2.4,'151115','wool',.62,seed=23,flare=.30); [ribbon(p,(np.sin(a)*(.33-.20*(y-1.02)),y,np.cos(a)*(.27-.18*(y-1.02))),[[0,0,0],[np.sin(a)*.05,-L*.35,np.cos(a)*.05],[np.sin(a)*.05+g0.normal(0,.03),-L*.7,np.cos(a)*.05],[g0.normal(0,.05),-L,0]],g0.uniform(.03,.07)*np.linspace(1,.3,26)[:,None],'chest' if y>1.05 else 'hips',['58451f','3e301e','1c1618','4a3a22'][k%4],'linen',rough=.9) for g0 in[np.random.default_rng(13)] for k in range(46) for a,y,L in[(g0.uniform(-3.14,3.14),g0.uniform(.95,1.36),g0.uniform(.35,.95))]]; rags(p,'1b1618',30,(.7,1.35),(.4,.9),17,'wool',.33)
        for S in 'LR': # wide sleeves that hang in strips, gold thread at the hem, rings
            s=1 if S=='L' else -1; bracer(p,S,'1a1518','wool',.05,1.02,.050,'ua',noise=.010); bracer(p,S,'171317','wool',.0,.80,.055,noise=.012); a=p.j['fa'+S]; b=p.j['ha'+S]; g=np.random.default_rng(31)
            for i in range(26): t=i/25; q=a+(b-a)*(t*.9); L=g.uniform(.25,.75)*(1.2-.5*t); ribbon(p,q+[0,-.03,g.uniform(-.05,.05)],[[0,0,0],[g.normal(0,.02),-L*.4,0],[g.normal(0,.04),-L*.8,g.normal(0,.03)],[g.normal(0,.05),-L,0]],.030*np.linspace(1,.25,26)[:,None],'fa'+S,['17131a','44351e','1f1818','30261a'][i%4],'linen',rough=.9)
            bracer(p,S,'8a6a34','steel',.76,.80,.060,**BRONZE); d=un(b-a); [p.lathe([(.013,-.004),(.0155,0),(.013,.004)],b+d*(.135+.02*k)+np.array([0,0,.030*(k-1)]),'ha'+S,'a88040','steel',10,axr(np.array([0,0,1.]),1.57*0),**GOLD) for k in range(3)]
        e=p.eye[0]; c=np.array([0,e[1]+.005,.012]); g=np.random.default_rng(9) # the face itself, an egg of cracked porcelain, is put on by Actor
        for k in range(44): a=1.0+(k/43)*4.28; r0=.105; a0=c+np.array([np.sin(a)*r0,.10-.03*(k%2),np.cos(a)*r0*1.1-.02]); o=np.array([np.sin(a),0,np.cos(a)]); L=g.uniform(.45,.95); ribbon(p,a0,[[0,0,0],list(o*.05+[0,-.10,0]),list(o*.06+[g.normal(0,.01),-L*.6,0]),list(o*.05+[g.normal(0,.03),-L,g.normal(0,.03)])],.026*np.linspace(1,.2,26)[:,None],'head',['17131a','0f0c10','221a1c'][k%3],'wool',rough=.85)
        p.hood('141014','wool',.045)
        h=c+np.array([0,.10,-.16]) # the wheel of thorns behind his head
        for r_,t_ in((.20,.012),(.285,.016)): [p.rod(h+np.array([np.sin(a)*r_,np.cos(a)*r_,0]),h+np.array([np.sin(a+.225)*r_,np.cos(a+.225)*r_,0]),t_,t_,'head','3a2c22','steel',6,**BRONZE) for a in np.arange(28)*.2244]
        for k in range(18): a=k/18*6.283; o=np.array([np.sin(a),np.cos(a),0]); p.rod(h+o*.19,h+o*.29,.009,.009,'head','3a2c22','steel',5,**BRONZE); p.rod(h+o*.285,h+o*(.40 if k%2 else .35),.013,.001,'head','4a382a','steel',6,**BRONZE)
        for S in 'LR': # two cross-bars hang from his belt
            s=1 if S=='L' else -1; q=np.array([s*.20,.92,.10]); p.rod(q+[-.07,0,0],q+[.07,0,0],.010,.010,'hips','5a4028','bark',6); p.rod(q+[0,0,-.09],q+[0,0,.09],.010,.010,'hips','5a4028','bark',6)
    elif n=='pike': # the prompter: thin, bent from thirty years in a box; the book chained to him; a speaking trumpet
        p=Person(muscle=-.5,fat=-.8,old=.6,curl=fist,shape={'nose/nose-scale-vert-incr':.5,'mouth/mouth-scale-horiz-incr':.6}); p.face('middleage_caucasian_male','bluegreen',4,'6a6258','short01','7a7268',tone=(.80,.80,.76),arms=True)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0115,.0085,.008),'head','bfe8c8',glow=.38,rough=1,n=10)
        dress(p,'2c3430','wool','20241f','1a1512',tail=.40,belt='3a2a1c'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.70)&(V[:,1]<1.40)&~((abs(V[:,0])<.04)&(V[:,2]>0)),.030,5,'39443c','wool',hang=1); p.mantle(1.32,'4a3a34','wool',.05,.020,.012); p.skirt(1.0,.30,.07,.024,7,.014,.20,.30,None,'39443c','wool',rows=12,seed=2)
        for S in 'LR': bracer(p,S,'39443c','wool',.05,.90,.032); bracer(p,S,'c8bfa8','linen',.84,1.0,.034)
        e=p.eye[0]; z=p.hullr(1.12)[0]+.10; p.blob((0,1.08,z),(.125,.155,.042),'chest','5a2c24','leather',None,14,6.); p.blob((0,1.08,z+.012),(.116,.146,.040),'chest','d8ccb0','linen',None,12,6.); chain(p,(-.12,1.34,.09),(-.10,1.20,z),'chest',.007,.03,'6a6258'); chain(p,(.12,1.34,.09),(.10,1.20,z),'chest',.007,.03,'6a6258')
        g_=np.random.default_rng(4); [p.blob((np.sin(a)*(p.hullr(y)[int((a%6.283)/6.283*72)%72]+.05),y,np.cos(a)*(p.hullr(y)[int((a%6.283)/6.283*72)%72]+.05)),(.035,.05,.004),'hips' if y<.98 else 'chest','d0c4a4','linen',axr(np.array([0,1.,0]),a)@axr(np.array([0,0,1.]),g_.uniform(-.6,.6)),6,6.) for a,y in zip(g_.uniform(.7,5.6,26),g_.uniform(.62,1.28,26))]
        g=grip(p); d=un(np.array([0,.10,.99])); p.rod(g-d*.55,g+d*.35,.017,.024,'haR','a88040','steel',9,**GOLD); prof=[(.024,0),(.034,.10),(.055,.20),(.10,.28),(.165,.33),(.160,.335),(.095,.285),(.050,.205),(.028,.10)]; T_=axr(np.array([1.,0,0]),1.47); p.lathe(prof,g+d*.34,'haR','a88040','steel',20,T_,**GOLD)
    elif n=='delphine': # the understudy: another woman's costume and another woman's face
        p=Person('female',old=.25,fat=-.4,muscle=-.1,curl=(.6,.8),shape={**FEM}); p.face('young_caucasian_female','green',1,'5a2c1c','ponytail01','6a3420',tone=(.96,.92,.92),lash=1,arms=True); hairback(p,.05)
        dress(p,'6a2430','linen','4a1820','201416',tail=.0,belt=None); p.skirt(1.04,.03,.24,.060,13,.026,.12,0,None,'7a2834','linen',rows=20,seed=4); p.skirt(1.04,.30,.24,.074,11,.026,.16,.60,None,'9a7a3c','linen',rows=16,seed=6); p.mantle(1.24,'c8b48a','linen',.04,.022,.014); [trim(p,y,.036,'b8904a',.009,**GOLD) for y in(1.03,1.10)]
        for k in range(26): a=k/26*6.283; o=np.array([np.sin(a),0,np.cos(a)]); p.blob(np.array([0,p.j['head'][1]-.005,-.005])+o*.135+[0,.012*(-1)**k,0],(.032,.020,.064),'chest','c8c0b0','linen',axr(np.array([0,1.,0]),a),8,3.) # a ruff
        for S in 'LR': bracer(p,S,'7a2834','linen',.05,.80,.040); bracer(p,S,'c8b48a','linen',.72,.96,.046)
        e=p.eye[0]; m=p.shell(lambda V,d:(d==RI['head'])&(V[:,2]>e[2]-.055)&(V[:,1]>e[1]-.100)&(V[:,1]<e[1]+.070),.012,2,'e8dccc','bone',0,rough=.35); [p.blob(q+[0,-.001,.018],(.016,.0075,.006),'head','0c0a0c','bone',None,12) for q in p.eye]; [p.blob(q+[0,.024,.016],(.017,.0022,.004),'head','5a2c1c','bone',None,8) for q in p.eye]; p.blob((0,e[1]-.076,e[2]+.026),(.016,.0065,.006),'head','a02c34','bone',None,10); [p.blob((s*.042,e[1]-.040,e[2]+.008),(.014,.011,.005),'head','c87a78','bone',None,8) for s in(-1,1)]; [p.rod((s*.074,e[1]+.0,e[2]-.03),(s*.090,e[1]+.02,-.07),.004,.004,'head','7a2834','linen',5) for s in(-1,1)]
        p.lathe([(.088,-.010),(.098,0),(.088,.010)],(0,e[1]+.075,-.012),'head','b8904a','steel',26,sq=(1.,1.14),**GOLD); [p.rod((np.sin(a)*.094,e[1]+.08,np.cos(a)*.107-.012),(np.sin(a)*.10,e[1]+.08+.05*(1+.6*(abs(a)<.3)),np.cos(a)*.113-.012),.007,.001,'head','b8904a','steel',5,**GOLD) for a in np.linspace(-1.3,1.3,9)]
        sword(p,grip(p),'haR',.92,.026,'b8b4ac','a88040',rust=.05)
    elif n=='hobb': # the stage-door keeper: enormous, drowned, and still holding the key
        p=Person(muscle=.8,fat=.9,old=.65,curl=fist,shape={'torso/torso-scale-horiz-incr':.7,'head/head-square':.7}); p.face('old_caucasian_male','grey',7,'8a8478','short02','8a8478',tone=(.72,.80,.78),arms=True); p.beard('7a7468',.012,.09)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0112,.0082,.008),'head','ffd890',glow=.35,rough=1,n=10)
        dress(p,'2a3038','wool','23272c','17130f',tail=.0,belt='3a2a1c'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.62)&(V[:,1]<1.42)&~((abs(V[:,0])<.03)&(V[:,2]>0)),.040,6,'2f3a44','wool',hang=1); p.skirt(1.0,.24,.09,.034,7,.018,.12,.30,None,'2f3a44','wool',rows=14,seed=3); p.mantle(1.27,'3a4650','wool',.03,.030,.016)
        for S in 'LR': bracer(p,S,'2f3a44','wool',.05,.95,.042); bracer(p,S,'8a6a34','steel',.86,.93,.047,**BRONZE); p.blob(p.j['ua'+S]+[0,.05,0],(.10,.035,.085),'ua'+S,'8a6a34','steel',None,14,**BRONZE)
        for k in range(5): [p.blob((s*.075,1.30-.11*k,p.hullr(1.30-.11*k)[0]+.055),(.012,.012,.007),'chest' if k<3 else 'hips','a88040','steel',None,8,**GOLD) for s in(-1,1)]
        e=p.eye[0]; p.lathe([(.0,.115),(.095,.110),(.100,.10),(.096,.04),(.102,.03),(.102,.012),(.0,.012)],(0,e[1]+.040,-.012),'head','2f3a44','wool',26,sq=(1.02,1.16)); p.blob((0,e[1]+.050,.112),(.075,.007,.045),'head','15120f','leather',None,12); p.blob((0,e[1]+.095,.105),(.022,.026,.008),'head','a88040','steel',**GOLD)
        g_=np.random.default_rng(6); [ribbon(p,(np.sin(a)*(p.hullr(y)[int((a%6.283)/6.283*72)%72]+.06),y,np.cos(a)*(p.hullr(y)[int((a%6.283)/6.283*72)%72]+.06)),[[0,0,0],[0,-.1,.02],[g_.normal(0,.03),-.25,.02],[g_.normal(0,.04),-.42,0]],.016*np.linspace(1,.2,26)[:,None],'chest' if y>1 else 'hips',['4a5a38','3a4a30'][int(a*9)%2],'fur',rough=.6) for a,y in zip(g_.uniform(0,6.28,22),g_.uniform(.85,1.38,22))]
        g=grip(p); d=un(np.array([0,-.20,.98])); p.rod(g-d*.55,g+d*.95,.026,.026,'haR','6a5a40','steel',10,**BRONZE); [p.lathe([(.055,-.012),(.070,0),(.055,.012)],g-d*.62+np.array([x,0,0]),'haR','6a5a40','steel',18,axr(np.array([0,0,1.]),1.57),**BRONZE) for x in(-.07,.07)]; up=np.array([0,-1.,-.2]); [p.rod(g+d*t,g+d*t+un(up)*L,.022,.022,'haR','6a5a40','steel',7,**BRONZE) for t,L in((.92,.24),(.80,.16),(.68,.24))] # the key, as long as a man
    elif n=='marion': # a marionette
        w=0; p=Person(muscle=-.2,fat=-.8,old=.2,curl=(.3,.4),shape={'head/head-round':.6}); p.face('young_caucasian_male','grey',1,'3a2a1a','short02','4a2c1a',tone=(1.,1.,1.),bald=False,arms=True); wood_(p); dress(p,'8a3a34','linen','3a4a5a','4a3020',tail=.0,belt=None)
        for q in p.S: 
            if q['skin']: continue
        joints_(p); p.skirt(1.02,.66,.07,.030,8,.016,.35,0,None,'5a6a4a','linen',rows=9,seed=5); rags(p,'7a5a34',16,(.7,1.3),(.15,.4),6,'linen',.18); p.mantle(1.30,'c8b890','linen',.06,.020,.012)
        for S in 'LR': bracer(p,S,'8a3a34','linen',.0,.45,.026,noise=.006); bracer(p,S,'3a4a5a','linen',.10,.55,.030,'sh',noise=.006)
        e=p.eye[0]; [p.blob(q+[0,0,.010],(.0135,.0135,.008),'head','f0ece0',rough=.3,n=10) for q in p.eye]; [p.blob(q+[0,0,.0165],(.006,.006,.003),'head','120e0c',rough=.3,n=8) for q in p.eye]; [p.blob((s*.046,e[1]-.042,e[2]+.006),(.015,.015,.005),'head','b03c34','bone',None,10) for s in(-1,1)]; [p.rod((s*.024,e[1]-.066,e[2]+.024),(s*.020,e[1]-.118,e[2]+.010),.0022,.0022,'head','1c120c','bone',4) for s in(-1,1)]; [p.blob((x,e[1]-.075+abs(x)*.30,e[2]+.030-abs(x)*.3),(.006,.003,.004),'head','7a1c1c','bone',n=6) for x in np.linspace(-.022,.022,7)]
        for S in 'LR': p.rod(p.j['ha'+S],p.j['ha'+S]+[0,1.5,0],.0022,.0022,'ha'+S,'e8dcc0','linen',4); 
        p.rod((0,e[1]+.10,-.02),(0,e[1]+1.2,-.02),.0022,.0022,'head','e8dcc0','linen',4)
        g=grip(p); d=un(np.array([0,.0,1.])); p.rod(g-d*.25,g+d*.75,.020,.028,'haR','7a5630','bark',8); p.blob(g+d*.80,(.05,.05,.10),'haR','8a6236','bark',None,10)
    elif n=='drowner': # one of the audience
        p=Person('female',old=.3,fat=-.6,muscle=-.4,curl=(.5,.6),shape={**FEM}); p.face('young_caucasian_female','grey',1,'1a2420','long01','20302a',tone=(.62,.78,.76),lash=0,arms=True); hairback(p,.06)
        dress(p,'4a6464','linen','2c3c3c','1a2222',tail=.0,belt=None); p.skirt(1.03,-.02,.13,.034,10,.024,.45,0,None,'52706e','linen',rows=18,seed=7); rags(p,'3a5048',24,(.6,1.35),(.2,.7),8,'linen',.19); p.mantle(1.28,'6a8480','linen',.10,.018,.012)
        for q in p.eye: p.blob(q+[0,0,.0085],(.012,.009,.008),'head','c8fff0',glow=.7,rough=1,n=8)
        for S in 'LR': bracer(p,S,'52706e','linen',.0,.85,.030,noise=.008)
        g_=np.random.default_rng(3); e=p.eye[0]; [ribbon(p,(np.sin(a)*.085,e[1]+.07,np.cos(a)*.095-.01),[[0,0,0],[np.sin(a)*.03,-.08,np.cos(a)*.03],[np.sin(a)*.03,-.26,np.cos(a)*.03],[np.sin(a)*.04,-.46,np.cos(a)*.02]],.013*np.linspace(1,.2,26)[:,None],'head','1c2a24','fur',rough=.35) for a in g_.uniform(-1.2,1.2,12)]
    elif n=='mirela': # the ferry guide: a long pole and a hat like a roof
        p=Person('female',old=.80,fat=-.2,muscle=.4,curl=fist,shape={**FEM,'nose/nose-hump-incr':.5}); p.face('old_caucasian_female','bluegreen',5,'8a8a86','ponytail01','9a9a94',tone=(.96,.90,.86),lash=1); hairback(p,.045); dress(p,'5a4a38','wool','3e3a30','2a221a',tail=.0,belt='3a2a1c'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.66)&(V[:,1]<1.40)&~((abs(V[:,0])<.04)&(V[:,2]>0)),.028,5,'6a5238','leather',hang=1,rough=.65); p.skirt(1.0,.40,.08,.028,8,.014,.05,.24,None,'6a5238','leather',rows=12,seed=2,rough=.65); p.mantle(1.27,'4a5a4c','wool',.04,.018,.012); reedhat(p,.34,.13)
        for S in 'LR': bracer(p,S,'6a5238','leather',.05,.85,.032); bracer(p,S,'2c2620','leather',.0,.95,.034,'sh')
        e=p.eye[0]; [p.blob((.0+.012*np.sin(k*2),e[1]-.06-.045*k,-.125-.006*k),(.022,.028,.020),'chest' if k>2 else 'head','a8a8a0','fur',n=8) for k in range(9)]; [p.lathe([(.055,-.012),(.070,0),(.055,.012)],(-.12+.02*k,1.05,-.17-.014*k),'chest','c8b080','linen',16,axr(np.array([1.,0,0]),1.57)) for k in range(3)]; g=grip(p); p.rod(g+[0,-.95,.03],g+[0,1.35,-.04],.017,.015,'haR','7a6040','bark',8)
    elif n=='halen': # the herbalist
        p=Person(muscle=-.2,fat=-.5,old=.45,curl=(.5,.7),shape={'nose/nose-scale-vert-incr':.4}); p.face('middleage_caucasian_male','brown',5,'5a3a24','short03','6a4428',tone=(1.0,.94,.90)); p.beard('6a4428',.008,.07); dress(p,'8a8a6a','linen','4a4a38','2e241a',tail=.40,belt='4a3422'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.60)&(V[:,1]<1.34)&(V[:,2]>-.02),.026,5,'5a6a48','linen',hang=1); p.skirt(1.0,.42,.07,.026,7,.012,.04,0,(-1.2,1.2),'5a6a48','linen',rows=9,seed=2); p.mantle(1.30,'7a5a40','wool',.04,.016,.012)
        e=p.eye[0]; p.lathe([(.0,.10),(.07,.095),(.104,.05),(.108,.015),(.0,.0)],(0,e[1]+.048,-.014),'head','5a6a48','wool',24,axr(np.array([0,0,1.]),.12),sq=(1.04,1.16)); 
        for q in p.eye: [p.rod(q+np.array([np.sin(a)*.021,np.cos(a)*.019,.022]),q+np.array([np.sin(a+.7)*.021,np.cos(a+.7)*.019,.022]),.0018,.0018,'head','a88040','steel',4,**GOLD) for a in np.arange(9)*.698]
        for S in 'LR': bracer(p,S,'8a8a6a','linen',.0,.62,.030)
        g_=np.random.default_rng(2); [p.blob((np.sin(a)*(p.hullr(.98)[int((a%6.283)/6.283*72)%72]+.065),.90,np.cos(a)*(p.hullr(.98)[int((a%6.283)/6.283*72)%72]+.065)),(.040,.052,.034),'hips','6a4a2e','leather',None,10,3.) for a in(-1.2,-.7,.9,1.4)]; [p.rod((.10+.012*k,1.28,.13),(.12+.016*k,1.10-.02*(k%2),.17),.005,.010,'chest',['5a7a3a','8a9a4a','a87a9a'][k%3],'leather',5) for k in range(6)]
    elif n=='edda': # the old stagehand: rope, hammer, chalk behind the ear
        p=Person('female',old=.78,fat=.8,muscle=.6,curl=fist,shape={**FEM}); p.face('old_african_female','brown',6,'c0bab0','short01','c8c2b8',tone=(1.05,.98,.92),lash=1); dress(p,'6a5a5a','wool','3a3a44','2a2018',tail=.42,belt='5a3c22'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.86)&(V[:,1]<1.36),.024,5,'3e4a5a','wool',hang=1); p.skirt(1.0,.55,.05,.026,7,.012,.03,0,(-1.1,1.1),'6a4a30','leather',rows=8,seed=2)
        e=p.eye[0]; p.lathe([(.088,-.024),(.102,0),(.090,.026)],(0,e[1]+.055,-.014),'head','a8402e','linen',24,sq=(1.02,1.18)); p.blob((0,e[1]+.09,-.03),(.082,.05,.092),'head','a8402e','linen'); p.rod((.082,e[1]+.02,.03),(.088,e[1]+.03,-.05),.006,.006,'head','e8e0d0','linen',6)
        for S in 'LR': bracer(p,S,'6a5a5a','wool',.0,.55,.032); bracer(p,S,'4a3826','leather',.62,.96,.028)
        [p.lathe([(.115,-.013),(.133,0),(.115,.013)],(-.02,1.14+.004*k,-.02),'chest','c8b080','linen',26,axr(np.array([0,0,1.]),.85)@axr(np.array([1.,0,0]),.12*k),sq=(1.65,1.35)) for k in range(4)]; g=grip(p); p.rod(g+[0,-.05,-.18],g+[0,-.05,.26],.014,.014,'haR','7a5630','bark',7); p.blob(g+[0,-.05,.27],(.026,.060,.026),'haR','5a5a5e','steel',None,10,4.,**STEEL)
    else: # townspeople: b00 to b07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+190); C=[('5a5a44','3a3a30','8a6a44'),('6a4a4a','42302e','a8a080'),('4a5a5c','30383a','9a8a5c'),('7a6a48','4a4030','5a7a78'),('6a5238','40342a','7a8a5a'),('4a5a4a','303a30','b87a4a'),('5a4a5a','3a303a','a89a6a'),('5c6a6c','3a4648','8a4a3a')][k]; old=[.4,.12,.78,.5,.1,.25,.6,.88][k]; C=['%02x%02x%02x'%tuple(int(int(c[i:i+2],16)*(.74 if j==2 else .9)) for i in(0,2,4)) for j,c in enumerate(C)]; race=['caucasian','caucasian','caucasian','african','asian','caucasian','african','caucasian'][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.3,.8),muscle=g.uniform(.0,.7),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.6)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+f'_{race}_'+('female' if w else 'male'); hr=['short02','ponytail01','short01','bob01','short02','long01','short03','rehmanpolanski_hair_bun_brown'][k]; hc=['4a3420','8a5a30','b0aaa0','18120e','14100e','a87a44','3a3430','c8c2ba'][k]
        p.face(sk,['brown','bluegreen','green','brownlight'][k%4],[5,2,6,3,2,3,7,4][k],hc,hr,hc,tone=[(.98,.92,.88),(1.,.94,.92),(.94,.90,.86),(1.1,1.0,.92),(1.,.90,.80),(1.,.94,.90),(1.05,.97,.9),(.96,.92,.90)][k],lash=w); dress(p,C[0],'wool',C[1],'2a221a',tail=.0 if w else .42,belt=None if w else '4a3422')
        if w: hairback(p,.04); p.skirt(1.03,.16,.10,.024,9,.018,.05,0,None,C[0],'wool',rows=15,seed=k); p.skirt(1.02,.45,.07,.034,6,.010,.03,0,(-1.0,1.0),C[2],'linen',rows=9,seed=k+3); p.mantle(1.25 if k!=5 else 1.30,C[2],'wool',.06,.016,.012)
        else: p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.80)&(V[:,1]<1.38)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.026,5,C[2] if k in(2,4) else C[1],'leather' if k in(0,4) else 'wool',hang=1,rough=.75); k in(0,6) and p.mantle(1.28,C[2],'wool',.05,.016,.012)
        for S in 'LR': bracer(p,S,C[0],'wool',.05,.94 if w else .66,.028); not w and bracer(p,S,'2c2620','leather',.0,.95,.030,'sh')
        if k in(0,3,6): reedhat(p,.24+.03*(k%2),.10,['a89458','b8a468','9a8850'][k//3],.070,.04)
        elif k in(1,7): e=p.eye[0]; p.lathe([(.086,-.022),(.100,0),(.086,.022)],(0,e[1]+.056,-.014),'head',C[2],'linen',24,sq=(1.02,1.2))
        elif k==2: e=p.eye[0]; p.lathe([(.0,.09),(.07,.085),(.102,.04),(.106,.012),(.0,.0)],(0,e[1]+.050,-.014),'head',C[1],'wool',22,sq=(1.03,1.16))
        if k in(0,2,6): p.beard(hc,.010,[.05,0,.11,0,0,0,.04][k])
    return p
def damp(p,n): # wet to the knees
    p.S[:]=[q for q in p.S if len(q['K'])]
    for q in p.S:
        if q['skin'] or q['K'][0,2]>.1 or q['K'][0,1]>.5: continue
        h=np.clip(q['V'][:,1]/.55,0,1)[:,None]; q['C']=np.clip(q['C']*(.50+.50*h)*.92+hexc('2a2c1a')*.10*(1-h),0,1)
if __name__=='__main__':
    for n in sys.argv[1:]: p=who7(n); n!='puppeteer' and damp(p,n); p.save(n,OUT); print(n,'height',p.eye[0].round(3))
