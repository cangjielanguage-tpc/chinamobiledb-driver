package enc

from std import io.*
from zuchongzhi import bits.*

from std import unittest.*
from std import unittest.testmacro.*


@Test
func des_test(): Unit {
    var pt1: Array<UInt8> = Array<UInt8>([0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xE7])
    var pt2: Array<UInt8> = Array<UInt8>([0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF])
    var pt3: Array<UInt8> = Array<UInt8>([0x54, 0x68, 0x65, 0x20, 0x71, 0x75, 0x66, 0x63])
    var ct1: Array<UInt8> = Array<UInt8>([0xc9, 0x57, 0x44, 0x25, 0x6a, 0x5e, 0xd3, 0x1d])
    var ct2: Array<UInt8> = Array<UInt8>([0x85, 0xe8, 0x13, 0x54, 0x0f, 0x0a, 0xb4, 0x05])
    var ct3: Array<UInt8> = Array<UInt8>([0xc9, 0x57, 0x44, 0x25, 0x6a, 0x5e, 0xd3, 0x1d])
    var ct4: Array<UInt8> = Array<UInt8>([0xA8, 0x26, 0xFD, 0x8C, 0xE5, 0x3B, 0x85, 0x5F])

    var key1: Array<UInt8> = Array<UInt8>([0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF])
    var key2: Array<UInt8> = Array<UInt8>([0x13, 0x34, 0x57, 0x79, 0x9B, 0xBC, 0xDF, 0xF1])
    var three_key1: Array<UInt8> = Array<UInt8>([0x01,0x23,0x45,0x67,0x89,0xAB,0xCD,0xEF,
                                                 0x01,0x23,0x45,0x67,0x89,0xAB,0xCD,0xEF,
                                                 0x01,0x23,0x45,0x67,0x89,0xAB,0xCD,0xEF])
    var three_key2: Array<UInt8> = Array<UInt8>([0x01,0x23,0x45,0x67,0x89,0xAB,0xCD,0xEF,
                                                 0x23,0x45,0x67,0x89,0xAB,0xCD,0xEF,0x01,
                                                 0x45,0x67,0x89,0xAB,0xCD,0xEF,0x01,0x23])

    // BYTE schedule[16][6];
    // BYTE three_schedule[3][16][6];
    // BYTE buf[DES_BLOCK_SIZE];
    var schedule = Array<UInt8>(96, item: 0)
    var three_schedule = Array<UInt8>(3 * 96, item: 0)
    var buf = Array<UInt8>(8, item: 0)
    var pass = true

    var des = DES()
    des.des_key_setup(key1, schedule, DES.DES_ENCRYPT);
    des.des_crypt(pt1, buf, schedule);
    pass = pass && compare(ct1, buf)
    print("${pass}\n")

    des.des_key_setup(key1, schedule, DES.DES_DECRYPT);
    des.des_crypt(ct1, buf, schedule);
    pass = pass && compare(pt1, buf)
    print("${pass}\n")

    des.des_key_setup(key2, schedule, DES.DES_ENCRYPT);
    des.des_crypt(pt2, buf, schedule);
    pass = pass && compare(ct2, buf)
    print("${pass}\n")

    des.des_key_setup(key2, schedule, DES.DES_DECRYPT);
    des.des_crypt(ct2, buf, schedule);
    pass = pass && compare(pt2, buf)
    print("${pass}\n")

    des.three_des_key_setup(three_key1, three_schedule, DES.DES_ENCRYPT);
    des.three_des_crypt(pt1, buf, three_schedule);
    pass = pass && compare(ct3, buf)
    print("${pass}\n")

    des.three_des_key_setup(three_key1, three_schedule, DES.DES_DECRYPT);
    des.three_des_crypt(ct3, buf, three_schedule);
    pass = pass && compare(pt1, buf)
    print("${pass}\n")

    des.three_des_key_setup(three_key2, three_schedule, DES.DES_ENCRYPT);
    des.three_des_crypt(pt3, buf, three_schedule);
    pass = pass && compare(ct4, buf)
    print("${pass}\n")

    des.three_des_key_setup(three_key2, three_schedule, DES.DES_DECRYPT);
    des.three_des_crypt(ct4, buf, three_schedule);
    pass = pass && compare(pt3, buf)
    print("${pass}\n")
    
}

