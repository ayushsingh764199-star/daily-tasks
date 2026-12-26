"""Photo materials (Poly Haven and ambientCG, CC0) -> the pictures the game uses."""
import numpy as np, cv2
K='/tmp/mh/k/'; O='/home/claude/er/tex/'
src=dict(l.split() for l in [])
names=dict(plaster='medieval_wall_01',ochre='rough_plaster_broken',stone='old_stone_wall',dstone='castle_wall_slates',roof='clay_roof_tiles_02',droof='grey_roof_tiles_02',moss='roof_tiles_14',thatch='thatch_roof_angled',timber='rough_wood',wood='weathered_brown_planks',dwall='old_planks_02',bark='pine_bark')
def rd(k,g=False):
    i=cv2.imread(K+k+'.png',0 if g else 1); return None if i is None else cv2.resize(i,(512,512),interpolation=cv2.INTER_AREA).astype(np.float32)/255
srgb=lambda c:np.where(c<.0031308,c*12.92,1.055*np.maximum(c,1e-6)**(1/2.4)-.055)
def alb(k,n=None):
    a=rd(k+'_a'); p=cv2.imread('/tmp/mh/px/'+str(n)+'.png')
    if p is not None:
        t=p.reshape(-1,3).mean(0)/255; s=srgb(a)
        if abs(s.reshape(-1,3).mean(0)-t).sum()<abs(a.reshape(-1,3).mean(0)-t).sum(): a=s
    return a
if __name__=='__main__':
    tint=dict(plaster=(.98,1.0,1.03,.55,1.02),ochre=(1.,1.,1.,.85,1.05),roof=(1.,1.,.92,.80,.80),thatch=(.52,.80,1.0,.6,1.35),timber=(.62,.72,.82,.8,.62),droof=(1,1,1,.8,.95),wood=(.95,1,1.02,.9,1.05),dwall=(1,1,1,.9,.9),stone=(1.,1.,1.,.85,1.12),dstone=(1.08,1.02,.96,.35,.85),moss=(1,1,1,.9,1.05),bark=(1,1,1,.7,.9)) # b,g,r,saturation,gain
    for k,n in names.items():
        a=alb(k,n); o=rd(k+'_o',1); r=rd(k+'_r',1); h=rd(k+'_h',1); o=np.ones((512,512),np.float32) if o is None else o
        if o is not None and o.min()<.98: o=(o-np.percentile(o,2))/(np.percentile(o,98)-np.percentile(o,2)+1e-6); o=np.clip(o,0,1)
        t=tint[k]; g=a.mean(2,keepdims=True); a=(g+(a-g)*t[3])*np.array(t[:3])*t[4]; a=a*(.62+.38*o[...,None]) if k!='ochre' else a
        cv2.imwrite(O+k+'_a.png',np.clip(a*255,0,255).astype(np.uint8)); cv2.imwrite(O+k+'_n.png',(rd(k+'_n')*255).astype(np.uint8)); cv2.imwrite(O+k+'_orm.png',np.clip(np.dstack([np.zeros_like(r),r if r.mean()>.3 else r*.5+.4,.25+.75*o])*255,0,255).astype(np.uint8))
    # people: one stack of close-up surfaces. red+green = bumps, blue = light and dark, alpha = roughness
    L=[]
    def layer(n,h,r,s=1.):
        n=n*1.; L.append(np.dstack([np.clip(h,0,1),n[...,1],n[...,2],np.clip(r,0,1)])) # file order b,g,r,a
    norm=lambda h:np.clip(.5+(h-h.mean())/(h.std()*5+1e-6),0,1)
    def bump(h,s): dx=cv2.Sobel(h,cv2.CV_32F,1,0,ksize=3,borderType=cv2.BORDER_REPLICATE)*s; dy=cv2.Sobel(h,cv2.CV_32F,0,1,ksize=3)*s; q=1/np.sqrt(dx*dx+dy*dy+1); return np.dstack([q*.5+.5,dy*q*.5+.5,-dx*q*.5+.5])
    y,x=np.mgrid[0:512,0:512].astype(np.float32)/512*2*np.pi
    rng=np.random.default_rng(3)
    def fold(seed): # soft creases, tiling
        r=np.random.default_rng(seed); f=np.zeros((512,512),np.float32)
        for i in range(26): a,b=r.integers(-4,5),r.integers(-3,4); f+=np.sin(a*x+b*y+r.random()*6.3+1.2*np.sin(x*r.integers(1,3)+r.random()*6))/(1+abs(a)+abs(b))**.8
        return 1-abs(f/f.std())*.5
    weave=lambda n:(.5+.25*np.sin(x*n)*np.sign(np.sin(y*n/1))+.25*np.sin(y*n)*np.sign(np.sin(x*n)))
    f1=fold(1); f2=fold(5)
    def mixn(a,b): c=a+b-.5; return np.clip(c,0,1)
    ln=rd('hess_n'); layer(mixn(bump(f1,.9),(ln-.5)*1.0+.5),norm(rd('hess_h',1))*.55+norm(f1)*.45,rd('hess_r',1)*.3+.68)        #0 linen
    layer(mixn(bump(f2,1.1),(rd('wool_n')-.5)*1.3+.5),norm(rd('wool_h',1))*.45+norm(f2)*.55,np.full((512,512),.93))                  #1 wool
    layer(mixn(rd('leather_n'),bump(rd('leather_r',1),1.2)-.0),norm(1-rd('leather_r',1))*.6+norm(rd('leather_o',1))*.4,rd('leather_r',1)*.45+.40) #2 leather
    layer(mixn(rd('steel_n'),bump(rd('steel_r',1),.9)),norm(rd('steel_h',1))*.5+norm(1-rd('steel_r',1))*.5,rd('steel_r',1)*.5+.25)                     #3 steel
    layer(rd('mail_n'),rd('mail_h',1)*.8+.1,rd('mail_r',1)*.4+.35)                                                                                   #4 mail
    h=np.zeros((512,512),np.float32) # fur / hair strands
    for i in range(9000):
        px,py=rng.integers(0,512,2); l=rng.integers(18,46); d=rng.normal(0,.22); v=rng.random()*.6+.4
        for k_ in (0,): cv2.line(h,(int(px),int(py)),(int(px+l*d),int(py+l)),float(v),1,cv2.LINE_AA)
    h=cv2.GaussianBlur(h,(0,0),.7); layer(bump(h,1.6),norm(h),np.full((512,512),.8))                                                                   #5 fur
    s=rd('steel_r',1); cr=rd('ochre_r',1); b=norm(rd('bark_h',1))*.35+norm(cr)*.3+norm(s)*.35; layer(mixn(bump(b,1.2),(rd('plaster_n')-.5)*.7+.5),b,s*.3+.55)     #6 bone
    layer(rd('tree_n'),norm(rd('tree_h',1)*.3+rd('tree_o',1)*.7),np.full((512,512),.95))                                                             #7 bark
    A=np.vstack(L); cv2.imwrite(O+'cloth.png',np.clip(A*255,0,255).astype(np.uint8)); print(A.shape)
