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

public struct CancelRequest <: FrontendMessage & Serializable<CancelRequest> {
    var len: Int32 = 16
    var reqCode: Int32 = 80877102
    var processID: Int32 = 0
    var secretkey: Int32 = 0

    public init() {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)

        this.reqCode = buf.getInt32()
        this.processID = buf.getInt32()
        this.secretkey = buf.getInt32()
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(len)
        buf.add(reqCode)
        buf.add(processID)
        buf.add(secretkey)
        var arr = Array<UInt8>(buf.getBuf())
        return arr
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Int32>("len", len)).add(field<Int32>("reqCode", reqCode)).add(
            field<Int32>("processID", processID)
        ).add(field<Int32>("secretkey", secretkey))
    }

    public static func deserialize(dm: DataModel): CancelRequest {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = CancelRequest()
        result.len = Int32.deserialize(dms.get("len"))
        result.reqCode = Int32.deserialize(dms.get("reqCode"))
        result.processID = Int32.deserialize(dms.get("processID"))
        result.secretkey = Int32.deserialize(dms.get("secretkey"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
