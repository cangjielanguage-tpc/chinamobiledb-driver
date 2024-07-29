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

package test.sqltypes

from std import unittest.*
from std import unittest.testmacro.*
from std import database.sql.*
from std import io.*
from std import time.*
from std import format.*
from std import convert.*
import driver.*
import num.*
import utils.{bytesToString, BytesExtension, getEnvString, loadDefaultEnv}

@Test
public class TestTypes {
    @TestCase
    func testSqlChar(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlChar("c1")
            var varchar1 = SqlChar("c2")
            var clob1 = SqlChar("c3")
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("cgc4".toArray())
            var boolean1 = SqlChar("true")
            var tinyint1 = SqlChar("5")
            var smallint1 = SqlChar("6")
            var integer1 = SqlChar("7")
            var bigint1 = SqlChar("8")
            var real1 = SqlChar("9")
            var double1 = SqlChar("10")
            var date1 = SqlChar("2020-01-01")
            var time1 = SqlChar("20:01:01")
            var timetz1 = SqlChar("20:01:02+08")
            var timestamp1 = SqlChar("2020-01-05 01:10:11")
            var interval1 = SqlChar("1000")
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlChar("")
            var varchar1Got = SqlChar("")
            var clob1Got = SqlChar("")
            var blob1Got = SqlChar("")
            var boolean1Got = SqlChar("")
            var tinyint1Got = SqlChar("")
            var smallint1Got = SqlChar("")
            var integer1Got = SqlChar("")
            var bigint1Got = SqlChar("")
            var real1Got = SqlChar("")
            var double1Got = SqlChar("")
            var date1Got = SqlChar("")
            var time1Got = SqlChar("")
            var timetz1Got = SqlChar("")
            var timestamp1Got = SqlChar("")
            var interval1Got = SqlChar("")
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
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                @Assert(clob1Got.value.toString() == clob1.value.toString())
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                @Assert(real1Got.value.toString() == real1.value.toString())
                @Assert(double1Got.value.toString() == double1.value.toString())
                var date1GotTime = DateTime.parse(date1Got.value, "yyyy-MM-dd HH:mm:ss")
                var date1Time = DateTime.parse(date1.value + " 00:00:00", "yyyy-MM-dd HH:mm:ss")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                var time1GotTime = DateTime.parse("1970-01-01 " + time1Got.value, "yyyy-MM-dd HH:mm:ss")
                var time1Time = DateTime.parse("1970-01-01 " + time1.value, "yyyy-MM-dd HH:mm:ss")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                var timetz1GotTime = DateTime.parse("1970-01-01 " + timetz1Got.value, "yyyy-MM-dd HH:mm:ssO")
                var timetz1Time = DateTime.parse("1970-01-01 " + timetz1.value, "yyyy-MM-dd HH:mm:ssO")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                @Assert(interval1Got.value.toString() == interval1.value.toString() + " days")
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlVarchar(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlVarchar("vc1")
            var varchar1 = SqlVarchar("vc2")
            var clob1 = SqlVarchar("vc3")
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("vcgc4".toArray())
            var boolean1 = SqlVarchar("false")
            var tinyint1 = SqlVarchar("15")
            var smallint1 = SqlVarchar("16")
            var integer1 = SqlVarchar("17")
            var bigint1 = SqlVarchar("18")
            var real1 = SqlVarchar("19")
            var double1 = SqlVarchar("20")
            var date1 = SqlVarchar("2021-01-01")
            var time1 = SqlVarchar("21:01:01")
            var timetz1 = SqlVarchar("21:01:02+08")
            var timestamp1 = SqlVarchar("2021-01-05 01:10:11")
            var interval1 = SqlVarchar("2000")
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlVarchar("")
            var varchar1Got = SqlVarchar("")
            var clob1Got = SqlVarchar("")
            var blob1Got = SqlVarchar("")
            var boolean1Got = SqlVarchar("")
            var tinyint1Got = SqlVarchar("")
            var smallint1Got = SqlVarchar("")
            var integer1Got = SqlVarchar("")
            var bigint1Got = SqlVarchar("")
            var real1Got = SqlVarchar("")
            var double1Got = SqlVarchar("")
            var date1Got = SqlVarchar("")
            var time1Got = SqlVarchar("")
            var timetz1Got = SqlVarchar("")
            var timestamp1Got = SqlVarchar("")
            var interval1Got = SqlVarchar("")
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
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                @Assert(clob1Got.value.toString() == clob1.value.toString())
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                @Assert(real1Got.value.toString() == real1.value.toString())
                @Assert(double1Got.value.toString() == double1.value.toString())
                var date1GotTime = DateTime.parse(date1Got.value, "yyyy-MM-dd HH:mm:ss")
                var date1Time = DateTime.parse(date1.value + " 00:00:00", "yyyy-MM-dd HH:mm:ss")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                var time1GotTime = DateTime.parse("1970-01-01 " + time1Got.value, "yyyy-MM-dd HH:mm:ss")
                var time1Time = DateTime.parse("1970-01-01 " + time1.value, "yyyy-MM-dd HH:mm:ss")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                var timetz1GotTime = DateTime.parse("1970-01-01 " + timetz1Got.value, "yyyy-MM-dd HH:mm:ssO")
                var timetz1Time = DateTime.parse("1970-01-01 " + timetz1.value, "yyyy-MM-dd HH:mm:ssO")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                @Assert(interval1Got.value.toString() == interval1.value.toString() + " days")
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlClob(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "clob1"
            var char1bas = ByteArrayStream()
            char1bas.write(char1value.toArray())
            var char1 = SqlClob(char1bas)
            let varchar1value = "clob2"
            var varchar1bas = ByteArrayStream()
            varchar1bas.write(varchar1value.toArray())
            var varchar1 = SqlClob(varchar1bas)
            var varchar1querybas = ByteArrayStream()
            varchar1querybas.write(varchar1value.toArray())
            var varchar1query = SqlClob(varchar1querybas)
            var clob1value = "clob3"
            var clob1bas = ByteArrayStream()
            clob1bas.write(clob1value.toArray())
            var clob1 = SqlClob(clob1bas)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("clobgc4".toArray())
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1bas = ByteArrayStream()
            boolean1bas.write(boolean1value.toArray())
            var boolean1 = SqlClob(boolean1bas)
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlClob(tinyint1bas)
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlClob(smallint1bas)
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlClob(integer1bas)
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlClob(bigint1bas)
            var real1value = 19.0f32
            var real1bas = ByteArrayStream()
            real1bas.write(Float32Bits(real1value).to_be_bytes())
            var real1 = SqlClob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(Float64Bits(double1value).to_be_bytes())
            var double1 = SqlClob(double1bas)
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = ByteArrayStream()
            var char1Got = SqlClob(tmp)
            var varchar1Got = SqlClob(tmp)
            var clob1Got = SqlClob(tmp)
            var blob1Got = SqlClob(tmp)
            var boolean1Got = SqlClob(tmp)
            var tinyint1Got = SqlClob(tmp)
            var smallint1Got = SqlClob(tmp)
            var integer1Got = SqlClob(tmp)
            var bigint1Got = SqlClob(tmp)
            var real1Got = SqlClob(tmp)
            var double1Got = SqlClob(tmp)
            var date1Got = SqlClob(tmp)
            var time1Got = SqlClob(tmp)
            var timetz1Got = SqlClob(tmp)
            var timestamp1Got = SqlClob(tmp)
            var interval1Got = SqlClob(tmp)
            let queryResult = statement.query(varchar1query)
            let buffer = Array<Byte>(10000, item: 0)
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
                var tmpcmpstr = inputStreamToString(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = inputStreamToString(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = inputStreamToString(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = inputStreamToString(blob1Got.value)
                println("${tmpcmpstr}==${bytesToString(blob1.value)}")
                @Assert(tmpcmpstr.trimAscii() == bytesToString(blob1.value))
                tmpcmpstr = inputStreamToString(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = inputStreamToString(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = inputStreamToString(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = inputStreamToString(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = inputStreamToString(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = inputStreamToString(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = inputStreamToString(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = inputStreamToString(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = inputStreamToString(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = inputStreamToString(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = inputStreamToString(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = inputStreamToString(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var varchar1querybas2 = ByteArrayStream()
            varchar1querybas2.write(varchar1value.toArray())
            var varchar1query2 = SqlClob(varchar1querybas2)
            statement.query(varchar1query2)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlBinary(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "binary1"
            var char1 = SqlBinary(char1value.toArray())
            let varchar1value = "binary2"
            var varchar1 = SqlBinary(varchar1value.toArray())
            var clob1value = "binary3"
            var clob1 = SqlBinary(clob1value.toArray())
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("binarygc4".toArray())
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1 = SqlBinary(boolean1value.toArray())
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlBinary(tinyint1bas.readToEnd())
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlBinary(smallint1bas.readToEnd())
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlBinary(integer1bas.readToEnd())
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlBinary(bigint1bas.readToEnd())
            var real1value = 19.0f32
            var real1 = SqlBinary(Float32Bits(real1value).to_be_bytes())
            var double1value = 20.0f64
            var double1 = SqlBinary(Float64Bits(double1value).to_be_bytes())
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = Array<Byte>()
            var char1Got = SqlBinary(tmp)
            var varchar1Got = SqlBinary(tmp)
            var clob1Got = SqlBinary(tmp)
            var blob1Got = SqlBinary(tmp)
            var boolean1Got = SqlBinary(tmp)
            var tinyint1Got = SqlBinary(tmp)
            var smallint1Got = SqlBinary(tmp)
            var integer1Got = SqlBinary(tmp)
            var bigint1Got = SqlBinary(tmp)
            var real1Got = SqlBinary(tmp)
            var double1Got = SqlBinary(tmp)
            var date1Got = SqlBinary(tmp)
            var time1Got = SqlBinary(tmp)
            var timetz1Got = SqlBinary(tmp)
            var timestamp1Got = SqlBinary(tmp)
            var interval1Got = SqlBinary(tmp)
            let queryResult = statement.query(varchar1)
            let buffer = Array<Byte>(10000, item: 0)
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
                var tmpcmpstr = bytesToString(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = bytesToString(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = bytesToString(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = bytesToString(blob1Got.value)
                println("${tmpcmpstr}==${bytesToString(blob1.value)}")
                @Assert(tmpcmpstr.trimAscii() == bytesToString(blob1.value))
                tmpcmpstr = bytesToString(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = bytesToString(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = bytesToString(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = bytesToString(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = bytesToString(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = bytesToString(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = bytesToString(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = bytesToString(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = bytesToString(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = bytesToString(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = bytesToString(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = bytesToString(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlVarBinary(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "varbinary1"
            var char1 = SqlVarBinary(char1value.toArray())
            let varchar1value = "varbinary2"
            var varchar1 = SqlVarBinary(varchar1value.toArray())
            var clob1value = "varbinary3"
            var clob1 = SqlVarBinary(clob1value.toArray())
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlVarBinary("varbinarygc4".toArray())
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1 = SqlVarBinary(boolean1value.toArray())
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlVarBinary(tinyint1bas.readToEnd())
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlVarBinary(smallint1bas.readToEnd())
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlVarBinary(integer1bas.readToEnd())
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlVarBinary(bigint1bas.readToEnd())
            var real1value = 19.0f32
            var real1 = SqlVarBinary(Float32Bits(real1value).to_be_bytes())
            var double1value = 20.0f64
            var double1 = SqlVarBinary(Float64Bits(double1value).to_be_bytes())
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = Array<Byte>()
            var char1Got = SqlVarBinary(tmp)
            var varchar1Got = SqlVarBinary(tmp)
            var clob1Got = SqlVarBinary(tmp)
            var blob1Got = SqlVarBinary(tmp)
            var boolean1Got = SqlVarBinary(tmp)
            var tinyint1Got = SqlVarBinary(tmp)
            var smallint1Got = SqlVarBinary(tmp)
            var integer1Got = SqlVarBinary(tmp)
            var bigint1Got = SqlVarBinary(tmp)
            var real1Got = SqlVarBinary(tmp)
            var double1Got = SqlVarBinary(tmp)
            var date1Got = SqlVarBinary(tmp)
            var time1Got = SqlVarBinary(tmp)
            var timetz1Got = SqlVarBinary(tmp)
            var timestamp1Got = SqlVarBinary(tmp)
            var interval1Got = SqlVarBinary(tmp)
            let queryResult = statement.query(varchar1)
            let buffer = Array<Byte>(10000, item: 0)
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
                var tmpcmpstr = bytesToString(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = bytesToString(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = bytesToString(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = bytesToString(blob1Got.value)
                println("${tmpcmpstr}==${bytesToString(blob1.value)}")
                @Assert(tmpcmpstr.trimAscii() == bytesToString(blob1.value))
                tmpcmpstr = bytesToString(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = bytesToString(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = bytesToString(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = bytesToString(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = bytesToString(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = bytesToString(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = bytesToString(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = bytesToString(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = bytesToString(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = bytesToString(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = bytesToString(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = bytesToString(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlBlob(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            let char1value = "blob1"
            var char1bas = ByteArrayStream()
            char1bas.write(char1value.toArray())
            var char1 = SqlBlob(char1bas)
            let varchar1value = "blob2"
            var varchar1bas = ByteArrayStream()
            varchar1bas.write(varchar1value.toArray())
            var varchar1 = SqlBlob(varchar1bas)
            var varchar1querybas = ByteArrayStream()
            varchar1querybas.write(varchar1value.toArray())
            var varchar1query = SqlBlob(varchar1querybas)
            var clob1value = "blob3"
            var clob1bas = ByteArrayStream()
            clob1bas.write(clob1value.toArray())
            var clob1 = SqlBlob(clob1bas)
            var blob1value = "blobgc4"
            var blob1bas = ByteArrayStream()
            blob1bas.write(blob1value.toArray())
            var blob1 = SqlBlob(blob1bas)
            // 二进制类型boolean需要0或1
            var boolean1value = "1"
            var boolean1bas = ByteArrayStream()
            boolean1bas.write(boolean1value.toArray())
            var boolean1 = SqlBlob(boolean1bas)
            // 二进制类型数字需要二进制
            var tinyint1value = 15
            var tinyint1bas = ByteArrayStream()
            tinyint1bas.write(UInt8(tinyint1value))
            var tinyint1 = SqlBlob(tinyint1bas)
            var smallint1value = 16
            var smallint1bas = ByteArrayStream()
            smallint1bas.write(0)
            smallint1bas.write(UInt8(smallint1value))
            var smallint1 = SqlBlob(smallint1bas)
            var integer1value = 17
            var integer1bas = ByteArrayStream()
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(0)
            integer1bas.write(UInt8(integer1value))
            var integer1 = SqlBlob(integer1bas)
            var bigint1value = 18
            var bigint1bas = ByteArrayStream()
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(0)
            bigint1bas.write(UInt8(bigint1value))
            var bigint1 = SqlBlob(bigint1bas)
            var real1value = 19.0f32
            var real1bas = ByteArrayStream()
            real1bas.write(Float32Bits(real1value).to_be_bytes())
            var real1 = SqlBlob(real1bas)
            var double1value = 20.0f64
            var double1bas = ByteArrayStream()
            double1bas.write(Float64Bits(double1value).to_be_bytes())
            var double1 = SqlBlob(double1bas)
            // 时间使用二进制目前存在一些问题，因此目前先不使用二进制测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(
                time.Duration.day * 23456 + time.Duration.hour * 13 + time.Duration.minute * 29 + time.Duration.second *
                    37
            )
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var tmp = ByteArrayStream()
            var char1Got = SqlBlob(tmp)
            var varchar1Got = SqlBlob(tmp)
            var clob1Got = SqlBlob(tmp)
            var blob1Got = SqlBlob(tmp)
            var boolean1Got = SqlBlob(tmp)
            var tinyint1Got = SqlBlob(tmp)
            var smallint1Got = SqlBlob(tmp)
            var integer1Got = SqlBlob(tmp)
            var bigint1Got = SqlBlob(tmp)
            var real1Got = SqlBlob(tmp)
            var double1Got = SqlBlob(tmp)
            var date1Got = SqlBlob(tmp)
            var time1Got = SqlBlob(tmp)
            var timetz1Got = SqlBlob(tmp)
            var timestamp1Got = SqlBlob(tmp)
            var interval1Got = SqlBlob(tmp)
            let queryResult = statement.query(varchar1query)
            let buffer = Array<Byte>(10000, item: 0)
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
                var tmpcmpstr = inputStreamToString(char1Got.value)
                println("${tmpcmpstr}==${char1value}")
                @Assert(tmpcmpstr.trimAscii() == char1value)
                tmpcmpstr = inputStreamToString(varchar1Got.value)
                println("${tmpcmpstr}==${varchar1value}")
                @Assert(tmpcmpstr == varchar1value)
                tmpcmpstr = inputStreamToString(clob1Got.value)
                println("${tmpcmpstr}==${clob1value}")
                @Assert(tmpcmpstr == clob1value)
                tmpcmpstr = inputStreamToString(blob1Got.value)
                println("${tmpcmpstr}==${blob1value}")
                @Assert(tmpcmpstr.trimAscii() == blob1value)
                tmpcmpstr = inputStreamToString(boolean1Got.value)
                println("${tmpcmpstr}==${boolean1value}")
                @Assert(tmpcmpstr[0] == (boolean1value == "1").toString()[0])
                tmpcmpstr = inputStreamToString(tinyint1Got.value)
                println("${tmpcmpstr}==${tinyint1value}")
                @Assert(tmpcmpstr == tinyint1value.toString())
                tmpcmpstr = inputStreamToString(smallint1Got.value)
                println("${tmpcmpstr}==${smallint1value}")
                @Assert(tmpcmpstr == smallint1value.toString())
                tmpcmpstr = inputStreamToString(integer1Got.value)
                println("${tmpcmpstr}==${integer1value}")
                @Assert(tmpcmpstr == integer1value.toString())
                tmpcmpstr = inputStreamToString(bigint1Got.value)
                println("${tmpcmpstr}==${bigint1value}")
                @Assert(tmpcmpstr == bigint1value.toString())
                tmpcmpstr = inputStreamToString(real1Got.value)
                println("${tmpcmpstr}==${real1value}")
                @Assert(tmpcmpstr == real1value.toString())
                tmpcmpstr = inputStreamToString(double1Got.value)
                println("${tmpcmpstr}==${double1value}")
                @Assert(tmpcmpstr == double1value.toString())
                var strtmp = inputStreamToString(date1Got.value)
                var date1GotTime = stringToDateTime(strtmp)
                var date1Time = date1.value
                println("${date1GotTime}==${date1Time}")
                @Assert(date1GotTime.year == date1Time.year)
                @Assert(date1GotTime.month == date1Time.month)
                @Assert(date1GotTime.dayOfMonth == date1Time.dayOfMonth)
                strtmp = inputStreamToString(time1Got.value)
                var time1GotTime = stringToDateTime(strtmp)
                var time1Time = time1.value
                println("${time1GotTime}==${time1Time}")
                @Assert(time1GotTime.hour == time1Time.hour)
                @Assert(time1GotTime.minute == time1Time.minute)
                @Assert(time1GotTime.second == time1Time.second)
                strtmp = inputStreamToString(timetz1Got.value)
                var timetz1GotTime = stringToDateTime(strtmp)
                var timetz1Time = timetz1.value
                println("${timetz1GotTime}==${timetz1Time}")
                @Assert(timetz1GotTime.hour == timetz1Time.hour)
                @Assert(timetz1GotTime.minute == timetz1Time.minute)
                @Assert(timetz1GotTime.second == timetz1Time.second)
                @Assert(timetz1GotTime.zoneId == timetz1Time.zoneId)
                strtmp = inputStreamToString(timestamp1Got.value)
                println("${strtmp}==${timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO")}")
                @Assert(strtmp == timestamp1.value.toString("yyyy-MM-dd HH:mm:ss.SSO"))
                strtmp = inputStreamToString(interval1Got.value)
                println("${strtmp}==${intervalToString(interval1.value)}")
                @Assert(strtmp == intervalToString(interval1.value))
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var varchar1querybas2 = ByteArrayStream()
            varchar1querybas2.write(varchar1value.toArray())
            var varchar1query2 = SqlBlob(varchar1querybas2)
            statement.query(varchar1query2)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlBool(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlBool(true)
            var varchar1 = SqlBool(false)
            var clob1 = SqlBool(true)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("1".toArray())
            var boolean1 = SqlBool(false)
            var tinyint1 = SqlBool(true)
            var smallint1 = SqlBool(false)
            var integer1 = SqlBool(true)
            var bigint1 = SqlBool(false)
            var real1 = SqlBool(true)
            var double1 = SqlBool(true)
            // 时间使用SqlBool无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 99237)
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlBool(false)
            var varchar1Got = SqlBool(false)
            var clob1Got = SqlBool(false)
            var blob1Got = SqlBool(false)
            var boolean1Got = SqlBool(false)
            var tinyint1Got = SqlBool(false)
            var smallint1Got = SqlBool(false)
            var integer1Got = SqlBool(false)
            var bigint1Got = SqlBool(false)
            var real1Got = SqlBool(false)
            var double1Got = SqlBool(false)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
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
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == (bytesToString(blob1.value) == "1").toString())
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlByte(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlByte(127i8)
            var varchar1 = SqlByte(-128i8)
            var clob1 = SqlByte(0i8)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("11".toArray())
            var boolean1 = SqlByte(1i8)
            var tinyint1 = SqlByte(126i8)
            var smallint1 = SqlByte(-2i8)
            var integer1 = SqlByte(-127i8)
            var bigint1 = SqlByte(101i8)
            var real1 = SqlByte(108i8)
            var double1 = SqlByte(118i8)
            // 时间使用SqlByte无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlByte(0i8)
            var varchar1Got = SqlByte(0i8)
            var clob1Got = SqlByte(0i8)
            var blob1Got = SqlByte(0i8)
            var boolean1Got = SqlByte(0i8)
            var tinyint1Got = SqlByte(0i8)
            var smallint1Got = SqlByte(0i8)
            var integer1Got = SqlByte(0i8)
            var bigint1Got = SqlByte(0i8)
            var real1Got = SqlByte(0i8)
            var double1Got = SqlByte(0i8)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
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
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlSmallInt(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlSmallInt(32767i16)
            var varchar1 = SqlSmallInt(-32768i16)
            var clob1 = SqlSmallInt(8987i16)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("11879".toArray())
            var boolean1 = SqlSmallInt(1i16)
            var tinyint1 = SqlSmallInt(126i16)
            var smallint1 = SqlSmallInt(-2i16)
            var integer1 = SqlSmallInt(-127i16)
            var bigint1 = SqlSmallInt(101i16)
            var real1 = SqlSmallInt(108i16)
            var double1 = SqlSmallInt(118i16)
            // 时间使用SqlSmallInt无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlSmallInt(0i16)
            var varchar1Got = SqlSmallInt(0i16)
            var clob1Got = SqlSmallInt(0i16)
            var blob1Got = SqlSmallInt(0i16)
            var boolean1Got = SqlSmallInt(0i16)
            var tinyint1Got = SqlSmallInt(0i16)
            var smallint1Got = SqlSmallInt(0i16)
            var integer1Got = SqlSmallInt(0i16)
            var bigint1Got = SqlSmallInt(0i16)
            var real1Got = SqlSmallInt(0i16)
            var double1Got = SqlSmallInt(0i16)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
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
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlInteger(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlInteger(2147483647i32)
            var varchar1 = SqlInteger(-2147483648i32)
            var clob1 = SqlInteger(899987i32)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("1189779".toArray())
            var boolean1 = SqlInteger(1i32)
            var tinyint1 = SqlInteger(125i32)
            var smallint1 = SqlInteger(-2i32)
            var integer1 = SqlInteger(-1278981989i32)
            var bigint1 = SqlInteger(1089177811i32)
            var real1 = SqlInteger(10891i32)
            var double1 = SqlInteger(879789891i32)
            // 时间使用SqlInteger无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlInteger(0i32)
            var varchar1Got = SqlInteger(0i32)
            var clob1Got = SqlInteger(0i32)
            var blob1Got = SqlInteger(0i32)
            var boolean1Got = SqlInteger(0i32)
            var tinyint1Got = SqlInteger(0i32)
            var smallint1Got = SqlInteger(0i32)
            var integer1Got = SqlInteger(0i32)
            var bigint1Got = SqlInteger(0i32)
            var real1Got = SqlInteger(0i32)
            var double1Got = SqlInteger(0i32)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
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
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlBigInt(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlBigInt(9223372036854775807i64)
            var varchar1 = SqlBigInt(-9223372036854775808i64)
            var clob1 = SqlBigInt(89998711135i64)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("1189909889779".toArray())
            var boolean1 = SqlBigInt(1i64)
            var tinyint1 = SqlBigInt(123i64)
            var smallint1 = SqlBigInt(-21i64)
            var integer1 = SqlBigInt(-1988979i64)
            var bigint1 = SqlBigInt(1089178977811i64)
            var real1 = SqlBigInt(90891i64)
            var double1 = SqlBigInt(98981987781891i64)
            // 时间使用SqlBigInt无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 999237)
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlBigInt(0i64)
            var varchar1Got = SqlBigInt(0i64)
            var clob1Got = SqlBigInt(0i64)
            var blob1Got = SqlBigInt(0i64)
            var boolean1Got = SqlBigInt(0i64)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlBigInt(0i64)
            var double1Got = SqlBigInt(0i64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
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
                @Assert(char1Got.value.toString().trimAscii() == char1.value.toString().trimAscii())
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.toString() == varchar1.value.toString())
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.toString() == clob1.value.toString().trimAscii())
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(blob1Got.value.toString().trimAscii() == bytesToString(blob1.value))
                println("${boolean1Got.value.toString()[0] } == ${boolean1.value.toString()[0]}");
                @Assert(boolean1Got.value.toString()[0] == boolean1.value.toString()[0])
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value.toString() == tinyint1.value.toString())
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value.toString() == smallint1.value.toString())
                println("${integer1Got.value.toString()} == ${integer1.value}");
                @Assert(integer1Got.value.toString() == integer1.value.toString())
                println("${bigint1Got.value.toString()} == ${bigint1.value}");
                @Assert(bigint1Got.value.toString() == bigint1.value.toString())
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(real1Got.value.toString() == real1.value.toString())
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(double1Got.value.toString() == double1.value.toString())
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlReal(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlReal(999.999f32)
            var varchar1 = SqlReal(-999.999f32)
            var clob1 = SqlReal(89112.3f32)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("8871.8".toArray())
            // SqlReal不支持转换为boolean以及整数
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(908.91f32)
            var double1 = SqlReal(98.9819f32)
            // 时间使用SqlReal无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 9998237)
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlReal(0.0f32)
            var varchar1Got = SqlReal(0.0f32)
            var clob1Got = SqlReal(0.0f32)
            var blob1Got = SqlReal(0.0f32)
            var boolean1Got = SqlReal(0.0f32)
            var tinyint1Got = SqlReal(0.0f32)
            var smallint1Got = SqlReal(0.0f32)
            var integer1Got = SqlReal(0.0f32)
            var bigint1Got = SqlReal(0.0f32)
            var real1Got = SqlReal(0.0f32)
            var double1Got = SqlReal(0.0f32)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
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
                @Assert(doubleEquals(Float64(char1Got.value), Float64.parse(char1.value.toString().trimAscii())))
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(varchar1Got.value), Float64.parse(varchar1.value.toString())))
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(clob1Got.value), Float64.parse(clob1.value.toString().trimAscii())))
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(doubleEquals(Float64(blob1Got.value), Float64.parse(bytesToString(blob1.value))))
                println("${boolean1Got.value != 0.0} == ${boolean1.value}");
                @Assert((boolean1Got.value != 0.0) == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Float32(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(doubleEquals(Float64(smallint1Got.value), Float64(smallint1.value)))
                println("${Int32(integer1Got.value).toString()} == ${integer1.value}");
                @Assert(doubleEquals(Float64(integer1Got.value), Float64(integer1.value)))
                println("${Int64(bigint1Got.value).toString()} == ${bigint1.value}");
                @Assert(doubleEquals(Float64(bigint1Got.value), Float64(bigint1.value)))
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlDouble(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlDouble(999999999.999999f64)
            var varchar1 = SqlDouble(-999999999.999999f64)
            var clob1 = SqlDouble(8918928791212.3f64)
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("8878918791.84".toArray())
            // SqlDouble不支持转换为boolean以及整数
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlDouble(909.91f64)
            var double1 = SqlDouble(9571781818.9819f64)
            // 时间使用SqlDouble无意义，因此不测试
            var date1tmp = DateTime.parse("2021-01-01", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2021-01-01 20:01:01 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlTime(time1tmp)
            var time1tztmp = DateTime.parse("2021-01-01 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlTimeTz(time1tztmp)
            var timestamp1tmp = DateTime.parse("2020-01-05 01:10:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlTimestamp(timestamp1tmp)
            var interval1 = SqlInterval(time.Duration.second * 9998237)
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlDouble(0.0f64)
            var varchar1Got = SqlDouble(0.0f64)
            var clob1Got = SqlDouble(0.0f64)
            var blob1Got = SqlDouble(0.0f64)
            var boolean1Got = SqlDouble(0.0f64)
            var tinyint1Got = SqlDouble(0.0f64)
            var smallint1Got = SqlDouble(0.0f64)
            var integer1Got = SqlDouble(0.0f64)
            var bigint1Got = SqlDouble(0.0f64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlTime(DateTime.now())
            var timetz1Got = SqlTimeTz(DateTime.now())
            var timestamp1Got = SqlTimestamp(DateTime.now())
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
                @Assert(doubleEquals(Float64(char1Got.value), Float64.parse(char1.value.toString().trimAscii())))
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(varchar1Got.value), Float64.parse(varchar1.value.toString())))
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(doubleEquals(Float64(clob1Got.value), Float64.parse(clob1.value.toString().trimAscii())))
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                @Assert(doubleEquals(Float64(blob1Got.value), Float64.parse(bytesToString(blob1.value))))
                println("${boolean1Got.value != 0.0} == ${boolean1.value}");
                @Assert((boolean1Got.value != 0.0) == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Float64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(doubleEquals(Float64(smallint1Got.value), Float64(smallint1.value)))
                println("${Int32(integer1Got.value).toString()} == ${integer1.value}");
                @Assert(doubleEquals(Float64(integer1Got.value), Float64(integer1.value)))
                println("${Int64(bigint1Got.value).toString()} == ${bigint1.value}");
                @Assert(doubleEquals(Float64(bigint1Got.value), Float64(bigint1.value)))
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    @TestCase
    func testSqlDate(): Unit {
        loadDefaultEnv()
        var url = getEnvString("connectionString")
        let drvopt = DriverManager.getDriver("opengauss")
        var drv: Driver
        match (drvopt) {
            case Some(v) => drv = v
            case None =>
                println("cannot get the opengauss driver")
                @Assert(false)
                return
        }
        let ds = drv.open(url)
        try (conn = ds.connect()) {
            @Assert(conn.state == ConnectionState.Connected)
            let metadata = conn.getMetaData()
            @Assert(metadata.size > 0)
            var sql = "insert into typetest1(char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1) values(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            var statement = conn.prepareStatement(sql)
            var char1 = SqlDate(DateTime.parse("2024-01-08", "yyyy-MM-dd"))
            var varchar1 = SqlDate(DateTime.parse("2024-02-09", "yyyy-MM-dd"))
            var clob1 = SqlDate(DateTime.parse("2024-03-19", "yyyy-MM-dd"))
            // blob类型目前还需要使用binary类型，要不然会有问题
            var blob1 = SqlBinary("2023-04-21".toArray())
            // SqlDate与boolean及数字转换无意义
            var boolean1 = SqlBool(true)
            var tinyint1 = SqlByte(113i8)
            var smallint1 = SqlSmallInt(-21i16)
            var integer1 = SqlInteger(-19897i32)
            var bigint1 = SqlBigInt(108917i64)
            var real1 = SqlReal(909.91f32)
            var double1 = SqlDouble(9571781818.9819f64)
            var date1tmp = DateTime.parse("2019-11-12", "yyyy-MM-dd")
            var date1 = SqlDate(date1tmp)
            var time1tmp = DateTime.parse("2018-03-09 10:11:51 123456389", "yyyy-MM-dd HH:mm:ss SSS")
            var time1 = SqlDate(time1tmp)
            var time1tztmp = DateTime.parse("2016-11-21 21:01:01 223456389 +08", "yyyy-MM-dd HH:mm:ss SSS O")
            var timetz1 = SqlDate(time1tztmp)
            var timestamp1tmp = DateTime.parse("2008-11-15 11:20:11 323456389", "yyyy-MM-dd HH:mm:ss SSS")
            var timestamp1 = SqlDate(timestamp1tmp)
            // SqlDate与SqlInterval转换无意义
            var interval1 = SqlInterval(time.Duration.second * 18237)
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
            @Assert(updateresult.rowCount == 1)
            statement.close()

            sql = "select char1, varchar1, clob1, blob1, boolean1, tinyint1, smallint1, integer1, bigint1, real1, double1, date1, time1, timetz1, timestamp1, interval1 from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            var char1Got = SqlDate(DateTime.now())
            var varchar1Got = SqlDate(DateTime.now())
            var clob1Got = SqlDate(DateTime.now())
            var blob1Got = SqlDate(DateTime.now())
            var boolean1Got = SqlBool(true)
            var tinyint1Got = SqlBigInt(0i64)
            var smallint1Got = SqlBigInt(0i64)
            var integer1Got = SqlBigInt(0i64)
            var bigint1Got = SqlBigInt(0i64)
            var real1Got = SqlDouble(0.0f64)
            var double1Got = SqlDouble(0.0f64)
            var date1Got = SqlDate(DateTime.now())
            var time1Got = SqlDate(DateTime.now())
            var timetz1Got = SqlDate(DateTime.now())
            var timestamp1Got = SqlDate(DateTime.now())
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
                @Assert(char1Got.value.year == char1.value.year)
                @Assert(char1Got.value.month == char1.value.month)
                @Assert(char1Got.value.dayOfMonth == char1.value.dayOfMonth)
                println("${varchar1Got.value.toString()} == ${varchar1.value.toString().trimAscii()}");
                @Assert(varchar1Got.value.year == varchar1.value.year)
                @Assert(varchar1Got.value.month == varchar1.value.month)
                @Assert(varchar1Got.value.dayOfMonth == varchar1.value.dayOfMonth)
                println("${clob1Got.value.toString()} == ${clob1.value.toString().trimAscii()}");
                @Assert(clob1Got.value.year == clob1.value.year)
                @Assert(clob1Got.value.month == clob1.value.month)
                @Assert(clob1Got.value.dayOfMonth == clob1.value.dayOfMonth)
                println("${blob1Got.value.toString().trimAscii()} == ${bytesToString(blob1.value)}");
                var datetimetmp = DateTime.parse(bytesToString(blob1.value), "yyyy-MM-dd")
                @Assert(blob1Got.value.year == datetimetmp.year)
                @Assert(blob1Got.value.month == datetimetmp.month)
                @Assert(blob1Got.value.dayOfMonth == datetimetmp.dayOfMonth)
                println("${boolean1Got.value} == ${boolean1.value}");
                @Assert(boolean1Got.value == boolean1.value)
                println("${tinyint1Got.value.toString()} == ${tinyint1.value}");
                @Assert(tinyint1Got.value == Int64(tinyint1.value))
                println("${smallint1Got.value.toString()} == ${smallint1.value}");
                @Assert(smallint1Got.value == Int64(smallint1.value))
                println("${integer1Got.value} == ${integer1.value}");
                @Assert(integer1Got.value == Int64(integer1.value))
                println("${bigint1Got.value} == ${bigint1.value}");
                @Assert(bigint1Got.value == bigint1.value)
                println("${real1Got.value.toString()} == ${real1.value}");
                @Assert(doubleEquals(Float64(real1Got.value), Float64(real1.value)))
                println("${double1Got.value.toString()} == ${double1.value}");
                @Assert(doubleEquals(Float64(double1Got.value), Float64(double1.value)))
                println("${date1Got.value.toString()} == ${date1.value}");
                @Assert(date1Got.value.year == date1.value.year)
                @Assert(date1Got.value.month == date1.value.month)
                @Assert(date1Got.value.dayOfMonth == date1.value.dayOfMonth)
                println("${time1Got.value.toString()} == ${time1.value}");
                @Assert(time1Got.value.hour == time1.value.hour)
                @Assert(time1Got.value.minute == time1.value.minute)
                @Assert(time1Got.value.second == time1.value.second)
                println("${timetz1Got.value.toString()} == ${timetz1.value}");
                @Assert(timetz1Got.value.hour == timetz1.value.hour)
                @Assert(timetz1Got.value.minute == timetz1.value.minute)
                @Assert(timetz1Got.value.second == timetz1.value.second)
                @Assert(timetz1Got.value.zoneId == timetz1.value.zoneId)
                println("${timestamp1Got.value.toString()} == ${timestamp1.value}");
                @Assert(timestamp1Got.value.toString() == timestamp1.value.toString())
                println("${interval1Got.value.toString()} == ${interval1.value}");
                @Assert(interval1Got.value == interval1.value)
                count++
            }
            @Assert(count > 0)
            statement.close()

            sql = "delete from typetest1 where varchar1 = ?"
            statement = conn.prepareStatement(sql)
            statement.query(varchar1)
            statement.close()
        } catch (ex: Exception) {
            ex.printStackTrace()
            @Assert(false)
        }
    }

    func inputStreamToString(inputStream: InputStream): String {
        var buf = Array<Byte>(1024, item: 0)
        var readlen = inputStream.read(buf)
        return bytesToString(buf, 0, readlen)
    }

    func intervalToString(duration: Duration) {
        var seconds = duration.toSeconds()
        let days = seconds / Duration.day.toSeconds()
        seconds -= days * Duration.day.toSeconds()
        let hours = seconds / Duration.hour.toSeconds()
        seconds -= hours * Duration.hour.toSeconds()
        let minutes = seconds / Duration.minute.toSeconds()
        seconds -= minutes * Duration.minute.toSeconds()
        return "${days} days ${hours}:${minutes}:${seconds}"
    }

    func doubleEquals(double1: Float64, double2: Float64): Bool {
        return (double1 == double2) || ((double2 - 0.01 < double1) && (double1 < double2 + 0.01)) || ((double1 - 0.01 < double2) && (double2 < double1 + 0.01))
    }
}
