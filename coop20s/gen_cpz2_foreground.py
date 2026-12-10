"""Generate the 2P foreground lookup from the original CPZ source mappings."""

from pathlib import Path
from struct import iter_unpack, pack_into, unpack_from


def decompress(path):
    data = iter(path.read_bytes())
    mask = next(data) | next(data) << 8
    remaining = 16
    output = bytearray()

    def bit():
        nonlocal mask, remaining
        result = mask & 1
        mask >>= 1
        remaining -= 1
        if remaining == 0:
            mask = next(data) | next(data) << 8
            remaining = 16
        return result

    while True:
        if bit():
            output.append(next(data))
            continue
        if bit():
            low = next(data)
            high = next(data)
            offset = ((high & 0xF8) << 5 | low) - 0x2000
            length = (high & 7) + 2
            if length == 2:
                extended = next(data)
                if extended == 0:
                    return output
                if extended == 1:
                    continue
                length = extended + 1
        else:
            length = (bit() << 1 | bit()) + 2
            offset = next(data) - 0x100
        for _ in range(length):
            output.append(output[offset])


def interlace(word):
    return (word & 0xF800) | ((word & 0x7FF) >> 1)


def main():
    output_dir = Path(__file__).resolve().parent
    mappings = output_dir.parent / 'mappings'
    blocks = decompress(mappings / '16x16' / 'CPZ_DEZ_2P_16GO.kos')
    chunks = decompress(mappings / '128x128' / 'CPZ_DEZ_2P_16GB.kos')
    count = len(blocks) // 8
    if len(blocks) % 8 or len(chunks) != 0x8000 or count > 0x2C0:
        raise ValueError('CPZ source mappings exceed the foreground table reservation')
    if any((word & 0x3FF) >= count for word, in iter_unpack('>H', chunks)):
        raise ValueError('CPZ chunk refers to a missing block')
    pairs = bytearray(0x3000 + 4 * count)
    for flip in range(4):
        mask = flip << 11
        for index in range(count):
            left, right = map(interlace, unpack_from('>HH', blocks, index * 8))
            if flip & 1:
                left, right = right, left
            pack_into('>HH', pairs, flip * 0x1000 + index * 4, left ^ mask, right ^ mask)
    (output_dir / 'cpz2_foreground_pairs.bin').write_bytes(pairs)
    # CPZ's rotating block animation changes chunks $EA–$ED and $FA–$FD.
    # The streamer reads all chunks from $EA upward from live RAM.
    frozen = bytearray()
    for word, in iter_unpack('>H', chunks[:0xEA * 0x80]):
        index = (word & 0xFFF) * 4
        frozen.extend(pairs[index:index + 4])
    (output_dir / 'cpz2_foreground_chunks.bin').write_bytes(frozen)


if __name__ == '__main__':
    main()
