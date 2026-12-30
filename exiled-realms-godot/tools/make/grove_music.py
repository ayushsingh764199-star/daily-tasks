"""One original piece for the Luminous Mushroom Grove: a lullaby that does not quite dare to finish. Glass bells, slow bows, a flute, drops of water. 3/4 at 63 BPM, D flat major with a flat seventh. It loops."""
import os
D_=os.path.dirname(os.path.abspath(__file__)); S_=open(os.path.join(D_,'valley_music.py')).read(); exec(S_[:S_.index('# --- the valley')]); U_=open(os.path.join(D_,'under_music.py')).read(); g=np.random.default_rng(21); exec(U_[U_.index('def bglass'):U_.index('def click')])
q=60/63; BARS=32; B=loop(int(q*3*BARS*SR)); ch=[(37,49,56,65),(42,49,58,66),(44,51,56,63),(37,49,56,65),(39,51,58,66),(44,51,60,63),(47,51,59,66),(42,49,58,65)]
for i in range(BARS):
    c=ch[i%8]; T=i*3*q
    for n,v,p in zip(c,(.12,.06,.05,.035),(-.2,.2,.4,-.4)): put(B,bow(n,3*q+1.6,3.9,640),T,p,v)
    for k,b in enumerate((0,1,2)): (i>=2 or b==0) and put(B,glass([c[1]+12,c[2]+12,c[3]+12][k]+(12 if i%4==3 and k==2 else 0),2.8),T+b*q+g.uniform(0,.025),[-.5,.1,.5][k],.034)
    if i%2: put(B,pizz(c[0],1.4),T,0,.16)
M=((4,77,1),(4.33,80,1),(4.67,78,1),(5,77,3),(6,75,1),(6.33,78,1),(6.67,77,1),(7,73,3),(8,75,1),(8.33,77,1),(8.67,78,1),(9,80,2),(9.67,82,1),(10,80,1.5),(10.5,78,1.5),(11,77,3),(12,77,1),(12.33,80,1),(12.67,78,1),(13,77,2),(13.67,75,1),(14,73,3),(20,85,2),(20.67,84,1),(21,82,3),(22,80,1),(22.33,78,1),(22.67,77,1),(23,75,3),(24,77,1),(24.33,80,1),(24.67,78,1),(25,77,3),(26,75,1),(26.33,78,1),(26.67,77,1),(27,75,2)) # it stops one note before the end
for b,m,d in M: put(B,flute(m,d*q+.45),b*3*q,.12,.062); put(B,glass(m+12,2.6),b*3*q+.02,-.25,.020)
for i in(16,17,18,19,28,29,30): put(B,bglass([80,78,77,75,73,75,77][[16,17,18,19,28,29,30].index(i)],3*q+1.),i*3*q,g.uniform(-.4,.4),.026)
for _ in range(54): put(B,drop(g.choice([85,87,89,92,94,97])),g.uniform(0,BARS*3*q),g.uniform(-.9,.9),g.uniform(.008,.026))
save(B,'grove',.62)
