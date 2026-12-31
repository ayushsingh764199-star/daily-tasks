"""The people and creatures of the Golden Savanna: Sefu Amani who stopped the drum, Jabari, Amara, Kito, the townspeople of Sunward Camp; the antelope, the giraffe, the lion, the jackal and the stork."""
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
def drum(p,c,r,h,bone,ax=None,skin='d8c4a0'): # a drum of dark wood, with a skin and cords
    c=np.array(c,float); R_=ax if ax is not None else np.eye(3); p.lathe([(r*.80,-h/2),(r*1.0,-h*.30),(r*1.04,h*.10),(r*.98,h/2-.01)],c,bone,'6a3a22','bark',28,R_,rough=.7); p.lathe([(.0,h/2+.004),(r*.6,h/2+.004),(r*.98,h/2),(r*1.05,h/2-.03),(r*1.03,h/2-.05)],c,bone,skin,'leather',28,R_,rough=.8)
    for k in range(12): a=k/12*6.283; b=a+.26; p.rod(c+R_@np.array([math.sin(a)*r*1.05,h/2-.03,math.cos(a)*r*1.05]),c+R_@np.array([math.sin(b)*r*.86,-h*.42,math.cos(b)*r*.86]),.006,.006,bone,'c8b088','linen',5)
    p.lathe([(r*1.0,h*.02),(r*1.07,h*.06),(r*1.0,h*.10)],c,bone,'b03a28','linen',28,R_)
def beads(p,y,r,cols,bone='chest',z=.0,n=26,w=.014,t=.35):
    for k in range(n): a=k/n*6.283; p.blob((math.sin(a)*r,y-t*max(0,math.cos(a))*r*.9,math.cos(a)*r*.92+z),(w,w,w),bone,cols[k%len(cols)],'bone',n=7,rough=.5)
def wrap(p,col,edge,y0=.62,y1=1.40,side=1): # one long cloth over one shoulder
    p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['thL'],RI['thR']])&(V[:,1]>y0)&(V[:,1]<y1)&(V[:,1]<1.30+side*V[:,0]*1.4),.026,6,col,'wool',hang=1,rough=.9); p.rod((-side*.16,1.10,.13),(side*.13,1.43,.02),.022,.020,'chest',edge,'linen',8); p.rod((side*.13,1.43,.0),(-side*.14,1.08,-.16),.022,.020,'chest',edge,'linen',8)
def who13(n):
    fist=(.95,1.15)
    if n=='sefu': # fifty, all sinew, a brown cloth that used to be red, and a drum as heavy as a calf on his back; in his hand the great beater
        p=Person(muscle=.85,fat=-.8,old=.62,curl=fist,shape={'mouth/mouth-angles-down':.3}); p.face('old_african_male','brown',5,'8a8680','short01','8a8680',tone=(.96,.88,.82),arms=True); p.beard('9a9690',.010,.05); dress(p,'5a3a2a','linen','3e2a20','2a1c14',tail=.40,belt='6a4426'); wrap(p,'6a4030','8a4a30',.50,1.40); p.cloak(.22,1.40,'5a382a','wool',.46,seed=41,flare=.10); rags(p,'7a4a34',10,(.45,1.0),(.10,.26),4,'linen',.2)
        drum(p,(0,1.18,-.36),.235,.52,'chest',axr(np.array([1.,0,0]),1.30)); beads(p,1.435,.105,['b03a28','d8c8a0','2a1c14']); beads(p,1.40,.125,['8a5a34','6a4426'],n=30,w=.012)
        for S in 'LR': bracer(p,S,'6a4426','leather',.62,.92,.024); [p.lathe([(.050,-.010),(.060,0),(.050,.010)],p.j['sh'+S]+[0,-.18-.03*k,0],'sh'+S,'b87a40','steel',14,**GOLD) for k in range(3)]; bracer(p,S,'c8a050','steel',.40,.46,.030)
        e=p.eye[0]; p.lathe([(.098,-.014),(.106,0),(.098,.014)],(0,e[1]+.058,-.012),'head','8a3a28','linen',24,axr(np.array([1.,0,0]),-.12),sq=(1.,1.14)); [p.blob(q+[0,0,.0085],(.0125,.0080,.008),'head','ffe0a0',glow=.25,rough=.6,n=10) for q in(p.eye[0],p.eye[0]*[-1,1,1])]
        g=grip(p); d=un(np.array([0,-.05,1.])); p.rod(g-d*.36,g+d*.78,.020,.024,'haR','5a3420','bark',9); p.blob(g+d*.84,(.092,.092,.115),'haR','c8b088','leather',None,16,2.4); p.lathe([(.030,-.02),(.040,0),(.030,.02)],g+d*.70,'haR','b03a28','linen',14,axr(np.array([1.,0,0]),1.57)); [p.rod(g-d*.34+[0,-.0,0],g-d*.38+[.03*q,-.16,.01*q],.006,.004,'haR','b03a28','linen',5) for q in(-1,0,1)]
    elif n=='jabari': # the trader: broad, forty, a blue turban, bags and tins, and boots that have been everywhere
        p=Person(muscle=.5,fat=.5,old=.44,curl=(.5,.6),shape={}); p.face('middleage_african_male','brown',4,'1a1614',None,tone=(1.04,.96,.88),bald=True); p.beard('1c1614',.014,.05); dress(p,'a8845a','linen','5a4a3a','3a281c',tail=.46,belt='8a3a28'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR'],RI['thL'],RI['thR']])&(V[:,1]>.56)&(V[:,1]<1.40)&~((abs(V[:,0])<.09)&(V[:,2]>0)),.028,5,'2f5a7a','linen',hang=1); e=p.eye[0]
        for k in range(5): p.lathe([(.094,-.022),(.124-.008*k,0),(.094,.022)],(0,e[1]+.040+.028*k,-.014),'head',['2f5a7a','3a6a8e'][k%2],'linen',26,axr(np.array([math.cos(k*2.),0,math.sin(k*2.)]),.13),sq=(1.,1.12))
        p.mantle(1.31,'d8a040','linen',.03,.018,.014); [p.blob((s*.20,.92-.05*k,.02-.10*k),(.075,.10,.06),'hips',['8a6a44','6a4a30'][k],'leather',None,12,3.) for s in(1,-1) for k in(0,1)]; p.rod((-.15,1.36,.06),(.18,.98,.10),.014,.014,'chest','6a4a30','leather',7)
        for S in 'LR': bracer(p,S,'2f5a7a','linen',.0,.74,.034); bracer(p,S,'c8a050','steel',.80,.88,.030)
        g=grip(p); p.rod(g+[0,-.86,0],g+[0,.70,0],.018,.016,'haR','6a4a2e','bark',9); p.lathe([(.05,-.05),(.075,0),(.05,.06),(.01,.08)],g+[0,.64,0],'haR','8a5a34','bone',12); p.blob(g+[0,.55,.06],(.03,.05,.03),'haR','d8c8a0','bone',n=9)
    elif n=='amara': # the herd caretaker: thirty, tall, short hair, an ochre cloth, blue beads, a long crook
        p=Person('female',old=.24,fat=-.5,muscle=.55,curl=(.6,.7),shape={**FEM}); p.face('young_african_female','brown',3,'14100e','short03','1a1412',tone=(1.02,.94,.86),lash=1); dress(p,'a8602e','linen','7a4a2a','3a281c',tail=.0,belt='d8a040'); p.skirt(1.02,.36,.08,.024,9,.018,.05,0,None,'b8682e','linen',rows=12,seed=8); wrap(p,'c87a34','d8c8a0',.96,1.40)
        beads(p,1.43,.10,['3a7ab8','f0ead8','b03a28']); beads(p,1.40,.135,['3a7ab8','2a5a90','f0ead8'],n=32); beads(p,1.375,.165,['b03a28','d8a040'],n=36)
        for S in 'LR': bracer(p,S,'c8a050','steel',.62,.80,.020)
        g=grip(p); p.rod(g+[0,-.92,0],g+[0,.80,0],.015,.014,'haR','7a5a3a','bark',9); P_=[g+[0,.80,0],g+[0,.92,.03],g+[0,.96,.12],g+[0,.88,.18],g+[0,.80,.15]]; [p.rod(P_[i],P_[i+1],.014,.013-.002*i,'haR','7a5a3a','bark',8) for i in range(4)]
    elif n=='kito': # the scout: twenty, a lion tail on his belt, grass in his hair, paint on his face
        p=Person(muscle=.6,fat=-.7,old=.12,curl=(.6,.7),shape={}); p.face('young_african_male','brownlight',2,'14100e','short03','2a1e16',tone=(1.10,1.0,.92),arms=True); dress(p,'8a7a4a','linen','5a4a30','3a2a1c',tail=.66,belt='6a4426'); p.shell(lambda V,d:np.isin(d,[RI['chest']])&(V[:,1]>1.04)&(V[:,1]<1.38)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.020,5,'6a4a2c','leather',hang=0); g_=np.random.default_rng(5); rags(p,'c8b060',16,(1.16,1.42),(.10,.24),3,'linen',.1)
        e=p.eye[0]; [p.rod((s*.045,e[1]-.030,.098),(s*.062,e[1]-.052,.088),.006,.004,'head','f0ead8','bone',5) for s in(1,-1)]; p.lathe([(.098,-.010),(.104,0),(.098,.010)],(0,e[1]+.062,-.012),'head','b03a28','linen',24,axr(np.array([1.,0,0]),-.12),sq=(1.,1.14)); [p.rod((.02*q,e[1]+.09,-.10),(.05*q,e[1]+.20,-.17),.008,.003,'head','d8c060','linen',5) for q in(-2,-1,0,1,2)]
        P_=[(-.12,.98,-.14),(-.16,.74,-.20),(-.14,.50,-.18)]; [p.rod(P_[i],P_[i+1],.016,.012,'hips','c89a50','fur',7) for i in range(2)]; p.blob(P_[2],(.03,.05,.03),'hips','4a3020','fur',n=9)
        for S in 'LR': bracer(p,S,'6a4a2c','leather',.55,.92,.022)
        g=grip(p); p.rod(g+[0,-.80,0],g+[0,.96,0],.014,.013,'haR','6a4a2e','bark',8); p.rod(g+[0,.96,0],g+[0,1.14,0],.030,.003,'haR','a8a8a4','steel',6,metal=.7,rough=.4); p.rod(g+[0,.94,0],g+[.02,.84,.03],.012,.004,'haR','b03a28','linen',6)
    else: # townspeople: p00 to p07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+730); C=[('b87a34','6a4a34','b03a28'),('a8483a','8a5a3a','c87a34'),('8a7a5a','4e4030','6a3a2a'),('c89a50','7a5a3e','3a6a7a'),('7a8a5a','5a4a34','c8903a'),('b85a3a','7a4a34','8a3a4a'),('9a8a6a','4a3e30','3a5a6a'),('8a5a6a','5a4038','5a3a5a')][k]; old=[.36,.14,.84,.46,.13,.30,.60,.92][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.6,.4),muscle=g.uniform(.3,.8),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.4)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+'_african_'+('female' if w else 'male'); hr=['short03','short03','short01','rehmanpolanski_hair_bun_brown','short03','ponytail01',None,'rehmanpolanski_hair_bun_brown'][k]; hc=['14100e','1a1412','b8b4ac','14100e','2a1e16','14100e','4a4440','c8c4bc'][k]
        kw={'bald':True} if hr is None else {}; p.face(sk,['brown','brown','brown','brownlight'][k%4],[4,2,6,3,2,3,6,4][k],hc,hr,hc,tone=[(1.06,.96,.88),(1.10,1.0,.92),(.94,.88,.82),(1.02,.94,.86),(1.12,1.02,.94),(1.0,.92,.84),(.96,.88,.82),(1.04,.96,.90)][k],lash=w,**kw); dress(p,C[0],'linen',C[2] if w else C[1],'4a3424',tail=.0 if w else [.40,0,.34,0,.60,0,.44][k],belt=None if w else '6a4426')
        if w: p.skirt(1.03,.22,.09,.024,9,.018,.05,0,None,C[2],'linen',rows=13,seed=k+5); wrap(p,C[0],C[1],.94,1.40,1 if k%4==1 else -1)
        else: wrap(p,C[2],C[1],.60,1.40,1 if k%4 else -1)
        beads(p,1.425,.105,[['3a7ab8','f0ead8'],['b03a28','d8a040'],['8a5a34','d8c8a0'],['3a7ab8','b03a28','f0ead8']][k%4]); k%3 and beads(p,1.395,.135,[['d8a040','3a5a3a'],['f0ead8','2a5a90']][k%2],n=32)
        for S in 'LR': k%2 and bracer(p,S,'c8a050','steel',.70,.82,.020); k%2 or bracer(p,S,'6a4426','leather',.66,.88,.022)
        e=p.eye[0]
        if k in(3,7): [p.lathe([(.092,-.026),(.116,0),(.094,.030)],(0,e[1]+.055+.035*j,-.016),'head',C[2] if j%2 else C[0],'linen',24,axr(np.array([1.,0,0]),-.10+.12*j),sq=(1.02,1.16)) for j in range(2)]
        elif k==6: p.lathe([(.0,.090),(.06,.086),(.092,.06),(.102,.02),(.104,-.004)],(0,e[1]+.050,-.014),'head',C[2],'wool',24,axr(np.array([1.,0,0]),-.12),sq=(1.,1.14))
        elif k in(0,5): p.lathe([(.098,-.014),(.105,0),(.098,.014)],(0,e[1]+.060,-.012),'head',C[2],'linen',24,axr(np.array([1.,0,0]),-.12),sq=(1.,1.14))
        if k in(2,6): p.beard(hc,.012,[0,0,.10,0,0,0,.04][k])
    return p
def antelope():
    h=.98; f,b=.34,-.34; B=bones(h,1,[0,1.12,.44],[0,1.46,.66],.11,f,b,[0,1.06,-.52])
    C=[([0,1.00,-.38],[0,1.02,.0],.190,.205,'hips'),([0,1.02,.0],[0,1.04,.38],.205,.185,'chest'),([0,1.12,.46],[0,1.44,.64],.120,.072,'neck'),([0,1.48,.66],[0,1.44,.80],.082,.062,'head'),([0,1.44,.80],[0,1.39,.93],.056,.036,'head'),([0,1.04,-.50],[0,.80,-.60],.034,.018,'tail'),
       ([.11,.96,.36],[.12,.62,.33],.085,.050,'fuL'),([.12,.60,.33],[.12,.30,.36],.040,.026,'fmL'),([.12,.29,.36],[.12,.03,.35],.024,.030,'fdL'),([.12,1.0,-.38],[.13,.60,-.32],.120,.056,'buL'),([.13,.58,-.33],[.13,.32,-.46],.044,.028,'bmL'),([.13,.31,-.46],[.13,.03,-.40],.026,.030,'bdL')]
    def col(V,N,g):
        c=np.tile(hexc('b0743a'),(len(V),1)); u=np.clip((.94-V[:,1])*9,0,1)[:,None]*(np.abs(V[:,2:3])<.5); c=c*(1-u)+hexc('efe4cc')*u; s=np.exp(-((V[:,1]-.95-.02*np.sin(V[:,2]*9))/.030)**2)[:,None]*(np.abs(V[:,2:3])<.44); c=c*(1-s)+hexc('3a2414')*s; l=np.clip((.44-V[:,1])*6,0,1)[:,None]; c=c*(1-l*.5)+hexc('d8b888')*l*.5; hd=np.clip((V[:,2]-.80)*14,0,1)[:,None]; c=c*(1-hd)+hexc('4a3020')*hd; hf=np.clip((.06-V[:,1])*40,0,1)[:,None]; c=c*(1-hf)+hexc('1c1410')*hf; return np.clip(c*g.uniform(.94,1.06,(len(V),1)),0,1)
    def ex(T,g):
        for s in(-1,1):
            P_=[(s*.040,1.53,.64),(s*.075,1.66,.58),(s*.10,1.82,.55),(s*.085,1.97,.56),(s*.06,2.08,.60)]; [T.rod(P_[i],P_[i+1],.024-.005*i,.019-.005*i,'head','2a2018','bone',7) for i in range(4)]; T.rod((s*.07,1.52,.63),(s*.19,1.56,.60),.030,.008,'head','a06a38','fur',6)
        T.rod((0,.82,-.60),(0,.70,-.61),.022,.004,'tail','2a1a10','fur',5)
    return sculpt('antelope',B,C,.030,.0150,col,.004,ex,[(.066,1.475,.735,.0145,'14100c')],8)
def giraffe():
    h=2.10; f,b=.46,-.42; B=bones(h,1,[0,2.42,.58],[0,4.10,1.06],.17,f,b,[0,2.20,-.62])
    C=[([0,2.10,-.44],[0,2.22,.0],.300,.340,'hips'),([0,2.22,.0],[0,2.32,.46],.340,.310,'chest'),([0,2.44,.56],[0,3.30,.84],.240,.150,'neck'),([0,3.30,.84],[0,4.06,1.05],.150,.112,'neck'),([0,4.16,1.08],[0,4.10,1.30],.125,.094,'head'),([0,4.10,1.30],[0,3.98,1.52],.088,.062,'head'),([0,2.18,-.62],[0,1.60,-.76],.046,.024,'tail'),
       ([.18,2.06,.46],[.19,1.34,.43],.135,.080,'fuL'),([.19,1.32,.43],[.19,.64,.46],.068,.048,'fmL'),([.19,.62,.46],[.19,.05,.46],.044,.058,'fdL'),([.18,2.04,-.42],[.19,1.30,-.38],.165,.085,'buL'),([.19,1.28,-.38],[.19,.66,-.50],.070,.048,'bmL'),([.19,.64,-.50],[.19,.05,-.46],.044,.058,'bdL')]
    def col(V,N,g):
        r_=np.random.default_rng(3); P_=r_.uniform([-1.6,.8,-1.0],[1.6,4.2,1.4],(420,3)); from scipy.spatial import cKDTree; d,_=cKDTree(P_).query(V*[1,1,1],k=2); q=np.clip((d[:,1]-d[:,0]-.028)*34,0,1)[:,None]*np.clip((V[:,1]-.95)*3,0,1)[:,None]*np.clip((1.24-V[:,2])*9,0,1)[:,None]; c=hexc('ead8b0')*(1-q)+hexc('9a5a2c')*q; hd=np.clip((V[:,2]-1.38)*9,0,1)[:,None]; c=c*(1-hd*.5)+hexc('8a6a50')*hd*.5; hf=np.clip((.10-V[:,1])*30,0,1)[:,None]; c=c*(1-hf)+hexc('3a2a20')*hf; return np.clip(c*g.uniform(.95,1.05,(len(V),1)),0,1)
    def ex(T,g):
        for s in(-1,1): T.rod((s*.05,4.24,1.08),(s*.055,4.42,1.05),.024,.020,'head','b08050','fur',7); T.blob((s*.055,4.44,1.05),(.034,.034,.034),'head','3a2418','fur',n=9); T.rod((s*.10,4.20,1.04),(s*.26,4.24,.98),.042,.010,'head','c8a070','fur',6)
        [T.rod((0,2.62+.145*k,.46+.052*k),(0,2.70+.145*k,.38+.052*k),.032,.012,'neck','7a4424','fur',5) for k in range(10)]; T.rod((0,1.62,-.76),(0,1.36,-.79),.036,.006,'tail','2a1a10','fur',6)
    return sculpt('giraffe',B,C,.046,.0270,col,.006,ex,[(.098,4.150,1.215,.0215,'14100c')],10)
def lioness():
    h=.80; f,b=.36,-.38; B=bones(h,1,[0,.92,.44],[0,1.02,.62],.12,f,b,[0,.86,-.54])
    C=[([0,.80,-.40],[0,.82,.0],.185,.200,'hips'),([0,.82,.0],[0,.86,.38],.200,.200,'chest'),([0,.92,.44],[0,1.00,.58],.165,.130,'neck'),([0,1.02,.62],[0,1.00,.76],.128,.108,'head'),([0,.97,.76],[0,.94,.90],.082,.060,'head'),([0,.90,.78],[0,.87,.88],.055,.038,'head'),([0,.86,-.54],[0,.62,-.80],.042,.028,'tail'),([0,.62,-.80],[0,.52,-1.06],.028,.020,'tail'),
       ([.13,.80,.38],[.15,.48,.35],.105,.075,'fuL'),([.15,.46,.35],[.15,.20,.37],.064,.050,'fmL'),([.15,.16,.37],[.15,.05,.43],.050,.062,'fdL'),([.13,.82,-.40],[.15,.48,-.32],.130,.080,'buL'),([.15,.46,-.33],[.15,.22,-.46],.064,.046,'bmL'),([.15,.18,-.46],[.15,.05,-.39],.046,.060,'bdL')]
    def col(V,N,g): c=np.tile(hexc('c0904e'),(len(V),1)); u=np.clip(-N[:,1]*1.2,0,1)[:,None]; c=c*(1-u)+hexc('e8d4a8')*u; m=np.clip((V[:,2]-.80)*12,0,1)[:,None]; c=c*(1-m*.5)+hexc('e8d8b8')*m*.5; n_=np.clip((V[:,2]-.925)*50,0,1)[:,None]; c=c*(1-n_)+hexc('5a3428')*n_; t=np.clip(np.sin(V[:,0]*31+V[:,2]*22)*np.sin(V[:,1]*27),0,1)[:,None]*.10; return np.clip(c*(1-t)*g.uniform(.94,1.06,(len(V),1)),0,1)
    def ex(T,g):
        for s in(-1,1): T.blob((s*.095,1.135,.60),(.044,.052,.022),'head','b08044','fur',None,9); T.blob((s*.095,1.130,.615),(.026,.032,.012),'head','5a3a28','fur',None,8); [T.rod((s*.03,.945-.02*k,.88),(s*.16,.96-.035*k,.86),.0035,.001,'head','f0e8d8','bone',4) for k in range(3)]; T.rod((s*.030,.905,.900),(s*.030,.862,.905),.010,.002,'head','f0ead8','bone',6)
        for k in range(46): a=g.uniform(0,6.283); r=g.uniform(.10,.17); d=un(np.array([math.sin(a),math.cos(a)*.9-.1,-.55])); c=np.array([math.sin(a)*r,1.00+math.cos(a)*r,.56-.10*g.random()]); T.rod(c,c+d*g.uniform(.09,.17),.028,.005,'neck',['8a5428','6a3e1e','a06a34'][k%3],'fur',5)
        T.blob((0,.51,-1.10),(.042,.042,.065),'tail','4a2c18','fur',None,8)
    return sculpt('lioness',B,C,.034,.0140,col,.004,ex,[(.058,1.045,.735,.0140,'e8b040')],8)
def jackal(): # something black has got into its eyes
    h=.52; f,b=.24,-.25; B=bones(h,1,[0,.62,.30],[0,.74,.44],.08,f,b,[0,.56,-.36])
    C=[([0,.54,-.27],[0,.55,.0],.105,.112,'hips'),([0,.55,.0],[0,.57,.26],.112,.122,'chest'),([0,.62,.30],[0,.73,.42],.088,.068,'neck'),([0,.75,.45],[0,.73,.54],.074,.058,'head'),([0,.72,.54],[0,.69,.70],.046,.024,'head'),([0,.56,-.36],[0,.38,-.52],.044,.052,'tail'),([0,.38,-.52],[0,.22,-.60],.052,.020,'tail'),
       ([.08,.54,.25],[.09,.32,.22],.060,.038,'fuL'),([.09,.31,.22],[.09,.14,.24],.032,.024,'fmL'),([.09,.12,.24],[.09,.03,.27],.024,.028,'fdL'),([.08,.54,-.27],[.09,.32,-.21],.075,.042,'buL'),([.09,.31,-.21],[.09,.15,-.31],.034,.024,'bmL'),([.09,.13,-.31],[.09,.03,-.27],.024,.028,'bdL')]
    def col(V,N,g): u=np.clip((V[:,1]-.56)*9,0,1)[:,None]*(V[:,2:3]<.40)*(V[:,2:3]>-.40); c=hexc('a8703a')*(1-u)+hexc('3e3632')*u; q=np.clip(-N[:,1],0,1)[:,None]; c=c*(1-q*.8)+hexc('d8c098')*q*.8; v=np.clip(np.sin(V[:,2]*24+np.sin(V[:,1]*30)*1.4)*np.sin(V[:,1]*21+V[:,0]*14)*3-1.4,0,1)[:,None]; c=c*(1-v)+hexc('100a10')*v; t=np.clip((-.50-V[:,2])*12,0,1)[:,None]; c=c*(1-t)+hexc('1c1614')*t; return np.clip(c*g.uniform(.92,1.08,(len(V),1)),0,1)
    def ex(T,g):
        for s in(-1,1): T.rod((s*.045,.79,.43),(s*.075,.925,.40),.034,.006,'head','8a5a30','fur',6); T.rod((s*.018,.688,.68),(s*.020,.655,.685),.006,.001,'head','f0ead8','bone',5)
        for k in range(18): z=.30-.034*k; c=np.array([g.uniform(-.02,.02),.665 if z<.2 else .70,z]); T.rod(c,c+np.array([g.uniform(-.02,.02),g.uniform(.05,.10),-.05]),.014,.002,'chest' if z>0 else 'hips','1a1214','fur',5)
        [T.rod((s*.05,.745,.50),(s*(.075+.02*k),.69-.035*k,.49-.03*k),.007,.003,'head','0c060c','fur',5) for s in(-1,1) for k in range(3)]; T.blob((0,.695,.705),(.014,.012,.010),'head','14100e','fur',None,8)
    return sculpt('jackal',B,C,.026,.0100,col,.003,ex,[(.044,.760,.520,.0100,'ff5a3a')],8)
def stork(): # there is ice on her
    h=.62; f,b=.03,-.03; B=bones(h,1,[0,.84,.16],[0,1.16,.20],.05,f,b,[0,.68,-.20])
    C=[([0,.68,-.12],[0,.74,.06],.110,.130,'hips'),([0,.74,.04],[0,.82,.12],.125,.085,'chest'),([0,.86,.15],[0,1.00,.21],.056,.036,'neck'),([0,1.00,.21],[0,1.14,.19],.036,.032,'neck'),([0,1.17,.20],[0,1.165,.25],.046,.036,'head'),([0,.66,-.20],[0,.58,-.38],.070,.034,'tail'),([.10,.76,.04],[.12,.68,-.16],.055,.048,'chest'),([.12,.68,-.16],[.06,.58,-.38],.048,.014,'chest'),
       ([.05,.62,.0],[.055,.40,.02],.036,.013,'buL'),([.055,.40,.02],[.055,.20,-.01],.012,.011,'bmL'),([.055,.20,-.01],[.055,.015,.01],.011,.011,'bdL')]
    def col(V,N,g): c=np.tile(hexc('eef0f0'),(len(V),1)); w=np.clip((-.10-V[:,2])*14,0,1)[:,None]*(V[:,1:2]>.5); c=c*(1-w)+hexc('22262c')*w; l=np.clip((.50-V[:,1])*14,0,1)[:,None]*(V[:,2:3]>-.12); c=c*(1-l)+hexc('c04a34')*l; i_=np.clip((.12-V[:,1])*14,0,1)[:,None]; c=c*(1-i_)+hexc('bfe4f4')*i_; return np.clip(c*g.uniform(.96,1.04,(len(V),1)),0,1)
    def ex(T,g):
        T.rod((0,1.162,.27),(0,1.125,.50),.018,.004,'head','c84a30','bone',8)
        for s in(-1,1): [T.rod((s*.055,.015,.01),(s*(.055+.035*q),.010,.10),.008,.004,'bdL' if s>0 else 'bdR','c04a34','bone',5) for q in(-1,0,1)]; [T.rod((s*.055,.06+.05*k,.0),(s*(.055+g.uniform(-.03,.03)),.02+.05*k,g.uniform(-.03,.05)),.018,.004,'bdL' if s>0 else 'bdR','cfeefa','steel',6,rough=.1,glow=.12) for k in range(3)]
    return sculpt('stork',B,C,.024,.0088,col,.002,ex,[(.036,1.178,.232,.0060,'1a1a1a')],8)
if __name__=='__main__':
    B_={'antelope':antelope,'giraffe':giraffe,'lioness':lioness,'jackal':jackal,'stork':stork}
    for n in sys.argv[1:]:
        p=B_[n]() if n in B_ else who13(n)
        if n not in B_: p.S[:]=[q for q in p.S if len(q['K'])]
        p.save(n,OUT); print(n,sum(len(q['F']) for q in p.S))
