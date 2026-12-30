"""Three growths of the Emerald Jungle: a giant on plank roots with a roof of leaves, a crooked tree with big leaves, and a tree fern. Written to /home/claude/jraw and tex/jungle.png."""
import numpy as np, math, random, json, textwrap, cairocffi as c, cv2
S=open(__file__.replace('lianas.py','palms.py')).read(); OUT='/home/claude/jraw/'; T='/home/claude/daily-tasks/exiled-realms-godot/tex/'; n=512; r=random.Random(31)
s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s); g.set_line_cap(c.LINE_CAP_ROUND) # left half: a branch of broad leaves; right half: a curtain of lianas
def lf(x,y,a,L,v,k=.34,h=(.42,.62,.30)):
    g.save(); g.translate(x,y); g.rotate(a); p=c.LinearGradient(0,-L*k*.8,0,L*k*.8); q=[u*v for u in h]; p.add_color_stop_rgb(0,*q); p.add_color_stop_rgb(.49,*[u*.80 for u in q]); p.add_color_stop_rgb(.51,*[u*.62 for u in q]); p.add_color_stop_rgb(1,*[u*.78 for u in q]); g.set_source(p); g.move_to(0,0); g.curve_to(L*.22,-L*k*1.2,L*.72,-L*k,L,0); g.curve_to(L*.72,L*k,L*.22,L*k*1.2,0,0); g.fill()
    g.set_source_rgb(*[min(1,u*1.18) for u in q]); g.set_line_width(2.2); g.move_to(0,0); g.line_to(L*.95,0); g.stroke(); g.set_line_width(1.1)
    for i in range(5): t=.18+i*.15; [(g.move_to(L*t,0),g.line_to(L*(t+.13),e*L*k*.62),g.stroke()) for e in(-1,1)]
    g.restore()
g.save(); g.rectangle(0,0,254,512); g.clip(); g.set_source_rgb(.30,.27,.16); g.set_line_width(8); g.move_to(128,512); g.line_to(128,60); g.stroke()
for i in range(15): y=488-i*30; u=i/14; [lf(128,y,-math.pi/2+q*(1.12-.45*u)+r.uniform(-.12,.12),r.uniform(96,128)*(1-.35*u),r.uniform(.62,1.)) for q in(-1,1)]
lf(128,74,-math.pi/2,74,1.); g.restore()
g.save(); g.rectangle(258,0,254,512); g.clip()
for i in range(15):
    x=300+i*12+r.uniform(-5,5); L=r.uniform(230,505)*(1-abs(x-384)/260); X=x; Y=0; g.set_source_rgb(.30,.30,.17); g.set_line_width(4)
    while Y<L:
        nx=X+r.uniform(-6,6); g.set_source_rgb(.30,.30,.17); g.move_to(X,Y); g.line_to(nx,Y+15); g.stroke(); X=nx; Y+=15; lf(X,Y,(0 if r.random()<.5 else math.pi)+r.uniform(-.2,1.1),r.uniform(22,38),r.uniform(.6,1.),.42,(.36,.52,.26))
g.restore()
i=S.index('a=np.frombuffer'); exec(S[i:S.index("f=open(OUT+'trees.bin'")].replace('palm.png','jungle.png'))
i=S.index("f=open(OUT+'trees.bin'"); exec(S[i:S.index('for v in range(3):')]); TUBE=textwrap.dedent(S[S.index('    def tube('):S.index('    if v<2:')])
for v in range(3):
    r=random.Random(310+v); P=[];Nn=[];U=[];I=[];A=[];LP=[];LN=[];LU=[];LC=[];LI=[]; exec(TUBE)
    def liana(p,L,w_,col):
        b=len(LP); a=r.uniform(0,3.1); o=np.array([math.sin(a),0,math.cos(a)])
        for t in(0,.5,1):
            for q in(-1,1): LP.append(np.array(p)+o*q*w_*(1-.25*t)+np.array([0,-L*t,0]));LN.append(np.array([o[2],.5,-o[0]]));LU.append([.75+q*.23,t*.98]);LC.append([col*(1.-.1*t)]*3+[.2+.7*t])
        for i in(0,2): LI.extend([b+i,b+i+1,b+i+2,b+i+1,b+i+3,b+i+2])
    def crown(C,n_,R_,rise,k=1.,vine=.5,LL=3.):
        for i in range(n_):
            a=i*2.4+r.uniform(-.3,.3); L=R_*r.uniform(.7,1.1); e=C+np.array([math.sin(a)*L,rise*r.uniform(.6,1.2),math.cos(a)*L]); m=C*.45+e*.55+np.array([0,.3,0]); tube([tuple(C),tuple(m),tuple(e)],[.15*k,.09*k,.03],5)
            for q,p in((0,m),(1,e)):
                for j in range(4 if q else 3): leaf(p,a+(j-1)*1.25+r.uniform(-.25,.25),r.uniform(1.7,2.4)*k,r.uniform(-.1,1.1),r.uniform(.9,2.1),.90*k,0,r.uniform(.62,1.0),3)
            r.random()<vine and liana(e,r.uniform(.6,1.1)*LL,.55*k,r.uniform(.7,1.))
    if v==0:
        H=15.5; pts=[(.35*math.sin(t*2.6),-1.+(H+1)*t,.3*math.sin(t*3.4+1)) for t in np.linspace(0,1,11)]; tube(pts,[.95,.80,.62,.55,.50,.46,.42,.37,.30,.20,.08],9)
        for i in range(6): # plank roots
            a=i*1.05+.3; o=np.array([math.sin(a),0,math.cos(a)]); q=r.uniform(1.9,2.8); tube([tuple(o*q+[0,-.7,0]),tuple(o*q*.62+[0,.55,0]),tuple(o*.62+[0,2.1,0]),tuple(o*.40+[0,3.6,0])],[.10,.20,.24,.06],5)
        at=lambda y:np.array([.35*math.sin((y+1)/(H+1)*2.6),y,.3*math.sin((y+1)/(H+1)*3.4+1)])
        crown(at(8.6),4,3.2,.7,.95,.8,3.8); crown(at(11.),6,4.6,1.1,1.1,.8,4.4); crown(at(13.),7,5.0,1.5,1.2,.7,4.6); crown(at(14.6),6,3.6,1.5,1.15,.3,3.); crown(at(15.4),3,1.5,1.3,1.1,0)
        for i in range(2): a=i*2.9+1; tube([(math.sin(a)*2.6,11.6,math.cos(a)*2.6),(math.sin(a)*1.5,6.,math.cos(a)*1.5),(math.sin(a)*1.9,2.,math.cos(a)*1.9),(math.sin(a)*1.1,-.3,math.cos(a)*1.1)],[.04,.055,.05,.06],4) # a liana as thick as an arm
    elif v==1:
        pts=[(0,-.5,0),(.15,1.2,.1),(.6,2.9,.0),(1.0,4.5,-.3),(1.0,5.9,-.2)]; tube(pts,[.34,.25,.21,.17,.07],7); crown(np.array([.6,3.0,0]),3,1.9,.7,.8,.6,2.); crown(np.array([1.,4.7,-.3]),5,2.3,.8,.95,.6,2.4); crown(np.array([1.,5.8,-.2]),4,1.4,.9,.95,.0)
    else:
        tube([(0,-.4,0),(.06,.6,.03),(.02,1.6,.08)],[.20,.15,.13],7); C=np.array([.02,1.6,.08])
        for i in range(13): q=(i%6)/6; leaf(C,i*2.4,r.uniform(1.9,2.6),1.5*(1-q)+.2,1.5+.7*q,.46,0,r.uniform(.72,1.05),5)
    LN=np.array(LN); LN/=np.linalg.norm(LN,axis=1,keepdims=True); print(v,len(I)//3,len(LI)//3,np.array(LP)[:,1].max())
    J.append({'P':w(P,np.float32),'N':w(Nn,np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
