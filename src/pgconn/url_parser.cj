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

import url.*
import utils.*

public struct URLParser {
    let connstr: String
    public init(connstr: String) {
        this.connstr = connstr
    }
    public func parse(): Option<Config> {
        if (let Some(url) <- url.Parser.parseURI(connstr)) {
            var cfg = Config()
            let hosts = parseHost(url.authority.hostinfo)
            cfg.addrs = hosts
            if (hosts.size > 0) {
                if (hosts[0][0].size > 0) {
                    cfg.host = hosts[0][0]
                }
                if (hosts[0][1] > 0) {
                    cfg.port = hosts[0][1]
                }
            }

            var dbname = url.path.trimLeft("/")
            if (dbname.size > 0) {
                cfg.database = dbname
            }
            if (url.authority.userinfo.username.size > 0) {
                cfg.user = url.authority.userinfo.username
            }

            cfg.password = url.authority.userinfo.password
            for ((k, v) in url.params) {
                if (k == "dbname") {
                    cfg.params.put("database", v)
                } else {
                    cfg.params.put(k, v)
                }
            }
            cfg.tlsconfig = ssl(cfg.params, cfg.host)

            return cfg
        } else {
            return None
        }
    }
    func ssl(params: HashMap<String, String>, host: String): Option<TlsClientConfig> {
        let sslmode = params.get("sslmode") ?? "prefer"
        let sslrootcert = params.get("sslrootcert") ?? ""
        let sslcert = params.get("sslcert") ?? ""
        let sslkey = params.get("sslkey") ?? ""
        let sslpassword = params.get("sslpassword") ?? ""
        let sslsni = params.get("sslsni") ?? "1"
        var tlsconfig = TlsClientConfig()
        match (sslmode) {
            case "disable" =>
                tlsconfig.verifyMode = CertificateVerifyMode.TrustAll
                return None
            case "allow" | "prefer" => tlsconfig.verifyMode = CertificateVerifyMode.TrustAll
            case "require" => tlsconfig.verifyMode = CertificateVerifyMode.TrustAll
            case "verify-ca" => tlsconfig.verifyMode = CertificateVerifyMode.TrustAll
            case "verify-full" =>
                tlsconfig.domain = host
                tlsconfig.verifyMode = CertificateVerifyMode.TrustAll
            case _ => return None
        }

        if (sslsni == "" || sslsni.startsWith("1")) {
            tlsconfig.domain = host
        }
        return tlsconfig
    }
    func parseHost(hostinfo: String) {
        var hosts = ArrayList<(String, UInt16)>()
        for (hp in hostinfo.split(",")) {
            let (h, _, p) = hp.partition(b':')
            let port = if (p.size > 0) {
                UInt16.tryParse(p) ?? 0
            } else {
                0u16
            }
            hosts.append((h, port))
        }
        return hosts
    }
}
