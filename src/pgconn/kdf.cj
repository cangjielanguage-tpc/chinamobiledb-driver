/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package pgconn

// PBKDF2 password salt algorithm
public class PBKDF2 {
    public static func key(password: Array<Byte>, salt: Array<Byte>, iter: Int64, keyLen: Int64, h: () -> Digest): Array<Byte> {
        let prf = HMac(h, password)
        let hashLen = prf.size
        let numBlocks = (keyLen + hashLen - 1) / hashLen

        let dk = Array<Byte>(numBlocks * hashLen, item: 0)
        var ndk = 0
        var U = Array<Byte>(hashLen, item: 0)
        for (block in 1..=numBlocks) {
            prf.reset()
            prf.write(salt)
            prf.write(UInt32(block).to_be_bytes())
            ndk += copy(dk[ndk..], prf.finish())
            let T = dk[(ndk - hashLen)..ndk]
            copy(U, T)
            for (n in 2..=iter) {
                prf.reset()
                prf.write(U)
                U = U[0..0]
                U = prf.finish()
                for (x in 0..U.size) {
                    T[x] ^= U[x]
                }
            }
        }
        return dk[0..keyLen]
    }
}

// copy src to dst, use the min size of (dst, src)
public func copy<T>(dst: Array<T>, src: Array<T>): Int64 {
    let copyLen = math.min(dst.size, src.size)
    src.copyTo(dst, 0, 0, copyLen)
    return copyLen
}

// xor src to dst
public func xor(dst: Array<Byte>, src: Array<Byte>) {
    let size = math.min(dst.size, src.size)
    for (i in 0..size) {
        dst[i] ^= src[i]
    }
}
