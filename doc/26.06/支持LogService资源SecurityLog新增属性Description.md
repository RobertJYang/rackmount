*openUBMC xx功能详细设计说明书*

<table>
    <tr>
        <td>所属SIG组:</td>
        <td></td>
    </tr>
    <tr>
        <td>落入版本:</td>
        <td>openUBMC26.06</td>
    </tr>
    <tr>
        <td>设计人员:</td>
        <td>anyangyang</td>
    </tr>
    <tr>
        <td>日期:</td>
        <td>2026-04-21</td>
    </tr>
</table>

**Copyright © 2026 openUBMC Community**

您对&quot;本文档&quot;的复制，使用，修改及分发受木兰宽松许可证, 第2版协议(以下简称&quot;MulanPSL2&quot;)的约束。
为了方便用户理解，您可以通过访问<https://license.coscl.org.cn/MulanPSL2>了解MulanPSL2的概要 (但不是替代)。
MulanPSL2的完整协议内容您可以访问如下网址获取：<https://license.coscl.org.cn/MulanPSL2>。

**改版记录**

<table>
    <tr>
        <th>日期</th>
        <th>修订版本</th>
        <th>修订描述</th>
        <th>作者</th>
        <th>审核</th>
    </tr>
    <tr>
        <td>2026-04-21</td>
        <td>1.0</td>
        <td>创建文档</td>
        <td>anyangyang</td>
        <td></td>
    </tr>
</table>

[TOC]

# 1.功能分析

## 1.1 功能背景

为了更好适配Redfish数据模型规范，需要在接口/redfish/v1/Managers/{ManagerId}/LogServices/SecurityLog中新增Description属性。

## 1.2 功能描述

本次功能实现主要是依据 Redfish 标准接口规范，在LogService资源对应的SecurityLog接口中新增属性Description。

## 1.3 功能场景

使用场景：
* 使用角色：系统管理员使用工具：Redfish工具使用技能：具备基本的BMC管理经验

## 1.4 功能列表

支持redfish查询LogService资源的SecurityLog接口中的Description属性（查询接口：`https://IP/redfish/v1/Managers/{ManagerId}/LogServices/SecurityLog`）

| 功能编号 | 功能标题 | 功能描述 |
| ------- | ------- | -------- |
| 1 | redfish支持LogService资源SecurityLog接口中的Description属性查询 | 在接口返回数据中有Description属性 |

# 2.功能设计

## 2.1 总体方案分析

本方案旨在依据 Redfish 标准接口，在LogService资源SecurityLog接口下新增Description属性。

### 2.1.1 方案详细设计

#### 2.1.1.1 方案概述

本方案的整体实现围绕 Redfish 标准展开，在LogService资源SecurityLog接口下新增Description属性。

#### 2.1.1.2 开发视图

从开发角度来看，系统代码结构将在现有rackmount中 Redfish 服务模块基础上进行扩展。在LogService资源SecurityLog接口下新增Description属性。代码按照 Redfish 标准规范定义接口的相关信息。

#### 2.1.1.3 运行视图

当外部工具或系统通过 Redfish 协议发送查询请求至LogService对应的Security接口时，Redfish 服务模块处理该请求，按照 Redfish 标准格式返回给请求方。

### 2.1.2 内部依赖分析

不涉及

### 2.1.3 外部依赖分析

不涉及

### 2.1.4 北向接口分析

| 特性 | SNMP | CLI | WEB | KVM_VMM | IPMI(RMCP/RMCP+) | HMM | Redfish |
| ---- | ---- | ---- | --- | ------ | ---------------- | --- | ------- |
| LogService资源SecurityLog接口下新增Description | NA | NA | NA | NA | NA | NA | SecurityLog接口返回接口中包括Description属性 |

### 2.1.5 兼容性分析

当前功能对现有在网的功能无影响。

### 2.1.6 定制化接口分析

不涉及

### 2.1.7 导入导出分析

不涉及

### 2.1.8 传感器分析

不涉及

### 2.1.9 精准告警事件分析

不涉及

### 2.1.10 系统锁定分析

不涉及

### 2.1.11 用例场景分析

| 用例编号 | 用例名称 | 参与者 | 前置条件 | 操作步骤 | 预期结果 |
| ---- | ---- | ---- | --- | ------ | ---------------- |
| 1 | 查询LogService资源SecurityLog接口包含（Description） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至 SecurityLog接口；2. 等待接口响应 | 接口返回包含 Description属性 |

## 2.2 非功能质量属性设计

### 2.2.1 扩展性分析

不涉及

### 2.2.2 重用性分析

不涉及

### 2.2.3 可测试性分析

使用相关工具发送相关命令，直接验证

### 2.2.4 资料分析

本功能涉及资料修改，需要在 Redfish 接口文档中新增Description属性说明。

### 2.2.5 资源使用分析

不涉及

### 2.2.6 可靠性分析

| 编号 | 场景 | 问题描述 | 可靠性影响 | 问题级别 | 建议解决方案/需求 | 讨论结果 | 跟踪人 | 备注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 服务重启 | Redfish 服务重启 | 重启期间接口无法响应请求 | 中 | 服务重启完成后，自动重新注册接口并加载数据 |
| 2 | BMC 场景 | BMC 重启 | 重启期间接口无法响应请求 | 中 | 重启完成后，自动恢复接口服务，并重新初始化数据 |

### 2.2.7 安全性分析

| 安全合规项 | 是否涉及 | 现有的防护措施 |
| --- | --- | --- |
| 访问控制（通道、文件权限、用户权限、查询权限、配置权限、接口权限） | 是 | 采用 Redfish 标准的访问控制机制，通过用户认证和授权管理，限制对查询接口的访问权限，只有授权用户才能进行查询操作 |
| 敏感数据 | 不涉及 |  |
| 日志（操作日志、维护日志、安全日志、运行日志） | 不涉及 |  |
| 文档 | 是 | 提供完善的接口文档，说明接口的使用方法、安全注意事项等 |
| 加密及算法 | 不涉及 |  |
| 新增关键资源（密钥、证书、关键配置）备份、恢复 | 不涉及 |  |
| 新增对外接口入参校验 | 不涉及 |  |
| 新增开源及三方软件引入 | 不涉及 |  |

# 3.功能实现

## 3.1【硬件资产清单】

### 3.1.1 功能实现设计

本功能在 Redfish 对应的/redfish/v1/Managers/{ManagerId}/LogServices/SecurityLog方法中新增Description属性

### 3.1.2 功能详细设计

查询接口：`https://IP/redfish/v1/Managers/{ManagerId}/LogServices/SecurityLog`

新增Description属性查询

``` json
"Description": "Security Log Service",
```

### 3.1.3 开发者测试
<!--
增加模块接口：以活动图/流程图等形式明确模块内处理流程，针对模块处理流程中的分支进行覆盖
修改模块接口处理流程：覆盖修改影响流程分支
-->
#### 3.1.3.1 单元测试
<!-- UT，主要是功能单元测试，测试对象是功能单元接口。UT测试设计要从黑盒（功能）角度设计，从输入(I)、处理（B）、预期输出（O）的角度进行用例分析设计，测试覆盖率仅作为反馈，用于分析哪些功能场景没有覆盖到，从而指导测试设计优化并补充测试用例 -->

| 用例编号 | 用例名称 | 参与者 | 前置条件 | 操作步骤 | 预期结果 |
| ---- | ---- | ---- | --- | ------ | ---------------- |
| 1 | 查询LogService资源SecurityLog接口包含（Description） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至 SecurityLog接口；2. 等待接口响应 | 接口返回包含 Description属性 |

#### 3.1.3.2 集成测试
<!-- IT，主要是组件/模块内的集成测试，测试对象是模块/组件接口。IT测试设计将模块/组件当作黑盒测试，IT测试用例中禁止对组件/模块内部代码打桩，如果确实有少量场景难以构造，可以考虑在测试框架中统一打桩并提供接口供测试用例调用构造场景。
说明：API测试属于IT，其测试对象是微服务接口。
PCST，是指PC上的服务集成测试，测试对象是功能需求。PCST测试设计，要覆盖正常功能、异常功能和交叉功能，采用灰盒 -->

| 用例编号 | 用例名称 | 参与者 | 前置条件 | 操作步骤 | 预期结果 |
| ---- | ---- | ---- | --- | ------ | ---------------- |
| 1 | 查询LogService资源SecurityLog接口包含（Description） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至 SecurityLog接口；2. 等待接口响应 | 接口返回包含 Description属性 |
