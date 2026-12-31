"""The painted map of the Azure Archipelago, from the same data as the land itself."""
import json,numpy as np,cv2,math
O='/home/claude/iraw/'; J=json.load(open(O+'atoll.json')); G=-24000
X0,X1,Z0,Z1=-345,345,-476,220; S=3.0
h=np.fromfile(O+'heights.bin',np.float32).reshape(768,768); L=np.fromfile(O+'layers.bin',np.uint8).reshape(768,768,4)/255.
c=lambda a:cv2.resize(a[Z0+512:Z1+512,X0+384:X1+384].astype(np.float32).copy(),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
H=c(h);C3=np.clip(c(L[...,2]),0,1);Hh,Ww=H.shape; rng=np.random.default_rng(12)
def noise(n): return cv2.resize(rng.normal(size=(n,n)).astype('f4'),(Ww,Hh),interpolation=cv2.INTER_CUBIC)
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); mix=lambda a,b,k:a*(1-k[...,None])+b*k[...,None]
n1,n2,n3=noise(14),noise(60),noise(300)
im=mix(hx('e0d2a8')[None,None],hx('cdbb8c'),np.clip(.5+n1*.5,0,1)); im=mix(im,hx('a8b878'),np.clip(n2*.4,0,.5)); im*=(1+n3*.045)[...,None]
P=lambda x,z:(int((x-G-X0)*S),int((z-Z0)*S))
pk=np.zeros((Hh,Ww),np.float32)
for t in J['trees']:
    if 0: cv2.circle(pk,P(t[1],t[3]),17,1.,-1)
im=mix(im,hx('d9a5b0'),cv2.GaussianBlur(pk,(0,0),9)*.55)
gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),4.8)); sl=np.hypot(gx,gy)*S; im=mix(im,hx('a89a80'),np.clip((sl-.55)*2.2,0,.9)); im=mix(im,hx('6a7a5a'),np.clip((H-9)/20,0,.8))
lt=np.ones_like(H)
for s,k in((1.2,.30),(4,.34),(12,.36)): gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),s*S/2)); lt+=np.clip((gx+gy)*S*k,-.38,.38)
im*=np.clip(lt,.42,1.5)[...,None]
q=np.floor(H/4); e=((q!=np.roll(q,1,0))|(q!=np.roll(q,1,1)))&(H>.8); im*=(1-.2*cv2.GaussianBlur(e.astype('f4'),(0,0),.7))[...,None]
R=np.zeros((Hh,Ww),np.float32)
for r in J['roads']: cv2.polylines(R,[np.array([P(*p) for p in r])],False,1.,10,cv2.LINE_AA)
ed=cv2.GaussianBlur(R,(0,0),2.5); im=mix(im,hx('8a7a5a'),np.clip(ed*1.6,0,1)*.6); R=np.clip(R+n3*.05*(R>0),0,1); im=mix(im,hx('f6ecd2'),np.clip(R*1.2-.1,0,1)*.93); im=mix(im,hx('a9a49a'),np.clip(C3-.15,0,1)*.6)
wet=np.clip((-.50-H)*6,0,1); dp=np.clip((-1.0-H)/3.4,0,1); im=mix(im,mix(hx('86d8cc')[None,None],hx('2a7a9c'),dp),wet*.88); d=np.where(H<-.52,cv2.distanceTransform((H<-.52).astype(np.uint8),cv2.DIST_L2,5),0)
for k,a in((5,.34),(12,.18),(20,.10)): im=mix(im,hx('c8e4f4'),np.exp(-((d-k)/1.1)**2)*a*(d>0))
im=mix(im,hx('5a6a5a'),np.exp(-((H+.46)/.07)**2)*.75); im=np.clip(im,0,255).astype(np.uint8); I=im
def shade(p,r): o=I.copy(); cv2.ellipse(o,(p[0]+5,p[1]+5),(int(r*1.1),int(r*.6)),0,0,360,(40,46,40),-1,cv2.LINE_AA); cv2.addWeighted(o,.35,I,.65,0,I)
rgb=lambda s:tuple(int(v) for v in hx(s))
for t in sorted(J['trees'],key=lambda t:t[3]):
    p=P(t[1],t[3])
    if not(12<p[0]<Ww-12 and 12<p[1]<Hh-12): continue
    r=int([8,7,3][t[0]]*t[5]); c_=rgb(['3f8a4a','5aa050','8aa868'][t[0]]); cv2.circle(I,(p[0]+3,p[1]+3),r,rgb('2a5a3a'),-1,cv2.LINE_AA); cv2.circle(I,p,r,c_,-1,cv2.LINE_AA); cv2.circle(I,(p[0]-r//4,p[1]-r//4),max(2,r//2),tuple(min(255,int(v*1.22)) for v in c_),-1,cv2.LINE_AA)
def house(x,z,yw,w,d,red=False):
    k,s=math.cos(yw),math.sin(yw); f=lambda a,b:P(x+a*k+b*s,z-a*s+b*k); w/=2;d/=2; Q=lambda l:np.array([f(*q) for q in l]); pts=Q([(-w,-d),(w,-d),(w,d),(-w,d)]); cv2.fillPoly(I,[pts+7],rgb('4a4438'),cv2.LINE_AA); a,b=('2a64a0','4488c4')
    cv2.fillPoly(I,[pts],rgb(a),cv2.LINE_AA); cv2.fillPoly(I,[Q([(-w,-d),(w,-d),(w*.55,0),(-w*.55,0)])],rgb(b),cv2.LINE_AA); cv2.polylines(I,[pts],True,(28,24,22),2,cv2.LINE_AA); cv2.line(I,f(-w*.55,0),f(w*.55,0),(28,24,22),2,cv2.LINE_AA)
for a,b,c_,d_ in J['piers']: cv2.line(I,P(a,b),P(c_,d_),rgb('8a6a44'),9,cv2.LINE_AA)
for q in J['houses']: house(*q[:5],red=False)
for x,z,a_,w in J['arches']: cv2.line(I,P(x-math.cos(a_)*w/2,z+math.sin(a_)*w/2),P(x+math.cos(a_)*w/2,z-math.sin(a_)*w/2),rgb('b0a080'),9,cv2.LINE_AA)
for x,z,a_ in J['skiffs']: cv2.ellipse(I,P(x,z),(9,4),math.degrees(-a_)+90,0,360,rgb('6a4a30'),-1,cv2.LINE_AA)
cv2.circle(I,P(G,-298),int(39*S),rgb('c8bfa4'),10,cv2.LINE_AA); cv2.circle(I,P(G,-329),24,rgb('4a9a80'),-1,cv2.LINE_AA); cv2.circle(I,P(G,-329),24,rgb('2a4a40'),3,cv2.LINE_AA)
p=P(G-156,-150); cv2.ellipse(I,p,(50,16),38,0,360,rgb('5a3a24'),-1,cv2.LINE_AA); [cv2.line(I,(p[0]+k*22-8,p[1]+k*17-26),(p[0]+k*22+8,p[1]+k*17+26),rgb('e8dcc0'),5,cv2.LINE_AA) for k in(-1,1)]
p=P(G-163,66); cv2.circle(I,p,15,rgb('f4f0e4'),-1,cv2.LINE_AA); cv2.circle(I,p,15,rgb('2a64a0'),4,cv2.LINE_AA); cv2.circle(I,p,6,rgb('ffc860'),-1,cv2.LINE_AA)
for x,z,a_ in J['spots']+J['looks']: p=P(x,z); cv2.circle(I,p,12,rgb('3a2c1c'),-1,cv2.LINE_AA); cv2.circle(I,p,9,rgb('d8b060'),-1,cv2.LINE_AA)
yy,xx=np.mgrid[0:Hh,0:Ww]; ed=np.minimum.reduce([xx,yy,Ww-xx,Hh-yy]).astype('f4')+n2*16+n3*4; k=np.clip(ed/70,0,1)[...,None]; I=(I*k+np.array([16,20,23])*(1-k)).astype(np.uint8); cv2.imwrite('/home/claude/daily-tasks/exiled-realms-godot/ui/land_i.png',I); cv2.imwrite('/tmp/s/lc.jpg',cv2.resize(I,None,fx=.42,fy=.42,interpolation=cv2.INTER_AREA))
