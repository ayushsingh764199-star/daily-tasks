"""The sand of the desert: a seamless rippled picture (height in alpha) and its normals (roughness in alpha)."""
import cv2,numpy as np
N=1024; g=np.random.default_rng(5)
def noise(s):
    f=np.fft.fft2(g.normal(size=(N,N))); y=np.fft.fftfreq(N)[:,None]*N; x=np.fft.fftfreq(N)[None]*N; r=np.real(np.fft.ifft2(f*np.exp(-(x**2+y**2)/(2*s*s)))); return (r-r.mean())/r.std()
yy,xx=np.mgrid[0:N,0:N]/N; wob=noise(4)*.9+noise(10)*.35; ph=2*np.pi*(yy*17+xx*3)+wob*1.5
rip=(.5+.5*np.sin(ph+.45*np.sin(ph)))**1.25; patch=np.clip(.62+.30*noise(3),.12,1); grain=noise(330); fine=noise(120); big=noise(5)
h=rip*patch*.75+.05*fine+.02*grain; h=(h-h.min())/(h.max()-h.min()); peb=cv2.GaussianBlur((noise(90)>3.1).astype(np.float32),(0,0),1.6)
c=np.array([214,186,144],float)[None,None]*(1+.045*big[...,None]+.030*grain[...,None]+.030*fine[...,None]+.15*(rip*patch-.35)[...,None])*(1-.35*peb[...,None])
A=np.dstack([c[...,::-1].clip(0,255),h*200+30]).astype(np.uint8)
S=7.; dx=(np.roll(h,-1,1)-np.roll(h,1,1))*S; dy=(np.roll(h,-1,0)-np.roll(h,1,0))*S; nn=np.dstack([-dx,-dy,np.ones_like(dx)]); nn/=np.linalg.norm(nn,axis=2,keepdims=True); R=(nn*.5+.5)*255
B=np.dstack([R[...,2],R[...,1],R[...,0],np.full((N,N),236.)]).clip(0,255).astype(np.uint8)
for n,i in(('ah',A),('nr',B)): cv2.imwrite('tex/sand_%s.png'%n,cv2.resize(i,(512,512),interpolation=cv2.INTER_AREA))
