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

package driver

import num.*

public class PGDB <: Datasource {
    var tlscfg = Option<TlsClientConfig>.None
    var config = Config()
    public init(config: Config) {
        this.config = config
        addDefaultConfs()
        this.tlscfg = this.config.tlsconfig
    }
    public func setTlsConfig(tlscfg: TlsClientConfig) {
        this.tlscfg = tlscfg
    }
    public func setOption(key: String, value: String): Unit {
        config.params.put(key, value)
    }

    /*
     * 判断资源是否关闭
     * 返回值 Bool - 如果已经关闭返回 true，否则返回 false
     */
    public func isClosed(): Bool {
        return true
    }

    /*
     * 关闭资源
     */
    public func close(): Unit {}

    /*
     * 尝试连通数据库。如果失败会抛出异常
     */
    public func ping(): Unit {
        config.tlsconfig = tlscfg
        let pgConn = pgconn.connect(config)
        pgConn.close();
    }

    /*
     * 返回一个可用的连接
     * 返回值 Connection - 数据库连接实例
     */
    public func connect(): Connection {
        config.tlsconfig = tlscfg
        let pgConn = pgconn.connect(config)
        return PGConnection(pgConn)
    }

    private func addDefaultConfs() {
        if (!config.params.contains("client_encoding")) {
            // TODO 暂时没有找到获取当前字符集的函数，因此使用UTF-8来代替默认值
            config.params.put("client_encoding", "UTF-8")
        }

        if (!config.params.contains("DateStyle")) {
            config.params.put("DateStyle", "ISO")
        }

        if (!config.params.contains("TimeZone")) {
            // TODO 目前这个获取不到合适的值，因此暂时用东8区来代替默认值
            // config.params.put("TimeZone", TimeZone.Local.id)
            config.params.put("TimeZone", "GMT+8")
        }

        if (!config.params.contains("extra_float_digits")) {
            config.params.put("extra_float_digits", "2")
        }
    }
}
