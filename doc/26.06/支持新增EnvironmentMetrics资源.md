*openUBMC xx功能详细设计说明书*

<table>
    <tr>
        <td>所属SIG组:</td>
        <td></td>
    </tr>
    <tr>
        <td>落入版本:</td>
        <td>openUBMC26.5.0</td>
    </tr>
    <tr>
        <td>设计人员:</td>
        <td>anyangyang</td>
    </tr>
    <tr>
        <td>日期:</td>
        <td>2026-04-20</td>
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
        <td>2026-04-20</td>
        <td>1.0</td>
        <td>创建文档</td>
        <td>anyangyang</td>
        <td></td>
    </tr>
</table>

[TOC]

# 1.功能分析

## 1.1 功能背景
<!-- 描述该需求的来源或背景，比如：支撑XXX功能、XXX优化等；以及该需求对用户（含组件）带来什么具体价值，如果没有该需求，对用户（含组件）带来什么损失； -->

为了更好适配Redfish数据模型规范，需要在Redfish接口中新增/redfish/v1/Chassis/1/EnvironmentMetrics接口，接口内容包含如下信息:
@odata.id
@odata.type
Id
Name
PowerWatts{
 ApparentVA
 DataSourceUri
 PhaseAngleDegrees
 PowerFactor
 PowerReactiveVAR
 Reading
}
TemperatureCelsius{
 DataSourceUri
 Reading
}
EnergykWh{
 ApparentkVA
 LifetimekReading
 ReactivekVARh
 Reading
 SensorResetTime
 DataSourceUri
}

## 1.2 功能描述
<!-- 描述该需求交付的整体功能，主要实现XXX功能，解决XXX问题，明确方案如何实现 -->

本次功能实现主要是依据Redfish标准接口规范，新增/redfish/v1/Chassis/1/EnvironmentMetrics接口，接口内容包含如下信息：
@odata.id
@odata.type
Id
Name
PowerWatts{
 ApparentVA
 DataSourceUri
 PhaseAngleDegrees
 PowerFactor
 PowerReactiveVAR
 Reading
}
TemperatureCelsius{
 DataSourceUri
 Reading
}
EnergykWh{
 ApparentkVA
 LifetimekReading
 ReactivekVARh
 Reading
 SensorResetTime
 DataSourceUri
}

## 1.3 功能场景
<!-- 描述该需求的业务使用场景，内容包括：
1) 场景出发条件及对象：什么角色/工具/接口等在什么具体情况下使用该特性，使用对象技能如何？
2) 使用时间及频度
3) 描述该特性主要有哪些场景、子场景及关键任务操作 -->

使用场景：
* 使用角色：系统管理员使用工具：Redfish工具使用技能：具备基本的BMC管理经验

## 1.4 功能列表
<!-- 描述该需求交付的功能列表，内容包括：列出功能详细描述，标题、描述。 -->

新增北向Redfish接口/redfish/v1/Chassis/1/EnvironmentMetrics（查询接口：`https://IP/redfish/v1/Chassis/1/EnvironmentMetrics`）

| 功能编号 | 功能标题 | 功能描述 |
| ------- | ------- | -------- |
| 1 | Redfish新增EnvironmentMetrics资源 | 在Chassis资源返回有EnvironmentMetrics资源 |
| 2 | Redfish支持EnvironmentMetrics资源查询（包含@odata.id、@odata.type、Id、Name） | 在接口返回数据中有@odata.id、@odata.type、Id、Name属性 |
| 3 | Redfish支持EnvironmentMetrics资源查询（包含PowerWatts/ApparentVA、PowerWatts/DataSourceUri、PowerWatts/PhaseAngleDegrees、PowerWatts/PowerFactor、PowerWatts/PowerReactiveVAR、PowerWatts/Reading） | 在接口返回数据中有PowerWatts/ApparentVA、PowerWatts/DataSourceUri、PowerWatts/PhaseAngleDegrees、PowerWatts/PowerFactor、PowerWatts/PowerReactiveVAR、PowerWatts/Reading属性 |
| 4 | Redfish支持EnvironmentMetrics资源查询（包含TemperatureCelsius/DataSourceUri、TemperatureCelsius/Reading） | 在接口返回数据中有TemperatureCelsius/DataSourceUri、TemperatureCelsius/Reading属性 |
| 5 | Redfish支持EnvironmentMetrics资源查询（包含EnergykWh/LifetimekReading、EnergykWh/ReactivekVARh、EnergykWh/Reading、EnergykWh/SensorResetTime、EnergykWh/DataSourceUri） | 在接口返回数据中有EnergykWh/LifetimekReading、EnergykWh/ReactivekVARh、EnergykWh/Reading、EnergykWh/SensorResetTime、EnergykWh/DataSourceUri属性 |

# 2.功能设计

## 2.1 总体方案分析
<!-- 描述该方案的总体设计（注：相关输出方案可同步刷新到各组件仓） -->

本方案旨在依据 Redfish 标准接口，在新增EnvironmentMetrics资源中实现如下属性：
@odata.id
@odata.type
Id
Name
PowerWatts{
 ApparentVA
 DataSourceUri
 PhaseAngleDegrees
 PowerFactor
 PowerReactiveVAR
 Reading
}
TemperatureCelsius{
 DataSourceUri
 Reading
}
EnergykWh{
 ApparentkVA
 LifetimekReading
 ReactivekVARh
 Reading
 SensorResetTime
 DataSourceUri
}

### 2.1.1 方案详细设计

#### 2.1.1.1 方案概述
<!-- 描述该方案的整体实现，内容包括：涉及的关键点，实现策略等 -->
本方案的整体实现围绕 Redfish 标准展开，在Redfish新增EnvironmentMetrics资源。

#### 2.1.1.2 开发视图
<!-- 开发视图面向系统开发及软件管理，描述系统代码结构，构建结构的视图，主要解决系统技术实现和开发的问题，它依托逻辑视图，描述代码、构建结构 -->

从开发角度来看，系统代码结构将在现有rackmount中Redfish服务模块基础上进行扩展。新增EnvironmentMetrics资源，实现如下属性：
@odata.id
@odata.type
Id
Name
PowerWatts{
 ApparentVA
 DataSourceUri
 PhaseAngleDegrees
 PowerFactor
 PowerReactiveVAR
 Reading
}
TemperatureCelsius{
 DataSourceUri
 Reading
}
EnergykWh{
 ApparentkVA
 LifetimekReading
 ReactivekVARh
 Reading
 SensorResetTime
 DataSourceUri
}

#### 2.1.1.3 运行视图
<!-- 运行视图面向系统运行，描述系统启动过程、运行期交互的视图，主要解决系统运行期交互，描述各可执行交付件在运行期的交互关系 -->
当外部工具或系统通过Redfish协议发送查询时，Redfish服务模块处理该请求，按照Redfish标准格式返回给请求方。

### 2.1.2 内部依赖分析
<!-- 是否涉及与其他组件接口依赖，如果涉及需要确认当前是否已完成，是否匹配当前需求开发诉求 -->
依赖资源协作接口支持获取PowerEquipment相关信息

### 2.1.3 外部依赖分析
<!-- 是否涉及与平台SDK的依赖关系 -->
不涉及

### 2.1.4 北向接口分析
<!-- 需要分析当前功能是否有以下接口影响，如果有影响，则需要具体的补充影响点。其中注意点如下：
（1）如果有新增IPMI接口，请排查代码中IPMI命令注册的过滤字段，是否完全和IPMI命令的定义一致？
（2）新增一个接口时，需要咨询SIG组是否还有其他的接口受影响 -->
| 特性 | SNMP | CLI | WEB | KVM_VMM | IPMI(RMCP/RMCP+) | HMM | Redfish |
| ---- | ---- | ---- | --- | ------ | ---------------- | --- | ------- |
| Redfish新增EnvironmentMetrics资源 | NA | NA | NA | NA | NA | NA | Chassis资源返回包含EnvironmentMetrics资源 |

### 2.1.5 兼容性分析
<!-- 当前的功能对现有在网的功能是否有影响，具体的影响点进行分析之后输出影响分析表格 -->
当前功能对现有在网的功能无影响。

### 2.1.6 定制化接口分析
<!-- 如果支持定制化设置，则需要给出定制化时的默认值（空定制化项条件下的设置值），如果涉及到定制化接口变更或新增，注意定制化接口文档需配套修改。注意定制化默认值变更对白牌包的影响 -->
不涉及

### 2.1.7 导入导出分析
<!-- 如果支持导入导出的配置，则需要分析导入导出的schema。 -->
不涉及

### 2.1.8 传感器分析
<!-- 如果需要新增传感器，则需要提前登记和评审新增的传感器要素。新增传感器评审需要上SIG-Interface进行评审 -->
不涉及

### 2.1.9 精准告警事件分析
<!-- 如果需要新增事件，则需要提前登记和评审新增的时间要素 -->
不涉及

### 2.1.10 系统锁定分析
<!-- 对外的接口或者命令是否支持系统锁定 -->
不涉及

### 2.1.11 用例场景分析
<!-- 以表格的形式输出该需求涉及的用例场景 -->
| 用例编号 | 用例名称 | 参与者 | 前置条件 | 操作步骤 | 预期结果 |
| ---- | ---- | ---- | --- | ------ | ---------------- |
| 1 | 查询EnvironmentMetrics资源 | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至Chassis接口；2. 等待接口响应 | 接口返回包含/redfish/v1/Chassis/1/EnvironmentMetrics资源 |
| 2 | 查询EnvironmentMetrics数据（包含@odata.id、@odata.type、Id、Name） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含@odata.id、@odata.type、Id、Name属性 |
| 3 | 查询EnvironmentMetrics数据（包含PowerWatts/ApparentVA、PowerWatts/DataSourceUri、PowerWatts/PhaseAngleDegrees、PowerWatts/PowerFactor、PowerWatts/PowerReactiveVAR、PowerWatts/Reading） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含PowerWatts/ApparentVA、PowerWatts/DataSourceUri、PowerWatts/PhaseAngleDegrees、PowerWatts/PowerFactor、PowerWatts/PowerReactiveVAR、PowerWatts/Reading属性 |
| 4 | 查询EnvironmentMetrics数据（包含TemperatureCelsius/DataSourceUri、TemperatureCelsius/Reading） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含TemperatureCelsius/DataSourceUri、TemperatureCelsius/Reading属性 |
| 5 | 查询EnvironmentMetrics数据（包含EnergykWh/LifetimekReading、EnergykWh/ReactivekVARh、EnergykWh/Reading、EnergykWh/SensorResetTime、EnergykWh/DataSourceUri） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含EnergykWh/LifetimekReading、EnergykWh/ReactivekVARh、EnergykWh/Reading、EnergykWh/SensorResetTime、EnergykWh/DataSourceUri属性 |

## 2.2 非功能质量属性设计

### 2.2.1 扩展性分析
<!-- 考虑后续新增类似功能可以很好地扩展 -->
不涉及

### 2.2.2 重用性分析
<!-- 是否为通用处理方式、接口，如果是得考虑重用性 -->
不涉及

### 2.2.3 可测试性分析
<!-- 此需求如何验证，是否可直接验证，or通过XXX功能覆盖验证，or需要单独怎加测试接口验证 -->
使用相关工具发送相关命令，直接验证

### 2.2.4 资料分析
<!-- 是否涉及资料修改 -->
本功能涉及资料修改，需要在 Redfish 接口文档中新增新增EnvironmentMetrics资源和@odata.id、@odata.type、Id、Name、PowerWatts/ApparentVA、PowerWatts/DataSourceUri、PowerWatts/PhaseAngleDegrees、PowerWatts/PowerFactor、PowerWatts/PowerReactiveVAR、PowerWatts/Reading、TemperatureCelsius/DataSourceUri、TemperatureCelsius/Reading\EnergykWh/LifetimekReading、EnergykWh/ReactivekVARh、EnergykWh/Reading、EnergykWh/SensorResetTime、EnergykWh/DataSourceUri等属性说明。

### 2.2.5 资源使用分析
<!-- 新增线程、内存分配、模型属性名长度是否合理，CPU占用率是否会激增，Flash中新增文件是否合理（频繁读写Flash会大幅缩短emmc寿命）；是否涉及消息队列，如果涉及请检查是否存在某些场景下消息队列会满导致消息丢失，例如大量消息发送到队列且处理消息需要耗费较长时间的场景。 -->
不涉及

### 2.2.6 可靠性分析

| 编号 | 场景 | 问题描述 | 可靠性影响 | 问题级别 | 建议解决方案/需求 | 讨论结果 | 跟踪人 | 备注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 服务重启 |Redfish服务重启 | 重启期间接口无法响应请求 | 中 | 服务重启完成后，自动重新注册接口并加载数据 |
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
<!-- 通过表格、流程图、简明文字描述提供，力求容易看懂、容易实现，详细描述细节。 -->
## 3.1 【硬件资产清单】

### 3.1.1 功能实现设计

本功能在 Redfish 中新增EnvironmentMetrics资源

### 3.1.2 功能详细设计

查询接口：`https://IP/redfish/v1/Chassis/1/EnvironmentMetrics`

有如下属性：
@odata.id
@odata.type
Id
Name
PowerWatts{
 ApparentVA
 DataSourceUri
 PhaseAngleDegrees
 PowerFactor
 PowerReactiveVAR
 Reading
}
TemperatureCelsius{
 DataSourceUri
 Reading
}
EnergykWh{
 ApparentkVA
 LifetimekReading
 ReactivekVARh
 Reading
 SensorResetTime
 DataSourceUri
}

``` json
{
    "Resources": [
        {
            "Uri": "/redfish/v1/Chassis/:chassisid/EnvironmentMetrics",
            "Interfaces": [
                {
                    "Type": "GET",
                    "ResourceExist": {
                        "${Statements/IsValidChassisId()}": true
                    },
                    "RspBody": {
                        "@odata.context": "/redfish/v1/$metadata#EnvironmentMetrics.EnvironmentMetrics",
                        "@odata.id": "/redfish/v1/Chassis/${Uri/chassisid}/EnvironmentMetrics",
                        "@odata.type": "#EnvironmentMetrics.v1_3_0.EnvironmentMetrics",
                        "Name": "Chassis Environment Metrics",
                        "Id": "EnvironmentMetrics",
                        "PowerWatts": "",
                        "EnergykWh": "",
                        "TemperatureCelsius": ""
                    },
                    "Statements": {
                        "IsValidChassisId": {
                            "Steps": [
                                {
                                    "Type": "Plugin",
                                    "Formula": "utils.is_valid_chassis_id(Uri.chassisid)"
                                }
                            ]
                    },
                    "ProcessingFlow": [
                        {
                        }

                    ]
                }
            ]
        }
    ]
}
```

数据来源是bmc.kepler.PowerEquipment.PowerDistribution.Metrics


### 3.1.3 开发者测试
<!--
增加模块接口：以活动图/流程图等形式明确模块内处理流程，针对模块处理流程中的分支进行覆盖
修改模块接口处理流程：覆盖修改影响流程分支
-->
#### 3.1.3.1 单元测试
<!-- UT，主要是功能单元测试，测试对象是功能单元接口。UT测试设计要从黑盒（功能）角度设计，从输入(I)、处理（B）、预期输出（O）的角度进行用例分析设计，测试覆盖率仅作为反馈，用于分析哪些功能场景没有覆盖到，从而指导测试设计优化并补充测试用例 -->

| 用例编号 | 用例名称 | 参与者 | 前置条件 | 操作步骤 | 预期结果 |
| ---- | ---- | ---- | --- | ------ | ---------------- |
| 1 | 查询EnvironmentMetrics资源 | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至Chassis接口；2. 等待接口响应 | 接口返回包含/redfish/v1/Chassis/1/EnvironmentMetrics资源 |
| 2 | 查询EnvironmentMetrics数据（包含@odata.id、@odata.type、Id、Name） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含@odata.id、@odata.type、Id、Name属性 |
| 3 | 查询EnvironmentMetrics数据（包含PowerWatts/ApparentVA、PowerWatts/DataSourceUri、PowerWatts/PhaseAngleDegrees、PowerWatts/PowerFactor、PowerWatts/PowerReactiveVAR、PowerWatts/Reading） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含PowerWatts/ApparentVA、PowerWatts/DataSourceUri、PowerWatts/PhaseAngleDegrees、PowerWatts/PowerFactor、PowerWatts/PowerReactiveVAR、PowerWatts/Reading属性 |
| 4 | 查询EnvironmentMetrics数据（包含TemperatureCelsius/DataSourceUri、TemperatureCelsius/Reading） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含TemperatureCelsius/DataSourceUri、TemperatureCelsius/Reading属性 |
| 5 | 查询EnvironmentMetrics数据（包含EnergykWh/LifetimekReading、EnergykWh/ReactivekVARh、EnergykWh/Reading、EnergykWh/SensorResetTime、EnergykWh/DataSourceUri） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含EnergykWh/LifetimekReading、EnergykWh/ReactivekVARh、EnergykWh/Reading、EnergykWh/SensorResetTime、EnergykWh/DataSourceUri属性 |

#### 3.1.3.2 集成测试
<!-- IT，主要是组件/模块内的集成测试，测试对象是模块/组件接口。IT测试设计将模块/组件当作黑盒测试，IT测试用例中禁止对组件/模块内部代码打桩，如果确实有少量场景难以构造，可以考虑在测试框架中统一打桩并提供接口供测试用例调用构造场景。
说明：API测试属于IT，其测试对象是微服务接口。
PCST，是指PC上的服务集成测试，测试对象是功能需求。PCST测试设计，要覆盖正常功能、异常功能和交叉功能，采用灰盒 -->

| 用例编号 | 用例名称 | 参与者 | 前置条件 | 操作步骤 | 预期结果 |
| ---- | ---- | ---- | --- | ------ | ---------------- |
| 1 | 查询EnvironmentMetrics资源 | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至Chassis接口；2. 等待接口响应 | 接口返回包含/redfish/v1/Chassis/1/EnvironmentMetrics资源 |
| 2 | 查询EnvironmentMetrics数据（包含@odata.id、@odata.type、Id、Name） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含@odata.id、@odata.type、Id、Name属性 |
| 3 | 查询EnvironmentMetrics数据（包含PowerWatts/ApparentVA、PowerWatts/DataSourceUri、PowerWatts/PhaseAngleDegrees、PowerWatts/PowerFactor、PowerWatts/PowerReactiveVAR、PowerWatts/Reading） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含PowerWatts/ApparentVA、PowerWatts/DataSourceUri、PowerWatts/PhaseAngleDegrees、PowerWatts/PowerFactor、PowerWatts/PowerReactiveVAR、PowerWatts/Reading属性 |
| 4 | 查询EnvironmentMetrics数据（包含TemperatureCelsius/DataSourceUri、TemperatureCelsius/Reading） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含TemperatureCelsius/DataSourceUri、TemperatureCelsius/Reading属性 |
| 5 | 查询EnvironmentMetrics数据（包含EnergykWh/LifetimekReading、EnergykWh/ReactivekVARh、EnergykWh/Reading、EnergykWh/SensorResetTime、EnergykWh/DataSourceUri） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含EnergykWh/LifetimekReading、EnergykWh/ReactivekVARh、EnergykWh/Reading、EnergykWh/SensorResetTime、EnergykWh/DataSourceUri属性 |
