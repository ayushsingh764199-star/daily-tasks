import cairocffi as c, math, numpy as np, random, cv2
T='/home/claude/er/tex/'
def out(s,name,n):
    a=np.frombuffer(s.get_data(),np.uint8).reshape(n,n,4).astype(np.float32).copy(); al=a[:,:,3:]/255; rgb=np.where(al>0,a[:,:,:3]/np.maximum(al,1e-3),0)
    # bleed colour outwards so edges don't go dark
    m=(al[:,:,0]>.5).astype(np.uint8); d,lab=cv2.distanceTransformWithLabels(1-m,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); ys,xs=np.nonzero(m); lut=np.zeros((lab.max()+1,3),np.float32); lut[lab[ys,xs]]=rgb[ys,xs]; rgb=np.where(m[...,None]>0,rgb,lut[lab]); cv2.imwrite(T+name,np.dstack([rgb,al*255]).clip(0,255).astype(np.uint8))
n=512; r=random.Random(4)
s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s)
def leaf(x,y,a,L,v):
    g.save(); g.translate(x,y); g.rotate(a); g.move_to(0,0); g.curve_to(L*.25,-L*.34,L*.7,-L*.26,L,0); g.curve_to(L*.7,L*.26,L*.25,L*.34,0,0); p=c.LinearGradient(0,-L*.3,0,L*.3); p.add_color_stop_rgb(0,v,v,v*.92); p.add_color_stop_rgb(.5,v*.80,v*.80,v*.74); p.add_color_stop_rgb(.52,v*.62,v*.62,v*.58); p.add_color_stop_rgb(1,v*.86,v*.86,v*.80); g.set_source(p); g.fill_preserve(); g.set_source_rgba(0,0,0,.18); g.set_line_width(1.4); g.stroke(); g.set_source_rgba(1,1,.9,.35); g.set_line_width(1.6); g.move_to(0,0); g.line_to(L*.92,0); g.stroke(); g.restore()
for k in range(5):
    a=k/5*6.28+r.random(); x=y=n/2
    for i in range(7):
        x+=math.cos(a)*30; y+=math.sin(a)*30; a+=r.uniform(-.25,.25); g.set_source_rgb(.32,.25,.18); g.arc(x,y,2.5,0,7); g.fill()
        for q in(-1,1): leaf(x,y,a+q*r.uniform(.5,1.1),r.uniform(52,84),r.uniform(.68,1))
    leaf(x,y,a,70,1)
out(s,'leaf.png',n)
s=c.ImageSurface(c.FORMAT_ARGB32,n,n); g=c.Context(s); g.set_line_cap(c.LINE_CAP_ROUND)
def tw(x,y,a,L,w):
    N=int(L/5)
    for i in range(N):
        t=i/N; px=x+math.cos(a)*L*t; py=y+math.sin(a)*L*t
        for q in(-1,1):
            v=r.uniform(.55,1); g.set_source_rgb(v*.92,v,v*.9); b=a+q*r.uniform(.6,.95); l=r.uniform(26,38)*(1-.5*t); g.set_line_width(3.4); g.move_to(px,py); g.line_to(px+math.cos(b)*l,py+math.sin(b)*l); g.stroke()
    g.set_source_rgb(.30,.23,.17); g.set_line_width(w); g.move_to(x,y); g.line_to(x+math.cos(a)*L,y+math.sin(a)*L); g.stroke()
for i in range(9):
    t=i/9; x=10+t*430
    for q in(-1,1): tw(x,n/2,q*(.95-.25*t),215*(1-t)**.7+36,4)
tw(0,n/2,0,480,7); out(s,'fir.png',n)
