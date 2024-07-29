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

package proto3

public struct CopyBothResponse <: BackendMessage & Serializable<CopyBothResponse> {
    var kind = b'W'
    var len: Int32 = 0
    var overallFmt: Int8 = 0
    var colNum: Int16 = 0
    var colFmts = Array<Int16>()

    public init() {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)

        this.overallFmt = buf.getInt8()
        this.colNum = buf.getInt16()
        this.colFmts = Array<Int16>(Int64(colNum), item: 0)
        for (i in 0..Int64(this.colNum)) {
            this.colFmts[i] = buf.getInt16()
        }
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(kind)
        buf.add(len)
        buf.add(overallFmt)
        buf.add(colNum)
        for (fmt in colFmts) {
            buf.add(fmt)
        }
        var arr = Array<UInt8>(buf.getBuf())
        arr[1..5] = UInt32(arr.size - 1).to_be_bytes()
        return arr
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Byte>("kind", kind)).add(field<Int32>("len", len)).add(
            field<Int8>("overallFmt", overallFmt)
        ).add(field<Int16>("colNum", colNum)).add(
            field<Array<Int16>>("colFmts", colFmts)
        )
    }

    public static func deserialize(dm: DataModel): CopyBothResponse {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = CopyBothResponse()
        result.kind = Byte.deserialize(dms.get("kind"))
        result.len = Int32.deserialize(dms.get("len"))
        result.overallFmt = Int8.deserialize(dms.get("overallFmt"))
        result.colNum = Int16.deserialize(dms.get("colNum"))
        result.colFmts = Array<Int16>.deserialize(dms.get("colFmts"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
