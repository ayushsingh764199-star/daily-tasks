"""The people and creatures of the Emerald Jungle: Teague Marlow, Robin with the green feather, the vine sentries, Tala, Jori, Mina, the townspeople of Canopy Crossing; the black leopard, the monkey and the hornwasp."""
import sys
from bcast import *
from beasts import sculpt,bones,coat,nose
GR,DG,AM='7ae07a','2f5a34','ffc060'
def leafy(p,c,L,yaw,bone,col=DG,w=.34,droop=.4,rise=.25): # one broad leaf, both sides
    c=np.array(c,float); o=np.array([np.sin(yaw),0,np.cos(yaw)]); ribbon(p,c,[[0,0,0],list(o*L*.35+[0,rise*L,0]),list(o*L*.75+[0,(rise-droop*.4)*L,0]),list(o*L+[0,(rise-droop)*L,0])],L*w*np.sin(np.linspace(.12,3.05,26))[:,None],bone,col,'leather',rough=.55)
def one(p,n,bone): W=np.zeros((n,len(p.RI))); W[:,p.RI[bone]]=1; return W
def coil(p,a,b,r,turns,bone,col='4a4a2a',w=.011,ph=0.,n=26): # a vine wound round a limb
    a,b=np.array(a,float),np.array(b,float); d=un(b-a); u=un(np.cross(d,[.3,.2,.9])); v=np.cross(d,u); P=[a+(b-a)*t+(u*np.cos(t*turns*6.283+ph)+v*np.sin(t*turns*6.283+ph))*r for t in np.linspace(0,1,n)]; [p.rod(P[i],P[i+1],w,w,bone,col,'bark',5) for i in range(n-1)]
def feather(p,c,d,L,col,bone='head'):
    c=np.array(c,float); d=un(np.array(d,float)); side=np.array([1.,0,0])*(1 if abs(d[0])<.7 else 0)+np.array([0,0,1.])*(0 if abs(d[0])<.7 else 1); pts=[c+d*L*t+np.array([0,-.10*L*t*t,0]) for t in np.linspace(0,1,9)]; V=[];F=[]
    for i,q in enumerate(pts): w=.030*np.sin(.25+2.75*i/8); V+=[q-side*w,q+side*w]
    for i in range(8): b=i*2; F+=[[b,b+1,b+2],[b+1,b+3,b+2],[b,b+2,b+1],[b+1,b+2,b+3]]
    p.add(np.array(V),np.array(F),one(p,len(V),bone),np.tile(hexc(col),(len(V),1)),'fur',.6); p.rod(c,pts[-1],.003,.002,bone,'e8f0d8','bone',4)
def who10(n):
    fist=(.95,1.15)
    if n=='teague': # the bridge keeper: a big man that seven years of rain have run down, a rope round him, the axe that cut it
        p=Person(muscle=.8,fat=-.2,old=.55,curl=fist,shape={'head/head-square':.5,'mouth/mouth-angles-down':.5}); p.face('middleage_caucasian_male','green',5,'6a4a34','long01','5a4030',tone=(.80,.84,.82)); hairback(p,.03); p.beard('5a4030',.018,.20)
        dress(p,'5a5a48','linen','34362c','1c1a16',tail=.42,belt='4a3a26'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.80)&(V[:,1]<1.40)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.032,6,'33402e','leather',hang=1,rough=.6); p.cloak(.20,1.45,'26332a','wool',.52,seed=17,flare=.12); p.mantle(1.28,'3a4a30','wool',.12,.026,.016); rags(p,'46523a',22,(.5,1.15),(.14,.4),4,'linen',.22)
        for S in 'LR': bracer(p,S,'5a5a48','linen',.0,.55,.034,noise=.008); bracer(p,S,'3a2c1e','leather',.45,.97,.030)
        for k in range(6): p.lathe([(.175,-.018),(.195,0),(.175,.018)],(0,1.33-.035*k,.0),'chest','a08a5a','linen',30,axr(np.array([0,0,1.]),.62+.02*k),sq=(1.12,.95),rough=1) # the rope he cut, over one shoulder
        coil(p,(.17,.92,.10),(.19,.45,.10),.03,3,'hips','a08a5a',.012); 
        for i in range(12): a=1.7+i*.27; q=p.hullr(1.32)[int((a%6.283)/6.283*72)%72]+.03; leafy(p,(np.sin(a)*q,1.30+.05*(i%3),np.cos(a)*q),.20+.05*(i%2),a,'chest',[DG,'3f6e34','28482c'][i%3],.36,.7,.2)
        e=p.eye[0]; p.blob(e+[0,0,.0085],(.0125,.0095,.008),'head','a8ffb0',glow=.7,rough=1,n=10); p.lathe([(.098,-.012),(.104,0),(.098,.012)],(0,e[1]+.062,-.012),'head','6a5a3a','leather',26,axr(np.array([1.,0,0]),-.10),sq=(1.,1.14)); feather(p,(-.10,e[1]+.06,-.02),(-.35,.85,-.45),.20,'3f8a4a')
        g=grip(p); d=un(np.array([0,-.10,1.])); p.rod(g-d*.60,g+d*.95,.018,.016,'haR','5a4028','bark',9); h=g+d*.86; coil(p,g-d*.3,g+d*.2,.020,7,'haR','a08a5a',.006,0,40) # a felling axe with a wide pale edge
        V=[];F=[]; prof=[(-.07,.0),(-.10,-.13),(-.19,-.24),(.17,-.24),(.09,-.13),(.07,.0)]
        for s in(1,-1): V+=[h+d*x+np.array([s*(.020 if y>-.2 else .003),y,0]) for x,y in prof]
        F=[[0,1,4],[0,4,5],[1,2,3],[1,3,4],[6,10,7],[6,11,10],[7,9,8],[7,10,9]]+[[i,(i+1)%6,6+(i+1)%6] for i in range(6)]+[[i,6+(i+1)%6,6+i] for i in range(6)]; p.add(np.array(V),np.array(F),one(p,12,'haR'),np.tile(hexc('aab4b0'),(12,1)),'steel',.35,metal=.85)
    elif n=='robin': # fourteen, and seven years: bare feet, a wet shift, a scout's short cloak, and the feather
        p=Person('female',old=.05,fat=-.5,muscle=.0,curl=(.4,.5),shape={**FEM}); p.face('young_caucasian_female','green',2,'7a5236','long01','8a6040',tone=(.90,.92,.92),lash=1); hairback(p,.03); dress(p,'767c6a','linen','6a6a54','5a4e42',tail=.62,belt='5a4a30'); p.mantle(1.26,'2a4632','wool',.16,.024,.018); e=p.eye[0]; feather(p,(.092,e[1]+.055,-.01),(.30,.92,-.35),.24,'4ec86a'); rags(p,'6c7260',9,(.55,.8),(.10,.2),3,'linen',.12)
        for S in 'LR': bracer(p,S,'767c6a','linen',.0,.80,.026); coil(p,p.j['ha'+S],p.j['fa'+S]*.55+p.j['ha'+S]*.45,.040,2.5,'fa'+S,'5a6a3a',.006)
    elif n=='viner': # a vine sentry: a watchman's helmet and coat, and nobody inside but the jungle
        p=Person(muscle=.5,fat=-.6,old=.4,curl=(.7,.8),shape={}); p.face('middleage_african_male','green',1,'1a2414',None,tone=(.34,.44,.26),bald=True,arms=True); dress(p,'3e4a2e','linen','2c3422','1c2014',tail=.0,belt=None); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.86)&(V[:,1]<1.42),.030,8,'4a5236','leather',hang=1,rough=.7); g_=np.random.default_rng(12)
        for S in 'LR': j=p.j; [coil(p,j[a+S],j[b+S],r,3.5,a+S,c,.013,k) for a,b,r in(('ua','fa',.058),('fa','ha',.046),('th','ca',.085),('ca','ft',.062)) if a+S in j and b+S in j for k,c in((0,'3a4424'),(2.2,'56683a'))]
        for i in range(34): a=g_.uniform(0,6.28); y=g_.uniform(.85,1.45); q=p.hullr(y)[int(a/6.283*72)%72]+.025; leafy(p,(np.sin(a)*q,y,np.cos(a)*q),g_.uniform(.14,.30),a+g_.uniform(-.5,.5),'chest' if y>1.08 else 'hips',['35602f','2a4a2a','4e7a38'][i%3],.38,.8,.25)
        e=p.eye[0]; p.lathe([(.0,.150),(.055,.140),(.105,.090),(.125,.020),(.150,-.012),(.146,-.022),(.110,-.004)],(0,e[1]+.038,-.012),'head','6a5a3a','steel',26,sq=(1.,1.12),rough=.75,metal=.45); [p.blob(q+[0,0,.004],(.020,.013,.014),'head','c8ff7a',glow=.9,rough=1,n=10) for q in(p.eye[0],p.eye[0]*[-1,1,1])]
        for i in range(16): a=g_.uniform(0,6.28); leafy(p,(np.sin(a)*.10,e[1]+g_.uniform(-.13,.06),np.cos(a)*.11-.01),g_.uniform(.10,.2),a,'head',['35602f','4e7a38'][i%2],.36,1.0,.1)
        g=grip(p); d=un(np.array([0,-.05,1.])); p.rod(g-d*.7,g+d*.9,.020,.012,'haR','4a4028','bark',8); [p.rod(g+d*(.45+.09*k),g+d*(.50+.09*k)+np.array([np.sin(k*2.1)*.09,np.cos(k*2.1)*.09,0]),.010,.001,'haR','c8d088','bone',5) for k in range(6)]; coil(p,g-d*.2,g+d*.8,.024,6,'haR','56683a',.008,0,40) # a branch of thorns
    elif n=='tala': # herbalist and guide: a long braid, a woven travel vest, sleeves against thorns, the pack
        p=Person('female',old=.30,fat=-.4,muscle=.6,curl=fist,shape={**FEM}); p.face('young_african_female','brown',4,'1c1410','ponytail01','1c1410',tone=(1.22,1.12,1.0),lash=1); hairback(p,.045); dress(p,'665d4b','linen','47372d','2e2018',tail=.30,belt='5a3a22'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.86)&(V[:,1]<1.40)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.024,5,'2f5a40','linen',hang=1,rough=.85); p.mantle(1.29,'3a6a48','wool',.05,.018,.014)
        for k in range(9): y=1.44-.062*k; [p.blob((.02*(1 if k%2 else -1)*q,y,-.155-.012*min(k,3)),(.024,.036,.024),'chest' if y>1.1 else 'hips','1c1410','fur',n=8,rough=.6) for q in(1,-1)]
        p.lathe([(.022,-.012),(.026,0),(.022,.012)],(0,.90,-.19),'hips','c89a4a','steel',12,**GOLD)
        for S in 'LR': bracer(p,S,'8a7a5a','linen',.0,.62,.028); bracer(p,S,'5a4030','leather',.42,.97,.030); bracer(p,S,'2f5a40','linen',.0,.35,.034,'sh')
        [p.blob((-.18+.03*k,.93-.02*k,.07-.08*k),(.052,.062,.030),'hips',['7a5a34','6a4a2c'][k%2],'leather',None,10,4.) for k in range(2)]; [leafy(p,(-.18+.02*k,.98,.06-.03*k),.12,k*1.3,'hips',['5a9a4a','7ab05a'][k%2],.3,.3,.6) for k in range(6)]
        p.lathe([(.12,0),(.145,.12),(.150,.30),(.14,.36),(.12,.12)],(0,1.00,-.27),'chest','7a5a34','leather',18,rough=.8); p.lathe([(.055,-.17),(.062,-.15),(.062,.15),(.055,.17)],(0,1.42,-.27),'chest','4a6a4a','wool',14,axr(np.array([0,0,1.]),1.57)); [leafy(p,(x,1.34,-.27),.22,a,'chest',c,.34,.4,.8) for x,a,c in((-.06,3.4,'4e8a40'),(.05,2.8,'6aa04a'),(.0,3.1,'3a7038'))]
        p.rod((.17,1.06,-.02),(.21,.62,-.10),.010,.010,'hips','3a2a1c','leather',6); p.blob((.19,.84,-.06),(.012,.24,.034),'hips','4a3626','leather',None,8,4.) # the machete stays in its sheath
        g=grip(p); p.rod(g+[0,-.80,.03],g+[0,.95,-.03],.014,.012,'haR','7a5a38','bark',8); [leafy(p,g+[0,.90,-.03],.16,a,'haR','5a9a4a',.3,.4,.5) for a in(0,2.1,4.2)]
    elif n=='jori': # the bridge builder: nineteen, all arms, rope everywhere, a mallet
        p=Person(muscle=.7,fat=-.3,old=.14,curl=fist,shape={}); p.face('young_caucasian_male','green',3,'6a4a34','short02','6a4a34',tone=(1.04,.98,.92)); dress(p,'81775e','linen','473e30','2e2218',tail=.0,belt='5a3a22'); apron(p,'6a4e30','leather',1.02,.34); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.86)&(V[:,1]<1.36)&~((abs(V[:,0])<.07)&(V[:,2]>0)),.022,5,'4a6a4a','wool',hang=1)
        for S in 'LR': bracer(p,S,'a89a78','linen',.0,.38,.034); bracer(p,S,'5a4030','leather',.60,.97,.028)
        for k in range(5): p.lathe([(.170,-.014),(.186,0),(.170,.014)],(0,1.33-.028*k,.0),'chest','c8b080','linen',28,axr(np.array([0,0,1.]),-.60-.02*k),sq=(1.10,.92),rough=1)
        [p.lathe([(.052,-.010),(.064,0),(.052,.010)],(.19,.86-.02*k,.02),'hips','c8b080','linen',14,axr(np.array([0,0,1.]),1.3)) for k in range(3)]; e=p.eye[0]; p.lathe([(.094,-.016),(.103,0),(.094,.016)],(0,e[1]+.060,-.012),'head','c05a3a','linen',24,axr(np.array([1.,0,0]),-.12),sq=(1.,1.16))
        g=grip(p); p.rod(g+[0,-.18,0],g+[0,.30,0],.013,.013,'haR','8a6a44','bark',8); p.rod(g+[0,.32,-.10],g+[0,.32,.12],.052,.052,'haR','7a5a38','bark',12)
    elif n=='mina': # the temple historian: round spectacles, rolled maps, a coat with too many pockets, ink on everything
        p=Person('female',old=.55,fat=.4,muscle=.0,curl=(.5,.7),shape={**FEM}); p.face('middleage_asian_female','brown',4,'2a2422','bob01','3a3230',tone=(1.02,.95,.88),lash=1); hairback(p,.02); dress(p,'a29576','linen','49463c','2e2418',tail=.0,belt='4a3422'); p.skirt(1.03,.18,.10,.024,9,.016,.05,0,None,'6a5a78','wool',rows=14,seed=8); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.74)&(V[:,1]<1.40)&~((abs(V[:,0])<.06)&(V[:,2]>0)),.028,5,'7a6a48','wool',hang=1); p.mantle(1.30,'4a7a74','wool',.03,.018,.014)
        for S in 'LR': bracer(p,S,'7a6a48','wool',.0,.80,.030); bracer(p,S,'c8bca0','linen',.80,.97,.024)
        e=p.eye[0]; [p.lathe([(.024,-.002),(.027,0),(.024,.002)],(s*abs(e[0]),e[1],e[2]+.026),'head','c8a050','steel',18,axr(np.array([1.,0,0]),1.57),**GOLD) for s in(1,-1)]; p.rod((-.008,e[1]+.004,e[2]+.027),(.008,e[1]+.004,e[2]+.027),.0015,.0015,'head','c8a050','steel',4,**GOLD)
        [p.rod((-.10+.07*k,1.02+.04*k,-.24-.02*(k%2)),(-.14+.09*k,1.52+.05*(k%2),-.27),.026,.026,'chest',['e0d4b0','d0c090','e8dcc0'][k%3],'linen',10) for k in range(4)]; [p.blob((x,.92,p.hullr(.92)[0]+.035),(.040,.045,.016),'hips','6a5a3c','leather',None,8,4.) for x in(-.09,.09)]; g=grip(p); p.rod(g+[0,-.05,.0],g+[0,.10,.02],.005,.003,'haR','e8e0d0','bone',5); feather(p,g+[0,.06,.0],(.1,.9,-.2),.16,'b8c8b0','haR')
    else: # townspeople: j00 to j07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+470); C=[('746b55','312d24','385038'),('8c815e','3b3328','6f4b34'),('5d5d4d','292720','453d2d'),('7c7058','322f28','5b4353'),('665e48','332e24','30453d'),('968860','383329','816837'),('555d4d','25251d','58372c'),('76705e','33312b','3a4a5a')][k]; old=[.35,.12,.82,.45,.12,.30,.60,.90][k]; race=['african','caucasian','caucasian','african','asian','asian','african','caucasian'][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.4,.5),muscle=g.uniform(.1,.8),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.6)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+f'_{race}_'+('female' if w else 'male'); hr=['short03','ponytail01','short01','bob01','short02','long01','short03','rehmanpolanski_hair_bun_brown'][k]; hc=['1c1614','7a4a2a','c8c4bc','18120e','14100e','241a16','5a5450','d0ccc4'][k]
        p.face(sk,['brown','green','bluegreen','brownlight'][k%4],[4,2,6,3,2,3,6,4][k],hc,hr,hc,tone=[(1.12,1.02,.94),(1.04,.96,.90),(.98,.92,.88),(1.12,1.02,.94),(1.04,.94,.84),(1.04,.95,.86),(1.08,1.,.92),(1.0,.95,.92)][k],lash=w); dress(p,C[0],'linen',C[1],'2e2218',tail=.0 if w else .30,belt=None if w else '5a3a22')
        if w: hairback(p,.04); p.skirt(1.03,.30,.09,.024,9,.018,.05,0,None,C[2],'linen',rows=13,seed=k); k in(3,7) and apron(p,C[1],'linen',1.10,.38); p.mantle(1.27,C[2],'wool',.03,.016,.012)
        else: p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.84)&(V[:,1]<1.38)&~((abs(V[:,0])<.06)&(V[:,2]>0)),.024,5,C[2],'leather' if k in(2,6) else 'wool',hang=1,rough=.75)
        for S in 'LR': bracer(p,S,C[0],'linen',.0,.55 if k%3 else .85,.030); k%3==0 and bracer(p,S,'5a4030','leather',.55,.95,.026)
        e=p.eye[0]
        if k in(0,2,5): p.lathe([(.0,.120),(.060,.104),(.150,.040),(.235,-.030),(.228,-.036),(.10,.014)],(0,e[1]+.058,-.014),'head',['c0a868','a89058','ccb478'][k//2],'linen',28,sq=(1.,1.05),rough=1) # wide rain hats of palm straw
        elif k in(3,6): p.lathe([(.088,-.024),(.102,0),(.090,.026)],(0,e[1]+.055,-.014),'head',C[2],'linen',24,sq=(1.02,1.18))
        if k in(1,4): p.lathe([(.15,-.05),(.19,.0),(.165,.06),(.10,.07)],(0,1.40,-.07),'chest',C[2],'wool',24,axr(np.array([1.,0,0]),-.5))
        p.lathe([(.015,-.004),(.019,0),(.015,.004)],(.06,1.20,p.hullr(1.20)[4]+.045),'chest','5ac070','linen',8,axr(np.array([1.,0,0]),1.57),glow=.25,rough=.5)
        if k in(2,6): p.beard(hc,.012,[0,0,.12,0,0,0,.05][k])
    return p
def leopard(): # black, and in the right light you can see that the spots are still there
    h=.66; f,b=.30,-.36; B=bones(h,1,[0,.74,.38],[0,.80,.60],.085,f,b,[0,.70,-.48])
    C=[([0,.67,-.34],[0,.66,.04],.120,.118,'hips'),([0,.66,.04],[0,.66,.30],.122,.140,'chest'),([0,.60,.26],[0,.60,.34],.110,.095,'chest'),([0,.70,.36],[0,.78,.54],.110,.088,'neck'),([0,.815,.60],[0,.815,.67],.098,.086,'head'),([0,.780,.70],[0,.765,.795],.060,.044,'head'),([.040,.790,.68],[.044,.772,.72],.048,.040,'head'),
       ([.085,.62,.30],[.095,.43,.28],.075,.050,'fuL'),([.095,.40,.28],[.095,.20,.30],.042,.032,'fmL'),([.095,.18,.30],[.095,.05,.31],.031,.036,'fdL'),([.095,.040,.325],[.095,.034,.375],.044,.036,'fdL'),
       ([.080,.64,-.36],[.095,.44,-.30],.100,.066,'buL'),([.095,.41,-.31],[.095,.24,-.43],.050,.032,'bmL'),([.095,.23,-.43],[.095,.05,-.38],.030,.034,'bdL'),([.095,.040,-.365],[.095,.034,-.32],.042,.034,'bdL'),
       ([0,.70,-.46],[0,.58,-.72],.040,.032,'tail'),([0,.58,-.72],[0,.42,-.94],.032,.030,'tail'),([0,.42,-.94],[0,.46,-1.14],.030,.026,'tail'),([.062,.885,.60],[.076,.925,.592],.034,.018,'head')]
    def col(V,N,g):
        t=np.clip((N[:,1]*.6)+.4,0,1)[:,None]; c=hexc('0e0f12')*(1-t)+hexc('1c1e24')*t; q=(np.sin(V[:,2]*46+3*np.sin(V[:,1]*21))*np.sin(V[:,1]*50+2*np.sin(V[:,2]*17)+V[:,0]*30)); r=np.clip((np.abs(q)-.45)*5,0,1)[:,None]*np.clip((V[:,1:2]-.22)*6,0,1)*np.clip((.66-V[:,2:3])*8,0,1); return np.clip((c*(1-r*.62)+hexc('050506')*r*.62)*1.25*g.uniform(.94,1.06,(len(V),1)),0,1)
    def ex(T,g): nose((0,.782,.838),(.020,.015,.014))(T,g); [T.rod((s*.030,.755,.80),(s*(.12+.02*k),.750+.02*k,.80-.02*k),.0014,.0006,'head','c8c8c8','bone',4) for s in(-1,1) for k in range(3)]
    return sculpt('leopard',B,C,.05,.0115,col,.004,ex,[(.046,.838,.672,.0145,'d8e850')],7)
def monkey(): # it sits as if it were waiting for a boat
    h=.34; f,b=.13,-.14; B=bones(h,1,[0,.44,.16],[0,.52,.24],.042,f,b,[0,.36,-.20])
    C=[([0,.34,-.13],[0,.38,.02],.074,.074,'hips'),([0,.38,.02],[0,.42,.13],.076,.070,'chest'),([0,.43,.14],[0,.50,.20],.050,.046,'neck'),([0,.545,.225],[0,.545,.255],.068,.062,'head'),([0,.522,.28],[0,.515,.315],.036,.028,'head'),
       ([.052,.40,.13],[.066,.25,.12],.030,.022,'fuL'),([.066,.23,.12],[.066,.10,.14],.020,.015,'fmL'),([.066,.09,.14],[.066,.024,.15],.014,.015,'fdL'),([.066,.018,.16],[.066,.014,.195],.017,.012,'fdL'),([.048,.33,-.14],[.066,.22,-.09],.044,.028,'buL'),([.066,.20,-.10],[.066,.11,-.17],.022,.015,'bmL'),([.066,.10,-.17],[.066,.024,-.14],.014,.015,'bdL'),([.066,.018,-.13],[.066,.014,-.085],.017,.012,'bdL'),
       ([0,.37,-.19],[0,.52,-.34],.022,.018,'tail'),([0,.52,-.34],[0,.74,-.34],.018,.016,'tail'),([0,.74,-.34],[0,.80,-.25],.016,.013,'tail'),([.062,.555,.235],[.082,.565,.235],.022,.018,'head')]
    def col(V,N,g):
        t=np.clip(N[:,1]*.5+.5,0,1)[:,None]; c=hexc('5a4430')*(1-t)+hexc('8a6a44')*t; f_=(np.clip((V[:,2]-.262)/.02,0,1)*np.clip((V[:,1]-.44)/.02,0,1))[:,None]; c=c*(1-f_)+hexc('d8b898')*f_; bl=(np.clip(-N[:,1]*1.2,0,1)*(V[:,1]>.2))[:,None]; c=c*(1-bl*.7)+hexc('c8b08a')*bl*.7; ft=np.clip((.06-V[:,1])/.03,0,1)[:,None]; c=c*(1-ft)+hexc('3a2a20')*ft; return np.clip(c*g.uniform(.9,1.1,(len(V),1)),0,1)
    return sculpt('monkey',B,C,.034,.0085,col,.007,lambda T,g:nose((0,.530,.345),(.012,.008,.007))(T,g),[(.026,.562,.300,.0095,'3a2414')],8)
def hornwasp(): # a wasp as long as a man is high. It walks; the wings are only for telling you
    h=.62; f,b=.18,-.10; B=bones(h,1,[0,.66,.26],[0,.64,.42],.10,f,b,[0,.62,-.24])
    C=[([0,.62,-.02],[0,.66,.16],.105,.135,'chest'),([0,.62,-.14],[0,.62,-.06],.040,.045,'hips'),([0,.62,-.22],[0,.56,-.46],.105,.150,'tail'),([0,.56,-.46],[0,.40,-.74],.150,.060,'tail'),([0,.40,-.74],[0,.28,-.84],.050,.014,'tail'),([0,.66,.24],[0,.65,.30],.050,.048,'neck'),([0,.64,.38],[0,.60,.42],.105,.080,'head'),
       ([.09,.60,.18],[.28,.72,.30],.028,.020,'fuL'),([.28,.72,.30],[.40,.34,.40],.020,.014,'fmL'),([.40,.34,.40],[.48,.03,.46],.014,.008,'fdL'),([.08,.58,-.04],[.28,.74,-.16],.030,.020,'buL'),([.28,.74,-.16],[.42,.36,-.30],.020,.014,'bmL'),([.42,.36,-.30],[.52,.03,-.40],.014,.008,'bdL')]
    def col(V,N,g):
        z=-V[:,2]; s=np.clip(np.sin((z+V[:,1]*-.5)*44)*3,0,1)[:,None]*(z>.20)[:,None]; c=np.where((z>.20)[:,None],hexc('16210f'),hexc('1e2c18')); c=c*(1-s)+hexc('d8a828')*s; c=np.where((V[:,1]<.5)[:,None]&(np.abs(V[:,0])>.2)[:,None],hexc('c88a28')*.8,c); return np.clip(c*g.uniform(.94,1.06,(len(V),1)),0,1)
    def ex(T,g):
        for s in(-1,1):
            T.blob((s*.078,.665,.425),(.040,.060,.045),'head','5a1c10','steel',axr(np.array([0,0,1.]),s*.3),12,rough=.2)
            A=[(s*.035,.72,.44),(s*.10,.84,.54),(s*.16,.80,.70)]; [T.rod(A[i],A[i+1],.010,.006,'head','c88a28','bone',6) for i in range(2)]; T.rod((s*.05,.56,.46),(s*.015,.50,.55),.020,.006,'head','c88a28','bone',7)
            M=[(s*.09,.58,.08),(s*.30,.70,.06),(s*.46,.34,.06),(s*.55,.03,.05)]; [T.rod(M[i],M[i+1],.024-.005*i,.018-.005*i,'fuL' if s>0 else 'fuR','2a2414','bone',7) for i in range(3)]
            for a,L,z in((.55,.80,.08),(.95,.56,-.02)): # wings: thin, veined, folded half back
                d=un(np.array([s*np.sin(a),.34,-np.cos(a)])); q=un(np.cross(d,[0,1.,0])); V=[];F=[]; c0=np.array([s*.06,.76,z])
                for i in range(9): t=i/8; w=.13*np.sin(.25+t*2.6)*L; V+=[c0+d*L*t-q*w*.45,c0+d*L*t+q*w]
                for i in range(8): b_=i*2; F+=[[b_,b_+1,b_+2],[b_+1,b_+3,b_+2],[b_,b_+2,b_+1],[b_+1,b_+2,b_+3]]
                T.add(np.array(V),np.array(F),one(T,len(V),'chest'),np.tile(hexc('b8d0b0'),(len(V),1)),'steel',.2); [T.rod(c0,c0+d*L*.95+q*k,.004,.001,'chest','4a4a28','bone',4) for k in(-.02,.05)]
        T.rod((0,.28,-.84),(0,.20,-.93),.010,.001,'tail','0c0c0a','steel',6,rough=.2); T.blob((0,.215,-.915),(.012,)*3,'tail','a8ff5a','linen',None,6,glow=.8)
    return sculpt('hornwasp',B,C,.034,.0125,col,.002,ex,None,9)
if __name__=='__main__':
    B_={'leopard':leopard,'monkey':monkey,'hornwasp':hornwasp}
    for n in sys.argv[1:]:
        p=B_[n]() if n in B_ else who10(n)
        if n not in B_: p.S[:]=[q for q in p.S if len(q['K'])]
        p.save(n,OUT); print(n,sum(len(q['F']) for q in p.S))
