"""Paints the plant sheet: 8 tiles of 512 px. grass, seed grass, clover and weeds, daisies, fern, dry forest grass, reeds, bluebells."""
import cairocffi as C, numpy as np, cv2, math, sys
S=512; X=2; W=S*X
def surf(): s=C.ImageSurface(C.FORMAT_ARGB32,W,W); c=C.Context(s); c.scale(X,X); return s,c
rgb=lambda h:tuple(int(h[i:i+2],16)/255 for i in(0,2,4))
def mix(a,b,t): return tuple(x+(y-x)*t for x,y in zip(a,b))
def blade(c,x,h,lean,w,lo,hi,curl=.5,y0=S+4,fold=True):
    x1=x+lean; y1=y0-h; cx=x+lean*curl*.25; cy=y0-h*.62; dx,dy=x1-cx,y1-cy; L=math.hypot(dx,dy)+1e-6; nx,ny=-dy/L,dx/L
    g=C.LinearGradient(x,y0,x1,y1); g.add_color_stop_rgb(0,*mix(lo,(0,0,0),.45)); g.add_color_stop_rgb(.35,*lo); g.add_color_stop_rgb(1,*hi)
    c.move_to(x-w,y0); c.curve_to(cx-w*1.1,cy,cx-w*1.1,cy,x1,y1); c.curve_to(cx+w*1.1,cy,cx+w*1.1,cy,x+w,y0); c.close_path(); c.set_source(g); c.fill()
    if fold: c.move_to(x+w*.1,y0); c.curve_to(cx+w*.1,cy,cx+w*.1,cy,x1,y1); c.set_line_width(max(.8,w*.35)); c.set_source_rgba(*mix(hi,(1,1,.8),.35),.35); c.stroke()
def leaf(c,x,y,a,l,w,col,vein=True):
    c.save(); c.translate(x,y); c.rotate(a); c.move_to(0,0); c.curve_to(w,-l*.3,w*.8,-l*.8,0,-l); c.curve_to(-w*.8,-l*.8,-w,-l*.3,0,0); g=C.LinearGradient(-w,0,w,0); g.add_color_stop_rgb(0,*mix(col,(0,0,0),.28)); g.add_color_stop_rgb(.5,*col); g.add_color_stop_rgb(1,*mix(col,(1,1,.7),.18)); c.set_source(g); c.fill()
    if vein: c.move_to(0,0); c.line_to(0,-l*.92); c.set_line_width(1); c.set_source_rgba(*mix(col,(1,1,.8),.5),.5); c.stroke()
    c.restore()
def grass(c,r,n,hmin,hmax,lo,hi,w=(2.6,5.2),spread=.44,lean=95):
    q=[]
    for i in range(n): u=r.normal(0,1); q.append((r.random(),S/2+np.clip(u,-2,2)*S*spread*.5,u))
    for k,x,u in sorted(q): h=r.uniform(hmin,hmax)*(1-.22*min(2,abs(u))); t=r.random(); blade(c,x,h,u*lean*.55+r.normal(0,lean*.45),r.uniform(*w),mix(rgb(lo[0]),rgb(lo[1]),t),mix(rgb(hi[0]),rgb(hi[1]),r.random()),r.uniform(.1,.9))
T=[]
r=np.random.default_rng(4)
s,c=surf(); grass(c,r,120,190,430,('2f4a16','4a6420'),('6f8f34','a3a850')); T.append(s)
s,c=surf(); grass(c,r,70,170,330,('35501a','55682a'),('80923e','b0a45a'))
for i in range(20): # flowering stems
    x=S/2+r.normal(0,85); x1=x+r.normal(0,60); y1=S-r.uniform(330,500); c.move_to(x,S); c.curve_to(x,S-150,x1-5,y1+140,x1,y1); c.set_line_width(2.4); c.set_source_rgb(*rgb('9a9450')); c.stroke()
    for j in range(16): t=j/15; leaf(c,x1+(x-x1)*.10*t,y1+t*92,r.normal(0,.5)+(-.5 if j%2 else .5),19-6*t,4.2,mix(rgb('c8b478'),rgb('94834c'),r.random()),False)
T.append(s)
s,c=surf(); grass(c,r,26,80,170,('35501a','55682a'),('7d9238','8c9a48'))
for i in range(64):
    x=S/2+r.normal(0,105); y=S-abs(r.normal(70,65))-14; c.move_to(S/2+(x-S/2)*.6,S); c.curve_to(x,S-20,x,y+30,x,y); c.set_line_width(2.2); c.set_source_rgb(*rgb('4a6420')); c.stroke(); col=mix(rgb('4a6e26'),rgb('7a9a3c'),r.random()); a=r.random()*6; z=r.uniform(19,33)
    if i%4: [leaf(c,x,y,a+k*2.09,z,z*.52,col) for k in range(3)]
    else: [leaf(c,x,y,a*.2-1.1+k*.55,z*2.0,z*.55,col) for k in range(5)]
T.append(s)
fl=cv2.imread('/tmp/mh/k/daisy_a.png'); al=cv2.imread('/tmp/mh/k/daisy_op.png',0); al=cv2.resize(al,fl.shape[1::-1]); k=fl.shape[0]
n,lab,st,cen=cv2.connectedComponentsWithStats((al>120).astype(np.uint8)); fs=[]
for i in range(1,n):
    if st[i,4]>k*k*.01: a=st[i]; crop=np.dstack([fl,al])[a[1]:a[1]+a[3],a[0]:a[0]+a[2]].copy(); crop[...,3][lab[a[1]:a[1]+a[3],a[0]:a[0]+a[2]]!=i]=0; fs.append(crop)
print('daisies',len(fs))
def flower_img(im,hue=None):
    im=im.astype(np.float32)/255
    if im[...,:3][im[...,3]>.9].mean()<.35: im[...,:3]=im[...,:3]**(1/2.2)
    a=im[...,3:]; b=(np.dstack([im[...,:3]*a,a])*255).astype(np.uint8).copy(); return C.ImageSurface(C.FORMAT_ARGB32,b.shape[1],b.shape[0],bytearray(b.tobytes()),b.shape[1]*4)
F=[flower_img(cv2.resize(f,(160,int(160*f.shape[0]/f.shape[1])),interpolation=cv2.INTER_AREA)) for f in fs]
s,c=surf(); grass(c,r,60,120,280,('35501a','55682a'),('7d9238','98a04c'))
for i in range(15):
    x=S/2+r.normal(0,112); x=np.clip(x,50,S-50); y=S-r.uniform(150,440); c.move_to(S/2+(x-S/2)*.5,S); c.curve_to(S/2+(x-S/2)*.6,S-120,x,y+90,x,y); c.set_line_width(2.6); c.set_source_rgb(*rgb('566e2a')); c.stroke(); f=F[i%len(F)]; c.save(); c.translate(x,y); c.rotate(r.normal(0,.4)); z=r.uniform(.36,.52); c.scale(z,z*r.uniform(.45,.95)); c.set_source_surface(f,-80,-80); c.paint(); c.restore()
T.append(s)
s,c=surf() # fern: fronds from one root
for a in [-1.15,-.78,-.42,-.12,.2,.5,.85,1.2]:
    L=r.uniform(330,440); m=30; P=[]
    for j in range(m+1): t=j/m; b=a*(.55+.75*t); P.append((P[-1][0]+math.sin(b)*L/m,P[-1][1]-math.cos(b)*L/m) if P else (S/2+a*8,S-2))
    col=mix(rgb('33501c'),rgb('5f7f2e'),r.random())
    for j in range(3,m): t=j/m; d=math.atan2(P[j+1][0]-P[j-1][0],-(P[j+1][1]-P[j-1][1])); z=74*math.sin(min(1,t*1.5+.12)*math.pi*.5)*(1-t)**.75+5; cc=mix(col,rgb('8aa045'),t*.55); [leaf(c,*P[j],d+q*1.18,z,z*.16+2.2,mix(cc,(0,0,0),.12 if q<0 else 0),False) for q in(-1,1)]
    c.move_to(*P[0]); [c.line_to(*p) for p in P[1:]]; c.set_line_width(3); c.set_source_rgb(*rgb('6a6a34')); c.stroke()
T.append(s)
s,c=surf(); grass(c,r,100,150,400,('3a3f22','4e4a2c'),('77734a','a08e60'),(2.0,4.0),.46,120); T.append(s)
s,c=surf(); grass(c,r,44,330,500,('2f4a20','48602a'),('6f8a40','98984e'),(4.5,8.5),.36,60)
for i in range(7): x=S/2+r.normal(0,80); x1=x+r.normal(0,18); y=S-r.uniform(380,470); c.move_to(x,S); c.line_to(x1,y-34); c.set_line_width(3); c.set_source_rgb(*rgb('7a7a40')); c.stroke(); c.set_line_cap(1); c.move_to(x1,y); c.line_to(x1,y+58); c.set_line_width(13); c.set_source_rgb(*rgb('4a2f1c')); c.stroke(); c.set_line_cap(0)
T.append(s)
s,c=surf(); grass(c,r,56,130,270,('304c20','4a6430'),('6c8a40','88983f'))
for i in range(13):
    x=S/2+r.normal(0,100); y=S-r.uniform(260,440); lean=r.normal(0,28); c.move_to(S/2+(x-S/2)*.55,S); c.curve_to(x,S-140,x,y+60,x+lean,y); c.set_line_width(2.6); c.set_source_rgb(*rgb('4e6430')); c.stroke()
    for j in range(9): t=j/8; px=x+lean*(1-t*.7)+(9 if j%2 else -9); py=y+t*96; leaf(c,px,py,math.pi+(.55 if j%2 else -.55),22+8*t,8+2*t,mix(rgb('5a5fa8'),rgb('8a86cc'),r.random()),False)
T.append(s)
O=np.zeros((S*2,S*4,4),np.uint8)
for i,s in enumerate(T):
    a=np.frombuffer(s.get_data(),np.uint8).reshape(W,W,4).astype(np.float32); a=cv2.resize(a,(S,S),interpolation=cv2.INTER_AREA); al=a[...,3:]; col=np.where(al>1,a[...,:3]*255/np.maximum(al,1),0); m=(al>40).astype(np.float32)
    f=col*m; w=m.copy() # bleed the colours outwards so the edges never go dark
    for q in(3,9,31,101): bf=cv2.blur(f,(q,q)); bw=cv2.blur(w,(q,q)); bw=bw[...,None] if bw.ndim==2 else bw; e=(w==0)&(bw>0); f=np.where(e,bf/np.maximum(bw,1e-6),f); w=np.maximum(w,(bw>0).astype(np.float32))
    al=al.copy(); al[:3]=0; al[:,:3]=0; al[:,-3:]=0; x=i%4*S; y=i//4*S; O[y:y+S,x:x+S]=np.dstack([f,al]).clip(0,255)
cv2.imwrite('/home/claude/er/tex/plants.png',O); bg=np.full(O.shape[:2]+(3,),(70,95,95),np.uint8); a=O[...,3:]/255.; cv2.imwrite('/tmp/s/sheet.jpg',(O[...,:3]*a+bg*(1-a)).astype(np.uint8))
