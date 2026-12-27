"""The people of Cherry Blossom Valley: Vespera, the three who stand before her, her echoes and attendants, and the villagers."""
import sys; from heroes import *
GOLD=dict(rough=.3,metal=1)
def robe(p,c1,c2,sash,yb=.10,open_=True,cuff=True,seed=1,under='cfc4ae'):
    dress(p,c1,'linen',c2,'2a211b',tail=.0,belt=None); p.skirt(1.03,yb+.03,.07,.018,7,.012,.0,0,None,under,'linen',rows=14,seed=seed); p.skirt(1.03,yb,.09,.030,7,.014,.0,.34 if open_ else 0,None,c1,'linen',rows=16,seed=seed+1)
    for k in range(3): trim(p,1.00+.035*k,.034,sash,.019,rough=.7)
    nk=p.j['head'][1]
    for q in(-1,1): # the crossed collar
        A=np.array([q*.075,nk-.03,p.hullr(1.32)[0]*.55]); B=np.array([-q*.05,1.08,p.hullr(1.10)[0]+.030]); M_=(A+B)/2; M_[2]=p.hullr(1.24)[0]+.030; prev=A
        for t in np.linspace(.12,1,9): P=(1-t)**2*A+2*t*(1-t)*M_+t*t*B; p.rod(prev,P,.013,.013,'chest',c2,'linen',6); prev=P
    if cuff:
        for S in 'LR': bracer(p,S,c1,'linen',.25,1.02,.034,noise=.003); bracer(p,S,c2,'linen',.90,1.04,.037)
def pins(p,cols,n=3):
    e=p.eye[0]
    for i in range(n): a=-.7+i*.7; c=np.array([.075*np.sin(a)+.05,e[1]+.115,-.055-.02*i]); [p.blob(c+[.014*np.sin(k*1.257),.014*np.cos(k*1.257),0],(.009,.009,.005),'head',cols[i%len(cols)],'linen',n=8) for k in range(5)]; p.blob(c,(.005,)*3,'head','d8b060',n=8)
def lucanblade(p): sword(p,grip(p),'haR',1.28,.060,'b9c0c8','a08a5a',big=1.3)
def age(p,n):
    """Cloth is never clean: darker toward the hem, with stains, and never paper white."""
    g=np.random.default_rng(len(n)+ord(n[0])); P_=g.uniform(2,9,(5,3)); f=g.uniform(0,6,5); k0=.44 if n in('vespera','echo') else .56 if n=='lucan' else .60
    for q in p.S:
        if q['skin'] or q['K'][0,1]>.5 or q['K'][0,2]>.1: continue
        V=q['V']; s_=sum(np.sin(V@P_[i]*1.7+f[i]) for i in range(5))/5; h=np.clip((V[:,1]-.0)/.75,0,1); d=k0*(.52+.48*h**.6)*(1+.22*s_); c=q['C'].copy()
        if n=='vespera': c=c*(1-.16*(1-h))[:,None]; c=c*np.array([.93,.97,1.06])*(1-.25*np.clip(s_*2-.2,0,1))[:,None]
        q['C']=np.clip(c**1.12*d[:,None],0,1)
def who3(n):
    fist=(.55,1.15)
    if n in('vespera','echo'):
        v=n=='vespera'; p=Person('female',old=.12 if v else 0,fat=-1,muscle=-.6,curl=(.28,.18),shape={**FEM,'*cheek/cheek-inner-incr':.8,'*cheek/cheek-volume-decr':.7,'*cheek/cheek-bones-incr':.7,'eyebrows/eyebrows-angle-up':1,'mouth/mouth-angles-down':.6,'*eyes/eye-push1-in':.4})
        p.face('young_caucasian_female','grey' if v else 'blue',4,'2a2426','long01','141216' if v else '7a8490',tone=(.80,.84,.90) if v else (.58,.70,.84),lash=1,arms=True); lips(p,'6a4450' if v else '7a90a8',.5); hairback(p,.06)
        A,B,C=('b8b0a4','8f887e','d8d0c4') if v else ('8fa6ba','6f8598','b0c4d4')
        dress(p,B,'linen',B,'8a8478',sl=-.55,tail=.0,belt=None); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.98)&(V[:,1]<1.30)&(abs(V[:,0])<.17),.024,6,A,'linen',hang=.6,noise=.003); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['uaL'],RI['uaR']])&(V[:,1]>1.24)&(V[:,1]<p.j['head'][1]-.035),.030,5,C,'linen',hang=.4,noise=.006)
        # torn layers, narrow at the hip, longer and more ragged behind
        for k,(yb,fl,rg,cc,sd) in enumerate(((.06,.10,.10,B,3),(-.04,.13,.35,A,5),(.0,.16,.55,C,7),(.26,.15,.55,A,9),(.52,.09,.45,C,11))): p.skirt(1.03,yb+.03,fl,.012+.009*k,13+k,.026,rg,0,None,cc,'linen',rows=20,seed=sd)
        rags(p,A,40,(.45,1.0),(.35,1.05),21,'linen',.17); rags(p,C,18,(1.02,1.34),(.25,.7),22,'linen',.10); rags(p,B,18,(.3,.7),(.4,.8),23,'linen',.22)
        g=np.random.default_rng(5)
        for S in 'LR': # sleeves in tatters
            q=1 if S=='L' else -1; a_=p.j['ua'+S]; b_=p.j['fa'+S]
            for i in range(16): t=g.uniform(.15,1.05); w=g.uniform(0,6.28); c=a_+(b_-a_)*t+np.array([np.cos(w)*.05,0,np.sin(w)*.05]); L=g.uniform(.18,.46); ribbon(p,c,[[0,0,0],[g.normal(0,.03)+q*.01,-L*.5,g.normal(-.02,.03)],[g.normal(0,.05)+q*.02,-L,g.normal(-.05,.04)]],g.uniform(.014,.030)*np.clip((1-np.linspace(0,1,26)[:,None])*2,0,1),'ua'+S if t<.8 else 'fa'+S,[A,B,C][i%3],'linen',rough=.95)
        e=p.eye[0]; top=np.array([0,e[1]+.075,-.04])
        def strand(a,y0,L,w,col,out,lift,lay='linen'):
            d=np.array([np.sin(a),0,np.cos(a)]); c=top+np.array([d[0]*.088,y0,d[2]*.100]); k=g.uniform(.8,1.2); pts=[[0,0,0]]
            for t in (.18,.42,.70,1.0): pts.append([d[0]*out*t**.7*k+g.normal(0,.03*t)+.05*np.sin(t*6+a),-L*t+lift*np.sin(t*np.pi)*.12,d[2]*out*t**.7*.6*k-.16*t*L+g.normal(0,.03*t)])
            u_=np.linspace(0,1,26)[:,None]; w=w*np.clip((1-u_)*2.2,0,1)**.8*(.75+.25*np.sin(u_*9+a)); ribbon(p,c,pts,w,'head',col,lay,rough=.75)
        for i in range(130): a=np.pi+g.uniform(-1.95,1.95); strand(a,g.uniform(-.06,.050),g.uniform(.55,1.45),g.uniform(.010,.024),['120f12','1a1619','0c0a0d'][i%3] if v else ['5d7488','708a9e'][i%2],g.uniform(.10,.46),g.uniform(0,1.4)) # long hair, moving as if under water
        for i in range(46): a=np.pi+g.uniform(-1.9,1.9); strand(a,g.uniform(.03,.058),g.uniform(.5,1.6),g.uniform(.008,.026),[C,A,'c9c1b4' if v else 'a0b8cc'][i%3],g.uniform(.20,.50),g.uniform(.4,1.6)) # what is left of the veil
        p.shell(lambda V,d:(d==RI['head'])&(V[:,1]>e[1]+.045)&(V[:,2]<e[2]-.045),.026,4,C,'linen',.002) # its lace cap
        e=p.eye[0]
        for i in range(13): # a crown of dead blossom
            a=-1.5+i*.25; c=np.array([.098*np.sin(a),e[1]+.088+.018*np.cos(a*2.3),.095*np.cos(a)-.025]); [p.blob(c+np.array([.013*np.sin(k*1.257+i),.013*np.cos(k*1.257+i),.004]),(.010,.010,.005),'head',['c9b4b0','a48e8c','e0d2cc'][i%3] if v else 'c4d6e4','linen',n=8) for k in range(5)]
        if v:
            for S in 'LR': # long dark nails
                for f in range(4): c=p.V[:NV][p.dom[:NV]==RI['ha'+S]]; t_=c[np.argsort(c[:,1])[f*7]]; p.rod(t_+[0,.006,0],t_-[0,.030,-.004],.0042,.0008,'ha'+S,'1a1214','bone',6)
            for q in p.eye: p.blob(q+[0,0,.0085],(.0105,.0075,.0075),'head','c4d8f0',glow=.34,rough=1,n=10)
        else:
            for q in p.eye: p.blob(q+[0,0,.009],(.0125,.009,.008),'head','bfe4ff',glow=.6,rough=1,n=10)
    elif n=='hollow': # an attendant who is still waiting to be told that the wedding is over
        p=Person(old=.5,fat=-1,muscle=-.6,curl=(.35,1.15),shape={'*cheek/cheek-inner-incr':1,'*cheek/cheek-volume-decr':1,'*eyes/eye-push1-in':.9}); p.face('middleage_caucasian_male','grey',4,'2a2624','short01','4a464a',tone=(.62,.66,.72))
        for q in p.eye: p.blob(q+[0,0,.007],(.0125,.010,.009),'head','dfe8ff',glow=.5,rough=1)
        dress(p,'7d7468','linen','3b3a40','1b181a',tail=.0,belt=None); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.04),.018,5,'4a3f55','wool',hang=1); p.skirt(1.0,.50,.07,.030,5,.010,.10,.4,None,'4a3f55','wool',bone=.9,seed=4); trim(p,1.0,.040,'8a7a4a',.012,rough=.5,metal=.7)
        for S in 'LR': bracer(p,S,'4a3f55','wool',.05,.95,.028); bracer(p,S,'b8ab94','linen',.92,1.04,.032)
        rags(p,'5a5064',10,(.85,1.2),(.2,.5),5); p.cloak(.45,1.6,'3a3346','wool',.35,seed=9); c=np.array([.075,1.32,p.hullr(1.32)[0]+.03]); [p.blob(c+[.016*np.sin(k*1.257),.016*np.cos(k*1.257),0],(.012,.012,.006),'chest','a88a90','linen',n=8) for k in range(5)]
        sword(p,grip(p),'haR',.86,.030,'8d8f96','5a5040',rust=.6)
    elif n=='tobin': # the last guest
        p=Person(muscle=.35,fat=.1,old=.3,curl=fist,shape={'nose/nose-hump-incr':.6,'mouth/mouth-angles-up':.4,'*cheek/cheek-bones-incr':.5}); p.face('middleage_caucasian_male','darkbrown',6,'2a1c14','short02','2c1d15',tone=(.98,.90,.86)); p.beard('2a1c14',.007,.0)
        dress(p,'5e2430','wool','26222a','1c1512',tail=.0,belt=None); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.98)&(V[:,1]<p.j['head'][1]-.05),.018,5,'6e2a38','wool',hang=1); p.skirt(1.0,.56,.08,.030,6,.012,.03,.42,None,'6e2a38','wool',bone=.9,seed=6); trim(p,1.0,.040,'a8883f',.013,**GOLD); trim(p,1.18,.026,'a8883f',.004,**GOLD)
        for i in range(6): p.blob((0,1.04+.05*i,p.hullr(min(1.3,1.04+.05*i))[0]+.026),(.008,.008,.005),'chest','c9a55a','steel',n=8,**GOLD)
        for S in 'LR': bracer(p,S,'5e2430','wool',.05,.94,.026); bracer(p,S,'d8ccb4','linen',.88,1.06,.034,noise=.005); bracer(p,S,'1f1815','leather',.05,.80,.036,'sh'); pauldron(p,S,'6e2a38','wool',r=(.10,.055,.105),n=2,metal=0,rough=.9)
        p.cloak(.40,1.5,'2b2230','wool',.12,seed=14); c=np.array([.08,1.33,p.hullr(1.32)[0]+.035]); [p.blob(c+[.018*np.sin(k*1.257),.018*np.cos(k*1.257),0],(.013,.013,.006),'chest','e6b8c4','linen',n=8) for k in range(5)]
        sword(p,grip(p),'haR',1.05,.026,'c0c5cc','b08a42'); p.lathe([(.055,-.01),(.062,.0),(.050,.02),(.018,.03)],grip(p)+[0,-.02,.05],'haR','b08a42','steel',14,**GOLD)
    elif n=='odile': # the dressmaker
        p=Person('female',old=.62,fat=-.8,curl=(.35,.55),shape={'*cheek/cheek-bones-incr':.9,'*cheek/cheek-inner-incr':.7,'nose/nose-hump-incr':.5,'eyebrows/eyebrows-angle-down':.5,'mouth/mouth-scale-horiz-decr':.4}); p.face('old_caucasian_female','darkbrown',4,'3a3432','ponytail01' if 0 else 'rehmanpolanski_hair_bun_brown','b9b4ae',tone=(.94,.90,.88)); hairback(p,.04)
        robe(p,'2a3440','1c2229','8c3a44',.08,True,seed=11,under='6d6a70'); p.mantle(1.27,'1c2229','wool',.05,.02,.012); rags(p,'d8d0c4',16,(.8,1.1),(.3,.8),6,'linen',.06); rags(p,'8c3a44',8,(.9,1.1),(.4,.9),8,'linen',.05)
        for i in range(12): a=i/12*6.28; r=p.hullr(1.02)[int(i*6)]+.05; c=np.array([np.sin(a)*r,1.0,np.cos(a)*r]); p.lathe([(.012,0),(.013,.004),(.009,.006),(.009,.034),(.013,.036),(.012,.04)],c-[0,.05,0],'hips',['c9bca8','8c3a44','5a7088'][i%3],'linen',8) # reels of thread
        for i in range(9): c=np.array([-.10+.025*i,1.30-.008*(4-abs(i-4)),p.hullr(1.30)[0]+.030]); p.rod(c,c+[0,.055,.012],.0016,.0006,'chest','d0d4da','steel',5,rough=.2,metal=1) # needles
        g=grip(p); p.rod(g-[0,.12,.0],g+[0,-.28*1.0,.96*1.0],.010,.0015,'haR','c9ced6','steel',8,rough=.2,metal=1); T=p # a needle as long as a sword
        p.lathe([(.020,-.004),(.026,0),(.020,.004)],g-[0,.10,0],'haR','c9ced6','steel',14,axr(np.array([0,0,1.]),1.57),rough=.2,metal=1)
    elif n=='lucan': # the groom who came back
        p=Person(muscle=.7,old=.1,curl=(.9,1.15),shape={'head/head-square':.4,'*cheek/cheek-bones-incr':.6,'*cheek/cheek-inner-incr':.5}); p.face('young_caucasian_male','grey',2,'8a8276','short04','b7ad9c',tone=(.76,.80,.86)); c='a9a69c'; st=dict(rough=.42,metal=.9)
        for q in p.eye: p.blob(q+[0,0,.007],(.0125,.0095,.0085),'head','ffffff',glow=.42,rough=1,n=10)
        dress(p,'cfc6b4','linen','5a5650','2a2624',tail=.0,belt=None); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips'],RI['uaL'],RI['uaR']])&(V[:,1]>1.0)&(V[:,1]<p.j['head'][1]-.03),.018,5,'8c8a84','mail',hang=1,rough=.5,metal=.8); cuirass(p,c,off=.034,**st); trim(p,1.05,.042,'b89a55',.010,**GOLD); trim(p,1.22,.038,'b89a55',.005,**GOLD); tassets(p,c,.74,**st)
        p.skirt(1.0,.30,.09,.046,5,.014,.12,.36,None,'d8cfbd','linen',bone=.9,seed=8); fur(p,'c9c0b0',1.29); p.cloak(.08,2.0,'d0c7b6','linen',.35,seed=19,flare=.24,folds=10)
        for S in 'LR': pauldron(p,S,c,r=(.12,.085,.125),**st); bracer(p,S,c,'steel',.10,.96,.034,**st); bracer(p,S,'b89a55','steel',.90,.98,.037,**GOLD); bracer(p,S,c,'steel',.05,.9,.036,'sh',**st); p.blob(p.j['sh'+S]+[0,0,.05],(.058,.064,.042),'sh'+S,c,'steel',**st)
        e=p.eye[0]
        for i in range(15): a=-2.6+i*.37; q=np.array([.094*np.sin(a),e[1]+.090,.112*np.cos(a)-.028]); p.blob(q,(.016,.008,.007),'head','6f7a55' if i%2 else 'd8c0c0','linen',axr(np.array([0,1.,0]),a),8)
        lucanblade(p)
    elif n=='maeve':
        p=Person('female',old=.5,fat=-.1,curl=(.4,.5),shape={'*cheek/cheek-bones-incr':.5,'mouth/mouth-angles-up':.3}); p.face('middleage_caucasian_female' if os.path.exists(DIR+'skins/middleage_asian_female') else 'middleage_caucasian_female','darkbrown',3,'4a4542','bun01' if 0 else 'elvs_reverse_french_braid_bun','8d8882',tone=(.98,.93,.90),lash=1); hairback(p,.04); robe(p,'d9cfc0','8f3a3a','8f3a3a',.08,seed=3); p.cloak(.30,1.7,'8f3a3a','wool',.0,seed=4,flare=.14); p.mantle(1.30,'e6ddce','linen',.02,.012,.006); pins(p,['f0c4d0','e6a0b4'],3)
        A=p.j['haR']; [p.rod(p.j['faR']*(1-t)+A*t+[0,0,.02],p.j['faR']*(1-t)+A*t+[.004,-.05,.03],.006,.004,'faR','d8b8bc','linen',6) for t in(.85,.92)]
    elif n=='ren':
        p=Person(muscle=.8,old=.25,fat=.1,curl=(.6,.8),shape={'head/head-square':.4,'mouth/mouth-angles-up':.4}); p.face('middleage_caucasian_male','darkbrown',7,'1a1512','short03' if 0 else 'short01','1c1613',tone=(.96,.87,.80)); p.beard('1c1613',.006); dress(p,'5a6a58','linen','3a342c','2a2019',tail=.45,belt='3a2718'); p.shell(lambda V,d:np.isin(d,[RI['chest'],RI['hips']])&(V[:,1]>.86)&(V[:,1]<1.30)&(V[:,2]>-.02),.022,5,'4a3626','leather',hang=1,rough=.7)
        for S in 'LR': bracer(p,S,'c8bba0','linen',.30,.62,.022)
        p.lathe([(.075,.0),(.080,.012),(.075,.024)],(0,p.eye[0,1]+.052,-.012),'head','8f3a3a','linen',20,sq=(1.18,1.42)); p.rod([.17,.99,.05],[.19,.78,.07],.012,.010,'hips','6a4c30','bark'); p.blob([.17,1.01,.05],(.022,.030,.05),'hips','6a6d72','steel',n=10,p=4,rough=.5,metal=.9)
    elif n=='asha':
        p=Person('female',old=.1,fat=0,curl=(.45,.5),shape={**FEM,'mouth/mouth-angles-up':.4}); p.face('young_african_female' if os.path.exists(DIR+'textures/skin_young_african_female.png') or os.path.exists(DIR+'textures/skins_young_african_female.png') else 'young_caucasian_female','darkbrown',2,'1a1412','ponytail01' if os.path.exists(DIR+'hair/ponytail01') else 'bob01','1a1412',tone=(.95,.84,.76),lash=1); hairback(p,.05); robe(p,'7d9a80','5a4a68','c9a8b8',.12,seed=7); pins(p,['f0c4d0','ffffff'],3)
        for i in range(16): a=2.0+i*.12; r=p.hullr(1.0)[int((a%6.28)/6.28*72)%72]+.06; p.blob([np.sin(a)*r,.96+.03*(i%3),np.cos(a)*r],(.022,.018,.022),'hips',['e6a0b4','cbb8e0','f4e6b0'][i%3],'linen',n=8)
    else: # villagers: v00 to v07, men even, women odd
        k=int(n[1:]); w=k%2; g=np.random.default_rng(k+50); C=[('6a7f8c','3a4650','a8883f'),('b98a8a','6f3f4a','e0d2b8'),('5f5a48','3a362c','8f3a3a'),('8fa08a','4d5a48','d8b8bc'),('7a5a48','3f2f28','6a7f8c'),('8c7fa0','4c4260','e6ddce'),('4f5f70','2b333c','b89a55'),('c4ab7e','7a5f3a','6f3f4a')][k%8]; old=[.3,.0,.8,.55,.1,.1,.6,.85][k]
        p=Person('female' if w else 'male',old=old,fat=g.uniform(-.4,.6),muscle=g.uniform(-.3,.4),curl=(.45,.55),shape={**(FEM if w and old<.4 else {}),'nose/nose-hump-incr':g.uniform(0,.5),'head/head-square':g.uniform(0,.5) if not w else 0})
        sk=('young' if old<.3 else 'middleage' if old<.7 else 'old')+'_caucasian_'+('female' if w else 'male'); hr=['short01','long01','short03','bob01','short02','elvs_reverse_french_braid_bun','short04','rehmanpolanski_hair_bun_brown'][k]; hc=['1c1613','2a1c14','a9a49c','3a2a22','3a2618','1a1412','6a6560','c4c0ba'][k]
        p.face(sk,'darkbrown',[5,2,6,3,1,2,7,4][k],hc,hr if k!=2 else 'short01',hc,tone=[(.96,.88,.82),(1,.94,.90),(.96,.90,.86),(.98,.88,.80),(.92,.80,.70),(1,.93,.88),(.95,.87,.80),(.97,.92,.88)][k],lash=w)
        if w: hairback(p,.04); robe(p,*C,yb=.10+.03*(k%3),seed=k); k in(1,5) and pins(p,['f0c4d0','ffffff'],3)
        else:
            if k in(0,2): robe(p,*C,yb=.16,seed=k)
            else: dress(p,C[0],'linen',C[1],'2a2019',tail=.55,belt='3a2718'); trim(p,1.0,.036,C[2],.018,rough=.8)
        if k in(2,6): p.beard(hc,.010,.03)
        if k in(3,7): p.mantle(1.26,C[1],'wool',.04,.014,.008)
        if k==4: p.lathe([(.0,.085),(.05,.075),(.13,.020),(.20,-.02),(.205,-.03),(.13,.008),(.05,.06),(.0,.07)],(0,p.eye[0,1]+.075,-.01),'head','b09a68','linen',24,sq=(1,1.05)) # a straw hat
    return p
if __name__=='__main__':
    for n in sys.argv[1:]: p=who3(n); age(p,n); p.save(n,OUT); print(n,'grip',grip(p).round(3)-p.j['haR'].round(3))
