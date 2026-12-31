"""The people and creatures of the Azure Archipelago: Marisol Quay who kept the tide, Jem who came home, the wreck spirits, Captain Neris, Odo, Leena, the townspeople of Saltwind Harbor; the reef stalker, the turtle and the gull."""
import sys,math
from bcast import *
from beasts import sculpt,bones,coat,nose
def horn(p,c,d,L,r0,r1,bone,col='b07a48',n=16): # a trumpet: a narrow end at c, wide open in the direction d
    c=np.array(c,float); d=un(np.array(d,float)); u=un(np.cross(d,[.1,1,.2])); v=np.cross(d,u); P=[(c+d*L*a,c+d*L*b,r0+(r1-r0)*a**2.2,r0+(r1-r0)*b**2.2) for a,b in zip(np.linspace(0,1,8)[:-1],np.linspace(0,1,8)[1:])]; [p.rod(a,b,x,y,bone,col,'steel',n,rough=.42,metal=.75) for a,b,x,y in P]; p.blob(c+d*L*.985,(r1*.86,)*3 if False else (r1*.80,r1*.80,.006),bone,'0a0806','linen',np.stack([u,v,d],1),12,rough=1)
def pick(p,bone='haR',L=(.55,.80),s=1.):
    g=grip(p); d=un(np.array([0,-.08,1.])); p.rod(g-d*L[0],g+d*L[1],.018,.017,bone,'6a4a30','bark',9); h=g+d*(L[1]-.05); up=np.array([0,1.,0.]); 
    for q in(1,-1): A=[h,h+up*q*.16*s+d*.01,h+up*q*.31*s-d*.05,h+up*q*.42*s-d*.13]; [p.rod(A[i],A[i+1],[.030,.026,.018][i],[.026,.018,.003][i],bone,'8a8884','steel',7,rough=.4,metal=.8) for i in range(3)]
    p.rod(h-d*.05,h+d*.05,.036,.036,bone,'5a5654','steel',8,metal=.7,rough=.5)
def cap(p,col='6a4a30',lamp=True,lit=True): # a miner's cap of boiled leather with a little lamp
    e=p.eye[0]; p.lathe([(.0,.128),(.05,.120),(.092,.082),(.108,.026),(.110,-.004),(.135,-.016),(.132,-.024),(.10,-.008)],(0,e[1]+.050,-.012),'head',col,'leather',26,sq=(1.,1.14),rough=.7)
    if lamp: q=np.array([0,e[1]+.098,.112]); p.lathe([(.020,-.02),(.026,0),(.020,.02)],q,'head','b08040','steel',12,axr(np.array([1.,0,0]),1.57),**GOLD); p.blob(q+[0,0,.022],(.017,.017,.010),'head','ffd890' if lit else '2a2420',glow=.9 if lit else 0,rough=1,n=10)
def gems(p,g_,y,n,cols,bone,k=1.):
    for i in range(n): a=g_.uniform(0,6.28); q=p.hullr(y)[int(a/6.283*72)%72]; d=un(np.array([np.sin(a),g_.uniform(-.1,.9),np.cos(a)])); b=np.array([np.sin(a)*q,y+g_.uniform(-.08,.08),np.cos(a)*q]); p.rod(b-d*.03,b+d*g_.uniform(.10,.22)*k,g_.uniform(.022,.040)*k,.004,bone,cols[i%len(cols)],'steel',6,rough=.15,glow=.35)
def straw(p,col='d8bc80',band='2a64a0',r=.21): # a wide straw hat
    e=p.eye[0]; p.lathe([(.0,.140),(.06,.134),(.092,.100),(.104,.040),(.108,.012),(r*.8,.002),(r,-.014),(r*.98,-.020),(.10,-.004)],(0,e[1]+.050,-.012),'head',col,'linen',28,axr(np.array([1.,0,0]),-.08),sq=(1.,1.10),rough=.9); p.lathe([(.108,.014),(.112,.030),(.106,.046)],(0,e[1]+.050,-.012),'head',band,'linen',26,axr(np.array([1.,0,0]),-.08),sq=(1.,1.12))
def barn(p,g_,y,n,bone,cols=('d8d4c4','b8c0b4','e8b0a0')): # barnacles and small shells
    for i in range(n): a=g_.uniform(0,6.28); y_=y+g_.uniform(-.12,.12); q=p.hullr(y_)[int(a/6.283*72)%72]+.02; c=np.array([np.sin(a)*q,y_,np.cos(a)*q]); d=un(np.array([np.sin(a),.2,np.cos(a)])); r=g_.uniform(.010,.024); p.rod(c-d*.012,c+d*r*1.2,r,r*.45,bone,cols[i%len(cols)],'bone',7,rough=.8)
def who12(n):
    fist=(.95,1.15)
    if n=='marisol': # forty years a harbour mistress: a blue coat with brass on it, wet to the waist, and a boathook with a great key for a head
        p=Person('female',old=.86,fat=-.1,muscle=.4,curl=fist,shape={'nose/nose-hump-incr':.3,'mouth/mouth-angles-down':.3}); p.face('old_caucasian_female','bluegreen',5,'c8ccc8','rehmanpolanski_hair_bun_brown','d8dcd8',tone=(1.0,.92,.86),lash=1); hairback(p,.03); dress(p,'c8c4b4','linen','2e4a5a','2a2420',tail=.0,belt='3a2a20'); p.skirt(1.02,.10,.12,.026,11,.026,.06,0,None,'2c4454','wool',rows=14,seed=12)
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR'],RI['thL'],RI['thR']])&(V[:,1]>.52)&(V[:,1]<1.40)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.034,6,'1f3f68','wool',hang=1,rough=.8); p.cloak(.16,1.44,'24507a','wool',.52,seed=31,flare=.14); p.mantle(1.30,'1a3558','wool',.09,.024,.018); rags(p,'3a6a72',12,(.42,.9),(.12,.30),4,'linen',.2)
        for S in 'LR': bracer(p,S,'1f3f68','wool',.0,.86,.036); bracer(p,S,'c8a050','steel',.84,.93,.040); bracer(p,S,'e0dccc','linen',.93,1.,.034); p.lathe([(.0,.030),(.05,.024),(.078,.0),(.070,-.012)],p.j['ua'+S]+[0,.075,0],'ua'+S,'c8a050','steel',16,**GOLD)
        for k in range(5): [p.blob((s*.062,1.30-.085*k,p.hullr(1.30-.085*k)[3 if s>0 else 69]+.035),(.014,.014,.008),'chest' if k<4 else 'hips','d8b058','steel',n=10,**GOLD) for s in(1,-1)]
        barn(p,np.random.default_rng(6),.70,26,'hips'); barn(p,np.random.default_rng(7),.95,10,'hips'); e=p.eye[0]; [p.blob(q+[0,0,.0085],(.0125,.0085,.008),'head','c8f4f0',glow=.35,rough=.6,n=10) for q in(p.eye[0],p.eye[0]*[-1,1,1])]
        p.lathe([(.0,.120),(.07,.114),(.118,.082),(.122,.050),(.104,.030),(.104,.006),(.122,-.004),(.10,-.012)],(0,e[1]+.052,-.012),'head','1a3558','wool',26,axr(np.array([1.,0,0]),-.10),sq=(1.,1.12)); p.lathe([(.105,.008),(.110,.020),(.106,.032)],(0,e[1]+.052,-.012),'head','c8a050','steel',26,axr(np.array([1.,0,0]),-.10),sq=(1.,1.12),**GOLD)
        g=grip(p); d=un(np.array([0,-.05,1.])); p.rod(g-d*.62,g+d*.86,.017,.016,'haR','7a5a3a','bark',9); h=g+d*.88; up=np.array([0,1.,0]); p.rod(h-d*.06,h+d*.24,.024,.014,'haR','c8a050','steel',10,**GOLD); [p.rod(h+d*a,h+d*a+up*L_,.017,.017,'haR','c8a050','steel',8,**GOLD) for a,L_ in((.10,.13),(.17,.10),(.23,.15))]; [p.rod(h-d*.10+np.array([math.cos(a)*.085,math.sin(a)*.085,0])*1.,h-d*.10+np.array([math.cos(a+.7)*.085,math.sin(a+.7)*.085,0]),.013,.013,'haR','c8a050','steel',7,**GOLD) for a in np.linspace(0,6.283,10)[:-1]]
    elif n=='jem': # her son, twenty-seven: a beard that he is proud of, a sea jacket, a bag with a small pocket on the inside
        p=Person(old=.24,fat=-.1,muscle=.55,curl=(.5,.6),shape={}); p.face('young_caucasian_male','bluegreen',3,'8a5a32','short02','8a5a32',tone=(1.04,.90,.80)); p.beard('8a5a32',.014,.05); dress(p,'9f9c91','linen','3a4a5a','2a2420',tail=.60,belt='4a3222'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.84)&(V[:,1]<1.40)&~((abs(V[:,0])<.08)&(V[:,2]>0)),.026,5,'2a5a80','wool',hang=1); p.mantle(1.30,'b04a34','wool',.02,.018,.014)
        for S in 'LR': bracer(p,S,'2a5a80','wool',.0,.80,.032); bracer(p,S,'9f9c91','linen',.80,.92,.028)
        p.rod((-.14,1.34,-.10),(.17,.92,-.20),.018,.018,'chest','6a4a30','leather',8); p.blob((.16,.94,-.22),(.13,.17,.10),'hips','8a7a5a','linen',None,14,2.6)
    elif n=='wreckser': # someone who did not come ashore: a drowned sailor, blue as a shell, with the sea still running out of his coat
        p=Person(muscle=.5,fat=-.9,old=.6,curl=(.5,.6),shape={'head/head-rectangular':.4}); p.face('old_caucasian_male','bluegreen',1,'2a4a44','long01','2e5a50',tone=(.42,.66,.66),arms=True); hairback(p,.03); p.beard('2a4a44',.012,.16); dress(p,'4a6a68','linen','2a4046','18282c',tail=.38,belt='2a2a24'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR'],RI['thL'],RI['thR']])&(V[:,1]>.55)&(V[:,1]<1.40)&~((abs(V[:,0])<.09)&(V[:,2]>0)),.030,6,'2c4a50','leather',hang=1); g_=np.random.default_rng(19)
        rags(p,'3a6a5a',26,(.35,1.30),(.14,.42),4,'linen',.25); rags(p,'5a8a6a',12,(1.0,1.42),(.2,.5),3,'linen',.12); barn(p,g_,1.15,20,'chest'); barn(p,g_,.85,14,'hips')
        for S in 'LR': bracer(p,S,'2c4a50','leather',.0,.7,.034); bracer(p,S,'c89a80','bone',.55,.72,.044)
        [p.blob(q+[0,0,.010],(.017,.013,.010),'head','9affea',glow=.95,rough=1,n=10) for q in(p.eye[0],p.eye[0]*[-1,1,1])]; p.blob((.03,1.18,p.hullr(1.18)[2]+.01),(.055,.085,.03),'chest','7af4e0',glow=.6,rough=1,n=12)
        for s in(1,-1): c=p.j['ua'+('L' if (p.j['uaL'][0]>0)==(s>0) else 'R')]; [p.rod(c+[s*.02,.06,-.02],c+[s*(.10+.05*k),.16+.06*k,-.06+.05*k],.020,.008,'ua'+('L' if (p.j['uaL'][0]>0)==(s>0) else 'R'),['e08a78','f0b0a0'][k%2],'bone',7) for k in range(3)]
        g=grip(p); d=un(np.array([0,-.05,1.])); p.rod(g-d*.10,g+d*.12,.018,.016,'haR','3a2a20','bark',8); P_=[g+d*.12,g+d*.36+[0,.02,0],g+d*.60+[0,.08,0],g+d*.76+[0,.16,0]]; [p.rod(P_[i],P_[i+1],[.030,.034,.030][i],[.034,.030,.004][i],'haR','6a8a84','steel',7,metal=.6,rough=.6) for i in range(3)]
    elif n=='neris': # Captain Neris: tall, weather-brown, a long sea coat, a braid, a spyglass
        p=Person('female',old=.46,fat=-.1,muscle=.5,curl=(.7,.8),shape={**FEM}); p.face('middleage_african_female','brownlight',4,'1c1614','ponytail01','2a201a',tone=(1.02,.92,.84),lash=1); hairback(p,.02); dress(p,'a5a296','linen','34444e','2a2018',tail=.0,belt='8a3a28'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR'],RI['thL'],RI['thR']])&(V[:,1]>.44)&(V[:,1]<1.40)&~((abs(V[:,0])<.09)&(V[:,2]>0)),.030,6,'2f6a7a','wool',hang=1); p.mantle(1.31,'d8c070','wool',.02,.016,.012)
        for S in 'LR': bracer(p,S,'2f6a7a','wool',.0,.84,.032); bracer(p,S,'d8b058','steel',.82,.90,.036)
        for k in range(4): [p.blob((s*.095,1.28-.10*k,p.hullr(1.28-.10*k)[4 if s>0 else 68]+.03),(.012,.012,.008),'chest','d8b058','steel',n=10,**GOLD) for s in(1,-1)]
        e=p.eye[0]; p.lathe([(.0,.120),(.08,.112),(.112,.07),(.108,.03),(.165,.012),(.175,.004),(.16,-.004),(.10,.0)],(0,e[1]+.050,-.012),'head','24424e','leather',26,axr(np.array([1.,0,0]),-.10),sq=(1.22,.95)); g=grip(p); p.rod(g+[0,-.08,0],g+[0,.10,0],.024,.028,'haR','c8a050','steel',12,**GOLD); p.rod(g+[0,.10,0],g+[0,.26,0],.032,.032,'haR','5a3a28','leather',12)
    elif n=='odo': # the shipwright: round, sixty, sawdust in his beard, a leather apron full of pegs
        p=Person(muscle=.7,fat=.8,old=.62,curl=fist,shape={}); p.face('middleage_caucasian_male','brown',4,'9a7a5a','short01','8a6a4a',tone=(1.06,.88,.78),bald=False); p.beard('b09a80',.020,.10); dress(p,'948e7c','linen','4a5058','2a2018',tail=.62,belt='5a3a22'); apron(p,'7a5434','leather',1.18,.40)
        for S in 'LR': bracer(p,S,'948e7c','linen',.0,.45,.036)
        [p.rod((-.10+.04*k,.94,p.hullr(.94)[0]+.055),(-.10+.04*k,1.05,p.hullr(1.0)[0]+.055),.008,.008,'hips','d8c090','bark',6) for k in range(6)]; e=p.eye[0]; p.lathe([(.0,.112),(.06,.108),(.098,.08),(.108,.03),(.110,.006),(.10,.0)],(0,e[1]+.052,-.014),'head','2a64a0','wool',24,axr(np.array([1.,0,0]),-.12),sq=(1.,1.14))
        g=grip(p); d=un(np.array([0,-.05,1.])); p.rod(g-d*.12,g+d*.24,.016,.015,'haR','8a6a42','bark',8); h=g+d*.26; p.rod(h+[0,-.08,0],h+[0,.08,0],.040,.040,'haR','a88a5a','bark',10)
    elif n=='leena': # fisher and diver: thirty, short wet hair, goggles, a net bag, a knife that she found again
        p=Person('female',old=.26,fat=-.4,muscle=.65,curl=(.5,.6),shape={**FEM}); p.face('young_asian_female','brown',3,'14181c','short04','1c2428',tone=(1.02,.90,.78),lash=1); dress(p,'2a7a7a','linen','28484e','1c2a2e',tail=.62,belt='d8b058'); p.shell(lambda V,d:np.isin(d,[RI['chest']])&(V[:,1]>1.02)&(V[:,1]<1.36),.014,4,'1f5a62','leather',hang=0,rough=.5)
        for S in 'LR': bracer(p,S,'1f5a62','leather',.45,.9,.022)
        e=p.eye[0]; p.lathe([(.096,-.014),(.104,0),(.096,.014)],(0,e[1]+.070,-.012),'head','3a2a20','leather',24,axr(np.array([1.,0,0]),-.14),sq=(1.,1.16)); [p.lathe([(.024,-.012),(.034,0),(.024,.012)],(s*.036,e[1]+.082,.104),'head','c8a050','steel',14,axr(np.array([1.,0,0]),1.30),**GOLD) for s in(1,-1)]; [p.blob((s*.036,e[1]+.084,.110),(.026,.026,.006),'head','7ad8e0',glow=.2,rough=.1,n=10) for s in(1,-1)]
        p.blob((.19,.86,-.02),(.085,.13,.085),'hips','8a7a5a','linen',None,12,2.4); p.rod((-.19,.98,.04),(-.20,.76,.02),.018,.010,'hips','6a5a4a','leather',7); p.mantle(1.30,'e0c878','linen',.0,.012,.010)
    else: # townspeople: i00 to i07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+630); C=[('a5a296','36424c','1f4a76'),('9fa5a5','667176','2a6671'),('949185','36383b','263b4e'),('aba294','4e423b','944e36'),('99a2a5','2a333b','1f5a66'),('b1ab9c','5a666a','425a82'),('889194','323538','42362a'),('9f9991','424247','36425e')][k]; old=[.35,.14,.84,.45,.14,.30,.60,.90][k]; race=['african','caucasian','caucasian','african','caucasian','asian','african','caucasian'][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.4,.5),muscle=g.uniform(.2,.9),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.6)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+f'_{race}_'+('female' if w else 'male'); hr=['short02','ponytail01','short01','long01','short03','long01','short02','rehmanpolanski_hair_bun_brown'][k]; hc=['1c1614','b08a50','c8c4bc','14100e','8a5a32','1c1816','4a4440','d8d4cc'][k]
        p.face(sk,['brown','bluegreen','bluegreen','brown'][k%4],[4,2,6,3,2,3,6,4][k],hc,hr,hc,tone=[(1.06,.96,.88),(1.06,.90,.80),(1.04,.90,.82),(1.08,.98,.90),(1.06,.90,.80),(1.02,.90,.80),(1.0,.92,.84),(1.02,.90,.82)][k],lash=w); dress(p,C[0],'linen',C[2] if w else C[1],'5a4030',tail=.0 if w else .62,belt=None if w else ['8a3a28','','5a3a22','','c8a050','','5a3a22'][k])
        if w: hairback(p,.04); p.skirt(1.03,.24,.10,.024,9,.018,.05,0,None,C[2],'linen',rows=13,seed=k+3); k in(3,7) and apron(p,'aba89f','linen',1.10,.38); p.mantle(1.27,['','9c5239','','bbb4a5','','9c8351','','6b7895'][k],'linen',.03,.016,.012)
        else: p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.84)&(V[:,1]<1.38)&~((abs(V[:,0])<.07)&(V[:,2]>0)),.022,5,C[2],'linen' if k in(0,4) else 'wool',hang=1,rough=.8)
        for S in 'LR': bracer(p,S,C[0],'linen',.0,.55 if k%3 else .85,.030)
        if k in(0,5): straw(p,band=C[2])
        elif k==3: straw(p,'e8dcc0','c86a4a',.23)
        elif k in(2,6): e=p.eye[0]; p.lathe([(.0,.112),(.06,.108),(.098,.08),(.106,.03),(.110,.004),(.10,-.004)],(0,e[1]+.052,-.014),'head',C[2],'wool',24,axr(np.array([1.,0,0]),-.12),sq=(1.,1.14))
        elif k==1: e=p.eye[0]; p.lathe([(.088,-.024),(.102,0),(.090,.026)],(0,e[1]+.055,-.014),'head','c86a4a','linen',24,sq=(1.02,1.18))
        if k in(4,7): p.lathe([(.15,-.05),(.19,.0),(.165,.06),(.10,.07)],(0,1.40,-.07),'chest','c86a4a' if k==4 else C[2],'linen',24,axr(np.array([1.,0,0]),-.5))
        if k in(2,6): p.beard(hc,.012,[0,0,.12,0,0,0,.04][k])
    return p
def reefer(): # a crab as long as a boat, with a reef growing on it. It used to wait for fish
    h=.42; f,b=.26,-.22; B=bones(h,1,[0,.44,.34],[0,.44,.50],.12,f,b,[0,.44,-.42])
    C=[([0,.44,-.24],[0,.47,.06],.215,.265,'hips'),([0,.47,.06],[0,.44,.32],.265,.190,'chest'),([-.20,.43,-.04],[.20,.43,-.04],.190,.190,'chest'),([0,.42,.40],[0,.41,.52],.120,.080,'head'),([0,.42,-.38],[0,.38,-.52],.120,.070,'tail'),
       ([.17,.40,.36],[.42,.42,.56],.058,.070,'head'),([.42,.42,.56],[.40,.42,.86],.098,.128,'head'),([.45,.44,.92],[.38,.44,1.20],.070,.018,'head'),([.32,.42,.92],[.31,.43,1.12],.048,.014,'head'),
       ([.22,.40,.18],[.50,.60,.26],.046,.036,'fuL'),([.50,.60,.26],[.68,.28,.32],.036,.026,'fmL'),([.68,.28,.32],[.80,.03,.36],.026,.010,'fdL'),([.22,.40,-.14],[.50,.60,-.24],.046,.036,'buL'),([.50,.60,-.24],[.68,.28,-.34],.036,.026,'bmL'),([.68,.28,-.34],[.80,.03,-.42],.026,.010,'bdL')]
    def col(V,N,g):
        s=np.clip(np.sin(V[:,0]*26+V[:,2]*20)*np.sin(V[:,2]*31)*3,0,1)[:,None]; c=hexc('1f5a62')*(1-s)+hexc('2e7c80')*s; u=np.clip(N[:,1],0,1)[:,None]; c=c*(1-u*.35)+hexc('5ab0a0')*u*.35; q=np.clip(-N[:,1]*1.4,0,1)[:,None]; c=c*(1-q)+hexc('d8c8a8')*q; l=np.clip((np.abs(V[:,0])-.44)*8,0,1)[:,None]*(V[:,2:3]<.5); c=c*(1-l)+hexc('e07a50')*l; cl=np.clip((V[:,2]-.80)*7,0,1)[:,None]; c=c*(1-cl)+hexc('f0906a')*cl; return np.clip(c*g.uniform(.88,1.10,(len(V),1)),0,1)
    def ex(T,g):
        for s in(-1,1):
            for z,z2,bn in((.06,.06,'fu'),(-.03,-.10,'bu')): M=[(s*.24,.40,z),(s*.54,.62,z2),(s*.74,.30,z2*1.3),(s*.86,.03,z2*1.5)]; [T.rod(M[i],M[i+1],.040-.010*i,.031-.010*i,bn+('L' if s>0 else 'R'),'c86a48','bone',7) for i in range(3)]
            T.rod((s*.07,.48,.46),(s*.09,.62,.54),.016,.013,'head','2e7c80','bone',7); T.blob((s*.09,.635,.55),(.030,.030,.028),'head','aef8e8','steel',None,9,glow=.75,rough=.2)
        for i in range(16):
            z=g.uniform(-.34,.24); x=g.uniform(-.26,.26); y=.66-.9*x*x-.25*abs(z); m=i%4; c_=['f07a6a','f0b050','d86aa8','e8e0c8'][m]
            if m==3: T.blob((x,y,z),(.05,.035,.05),'chest' if z>0 else 'hips',c_,'bone',None,8)
            else: [T.rod((x,y-.04,z),(x+g.uniform(-.09,.09),y+g.uniform(.10,.24),z+g.uniform(-.08,.06)),.026,.012,'chest' if z>0 else 'hips',c_,'bone',6) for _ in range(3)]
    return sculpt('reefer',B,C,.036,.0150,col,.004,ex,None,9)
def turtle(): # she has been walking since the spring. She is not worried
    h=.20; f,b=.24,-.22; B=bones(h,1,[0,.22,.30],[0,.24,.44],.07,f,b,[0,.16,-.34])
    C=[([0,.23,-.20],[0,.25,.06],.200,.250,'hips'),([0,.25,.06],[0,.23,.24],.250,.170,'chest'),([-.16,.21,-.02],[.16,.21,-.02],.170,.170,'chest'),([0,.21,.30],[0,.25,.42],.075,.066,'neck'),([0,.26,.44],[0,.245,.54],.075,.046,'head'),([0,.16,-.36],[0,.12,-.44],.036,.012,'tail'),
       ([.20,.16,.22],[.40,.13,.26],.060,.050,'fuL'),([.40,.13,.26],[.52,.07,.18],.048,.036,'fmL'),([.52,.07,.18],[.62,.03,.06],.036,.014,'fdL'),([.16,.15,-.22],[.28,.11,-.32],.056,.044,'buL'),([.28,.11,-.32],[.34,.06,-.42],.042,.032,'bmL'),([.34,.05,-.42],[.38,.03,-.50],.030,.012,'bdL')]
    def col(V,N,g):
        s=np.clip((np.sin(V[:,0]*22)*np.sin(V[:,2]*19+1)+.2)*4,0,1)[:,None]; shell=np.clip((V[:,1]-.20)*16,0,1)[:,None]*np.clip((.30-np.abs(V[:,2]-.0))*14,0,1)[:,None]*np.clip((.27-np.abs(V[:,0]))*18,0,1)[:,None]; c=hexc('6a8a5a')*(1-s)+hexc('8aa872')*s; q=np.clip(-N[:,1],0,1)[:,None]; c=c*(1-q)+hexc('e0d8a8')*q; sh=hexc('5a4028')*(1-s)+hexc('a87a40')*s; c=c*(1-shell)+sh*shell; return np.clip(c*g.uniform(.92,1.08,(len(V),1)),0,1)
    def ex(T,g): [T.blob((x,.475-1.1*x*x-.75*z*z,z),(.060,.016,.060),'chest' if z>0 else 'hips',['8a6236','74502c'][i%2],'bone',None,6) for i,(x,z) in enumerate(((0,.13),(0,0),(0,-.13),(.12,.07),(-.12,.07),(.12,-.07),(-.12,-.07)))]
    return sculpt('turtle',B,C,.032,.0100,col,.002,ex,[(.052,.285,.490,.0110,'1a1410')],8)
def gull(): # he has eaten a trouser
    h=.20; f,b=.03,-.03; B=bones(h,1,[0,.32,.12],[0,.40,.17],.035,f,b,[0,.24,-.14])
    C=[([0,.24,-.10],[0,.27,.05],.070,.082,'hips'),([0,.27,.04],[0,.31,.10],.078,.056,'chest'),([0,.33,.11],[0,.385,.15],.040,.036,'neck'),([0,.405,.16],[0,.402,.185],.042,.034,'head'),([0,.23,-.14],[0,.22,-.27],.046,.022,'tail'),([.062,.29,.05],[.070,.255,-.10],.036,.030,'chest'),([.070,.255,-.10],[.030,.235,-.26],.030,.010,'chest'),
       ([.032,.21,.0],[.036,.12,.01],.024,.010,'buL'),([.036,.12,.01],[.036,.06,.0],.0095,.0085,'bmL'),([.036,.06,.0],[.036,.012,.015],.0085,.0085,'bdL')]
    def col(V,N,g): c=np.tile(hexc('f2f2ee'),(len(V),1)); w=np.clip((np.abs(V[:,0])-.045)*40,0,1)[:,None]*(V[:,1:2]>.20)*(V[:,2:3]<.08)+np.clip((V[:,1:2]-.315)*30,0,1)*(V[:,2:3]<.06); w=np.clip(w,0,1); c=c*(1-w)+hexc('8a98a4')*w; t=np.clip((-.19-V[:,2])*20,0,1)[:,None]*(np.abs(V[:,0:1])>.02); c=c*(1-t)+hexc('20242a')*t; l=np.clip((.155-V[:,1])*30,0,1)[:,None]*(V[:,2:3]>-.1); c=c*(1-l)+hexc('e8a050')*l; return np.clip(c*g.uniform(.96,1.04,(len(V),1)),0,1)
    def ex(T,g):
        T.rod((0,.400,.20),(0,.388,.262),.014,.008,'head','f0b040','bone',7); T.rod((0,.388,.258),(0,.370,.268),.008,.003,'head','d85a30','bone',6)
        for s in(-1,1): [T.rod((s*.036,.012,.015),(s*(.036+.022*q),.008,.062),.007,.004,'bdL' if s>0 else 'bdR','e8a050','bone',5) for q in(-1,0,1)]
    return sculpt('gull',B,C,.020,.0056,col,.002,ex,[(.031,.412,.186,.0056,'e8d050')],7)
if __name__=='__main__':
    B_={'reefer':reefer,'turtle':turtle,'gull':gull}
    for n in sys.argv[1:]:
        p=B_[n]() if n in B_ else who12(n)
        if n not in B_: p.S[:]=[q for q in p.S if len(q['K'])]
        p.save(n,OUT); print(n,sum(len(q['F']) for q in p.S))
