package crypto.digests

from std import io.*
from std import fs.*

from std import unittest.*
from std import unittest.testmacro.*


@Test
func test_md2(): Unit {
    // 计算字符串md2
    var m = MD2.digest("skldfssdfsd")
    @Assert("e59c3c1057847e77f4931f0ea1e47900", m)
}
