"""The snow of Frost Peaks: a seamless wind-packed crust (height in alpha) and its normals (roughness in alpha)."""
import cv2,numpy as np
N=1024; g=np.random.default_rng(9)
def noise(s,e=1.): f=np.fft.fft2(g.normal(size=(N,N))); y=np.fft.fftfreq(N)[:,None]*N; x=np.fft.fftfreq(N)[None]*N*e; r=np.real(np.fft.ifft2(f*np.exp(-(x**2+y**2)/(2*s*s)))); return (r-r.mean())/r.std()
sas=noise(14,2.6); big=noise(4); mid=noise(34); fine=noise(150); grain=noise(420); h=.55*np.tanh(sas*.8)+.45*big*.6+.16*mid+.06*fine; h=(h-h.min())/(h.max()-h.min())
c=np.array([222,230,240],float)[None,None]*(1+.055*(h-.5)[...,None]*2+.022*grain[...,None]+.014*fine[...,None]); c[...,0]*=(1-.045*np.clip(.55-h,0,1)*2); sp=(noise(500)>3.3); c[sp]=255
S=9.; q=cv2.GaussianBlur(h,(0,0),1.); dx=(np.roll(q,-1,1)-np.roll(q,1,1))*S; dy=(np.roll(q,-1,0)-np.roll(q,1,0))*S; nn=np.dstack([-dx,-dy,np.ones_like(dx)]); nn/=np.linalg.norm(nn,axis=2,keepdims=True); R=(nn*.5+.5)*255
rough=np.where(sp,120,205-20*np.clip(h-.5,0,1)); A=np.dstack([c[...,::-1].clip(0,255),h*200+30]).astype(np.uint8); B=np.dstack([R[...,2],R[...,1],R[...,0],rough]).clip(0,255).astype(np.uint8)
for n,i in(('ah',A),('nr',B)): cv2.imwrite('tex/snow_%s.png'%n,cv2.resize(i,(512,512),interpolation=cv2.INTER_AREA))
