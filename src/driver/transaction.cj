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

public class PGTransaction <: Transaction {
    let cn: PgConn
    init(cn: PgConn) {
        this.cn = cn
    }

    private var _isoLevel = TransactionIsoLevel.Unspecified
    public mut prop isoLevel: TransactionIsoLevel {
        get() {
            _isoLevel
        }
        set(v) {
            _isoLevel = v
        }
    }
    var _accessMode = TransactionAccessMode.Unspecified
    public mut prop accessMode: TransactionAccessMode {
        get() {
            _accessMode
        }
        set(v) {
            _accessMode = v
        }
    }
    var _deferrableMode = TransactionDeferrableMode.Unspecified
    public mut prop deferrableMode: TransactionDeferrableMode {
        get() {
            _deferrableMode
        }
        set(v) {
            _deferrableMode = v
        }
    }

    public func begin(): Unit {
        let sb = StringBuilder("begin")
        match (this._isoLevel) {
            case TransactionIsoLevel.Unspecified => ()
            case TransactionIsoLevel.ReadUncommitted => sb.append(" isolation level read uncommitted ")
            case TransactionIsoLevel.ReadCommitted => sb.append(" isolation level read committed ")
            case TransactionIsoLevel.RepeatableRead => sb.append(" isolation level repeatable read ")
            case TransactionIsoLevel.Snapshot => sb.append(" isolation level repeatable read ")
            case TransactionIsoLevel.Serializable => sb.append(" isolation level serializable ")
            case TransactionIsoLevel.Linearizable => throw SqlException("Linearizable not support")
            case TransactionIsoLevel.Chaos => throw SqlException("Chaos not support")
        }
        match (this._accessMode) {
            case TransactionAccessMode.Unspecified => ()
            case TransactionAccessMode.ReadOnly => sb.append(" read only ")
            case TransactionAccessMode.ReadWrite => sb.append(" read write ")
        }
        match (this._deferrableMode) {
            case TransactionDeferrableMode.Unspecified => ()
            case TransactionDeferrableMode.NotDeferrable => sb.append(" NOT DEFERRABLE ")
            case TransactionDeferrableMode.Deferrable => sb.append(" DEFERRABLE ")
        }
        cn.exec(sb.toString())
    }

    public func commit(): Unit {
        cn.exec("commit")
    }

    public func rollback(): Unit {
        cn.exec("rollback")
    }

    public func save(savePointName: String): Unit {
        cn.exec("SAVEPOINT ${savePointName}")
    }

    public func rollback(savePointName: String): Unit {
        cn.exec("ROLLBACK TO SAVEPOINT ${savePointName}")
    }

    public func release(savePointName: String): Unit {
        cn.exec("RELEASE SAVEPOINT ${savePointName}")
    }
}
