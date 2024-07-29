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

public struct NotificationResponse <: BackendMessage & Serializable<NotificationResponse> {
    var kind = b'A'
    var len: Int32 = 0
    var processID: Int32 = 0
    var channelName = ""
    var payload: String = ""

    public init() {}

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)
        this.processID = buf.getInt32()
        this.channelName = buf.getString()
        this.payload = buf.getString()
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(kind)
        buf.add(len)
        buf.add(processID)
        buf.add(channelName)
        buf.add(0u8)
        buf.add(payload)
        buf.add(0u8)
        var arr = Array<UInt8>(buf.getBuf())
        arr[1..5] = UInt32(arr.size - 1).to_be_bytes()
        return arr
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Byte>("kind", kind)).add(field<Int32>("len", len)).add(
            field<Int32>("processID", processID)
        ).add(field<String>("channelName", channelName)).add(
            field<String>("payload", payload)
        )
    }

    public static func deserialize(dm: DataModel): NotificationResponse {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = NotificationResponse()
        result.kind = Byte.deserialize(dms.get("kind"))
        result.len = Int32.deserialize(dms.get("len"))
        result.processID = Int32.deserialize(dms.get("processID"))
        result.channelName = String.deserialize(dms.get("channelName"))
        result.payload = String.deserialize(dms.get("payload"))
        return result
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
