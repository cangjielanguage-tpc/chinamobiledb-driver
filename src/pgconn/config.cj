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

from std import collection.*
from std import time.*
from net import tls.*

public struct Config <: ToString {
    public var scheme = DBType.Postgres
    public var addrs = ArrayList<(String, UInt16)>()
    public var host = "127.0.0.1"
    public var port = 5432u16
    public var database = "postgres"
    public var user = "postgres"
    public var password = ""
    // 默认连接超时设置为3分钟
    public var connTimeout: Option<Duration> = Duration.minute * 3
    public var readTimeout = Option<Duration>.None
    public var writeTimeout = Option<Duration>.None
    public var sendBufferSize = Option<Int64>.None
    public var receiveBufferSize = Option<Int64>.None
    public var tlsconfig: Option<TlsClientConfig> = None
    public var sslmode = ""
    public var balance = BalanceType.LEASTCONN
    public var addrindex = 0i32
    public var shuffleaddrs = false
    // 优先连接的地址
    public var priorityaddrs = HashMap<String, String>()
    public var params = HashMap<String, String>()
    public mut func setAddrIndex(index: Int32) {
        addrindex = index
    }
    public func toString(): String {
        return "host='${host}', port='${port}', database='${database}', user='${user}', password='${password}', sslmode='${sslmode}', params='${params}'"
    }
}
