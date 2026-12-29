"""The painted map of Sovereign's Exile: islands on a sea of cloud, from the same data as the land itself."""
import json,numpy as np,cv2,math
O='/home/claude/xraw/'; J=json.load(open(O+'exile.json')); G=-16000
X0,X1,Z0,Z1=-345,345,-476,220; S=3.0
h=np.fromfile(O+'heights.bin',np.float32).reshape(768,768); H=cv2.resize(h[Z0+512:Z1+512,X0+384:X1+384].copy(),None,fx=S,fy=S,interpolation=cv2.INTER_CUBIC); Hh,Ww=H.shape; rng=np.random.default_rng(4)
def noise(n): return cv2.resize(rng.normal(size=(n,n)).astype('f4'),(Ww,Hh),interpolation=cv2.INTER_CUBIC)
hx=lambda s:np.array([int(s[i:i+2],16) for i in(4,2,0)],np.float32); mix=lambda a,b,k:a*(1-k[...,None])+b*k[...,None]; rgb=lambda s:tuple(int(v) for v in hx(s))
P=lambda x,z:(int((x-G-X0)*S),int((z-Z0)*S)); n1,n2,n3=noise(9),noise(26),noise(300)
im=mix(hx('2a2c36')[None,None],hx('5a5a66'),np.clip(.5+n1*.35+n2*.25,0,1)); im=mix(im,hx('8a8078'),np.clip(n2*.5-.25,0,.4))
for k in range(150): # curls of cloud, as an old map draws the sea
    x,y=rng.integers(0,Ww),rng.integers(0,Hh); r=int(rng.integers(10,26)); H[y,x]<-6 and [cv2.ellipse(im,(int(x+j*r*1.3),int(y)),(r,r//2),0,180,360,rgb('9a96a0'),2,cv2.LINE_AA) for j in range(3)]
g=lambda s:cv2.GaussianBlur((H>1.5).astype('f4'),(0,0),s); im=mix(im,hx('14141a'),np.clip(g(16)*1.5,0,.75)); on=np.clip((H-.5)*1.2,0,1)
ld=mix(hx('8c8478')[None,None],hx('a49a8a'),np.clip(.5+n2*.4,0,1))*(1+n3*.04)[...,None]; gy,gx=np.gradient(cv2.GaussianBlur(H,(0,0),4)); ld=ld*np.clip(1+(gx+gy)*.7,.5,1.35)[...,None]; im=mix(im,ld,on); e=cv2.GaussianBlur(((H>1.2)&(H<2.6)).astype('f4'),(0,0),1.2); im=mix(im,hx('2c2622'),np.clip(e,0,.9))
I=np.clip(im,0,255).astype(np.uint8)
for a,b,c,d,w in J['ways']: cv2.line(I,P(a,b),P(c,d),rgb('2c2622'),int(w*2*S)+6,cv2.LINE_AA); cv2.line(I,P(a,b),P(c,d),rgb('b8a88e'),int(w*2*S),cv2.LINE_AA)
HU=['ff7a3a','9a5aff','ffa03a','8f7cff','8fd2ff','b6d94a','e0385c','ffd67a']
def round_(x,z,r,c='c0b49c'): q=P(x,z); cv2.circle(I,q,int(r*S)+3,rgb('2c2622'),-1,cv2.LINE_AA); cv2.circle(I,q,int(r*S),rgb(c),-1,cv2.LINE_AA); cv2.circle(I,q,int(r*S*.7),rgb('8a7e6a'),2,cv2.LINE_AA)
for k,(x,z,_) in enumerate(J['pads']): round_(x,z,7); cv2.circle(I,P(x,z),9,rgb(HU[k]),-1,cv2.LINE_AA); cv2.circle(I,P(x,z),9,rgb('2c2622'),2,cv2.LINE_AA)
for z in(-74,-118,-162,-206): round_(G,z,8)
round_(G,58,8); [cv2.circle(I,P(x,z),5,rgb(HU[k]),-1,cv2.LINE_AA) for k,(x,z,_) in enumerate(J['ring'])]; round_(G,-300,22); [cv2.circle(I,P(x,z),6,rgb(HU[k]),-1,cv2.LINE_AA) for k,(x,z,_) in enumerate(J['anchors'])]
q=P(*J['table']); cv2.rectangle(I,(q[0]-4,q[1]-10),(q[0]+4,q[1]+10),rgb('5a3a22'),-1)
p=P(G,-343); [cv2.ellipse(I,p,(48,40),0,190,350,rgb(c),w,cv2.LINE_AA) for c,w in(('2c2622',20),('c0b49c',12))]
for k in range(34): # far islands
    a=rng.uniform(0,6.28); r=rng.uniform(120,310); x,z=G+math.sin(a)*r,-120+math.cos(a)*r*.95; q=P(x,z)
    if abs(x-G)<70 or not(60<q[0]<Ww-60 and 60<q[1]<Hh-60): continue
    s=rng.uniform(12,30); pts=np.array([[q[0]+math.cos(t)*s*rng.uniform(.7,1.2),q[1]+math.sin(t)*s*.6*rng.uniform(.7,1.2)] for t in np.linspace(0,6.28,10)[:-1]]).astype(int); cv2.fillPoly(I,[pts+[4,9]],rgb('1c1c22'),cv2.LINE_AA); cv2.fillPoly(I,[pts],rgb('7e766a'),cv2.LINE_AA); cv2.polylines(I,[pts],True,rgb('2c2622'),2,cv2.LINE_AA); cv2.rectangle(I,(q[0]-3,q[1]-int(s)),(q[0]+3,q[1]),rgb('3a3430'),-1)
yy,xx=np.mgrid[0:Hh,0:Ww]; ed=np.minimum.reduce([xx,yy,Ww-xx,Hh-yy]).astype('f4')+n2*16+n3*4; k=np.clip(ed/70,0,1)[...,None]; I=(I*k+np.array([18,16,16])*(1-k)).astype(np.uint8); cv2.imwrite('/home/claude/daily-tasks/exiled-realms-godot/ui/land_x.png',I); cv2.imwrite('/tmp/s/xmap.jpg',cv2.resize(I,None,fx=.38,fy=.38))
