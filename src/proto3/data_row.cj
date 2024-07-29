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

public struct DataField <: Serializable<DataField> & ToString {
    public var valLen = 0i32
    public var val = Array<Byte>()

    public mut func decode(buf: ByteBuffer): Unit {
        valLen = buf.getInt32()
        if (valLen > 0) {
            this.val = Array<Byte>(Int64(valLen), item: 0)
            buf.get(this.val, 0, Int64(valLen))
        }
    }

    public func encode(buf: ByteBuffer) {
        buf.add(valLen)
        buf.add(val)
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Int32>("valLen", valLen)).add(field<String>("val", hex.toHexString(val)))
    }

    public static func deserialize(dm: DataModel): DataField {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = DataField()
        result.valLen = Int32.deserialize(dms.get("valLen"))
        result.val = Array<Byte>.deserialize(dms.get("val"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}

public struct DataRow <: BackendMessage & Serializable<DataRow> {
    var kind = b'D'
    var len: Int32 = 0
    var fieldNum: Int16 = 0
    public var fields = Array<DataField>()

    public init() {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)

        this.fieldNum = buf.getInt16()
        fields = Array<DataField>(Int64(fieldNum), item: unsafe { zeroValue<DataField>() })
        for (i in 0..Int64(fieldNum)) {
            var filed = DataField()
            filed.decode(buf)
            this.fields[i] = filed
        }
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(kind)
        buf.add(len)
        buf.add(fieldNum)
        for (filed in fields) {
            filed.encode(buf)
        }
        var arr = Array<UInt8>(buf.getBuf())
        arr[1..5] = UInt32(arr.size - 1).to_be_bytes()
        return arr
    }

    public func serialize(): DataModel {
        let t: Char = Char(UInt32(kind))
        return DataModelStruct().add(field<Char>("type", t)).add(field<Int32>("len", len)).add(
            field<Int16>("fieldNum", fieldNum)
        ).add(field<Array<DataField>>("fields", fields))
    }

    public static func deserialize(dm: DataModel): DataRow {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = DataRow()
        result.kind = Byte.deserialize(dms.get("kind"))
        result.len = Int32.deserialize(dms.get("len"))
        result.fieldNum = Int16.deserialize(dms.get("fieldNum"))
        result.fields = Array<DataField>.deserialize(dms.get("fields"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
