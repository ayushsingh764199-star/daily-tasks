"""The people and creatures of the Luminous Mushroom Grove: Osmund Thale, the spore husks, Myra, Pell, Neve, the townspeople of Glowfen; the Glimmerfox and the glow beetle."""
import sys
from bcast import *
from beasts import sculpt,bones,coat,nose
VI,TE,RO='b088ff','6fe0f0','ff9ad0'
def shroom(p,c,r,h,bone,col,R_=None,stem=.0,glow=.55): # a small cap that gives light underneath
    c=np.array(c,float); R_=np.eye(3) if R_ is None else R_; up=R_@np.array([0,1.,0]); stem and p.rod(c-up*stem,c,r*.22,r*.16,bone,'d8cce0','linen',7,rough=.7)
    d=hexc(col)*.42; p.lathe([(.0,h),(r*.45,h*.86),(r*.80,h*.52),(r,h*.02),(r*.97,-h*.10)],c,bone,'%02x%02x%02x'%tuple(int(v*255) for v in np.clip(d,0,1)),'leather',14,R_,rough=.5); p.lathe([(r*.96,-h*.09),(r*.5,h*.04),(r*.12,h*.10)],c,bone,col,'linen',14,R_,glow=glow,rough=1)
def crown(p,n,seed,bone='chest',cols=(VI,TE),y=(1.18,1.46),r=(.03,.075),arc=(1.9,4.4)): # growing out of a back
    g=np.random.default_rng(seed)
    for i in range(n):
        a=g.uniform(*arc); yy=g.uniform(*y); q=p.hullr(yy)[int((a%6.283)/6.283*72)%72]+.03; k=g.uniform(*r); d=np.array([np.sin(a),.55,np.cos(a)]); shroom(p,(np.sin(a)*q,yy,np.cos(a)*q),k,k*.62,bone,cols[i%len(cols)],axr(np.array([np.cos(a),0,-np.sin(a)]),.75),.05)
def who9(n):
    fist=(.95,1.15)
    if n=='osmund': # the healer: kind eyes, a clean collar, a ladle as long as a spear, and nine years of the wrong soup growing out of him
        p=Person(muscle=-.1,fat=-.5,old=.75,curl=fist,shape={'nose/nose-scale-vert-incr':.4,'mouth/mouth-angles-up':.8,'*cheek/cheek-inner-incr':.5}); p.face('old_caucasian_male','bluegreen',4,'b8b4ac','short01','c8c4bc',tone=(.84,.86,.95)); p.beard('c4c0b8',.012,.10)
        dress(p,'b8b0a0','linen','3a3442','1c1820',tail=.50,belt='3a2a28'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.70)&(V[:,1]<p.j['head'][1]-.04)&~((abs(V[:,0])<.06)&(V[:,2]>0)),.030,6,'3e3850','wool',hang=1); apron(p,'8a7a88','linen',1.24,.36); p.cloak(.22,1.5,'2c2838','wool',.50,seed=11,flare=.13); p.mantle(1.27,'4a4260','wool',.10,.022,.014)
        rags(p,'6a5a78',18,(.5,1.1),(.12,.34),4,'linen',.20)
        for S in 'LR': bracer(p,S,'b8b0a0','linen',.0,.60,.030,noise=.006); bracer(p,S,'3e3850','wool',.0,.95,.036,'sh')
        crown(p,15,4,cols=(VI,TE,RO),r=(.035,.105)); e=p.eye[0]; [shroom(p,(x,e[1]+y,z),r,r*.6,'head',c,axr(np.array([0,0,1.]),-t),.03,.8) for x,y,z,r,c,t in((.088,.045,.0,.034,VI,.9),(.082,.085,-.035,.045,TE,.7),(.074,.02,-.055,.028,RO,1.1),(.050,.115,-.01,.024,VI,.4))]
        q=p.eye[0]; p.blob(q+[0,0,.0085],(.0125,.0095,.008),'head','c8a8ff',glow=.75,rough=1,n=10) # one eye has gone the same colour as the grove
        p.lathe([(.10,-.03),(.125,0),(.10,.03)],(0,1.02,-.03),'hips','2a2028','leather',26,sq=(1.35,1.15)); [p.rod((-.17,.98,.10+.03*k),(-.18,.80,.12+.03*k),.010,.014,'hips',['7a9a5a','a88a5a'][k%2],'leather',5) for k in range(3)]
        g=grip(p); d=un(np.array([0,-.06,1.])); p.rod(g-d*.55,g+d*.95,.014,.017,'haR','6a4a34','bark',9); b=g+d*1.05; p.lathe([(.0,-.085),(.060,-.070),(.100,-.028),(.112,.020),(.104,.022),(.090,-.020),(.050,-.055),(.0,-.066)],b,'haR','5a5660','steel',20,rough=.4,metal=.8); p.lathe([(.0,.0),(.096,.0)],b+[0,.002,0],'haR','b8ff9a','linen',18,glow=.8,rough=.3)
    elif n=='sporeling': # somebody who lay down in the wrong place
        p=Person(muscle=-.2,fat=-.7,old=.4,curl=(.5,.6),shape={}); p.face('middleage_caucasian_male','grey',1,'2a2430',None,tone=(.60,.58,.74),bald=True,arms=True); dress(p,'4a4258','linen','2e2a38','1c1822',tail=.0,belt=None); rags(p,'3e3650',26,(.6,1.35),(.15,.5),5,'linen',.20)
        for q in p.S:
            if not q['skin'] and len(q['V']): m=np.clip(np.sin(q['V'][:,0:1]*37+q['V'][:,1:2]*29)*np.sin(q['V'][:,2:3]*41),0,1); q['C']=q['C']*(1-.5*m)+hexc('6a7a8a')*.5*m
        e=p.eye[0]; T_=axr(np.array([1.,0,0]),.16); p.lathe([(.0,.15),(.09,.135),(.165,.085),(.215,.01),(.208,-.018)],(0,e[1]+.045,-.015),'head','4a2f86','leather',26,T_,rough=.5); p.lathe([(.206,-.016),(.12,.012),(.06,.03)],(0,e[1]+.045,-.015),'head',VI,'linen',26,T_,glow=.62,rough=1); [p.blob((np.sin(a)*r,e[1]+.045+.150-.55*r+.02,-.015+np.cos(a)*r),(.020,.008,.020),'head','d8d0e8','linen',n=8) for a,r in((.4,.07),(1.9,.11),(3.3,.08),(4.6,.12),(5.6,.10))]
        crown(p,14,9,cols=(VI,TE),y=(.95,1.45),r=(.025,.07),arc=(.0,6.28)); [shroom(p,p.j['fa'+S]+np.array([0,.02,-.05]),.06,.036,'fa'+S,[VI,TE][k],axr(np.array([1.,0,0]),-1.),.03) for k,S in enumerate('LR')]
        for S in 'LR': bracer(p,S,'3e3650','linen',.0,.55,.028,noise=.010)
    elif n=='myra': # the mycologist: silver flyaway hair, goggles on her head, a violet-stained apron, a glass case at her side, a basket behind
        p=Person('female',old=.72,fat=-.2,muscle=.1,curl=(.5,.7),shape={**FEM,'nose/nose-hump-incr':.4}); p.face('old_caucasian_female','bluegreen',5,'a8a8a8','bob01','d4d6dc',tone=(1.,.94,.92),lash=1); hairback(p,.05); g_=np.random.default_rng(6); e=p.eye[0]
        [ribbon(p,(np.sin(a)*.085,e[1]+g_.uniform(.03,.10),np.cos(a)*.10-.02),[[0,0,0],[np.sin(a)*.05,.03,np.cos(a)*.05],[np.sin(a)*.10,g_.uniform(-.02,.05),np.cos(a)*.09],[np.sin(a)*.13,g_.uniform(-.09,.02),np.cos(a)*.11]],.009*np.linspace(1,.2,26)[:,None],'head','dadce2','fur',rough=.6) for a in g_.uniform(1.0,5.3,26)]
        dress(p,'7c7e86','linen','4a4652','2c2420',tail=.0,belt='3a2a24'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.80)&(V[:,1]<1.40)&~((abs(V[:,0])<.09)&(V[:,2]>0)),.026,5,'54485e','wool',hang=1); p.skirt(1.02,.34,.07,.026,8,.014,.04,0,None,'5a5664','wool',rows=12,seed=4); apron(p,'6a4a86','leather',1.26,.40)
        for S in 'LR': bracer(p,S,'7c7e86','linen',.0,.70,.030); bracer(p,S,'2c2420','leather',.0,.95,.034,'sh')
        [p.lathe([(.026,-.010),(.030,.002),(.022,.012)],(s*.036,e[1]+.082,.075),'head','8a6a3a','steel',16,axr(np.array([1.,0,0]),1.15),**GOLD) for s in(1,-1)]; [p.lathe([(.0,.006),(.024,.006)],(s*.036,e[1]+.082,.075),'head','8fe8f0','steel',14,axr(np.array([1.,0,0]),1.15),glow=.35,rough=.1) for s in(1,-1)]; p.lathe([(.098,-.008),(.102,0),(.098,.008)],(0,e[1]+.072,-.012),'head','3a2a24','leather',26,axr(np.array([1.,0,0]),-.12),sq=(1.0,1.14))
        p.lathe([(.055,0),(.058,.01),(.058,.17),(.050,.18)],(-.24,.80,.05),'hips','8ab0b8','steel',12,rough=.15,glow=.10); shroom(p,(-.24,.90,.05),.036,.024,'hips',TE,None,.06,.9); p.lathe([(.062,.175),(.062,.195),(.0,.20)],(-.24,.80,.05),'hips','8a6a3a','steel',12,**GOLD)
        p.lathe([(.11,0),(.14,.12),(.155,.27),(.148,.28),(.13,.12),(.10,.02)],(0,1.02,-.25),'chest','8a6a40','linen',18,rough=.95); [shroom(p,(x,1.31+y,-.25+z),r,r*.6,'chest',c,None,.05,.7) for x,y,z,r,c in((-.05,.02,.02,.05,VI),(.06,.0,-.02,.045,TE),(.0,.05,-.06,.055,RO),(.03,.06,.06,.035,VI))]
    elif n=='pell': # the lantern artisan: a big calm man, a brazier's cap, lenses on his chest, a lantern he is always finishing
        p=Person(muscle=.9,fat=.6,old=.5,curl=fist,shape={'head/head-square':.4}); p.face('middleage_african_male','brown',5,'1c1614','short03','2a2422',tone=(1.05,.98,.92)); p.beard('2a2422',.012,.05); dress(p,'5a6a6e','linen','3e3a40','241c18',tail=.40,belt='5a3c22'); apron(p,'5a4030','leather',1.28,.46); p.mantle(1.30,'8a5a34','wool',.04,.016,.012); e=p.eye[0]
        p.lathe([(.0,.098),(.06,.092),(.100,.050),(.108,.010),(.100,-.002)],(0,e[1]+.052,-.014),'head','6a4a30','leather',24,sq=(1.03,1.16)); p.lathe([(.104,.004),(.112,.014),(.104,.024)],(0,e[1]+.052,-.014),'head','a88040','steel',24,sq=(1.03,1.16),**GOLD)
        for S in 'LR': bracer(p,S,'5a6a6e','linen',.0,.45,.036); bracer(p,S,'4a3424','leather',.48,.97,.030)
        [p.lathe([(.0,.004),(.028,.004),(.032,.0)],(x,1.14+y,p.hullr(1.14)[0]+.055),'chest',c,'steel',14,axr(np.array([1.,0,0]),1.57),glow=.25,rough=.1) for x,y,c in((-.07,.03,'8fe8f0'),(.0,.0,'ffd890'),(.07,.03,'d0a0ff'))]
        g=grip(p); q=g+np.array([0,-.20,.03]); p.rod(g,q+[0,.09,0],.004,.004,'haR','4a4550','steel',5,**STEEL); p.lathe([(.050,0),(.056,.01),(.050,.02)],q-[0,.07,0],'haR','6a5a40','steel',12,**GOLD); p.lathe([(.056,0),(.030,.034),(.0,.045)],q+[0,.055,0],'haR','6a5a40','steel',12,**GOLD); p.lathe([(.042,-.05),(.048,0),(.040,.055)],q,'haR','7af0ff','linen',12,glow=.95,rough=1)
    elif n=='neve': # the wildlife researcher: small, quick, a moss-green hood, a net and far too many notes
        p=Person('female',old=.12,fat=-.4,muscle=.3,curl=fist,shape={**FEM}); p.face('young_asian_female','brown',3,'18120e','ponytail01','2a1c16',tone=(1.,.92,.84),lash=1); hairback(p,.035); dress(p,'6a6a50','linen','4a4434','2c2018',tail=.42,belt='4a3422'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.84)&(V[:,1]<1.38)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.024,5,'4a5a3c','leather',hang=1,rough=.75); p.mantle(1.27,'5a6e48','wool',.05,.030,.018); p.lathe([(.16,-.05),(.20,.0),(.17,.06),(.10,.07)],(0,1.40,-.07),'chest','5a6e48','wool',24,axr(np.array([1.,0,0]),-.5))
        for S in 'LR': bracer(p,S,'6a6a50','linen',.0,.6,.028); bracer(p,S,'3a2a1c','leather',.0,.95,.034,'sh'); bracer(p,S,'3a2a1c','leather',.60,.95,.026)
        [p.blob((-.17+.02*k,.94,.09-.05*k),(.045,.055,.022),'hips',['c8b890','8a6a4a','b8a880'][k%3],'linen',None,10,4.) for k in range(4)]; g=grip(p); p.rod(g+[0,-.75,.02],g+[0,.95,-.03],.012,.011,'haR','8a6a44','bark',8); p.lathe([(.125,-.006),(.133,0),(.125,.006)],g+[0,1.08,-.035],'haR','5a5660','steel',22,axr(np.array([1.,0,0]),1.57),**STEEL); p.lathe([(.125,0),(.09,.13),(.03,.24),(.0,.26)],g+[0,1.08,-.035],'haR','c8d0c8','linen',16,axr(np.array([1.,0,0]),-1.57),rough=1)
    else: # townspeople: g00 to g07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+390); C=[('5a5068','3a3444','8a6aa0'),('6a5a7a','40384c','7ab0b8'),('4a5a68','303a48','a08a5a'),('5c5a52','3c3a3a','9a6a9a'),('66547a','3a3048','6a9a90'),('54646a','343e48','c0905a'),('5a4a4e','3a3238','7a88b0'),('6c6474','443c50','8aa070')][k]; old=[.4,.10,.80,.45,.12,.28,.62,.90][k]; race=['caucasian','caucasian','caucasian','african','asian','caucasian','african','caucasian'][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.3,.7),muscle=g.uniform(.0,.7),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.6)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+f'_{race}_'+('female' if w else 'male'); hr=['short02','ponytail01','short01','bob01','short02','long01','short03','rehmanpolanski_hair_bun_brown'][k]; hc=['5a3a24','a86a3a','bcb8b0','18120e','14100e','c8a060','3a3430','d0ccc4'][k]
        p.face(sk,['brown','bluegreen','green','brownlight'][k%4],[5,2,6,3,2,3,7,4][k],hc,hr,hc,tone=[(.98,.92,.90),(1.,.94,.92),(.94,.90,.88),(1.1,1.0,.92),(1.,.90,.80),(1.,.94,.90),(1.05,.97,.9),(.96,.92,.90)][k],lash=w); dress(p,C[0],'wool',C[1],'2a2024',tail=.0 if w else .42,belt=None if w else '4a3430')
        if w: hairback(p,.04); p.skirt(1.03,.16,.10,.024,9,.018,.05,0,None,C[0],'wool',rows=15,seed=k); apron(p,C[2],'linen',1.10 if k!=5 else 1.24,.40); p.mantle(1.26,C[2],'wool',.06,.016,.012)
        else: p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.80)&(V[:,1]<1.38)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.026,5,C[2] if k in(2,6) else C[1],'leather' if k in(0,4) else 'wool',hang=1,rough=.75); k in(2,6) and p.mantle(1.28,C[2],'wool',.05,.016,.012)
        for S in 'LR': bracer(p,S,C[0],'wool',.05,.94 if w else .66,.028); not w and bracer(p,S,'2c2428','leather',.0,.95,.030,'sh')
        e=p.eye[0]
        if k in(0,3,7): p.lathe([(.0,.115),(.075,.105),(.125,.060),(.165,.005),(.158,-.012),(.10,.010)],(0,e[1]+.060,-.014),'head',['6a5284','4a7a86','7a5470'][k//3],'wool',26,axr(np.array([1.,0,0]),.06),sq=(1.,1.06)) # felt hats, and everybody knows what they look like
        elif k in(2,5): p.lathe([(.088,-.024),(.102,0),(.090,.026)],(0,e[1]+.055,-.014),'head',C[2],'linen',24,sq=(1.02,1.18))
        p.lathe([(.013,-.014),(.017,0),(.013,.014)],(.06,1.22,p.hullr(1.22)[4]+.04),'chest',TE if k%2 else VI,'linen',8,glow=.8,rough=1) # a bead of phosphor glass, so that nobody gets lost
        if k in(0,2,6): p.beard(hc,.010,[.05,0,.11,0,0,0,.04][k])
    return p
def fox(): # the Glimmerfox: a real fox, except where the light comes through
    h=.44; f,b=.21,-.24; B=bones(h,1,[0,.50,.27],[0,.62,.43],.062,f,b,[0,.47,-.32])
    C=[([0,.455,-.22],[0,.465,.04],.076,.082,'hips'),([0,.465,.04],[0,.450,.21],.086,.096,'chest'),([0,.42,.18],[0,.40,.24],.070,.058,'chest'),([0,.48,.25],[0,.59,.39],.080,.058,'neck'),([0,.43,.28],[0,.53,.38],.060,.048,'neck'),([0,.632,.435],[0,.632,.48],.062,.052,'head'),([0,.612,.51],[0,.592,.625],.034,.015,'head'),([.032,.62,.46],[.036,.605,.48],.034,.028,'head'),
       ([.055,.42,.21],[.062,.29,.19],.048,.030,'fuL'),([.062,.26,.19],[.062,.12,.21],.023,.016,'fmL'),([.062,.11,.21],[.062,.026,.22],.016,.018,'fdL'),([.062,.020,.23],[.062,.018,.255],.020,.016,'fdL'),
       ([.052,.44,-.25],[.062,.31,-.20],.064,.042,'buL'),([.062,.28,-.21],[.062,.16,-.30],.031,.018,'bmL'),([.062,.15,-.30],[.062,.030,-.26],.017,.018,'bdL'),([.062,.020,-.25],[.062,.018,-.225],.020,.016,'bdL'),
       ([0,.47,-.30],[0,.42,-.44],.030,.070,'tail'),([0,.42,-.44],[0,.36,-.62],.078,.082,'tail'),([0,.36,-.62],[0,.35,-.78],.074,.018,'tail'),([.040,.67,.44],[.060,.775,.425],.030,.008,'head')]
    def col(V,N,g):
        t=np.clip((N[:,1]*.6)+.4,0,1)[:,None]; c=hexc('4a5a86')*(1-t)+hexc('6a4a9a')*t; bl=np.clip(-N[:,1]*1.3-.1,0,1)[:,None]; c=c*(1-bl)+hexc('d8e0f0')*bl; leg=np.clip((.17-V[:,1])/.06,0,1)[:,None]; c=c*(1-leg)+hexc('241c34')*leg; tip=np.clip((-V[:,2]-.60)/.08,0,1)[:,None]*(V[:,1:2]>.2); c=c*(1-tip)+hexc('e8fbff')*tip; fc=(np.clip((V[:,2]-.47)/.05,0,1)*np.clip((.618-V[:,1])/.02,0,1))[:,None]; c=c*(1-fc)+hexc('e8ecf6')*fc
        return np.clip(c*g.uniform(.92,1.08,(len(V),1)),0,1)
    def ex(T,g):
        nose((0,.598,.640),(.012,.010,.010))(T,g)
        for i in range(26): # points of light along the back and in the tail
            z=.30-1.05*i/25; y=.545 if z>-.26 else .47+.30*(z+.26)*.6; T.blob((g.uniform(-.035,.035),y+g.uniform(-.004,.008),z),(.0075,)*3,'neck' if z>.24 else 'chest' if z>.0 else 'hips' if z>-.30 else 'tail','8ff4ff' if i%3 else 'd8b0ff','linen',None,6,glow=1.,rough=1)
        for s in(-1,1): T.blob((s*.058,.755,.436),(.010,.018,.005),'head','8ff4ff','linen',None,8,glow=.9,rough=1)
        for i in range(14): a=i*2.4; T.blob((np.sin(a)*.05,.355+np.cos(a)*.05,-.70-.05*(i%2)),(.011,.011,.018),'tail','b8faff','linen',None,6,glow=1.,rough=1)
    return sculpt('fox',B,C,.045,.0095,col,.008,ex,[(.036,.650,.492,.0095,'a8f8ff')],4)
def clicker(): # a glow beetle as big as a dog; a good one is the size of a thumb
    h=.46; f,b=.26,-.26; B=bones(h,1,[0,.44,.34],[0,.44,.52],.24,f,b,[0,.44,-.60])
    C=[([0,.44,-.50],[0,.50,-.10],.20,.265,'hips'),([0,.50,-.14],[0,.47,.16],.265,.215,'chest'),([0,.45,.24],[0,.43,.38],.185,.140,'neck'),([0,.42,.46],[0,.40,.56],.120,.085,'head'),
       ([.17,.42,.24],[.34,.52,.32],.042,.030,'fuL'),([.34,.52,.32],[.43,.24,.40],.030,.020,'fmL'),([.43,.24,.40],[.50,.03,.44],.020,.012,'fdL'),([.17,.42,-.30],[.36,.54,-.38],.046,.032,'buL'),([.36,.54,-.38],[.47,.25,-.50],.032,.021,'bmL'),([.47,.25,-.50],[.55,.03,-.58],.021,.012,'bdL')]
    def col(V,N,g):
        c=np.where((V[:,1]>.45)[:,None],hexc('2a2148'),hexc('14101e')); s=np.clip(np.sin(V[:,0]*52)*.5+.5,0,1)[:,None]*(V[:,1:2]>.5); return np.clip(c*(1+.5*s)*g.uniform(.94,1.06,(len(V),1)),0,1)
    def ex(T,g):
        for z in np.linspace(-.60,.10,16): y=.44+.29*np.sqrt(max(0,1-((z+.18)/.47)**2)); T.blob((0,y-.008,z),(.010,.012,.028),'hips' if z<-.12 else 'chest','8fe8ff','linen',None,6,glow=.9,rough=1) # the seam of the wing cases
        for s in(-1,1):
            for i in range(7): z=-.50+.09*i; r=np.sqrt(max(0,1-((z+.18)/.47)**2)); T.blob((s*.20*r,.45+.19*r,z),(.022,.012,.026),'hips' if z<-.12 else 'chest',['b088ff','8fe8ff'][i%2],'linen',axr(np.array([0,0,1.]),-s*.8),8,glow=.75,rough=1)
            P=[(s*.05,.40,.60),(s*.13,.39,.70),(s*.12,.37,.82),(s*.03,.355,.89)]; [T.rod(P[i],P[i+1],.026-.007*i,.019-.0065*i,'head','4a2a3a','bone',8,rough=.3) for i in range(3)]
            A=[(s*.05,.50,.56),(s*.12,.62,.66),(s*.20,.66,.80)]; [T.rod(A[i],A[i+1],.008,.005,'head','2a2148','bone',5) for i in range(2)]; T.blob(A[2],(.018,)*3,'head','b088ff','linen',None,8,glow=1.,rough=1)
            M=[(s*.20,.44,-.03),(s*.42,.55,-.02),(s*.53,.26,-.02),(s*.60,.03,-.03)]; [T.rod(M[i],M[i+1],.032-.008*i,.024-.007*i,'fuL' if s>0 else 'fuR','14101e','bone',7) for i in range(3)]
        for k,(x,z,r) in enumerate(((.10,-.40,.085),(-.08,-.30,.065),(.04,-.52,.05),(-.14,-.10,.05))): shroom(T,(x,.70-.10*abs(x)-(.10 if z<-.35 else 0),z),r,r*.6,'hips',['b088ff','ff9ad0'][k%2],None,.07,.7) # it is not well
    return sculpt('clicker',B,C,.04,.0135,col,.003,ex,[(.085,.475,.545,.020,'ffb0e0')],6)
if __name__=='__main__':
    for n in sys.argv[1:]:
        p={'fox':fox,'clicker':clicker}[n]() if n in('fox','clicker') else who9(n)
        if n not in('fox','clicker'): p.S[:]=[q for q in p.S if len(q['K'])]
        p.save(n,OUT); print(n,sum(len(q['F']) for q in p.S))
