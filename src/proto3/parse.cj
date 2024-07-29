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

public struct Parse <: FrontendMessage & Serializable<Parse> {
    var kind = b'P'
    var len: Int32 = 0

    var name = ""
    var query = ""
    var paramNum = 0i16
    var datatypeOids = Array<Int32>()

    public init() {}
    public init(name: String, query: String, datatypeOids: Array<Int32>) {
        this.name = name
        this.query = query
        this.datatypeOids = datatypeOids
    }

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)

        this.name = buf.getString()
        this.query = buf.getString()
        this.paramNum = buf.getInt16()
        this.datatypeOids = Array<Int32>(Int64(paramNum), item: 0)
        for (i in 0..Int64(paramNum)) {
            this.datatypeOids[i] = buf.getInt32()
        }
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(kind)
        buf.add(len)
        buf.add(name)
        buf.add(0u8)
        buf.add(query)
        buf.add(0u8)
        buf.add(paramNum)
        for (datatypeOid in datatypeOids) {
            buf.add(datatypeOid)
        }
        var arr = Array<UInt8>(buf.getBuf())
        arr[1..5] = UInt32(arr.size - 1).to_be_bytes()
        return arr
    }

    public func serialize(): DataModel {
        let t: Char = Char(UInt32(kind))
        return DataModelStruct().add(field<Char>("type", t)).add(field<Int32>("len", len)).add(
            field<String>("name", name)
        ).add(field<String>("query", query)).add(field<Int16>("paramNum", paramNum)).add(
            field<Array<Int32>>("datatypeOid", datatypeOids)
        )
    }

    public static func deserialize(dm: DataModel): Parse {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = Parse()
        result.kind = Byte.deserialize(dms.get("kind"))
        result.len = Int32.deserialize(dms.get("len"))

        result.name = String.deserialize(dms.get("name"))
        result.query = String.deserialize(dms.get("query"))
        result.paramNum = Int16.deserialize(dms.get("paramNum"))
        result.datatypeOids = Array<Int32>.deserialize(dms.get("datatypeOid"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
