package crypto.encoding

from std import io.*
from std import fs.*

from std import unittest.*
from std import unittest.testmacro.*

@Test
func test_base64(): Unit {
    let src = "hello cangjie"

    // base64编码
    var s: String = Base64.encode(src.toArray())
    @Assert("aGVsbG8gY2FuZ2ppZQ==", s)

    // base64解码
    var d = Base64.decodeString(s.toArray())
    @Assert(src, d)
    
}
