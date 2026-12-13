set -x
cd ~
(apt-get install -y -qq mesa-vulkan-drivers xvfb libxi6 libxxf86vm1 libxfixes3 libxrender1 libgl1 libsm6 libxkbcommon0 >/dev/null 2>&1 || (apt-get update -qq && apt-get install -y -qq mesa-vulkan-drivers xvfb libxi6 libxxf86vm1 libxfixes3 libxrender1 libgl1 libsm6 libxkbcommon0 >/dev/null 2>&1)) && echo APT OK
[ -x ~/bl/bin/python ] || { uv venv -p 3.13 ~/bl && timeout 900 uv pip install -p ~/bl/bin/python bpy==5.2.3 numpy==2.5.5 pillow==13.0.0 && echo BPY OK; }
ls -la ~/godot/godot && ~/godot/godot --version
cd /home/user/androidapp_rpg_bornim && python3 -c "
import sys; sys.path.insert(0,'tools/godot'); import bau_am_rechner as b; b.laden(); print('LADEN OK')"
ls /home/user/bornim-kaufmodelle/anhang
