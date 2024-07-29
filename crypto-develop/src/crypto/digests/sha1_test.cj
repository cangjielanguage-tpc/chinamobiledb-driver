package crypto.digests

from std import io.*
from std import fs.*

from std import unittest.*
from std import unittest.testmacro.*

@Test
func test_sha1(): Unit {
    // 计算字符串 sha1
    var m = SHA1.digest("skldfssdfsd")
    @Assert("10a227d7e3341a0caade2c686c681319d249b83b", m)
   
}
