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

package chunkreader

from std import collection.*
from std import io.*
from encoding import hex.*
import slog.*

const CHUNK_BUF_LENGTH: Int64 = 4096
public class ChunkReader {
    let logger = slog.Default()
    let r: InputStream
    var data = Array<Byte>(CHUNK_BUF_LENGTH, item: 0)
    var begin: Int64 = 0
    var end: Int64 = 0
    public init(r: InputStream) {
        this.r = r
    }

    func readAtLeast(buf: Array<Byte>, min: Int): Int {
        var n = 0
        if (buf.size < min) {
            return 0
        }
        while (n < min) {
            var nn = r.read(buf[n..])
            if (nn <= 0) {
                throw IOException("cannot read data. read length is ${nn}")
            }
            n += nn
        }
        n
    }

    public func readToEnd(): Array<Byte> {
        if (begin == end) {
            begin = 0
            end = 0
        }
        let buflen = 1024 * 1024
        var readlen = r.read(data[end..])
        while (readlen == data.size - end) {
            end = data.size
            growto(data.size + CHUNK_BUF_LENGTH)
            readlen = r.read(data[end..])
        }
        end += readlen
        let ret = data[begin..end]
        begin = end
        return ret
    }

    public func read(n: Int64): Option<Array<Byte>> {
        if (begin == end) {
            begin = 0
            end = 0
        }
        if ((end - begin) >= n) {
            var buf = data[begin..begin + n]
            begin += n
            return buf
        }
        if (data.size < n) {
            growto(n)
        }
        let minReadlen = n - (end - begin)
        if (data.size - end < minReadlen) {
            data.copyTo(data, begin, 0, end - begin)
            end = end - begin
            begin = 0
        }
        let rlen = readAtLeast(data[end..], minReadlen)
        if (rlen < minReadlen) {
            return None
        }

        // logger.debug("read ${rlen} ${hex.toHexString(data[end..end+rlen])}")
        end += rlen
        var buf = data[begin..begin + n]
        begin += n
        return buf
    }

    func growto(n: Int64) {
        let oldCap = data.size
        if (n <= oldCap) {
            return
        }
        var newCap = oldCap + (oldCap << 1)
        if (newCap < n) {
            newCap = n
        }
        let newArr = Array<Byte>(newCap, item: 0)
        data.copyTo(newArr, begin, 0, end - begin)
        end -= begin
        begin = 0
        data = newArr
    }
}
