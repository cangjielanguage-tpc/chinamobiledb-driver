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

package url

from std import collection.*
from std import convert.*
import utils.*

// scheme:[//authority]path;params[?query][#fragment]
public class URL <: ToString {
    public var scheme = ""
    public var authority = Authority("")
    public var path = ""
    public var params = HashMap<String, String>()
    public var rawQuery = ""
    public var fragment = ""

    func parseQuery() {
        var nvs = rawQuery.split("&")
        for (nv in nvs) {
            let (n, _, v) = nv.partition(b'=')
            if (n.size > 0) {
                params.put(percent_decode(n), percent_decode(v))
            }
        }
    }

    public func toString(): String {
        return "scheme='${scheme}', authority='${authority}', path='${path}', rawQuery='${rawQuery}', params=${params}, fragment='${fragment}'"
    }
}

// user:password@host:port,host2:port2
public struct Authority <: ToString {
    public var userinfo = UserInfo("")
    public var hostinfo: String
    public var hostname = ""
    public var port = ""
    public init(authority: String) {
        // split userinfo
        let (ui, _, hi) = authority.rpartition(b'@')
        if (ui.size > 0) {
            userinfo = UserInfo(ui)
            hostinfo = hi
        } else {
            hostinfo = authority
        }

        // split host & port info
        // check if ipv6 addr
        let (_, _, hps) = hostinfo.partition(b'[')
        if (hps.size > 0) {
            // check right ]
            var (h, _, pi) = hps.partition(b']')
            if (h.size == 0) {
                throw Exception("invalid ipv6 host ${hostinfo}")
            }
            hostname = h
            let (_, _, p) = pi.partition(b':')
            port = p
        } else {
            // not ipv6
            let (h, _, p) = hostinfo.partition(b':')
            hostname = h
            port = p
        }
    }
    public func portNumber(): UInt16 {
        if (this.port.size > 0) {
            return UInt16.tryParse(this.port) ?? 0
        }
        return 0
    }
    public func toString(): String {
        return "userinfo='${userinfo}', hostinfo='${hostinfo}', hostname='${hostname}', port='${port}'"
    }
}

public struct UserInfo <: ToString {
    public var username = ""
    public var password = ""
    public init(userinfo: String) {
        var up = userinfo.partition(b':')
        username = up[0]
        password = percent_decode(up[2])
    }
    public func toString(): String {
        return "username='${username}', password='${password}'"
    }
}
