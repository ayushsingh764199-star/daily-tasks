"""The people of the Crystal Underworld: Bastian Quill, Radek Thorne, Isolde Marl, the crystal sentinels, Orin, Nell, Irik, and the townspeople."""
from ecast import *
from heroes import crystal
STEEL=dict(rough=.45,metal=.9)
def lamp(p,c,bone,col='8fd0ff',s=1.): # a small crystal lamp
    c=np.array(c,float); p.lathe([(.030*s,0),(.034*s,.008*s),(.030*s,.014*s)],c-[0,.05*s,0],bone,'4a4550','steel',12,**STEEL); p.lathe([(.034*s,0),(.020*s,.022*s),(.0,.026*s)],c+[0,.045*s,0],bone,'4a4550','steel',12,**STEEL); p.blob(c,(.020*s,.045*s,.020*s),bone,col,glow=.8,rough=1,n=8); [p.rod(c+[np.sin(a)*.030*s,-.05*s,np.cos(a)*.030*s],c+[np.sin(a)*.030*s,.05*s,np.cos(a)*.030*s],.003*s,.003*s,bone,'4a4550','steel',4) for a in np.arange(4)*1.57]
def cap_(p,col,r=1.): e=p.eye[0]; p.lathe([(.0,.108),(.045,.104),(.085,.080),(.100*r,.040),(.104*r,.0),(.108*r,-.008),(.100,-.012)],(0,e[1]+.055,-.012),'head',col,'leather',24,sq=(1.02,1.22))
def who5(n):
    fist=(.95,1.15)
    if n=='quill': # thin, ink to the elbows, map cases on his back, a pen as long as a spear
        p=Person(muscle=-.4,fat=-.8,old=.6,curl=fist,shape={'nose/nose-hump-incr':.6,'nose/nose-scale-vert-incr':.4,'*cheek/cheek-inner-incr':.7,'mouth/mouth-angles-down':.4}); p.face('old_caucasian_male','grey',6,'8a8480','short04','a8a29c',tone=(.86,.86,.92)); p.beard('a09a94',.006,.09)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0118,.0086,.008),'head','cfc0ff',glow=.40,rough=1,n=10); p.lathe([(.021,-.002),(.024,0),(.021,.002)],q+[0,-.001,.026],'head','8a7a50','steel',16,axr(np.array([1.,0,0]),1.57),**GOLD) # spectacles
        dress(p,'3e3c46','linen','2a2830','1a181c',tail=.55,belt='2a2024'); p.cloak(.30,1.5,'34323e','wool',.45,seed=8,flare=.12); p.mantle(1.26,'45424e','wool',.10,.018,.012); rags(p,'b8ab8c',16,(.70,1.05),(.16,.34),9,'linen',.20); trim(p,1.02,.05,'2a2024',.020)
        for S in 'LR': bracer(p,S,'14121a','linen',.30,1.0,.024); bracer(p,S,'5a5668','linen',.0,.32,.030)
        for i in range(5): x=-.13+.065*i; a=np.array([x*.6,.98,-.17]); b=a+np.array([x*1.2,.62+.05*(i%2),-.02]); p.rod(a,b,.026,.026,'chest',['6a4a34','54402f','7a5a3c'][i%3],'leather',10); p.lathe([(.029,0),(.029,.02)],b,'chest','8a7448','steel',10,**GOLD)
        ribbon(p,np.array([-.10,1.40,.10]),[[0,0,0],[.02,-.03,.10],[.05,-.30,.12],[.03,-.75,.14]],.10*np.ones((26,1)),'chest','c4b794','linen',rough=.9) # the map he cannot finish
        g=grip(p); d=un(np.array([0,-.10,.99])); p.rod(g-d*.50,g+d*.86,.013,.012,'haR','c8bfae','bone',9); p.lathe([(.016,0),(.024,.05),(.022,.12),(.002,.34)],g+d*.84,'haR','6a6478','steel',10,axr(np.array([1.,0,0]),np.arctan2(d[2],d[1])),**STEEL); [p.rod(g-d*(.50+.03*i),g-d*(.62+.03*i)+np.array([q*.06,.03,0]),.006,.001,'haR','d8d2c8','fur',5) for i in range(6) for q in(-1,1)]; p.blob(g+d*1.17,(.012,.012,.03),'haR','b9a0ff',glow=.7,rough=1,n=8)
    elif n=='radek': # a big miner in a dead man's coat, one bright lantern chained to his chest, a pick
        p=Person(muscle=1.,fat=.25,old=.45,curl=fist,shape={'head/head-square':.7,'torso/torso-scale-horiz-incr':.4,'mouth/mouth-angles-down':.7}); p.face('middleage_caucasian_male','blue',7,'2a221e','short03','3a2e26',tone=(.80,.78,.78)); p.beard('3a2f28',.016,.10)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0125,.009,.008),'head','ffd080',glow=.42,rough=1,n=10)
        dress(p,'3a3632','linen','2a2624','16120f',tail=.48,belt='20160f'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.72)&(V[:,1]<p.j['head'][1]-.03),.030,6,'4e3f30','leather',hang=1,rough=.78); trim(p,1.03,.056,'1e1510',.024); p.skirt(1.0,.42,.10,.044,7,.016,.25,.4,None,'44372b','leather',bone=.9,seed=3); rags(p,'2c2622',16,(.6,1.0),(.2,.5),11,'linen',.21)
        for S in 'LR': pauldron(p,S,'4a4238','leather',r=(.128,.075,.135),n=3,metal=0,rough=.8); bracer(p,S,'2a211a','leather',.12,.98,.036); bracer(p,S,'33302c','steel',.30,.62,.048,**RUST); bracer(p,S,'241c16','leather',.08,.95,.038,'sh')
        cap_(p,'3a332c'); [chain(p,a,b,'chest',.011,.12,'5a5048') for a,b in(((-.20,1.42,.10),(.20,1.12,.16)),((.20,1.42,.10),(-.20,1.12,.16)))]; z=p.hullr(1.24)[0]+.10; lamp(p,(0,1.24,z),'chest','ffc870',2.4)
        for i in range(6): a=2.0+i*.46; r=p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.07; lamp(p,(np.sin(a)*r,.92,np.cos(a)*r),'hips',['3a3630','2c2a28'][i%2],1.3) # and the nine that went out
        g=grip(p); d=un(np.array([0,-.28,.96])); p.rod(g-d*.36,g+d*.86,.019,.021,'haR','3e2e22','bark',10); h_=g+d*.80; u=np.cross(d,[1.,0,0]); pr=None
        for t in np.linspace(-1,1,13): q=h_+u*t*.44-d*.16*t*t; pr is not None and p.rod(pr,q,.038*(1-.86*abs(t))+.004,.038*(1-.86*abs(t))+.004,'haR','5e5a60','steel',8,**STEEL); pr=q
        p.blob(h_,(.040,.046,.050),'haR','443c3a','steel',None,12,5.,**RUST)
    elif n=='isolde': # an old spinner wound in her own thread; fingers worn to spindles
        p=Person('female',old=.75,fat=-.7,muscle=-.5,curl=(.5,.6),shape={'*cheek/cheek-inner-incr':.8,'*cheek/cheek-bones-incr':.6,'nose/nose-hump-incr':.5,'mouth/mouth-scale-vert-decr':.4}); p.face('old_caucasian_female','grey',4,'b8b2b0','rehmanpolanski_hair_bun_brown','d8d2d2',tone=(.86,.84,.90),arms=True); hairback(p,.04)
        for q in p.eye: p.blob(q+[0,0,.0085],(.0112,.0082,.008),'head','e8d0ff',glow=.45,rough=1,n=10)
        dress(p,'4a4252','linen','352f3c','1c181f',tail=.0,belt=None); p.skirt(1.03,.06,.14,.024,12,.024,.30,0,None,'4c4456','linen',rows=18,seed=4); p.skirt(1.03,.30,.14,.036,9,.022,.5,0,None,'5e5468','linen',rows=16,seed=5); p.mantle(1.18,'8a80a0','wool',.16,.024,.012); rags(p,'b4acc4',26,(.8,1.3),(.3,.8),6,'linen',.17); rags(p,'8a80a0',18,(.4,.9),(.3,.6),7,'linen',.22)
        for i in range(16): y=.86+i*.036; r=p.hullr(min(y,1.36)); m=36; pts=[np.array([np.sin(k/m*6.283)*(r[int(k/m*72)%72]+.040),y+.03*np.sin(k/m*6.283+i),np.cos(k/m*6.283)*(r[int(k/m*72)%72]+.040)]) for k in range(m+1)]; [p.rod(a,b,.0045,.0045,'chest' if y>1.05 else 'hips','cfc8de','linen',4) for a,b in zip(pts[:-1],pts[1:])]
        for S,s in(('L',1),('R',-1)):
            bracer(p,S,'6a6078','linen',.05,.80,.026,noise=.004); j=p.V[:NV][p.dom[:NV]==RI['ha'+S]].mean(0)
            for k in range(4): a=j+[s*.006,-.05,-.03+.02*k]; p.rod(a,a+[s*.01,-.17,.012*(k-1.5)],.007,.001,'ha'+S,'e0d8cc','bone',6)
        for i in range(5): a=-.9+i*.45; r=p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.075; c=np.array([np.sin(a)*r,.90,np.cos(a)*r]); p.lathe([(.004,-.07),(.028,-.02),(.028,.02),(.004,.07)],c,'hips',['cfc8de','a59ac0','e0dcea'][i%3],'linen',10); p.rod(c-[0,.10,0],c+[0,.10,0],.004,.004,'hips','6a4a34','bark',5)
        g=grip(p); p.rod(g+[0,-.30,.0],g+[0,.95,-.02],.014,.011,'haR','4a382c','bark',9); c=g+[0,.80,-.02]; p.lathe([(.01,-.18),(.075,-.05),(.085,.06),(.02,.24)],c,'haR','d8d2e6','fur',16,rough=.9); crystal(p,c+[0,.24,0],np.array([0,1.,0]),.20,.026,'haR','b48cf5',.5,seed=3) # a distaff
    elif n=='sentinel': # armour with nobody in it: crystal grew into the empty places
        p=Person(muscle=.8,old=.4,curl=fist,shape={'torso/torso-scale-horiz-incr':.6}); p.face('middleage_caucasian_male','grey',1,'2a2830',None,tone=(.3,.28,.36),bald=True)
        for q in p.S:
            if q['skin']: q['C']=q['C']*.16
        c,c2='4c4a56','2a2832'; dress(p,'24222a','linen','1e1c24','141218',tail=.0,belt=None); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.02),.018,5,c2,'mail',hang=1,**STEEL); cuirass(p,c,off=.040,**STEEL); tassets(p,c,.70,**STEEL)
        for S in 'LR': pauldron(p,S,c,r=(.132,.088,.138),n=3,**STEEL); bracer(p,S,c,'steel',.08,.97,.040,**STEEL); bracer(p,S,c,'steel',.03,.93,.042,'sh',**STEEL); p.blob(p.j['sh'+S]+[0,0,.05],(.066,.072,.050),'sh'+S,c,'steel',**STEEL)
        g=np.random.default_rng(12); cr=lambda o,d,L,r,b,i:crystal(p,np.array(o,float),un(np.array(d,float)),L,r,b,['8a5cf0','a77cf5','6a8cf5'][i%3],.42,seed=i)
        for i in range(17): a=g.uniform(-2.9,2.9); y=g.uniform(1.06,1.40); r=p.hullr(min(y,1.34))[int((a%6.283)/6.283*72)%72]; q=np.array([np.sin(a),0,np.cos(a)]); cr(q*r+[0,y,0],q+[0,g.uniform(.3,1.4),0],g.uniform(.10,.30),g.uniform(.018,.040),'chest',i)
        e=p.eye[0]; p.lathe([(.0,.120),(.040,.117),(.082,.092),(.102,.045),(.106,-.01),(.104,-.07),(.108,-.10),(.099,-.10),(.095,.0)],(0,e[1]+.035,-.010),'head',c,'steel',28,sq=(1.0,1.16),**STEEL); p.blob((0,e[1]-.01,.085),(.066,.016,.03),'head','0c0a10','steel',None,12,3.); [p.blob((s*.028,e[1]-.01,.108),(.012,.008,.008),'head','cbb0ff',glow=.95,rough=1,n=8) for s in(-1,1)]
        for i in range(7): a=i/7*6.283; cr((np.sin(a)*.05,e[1]+.125,np.cos(a)*.06-.02),(np.sin(a)*.6,1,np.cos(a)*.6-.3),g.uniform(.10,.24),.022,'head',i)
        for i in range(5): cr(p.j['ua'+'LR'[i%2]]+np.array([0,.05,-.03+.02*i]),((1 if i%2==0 else -1)*.8,1,-.2),g.uniform(.14,.30),.030,'ua'+'LR'[i%2],i)
        gr=grip(p); d=un(np.array([0,-.28,.96])); p.rod(gr-d*.30,gr+d*.62,.018,.019,'haR','3a3844','steel',8,**STEEL); [crystal(p,gr+d*(.60+.05*i),un(d+np.array([np.sin(i*1.3)*.5,np.cos(i*1.3)*.5,0])),[.52,.34,.30,.26,.22,.2][i],[.06,.045,.04,.04,.035,.03][i],'haR','8a5cf0',.5,seed=i) for i in range(6)]
    elif n=='orin': # short, stocky, trimmed beard, leather cap, bronze apron
        p=Person(muscle=.8,fat=.75,old=.62,curl=(.7,.9),shape={'torso/torso-scale-horiz-incr':.6,'head/head-square':.4,'nose/nose-scale-horiz-incr':.4}); p.face('old_caucasian_male','brown',8,'6a625c','short02','6a625c',tone=(.95,.86,.80),arms=False); p.beard('78706a',.012,.045); dress(p,'5e5870','linen','38343e','1e1a1c',tail=.42,belt='3a2a1c'); cap_(p,'4e3626',1.04)
        p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.86)&(V[:,1]<1.36)&(V[:,2]>-.03)&(abs(V[:,0])<.18),.030,6,'8a6234','steel',hang=1,rough=.5,metal=.55); p.skirt(1.0,.46,.05,.036,3,.006,.02,0,(-1.0,1.0),'7a5630','leather',rows=9,seed=2)
        for S in 'LR': bracer(p,S,'4a3424','leather',.25,.98,.032); bracer(p,S,'8a6234','steel',.40,.60,.040,rough=.5,metal=.6)
        e=p.eye[0]; lamp(p,(0,e[1]+.095,.125),'head','9fdcff',.8); [p.lathe([(.020,-.004),(.026,0),(.020,.004)],q+[0,.075,.030],'head','8a7040','steel',14,axr(np.array([1.,0,0]),1.2),**GOLD) for q in p.eye]
        for i in range(4): a=-.9+i*.6; r=p.hullr(1.0)[int((a%6.283)/6.283*72)%72]+.060; crystal(p,np.array([np.sin(a)*r,.96,np.cos(a)*r]),np.array([0,1.,0]),.09,.014,'hips',['8a5cf0','58b4f0'][i%2],.3,seed=i)
        g=grip(p); d=un(np.array([0,-.2,.98])); p.rod(g-d*.10,g+d*.24,.012,.011,'haR','5a4028','bark',8); p.blob(g+d*.24,(.022,.028,.055),'haR','6e7074','steel',np.stack([[1,0,0],d,np.cross([1,0,0],d)],1),14,7.,**STEEL)
    elif n=='nell': # the foreman: rope over one shoulder, helmet with a lamp
        p=Person('female',old=.42,fat=.15,muscle=.6,curl=(.6,.7),shape={**FEM,'*cheek/cheek-bones-incr':.5,'mouth/mouth-angles-up':.2}); p.face('middleage_caucasian_female','brown',4,'3a2a20','short04','5a4030',tone=(.96,.86,.80)); dress(p,'6a6472','linen','3a3640','1f1a1c',tail=.0,belt='3a2718'); p.skirt(1.02,.62,.08,.026,7,.012,.05,.4,None,'4a4450','leather',rows=12,seed=2); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.90)&(V[:,1]<1.38),.022,5,'5a4632','leather',hang=1,rough=.75)
        for S in 'LR': bracer(p,S,'4a3826','leather',.35,.98,.028); bracer(p,S,'33261b','leather',.05,.92,.032,'sh'); pauldron(p,S,'5a4632','leather',r=(.10,.06,.11),n=2,metal=0,rough=.8)
        e=p.eye[0]; p.lathe([(.0,.108),(.045,.104),(.085,.080),(.100,.040),(.106,.0),(.128,-.012),(.126,-.018),(.098,-.006)],(0,e[1]+.055,-.012),'head','6a6470','steel',26,sq=(1.02,1.22),**STEEL); lamp(p,(0,e[1]+.115,.128),'head','9fdcff',1.)
        for i in range(5): m=30; o=.012*i; pts=[np.array([np.sin(t)*(.21+o*.4)-.01,1.20+np.cos(t)*(.26+o*.3),.02+.13*np.sin(t+.5)+o*.5]) for t in np.linspace(0,6.283,m)]; [p.rod(a,b,.010,.010,'chest',['b8a888','a89878'][i%2],'linen',6) for a,b in zip(pts[:-1],pts[1:])] # her rope
    elif n=='irik': # ink stains, a roll of paper, a plumb line
        p=Person(muscle=-.1,fat=-.3,old=.25,curl=(.5,.6),shape={'nose/nose-hump-incr':.3,'mouth/mouth-angles-up':.2}); p.face('young_caucasian_male','blue',2,'6a4a2c','bob01','7a5432',tone=(.98,.90,.86)); dress(p,'7a7264','linen','44404a','241e1c',tail=.40,belt='3a2718'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.88)&(V[:,1]<1.38),.020,5,'4e4a62','wool',hang=1,rough=.85); p.mantle(1.27,'5e5878','wool',.05,.016,.010)
        for S in 'LR': bracer(p,S,'2a2630','linen',.55,1.0,.022)
        for i in range(3): a=np.array([-.10+.06*i,1.0,-.16]); p.rod(a,a+np.array([-.12+.12*i,.50,-.03]),.022,.022,'chest',['c8bb98','b8aa86','d4c8a8'][i],'linen',10)
        e=p.eye[0]; p.rod(np.array([.082,e[1]+.02,-.01]),np.array([.085,e[1]+.03,.13]),.004,.003,'head','c8a040','bark',5); p.rod((.19,1.0,.08),(.20,.70,.10),.002,.002,'hips','c8bfae','linen',4); p.lathe([(.0,-.03),(.012,0),(.004,.02)],(.20,.69,.10),'hips','8a7040','steel',8,**GOLD)
    else: # townspeople: u00 to u07
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+120); C=[('6a667a','3a3642','5a4a3a'),('7a7488','443e50','a89ac0'),('5c6068','32343c','6a5a48'),('8a8494','4a4454','5a8a9a'),('6e6258','3c3632','7a6a8a'),('5e5a72','36323e','c0a870'),('54525e','2c2a32','8a7a5a'),('7c7686','4e485a','6a4a6a')][k]; old=[.30,.1,.7,.5,.08,.2,.5,.88][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.3,.6),muscle=g.uniform(.1,.7),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.5)}); sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+'_caucasian_'+('female' if w else 'male'); hr=['short04','bob01','short01','ponytail01','short02','long01','short03','rehmanpolanski_hair_bun_brown'][k]; hc=['3a2c22','2a2024','aca69e','7a4a2a','8a6a42','4a3424','4e4842','d2ccc6'][k]
        p.face(sk,['blue','brown','grey','green'][k%4] if os.path.exists(DIR+'textures/eyes_green.png') else ['blue','brown','grey','blue'][k%4],[5,2,6,3,2,3,7,4][k],hc,hr,hc,tone=[(1.,.93,.90),(1,.95,.94),(.97,.92,.92),(.98,.91,.87),(1.,.92,.88),(.86,.72,.62),(.96,.88,.85),(.99,.94,.94)][k],lash=w); dress(p,C[0],'linen',C[1],'241e20',tail=.0 if w else .45,belt=None if w else '33261e')
        if w: hairback(p,.04); p.skirt(1.03,.10,.08,.020,8,.014,.02,0,None,C[1],'wool',rows=14,seed=k); p.skirt(1.02,.36,.05,.034,3,.008,.02,0,(-.9,.9),'c4c0cc' if k!=5 else C[2],'linen',rows=9,seed=k+1); trim(p,1.02,.045,C[2],.016,rough=.85); k in(1,3,7) and p.mantle(1.25,C[2],'wool',.06,.016,.010)
        else: p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.84)&(V[:,1]<1.34),.024,5,C[2],'leather',hang=1,rough=.78)
        for S in 'LR': bracer(p,S,C[1] if not w else C[0],'leather' if not w else 'linen',.45,.96,.028); p.lathe([(.034,-.004),(.038,0),(.034,.004)],p.j['ha'+S]+[0,.02,0],'ha'+S,'8ab4f0','linen',12) # a thread on the wrist
        if k in(0,4,6): cap_(p,['4a4038','4e4a5a','3c3834'][k//2%3] if k!=6 else '3c3834'); lamp(p,(0,p.eye[0,1]+.095,.120),'head','9fdcff',.8)
        if k in(2,6): p.beard(hc,.012,.05 if k==2 else .02)
        if k==0: p.beard(hc,.007)
    return p
if __name__=='__main__':
    for n in sys.argv[1:]: p=who5(n); (n not in('sentinel',)) and soot(p,n); p.save(n,OUT); print(n,'grip',grip(p).round(3)-p.j['haR'].round(3),'eye',p.eye[0].round(3))
