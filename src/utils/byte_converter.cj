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

package utils

public class ByteConverter {
    public static func put(dst: Array<UInt8>, index: Int64, b: String) {
        var a = b.toArray()
        dst[index + 0..index + a.size] = a
    }
    public static func put(dst: Array<UInt8>, index: Int64, b: Bool) {
        dst[index + 0] = match (b) {
            case true => 1u8
            case false => 0u8
        }
    }
    public static func put(dst: Array<UInt8>, index: Int64, b: UInt8) {
        dst[index + 0] = b
    }
    public static func put(dst: Array<UInt8>, index: Int64, b: UInt16) {
        dst[index + 0] = UInt8(b >> 8)
        dst[index + 1] = UInt8(b & 0xff)
    }
    public static func put(dst: Array<UInt8>, index: Int64, b: UInt32) {
        dst[index + 0] = UInt8(b >> 24)
        dst[index + 1] = UInt8(b >> 16)
        dst[index + 2] = UInt8(b >> 8)
        dst[index + 3] = UInt8(b & 0xff)
    }
    public static func put(dst: Array<UInt8>, index: Int64, b: UInt64) {
        dst[index + 0] = UInt8(b >> 56)
        dst[index + 1] = UInt8(b >> 48)
        dst[index + 2] = UInt8(b >> 40)
        dst[index + 3] = UInt8(b >> 32)
        dst[index + 4] = UInt8(b >> 24)
        dst[index + 5] = UInt8(b >> 16)
        dst[index + 6] = UInt8(b >> 8)
        dst[index + 7] = UInt8(b & 0xff)
    }
}
