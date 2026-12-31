"""Three growths of the Golden Savanna: a flat acacia, a baobab, and a dry thorn bush. Written to /home/claude/praw and tex/acacia.png."""
import os, numpy as np, math, random, json, cairocffi as c, cv2
OUT='/home/claude/praw/'; os.makedirs(OUT,exist_ok=True); T='/home/claude/daily-tasks/exiled-realms-godot/tex/'; n=512; r=random.Random(8)
s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s); g.set_line_cap(c.LINE_CAP_ROUND) # left half: a fronds, from the stem (bottom) to the tip; right half: dry twigs
for k in range(330): # a cloud of tiny leaves on thin twigs, seen from the side
    a=r.uniform(0,6.283); q=r.random()**.5; x=128+math.cos(a)*q*116; y=256+math.sin(a)*q*238
    v=r.uniform(.62,1.05)*(1.08-.35*(y/512)); g.set_line_width(3.4); g.set_source_rgb(v*.62,v*.68,v*.30); d=r.uniform(-1.9,-1.2); X,Y=x+math.cos(d)*17,y+math.sin(d)*17; g.move_to(x,y); g.line_to(X,Y); g.stroke()
    for t in(.25,.5,.75,1.):
        for s_ in(-1,1): g.arc(x+(X-x)*t+s_*6,y+(Y-y)*t,r.uniform(3.4,5.2),0,7); g.fill()
g.set_source_rgb(.46,.40,.30); g.set_line_width(5)
for k in range(7): g.move_to(128,505); g.curve_to(128,400,128+(k-3)*20,330,128+(k-3)*34,r.uniform(60,220)); g.stroke()
def tw(x,y,a,L,w):
    if L<14: return
    X,Y=x+math.cos(a)*L,y+math.sin(a)*L; v=r.uniform(.7,1); g.set_source_rgb(.60*v,.50*v,.38*v); g.set_line_width(w); g.move_to(x,y); g.line_to(X,Y); g.stroke()
    for _ in range(3): tw(X,Y,a+r.uniform(-.8,.8),L*r.uniform(.55,.8),w*.68)
    if L<34 and r.random()<.8: g.set_source_rgb(.56,.58,.30); g.arc(X,Y,r.uniform(4,7),0,7); g.fill()
tw(384,500,-1.57,120,8); tw(384,500,-1.2,90,6); tw(384,500,-1.95,90,6)
a=np.frombuffer(s.get_data(),np.uint8).reshape(n,n,4).astype(np.float32).copy(); al=a[:,:,3:]/255; rgb=np.where(al>0,a[:,:,:3]/np.maximum(al,1e-3),0); m=(al[:,:,0]>.5).astype(np.uint8); _,lab=cv2.distanceTransformWithLabels(1-m,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); ys,xs=np.nonzero(m); lut=np.zeros((lab.max()+1,3),np.float32); lut[lab[ys,xs]]=rgb[ys,xs]; rgb=np.where(m[:,:,None]>0,rgb,lut[lab]); cv2.imwrite(T+'acacia.png',np.concatenate([rgb.clip(0,255),a[:,:,3:]],2).astype(np.uint8))
f=open(OUT+'trees.bin','wb'); off=0; J=[]
def w(a,t):
    global off; b=np.asarray(a,t).tobytes(); f.write(b); q=[off,len(b)//4]; off+=len(b); return q
for v in range(3):
    r=random.Random(280+v); P=[];Nn=[];U=[];I=[];A=[];LP=[];LN=[];LU=[];LC=[];LI=[]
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
    def card(p,a,L,w_,up,col,right=False):
        b=len(LP); d=np.array([math.sin(a)*math.cos(up),math.sin(up),math.cos(a)*math.cos(up)]); o=np.array([math.cos(a),0,-math.sin(a)]); nn=np.cross(d,o); nn=nn if nn[1]>=0 else -nn
        for t in(0,1):
            for q in(-1,1): LP.append(np.array(p)+d*L*t+o*q*w_); LN.append(nn+np.array([0,.8,0])); LU.append([(.75 if right else .25)+q*.235,.99-t*.97]); LC.append([col*(.74+.26*t)]*3+[.2+.5*t])
        LI.extend([b,b+1,b+2,b+1,b+3,b+2])
    if v==0:
        tube([(0,-.4,0),(.12,1.0,.05),(-.05,2.2,.12),(.10,3.2,0)],[.34,.25,.21,.19],8)
        for i in range(8):
            a=i*.785+r.uniform(-.25,.25); R_=r.uniform(1.7,3.1); m=np.array([math.sin(a)*R_*.45,4.2+r.uniform(-.2,.2),math.cos(a)*R_*.45]); e=np.array([math.sin(a)*R_,5.2+r.uniform(-.12,.25),math.cos(a)*R_]); tube([(.06,2.9,.02),tuple(m),tuple(e)],[.13,.085,.035],5)
            for j in range(5): b_=a+j*1.257; card(e+np.array([0,.10*j%.3,0]),b_,r.uniform(1.3,1.8),.95,r.uniform(.02,.30),r.uniform(.82,1.08))
        for j in range(10): b_=j*2.4; q=r.uniform(.2,1.2); card((math.sin(b_)*q,5.45+r.uniform(0,.2),math.cos(b_)*q),b_,r.uniform(1.4,1.9),1.0,r.uniform(.05,.35),r.uniform(.92,1.12))
    elif v==1:
        tube([(0,-.5,0),(.05,.8,0),(-.05,2.4,.05),(.05,4.4,0),(0,5.4,.05)],[1.35,1.12,1.02,.92,.62],12)
        for i in range(9):
            a=i*.698+r.uniform(-.2,.2); R_=r.uniform(1.5,2.9); e=np.array([math.sin(a)*R_,6.5+r.uniform(0,1.1),math.cos(a)*R_]); tube([(math.sin(a)*.4,4.9,math.cos(a)*.4),(math.sin(a)*R_*.6,5.7+r.uniform(0,.4),math.cos(a)*R_*.6),tuple(e)],[.34,.17,.05],6)
            for j in range(4): b_=a+j*1.57+.4; card(e,b_,r.uniform(.9,1.35),.62,r.uniform(.1,.9),r.uniform(.78,1.02))
    else:
        for i in range(5): a=i*1.25; tube([(0,-.2,0),(math.sin(a)*.18,.3,math.cos(a)*.18),(math.sin(a)*.5,.75,math.cos(a)*.5)],[.05,.035,.012],4)
        for i in range(14): card((0,.02,0),i*2.4,r.uniform(1.0,1.5),.50,r.uniform(.45,1.35),r.uniform(.72,1.),True)
    LN=np.array(LN); LN/=np.linalg.norm(LN,axis=1,keepdims=True); print(v,len(I)//3,len(LI)//3,np.array(LP)[:,1].max())
    J.append({'P':w(P,np.float32),'N':w(Nn,np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
