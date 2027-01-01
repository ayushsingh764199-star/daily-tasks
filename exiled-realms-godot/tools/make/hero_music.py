"""Nine original pieces from the kit's music briefs: one theme for each hero, and "Eight Lights Home" for the way home. All loop. python3 hero_music.py <out folder/>"""
import os
D_=os.path.dirname(os.path.abspath(__file__))
S_=open(os.path.join(D_,'waste_music.py')).read(); exec(S_[:S_.index('# --- the wasteland')])
for fn,names in(('exile_music.py',('brass',)),('ember_music.py',('bell','horn')),('sand_music.py',('organ','frame')),('atoll_music.py',('brush',)),('under_music.py',('bglass',))): # instruments that other pieces already have
    L=open(os.path.join(D_,fn)).read().split('\n'); i=0
    while i<len(L):
        if any(L[i].startswith('def '+n+'(') for n in names):
            b=[L[i]]; i+=1
            while i<len(L) and L[i].startswith('    '): b.append(L[i]); i+=1
            exec('\n'.join(b))
        else: i+=1
def harp(m,d=2.8): return pluck(m,d,.38)
def dulc(m,d=1.9): a=pluck(m,d,.75); b=pluck(m+.05,d,.7); n=min(len(a),len(b)); return (a[:n]+.8*b[:n])*np.exp(-np.arange(n)/SR*1.3)
def piano(m,d=3.4): t=np.arange(int(d*SR))/SR; F=f(m); return sum(np.sin(2*np.pi*F*k*(1+.00035*k*k)*t)*np.exp(-t*(1.1+.75*k))/k**1.15 for k in range(1,9))*np.clip(t/.004,0,1)*np.clip((d-t)/.2,0,1)
def wood(m,d=.16): t=np.arange(int(d*SR))/SR; return np.sin(2*np.pi*f(m)*t)*np.exp(-t*46)+.3*np.sin(2*np.pi*f(m)*2.7*t)*np.exp(-t*90)
def fiddle(m,d): return bow(m,d,5.8,3600)
def line(B,q,inst,notes,v,pan=0.,up=0,k=1.,b0=0.):
    for b,m,d in notes: put(B,inst(m+up,d*q*k+.25),(b0+b)*q+g.uniform(0,.012),pan,v)
def piece(name,bpm,bars,pk=.72):
    q=60/bpm; return q,loop(int(q*4*bars*SR)),lambda B: save(B,name,pk)
g=np.random.default_rng(1010)
# --- Kael, Oath in Ember. D minor, 82. Three notes up, one held: a man who stays where he is.
q,B,out=piece('h_kael',82,20); ch=[(38,50,57,62,65),(36,48,55,60,64),(34,46,53,58,62),(33,45,52,57,61)]; T_=[(0,57,1.5),(1.5,62,.5),(2,65,5),(8,64,1.5),(9.5,62,.5),(10,60,5)]; U_=[(0,62,1.5),(1.5,65,.5),(2,69,4),(6,67,2),(8,65,1.5),(9.5,64,.5),(10,62,5)]
for i in range(20):
    c=ch[i%4]; T=i*4*q; full=8<=i<16
    put(B,bow(c[0],4*q+.8,4.,600),T,-.1,.30 if full else .22); put(B,bow(c[1],4*q+.8,4.6,900),T,.2,.12)
    for b in range(8): put(B,dulc(c[(1,3,2,4,3,2,4,3)[b]]+(0 if b else 0)),T+b*q/2,-.35+.1*b,.075 if full else .05)
    if i>=4: put(B,frame(.8),T,0,.30); put(B,frame(.9),T+2.5*q,.1,.20); full and put(B,drum(40),T,0,.30)
    if full: [put(B,brass(n,3.8*q,.9),T,p,.055) for n,p in((c[1],-.3),(c[2],.3))]
line(B,q,bow,T_,.26,-.15,-12,1.,0); line(B,q,bow,T_,.26,-.15,-12,1.,16)
line(B,q,horn,U_,.15,.1,-5,1.,32); line(B,q,horn,U_,.17,.1,0,1.,48); line(B,q,bow,T_,.24,-.15,-12,1.,64); out(B)
# --- Draven, Footsteps in the Veil. E minor, 112. Steps that stop when you turn round.
q,B,out=piece('h_draven',112,24); ch=[(40,47,52,55),(40,47,52,55),(36,43,48,55),(39,45,51,54)]; P_=(0,-1,1,2,-1,3,2,-1,1,-1,3,-1,2,1,-1,-1)
for i in range(24):
    c=ch[i//2%4]; T=i*4*q; sharp=12<=i<20
    for s in range(16):
        n=P_[(s+(5 if i%4==3 else 0))%16]
        if n>=0 and not(i%8==7 and s>7): put(B,pizz(c[n]+(12 if sharp and s%4==0 else 0),.7),T+s*q/4+g.uniform(0,.006),-.5+.3*n,.20 if s%4==0 else .12)
    for s in((3,6,11,14) if i>=4 else (6,14)): put(B,wood(79 if s%2 else 74),T+s*q/4,.45 if s%4 else -.45,.11)
    if i%2==0: put(B,bow(c[0]-12,8*q+.4,2.5,320),T,0,.30)
    if sharp: put(B,tom(66),T,0,.34); put(B,tom(84),T+2.5*q,.3,.20); put(B,tick(1.3),T+1*q,-.3,.16); put(B,tick(1.3),T+3*q,.3,.16)
V_=[(0,64,1.5),(1.5,67,.5),(2,66,3),(6,59,1.5),(7.5,62,.5),(8,64,5)]
line(B,q,flute,V_,.085,.25,0,1.,16); line(B,q,flute,V_,.10,-.2,5,1.,48); line(B,q,flute,V_,.10,-.2,0,1.,64); line(B,q,flute,V_,.07,.3,0,1.,80); out(B)
# --- Ragnar, The Mountain Answers. A minor, 104. He knocks; something very large knocks back.
q,B,out=piece('h_ragnar',104,24); ch=[(33,45,52,57),(33,45,52,57),(36,48,55,60),(31,43,50,55)]; R_=[(0,57,1),(1,57,.5),(1.5,60,.5),(2,62,1),(3,60,1),(4,57,3),(8,55,1),(9,57,.5),(9.5,60,.5),(10,64,2),(12,62,1),(13,60,1),(14,57,2)]
for i in range(24):
    c=ch[i%4]; T=i*4*q; stomp=8<=i<20
    put(B,drum(38),T,-.1,.55); put(B,drum(44),T+1.5*q,.15,.30); put(B,drum(38),T+2*q,0,.42)
    if i%4==3: [put(B,tom(58+6*j),T+(2.5+j*.25)*q,-.5+.2*j,.26) for j in range(6)]
    if stomp: [put(B,stone(c[1]-12,.9),T+b*q,.3,.10) for b in(1,3)]; [put(B,wood(50,.3),T+b*q,-.3,.20) for b in(1,3)]
    if i>=4: [put(B,brass(n,1.8*q,.8),T+b*q,p,.11) for b in(0,2) for n,p in((c[0]+12,-.2),(c[2],.2))]
    put(B,bow(c[0],4*q+.5,4.,420),T,0,.20)
line(B,q,fiddle,R_,.13,.2,0,1.,32); line(B,q,fiddle,R_,.14,.2,0,1.,48); line(B,q,horn,R_,.11,-.25,-12,1.,48); line(B,q,fiddle,R_,.14,.2,0,1.,64)
line(B,q,bow,[(0,60,3),(3,59,1),(4,57,6)],.16,.1,0,1.,80); line(B,q,bow,[(0,64,3),(3,62,1),(4,64,6)],.11,-.2,0,1.,80); out(B)
# --- Azrael, Constellations Unbound. F sharp minor, 92. Small glass figures that do not add up, and then they do.
q,B,out=piece('h_azrael',92,20); ch=[(42,54,57,61,66),(38,50,57,62,66),(45,52,57,61,64),(40,52,56,59,64)]; F_=(0,2,4,1,3,0,4,2)
for i in range(20):
    c=ch[i%4]; T=i*4*q; op=8<=i<16
    for s in range(8):
        k=F_[(s+i)%8]; put(B,glass(c[k]+24-(12 if k>2 else 0),2.6),T+s*q/2,-.7+.2*s,.050 if s%3 else .075)
        op and put(B,harp(c[(s*3+i)%5]+12),T+(s+.5)*q/2,.6-.15*s,.055)
    put(B,bglass(c[1]+12,4*q+.8),T,-.3,.05); put(B,tom(52),T,0,.22 if i>=4 else .12); put(B,bow(c[0],4*q+.8,3.6,480),T,0,.20)
    if op: put(B,horn(c[2],3.7*q),T,.25,.075); put(B,tom(52),T+2*q,0,.18)
A_=[(0,66,3),(3,68,1),(4,69,4),(8,73,3),(11,71,1),(12,68,4)]
line(B,q,bow,A_,.15,-.2,-5,1.,16); line(B,q,bow,A_,.18,-.2,0,1.,32); line(B,q,bow,A_,.18,-.2,0,1.,48); line(B,q,bow,[(0,66,3),(3,65,1),(4,66,8)],.14,0,0,1.,64); out(B)
# --- Seraphina, Winter's Vow. B minor, 86. Cold on the outside.
q,B,out=piece('h_seraphina',86,20); ch=[(35,47,54,59,62),(43,50,55,59,62),(38,50,57,62,66),(42,49,54,58,61)]; W_=[(0,66,3),(3,67,1),(4,66,2),(6,62,2),(8,61,3),(11,62,1),(12,59,4)]
for i in range(20):
    c=ch[i%4]; T=i*4*q; sw=8<=i<16
    for n,p in zip(c[1:],(-.5,-.2,.2,.5)): put(B,bow(n,4*q+1.4,4.8,1700 if sw else 900),T,p,.085 if sw else .045)
    put(B,bow(c[0],4*q+1.,4.,420),T,0,.20)
    for b in((0,1.5,3) if i%2 else (.5,2)): put(B,glass(c[g.integers(2,5)]+24,3.),T+b*q,g.uniform(-.8,.8),.050)
    if i>=6: put(B,drum(50),T,0,.26 if sw else .14); sw and i%4==3 and [put(B,drum(50),T+(3+j/4)*q,0,.10+.06*j) for j in range(4)]
line(B,q,bow,W_,.26,-.1,-12,1.,0); line(B,q,bow,W_,.28,-.1,-12,1.,16); line(B,q,bow,W_,.20,-.1,0,1.,32); line(B,q,bow,[(a,m+(4 if m<62 else 3),d) for a,m,d in W_],.10,.25,0,1.,32)
line(B,q,bow,[(0,66,2),(2,69,2),(4,71,4),(8,69,3),(11,66,1),(12,63,4)],.21,-.1,0,1.,48); line(B,q,bow,W_,.24,-.1,-12,1.,64); out(B)
# --- Lyra, Path Through Leaves. G mixolydian, 108. She is already thirty steps ahead.
q,B,out=piece('h_lyra',108,24); ch=[(43,50,55,59,62),(41,48,53,57,60),(48,52,55,60,64),(43,50,55,59,62)]; Y_=[(0,74,.5),(.5,76,.5),(1,79,1.5),(2.5,76,.5),(3,74,1),(4,71,1),(5,72,.5),(5.5,74,2.5),(8,72,.5),(8.5,74,.5),(9,77,1.5),(10.5,74,.5),(11,72,1),(12,69,1),(13,71,.5),(13.5,67,2.5)]
for i in range(24):
    c=ch[i%4]; T=i*4*q; dark=12<=i<16
    for s in range(8): put(B,pluck(c[(0,2,3,1,4,2,3,2)[s]]-(2 if dark and s==4 else 0),1.5,.55),T+s*q/2+g.uniform(0,.008),-.4+.11*s,.13 if s%4==0 else .09)
    if i>=4: put(B,frame(1.),T,0,.26); put(B,frame(1.5),T+1.5*q,.3,.12); put(B,frame(1.),T+2*q,0,.20); put(B,frame(1.6),T+3.5*q,-.3,.12); put(B,brush(.2),T+1*q,.2,.03); put(B,brush(.2),T+3*q,-.2,.03)
    if i>=8: [put(B,bow(n,4*q+.7,5.,1500),T,p,.045) for n,p in((c[2],-.4),(c[3],.4))]
    if dark: put(B,bow(c[0]-12,4*q+.5,3.,300),T,0,.24)
line(B,q,flute,Y_,.12,.1,0,1.,16); line(B,q,flute,Y_,.13,.1,0,1.,32); line(B,q,flute,[(0,69,3),(3,68,1),(4,69,2),(7,65,1),(8,67,4)],.10,.1,0,1.,48); line(B,q,flute,Y_,.13,.1,0,1.,64)
line(B,q,flute,[(a,m-5,d) for a,m,d in Y_],.06,-.4,0,1.,64); [put(B,flute(m,.09),b*q,p,.05) for b,m,p in((6.7,91,.7),(7,93,.7),(7.2,91,.7),(46.5,90,-.7),(46.8,93,-.7),(86,91,.6),(86.3,95,.6))]; out(B)
# --- Ravenna, Names of the Lost. C minor, 76. She says each one aloud.
q,B,out=piece('h_ravenna',76,18); ch=[(36,48,51,55,60),(44,51,56,60,63),(41,48,53,56,60),(43,47,50,55,59),(36,48,51,55,60),(39,46,51,55,58),(41,48,53,56,60),(43,50,55,59,62),(36,48,52,55,60)]; N_=[(0,67,2),(2,68,1),(3,67,1),(4,63,4),(8,65,2),(10,67,1),(11,65,1),(12,62,4)]
for i in range(18):
    c=ch[i%9]; T=i*4*q; deep=6<=i<14
    for b,k in((0,1),(1,3),(1.5,2),(2,4),(3,3),(3.5,2)): put(B,piano(c[k]),T+b*q+g.uniform(0,.015),-.3+.12*k,.085 if b==0 else .055)
    put(B,piano(c[0],4.),T,-.2,.13); put(B,organ(c[1],4*q+.5),T,.3,.022); put(B,organ(c[3],4*q+.5),T,-.3,.016)
    if deep: [put(B,bow(n,4*q+1.,5.,1500),T,p,.075) for n,p in((c[2],-.4),(c[3],0.),(c[4],.4))]
    if i>=3: [put(B,brush(.4),T+b*q,.15,.035) for b in(1,3)]; put(B,tom(56),T,0,.12)
line(B,q,bow,N_,.22,-.1,-12,1.,4); line(B,q,bow,N_,.19,-.1,0,1.,24); line(B,q,bow,[(0,70,2),(2,72,1),(3,70,1),(4,67,4),(8,68,2),(10,67,1),(11,65,1),(12,64,5)],.20,-.1,0,1.,40); line(B,q,bow,[(0,63,2),(2,65,2),(4,64,8)],.17,-.1,0,1.,60); out(B)
# --- Celestia, The First Dawn. E flat, 90. Somebody has been awake all night, and now it is light.
q,B,out=piece('h_celestia',90,20); ch=[(39,51,55,58,63),(44,51,56,60,63),(48,51,55,60,63),(46,53,58,62,65)]; C_=[(0,67,2),(2,70,2),(4,72,3),(7,70,1),(8,67,2),(10,68,1),(11,67,1),(12,65,4)]
for i in range(20):
    c=ch[i%4]; T=i*4*q; lift=8<=i<16
    for s in range(8): put(B,harp(c[(0,2,3,4,3,2,4,3)[s]]+(12 if s else 0)),T+s*q/2,-.45+.12*s,.070)
    [put(B,bow(n,4*q+1.2,5.,1900 if lift else 1100),T,p,.065 if lift else .040) for n,p in zip(c[1:],(-.45,-.15,.15,.45))]; put(B,bow(c[0],4*q+.9,4.,500),T,0,.15)
    i%2==0 and put(B,bell(c[3]+24,5.),T+2*q,.35,.018)
    if i>=6: put(B,frame(.8),T,0,.20 if lift else .11); lift and (put(B,frame(1.),T+2*q,0,.15),put(B,frame(1.5),T+3.5*q,.2,.08))
line(B,q,horn,C_,.11,.1,-12,1.,0); line(B,q,bow,C_,.15,-.15,0,1.,16); line(B,q,horn,C_,.15,.1,0,1.,32); line(B,q,bow,[(a,m+5 if m<70 else m+3,d) for a,m,d in C_],.10,-.25,0,1.,32); line(B,q,horn,C_,.15,.1,0,1.,48); line(B,q,bow,[(0,67,3),(3,65,1),(4,63,9)],.13,-.1,0,1.,64); out(B)
# --- Eight Lights Home. F, 72. Eight small bells, one for each, and then a chord that is at home.
q,B,out=piece('homeward',72,24); ch=[(41,53,57,60,65),(48,52,55,60,67),(46,53,58,62,65),(41,53,57,60,65),(38,50,57,62,65),(46,53,58,62,65),(43,50,58,62,67),(48,55,58,64,67)]; H_=[(0,69,3),(3,67,1),(4,65,2),(6,67,2),(8,70,3),(11,69,1),(12,65,4),(16,65,2),(18,69,2),(20,70,2),(22,74,2),(24,72,3),(27,70,1),(28,67,4)]
for i in range(24):
    c=ch[i%8]; T=i*4*q; warm=8<=i<20
    for s in range(8): (i>=2) and put(B,harp(c[(0,2,3,4,3,2,3,1)[s]]+(12 if s%4 else 0)),T+s*q/2,-.45+.12*s,.060)
    [put(B,bow(n,4*q+1.5,4.8,1700 if warm else 950),T,p,.070 if warm else .040) for n,p in zip(c[1:],(-.45,-.15,.15,.45))]; put(B,bow(c[0],4*q+1.,4.,480),T,0,.17)
    if warm and i%2==0: put(B,horn(c[2],7.4*q),T,.3,.050)
line(B,q,bow,H_,.24,-.1,-12,1.,0); line(B,q,bow,H_,.18,-.1,0,1.,32); line(B,q,horn,H_[:7],.10,.25,-12,1.,64); line(B,q,bow,[(0,69,4),(4,67,4),(8,65,8)],.20,-.1,-12,1.,80)
for j,m in enumerate((77,79,81,84,86,84,81,77)): put(B,glass(m,5.),(40+j*4)*q,-.7+.2*j,.10)
out(B)
