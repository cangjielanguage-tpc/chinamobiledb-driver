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
                    nano = nano.padRight(6, padding: "0")
                    sb.appendAll(nano.toArray())
                    state = 0
                    nanosb.clear()
                }
                sb.append(c)
        }
    }
    if (nanosb.size > 0) {
        var nano = unsafe { String.fromUtf8Unchecked(nanosb.toArray()) }
        nano = nano.padRight(6, padding: "0")
        sb.appendAll(nano.toArray())
    }
    return unsafe { String.fromUtf8Unchecked(sb.toArray()) }
}

public func stringToBool(str: String): Bool {
    var lowerStr = str.toAsciiLower().trimAscii()
    match (lowerStr) {
        case "1" => return true
        case "true" => return true
        case _ => return false
    }
}

public func getFirstWord(str: String): String {
    var ret = ""
    var firstIndex = getFirstNotSpaceIndex(str, 0i64)
    if ((firstIndex >= str.size) || (firstIndex < 0))  {
        return ""
    }
    var endIndex = getFirstSpaceIndex(str, firstIndex)
    if (endIndex < 0) {
        ret = str[firstIndex..]
    } else {
        ret = str[firstIndex..endIndex]
    }
    return ret
}

public func getFirstNotSpaceIndex(str: String, startIndex: Int64): Int64 {
    var ret = startIndex
    if (ret >= str.size) {
        return -1
    }
    while ((str[ret] == b' ') || (str[ret] == b'\t') || (str[ret] == b'\n') || (str[ret] == b'\r')) {
        ret++
        if (ret >= str.size) {
            ret = -1
            break;
        }
    }
    return ret
}

public func getFirstSpaceIndex(str: String, startIndex: Int64): Int64 {
    var ret = startIndex
    if (ret >= str.size) {
        return -1
    }
    while ((str[ret] != b' ') && (str[ret] != b'\t') && (str[ret] != b'\n') && (str[ret] != b'\r')) {
        ret++
        if (ret >= str.size) {
            ret = -1
            break;
        }
    }
    return ret
}
