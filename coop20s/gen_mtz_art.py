"""Rebuild the two animal banks for the split-screen Metropolis queue."""
from pathlib import Path
from gen_mcz_art import decode

if __name__ == '__main__':
    dest = Path(__file__).resolve().parent
    art = dest.parent / 'art' / 'nemesis'
    data = b''.join(decode((art / (s+'.nem')).read_bytes()) for s in ['Monkey','Eagle'])
    assert len(data) == (20+16)*32
    (dest/'mtz_art.bin').write_bytes(data)
