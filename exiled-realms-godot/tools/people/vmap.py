"""The painted map of Cherry Blossom Valley, from the same data as the land itself."""
import json,numpy as np,cv2,math
O='/home/claude/vraw/'; J=json.load(open(O+'valley.json')); G=-2000
X0,X1,Z0,Z1=-345,345,-476,220; S=3.0
h=np.fromfile(O+'heights.bin',np.float32).reshape(768,768); L=np.fromfile(O+'layers.bin',np.uint8).reshape(768,768,4)/255.
c=lambda a:cv2.resize(a[Z0+512:Z1+512,X0+384:X1+384].astype(np.float32).copy(),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
H=c(h);C3=np.clip(c(L[...,2]),0,1);Hh,Ww=H.shape; rng=np.random.default_rng(4)
def noise(n): return cv2.resize(rng.normal(size=(n,n)).astype('f4'),(Ww,Hh),interpolation=cv2.INTER_CUBIC)
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); mix=lambda a,b,k:a*(1-k[...,None])+b*k[...,None]
n1,n2,n3=noise(14),noise(60),noise(300)
im=mix(hx('93995a')[None,None],hx('7a8c50'),np.clip(.5+n1*.5,0,1)); im=mix(im,hx('b7a08a'),np.clip(n2*.4,0,.5)); im*=(1+n3*.045)[...,None]
P=lambda x,z:(int((x-G-X0)*S),int((z-Z0)*S))
pk=np.zeros((Hh,Ww),np.float32)
for t in J['trees']:
    if t[0]<3: cv2.circle(pk,P(t[1],t[3]),17,1.,-1)
im=mix(im,hx('d9a5b0'),cv2.GaussianBlur(pk,(0,0),9)*.55)
gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),4.8)); sl=np.hypot(gx,gy)*S; im=mix(im,hx('8d8676'),np.clip((sl-.55)*2.2,0,.9)); im=mix(im,hx('a8a291'),np.clip((H-26)/26,0,.8))
lt=np.ones_like(H)
for s,k in((1.2,.30),(4,.34),(12,.36)): gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),s*S/2)); lt+=np.clip((gx+gy)*S*k,-.38,.38)
im*=np.clip(lt,.42,1.5)[...,None]
q=np.floor(H/4); e=((q!=np.roll(q,1,0))|(q!=np.roll(q,1,1)))&(H>.8); im*=(1-.2*cv2.GaussianBlur(e.astype('f4'),(0,0),.7))[...,None]
R=np.zeros((Hh,Ww),np.float32)
for r in J['roads']: cv2.polylines(R,[np.array([P(*p) for p in r])],False,1.,10,cv2.LINE_AA)
ed=cv2.GaussianBlur(R,(0,0),2.5); im=mix(im,hx('5f4c33'),np.clip(ed*1.6,0,1)*.6); R=np.clip(R+n3*.05*(R>0),0,1); im=mix(im,hx('cbb083'),np.clip(R*1.2-.1,0,1)*.93); im=mix(im,hx('a9a49a'),np.clip(C3-.15,0,1)*.6)
wet=np.clip((-.50-H)*6,0,1); dp=np.clip((-.6-H)/3.,0,1); im=mix(im,mix(hx('7fb0b0')[None,None],hx('2a5a6c'),dp),wet); d=np.where(H<-.52,cv2.distanceTransform((H<-.52).astype(np.uint8),cv2.DIST_L2,5),0)
for k,a in((5,.34),(12,.18),(20,.10)): im=mix(im,hx('e8ecec'),np.exp(-((d-k)/1.1)**2)*a*(d>0))
im=mix(im,hx('2c3a34'),np.exp(-((H+.46)/.07)**2)*.75); im=np.clip(im,0,255).astype(np.uint8); I=im
def shade(p,r): o=I.copy(); cv2.ellipse(o,(p[0]+5,p[1]+5),(int(r*1.1),int(r*.6)),0,0,360,(40,46,40),-1,cv2.LINE_AA); cv2.addWeighted(o,.35,I,.65,0,I)
rgb=lambda s:tuple(int(v) for v in hx(s))
for t in sorted(J['trees'],key=lambda t:t[3]):
    p=P(t[1],t[3])
    if not(12<p[0]<Ww-12 and 12<p[1]<Hh-12): continue
    if t[0]<5:
        r=int(8*t[5]); b=t[0]<3; cv2.circle(I,(p[0]+4,p[1]+4),r,rgb('5a5648'),-1,cv2.LINE_AA); cv2.circle(I,p,r+1,rgb('5c3440' if b else '35441f'),-1,cv2.LINE_AA); cv2.circle(I,p,r,rgb('dc8ea2' if b else '7d9140'),-1,cv2.LINE_AA); cv2.circle(I,(p[0]-2,p[1]-2),int(r*.6),rgb('f3bccb' if b else '9cb055'),-1,cv2.LINE_AA)
    else:
        r=int(8*t[5]); cv2.fillPoly(I,[np.array([[p[0]-r,p[1]+r//2],[p[0]+r,p[1]+r//2],[p[0],p[1]-int(r*1.5)]])],rgb('3f5a48'),cv2.LINE_AA); cv2.fillPoly(I,[np.array([[p[0],p[1]+r//2],[p[0]+r,p[1]+r//2],[p[0],p[1]-int(r*1.5)]])],rgb('2f463a'),cv2.LINE_AA)
def house(x,z,yw,w,d,red=False):
    k,s=math.cos(yw),math.sin(yw); f=lambda a,b:P(x+a*k+b*s,z-a*s+b*k); w/=2;d/=2; Q=lambda l:np.array([f(*q) for q in l]); pts=Q([(-w,-d),(w,-d),(w,d),(-w,d)]); cv2.fillPoly(I,[pts+7],rgb('4a4438'),cv2.LINE_AA); a,b=('a8483c','c7604e') if red else ('4d6675','6c8a9a')
    cv2.fillPoly(I,[pts],rgb(a),cv2.LINE_AA); cv2.fillPoly(I,[Q([(-w,-d),(w,-d),(w*.55,0),(-w*.55,0)])],rgb(b),cv2.LINE_AA); cv2.polylines(I,[pts],True,(28,24,22),2,cv2.LINE_AA); cv2.line(I,f(-w*.55,0),f(w*.55,0),(28,24,22),2,cv2.LINE_AA)
src=open('/home/claude/er_src/valley.py').read(); a=src.index('HOUSES='); ns={'math':math}; exec(src[a:src.index('\nfor q in HOUSES')],ns)
for q in ns['HOUSES']: house(q[0]+G,q[1],q[2],q[3]+2,q[4]+3)
house(G,-150,0,15,11,True); house(G+20,-142,-1.2,8,7,True); house(G-20,-142,1.2,8,7,True)
def torii(x,z,s=1.):
    p=P(x+G,z); r=int(12*s)
    for w,c_ in((6,'2a1a16'),(3,'b8402f')):
        c__=rgb(c_); cv2.line(I,(p[0]-r,p[1]+r),(p[0]-r+2,p[1]-r),c__,w,cv2.LINE_AA); cv2.line(I,(p[0]+r,p[1]+r),(p[0]+r-2,p[1]-r),c__,w,cv2.LINE_AA); cv2.line(I,(p[0]-r-7,p[1]-r),(p[0]+r+7,p[1]-r),c__,w+1,cv2.LINE_AA); cv2.line(I,(p[0]-r,p[1]-r//3),(p[0]+r,p[1]-r//3),c__,w,cv2.LINE_AA)
torii(0,104,1.3); torii(0,-24); torii(0,-80); torii(0,-100); torii(0,-256)
for x,z,s in((200,128,1),(-204,96,1),(154,-200,1)): house(x+G,z,.3,8,8,True)
for i in range(12): a_=i/11*3; cv2.line(I,P(G-2.6,-49+i*2.1),P(G+2.6,-49+i*2.1),rgb('6a4a34'),4,cv2.LINE_AA)
p=P(G,-300); cv2.circle(I,p,66,rgb('8a8c92'),-1,cv2.LINE_AA); cv2.circle(I,p,66,rgb('2a2a2e'),2,cv2.LINE_AA); cv2.circle(I,p,34,rgb('dfe4ea'),2,cv2.LINE_AA)
for i in range(16): a_=i/16*math.tau; cv2.circle(I,(int(p[0]+math.sin(a_)*60),int(p[1]+math.cos(a_)*60)),6,rgb('d8d4c8'),-1,cv2.LINE_AA); cv2.circle(I,(int(p[0]+math.sin(a_)*60),int(p[1]+math.cos(a_)*60)),6,rgb('2a2a2e'),2,cv2.LINE_AA)
cv2.rectangle(I,(p[0]-54,p[1]-88),(p[0]+54,p[1]-70),rgb('6d6f76'),-1); cv2.rectangle(I,(p[0]-54,p[1]-88),(p[0]+54,p[1]-70),rgb('2a2a2e'),2)
for i,(x,z,a_) in enumerate(J['ponds']): q=P(x,z); cv2.rectangle(I,(q[0]-7,q[1]-10),(q[0]+7,q[1]+10),rgb('dfe8f0'),-1); cv2.rectangle(I,(q[0]-7,q[1]-10),(q[0]+7,q[1]+10),rgb('2a2a2e'),2)
yy,xx=np.mgrid[0:Hh,0:Ww]; ed=np.minimum.reduce([xx,yy,Ww-xx,Hh-yy]).astype('f4')+n2*16+n3*4; k=np.clip(ed/70,0,1)[...,None]; I=(I*k+np.array([16,20,23])*(1-k)).astype(np.uint8); cv2.imwrite('/home/claude/daily-tasks/exiled-realms-godot/ui/land_v.png',I); cv2.imwrite('/tmp/s/lv.jpg',cv2.resize(I,None,fx=.42,fy=.42,interpolation=cv2.INTER_AREA))
