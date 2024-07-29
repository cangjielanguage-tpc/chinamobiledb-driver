package bits

from std import math.*

// copy src to dst, use the min size of (dst, src)
public func copy<T> (dst: Array<T>, src: Array<T>): Int64 {
    let copyLen = math.min(dst.size, src.size)
    src.copyTo(dst, 0, 0, copyLen)
    return copyLen
}

// xor src to dst
public func xor (dst: Array<Byte>, src: Array<Byte>) {
    let size = math.min(dst.size, src.size)
    for (i in 0..size) {
        dst[i] ^= src[i]
    }
}

public func compare(src: Array<UInt8>, dest: Array<UInt8>): Bool {
    var res = true
    for (i in 0..(src.size)) {
        if (src[i] != dest[i]) {
            res = false
            break
        }
    }
    return res
}