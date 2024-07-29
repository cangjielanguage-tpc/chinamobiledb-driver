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

from std import collection.*
from std import log.*
from std import socket.*
from std import database.sql.*
from std import sync.*
from net import tls.*
import pgconn.*
import proto3.*
import sqlpool.*
import slog.*

let logger = slog.Default()
let tlsConfigMux = ReentrantMutex()
let tlsConfigRegistry = HashMap<String, TlsClientConfig>()
let reservedKey = HashSet<String>(
    [
        "disable",
        "allow",
        "prefer",
        "require",
        "verify-ca",
        "verify-full"
    ]
)

public func registerTLSConfig(key: String, config: TlsClientConfig) {
    let lowerKey = key.toAsciiLower()
    let (value, valid) = readBool(lowerKey)
    if (valid || reservedKey.contains(lowerKey)) {
        throw SqlException("key '${key}' is reserved")
    }
    synchronized(tlsConfigMux) {
        tlsConfigRegistry[key] = config
    }
}
public func deregisterTLSConfig(key: String) {
    synchronized(tlsConfigMux) {
        tlsConfigRegistry.remove(key)
    }
}
func getTlsConfigClone(key: String) {
    synchronized(tlsConfigMux) {
        return tlsConfigRegistry.get(key)
    }
}
func readBool(input: String) {
    match (input) {
        case "1" | "TRUE" => return (true, true)
        case "0" | "FALSE" => return (false, true)
        case _ => return (false, false)
    }
}

let _ = {
     =>
    DriverManager.register("postgres", PGDriver("postgres"))
    DriverManager.register("opengauss", PGDriver("opengauss"))
    DriverManager.register("chinamobiledb", PGDriver("chinamobiledb"))
}()

let drivername = "opengauss"
let driverversion = "0.1.2"
let driverstarttime = DateTime.now()

public class PGDriver <: Driver {
    init() {
        DriverManager.register("postgres", PGDriver("postgres"))
        DriverManager.register("opengauss", PGDriver("opengauss"))
        DriverManager.register("chinamobiledb", PGDriver("chinamobiledb"))
    }
    private var scheme = "postgres"
    public init(scheme: String) {
        this.scheme = scheme.toAsciiLower()
    }
    public prop name: String {
        get() {
            return drivername
        }
    }
    public prop version: String {
        get() {
            return driverversion
        }
    }
    public prop preferredPooling: Bool {
        get() {
            return true
        }
    }
    public func open(connstr: String, opts: Array<(String, String)>): Datasource {
        logger.debug("in PGDriver.openDb ${connstr}")
        let urlparse = URLParser(connstr)
        if (let Some(cfg) <- urlparse.parse()) {
            logger.debug("${cfg}")
            var config = cfg
            if (this.scheme == "postgres") {
                config.scheme = DBType.Postgres
            } else {
                config.scheme = DBType.OpenGauss
            }

            let sslmode = cfg.params.get("sslmode") ?? "prefer"
            config.sslmode = sslmode
            if (let Some(t) <- getTlsConfigClone(sslmode)) {
                config.tlsconfig = t
            }
            for ((k, v) in opts) {
                config.params.put(k, v);
            }
            return PGDB(config)
        }
        throw SqlException("failed to parse as URL ${connstr}")
    }
    public func getDriverStartTime(): DateTime {
        return driverstarttime
    }
}
