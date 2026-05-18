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
        <td>guoxin</td>
    </tr>
    <tr>
        <td>日期:</td>
        <td>2026-05-13</td>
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
        <td>2026-05-13</td>
        <td>1.0</td>
        <td>创建文档</td>
        <td>guoxin</td>
        <td></td>
    </tr>
</table>

[TOC]

# 1.功能分析

## 1.1 功能背景

为了更好适配Redfish数据模型规范，需要在Processor资源中新增EnvironmentMetrics链接属性和Location属性，并新增Processor EnvironmentMetrics子资源。通过EnvironmentMetrics子资源，用户可以获取CPU、GPU、NPU处理器的功耗、温度、电压等环境监控数据；通过Location属性，用户可以获取NPU和CPU处理器的物理位置信息，其中NPU的LocationType固定为Embedded，CPU的LocationType根据Replaceable属性判断是否可更换（可更换为Socket，不可更换为Embedded），GPU类型不显示Location字段。

## 1.2 功能描述

本次功能实现主要是依据Redfish标准接口规范，在Processor资源新增EnvironmentMetrics链接属性和Location/PartLocation属性（ServiceLabel、LocationOrdinal、LocationType），并新增Processor EnvironmentMetrics子资源，包含PowerWatts、PowerLimitWatts、TemperatureCelsius、Voltage属性。不同处理器类型（CPU/GPU/NPU）的传感器数据来源和有效值范围不同，需要根据处理器类型进行条件判断和无效值过滤。Location/PartLocation属性对NPU和CPU类型处理器返回有效数据，其中NPU的LocationType固定为Embedded，CPU的LocationType根据Replaceable属性判断是否可更换（可更换为Socket，不可更换为Embedded），GPU类型不显示Location字段。EnvironmentMetrics子资源按处理器类型只返回相关属性：CPU返回PowerWatts和TemperatureCelsius，GPU返回PowerWatts和TemperatureCelsius，NPU返回PowerWatts、PowerLimitWatts和Voltage，不相关属性不显示。

## 1.3 功能场景

使用场景：
* 使用角色：系统管理员使用工具：Redfish工具使用技能：具备基本的BMC管理经验

## 1.4 功能列表

支持redfish查询Processor资源的EnvironmentMetrics链接属性和Location属性，以及新增Processor EnvironmentMetrics子资源（查询接口：`https://IP/redfish/v1/Systems/{ComputerSystemId}/Processors/{ProcessorId}`和`https://IP/redfish/v1/Systems/{ComputerSystemId}/Processors/{ProcessorId}/EnvironmentMetrics`）

| 功能编号 | 功能标题 | 功能描述 |
| ------- | ------- | -------- |
| 1 | redfish支持Processor资源的EnvironmentMetrics链接属性 | 在Processor资源返回数据中有EnvironmentMetrics属性，指向`/redfish/v1/Systems/{ComputerSystemId}/Processors/{ProcessorId}/EnvironmentMetrics`，适用于CPU/NPU/GPU所有处理器类型 |
| 2 | redfish支持Processor资源的Location/PartLocation属性 | 在Processor资源返回数据中有Location/PartLocation属性，NPU类型返回`{PartLocation = {ServiceLabel = "NPU " + Id, LocationOrdinal = tonumber(Id), LocationType = "Embedded"}}`，CPU类型返回`{PartLocation = {ServiceLabel = "CPU " + PhysicalId, LocationOrdinal = tonumber(PhysicalId), LocationType = Replaceable and "Socket" or "Embedded"}}`，GPU类型不显示Location字段 |

| 3 | redfish支持Processor EnvironmentMetrics子资源的PowerWatts属性 | 在EnvironmentMetrics子资源返回数据中有PowerWatts属性，CPU←bmc.kepler.Systems.Processor.CPU(PowerWatt)，GPU←bmc.kepler.Systems.Processor.GPU.Power(PowerWatts)，NPU←bmc.kepler.Systems.Processor.NPU(Power)，不相关类型不显示该字段 |
| 4 | redfish支持Processor EnvironmentMetrics子资源的PowerLimitWatts属性 | 在EnvironmentMetrics子资源返回数据中有PowerLimitWatts属性，仅NPU←bmc.kepler.Systems.Processor.NPU(PowerCapWatts)，CPU/GPU不显示该字段 |
| 5 | redfish支持Processor EnvironmentMetrics子资源的TemperatureCelsius属性 | 在EnvironmentMetrics子资源返回数据中有TemperatureCelsius属性，CPU←bmc.kepler.Systems.Processor.CPU(Temperature)，GPU←bmc.kepler.Systems.Processor.GPU(GPUTemp)，NPU不显示该字段 |
| 6 | redfish支持Processor EnvironmentMetrics子资源的Voltage属性 | 在EnvironmentMetrics子资源返回数据中有Voltage属性，仅NPU←bmc.kepler.Systems.Processor.NPU(Volt)，CPU/GPU不显示该字段 |

# 2.功能设计

## 2.1 总体方案分析

本方案旨在依据Redfish标准接口，在Processor资源中新增EnvironmentMetrics链接属性和Location/PartLocation属性，并新增Processor EnvironmentMetrics子资源。EnvironmentMetrics子资源根据处理器类型（CPU/GPU/NPU）从不同的数据源接口获取传感器数据，只返回该类型相关的属性，不相关属性不显示，并对无效值进行过滤处理。Location/PartLocation属性对NPU和CPU类型处理器返回有效数据，其中NPU的LocationType固定为Embedded，CPU的LocationType根据Replaceable属性判断是否可更换（可更换为Socket，不可更换为Embedded），GPU类型不显示Location字段。

### 2.1.1 方案详细设计

#### 2.1.1.1 方案概述

本方案的整体实现围绕Redfish标准展开，在北向接口对应的Processor资源中新增EnvironmentMetrics链接属性和Location/PartLocation属性，并新增Processor EnvironmentMetrics子资源。关键实现点包括：

1. Processor资源新增EnvironmentMetrics链接属性，对所有处理器类型（CPU/NPU/GPU）返回`@odata.id`链接
2. Processor资源新增Location属性，通过GetLocation Statement根据处理器类型和Replaceable属性返回完整Location对象或lua_nil（GPU类型不显示Location字段）
3. 新增EnvironmentMetrics子资源，根据处理器类型从不同数据源获取PowerWatts、PowerLimitWatts、TemperatureCelsius、Voltage属性，不相关类型返回lua_nil省略该字段
4. 对传感器无效值进行过滤，返回`{Reading = null}`（保持Redfish语义），非相关类型返回lua_nil完全省略字段

#### 2.1.1.2 开发视图

从开发角度来看，系统代码结构将在现有rackmount中Redfish服务模块基础上进行扩展。在Processor资源中新增EnvironmentMetrics链接属性和Location属性，并新增Processor EnvironmentMetrics子资源。代码按照Redfish标准规范定义接口的相关信息。

#### 2.1.1.3 运行视图

当外部工具或系统通过Redfish协议发送查询请求至Processor接口时，Redfish服务模块处理该请求，按照Redfish标准格式返回给请求方。查询EnvironmentMetrics子资源时，根据URI中的processorid判断处理器类型，从对应的南向数据源获取传感器数据并过滤无效值后返回。

### 2.1.2 内部依赖分析

依赖bmc.kepler.Systems.Processor.CPU接口提供CPU的PowerWatt、Temperature、PhysicalId数据
依赖bmc.kepler.Systems.Processor.GPU接口提供GPU的GPUTemp数据
依赖bmc.kepler.Systems.Processor.GPU.Power接口提供GPU的PowerWatts数据
依赖bmc.kepler.Systems.Processor.NPU接口提供NPU的Power、PowerCapWatts、Volt数据
依赖bmc.kepler.Systems.Processor接口提供SocketDesignation、Id、Replaceable数据

### 2.1.3 外部依赖分析

不涉及

### 2.1.4 北向接口分析

| 特性 | SNMP | CLI | WEB | KVM_VMM | IPMI(RMCP/RMCP+) | HMM | Redfish |
| ---- | ---- | ---- | --- | ------ | ---------------- | --- | ------- |
| Processor资源新增EnvironmentMetrics和Location属性，新增EnvironmentMetrics子资源 | NA | NA | NA | NA | NA | NA | Processor资源返回包含EnvironmentMetrics和Location属性（GPU类型不显示Location），EnvironmentMetrics子资源按类型只返回相关属性 |

### 2.1.5 兼容性分析

当前功能对现有在网的功能无影响。新增属性和子资源为增量变更，不影响已有接口行为。GPU类型Location字段从返回null改为不显示，EnvironmentMetrics子资源不相关属性从返回null改为不显示，属于行为优化变更。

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
| 1 | 查询Processor数据（包含EnvironmentMetrics链接属性） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至Processor接口；2. 等待接口响应 | 接口返回包含EnvironmentMetrics链接属性，指向`/redfish/v1/Systems/{ComputerSystemId}/Processors/{ProcessorId}/EnvironmentMetrics` |
| 2 | 查询Processor数据（包含Location属性） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至Processor接口；2. 等待接口响应 | 接口返回包含Location/PartLocation属性；NPU类型LocationType为Embedded，CPU类型LocationType根据Replaceable判断，GPU类型不显示Location字段 |
| 3 | 查询EnvironmentMetrics数据（包含@odata.id、@odata.type、Id、Name） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含@odata.id、@odata.type、Id、Name属性 |
| 4 | 查询EnvironmentMetrics数据（包含PowerWatts属性） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含PowerWatts属性，CPU返回PowerWatt值，GPU返回PowerWatts值，NPU返回Power值 |
| 5 | 查询EnvironmentMetrics数据（包含PowerLimitWatts属性） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含PowerLimitWatts属性，仅NPU返回PowerCapWatts值，CPU/GPU不显示该字段 |
| 6 | 查询EnvironmentMetrics数据（包含TemperatureCelsius属性） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含TemperatureCelsius属性，CPU返回Temperature值，GPU返回GPUTemp值，NPU不显示该字段 |
| 7 | 查询EnvironmentMetrics数据（包含Voltage属性） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含Voltage属性，仅NPU返回Volt值，CPU/GPU不显示该字段 |

## 2.2 非功能质量属性设计

### 2.2.1 扩展性分析

不涉及

### 2.2.2 重用性分析

不涉及

### 2.2.3 可测试性分析

使用相关工具发送相关命令，直接验证

### 2.2.4 资料分析

本功能涉及资料修改，需要在Redfish接口文档中新增EnvironmentMetrics链接属性、Location属性和Processor EnvironmentMetrics子资源属性说明。

### 2.2.5 资源使用分析

不涉及

### 2.2.6 可靠性分析

| 编号 | 场景 | 问题描述 | 可靠性影响 | 问题级别 | 建议解决方案/需求 | 讨论结果 | 跟踪人 | 备注 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 服务重启 | Redfish服务重启 | 重启期间接口无法响应请求 | 中 | 服务重启完成后，自动重新注册接口并加载数据 |
| 2 | BMC 场景 | BMC 重启 | 重启期间接口无法响应请求 | 中 | 重启完成后，自动恢复接口服务，并重新初始化数据 |

### 2.2.7 安全性分析

| 安全合规项 | 是否涉及 | 现有的防护措施 |
| --- | --- | --- |
| 访问控制（通道、文件权限、用户权限、查询权限、配置权限、接口权限） | 是 | 采用Redfish标准的访问控制机制，通过用户认证和授权管理，限制对查询接口的访问权限，只有授权用户才能进行查询操作 |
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

本功能在Redfish对应的`/redfish/v1/Systems/{ComputerSystemId}/Processors/{ProcessorId}`方法中新增EnvironmentMetrics链接属性和Location属性，并新增`/redfish/v1/Systems/{ComputerSystemId}/Processors/{ProcessorId}/EnvironmentMetrics`子资源。

### 3.1.2 功能详细设计

#### Processor资源新增属性

查询接口：`https://IP/redfish/v1/Systems/{ComputerSystemId}/Processors/{ProcessorId}`

新增EnvironmentMetrics链接属性和Location属性：

``` json
"EnvironmentMetrics": "${Statements/GetEnvironmentMetrics()}",
"Location": "${Statements/GetLocation()}"
```

GetEnvironmentMetrics Statement：

``` json
"GetEnvironmentMetrics": {
    "Steps": [
        {
            "Type": "Script",
            "Formula": "return {['@odata.id'] = '/redfish/v1/Systems/${Uri/systemid}/Processors/${Uri/processorid}/EnvironmentMetrics'}"
        }
    ]
}
```

GetLocation Statement：

``` json
"GetLocation": {
    "Input": [
        "${Statements/ProcessorType()}",
        "${ProcessingFlow[3]/Destination/Id}",
        "${ProcessingFlow[4]/Destination/PhysicalId}",
        "${ProcessingFlow[3]/Destination/Replaceable}"
    ],
    "Steps": [
        {
            "Type": "Script",
            "Formula": "if Input[1] == 'GPU' then return lua_nil elseif Input[1] == 'NPU' then return {PartLocation = {ServiceLabel = 'NPU ' .. tostring(Input[2]), LocationOrdinal = tonumber(Input[2]), LocationType = 'Embedded'}} elseif Input[1] == 'CPU' then return {PartLocation = {ServiceLabel = 'CPU ' .. tostring(Input[3]), LocationOrdinal = tonumber(Input[3]), LocationType = Input[4] and 'Socket' or 'Embedded'}} else return lua_nil end"
        }
    ]
}
```

Location属性通过GetLocation Statement根据处理器类型和Replaceable属性返回完整Location对象或lua_nil。数据来源是ProcessingFlow[3]通过bmc.kepler.Systems.Processor接口获取的Id和Replaceable属性，以及ProcessingFlow[4]通过bmc.kepler.Systems.Processor.CPU接口获取的PhysicalId属性。NPU类型LocationType固定为Embedded；CPU类型LocationType根据Input[4]（Replaceable）判断，true为Socket，false/nil为Embedded；GPU类型返回lua_nil省略整个Location字段。ProcessingFlow[3]的Destination中需包含Id和Replaceable映射，ProcessingFlow[4]的Destination中需包含PhysicalId映射：

``` json
{
    "Type": "Property",
    "Path": "${Statements/MdbPath()}",
    "Interface": "bmc.kepler.Systems.Processor",
    "Destination": {
        "Name": "Name",
        "Id": "Id",
        "InstructionSet": "InstructionSet",
        "Architecture": "ProcessorArchitecture",
        "Manufacturer": "Manufacturer",
        "Model": "Model",
        "FirmwareVersion": "FirmwareVersion",
        "Position": "Position",
        "PartNumber": "PartNumber",
        "Family": "Family",
        "SN": "SerialNumber",
        "Health": "Health",
        "Replaceable": "Replaceable"
    }
}
```

#### EnvironmentMetrics子资源

查询接口：`https://IP/redfish/v1/Systems/{ComputerSystemId}/Processors/{ProcessorId}/EnvironmentMetrics`

有如下属性：
@odata.context
@odata.id
@odata.type
Id
Name
PowerWatts
PowerLimitWatts
TemperatureCelsius
Voltage

其中PowerWatts、PowerLimitWatts、TemperatureCelsius、Voltage属性根据处理器类型条件返回，不相关类型不显示该字段：CPU返回PowerWatts和TemperatureCelsius，GPU返回PowerWatts和TemperatureCelsius，NPU返回PowerWatts、PowerLimitWatts和Voltage。

``` json
{
    "Resources": [
        {
            "Uri": "/redfish/v1/Systems/:systemid/Processors/:processorid/EnvironmentMetrics",
            "IgnoreEtags": [
                "PowerWatts/Reading",
                "PowerLimitWatts/Reading",
                "TemperatureCelsius/Reading",
                "Voltage/Reading"
            ],
            "Interfaces": [
                {
                    "Type": "GET",
                    "ResourceExist": {
                        "${Statements/IsValidSystemsId()}": true,
                        "${Statements/IsValidProcessorId()}": true
                    },
                    "RspBody": {
                        "@odata.context": "/redfish/v1/$metadata#EnvironmentMetrics.EnvironmentMetrics",
                        "@odata.id": "/redfish/v1/Systems/${Uri/systemid}/Processors/${Uri/processorid}/EnvironmentMetrics",
                        "@odata.type": "#EnvironmentMetrics.v1_5_0.EnvironmentMetrics",
                        "Id": "EnvironmentMetrics",
                        "Name": "Processor Environment Metrics",
                        "PowerWatts": "${Statements/GetPowerWatts()}",
                        "PowerLimitWatts": "${Statements/GetPowerLimitWatts()}",
                        "TemperatureCelsius": "${Statements/GetTemperatureCelsius()}",
                        "Voltage": "${Statements/GetVoltage()}"
                    },
                    "Statements": {
                        "ProcessorType": {
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "local id = string.lower(Uri.processorid) if string.match(id, 'gpu%d+') then return 'GPU' elseif string.match(id, 'npu%d+') then return 'NPU' elseif string.match(id, '%d+') then return 'CPU' end"
                                }
                            ]
                        },
                        "GetSystemId": {
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "return tonumber(Uri.systemid)"
                                }
                            ]
                        },
                        "GetCPUName": {
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "return 'CPU' .. Uri.processorid"
                                }
                            ]
                        },
                        "GetGpuSlotName": {
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "if string.match(Uri.processorid, 'Gpu%d+') then return string.match(Uri.processorid, '%d+') end"
                                }
                            ]
                        },
                        "GetNpuId": {
                            "Input": "${Uri/processorid}",
                            "Steps": [
                                {
                                    "Type": "Plugin",
                                    "Formula": "orchestrator.processors.get_npu_processor_id(Input)"
                                }
                            ]
                        },
                        "GetNpuPath": {
                            "Input": "${Statements/GetNpuId()}",
                            "Steps": [
                                {
                                    "Type": "Plugin",
                                    "Formula": "orchestrator.diagnosticservice.get_npu_path(Input)"
                                }
                            ]
                        },
                        "IsValidSystemsId": {
                            "Steps": [
                                {
                                    "Type": "Plugin",
                                    "Formula": "utils.is_valid_system_id(Uri.systemid)"
                                }
                            ]
                        },
                        "MdbPath": {
                            "Input": "${Statements/GetNpuPath()}",
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "local id = string.lower(Uri.processorid) if string.match(id, 'gpu%d+') then return ProcessingFlow[2].Destination.Path elseif string.match(id, 'npu%d+') then return Input else return ProcessingFlow[1].Destination.Path end"
                                }
                            ]
                        },
                        "IsValidProcessorId": {
                            "Input": "${Statements/MdbPath()}",
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "if not Input or Input == '' then return false else return true end"
                                }
                            ]
                        },
                        "GetPowerWatts": {
                            "Input": "${Statements/ProcessorType()}",
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "if Input == 'CPU' then local v = ProcessingFlow[3].Destination.PowerWatt if v == 0 or v == 16384 then return {Reading = null} end return {Reading = v} elseif Input == 'NPU' then local v = ProcessingFlow[6].Destination.Power if v == 32768 then return {Reading = null} end return {Reading = v} elseif Input == 'GPU' then local v = ProcessingFlow[5].Destination.PowerWatts if v == 32768 or v == 16384 then return {Reading = null} end return {Reading = v} else return lua_nil end"
                                }
                            ]
                        },
                        "GetPowerLimitWatts": {
                            "Input": "${Statements/ProcessorType()}",
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "if Input == 'NPU' then local v = ProcessingFlow[6].Destination.PowerCapWatts if v == 65535 then return {Reading = null} end return {Reading = v} else return lua_nil end"
                                }
                            ]
                        },
                        "GetTemperatureCelsius": {
                            "Input": "${Statements/ProcessorType()}",
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "if Input == 'CPU' then local v = ProcessingFlow[3].Destination.Temperature if v == 16384 or v == 32768 then return {Reading = null} end return {Reading = v} elseif Input == 'GPU' then local v = ProcessingFlow[4].Destination.GPUTemp if v == 32768 or v == 16384 or v < 0 then return {Reading = null} end return {Reading = v} else return lua_nil end"
                                }
                            ]
                        },
                        "GetVoltage": {
                            "Input": "${Statements/ProcessorType()}",
                            "Steps": [
                                {
                                    "Type": "Script",
                                    "Formula": "if Input == 'NPU' then local v = ProcessingFlow[6].Destination.Volt if v == 32768 then return {Reading = null} end return {Reading = v} else return lua_nil end"
                                }
                            ]
                        }
                    },
                    "ProcessingFlow": [
                        {
                            "Type": "Method",
                            "Path": "/bmc/kepler/MdbService",
                            "Interface": "bmc.kepler.Mdb",
                            "Name": "GetPath",
                            "Params": [
                                "bmc.kepler.Systems.Processor",
                                {
                                    "SystemId": "${Statements/GetSystemId()}",
                                    "Name": "${Statements/GetCPUName()}"
                                },
                                true
                            ],
                            "Destination": {
                                "Path": "Path"
                            },
                            "CallIf": "CheckUri"
                        },
                        {
                            "Type": "Method",
                            "Path": "/bmc/kepler/MdbService",
                            "Interface": "bmc.kepler.Mdb",
                            "Name": "GetPath",
                            "Params": [
                                "bmc.kepler.Systems.Processor.GPU",
                                {
                                    "Slot": "${Statements/GetGpuSlotName()}"
                                },
                                false
                            ],
                            "Destination": {
                                "Path": "Path"
                            },
                            "CallIf": "CheckUri"
                        },
                        {
                            "Type": "Property",
                            "Path": "${ProcessingFlow[1]/Destination/Path}",
                            "Interface": "bmc.kepler.Systems.Processor.CPU",
                            "Destination": {
                                "PowerWatt": "PowerWatt",
                                "TemperatureCelsius": "Temperature"
                            }
                        },
                        {
                            "Type": "Property",
                            "Path": "${ProcessingFlow[2]/Destination/Path}",
                            "Interface": "bmc.kepler.Systems.Processor.GPU",
                            "Destination": {
                                "PrimaryGPUTemperatureCelsius": "GPUTemp"
                            }
                        },
                        {
                            "Type": "Property",
                            "Path": "${ProcessingFlow[2]/Destination/Path}",
                            "Interface": "bmc.kepler.Systems.Processor.GPU.Power",
                            "Destination": {
                                "PowerWatts": "PowerWatts"
                            }
                        },
                        {
                            "Type": "Property",
                            "Path": "${Statements/GetNpuPath()}",
                            "Interface": "bmc.kepler.Systems.Processor.NPU",
                            "Destination": {
                                "Power": "Power",
                                "PowerCapWatts": "PowerCapWatts",
                                "Volt": "Volt"
                            }
                        }
                    ]
                }
            ]
        }
    ]
}
```

#### 数据来源说明

| 传感器属性 | 处理器类型 | 数据来源接口 | 数据来源属性 | 无效值处理 |
| ---------- | ---------- | ------------ | ------------ | ---------- |
| PowerWatts | CPU | bmc.kepler.Systems.Processor.CPU | PowerWatt | 值为0或16384时返回{Reading = null} |
| PowerWatts | GPU | bmc.kepler.Systems.Processor.GPU.Power | PowerWatts | 值为32768或16384时返回{Reading = null} |
| PowerWatts | NPU | bmc.kepler.Systems.Processor.NPU | Power | 值为32768时返回{Reading = null} |
| PowerLimitWatts | NPU | bmc.kepler.Systems.Processor.NPU | PowerCapWatts | 值为65535时返回{Reading = null} |
| PowerLimitWatts | CPU/GPU | - | - | 不显示该字段 |
| TemperatureCelsius | CPU | bmc.kepler.Systems.Processor.CPU | Temperature | 值为16384或32768时返回{Reading = null} |
| TemperatureCelsius | GPU | bmc.kepler.Systems.Processor.GPU | GPUTemp | 值为32768或16384或负数时返回{Reading = null} |
| TemperatureCelsius | NPU | - | - | 不显示该字段 |
| Voltage | NPU | bmc.kepler.Systems.Processor.NPU | Volt | 值为32768时返回{Reading = null} |
| Voltage | CPU/GPU | - | - | 不显示该字段 |
| Location | NPU | bmc.kepler.Systems.Processor | Id | 返回{PartLocation = {ServiceLabel = "NPU " + Id, LocationOrdinal = tonumber(Id), LocationType = "Embedded"}} |
| Location | CPU | bmc.kepler.Systems.Processor.CPU + bmc.kepler.Systems.Processor | PhysicalId + Replaceable | 返回{PartLocation = {ServiceLabel = "CPU " + PhysicalId, LocationOrdinal = tonumber(PhysicalId), LocationType = Replaceable and "Socket" or "Embedded"}} |
| Location | GPU | - | - | 不显示Location字段 |

### 3.1.3 开发者测试

#### 3.1.3.1 单元测试

| 用例编号 | 用例名称 | 参与者 | 前置条件 | 操作步骤 | 预期结果 |
| ---- | ---- | ---- | --- | ------ | ---------------- |
| 1 | 查询Processor数据（包含EnvironmentMetrics链接属性） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至Processor接口；2. 等待接口响应 | 接口返回包含EnvironmentMetrics链接属性 |
| 2 | 查询Processor数据（包含Location属性，NPU类型） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，NPU处理器在位 | 1. 通过 Redfish 客户端发送 GET 请求至NPU Processor接口；2. 等待接口响应 | 接口返回Location/PartLocation/ServiceLabel为"NPU "+Id，LocationOrdinal为tonumber(Id)，LocationType为"Embedded" |
| 3 | 查询Processor数据（包含Location属性，CPU类型，Replaceable为true） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，CPU处理器在位，Replaceable为true | 1. 通过 Redfish 客户端发送 GET 请求至CPU Processor接口；2. 等待接口响应 | 接口返回Location/PartLocation/ServiceLabel为"CPU "+PhysicalId，LocationOrdinal为tonumber(PhysicalId)，LocationType为"Socket" |
| 4 | 查询Processor数据（包含Location属性，CPU类型，Replaceable为false） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，CPU处理器在位，Replaceable为false | 1. 通过 Redfish 客户端发送 GET 请求至CPU Processor接口；2. 等待接口响应 | 接口返回Location/PartLocation/ServiceLabel为"CPU "+PhysicalId，LocationOrdinal为tonumber(PhysicalId)，LocationType为"Embedded" |
| 5 | 查询Processor数据（包含Location属性，GPU类型） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，GPU处理器在位 | 1. 通过 Redfish 客户端发送 GET 请求至GPU Processor接口；2. 等待接口响应 | 接口不返回Location字段 |
| 6 | 查询EnvironmentMetrics数据（CPU类型，PowerWatts有效值） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，CPU处理器在位 | 1. 通过 Redfish 客户端发送 GET 请求至CPU EnvironmentMetrics接口；2. 等待接口响应 | PowerWatts/Reading返回PowerWatt有效值，TemperatureCelsius/Reading返回Temperature有效值，不返回PowerLimitWatts和Voltage字段 |
| 7 | 查询EnvironmentMetrics数据（CPU类型，PowerWatts无效值） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，CPU处理器PowerWatt为0或16384 | 1. 通过 Redfish 客户端发送 GET 请求至CPU EnvironmentMetrics接口；2. 等待接口响应 | PowerWatts/Reading返回null |
| 8 | 查询EnvironmentMetrics数据（GPU类型，PowerWatts有效值） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，GPU处理器在位 | 1. 通过 Redfish 客户端发送 GET 请求至GPU EnvironmentMetrics接口；2. 等待接口响应 | PowerWatts/Reading返回PowerWatts有效值，TemperatureCelsius/Reading返回GPUTemp有效值，不返回PowerLimitWatts和Voltage字段 |
| 9 | 查询EnvironmentMetrics数据（GPU类型，TemperatureCelsius无效值） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，GPU处理器GPUTemp为32768或16384或负数 | 1. 通过 Redfish 客户端发送 GET 请求至GPU EnvironmentMetrics接口；2. 等待接口响应 | TemperatureCelsius/Reading返回null |
| 10 | 查询EnvironmentMetrics数据（NPU类型，所有属性有效值） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，NPU处理器在位 | 1. 通过 Redfish 客户端发送 GET 请求至NPU EnvironmentMetrics接口；2. 等待接口响应 | PowerWatts/Reading返回Power值，PowerLimitWatts/Reading返回PowerCapWatts值，Voltage/Reading返回Volt值，不返回TemperatureCelsius字段 |
| 11 | 查询EnvironmentMetrics数据（NPU类型，无效值过滤） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，NPU处理器Power/Volt为32768 | 1. 通过 Redfish 客户端发送 GET 请求至NPU EnvironmentMetrics接口；2. 等待接口响应 | PowerWatts/Reading、Voltage/Reading返回null |
| 12 | 查询EnvironmentMetrics数据（NPU类型，PowerLimitWatts无效值65535过滤） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，NPU处理器PowerCapWatts为65535 | 1. 通过 Redfish 客户端发送 GET 请求至NPU EnvironmentMetrics接口；2. 等待接口响应 | PowerLimitWatts/Reading返回null |

#### 3.1.3.2 集成测试

| 用例编号 | 用例名称 | 参与者 | 前置条件 | 操作步骤 | 预期结果 |
| ---- | ---- | ---- | --- | ------ | ---------------- |
| 1 | 查询Processor数据（包含EnvironmentMetrics链接属性和Location属性） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至Processor接口；2. 等待接口响应 | 接口返回包含EnvironmentMetrics链接属性和Location属性，NPU类型LocationType为Embedded，CPU类型LocationType根据Replaceable判断（可更换为Socket，不可更换为Embedded），GPU类型不显示Location字段 |
| 2 | 查询EnvironmentMetrics子资源（包含所有属性） | 数据中心管理员 / 系统运维人员 / 服务器研发人员 | 系统正常运行，Redfish 服务启动 | 1. 通过 Redfish 客户端发送 GET 请求至EnvironmentMetrics接口；2. 等待接口响应 | 接口返回包含@odata.context、@odata.id、@odata.type、Id、Name属性，以及根据处理器类型返回对应属性：CPU返回PowerWatts和TemperatureCelsius，GPU返回PowerWatts和TemperatureCelsius，NPU返回PowerWatts、PowerLimitWatts和Voltage，不相关属性不显示 |
