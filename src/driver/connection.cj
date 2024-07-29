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

package driver

from std import random.Random

public class PGConnection <: Connection {
    let objId: UInt64
    var closed = AtomicBool(true)
    let pgConn: PgConn

    public init(pgConn: PgConn) {
        let rnd = Random()
        rnd.seed = UInt64(DateTime.now().toUnixTimeStamp().toMilliseconds())
        objId = rnd.nextUInt64()
        this.pgConn = pgConn
        closed.store(false)
        logger.debug("driver conn[${objId}] created")
    }
    public func getMetaData(): Map<String, String> {
        return pgConn.getParams()
    }
    public func createTransaction() {
        // 事务总是连接master
        pgConn.checkToResetToMasterConnection()
        PGTransaction(pgConn)
    }

    public prop state: ConnectionState {
        get() {
            match(pgConn.getStatus()) {
                case ConnStatus.Connecting => return ConnectionState.Connecting
                case ConnStatus.Uninitialized => return ConnectionState.Broken
                case ConnStatus.Closed => return ConnectionState.Closed
                case _ => return ConnectionState.Connected
            }
        }
    }

    /*
     * 判断资源是否关闭
     * 返回值 Bool - 如果已经关闭返回 true，否则返回 false
     */
    public func isClosed(): Bool {
        return closed.load()
    }

    /*
     * 关闭资源
     */
    public func close(): Unit {
        if (isClosed()) {
            return
        }
        closed.store(true)
        pgConn.close()
        logger.debug("driver conn[${objId}] closed")
    }

    public func getHost(): String {
        return pgConn.getHost()
    }

    public func getPort(): UInt16 {
        return pgConn.getPort()
    }

    /*
     * 通过传入的 sql 语句，返回一个预执行的 Statement 对象实例
     * 参数 sql - 预执行的 sql 语句
     * 返回值 Statement - 一个可以执行 sql 语句的实例对象
     */
    public func prepareStatement(sql: String): Statement {
        let sd = pgConn.prepare(sql.trimAscii(), [])
        match (sd) {
            case Ok(v) =>
                var stmt = Stmt(v, pgConn)
                return stmt
            case Err(v) => throw SqlException(v.message)
        }
    }

    public func update(sql: String, params: Array<SqlDbType>): UpdateResult {
        let rr = pgConn.simpleExec(sql)
        let (cmdtag, err) = rr.close()
        if (err != "") {
            throw SqlException(err)
        }
        var ra = RowsAffected(rr.rows(), 0)
        return ra
    }
    public func query(sql: String, params: Array<SqlDbType>): QueryResult {
        let rr = pgConn.simpleExec(sql)
        var qr = Rows(rr)
        return qr
    }
}
