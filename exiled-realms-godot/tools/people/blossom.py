"""Three cherry trees in flower, a sheet of blossom, and a falling petal."""
import numpy as np, math, random, json, cairocffi as c, cv2
OUT='/home/claude/vraw/'; T='/home/claude/daily-tasks/exiled-realms-godot/tex/'
r=random.Random(11); n=512; s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s)
def flower(x,y,R,a,v,sq):
    g.save(); g.translate(x,y); g.rotate(a); g.scale(1,sq)
    for k in range(5):
        g.save(); g.rotate(k*math.tau/5); p=c.RadialGradient(0,0,R*.1,0,0,R); q=r.uniform(.94,1.0); p.add_color_stop_rgb(0,.88*v,.52*v,.62*v); p.add_color_stop_rgb(.45,.98*v*q,.83*v*q,.87*v*q); p.add_color_stop_rgb(1,1.*v,.945*v*q,.96*v*q); g.set_source(p); g.move_to(0,0); g.curve_to(R*.62,-R*.12,R*.55,-R*.95,R*.09,-R); g.line_to(0,-R*.86); g.line_to(-R*.09,-R); g.curve_to(-R*.55,-R*.95,-R*.62,-R*.12,0,0); g.fill_preserve(); g.set_source_rgba(.7*v,.38*v,.48*v,.35); g.set_line_width(1); g.stroke(); g.restore()
    g.set_source_rgb(.80*v,.45*v,.38*v); 
    for k in range(7): b=r.random()*6.28; g.arc(math.cos(b)*R*.22,math.sin(b)*R*.22,R*.045,0,7); g.fill()
    g.restore()
g.set_line_cap(c.LINE_CAP_ROUND)
for k in range(6): a=k/6*6.28+r.random()*.6; g.set_source_rgb(.23,.15,.13); g.set_line_width(5); g.move_to(n/2,n/2); g.curve_to(n/2+math.cos(a)*70,n/2+math.sin(a)*70,n/2+math.cos(a+.4)*130,n/2+math.sin(a+.4)*130,n/2+math.cos(a+.2)*195,n/2+math.sin(a+.2)*195); g.stroke()
F=[]
for _ in range(128): a=r.random()*6.28; d=222*r.random()**.6; F.append((n/2+math.cos(a)*d,n/2+math.sin(a)*d))
for i,(x,y) in enumerate(F): flower(x,y,r.uniform(21,33),r.random()*6.28,.70+.32*i/len(F),r.uniform(.62,1))
for _ in range(14): a=r.random()*6.28; d=r.uniform(120,225); g.save(); g.translate(n/2+math.cos(a)*d,n/2+math.sin(a)*d); g.rotate(a); g.scale(1,.4); g.set_source_rgb(.55,.36,.22); g.arc(0,0,17,0,7); g.fill(); g.restore()
def out(s,name,n,k=1.):
    a=np.frombuffer(s.get_data(),np.uint8).reshape(n,n,4).astype(np.float32).copy(); al=a[:,:,3:]/255; rgb=np.where(al>0,a[:,:,:3]/np.maximum(al,1e-3),0); m=(al[:,:,0]>.5).astype(np.uint8); _,lab=cv2.distanceTransformWithLabels(1-m,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); ys,xs=np.nonzero(m); lut=np.zeros((lab.max()+1,3),np.float32); lut[lab[ys,xs]]=rgb[ys,xs]; rgb=np.where(m[:,:,None]>0,rgb,lut[lab]); cv2.imwrite(T+name,np.concatenate([rgb.clip(0,255),a[:,:,3:]],2).astype(np.uint8))
out(s,'blossom.png',n)
s=c.ImageSurface(c.FORMAT_ARGB32,64,64); g=c.Context(s); g.set_source_rgb(1,.80,.87); g.move_to(32,60); g.curve_to(62,44,58,10,38,5); g.line_to(32,13); g.line_to(26,5); g.curve_to(6,10,2,44,32,60); g.fill(); out(s,'petal.png',64)
f=open(OUT+'trees.bin','wb'); off=0; J=[]
def w(a,t):
    global off; b=np.asarray(a,t).tobytes(); f.write(b); q=[off,len(b)//4]; off+=len(b); return q
for v in range(3):
    r=random.Random(100+v*7); rn=np.random.default_rng(100+v); P=[];Nn=[];U=[];I=[];A=[]; tips=[]
    def tube(pts,rad,seg):
        b0=len(P); up=np.array([.3,1,.2]); L=0
        for i,(p,q) in enumerate(zip(pts,rad)):
            d=pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]; d=d/np.linalg.norm(d); a=np.cross(d,[.91,.13,.39]); a/=np.linalg.norm(a); b=np.cross(d,a); L+=np.linalg.norm(p-pts[i-1]) if i else 0
            for k in range(seg+1): t=k/seg*math.tau; m=a*math.cos(t)+b*math.sin(t); kn=1+.10*math.sin(3*t+i*1.7) if seg>6 else 1; P.append(p+m*q*kn);Nn.append(m);U.append([k/seg*max(1,round(q*8)),-L*.9]);A.append(.55+.45*min(1,p[1]/3))
        for i in range(len(pts)-1):
            for k in range(seg): x=b0+i*(seg+1)+k; I.extend([x,x+1,x+seg+1,x+1,x+seg+2,x+seg+1])
    def grow(p,d,L,q,lev):
        n=5 if lev<2 else 4; pts=[p];rad=[q]; 
        for i in range(n):
            d=d+np.array([r.gauss(0,.20),r.gauss(.02 if lev else .10,.10)+(.05 if lev>1 else 0),r.gauss(0,.20)])*(.8 if lev else .7); 
            if lev>1: d[1]*=.82
            d/=np.linalg.norm(d); pts.append(pts[-1]+d*L/n); rad.append(q*(1-.50*(i+1)/n) if lev<3 else q*(1-.8*(i+1)/n))
        tube(pts,rad,[10,7,5,3][lev]); 
        if lev>=2: tips.extend([(x,lev) for x in pts[1 if lev==3 else 2:]])
        if lev==3: return
        for i in range([4,3,4][lev]):
            t=r.uniform(.45,1.) if lev else r.uniform(.68,1.); k=min(n-1,int(t*n)); x=pts[k]*(1-(t*n-k))+pts[k+1]*(t*n-k); a=i*2.4+r.uniform(-.5,.5); o=np.array([math.sin(a),[.52,.30,.12][lev],math.cos(a)]); e=d*[.35,.62,.7][lev]+o*[.95,.72,.62][lev]; grow(x,e/np.linalg.norm(e),L*[.92,.74,.62][lev]*r.uniform(.85,1.15),max(.012,q*[.52,.50,.40][lev]),lev+1)
    d=np.array([r.uniform(-.22,.22),1,r.uniform(-.22,.22)]); grow(np.array([0,-.25,0.]),d/np.linalg.norm(d),[2.5,2.1,2.8][v],[.30,.27,.34][v],0)
    C=np.array([x for x,_ in tips]); mid=C.mean(0); C=C[rn.permutation(len(C))]; m=760; idx=rn.integers(0,len(C),m); q=C[idx]+rn.normal(0,.20,(m,3)); q[:,1]=np.maximum(q[:,1],1.9); LP=[];LN=[];LU=[];LC=[]
    ext=np.abs(q-mid).max(0)
    for p in q:
        o=(p-mid)/ext; n_=o+np.array([0,.45,0]); n_/=np.linalg.norm(n_); a=rn.normal(size=3); a/=np.linalg.norm(a); b=np.cross(a,rn.normal(size=3)); b/=np.linalg.norm(b); z=rn.uniform(.34,.56); in_=np.clip(np.linalg.norm(o),0,1); sh=.62+.38*np.clip(in_*.7+.35*(o[1]+.4),0,1); h=rn.uniform(-.03,.03); col=[1.*sh+.02,(.93+h)*sh,(.965+h)*sh,.45+.55*in_]
        for (e,k) in((-1,-1),(1,-1),(1,1),(-1,1)): LP.append(p+a*z*e+b*z*k);LN.append(n_);LU.append([(e+1)/2,(k+1)/2]);LC.append(col)
    LI=[x+4*i for i in range(m) for x in(0,1,2,0,2,3)]; P=np.array(P); print('tree',v,'trunk',len(I)//3,'cards',m,'high',round(max(P[:,1].max(),np.array(LP)[:,1].max()),2),'wide',round(np.abs(np.array(LP)[:,[0,2]]).max(),2))
    J.append({'P':w(P,np.float32),'N':w(Nn,np.float32),'U':w(U,np.float32),'A':w(A,np.float32),'I':w(I,np.int32),'LP':w(LP,np.float32),'LN':w(LN,np.float32),'LU':w(LU,np.float32),'LC':w(LC,np.float32),'LI':w(LI,np.int32)})
json.dump(J,open(OUT+'trees.json','w'))
