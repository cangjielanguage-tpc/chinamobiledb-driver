package crypto.digests

from std import io.*
from std import fs.*

@Test
func test_md4(): Unit {
    // 计算字符串md4
    var m = MD4.digest("skldfssdfsd")
    @Assert("c798f119828c203a80cf9d31e36f13f3", m)
}
