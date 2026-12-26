"""Frames, buttons and icons for the game's screens. Everything is drawn at twice its size on screen."""
import cairocffi as C, numpy as np, cv2, math, os
O='/home/claude/er/ui/kit/'; os.makedirs(O,exist_ok=True)
rgb=lambda h,a=1:tuple(int(h[i:i+2],16)/255 for i in(0,2,4))+(a,)
GOLD='c9a263'; LITE='f0d9a4'; DARK='6d5330'; INK='ece4d2'
def new(w,h): s=C.ImageSurface(C.FORMAT_ARGB32,w,h); return s,C.Context(s)
def grain(s,k=7,seed=1):
    w,h=s.get_width(),s.get_height(); a=np.frombuffer(s.get_data(),np.uint8).reshape(h,w,4).astype(np.float32); r=np.random.default_rng(seed); n=cv2.GaussianBlur(r.normal(0,1,(h,w)).astype(np.float32),(0,0),.8)*k+cv2.GaussianBlur(r.normal(0,1,(h,w)).astype(np.float32),(0,0),9)*k*5; al=a[...,3:]/255; a[...,:3]=np.clip(a[...,:3]+n[...,None]*al,0,a[...,3:]); return a.astype(np.uint8)
def save(s,n,k=0,seed=1):
    a=grain(s,k,seed) if k else np.frombuffer(s.get_data(),np.uint8).reshape(s.get_height(),s.get_width(),4).copy(); al=a[...,3:].astype(np.float32); c=np.where(al>0,a[...,:3]*255./np.maximum(al,1),0); cv2.imwrite(O+n+'.png',np.dstack([c,al]).clip(0,255).astype(np.uint8))
def cut(c,x,y,w,h,q): # a rectangle with stepped-in corners
    c.move_to(x+q,y); c.line_to(x+w-q,y); c.line_to(x+w-q,y+q*.45); c.line_to(x+w-q*.45,y+q*.45); c.line_to(x+w-q*.45,y+q); c.line_to(x+w,y+q); c.line_to(x+w,y+h-q); c.line_to(x+w-q*.45,y+h-q); c.line_to(x+w-q*.45,y+h-q*.45); c.line_to(x+w-q,y+h-q*.45); c.line_to(x+w-q,y+h); c.line_to(x+q,y+h); c.line_to(x+q,y+h-q*.45); c.line_to(x+q*.45,y+h-q*.45); c.line_to(x+q*.45,y+h-q); c.line_to(x,y+h-q); c.line_to(x,y+q); c.line_to(x+q*.45,y+q); c.line_to(x+q*.45,y+q*.45); c.line_to(x+q,y+q*.45); c.close_path()
def metal(x0,y0,x1,y1,a=1): g=C.LinearGradient(x0,y0,x1,y1); [g.add_color_stop_rgba(t,*rgb(h,a)) for t,h in((0,LITE),(.3,GOLD),(.55,DARK),(.8,GOLD),(1,DARK))]; return g
def gem(c,x,y,r,col=GOLD): c.move_to(x,y-r); c.line_to(x+r,y); c.line_to(x,y+r); c.line_to(x-r,y); c.close_path(); c.set_source_rgba(*rgb('1a140c')); c.fill_preserve(); c.set_source(metal(x-r,y-r,x+r,y+r)); c.set_line_width(2.5); c.stroke(); c.move_to(x,y-r*.45); c.line_to(x+r*.45,y); c.line_to(x,y+r*.45); c.line_to(x-r*.45,y); c.close_path(); c.set_source_rgba(*rgb(col)); c.fill()
def frame(n,w,h,q,top,bot,line=1,gems=True,alpha=.95,k=5,inner=True,edge=None):
    s,c=new(w,h); m=9; cut(c,m,m,w-2*m,h-2*m,q); g=C.LinearGradient(0,m,0,h-m); g.add_color_stop_rgba(0,*rgb(top,alpha)); g.add_color_stop_rgba(1,*rgb(bot,alpha)); c.set_source(g); c.fill()
    c.new_path(); [(cut(c,m+i,m+i,w-2*m-2*i,h-2*m-2*i,q),c.set_line_width(i*2),c.set_source_rgba(0,0,0,.13),c.stroke()) for i in(12,8,4)]
    if line:
        cut(c,m,m,w-2*m,h-2*m,q); c.set_source(metal(0,0,w,h) if edge is None else metal(0,0,w,h)); c.set_line_width(3*line); c.stroke()
        if inner: cut(c,m+8,m+8,w-2*m-16,h-2*m-16,q*.8); c.set_source_rgba(*rgb(GOLD,.30)); c.set_line_width(1.5); c.stroke()
    if gems: [gem(c,x,y,8) for x in(m+q*.45+1,w-m-q*.45-1) for y in(m+q*.45+1,h-m-q*.45-1)]
    save(s,n,k)
frame('panel',192,192,40,'1d1c20','111114'); frame('card',128,128,18,'26242a','19181c',.7,False,.92,4,False)
frame('btn',160,112,15,'2f2b2c','1b191b',1,False,.98,4); frame('btn_down',160,112,15,'1a1818','2c2626',1,False,1,4); frame('btn_main',160,112,15,'8f2f26','4f1713',1,False,1,5); frame('btn_off',160,112,15,'1c1b1d','161517',.5,False,.8,3,False)
frame('hint',160,112,26,'1a1a1fe'[:6],'0d0d10',1,False,.86,3)
s,c=new(64,64); c.rectangle(0,0,64,64); c.set_source_rgba(*rgb('0b0a0c',.9)); c.fill(); c.set_source_rgba(*rgb(DARK)); c.set_line_width(4); c.rectangle(2,2,60,60); c.stroke(); c.set_source_rgba(*rgb(GOLD,.55)); c.set_line_width(1.5); c.rectangle(1,1,62,62); c.stroke(); save(s,'bar')
for n,a,b in(('fill_hp','c8443a','6e1714'),('fill_mana','5d8fce','25467c'),('fill_stam','b3bd62','5f6a2a'),('fill_xp','e0b867','8a6630')):
    s,c=new(32,32); g=C.LinearGradient(0,0,0,32); g.add_color_stop_rgba(0,*rgb(a)); g.add_color_stop_rgba(.45,*rgb(a)); g.add_color_stop_rgba(1,*rgb(b)); c.set_source(g); c.paint(); c.set_source_rgba(1,1,1,.22); c.rectangle(0,3,32,6); c.fill(); save(s,n)
def disc(n,R,a,b,ring=1.,lines=True,al=.80):
    S=R*2; s,c=new(S,S); r=R-6; g=C.RadialGradient(R,R*.72,R*.1,R,R,r); g.add_color_stop_rgba(0,*rgb(a,al)); g.add_color_stop_rgba(1,*rgb(b,al)); c.arc(R,R,r,0,7); c.set_source(g); c.fill(); c.arc(R,R,r-1,0,7); c.set_source(metal(R*.3,0,R*1.6,S)); c.set_line_width(5*ring); c.stroke(); c.arc(R,R,r-R*.085,0,7); c.set_source_rgba(*rgb(GOLD,.28)); c.set_line_width(1.6); c.stroke()
    if lines:
        for k in range(4): q=k*math.pi/2+math.pi/4; gem(c,R+math.cos(q)*(r-1),R+math.sin(q)*(r-1),R*.052)
    save(s,n)
disc('disc',128,'33302f','131215'); disc('disc_main',160,'8a3a28','2a0e0a',1.15); disc('disc_on',128,'6d5426','241a0c',1.1); disc('disc_down',128,'6a3524','35140e'); disc('stick',160,'26252a','0f0f12',.8,True,.42); disc('nub',96,'d8cdb4','8c8068',1,False,.92)
disc('menu_btn',88,'33302f','131215',1,False,.85); im=cv2.imread(O+'menu_btn.png',-1)
for y in(64,88,112): cv2.line(im,(56,y),(120,y),(164,217,240,255),9,cv2.LINE_AA)
cv2.imwrite(O+'menu_btn.png',im)
s,c=new(256,256); c.arc(128,128,112,0,7); c.set_source(metal(20,0,230,256)); c.set_line_width(13); c.stroke(); c.arc(128,128,120,0,7); c.set_source_rgba(0,0,0,.55); c.set_line_width(4); c.stroke(); c.arc(128,128,104,0,7); c.set_source_rgba(0,0,0,.6); c.set_line_width(4); c.stroke(); [gem(c,128+math.cos(q)*112,128+math.sin(q)*112,13) for q in(math.pi/2,0,math.pi,-math.pi/2)]; save(s,'ring')
s,c=new(640,40) # a divider with a stone in the middle
for q in(-1,1):
    g=C.LinearGradient(320,0,320+q*300,0); g.add_color_stop_rgba(0,*rgb(GOLD)); g.add_color_stop_rgba(1,*rgb(GOLD,0)); c.set_source(g); c.set_line_width(2.5); c.move_to(320+q*22,20); c.line_to(320+q*300,20); c.stroke(); c.set_line_width(1.3); c.move_to(320+q*36,27); c.line_to(320+q*190,27); c.stroke(); gem(c,320+q*40,20,5)
gem(c,320,20,12); save(s,'rule')
# the hero's portrait, from the approved picture
im=cv2.imread('/home/claude/er/art/h_kael.jpg'); print('kael art',im.shape); h,w=im.shape[:2]; z=int(w*.42); x0=int(w*.5-z/2); y0=int(h*.02); f=cv2.resize(im[y0:y0+z,x0:x0+z],(256,256),interpolation=cv2.INTER_CUBIC).astype(np.float32); f=np.clip(f*1.35+6,0,255); yy,xx=np.mgrid[0:256,0:256]; d=np.hypot(xx-127.5,yy-127.5); al=np.clip(122-d,0,1)*255; cv2.imwrite(O+'kael.png',np.dstack([f*np.clip(1.25-d/170,.4,1)[...,None],al]).clip(0,255).astype(np.uint8))
# --- icons, 96 px, one hand and one weight
def icon(n,fn,col=LITE,fill=True):
    s,c=new(96,96); c.scale(4,4); c.set_line_width(1.5); c.set_line_join(C.LINE_JOIN_ROUND); c.set_line_cap(C.LINE_CAP_ROUND); g=C.LinearGradient(0,2,0,22); g.add_color_stop_rgba(0,*rgb(LITE if col==LITE else col)); g.add_color_stop_rgba(1,*rgb(GOLD if col==LITE else col)); c.set_source(g); fn(c); save(s,n)
def poly(c,*p): c.move_to(*p[0]); [c.line_to(*q) for q in p[1:]]; c.close_path()
def coin(c): c.set_source_rgba(*rgb('e2b657')); c.arc(12,12,9,0,7); c.fill(); c.set_source_rgba(*rgb('8f6420')); c.arc(12,12,9,0,7); c.set_line_width(1.3); c.stroke(); c.arc(12,12,6.3,0,7); c.stroke(); poly(c,(12,8),(15,12),(12,16),(9,12)); c.fill()
def dia(c): c.set_source_rgba(*rgb('4b8fd6')); poly(c,(6,5),(18,5),(22,10),(12,21),(2,10)); c.fill(); c.set_source_rgba(*rgb('a9d6ff')); poly(c,(6,5),(9,10),(2,10)); c.fill(); poly(c,(9,10),(12,5),(15,10)); c.fill(); c.set_source_rgba(*rgb('2a5c9a')); poly(c,(15,10),(22,10),(12,21)); c.fill()
def ore(c): c.set_source_rgba(*rgb('6d6a70')); poly(c,(3,15),(6,7),(13,4),(20,8),(21,16),(14,20),(6,19)); c.fill(); c.set_source_rgba(*rgb('a4a0a8')); poly(c,(6,7),(13,4),(12,11)); c.fill(); c.set_source_rgba(*rgb('ff8a3c')); [ (c.arc(x,y,r,0,7),c.fill()) for x,y,r in((9,14,1.8),(16,12,1.5),(14,17,1.2))]
icon('coin',coin); icon('diamond',dia); icon('ore',ore)
def heart(c): c.move_to(12,20); c.curve_to(2,13,2,5,7.5,5); c.curve_to(10,5,12,7.5,12,8.5); c.curve_to(12,7.5,14,5,16.5,5); c.curve_to(22,5,22,13,12,20); c.fill()
icon('heart',heart,'d4584a')
def blade(c): poly(c,(20.5,3.5),(19,8.5),(9.5,17),(7,14.5),(15.5,5)); c.fill(); c.move_to(5,12.5); c.line_to(11.5,19); c.stroke(); c.set_line_width(2.4); c.move_to(7.5,16.5); c.line_to(4,20); c.stroke()
icon('blade',blade)
def shield(c): c.move_to(12,2.5); c.line_to(20,5.5); c.curve_to(20,14,17,19,12,21.5); c.curve_to(7,19,4,14,4,5.5); c.close_path(); c.fill(); c.set_operator(C.OPERATOR_CLEAR); c.set_line_width(1.3); c.move_to(12,5); c.line_to(12,19); c.move_to(6.5,10); c.line_to(17.5,10); c.stroke()
icon('armour',shield)
def mapi(c): poly(c,(3,6),(9,3.5),(15,6),(21,3.5),(21,18),(15,20.500),(9,18),(3,20.500)); c.stroke(); c.move_to(9,3.5); c.line_to(9,18); c.move_to(15,6); c.line_to(15,20.500); c.stroke()
icon('map',mapi)
def book(c): c.move_to(12,6); c.curve_to(9,4,5,4,3,5); c.line_to(3,19); c.curve_to(5,18,9,18,12,20); c.curve_to(15,18,19,18,21,19); c.line_to(21,5); c.curve_to(19,4,15,4,12,6); c.line_to(12,20); c.stroke()
icon('stories',book)
def scroll(c): c.move_to(7,4); c.line_to(18,4); c.line_to(18,17); c.stroke(); c.move_to(7,4); c.curve_to(4,4,4,8,7,8); c.line_to(7,20); c.line_to(18,20); c.curve_to(21,20,21,16.5,18,16.5); c.stroke(); [ (c.move_to(9.5,y),c.line_to(15.5,y),c.stroke()) for y in(9,12,15)]
icon('journal',scroll)
def gear(c):
    for k in range(8): q=k*math.pi/4; c.set_line_width(3.4); c.move_to(12+math.cos(q)*6,12+math.sin(q)*6); c.line_to(12+math.cos(q)*8.7,12+math.sin(q)*8.7); c.stroke()
    c.set_line_width(3); c.arc(12,12,5.2,0,7); c.stroke()
icon('settings',gear)
def helm(c): c.move_to(5,21); c.line_to(5,11); c.curve_to(5,1,19,1,19,11); c.line_to(19,21); c.line_to(14,21); c.line_to(13,13.5); c.line_to(16.500,11); c.line_to(16.5,9.5); c.line_to(7.5,9.5); c.line_to(7.5,11); c.line_to(11,13.5); c.line_to(10,21); c.close_path(); c.fill()
icon('hero',helm)
def cross(c): c.set_line_width(2.6); c.move_to(6,6); c.line_to(18,18); c.move_to(18,6); c.line_to(6,18); c.stroke()
icon('close',cross)
def sun(c): c.arc(12,12,4.4,0,7); c.fill(); [ (c.move_to(12+math.cos(k*math.pi/4)*7,12+math.sin(k*math.pi/4)*7),c.line_to(12+math.cos(k*math.pi/4)*10,12+math.sin(k*math.pi/4)*10),c.stroke()) for k in range(8)]
icon('sun',sun)
def moon(c): c.arc(11,12,9,0,7); c.fill(); c.set_operator(C.OPERATOR_CLEAR); c.arc(15.8,9.2,7.6,0,7); c.fill()
icon('moon',moon,'c8d6f0')
def bed(c): c.move_to(3,7); c.line_to(3,19); c.move_to(3,15.5); c.line_to(21,15.5); c.line_to(21,19); c.stroke(); c.arc(7,11.8,2,0,7); c.fill(); poly(c,(10,10.500),(18,10.500),(21,14),(10,14)); c.fill()
icon('bed',bed)
def anvil(c): poly(c,(2.5,8),(8,8),(8,6),(21.5,6),(21.5,9),(16,12.500),(15,16),(18,19),(6,19),(9,16),(9,12.5),(5,11)); c.fill()
icon('forge',anvil)
def quest(c): poly(c,(12,2),(16,10),(12,22),(8,10)); c.fill()
icon('quest',quest)
def paper(c): c.rectangle(5,3,14,18); c.stroke(); c.arc(12,5.5,1.3,0,7); c.fill(); [ (c.move_to(8,y),c.line_to(16,y),c.stroke()) for y in(10,13.500,17)]
icon('work',paper)
def pot(c): c.set_source_rgba(*rgb('d4584a')); c.arc(12,14.5,6,0,7); c.fill(); c.set_source_rgba(*rgb(LITE)); c.arc(12,14.5,6.6,-1.1,math.pi+1.1); c.line_to(9.500,4); c.line_to(14.500,4); c.close_path(); c.stroke()
icon('health_small',pot)
def pot2(c): c.set_source_rgba(*rgb('4b8fd6')); c.arc(12,14.5,6,0,7); c.fill(); c.set_source_rgba(*rgb(LITE)); c.arc(12,14.5,6.6,-1.1,math.pi+1.1); c.line_to(9.500,4); c.line_to(14.500,4); c.close_path(); c.stroke()
icon('mana_small',pot2)
def people(c): c.arc(8.500,8,3.300,0,7); c.fill(); c.arc(16.500,9.500,2.700,0,7); c.fill(); c.move_to(2,20); c.curve_to(2,12,15,12,15,20); c.close_path(); c.fill(); c.move_to(16.200,20); c.line_to(22,20); c.curve_to(22,14.500,17.500,13,15.200,14.200); c.curve_to(16.200,16,16.300,18,16.200,20); c.fill()
icon('people',people)
def horse(c): c.move_to(7,21); c.curve_to(7,17,8,15,10,13); c.curve_to(8,13.6,6.7,14.6,5.4,14.4); c.curve_to(3.6,14.2,3.2,12.6,4,11.6); c.line_to(8.2,6.6); c.line_to(9,3); c.line_to(11.4,5.2); c.curve_to(16,6,19.500,10,19.500,15); c.line_to(19.500,21); c.close_path(); c.fill()
icon('horse',horse)
def bang(c): poly(c,(9.5,2),(14.5,2),(13.3,14.5),(10.7,14.5)); c.fill(); poly(c,(12,16.5),(14.6,19.2),(12,22),(9.4,19.2)); c.fill()
icon('ask',bang)
def bag(c): c.move_to(8,8); c.curve_to(8,2,16,2,16,8); c.stroke(); poly(c,(5,8),(19,8),(20.5,21),(3.5,21)); c.fill(); c.set_operator(C.OPERATOR_CLEAR); c.set_line_width(1.3); c.move_to(4.5,12.5); c.line_to(19.5,12.5); c.stroke(); c.arc(12,14,1.6,0,7); c.fill()
icon('bag',bag)
def charm(c): c.move_to(12,2); c.line_to(12,8); c.stroke(); c.arc(12,14.5,6.2,0,7); c.stroke(); poly(c,(12,10.5),(15,14.5),(12,18.5),(9,14.5)); c.fill()
icon('charm',charm)
def stone(c): poly(c,(6,21),(7.5,7),(10,7),(10,21)); c.fill(); poly(c,(14,21),(14,7),(16.5,7),(18,21)); c.fill(); c.rectangle(5.5,3.5,13,3); c.fill(); c.set_source_rgba(*rgb('ff9a4a')); c.arc(12,14,2,0,7); c.fill()
icon('stone',stone)
def cam_(c): c.rectangle(3,8,18,11.5); c.stroke(); c.rectangle(8,5,8,3); c.fill(); c.arc(12,13.7,3.6,0,7); c.stroke()
icon('camera',cam_)
def fishi(c): c.move_to(3,12); c.curve_to(7,5,14,5,17,12); c.curve_to(14,19,7,19,3,12); c.fill(); poly(c,(16,12),(21.5,7),(21.5,17)); c.fill(); c.set_operator(C.OPERATOR_CLEAR); c.arc(7.5,10.8,1.1,0,7); c.fill()
icon('fish',fishi)
def star(c): poly(c,*[(12+(9.5 if k%2==0 else 4)*math.sin(k*math.pi/5),12.5-(9.5 if k%2==0 else 4)*math.cos(k*math.pi/5)) for k in range(10)]); c.fill()
icon('deed',star)
def trail(c): c.move_to(4,20); c.curve_to(6,10,12,5,21,3); c.curve_to(15,9,11,13,4,20); c.fill()
icon('trail',trail)
F=[]
for f in sorted(os.listdir(O)):
    if f.endswith('.png'):
        a=cv2.imread(O+f,-1); h,w=a.shape[:2]; z=min(1,190/max(h,w)); a=cv2.resize(a,None,fx=z,fy=z,interpolation=cv2.INTER_AREA); b=np.full((200,200,3),(80,95,90),np.uint8); al=a[...,3:]/255.; h,w=a.shape[:2]; b[:h,:w]=(a[...,:3]*al+b[:h,:w]*(1-al)).astype(np.uint8); F.append(b)
while len(F)%10: F.append(F[0]*0)
cv2.imwrite('/tmp/s/sheet.jpg',np.vstack([np.hstack(F[i:i+10]) for i in range(0,len(F),10)]))
