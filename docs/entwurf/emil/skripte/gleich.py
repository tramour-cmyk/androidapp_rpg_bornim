# gleich.py <stand1> <stand2>: Dateien byte-gleich?
import sys, os, hashlib
a, b = ['/home/user/st/' + x for x in sys.argv[1:3]]
n = g = 0
for f in sorted(os.listdir(a)):
    if not f.endswith(('.glb', '.json', '.npz')): continue
    n += 1
    pa, pb = os.path.join(a, f), os.path.join(b, f)
    if os.path.exists(pb) and hashlib.sha256(open(pa, 'rb').read()).digest() == hashlib.sha256(open(pb, 'rb').read()).digest(): g += 1
    else: print('ANDERS', f)
print('GLEICH %d von %d' % (g, n))
