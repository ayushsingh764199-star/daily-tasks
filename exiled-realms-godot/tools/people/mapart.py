"""The painted map of the open land, from the same data the game is built from."""
import json,numpy as np,cv2
J=json.load(open('/home/claude/er_raw/world.json')); D=json.load(open('/home/claude/er/game/data.json')); B=np.memmap('/home/claude/er_raw/world.bin',np.uint8); g=lambda a:np.frombuffer(B[a[0]:a[0]+a[1]*4],np.float32)
X0,X1,Z0,Z1=-345,345,-476,220; S=1.9; h=g(J['h']).reshape(768,768); w=g(J['w']).reshape(768,768,4); c=lambda a:cv2.resize(a[Z0+512:Z1+512,X0+384:X1+384],None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC); H=c(h); R=c(w[...,0].copy()); F=c(w[...,1].copy()); A=c(w[...,2].copy())
hh=cv2.GaussianBlur(H,(0,0),1.5); gy,gx=np.gradient(hh); l=np.clip(1+(gx+gy)*.62,.45,1.6); rg=np.random.default_rng(2); n=sum(cv2.resize(rng_,(H.shape[1],H.shape[0]),interpolation=cv2.INTER_CUBIC)/k for rng_,k in((rg.normal(size=(24,24)).astype('f4'),9),(rg.normal(size=(110,110)).astype('f4'),16),(rg.normal(size=(500,500)).astype('f4'),26)))
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); f=np.clip(F,0,1)[...,None]; im=hx('74854a')*(1-f)+hx('3f5548')*f; im*=(1+n)[...,None]; hi=np.clip((H-24)/40,0,1)[...,None]; im=im*(1-hi)+hx('8b8474')*hi*(.8+.4*np.clip(n[...,None]*4+.5,0,1)); im*=l[...,None]
r=np.clip((R-.25)*2.2,0,1)[...,None]*.9; im=im*(1-r)+hx('c9ad7c')*r; a=np.clip(A,0,1)[...,None]*.7; im=im*(1-a)+hx('6d7280')*a; wa=np.clip((-.50-H)*7,0,1)[...,None]; im=im*(1-wa)+(hx('4c7f88')*(1.0-.35*np.clip((-.6-H)/3,0,1))[...,None])*wa; ed=(np.abs(H+.5)<.09)[...,None]; im=np.where(ed,im*.55,im)
im=np.clip(im,0,255).astype(np.uint8); P=lambda x,z:(int((x-X0)*S*8),int((z-Z0)*S*8))
for t in sorted(D['trees'],key=lambda t:t[3]):
    x,z=P(t[1],t[3]); s=t[5]
    if t[0]<3: cv2.circle(im,(x+8,z+8),int(3.0*s*8),(32,50,40),-1,cv2.LINE_AA,3); cv2.circle(im,(x,z),int(2.9*s*8),(48,98,82),-1,cv2.LINE_AA,3); cv2.circle(im,(x-6,z-7),int(1.5*s*8),(70,128,112),-1,cv2.LINE_AA,3)
    else: p=np.array([[x,z-int(5.6*s*8)],[x-int(2.3*s*8),z+8],[x+int(2.3*s*8),z+8]]); cv2.fillPoly(im,[p],(38,46,32),cv2.LINE_AA,3); p2=p.copy(); p2[1,0]=x; cv2.fillPoly(im,[p2],(58,70,50),cv2.LINE_AA,3)
for q in D['solids']:
    if len(q)>3 and q[3]>1.6 and q[4]>1.5 and min(q[3],q[4])>1.5:
        c_,s_=q[5],q[6]; p=np.array([P(q[0]+a*c_+b*s_,q[1]-a*s_+b*c_) for a,b in((-q[3],-q[4]),(q[3],-q[4]),(q[3],q[4]),(-q[3],q[4]))]); cv2.fillPoly(im,[p+10],(22,28,34),cv2.LINE_AA,3); cv2.fillPoly(im,[p],(52,74,122),cv2.LINE_AA,3); cv2.polylines(im,[p],True,(30,38,60),1,cv2.LINE_AA,3)
y,x=np.mgrid[0:im.shape[0],0:im.shape[1]].astype('f4'); d=np.minimum(np.minimum(x,im.shape[1]-x),np.minimum(y,im.shape[0]-y))+n*60; v=np.clip(d/70,0,1)[...,None]; im=(im*v+hx('17140f')*(1-v)).astype(np.uint8); im=(im*np.array([.86,.96,1.04])).clip(0,255).astype(np.uint8)
cv2.imwrite('/home/claude/er/ui/land.png',im); print(im.shape)
