# Redfish 校验器工具使用指导

## 目录

- [概述](#概述)
- [快速开始](#快速开始)
- [安装部署](#安装部署)
- [执行校验](#执行校验)
- [分析结果](#分析结果)
- [格式转换](#格式转换)
- [白名单配置](#白名单配置)
- [输出说明](#输出说明)
- [使用示例](#使用示例)
- [常见问题](#常见问题)
- [技术细节](#技术细节)

---

## 概述

本工具用于部署、执行和分析 DMTF Redfish 校验器测试结果，采用模块化架构设计。

### 支持的校验器

| 校验器 | 说明 | 状态 |
|--------|------|------|
| **redfish_protocol_validator** | 测试 HTTP 协议行为合规性 | ✅ 已实现 |
| **redfish_service_validator** | 验证器件接口与 Schema 的合规性 | 🔧 待扩展（目前支持部署和扫描）|
| **redfish_interop_validator** | 根据配置文件验证接口操作 | 🔧 待扩展 |

### 主要功能

1. **deploy** - 通过 pip 安装 Redfish 校验器包
2. **validate** - 执行校验器并生成测试报告
3. **analyze** - 解析和分析校验器测试结果，支持 TSV 和 HTML 两种格式
4. **convert** - 将 TSV 文件转换为 CSV 或 XLSX 格式
5. **白名单过滤** - 灵活过滤不需要统计的 Assertion，支持按 URI+Method 精确过滤

---

## 快速开始

### Protocol Validator 使用示例

```bash
# 1. 安装校验器
python redfish_validator.py deploy -t protocol

# 2. 执行校验
python redfish_validator.py validate -t protocol -u admin -p password -r https://192.168.1.100

# 3. 分析结果（假设报告保存在 ./reports 目录）
python redfish_validator.py analyze -t protocol -i ./reports -f html -o ./output

# 4. 转换文件格式（TSV 转 CSV/XLSX）
python redfish_validator.py convert -i report.tsv -f csv -o report.csv

# 5. 使用白名单过滤
python redfish_validator.py analyze -t protocol -i ./reports -f html -o ./output -e exclude.json
```

### Service Validator 使用示例

```bash
# 1. 安装校验器
python redfish_validator.py deploy -t service

# 2. 执行校验
python redfish_validator.py validate -t service -u admin -p password -r https://192.168.1.100

# 3. 执行校验（带详细输出，使用 -vv 提高详细程度）
python redfish_validator.py validate -t service -u admin -p password -r https://192.168.1.100 -vv
```

---

## 安装部署

### 安装校验器包

```bash
# 安装最新版本的 protocol validator
python redfish_validator.py deploy -t protocol

# 安装指定版本
python redfish_validator.py deploy -t protocol -v 1.3.0

# 安装最新版本的 service validator
python redfish_validator.py deploy -t service

# 安装指定版本的 service validator
python redfish_validator.py deploy -t service -v 2.5.1

# 安装 interop validator
python redfish_validator.py deploy -t interop
```

### 支持的类型简写

| 简写 | 完整形式 |
|------|----------|
| `protocol` | `redfish_protocol_validator` |
| `service` | `redfish_service_validator` |
| `interop` | `redfish_interop_validator` |

### deploy 子命令参数

| 参数 | 说明 | 是否必需 | 默认值 |
|------|------|----------|--------|
| `-t, --type` | 校验器类型 | 是 | - |
| `-v, --version` | 指定版本号（如 1.3.0） | 否 | 最新版 |

---

## 执行校验

### validate 子命令

```bash
# 基本用法
python redfish_validator.py validate -t protocol -u admin -p password -r https://192.168.1.100

# 完整参数示例
python redfish_validator.py validate \
  -t protocol \
  -u admin \
  -p password \
  -r https://192.168.1.100 \
  --log-level INFO \
  --report-dir ./reports \
  --report-type html \
  --no-cert-check
```

### validate 子命令参数

#### 通用参数（所有校验器）

| 参数 | 说明 | 是否必需 |
|------|------|----------|
| `-t, --type` | 校验器类型 | 是 |
| `-u, --user` | 认证用户名 | 是 |
| `-p, --password` | 认证密码 | 是 |
| `-r, --rhost` | Redfish 服务地址（需包含协议） | 是 |

#### Protocol Validator 参数

| 参数 | 说明 | 是否必需 |
|------|------|----------|
| `--log-level` | 日志级别（DEBUG/INFO/WARNING/ERROR/CRITICAL） | 否 |
| `--report-dir` | 生成报告文件的目录 | 否 |
| `--report-type` | 报告类型（html/tsv/both） | 否 |
| `--avoid-http-redirect` | 避免为不支持HTTP的服务生成HTTP重定向 | 否 |
| `--no-cert-check` | 禁用主机SSL证书验证 | 否 |
| `--ca-bundle` | 包含受信任CA的文件或目录 | 否 |

#### Service Validator 参数

| 参数 | 说明 | 是否必需 |
|------|------|----------|
| `--verbose, -v` | 详细程度，可多次使用（-v/-vv/-vvv） | 否 |
| `--description` | 系统描述 | 否 |
| `--forceauth` | 强制认证 | 否 |
| `--authtype` | 认证类型（None/Basic/Session/Token） | 否 |
| `--token` | Token（当 authtype=Token 时使用） | 否 |
| `--payload` | Payload 模式和资源（详见下方说明） | 否 |
| `--logdir` | 生成报告文件的目录，默认为 'logs' | 否 |
| `--nooemcheck` | 不检查 OEM 项 | 否 |
| `--uricheck` | 允许 URI 检查（用于 RedfishVersion < 1.6.0） | 否 |
| `--debugging` | 输出调试语句 | 否 |
| `--schema-directory` | 本地 schema 文件目录 | 否 |
| `--mockup` | 本地 mockup 文件目录 | 否 |
| `--ext_http_proxy` | 外部 HTTP 代理地址 | 否 |
| `--ext_https_proxy` | 外部 HTTPS 代理地址 | 否 |
| `--serv_http_proxy` | 服务 HTTP 代理地址 | 否 |
| `--serv_https_proxy` | 服务 HTTPS 代理地址 | 否 |
| `--collectionlimit` | Collection 链接限制（详见下方说明） | 否 |
| `--requesttimeout` | HTTP 请求超时时间（秒） | 否 |
| `--requestattempts` | HTTP 请求失败后重试次数 | 否 |

#### Service Validator 参数详细说明

**`--authtype` 认证类型**

可选值：
- `None` - 不认证
- `Basic` - HTTP 基本认证
- `Session` - 会话认证
- `Token` - Token 认证

**`--payload` Payload 模式**

Payload 选项用于控制验证范围，接受两个字符串参数。

**格式：** `模式 目标`

第一个参数指定测试模式：
- `Single` - 测试单个资源并生成报告
- `SingleFile` - 测试本地文件中的单个资源并生成报告
- `Tree` - 测试资源及其所有链接并生成报告
- `TreeFile` - 测试本地文件中的资源及其所有链接并生成报告

第二个参数指定目标：
- `Single`/`Tree`: 在线资源的 URI
- `SingleFile`/`TreeFile`: 本地文件的路径

| 模式 | 目标类型 | 说明 | 示例 |
|------|----------|------|------|
| `Single` | URI | 测试单个在线资源 | `--payload "Single /redfish/v1/AccountService"` |
| `SingleFile` | 文件路径 | 测试本地文件中的单个资源 | `--payload "SingleFile /path/to/file.json"` |
| `Tree` | URI | 测试在线资源及其所有链接 | `--payload "Tree /redfish/v1/Systems/1"` |
| `TreeFile` | 文件路径 | 测试本地文件中的资源及其所有链接 | `--payload "TreeFile /path/to/file.json"` |

**使用示例：**

```bash
# 1. 验证单个资源（AccountService）
python redfish_validator.py validate -t service -u admin -p password -r https://192.168.1.100 \
  --payload "Single /redfish/v1/AccountService"

# 2. 验证本地文件中的单个资源
python redfish_validator.py validate -t service -u admin -p password -r https://192.168.1.100 \
  --payload "SingleFile /path/to/account_service.json"

# 3. 验证系统资源及其所有链接
python redfish_validator.py validate -t service -u admin -p password -r https://192.168.1.100 \
  --payload "Tree /redfish/v1/Systems/1"

# 4. 验证本地文件中的资源及其所有链接
python redfish_validator.py validate -t service -u admin -p password -r https://192.168.1.100 \
  --payload "TreeFile /path/to/systems.json"
```

**注意事项：**
- `Tree` 和 `TreeFile` 会递归验证所有链接资源，可能耗时较长
- 不指定 `--payload` 时，默认验证整个服务的所有资源

**`--collectionlimit` Collection 链接限制**

设置按类型（schema 名称）从集合中收集的链接数量限制。

格式：`类型1 数量1 [类型2 数量2 ...]`

示例：
```bash
# 将 ComputerSystemCollection 限制为 20 个链接
python redfish_validator.py validate -t service -u admin -p password -r https://192.168.1.100 \
  --collectionlimit "ComputerSystem 20"

# 将 ComputerSystemCollection 限制为 20 个链接，LogEntryCollection 限制为 10 个链接
python redfish_validator.py validate -t service -u admin -p password -r https://192.168.1.100 \
  --collectionlimit "ComputerSystem 20 LogEntry 10"
```

**`--report-dir` 与 `--logdir`**

不同校验器使用不同的报告目录参数：
- **Protocol Validator**: 使用 `--report-dir`，默认值为 `reports`
- **Service Validator**: 使用 `--logdir`，默认值为 `logs`

---

## 分析结果

### TSV 格式分析

```bash
# 基本用法
python redfish_validator.py analyze -t protocol -i ./reports -f tsv -o ./output

# 使用白名单过滤
python redfish_validator.py analyze -t protocol -i ./reports -f tsv -o ./output -e exclude.json
```

### HTML 格式分析

```bash
# 分析 HTML 格式报告
python redfish_validator.py analyze -t protocol -i ./reports -f html -o ./output

# 使用白名单过滤
python redfish_validator.py analyze -t protocol -i ./reports -f html -o ./output -e exclude.json
```

### analyze 子命令参数

| 参数 | 说明 | 是否必需 | 默认值 |
|------|------|----------|--------|
| `-t, --type` | 校验器类型（protocol/service/interop） | 是 | - |
| `-i, --input` | 输入目录路径 | 是 | - |
| `-f, --format` | 输入文件格式（tsv/html） | 否 | tsv |
| `-o, --output` | 输出目录路径 | 否 | ./output |
| `-e, --exclude` | 白名单文件路径 | 否 | - |

---

## 格式转换

### convert 子命令

将 TSV 格式的校验结果转换为 CSV 或 XLSX 格式，便于在 Excel 等工具中查看和分析。

```bash
# 转换为 CSV
python redfish_validator.py convert -i report.tsv -f csv -o report.csv

# 转换为 XLSX
python redfish_validator.py convert -i report.tsv -f xlsx -o report.xlsx

# 不指定输出路径时自动生成同名文件
python redfish_validator.py convert -i report.tsv -f xlsx
# 生成 report.xlsx
```

### convert 子命令参数

| 参数 | 说明 | 是否必需 | 默认值 |
|------|------|----------|--------|
| `-i, --input` | 输入 TSV 文件路径 | 是 | - |
| `-f, --format` | 输出格式（csv/xlsx） | 是 | - |
| `-o, --output` | 输出文件路径 | 否 | 输入文件同名但扩展名不同 |

### 依赖说明

- **CSV 格式**：使用 Python 内置 `csv` 模块，无需额外安装
- **XLSX 格式**：需要安装 `openpyxl` 库

```bash
pip install openpyxl
```

---

## 白名单配置

### 白名单文件格式

白名单文件使用 JSON 格式，新版本采用 `ExcludeRules` 结构：

```json
{
  "ExcludeRules": [
    {
      "Validator": "redfish_protocol_validator",
      "ExcludedAssertions": [
        {
          "AssertionName": "REQ_HEADERS_IF_MATCH"
        },
        {
          "AssertionName": "PROTO_HTTP_UNSUPPORTED_METHODS",
          "URI": "/redfish/v1/",
          "Method": "PATCH"
        },
        {
          "AssertionName": "PROTO_URI_NO_ENCODED_CHARS",
          "URI": "/redfish/v1/Systems/1",
          "Method": "GET"
        }
      ]
    }
  ]
}
```

### 过滤规则

白名单支持两种过滤级别：

#### 1. 过滤整个 Assertion

只指定 `AssertionName`，不指定 `URI` 和 `Method`，该 Assertion 的所有结果都将被过滤：

```json
{
  "ExcludeRules": [
    {
      "Validator": "redfish_protocol_validator",
      "ExcludedAssertions": [
        {
          "AssertionName": "REQ_HEADERS_IF_MATCH"
        }
      ]
    }
  ]
}
```

**效果**：`REQ_HEADERS_IF_MATCH` 的所有测试行将从结果中完全移除。

#### 2. 精确过滤特定行（URI + Method）

同时指定 `AssertionName`、`URI` 和 `Method`，只有同时匹配的行才会被过滤：

```json
{
  "ExcludeRules": [
    {
      "Validator": "redfish_protocol_validator",
      "ExcludedAssertions": [
        {
          "AssertionName": "PROTO_HTTP_UNSUPPORTED_METHODS",
          "URI": "/redfish/v1/",
          "Method": "PATCH"
        },
        {
          "AssertionName": "PROTO_HTTP_UNSUPPORTED_METHODS",
          "URI": "/redfish/v1/Systems/1",
          "Method": "DELETE"
        }
      ]
    }
  ]
}
```

**过滤条件**：同时匹配 **URI** 和 **Method** 的行才会被过滤。

### 多校验器配置示例

```json
{
  "ExcludeRules": [
    {
      "Validator": "redfish_protocol_validator",
      "ExcludedAssertions": [
        {
          "AssertionName": "REQ_HEADERS_IF_MATCH"
        },
        {
          "AssertionName": "PROTO_URI_NO_ENCODED_CHARS",
          "URI": "/redfish/v1/Systems/1",
          "Method": "GET"
        }
      ]
    },
    {
      "Validator": "redfish_service_validator",
      "ExcludedAssertions": [
        {
          "AssertionName": "SOME_ASSERTION"
        }
      ]
    }
  ]
}
```

### 如何确定要配置的 URI 和 Method

#### 从 TSV 文件中获取

TSV 文件格式：
```
Assertion                    Method    Status code  URI                       Result    Message
PROTO_URI_NO_ENCODED_CHARS    GET       200          /redfish/v1/Systems/1    PASS      Test passed
```

- **Assertion**：第 1 列
- **Method**：第 2 列
- **URI**：第 4 列

#### 从 HTML 文件中获取

HTML 报告中每个测试行格式：
```html
<tr>
  <td class="pass">PASS</td>
  <td>GET</td>          <!-- Method -->
  <td>200</td>
  <td>/redfish/v1</td>  <!-- URI -->
  <td>Test passed</td>
</tr>
```

---

## 输出说明

### TSV 格式输出

- **过滤后的 TSV 文件**：保留原始数据结构，移除白名单匹配的行
- **results.json**：包含过滤后的统计结果

### HTML 格式输出

- **过滤后的 HTML 报告**：
  - 若整个 Assertion 被过滤，该 table 从报告中移除
  - 若只过滤特定行，保留表头但移除匹配的行
- **results.json**：包含过滤后的统计结果

### 统计结果输出

分析完成后会输出以下统计信息：

```
已加载排除列表，过滤 2 个Assertion
找到 1 个HTML文件
正在处理: RedfishProtocolValidationReport_01_17_2026_093657.html
  过滤掉 1 个Assertion，2 个结果行
  已保存到 ./output\RedfishProtocolValidationReport_01_17_2026_093657.html
已更新并保存 results.json 到 ./output\results.json

============================================================
                  Redfish 校验结果报告
============================================================

工具: Redfish Protocol Validator
时间: 2026-01-26T10:30:00

服务信息:
   地址: https://192.168.1.100
   制造商: Example Corp
   产品: BMC
   型号: 1.0
   固件版本: 2.5.0

测试统计:

   Protocol:
      [PASS] PASS: 333 (90.5%)
      [FAIL] FAIL: 20 (5.4%)
      [SKIP] NOT_TESTED: 15 (4.1%)

============================================================

分析完成！结果已保存到 ./output 目录
```

### 测试结果类型说明

| 结果 | 说明 |
|------|------|
| **PASS** | 测试通过 |
| **FAIL** | 测试失败 |
| **SKIP** | 测试跳过 |
| **WARN** | 警告 |
| **NOT_TESTED** | 未测试 |

---

## 使用示例

### 示例 1：完整工作流

```bash
# 1. 安装校验器
python redfish_validator.py deploy -t protocol

# 2. 执行校验
python redfish_validator.py validate -t protocol -u admin -p password -r https://192.168.1.100 --report-dir ./reports

# 3. 查看原始统计（不过滤）
python redfish_validator.py analyze -t protocol -i ./reports -f html -o ./output_raw

# 4. 创建白名单文件 exclude.json
# {
#   "ExcludeRules": [
#     {
#       "Validator": "redfish_protocol_validator",
#       "ExcludedAssertions": [
#         {"AssertionName": "REQ_HEADERS_IF_MATCH"},
#         {
#           "AssertionName": "PROTO_HTTP_UNSUPPORTED_METHODS",
#           "URI": "/redfish/v1/",
#           "Method": "PATCH"
#         }
#       ]
#     }
#   ]
# }

# 5. 使用白名单过滤
python redfish_validator.py analyze -t protocol -i ./reports -f html -o ./output -e exclude.json

# 6. 转换 TSV 为 XLSX 方便在 Excel 中查看
python redfish_validator.py convert -i ./output/report.tsv -f xlsx -o ./output/report.xlsx
```

### 示例 2：格式转换

```bash
# 批量转换 TSV 文件为 CSV
for file in reports/*.tsv; do
    python redfish_validator.py convert -i "$file" -f csv
done

# 转换为 XLSX 格式
python redfish_validator.py convert -i reports/report.tsv -f xlsx -o output/report.xlsx
```

### 示例 3：使用白名单过滤已知问题

```json
{
  "ExcludeRules": [
    {
      "Validator": "redfish_protocol_validator",
      "ExcludedAssertions": [
        {
          "AssertionName": "REQ_HEADERS_IF_MATCH"
        },
        {
          "AssertionName": "REQ_PATCH_BAD_PROP"
        },
        {
          "AssertionName": "REQ_PATCH_MIXED_PROPS"
        },
        {
          "AssertionName": "PROTO_HTTP_UNSUPPORTED_METHODS",
          "URI": "/redfish/v1/",
          "Method": "PATCH"
        }
      ]
    }
  ]
}
```

**说明**：
- 过滤不支持的功能（如 If-Match 头）
- 过滤已知的服务器限制（如 PATCH 返回 412 而非 405）

---

## 常见问题

### Q1: 如何确定要过滤的 Assertion？

运行校验器后，查看 TSV 文件或 HTML 报告中的 Assertion 列。对于以下情况可以考虑过滤：

1. **不支持的功能** - 被测设备不支持该功能
2. **已知问题** - 已知但暂不修复的问题
3. **配置限制** - 由于配置限制无法测试的项目

### Q2: 白名单中的 Assertion 名称区分大小写吗？

**区分大小写**。必须与 TSV/HTML 文件中的 Assertion 名称完全一致。

### Q3: URI 和 Method 匹配是精确匹配吗？

**精确匹配**。URI 和 Method 都必须完全一致才会被过滤。

### Q4: 新旧白名单格式有什么区别？

**新格式**（推荐）：
```json
{
  "ExcludeRules": [
    {
      "Validator": "redfish_protocol_validator",
      "ExcludedAssertions": [
        {"AssertionName": "SOME_ASSERTION", "URI": "/redfish/v1/", "Method": "GET"}
      ]
    }
  ]
}
```

**优势**：
- 支持多校验器配置
- 结构更清晰，易于扩展
- 每个规则独立配置

### Q5: 如何验证白名单是否生效？

对比过滤前后的统计输出：

```bash
# 不过滤
python redfish_validator.py analyze -t protocol -i ./reports -f html -o ./output_raw

# 使用白名单
python redfish_validator.py analyze -t protocol -i ./reports -f html -o ./output -e exclude.json
```

查看输出中的 "过滤掉 X 个Assertion，Y 个结果行" 确认过滤生效。

---

## 技术细节

### 项目架构

```
redfish_checker/
├── redfish_validator.py       # 主入口
└── validators/
    ├── __init__.py            # 工厂函数
    ├── base.py                # BaseValidator 抽象基类
    ├── protocol.py            # ProtocolValidator 实现
    ├── service.py             # ServiceValidator 占位
    └── interop.py             # InteropValidator 占位
```

### TSV 文件格式

```
Assertion                      Method    Status code  URI                            Result    Message    Requirement
PROTO_ETAG_ON_GET_ACCOUNT      GET       200          /redfish/v1/...               PASS      Test passed    ETags: ...
PROTO_HTTP_UNSUPPORTED_METHODS PATCH     412          /redfish/v1/                  FAIL      Expected 405   HTTP methods: ...
```

**列索引**：
| 列名 | 索引 | 说明 |
|------|------|------|
| Assertion | 0 | 测试断言名称 |
| Method | 1 | HTTP 方法 |
| Status code | 2 | HTTP 状态码 |
| URI | 3 | 请求 URI |
| Result | 4 | 测试结果 |
| Message | 5 | 测试消息 |
| Requirement | 6 | 需求描述 |

---

## 附录

### 支持的校验器版本

| 校验器 | 推荐版本 | 说明 |
|--------|----------|------|
| redfish_protocol_validator | 1.3.0+ | 协议验证 |
| redfish_service_validator | 1.3.0+ | 服务验证 |
| redfish_interop_validator | 1.3.0+ | 互操作验证 |

### 依赖要求

- Python 3.7+
- pip（用于安装校验器包）

### 相关链接

- [DMTF Redfish Tools](https://www.dmtf.org/standards/redfish)
- [Redfish Specification](https://www.dmtf.org/standards/redfish)
- [Redfish Interop Test Description Generator](https://github.com/DMTF/Redfish-Interop-Test-Description-Generator)
