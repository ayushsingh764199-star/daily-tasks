"""Plants for the whole land, packed eight bytes each and sorted into 16 metre squares."""
import json,ctypes as C,numpy as np
J=json.load(open('/home/claude/er_raw/world.json')); B=np.memmap('/home/claude/er_raw/world.bin',np.uint8); g=lambda a:np.frombuffer(B[a[0]:a[0]+a[1]*4],np.float32).copy()
h,w=g(J['h']),g(J['w']); s=np.array([[q['x'],q['z'],q.get('r') or 0,q.get('hx',0),q.get('hz',0),q.get('c',1),q.get('s',0)] for q in J['solids']],np.float32); M=2500000; out=np.zeros((M,8),np.uint8); cell=np.zeros(M,np.int32)
P=lambda a,t:a.ctypes.data_as(C.POINTER(t)); n=C.CDLL('/home/claude/er_src/meadow.so').meadow(P(h,C.c_float),P(w,C.c_float),P(s,C.c_float),len(s),P(out,C.c_uint8),P(cell,C.c_int32),M)
out,cell=out[:n],cell[:n]; o=np.random.default_rng(1).permutation(n); o=o[np.argsort(cell[o],kind='stable')]; cnt=np.bincount(cell,minlength=2304).astype(np.int32)
open('/home/claude/er_raw/plants.bin','wb').write(cnt.tobytes()+out[o].tobytes()); print('plants',n,'in',(cnt>0).sum(),'squares, most',cnt.max(),'kinds',np.bincount(out[:,5]&7))
