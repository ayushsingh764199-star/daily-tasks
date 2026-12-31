"""Two coconut palms that lean out over the water, and a sea agave. Written to /home/claude/iraw and tex/coconut.png."""
import os
import numpy as np, math, random, json, cairocffi as c, cv2
OUT='/home/claude/iraw/'; os.makedirs(OUT,exist_ok=True); T='/home/claude/daily-tasks/exiled-realms-godot/tex/'; n=512; r=random.Random(8)
s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s); g.set_line_cap(c.LINE_CAP_ROUND) # left half: a fronds, from the stem (bottom) to the tip; right half: dry twigs
for i in range(64):
    y=500-i*7.6; u=i/63; L=118*math.sin(min(1,.18+u*1.25)*1.57)*(1-u**5*.75)
    for q in(-1,1):
        v=r.uniform(.62,1.); g.set_source_rgb(v*.50,v*.84,v*.34); g.set_line_width(6.2-2.4*u); g.move_to(128,y); g.curve_to(128+q*L*.4,y-14,128+q*L*.8,y-20,128+q*L,y-10-34*u+r.uniform(-6,6)); g.stroke()
g.set_source_rgb(.66,.70,.32); g.set_line_width(7); g.move_to(128,510); g.line_to(128,20); g.stroke()
def tw(x,y,a,L,w):
    if L<14: return
    X,Y=x+math.cos(a)*L,y+math.sin(a)*L; v=r.uniform(.7,1); g.set_source_rgb(.60*v,.50*v,.38*v); g.set_line_width(w); g.move_to(x,y); g.line_to(X,Y); g.stroke()
    for _ in range(3): tw(X,Y,a+r.uniform(-.8,.8),L*r.uniform(.55,.8),w*.68)
    if L<34 and r.random()<.8: g.set_source_rgb(.56,.58,.30); g.arc(X,Y,r.uniform(4,7),0,7); g.fill()
tw(384,500,-1.57,120,8); tw(384,500,-1.2,90,6); tw(384,500,-1.95,90,6)
a=np.frombuffer(s.get_data(),np.uint8).reshape(n,n,4).astype(np.float32).copy(); al=a[:,:,3:]/255; rgb=np.where(al>0,a[:,:,:3]/np.maximum(al,1e-3),0); m=(al[:,:,0]>.5).astype(np.uint8); _,lab=cv2.distanceTransformWithLabels(1-m,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); ys,xs=np.nonzero(m); lut=np.zeros((lab.max()+1,3),np.float32); lut[lab[ys,xs]]=rgb[ys,xs]; rgb=np.where(m[:,:,None]>0,rgb,lut[lab]); cv2.imwrite(T+'coconut.png',np.concatenate([rgb.clip(0,255),a[:,:,3:]],2).astype(np.uint8))
f=open(OUT+'trees.bin','wb'); off=0; J=[]
def w(a,t):
    global off; b=np.asarray(a,t).tobytes(); f.write(b); q=[off,len(b)//4]; off+=len(b); return q
for v in range(3):
    r=random.Random(180+v); P=[];Nn=[];U=[];I=[];A=[];LP=[];LN=[];LU=[];LC=[];LI=[]
    def tube(pts,rad,seg):
        b0=len(P); L=0
        for i,(p,q) in enumerate(zip(pts,rad)):
            p=np.array(p,float); d=np.array(pts[min(i+1,len(pts)-1)],float)-np.array(pts[max(i-1,0)],float); d/=np.linalg.norm(d); a=np.cross(d,[.91,.13,.39]); a/=np.linalg.norm(a); b=np.cross(d,a); L+=np.linalg.norm(p-np.array(pts[i-1],float)) if i else 0
            for k in range(seg+1): t=k/seg*math.tau; m=a*math.cos(t)+b*math.sin(t); P.append(p+m*q);Nn.append(m);U.append([k/seg*2,-L*.9]);A.append(.55+.45*min(1,p[1]/2))
        for i in range(len(pts)-1):
            for k in range(seg): x=b0+i*(seg+1)+k; I.extend([x,x+1,x+seg+1,x+1,x+seg+2,x+seg+1])
    def leaf(p0,yaw,L,rise,droop,w_,u0,col,n=5): # a strip that rises and then hangs
        o=np.array([math.sin(yaw),0,math.cos(yaw)]); sd=np.array([o[2],0,-o[0]]); b=len(LP)
        for i in range(n+1):
            t=i/n; c_=p0+o*L*t*(1-.18*t)+np.array([0,rise*t-droop*t*t,0]); ww=w_*(.55+.6*math.sin(t*2.6))*(1 if t<1 else .5); dn=np.array([0,-.22*ww,0])
            for q in(-1,1): LP.append(c_+sd*q*ww+dn);LN.append(np.array([0,.9,0])+o*(.5*t)+sd*q*.45);LU.append([u0+.25+q*.24,1-t*.98]);LC.append([col*(.62+.38*t),col*(.64+.36*t),col*(.6+.36*t),.5+.5*t])
        for i in range(n): x=b+i*2; LI.extend([x,x+1,x+2,x+1,x+3,x+2])
    if v<2:
        H=[8.8,6.4][v]; bend=[2.6,-3.0][v]; pts=[(bend*(t**1.7)*.9,-.3+H*t,.35*bend*t*t) for t in np.linspace(0,1,13)]; rad=[.25-.10*t+.016*(k%2)+(.12 if k<2 else 0) for k,t in enumerate(np.linspace(0,1,13))]; tube(pts,rad,9); top=np.array(pts[-1])
        for i in range(19): k=i/19; yaw=i*2.4+r.uniform(-.15,.15); q=(i%10)/10; leaf(top+np.array([0,.02,0]),yaw,r.uniform(2.9,3.7),2.2*(1-q)-.1,1.9+1.7*q,.56,0,r.uniform(.86,1.05))
        for i in range(9): leaf(top-np.array([0,.12,0]),i*.7,r.uniform(1.2,1.7),-.5,1.3,.34,0,.62,3) # dry ones below
    else:
        tube([(0,-.3,0),(.02,.12,0),(0,.3,.02)],[.20,.16,.05],6)
        for i in range(20): k=i/19; leaf(np.array([0,.10+.14*k,0]),i*2.4+r.uniform(-.2,.2),r.uniform(.9,1.35)*(1-.35*k),.55+1.1*k,.5*(1-k)+.1,.20,0,r.uniform(.8,1.1),3)
        tube([(0,.2,0),(.04,1.4,.02),(.10,2.3,.04)],[.045,.035,.015],5); [leaf(np.array([.10*q,1.2+1.1*q,.04*q]),j*1.9,.42,.18,.10,.16,0,1.15,2) for j,q in enumerate(np.linspace(.1,1,9))]
    LN=np.array(LN); LN/=np.linalg.norm(LN,axis=1,keepdims=True); print(v,len(I)//3,len(LI)//3,np.array(LP)[:,1].max())
    J.append({'P':w(P,np.float32),'N':w(Nn,np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
