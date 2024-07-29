package crypto.digests

from std import io.*
from std import fs.*

from std import unittest.*
from std import unittest.testmacro.*

@Test
func test_md5(): Unit {
    // 计算字符串md5
    var m = MD5.digest("skldfssdfsd")
    @Assert("41c036bdc647fff4550ca48b7732935d", m)
    
}
