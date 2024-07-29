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
from std import time.*

public interface StringExtention {
    func partition(c: Byte): (String, Byte, String)
    func rpartition(c: Byte): (String, Byte, String)
}

extend String <: StringExtention {
    public func partition(c: Byte): (String, Byte, String) {
        match (this.indexOf(c)) {
            case Some(i) => return (this[0..i], c, if (i < this.size - 1) {
                    this[i + 1..this.size]
                } else {
                    ""
                })
            case _ => return ("", c, "")
        }
    }
    public func rpartition(c: Byte): (String, Byte, String) {
        match (this.lastIndexOf(c)) {
            case Some(i) => return (this[0..i], c, if (i < this.size - 1) {
                    this[i + 1..this.size]
                } else {
                    ""
                })
            case _ => return ("", c, "")
        }
    }
}

public func formatTS(ts: String): String {
    var tmpts = ts
    match (ts.indexOf("-")) {
        case Some(v) => ()
        case _ => tmpts = DateTime.now().toString("yyyy-MM-dd") + " " + ts.trimAscii()
    }
    let tsit = tmpts.iterator()
    let sb = ArrayList<Byte>()
    let nanosb = ArrayList<Byte>()
    var state = 0
    while (true) {
        let c = tsit.next() ?? break
        match {
            case c == b'.' =>
                sb.append(c)
                state = 1
            case c >= b'0' && c <= b'9' => if (state == 1) {
                nanosb.append(c)
            } else {
                sb.append(c)
            }
            case _ =>
                if (state == 1) {
                    var nano = unsafe { String.fromUtf8Unchecked(nanosb.toArray()) }
                    nano = nano.padLeft(6, padding: "0")
                    sb.appendAll(nano.toArray())
                    state = 0
                    nanosb.clear()
                }
                sb.append(c)
        }
    }
    if (nanosb.size > 0) {
        var nano = unsafe { String.fromUtf8Unchecked(nanosb.toArray()) }
        nano = nano.padLeft(6, padding: "0")
        sb.appendAll(nano.toArray())
    }
    return unsafe { String.fromUtf8Unchecked(sb.toArray()) }
}
