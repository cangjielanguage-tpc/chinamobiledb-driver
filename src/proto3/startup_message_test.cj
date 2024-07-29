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

from std import unittest.*
from std import unittest.testmacro.*
from std import format.*

@Test
public class TestStartupMessage {
    @TestCase
    func encode(): Unit {
        var sm = StartupMessage()
        sm.addParam("user", "foo")
        sm.addParam("sassword", "bar")
        sm.addParam("database", "flirt")
        sm.addParam("replication", "false")
        var dst = sm.encode()
        for (i in 0..dst.size) {
            print(dst[i].format("#x"))
            print(" ")
        }
        var want: Array<UInt8> = [
            0x0,
            0x0,
            0x0,
            0x40,
            0x0,
            0x3,
            0x0,
            0x0,
            0x75,
            0x73,
            0x65,
            0x72,
            0x0,
            0x66,
            0x6f,
            0x6f,
            0x0,
            0x73,
            0x61,
            0x73,
            0x73,
            0x77,
            0x6f,
            0x72,
            0x64,
            0x0,
            0x62,
            0x61,
            0x72,
            0x0,
            0x64,
            0x61,
            0x74,
            0x61,
            0x62,
            0x61,
            0x73,
            0x65,
            0x0,
            0x66,
            0x6c,
            0x69,
            0x72,
            0x74,
            0x0,
            0x72,
            0x65,
            0x70,
            0x6c,
            0x69,
            0x63,
            0x61,
            0x74,
            0x69,
            0x6f,
            0x6e,
            0x0,
            0x66,
            0x61,
            0x6c,
            0x73,
            0x65,
            0x0,
            0x0
        ]
        @Assert(dst == want)
    }

    @TestCase
    func decode(): Unit {
        var src: Array<UInt8> = [
            0x0,
            0x0,
            0x0,
            0x40,
            0x0,
            0x3,
            0x0,
            0x0,
            0x75,
            0x73,
            0x65,
            0x72,
            0x0,
            0x66,
            0x6f,
            0x6f,
            0x0,
            0x70,
            0x61,
            0x73,
            0x73,
            0x77,
            0x6f,
            0x72,
            0x64,
            0x0,
            0x62,
            0x61,
            0x72,
            0x0,
            0x64,
            0x61,
            0x74,
            0x61,
            0x62,
            0x61,
            0x73,
            0x65,
            0x0,
            0x66,
            0x6c,
            0x69,
            0x72,
            0x74,
            0x0,
            0x72,
            0x65,
            0x70,
            0x6c,
            0x69,
            0x63,
            0x61,
            0x74,
            0x69,
            0x6f,
            0x6e,
            0x0,
            0x66,
            0x61,
            0x6c,
            0x73,
            0x65,
            0x0,
            0x0
        ]
        var sm = StartupMessage()
        sm.decode(src)
        println(sm.toString())
    }
}
