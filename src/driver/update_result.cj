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

public class RowsAffected <: UpdateResult {
    var rowCount_ = 0
    let lastInsertId_: Int64
    public init(rowCount: Int64, lastInsertId: Int64) {
        this.rowCount_ = rowCount
        this.lastInsertId_ = lastInsertId
    }

    /*
     * 执行 Insert、Update、Delete 语句影响的行数
     */
    public prop rowCount: Int64 {
        get() {
            return rowCount_
        }
    }

    /*
     * 执行 Insert 语句自动生成的最后 row ID，如果不支持则为 0
     */
    public prop lastInsertId: Int64 {
        get() {
            return lastInsertId_
        }
    }
}
