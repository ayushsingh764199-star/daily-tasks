"""The painted map of the Frozen Sea, from the same data as the land itself."""
import json,numpy as np,cv2,math
O='/home/claude/yraw/'; J=json.load(open(O+'seaice.json')); G=-28000
X0,X1,Z0,Z1=-345,345,-476,220; S=3.0
h=np.fromfile(O+'heights.bin',np.float32).reshape(768,768); L=np.fromfile(O+'layers.bin',np.uint8).reshape(768,768,4)/255.
c=lambda a:cv2.resize(a[Z0+512:Z1+512,X0+384:X1+384].astype(np.float32).copy(),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
H=c(h);C3=np.clip(c(L[...,2]),0,1);Hh,Ww=H.shape; rng=np.random.default_rng(14)
def noise(n): return cv2.resize(rng.normal(size=(n,n)).astype('f4'),(Ww,Hh),interpolation=cv2.INTER_CUBIC)
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); mix=lambda a,b,k:a*(1-k[...,None])+b*k[...,None]
n1,n2,n3=noise(14),noise(60),noise(300)
T_=np.fromfile(O+'tint.bin',np.uint8).reshape(768,768,4)/255.; SH=np.clip(c(L[...,1]+0*L[...,0]),0,1); Tb=np.stack([c(T_[...,k]) for k in(2,1,0)],2); im=Tb*np.array([232,226,214],np.float32)*(1+n3*.03)[...,None]; im=mix(im,hx('dfe8ee'),np.clip(n2*.3,0,.4))
P=lambda x,z:(int((x-G-X0)*S),int((z-Z0)*S))
pk=np.zeros((Hh,Ww),np.float32)
for t in J['trees']:
    if 0: cv2.circle(pk,P(t[1],t[3]),17,1.,-1)
im=mix(im,hx('d9a5b0'),cv2.GaussianBlur(pk,(0,0),9)*.55)
gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),4.8)); sl=np.hypot(gx,gy)*S; im=mix(im,hx('7a8894'),np.clip((sl-.55)*2.2,0,.9)); im=mix(im,hx('5a6670'),np.clip((H-26)/26,0,.8))
lt=np.ones_like(H)
for s,k in((1.2,.30),(4,.34),(12,.36)): gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),s*S/2)); lt+=np.clip((gx+gy)*S*k,-.38,.38)
im*=np.clip(lt,.42,1.5)[...,None]
q=np.floor(H/4); e=((q!=np.roll(q,1,0))|(q!=np.roll(q,1,1)))&(H>.8); im*=(1-.2*cv2.GaussianBlur(e.astype('f4'),(0,0),.7))[...,None]
R=np.zeros((Hh,Ww),np.float32)
for r in J['roads']: cv2.polylines(R,[np.array([P(*p) for p in r])],False,1.,10,cv2.LINE_AA)
ed=cv2.GaussianBlur(R,(0,0),2.5); im=mix(im,hx('5a7688'),np.clip(ed*1.6,0,1)*.6); R=np.clip(R+n3*.05*(R>0),0,1); im=mix(im,hx('f4f8fa'),np.clip(R*1.2-.1,0,1)*.93); im=mix(im,hx('a9a49a'),np.clip(C3-.15,0,1)*.6)
wet=np.clip((-.50-H)*6,0,1); dp=np.clip((-.6-H)/3.,0,1); im=mix(im,mix(hx('2a5a72')[None,None],hx('0c2a40'),dp),wet); d=np.where(H<-.52,cv2.distanceTransform((H<-.52).astype(np.uint8),cv2.DIST_L2,5),0)
for k,a in((5,.34),(12,.18),(20,.10)): im=mix(im,hx('c8e4f4'),np.exp(-((d-k)/1.1)**2)*a*(d>0))
im=mix(im,hx('20445a'),np.exp(-((H+.46)/.07)**2)*.75); im=np.clip(im,0,255).astype(np.uint8); I=im
def shade(p,r): o=I.copy(); cv2.ellipse(o,(p[0]+5,p[1]+5),(int(r*1.1),int(r*.6)),0,0,360,(40,46,40),-1,cv2.LINE_AA); cv2.addWeighted(o,.35,I,.65,0,I)
rgb=lambda s:tuple(int(v) for v in hx(s))
for t in sorted(J['trees'],key=lambda t:t[3]):
    p=P(t[1],t[3])
    if not(12<p[0]<Ww-12 and 12<p[1]<Hh-12): continue
    r=int([9,9,3][t[0]]*t[5]); c_=rgb(['5a7a70','6a8a80','7a7a78'][t[0]]); cv2.circle(I,(p[0]+3,p[1]+3),r,rgb('7a8e9c'),-1,cv2.LINE_AA); cv2.circle(I,p,r,c_,-1,cv2.LINE_AA); cv2.circle(I,(p[0]-r//4,p[1]-r//4),max(2,r//2),tuple(min(255,int(v*1.22)) for v in c_),-1,cv2.LINE_AA)
def house(x,z,yw,w,d,red=False):
    k,s=math.cos(yw),math.sin(yw); f=lambda a,b:P(x+a*k+b*s,z-a*s+b*k); w/=2;d/=2; Q=lambda l:np.array([f(*q) for q in l]); pts=Q([(-w,-d),(w,-d),(w,d),(-w,d)]); cv2.fillPoly(I,[pts+7],rgb('5a7080'),cv2.LINE_AA); a,b=('5a6874','e8f0f6')
    cv2.fillPoly(I,[pts],rgb(a),cv2.LINE_AA); cv2.fillPoly(I,[Q([(-w,-d),(w,-d),(w*.55,0),(-w*.55,0)])],rgb(b),cv2.LINE_AA); cv2.polylines(I,[pts],True,(28,24,22),2,cv2.LINE_AA); cv2.line(I,f(-w*.55,0),f(w*.55,0),(28,24,22),2,cv2.LINE_AA)
for q in J['houses']:
    x,z,yw,w,d=q[:5]
    house(*q[:5],red=False)
for k in range(6): r=17+9.5*k; [cv2.ellipse(I,P(G,-318),(int(r*S),int(r*S)),0,a0,a1,rgb('8ae0ff'),4,cv2.LINE_AA) for a0,a1 in((112,430),)]
p=P(*J['rock']); cv2.circle(I,(p[0]+5,p[1]+5),26,rgb('4a5a66'),-1,cv2.LINE_AA); cv2.circle(I,p,25,rgb('5a626c'),-1,cv2.LINE_AA); cv2.circle(I,(p[0]-6,p[1]-7),13,rgb('eef4f8'),-1,cv2.LINE_AA)
for x,z,w in J['bergs']: p=P(x,z); q_=np.array([[p[0]+int(math.cos(a)*w*S*1.1),p[1]+int(math.sin(a)*w*S*.9)] for a in np.linspace(0,6.283,8)[:-1]]); cv2.fillPoly(I,[q_+5],rgb('5a7a8c'),cv2.LINE_AA); cv2.fillPoly(I,[q_],rgb('c8ecfa'),cv2.LINE_AA); cv2.polylines(I,[q_],True,rgb('5a94b0'),2,cv2.LINE_AA)
p=P(*J['spots'][1][:2]); cv2.ellipse(I,p,(62,17),-45,0,360,rgb('4a3626'),-1,cv2.LINE_AA); cv2.ellipse(I,p,(56,12),-45,0,360,rgb('8a6a48'),-1,cv2.LINE_AA)
for x,z,a_ in J['spots']+J['looks']: p=P(x,z); cv2.circle(I,p,12,rgb('3a2c1c'),-1,cv2.LINE_AA); cv2.circle(I,p,9,rgb('d8b060'),-1,cv2.LINE_AA)
yy,xx=np.mgrid[0:Hh,0:Ww]; ed=np.minimum.reduce([xx,yy,Ww-xx,Hh-yy]).astype('f4')+n2*16+n3*4; k=np.clip(ed/70,0,1)[...,None]; I=(I*k+np.array([16,20,23])*(1-k)).astype(np.uint8); cv2.imwrite('/home/claude/daily-tasks/exiled-realms-godot/ui/land_y.png',I); cv2.imwrite('/tmp/s/lc.jpg',cv2.resize(I,None,fx=.42,fy=.42,interpolation=cv2.INTER_AREA))
