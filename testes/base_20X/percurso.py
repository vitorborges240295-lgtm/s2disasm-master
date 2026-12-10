import pexpect,os,sys,re,csv
rom,scenario,out,act,limit=sys.argv[1:6]; phase=int(scenario); act=int(act); limit=int(limit)
p=pexpect.spawn('/tmp/blab/release/blastem64-1.0.0/blastem',['-d','-r','U','-g',rom],encoding='utf-8',timeout=20,env={**os.environ,'DISPLAY':':91','SDL_AUDIODRIVER':'dummy'})
p.delaybeforesend=0
held=[set(),set()]
def cmd(s):
 p.sendline(s);p.expect_exact('> ');return p.before
def controls(i,keys):
 keys=set(keys)
 for k in sorted(held[i]-keys):cmd(f'bindup "gamepads.{i+1}.{k}"')
 for k in sorted(keys-held[i]):cmd(f'binddown "gamepads.{i+1}.{k}"')
 held[i]=keys
fields='mode coop zone logic vint sx sy tx ty scx scy tcx tcy sr tr svx svy tvx tvy'.split()
addr='fff600.b ffffd8.w fffe10.w fffe04.w fffe0c.l ffb008.w ffb00c.w ffb048.w ffb04c.w ffee00.w ffee04.w ffee20.w ffee24.w ffb024.b ffb064.b ffb010.w ffb012.w ffb050.w ffb052.w'.split()
def read():
 s=cmd('print/x '+' '.join('[$'+a.split('.')[0]+'].'+a.split('.')[1] for a in addr));v=[int(x,16) for x in re.findall(r'\]\.[bwl]:\s*([0-9a-f]+)',s,re.I)];assert len(v)==len(fields),s
 return v
try:
 p.expect_exact('> ');cmd('binddown "ui.set_speed.4"');cmd('bindup "ui.set_speed.4"');cmd('advance $3e48');cmd('advance $3e94');cmd('set [$ffff86].b 1');cmd('set [$fff605].b $80');cmd('advance $4248');cmd(f'set [$fffe10].w ${act:x}');cmd('advance $4902');cmd('binddown "ui.set_speed.4"');cmd('bindup "ui.set_speed.4"');cmd('frames 60');prev=read(); print('START',scenario,prev,flush=True)
 with open(out,'w') as f:
  w=csv.writer(f);w.writerow(['step','input1','input2','dlogic','dvint']+fields);w.writerow([-1,'','',0,0]+prev);f.flush()
  last=[prev[5],prev[7]];stuck=[0,0]
  for i in range(limit):
   ks=[]
   for j in range(2):
    st=stuck[j]; direction='right'
    if (phase==2 and j==1 and i%40<12) or (phase==3 and j==0 and i%50<10): direction='left'
    if st>=3 and st%8 in (3,4):direction='left'
    if phase==1 and j==1 and i%32<12: k=[]
    elif st>=4 and st%8==5:k=['down','a']
    elif st>=4 and st%8==6:k=['down']
    else:
     k=[direction]
     if (i+j*phase)% (2 if st>=2 else 3+phase%2)==0:k+=['a']
    ks.append(k);controls(j,k)
   cmd('frames 30');cur=read();n=(cur[3]-prev[3])&65535;v=(cur[4]-prev[4])&0xffffffff
   w.writerow([i,'+'.join(ks[0]),'+'.join(ks[1]),n,v]+cur);f.flush()
   if i%10==0 or n<v-2: print(i,n,v,'xy',cur[5:9],'cam',cur[9:13],flush=True)
   if cur[0]!=12 or cur[2]!=act or n>100 or v>100:print('END',cur,flush=True);break
   for j in range(2):
    x=cur[5+j*2];stuck[j]=stuck[j]+1 if abs(x-last[j])<12 else 0;last[j]=x
   prev=cur
except Exception as e:print('ERROR',repr(e),flush=True);raise
finally:p.close(force=True)
