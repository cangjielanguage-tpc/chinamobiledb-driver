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

import collections.*

public class BoundedQueue<T> {
    let m: MultiConditionMonitor = MultiConditionMonitor()
    var notFull: ConditionID
    var notEmpty: ConditionID
    var maxSize: Int64
    let items: Queue<T>

    public init(maxSize: Int64) {
        this.maxSize = maxSize
        items = Queue<T>(maxSize)
        synchronized(m) {
            notFull = m.newCondition()
            notEmpty = m.newCondition()
        }
    }

    public prop size: Int64 {
        get() {
            synchronized(m) {
                return items.size
            }
        }
    }

    public func put(x: T) {
        synchronized(m) {
            while (items.size == maxSize) {
                // If the queue is full, wait for the "queue notFull" event.
                m.wait(notFull)
            }
            items.put(x)
            m.notify(notEmpty)
        }
    }

    public func get(timeout: Duration): Option<T> {
        synchronized(m) {
            while (items.size == 0) {
                // If the queue is empty, wait for the "queue notEmpty" event.
                var w = m.wait(notEmpty, timeout: timeout)
                if (!w) {
                    return None
                }
            }
            let x = items.get()
            m.notify(notFull)
            return x
        }
    }

    public func tryGet(): Option<T> {
        synchronized(m) {
            if (items.size == 0) {
                return None
            }
            let x = items.get()
            m.notify(notFull)
            return x
        }
    }
}
