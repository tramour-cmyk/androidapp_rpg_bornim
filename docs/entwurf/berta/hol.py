import sys
sys.path.insert(0,'tools/godot')
import kauf_cache as kc
K={'figur':'5a194b379baf453d0ed2','klassen':'6e26b3d13ecd53d2c192','leute':'42e7ca6be1a038e66161','kampf':'aece2360b56213115532','dorf':'e15722b857d18646babf'}
kc.SICHER='/nonexistent'
kc.kennung=lambda b:K[b]
sys.exit(kc.holen(['figur','dorf','klassen','leute','kampf']))
