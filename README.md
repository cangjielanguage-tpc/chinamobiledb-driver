# 磐维数据库（ChinamobileDB)仓颉语言驱动

## 介绍

磐维数据库驱动是基于仓颉社区opengauss-driver 2023年11月1日的版本上进行改造的版本，比如进行了消息传输格式、某些消息处理改造、数据类型处理改造等方式的修改。

消息通信协议参考 https://www.postgresql.org/docs/9.2/protocol.html

数据库接口参考 Cangjie Library User Guide 0.45.2 (zh).pdf 的 1.7 database包

## 特性

1. 支持完整的仓颉database包的接口
2. 与数据库通信以文本通信为主，二进制通信为辅
3. 支持尽可能多的SqlDataType与数据库类型之间的转换
4. 支持配置主备集群实例到连接串中，并且自动把DDL、DML、DCL发给主实例。另外，transaction事务也会连接主实例来完成。[连接数据库主备集群说明](/CLUSTER.md)

## 开发计划

1. 2024.6.30 完成基础功能，提供Beta版本
2. 2025.6.30 开发高级功能，提供试用版本
3. 2025.10.30 发布正式版本

## 1. 编译和测试

工程目录结构  

```shell
|---crypto-develop  依赖的加密算法库目录
|---data  测试用例SQL等文件目录
|---samples  数据库驱动使用示例目录
|---src      数据库源码目录，单元测试源码在src/test下
|---module.json
|---README.md
```

### 1.1 编译步骤

更新依赖：  
`$> cjpm update`

清理工程，在工程根目录下运行：  
`$> cjpm clean`

编译工程，在工程根目录下运行：  
`$> cjpm build`

编译的静态库位于：

`build/release/opengauss_driver/chunkreader.cjo`<br>
`build/release/opengauss_driver/collections.cjo`<br>
`build/release/opengauss_driver/driver.cjo`<br>
`build/release/opengauss_driver/error.cjo`<br>

`build/release/opengauss_driver/interx.cjo`

`build/release/opengauss_driver/num.cjo`<br>
`build/release/opengauss_driver/pgconn.cjo`<br>
`build/release/opengauss_driver/proto3.cjo`<br>
`build/release/opengauss_driver/sema.cjo`<br>
`build/release/opengauss_driver/slog.cjo`<br>
`build/release/opengauss_driver/sqlpool.cjo`<br>
`build/release/opengauss_driver/subtle.cjo`<br>
`build/release/opengauss_driver/tinypool.cjo`<br>
`build/release/opengauss_driver/url.cjo`<br>
`build/release/opengauss_driver/utils.cjo`<br>
`build/release/zuchongzhi/bits.cjo`<br>
`build/release/zuchongzhi/crypto.agreement.cjo`<br>
`build/release/zuchongzhi/crypto.cjo`<br>
`build/release/zuchongzhi/crypto.digests.cjo`<br>
`build/release/zuchongzhi/crypto.encoding.cjo`<br>
`build/release/zuchongzhi/crypto.io.cjo`<br>
`build/release/zuchongzhi/crypto.macs.cjo`<br>
`build/release/zuchongzhi/crypto.modes.cjo`<br>
`build/release/zuchongzhi/crypto.padding.cjo`<br>
`build/release/zuchongzhi/crypto.parameters.cjo`<br>
`build/release/zuchongzhi/enc.cjo`<br>
`build/release/zuchongzhi/kdf.cjo`<br>

### 1.2 单元测试

a) 把data/simpletest.sql的表创建到数据库中

b) 根据需要修改env.props中的数据库连接串connectionString

c) 测试运行src/test目录下的子目录，举例如下：  
`$> cjpm test src/test/driver`

## 2. 在工程中使用数据库驱动

### 2.1 导入数据库驱动的静态库

在工程的module.json中引入数据库驱动的静态库：

<font color='red'>**v0.1.2版本添加了interx包，注意在module.json中新增引用，类似这样："opengauss_driver_interx": "../../build/release/opengauss_driver/interx.cjo",**</font>

```
  "package_requires": {
    "package_option": {
            "opengauss_driver_chunkreader": "${path_driver_project}/build/release/opengauss_driver/chunkreader.cjo",
            "opengauss_driver_collections": "${path_driver_project}/build/release/opengauss_driver/collections.cjo",
            "opengauss_driver_driver": "${path_driver_project}/build/release/opengauss_driver/driver.cjo",
            "opengauss_driver_error": "${path_driver_project}/build/release/opengauss_driver/error.cjo",
            "opengauss_driver_interx": "${path_driver_project}/build/release/opengauss_driver/interx.cjo",
            "opengauss_driver_num": "${path_driver_project}/build/release/opengauss_driver/num.cjo",
            "opengauss_driver_pgconn": "${path_driver_project}/build/release/opengauss_driver/pgconn.cjo",
            "opengauss_driver_proto3": "${path_driver_project}/build/release/opengauss_driver/proto3.cjo",
            "opengauss_driver_sema": "${path_driver_project}/build/release/opengauss_driver/sema.cjo",
            "opengauss_driver_slog": "${path_driver_project}/build/release/opengauss_driver/slog.cjo",
            "opengauss_driver_sqlpool": "${path_driver_project}/build/release/opengauss_driver/sqlpool.cjo",
            "opengauss_driver_subtle": "${path_driver_project}/build/release/opengauss_driver/subtle.cjo",
            "opengauss_driver_tinypool": "${path_driver_project}/build/release/opengauss_driver/tinypool.cjo",
            "opengauss_driver_url": "${path_driver_project}/build/release/opengauss_driver/url.cjo",
            "opengauss_driver_utils": "${path_driver_project}/build/release/opengauss_driver/utils.cjo",
            "zuchongzhi_bits": "${path_driver_project}/build/release/zuchongzhi/bits.cjo",
            "zuchongzhi_crypto.agreement": "${path_driver_project}/build/release/zuchongzhi/crypto.agreement.cjo",
            "zuchongzhi_crypto": "${path_driver_project}/build/release/zuchongzhi/crypto.cjo",
            "zuchongzhi_crypto.digests": "${path_driver_project}/build/release/zuchongzhi/crypto.digests.cjo",
            "zuchongzhi_crypto.encoding": "${path_driver_project}/build/release/zuchongzhi/crypto.encoding.cjo",
            "zuchongzhi_crypto.io": "${path_driver_project}/build/release/zuchongzhi/crypto.io.cjo",
            "zuchongzhi_crypto.macs": "${path_driver_project}/build/release/zuchongzhi/crypto.macs.cjo",
            "zuchongzhi_crypto.modes": "${path_driver_project}/build/release/zuchongzhi/crypto.modes.cjo",
            "zuchongzhi_crypto.padding": "${path_driver_project}/build/release/zuchongzhi/crypto.padding.cjo",
            "zuchongzhi_crypto.parameters": "${path_driver_project}/build/release/zuchongzhi/crypto.parameters.cjo",
            "zuchongzhi_enc": "${path_driver_project}/build/release/zuchongzhi/enc.cjo",
            "zuchongzhi_kdf": "${path_driver_project}/build/release/zuchongzhi/kdf.cjo"
    },
    "path_option": []
  },
```

### 2.2 连接数据库并执行

```
from std import database.sql.*
from std import time.*
from std import io.*
from opengauss_driver import driver.*
from opengauss_driver import pgconn.{bytesToDateTime, stringToDateTime}
from opengauss_driver import utils.*

main(): Int64 {
    var url = "chinamobiledb://bes:password@192.168.1.123:5432/bes?sslmode=disable"
    let drvopt = DriverManager.getDriver("chinamobiledb")
    var drv: Driver
    match (drvopt) {
        case Some(v) => drv = v
        case None =>
            println("cannot get the chinamobiledb driver")
            return 1
    }
    let ds = drv.open(url)
    try (conn = ds.connect()) {
        let metadata = conn.getMetaData()
        var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
        var statement = conn.prepareStatement(sql)
        var char1 = SqlChar("09:18:23")
        var varchar1 = SqlVarchar("19:28:33.312")
        var clob1value = "21:58:53.651712"
        var clob1bas = ByteArrayStream()
        clob1bas.write(clob1value.toArray())
        var clob1 = SqlClob(clob1bas)
        var blob1value = "22:31:41.31242"
        var blob1bas = ByteArrayStream()
        blob1bas.write(blob1value.toArray())
        var blob1 = SqlBlob(blob1bas)
        var boolean1 = SqlBool(true)
        var tinyint1 = SqlByte(113i8)
        var smallint1 = SqlSmallInt(-21i16)
        var integer1 = SqlInteger(-19897i32)
        var bigint1 = SqlBigInt(108917i64)
        var real1 = SqlReal(909.91f32)
        var double1 = SqlDouble(9571781818.9819f64)
        var date1tmp = DateTime.parse("2020-12-02", "yyyy-MM-dd")
        var date1 = SqlDate(date1tmp)
        var time1tmp = DateTime.parse("2018-03-09 10:11:51 123456389", "yyyy-MM-dd HH:mm:ss SSS")
        var time1 = SqlTime(time1tmp)
        var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
        var timetz1 = SqlTimeTz(time1tztmp)
        var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
        var timestamp1 = SqlTimestamp(timestamp1tmp)
        var interval1 = SqlInterval(time.Duration.second * 28237)
        var updateresult = statement.update(
            char1,
            varchar1,
            clob1,
            blob1,
            boolean1,
            tinyint1,
            smallint1,
            integer1,
            bigint1,
            real1,
            double1,
            date1,
            time1,
            timetz1,
            timestamp1,
            interval1
        )
        statement.close()

        sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
        statement = conn.prepareStatement(sql)
        var char1Got = SqlChar("")
        var varchar1Got = SqlVarchar("")
        var tmp = ByteArrayStream()
        var clob1Got = SqlClob(tmp)
        var blob1Got = SqlBlob(tmp)
        var boolean1Got = SqlBool(true)
        var tinyint1Got = SqlByte(0i8)
        var smallint1Got = SqlSmallInt(0i16)
        var integer1Got = SqlInteger(0i32)
        var bigint1Got = SqlBigInt(0i64)
        var real1Got = SqlDouble(0.0f64)
        var double1Got = SqlDouble(0.0f64)
        var date1Got = SqlDate(DateTime.now())
        var time1Got = SqlTime(DateTime.now())
        var timetz1Got = SqlTime(DateTime.now())
        var timestamp1Got = SqlTimeTz(DateTime.now())
        var interval1Got = SqlInterval(Duration.second)
        let queryResult = statement.query(varchar1)
        var count = 0
        while (queryResult.next(
                char1Got,
                varchar1Got,
                clob1Got,
                blob1Got,
                boolean1Got,
                tinyint1Got,
                smallint1Got,
                integer1Got,
                bigint1Got,
                real1Got,
                double1Got,
                date1Got,
                time1Got,
                timetz1Got,
                timestamp1Got,
                interval1Got
            )) {
            println("${char1Got.value.toString().trimAscii()} == ${char1.value.toString().trimAscii()}");
            println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
            println("${boolean1Got.value} == ${boolean1.value}");
            println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
            println("${smallint1Got.value.toString()} == ${smallint1.value}");
            println("${integer1Got.value} == ${integer1.value}");
            println("${bigint1Got.value} == ${bigint1.value}");
            println("${real1Got.value.toString()} == ${real1.value}");
            println("${double1Got.value.toString()} == ${double1.value}");
            println("${date1Got.value.toString()} == ${date1.value}");
            println("${time1Got.value.toString()} == ${time1.value}");
            println("${timetz1Got.value.toString()} == ${timetz1.value}");
            println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
            println("zoneId=${timestamp1Got.value.zoneId}")
            println("${interval1Got.value.toString()} == ${interval1.value}");
            count++
        }
        statement.close()

        sql = "delete from typetest1 where varchar1 = ?"
        statement = conn.prepareStatement(sql)
        statement.update(varchar1)
        statement.close()
    } catch (ex: Exception) {
        ex.printStackTrace()
    }

    return 0
}
```

## 3. 变更历史

- v0.1.2
  
  支持连接串配置主备集群实例地址，DDL/DML/DCL类型的sql自动路由到主实例
  
  修改仓颉连接池PooledDatasource配置超时时发生异常的问题
  
  添加了interx包，注意在module.json中进行引用，类似这样："opengauss_driver_interx": "../../build/release/opengauss_driver/interx.cjo",

- v0.1.1
  
  支持完整的仓颉database包的接口
  
  与数据库通信以文本通信为主，二进制通信为辅
  
  支持尽可能多的SqlDataType与数据库类型之间的转换

## 4. 技术支持和建议

本项目由[北京宝兰德软件股份有限公司](https://www.bessystem.com)研发团队实现并维护。 欢迎大家试用，并提供宝贵的意见和建议。<br>

技术支持和意见反馈请提[Issue](https://gitee.com/HW-PLLAB/chinamobiledb-driver/issues)。
