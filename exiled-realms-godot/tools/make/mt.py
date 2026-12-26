import numpy as np, cv2
T='/home/claude/er/tex/'; n=1024; R=np.random.default_rng(7)
D='/tmp/gd/t3/demo/assets/textures/'
rock=cv2.imread(D+'rock023_alb_ht.png',-1); g037=cv2.imread(D+'ground037_alb_ht.png',-1); g037n=cv2.imread(D+'ground037_nrm_rgh.png',-1); rockn=cv2.imread(D+'rock023_nrm_rgh.png',-1)
lum=rock[:,:,:3].mean(2).astype(np.float32)/255; det=lum-cv2.GaussianBlur(np.tile(lum,(3,3)),(0,0),40)[n:2*n,n:2*n]; det/=det.std()
def noise(f,s=0,ax=1):
    r=np.random.default_rng(s+f*13); fy=max(2,int(f/ax)); G=r.random((fy,f)).astype(np.float32); G=np.pad(G,((0,1),(0,1)),mode='wrap')
    def ix(k): y=np.arange(n)*k/n; i=y.astype(int); t=y-i; return i,(t*t*(3-2*t)).astype(np.float32)
    i,ty=ix(fy); j,tx=ix(f); ty=ty[:,None]; tx=tx[None]; return G[np.ix_(i,j)]*(1-tx)*(1-ty)+G[np.ix_(i,j+1)]*tx*(1-ty)+G[np.ix_(i+1,j)]*(1-tx)*ty+G[np.ix_(i+1,j+1)]*tx*ty
def fbm(f,o=6,s=0,ax=1): 
    a=sum(noise(f*2**k,s+k,ax)*.5**k for k in range(o)); return a/sum(.5**k for k in range(o))
def nrm(h,s): gx=(np.roll(h,-1,1)-np.roll(h,1,1))*s; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*s; N=np.dstack([-gx,gy,np.ones_like(h)]); return N/np.linalg.norm(N,axis=2,keepdims=True)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
hx=lambda c:np.array([int(c[i:i+2],16) for i in(1,3,5)],np.float32)/255
def save(name,alb,h,ro,s,terrain=False,ao=None):
    alb=np.clip(alb,0,1); h=np.clip(h,0,1); ro=np.clip(ro,.05,1); N=nrm(h,s)*.5+.5
    a8=(alb[:,:,::-1]*255).astype(np.uint8); n8=(N[:,:,::-1]*255).astype(np.uint8); h8=(h*255).astype(np.uint8); r8=(ro*255).astype(np.uint8)
    if terrain: cv2.imwrite(T+name+'_ah.png',np.dstack([a8,h8])); cv2.imwrite(T+name+'_nr.png',np.dstack([n8,r8]))
    else:
        cv2.imwrite(T+name+'_a.png',a8); cv2.imwrite(T+name+'_n.png',n8); ao8=(np.clip(ao if ao is not None else .35+.65*ss(0,.5,h),0,1)*255).astype(np.uint8); cv2.imwrite(T+name+'_orm.png',np.dstack([np.zeros_like(r8),r8,ao8]))
yy,xx=np.mgrid[0:n,0:n].astype(np.float32)/n
def vor(S,wob,seed):
    r=np.random.default_rng(seed); px=(np.arange(S)[None]+.15+.7*r.random((S,S)))/S; py=(np.arange(S)[:,None]+.15+.7*r.random((S,S)))/S; id_=r.random((S,S)); wx=xx+(fbm(8,4,seed)-.5)*wob; wy=yy+(fbm(8,4,seed+5)-.5)*wob
    a=np.full((n,n),9.,np.float32); b=a.copy(); t=np.zeros((n,n),np.float32); ci=np.floor(xx*S).astype(int); cj=np.floor(yy*S).astype(int)
    for dj in range(-2,3):
        for di in range(-2,3):
            i=ci+di; j=cj+dj; e=np.hypot(px[j%S,i%S]+np.floor(i/S)-wx,py[j%S,i%S]+np.floor(j/S)-wy).astype(np.float32); m=e<a; b=np.where(m,a,np.minimum(b,e)); t=np.where(m,id_[j%S,i%S],t); a=np.where(m,e,a)
    return (b-a)*S,t
mix=lambda a,b,t:a*(1-t[...,None])+b*t[...,None]
f1=fbm(6,6,1); f2=fbm(24,5,2)
# cobbles
g,t=vor(9,.05,5); k=ss(.03,.34,g); dome=ss(.03,.75,g)**.6; h=.08+.80*k*(.62+.38*dome)*(.86+.14*t)+.018*det*k+.05*(f2-.5)
st=mix(hx('#8d8a83'),hx('#6b6660'),t)*(1+.10*det[...,None])*(.8+.4*f1[...,None]); st=mix(st,hx('#7d745f'),ss(.5,.75,f2)*.35); dirt=hx('#3f3426')*(.7+.6*f2[...,None]); al=mix(dirt,st,ss(.10,.30,h)); moss=ss(.55,.7,f1)*(1-k)*.8; al=mix(al,hx('#4c5a2c')*(.7+.5*f2[...,None]),moss)
save('cobble',al,h,.92-.24*k*(.6+.4*t)-.04*det,5,True)
# earth path
h=.45+.4*(fbm(10,7,20)-.5)+.03*det; peb,pt=vor(26,.03,9); pm=(pt>.72)*ss(.18,.5,peb); h=h+.22*pm; al=mix(hx('#5d4a33'),hx('#83694a'),fbm(7,6,21)); al=al*(.75+.5*f2[...,None])*(1+.05*det[...,None]); al=mix(al,hx('#8f887c')*(1+.1*det[...,None]),pm); save('dirt',al,h,.95-.1*pm,4,True)
# meadow and forest floor from the photo texture
def terr(name,src,srcn,f,ro=0):
    a=src[:,:,:3][:,:,::-1].astype(np.float32)/255; a=f(a); cv2.imwrite(T+name+'_ah.png',np.dstack([(np.clip(a,0,1)[:,:,::-1]*255).astype(np.uint8),src[:,:,3]])); cv2.imwrite(T+name+'_nr.png',srcn)
sat=lambda a,s:a.mean(2,keepdims=True)*(1-s)+a*s
terr('grass',g037,g037n,lambda a:sat(a,.86)*np.array([.86,.92,.80])*(.82+.36*f1[...,None]))
terr('forest',g037,g037n,lambda a:mix(sat(a,.42)*np.array([.62,.60,.50]),sat(a,.25)*np.array([.52,.42,.32]),ss(.36,.72,f1)))
terr('rock',rock,rockn,lambda a:a*np.array([1.0,.97,.92])*.95)
# wall stone
def rows(R_,C,mort,wob,seed,jit=.0):
    w=(fbm(8,5,seed)-.5)*wob; v=(yy+w)*R_; j=np.floor(v).astype(int); fy=v-j; r=np.random.default_rng(seed); off=np.where(j%2==0,0,.5)+r.random(R_)[j%R_]*.25; u=xx*C+off+w*1.5; i=np.floor(u).astype(int); fx=u-i; id_=r.random((R_,C))[j%R_,i%C]; e=np.minimum(np.minimum(fx,1-fx)/C,np.minimum(fy,1-fy)/R_); return e,id_,fx,fy
e,t,fx,fy=rows(8,4,.01,.045,31); k=ss(.003,.016,e+.004*(f2-.5)); h=.10+.75*k*(.72+.28*t)+.035*det*k; al=mix(hx('#a39882'),hx('#7f7768'),t)*(1+.13*det[...,None]*k[...,None])*(.82+.36*f1[...,None]); al=mix(hx('#5f574a')*(.8+.4*f2[...,None]),al,k); save('stone',al,h,.93-.05*det*k,5)
al2=mix(hx('#6f737c'),hx('#50545e'),t)*(1+.15*det[...,None]*k[...,None])*(.75+.5*f1[...,None]); al2=mix(hx('#2b2d33')*(.8+.4*f2[...,None]),al2,k); al2=mix(al2,hx('#3e4a31')*(.6+.8*f2[...,None]),ss(.55,.72,f1)*.6); save('dstone',al2,h,.92-.06*det*k,6)
# planks
def plank(C,c1,c2,seed,name,s):
    i=np.floor(xx*C).astype(int); fx=xx*C-i; r=np.random.default_rng(seed); id_=r.random(C)[i%C]; ys=np.stack([np.roll(fbm(48,5,seed+9,16),int(q*n),0) for q in r.random(C)]); gr=np.take_along_axis(ys,i[None]%C,0)[0]; ring=.5+.5*np.sin((gr*9+fx*3+id_*9)*6.28); e=ss(0,.05,np.minimum(fx,1-fx)); h=.12+.62*e*(.75+.25*id_)+.20*e*(gr-.4)+.05*ring*e; al=mix(hx(c1),hx(c2),np.clip(gr*1.1+.25*(id_-.5),0,1))*(.86+.20*ring[...,None])*(.72+.4*id_[...,None]+.2); al=al*(.25+.75*e[...,None]); save(name,al,h,.88-.15*gr*e,4)
plank(6,'#5b3f28','#a07a50',41,'wood',4); plank(5,'#2e2018','#6a4a33',51,'timber',4)
# shingles
def sh(name,c1,c2,seed):
    R_,C=9,9; j=np.floor(yy*R_).astype(int); r=np.random.default_rng(seed); u=xx*C+(j%2)*.5+(fbm(16,3,seed)-.5)*.25; i=np.floor(u).astype(int); fx=u-i; id_=r.random((R_,C))[j%R_,i%C]; fy=yy*R_-j-.12*id_+.03*(f2-.5); side=ss(0,.05,np.minimum(fx,1-fx)); body=np.where(fy>0,1-.62*fy,.10); h=np.clip(body*(.25+.75*side)*(.88+.12*id_)+.02*det,0,1); al=mix(hx(c1),hx(c2),id_)*(1+.10*det[...,None])*(.72+.5*f1[...,None])*(.35+.65*side[...,None])*np.where(fy>0,1,.35)[...,None]*(.75+.4*(1-np.clip(fy,0,1))[...,None]); save(name,al,h,.86-.04*det,6)
sh('roof','#7c4a38','#a0664b',61); sh('droof','#3c424d','#565d69',62)
# plaster, dark wood wall, bark
h=.5+.35*(fbm(14,7,71)-.5)+.03*det; cr=ss(.004,.0,np.abs(fbm(6,5,72)-.5))*.35; h-=.25*cr; al=mix(hx('#cdbd9b'),hx('#e6d9bd'),fbm(5,6,73))*(1+.035*det[...,None])*(1-.35*cr[...,None]); save('plaster',al,h,.95+0*h,3.5)
al=mix(hx('#4b4541'),hx('#69605a'),fbm(5,6,74))*(1+.06*det[...,None])*(1-.5*cr[...,None]); save('dwall',al,h,.93+0*h,4)
b=fbm(20,6,81,5); rg=1-np.abs(b*2-1); h=.2+.7*ss(.55,1,rg)*0+.7*(1-ss(.80,1.0,rg)); al=mix(hx('#2a2019'),hx('#6f5a46'),h)*(1+.08*det[...,None]); save('bark',al,h,.95+0*h,5)
