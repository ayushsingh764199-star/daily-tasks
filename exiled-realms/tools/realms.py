"""The Exiled Realms: rigged characters, following the art boards and dossiers in the development kit."""
import people as Z
from people import *
import sculpt, json
E3=dict(L=((.27,1.13,-.03),(.31,.88,.08)),R=((-.27,1.13,-.03),(-.31,.88,.08)),l=((.105,.51,.03),(.12,.09,-.02)),r=((-.105,.51,.03),(-.12,.09,-.02)))
def rig(sh=.185,ps=E3,cape=True):
    L,Lh=ps['L'];R,Rh=ps['R'];l,lf=ps['l'];r,rf=ps['r']; e=lambda a,b,k:tuple(np.array(b)+(np.array(b)-np.array(a))*k)
    return dict(hips=(None,(0,.96,0),(0,1.08,0)),chest=('hips',(0,1.12,0),(0,1.42,0)),head=('chest',(0,1.50,0),(0,1.78,0)),
      uaL=('chest',(sh,1.385,0),L),faL=('uaL',L,Lh),haL=('faL',Lh,e(L,Lh,.35)),uaR=('chest',(-sh,1.385,0),R),faR=('uaR',R,Rh),haR=('faR',Rh,e(R,Rh,.35)),
      thL=('hips',(.085,.94,0),l),shL=('thL',l,lf),thR=('hips',(-.085,.94,0),r),shR=('thR',r,rf),
      cp1=('chest',(0,1.42,-.10),(0,.95,-.20)),cp2=('cp1',(0,.95,-.20),(0,.30,-.30)),sk=('hips',(0,.98,.10),(0,.50,.18)))
def body3(B,sk,top,legs,boot,ps=E3,sh=.185,waist=.115,hip=.135,arm=.046,leg=.078,bust=0,sleeve=1,fem=False,glove=None):
    S=skin(sk);T=top;dep=.72
    B.on('chest','hips'); B.ell((0,1.30,-.005),(sh*.86,.155,sh*.60),T,.05); B.ell((0,1.10,0),(waist,.13,waist*dep),T,.07)
    B.on('hips','thL','thR'); B.ell((0,.965,-.005),(hip,.095,hip*.80),legs,.05); B.on('chest','head'); B.cap((0,1.40,-.012),(0,1.545,.006),.050 if fem else .060,S,.046 if fem else .054,k=.03)
    for q in(-1,1):
        s_='L' if q>0 else 'R'; B.on('chest','ua'+s_); B.cap((q*.05,1.43,-.012),(q*(sh-.02),1.395,-.008),.052,T,.058,k=.05); B.on('chest')
        if bust: B.ell((q*.062,1.300,.066),(.056,.058,.048),T,.045)
        else: B.ell((q*.075,1.335,.055),(.085,.060,.042),T,.05)
        e,h=ps[s_]; s0=(q*sh,1.385,-.005);e=A(e,float);h=A(h,float); B.on('ua'+s_,'chest'); B.ell(s0,(arm*1.45,arm*1.5,arm*1.4),T,.035)
        B.on('ua'+s_,'fa'+s_); B.cap(s0,e,arm*1.18,T,arm*.88,k=.03); mt=T if sleeve else S; fm=e+(h-e)*.32; B.cap(e,fm,arm*.90,mt,arm*.98,k=.02); B.on('fa'+s_,'ua'+s_,'ha'+s_); B.cap(fm,h,arm*.98,mt,arm*.60,k=.02); B.on('ha'+s_); hand(B,h,h-e,glove or S,1.05)
        k_,f=ps[s_.lower()]; h0=A((q*hip*.60,.94,0));k_=A(k_,float);f=A(f,float); B.on('th'+s_,'sh'+s_,'hips'); B.cap(h0,k_,leg*1.12,legs,leg*.74,k=.045); B.on('th'+s_,'sh'+s_); c=k_+(f-k_)*.30+A([0,0,-.014]); B.cap(k_,c,leg*.74,legs,leg*.78,k=.03); B.cap(c,f,leg*.78,legs,leg*.50,k=.03)
        B.on('sh'+s_); t=k_+(f-k_)*.38; B.cap(t,f,leg*.90,boot,leg*.66,k=.01); B.ell(f+A([q*.012,-.045,.055]),(.050,.042,.112),boot,.03); B.cap(t+A([0,.012,0]),t-A([0,.012,0]),leg*.98,boot,k=.008)
def P3(b=14000,h=9000,w=3000): return Part(.0062,b).on('hips'),Part(.0030,h).on('head'),Part(.0052,w).on('haR')
BLK=M('2b2d33',.42,.85,0,0,.0022,70); EDGE=M('6d6a66',.38,.9,0,0,.002,80); BRZ=M('a08a5c',.42,.85,0,0,.0015,90); OX=M('5e1f24',.88,0,0,.22,.002,90); CLK=M('3a2226',.92,0,0,.2,.003,60); MAIL=M('3b3d42',.45,.7,0,0,.004,210); EMB=glow('ff5a2a',1)
HP=(0,1.655,.012)
def kael():
    sh=.212; sculpt.set_rig(rig(sh)); B,H,W=P3(21000,7000,6500)
    body3(B,'2a2a2a',MAIL,M('26272b',.7,.3,0,0,.002,80),BLK,sh=sh,waist=.138,hip=.145,arm=.053,leg=.084,glove=M('2a2422',.7))
    B.on('chest','hips'); B.ell((0,1.33,.030),(.178,.135,.128),BLK,.004); B.ell((0,1.33,-.030),(.176,.150,.115),BLK,.004); B.cap((0,1.44,.135),(0,1.24,.158),.010,EDGE,k=.012)
    for i in range(3): B.ell((0,1.185-.052*i,.012),(.150-.004*i,.036,.120),BLK if i%2==0 else EDGE,.003)
    B.on('chest'); B.box((0,1.345,.163),(.011,.080,.010),BRZ,.003,.002); B.box((0,1.365,.163),(.046,.010,.010),BRZ,.003,.002)
    for a in((0,1.435),(0,1.262),(-.052,1.365),(.052,1.365)): B.ell((a[0],a[1],.160),(.013,.015,.009),BRZ,.003)
    B.on('chest','head'); B.ring((0,1.475,0),.090,.026,BLK,sq=.8,k=.01)
    # big uneven shoulder plates
    for q,n,s_ in((1,5,1.18),(-1,4,1.0)):
        S='L' if q>0 else 'R'
        for i in range(n):
            B.on('chest','ua'+S) if i<2 else B.on('ua'+S); B.ell((q*(.205+.030*i*s_),1.450-.052*i,-.004),((.108-.007*i)*s_,.040,(.112-.008*i)*s_),BLK,.0,rot(0,0,q*-.62)); B.tube([(q*(.205+.030*i*s_+.070*s_),1.415-.052*i,.075),(q*(.205+.030*i*s_+.096*s_),1.395-.052*i,0),(q*(.205+.030*i*s_+.070*s_),1.415-.052*i,-.075)],.0085,.0085,EDGE,.004,6)
        B.on('chest','ua'+S); B.cap((q*.225,1.480,-.01),(q*.300*s_,1.560+.04*(q>0),-.03),.030,BLK,.003,k=.02)
        e,h=A(E3[S][0]),A(E3[S][1]); B.on('fa'+S,'ua'+S)
        for i in range(3): t=.18+.25*i; B.cap(e+(h-e)*t,e+(h-e)*(t+.20),.064-.005*i,BLK,.055-.005*i,k=.003)
        B.ell(e+A([q*.01,0,-.02]),(.058,.052,.058),EDGE,.004); B.cap(e+A([q*.03,.0,-.03]),e+A([q*.075,.05,-.075]),.022,BLK,.003,k=.01); B.on('ha'+S); B.ell(h+(h-e)/np.linalg.norm(h-e)*.03,(.048,.040,.048),BLK,.008)
        k_,f=A(E3[S.lower()][0]),A(E3[S.lower()][1]); B.on('th'+S,'sh'+S); 
        for i in range(3): B.ell(A([q*.115,.86-.095*i,.018]),(.098-.007*i,.062,.100-.006*i),BLK if i%2==0 else EDGE,.004)
        B.ell(k_+A([0,.01,.030]),(.070,.062,.066),EDGE,.004); B.cap(k_+A([0,.02,.075]),k_+A([0,.055,.115]),.024,BLK,.004,k=.012); B.on('sh'+S); B.cap(k_+(f-k_)*.2+A([0,0,.012]),f+A([0,.05,.012]),.074,BLK,.054,k=.004); B.ell(f+A([0,-.035,.07]),(.056,.046,.122),BLK,.01)
    B.on('hips'); B.ring((0,1.030,0),.155,.024,LEATH,sq=.7,k=.004); B.ring((0,.985,0),.162,.014,LEATH,sq=.8,k=.004); B.ell((0,1.030,.150),(.036,.034,.016),BRZ,.004)
    B.on('sk','thL','thR'); B.cloth((0,.0),1.01,.34,.150,.215,OX,5,.018,.009,gap=0,back=0,rag=.10,p=1); 
    B.p.pop(); F=B  # front tabard: a narrow hanging strip, and one behind
    B.on('sk'); B.box((0,.735,.182),(.092,.275,.008),OX,.004,.003,rot(-.10,0,0)); B.box((0,.735,.193),(.008,.095,.006),BRZ,.002,.002,rot(-.10,0,0)); B.box((0,.765,.196),(.036,.007,.006),BRZ,.002,.002,rot(-.10,0,0))
    for i in range(5): B.cap((-.074+.037*i,.48,.208),(-.074+.037*i,.40-.03*((i*3)%4),.216),.014,OX,.003,k=.008)
    B.on('hips','thL','thR'); B.cloth((0,0),1.00,.52,.158,.250,CLK,9,.024,.008,gap=1.5,rag=.16)
    B.on('chest','cp1','cp2'); B.cloth((0,-.045),1.475,.16,.150,.42,CLK,9,.040,.009,back=3.1,rag=.22,p=.85); B.on('chest'); B.tube([(-.17,1.46,.07),(-.05,1.455,.150),(.10,1.485,.10),(.17,1.49,.0),(.12,1.50,-.11),(-.12,1.50,-.11),(-.19,1.475,-.02),(-.17,1.46,.07)],.040,.040,CLK,.02,20); B.ell((-.075,1.445,.172),(.028,.028,.012),BRZ,.003)
    # closed, crowned helm: nothing of the face is ever visible
    x,y,z=HP; H.ell((0,y+.012,z-.008),(.098,.122,.112),BLK,.0); H.cap((0,y-.055,z+.010),(0,y-.115,z+.022),.088,BLK,.070,k=.03); H.cap((0,y+.085,z+.088),(0,y-.120,z+.112),.014,EDGE,.016,k=.018)
    for q in(-1,1): H.box((q*.040,y+.012,z+.105),(.032,.0052,.05),DARK,.002,.0015,rot(0,q*.42,q*.10),op=1); H.ell((q*.036,y+.012,z+.078),(.018,.0035,.004),EMB,0); H.tube([(q*.010,y+.030,z+.112),(q*.045,y+.036,z+.098),(q*.085,y+.028,z+.050)],.0065,.005,EDGE,.004,6)
    for i in range(4):
        for q in(-1,1): H.ell((q*(.030+.012*(i%2)),y-.045-.017*i,z+.108),(.0042,.0042,.03),DARK,.001,op=1)
    H.ring((0,y+.062,z-.008),.106,.012,BRZ,sq=.6,k=.004)
    for i in range(11): a=i*2*math.pi/11; t=.125 if i==0 else .060+.018*(i%2); H.cap((math.sin(a)*.104,y+.066,z-.008+math.cos(a)*.108),(math.sin(a)*.110,y+.066+t,z-.008+math.cos(a)*.114),.0145,BLK if i%2 else BRZ,.0018,k=.004)
    H.on('chest','head'); H.ring((0,1.520,0),.082,.022,MAIL,sq=.8,k=.01)
    # Gravebreaker: cracked black slab with an ember seam. It points forward and down from the right hand
    h=A(E3['R'][1])+A([0,-.035,.035]); d=A([0,-.22,.975]); d/=np.linalg.norm(d); u=np.cross(d,[1,0,0.]); g=lambda t,s=0,n=0:h+d*t+u*s+A([1.,0,0])*n; W.on('haR'); R=np.stack([A([1.,0,0]),d,u],1); R=R if np.linalg.det(R)>0 else np.stack([A([-1.,0,0]),d,u],1)
    W.cap(g(-.30),g(.09),.0165,LEATH,k=.004); W.ell(g(-.33),(.030,.030,.030),BRZ,.006); W.cap(g(.10,-.17),g(.10,.17),.020,BLK,k=.008); [W.cap(g(.10,q*.16),g(.17,q*.215),.022,EDGE,.004,k=.01) for q in(-1,1)]; W.box(g(.13),(.026,.05,.055),BRZ,.006,.006,R)
    for i in range(7):
        t=.22+.165*i; w_=.082-.0045*i; W.box(g(t,.006*(-1)**i),(.0145,.088,w_),BLK if i%2==0 else M('34333a',.4,.85,0,0,.003,60),.006,.0,R)
        for q in(-1,1): W.cap(g(t+.03,q*w_*.9),g(t+.085-.03*(i%2),q*(w_+.040+.012*(i%2))),.021,EDGE,.003,k=.012)
    W.cap(g(1.33),g(1.56),.050,BLK,.004,k=.02); W.tube([g(.20,.008),g(.45,-.012),g(.70,.014),g(.95,-.010),g(1.20,.008),g(1.46,0)],.027,.016,EMB,.0,14)
    for i in range(5): W.cap(g(.32+.22*i,.0),g(.38+.22*i,.045*(-1)**i),.022,EMB,.010,k=.004)
    return [B,H,W]
def folk(sk,iris,hair,top,legs,boot,fem=0,apron=None,hood=None,beard=None,skirt=None,hat=None,old=0,stout=0,bun=0,lamp=0,tool=0,cape=None,arms=1,beads=0):
    def f():
        sh=.158 if fem else .185+.012*stout; sculpt.set_rig(rig(sh)); B,H,W=P3(8500,6800,1700); t=M(top,.85,0,0,.2,.0016,110)
        body3(B,sk,t,M(legs,.88,0,0,.1,.001,100),M(boot,.75,0,0,0,.001,90),sh=sh,waist=(.100 if fem else .118)+.040*stout,hip=.138+.02*stout,arm=.038 if fem else .046,leg=.072 if fem else .078,bust=fem,fem=bool(fem),sleeve=arms)
        B.on('hips'); B.ring((0,1.02,0),.142+.035*stout,.018,LEATH,sq=.7,k=.004); B.box((0,1.02,.120+.03*stout),(.024,.022,.010),BRZ,.004)
        B.on('hips','thL','thR','sk'); B.cloth((0,0),1.01,.13 if skirt else .66,.135+.03*stout,.30 if skirt else .215,M(skirt or top,.86,0,0,.3,.001,100),11,.022,.009,rag=.03,p=1)
        if apron: B.on('sk','thL','thR'); B.box((0,.76,.205+.02*stout),(.125,.26,.008),M(apron,.8,0,0,.1,.002,70),.006,.004,rot(-.16,0,0)); B.on('chest','hips'); B.box((0,1.20,.125+.032*stout),(.095,.150,.010),M(apron,.8,0,0,.1,.002,70),.008,.01,rot(-.03,0,0)); [B.tube([(q*.075,1.33,.125),(q*.10,1.45,.04),(q*.04,1.38,-.12)],.011,.011,M(apron,.8),.004,6) for q in(-1,1)]
        if cape: B.on('chest','cp1','cp2'); B.cloth((0,-.02),1.485,.42,.115,.33,M(cape,.9,0,0,.25,.002,70),9,.030,.010,gap=1.7,rag=.14,p=.72)
        head(H,HP,sk,iris,hair,fem=bool(fem),beard=beard,old=bool(old),lip='9a4c48' if fem else None); x,y,z=HP; h=M(hair,.7,0,0,.1,.002,100)
        if not hood:
            H.ell((0,y+.046,z-.026),(.093,.081,.093),h,.012)
            if fem:
                for q in(-1,1): H.tube([(q*.012,y+.118,z+.048),(q*.066,y+.082,z+.066),(q*.094,y-.01,z+.030),(q*.088,y-.09,z-.01)],.021,.008,h,.01,8)
                if bun: H.ell((0,y+.06,z-.125),.052,h,.012)
                else: H.tube([(0,y+.03,z-.10),(.02,y-.12,z-.14),(.05,y-.28,z-.10)],.045,.012,h,.01,9)
            else: [H.tube([(math.sin(a)*.04,y+.115,z+.04),(math.sin(a)*.085,y+.105,z-.01),(math.sin(a)*.098,y+.03,z-.07)],.020,.006,h,.012,6) for a in np.linspace(-1.2,1.2,7)]
        else:
            c=M(hood,.9,0,0,.25,.002,70); H.ell((0,y+.070,z-.040),(.112,.088,.110),c,.012); H.cloth((0,z-.02),y+.135,y-.20,.075,.155,c,5,.008,.010,gap=2.0,p=.45,zs=1.); H.tube([(-.07,y+.10,z+.055),(0,y+.125,z+.075),(.07,y+.10,z+.055)],.024,.024,c,.015,8)
        if hat: c=M(hat,.95,0,0,.2,.002,90); H.cloth((0,z-.01),y+.105,y+.075,.07,.19,c,3,.006,.010,p=1,zs=1.); H.ell((0,y+.105,z-.012),(.088,.065,.092),c,.02)
        if beads: H.on('chest'); H.tube([(-.08,1.45,.08),(0,1.36,.13),(.08,1.45,.08)],.009,.009,M('7fae8a',.4),0,8)
        h_=A(E3['R'][1])+A([0,-.04,.04]); W.on('haR')
        if lamp: L=h_+A([0,-.19,.03]); W.cap(h_,L+A([0,.10,0]),.004,IRON); W.ell(L,(.036,.055,.036),glow('ffc266',1),0); [W.cap(L+A([math.sin(a)*.044,.07,math.cos(a)*.044]),L+A([math.sin(a)*.044,-.07,math.cos(a)*.044]),.005,IRON) for a in(0,1.05,2.1,3.14,4.2,5.2)]; W.ring(L-A([0,.07,0]),.042,.010,IRON); W.cap(L+A([0,.07,0]),L+A([0,.115,0]),.042,IRON,.006)
        elif tool: W.cap(h_-A([0,0,.10]),h_+A([0,-.03,.26]),.014,WOOD); W.box(h_+A([0,-.03,.28]),(.036,.070,.036),IRON,.008,.004)
        else: W.ell(h_+A([0,.02,-.03]),(.012,.012,.012),LEATH,0)
        return [B,H,W]
    return f
def raider():
    sculpt.set_rig(rig(.195)); B,H,W=P3(9500,5200,2200); lt=M('4a3a2e',.8,0,0,.1,.003,60); body3(B,'9a6b4a',lt,M('2f2c2a',.9),LEATH,sh=.195,waist=.125,arm=.050,glove=LEATH)
    B.on('chest'); B.ell((0,1.33,.02),(.165,.120,.118),M('3a3029',.7,.1,0,0,.004,50),.004); B.tube([(-.16,1.42,.08),(0,1.24,.145),(.14,1.05,.12)],.018,.018,IRON,.004); B.on('chest','uaR'); B.ell((-.235,1.43,0),(.10,.05,.095),IRON,.0,rot(0,0,.55)); [B.cap((-.24,1.46,.05-.05*i),(-.30,1.55,.06-.06*i),.018,IRON,.002,k=.01) for i in range(3)]
    B.on('hips'); B.ring((0,1.02,0),.150,.022,LEATH,sq=.7,k=.004); B.on('hips','thL','thR','sk'); B.cloth((0,0),1.01,.56,.145,.235,M('5a3f2c',.92,0,0,.15,.003,60),8,.026,.009,gap=.8,rag=.18); B.on('chest','cp1'); B.cloth((0,-.02),1.49,1.02,.115,.27,M('6b5a45',.98,0,0,.3,.010,60),7,.03,.018,rag=.14,p=.6)
    head(H,HP,'9a6b4a','6a4a2a','1a1310',beard='1a1310'); x,y,z=HP; c=M('3a2f2a',.92,0,0,.2,.002,70); H.ell((0,y+.070,z-.030),(.110,.085,.108),c,.012); H.cloth((0,z-.02),y+.135,y-.20,.075,.155,c,5,.008,.010,gap=2.0,p=.45,zs=1.); H.box((0,y-.052,z+.070),(.060,.036,.044),M('6e2a24',.9,0,0,.2),.024,.008)
    h=A(E3['R'][1])+A([0,-.035,.035]); W.on('haR'); W.cap(h-A([0,-.05,.22]),h+A([0,-.10,.52]),.0155,WOOD); W.box(h+A([0,-.14,.46]),(.010,.085,.060),IRON,.004,.01); W.cap(h+A([0,-.23,.40]),h+A([0,-.23,.54]),.014,EDGE,k=.02)
    return [B,H,W]
def revenant():
    sculpt.set_rig(rig(.19)); B,H,W=P3(11000,5000,2600); tw=M('3a3028',.9,0,0,.05,.010,34); body3(B,'6f6a58',tw,tw,tw,sh=.19,waist=.075,hip=.105,arm=.034,leg=.054,glove=tw)
    B.on('chest'); Z.ribs(B,(0,1.27,.02),.135,.26,BONE,5,.011,.7,.85); B.ell((0,1.28,.03),(.045,.055,.04),glow('7dffb0',.8),0)
    r=np.random.default_rng(2)
    for b,(a,e) in {k:(v[1],v[2]) for k,v in sculpt.RIG.items() if k[:2] in('ua','fa','th','sh','ch')}.items():
        B.on(b); a,e=A(a,float),A(e,float)
        for i in range(5): t=r.uniform(.1,.95); p=a+(e-a)*t; d=r.normal(size=3); d[1]*=.6; d/=np.linalg.norm(d); s_=.10 if b=='chest' else .035; B.cap(p+d*s_*.6,p+d*(s_+.085),.013,M('5a4a38',.8),.0015,k=.008)
    B.on('hips','thL','thR','sk'); B.cloth((0,0),1.02,.42,.105,.21,M('2e3430',.95,0,0,.2,.004,40),8,.03,.009,gap=1.0,rag=.32); B.on('chest','cp1','cp2'); B.cloth((0,-.03),1.46,.55,.12,.30,M('2a2f2e',.95,0,0,.2,.004,40),7,.035,.009,back=3.0,rag=.36)
    skullface(H,HP,.98,M('b9b096',.6,0,0,.2,.003,60),glow('7dffb0',1),.012,7); x,y,z=HP
    for q in(-1,1): H.tube([(q*.05,y+.10,z-.02),(q*.13,y+.20,z-.03),(q*.17,y+.33,z+.02)],.018,.003,tw,.01,8); H.cap((q*.13,y+.20,z-.03),(q*.22,y+.25,z+.02),.010,tw,.002,k=.01)
    h=A(E3['R'][1])+A([0,-.035,.035]); W.on('haR'); W.tube([h-A([0,0,.10]),h+A([.02,-.06,.20]),h+A([-.02,-.16,.52]),h+A([.03,-.20,.80])],.024,.005,tw,.01,10); [W.cap(h+A([0,-.05*i-.03,.16*i+.15]),h+A([.05*(-1)**i,.02-.05*i,.16*i+.22]),.012,BONE,.002,k=.01) for i in range(4)]
    return [B,H,W]
def wisp():
    sculpt.set_rig(rig(.17)); B,H,W=P3(9000,5200,500); c=M('25343c',.95,0,.05,.9,.004,40)
    B.on('chest','hips'); B.ell((0,1.30,0),(.13,.17,.09),c,.04); B.on('hips','sk','cp1','cp2'); B.cloth((0,-.02),1.42,.22,.085,.30,c,9,.050,.012,rag=.55,p=1.2); B.on('chest','hips'); B.cloth((0,0),1.50,.95,.075,.25,M('314650',.95,0,.05,.9,.004,40),8,.04,.012,gap=1.2,rag=.30,p=.7)
    for q in(-1,1): S='L' if q>0 else 'R'; e,h=E3[S]; B.on('ua'+S,'fa'+S); B.cap((q*.16,1.40,0),e,.042,c,.032,k=.03); B.on('fa'+S,'ha'+S); B.cap(e,h,.030,M('9fb6b4',.5,0,.05,.8),.017,k=.02); B.on('ha'+S); Z.claw(B,h,(0,-.5,.6),M('9fb6b4',.5,0,.05,.8),.24,4,.012,.5,BONE,.3)
    skullface(H,HP,.95,M('aebfb8',.5,0,.08,.6,.002,60),glow('8ff5ff',1),.03,7); x,y,z=HP; H.ell((0,y+.070,z-.040),(.118,.095,.115),c,.012); H.cloth((0,z-.02),y+.135,y-.22,.078,.165,c,5,.010,.010,gap=1.9,p=.45,zs=1.); W.ell((0,1.29,.05),(.040,.050,.035),glow('8ff5ff',1),0)
    W.p[-1]=W.p[-1][:6]+(('chest',),); return [B,H,W]
def morthael():
    R_=dict(hips=(None,(0,.6,0),(0,1.6,0)),chest=('hips',(0,1.9,-.05),(0,3.0,-.05)),head=('chest',(0,3.25,.15),(0,3.9,.25)))
    for q,s in((1,'L'),(-1,'R')): R_['ua'+s]=('chest',(q*.72,3.02,0),(q*1.42,2.15,.12)); R_['fa'+s]=('ua'+s,(q*1.42,2.15,.12),(q*1.30,1.18,.82)); R_['ha'+s]=('fa'+s,(q*1.30,1.18,.82),(q*1.26,.86,1.05))
    R_['cp1']=('hips',(0,1.5,.35),(0,.8,.6)); R_['cp2']=('cp1',(0,.8,.6),(0,.05,.9)); sculpt.set_rig(R_); B=Part(.0165,26000).on('hips'); H=Part(.0085,17000).on('head'); W=Part(.012,7000).on('chest')
    rb=M('2b2a2b',.95,0,0,.15,.012,16); rb2=M('46433f',.95,0,0,.3,.008,20); bone=M('a59c86',.6,0,0,.25,.006,26); pale=M('8b8578',.6,0,0,.5,.006,34); wd=M('3a3027',.85,0,0,0,.012,18)
    B.on('chest','hips'); B.ell((0,2.72,-.10),(.86,.62,.55),rb,.15); B.ell((0,2.05,0),(.66,.70,.48),rb,.15); B.on('hips','cp1','cp2'); B.cloth((0,-.05),2.75,.0,.55,1.55,rb,15,.115,.034,rag=.35,p=1.25,zs=.85)
    B.on('chest','hips','cp1'); B.cloth((0,-.05),3.12,.95,.42,1.18,rb2,13,.10,.028,gap=.9,rag=.62,p=.7,zs=.82); B.on('chest'); B.cloth((0,-.05),3.25,2.30,.30,.92,rb,12,.07,.030,gap=.7,rag=.42,p=.55,zs=.8)
    Z.ribs(B,(0,2.62,.26),.30,.62,bone,5,.030,.75,.8)
    for q,s in((1,'L'),(-1,'R')):
        B.on('chest','ua'+s); B.ell((q*.74,3.00,-.02),(.34,.26,.30),rb,.12); B.on('ua'+s,'fa'+s); B.tube([(q*.72,3.02,0),(q*1.12,2.62,.0),(q*1.42,2.15,.12)],.155,.090,pale,.05,8); B.tube([(q*.74,3.05,0),(q*1.10,2.70,-.02),(q*1.36,2.25,.06)],.24,.17,rb,.05,8)
        for i in range(7): t=i/6; x_,y_=q*(.78+.58*t),2.95-.75*t; B.cap((x_,y_,-.05),(x_+q*.04,y_-.62-.22*(i%2),-.06),.055,rb2 if i%2 else rb,.008,k=.05)
        B.on('fa'+s,'ha'+s); B.tube([(q*1.42,2.15,.12),(q*1.44,1.68,.42),(q*1.30,1.18,.82)],.092,.066,pale,.04,9); B.on('ha'+s); Z.claw(B,(q*1.30,1.18,.82),(-q*.05,-.55,.6),pale,.72,4,.050,.55,bone,.35)
    H.on('chest','head'); H.tube([(0,3.05,.05),(0,3.30,.16),(0,3.44,.20)],.17,.12,rb,.05,6); H.on('head'); c=(0,3.60,.24); skullface(H,c,1.75,bone,None,.05,9,1.15)
    for q in(-1,1): H.ell((q*.072,3.614,.345),(.017,.017,.017),glow('ff7a3a',1),0)
    for i in range(13): a=(i/12-.5)*2.4; H.tube([(math.sin(a)*.17,3.62,.20-abs(a)*.08),(math.sin(a)*.22,3.30,.20-abs(a)*.12),(math.sin(a)*(.25+.02*(i%3)),2.95-.10*(i%3),.24-abs(a)*.12)],.030,.006,rb2,.02,7)
    r=np.random.default_rng(6)
    for q in(-1,1):
        sc=1.0 if q>0 else 1.14; P=[(q*.13,3.76,.18),(q*.55,3.95,.05),(q*1.05*sc,3.98,-.08),(q*1.52*sc,4.30,-.10),(q*1.68*sc,4.78,.02)]; H.tube(P,.090,.016,wd,.03,20)
        for p0,p1,p2 in(((.50,3.94,.06),(.55,4.32,.10),(.42,4.66,.16)),((.88,3.98,-.04),(.98,4.42,-.02),(.88,4.80,.08)),((1.20,4.08,-.09),(1.62,3.98,-.02),(1.90,4.12,.08)),((1.45,4.24,-.10),(1.42,4.62,-.02),(1.24,4.92,.05)),((1.62,4.55,-.05),(1.92,4.66,.0),(2.08,4.92,.05)),((.72,3.97,.0),(.92,3.76,.06),(1.12,3.72,.12))): f=lambda p:(q*p[0]*sc,p[1],p[2]); H.tube([f(p0),f(p1),f(p2)],.048,.006,wd,.03,9)
        for x_,y_,l in((.62,3.92,.42),(.95,3.94,.62),(1.30,4.06,.40),(1.72,4.02,.55)): H.cap((q*x_*sc,y_,-.02),(q*x_*sc,y_-l,0),.008,IRON); H.ell((q*x_*sc,y_-l-.06,0),(.045,.065,.045),BRZ if x_!=.95 else glow('ffb35a',.9),0)
    for a0,a1,d in(((-.62,3.02,.42),(.10,2.86,.62),.40),((.62,3.02,.42),(-.05,2.80,.62),.55),((-.50,2.70,.52),(.52,2.62,.54),.46)):
        a0,a1=A(a0),A(a1)
        for i in range(17): t=i/16; W.on('chest'); W.ring(a0+(a1-a0)*t-A([0,d*4*t*(1-t)*.5,-.10*math.sin(t*3.1)]),.032,.010,IRON,rot(1.57*(i%2),0,1.2))
        for t in(.28,.5,.74): p=a0+(a1-a0)*t-A([0,d*4*t*(1-t)*.5+.12,-.12]); W.cap(p,p-A([0,.11,0]),.030,BRZ,.062,k=.004); W.ell(p-A([0,.13,0]),.020,IRON,0)
    return [B,H,W]
ALL=dict(kael=kael,morthael=morthael,raider=raider,revenant=revenant,wisp=wisp,
 rowan=folk('c08e6c','6a4a30','5d5752','6b4a30','3a2e26','3a2a20',apron='4a3226',beard='6a635c',stout=1.4),
 iona=folk('a9744f','4a6a3a','3a2016','4f6a44','4a3a2c','4a3222',fem=1,cape='6b5436'),
 bram=folk('8a5a3c','4a3420','17110e','7a4a2c','2e2c2e','3a2a20',apron='3a2c26',beard='17110e',stout=.8,tool=1,arms=0),
 silas=folk('b9977e','6a7a80','a8a49c','2f3634','2a2826','352a22',hood='2c3230',beard='a8a49c',old=1,lamp=1,cape='2c3230'),
 mara=folk('c79a78','4f7a5a','7a3a22','4a3a55','3a2f3a','3a2a22',fem=1,skirt='3d4a3f',apron='8a7a5c',bun=1,beads=1),
 traveler=folk('b07c58','5a4a3a','4a3626','7a6a4c','4a4038','4a3424',hat='6a5638',cape='54624f'))
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','game','m')
def run(n):
    p=ALL[n](); save(n,p,OUT); return n,[[k,v[0],[round(float(c),4) for c in v[1]]] for k,v in sculpt.RIG.items()]
if __name__=='__main__':
    names=sys.argv[1:] or list(ALL); f=OUT+'/rigs.json'; R=json.load(open(f)) if os.path.exists(f) else {}
    with Pool(2) as p: R.update(dict(p.map(run,names,1)))
    json.dump(R,open(f,'w'))
