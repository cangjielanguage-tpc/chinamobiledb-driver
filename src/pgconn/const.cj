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

let microsecFromUnixEpochToY2K = 946684800 * 1000000
let negativeInfinityMicrosecondOffset = -9223372036854775808
let infinityMicrosecondOffset = 9223372036854775807

let datetimeFormats = [
    "yyyy-MM-dd",
    "HH:mm:ss",
    "HH:mm:ss.SS",
    "yyyy-MM-dd HH:mm:ss",
    "yyyy-MM-dd HH:mm:ss.SS",
    "yyyy-MM-dd HH:mm:ss.SSZ",
    "yyyy-MM-dd HH:mm:ssZZZZ",
    "yyyy-MM-dd HH:mm:ssSSZZZZ"
]

let pgTimestampFormats = [
    "yyyy-MM-dd HH:mm:ss.SSO",
    "yyyy-MM-dd HH:mm:ss.SSS",
    "yyyy-MM-dd HH:mm:ss.SS",
    "yyyy-MM-dd HH:mm:ss.S",
    "yyyy-MM-dd HH:mm:ss",
    "yyyy-MM-dd HH:mm:ssO",
    "yyyy-MM-dd HH:mm:ss.SSSO",
    "yyyy-MM-dd"
]

let pgTimestamptzFormats = [
    "yyyy-MM-dd HH:mm:ss.SSSOOOO",
    "yyyy-MM-dd HH:mm:ss.SSSO",
    "yyyy-MM-dd HH:mm:ss.SSOOOO",
    "yyyy-MM-dd HH:mm:ss.SSO",
    "yyyy-MM-dd HH:mm:ss.SSS",
    "yyyy-MM-dd HH:mm:ss.SS",
    "yyyy-MM-dd HH:mm:ss.S",
    "yyyy-MM-dd HH:mm:ss",
    "yyyy-MM-dd HH:mm:ssO",
    "yyyy-MM-dd"
]
