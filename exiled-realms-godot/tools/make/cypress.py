"""A swamp cypress with a swollen foot and hanging moss, a mangrove on arched roots, and a dead snag. Written to /home/claude/braw and tex/cypress.png."""
import numpy as np, math, random, json, cairocffi as c, cv2
S=open(__file__.replace('cypress.py','palms.py')).read(); OUT='/home/claude/braw/'; T='/home/claude/daily-tasks/exiled-realms-godot/tex/'; n=512; r=random.Random(12)
s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s); g.set_line_cap(c.LINE_CAP_ROUND) # left half: a feathery spray; right half: strands of moss
def spray(x,y,a,L,w,d=0):
    N=int(L/7); 
    for i in range(N):
        t=i/N; X,Y=x+math.cos(a)*L*t,y+math.sin(a)*L*t; k=L*.36*(1-t*.8)*(1 if d else 1.1)
        for q in(-1,1):
            b=a+q*r.uniform(.7,1.05)
            if d<1 and i%3==0 and i>1: spray(X,Y,b,k*1.55,w*.6,d+1)
            else: v=r.uniform(.55,1.); g.set_source_rgb(v*.52,v*.72,v*.34); g.set_line_width(4.6 if d else 5.2); g.move_to(X,Y); g.line_to(X+math.cos(b)*k*.55,Y+math.sin(b)*k*.55); g.stroke()
    g.set_source_rgb(.36,.32,.24); g.set_line_width(w); g.move_to(x,y); g.line_to(x+math.cos(a)*L,y+math.sin(a)*L); g.stroke()
g.save(); g.rectangle(0,0,254,512); g.clip(); spray(128,508,-1.57,470,7); g.restore()
g.save(); g.rectangle(258,0,254,512); g.clip()
for i in range(150):
    x=384+r.gauss(0,46); L=r.uniform(150,500)*(1-abs(x-384)/170); v=r.uniform(.6,1.); g.set_source_rgb(v*.62,v*.68,v*.54); g.set_line_width(r.uniform(2.6,5.4)); g.move_to(x,2); X=x
    for k in range(int(max(0,L)/16)): X+=r.uniform(-5,5); g.line_to(X,2+(k+1)*16)
    g.stroke()
g.restore()
i=S.index('a=np.frombuffer'); exec(S[i:S.index("f=open(OUT+'trees.bin'")].replace('palm.png','cypress.png'))
i=S.index("f=open(OUT+'trees.bin'"); exec(S[i:S.index('for v in range(3):')])
TUBE=S[S.index('    def tube('):S.index('    if v<2:')]; import textwrap; TUBE=textwrap.dedent(TUBE)
for v in range(3):
    r=random.Random(180+v); P=[];Nn=[];U=[];I=[];A=[];LP=[];LN=[];LU=[];LC=[];LI=[]; exec(TUBE)
    def moss(p,L,w_,col): # a curtain of moss
        b=len(LP); a=r.uniform(0,3.1); o=np.array([math.sin(a),0,math.cos(a)])
        for t in(0,.5,1):
            for q in(-1,1): LP.append(np.array(p)+o*q*w_*(1-.35*t)+np.array([0,-L*t,0]));LN.append(np.array([o[2],.5,-o[0]]));LU.append([.75+q*.23,t*.98]);LC.append([col*(1.-.15*t)]*3+[.25+.75*t])
        for i in(0,2): LI.extend([b+i,b+i+1,b+i+2,b+i+1,b+i+3,b+i+2])
    def boughs(C,n,R_,y0,rise,mossy=.6,k=1.):
        for i in range(n):
            a=i*2.4+r.uniform(-.3,.3); L=R_*r.uniform(.75,1.15); e=C+np.array([math.sin(a)*L,rise*r.uniform(.5,1.2),math.cos(a)*L]); m=C*.45+e*.55+np.array([0,.25,0]); tube([tuple(C),tuple(m),tuple(e)],[.11*k,.07*k,.025],5)
            for q,p in((0,m),(1,e)):
                for j in range(3): leaf(p,a+(j-1)*1.05+r.uniform(-.2,.2),r.uniform(1.5,2.1)*k,.30,.75,.62*k,0,r.uniform(.72,1.0),3)
            r.random()<mossy and moss(m,r.uniform(1.2,2.6),.42,r.uniform(.75,1.)); r.random()<mossy*.7 and moss(e-np.array([0,.1,0]),r.uniform(1.,2.),.36,r.uniform(.75,1.))
    if v==0:
        H=11.8; pts=[(.30*math.sin(t*3.),-.9+(H+.9)*t,.22*math.sin(t*4.+1)) for t in np.linspace(0,1,12)]; rad=[1.02,.80,.58,.45,.39,.35,.31,.27,.22,.17,.11,.05]; tube(pts,rad,9)
        for i in range(7): a=i*.9+.2; tube([(math.sin(a)*1.75,-.8,math.cos(a)*1.75),(math.sin(a)*1.15,.15,math.cos(a)*1.15),(math.sin(a)*.55,1.5,math.cos(a)*.55),(math.sin(a)*.30,2.6,math.cos(a)*.30)],[.16,.22,.17,.05],5) # buttresses
        for i in range(4): a=i*1.7+.7; q=r.uniform(2.1,3.0); tube([(math.sin(a)*q,-.7,math.cos(a)*q),(math.sin(a)*q,r.uniform(.3,.7),math.cos(a)*q)],[.16,.05],5) # knees
        for y,R_,n_ in((5.6,2.9,5),(7.6,3.1,6),(9.6,2.3,5),(11.3,1.3,4)): t=(y+.9)/(H+.9); boughs(np.array([.30*math.sin(t*3.),y,.22*math.sin(t*4.+1)]),n_,R_,y,.45,.75)
    elif v==1:
        pts=[(0,1.2,0),(.3,2.2,.1),(.8,3.4,.0),(1.1,4.6,-.2)]; tube(pts,[.27,.23,.19,.11],7)
        for i in range(8): a=i*.8+r.uniform(-.2,.2); q=r.uniform(1.0,1.7); tube([(math.sin(a)*q,-.9,math.cos(a)*q),(math.sin(a)*q*.86,.25,math.cos(a)*q*.86),(math.sin(a)*q*.42,1.15,math.cos(a)*q*.42),(0,1.55,0)],[.07,.085,.10,.12],5)
        boughs(np.array([.8,3.3,0]),5,1.7,0,.35,.35,.8); boughs(np.array([1.1,4.6,-.2]),6,1.6,0,.30,.35,.8)
    else:
        tube([(0,-.9,0),(.05,.5,0),(-.15,2.6,.1),(.1,4.6,.05),(.0,6.2,.2)],[.62,.42,.28,.20,.06],8)
        for y,a,L in((2.9,.4,1.7),(3.7,2.6,1.5),(4.5,4.4,1.3),(5.2,1.3,.9)): C=np.array([0,y,.1]); e=C+np.array([math.sin(a)*L,.7,math.cos(a)*L]); tube([tuple(C),tuple(C*.5+e*.5+np.array([0,.2,0])),tuple(e)],[.10,.07,.02],5); [moss(C*(1-q)+e*q+np.array([0,.1,0]),r.uniform(1.2,2.4),.42,r.uniform(.75,1.)) for q in(.5,.95)]
    LN=np.array(LN); LN/=np.linalg.norm(LN,axis=1,keepdims=True); print(v,len(I)//3,len(LI)//3,np.array(LP)[:,1].max())
    J.append({'P':w(P,np.float32),'N':w(Nn,np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
