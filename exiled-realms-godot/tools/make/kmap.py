"""The painted map of the Shattered Badlands, from the same data as the land itself."""
import json,numpy as np,cv2,math
O='/home/claude/kraw/'; J=json.load(open(O+'badland.json')); G=-22000
X0,X1,Z0,Z1=-345,345,-476,220; S=3.0
h=np.fromfile(O+'heights.bin',np.float32).reshape(768,768); L=np.fromfile(O+'layers.bin',np.uint8).reshape(768,768,4)/255.
c=lambda a:cv2.resize(a[Z0+512:Z1+512,X0+384:X1+384].astype(np.float32).copy(),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
H=c(h);C3=np.clip(c(L[...,2]),0,1);Hh,Ww=H.shape; rng=np.random.default_rng(11)
def noise(n): return cv2.resize(rng.normal(size=(n,n)).astype('f4'),(Ww,Hh),interpolation=cv2.INTER_CUBIC)
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); mix=lambda a,b,k:a*(1-k[...,None])+b*k[...,None]
n1,n2,n3=noise(14),noise(60),noise(300)
im=mix(hx('b8805a')[None,None],hx('9a5e42'),np.clip(.5+n1*.5,0,1)); im=mix(im,hx('d0a070'),np.clip(n2*.4,0,.5)); im*=(1+n3*.045)[...,None]
P=lambda x,z:(int((x-G-X0)*S),int((z-Z0)*S))
pk=np.zeros((Hh,Ww),np.float32)
for t in J['trees']:
    if 0: cv2.circle(pk,P(t[1],t[3]),17,1.,-1)
im=mix(im,hx('d9a5b0'),cv2.GaussianBlur(pk,(0,0),9)*.55)
gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),4.8)); sl=np.hypot(gx,gy)*S; im=mix(im,hx('6e3424'),np.clip((sl-.55)*2.2,0,.9)); im=mix(im,hx('4e2a20'),np.clip((H-26)/26,0,.8))
lt=np.ones_like(H)
for s,k in((1.2,.30),(4,.34),(12,.36)): gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),s*S/2)); lt+=np.clip((gx+gy)*S*k,-.38,.38)
im*=np.clip(lt,.42,1.5)[...,None]
q=np.floor(H/4); e=((q!=np.roll(q,1,0))|(q!=np.roll(q,1,1)))&(H>.8); im*=(1-.2*cv2.GaussianBlur(e.astype('f4'),(0,0),.7))[...,None]
R=np.zeros((Hh,Ww),np.float32)
for r in J['roads']: cv2.polylines(R,[np.array([P(*p) for p in r])],False,1.,10,cv2.LINE_AA)
ed=cv2.GaussianBlur(R,(0,0),2.5); im=mix(im,hx('5a3422'),np.clip(ed*1.6,0,1)*.6); R=np.clip(R+n3*.05*(R>0),0,1); im=mix(im,hx('ecc898'),np.clip(R*1.2-.1,0,1)*.93); im=mix(im,hx('a9a49a'),np.clip(C3-.15,0,1)*.6)
wet=np.clip((-.50-H)*6,0,1); dp=np.clip((-.6-H)/3.,0,1); im=mix(im,mix(hx('8a9a7a')[None,None],hx('3a5a50'),dp),wet); d=np.where(H<-.52,cv2.distanceTransform((H<-.52).astype(np.uint8),cv2.DIST_L2,5),0)
for k,a in((5,.34),(12,.18),(20,.10)): im=mix(im,hx('c8e4f4'),np.exp(-((d-k)/1.1)**2)*a*(d>0))
im=mix(im,hx('3a2018'),np.exp(-((H+.46)/.07)**2)*.75); im=np.clip(im,0,255).astype(np.uint8); I=im
def shade(p,r): o=I.copy(); cv2.ellipse(o,(p[0]+5,p[1]+5),(int(r*1.1),int(r*.6)),0,0,360,(40,46,40),-1,cv2.LINE_AA); cv2.addWeighted(o,.35,I,.65,0,I)
rgb=lambda s:tuple(int(v) for v in hx(s))
for t in sorted(J['trees'],key=lambda t:t[3]):
    p=P(t[1],t[3])
    if not(12<p[0]<Ww-12 and 12<p[1]<Hh-12): continue
    r=int([8,5,3][t[0]]*t[5]); c_=rgb(['5a6a44','5a8a52','a08a58'][t[0]]); cv2.circle(I,(p[0]+3,p[1]+3),r,rgb('4a2a1c'),-1,cv2.LINE_AA); cv2.circle(I,p,r,c_,-1,cv2.LINE_AA); cv2.circle(I,(p[0]-r//4,p[1]-r//4),max(2,r//2),tuple(min(255,int(v*1.22)) for v in c_),-1,cv2.LINE_AA)
def house(x,z,yw,w,d,red=False):
    k,s=math.cos(yw),math.sin(yw); f=lambda a,b:P(x+a*k+b*s,z-a*s+b*k); w/=2;d/=2; Q=lambda l:np.array([f(*q) for q in l]); pts=Q([(-w,-d),(w,-d),(w,d),(-w,d)]); cv2.fillPoly(I,[pts+7],rgb('4a4438'),cv2.LINE_AA); a,b=('a8483c','c7604e') if red else ('3f444c','5a626c')
    cv2.fillPoly(I,[pts],rgb(a),cv2.LINE_AA); cv2.fillPoly(I,[Q([(-w,-d),(w,-d),(w*.55,0),(-w*.55,0)])],rgb(b),cv2.LINE_AA); cv2.polylines(I,[pts],True,(28,24,22),2,cv2.LINE_AA); cv2.line(I,f(-w*.55,0),f(w*.55,0),(28,24,22),2,cv2.LINE_AA)
for r in(J['roads'][0],J['roads'][1],J['roads'][2]): # the rails
    p_=[q for q in r if q[1]<-36]; cv2.polylines(I,[np.array([P(*q) for q in p_])],False,rgb('4a3428'),3,cv2.LINE_AA)
for q in J['houses']: house(*q[:5],red=False)
for x,z in J['cross']: cv2.circle(I,P(x,z),12,rgb('8a6a44'),-1,cv2.LINE_AA)
for x,z,yw,W,A in J['falls']: cv2.line(I,P(x-W,z),P(x+W,z),rgb('e8f6f8'),11,cv2.LINE_AA)
for r_ in(38,46,55,63,72): cv2.ellipse(I,P(G,-298),(int(r_*S),int(r_*S/1.05)),0,-20,200,rgb('7a3e2a'),2,cv2.LINE_AA)
for x,z in J['heads']: p=P(x,z); [cv2.line(I,(p[0]+a*11,p[1]+13),(p[0]+a*3,p[1]-15),rgb('2e2018'),4,cv2.LINE_AA) for a in(1,-1)]; cv2.circle(I,(p[0],p[1]-17),6,rgb('2e2018'),2,cv2.LINE_AA)
for x,z,a_ in J['spots']+J['looks']: p=P(x,z); cv2.circle(I,p,12,rgb('3a2c1c'),-1,cv2.LINE_AA); cv2.circle(I,p,9,rgb('d8b060'),-1,cv2.LINE_AA)
yy,xx=np.mgrid[0:Hh,0:Ww]; ed=np.minimum.reduce([xx,yy,Ww-xx,Hh-yy]).astype('f4')+n2*16+n3*4; k=np.clip(ed/70,0,1)[...,None]; I=(I*k+np.array([16,20,23])*(1-k)).astype(np.uint8); cv2.imwrite('/home/claude/daily-tasks/exiled-realms-godot/ui/land_k.png',I); cv2.imwrite('/tmp/s/lc.jpg',cv2.resize(I,None,fx=.42,fy=.42,interpolation=cv2.INTER_AREA))
