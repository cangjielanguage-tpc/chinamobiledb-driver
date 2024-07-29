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

public struct ReadyForQuery <: BackendMessage & Serializable<ReadyForQuery> {
    var kind = b'Z'
    var len: Int32 = 5
    public var status = b'I'

    public init() {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)

        this.status = buf.getByte()
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(kind)
        buf.add(len)
        buf.add(status)
        var arr = Array<UInt8>(buf.getBuf())
        return arr
    }

    public func serialize(): DataModel {
        let t: Char = Char(UInt32(kind))
        return DataModelStruct().add(field<Char>("type", t)).add(field<Int32>("len", len)).add(
            field<Byte>("status", status)
        )
    }

    public static func deserialize(dm: DataModel): ReadyForQuery {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = ReadyForQuery()
        result.kind = Byte.deserialize(dms.get("kind"))
        result.len = Int32.deserialize(dms.get("len"))
        result.status = Byte.deserialize(dms.get("status"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
