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

from std import sync.AtomicBool

public class SM3 <: Digest & Resource {
    static const SM3_DIGEST_LENGTH = 32
    static const SM3_CBLOCK = 64
    static const SM3_LBLOCK = SM3_CBLOCK / 4

    let mdType = unsafe { EVP_sm3() }
    let mdctx: CPointer<EVP_MD_CTX>
    let _isClosed = AtomicBool(false)

    public init() {
        unsafe {
            mdctx = EVP_MD_CTX_new()
            EVP_MD_CTX_reset(mdctx)
            EVP_DigestInit_ex(mdctx, mdType, CPointer<Unit>())
        }
    }

    ~init() {
        _isClosed.store(true)
        if (!_isClosed.load()) {
            unsafe {
                EVP_MD_CTX_free(mdctx)
            }
        }
    }

    public func isClosed() {
        _isClosed.load()
    }

    public func close() {
        _isClosed.store(true)
        if (!_isClosed.load()) {
            unsafe {
                EVP_MD_CTX_free(mdctx)
            }
        }
    }

    public prop size: Int64 {
        get() {
            return SM3_DIGEST_LENGTH
        }
    }

    public prop blockSize: Int64 {
        get() {
            return SM3_CBLOCK
        }
    }

    public func write(data: Array<Byte>): Unit {
        unsafe {
            let cph = acquireArrayRawData(data)
            EVP_DigestUpdate(mdctx, cph.pointer, data.size)
            releaseArrayRawData(cph)
        }
    }

    public func finish(): Array<Byte> {
        let md = Array<Byte>(this.size, item: 0)
        var md_len: UIntNative = 0
        unsafe {
            let cph = acquireArrayRawData(md)
            EVP_DigestFinal_ex(mdctx, cph.pointer, inout md_len)
            releaseArrayRawData(cph)
        }
        return md
    }

    public func reset(): Unit {
        unsafe {
            EVP_DigestInit_ex(mdctx, mdType, CPointer<Unit>())
        }
    }
}

type EVP_MD = Unit

foreign func EVP_sm3(): CPointer<EVP_MD>

type EVP_MD_CTX = Unit

foreign func EVP_MD_CTX_new(): CPointer<EVP_MD_CTX>

foreign func EVP_MD_CTX_reset(ctx: CPointer<EVP_MD_CTX>): IntNative

foreign func EVP_MD_CTX_free(ctx: CPointer<EVP_MD_CTX>): Unit

type ENGINE = Unit

foreign func EVP_DigestInit_ex(ctx: CPointer<EVP_MD_CTX>, mdType: CPointer<EVP_MD>, impl: CPointer<ENGINE>): IntNative

foreign func EVP_DigestUpdate(ctx: CPointer<EVP_MD_CTX>, msg: CPointer<Byte>, cnt: Int64): IntNative

foreign func EVP_DigestFinal_ex(ctx: CPointer<EVP_MD_CTX>, mdValue: CPointer<Byte>, mdLen: CPointer<UIntNative>): IntNative
