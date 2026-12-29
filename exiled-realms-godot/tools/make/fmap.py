"""The painted map of the Frost Peaks, from the same data as the land itself."""
import json,numpy as np,cv2,math
O='/home/claude/fraw/'; J=json.load(open(O+'frost.json')); G=-12000
X0,X1,Z0,Z1=-345,345,-476,220; S=3.0
h=np.fromfile(O+'heights.bin',np.float32).reshape(768,768); L=np.fromfile(O+'layers.bin',np.uint8).reshape(768,768,4)/255.
c=lambda a:cv2.resize(a[Z0+512:Z1+512,X0+384:X1+384].astype(np.float32).copy(),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
H=c(h);C3=np.clip(c(L[...,2]),0,1);Hh,Ww=H.shape; rng=np.random.default_rng(4)
def noise(n): return cv2.resize(rng.normal(size=(n,n)).astype('f4'),(Ww,Hh),interpolation=cv2.INTER_CUBIC)
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); mix=lambda a,b,k:a*(1-k[...,None])+b*k[...,None]
n1,n2,n3=noise(14),noise(60),noise(300)
im=mix(hx('dfe6ec')[None,None],hx('c4d0da'),np.clip(.5+n1*.5,0,1)); im=mix(im,hx('eef2f5'),np.clip(n2*.4,0,.5)); im*=(1+n3*.045)[...,None]
P=lambda x,z:(int((x-G-X0)*S),int((z-Z0)*S))
pk=np.zeros((Hh,Ww),np.float32)
for t in J['trees']:
    if 1: cv2.circle(pk,P(t[1],t[3]),17,1.,-1)
im=mix(im,hx('8d99a6'),cv2.GaussianBlur(pk,(0,0),9)*.55)
gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),4.8)); sl=np.hypot(gx,gy)*S; im=mix(im,hx('7a8694'),np.clip((sl-.55)*2.2,0,.9)); im=mix(im,hx('9aa6b2'),np.clip((H-26)/26,0,.8))
lt=np.ones_like(H)
for s,k in((1.2,.30),(4,.34),(12,.36)): gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),s*S/2)); lt+=np.clip((gx+gy)*S*k,-.38,.38)
im*=np.clip(lt,.42,1.5)[...,None]
q=np.floor(H/4); e=((q!=np.roll(q,1,0))|(q!=np.roll(q,1,1)))&(H>.8); im*=(1-.2*cv2.GaussianBlur(e.astype('f4'),(0,0),.7))[...,None]
R=np.zeros((Hh,Ww),np.float32)
for r in J['roads']: cv2.polylines(R,[np.array([P(*p) for p in r])],False,1.,10,cv2.LINE_AA)
ed=cv2.GaussianBlur(R,(0,0),2.5); im=mix(im,hx('5a5048'),np.clip(ed*1.6,0,1)*.6); R=np.clip(R+n3*.05*(R>0),0,1); im=mix(im,hx('a8957c'),np.clip(R*1.2-.1,0,1)*.93); im=mix(im,hx('a9a49a'),np.clip(C3-.15,0,1)*.6)
wet=np.clip((-.50-H)*6,0,1); dp=np.clip((-.6-H)/3.,0,1); im=mix(im,mix(hx('6a9ab0')[None,None],hx('2a5068'),dp),wet); d=np.where(H<-.52,cv2.distanceTransform((H<-.52).astype(np.uint8),cv2.DIST_L2,5),0)
for k,a in((5,.34),(12,.18),(20,.10)): im=mix(im,hx('dcecf4'),np.exp(-((d-k)/1.1)**2)*a*(d>0))
im=mix(im,hx('8a9a50'),np.exp(-((H+.46)/.07)**2)*.75); im=np.clip(im,0,255).astype(np.uint8); I=im
def shade(p,r): o=I.copy(); cv2.ellipse(o,(p[0]+5,p[1]+5),(int(r*1.1),int(r*.6)),0,0,360,(40,46,40),-1,cv2.LINE_AA); cv2.addWeighted(o,.35,I,.65,0,I)
rgb=lambda s:tuple(int(v) for v in hx(s))
for t in sorted(J['trees'],key=lambda t:t[3]):
    p=P(t[1],t[3])
    if not(12<p[0]<Ww-12 and 12<p[1]<Hh-12): continue
    r=int(9*t[5])
    if t[0]<2:
        r=int((13 if t[0]==0 else 8)*t[5]); cv2.circle(I,(p[0]+4,p[1]+4),r,rgb('9aa8b4'),-1,cv2.LINE_AA); cv2.circle(I,p,r,rgb('3c5650' if t[0]==0 else '4c6a60'),-1,cv2.LINE_AA); cv2.circle(I,(p[0]-r//4,p[1]-r//4),max(2,r//2),rgb('e4ecf0'),-1,cv2.LINE_AA)
    else: cv2.circle(I,p,3,rgb('3a3428'),-1,cv2.LINE_AA)
def house(x,z,yw,w,d,red=False):
    k,s=math.cos(yw),math.sin(yw); f=lambda a,b:P(x+a*k+b*s,z-a*s+b*k); w/=2;d/=2; Q=lambda l:np.array([f(*q) for q in l]); pts=Q([(-w,-d),(w,-d),(w,d),(-w,d)]); cv2.fillPoly(I,[pts+7],rgb('4a4438'),cv2.LINE_AA); a,b=('a8483c','c7604e') if red else ('d8e0e8','f2f6f8')
    cv2.fillPoly(I,[pts],rgb(a),cv2.LINE_AA); cv2.fillPoly(I,[Q([(-w,-d),(w,-d),(w*.55,0),(-w*.55,0)])],rgb(b),cv2.LINE_AA); cv2.polylines(I,[pts],True,(28,24,22),2,cv2.LINE_AA); cv2.line(I,f(-w*.55,0),f(w*.55,0),(28,24,22),2,cv2.LINE_AA)
for q in J['houses']: house(q[0],q[1],q[2],q[3]+2,q[4]+3)
for x,z,r_ in J['tarns']: q=P(x,z); cv2.circle(I,q,int(r_*S),rgb('9ac4d8'),-1,cv2.LINE_AA); cv2.circle(I,q,int(r_*S),rgb('eef6fa'),4,cv2.LINE_AA); [cv2.line(I,(q[0]-int(r_*S*.6)+k*14,q[1]-20),(q[0]-int(r_*S*.6)+k*14+30,q[1]+24),rgb('c4e0ec'),2,cv2.LINE_AA) for k in range(int(r_*S*1.2/14))]
house(J['tarns'][0][0]+6,J['tarns'][0][1]-4,.55,6,20,True)
for k,(x,z,a_) in enumerate(J['wards']): q=P(x,z); [cv2.circle(I,q,7+7*i,rgb('2a86b8'),3,cv2.LINE_AA) for i in range(k+1)]
for x,z,a_ in J['looks']: house(x,z,a_,7,7)
p=P(G,-300); cv2.circle(I,p,92,rgb('4a5868'),-1,cv2.LINE_AA); cv2.circle(I,p,64,rgb('a8c4d4'),-1,cv2.LINE_AA)
for k in range(14): a_=k/14*6.283+.22; q0=(int(p[0]+math.sin(a_)*92),int(p[1]+math.cos(a_)*92)); q1=(int(p[0]+math.sin(a_)*62),int(p[1]+math.cos(a_)*62)); cv2.line(I,q0,q1,rgb('eef4f8'),9,cv2.LINE_AA)
cv2.rectangle(I,(p[0]-18,p[1]+50),(p[0]+18,p[1]+100),rgb('c8d8e2'),-1)
yy,xx=np.mgrid[0:Hh,0:Ww]; ed=np.minimum.reduce([xx,yy,Ww-xx,Hh-yy]).astype('f4')+n2*16+n3*4; k=np.clip(ed/70,0,1)[...,None]; I=(I*k+np.array([16,20,23])*(1-k)).astype(np.uint8); cv2.imwrite('/home/claude/daily-tasks/exiled-realms-godot/ui/land_f.png',I); cv2.imwrite('/tmp/s/lf.jpg',cv2.resize(I,None,fx=.42,fy=.42,interpolation=cv2.INTER_AREA))
