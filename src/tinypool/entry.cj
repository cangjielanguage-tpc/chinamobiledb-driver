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

package tinypool

from std import random.Random

public class Entry<T> {
    let EntryStatusConstructing = 1u8
    let EntryStatusIdle = 2u8
    let EntryStatusAcquired = 3u8
    let EntryStatusDestructing = 4u8

    let logger = slog.Default()
    var value_: T
    let pool: Pool<T>

    var creationTime: Duration
    var lastAccessed: Duration = Duration.Zero
    var poolResetCount: Int32 = 0
    var status: UInt8 = EntryStatusConstructing

    public init(pool: Pool<T>, value: T) {
        this.pool = pool
        this.value_ = value

        let now = DateTime.now().toUnixTimeStamp()
        let rnd = Random()
        rnd.seed = UInt64(now.toMilliseconds())
        let jitter = Duration.second * rnd.nextFloat64()
        this.creationTime = now + jitter
    }

    public prop value: T {
        get() {
            if (!(status == EntryStatusAcquired)) {
                throw Exception("entry is not acquired")
            }
            return this.value_
        }
    }

    public func acquire(): Unit {
        this.status = EntryStatusAcquired
    }

    public func release() {
        if ((status != EntryStatusAcquired)) {
            throw Exception("entry is not acquired")
        }
        this.status = EntryStatusIdle
        this.lastAccessed = DateTime.now().toUnixTimeStamp()
        pool.release(this)
    }

    public func idleDuration(): Duration {
        var now = DateTime.now().toUnixTimeStamp()
        return now - this.lastAccessed
    }
}
