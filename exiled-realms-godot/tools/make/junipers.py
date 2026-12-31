"""Three growths of the Shattered Badlands: a twisted juniper, a tall ribbed cactus with flowers, and a dry thorn bush. Written to /home/claude/kraw and tex/juniper.png."""
import numpy as np, math, random, json, textwrap, cairocffi as c, cv2
S=open(__file__.replace('junipers.py','palms.py')).read(); OUT='/home/claude/kraw/'; T='/home/claude/daily-tasks/exiled-realms-godot/tex/'; n=512; r=random.Random(41)
s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s); g.set_line_cap(c.LINE_CAP_ROUND) # left half: a spray of juniper; right half: thorn twigs
g.save(); g.rectangle(0,0,254,512); g.clip()
def spray(x,y,a,L,w,d):
    ex,ey=x+math.cos(a)*L,y+math.sin(a)*L; g.set_source_rgb(.34,.27,.20) if d>1 else g.set_source_rgb(*[v*r.uniform(.6,1.05) for v in(.40,.50,.34)]); g.set_line_width(w); g.move_to(x,y); g.line_to(ex,ey); g.stroke()
    if d: 
        for i in range(9 if d>1 else 7): t=.12+.88*i/8; q=r.choice([1,-1]); spray(x+(ex-x)*t,y+(ey-y)*t,a+q*r.uniform(.35,.85),L*r.uniform(.24,.40)*(1.15-.5*t),max(4.5,w*.6),d-1)
[spray(128,508,-math.pi/2+q,L,9,2) for q,L in((0,440),(-.24,360),(.24,370),(-.12,410),(.13,400))]
g.restore(); g.save(); g.rectangle(258,0,254,512); g.clip()
def twig(x,y,a,L,w,d):
    for i in range(5):
        a+=r.uniform(-.25,.25); ex,ey=x+math.cos(a)*L/5,y+math.sin(a)*L/5; q=r.uniform(.75,1.1); g.set_source_rgb(.56*q,.44*q,.30*q); g.set_line_width(w); g.move_to(x,y); g.line_to(ex,ey); g.stroke(); x,y=ex,ey
        if d: twig(x,y,a+r.choice([1,-1])*r.uniform(.4,.9),L*r.uniform(.4,.62),max(2.4,w*.62),d-1)
        else: g.set_line_width(2.6); g.move_to(x,y); g.rel_line_to(math.cos(a+1.3)*9,math.sin(a+1.3)*9); g.stroke()
for i in range(9): twig(384+(i-4)*7,510,-math.pi/2+(i-4)*.15,r.uniform(400,480),6,2)
for i in range(26): x,y=r.uniform(290,480),r.uniform(30,330); g.set_source_rgb(*r.choice([(.80,.50,.26),(.74,.62,.34),(.66,.34,.24)])); g.arc(x,y,r.uniform(4,7),0,7); g.fill()
g.restore()
i=S.index('a=np.frombuffer'); exec(S[i:S.index("f=open(OUT+'trees.bin'")].replace('palm.png','juniper.png'))
i=S.index("f=open(OUT+'trees.bin'"); exec(S[i:S.index('for v in range(3):')]); TUBE=textwrap.dedent(S[S.index('    def tube('):S.index('    if v<2:')])
for v in range(3):
    r=random.Random(410+v); P=[];Nn=[];U=[];I=[];A=[];LP=[];LN=[];LU=[];LC=[];LI=[]; exec(TUBE)
    def card(p,a,L,w_,up,col,right=False): # one flat spray that points away and upwards
        b=len(LP); d=np.array([math.sin(a)*math.cos(up),math.sin(up),math.cos(a)*math.cos(up)]); o=np.array([math.cos(a),0,-math.sin(a)]); nn=np.cross(d,o); nn*=1 if nn[1]>=0 else -1
        for t in(0,1):
            for q in(-1,1): LP.append(np.array(p)+d*L*t+o*q*w_); LN.append(nn+np.array([0,.6,0])); LU.append([(.75 if right else .25)+q*.235,.99-t*.97]); LC.append([col*(.72+.28*t)]*3+[.2+.6*t])
        LI.extend([b,b+1,b+2,b+1,b+3,b+2])
    def tuft(C,R_,k,col=1.):
        for i in range(k): a=i*2.4+r.uniform(-.3,.3); up=r.uniform(-.25,1.25); card(np.array(C)+np.array([r.uniform(-.2,.2),r.uniform(-.2,.2),r.uniform(-.2,.2)])*R_,a,R_*r.uniform(.8,1.2),R_*.42,up,col*r.uniform(.72,1.05))
    if v==0:
        pts=[(0,-.6,0),(.25,.5,.1),(-.05,1.3,.35),(.45,2.2,.15),(.30,3.1,-.25),(.7,4.0,-.1)]; tube(pts,[.42,.32,.27,.21,.15,.05],8)
        for (y,a,L) in((1.2,.5,1.7),(1.7,2.7,1.9),(2.2,4.4,2.1),(2.6,1.3,1.9),(3.0,3.5,1.6),(3.3,5.6,1.5)):
            C=np.array([.25,y,.1]); m=C+np.array([math.sin(a)*L*.5,.15,math.cos(a)*L*.5]); e=C+np.array([math.sin(a)*L,.75,math.cos(a)*L]); tube([tuple(C),tuple(m),tuple(e)],[.13,.09,.04],5); tuft(e,1.05,9); r.random()<.7 and tuft(m+[0,.3,0],.75,5,.85)
        tuft((.7,4.0,-.1),1.15,11); [tube([(math.sin(q)*.2,2.4,math.cos(q)*.2),(math.sin(q)*1.0,3.0,math.cos(q)*1.0),(math.sin(q+.4)*1.3,3.9,math.cos(q+.4)*1.3)],[.08,.05,.01],4) for q in(.9,)] # one dead arm
    elif v==1:
        def rib(pts,rad): tube(pts,rad,11)
        rib([(0,-.4,0),(0,1.2,0),(.02,3.0,0),(.03,4.4,.02),(.03,4.8,.02)],[.30,.33,.33,.27,.06])
        for a,y,h_ in((.4,1.7,1.7),(3.5,2.3,1.4)): d=(math.sin(a),math.cos(a)); rib([(d[0]*.2,y,d[1]*.2),(d[0]*.75,y+.05,d[1]*.75),(d[0]*.92,y+.45,d[1]*.92),(d[0]*.92,y+h_,d[1]*.92),(d[0]*.92,y+h_+.25,d[1]*.92)],[.16,.19,.20,.18,.04])
        for q in((.03,4.8,.02),(math.sin(.4)*.92,3.6,math.cos(.4)*.92),(math.sin(3.5)*.92,3.9,math.cos(3.5)*.92)): [card(q,a*1.6,.30,.11,.5,1.15,True) for a in range(4)]
    else:
        for i in range(5): a=i*1.25; tube([(0,-.2,0),(math.sin(a)*.18,.3,math.cos(a)*.18),(math.sin(a)*.5,.75,math.cos(a)*.5)],[.05,.035,.012],4)
        for i in range(15): card((0,.02,0),i*2.4,r.uniform(1.0,1.5),.46,r.uniform(.45,1.35),r.uniform(.72,1.),True)
    LN=np.array(LN); LN/=np.linalg.norm(LN,axis=1,keepdims=True); print(v,len(I)//3,len(LI)//3,np.array(P)[:,1].max())
    J.append({'P':w(P,np.float32),'N':w(Nn,np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
