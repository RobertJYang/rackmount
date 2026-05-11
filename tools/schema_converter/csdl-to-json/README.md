# XML CSDL to JSON Schema 转换工具

Copyright 2017-2018 Distributed Management Task Force, Inc. All rights reserved.

## 关于

XML CSDL to JSON Schema 转换工具是一个 python3 工具，用于处理 Redfish CSDL 文件，并将其转换为 Redfish JSON Schema 格式。

## 用法

请确保运行该工具的机器已安装 python 3。

示例：`python3 csdl-to-json.py --input <CSDL-Dir> --output <JSON-Dir> --config <Config-File>`

该工具会处理由 *input* 参数指定的文件夹中找到的所有文件。它会转换这些文件的内容以创建 JSON Schema 文件，并将它们保存到由 *output* 参数指定的文件夹中；[操作部分](#操作)会更详细地描述此过程。一些控制参数会从由 *config* 参数指定的 JSON 文件中读取；[配置文件部分](#配置文件)会描述该文件的内容。

### 选项

```
usage: csdl-to-json.py [-h] --input INPUT --output OUTPUT [--config CONFIG]
                       [--overwrite OVERWRITE]

用于将 Redfish CSDL 文件转换为 Redfish JSON Schema 文件的工具

required arguments:
  --input INPUT, -I INPUT
                        包含待转换 CSDL 文件的文件夹
  --output OUTPUT, -O OUTPUT
                        写入转换后 JSON 文件的文件夹
optional arguments:
  -h, --help            显示此帮助消息并退出
  --config CONFIG, -C CONFIG
                        包含各种链接和用户字符串定义的配置文件
  --overwrite OVERWRITE, -W OVERWRITE
                        如果版本化文件已存在于输出目录中，则覆盖这些文件
                        （默认值为 True）
```

### 配置文件

配置文件最多可以包含五个参数；未定义的参数会在工具中使用默认值：
* Copyright：要包含在 JSON Schema 文件中的版权字符串
* Location：指向生成的 JSON Schema 文件将要发布到的 Web 文件夹的指针
* DoNotWrite：写入 JSON 文件时要过滤掉的输出文件列表

示例文件和默认值：
```
{
    "Copyright": "Copyright 2014-2017 Distributed Management Task Force, Inc. (DMTF). For the full DMTF copyright policy, see http://www.dmtf.org/about/policies/copyright",
    "Location": "http://redfish.dmtf.org/schemas/v1/",
    "DoNotWrite": []
}
```

## 操作

该工具对 Redfish CSDL 文件的格式做出以下若干假设：
* 每个定义资源的文件都遵循 Redfish 的复制继承模型；除基础 *Resource* 定义外，每个资源定义都包含在一个文件中
* 任何被引用的外部命名空间都在 CSL 文件顶部包含正确的 *Include* 语句
* 所有注解都填写了预期的分面；例如，OData.Description 注解必须使用 *String=* 分面
* 所有命名空间都遵循 Redfish 定义的格式，即命名空间要么是未版本化的，要么采用 *name.vX_Y_Z* 形式
* 如果引用了另一个 CSDL 文件，则其 JSON Schema 文件会位于同一文件夹中

在进行任何转换之前，该工具会尝试定位 Resource_v1.xml schema。这是为了缓存所有资源都会使用的基础定义属性。该工具首先会检查该文件是否存在于输入目录中；如果不存在，则会访问远程位置获取该文件。

缓存 Resource_v1.xml 定义后，该工具会遍历输入目录中所有以 ".xml" 结尾的文件。对于文件中找到的每个命名空间，它会按以下方式生成对应的 ".json" 文件：
* 对于 EntityType 和 ComplexType 定义...
    * ...位于未版本化命名空间且标记为抽象的定义，会在未版本化 JSON Schema 中包含一个 "anyOf" 语句，指向所有版本化定义
    * ...位于未版本化命名空间且未标记为抽象的定义，只会被转换到未版本化 JSON Schema 文件中
    * ...位于版本化命名空间的定义，会被转换到该版本的 JSON Schema 文件以及更新的 JSON Schema 文件中
* 对于 Action 定义...
    * ...位于未版本化命名空间的定义，会被转换到所有版本化 JSON Schema 文件中
    * ...位于版本化命名空间的定义，会被转换到该版本的 JSON Schema 文件以及更新的 JSON Schema 文件中
* 对于 EnumType 和 TypeDefinition 定义...
    * ...位于未版本化命名空间的定义，会被转换到未版本化 JSON Schema 文件中
    * ...位于版本化命名空间的定义，会被转换到该版本的 JSON Schema 文件以及更新的 JSON Schema 文件中
