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

from encoding import hex.*
from zuchongzhi import crypto.digests.{SHA1, SM3, SHA256}
from zuchongzhi import bits.{xor}

public func RFC5802Algorithm(
    password: String,
    salt: String,
    token: String,
    serverSignature: String,
    serverIteration: Int64,
    method: String
): String {
    var iter = 2048
    if (serverIteration > 0) {
        iter = serverIteration
    }
    let saltBytes = hex.fromHexString(salt) ?? []
    let k = kdf.PBKDF2.key(password.toArray(), saltBytes, iter, 32, zuchongzhi.crypto.digests.SHA1.new)
    let serverKey = HMac.digest(zuchongzhi.crypto.digests.SHA256.new, k, b"Sever Key")
    let clientKey = HMac.digest(zuchongzhi.crypto.digests.SHA256.new, k, b"Client Key")

    let storedKey: Array<UInt8>
    if (method == "sha256") {
        storedKey = zuchongzhi.crypto.digests.SHA256.digest(clientKey)
    } else if (method == "sm3") {
        storedKey = SM3.digest(clientKey)
    } else {
        storedKey = clientKey
    }

    let tokenBytes = hex.fromHexString(token) ?? []

    let clientSignature = HMac.digest(zuchongzhi.crypto.digests.SHA256.new, serverKey, tokenBytes)
    if (serverSignature != "" && serverSignature != toHexString(clientSignature)) {
        return ""
    }
    let hmacResult = HMac.digest(zuchongzhi.crypto.digests.SHA256.new, storedKey, tokenBytes)
    let h = clientKey.clone()
    xor(h, hmacResult)

    return toHexString(h)
}
