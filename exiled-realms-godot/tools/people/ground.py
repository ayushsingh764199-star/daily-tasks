"""New photo grounds (ambientCG Ground003, cgbookcase ForestFloor01 and Dirt01, CC0): colour + height, normal + roughness."""
import cv2,numpy as np
K='/tmp/mh/k/';O='/home/claude/er/tex/'
srgb=lambda c:np.where(c<.0031308,c*12.92,1.055*np.maximum(c,1e-6)**(1/2.4)-.055)
def f(k,g=0): i=cv2.imread(K+k+'.png',0 if g else 1); return None if i is None else i.astype(np.float32)/255
for out,k,pv,gain,sat in(('grass','mead','Ground003',.98,.95),('forest','wood2','ForestFloor01',.78,.72),('dirt','path','Dirt01',.95,1.15)):
    a=f(k+'_a'); t=cv2.imread(f'/tmp/mh/pv/{pv}.png').reshape(-1,3).mean(0)/255; s=srgb(a); a=s if abs(s.reshape(-1,3).mean(0)-t).sum()<abs(a.reshape(-1,3).mean(0)-t).sum() else a
    g=a.mean(2,keepdims=True); a=(g+(a-g)*sat)*gain
    if out=='dirt': a=a*np.array([.80,.95,1.08])
    lo=cv2.GaussianBlur(a,(0,0),60,borderType=cv2.BORDER_WRAP) if 0 else a.reshape(-1,3).mean(0)
    h=f(k+'_h',1); h=(h-h.min())/(h.max()-h.min()+1e-6); ao=f(k+'_o',1); ao=np.ones_like(h) if ao is None else ao; a=a*(.55+.45*np.clip((ao-np.percentile(ao,2))/(np.ptp(ao)+1e-6)*1.1,0,1)[...,None] if ao.min()<.98 else .72+.45*h[...,None])
    cv2.imwrite(O+out+'_ah.png',np.clip(np.dstack([a,h])*255,0,255).astype(np.uint8)); r=f(k+'_r',1); cv2.imwrite(O+out+'_nr.png',np.clip(np.dstack([f(k+'_n'),np.clip(r*.6+.38,0,1)])*255,0,255).astype(np.uint8)); print(out,a.shape,a.reshape(-1,3).mean(0).round(2))
a=f('awn_a'); g=a.mean(2); y,x=np.mgrid[0:512,0:512]; g=g/g.mean(); st=(np.sin(x/512*2*np.pi*4)>0)*1.; st=cv2.GaussianBlur(st.astype(np.float32),(0,0),1.2); rng=np.random.default_rng(1); d=cv2.GaussianBlur(np.tile(rng.random((512,512)).astype(np.float32),(3,3)),(0,0),26)[512:1024,512:1024]; d=(d-d.mean())/d.std()
b=np.clip(g*(.80+.09*d),0,1.3); 
for n,c1,c2 in(('awn_red',(.17,.17,.42),(.50,.62,.70)),('awn_green',(.17,.27,.22),(.48,.60,.62)),('awn_cloth',(.42,.56,.64),(.42,.56,.64))):
    c=np.array(c1)*st[...,None]+np.array(c2)*(1-st[...,None]); cv2.imwrite(O+n+'.png',np.clip(c*b[...,None]*255,0,255).astype(np.uint8))
cv2.imwrite(O+'awn_n.png',(f('awn_n')*255).astype(np.uint8))
# slow, soft stains used to break up every repeated picture: red = big patches, green = streaks, blue = fine grain
def noise(s,seed,o=5):
    r=np.random.default_rng(seed); z=np.zeros((512,512),np.float32)
    for i in range(o): q=r.random((s*2**i,)*2).astype(np.float32); q=np.tile(q,(3,3)); q=cv2.resize(q,(1536,1536),interpolation=cv2.INTER_CUBIC)[512:1024,512:1024]; z+=q/1.8**i
    z=(z-z.mean())/z.std(); return np.clip(z*.18+.5,0,1)
A=noise(4,1); B=cv2.blur(np.tile(noise(32,2,3),(3,3)),(1,90))[512:1024,512:1024]; B=np.clip((B-B.mean())/B.std()*.2+.5,0,1); C=noise(64,3,3)
cv2.imwrite(O+'stain.png',(np.dstack([C,B,A])*255).astype(np.uint8))
