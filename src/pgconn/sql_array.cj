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

public class SqlArray<T> <: SqlDbType {
    private var _value: Array<T>
    private var _dimension = 0
    public init(value: Array<T>) {
        this._value = value
    }

    public mut prop value: Array<T> {
        get() {
            _value
        }
        set(v) {
            _value = v
        }
    }

    public mut prop dimension: Int64 {
        get() {
            _dimension
        }
        set(v) {
            _dimension = v
        }
    }

    public prop name: String {
        get() {
            "SqlArray<T>"
        }
    }
}

public class ArrayHeader <: ToString {
    var numDims = 0
    var containsNull = false
    var elementOID: Int32 = 0
    var dimensions = Array<ArrayDimension>()

    public func decode(val: Array<Byte>) {
        if (val.size < 12) {
            throw SqlException("")
        }
        var rp = 0
        this.numDims = Int64(Int32.from_be(val[rp..]))
        rp += 4
        this.containsNull = UInt32.from_be(val[rp..]) == 1
        rp += 4
        this.elementOID = Int32.from_be(val[rp..])
        rp += 4
        this.dimensions = Array<ArrayDimension>(numDims, item: ArrayDimension())
        if (val.size < 12 + numDims * 8) {
            throw SqlException("")
        }
        for (i in 0..numDims) {
            this.dimensions[i].length = Int32.from_be(val[rp..])
            rp += 4
            this.dimensions[i].lowerBound = Int32.from_be(val[rp..])
            rp += 4
        }
        return rp
    }
    public func toString(): String {
        "{numDims=${numDims}, containsNull=${containsNull}, elementOID=${elementOID}, dimensions=${dimensions}}"
    }
}

class ArrayDimension <: ToString {
    var length: Int32 = 0
    var lowerBound: Int32 = 0

    public func toString(): String {
        "{length=${length}, lowerBound=${lowerBound}}"
    }
}

func cardinality(dimensions: Array<ArrayDimension>): Int64 {
    if (dimensions.size == 0) {
        return 0
    }
    var elementCount = Int64(dimensions[0].length)
    for (d in dimensions[1..]) {
        elementCount *= Int64(d.length)
    }
    return elementCount
}
