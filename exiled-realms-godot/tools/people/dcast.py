"""The people of the Sunscorched Desert: the Forgotten King, Kasim Vell, Orhan Sool, Samira Dane, the royal husks, the stone sentries, Nadira, Farid, Zara, and the townspeople."""
from ucast import *
from skimage.measure import marching_cubes
BRONZE=dict(rough=.42,metal=.9); BLACK=dict(rough=.5,metal=.85)
def skull(p,col='b8a88c',hair=None,grow=1.): # carved out of a field: dome, brow, cheekbones, jaw, minus the sockets, the nose and the hollow cheeks
    e=p.eye[0]; c=np.array([0,e[1]+.030,-.012]); res=.0058; ax=[np.arange(-.12,.12,res),np.arange(-.20,.14,res),np.arange(-.14,.16,res)]; G_=np.stack(np.meshgrid(*ax,indexing='ij'),-1); x,y,z=G_[...,0],G_[...,1],G_[...,2]; ax_=np.abs(x)
    el=lambda cx,cy,cz,a,b,d:(np.sqrt(((ax_-cx)/a)**2+((y-cy)/b)**2+((z-cz)/d)**2)-1)*min(a,b,d)
    def sm(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
    def cut(a,b,k): h=np.clip(.5-.5*(a+b)/k,0,1); return a*(1-h)-b*h+k*h*(1-h)
    D=el(0,.030,-.010,.080,.082,.104); D=sm(D,el(0,.008,.062,.062,.024,.036),.02); D=sm(D,el(.052,-.036,.060,.024,.016,.040),.018); D=sm(D,el(0,-.050,.074,.036,.034,.026),.018); D=sm(D,el(0,-.112,.062,.030,.020,.030),.018); D=sm(D,el(.052,-.082,.020,.012,.046,.022),.018); D=sm(D,el(.034,-.112,.040,.024,.014,.034),.014)
    D=cut(D,el(.033,-.022,.108,.0215,.0195,.044),.007); D=cut(D,el(.0065,-.052,.112,.0085,.016,.026),.005); D=cut(D,el(.062,-.074,.066,.018,.026,.034),.012); D=cut(D,el(0,-.0865,.100,.030,.0055,.030),.004)
    D+=.0022*np.sin(x*150+np.sin(y*90)*2)*np.sin(y*130+z*80); V,F,_,_=marching_cubes(D,0,spacing=(res,)*3); V=V+[a[0] for a in ax]; F=F if (V[F[:,0]]*np.cross(V[F[:,1]],V[F[:,2]])).sum()>0 else F[:,::-1]; N=normals(V,F)
    sk=np.minimum(np.sqrt(((np.abs(V[:,0])-.033)/.024)**2+((V[:,1]+.022)/.022)**2),np.sqrt((V[:,0]/.018)**2+((V[:,1]+.052)/.022)**2)); d=np.clip((sk-.72)/.6,0,1)[:,None]*np.clip((V[:,2]-.02)/.02,0,1)[:,None]+1*(V[:,2:3]<.02); d=np.clip(d,0,1); C=hexc(col)*(.72+.28*np.sin(V[:,1:2]*70+V[:,0:1]*50)**2)*(.18+.82*d); W=np.zeros((len(V),len(R))); W[:,RI['head']]=1; p.add(V*grow+c,F,W,C,'bone',.62,N=N)
    [p.blob(c+np.array([s*.0068*(2*k+1),-.078-.0004*k*k,.098-.0013*k*k])*grow,np.array((.0058,.0092,.0055))*grow,'head','c8b890','bone',n=8) for k in range(4) for s in(-1,1)]; [p.blob(c+np.array([s*.0064*(2*k+1),-.097-.0004*k*k,.092-.0014*k*k])*grow,np.array((.0054,.0080,.005))*grow,'head','b8a880','bone',n=8) for k in range(4) for s in(-1,1)]
    if hair:
        g=np.random.default_rng(5)
        for i in range(46): a=.95+(i/45)*4.38; r0=.082; a0=c+np.array([np.sin(a)*r0,.075-.02*(i%2),np.cos(a)*r0*1.1-.01])*grow; o=np.array([np.sin(a),0,np.cos(a)]); L=g.uniform(.26,.48); ribbon(p,a0,[[0,0,0],list(o*.045+[0,-.09,0]),list(o*.06+[g.normal(0,.01),-L*.6,0]),list(o*.05+[g.normal(0,.03),-L,g.normal(0,.03)])],.018*np.linspace(1,.15,26)[:,None],'head',hair[i%len(hair)],'fur',rough=.7)
    return c
def crown_(p,c,r=.098,n=11,h=.13,col='5a4a38',bone='head',tilt=.06): # a ring of thorns
    e=c+np.array([0,.062,-.008]); T_=axr(np.array([0,0,1.]),tilt); [p.lathe([(r,-.012+y),(r+.008,y),(r,.012+y)],e,bone,col,'steel',36,T_,sq=(1.,1.16),**BRONZE) for y in(0,.022)]
    for i in range(n): a=i/n*6.283; q=T_@np.array([np.sin(a)*r,.02,np.cos(a)*r*1.16]); k=h*(1.25 if i%3==0 else .8); o=T_@np.array([np.sin(a)*.25,1,np.cos(a)*.25]); m=e+q+o*k*.5+T_@np.array([np.cos(a),0,-np.sin(a)])*.010; p.rod(e+q,m,.0125,.008,bone,col,'steel',7,**BRONZE); p.rod(m,e+q+o*k,.008,.001,bone,col,'steel',7,**BRONZE)
def bony(p,col='6e5e4c'): # a dried body: hardly any flesh left
    for q in p.S:
        if q['skin']: m=q['C'].mean(1,keepdims=True); q['C']=hexc(col)*(.55+.75*m)
def behead(p): # nothing of the living head stays: the skull goes there
    for q in p.S:
        if len(q['V']): m=(q['V'][:,1]>p.eye[0,1]-.125)&(np.abs(q['V'][:,0])<.13); q['F']=q['F'][~m[q['F']].any(1)]
    p.S[:]=[q for q in p.S if len(q['F'])]
def who6(n):
    fist=(.95,1.15)
    if n=='king':
        p=Person(muscle=-.7,fat=-1.,old=.9,curl=fist,shape={'torso/torso-scale-horiz-incr':.7}); p.face('old_caucasian_male','grey',1,'2a2624',None,tone=(.50,.46,.40),bald=True,arms=True); bony(p); 
        behead(p); p.blob((0,p.eye[0,1]-.13,-.03),(.030,.085,.032),'head','5a4c3c','bone',None,10)
        dress(p,'201c1a','linen','1a1615','141110',tail=.0,belt=None); st=BLACK; c,c2='2c2826','1c1918'; gold='6e5632'
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.94)&(V[:,1]<p.j['head'][1]-.01),.020,5,c2,'mail',hang=1,**st); cuirass(p,c,off=.044,**st); tassets(p,c,.62,**st)
        for y in(1.08,1.17,1.27): trim(p,y,.056,gold,.008,**BRONZE)
        for S in 'LR':
            q=1 if S=='L' else -1; pauldron(p,S,c,r=(.150,.095,.150),n=4,**st); bracer(p,S,c,'steel',.10,.96,.042,**st); bracer(p,S,gold,'steel',.10,.18,.047,**BRONZE); bracer(p,S,c,'steel',.02,.93,.044,'sh',**st); bracer(p,S,c,'steel',.10,.85,.048,'th',**st); p.blob(p.j['sh'+S]+[0,0,.05],(.070,.078,.052),'sh'+S,c,'steel',**st); p.blob(p.j['ft'+S]+[0,-.03,.07],(.062,.045,.135),'ft'+S,c,'steel',**st)
            [p.rod(p.j['ua'+S]+[q*(.03+.03*i),.055-.012*i,-.05+.03*i],p.j['ua'+S]+[q*(.06+.05*i),.16-.02*i,-.07+.03*i],.016,.002,'ua'+S,c,'steel',7,**st) for i in range(3)]
        p.skirt(1.0,.16,.12,.050,8,.022,.40,.36,None,'3a120e','wool',bone=.9,rows=16,seed=3); p.cloak(.02,2.3,'40140f','wool',.55,seed=21,flare=.24); p.mantle(1.31,'44160f','wool',.06,.050,.026); rags(p,'48150f',18,(.7,1.3),(.25,.6),13,'wool',.21)
        z=p.hullr(1.34)[0]+.085; p.lathe([(.040,-.006),(.047,0),(.040,.007),(.0,.012)],(.12,1.36,z-.02),'chest',gold,'steel',20,axr(np.array([1.,0,0]),1.5),**BRONZE); chain(p,(.12,1.36,z),(-.13,1.36,z-.02),'chest',.008,.07,gold)
        c0=skull(p,'a89a80',['8e8a86','a8a4a0','76726e'],1.10); crown_(p,c0,.104); [p.blob(c0+[s*.036,-.024,.072],(.0085,.0085,.006),'head','ffb45a',glow=.85,rough=1,n=10) for s in(-1,1)]
        sword(p,grip(p),'haR',1.42,.085,'76726c','5a462c',rust=.35,big=1.55)
    elif n=='kasim': # the tithe-taker: a soft man in good cloth, with a scale and two hundred little bottles
        p=Person(muscle=-.1,fat=.55,old=.5,curl=fist,shape={'mouth/mouth-angles-up':.5,'head/head-round':.5}); p.face('middleage_asian_male','darkbrown',5,'1a1614','short03','1c1816',tone=(.88,.78,.68)); p.beard('1c1816',.007,.05)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0118,.0086,.008),'head','ffd890',glow=.40,rough=1,n=10)
        dress(p,'6e2a34','linen','4a1c24','241612',tail=.0,belt='8a6a34'); p.skirt(1.03,.08,.10,.026,9,.018,.06,.24,None,'74303a','linen',rows=18,seed=4); p.skirt(1.03,.04,.08,.016,8,.012,.02,0,None,'c8b48a','linen',rows=16,seed=5); p.mantle(1.20,'8a3a3e','wool',.04,.020,.012); [trim(p,y,.044,'b8904a',.010,**GOLD) for y in(1.0,1.04)]
        for S in 'LR': bracer(p,S,'74303a','linen',.20,1.03,.040,noise=.004); bracer(p,S,'b8904a','steel',.96,1.03,.044,**GOLD)
        e=p.eye[0]; [p.lathe([(.098+.012*np.sin(k*1.3),-.016),(.112+.010*np.sin(k*1.3),0),(.098,.016)],(0,e[1]+.050+.022*k,-.012),'head',['c8b48a','b89e70','d4c29a'][k%3],'linen',26,axr(np.array([1.,0,0]),.10*(-1)**k),sq=(1.,1.16)) for k in range(4)]; p.blob((0,e[1]+.135,-.012),(.085,.040,.095),'head','74303a','linen',None,16); p.blob((0,e[1]+.075,.115),(.013,.017,.008),'head','ff9a4a',glow=.5,rough=1,n=8)
        g_=np.random.default_rng(6)
        for i in range(26): a=-1.5+3.*i/25; r=p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.075; q=np.array([np.sin(a)*r,.90-.075*(i%3),np.cos(a)*r]); p.lathe([(.012,-.022),(.016,0),(.006,.020),(.007,.030)],q,'hips',['a8c8d8','d8b8c8','e0d8a0','b8d8b8'][i%4],'steel',8,glow=.18,rough=.2)
        g=grip(p); p.rod(g+[0,-.75,.02],g+[0,.95,-.02],.014,.013,'haR','5a3a22','bark',9); t=g+np.array([0,.93,-.02]); p.rod(t+[-.17,0,0],t+[.17,0,0],.007,.007,'haR','b8904a','steel',6,**GOLD); [(p.rod(t+[s*.17,0,0],t+[s*.17,-.17,0],.002,.002,'haR','b8904a','steel',4,**GOLD),p.lathe([(.0,-.012),(.045,-.004),(.050,.008)],t+[s*.17,-.18-.02*s,0],'haR','b8904a','steel',14,**GOLD)) for s in(-1,1)]
    elif n=='orhan': # the sculptor: white with stone dust, huge arms, a mask of his own best smile
        p=Person(muscle=1.,fat=.2,old=.4,curl=fist,shape={'torso/torso-scale-horiz-incr':.5,'head/head-square':.4}); p.face('middleage_african_male','brown',5,'8a867e','short01','a8a49c',tone=(1.02,.98,.94),arms=True)
        for q in p.S: 
            if q['skin']: q['C']=q['C']*.75+.25*hexc('d8d0c0')
        dress(p,'8a7c66','linen','5a4e40','2e241a',tail=.44,belt='4a3420'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.80)&(V[:,1]<1.38)&(V[:,2]>-.03),.028,6,'6a5038','leather',hang=1,rough=.85); p.skirt(1.0,.40,.06,.036,4,.008,.05,0,(-1.1,1.1),'6a5038','leather',rows=9,seed=2); rags(p,'c8bca4',14,(.7,1.1),(.2,.45),9,'linen',.20)
        for S in 'LR': bracer(p,S,'4a3828','leather',.55,.98,.030); bracer(p,S,'8a7c66','linen',.0,.4,.03,'ua')
        e=p.eye[0]; prev=None # half a stone face, tied on
        s_=p.V[:NV]; m=(p.dom[:NV]==RI['head'])&(s_[:,2]>e[2]-.075)&(s_[:,1]>e[1]-.125)&(s_[:,1]<e[1]+.085); r=p.shell(lambda V,d:(d==RI['head'])&(V[:,2]>e[2]-.070)&(V[:,1]>e[1]-.120)&(V[:,1]<e[1]+.085),.010,2,'d8d0c0','bone',0,rough=.55); [p.blob(q+[0,-.001,.017],(.017,.0065,.006),'head','0e0c0a','bone',None,12) for q in p.eye]; [p.blob((x,e[1]-.080+abs(x)*.42,e[2]+.034-abs(x)*.32),(.0062,.0030,.005),'head','2a2018','bone',n=8) for x in np.linspace(-.030,.030,11)]
        for i in range(5): a=-.8+i*.4; r_=p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.055; q=np.array([np.sin(a)*r_,.95,np.cos(a)*r_]); p.rod(q,q+[0,-.17,.01],.008,.006,'hips','7a7a7c','steel',6,**STEEL); p.rod(q,q+[0,.06,0],.012,.012,'hips','6a4a2a','bark',6)
        big_hammer(p,.80,(.20,.24,.20),'8a847a','5a4028','d8ccb8')
    elif n=='samira': # the last scribe: written on, from the fingers up; her mouth sewn shut with gold
        p=Person('female',old=.45,fat=-.5,muscle=-.2,curl=(.6,.8),shape={**FEM,'*cheek/cheek-bones-incr':.6,'*cheek/cheek-inner-incr':.4}); p.face('middleage_african_female','brownlight',3,'14100e','bob01','1a1614',tone=(1.05,.98,.92),lash=1,arms=True); hairback(p,.05)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0112,.0082,.008),'head','ffd070',glow=.42,rough=1,n=10)
        dress(p,'2a2c44','linen','20223a','181418',tail=.0,belt=None); p.skirt(1.03,.05,.13,.022,11,.022,.10,0,None,'2c2e48','linen',rows=18,seed=4); p.skirt(1.03,.22,.12,.034,9,.020,.28,.30,None,'363a5c','linen',rows=16,seed=5); p.mantle(1.16,'30344f','wool',.10,.022,.014); p.hood('30344f','linen',.03); [trim(p,y,.04,'b8904a',.008,**GOLD) for y in(1.0,1.05,1.10)]
        e=p.eye[0]; [p.rod((x-.004,e[1]-.069,e[2]+.030-abs(x)*.3),(x+.004,e[1]-.083,e[2]+.030-abs(x)*.3),.0014,.0014,'head','e0b860','steel',5,**GOLD) for x in np.linspace(-.021,.021,7)]
        g_=np.random.default_rng(8)
        for S,s in(('L',1),('R',-1)): # lines of writing down her arms
            a=p.j['fa'+S]; b=p.j['ha'+S]; [p.blob(a+(b-a)*t+np.array([s*.004+np.sin(w)*.036,0,np.cos(w)*.036]),(.004,.0035,.004),'fa'+S,'14121e','leather',n=6) for t in np.linspace(.1,.95,15) for w in(0,.5,1.,1.5)]; bracer(p,S,'b8904a','steel',.93,1.0,.030,**GOLD)
        for i in range(6): a=-.95+i*.38; r=p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.080; q=np.array([np.sin(a)*r,.93-.03*(i%2),np.cos(a)*r]); p.rod(q-[.05,0,0],q+[.05,0,0],.017,.017,'hips',['d8c8a0','c8b488'][i%2],'linen',8)
        g=grip(p); p.rod(g+[0,-.65,.02],g+[0,.75,-.02],.012,.011,'haR','2a2024','bark',9); c=g+np.array([0,.74,-.02]); [p.rod(c+[0,.0,0],c+[np.sin(a)*.035,.05,np.cos(a)*.035],.006,.004,'haR','b8904a','steel',5,**GOLD) for a in np.arange(5)*1.257]; p.rod(c,c+[0,.40,0],.020,.001,'haR','e8dcc0','fur',8) # a reed pen, as tall as she is
    elif n=='husk': # what is left of a courtier
        p=Person(muscle=-.8,fat=-1.,old=.9,curl=fist); p.face('old_african_male','grey',1,'2a2420',None,tone=(.60,.52,.44),bald=True,arms=True); bony(p,'7a6248')
        behead(p); p.blob((0,p.eye[0,1]-.13,-.03),(.030,.085,.032),'head','6a563c','bone',None,10)
        dress(p,'5a4630','linen','3e3022','2a2018',tail=.0,belt=None); [p.shell(lambda V,d,k=k:np.isin(d,[RI['chest'],RI['uaL'],RI['uaR']])&(np.sin(V[:,1]*46+V[:,0]*9+k*2)>.1),.012+.006*k,3,['b09870','98805a'][k],'linen',.004,hang=0) for k in(0,1)]; p.skirt(1.02,.34,.10,.030,8,.018,.5,0,None,'7a3a26','linen',rows=14,seed=7); rags(p,'a08860',26,(.6,1.4),(.2,.6),5,'linen',.18); p.mantle(1.26,'8a6a34','steel',.03,.030,.012,rough=.45,metal=.8)
        for S in 'LR': bracer(p,S,'a89068','linen',.05,.95,.014,noise=.004); bracer(p,S,'8a6a34','steel',.72,.92,.024,**BRONZE); bracer(p,S,'98805a','linen',.05,.95,.014,'sh',noise=.004)
        c0=skull(p,'9a8460',None,.98); [p.blob(c0+[s*.033,-.022,.070],(.0085,.0085,.006),'head','ff9a3a',glow=.9,rough=1,n=8) for s in(-1,1)]; p.lathe([(.096,-.02),(.104,0),(.100,.025),(.092,.03)],c0+np.array([0,.045,-.008]),'head','8a6a34','steel',26,sq=(1.,1.16),**BRONZE); sword(p,grip(p),'haR',.95,.055,'8a6a3e','5a462c',rust=.3)
    elif n=='sandsentry': # a statue that got down
        p=Person(muscle=1.,fat=.3,old=.3,curl=fist,shape={'torso/torso-scale-horiz-incr':.8,'head/head-square':.6}); p.face('middleage_african_male','grey',1,'a08868',None,tone=(.9,.9,.9),bald=True)
        dress(p,'a88a62','bone','9a7c56','8a6c48',tail=.0,belt=None); K=dict(rough=.9); s1,s2='b89a70','a08258'; cuirass(p,s1,'bone',off=.044,**K); p.skirt(1.02,.50,.08,.040,12,.016,.02,0,None,s2,'bone',rows=10,seed=3)
        for S in 'LR': pauldron(p,S,s1,'bone',r=(.140,.092,.140),n=2,**K); bracer(p,S,s1,'bone',.05,.98,.036,**K); bracer(p,S,s1,'bone',.02,.95,.038,'sh',**K); bracer(p,S,s2,'bone',.05,.9,.040,'th',**K)
        for q in p.S:
            if q['skin']: m=q['C'].mean(1,keepdims=True); q['C']=hexc('c0a078')*(.6+.6*m)
        A=p.atlas.astype(np.float32); m=A[...,:3].mean(2,keepdims=True); A[...,:3]=np.clip(np.array([110,152,184.])*(.45+.62*m/128),0,255); p.atlas=A.astype(np.uint8)
        e=p.eye[0]; p.lathe([(.0,.15),(.05,.145),(.10,.10),(.112,.04),(.112,-.02),(.122,-.10),(.110,-.10),(.104,.0)],(0,e[1]+.03,-.018),'head',s1,'bone',24,sq=(1.0,1.14),**K); [p.blob(q+[0,0,.008],(.012,.008,.007),'head','ffb84a',glow=.95,rough=1,n=8) for q in p.eye]
        g=np.random.default_rng(3); [p.blob((np.sin(a)*r,y,np.cos(a)*r),(.004,g.uniform(.02,.05),.004),'chest','ffb040','steel',axr(np.array([0,0,1.]),g.uniform(-1,1)),6,glow=.6,rough=1) for a,y in zip(g.uniform(-1.4,1.4,12),g.uniform(1.06,1.34,12)) for r in[p.hullr(min(y,1.32))[int((a%6.283)/6.283*72)%72]+.046]]
        gr=grip(p); d=un(np.array([0,-.10,.99])); p.rod(gr-d*.9,gr+d*1.0,.020,.020,'haR','8a6a42','bone',8); p.blob(gr+d*1.12,(.035,.012,.17),'haR',s1,'bone',None,14,1.5,**K)
    elif n=='nadira': # the archaeologist: teal and sand head scarf, vest, scroll case, map case
        p=Person('female',old=.32,fat=-.05,muscle=.3,curl=(.5,.6),shape={**FEM,'*cheek/cheek-bones-incr':.5,'nose/nose-hump-incr':.3}); p.face('young_african_female','darkbrown',3,'16100c','ponytail01','1c1410',tone=(1.12,1.0,.92),lash=1); hairback(p,.05); dress(p,'d0bc94','linen','8a7450','4a3422',tail=.0,belt='5a3c22'); p.skirt(1.02,.62,.08,.026,8,.014,.03,.35,None,'b09a70','linen',rows=12,seed=2); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.94)&(V[:,1]<1.38),.022,5,'8a6038','leather',hang=1,rough=.75); p.mantle(1.26,'3f8a88','linen',.05,.016,.012)
        e=p.eye[0]; [p.lathe([(.086,-.014),(.100,0),(.088,.014)],(0,e[1]+.045+.022*k,-.014),'head',['3f8a88','d8c49a'][k%2],'linen',24,axr(np.array([1.,0,0]),.14*(-1)**k),sq=(1.02,1.18)) for k in range(3)]
        for S in 'LR': bracer(p,S,'d0bc94','linen',.0,.35,.028); bracer(p,S,'6a4426','leather',.45,.98,.024); bracer(p,S,'5a3c22','leather',.05,.90,.030,'sh')
        p.rod((-.16,.92,-.16),(.12,1.42,-.20),.034,.034,'chest','8a6038','leather',10); p.rod((-.06,.92,-.18),(.20,1.36,-.21),.024,.024,'chest','d8c8a0','linen',10); chain(p,(-.13,1.40,.09),(.10,1.02,.13),'chest',.009,.03,'6a4426')
    elif n=='farid': # the caravan trader: big turban, coins, a coat with too many pockets
        p=Person(muscle=.3,fat=.85,old=.55,curl=(.6,.8),shape={'mouth/mouth-angles-up':.6,'nose/nose-scale-horiz-incr':.4}); p.face('middleage_asian_male','brown',7,'2a2420','short03','2a2420',tone=(.98,.84,.72)); p.beard('3a322c',.014,.13); dress(p,'c89a4a','linen','6a4a5a','3a2418',tail=.0,belt='7a2a3a'); p.skirt(1.03,.14,.09,.028,9,.018,.03,.30,None,'7a3a4e','wool',rows=16,seed=6); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.88)&(V[:,1]<1.38)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.026,5,'7a3a4e','wool',hang=1)
        e=p.eye[0]; [p.lathe([(.100+.010*np.sin(k*1.7),-.020),(.124+.012*np.sin(k*1.7),0),(.100,.020)],(0,e[1]+.052+.026*k,-.012),'head',['e0cfa4','c89a4a','e8dab8'][k%3],'linen',26,axr(np.array([1.,0,0]),.12*(-1)**k),sq=(1.,1.14)) for k in range(4)]; p.blob((0,e[1]+.150,-.012),(.085,.045,.09),'head','7a3a4e','linen')
        for S in 'LR': bracer(p,S,'7a3a4e','wool',.10,1.0,.036)
        for i in range(12): a=-1.1+i*.2; r=p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.060; p.lathe([(.015,-.003),(.017,0),(.0,.003)],(np.sin(a)*r,.985-.01*(i%2),np.cos(a)*r),'hips','d8b060','steel',10,axr(np.array([1.,0,0]),1.57),**GOLD)
        p.lathe([(.05,-.10),(.075,-.02),(.06,.07),(.02,.10)],(.23,.92,.02),'hips','8a6038','leather',12)
    elif n=='zara': # the oasis caretaker: sleeves rolled up, wet to the knees, a wrench and reeds
        p=Person('female',old=.12,fat=.0,muscle=.4,curl=(.5,.6),shape={**FEM,'mouth/mouth-angles-up':.5}); p.face('young_asian_female','brown',2,'1a1410','bob01','20180f',tone=(1.0,.90,.80),lash=1,arms=True); hairback(p,.045); dress(p,'5a9a8c','linen','3e6a66','4a3422',tail=.0,belt='5a3c22'); p.skirt(1.03,.40,.10,.024,9,.016,.04,0,None,'6aa89a','linen',rows=14,seed=3); trim(p,1.02,.045,'d8a040',.018,rough=.85); p.mantle(1.29,'d8a040','linen',.04,.014,.010)
        e=p.eye[0]; p.lathe([(.086,-.020),(.098,0),(.086,.020)],(0,e[1]+.055,-.014),'head','d8a040','linen',24,sq=(1.02,1.2))
        for S in 'LR': bracer(p,S,'5a3c22','leather',.75,.95,.022); bracer(p,S,'8a7450','linen',.05,.9,.026,'sh')
        g=grip(p); p.rod(g+[0,-.05,-.12],g+[0,-.05,.22],.012,.012,'haR','6a6a6e','steel',7,**STEEL); [p.rod(g+[s*.0,-.05,.22],g+[s*.035,-.05,.28],.012,.009,'haR','6a6a6e','steel',6,**STEEL) for s in(-1,1)]
    else: # townspeople: s00 to s07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+160); C=[('d8c8a0','8a6a44','a84a34'),('c87a4a','8a4a34','e0c080'),('e0d4b8','6a5a44','4a7a80'),('5a8a90','3a5a60','e0b060'),('b89060','5a4430','6a8a5a'),('a84a4a','6a2c30','e8d4a0'),('8a9a8a','4a544a','c88a3a'),('8a6a8a','54405a','d8c8a8')][k]; old=[.35,.1,.75,.45,.08,.2,.55,.88][k]; race=['african','asian','asian','african','african','asian','african','african'][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.3,.7),muscle=g.uniform(.0,.7),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.5)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+f'_{race}_'+('female' if w else 'male'); hr=['short02','ponytail01','short01','bob01','short02','long01','short03','rehmanpolanski_hair_bun_brown'][k]; hc=['14100e','1a1410','a8a49c','18120e','14100e','20160f','3a3430','c8c2ba'][k]
        p.face(sk,['brown','darkbrown','brown','brownlight'][k%4],[5,2,6,3,2,3,7,4][k],hc,hr,hc,tone=[(1.05,.98,.92),(1.,.90,.80),(.96,.86,.76),(1.1,1.0,.92),(1.02,.96,.9),(.98,.86,.76),(1.05,.97,.9),(1.05,.98,.92)][k],lash=w); dress(p,C[0],'linen',C[1],'3a2a1c',tail=.0,belt=None if w else '5a3c22')
        if w: hairback(p,.04); p.skirt(1.03,.08,.09,.020,9,.016,.02,0,None,C[0],'linen',rows=16,seed=k); trim(p,1.02,.045,C[2],.018,rough=.85); p.mantle(1.24 if k!=5 else 1.29,C[2],'linen',.05,.014,.012)
        else: p.skirt(1.02,.22 if k%4 else .10,.08,.020,8,.014,.02,.18,None,C[0],'linen',rows=16,seed=k); k in(2,6) and p.mantle(1.22,C[2],'linen',.05,.016,.012); k in(0,4) and p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.90)&(V[:,1]<1.37)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.024,5,C[2],'wool',hang=1)
        for S in 'LR': bracer(p,S,C[0],'linen',.10,.98 if w else .72,.030)
        e=p.eye[0]
        if k in(0,2,4,6): [p.lathe([(.094+.008*np.sin(j*1.9+k),-.017),(.110+.010*np.sin(j*1.9+k),0),(.094,.017)],(0,e[1]+.052+.022*j,-.012),'head',[C[2],C[0]][j%2] if k!=4 else C[2],'linen',24,axr(np.array([1.,0,0]),.12*(-1)**j),sq=(1.,1.15)) for j in range(3)]; p.blob((0,e[1]+.115,-.012),(.080,.035,.088),'head',C[2],'linen')
        if k in(1,3,7): p.lathe([(.084,-.022),(.098,0),(.084,.022)],(0,e[1]+.058,-.014),'head',C[2],'linen',24,sq=(1.02,1.2))
        if k in(0,2,6): p.beard(hc,.010,[.05,0,.12,0,0,0,.04][k])
    return p
def dust(p,n):
    g=np.random.default_rng(len(n)*5+ord(n[-1])); P_=g.uniform(2,9,(5,3)); f=g.uniform(0,6,5); T_=hexc('b8986a')
    p.S[:]=[q for q in p.S if len(q['K'])]
    for q in p.S:
        if q['skin'] or q['K'][0,2]>.1 or q['K'][0,1]>.5: continue
        V=q['V']; s_=sum(np.sin(V@P_[i]*1.7+f[i]) for i in range(5))/5; h=np.clip(V[:,1]/.7,0,1)[:,None]; q['C']=np.clip((q['C']*h+(q['C']*.45+T_*.40)*(1-h))*(.74 if n[1:].isdigit() else .80)*(1+.16*s_)[:,None],0,1)
if __name__=='__main__':
    for n in sys.argv[1:]: p=who6(n); n not in('sandsentry',) and dust(p,n); p.save(n,OUT); print(n,'grip',grip(p).round(3)-p.j['haR'].round(3),'eye',p.eye[0].round(3))
