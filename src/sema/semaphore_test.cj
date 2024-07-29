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

package sema

from std import unittest.*
from std import unittest.testmacro.*
from std import collection.*
from std import time.*

@Test
public class TestSemaphore {
    @TestCase
    func testsema2(): Unit {
        let ticket_sum = 10
        let tickets = Queue<Int64>(ticket_sum)
        for (i in 0..10) {
            tickets.put(i + 1)
        }
        let sema = Semaphore(4)
        let list = ArrayList<Future<Unit>>()

        for (i in 0..4) {
            let fut = spawn {
                 => sell_ticket2(i + 1, sema, tickets)
            }
            list.append(fut)
        }
        for (fut in list) {
            fut.get()
        }
    }

    func sell_ticket2(id: Int64, sema: Semaphore, tickets: Queue<Int64>) {
        println("cur id is ${id}")
        while (true) {
            var flag = sema.acquire(1, Duration.second)
            match (flag) {
                case Some(v) =>
                    if (tickets.size > 0) {
                        let no = tickets.get() ?? 0
                        sleep(Duration.second)
                        println("${id} sell tickno ${no}")
                        sema.release(1)
                    } else {
                        sema.release(1)
                        break
                    }

                case None => break
            }
        }
    }
}
