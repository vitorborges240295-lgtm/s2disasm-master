from pathlib import Path
import re
p=Path('/tmp/sonicbuild/coop20s/fps_lab.asm');s=Path('/tmp/blab/fps_lab_20X.asm').read_text();assert s==p.read_text();
# Conservative bound for all possible byte collision widths (0..255), player box width 16.
# Directly resume scan on impossible X overlap, maintaining live memory and order.
for i in range(112):
 k=f'CoopFPS_Hit{i}:\n    lea (Dynamic_Object_RAM+{i}*object_size).w,a1'
 nxt='CoopFPS_NoContact' if i==111 else (f'CoopFPS_Group{(i+1)//4}' if i%4==3 else f'CoopFPS_Test{i+1}')
 v=f'''CoopFPS_Hit{i}:
    move.w (Dynamic_Object_RAM+{i}*object_size+x_pos).w,d1
    sub.w d2,d1
    addi.w #255,d1
    cmpi.w #526,d1
    bhi.w {nxt}
    lea (Dynamic_Object_RAM+{i}*object_size).w,a1'''
 assert s.count(k)==1;s=s.replace(k,v)
# branch distances to local labels may now exceed byte range, use word branches
s=re.sub(r'bne\.s (CoopFPS_Hit\d+)',r'bne.w \1',s)
p.write_text(s)
