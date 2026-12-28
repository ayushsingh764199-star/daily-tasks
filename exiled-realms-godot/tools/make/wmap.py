"""The painted map of the Blackwater Swamp, from the same data as the land itself."""
import json,numpy as np,cv2,math
O='/home/claude/braw/'; J=json.load(open(O+'swamp.json')); G=-10000
X0,X1,Z0,Z1=-345,345,-476,220; S=3.0
h=np.fromfile(O+'heights.bin',np.float32).reshape(768,768); L=np.fromfile(O+'layers.bin',np.uint8).reshape(768,768,4)/255.
c=lambda a:cv2.resize(a[Z0+512:Z1+512,X0+384:X1+384].astype(np.float32).copy(),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
H=c(h);C3=np.clip(c(L[...,2]),0,1);Hh,Ww=H.shape; rng=np.random.default_rng(4)
def noise(n): return cv2.resize(rng.normal(size=(n,n)).astype('f4'),(Ww,Hh),interpolation=cv2.INTER_CUBIC)
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); mix=lambda a,b,k:a*(1-k[...,None])+b*k[...,None]
n1,n2,n3=noise(14),noise(60),noise(300)
im=mix(hx('6a7450')[None,None],hx('56603e'),np.clip(.5+n1*.5,0,1)); im=mix(im,hx('7e8460'),np.clip(n2*.4,0,.5)); im*=(1+n3*.045)[...,None]
P=lambda x,z:(int((x-G-X0)*S),int((z-Z0)*S))
pk=np.zeros((Hh,Ww),np.float32)
for t in J['trees']:
    if 1: cv2.circle(pk,P(t[1],t[3]),17,1.,-1)
im=mix(im,hx('44543a'),cv2.GaussianBlur(pk,(0,0),9)*.55)
gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),4.8)); sl=np.hypot(gx,gy)*S; im=mix(im,hx('4a4c38'),np.clip((sl-.55)*2.2,0,.9)); im=mix(im,hx('5a6048'),np.clip((H-26)/26,0,.8))
lt=np.ones_like(H)
for s,k in((1.2,.30),(4,.34),(12,.36)): gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),s*S/2)); lt+=np.clip((gx+gy)*S*k,-.38,.38)
im*=np.clip(lt,.42,1.5)[...,None]
q=np.floor(H/4); e=((q!=np.roll(q,1,0))|(q!=np.roll(q,1,1)))&(H>.8); im*=(1-.2*cv2.GaussianBlur(e.astype('f4'),(0,0),.7))[...,None]
R=np.zeros((Hh,Ww),np.float32)
for r in J['roads']: cv2.polylines(R,[np.array([P(*p) for p in r])],False,1.,10,cv2.LINE_AA)
ed=cv2.GaussianBlur(R,(0,0),2.5); im=mix(im,hx('3a2e20'),np.clip(ed*1.6,0,1)*.6); R=np.clip(R+n3*.05*(R>0),0,1); im=mix(im,hx('b89a6a'),np.clip(R*1.2-.1,0,1)*.93); im=mix(im,hx('a9a49a'),np.clip(C3-.15,0,1)*.6)
wet=np.clip((-.50-H)*6,0,1); dp=np.clip((-.6-H)/3.,0,1); im=mix(im,mix(hx('3a5a58')[None,None],hx('16282e'),dp),wet); d=np.where(H<-.52,cv2.distanceTransform((H<-.52).astype(np.uint8),cv2.DIST_L2,5),0)
for k,a in((5,.34),(12,.18),(20,.10)): im=mix(im,hx('8aa8a0'),np.exp(-((d-k)/1.1)**2)*a*(d>0))
im=mix(im,hx('8a9a50'),np.exp(-((H+.46)/.07)**2)*.75); im=np.clip(im,0,255).astype(np.uint8); I=im
def shade(p,r): o=I.copy(); cv2.ellipse(o,(p[0]+5,p[1]+5),(int(r*1.1),int(r*.6)),0,0,360,(40,46,40),-1,cv2.LINE_AA); cv2.addWeighted(o,.35,I,.65,0,I)
rgb=lambda s:tuple(int(v) for v in hx(s))
for t in sorted(J['trees'],key=lambda t:t[3]):
    p=P(t[1],t[3])
    if not(12<p[0]<Ww-12 and 12<p[1]<Hh-12): continue
    r=int(9*t[5])
    if t[0]<2:
        r=int((13 if t[0]==0 else 8)*t[5]); cv2.circle(I,(p[0]+4,p[1]+4),r,rgb('2c3626'),-1,cv2.LINE_AA); cv2.circle(I,p,r,rgb('4e6440' if t[0]==0 else '647a48'),-1,cv2.LINE_AA); cv2.circle(I,(p[0]-r//4,p[1]-r//4),max(2,r//2),rgb('6c8452'),-1,cv2.LINE_AA)
    else: cv2.circle(I,p,3,rgb('3a3428'),-1,cv2.LINE_AA)
def house(x,z,yw,w,d,red=False):
    k,s=math.cos(yw),math.sin(yw); f=lambda a,b:P(x+a*k+b*s,z-a*s+b*k); w/=2;d/=2; Q=lambda l:np.array([f(*q) for q in l]); pts=Q([(-w,-d),(w,-d),(w,d),(-w,d)]); cv2.fillPoly(I,[pts+7],rgb('4a4438'),cv2.LINE_AA); a,b=('a8483c','c7604e') if red else ('8a7a54','a8986c')
    cv2.fillPoly(I,[pts],rgb(a),cv2.LINE_AA); cv2.fillPoly(I,[Q([(-w,-d),(w,-d),(w*.55,0),(-w*.55,0)])],rgb(b),cv2.LINE_AA); cv2.polylines(I,[pts],True,(28,24,22),2,cv2.LINE_AA); cv2.line(I,f(-w*.55,0),f(w*.55,0),(28,24,22),2,cv2.LINE_AA)
for q in J['houses']: house(q[0],q[1],q[2],q[3]+2,q[4]+3)
for x,z,r_ in J['pools']: q=P(x,z); cv2.circle(I,q,int(r_*S),rgb('9ac83a'),-1,cv2.LINE_AA); cv2.circle(I,q,int(r_*S),rgb('3a4a18'),3,cv2.LINE_AA)
for x,z,a_ in J['props']: house(x,z,a_,7,5,True)
for x,z,a_ in J['looks']: house(x,z,a_,7,7)
for x,z,a_ in J['four']: q=P(x,z); cv2.rectangle(I,(q[0]-5,q[1]-8),(q[0]+5,q[1]+8),rgb('8a2c28'),-1)
p=P(G,-300); cv2.circle(I,p,84,rgb('2a3a3e'),-1,cv2.LINE_AA); cv2.circle(I,p,84,rgb('2c2018'),8,cv2.LINE_AA); cv2.circle(I,p,56,rgb('8a6a44'),-1,cv2.LINE_AA)
for k in range(-6,7): h_=int(math.sqrt(56**2-(k*8)**2)); cv2.line(I,(p[0]+k*8,p[1]-h_),(p[0]+k*8,p[1]+h_),rgb('6a4e30'),1,cv2.LINE_AA)
cv2.rectangle(I,(p[0]-34,p[1]-84),(p[0]+34,p[1]-66),rgb('8a2a28'),-1); cv2.rectangle(I,(p[0]-12,p[1]+50),(p[0]+12,p[1]+88),rgb('8a6a44'),-1)
yy,xx=np.mgrid[0:Hh,0:Ww]; ed=np.minimum.reduce([xx,yy,Ww-xx,Hh-yy]).astype('f4')+n2*16+n3*4; k=np.clip(ed/70,0,1)[...,None]; I=(I*k+np.array([16,20,23])*(1-k)).astype(np.uint8); cv2.imwrite('/home/claude/daily-tasks/exiled-realms-godot/ui/land_w.png',I); cv2.imwrite('/tmp/s/lw.jpg',cv2.resize(I,None,fx=.42,fy=.42,interpolation=cv2.INTER_AREA))
