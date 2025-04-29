# Changelog
All notable changes to this project will be documented in this file.
## [1.80.30] 2025-04-29
redfish新增标准资源PrivilegeMap

## [1.80.29] 2025-04-29
支持用户名设置提示优化

## [1.80.28] 2025-04-27
修复命令行ipmcset -t storage -d ctrlconfig -v回显问题

## [1.80.27] 2025-04-27
支持扩展NPU等AI卡的资产清单数据

## [1.80.26] 2025-04-25
支持查询BMC协处理器版本号

## [1.80.25] 2025-04-25
内存介质类型修改

## [1.80.24] 2025-04-25
修复可信资产需求新加的NetworkAdapter资产redfish接口的@odata.id属性为null的问题

## [1.80.23] 2025-04-25
支持BIOS启动阶段禁用KVM、VNC键盘

## [1.80.22] 2025-04-24
Redfish ManagerAccountCollection资源增加LoginAudit属性

## [1.80.21] 2025-04-24
修复MetricReportDefinitions和MetricReport字段显示问题

## [1.80.20] 2025-04-24
支持配置专用网口和NCSI网口的VLAN取值范围的上下限

## [1.80.19] 2025-04-23
支持CLI导出NPU DFX日志

## [1.80.18] 2025-04-23
修复Maxlanes、LanesInUse类型不对问题

## [1.80.17] 2025-04-22
Redfish用户资源新增LoginAudit属性

## [1.80.16] 2025-04-21
反合加固问题修复

## [1.80.15] 2025-04-19
补充LCNService相关schema文件

## [1.80.14] 2025-04-17
修复NTPServers格式不正确的问题

## [1.80.13] 2025-04-16
支持交换web信息显示和日志采集

## [1.80.12] 2025-04-16
【修改描述】新建issue模板

## [1.80.11] 2025-04-15
电源转换器redfish接口缺少额定功率，输入电压

## [1.80.10] 2025-04-15
修复redfish中查询cpu内存hbm部分属性缺失

## [1.80.9] 2025-04-14
修复redfish中Port和NpuId映射不正确的问题

## [1.80.8] 2025-04-14
完善OemIdentifier信息

## [1.80.7] 2025-04-13
修复rackmount DT

## [1.80.6] 2025-04-12
新增NPU与交换版期间链路异常告警的snmp接口

## [1.80.5] 2025-04-11
redfish支持查询设置版本吊销使能与吊销列表需求问题修复

## [1.80.4] 2025-04-11
新增CSR文件损坏后的恢复能力

## [1.80.3] 2025-04-10
支持CLI导出CPU DFX日志

## [1.80.2] 2025-04-10
web支持syslog配置和查询系统串口/BMC串口/故障诊断/板卡芯片日志

## [1.80.1] 2025-04-07
新增redfish接口设置redfish时间订阅的重试间隔和重试次数

## [1.70.175] 2025-04-07
redfish新增生效固件POST接口

## [1.70.174] 2025-03-31
修复web与redfish开启用户IPMI登录接口时跳过重置密码问题

## [1.70.173] 2025-03-30
修复raid卡redfish接口与资料不一致的问题：修改资料

## [1.70.172] 2025-03-30
openUBMC开源