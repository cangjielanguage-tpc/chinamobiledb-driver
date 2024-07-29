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

public class HMac <: Digest {
    var ipadDigest: Digest
    var opadDigest: Digest
    var ipad: Array<Byte>
    var opad: Array<Byte>

    public init(h: () -> Digest, key: Array<Byte>) {
        ipadDigest = h()
        opadDigest = h()
        let blocksize = ipadDigest.blockSize
        ipad = Array<Byte>(blocksize, item: 0)
        opad = Array<Byte>(blocksize, item: 0)
        var tempKey = key
        if (key.size > blockSize) {
            opadDigest.write(key)
            tempKey = opadDigest.finish()
        }
        tempKey.copyTo(ipad, 0, 0, tempKey.size)
        tempKey.copyTo(opad, 0, 0, tempKey.size)
        for (i in 0..ipad.size) {
            ipad[i] ^= 0x36
        }
        for (i in 0..opad.size) {
            opad[i] ^= 0x5c
        }
        ipadDigest.write(ipad)
    }

    public prop size: Int64 {
        get() {
            return opadDigest.size
        }
    }
    public prop blockSize: Int64 {
        get() {
            return ipadDigest.blockSize
        }
    }
    public func reset(): Unit {
        ipadDigest.reset()
        ipadDigest.write(ipad)
    }
    public func write(buffer: Array<Byte>): Unit {
        ipadDigest.write(buffer)
    }
    public func finish(): Array<Byte> {
        let inn = ipadDigest.finish()
        opadDigest.reset()
        opadDigest.write(opad)
        opadDigest.write(inn)
        return opadDigest.finish()
    }
    public static func digest(h: () -> Digest, key: Array<Byte>, salt: Array<Byte>): Array<Byte> {
        var hmac = HMac(h, key)
        hmac.write(salt)
        return hmac.finish()
    }
}
