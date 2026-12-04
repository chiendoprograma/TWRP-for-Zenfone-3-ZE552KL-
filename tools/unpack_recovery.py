#!/usr/bin/env python3
"""Extrai kernel, dt e parametros de um recovery.img (boot image header v0).

Uso: unpack_recovery.py stock/recovery.img device/asus/Z012D/prebuilt
Gera: Image.gz-dtb, dt.img (se existir) e params.mk
"""
import struct, sys, os

def align(n, p):
    return (n + p - 1) // p * p

def cstr(b):
    return b.split(b"\0", 1)[0].decode("ascii", "replace")

def main(img_path, out_dir):
    data = open(img_path, "rb").read()
    fmt = "<8s10I16s512s32s1024s"
    size = struct.calcsize(fmt)
    (magic, ksize, kaddr, rsize, raddr, ssize, saddr, taddr, page,
     hdr_or_dt, osver, name, cmd, _id, extra) = struct.unpack(fmt, data[:size])
    if magic != b"ANDROID!":
        sys.exit("ERRO: %s nao e uma boot image Android (magic invalido)." % img_path)
    if page not in (2048, 4096, 8192, 16384):
        sys.exit("ERRO: page size estranho: %d" % page)
    dt_size = hdr_or_dt if hdr_or_dt > 3 else 0
    if hdr_or_dt in (1, 2, 3):
        sys.exit("ERRO: header v%d nao suportado por este script." % hdr_or_dt)

    off = page
    kernel = data[off:off + ksize]; off += align(ksize, page)
    off += align(rsize, page)
    off += align(ssize, page)
    dt = data[off:off + dt_size] if dt_size else b""

    kernel_offset = 0x00008000
    base = kaddr - kernel_offset
    cmdline = (cstr(cmd) + " " + cstr(extra)).strip()

    os.makedirs(out_dir, exist_ok=True)
    open(os.path.join(out_dir, "Image.gz-dtb"), "wb").write(kernel)
    dt_path = os.path.join(out_dir, "dt.img")
    if dt:
        open(dt_path, "wb").write(dt)
    elif os.path.exists(dt_path):
        os.remove(dt_path)

    with open(os.path.join(out_dir, "params.mk"), "w") as f:
        f.write("# Gerado por tools/unpack_recovery.py a partir do recovery.img original\n")
        f.write("BOARD_KERNEL_CMDLINE := %s\n" % cmdline)
        f.write("BOARD_KERNEL_BASE := 0x%08x\n" % base)
        f.write("BOARD_KERNEL_PAGESIZE := %d\n" % page)
        f.write("BOARD_KERNEL_OFFSET := 0x%08x\n" % kernel_offset)
        f.write("BOARD_RAMDISK_OFFSET := 0x%08x\n" % (raddr - base))
        f.write("BOARD_KERNEL_TAGS_OFFSET := 0x%08x\n" % (taddr - base))

    print("kernel: %d bytes | dt: %d bytes | page: %d | base: 0x%08x" % (len(kernel), len(dt), page, base))
    print("ramdisk_offset: 0x%08x | tags_offset: 0x%08x" % (raddr - base, taddr - base))
    print("cmdline:", cmdline)

if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
