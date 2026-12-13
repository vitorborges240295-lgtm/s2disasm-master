"""Rebuild the MCZ 2P pattern cache from the project's Nemesis files."""
from pathlib import Path


def decode(data):
    header = int.from_bytes(data[:2], 'big')
    table = {}
    i = 2
    while data[i] != 255:
        spec = data[i]
        i += 1
        if spec & 128:
            color = spec & 15
        else:
            table[format(data[i], f'0{spec & 15}b')] = (1 + (spec >> 4), color)
            i += 1
    bits = ''.join(f'{b:08b}' for b in data[i+1:])
    nibbles = []
    pos = 0
    while len(nibbles) < (header & 32767) * 64:
        if bits.startswith('111111', pos):
            length = int(bits[pos+6:pos+9], 2) + 1
            pixel = int(bits[pos+9:pos+13], 2)
            pos += 13
        else:
            for width in range(1, 9):
                key = bits[pos:pos+width]
                if key in table:
                    length, pixel = table[key]
                    pos += width
                    break
            else:
                raise ValueError('Invalid Nemesis stream')
        nibbles.extend([pixel] * length)
    out = bytearray((a << 4) | b for a, b in zip(nibbles[::2], nibbles[1::2]))
    if header & 32768:
        for i in range(4, len(out)):
            out[i] ^= out[i-4]
    return out


if __name__ == '__main__':
    dest = Path(__file__).resolve().parent
    art = dest.parent / 'art' / 'nemesis'
    data = bytearray()
    for name, count in [('Mouse',20), ('Chicken',16), ('Explosion',68),
                        ('Bubbles',10), ('Super Sonic stars',14)]:
        part = decode((art / (name+'.nem')).read_bytes())
        if len(part) != count*32:
            raise ValueError(f'{name} has an unexpected size ({len(part)})')
        data += part
    (dest / 'mcz_art.bin').write_bytes(data)
    boss = bytearray()
    for i, count in enumerate((72, 12, 84, 102, 56)):
        part = decode((art / f'MCZ boss coop 16EB bank{i}.nem').read_bytes())
        if len(part) != count*32:
            raise ValueError(f'Unexpected size of boss bank {i}')
        boss += part
    (dest / 'mcz_boss.bin').write_bytes(boss)

    # Prepare exactly the live MCZ 2P pairs. No changes to layout or collisions.
    from gen_cpz2_foreground import decompress, interlace
    from struct import iter_unpack, pack, unpack_from
    maps = dest.parent / 'mappings'
    blocks = decompress(maps / '16x16' / 'MCZ.kos')
    chunks = decompress(maps / '128x128' / 'MCZ.kos')
    if len(chunks) != 32768 or len(blocks) > 6144:
        raise ValueError('Unexpected map size')
    table = bytearray()
    for word, in iter_unpack('>H', chunks):
        pair = unpack_from('>HH', blocks, (word & 0x3ff) * 8)
        left, right = map(interlace, pair)
        if word & 0x400:
            left, right = right, left
        flip = (word & 0xc00) << 1
        table += pack('>HH', left ^ flip, right ^ flip)
    (dest / 'mcz_fg0.bin').write_bytes(table[:0x8000])
    (dest / 'mcz_fg1.bin').write_bytes(table[0x8000:])
