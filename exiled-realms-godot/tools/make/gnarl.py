"""Three dead trees for the Cursed Wasteland: a tall one with a few dark red leaves left, a small thorny one, and a split trunk. Written to /home/claude/araw and tex/gnarl.png."""
import numpy as np, math, random, json, cairocffi as c, cv2, textwrap
S=open(__file__.replace('gnarl.py','palms.py')).read(); OUT='/home/claude/araw/'; T='/home/claude/daily-tasks/exiled-realms-godot/tex/'; n=512; r=random.Random(33)
s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s); g.set_line_cap(c.LINE_CAP_ROUND)
def tw(x,y,a,L,w,red):
    if L<13: return
    X,Y=x+math.cos(a)*L,y+math.sin(a)*L; v=r.uniform(.7,1); g.set_source_rgb(.24*v,.20*v,.19*v); g.set_line_width(w); g.move_to(x,y); g.line_to(X,Y); g.stroke()
    for _ in range(3): tw(X,Y,a+r.uniform(-.75,.75),L*r.uniform(.58,.82),w*.70,red)
    if red and L<44:
        for _ in range(2): v=r.uniform(.6,1.); g.set_source_rgb(.50*v,.13*v,.11*v); b=r.random()*6.28; q=r.uniform(6,11); px,py=X+r.uniform(-9,9),Y+r.uniform(-9,9); g.move_to(px-math.cos(b)*q,py-math.sin(b)*q); g.curve_to(px-math.sin(b)*q*.8,py+math.cos(b)*q*.8,px,py,px+math.cos(b)*q,py+math.sin(b)*q); g.curve_to(px+math.sin(b)*q*.8,py-math.cos(b)*q*.8,px,py,px-math.cos(b)*q,py-math.sin(b)*q); g.fill()
for x0,red in((128,1),(384,0)): g.save(); g.rectangle(x0-126,0,252,512); g.clip(); [tw(x0,508,a,L,w,red) for a,L,w in((-1.57,130,9),(-1.25,98,7),(-1.9,98,7))]; g.restore()
i=S.index('a=np.frombuffer'); exec(S[i:S.index("f=open(OUT+'trees.bin'")].replace('palm.png','gnarl.png')); i=S.index("f=open(OUT+'trees.bin'"); exec(S[i:S.index('for v in range(3):')]); TUBE=textwrap.dedent(S[S.index('    def tube('):S.index('    if v<2:')])
for v in range(3):
    r=random.Random([330,341,357][v]); P=[];Nn=[];U=[];I=[];A=[];LP=[];LN=[];LU=[];LC=[];LI=[]; exec(TUBE)
    def grow(p,d,L,w,k): # a branch that keeps changing its mind
        q=[np.array(p,float)]; e=np.array(d,float); m=4
        for _ in range(m): e=e+np.array([r.uniform(-.34,.34),r.uniform(-.10,.24),r.uniform(-.34,.34)]); e/=np.linalg.norm(e); q.append(q[-1]+e*L/m)
        tube([tuple(x) for x in q],[w*(1-.55*i/m) for i in range(m+1)],8 if k==0 else 6 if k==1 else 4)
        if k<[2,2,1][v]:
            for i in range([4,3,3][v] if k==0 else 3): a=i*2.2+r.uniform(-.5,.5)+k; o=np.array([math.sin(a),r.uniform(.25,.75),math.cos(a)]); grow(q[m-(i%3 if k==0 else i%2)],o/np.linalg.norm(o),L*r.uniform(.50,.68),w*.44,k+1)
        else:
            for i in range(2): leaf(q[m-i]-np.array([0,.06,0]),r.uniform(0,6.28),[1.25,.85,1.1][v]*r.uniform(.8,1.15),.55,.10,.34,0 if (v==0 or r.random()<.25) else .5,r.uniform(.8,1.05),2)
    H_=[5.4,2.3,3.6][v]; grow((0,-.9,0),(.05,1,.03),H_+.9,[.62,.26,.70][v],0); [tube([(math.sin(a)*.2,.55,math.cos(a)*.2),(math.sin(a)*.8,.12,math.cos(a)*.8),(math.sin(a)*1.5,-.35,math.cos(a)*1.5)],[.20,.13,.03],5) for a in((.3,1.9,3.4,4.9) if v!=1 else ())]
    LN=np.array(LN); LN/=np.linalg.norm(LN,axis=1,keepdims=True); print(v,len(I)//3,len(LI)//3,np.array(P)[:,1].max(),np.array(LP)[:,1].max())
    J.append({'P':w(P,np.float32),'N':w(Nn,np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
