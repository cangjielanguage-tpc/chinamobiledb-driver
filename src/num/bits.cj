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

package num

public func Float16Bits(f: Float16): UInt16 {
    let arr = Array<Byte>(2, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pf = CPointer<Float16>(mem.pointer)
    unsafe { pf.write(f) }
    let pui = CPointer<UInt16>(pf)
    unsafe {
        let bits = pui.read()
        releaseArrayRawData(mem)
        return bits
    }
}

public func Float32Bits(f: Float32): UInt32 {
    let arr = Array<Byte>(4, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pf = CPointer<Float32>(mem.pointer)
    unsafe { pf.write(f) }
    let pui = CPointer<UInt32>(pf)
    unsafe {
        let bits = pui.read()
        releaseArrayRawData(mem)
        return bits
    }
}

public func Float64Bits(f: Float64): UInt64 {
    let arr = Array<Byte>(8, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pf = CPointer<Float64>(mem.pointer)
    unsafe { pf.write(f) }
    let pui = CPointer<UInt64>(pf)
    unsafe {
        let bits = pui.read()
        releaseArrayRawData(mem)
        return bits
    }
}

public func Float16FromBits(n: UInt16): Float16 {
    let arr = Array<Byte>(2, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pui = CPointer<UInt16>(mem.pointer)
    unsafe { pui.write(n) }
    let pf = CPointer<Float16>(pui)
    unsafe {
        let f = pf.read()
        releaseArrayRawData(mem)
        return f
    }
}

public func Float32FromBits(n: UInt32): Float32 {
    let arr = Array<Byte>(4, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pui = CPointer<UInt32>(mem.pointer)
    unsafe { pui.write(n) }
    let pf = CPointer<Float32>(pui)
    unsafe {
        let f = pf.read()
        releaseArrayRawData(mem)
        return f
    }
}

public func Float64FromBits(n: UInt64): Float64 {
    let arr = Array<Byte>(8, item: 0)
    let mem = unsafe { acquireArrayRawData(arr) }
    let pui = CPointer<UInt64>(mem.pointer)
    unsafe { pui.write(n) }
    let pf = CPointer<Float64>(pui)
    unsafe {
        let f = pf.read()
        releaseArrayRawData(mem)
        return f
    }
}
