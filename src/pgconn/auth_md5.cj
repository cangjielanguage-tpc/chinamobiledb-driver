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

from std import crypto.digest.*
from crypto import digest.{MD5, SHA256}

func authMd5(username: String, password: String, salt: Array<Byte>): String {
    // concat('md5', md5(concat(md5(concat(password, username)), random-salt)))
    var md5 = MD5()
    var pu = toHexString(digest(md5, password + username))
    return "md5" + toHexString(digest(md5, pu + unsafe { String.fromUtf8Unchecked(salt) }))
}

func authSha256(username: String, password: String, token: Array<Byte>, salt: Array<Byte>): String {
    let sha256 = SHA256()
    sha256.write(password.toArray())
    sha256.write(token)
    let temp_md = sha256.finish()
    sha256.reset()
    sha256.write((toHexString(temp_md) + toHexString(token)).toArray())
    sha256.write(salt)
    return "sha256" + toHexString(sha256.finish())
}

func authMd5Sha256(username: String, password: String, salt: Array<Byte>): String {
    var md5 = MD5()
    md5.write(password.toArray())
    md5.write(username.toArray())
    let temp_md = md5.finish()
    let sha256 = SHA256()
    sha256.write(toHexString(temp_md).toArray())
    sha256.write(salt)
    return "sha256" + toHexString(sha256.finish())
}
