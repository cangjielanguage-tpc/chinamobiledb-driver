### Cangjie Crypto Library

crypto加密库是了一个包含仓颉编程语言实现的各种加密模块的软件库。

crypto包含以下特性：

#### crypto.hash: Hash算法

哈希功能将任意字符串作为输入，并产生取决于输入的固定长度的输出。

加密哈希函数（**cryptographic hash function** CHF）是哈希算法（任意二进制字符串的映射到具有n位的固定长度的二进制字符串），具有特殊属性，适用于加密应用程序。

哈希功能可以简单地用作校验和，也可以与公钥算法合作，可用于实现数字签名。

| 是否实现 | 摘要类别 | Hash算法    | 摘要(Output)长度(bits) | 块(Block)长度( bits) | 用于密码加密的安全性   |
| ------------------ | -------- | ----------- | ---------------------- | -------------------- | ---------------------- |
| :white_check_mark: | SM | SM3 | 256 | 512 | 安全 |
| :white_check_mark: | MD2      |             | 128                    | 128                  | 不安全，不要使用       |
| :white_check_mark: | MD4      |             | 128                    | 512                  | 不安全，不要使用       |
| :white_check_mark: | MD5      |             | 128                    | 512                  | 不安全，不要使用       |
| :white_check_mark: | SHA-1    |             | 160                    | 512                  | 不安全，不要使用       |
| :white_large_square: | SHA-2    | SHA-224     | 224                    | 512                  |                        |
| :white_check_mark: | SHA-2    | SHA-256     | 256                    | 512                  | 不太安全，建议加盐salt |
| :white_large_square: | SHA-2    | SHA-384     | 384                    | 1024                 |                        |
| :white_large_square: | SHA-2    | SHA-512     | 512                    | 1024                 | 安全                   |
| :white_large_square: | SHA-2    | SHA-512/224 | 224                    | 1024                 |                        |
| :white_large_square: | SHA-2    | SHA-512/256 | 256                    | 1024                 |                        |
| :white_large_square: | SHA-3    | SHA3-224    | 224                    | 1152                 |                        |
| :white_large_square: | SHA-3    | SHA3-256    | 256                    | 1088                 |                        |
| :white_large_square: | SHA-3    | SHA3-384    | 384                    | 832                  |                        |
| :white_large_square: | SHA-3    | SHA3-512    | 512                    | 576                  |                        |
| :white_large_square: | SHA-3    | SHAKE128    | 任意长度               | 1344                 |                        |
| :white_large_square: | SHA-3    | SHAKE256    | 任意长度               | 1088                 |                        |

Hash接口定义
```cangjie
package hash
public interface Hash {
    // 生成的摘要信息长度，单位字节
    prop size: Int64
    // hash块长度，单位字节
    prop blockSize: Int64
    // 使用给定的buffer更新hash对象
    mut func update(buffer: Array<Byte>): Unit
    // 返回生成的hash值，本方法不会修改hash对象，调用final方法后，可以继续调用update方法
    mut func final(): Array<Byte>
    // 重置hash对象到初始状态
    mut func reset(): Unit
    // 使用给定的InputStream更新hash对象，该函数提供默认实现。
    mut func update(input: InputStream): Unit
}
```

#### crypto.cipher: 加密算法

加密算法以某种方式转换其输入数据或明文，这些数据取决于可变的密钥，从而产生密文。如果（希望只有）谁知道密钥，则可以轻松地逆转这种转换。密钥可以由用户或应用程序改变，并从一些可能的密钥空间中选择。

分组加密(块式加密/Block Ciphers)采用固定尺寸（通常为8或16个字节的长度）的多重输入并对其进行加密。分组加密可以以各种模式操作。最简单的是电子代码簿（或ECB）模式。在这种模式下，将每个组的明文简单加密以产生密文。此模式可能是危险的，因为许多文件都包含大于块大小的模式。所有这些相同的块将加密生成相同的密文；对手可能能够使用此结构来获取有关文本的一些信息。

为了消除这种弱点，有多种反馈模式在加密之前将明文与先前的密文结合在一起。这消除了密文中的任何重复结构。

一种模式是密码块链（CBC模式）；另一个是密码反馈（CFB模式）。CBC模式仍在块中加密，因此仅比ECB模式稍慢一些。CFB模式按字节为基础加密，并且比其他两种模式中的任何一种要慢得多。链式反馈模式需要一个初始化值才能开始加密；这是与密码算法的块大小相同长度的字符串，并传递到构造函数。

当前可用的分组加密算法列表：

| 是否实现             | 加密算法  | 密钥大小/块大小              |
| -------------------- | --------- | ---------------------------- |
| :white_large_square: | AES       | 16, 24, or 32 bytes/16 bytes |
| :white_large_square: | RC2(ARC2) | 变长/8 bytes                 |
| :white_check_mark:   | Blowfish  | 变长/8 bytes                 |
| :white_check_mark:   | DES       | 8 bytes/8 bytes              |
| :white_check_mark:   | DES3      | 16 bytes/8 bytes             |
| :white_check_mark:   | SM4       | 16 bytes/16 bytes            |

从严格的意义上讲，流式加密是逐个bit进行加密；实际上，流式密码按字符加密。流式加密使用与分组加密完全相同的接口，块长度始终为1；这就是可以区分组加密和流式加密的方式。用于流式加密的反馈模式只有ECB模式一种。

|                      | 加密算法  | 密钥大小 |
| -------------------- | --------- | -------- |
| :white_check_mark:   | RC4(ARC4) | 变长     |
| :white_large_square: | XOR       | 变长     |

Cipher接口定义

```cangjie
package cipher

public interface Cipher {
    // 分组加密的块大小
    prop blockSize: Int64
    // 密钥的长度
    prop keySize: Int64
    // 包含将用于启动密码反馈模式的初始值，加密或解密字符串后，此值将反映修改后的反馈文本，长度是块大小
    prop IV: Array<Byte>
    // 使用key创建加密对象
    func new(key: Array<Byte>): Cipher
    // 加密src，结果存储在dst中
    func encrypt(dst: Array<Byte>, src: Array<Byte>): Unit
    // 解密src，结果存储在dst中
    func decrypt(dst: Array<Byte>, src: Array<Byte>): Unit
}
```

