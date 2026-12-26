import gzip,json,struct,numpy as np
A='/tmp/mh/ara/package/assets/'
T=dict(Float32Array='f4',Uint32Array='u4',Uint16Array='u2',Int16Array='i2',Uint8Array='u1')
def pack(p):
    b=open(A+p,'rb').read(); b=gzip.decompress(b) if b[:2]==b'\x1f\x8b' else b
    n=struct.unpack_from('<I',b,4)[0]; j=json.loads(b[8:8+n]); o=b[8+n:]
    return j['meta'],{a['name']:np.frombuffer(o,T[a['type']],a['length'],a['offset']) for a in j['arrays']}
