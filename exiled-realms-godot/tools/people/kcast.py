"""The people and creatures of the Shattered Badlands: Ephraim Coll who listens, Briony from below, the mineral sentinels, Old Garrick, Vela, Daven, the townspeople of Copperledge; the geomancer scorpion, the lizard and the vulture."""
import sys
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
def who11(n):
    fist=(.95,1.15)
    if n=='ephraim': # he listens. A long grey miner, felt on his boots, a copper horn at each ear, a coat of bells that cannot ring
        p=Person(muscle=.55,fat=-.6,old=.85,curl=fist,shape={'head/head-rectangular':.5,'mouth/mouth-angles-down':.6}); p.face('old_caucasian_male','bluegreen',6,'8a8680','long01','9a9690',tone=(.86,.80,.76)); hairback(p,.03); p.beard('8a8680',.016,.26); dress(p,'6a5a4c','linen','3a322c','241c18',tail=.42,belt='4a3626')
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.72)&(V[:,1]<1.40)&~((abs(V[:,0])<.05)&(V[:,2]>0)),.032,6,'4e3a30','leather',hang=1,rough=.75); p.cloak(.20,1.45,'3e2e2a','wool',.50,seed=23,flare=.10); p.mantle(1.29,'5a4238','wool',.10,.024,.016); rags(p,'5a4a42',14,(.5,1.05),(.12,.34),4,'linen',.2)
        for S in 'LR': bracer(p,S,'6a5a4c','linen',.0,.55,.032,noise=.008); bracer(p,S,'4a3426','leather',.45,.97,.030); [p.shell(lambda V,d,S=S:np.isin(d,[RI['ft'+S],RI['sh'+S]])&(V[:,1]<.30),.030,9,'8a8478','wool',hang=0,rough=1)] # felt round the boots
        for k in range(11): a=-1.5+k*.30; y=1.20-.10*(k%2); q=p.hullr(y)[int((a%6.283)/6.283*72)%72]+.05; c=np.array([np.sin(a)*q,y,np.cos(a)*q]); p.lathe([(.008,.030),(.020,.024),(.026,.0),(.036,-.022),(.030,-.022)],c,'chest','a87a40','steel',12,**GOLD); p.blob(c-[0,.020,0],(.026,.016,.026),'chest','b8b0a0','wool',n=8,rough=1) # each one stuffed with wool
        e=p.eye[0]; [p.blob(q+[0,0,.0085],(.0125,.0085,.008),'head','d8dcd8',glow=.25,rough=.6,n=10) for q in(p.eye[0],p.eye[0]*[-1,1,1])]; p.lathe([(.100,-.014),(.106,0),(.100,.014)],(0,e[1]+.052,-.010),'head','4a3426','leather',26,axr(np.array([1.,0,0]),-.12),sq=(1.,1.14))
        for s in(1,-1): horn(p,(s*.082,e[1]-.012,-.010),(s*.92,.36,.20),.27,.016,.105,'head')
        pick(p,L=(.62,.98),s=1.15)
    elif n=='briony': # nineteen, twenty-six days underground: red dust, a rag round one hand, a lamp that still burns
        p=Person('female',old=.12,fat=-.4,muscle=.45,curl=fist,shape={**FEM}); p.face('young_caucasian_female','green',3,'8a4a2a','ponytail01','8a4a2a',tone=(1.02,.90,.82),lash=1); hairback(p,.03); dress(p,'8a6a54','linen','4a3a30','2e2018',tail=.0,belt='5a3a22'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.86)&(V[:,1]<1.38)&~((abs(V[:,0])<.06)&(V[:,2]>0)),.022,5,'6a4030','leather',hang=1); cap(p,'7a5030'); rags(p,'6a5040',6,(.7,.95),(.08,.16),3,'linen',.1)
        for S in 'LR': bracer(p,S,'8a6a54','linen',.0,.62,.028); bracer(p,S,'c8b8a0' if S=='R' else '5a4030','linen' if S=='R' else 'leather',.62,.99,.026)
        g=grip(p); p.rod(g+[0,-.16,0],g+[0,.16,0],.012,.012,'haR','7a5a38','bark',8); p.rod(g+[0,.17,-.06],g+[0,.17,.07],.026,.026,'haR','8a8884','steel',10,metal=.8,rough=.4)
    elif n=='orer': # a mineral sentinel: a mountain that was asked to stand up
        p=Person(muscle=1.,fat=.2,old=.4,curl=(.8,.9),shape={}); p.face('middleage_african_male','brown',1,'2a1a14',None,tone=(.72,.40,.30),bald=True,arms=True); dress(p,'7a4434','linen','6a3a2c','4a2a20',tail=.0,belt=None); g_=np.random.default_rng(15)
        def slab(c,s,bone,k): p.blob(np.array(c,float),s,bone,['9a5440','7a3e2e','b06a50','6a3428'][k%4],'bark',axr(un(g_.normal(size=3)),g_.uniform(-.5,.5)),7,3.4,rough=.95)
        for i in range(42): a=i*2.4; y=.84+.62*((i*.618)%1); q=p.hullr(y)[int((a%6.283)/6.283*72)%72]; slab((np.sin(a)*q,y,np.cos(a)*q),(g_.uniform(.055,.10),g_.uniform(.06,.11),g_.uniform(.035,.06)),'chest' if y>1.06 else 'hips',i)
        for S in 'LR':
            j=p.j
            for a,b,r,m in(('ua','fa',.075,5),('fa','ha',.085,6),('th','sh',.090,6),('sh','ft',.080,6)):
                if a+S in j and b+S in j: [slab(j[a+S]+(j[b+S]-j[a+S])*g_.uniform(.05,1.)+g_.normal(size=3)*.028,(r*g_.uniform(.7,1.1),r*g_.uniform(.9,1.3),r*g_.uniform(.7,1.)),a+S,i) for i in range(m)]
            slab(j['ua'+S]+[0,.05,0],(.15,.12,.14),'ua'+S,1); slab(j['ha'+S],(.070,.085,.070),'ha'+S,3); slab(j['ft'+S]+[0,-.03,.05],(.09,.07,.15),'ft'+S,3)
        e=p.eye[0]; [slab((np.sin(a)*.085,e[1]+dy,np.cos(a)*.095-.01),(.055,.065,.04),'head',i) for i,(a,dy) in enumerate([(k*1.05,.07) for k in range(6)]+[(1.4+k*.9,-.03) for k in range(4)]+[(0,-.10),(.7,-.08),(-.7,-.08)])]; [p.blob(q+[0,0,.030],(.020,.012,.012),'head','ffb060',glow=.95,rough=1,n=10) for q in(p.eye[0],p.eye[0]*[-1,1,1])]
        gems(p,g_,1.36,7,['5ad0ff','8ae8ff'],'chest',1.3); gems(p,g_,1.15,5,['5ad0ff','b08aff'],'chest'); [p.rod(p.j['ua'+S]+[0,.10,0],p.j['ua'+S]+np.array([s*.10,.36,-.04]),.045,.006,'ua'+S,'6ad8ff','steel',6,rough=.15,glow=.35) for S,s in(('L',1 if p.j['uaL'][0]>0 else -1),('R',1 if p.j['uaR'][0]>0 else -1))]
    elif n=='garrickm': # Old Garrick: grey stubble, a dusty leather helmet cap, a brown jacket, gloves, apron, knee pads, a lantern, a hammer at his back
        p=Person(muscle=.6,fat=.2,old=.72,curl=fist,shape={'nose/nose-hump-incr':.5}); p.face('old_caucasian_male','brown',5,'9a948a','short01','9a948a',tone=(1.0,.88,.80)); p.beard('9a948a',.006,.03); dress(p,'8a7a64','linen','4e4238','2a2018',tail=.0,belt='4a3222'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.80)&(V[:,1]<1.40)&~((abs(V[:,0])<.07)&(V[:,2]>0)),.028,5,'5e4632','leather',hang=1); apron(p,'7a6248','leather',1.10,.36); cap(p,'5a4432')
        for S in 'LR': bracer(p,S,'5e4632','leather',.0,.72,.032); bracer(p,S,'4a3626','leather',.72,1.,.032); q=(p.j['sh'+S]); p.blob(q+[0,.0,.060],(.062,.085,.030),'sh'+S,'4a3626','leather',None,10,3.)
        c=np.array([.215,.90,.03]); p.lathe([(.030,-.07),(.045,-.06),(.040,-.05),(.040,.04),(.050,.05),(.020,.08)],c,'hips','8a6a3a','steel',12,**GOLD); p.blob(c,(.034,.040,.034),'hips','ffd890',glow=.8,n=10,rough=1); p.rod((-.12,1.05,-.20),(.14,1.46,-.22),.014,.013,'chest','7a5a38','bark',8); p.rod((.08,1.48,-.22),(.22,1.40,-.22),.034,.034,'chest','7a7874','steel',10,metal=.75,rough=.45)
        g=grip(p); p.rod(g+[0,-.03,0],g+[0,.05,0],.008,.008,'haR','6a4a2a','steel',8); p.lathe([(.034,-.005),(.040,0),(.034,.005)],g+[0,.09,0],'haR','c8a050','steel',18,axr(np.array([1.,0,0]),1.57),**GOLD)
    elif n=='vela': # the gear merchant: forty, one eyebrow up, straps and buckles, a long coat of oiled canvas, blades she would never use
        p=Person('female',old=.42,fat=-.1,muscle=.3,curl=(.6,.7),shape={**FEM}); p.face('middleage_african_female','brown',4,'1c1614','short03','241c1a',tone=(1.08,.98,.90),lash=1); hairback(p,.02); dress(p,'7a5a44','linen','4a3c34','2a1e18',tail=.0,belt='6a4426'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR'],RI['thL'],RI['thR']])&(V[:,1]>.46)&(V[:,1]<1.40)&~((abs(V[:,0])<.09)&(V[:,2]>0)),.030,6,'5a5040','leather',hang=1,rough=.6); p.mantle(1.30,'8a3a2a','wool',.03,.020,.016)
        for S in 'LR': bracer(p,S,'5a5040','leather',.0,.80,.030); bracer(p,S,'3a2a20','leather',.80,1.,.028)
        for y,t_ in((1.24,.5),(1.12,.42)): p.lathe([(.152,-.014),(.166,0),(.152,.014)],(0,y,0),'chest','6a4426','leather',28,axr(np.array([0,0,1.]),t_),sq=(1.10,.95))
        for k in range(4): x=-.15+.10*k; p.rod((x,1.02,.0+p.hullr(1.02)[0 if abs(x)<.09 else 6]),(x,.84,.02+p.hullr(.86)[0]),.010,.006,'hips',['c8ccd0','a8b0b8'][k%2],'steel',6,metal=.85,rough=.3); 
        e=p.eye[0]; p.lathe([(.096,-.020),(.107,0),(.096,.020)],(0,e[1]+.060,-.012),'head','8a3a2a','linen',24,axr(np.array([1.,0,0]),-.14),sq=(1.,1.16)); [p.lathe([(.022,-.010),(.030,0),(.022,.010)],(s*.034,e[1]+.070,.108),'head','b08040','steel',14,axr(np.array([1.,0,0]),1.35),**GOLD) for s in(1,-1)]
    elif n=='daven': # the mine engineer: thin, burnt, a coat full of rules and pencils, he has not slept
        p=Person(muscle=.2,fat=-.4,old=.36,curl=(.5,.6),shape={}); p.face('young_asian_male','brown',4,'1c1816','short04' if False else 'short02','1c1816',tone=(1.02,.92,.84)); p.beard('1c1816',.004,.01); dress(p,'9a8a70','linen','3e3a3c','2a201a',tail=.25,belt='5a3a22'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.86)&(V[:,1]<1.38)&~((abs(V[:,0])<.07)&(V[:,2]>0)),.022,5,'3a4a58','wool',hang=1)
        for S in 'LR': bracer(p,S,'9a8a70','linen',.0,.50,.032); bracer(p,S,'5a4030','leather',.62,.95,.024)
        [p.rod((-.10+.028*k,1.20,.02+p.hullr(1.20)[4]+.01),(-.105+.028*k,1.31,.02+p.hullr(1.30)[4]+.01),.005,.004,'chest',['c8a050','a03a2a','d8c8a0'][k],'bark',6) for k in range(3)]; [p.rod((-.02+.09*k,.98+.03*k,-.21),(.10+.05*k,1.48,-.24),.024,.024,'chest',['e0d4b8','d0c4a0'][k%2],'linen',10) for k in range(3)]; cap(p,'4a4a4c')
        g=grip(p); p.rod(g+[0,-.10,0],g+[0,.30,0],.010,.010,'haR','8a8884','steel',8,metal=.8,rough=.4); p.lathe([(.022,-.012),(.044,0),(.022,.012)],g+[0,.33,0],'haR','8a8884','steel',8,axr(np.array([1.,0,0]),1.57),metal=.8,rough=.4)
    else: # townspeople: k00 to k07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+530); C=[('8a6a54','3e342e','6a4030'),('9a8068','4a3a34','8a4a34'),('7a6a5c','3a3430','4a4a52'),('8a705a','443830','5a5a4a'),('8a7a62','40382f','7a5030'),('a08a70','4a3e36','3f5a5a'),('6e5a4c','36302c','5a3a34'),('8f8272','443c38','6a5a6a')][k]; old=[.35,.14,.82,.45,.12,.30,.62,.90][k]; race=['caucasian','african','caucasian','asian','african','caucasian','caucasian','african'][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.4,.5),muscle=g.uniform(.2,.9),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.6)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+f'_{race}_'+('female' if w else 'male'); hr=['short02','ponytail01','short01','long01','short03','long01','short02','rehmanpolanski_hair_bun_brown'][k]; hc=['4a3226','1a1412','bab4aa','1c1816','14100e','8a5232','6a6460','cac4bc'][k]
        p.face(sk,['brown','green','bluegreen','brownlight'][k%4],[4,2,6,3,2,3,6,4][k],hc,hr,hc,tone=[(1.02,.90,.82),(1.08,.98,.90),(1.0,.90,.84),(1.02,.92,.82),(1.06,.96,.88),(1.02,.90,.82),(.98,.86,.80),(1.06,.98,.92)][k],lash=w); dress(p,C[0],'linen',C[2] if w else C[1],'2a1e18',tail=.0 if w else .62,belt=None if w else '5a3a22')
        if w: hairback(p,.04); p.skirt(1.03,.26,.09,.024,9,.018,.05,0,None,C[2],'wool',rows=13,seed=k); k in(3,5) and apron(p,C[1],'leather',1.10,.38); p.mantle(1.27,C[2],'wool',.03,.016,.012)
        else: p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.84)&(V[:,1]<1.38)&~((abs(V[:,0])<.06)&(V[:,2]>0)),.024,5,C[2],'leather' if k in(0,4) else 'wool',hang=1,rough=.75)
        for S in 'LR': bracer(p,S,C[0],'linen',.0,.55 if k%3 else .85,.030); k%3==0 and bracer(p,S,'5a4030','leather',.55,.95,.026); p.shell(lambda V,d,S=S:np.isin(d,[RI['ft'+S],RI['sh'+S]])&(V[:,1]<.16),.022,9,'8a8070','wool',hang=0,rough=1) # everybody here has felt on his shoes
        if k in(0,1,4,6): cap(p,['6a4a30','5a4a3a','','','4a4038','','5e4634'][k],k!=1)
        elif k in(3,5): e=p.eye[0]; p.lathe([(.088,-.024),(.102,0),(.090,.026)],(0,e[1]+.055,-.014),'head',C[2],'linen',24,sq=(1.02,1.18))
        if k in(2,5,7): p.lathe([(.15,-.05),(.19,.0),(.165,.06),(.10,.07)],(0,1.40,-.07),'chest',C[2],'wool',24,axr(np.array([1.,0,0]),-.5))
        if k in(2,6): p.beard(hc,.012,[0,0,.14,0,0,0,.05][k])
    return p
def geoscorp(): # as long as a cart. It carries its own crystals, and it knows where the ground is thin
    h=.52; f,b=.26,-.22; B=bones(h,1,[0,.52,.34],[0,.50,.50],.12,f,b,[0,.52,-.42])
    C=[([0,.50,-.30],[0,.52,.10],.170,.200,'hips'),([0,.52,.10],[0,.51,.38],.205,.160,'chest'),([0,.50,.44],[0,.48,.56],.130,.090,'head'),([0,.52,-.42],[0,.60,-.66],.120,.105,'tail'),([0,.60,-.66],[0,.86,-.88],.105,.092,'tail'),([0,.86,-.88],[0,1.16,-.90],.092,.080,'tail'),([0,1.16,-.90],[0,1.42,-.72],.080,.074,'tail'),([0,1.42,-.72],[0,1.50,-.46],.095,.060,'tail'),
       ([.14,.46,.40],[.36,.44,.62],.050,.060,'head'),([.36,.44,.62],[.34,.44,.92],.080,.110,'head'),([.40,.45,.96],[.36,.45,1.22],.060,.018,'head'),([.27,.45,.96],[.25,.45,1.16],.046,.016,'head'),
       ([.15,.50,.20],[.40,.62,.30],.042,.034,'fuL'),([.40,.62,.30],[.56,.32,.38],.034,.024,'fmL'),([.56,.32,.38],[.66,.03,.44],.024,.010,'fdL'),([.15,.50,-.16],[.40,.64,-.26],.044,.034,'buL'),([.40,.64,-.26],[.58,.34,-.38],.034,.024,'bmL'),([.58,.34,-.38],[.70,.03,-.48],.024,.010,'bdL')]
    def col(V,N,g):
        s=np.clip(np.sin(V[:,2]*30+V[:,1]*8)*3,0,1)[:,None]; c=hexc('6a2e20')*(1-s)+hexc('964a32')*s; u=np.clip(N[:,1],0,1)[:,None]; c=c*(1-u*.3)+hexc('b87050')*u*.3; l=np.clip((np.abs(V[:,0])-.42)*8,0,1)[:,None]*(V[:,2:3]<.5); c=c*(1-l)+hexc('4a2018')*l; return np.clip(c*g.uniform(.88,1.10,(len(V),1)),0,1)
    def ex(T,g):
        for s in(-1,1):
            for z,z2,bn in((.06,.08,'fu'),(-.02,-.10,'bu')): M=[(s*.17,.50,z),(s*.42,.64,z2),(s*.60,.33,z2*1.3),(s*.72,.03,z2*1.5)]; [T.rod(M[i],M[i+1],.036-.009*i,.028-.009*i,bn+('L' if s>0 else 'R'),'5a281c','bone',7) for i in range(3)]
            T.blob((s*.045,.565,.575),(.018,.018,.014),'head','ffb050','steel',None,8,glow=.8,rough=.2)
        A=[(0,1.50,-.46),(0,1.46,-.28),(0,1.34,-.17)]; [T.rod(A[i],A[i+1],.050-.022*i,.028-.022*i,'tail','2a1210','steel',8,rough=.3) for i in range(2)]
        for i in range(13): z=g.uniform(-.34,.30); x=g.uniform(-.12,.12); d=un(np.array([x*3,1.,g.uniform(-.7,.2)])); c=np.array([x,.66,z]); T.rod(c-d*.04,c+d*g.uniform(.12,.34),g.uniform(.026,.052),.004,'chest' if z>.05 else 'hips',['5ad0ff','8ae8ff','b08aff'][i%3],'steel',6,rough=.12,glow=.40)
    return sculpt('geoscorp',B,C,.036,.0145,col,.004,ex,None,9)
def lizard(): # it does press-ups. Nobody knows why
    h=.15; f,b=.17,-.17; B=bones(h,1,[0,.17,.22],[0,.20,.32],.04,f,b,[0,.15,-.24])
    C=[([0,.15,-.20],[0,.16,.0],.056,.072,'hips'),([0,.16,.0],[0,.17,.18],.072,.056,'chest'),([0,.185,.24],[0,.20,.31],.046,.054,'neck'),([0,.205,.33],[0,.195,.42],.054,.030,'head'),([0,.15,-.24],[0,.11,-.42],.046,.032,'tail'),([0,.11,-.42],[0,.05,-.66],.032,.018,'tail'),([0,.05,-.66],[0,.035,-.90],.018,.006,'tail'),
       ([.05,.15,.16],[.13,.13,.18],.026,.020,'fuL'),([.13,.13,.18],[.16,.05,.20],.019,.014,'fmL'),([.16,.045,.20],[.17,.016,.24],.015,.013,'fdL'),([.05,.14,-.17],[.14,.13,-.15],.030,.022,'buL'),([.14,.13,-.15],[.17,.05,-.19],.021,.014,'bmL'),([.17,.045,-.19],[.18,.016,-.14],.015,.013,'bdL')]
    def col(V,N,g): s=np.clip(np.sin(V[:,2]*52)*2.4,0,1)[:,None]; c=hexc('b8764a')*(1-s)+hexc('7a4028')*s; u=np.clip(-N[:,1],0,1)[:,None]; c=c*(1-u)+hexc('e0c090')*u; bl=np.clip((V[:,2]-.20)*8,0,1)[:,None]*np.clip((.36-V[:,2])*8,0,1)[:,None]*(V[:,1:2]>.17); c=c*(1-bl*.7)+hexc('3a9aa0')*bl*.7; return np.clip(c*g.uniform(.9,1.1,(len(V),1)),0,1)
    def ex(T,g): [T.rod((0,.225-.06*k/9,.16-.04*k),(0,.262-.07*k/9,.145-.04*k),.008,.001,'chest' if k<4 else 'hips','5a2c1c','bone',4) for k in range(9)]
    return sculpt('lizard',B,C,.024,.0068,col,.002,ex,[(.040,.222,.360,.0085,'e8b040')],8)
def vulture(): # it is not waiting for anybody in particular
    h=.40; f,b=.05,-.05; B=bones(h,1,[0,.62,.16],[0,.60,.32],.05,f,b,[0,.40,-.22])
    C=[([0,.42,-.16],[0,.50,.06],.120,.150,'hips'),([0,.50,.04],[0,.60,.12],.140,.110,'chest'),([0,.66,.15],[0,.72,.24],.052,.034,'neck'),([0,.72,.24],[0,.66,.33],.034,.032,'neck'),([0,.655,.35],[0,.650,.385],.044,.038,'head'),([0,.38,-.20],[0,.22,-.42],.085,.060,'tail'),
       ([.12,.58,.10],[.19,.44,-.06],.070,.085,'chest'),([.19,.44,-.06],[.15,.26,-.30],.080,.030,'chest'),([.06,.38,.02],[.07,.22,.05],.052,.026,'buL'),([.07,.21,.05],[.07,.10,.02],.015,.013,'bmL'),([.07,.10,.02],[.07,.02,.04],.013,.013,'bdL')]
    def col(V,N,g):
        t=np.clip(N[:,1]*.5+.5,0,1)[:,None]; c=hexc('2a211d')*(1-t)+hexc('54433a')*t; q=np.clip(np.sin(V[:,1]*70+np.sin(V[:,2]*40)*2)*2,0,1)[:,None]*.25; c=c*(1-q); hd=np.clip((V[:,2]-.17)*14,0,1)[:,None]*np.clip((V[:,1]-.60)*14,0,1)[:,None]; c=c*(1-hd)+hexc('b8685a')*hd; lg=np.clip((.20-V[:,1])*12,0,1)[:,None]*(V[:,2:3]>-.1); c=c*(1-lg)+hexc('8a7a6a')*lg; return np.clip(c*g.uniform(.92,1.08,(len(V),1)),0,1)
    def ex(T,g):
        T.rod((0,.652,.40),(0,.640,.475),.022,.013,'head','d8c8a8','bone',8); T.rod((0,.642,.470),(0,.605,.488),.013,.002,'head','3a3430','bone',7)
        for k in range(18): a=k/18*6.283; T.rod((np.sin(a)*.07,.655,.12+np.cos(a)*.06),(np.sin(a)*.13,.685-.02*(k%2),.13+np.cos(a)*.11),.026,.006,'chest','b0a090','fur',5)
        for s in(-1,1): [T.rod((s*(.20-.012*k),.42-.03*k,-.08-.035*k),(s*(.15-.02*k),.16+.01*k,-.40-.02*k),.022,.006,'chest','1c1512','fur',5) for k in range(5)]; [T.rod((s*.07,.025,.04),(s*(.07+.035*q),.012,.11),.009,.003,'bdL' if s>0 else 'bdR','8a7a6a','bone',5) for q in(-1,0,1)]
    return sculpt('vulture',B,C,.026,.0095,col,.004,ex,[(.036,.666,.376,.0070,'2a1a10')],8)
if __name__=='__main__':
    B_={'geoscorp':geoscorp,'lizard':lizard,'vulture':vulture}
    for n in sys.argv[1:]:
        p=B_[n]() if n in B_ else who11(n)
        if n not in B_: p.S[:]=[q for q in p.S if len(q['K'])]
        p.save(n,OUT); print(n,sum(len(q['F']) for q in p.S))
