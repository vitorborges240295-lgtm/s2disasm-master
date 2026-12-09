from pathlib import Path
import re,struct,hashlib
p=Path('s2built.bin'); data=bytearray(p.read_bytes()); h=Path('s2.h').read_text()
def sym(s):
    return int(re.search(r'\b'+s+r'\b[^\n]*?0x([0-9a-fA-F]+)',h).group(1),16)
struct.pack_into('>H',data,sym('movewZ80CompSize')+2,sym('comp_z80_size'))
struct.pack_into('>I',data,0x1A4,len(data)-1)
struct.pack_into('>H',data,0x18E,sum(x[0] for x in struct.iter_unpack('>H',data[0x200:]))&0xffff)
p.write_bytes(data)
print('SHA-256:',hashlib.sha256(data).hexdigest())
