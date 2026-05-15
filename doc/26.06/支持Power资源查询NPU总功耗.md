*openUBMC 支持Power资源查询NPU总功耗功能详细设计说明书*

<table>
    <tr>
        <td>所属SIG组:</td>
        <td>hardware</td>
    </tr>
    <tr>
        <td>落入版本:</td>
        <td>26.06</td>
    </tr>
    <tr>
        <td>设计人员:</td>
        <td>dengshengang</td>
    </tr>
    <tr>
        <td>日期:</td>
        <td>2026-05-12</td>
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
        <td>2026-05-12</td>
        <td>1.0</td>
        <td>创建文档</td>
        <td>dengshengang</td>
        <td></td>
    </tr>
</table>

**List of abbreviations**  **缩略语清单** ：

<table>
    <tr>
        <th>Abbreviations 缩略语</th>
        <th>Full spelling 英文全名</th>
        <th>Chinese explanation 中文解释</th>
    </tr>
    <tr>
        <td>BMC</td>
        <td>Baseboard Management Controller</td>
        <td>基板管理控制器</td>
    </tr>
    <tr>
        <td>DT</td>
        <td>Developer Testing(开发者测试)</td>
        <td>是指开发者所做的测试，有别于专职测试人员进行的测试活动</td>
    </tr>
    <tr>
        <td>UT</td>
        <td>Unit Testing(单元测试)</td>
        <td>对最小粒度的功能单元进行验证的测试</td>
    </tr>
    <tr>
        <td>IT</td>
        <td>Integration Testing(集成测试)</td>
        <td>组件/模块/微服务对外接口测试，即1个组件/模块/微服务内部集成测试</td>
    </tr>
</table>

[TOC]

# 1.功能分析

## 1.1 功能背景
<!-- 描述该需求的来源或背景，比如：支撑XXX功能、XXX优化等；以及该需求对用户（含组件）带来什么具体价值，如果没有该需求，对用户（含组件）带来什么损失； -->

本需求旨在进一步支持电源适配相关redfish资源适配，提供在/redfish/v1/Chassis/:chassisid/Power中查询NPU总功耗的能力。

## 1.2 功能描述
<!-- 描述该需求交付的整体功能，主要实现XXX功能，解决XXX问题，明确方案如何实现 -->

本次功能主要实现在Power资源PowerControl/Oem/Public/PowerMetricsExtended下新增CurrentNPUPowerWatts属性，用于展示NPU总功耗。

若服务器机箱下存在NPU，该值为所有NPU设备功耗之和(单位：W)；若无NPU设备，该属性返回null。

## 1.3 功能场景
<!-- 描述该需求的业务使用场景，内容包括：
1) 场景出发条件及对象：什么角色/工具/接口等在什么具体情况下使用该特性，使用对象技能如何？
2) 使用时间及频度
3) 描述该特性主要有哪些场景、子场景及关键任务操作 -->

使用场景：
* 使用角色：数据中心管理员、系统运维人员、服务器研发人员
* 使用工具：redfish客户端工具
* 使用技能：具备基本的BMC管理经验和redfish工具操作经验
* 使用时间：日常运维监控、故障排查、能耗优化分析等场景
* 使用频度：按需查询

## 1.4 功能列表
<!-- 描述该需求交付的功能列表，内容包括：列出功能详细描述，标题、描述。 -->

| 功能编号 | 功能标题 | 功能描述 |
| ------- | ------- | -------- |
| 1 | 支持Power资源属性查询NPU总功耗 | 在Power资源PowerControl/Oem/Public/PowerMetricsExtended下新增CurrentNPUPowerWatts属性，用于展示NPU总功耗，Power资源返回中包含CurrentNPUPowerWatts属性。 |

# 2.功能设计

## 2.1 总体方案分析
<!-- 描述该方案的总体设计（注：相关输出方案可同步刷新到各组件仓） -->

### 2.1.1 方案详细设计

#### 2.1.1.1 方案概述
<!-- 描述该方案的整体实现，内容包括：涉及的关键点，实现策略等 -->

方案具体见3.1章节

#### 2.1.1.2 开发视图
<!-- 开发视图面向系统开发及软件管理，描述系统代码结构，构建结构的视图，主要解决系统技术实现和开发的问题，它依托逻辑视图，描述代码、构建结构 -->

不涉及

#### 2.1.1.3 运行视图
<!-- 运行视图面向系统运行，描述系统启动过程、运行期交互的视图，主要解决系统运行期交互，描述各可执行交付件在运行期的交互关系 -->
不涉及

### 2.1.2 内部依赖分析
<!-- 是否涉及与其他组件接口依赖，如果涉及需要确认当前是否已完成，是否匹配当前需求开发诉求 -->
不涉及

### 2.1.3 外部依赖分析
<!-- 是否涉及与平台SDK的依赖关系 -->
不涉及

### 2.1.4 北向接口分析
<!-- 需要分析当前功能是否有以下接口影响，如果有影响，则需要具体的补充影响点。其中注意点如下：
（1）如果有新增IPMI接口，请排查代码中IPMI命令注册的过滤字段，是否完全和IPMI命令的定义一致？
（2）新增一个接口时，需要咨询SIG组是否还有其他的接口受影响 -->

| 特性 | SNMP | CLI | WEB | KVM_VMM | IPMI(RMCP/RMCP+) | HMM | Redfish |
| ---- | ---- | ---- | --- | ------ | ---------------- | --- | ------- |
| Power资源新增CurrentNPUPowerWatts属性 | NA | NA | NA | NA | NA | NA | Power资源返回接口中PowerControl/Oem/Public/PowerMetricsExtended包含CurrentNPUPowerWatts属性，表示当前NPU的总功耗 |

### 2.1.5 兼容性分析
<!-- 当前的功能对现有在网的功能是否有影响，具体的影响点进行分析之后输出影响分析表格 -->
不涉及

### 2.1.6 定制化接口分析
<!-- 如果支持定制化设置，则需要给出定制化时的默认值（空定制化项条件下的设置值），如果涉及到定制化接口变更或新增，注意定制化接口文档需配套修改。注意定制化默认值变更对白牌包的影响 -->

不涉及

### 2.1.7 导入导出分析
<!-- 如果支持导入导出的配置，则需要分析导入导出的schema。 -->

不涉及

### 2.1.8 传感器分析
<!-- 如果需要新增传感器，则需要提前登记和评审新增的传感器要素。新增传感器评审需要上SIG-Interface进行评审 -->

不涉及

### 2.1.9 准告警事件分析
<!-- 如果需要新增事件，则需要提前登记和评审新增的时间要素 -->

不涉及

### 2.1.10 系统锁定分析
<!-- 对外的接口或者命令是否支持系统锁定 -->

不涉及

### 2.1.11 用例场景分析
<!-- 以表格的形式输出该需求涉及的用例场景 -->
| 场景 | 用例描述 | 前置条件 | 执行步骤 | 预期结果 |
| --- | --- | --- | --- | --- |
| 正常场景 | 查询Power资源 |BMC正常运行，环境有NPU设备 | 1. 下发redfish接口/redfish/v1/Chassis/:chassisid/Power 查询NPU总功耗 | 1）步骤1，预期返回PowerControl/Oem/public/PowerMetricsExtended下包含CurrentNPUPowerWatts属性，其值与资源树查询所有NPU设备功耗之和一致 |
| 异常场景 | - | - | - | - |
| 边界条件场景 | - | - | - | - |
| 可靠性场景 | 无NPU场景，查询Power资源 | BMC正常运行，环境无NPU设备 |  1. 下发redfish接口/redfish/v1/Chassis/:chassisid/Power 查询NPU总功耗 | 接口返回PowerControl/Oem/public/PowerMetricsExtended下包含CurrentNPUPowerWatts属性，值为null |
| 可靠性场景 | NPU热插拔 | BMC正常运行，NPU设备支持热插拔 | 1. 热插拔NPU设备；2. 下发redfish接口/redfish/v1/Chassis/:chassisid/Power 查询NPU总功耗 | 1）步骤1，预期发生NPU加载/卸载 2）步骤2，预期返回PowerControl/Oem/public/PowerMetricsExtended下包含CurrentNPUPowerWatts属性，且符合预期：存在NPU时与资源树查询所有NPU设备功耗之和一致，不存在NPU时为null |
| 兼容性场景 | - | - |  |  |
| 并发/竞争场景 | - | - |  |  |

### 2.1.12 装备能力差异分析
<!-- 当前功能是否在装备版本和Release版本中存在能力差异，若有差异需要进行说明 -->
不涉及

### 2.1.13 持久化分析
<!-- 当前的功能是否涉及持久化，尤其是持久化类型变更或某个属性新增了取值，是否兼容老版本 -->
不涉及

### 2.1.14 热插拔分析
<!-- 当前的功能是否涉及热插拔，热插拔后对象能否正常加载，功能是否正常 -->
不涉及

### 2.1.15 首次交付分析
<!-- 是否为适配新型号硬件（例如网卡、硬盘等）的需求，若是则需在详设中注明该网卡在该版本为首次交付，并对传感器、告警事件、调速策略等信息进行详细说明 -->
不涉及

## 2.2 非功能质量属性设计

### 2.2.1 扩展性分析
<!-- 考虑后续新增类似功能可以很好地扩展 -->
不涉及

### 2.2.2 重用性分析
<!-- 是否为通用处理方式、接口，如果是得考虑重用性 -->
不涉及

### 2.2.3 可测试性分析
<!-- 此需求如何验证，是否可直接验证，or通过XXX功能覆盖验证，or需要单独怎加测试接口验证 -->
通过redfish工具可直接测试
可通过模拟多个NPU设备加载覆盖验证场景

### 2.2.4 资料分析
<!-- 是否涉及资料修改 -->

是，需要修改redfish资料文档

### 2.2.5 资源使用分析
<!-- 新增线程、内存分配、模型属性名长度是否合理，CPU占用率是否会激增，Flash中新增文件是否合理（频繁读写Flash会大幅缩短emmc寿命）；是否涉及消息队列，如果涉及请检查是否存在某些场景下消息队列会满导致消息丢失，例如大量消息发送到队列且处理消息需要耗费较长时间的场景。 -->

不涉及

### 2.2.6 可靠性分析

| 编号 | 场景 | 问题描述 | 可靠性影响 | 问题级别 | 建议解决方案/需求 | 讨论结果 | 跟踪人 | 备注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | redfish未就绪 | redfish服务未初始化完成 | 接口无法响应请求 | 中 | redfish服务就绪后，重新下发命令查询NPU总功耗 |
| 2 | NPU设备未加载 | NPU设备不存在 | CurrentNPUPowerWatts返回null | 低 | NPU功耗无法获取时，返回null值 |
| 3 | NPU设备热插入/热拔出 | NPU设备在位状态变化 | CurrentNPUPowerWatts按预期返回在位NPU的功耗之和，不存在在位NPU设备时返回null | 低 | 正常行为，按规范返回 |

### 2.2.7 安全性分析

| 安全合规项 | 是否涉及 | 现有的防护措施 |
| --- | --- | --- |
| 访问控制（通道、文件权限、用户权限、查询权限、配置权限、接口权限） | 是 | 接口权限和之前保持一致 |
| 敏感数据 | 不涉及 | /  |
| 日志（操作日志、维护日志、安全日志、运行日志） | 不涉及 | /  |
| 文档 | 不涉及 | /  |
| 加密及算法 | 不涉及 | /  |
| 新增关键资源（密钥、证书、关键配置）备份、恢复 | 不涉及 | /  |
| 新增对外接口入参校验 | 不涉及 | /  |
| 新增开源及三方软件引入 | 不涉及 | /  |

# 3.功能实现
<!-- 通过表格、流程图、简明文字描述提供，力求容易看懂、容易实现，详细描述细节。 -->

## 3.1【Power资源新增CurrentNPUPowerWatts属性】

### 3.1.1 功能实现设计

1、redfish接口新增CurrentNPUPowerWatts属性
Uri:`/redfish/v1/Chassis/:chassisid/Power`
变化类型：
`PowerControl/Oem/public/PowerMetricsExtended`下新增属性 CurrentNPUPowerWatts
属性说明：
| 属性名 | 类型 |  readonly | 易变属性 | 实现PATCH | 操作权限 | 描述 |
|--------|------|----------|----------|------------|----------|------|
| CurrentNPUPowerWatts | [number，null] | true | 是 | 否 | ReadOnly | 当前的 NPU 总功率 |

2、查询接口：`https://device_ip/redfish/v1/Chassis/:chassisid/Power`

响应示例：
```json
{
    "@odata.context": "/redfish/v1/$metadata#Power.Power",
    "@odata.id": "/redfish/v1/Chassis/1/Power",
    "@odata.type": "#Power.v1_2_1.Power",
    "Id": "Power",
    "Name": "Power",
    "PowerControl": [
        {
            "@odata.id": "/redfish/v1/Chassis/1/Power#/PowerControl/0",
            "MemberId": "0",
            "Name": "System Power Control 1",
            "Oem": {
                "Public": {
                    "PowerMetricsExtended": {
                        "CurrentCPUPowerWatts": 120,
                        "CurrentMemoryPowerWatts": 35,
                        "CurrentNPUPowerWatts": 110,
                        ...
                    }
                }
            },
            ...
        }
    ],
    ...
}
```


### 3.1.2 功能详细设计

### 3.1.3 开发者测试
<!--
增加模块接口：以活动图/流程图等形式明确模块内处理流程，针对模块处理流程中的分支进行覆盖
修改模块接口处理流程：覆盖修改影响流程分支
-->

#### 3.1.3.1 单元测试
<!-- UT，主要是功能单元测试，测试对象是功能单元接口。UT测试设计要从黑盒（功能）角度设计，从输入(I)、处理（B）、预期输出（O）的角度进行用例分析设计，测试覆盖率仅作为反馈，用于分析哪些功能场景没有覆盖到，从而指导测试设计优化并补充测试用例 -->

| 用例编号 | 用例名称 | 前置条件 | 操作步骤 | 预期结果 |
| ---- | ---- | --- | ------ | ---------------- |
| 1 | 多NPU场景 | 多个NPU设备 | 1. 通过redfish客户端发送GET请求至Power接口；2. 等待接口响应 | 接口返回包含CurrentNPUPowerWatts属性，值为所有NPU功耗之和 |
| 2 | 无NPU设备场景 | 系统无NPU设备 | 1. 通过redfish客户端发送GET请求至Power接口；2. 等待接口响应 | 接口返回包含CurrentNPUPowerWatts属性，值为null |
| 3 | NPU设备热插入/热拔出 | NPU设备在位状态变化 | CurrentNPUPowerWatts按预期返回在位NPU的功耗之和，不存在在位NPU设备时返回null | 低 | 正常行为，按规范返回 |

#### 3.1.3.2 集成测试
<!-- IT，主要是组件/模块内的集成测试，测试对象是模块/组件接口。IT测试设计将模块/组件当作黑盒测试，IT测试用例中禁止对组件/模块内部代码打桩，如果确实有少量场景难以构造，可以考虑在测试框架中统一打桩并提供接口供测试用例调用构造场景。
说明：API测试属于IT，其测试对象是微服务接口。
PCST，是指PC上的服务集成测试，测试对象是功能需求。PCST测试设计，要覆盖正常功能、异常功能和交叉功能，采用灰盒 -->
不涉及