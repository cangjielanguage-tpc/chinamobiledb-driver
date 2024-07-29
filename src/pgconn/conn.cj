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

from std import format.*
from std import log.*
from std import math.*
from std import socket.*
from std import database.sql.*
from std import sync.AtomicInt64
from std import sync.*
from net import tls.*
import proto3.*
import error.*
import slog.*

let logger = slog.Default()

public enum ConnStatus <: Equatable<ConnStatus> {
    | Uninitialized
    | Connecting
    | Closed
    | Idle
    | Busy

    public func value(): UInt8 {
        match (this) {
            case Uninitialized => 0
            case Connecting => 1
            case Closed => 2
            case Idle => 3
            case Busy => 4
        }
    }

    public operator func ==(rhs: ConnStatus): Bool {
        return this.value() == rhs.value()
    }
    public operator func !=(rhs: ConnStatus): Bool {
        return this.value() != rhs.value()
    }
}

func startTls(socket: TcpSocket, tlscfg: TlsClientConfig): TlsSocket {
    let sslReq = SSLRequest()
    socket.write(sslReq.encode())
    socket.flush()
    logger.debug("send sslReq ${sslReq}")
    let buf = Array<UInt8>(1, item: 0)
    let len = socket.read(buf)
    if (len != 1) {
        throw SqlException("server not response SSLRequest")
    }
    if (buf[0] != b'S') {
        throw SqlException("server refused TLS connection")
    }

    let conn = TlsSocket.client(socket, session: None, clientConfig: tlscfg)
    return conn
}

public func connect(config: Config): PgConn {
    var socket = TcpSocket(config.host, config.port)
    socket.connect(timeout: config.connTimeout)
    var conn: StreamingSocket
    if (let Some(tlscfg) <- config.tlsconfig) {
        try {
            let tls = startTls(socket, tlscfg)
            tls.handshake(timeout: config.connTimeout)
            conn = tls
        } catch (ex: Exception) {
            if (config.sslmode == "prefer") {
                logger.debug("cannot connect with ssl. ${ex.toString()}")
                socket.close()
                socket = TcpSocket(config.host, config.port)
                socket.connect(timeout: config.connTimeout)
                conn = socket
            } else {
                throw ex
            }
        }
    } else {
        conn = socket
    }
    let pgConn = PgConn(conn, config)
    pgConn.startup()
    return pgConn
}

let objIdSeed = AtomicInt64(1)

public class PgConn {
    let config: Config
    let fb: Frontend
    var cn: StreamingSocket
    var pid: Int32 = 0
    var secretKey: Int32 = 0
    var params = HashMap<String, String>()
    var txStatus: Byte = b'I'
    var namei: Int64 = 0
    var peekedMsg: ?proto3.BackendMessage = None
    var status = ConnStatus.Connecting
    let statusMtx = ReentrantMutex()
    var statusStatement: String = ""
    let objId = objIdSeed.fetchAdd(1)
    let maxNoticeCount = 100
    let instanceLock = ReentrantMutex()
    var notices = ArrayList<NoticeResponse>()

    public init(cn: StreamingSocket, config: Config) {
        this.cn = cn
        this.config = config
        fb = Frontend(cn, cn)
    }
    public func toString(): String {
        cn.toString()
    }
    public func isClosed(): Bool {
        return cn.isClosed()
    }
    public func close(): Unit {
        if (status == ConnStatus.Closed) {
            return
        }
        status = ConnStatus.Closed
        statusStatement = ""
        let term = Terminate()
        this.send(term)
        flush()
        cn.close()
    }
    func asyncClose(): Unit {
        if (status == ConnStatus.Closed) {
            return
        }
        status = ConnStatus.Closed
        spawn {
             =>
            let term = Terminate()
            send(term)
            flush()
            cn.close()
        }
    }
    public func closeStmt(name: String) {
        let close = proto3.Close(name, b'S')
        this.send(close)
        let sync = Sync()
        this.send(sync)
        this.flush()
        readUntilReadyForQuery()
    }
    func readUntilReadyForQuery() {
        while (true) {
            if (let Ok(msg) <- receiveMessage()) {
                logger.debug("pgconn[${objId}] in readURFQ recv ${msg}")
                if (msg is ReadyForQuery) {
                    return
                }
            }
        }
    }
    func pgAuth(msg: AuthenticationMessage): Unit {
        match (msg) {
            case bm: AuthenticationOk => bm
            case bm: AuthenticationKerberosV5 => bm
            case bm: AuthenticationCleartextPassword =>
                let pm = PasswordMessage(config.password)
                this.send(pm)
                this.flush()
            case bm: AuthenticationMD5Password =>
                let digestedPassword = authMd5(config.user, config.password, bm.data)
                let pm = PasswordMessage(digestedPassword)
                this.send(pm)
                this.flush()
            case bm: AuthenticationSCMCredential => bm
            case bm: AuthenticationGSS => bm
            case bm: AuthenticationGSSContinue => bm
            case bm: AuthenticationSSPI => bm
            case bm: AuthenticationSASL => this.scramAuth(bm.mechanisms, config.password)
            case bm: AuthenticationSASLContinue => bm
            case bm: AuthenticationSASLFinal => bm
            case _ => ()
        }
    }
    func ogAuth(msg: AuthenticationMessage): Unit {
        match (msg) {
            case bm: AuthenticationOk => bm
            case bm: AuthenticationKerberosV5 => bm
            case bm: AuthenticationCleartextPassword =>
                let pm = PasswordMessage(config.password)
                this.send(pm)
                this.flush()
            case bm: AuthenticationMD5Password =>
                let digestedPassword = authMd5(config.user, config.password, bm.data)
                let pm = PasswordMessage(digestedPassword)
                this.send(pm)
                this.flush()
            case bm: AuthenticationSCMCredential => bm
            case bm: AuthenticationGSS => bm
            case bm: AuthenticationGSSContinue => bm
            case bm: AuthenticationSSPI => bm
            case bm: AuthenticationRFC5802 => if (bm.pwdMethod == 0 || bm.pwdMethod == 2) {
                let digestedPassword = RFC5802Algorithm(
                    config.password,
                    String.fromUtf8(bm.rnd64),
                    String.fromUtf8(bm.token),
                    "",
                    Int64(bm.iterstep),
                    "sha256"
                )
                let pm = PasswordMessage(digestedPassword)
                this.send(pm)
                this.flush()
            } else {
                throw SqlException("invalid AuthenticationRFC5802 message with pwdMethod(${bm.pwdMethod})")
            }
            case bm: AuthenticationSASLContinue => bm
            case bm: AuthenticationSASLFinal => bm
            case _ => ()
        }
    }
    func addNotice(notice: NoticeResponse): Unit {
        synchronized(instanceLock) {
            notices.append(notice)
            if (notices.size > maxNoticeCount) {
                notices.remove(0)
            }
        }
    }
    func getAllNotices(notice: NoticeResponse): ArrayList<NoticeResponse> {
        var ret: ArrayList<NoticeResponse>
        synchronized(instanceLock) {
            ret = notices
            notices = ArrayList<NoticeResponse>()
        }
        return ret
    }
    func startup(): Unit {
        var protocolVersion: Int32 = 196608
        if (config.scheme == DBType.OpenGauss) {
            protocolVersion = 196659
        }
        var sm = StartupMessage(protocolVersion, config.params)
        if (config.user != "") {
            sm.addParam("user", config.user)
        }
        if (config.database != "") {
            sm.addParam("database", config.database)
        }
        for ((k, v) in config.params) {
            sm.addParam(k, v)
        }
        this.send(sm)
        this.flush()
        while (true) {
            let m = receiveMessage()
            logger.debug("pgconn[${objId}] in startup recv ${m}")
            match (m) {
                case Ok(msg) => match (msg) {
                    case bm: AuthenticationMessage => if (config.scheme == DBType.Postgres) {
                        pgAuth(bm)
                    } else {
                        ogAuth(bm)
                    }
                    case bm: NegotiateProtocolVersion => bm
                    case bm: BackendKeyData =>
                        this.pid = bm.processID
                        this.secretKey = bm.secretkey
                    case bm: ParameterStatus => ()
                    case bm: ReadyForQuery =>
                        // 这是启动流程，因此这里无需加锁
                        status = ConnStatus.Idle
                        break
                    case bm: NoticeResponse => addNotice(bm)
                    case _ =>
                        cn.close()
                        throw SqlException("not support message(${msg}) in startup stage")
                }
                case Err(e) =>
                    cn.close()
                    throw e
            }
        }
    }
    func genStmtName(): String {
        this.namei++
        return "og_${namei.format("")}"
    }
    func canonicalPlaceholder(sql: String): String {
        let sqlBytes = sql.toArray()
        let sb = ArrayList<Byte>()
        var count = 1
        for (b in sqlBytes) {
            if (b == b'?') {
                sb.appendAll("$${count}".toArray())
                count++
            } else {
                sb.append(b)
            }
        }
        return String.fromUtf8(unsafe { sb.getRawArray()[0..sb.size] })
    }
    public func prepare(sql: String, paramOIDs: Array<Int32>): Result<StmtDescription> {
        while (true) {
            // 连接，这个可以选择往外抛异常，和一直等待，目前暂时做一直等待处理，后续增加配置处理
            match (lock("")) {
                case Some(v) =>
                    logger.info("${v.message}. sleep 1 second and try again")
                    sleep(Duration.second)
                case _ => break
            }
        }
        let query = canonicalPlaceholder(sql)
        // name总是使用匿名
        let name = ""
        let parse = Parse(name, query, paramOIDs)
        // 不在这里发送，因为不好进行线程安全处理
        // this.send(parse)
        // 应该不需要发送预备语句的Describe命令
        // let desc = Describe(b'S', name)
        // this.send(desc)
        // 先不发送sync，到执行语句再发sync
        // let sync = Sync()
        // this.send(sync)
        // this.flush()

        var stDesc = StmtDescription(name, query)
        stDesc.parse = Some(parse)
        // 先不进行消息接收，在statement执行时，再进行信息接收
        // var parseErr = false
        // var ex = SqlException()

        // while (true) {
        //     let m = receiveMessage()
        //     logger.debug("pgconn[${objId}] in prepare recv ${m}")
        //     match (m) {
        //         case Ok(msg) => match (msg) {
        //             case bm: ParameterDescription => stDesc.paramOIDs = bm.paramOids.clone()
        //             case bm: RowDescription => stDesc.fields = bm.fields.clone()
        //             case bm: ErrorResponse =>
        //                 // 这里知道出错了，但是还需要继续接收消息，一直到消息接收完，再去通知上层调用者
        //                 // 所以希望时这里记录错误，然后把错误信息返回给调用者，而不是在这里抛异常
        //                 ex = SqlException(bm.getMessage())
        //                 parseErr = true
        //             case bm: ReadyForQuery => break
        //             case _ => ()
        //         }
        //         case Err(e) =>
        //             unlock()
        //             return Err(e)
        //     }
        // }
        // if (parseErr) {
        //     unlock()
        //     return Err(ex)
        // }
        unlock("")
        return Ok(stDesc)
    }
    public func execParams(query: String, paramValues: Array<BindParameter>, paramOIDs: Array<Int32>): ResultReader {
        while(true) {
            // 锁连接，这个可以选择往外抛异常，和一直等待，目前暂时做一直等待处理，后续增加配置处理
            match(lock("")) {
                case Some(v) => 
                    logger.info("${v.message}. sleep 1 second and try again")
                    sleep(Duration.second)
                case _ => break
            }
        }
        let rr = execExtendedPrefix("", paramValues)
        if (rr.closed) {
            return rr
        }
        let paramFmts = Array<Int16>(paramValues.size, item: 1)
        let resultFormats = Array<Int16>(paramValues.size, item: 1)
        let parse = Parse("", query, paramOIDs)
        this.send(parse)
        let bind = Bind("", "", paramFmts, paramValues, resultFormats)
        this.send(bind)
        execExtendedSuffix(rr)
        return rr
    }
    public func execPrepared(sd: StmtDescription, paramValues: Array<BindParameter>): ResultReader {
        // 连接锁已经在statement中进行处理，因此这个函数不处理
        let rr = execExtendedPrefix(sd.localname, paramValues)
        if (rr.closed) {
            return rr
        }
        // 传给数据库的字段以文本为主，除去用户直接用二进制的对象，比如SqlBinary、SqlVarBinary、SqlClob、SqlBlob等，其他都会转为文本传输
        let paramFmts = Array<Int16>(paramValues.size, item: 0)
        for (index in 0..paramValues.size) {
            if (paramValues[index].binaryformat == true) {
                paramFmts[index] = 1
            }
        }
        // 数据库返回有的字段不支持二进制，比如aclitem，会导致服务返回异常，因此修改为文本方式，虽然牺牲了性能，但是胜在安全
        let resultFormats = Array<Int16>(sd.fields.size, item: 0)
        let bind = Bind("", sd.name, paramFmts, paramValues, resultFormats)
        this.send(bind)
        execExtendedSuffix(rr)
        return rr
    }
    func execExtendedPrefix(stname: String, paramValues: Array<BindParameter>) {
        let rr = ResultReader(this, stname)
        if (paramValues.size > Int64(UInt16.Max)) {
            rr.concludeCommand(CommandTag(""), "extended protocol limited to ${UInt16.Max} parameters")
            rr.closed = true
            unlock(stname)
            return rr
        }
        return rr
    }
    func execExtendedSuffix(rr: ResultReader) {
        let desc = Describe(b'P', "")
        this.send(desc)
        let exec = Execute()
        this.send(exec)
        let sync = Sync()
        this.send(sync)
        this.flush()
        rr.readUntilRowDescription()
        if (rr.commandConcluded) {
            if (rr.err != "") {
                throw SqlException(rr.err)
            }
        }
    }
    public func simpleExec(sql: String): ResultReader {
        while(true) {
            // 锁连接，这个可以选择往外抛异常，和一直等待，目前暂时做一直等待处理，后续增加配置处理
            match(lock("")) {
                case Some(v) => 
                    logger.info("${v.message}. sleep 1 second and try again")
                    sleep(Duration.second)
                case _ => break
            }
        }
        let rr = execExtendedPrefix("")
        if (rr.closed) {
            return rr
        }
        let query = proto3.Query(sql)
        this.send(query)
        rr.readUntilRowDescription()
        if (rr.commandConcluded) {
            if (rr.err != "") {
                rr.close()
                throw SqlException(rr.err)
            }
        }
        return rr
    }
    public func exec(sql: String) {
        let rr = simpleExec(sql)
        let (cmdtag, err) = rr.close()
        if (err != "") {
            throw SqlException(err)
        }
    }
    public func send(msg: FrontendMessage) {
        logger.debug("pgconn[${objId}] send ${msg}")
        fb.sendMessage(msg)
    }
    func receiveMessage(): Result<BackendMessage> {
        let msg: BackendMessage
        let m = peekMessage()
        match (m) {
            case None => return Err(SqlException("receive message timeout"))
            case Some(v) => msg = v
        }
        peekedMsg = None
        match (msg) {
            case bm: ReadyForQuery => txStatus = bm.status
            case bm: ParameterStatus => params.put(bm.paramName, bm.paramValue)
            case bm: ErrorResponse => if (bm.getSeverity() == "FATAL") {
                // FATAL也不关闭，让应用关闭，是否更好？
                synchronized(statusMtx) {
                    status = ConnStatus.Closed
                }
                cn.close()
                return Err(SqlException(bm.getMessage()))
            }
            case bm: NoticeResponse => addNotice(bm)
            case bm: NotificationResponse => ()
            case _ => ()
        }

        return Ok(msg)
    }
    func peekMessage(): ?BackendMessage {
        match (peekedMsg) {
            case Some(msg) => return msg
            case None => ()
        }
        try {
            peekedMsg = fb.receive(config.scheme)
        } catch (ex: Exception) {
            // 读数据异常，关闭连接
            cn.close()
            throw ex
        }
        return peekedMsg
    }
    public func flush() {
        // let flush = Flush()
        // this.send(flush)
        cn.flush()
    }
    public func lock(stname: String): ?SqlException {
        var ret: ?SqlException = None
        synchronized(statusMtx) {
            if (statusStatement == "") {
                // 如果当前锁的对象都是connection本身
                match (status) {
                    case ConnStatus.Busy => ret = Some(SqlException("conn busy"))
                    case ConnStatus.Closed => ret = Some(SqlException("conn closed"))
                    case ConnStatus.Uninitialized => throw SqlException("conn uninitialized")
                    case _ =>
                        status = ConnStatus.Busy
                        statusStatement = stname
                }
            } else {
                // 如果当前锁的对象是statement
                if (stname != "") {
                    if (statusStatement == stname) {
                        // 如果是同一个statement在重复锁，目前按照与锁一次相同的方式处理
                    } else {
                        // 另一个statement已经锁了
                        ret = Some(SqlException("conn is busy processing another statement(${statusStatement})"))
                    }
                } else {
                    ret = Some(SqlException("conn is busy processing statement(${statusStatement})"))
                }
            }
        }
        return ret
    }
    public func unlock(stname: String) {
        synchronized(statusMtx) {
            if (statusStatement == "") {
                // 如果当前锁的对象是connection
                if (stname == "") {
                    // 如果要解锁的对象是connection
                    match (status) {
                        case ConnStatus.Busy => status = ConnStatus.Idle
                        case ConnStatus.Closed => ()
                        case _ => throw SqlException("BUG: cannot unlock unlocked connection")
                    }
                } else {
                    // 如果要解锁的对象是statement
                    match (status) {
                        case ConnStatus.Busy => throw SqlException(
                            "the connection is locked by itself. cannot unlock the connection by the statement(${stname})"
                        )
                        case _ => ()
                    }
                }
            } else {
                // 如果当前锁的对象是statement
                if (stname != "") {
                    if (statusStatement == stname) {
                        // 如果是同一个statement，那么可以解锁
                        status = ConnStatus.Idle
                        statusStatement = ""
                    } else {
                        throw SqlException(
                            "the connection is locked by the statement(${statusStatement}). cannot unlock the connection by the statement(${stname})"
                        )
                    }
                } else {
                    throw SqlException("cannot unlock. the conn is busy processing the statement(${statusStatement})")
                }
            }
        }
    }
    func scramAuth(mechanisms: Array<String>, password: String) {
        let sc = scramClient(mechanisms, password)
        let saslInitResp = SASLInitialResponse("SCRAM-SHA-256", sc.clientFirstMessage())
        send(saslInitResp)
        flush()
        let saslContinue = rxSASLContinue()
        sc.recvContinueMsg(saslContinue.data)
        let saslResponse = SASLResponse(sc.clientFinalMessage().toArray())
        send(saslResponse)
        flush()
        let saslFinal = rxSASLFinal()
        return sc.recvFinalMsg(saslFinal.data)
    }
    func rxSASLContinue(): AuthenticationSASLContinue {
        let m = receiveMessage()
        logger.debug("pgconn[${objId}] in rxSASLContinue recv ${m}")
        match (m) {
            case Ok(msg) => match (msg) {
                case bm: AuthenticationSASLContinue => return bm
                case bm: ErrorResponse => throw SqlException(bm.getMessage())
                case _ => ()
            }
            case _ => ()
        }
        throw SqlException("expected AuthenticationSASLContinue message but received unexpected message ${m}")
    }
    func rxSASLFinal(): AuthenticationSASLFinal {
        let m = receiveMessage()
        logger.debug("pgconn[${objId}] in rxSASLFinal recv ${m}")
        match (m) {
            case Ok(msg) => match (msg) {
                case bm: AuthenticationSASLFinal => return bm
                case bm: ErrorResponse => throw SqlException(bm.getMessage())
                case _ => ()
            }
            case _ => ()
        }
        throw SqlException("expected AuthenticationSASLFinal message but received unexpected message ${m}")
    }

    public func getParams(): Map<String, String> {
        return HashMap<String, String>(params)
    }

    public func getStatus(): ConnStatus {
        return status
    }
}
