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

package utils

public struct ParseBuf {
    let data: Array<Byte>
    var pos = 0
    let cap: Int64

    public init(data: Array<Byte>) {
        this.data = data
        this.cap = data.size
    }

    public mut func eat(n: Int64): Unit {
        pos += n
    }

    public mut func parse<T>(): T where T <: BigEndianExt<T> & SizeOfExt<T> {
        let v = T.from_be(data)
        pos += v.sizeOf()
        return v
    }

    public mut func parse(n: Int64): Array<Byte> {
        let v = data[pos..pos + n]
        pos += n
        return v
    }

    public mut func parseEOFStr(): String {
        let len = this.cap - this.pos
        pos += len
        return String.fromUtf8(parse(Int64(len)))
    }

    public func remaining(): Int64 {
        return cap - pos
    }
}
