"""Rebuild the uncompressed Oil Ocean split-screen tile bank."""
from pathlib import Path
from gen_mcz_art import decode

dest = Path(__file__).resolve().parent
cache = bytearray()
for name, count in [
    ('Button.nem', 16),
    ('Spikes.nem', 8),
    ('Long horizontal spike.nem', 8),
    ('Diagonal spring.nem', 32),
    ('Vertical spring.nem', 20),
    ('Horizontal spring.nem', 12),
    ('OOZ Aquis 2P16OW.nem', 54),
    ('OOZ Octus 2P16OW.nem', 58),
    ('Pecky 2P16RQ.nem', 24),
    ('Rocky 2P16RQ Main6.nem', 12),
    ('Rocky 2P16RQ Extra6.nem', 2),
    ('Rocky 2P16RQ Extra7.nem', 2),
    ('OOZ_Boss_2P_16QO.nem', 218),
]:
    part = decode((dest.parent / 'art' / 'nemesis' / name).read_bytes())
    if len(part) != count*32:
        raise ValueError(f'Unexpected size for {name}')
    cache += part
(dest / 'ooz_art.bin').write_bytes(cache)

# Generate both directions of the interlaced mappings. The two extra
# bytes per frame and the frame table keep all original offsets intact.
from struct import pack
import re

def make_bank(files, mirror):
    buf = bytearray()
    for path in files:
        for line in path.read_text(encoding='latin1').splitlines():
            line = line.partition(';')[0].strip()
            if line.startswith('mappingsTableEntry.w') or line.endswith('spriteHeader'):
                index = 0
                buf += bytes(2)
            elif line.startswith('spritePiece2P'):
                x, y, w, h, _, _, _, _, _, tile, fx, fy, pal, prio = (
                    int(s) for s in line.split(None, 1)[1].split(','))
                index += 1
                if mirror:
                    x = -x - w * 8
                    fx ^= 1
                attr = tile | (fx << 11) | (fy << 12) | (pal << 13) | (prio << 15)
                size = ((w-1) << 2) | ((h-1) >> 1)
                if not (-64 <= x <= 64 and 1 <= index <= 44):
                    raise ValueError(f'Unsupported geometry in {path}')
                buf += pack('>hBBHh', y, size, index, attr, x+64)
    return buf

asm = (dest.parent / 's2.asm').read_text(encoding='latin1')
files = [dest.parent / s for s in re.findall(r'include\s+"(mappings/sprite/OOZ_[^"]+16OW\.asm)"', asm)]
if len(files) != 17:
    raise ValueError('Unexpected mapping file count')
for i, group in enumerate((files[:6],files[6:])):
    for mirror in (0,1):
        buf = make_bank(group, mirror)
        if len(buf) != (0x12bc, 0xdb0)[i]:
            raise ValueError(f'Unexpected sprite bank {i} size {len(buf)}')
        (dest / f'ooz_map{i}{mirror}.bin').write_bytes(buf)
