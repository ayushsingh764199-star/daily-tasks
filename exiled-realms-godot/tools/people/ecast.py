"""The people of the Lava Caldera: the Bellkeeper, the three who stand before him, the ember sentries, Brann, Sena, Korr, and the townspeople."""
from vcast import *
RUST=dict(rough=.72,metal=.75); IRON=dict(rough=.5,metal=.95)
def big_hammer(p,L,head,col='4a3d36',shaft='3a2f29',cr='8a7a62'):
    g=grip(p); d=un(np.array([0,-.28,.96])); s_=np.array([1.,0,0]); a=g-d*.42; b=g+d*L; p.rod(a,b,.019,.021,'haR',shaft,'steel',10,**RUST); [p.lathe([(.026,-.012),(.030,0),(.026,.012)],a+(b-a)*t,'haR','2c2522','steel',12,axr(s_,np.arctan2(d[2],d[1])),**RUST) for t in(.03,.2,.35,.62,.8,.95)]
    c=b+d*head[1]*.4; Rm=np.stack([s_,d,np.cross(s_,d)],1); p.blob(c,np.array(head)*.5,'haR',col,'steel',Rm,22,9.,**RUST)
    for q in(-1,1): p.blob(c+Rm[:,1]*q*head[1]*.43,np.array([head[0]*.535,head[1]*.045,head[2]*.535]),'haR','2e2724','steel',Rm,18,9.,**RUST); 
    for q in(-1,1): # an old sign, cut in both faces
        o=c+Rm[:,0]*q*head[0]*.505; [p.blob(o+Rm[:,1]*y,np.array(r),'haR',cr,'steel',Rm,10,6.,rough=.6,metal=.8) for y,r in((0,(.006,head[1]*.30,.012)),(head[1]*.09,(.006,.012,head[2]*.22)))]
    return c
def who4(n):
    fist=(.95,1.15)
    if n=='bellkeeper': # an iron bell where a head was; rusted plate, chains, a torn red cloth, a square hammer
        p=Person(muscle=1.,fat=.35,old=.3,curl=fist,shape={'torso/torso-scale-horiz-incr':.8}); p.face('old_caucasian_male','grey',1,'2a2624','short01','2a2624',tone=(.30,.27,.26),bald=True)
        for q in p.S:
            if q['skin']: q['C']=q['C']*.18
        dress(p,'2a2422','linen','1c1816','191412',tail=.0,belt=None); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.92)&(V[:,1]<p.j['head'][1]+.02),.030,6,'2b2523','mail',hang=1,**RUST)
        c='57453a'; cuirass(p,'3a312d',off=.046,**RUST); tassets(p,c,.62,**RUST)
        for S in 'LR':
            q=1 if S=='L' else -1; a_=p.j['ua'+S]
            for i in range(4): p.blob(a_+[q*(.020+.018*i),.030-.066*i,0],np.array((.150,.088,.158))*(1-.07*i),'ua'+S if i else 'chest',[c,'4c3c33','5d4a3d','483a32'][i],'steel',axr(np.array([0,0,1.]),-q*(.30+.25*i)),20,2.6,**RUST)
            bracer(p,S,'3a302c','steel',.02,.98,.040,**RUST); bracer(p,S,c,'steel',.12,.30,.062,**RUST); bracer(p,S,c,'steel',.62,.98,.060,**RUST); bracer(p,S,'463831','steel',-.02,.96,.048,'sh',**RUST); bracer(p,S,c,'steel',.05,.40,.062,'sh',**RUST); bracer(p,S,c,'steel',.55,.95,.056,'th',**RUST); p.blob(p.j['sh'+S]+[0,.0,.060],(.080,.088,.055),'sh'+S,'5d4a3d','steel',**RUST); p.blob(p.j['ft'+S]+[0,-.03,.075],(.075,.055,.155),'ft'+S,'443730','steel',**RUST)
            m=p.V[:NV][p.dom[:NV]==RI['ha'+S]].mean(0); p.blob(m+[q*.012,.045,0],(.052,.060,.062),'ha'+S,'4c3e35','steel',**RUST)
        p.skirt(1.02,.12,.12,.052,9,.024,.42,.30,None,'2d2320','linen',rows=18,seed=5); p.skirt(1.02,.30,.10,.066,7,.020,.5,.0,(-.55,.55),'4a1f1d','linen',rows=16,seed=6); rags(p,'5a2320',18,(.75,1.02),(.35,.8),31,'linen',.22); rags(p,'2a211e',30,(.55,1.0),(.3,.75),32,'linen',.23); p.cloak(.22,1.5,'2c211e','linen',.55,seed=33,flare=.14); 
        for i in range(3): x=-.02+.10*i; ribbon(p,np.array([.17+.02*i,1.44-.01*i,.02]),[[0,0,0],[-.05,-.02,.16],[-.09-.02*i,-.30,.20],[-.08+.03*i,-.62,.19]],.045*np.ones((26,1)),'chest',['6e2a26','5a2320','7a302a'][i],'linen',rough=.95) # the red cloth over his left shoulder
        [chain(p,a,b,bn,.012,sg,'4a413b') for a,b,bn,sg in(((-.22,1.40,.15),(.24,1.42,.13),'chest',.13),((-.24,1.42,.12),(.22,1.36,.16),'chest',.20),((-.21,1.02,.13),(.21,1.02,.13),'hips',.10),((.12,1.0,.17),(.16,.45,.22),'hips',.02),((-.13,1.0,.17),(-.10,.55,.24),'hips',.02),((.24,1.38,-.10),(-.24,1.38,-.10),'chest',.18))]
        p.lathe([(.035,-.006),(.040,0),(.030,.010),(.0,.012)],(0,1.035,p.hullr(1.03)[0]+.060),'hips','7a6448','steel',18,axr(np.array([1.,0,0]),1.57),**IRON)
        e=p.eye[0]; k=1.55; o=np.array([0,e[1]-.135,.045]); B=lambda pr:[(r*k,y*k) for r,y in pr] # the bell
        p.lathe(B([(.188,-.012),(.196,-.002),(.192,.012),(.172,.036),(.150,.075),(.132,.125),(.121,.180),(.112,.225),(.098,.252),(.070,.268),(.030,.274),(.0,.275)]),o,'head','54463c','steel',44,**RUST); p.lathe(B([(.0,.235),(.060,.232),(.092,.215),(.104,.17),(.118,.11),(.140,.055),(.165,.018),(.186,-.010)]),o,'head','171110','steel',40,**RUST)
        [p.lathe(B([(r+.001,y-.005),(r+.007,y),(r+.001,y+.005)]),o,'head','6b5745','steel',44,**RUST) for r,y in((.1725,.036),(.166,.046),(.1225,.172),(.1135,.218))]
        for w in range(6): a=w/6*6.283; q_=np.array([np.sin(a),0,np.cos(a)]); [p.blob(o+q_*k*(np.interp(y,[.075,.125,.18],[.150,.132,.121])+.002)+[0,y*k,0],r,'head','857257','steel',axr(np.array([0,1.,0]),a),10,5.,**RUST) for y,r in((.115,(.010,.058,.006)),(.132,(.030,.010,.006)))]
        chain(p,o+[0,.23*k,0],o+[0,.02,0],'head',.010,0,'3c332d'); p.blob(o+[0,-.005,.01],(.042,.046,.042),'head','4a3e36','steel',**RUST); [p.blob(o+[x,.055,.045],(.016,.011,.010),'head','ffb060',glow=.55,rough=1,n=10) for x in(-.062,.062)] # two coals, far in
        yk=o[1]+.275*k+.045; p.blob((0,yk,.045),(.30,.034,.040),'head','3b2d25','bark',None,18,8.); [p.blob((x,yk+.01,.045),(.048,.062,.056),'head','4c3f37','steel',None,14,8.,**RUST) for x in(-.27,0,.27)]
        for x in(-.27,.27): [chain(p,(x+dx,yk-.05,.045+dz),(x*1.02+dx*2,yk-L_,.05+dz),'head',.011,.0,'463c35') for dx,dz,L_ in((-.02,.02,.42),(.025,-.01,.30),(0,-.03,.55))]
        big_hammer(p,.86,(.30,.36,.30))
    elif n=='hask': # the foreman, with a tally book and a pick
        p=Person(muscle=.9,fat=.5,old=.55,curl=fist,shape={'head/head-square':.7,'mouth/mouth-angles-down':.6,'nose/nose-scale-horiz-incr':.4}); p.face('middleage_caucasian_male','brown',7,'3a3634','short04','5a5450',tone=(.80,.76,.74)); p.beard('5c5550',.012,.05)
        for q in p.eye: p.blob(q+[0,0,.008],(.0125,.0095,.0085),'head','ffa050',glow=.42,rough=1,n=10)
        dress(p,'4a4038','linen','2e2925','1c1714',tail=.40,belt='2c2019'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.80)&(V[:,1]<p.j['head'][1]-.05),.024,5,'4a3424','leather',hang=1,rough=.75); trim(p,1.02,.046,'2a1c14',.020,rough=.6); 
        for S in 'LR': bracer(p,S,'4a4038','linen',.0,.55,.022); bracer(p,S,'33251c','leather',.52,.98,.034); bracer(p,S,'2c211a','leather',.10,.95,.036,'sh'); pauldron(p,S,'4a3a30','leather',r=(.115,.065,.12),n=2,metal=0,rough=.8)
        e=p.eye[0]; p.lathe([(.0,.108),(.045,.104),(.085,.080),(.100,.040),(.104,.0),(.112,-.008),(.110,-.016),(.098,-.006)],(0,e[1]+.055,-.012),'head','4f4138','steel',26,sq=(1.02,1.22),**RUST); p.lathe([(.028,-.02),(.034,.0),(.030,.022),(.0,.024)],(0,e[1]+.085,.118),'head','6a5846','steel',14,axr(np.array([1.,0,0]),1.57),**RUST); p.blob((0,e[1]+.085,.143),(.020,.020,.008),'head','ffc070',glow=.6,rough=1) # his lamp still burns
        p.blob((-.20,1.0,.08),(.022,.075,.055),'hips','5c2e22','leather',None,12,8.); p.blob((-.212,1.0,.08),(.014,.069,.050),'hips','d6c8a4','linen',None,12,8.); rags(p,'332a24',10,(.75,.95),(.2,.5),8); chain(p,(-.14,1.36,.13),(.15,1.10,.16),'chest',.008,.05,'7a6a50')
        g=grip(p); d=un(np.array([0,-.28,.96])); p.rod(g-d*.34,g+d*.78,.017,.019,'haR','4a3626','bark',10); h_=g+d*.74; u=np.cross(d,[1.,0,0]); pr=None
        for t in np.linspace(-1,1,11): q=h_+u*t*.36-d*.13*t*t; pr is not None and p.rod(pr,q,.034*(1-.86*abs(t))+.004,.034*(1-.86*abs(t))+.004,'haR','5a5250','steel',8,**RUST); pr=q
        p.blob(h_,(.034,.040,.044),'haR','443b37','steel',None,12,5.,**RUST)
    elif n=='wenna': # the canary: thin, sooty, a yellow shawl that used to be bright
        p=Person('female',old=.12,fat=-.8,muscle=-.4,curl=(.3,.3),shape={**FEM,'*cheek/cheek-inner-incr':.6,'*cheek/cheek-bones-incr':.6,'mouth/mouth-scale-vert-incr':.4}); p.face('young_caucasian_female','blue',3,'3a2a1a','bob01','6a4c2c',tone=(.74,.74,.76),lash=1,arms=True); hairback(p,.05); lips(p,'7a5a58',.4)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0112,.0082,.008),'head','ffe0a0',glow=.42,rough=1,n=10)
        dress(p,'4a463e','linen','3a3630','1f1a16',tail=.0,belt=None); p.skirt(1.03,.10,.12,.022,11,.022,.22,0,None,'4c473f','linen',rows=18,seed=4); p.skirt(1.03,.34,.12,.034,9,.020,.4,0,None,'5c564a','linen',rows=14,seed=5); trim(p,1.02,.06,'8a6a24',.026,rough=.9); p.mantle(1.20,'b08a2c','wool',.12,.030,.012); rags(p,'b08a2c',14,(1.1,1.28),(.2,.55),6,'linen',.13); rags(p,'3a352f',20,(.4,.95),(.3,.7),7,'linen',.2)
        for S in 'LR': bracer(p,S,'4a463e','linen',.05,.60,.026,noise=.004); bracer(p,S,'9a7a2a','linen',.86,1.02,.030)
        chain(p,(-.07,1.42,.09),(.07,1.42,.09),'chest',.0045,.16,'a88f50'); p.lathe([(.0,.0),(.010,.004),(.012,.03),(.007,.045),(.0,.046)],(0,1.23,p.hullr(1.24)[0]+.045),'chest','c9a84c','steel',12,**GOLD) # a tin whistle
        g=grip(p); p.rod(g+[0,-.62,.03],g+[0,1.02,-.02],.013,.012,'haR','3d2e22','bark',9); c=g+[0,.96,.075]; [p.lathe([(r,-.004),(r+.004,0),(r,.004)],c+[0,y,0],'haR','8a7440','steel',18,rough=.5,metal=.9) for r,y in((.085,-.16),(.085,0),(.055,.055))]; p.lathe([(.086,-.17),(.088,-.16),(.0,-.158)],c,'haR','6a5832','steel',18,rough=.5,metal=.9)
        for i in range(10): a=i/10*6.283; q=np.array([np.sin(a)*.086,0,np.cos(a)*.086]); p.rod(c+q-[0,.16,0],c+q,.0028,.0028,'haR','8a7440','steel',5,rough=.5,metal=.9); p.rod(c+q,c+q*.62+[0,.055,0],.0028,.0028,'haR','8a7440','steel',5,rough=.5,metal=.9); p.rod(c+q*.62+[0,.055,0],c+[0,.10,0],.0028,.0028,'haR','8a7440','steel',5,rough=.5,metal=.9)
        p.blob(c-[0,.075,0],(.032,.036,.036),'haR','ffd060',glow=.75,rough=1,n=14) # a little light sits in the cage
    elif n in('dorn','sentry'):
        d_=n=='dorn'; p=Person(muscle=.75 if d_ else .4,old=.5 if d_ else .3,curl=fist,shape={'head/head-square':.6,'mouth/mouth-angles-down':.5}); p.face('middleage_caucasian_male','grey',5,'3a3634','short02','4a4644',tone=(.74,.72,.72) if d_ else (.32,.28,.27)); d_ and p.beard('4c4846',.008)
        c,c2=('4a4648','2e2b2e') if d_ else ('3c3431','241e1c'); st=dict(rough=.48,metal=.95) if d_ else RUST; cl='7a2a22' if d_ else '4a2a22'
        dress(p,'2e2a28','linen','25211f','191412',tail=.0,belt=None); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.02),.018,5,c2,'mail',hang=1,**st); cuirass(p,c,off=.036,**st); tassets(p,c,.72,**st); p.skirt(1.0,.42,.09,.040,6,.014,.18 if d_ else .45,.36,None,cl,'wool',bone=.9,seed=12); trim(p,1.03,.044,'3a2a20',.012,rough=.7)
        for S in 'LR': pauldron(p,S,c,r=(.122,.082,.128),n=3 if d_ else 2,**st); bracer(p,S,c,'steel',.08,.97,.036,**st); bracer(p,S,c,'steel',.03,.93,.038,'sh',**st); p.blob(p.j['sh'+S]+[0,0,.05],(.060,.066,.044),'sh'+S,c,'steel',**st)
        e=p.eye[0]; k=dict(sq=(1.0,1.16)); p.lathe([(.0,.120),(.040,.117),(.082,.092),(.102,.045),(.106,-.01),(.104,-.05),(.108,-.058),(.099,-.058),(.095,.0)],(0,e[1]+.035,-.010),'head',c,'steel',28,**k,**st); p.lathe([(.107,-.012),(.158,-.030),(.160,-.036),(.105,-.022)],(0,e[1]+.052,-.006),'head',c,'steel',28,**k,**st); p.blob((0,e[1]+.135,-.02),(.008,.030,.115),'head',c,'steel',None,12,3.,**st)
        if d_: # a captain's sash, a cloak, and the wheel pin on his belt
            p.cloak(.16,1.8,'5a2420','wool',.22,seed=15,flare=.18); [trim(p,y,.03,'9a7a40',.006,**GOLD) for y in(1.10,1.26)]; chain(p,(-.15,1.0,.15),(.0,.98,.18),'hips',.009,.06,'6a5a44'); p.lathe([(.034,-.007),(.041,0),(.034,.007),(.027,0),(.034,-.007)],(.0,.90,.20),'hips','8a7448','steel',18,axr(np.array([1.,0,0]),1.57),**GOLD); [p.blob((x,1.33,p.hullr(1.32)[0]+.045),(.010,.014,.005),'chest','b89a55','steel',n=8,**GOLD) for x in(.05,.075,.10)]
            for q in p.eye: p.blob(q+[0,0,.007],(.0120,.009,.008),'head','ffb070',glow=.38,rough=1,n=10)
            sword(p,grip(p),'haR',1.18,.056,'8d9299','8a7040',big=1.2)
        else:
            for q in p.eye: p.blob(q+[0,0,.009],(.016,.012,.010),'head','ff8a30',glow=.8,rough=1,n=10)
            g=np.random.default_rng(3) # embers in the cracks of the plate
            for i in range(26): a=g.uniform(-1.2,1.2) if i<18 else g.uniform(2.2,4.0); y=g.uniform(1.04,1.36); r=p.hullr(min(y,1.32))[int((a%6.283)/6.283*72)%72]+.037; p.blob((np.sin(a)*r,y,np.cos(a)*r),(g.uniform(.003,.006),g.uniform(.012,.034),.005),'chest','ff6a1c','steel',axr(np.array([0,1.,0]),a)@axr(np.array([0,0,1.]),g.uniform(-1,1)),8,glow=.75,rough=1)
            rags(p,'2a1e1a',12,(.7,1.0),(.2,.5),5); sword(p,grip(p),'haR',.92,.048,'5a4a42','3a2e28',rust=.7)
    elif n=='brann':
        p=Person(muscle=1.,fat=.45,old=.5,curl=(.7,.9),shape={'torso/torso-scale-horiz-incr':.4,'head/head-square':.4}); p.face('middleage_caucasian_male','darkbrown',8,'171311','short03','1b1614',tone=(.90,.80,.74),arms=False); p.beard('1c1715',.016,.14); dress(p,'6a5e4e','linen','332c26','1e1713',tail=.42,belt='2c1e15')
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.86)&(V[:,1]<1.36)&(V[:,2]>-.03)&(abs(V[:,0])<.17),.028,6,'5a3a24','leather',hang=1,rough=.72); p.skirt(1.0,.42,.05,.034,3,.006,.02,0,(-1.0,1.0),'5a3a24','leather',rows=9,seed=2)
        for q in(-1,1): a=np.array([q*.12,1.02,-.13]); b=np.array([-q*.11,1.42,-.09]); m=(a+b)/2+[0,0,-.075]; pr=a; [(p.rod(pr,(1-t)**2*a+2*t*(1-t)*m+t*t*b,.014,.014,'chest','3a2518','leather',6),) and None for t in()]; T_=np.linspace(0,1,9); P_=[(1-t)**2*a+2*t*(1-t)*m+t*t*b for t in T_]; [p.rod(u,v_,.014,.014,'chest','3a2518','leather',6) for u,v_ in zip(P_[:-1],P_[1:])]
        for S in 'LR': bracer(p,S,'4a2f1e','leather',.25,.98,.032); [bracer(p,S,'2a1a12','leather',t,t+.06,.037) for t in(.35,.75)]; p.blob(p.V[:NV][p.dom[:NV]==RI['ha'+S]].mean(0)+[0,.035,0],(.050,.056,.054),'ha'+S,'3e281a','leather'); p.blob(p.j['ft'+S]+[0,-.05,.10],(.056,.040,.075),'ft'+S,'5a5654','steel',rough=.5,metal=.9)
        g=grip(p); d=un(np.array([0,-.2,.98])); p.rod(g-d*.12,g+d*.30,.014,.013,'haR','5a4028','bark',8); p.blob(g+d*.30,(.030,.036,.070),'haR','5e6064','steel',np.stack([[1,0,0],d,np.cross([1,0,0],d)],1),14,7.,rough=.45,metal=.95)
    elif n=='sena':
        p=Person('female',old=.22,fat=.05,curl=(.45,.5),shape={**FEM,'*cheek/cheek-bones-incr':.4,'mouth/mouth-angles-up':.4}); p.face('young_caucasian_female','brown',4,'5a2a18','ponytail01','8a3c1e',tone=(.98,.88,.82),lash=1); hairback(p,.05); dress(p,'a89478','linen','4a3a30','2c2019',tail=.0,belt=None); p.skirt(1.03,.20,.08,.020,8,.014,.03,0,None,'5a4438','wool',rows=14,seed=3); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.99)&(V[:,1]<1.30),.022,5,'6a4028','leather',hang=1,rough=.7); trim(p,1.02,.05,'3a2418',.018); p.mantle(1.30,'8f4a2a','wool',.03,.014,.010); p.lathe([(.077,.0),(.083,.014),(.077,.028)],(0,p.eye[0,1]+.055,-.012),'head','c98a3a','linen',20,sq=(1.18,1.42))
        for S in 'LR': bracer(p,S,'6a4028','leather',.45,.97,.028)
        for i in range(8): a=-1.5+i*.43; r=p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.050; c=np.array([np.sin(a)*r,.93,np.cos(a)*r]); p.blob(c,(.028,.034,.022),'hips',['c9b48a','a83c28','6a7a70','d6a040'][i%4],'linen',n=10); p.rod(c+[0,.03,0],c+[0,.07,0],.006,.004,'hips','3a2418','leather',5) # little bags of salt and stone
    elif n=='korr':
        p=Person(muscle=.3,fat=-.4,old=.2,curl=(.5,.7),shape={'nose/nose-hump-incr':.5}); p.face('young_african_male' if os.path.exists(DIR+'textures/skin_young_african_male.png') else 'young_caucasian_male','darkbrown',4,'14100e','short02','14100e',tone=(.72,.58,.48)); p.beard('17120f',.005); dress(p,'5a5248','linen','38322c','231b16',tail=.30,belt='3a2718'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.92)&(V[:,1]<1.38),.020,5,'4a4038','leather',hang=1,rough=.75); p.hood('5e4a38','wool',.02) if 0 else p.mantle(1.24,'6a4a34','wool',.08,.020,.014); p.cloak(.55,1.3,'5a4030','wool',.12,seed=6)
        for S in 'LR': bracer(p,S,'3a2a20','leather',.35,.97,.028); bracer(p,S,'2e2119','leather',.05,.92,.032,'sh')
        chain(p,(-.17,1.40,.05),(.17,1.0,.10),'chest',.010,.05,'5c564e'); p.rod((.18,1.02,-.02),(.20,.62,-.03),.012,.012,'hips','b89a60','bark',6) # his ruler
    else: # townspeople: e00 to e07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+80); C=[('6a5a4a','3a302a','8a5a34'),('8a5a44','4a342c','c9a860'),('5a5a5c','2e2c2e','8f4a2a'),('6e6a5a','42382e','a83c28'),('7a4c34','3a2a22','6a6a60'),('5c5048','33292a','d0a050'),('4c4a44','2a2624','7a5a3a'),('7c6c5c','4e4036','5a3a30')][k]; old=[.35,.1,.75,.5,.1,.15,.55,.85][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.3,.7),muscle=g.uniform(.1,.7),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.5)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+'_caucasian_'+('female' if w else 'male'); hr=['short02','ponytail01','short01','bob01','short04','long01','short03','rehmanpolanski_hair_bun_brown'][k]; hc=['2a201a','8a5a30','a09a92','4a2c1c','6a4a28','1c1614','5a544e','cac5be'][k]
        p.face(sk,['brown','grey','blue','darkbrown'][k%4],[5,2,6,3,2,3,7,4][k],hc,hr,hc,tone=[(.94,.84,.78),(1,.92,.88),(.94,.88,.85),(.97,.86,.79),(.95,.86,.80),(.84,.70,.60),(.92,.82,.76),(.96,.90,.86)][k],lash=w); dress(p,C[0],'linen',C[1],'241b16',tail=.0 if w else .45,belt=None if w else '33241a')
        if w: hairback(p,.04); p.skirt(1.03,.10,.08,.020,8,.014,.02,0,None,C[1],'wool',rows=14,seed=k); p.skirt(1.02,.36,.05,.034,3,.008,.02,0,(-.9,.9),'c9bca4' if k!=5 else C[2],'linen',rows=9,seed=k+1); trim(p,1.02,.045,C[2],.016,rough=.85); k in(3,7) and p.mantle(1.27,C[2],'wool',.05,.016,.010)
        else: p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.84)&(V[:,1]<1.34)&(V[:,2]>-.04 if k!=2 else V[:,2]>-9),.024,5,C[2] if k!=0 else '4a3222','leather',hang=1,rough=.75)
        for S in 'LR': bracer(p,S,C[1] if not w else C[0],'leather' if not w else 'linen',.45,.96,.028)
        if k in(0,4): p.lathe([(.0,.095),(.05,.090),(.09,.062),(.103,.02),(.105,.0),(.120,-.006),(.098,-.004)],(0,p.eye[0,1]+.062,-.012),'head',C[1],'leather',22,sq=(1.02,1.2))
        if k==5: p.lathe([(.077,.0),(.084,.016),(.077,.032)],(0,p.eye[0,1]+.055,-.012),'head',C[2],'linen',20,sq=(1.18,1.42))
        if k in(2,6): p.beard(hc,.012,.05)
        if k==0: p.beard(hc,.007)
    return p
def soot(p,n):
    p.S[:]=[q for q in p.S if len(q['K'])]
    """Everything here is dusted with ash, darkest at the hem."""
    g=np.random.default_rng(len(n)*7+ord(n[-1])); P_=g.uniform(2,9,(5,3)); f=g.uniform(0,6,5)
    for q in p.S:
        if q['skin'] or q['K'][0,2]>.1 or q['K'][0,1]>.5: continue
        m_=q['C'].mean(1,keepdims=True); q['C']=m_+(q['C']-m_)*(.60 if n!='wenna' else .78); V=q['V']; s_=sum(np.sin(V@P_[i]*1.7+f[i]) for i in range(5))/5; h=np.clip(V[:,1]/.8,0,1); q['C']=np.clip(q['C']*(.48+.32*h)[:,None]*(1+.18*s_)[:,None],0,1)
if __name__=='__main__':
    for n in sys.argv[1:]: p=who4(n); soot(p,n); p.save(n,OUT); print(n,'grip',grip(p).round(3)-p.j['haR'].round(3),'eye',p.eye[0].round(3))
