"""A tall fir bowed down with snow, a young one, and a dead larch with ice on it. Written to /home/claude/fraw and tex/snowfir.png."""
import numpy as np, math, random, json, cairocffi as c, cv2, textwrap
S=open(__file__.replace('pines.py','palms.py')).read(); OUT='/home/claude/fraw/'; T='/home/claude/daily-tasks/exiled-realms-godot/tex/'; n=512; r=random.Random(21)
s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s); g.set_line_cap(c.LINE_CAP_ROUND)
def bough(x,y,L,snow): # needles first, then snow on top of them
    for q in(-1,1):
        for i in range(17):
            t=i/17; X,Y=x,y-L*t; k=118*(1-t*.80)*(.35+.65*min(1,t*5+.3)); b=-1.57+q*(1.10-.25*t); ex,ey=X+math.cos(b)*k,Y+math.sin(b)*k; ey+=k*.22
            for j in range(15):
                u=j/15; px,py=X+(ex-X)*u,Y+(ey-Y)*u
                for z in(-1,1): a=b+z*r.uniform(.5,1.); v=r.uniform(.5,1.); g.set_source_rgb(v*.17,v*.27,v*.24); g.set_line_width(4.); g.move_to(px,py); g.line_to(px+math.cos(a)*17*(1-.4*u),py+math.sin(a)*17*(1-.4*u)); g.stroke()
            g.set_source_rgb(.20,.16,.12); g.set_line_width(3.4); g.move_to(X,Y); g.line_to(ex,ey); g.stroke()
    if snow:
        for q in(-1,1):
            for i in range(17):
                t=i/17; X,Y=x,y-L*t; k=112*(1-t*.80)*(.35+.65*min(1,t*5+.3)); b=-1.57+q*(1.10-.25*t); ex,ey=X+math.cos(b)*k,Y+math.sin(b)*k+k*.22
                for j in range(9): u=.05+j/9*.9; w=r.uniform(5,10.5)*(1.1-.5*u); r.random()<.88 and ((lambda v_:g.set_source_rgb(.93*v_,.965*v_,v_))(r.uniform(.86,1.)) or (g.arc(X+(ex-X)*u+r.uniform(-3,3),Y+(ey-Y)*u-2,w,0,6.29),g.fill()))
        for i in range(40): t=i/40; w=r.uniform(9,14)*(1.1-.7*t); g.set_source_rgb(.90,.945,.99); g.arc(x+r.uniform(-3,3),y-L*t,w,0,6.29); g.fill()
g.save(); g.rectangle(0,0,254,512); g.clip(); bough(128,508,492,1); g.restore(); g.save(); g.rectangle(258,0,254,512); g.clip(); bough(384,508,492,0); g.restore()
i=S.index('a=np.frombuffer'); exec(S[i:S.index("f=open(OUT+'trees.bin'")].replace('palm.png','snowfir.png')); i=S.index("f=open(OUT+'trees.bin'"); exec(S[i:S.index('for v in range(3):')]); TUBE=textwrap.dedent(S[S.index('    def tube('):S.index('    if v<2:')])
for v in range(3):
    r=random.Random(280+v); P=[];Nn=[];U=[];I=[];A=[];LP=[];LN=[];LU=[];LC=[];LI=[]; exec(TUBE)
    if v<2:
        H,R0,tiers=((13.6,3.3,13),(5.6,1.75,8))[v]; tube([(0,-1,0),(.03,.4,0),(.0,H*.35,.03),(.04,H*.7,0),(0,H-.2,0)],[.42*H/13.6+.05,.30*H/13.6+.04,.21*H/13.6+.02,.12*H/13.6+.01,.02],7)
        for k in range(tiers):
            t=(k/(tiers-1))**.92; y=H*(.10+.87*t); L=R0*(1-t)**.85+.38; m=max(4,int(8-3.6*t))
            for j in range(m): a=k*1.1+j*math.tau/m+r.uniform(-.16,.16); q=L*r.uniform(.86,1.12); leaf(np.array([0,y,0]),a,q,.10*q,.46*q,.30*q*(1+.25*t),0,r.uniform(.86,1.0),3); (k%2==0 or v) and leaf(np.array([0,y-.16*q,0]),a+.35,q*.86,.02*q,.50*q,.27*q,.5,r.uniform(.7,.95),3)
        [leaf(np.array([0,H-.55,0]),j*2.09,.62,.75,.12,.20,0,1.,3) for j in range(3)]
    else:
        tube([(0,-1,0),(.06,.6,0),(-.12,3.,.1),(.1,5.4,.02),(.0,7.6,.16)],[.44,.30,.22,.14,.03],8)
        for y,a,L in((2.3,.4,1.5),(3.1,2.6,1.7),(3.8,4.4,1.5),(4.5,1.3,1.4),(5.2,3.2,1.2),(5.9,5.2,1.),(6.5,.9,.7)): C=np.array([0,y,.05]); e=C+np.array([math.sin(a)*L,-.15*L,math.cos(a)*L]); tube([tuple(C),tuple(C*.5+e*.5+np.array([0,.16,0])),tuple(e)],[.085,.055,.015],5); [leaf(C*(1-q)+e*q,a+z*1.0,.62,.05,.28,.17,0,1.,2) for q in(.45,.9) for z in(-1,1)]
    LN=np.array(LN); LN/=np.linalg.norm(LN,axis=1,keepdims=True); print(v,len(I)//3,len(LI)//3,np.array(LP)[:,1].max())
    J.append({'P':w(P,np.float32),'N':w(Nn,np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
