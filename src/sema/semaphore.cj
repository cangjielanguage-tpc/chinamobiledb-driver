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

from std import log.*
from std import random.*
from std import sync.*
from std import time.*
import slog.*

public class Semaphore <: Equatable<Semaphore> {
    let logger = slog.Default()

    let m: MultiConditionMonitor = MultiConditionMonitor()
    var semacond: ConditionID
    let maxSize: Int64
    var state: Int64
    let objId: UInt64

    public init(maxSize: Int64) {
        this.maxSize = maxSize
        state = maxSize
        let rnd = Random()
        rnd.seed = UInt64(DateTime.now().toUnixTimeStamp().toMilliseconds())
        objId = rnd.nextUInt64()
        synchronized(m) {
            semacond = m.newCondition()
        }
    }

    public operator func !=(rhs: Semaphore): Bool {
        return this.objId != rhs.objId
    }

    public operator func ==(rhs: Semaphore): Bool {
        return this.objId == rhs.objId
    }

    public func acquire(n: Int64, timeout: Duration): Option<Int64> {
        synchronized(m) {
            var cur = state
            while (cur == 0 || cur < n) {
                var w = m.wait(semacond, timeout: timeout)
                if (!w) {
                    return None
                }
            }
            state -= n
            if (state > 0) {
                m.notify(semacond)
            }
            return n
        }
    }

    public func tryAcquire(n: Int64): Bool {
        synchronized(m) {
            var cur = state
            if (n <= maxSize - cur) {
                state -= n
                return true
            }
            return false
        }
    }

    public func release(n: Int64): Bool {
        synchronized(m) {
            var cur = state
            if (cur == maxSize || cur > maxSize - n) {
                return false
            }
            state += n
            m.notify(semacond)
            return true
        }
    }
}
