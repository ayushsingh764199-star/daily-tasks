"""Bramble in three suits of armour: quilted, steel, and silver with blossom cloth."""
from cast import *
def suit(n):
    T=beast('horse'); b=T.S[0]; V,F,N,W=b['V'],b['F'],b['N'],b['W']; dom=W.argmax(1); R=lambda *k:np.isin(dom,[T.RI[x] for x in k if x in T.RI]); x,y,z=V.T; A=abs(x)
    E=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]); M=coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),(len(V),)*2).tocsr(); dg=np.maximum(np.asarray(M.sum(1)).ravel(),1)[:,None]; S_=V.copy(); Ns=N.copy()
    for _ in range(5): S_=.5*S_+.5*(M@S_)/dg; Ns=un(Ns+(M@Ns)/dg)
    def plate(m,off,col,lay,lip=.0,**k):
        f=F[m[F].all(1)]
        if not len(f): print('empty',col); return
        u,i=np.unique(f,return_inverse=True); f=i.reshape(-1,3); P=S_[u]+Ns[u]*off; e=np.concatenate([f[:,[0,1]],f[:,[1,2]],f[:,[2,0]]]); ek=np.sort(e,1); q,c=np.unique(ek[:,0]*len(u)+ek[:,1],return_counts=True); rim=np.zeros(len(u),bool); w=q[c==1]; rim[w//len(u)]=1; rim[w%len(u)]=1; P[rim]-=Ns[u][rim]*(off*.35); Nn=normals(P,f); Nn=np.where((Nn*Ns[u]).sum(1,keepdims=True)<0,-Nn,Nn); T.add(np.r_[P,P-Ns[u]*.008],np.r_[f,f[:,::-1]+len(u)],np.r_[W[u],W[u]],col,lay,N=np.r_[Nn,-Nn],ao=np.r_[np.where(rim,.55,1.),np.full(len(u),.3)],**k); return u
    body=R('chest','hips')|(R('fuR','fuL','buR','buL')&(y>1.02)); neck=R('neck'); head=R('head'); up=(y>.98)
    front=body&(z>.30)&up; rump=body&(z<-.42)&up&(z>-.86); flank=body&(z<=.32)&(z>=-.44)&(y>1.0)&(y<1.40)
    legs=lambda a,b_: (y>a)&(y<b_)&R('fuR','fuL','buR','buL','fmR','fmL','bmR','bmL')
    if n==1: q=dict(rough=.95); plate(front,.030,'3f2220','wool',**q); plate(rump,.030,'3f2220','wool',**q); plate(neck&(y>1.25),.026,'3a2a20','leather',rough=.6); plate(head&(z>.98)&(y>1.68),.014,'3a2a20','leather',rough=.55); T.blob((0,1.32,.70),(.05,.06,.02),'chest','a08a4a','steel',rough=.35,metal=1)
    else:
        st=dict(rough=.36 if n==3 else .46,metal=1); c='b9bdc6' if n==3 else '6d7078'; g='c79a45' if n==3 else '8a7a5a'; cl='a8606f' if n==3 else '29323f'
        plate(body&(y>1.0)&((z>.24)|(z<-.36)),.024,cl,'wool',rough=.9)
        bs=V[body&(y>1.0)&(y<1.42)]; Z=np.linspace(-.88,.70,40)
        for sd in(-1,1): # the cloth hangs free from the widest part of the barrel
            w=np.array([max([abs(p[0]) for p in bs if abs(p[2]-q)<.06 and p[0]*sd>0]+[.10]) for q in Z]); w=np.convolve(np.r_[[w[0]]*4,w,[w[-1]]*4],np.ones(9)/9,'valid')+.050; rows=9; P=[];U_=np.linspace(0,1,rows)
            for t in U_: P.append(np.stack([sd*(w+.035*t+.018*t*np.sin(Z*21+sd)),1.24-t*(.60+.03*np.sin(Z*21)),Z],1))
            P=np.concatenate(P); m=len(Z); f=np.array([[i*m+q,(i+1)*m+q,(i+1)*m+q+1] for i in range(rows-1) for q in range(m-1)]+[[i*m+q,(i+1)*m+q+1,i*m+q+1] for i in range(rows-1) for q in range(m-1)]); Nn=normals(P,f)
            if (Nn[:,0]*sd).sum()<0: f=f[:,::-1]; Nn=-Nn
            Wt=np.zeros((len(P),len(T.R))); k=np.clip((P[:,2]+.25)/.35,0,1); Wt[:,T.RI['chest']]=k; Wt[:,T.RI['hips']]=1-k; c_=np.repeat(hexc(cl)[None],len(P),0)*.62; c_[P[:,1]<1.24-.60*.90]=hexc(g_:=('c79a45' if n==3 else '8a7a5a'))*.7
            T.add(np.r_[P,P-Nn*.006],np.r_[f,f[:,::-1]+len(P)],np.r_[Wt,Wt],np.r_[c_,c_],'wool',.9,N=np.r_[Nn,-Nn],ao=np.r_[np.ones(len(P)),np.full(len(P),.35)])
        for i,(z0,z1) in enumerate(((.30,.46),(.44,.60),(.58,.90))): plate(body&(z>z0)&(z<z1)&(y>1.04),.034+.008*i,c,'steel',**st)
        for i,(z0,z1) in enumerate(((-.56,-.40),(-.70,-.54),(-.88,-.68))): plate(body&(z>z0)&(z<z1)&(y>1.06),.036+.006*i,c,'steel',**st)
        t=(y-1.40)/.55
        for i in range(6): plate(neck&(t>i/6-.02)&(t<(i+1.35)/6),.026+.005*(i%2),c,'steel',**st)
        plate(head&(y>1.66),.016,c,'steel',**st)
        T.blob((0,1.98,1.02),(.030,.030,.05),'head',g,'steel',rough=.3,metal=1); T.blob((0,1.33,.735),(.075,.085,.025),'chest',g,'steel',rough=.3,metal=1)
        if n==3:
            T.rod((0,1.95,1.05),(0,2.10,1.20),.020,.002,'head',g,'steel',rough=.25,metal=1)
    return T
if __name__=='__main__':
    for n in sys.argv[1:]: suit(int(n)).save('horse'+n,OUT)
