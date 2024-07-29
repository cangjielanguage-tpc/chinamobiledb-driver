<div align="center">
<h1>crypto</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v0.0.1-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.30.4-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-0%25-red" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/project-open-brightgreen" style="display: inline-block;" />
</p>

## <img alt="" src="./doc/assets/readme-icon-introduction.png" style="display: inline-block;" width=3%/>介绍
crypto是仓颉编程语言开发AES、DES、Base64、MD2、MD4、MD5、HMAC、SHA1、SHA256、Bcrypt、SM2、SM3、 SM4等加解密算法的库。

**特性**：

- 🚀 国际版加解密
- 💪 国密版加解密
- 🌍 抽象的易用接口

## <img alt="" src="./doc/assets/readme-icon-framework.png" style="display: inline-block;" width=3%/>软件架构
crypto库包括国际版加解密enc包和国密版加解密版SM包。

## <img alt="" src="./doc/assets/readme-icon-compile.png" style="display: inline-block;" width=3%/>使用说明

### 编译

```shell
cpm update
cpm build
```

### 测试

- 获取ci_tools源码
    ```sh
    git clone https://gitee.com/HW-PLLab/testJekins
    ```

- 将 ci_tools 下的 ci_confg 和 ci_test 拷贝到 crypto 工程的根目录
    ```sh
    cp -a testJekins/src/ci_* crypto/
    ```

- 执行如下命令，进行用例测试
    ```sh
    python3 ci_test/main.py build
    python3 ci_test/main.py test
    ```

###  MD5加密样例


```cangjie
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from crypto import enc.*
from std import io.*

main() {
    // 计算字符串md5
    var m = MD5.digest("skldfssdfsd")
    if (m.toAsciiLower() == "41c036bdc647fff4550ca48b7732935d") {
        println("compute str md5 success")
    } else {
        println("compute str md5 failed")
        return -1
    }

    var fs = FileStream("./md5_test.cj", AccessMode.ReadOnly)
    if (fs.openFile()) {
        // 计算文件流的md5
        m = MD5.digest(fs)
        println("m: ${m}")
        fs.close()
    }

    return 0
}

```

###  Base64加密、解密样例

```cangjie
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from crypto import enc.*
from std import io.*

main() {
    let src = "hello cangjie"

    // base64编码
    var s:String = Base64.encode(src.toArray())
    if (s == "aGVsbG8gY2FuZ2ppZQ==") {
        println("base64 enc success")
    } else {
        println("base64 enc failed")
        return -1
    }

    // base64解码
    var d = Base64.decodeString(s.toArray())
    if (d == src) {
        println("base64 dec success")
    } else {
        println("base64 dec failed")
        return -1
    }

    return 0
}
```

## <img alt="" src="./doc/assets/readme-icon-contribute.png" style="display: inline-block;" width=3%/>参与贡献

[@freeonsky](https://gitee.com/freeonsky) [@chinesebear](https://gitee.com/chinesebear) [@w-angler](https://gitee.com/w-angler)
