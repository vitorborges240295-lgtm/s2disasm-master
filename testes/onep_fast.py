import pexpect,os,sys,re
rom,zone=sys.argv[1:3]
p=pexpect.spawn('/tmp/blab/release/blastem64-1.0.0/blastem',['-d','-r','U','-g',rom],encoding='utf-8',timeout=25,env={**os.environ,'DISPLAY':':91','SDL_AUDIODRIVER':'dummy'})
p.delaybeforesend=0

def cmd(s):
 p.sendline(s);p.expect_exact('> ');return p.before

def read():
 s=cmd('print/x [$fff600].b [$ffffd8].w [$fffe10].w [$fffe04].w [$fffe0c].l [$ffb008].w [$ffb00c].w [$ffb048].w [$ffb04c].w')
 vals=[int(x,16) for x in re.findall(r'\]\.[bwl]:\s*([0-9a-f]+)',s,re.I)];assert len(vals)==9,s
 return vals
try:
 p.expect_exact('> ');cmd('binddown "ui.set_speed.4"');cmd('bindup "ui.set_speed.4"');cmd('advance $3e48');cmd('advance $3e94');cmd('set [$ffff86].b 0');cmd('set [$fff605].b $80');cmd('advance $4248');cmd('set [$fffe10].w '+zone);cmd('advance $4902');cmd('binddown "ui.set_speed.4"');cmd('bindup "ui.set_speed.4"');cmd('frames 60'); prev=read();print('START',zone,prev,flush=True)
 cmd('binddown "gamepads.1.right"');cmd('binddown "gamepads.2.right"')
 for i in range(2):
  if i==4:cmd('bindup "gamepads.2.right"')
  if i==8:cmd('binddown "gamepads.2.right"')
  for pad in (1,2):cmd(f'binddown "gamepads.{pad}.a"')
  cmd('frames 25')
  for pad in (1,2):cmd(f'bindup "gamepads.{pad}.a"')
  cmd('frames 95'); cur=read(); n=(cur[3]-prev[3])&65535; v=(cur[4]-prev[4])&0xffffffff
  print(zone,i,n,v,*cur,flush=True);prev=cur
  if cur[0]!=12 or cur[2]!=int(zone[1:],16):break
except Exception as e:print('ERROR',str(e),flush=True)
finally:p.close(force=True)
