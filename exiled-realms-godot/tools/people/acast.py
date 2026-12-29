"""The people of the Cursed Wasteland: Corvin Ashe, Isaura Penn, Ser Wray, the void fragments, the grave knights, the withered, Sister Elara, Varric, Tessa, and the villagers of Lastlight."""
from fcast import *
def cloakhood(p,col,y=1.28,lay='wool'): p.hood(col,lay,.034); p.mantle(y,col,lay,.12,.036,.026)
def bandage(p,S,bone='fa',col='c8bca4'): [bracer(p,S,col if k%2 else 'b0a48c','linen',.08+.16*k,.26+.16*k,.026+.004*(k%2),bone) for k in range(5)]
def stitches(p,g,n,y0,y1,cols,lay='wool'): # patches from other coats
    for i in range(n): a=g.uniform(-2.4,2.4); y=g.uniform(y0,y1); r=p.hullr(min(y,1.36))[int((a%6.283)/6.283*72)%72]+.052; o=np.array([np.sin(a),0,np.cos(a)]); p.blob(o*r+[0,y,0],(.050+.020*g.random(),.060,.012),'chest' if y>1.04 else 'hips',cols[i%len(cols)],lay,axr(np.array([0,1.,0]),a),10,5.)
def who9(n):
    fist=(.95,1.15)
    if n=='corvin': # the gatekeeper: broad, bent, an iron gate bar in his fists, wax in his ears
        p=Person(muscle=.8,fat=.2,old=.66,curl=fist,shape={'torso/torso-scale-horiz-incr':.7}); p.face('old_caucasian_male','grey',4,'8a8480','short01','9a948e',tone=(.80,.80,.86),arms=True); p.beard('9a948e',.014,.09)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0112,.0085,.008),'head','ffb070',glow=.45,rough=1,n=10)
        dress(p,'2e2a2c','wool','242024','161314',tail=.0,belt='4a3a2c'); cuirass(p,'3c3a3e',y0=1.0,off=.034); [pauldron(p,S,'3e3c42') for S in 'LR']; tassets(p,'38363a',.66)
        for S in 'LR': bracer(p,S,'3a383c','steel',.1,.98,.036,**STEEL); bracer(p,S,'3a383c','steel',.05,.95,.034,'sh',**STEEL)
        p.mantle(1.30,'4a2a28','wool',.16,.034,.024); rags(p,'4a2a28',16,(.8,1.1),(.3,.6),4,'wool',.24); e=p.eye[0]
        [p.blob((s*.086,e[1]-.008,-.006),(.018,.020,.020),'head','e8d8a0','bone',None,10) for s in(-1,1)] # wax in his ears
        [p.lathe([(.040,-.006),(.050,0),(.040,.006)],(-.17,.82-.02*k,.17+.012*k),'hips','8a7a50','steel',14,axr(np.array([0,1.,0]),.6*k)@axr(np.array([1.,0,0]),1.57),**BRONZE) for k in range(4)]; chain(p,(-.13,1.28,.16),(.15,1.05,.17),'chest',.016,.10,'4a4850')
        g=grip(p); d=un(np.array([0,.02,1.])); p.rod(g-d*.95,g+d*1.25,.046,.046,'haR','2e2c30','steel',8,**STEEL); [p.lathe([(.056,-.03),(.066,0),(.056,.03)],g+d*t,'haR','4a464c','steel',10,axr(np.array([1.,0,0]),1.57),**STEEL) for t in(-.92,-.4,.35,.8,1.22)]; [p.rod(g+d*1.2+[0,0,0],g+d*1.2+np.array([s*.0,s*.16,.05]),.026,.004,'haR','2e2c30','steel',6,**STEEL) for s in(-1,1)]
    elif n=='isaura': # she held the door: a travelling coat, a lamp on a staff, one hand that never comes down
        p=Person('female',old=.38,fat=-.4,muscle=-.1,curl=(.8,1.0),shape={**FEM}); p.face('middleage_caucasian_female','brown',5,'4a2c1c','long01','3e2418',tone=(.86,.82,.84),lash=1,arms=True); hairback(p,.06)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0108,.0080,.008),'head','ffc88a',glow=.45,rough=1,n=10)
        dress(p,'7a4a34','wool','3a2a26','241a18',tail=.0,belt='5a3a24'); p.skirt(1.03,.04,.15,.036,14,.018,.03,0,None,'6a3a2c','wool',rows=20,seed=6); p.mantle(1.26,'8a5a3c','wool',.14,.030,.022); p.mantle(1.36,'c8a878','wool',.05,.022,.018); rags(p,'5a3428',10,(.5,.9),(.2,.4),3,'wool',.26)
        for S in 'LR': bracer(p,S,'7a4a34','wool',.0,.94,.030)
        g0=np.random.default_rng(4); [(lambda a,y:p.rod(np.array([np.sin(a)*(p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.05),y,np.cos(a)*(p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.05)]),np.array([np.sin(a)*(p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.06),y-.05,np.cos(a)*(p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.06)]),.015,.015,'hips',['c8b088','d8c8a0','a88a5a'][i%3],'steel',7,**GOLD))(-1.5+.2*i,.93+.02*(i%2)) for i in range(16)] # a coin for everyone she sent
        g=grip(p); p.rod(g+[0,-.95,0],g+[0,.92,0],.016,.014,'haR','4a3020','bark',8); c=g+np.array([0,.92,.0]); p.rod(c,c+np.array([0,.10,.20]),.013,.010,'haR','3a383c','steel',7,**STEEL); c=c+np.array([0,-.08,.20]); p.lathe([(.0,.14),(.05,.12),(.062,.06),(.062,-.05),(.05,-.09),(.0,-.10)],c,'haR','3a383c','steel',12,**STEEL); p.blob(c,(.050,.070,.050),'haR','ffd89a',glow=1.,rough=1,n=10); [p.rod(c+np.array([np.sin(a)*.064,-.07,np.cos(a)*.064]),c+np.array([np.sin(a)*.064,.10,np.cos(a)*.064]),.007,.007,'haR','2a282c','steel',5,**STEEL) for a in np.arange(6)*1.047]
    elif n=='wray': # a knight who said that he was the last one out: beautiful armour, a child's blanket through his belt
        p=Person(muscle=.8,fat=-.1,old=.40,curl=fist,shape={'torso/torso-scale-horiz-incr':.5}); p.face('middleage_caucasian_male','bluegreen',5,'c8b48a','short02','c0aa80',tone=(.84,.84,.90),arms=True); p.beard('b8a27a',.008,.04)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0112,.0080,.008),'head','ffb880',glow=.40,rough=1,n=10)
        dress(p,'2c2e3a','wool','24242c','181618',tail=.0,belt='4a3a2c'); cuirass(p,'5a5c66',y0=.98,off=.036); [pauldron(p,S,'62646e',r=(.12,.085,.13),n=4) for S in 'LR']; tassets(p,'54565e',.62); p.mantle(1.34,'666872','steel',.05,.042,.03,**STEEL)
        for S in 'LR': bracer(p,S,'5e606a','steel',.02,.98,.036,**STEEL); bracer(p,S,'5e606a','steel',.02,.96,.036,'sh',**STEEL); bracer(p,S,'565862','steel',.15,.95,.034,'th',**STEEL); bracer(p,S,'565862','steel',.1,.9,.030,'ua',**STEEL); [p.blob(p.j['sh'+S]+[0,0,.052],(.060,.062,.036),'sh'+S,'666872','steel',None,12,**STEEL)]
        ribbon(p,(-.02,1.34,-.17),[[0,0,0],[0,-.42,-.10],[0,-.86,-.16],[0,-1.18,-.30]],.30*np.linspace(.8,1.15,26)[:,None],'chest','3a4a78','wool'); trim(p,1.16,.056,'c8a24a',.012,**GOLD)
        ribbon(p,(.17,.98,.10),[[0,0,0],[.03,-.16,.03],[.04,-.34,.03],[.03,-.50,.02]],.085*np.ones(26)[:,None],'hips','d8a8a0','wool'); [p.blob((.20,.98-.02-.12*k,.142),(.020,.020,.006),'hips','f0e4d0','wool',None,8) for k in range(4)] # a small pink blanket with ducks on it
        g=grip(p); d=un(np.array([0,.03,1.])); p.rod(g-d*.16,g+d*.12,.018,.018,'haR','3a2a20','leather',8); p.rod(g+d*.12+[-.14,0,0],g+d*.12+[.14,0,0],.016,.016,'haR','c8a24a','steel',7,**GOLD); p.blob(g-d*.19,(.028,.028,.028),'haR','c8a24a','steel',**GOLD); p.blob(g+d*.78,(.010,.042,.66),'haR','868a94','steel',None,14,3.,**STEEL)
    elif n=='voidling': # a piece of the thing that watches: a body made of holes, stones that hang round it, one ring of light
        p=Person(muscle=-.6,fat=-.9,old=.3,curl=(.3,.4)); p.face('young_caucasian_male','grey',1,'14121a','short01','14121a',tone=(.10,.10,.14),bald=True,arms=True); big_hands(p,1.7); g=np.random.default_rng(6)
        for q in p.S:
            if q['skin']: m=q['C'].mean(1,keepdims=True); q['C']=hexc('1a1822')*(.5+1.1*m)
        dress(p,'16141c','linen','121018','0c0b10',tail=.0,belt=None); p.skirt(1.03,.10,.16,.040,9,.040,.9,0,None,'16141c','linen',rows=16,seed=7); rags(p,'1e1a26',34,(.7,1.42),(.4,1.0),8,'linen',.22); e=p.eye[0]
        c=np.array([0,e[1]-.02,e[2]+.020]); p.blob(c-[0,0,.012],(.080,.080,.030),'head','060508',rough=1,n=16); [p.blob(c+[np.sin(a)*.060,np.cos(a)*.060,.012],(.014,.014,.010),'head','ff9a3c',glow=1.,rough=1,n=7) for a in np.arange(18)*.349]
        for k in range(26): a=g.uniform(-3.1,3.1); y=g.uniform(.75,1.75); r=g.uniform(.22,.42); p.blob((np.sin(a)*r,y,np.cos(a)*r-.04),tuple(g.uniform(.018,.055,3)),'chest' if y>1.04 else 'hips','4a464c','bone',axr(un(g.normal(size=3)),g.uniform(0,3)),6,6.,rough=.95)
        for s in(-1,1): [p.rod((s*.03*k,e[1]+.09,-.02),(s*(.05+.09*k),e[1]+.20+.05*k,-.06-.02*k),.020,.002,'head','14121a','bone',6) for k in range(1,4)]
    elif n=='graven': # a grave knight: old plate with a grave's worth of earth in it
        p=Person(muscle=.6,fat=-.5,old=.5,curl=fist,shape={'torso/torso-scale-horiz-incr':.8}); p.face('middleage_caucasian_male','grey',1,'2a2624','short01','2a2624',tone=(.40,.38,.40),bald=True,arms=True); dress(p,'241f1e','wool','1e1a1a','161314',tail=.0,belt='3a2a20'); g=np.random.default_rng(8)
        cuirass(p,'5a5450',y0=1.0,off=.038); [pauldron(p,S,'544e4a',r=(.125,.09,.135),n=4) for S in 'LR']; tassets(p,'4e4844',.58)
        for S in 'LR': bracer(p,S,'544e4a','steel',.02,.98,.040,**STEEL); bracer(p,S,'544e4a','steel',.02,.96,.038,'sh',**STEEL); bracer(p,S,'4e4844','steel',.1,.95,.036,'th',**STEEL)
        e=p.eye[0]; p.lathe([(.0,.150),(.050,.140),(.092,.095),(.108,.03),(.110,-.06),(.104,-.14),(.0,-.14)],(0,e[1]+.02,-.004),'head','5a5450','steel',22,sq=(1.,1.16),**STEEL); p.blob((0,e[1]+.004,.118),(.074,.010,.020),'head','060505',rough=1,n=12); [p.blob((s*.030,e[1]+.004,.128),(.012,.006,.006),'head','ff8a3a',glow=1.,rough=1,n=8) for s in(-1,1)]; p.rod((0,e[1]-.10,.126),(0,e[1]+.13,.118),.010,.006,'head','6a645e','steel',6,**STEEL)
        rags(p,'3a2420',22,(.7,1.2),(.3,.7),5,'wool',.25); [p.blob((np.sin(a)*(p.hullr(y)[int((a%6.283)/6.283*72)%72]+.05),y,np.cos(a)*(p.hullr(y)[int((a%6.283)/6.283*72)%72]+.05)),(.05,.03,.02),'chest','2c2018','bark',None,8) for a,y in[(g.uniform(-3,3),g.uniform(1.1,1.42)) for _ in range(20)]]
        h=grip(p); d=un(np.array([0,.03,1.])); p.rod(h-d*.18,h+d*.14,.018,.018,'haR','2a2018','leather',8); p.rod(h+d*.14+[-.15,0,0],h+d*.14+[.15,0,0],.018,.014,'haR','4a4440','steel',7,**STEEL); p.blob(h+d*.80,(.012,.056,.66),'haR','6a625c','steel',None,14,3.,**STEEL)
    elif n=='withered': # somebody who came back through the door the wrong way
        p=Person(muscle=-.4,fat=-.8,old=.75,curl=(.4,.5)); p.face('old_caucasian_male','grey',2,'8a8480','short02','9a9490',tone=(.62,.58,.60),arms=True); big_hands(p,1.35); dress(p,'5a5048','wool','3e3834','2a2422',tail=.0,belt='3a2c22'); rags(p,'4a4038',30,(.6,1.38),(.2,.6),8,'wool',.22); g=np.random.default_rng(11); e=p.eye[0]
        [p.blob(q+[0,0,.010],(.016,.014,.009),'head','0a080a',rough=1,n=10) for q in p.eye]; [p.blob(q+[0,0,.018],(.005,.005,.004),'head','ffb060',glow=1.,rough=1,n=8) for q in p.eye]
        for k in range(34): a=g.uniform(-2.8,2.8); y=g.uniform(.95,1.44); o=np.array([np.sin(a),0,np.cos(a)]); q=o*(p.hullr(y)[int((a%6.283)/6.283*72)%72]+.02)+[0,y,0]; p.rod(q,q+o*g.uniform(.05,.16)+[0,g.uniform(-.02,.10),0],g.uniform(.012,.028),.001,'chest' if y>1.04 else 'hips',['1a1620','e070a0'][k%5==0],'bone',5,rough=.2)
        p.mantle(1.30,'4a4038','wool',.10,.020,.016)
    elif n=='elara': # the refugee healer, as in the approved picture
        p=Person('female',old=.42,fat=-.1,muscle=.1,curl=(.5,.6),shape={**FEM}); p.face('middleage_caucasian_female','brown',4,'2a1c16','rehmanpolanski_hair_bun_brown','241812',tone=(1.0,.92,.90),lash=1); dress(p,'5c5854','wool','3a3634','2a2220',tail=.0,belt='5a3c28'); p.skirt(1.03,.06,.15,.034,12,.018,.05,0,None,'3e3a3a','wool',rows=18,seed=3); p.skirt(1.03,.34,.13,.060,10,.014,.05,0,(-1.1,1.1),'c8bca4','linen',rows=12,seed=2)
        for S in 'LR': bracer(p,S,'d0c4ac','linen',.0,.70,.024); bracer(p,S,'5a4030','leather',.62,.96,.026)
        p.mantle(1.20,'6a6662','wool',.20,.040,.028); p.mantle(1.32,'74706c','wool',.08,.034,.026); p.hood('6a6662','wool',.040); boots(p,'4a3626','6a5a48')
        p.blob((-.20,.90,.06),(.058,.085,.10),'hips','6a4a2e','leather',None,14,5.); [p.rod((-.13+.0*k,1.34-.10*k,.11+.01*k),(-.17,1.24-.10*k,.13),.010,.010,'chest','5a3c28','leather',6) for k in range(3)]; [p.rod((-.24+.02*k,.99,.10),(-.25+.03*k,1.10+.02*(k%2),.13),.006,.012,'hips',['5a7a3a','7a8a4a','a03a30'][k%3],'fur',5) for k in range(6)]; [p.lathe([(.0,.05),(.016,.045),(.020,0),(.018,-.04),(.0,-.045)],(.17-.045*k,.93,.17+.012*k),'hips',['8a3a30','4a6a78','a88a4a'][k],'steel',10,rough=.2) for k in range(3)]
    elif n=='varric': # the ward keeper: a short square man, half mason and half clockmaker
        p=Person(muscle=.7,fat=.6,old=.58,curl=fist,shape={'torso/torso-scale-horiz-incr':.5}); p.face('old_african_male','brown',3,'a8a29a','short01','a8a29a',tone=(1.05,.96,.9)); p.beard('b0aaa2',.012,.06); dress(p,'5a4a3a','wool','38302a','2a211a',tail=.0,belt='6a4a30'); p.skirt(1.0,.40,.09,.060,6,.012,.03,0,(-1.1,1.1),'6a4a30','leather',rows=10,seed=3); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.86)&(V[:,1]<1.36)&(V[:,2]>.02),.034,4,'6a4a30','leather',hang=1)
        for S in 'LR': bracer(p,S,'d0c4ac','linen',.0,.55,.022); bracer(p,S,'4a3424','leather',.50,.98,.030); 
        boots(p,'3a2c20','6a5a48'); e=p.eye[0]; p.lathe([(.086,-.012),(.100,0),(.086,.012)],(0,e[1]+.052,-.006),'head','4a3424','leather',24,sq=(.92,1.20)); [p.lathe([(.020,-.012),(.026,0),(.020,.012)],(s*.034,e[1]+.056,.108),'head','b8904a','steel',14,axr(np.array([1.,0,0]),1.4),**GOLD) or p.blob((s*.034,e[1]+.056,.112),(.018,.018,.006),'head','8ac8d8','steel',None,10,rough=.05) for s in(-1,1)]
        g=grip(p); p.rod(g+[0,-.16,-.02],g+[0,.24,.03],.016,.014,'haR','7a5a36','bark',8); p.blob(g+[0,.25,.03],(.032,.036,.080),'haR','6a6a70','steel',None,12,5.,**STEEL); [p.rod((-.16+.05*k,.92,.18),(-.16+.05*k,1.03+.02*(k%2),.20),.010,.008,'hips',['8a8078','b8904a'][k%2],'steel',6,**STEEL) for k in range(5)]
    elif n=='tessa': # the memory archivist: ink on her fingers, and paper wherever paper can go
        p=Person('female',old=.22,fat=.0,muscle=-.2,curl=(.5,.6),shape={**FEM}); p.face('young_asian_female','brown',3,'14100e','rehmanpolanski_hair_bun_brown','14100e',tone=(1.0,.92,.86),lash=1); dress(p,'4a5a5a','wool','34383a','2a2220',tail=.0,belt='5a3c28'); p.skirt(1.03,.12,.13,.032,12,.016,.02,0,None,'4a4a44','wool',rows=16,seed=5); p.mantle(1.30,'c8a24a','wool',.12,.030,.022)
        for S in 'LR': bracer(p,S,'d8ccb4','linen',.0,.80,.026); p.blob(p.j['ha'+S]+un(p.j['ha'+S]-p.j['fa'+S])*.09,(.030,.030,.034),'ha'+S,'1a1c2a','linen',None,8)
        boots(p,'5a4030','7a6a54'); e=p.eye[0]; [p.lathe([(.020,-.002),(.024,0),(.020,.002)],(s*.032,e[1],e[2]+.026),'head','b8904a','steel',14,axr(np.array([1.,0,0]),1.57),**GOLD) for s in(-1,1)]; [p.rod((.02*k-.03,e[1]+.12+.01*k,-.09),(.05*k-.08,e[1]+.22,-.10),.004,.003,'head',['e8dcc0','8a6a3a'][k%2],'bone',5) for k in range(4)]
        g=np.random.default_rng(3); [p.blob((np.sin(a)*(p.hullr(.98)[int((a%6.283)/6.283*72)%72]+.055),.93+.03*g.random(),np.cos(a)*(p.hullr(.98)[int((a%6.283)/6.283*72)%72]+.055)),(.040,.055,.006),'hips',['e8dcc0','d8c8a0'][k%2],'linen',axr(np.array([0,1.,0]),a)@axr(np.array([0,0,1.]),g.uniform(-.4,.4)),8,6.) for k,a in enumerate(np.linspace(-1.5,1.5,12))]; h=grip(p,'L'); p.blob(h+[0,.05,.03],(.10,.13,.022),'haL','6a3a2c','leather',None,10,6.); p.blob(h+[0,.05,.03],(.094,.124,.026),'haL','e8dcc0','linen',None,10,6.)
    else: # villagers: x00 to x07, from seven other places
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+390); C=[('5a4a3e','38322e','7a5a3a'),('6a4a4a','423838','c8b498'),('4a5048','343834','8a7a5a'),('7a6248','44382e','5a6a70'),('4a4654','302e38','a88a5a'),('805a3a','4a3a30','d0c0a0'),('54524e','38363a','8a4a3a'),('5a6a68','3a4242','b8a888')][k]; old=[.40,.18,.85,.62,.15,.33,.66,.92][k]; race=['caucasian','african','caucasian','asian','african','caucasian','asian','caucasian'][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.6,.3),muscle=g.uniform(-.1,.5),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.6)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+f'_{race}_'+('female' if w else 'male'); hr=['short02','long01','short01','rehmanpolanski_hair_bun_brown','short01','ponytail01','short01','long01'][k]; hc=['6a4a2e','18120e','c0bab0','2a221c','18120e','a8683a','6a6460','d0ccc4'][k]
        p.face(sk,['bluegreen','brown','grey','brown'][k%4],[4,2,5,3,2,3,6,4][k],hc,hr,hc,tone=[(1.0,.92,.88),(1.05,.96,.9),(.98,.92,.90),(1.0,.92,.84),(1.05,.96,.9),(1.03,.92,.88),(1.,.92,.84),(1.0,.92,.92)][k],lash=w); dress(p,C[0],'wool',C[1],'2a221c',tail=.0,belt=None if w else '4a3422')
        if w: hairback(p,.045); p.skirt(1.03,.12,.11,.030,10,.018,.05,0,None,C[1],'wool',rows=15,seed=k)
        p.mantle(1.24+.03*(k%3),C[2],'wool',.14,.034,.026); stitches(p,g,9,.75,1.30,[C[2],'8a7a62','6a5a5a','a08a68']); boots(p,'4a3a2e','6a5a4a')
        for S in 'LR': bracer(p,S,C[0],'wool',.0,.92,.028)
        if k in(0,4,7): p.hood(C[2],'wool',.036)
        elif k in(2,6): furhat(p,C[2],C[1],.98,0)
        elif k==3: e=p.eye[0]; p.lathe([(.0,.11),(.07,.10),(.106,.045),(.110,.0),(.100,-.03),(.0,.0)],(0,e[1]+.046,-.014),'head',C[2],'linen',24,sq=(1.03,1.18))
        k%3==1 and bandage(p,'L'); k in(0,2,6) and p.beard(hc,.012,[.05,.12,0,.05][k//2])
    return p
def ashen(p): # dust on the shoulders, ash up to the knees
    p.S[:]=[q for q in p.S if len(q['K'])]
    for q in p.S:
        if q['skin'] or q['K'][0,2]>.1 or q['K'][0,1]>.5: continue
        V=q['V']; N=q.get('N'); h=(1-np.clip(V[:,1]/.42,0,1))[:,None]*.46
        if N is not None and len(N)==len(V): n=np.sin(V[:,0:1]*61)*np.sin(V[:,2:3]*57); h=np.maximum(h,np.clip((N[:,1:2]-.70)*2.6+.4*n,0,1)*.30*(V[:,1:2]>1.1))
        c=q['C']; m=c.mean(1,keepdims=True); c=(c*.70+m*.30)*(.70 if c.mean()>.45 else .84); q['C']=np.clip(c*(1-h)+hexc('77716e')*h,0,1)
if __name__=='__main__':
    for n in sys.argv[1:]: p=who9(n); ashen(p); p.save(n,OUT); print(n,'height',p.eye[0].round(3))
