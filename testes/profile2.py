exec(open('/tmp/blab/stress.py').read().split('try:\n p.expect_exact')[0])
try:
 p.expect_exact('> ');cmd('advance $3e48');cmd('advance $3e94');cmd('set [$ffff86].b 1');cmd('set [$fff605].b $80');cmd('advance $4248');cmd('set [$fffe10].w '+zone);cmd('advance $4902');cmd('binddown "ui.set_speed.4"');cmd('bindup "ui.set_speed.4"');cmd('frames 60');cmd('binddown "gamepads.1.right"');cmd('binddown "gamepads.2.right"')
 for i in range(3):
  for pad in (1,2):cmd(f'binddown "gamepads.{pad}.a"')
  cmd('frames 25')
  for pad in (1,2):cmd(f'bindup "gamepads.{pad}.a"')
  cmd('frames 95')
 print('STATE',read(),flush=True)
 for i in range(2):
  samples=[]
  for a in (0x4910,0x4928,0x492e,0x493c,0x4940,0x4944,0x494a,0x4958,0x4960,0x4970,0x4976,0x497c,0x4902):
   cmd(f'advance ${a:x}');s=cmd('print cycle');
   m=re.search(r'cycle:\s*(\d+)',s);assert m,s
   samples.append((hex(a),int(m.group(1))))
  print(i,samples,flush=True)
except Exception as e:print('ERROR',str(e),flush=True)
finally:p.close(force=True)
