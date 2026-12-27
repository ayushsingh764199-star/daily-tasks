"""Round portraits for the corner of the screen, cut from the kit's hero pictures, in the frame of Kael's portrait."""
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
K='/home/claude/kit/x/The_Exiled_Realms_Claude_Development_Kit/09_Art_References/heroes/'; U='/home/claude/daily-tasks/exiled-realms-godot/ui/kit/'
m=Image.open(K+'01_male_heroes_realistic.png').convert('RGB'); f=Image.open(K+'02_female_heroes_realistic.png').convert('RGB'); k=Image.open(U+'kael.png'); a=np.asarray(k.split()[3])
R=108
for n,(im,x,y,s) in dict(draven=(m,626,142,72),ragnar=(m,1050,62,62),azrael=(m,1466,132,72),seraphina=(f,340,168,66),lyra=(f,652,186,62),ravenna=(f,998,198,64),celestia=(f,1378,204,64)).items():
    y=max(y,s); c=im.crop((x-s,y-s,x+s,y+s)).resize((2*R+8,2*R+8),Image.LANCZOS).filter(ImageFilter.UnsharpMask(2,60,2)); o=k.copy(); q=Image.new('L',(2*R+8,)*2,0); ImageDraw.Draw(q).ellipse((4,4,2*R+3,2*R+3),fill=255); q=q.filter(ImageFilter.GaussianBlur(1)); o.paste(c,(128-R-4,128-R-4),q); o.putalpha(k.split()[3]); o.save(U+n+'.png')
