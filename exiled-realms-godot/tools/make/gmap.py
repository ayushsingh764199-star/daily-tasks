"""The painted map of the Luminous Mushroom Grove, from the same data as the land itself."""
import json,numpy as np,cv2,math
O='/home/claude/graw/'; J=json.load(open(O+'grove.json')); G=-18000
X0,X1,Z0,Z1=-345,345,-476,220; S=3.0
h=np.fromfile(O+'heights.bin',np.float32).reshape(768,768); L=np.fromfile(O+'layers.bin',np.uint8).reshape(768,768,4)/255.
c=lambda a:cv2.resize(a[Z0+512:Z1+512,X0+384:X1+384].astype(np.float32).copy(),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
H=c(h);C3=np.clip(c(L[...,2]),0,1);Hh,Ww=H.shape; rng=np.random.default_rng(9)
def noise(n): return cv2.resize(rng.normal(size=(n,n)).astype('f4'),(Ww,Hh),interpolation=cv2.INTER_CUBIC)
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); mix=lambda a,b,k:a*(1-k[...,None])+b*k[...,None]
n1,n2,n3=noise(14),noise(60),noise(300)
im=mix(hx('4c6a74')[None,None],hx('4a4a78'),np.clip(.5+n1*.5,0,1)); im=mix(im,hx('6a62a0'),np.clip(n2*.4,0,.5)); im*=(1+n3*.045)[...,None]
P=lambda x,z:(int((x-G-X0)*S),int((z-Z0)*S))
pk=np.zeros((Hh,Ww),np.float32)
for t in J['trees']:
    if 0: cv2.circle(pk,P(t[1],t[3]),17,1.,-1)
im=mix(im,hx('d9a5b0'),cv2.GaussianBlur(pk,(0,0),9)*.55)
gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),4.8)); sl=np.hypot(gx,gy)*S; im=mix(im,hx('34324a'),np.clip((sl-.55)*2.2,0,.9)); im=mix(im,hx('26243a'),np.clip((H-26)/26,0,.8))
lt=np.ones_like(H)
for s,k in((1.2,.30),(4,.34),(12,.36)): gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),s*S/2)); lt+=np.clip((gx+gy)*S*k,-.38,.38)
im*=np.clip(lt,.42,1.5)[...,None]
q=np.floor(H/4); e=((q!=np.roll(q,1,0))|(q!=np.roll(q,1,1)))&(H>.8); im*=(1-.2*cv2.GaussianBlur(e.astype('f4'),(0,0),.7))[...,None]
R=np.zeros((Hh,Ww),np.float32)
for r in J['roads']: cv2.polylines(R,[np.array([P(*p) for p in r])],False,1.,10,cv2.LINE_AA)
ed=cv2.GaussianBlur(R,(0,0),2.5); im=mix(im,hx('3a3650'),np.clip(ed*1.6,0,1)*.6); R=np.clip(R+n3*.05*(R>0),0,1); im=mix(im,hx('b8b0c8'),np.clip(R*1.2-.1,0,1)*.93); im=mix(im,hx('a9a49a'),np.clip(C3-.15,0,1)*.6)
wet=np.clip((-.50-H)*6,0,1); dp=np.clip((-.6-H)/3.,0,1); im=mix(im,mix(hx('5a9ab8')[None,None],hx('1f4a72'),dp),wet); d=np.where(H<-.52,cv2.distanceTransform((H<-.52).astype(np.uint8),cv2.DIST_L2,5),0)
for k,a in((5,.34),(12,.18),(20,.10)): im=mix(im,hx('c8e4f4'),np.exp(-((d-k)/1.1)**2)*a*(d>0))
im=mix(im,hx('1a2234'),np.exp(-((H+.46)/.07)**2)*.75); im=np.clip(im,0,255).astype(np.uint8); I=im
def shade(p,r): o=I.copy(); cv2.ellipse(o,(p[0]+5,p[1]+5),(int(r*1.1),int(r*.6)),0,0,360,(40,46,40),-1,cv2.LINE_AA); cv2.addWeighted(o,.35,I,.65,0,I)
rgb=lambda s:tuple(int(v) for v in hx(s))
for t in sorted(J['trees'],key=lambda t:t[3]):
    p=P(t[1],t[3])
    if not(12<p[0]<Ww-12 and 12<p[1]<Hh-12): continue
    r=int(9*t[5]); col=['9a70f4','6cc0f4','8c88a0'][t[0]]
    c_=rgb(['8a5af0','4ac0dc','b088ff'][t[0]]); cv2.line(I,p,(p[0],p[1]-int(r*.8)),rgb('d8cce8'),2,cv2.LINE_AA); cv2.ellipse(I,(p[0],p[1]-int(r*.8)),(int(r*.62),int(r*.42)),0,180,360,c_,-1,cv2.LINE_AA); cv2.ellipse(I,(p[0],p[1]-int(r*.8)),(int(r*.62),int(r*.42)),0,180,360,rgb('1e1838'),1,cv2.LINE_AA)
def house(x,z,yw,w,d,red=False):
    k,s=math.cos(yw),math.sin(yw); f=lambda a,b:P(x+a*k+b*s,z-a*s+b*k); w/=2;d/=2; Q=lambda l:np.array([f(*q) for q in l]); pts=Q([(-w,-d),(w,-d),(w,d),(-w,d)]); cv2.fillPoly(I,[pts+7],rgb('4a4438'),cv2.LINE_AA); a,b=('a8483c','c7604e') if red else ('3f444c','5a626c')
    cv2.fillPoly(I,[pts],rgb(a),cv2.LINE_AA); cv2.fillPoly(I,[Q([(-w,-d),(w,-d),(w*.55,0),(-w*.55,0)])],rgb(b),cv2.LINE_AA); cv2.polylines(I,[pts],True,(28,24,22),2,cv2.LINE_AA); cv2.line(I,f(-w*.55,0),f(w*.55,0),(28,24,22),2,cv2.LINE_AA)
def hat(x,z,r,c):
    p=P(x,z); k=int(r*S); cv2.circle(I,(p[0]+6,p[1]+6),k,rgb('2a2440'),-1,cv2.LINE_AA); cv2.circle(I,p,k,rgb(c),-1,cv2.LINE_AA); [cv2.circle(I,(int(p[0]+math.sin(a)*k*.6),int(p[1]+math.cos(a)*k*.6)),max(2,k//8),rgb('e8e0f4'),-1,cv2.LINE_AA) for a in(.4,1.9,3.1,4.4,5.5)]; cv2.circle(I,p,k,(28,20,24),2,cv2.LINE_AA)
for n_,q in enumerate(J['houses']): hat(q[0],q[1],max(q[3],q[4])*.62,['6a48c0','2f94b0','a04a8a'][n_%3])
for x,z,k in J['giants']: hat(x,z,k*2.4,'5a3ab0')
for x,z,a_ in J['spots']+J['looks']: hat(x,z,3.4,'2f94b0')
for i in range(11): cv2.line(I,P(G-2.6,-69+i*2.1),P(G+2.6,-69+i*2.1),rgb('8a7a68'),4,cv2.LINE_AA)
yy,xx=np.mgrid[0:Hh,0:Ww]; ed=np.minimum.reduce([xx,yy,Ww-xx,Hh-yy]).astype('f4')+n2*16+n3*4; k=np.clip(ed/70,0,1)[...,None]; I=(I*k+np.array([16,20,23])*(1-k)).astype(np.uint8); cv2.imwrite('/home/claude/daily-tasks/exiled-realms-godot/ui/land_g.png',I); cv2.imwrite('/tmp/s/lc.jpg',cv2.resize(I,None,fx=.42,fy=.42,interpolation=cv2.INTER_AREA))
