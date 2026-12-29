"""The painted map of the Cursed Wasteland, from the same data as the land itself."""
import json,numpy as np,cv2,math
O='/home/claude/araw/'; J=json.load(open(O+'waste.json')); G=-14000
X0,X1,Z0,Z1=-345,345,-476,220; S=3.0
h=np.fromfile(O+'heights.bin',np.float32).reshape(768,768); L=np.fromfile(O+'layers.bin',np.uint8).reshape(768,768,4)/255.
c=lambda a:cv2.resize(a[Z0+512:Z1+512,X0+384:X1+384].astype(np.float32).copy(),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC)
H=c(h);C3=np.clip(c(L[...,2]),0,1);Hh,Ww=H.shape; rng=np.random.default_rng(4)
def noise(n): return cv2.resize(rng.normal(size=(n,n)).astype('f4'),(Ww,Hh),interpolation=cv2.INTER_CUBIC)
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); mix=lambda a,b,k:a*(1-k[...,None])+b*k[...,None]
n1,n2,n3=noise(14),noise(60),noise(300)
im=mix(hx('8a8078')[None,None],hx('6e6660'),np.clip(.5+n1*.5,0,1)); im=mix(im,hx('9a8f84'),np.clip(n2*.4,0,.5)); im*=(1+n3*.045)[...,None]
P=lambda x,z:(int((x-G-X0)*S),int((z-Z0)*S))
pk=np.zeros((Hh,Ww),np.float32)
for t in J['trees']:
    if 1: cv2.circle(pk,P(t[1],t[3]),17,1.,-1)
im=mix(im,hx('54484a'),cv2.GaussianBlur(pk,(0,0),9)*.55)
gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),4.8)); sl=np.hypot(gx,gy)*S; im=mix(im,hx('4c4642'),np.clip((sl-.55)*2.2,0,.9)); im=mix(im,hx('6a625c'),np.clip((H-26)/26,0,.8))
lt=np.ones_like(H)
for s,k in((1.2,.30),(4,.34),(12,.36)): gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),s*S/2)); lt+=np.clip((gx+gy)*S*k,-.38,.38)
im*=np.clip(lt,.42,1.5)[...,None]
q=np.floor(H/4); e=((q!=np.roll(q,1,0))|(q!=np.roll(q,1,1)))&(H>.8); im*=(1-.2*cv2.GaussianBlur(e.astype('f4'),(0,0),.7))[...,None]
R=np.zeros((Hh,Ww),np.float32)
for r in J['roads']: cv2.polylines(R,[np.array([P(*p) for p in r])],False,1.,10,cv2.LINE_AA)
ed=cv2.GaussianBlur(R,(0,0),2.5); im=mix(im,hx('5a5048'),np.clip(ed*1.6,0,1)*.6); R=np.clip(R+n3*.05*(R>0),0,1); im=mix(im,hx('b09a7c'),np.clip(R*1.2-.1,0,1)*.93); im=mix(im,hx('a9a49a'),np.clip(C3-.15,0,1)*.6)
wet=np.clip((-.50-H)*6,0,1); dp=np.clip((-.6-H)/3.,0,1); im=mix(im,mix(hx('4a5a62')[None,None],hx('1e2a34'),dp),wet); d=np.where(H<-.52,cv2.distanceTransform((H<-.52).astype(np.uint8),cv2.DIST_L2,5),0)
for k,a in((5,.34),(12,.18),(20,.10)): im=mix(im,hx('dcecf4'),np.exp(-((d-k)/1.1)**2)*a*(d>0))
im=mix(im,hx('7a5a44'),np.exp(-((H+.46)/.07)**2)*.75); im=np.clip(im,0,255).astype(np.uint8); I=im
def shade(p,r): o=I.copy(); cv2.ellipse(o,(p[0]+5,p[1]+5),(int(r*1.1),int(r*.6)),0,0,360,(40,46,40),-1,cv2.LINE_AA); cv2.addWeighted(o,.35,I,.65,0,I)
rgb=lambda s:tuple(int(v) for v in hx(s))
for t in sorted(J['trees'],key=lambda t:t[3]):
    p=P(t[1],t[3])
    if not(12<p[0]<Ww-12 and 12<p[1]<Hh-12): continue
    r=int((11 if t[0]==0 else 7)*t[5])
    for k in range(6): a_=k*1.05+t[1]; cv2.line(I,p,(int(p[0]+math.cos(a_)*r),int(p[1]+math.sin(a_)*r)),rgb('2e2624'),2,cv2.LINE_AA)
    if t[0]==0: [cv2.circle(I,(int(p[0]+math.cos(k*2.1+t[3])*r*.7),int(p[1]+math.sin(k*2.1+t[3])*r*.7)),3,rgb('7a2c24'),-1,cv2.LINE_AA) for k in range(4)]
def house(x,z,yw,w,d,red=False):
    k,s=math.cos(yw),math.sin(yw); f=lambda a,b:P(x+a*k+b*s,z-a*s+b*k); w/=2;d/=2; Q=lambda l:np.array([f(*q) for q in l]); pts=Q([(-w,-d),(w,-d),(w,d),(-w,d)]); cv2.fillPoly(I,[pts+7],rgb('4a4438'),cv2.LINE_AA); a,b=('a8483c','c7604e') if red else ('4a4644','6a6460')
    cv2.fillPoly(I,[pts],rgb(a),cv2.LINE_AA); cv2.fillPoly(I,[Q([(-w,-d),(w,-d),(w*.55,0),(-w*.55,0)])],rgb(b),cv2.LINE_AA); cv2.polylines(I,[pts],True,(28,24,22),2,cv2.LINE_AA); cv2.line(I,f(-w*.55,0),f(w*.55,0),(28,24,22),2,cv2.LINE_AA)
for q in J['houses']: house(q[0],q[1],q[2],q[3]+2,q[4]+3)
def ruin(x,z,w,d):
    k=np.array([P(x-w,z-d),P(x+w,z-d),P(x+w,z+d),P(x-w,z+d)]); cv2.fillPoly(I,[k],rgb('8a847c'),cv2.LINE_AA); [cv2.line(I,tuple(k[i]),tuple(k[(i+1)%4]),rgb('2c2826'),7 if i!=1 else 2,cv2.LINE_AA) for i in range(4)]; [cv2.circle(I,(int(k[0][0]+(k[1][0]-k[0][0])*t),y),4,rgb('2c2826'),-1,cv2.LINE_AA) for t in(.2,.4,.6,.8) for y in(k[0][1]+14,k[2][1]-14)]
ruin(*J['archive'],19,9); ruin(*J['abbey'],17,8)
for x,z,r_ in J['towers']: q=P(x,z); cv2.circle(I,(q[0]+5,q[1]+5),17,rgb('2c2826'),-1,cv2.LINE_AA); cv2.circle(I,q,16,rgb('6a625c'),-1,cv2.LINE_AA); cv2.circle(I,q,8,rgb('a83a5a'),-1,cv2.LINE_AA)
for x,z,a_ in J['seals']: cv2.circle(I,P(x,z),7,rgb('e0b060'),-1,cv2.LINE_AA); cv2.circle(I,P(x,z),7,rgb('2c2826'),2,cv2.LINE_AA)
for x,z,s_ in J['open']: q=P(x,z); cv2.rectangle(I,(q[0]-5,q[1]-8),(q[0]+5,q[1]+8),rgb('ffc070'),-1); cv2.rectangle(I,(q[0]-5,q[1]-8),(q[0]+5,q[1]+8),rgb('2c2826'),2)
q=P(*J['field']); [cv2.circle(I,(int(q[0]+math.cos(k*2.4)*(16+k)),int(q[1]+math.sin(k*2.4)*(16+k))),2,rgb('3a2c26'),-1,cv2.LINE_AA) for k in range(40)]; cv2.rectangle(I,(q[0]-5,q[1]-8),(q[0]+5,q[1]+8),rgb('ffc070'),-1)
for x,z,a_ in J['looks']: ruin(x,z,3,3)
p=P(G,-300); cv2.circle(I,p,150,rgb('1c1a1e'),-1,cv2.LINE_AA); I[:]=np.where(cv2.circle(np.zeros((Hh,Ww,1),np.uint8),p,172,1,-1)>0,(I*.55+cv2.GaussianBlur(I,(0,0),24)*.45).astype(np.uint8),I); cv2.circle(I,p,80,rgb('8a847e'),-1,cv2.LINE_AA); cv2.circle(I,p,80,rgb('2c2826'),5,cv2.LINE_AA); cv2.circle(I,p,44,rgb('6e6862'),3,cv2.LINE_AA); cv2.rectangle(I,(p[0]-16,p[1]+72),(p[0]+16,p[1]+150),rgb('8a847e'),-1); cv2.circle(I,(p[0],p[1]-66),17,rgb('e0a050'),6,cv2.LINE_AA)
[cv2.circle(I,(int(p[0]+math.cos(k*2.4)*(100+k*3)),int(p[1]+math.sin(k*2.4)*(100+k*3))),5+k%6,rgb('5a544e'),-1,cv2.LINE_AA) for k in range(22) if math.sin(k*2.4)<.8]
yy,xx=np.mgrid[0:Hh,0:Ww]; ed=np.minimum.reduce([xx,yy,Ww-xx,Hh-yy]).astype('f4')+n2*16+n3*4; k=np.clip(ed/70,0,1)[...,None]; I=(I*k+np.array([18,16,16])*(1-k)).astype(np.uint8); cv2.imwrite('/home/claude/daily-tasks/exiled-realms-godot/ui/land_a.png',I); cv2.imwrite('/tmp/s/la.jpg',cv2.resize(I,None,fx=.42,fy=.42,interpolation=cv2.INTER_AREA))
