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

public enum Command {
    | INSERT
    | DELETE
    | UPDATE
    | SELECT
    | MOVE
    | FETCH
    | COPY
}

public class CommandTag <: ToString {
    let s: String
    var cmd = ""
    var rows = 0
    var oid = 0
    public init(s: String) {
        this.s = s
        this.parse()
    }
    func parse() {
        let sa = this.s.split(" ")
        if (sa.size == 2) {
            cmd = sa[0]
            rows = Int64.tryParse(sa[1]) ?? 0
        }
        if (sa.size == 3) {
            cmd = sa[0]
            rows = Int64.tryParse(sa[2]) ?? 0
        }
    }
    public func rowsAffected(): Int64 {
        return rows
    }
    public func command(): String {
        return cmd
    }
    public func toString(): String {
        return s
    }
}
