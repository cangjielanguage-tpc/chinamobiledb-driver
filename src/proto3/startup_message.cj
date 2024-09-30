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

from std import collection.*
import utils.*
import num.*

let DriverSetting = HashSet<String>(
    [
        "host",
        "port",
        "password",
        "sslmode",
        "sslcert",
        "sslkey",
        "sslrootcert",
        "sslpassword",
        "sslsni",
        "fallback_application_name",
        "connect_timeout",
        "connection_timeout",
        "disable_prepared_binary_result",
        "binary_parameters",
        "balance",
        "shuffle_addrs",
        "priority_addrs",
        "read_timeout",
        "write_timeout",
        "send_buffer_size",
        "receive_buffer_size"
    ]
)

public struct StartupMessage <: FrontendMessage & Serializable<StartupMessage> {
    var len: Int32 = 0
    var protocolVersion: Int32 = 196608
    var parameters = HashMap<String, String>()

    public init() {}

    public init(protocolVersion: Int32, parameters: HashMap<String, String>) {
        this.protocolVersion = protocolVersion
        for ((k, v) in parameters) {
            this.parameters.put(k, v)
        }
    }

    public func addParam(name: String, value: String) {
        parameters.put(name, value)
    }

    public func removeParam(name: String) {
        parameters.remove(name)
    }

    public mut func decode(data: Array<UInt8>): Unit {
        var buf = ByteBuffer(data)
        this.len = buf.getInt32()
        var protocolVersion = buf.getInt32()
        if (protocolVersion != this.protocolVersion) {
            throw Exception(
                "Bad startup message version number. Expected ${this.protocolVersion}, got ${protocolVersion}"
            )
        }
        while (true) {
            var k = buf.getString()
            var v = buf.getString()
            parameters.put(k, v)
            if (buf.remaining() == 1) {
                var term = buf.getByte()
                if (term != 0) {
                    throw Exception("Bad startup message last byte. Expected 0, got ${term}")
                }
                break
            }
        }
    }

    public func encode(): Array<UInt8> {
        var buf = ByteBuffer()
        buf.add(len)
        buf.add(protocolVersion)
        for ((k, v) in parameters) {
            if (DriverSetting.contains(k)) {
                continue
            }
            buf.add(k)
            buf.add(0u8)
            buf.add(v)
            buf.add(0u8)
        }
        buf.add(0u8)
        var arr = Array<UInt8>(buf.getBuf())
        arr[0..4] = UInt32(arr.size).to_be_bytes()
        return arr
    }

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Int32>("len", len)).add(field<Int32>("protocolVersion", protocolVersion)).add(
            field<HashMap<String, String>>("parameters", parameters)
        )
    }

    public static func deserialize(dm: DataModel): StartupMessage {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var sm = StartupMessage()
        var protocolVersion = Int32.deserialize(dms.get("protocolVersion"))
        if (protocolVersion != sm.protocolVersion) {
            throw Exception(
                "Bad startup message version number. Expected ${sm.protocolVersion}, got ${protocolVersion}"
            )
        }
        sm.parameters = HashMap<String, String>.deserialize(dms.get("parameters"))
        return sm
    }

    public func toString() {
        return this.serialize().toJson().toJsonString()
    }
}
