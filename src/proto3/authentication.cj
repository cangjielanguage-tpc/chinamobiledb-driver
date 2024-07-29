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

public enum AuthCode {
    | OK
    | KERBEROSV4
    | KERBEROSV5
    | CLEARTEXT_PASSWORD
    | CRYPT
    | MD5_PASSWORD
    | SCM_CREDENTIAL
    | GSS
    | GSS_CONTINUE
    | SSPI
    | SASL
    | SASL_CONTINUE
    | SASL_FINAL
    | SHA256_PASSWORD
    | MD5_SHA256_PASSWORD
    | SM3_PASSWORD

    public static func of(v: Int32): AuthCode {
        match (v) {
            case 0 => OK
            case 1 => KERBEROSV4
            case 2 => KERBEROSV5
            case 3 => CLEARTEXT_PASSWORD
            case 4 => CRYPT
            case 5 => MD5_PASSWORD
            case 6 => SCM_CREDENTIAL
            case 7 => GSS
            case 8 => GSS_CONTINUE
            case 9 => SSPI
            case 10 => SASL
            case 11 => SASL_CONTINUE
            case 12 => SASL_FINAL
            case _ => CRYPT
        }
    }

    public func value(): Int32 {
        match (this) {
            case OK => 0
            case KERBEROSV4 => 1
            case KERBEROSV5 => 2
            case CLEARTEXT_PASSWORD => 3
            case CRYPT => 4
            case MD5_PASSWORD => 5
            case SCM_CREDENTIAL => 6
            case GSS => 7
            case GSS_CONTINUE => 8
            case SSPI => 9
            case SASL => 10
            case SHA256_PASSWORD => 10
            case SASL_CONTINUE => 11
            case MD5_SHA256_PASSWORD => 11
            case SASL_FINAL => 12
            case SM3_PASSWORD => 13
        }
    }
}

public interface AuthenticationMessage <: BackendMessage {}
