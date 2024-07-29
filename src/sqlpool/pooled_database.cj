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

package sqlpool

from std import time.*
from std import database.sql.*
from std import sync.*
from std import log.*
import tinypool.*
import slog.*

public class PooledDatasource <: Datasource {
    let defaultMaxIdleTimeout = Duration.minute * 10
    let defaultMaxLifetime = Duration.minute * 30
    let defaultConnTimeout = Duration.second * 30
    let defaultHealthCheckPeriod = Duration.minute * 1
    let defaultMaxConns = 10i32
    let defaultMaxIdleConns = 0i32

    var pool: TinyPool<Connection>

    var datasource: Datasource

    public init(datasource: Datasource) {
        this.datasource = datasource
        func newConn(): Option<Connection> {
            var conn = datasource.connect()
            return conn
        }
        func closeConn(conn: Connection): Option<Unit> {
            conn.close()
        }
        var opt = Options<Connection>(
            maxIdleConn_,
            maxConn_,
            idleTimeout_,
            maxLifeTime_,
            healthCheckPeriod_,
            newConn,
            closeConn
        )
        pool = TinyPool<Connection>(opt)
    }

    public init(datasource: Datasource, poolCfg: PoolConfig) {
        this.datasource = datasource
        func newConn(): Option<Connection> {
            var conn = datasource.connect()
            return conn
        }
        func closeConn(conn: Connection): Option<Unit> {
            conn.close()
        }
        var opt = Options<Connection>(
            poolCfg.maxIdleSize,
            poolCfg.maxSize,
            poolCfg.idleTimeout,
            poolCfg.maxLifeTime,
            poolCfg.keepAliveTime,
            newConn,
            closeConn
        )
        pool = TinyPool<Connection>(opt)
    }

    public func setOption(key: String, value: String) {}

    var idleTimeout_ = defaultMaxIdleTimeout
    var maxLifeTime_ = defaultMaxLifetime
    var connTimeout_ = defaultConnTimeout
    var healthCheckPeriod_ = defaultHealthCheckPeriod
    var maxConn_ = defaultMaxConns
    var maxIdleConn_ = defaultMaxIdleConns

    var idleConns_ = AtomicInt64(0)
    public prop idleConns: Int64 {
        get() {
            idleConns_.load()
        }
    }

    var openConns_ = AtomicInt64(0)
    public prop openConns: Int64 {
        get() {
            openConns_.load()
        }
    }

    var usedConn_ = AtomicInt64(0)
    public prop usedConn: Int64 {
        get() {
            usedConn_.load()
        }
    }

    public func closeAllConn(): Unit {}

    /*
     * 判断资源是否关闭
     * 返回值 Bool - 如果已经关闭返回 true，否则返回 false
     */
    public func isClosed(): Bool {
        return datasource.isClosed()
    }

    /*
     * 关闭资源
     */
    public func close(): Unit {
        datasource.close()
    }

    /*
     * 返回一个可用的连接
     * 返回值 Connection - 数据库连接实例
     */
    public func connect(): Connection {
        var item = pool.acquire(connTimeout_)
        match (item) {
            case Some(entry) => return ProxyConnection(entry.value, entry)
            case None => throw SqlException("can not acquire conn")
        }
    }
}
