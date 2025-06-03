# Changelog
All notable changes to this project will be documented in this file.

## [1.80.104] 2025-05-30
PrivilegeMap基础服务、通用硬件接口配置

## [1.80.103] 2025-06-03
AccountService接口新增Oem属性支持配置框架通信配置

## [1.80.102] 2025-06-02
支持web接口获取所有风扇duty

## [1.80.101] 2025-05-30
新增ActionResponse字段的校验规则

## [1.80.100] 2025-05-30
增加Role资源ResourceExist校验逻辑

## [1.80.99] 2025-05-30
支持Rest/Redfish接口新增删除自定义用户角色

## [1.80.98] 2025-05-29
支持Power资源新增修改电源冗余模式

## [1.80.97] 2025-05-30
PrivilegeMap新增安全、证书相关接口配置

## [1.80.96] 2025-05-29
支持利用AccountPolicy中的Visible属性呈现用户

## [1.80.95] 2025-05-29
刷新硬件身份度量需要同步刷新资产变更基准值

## [1.80.94] 2025-05-28
修复DeviceClass字段没有按照Redfish标准实现问题

## [1.80.93] 2025-05-27
补充PrivilegeMap信息：PowerConverterCollection, PowerConverter, PowerSubsystem

## [1.80.92] 2025-05-26
基础框架补充PrivilegeMap信息

## [1.80.91] 2025-05-26
支持web界面显示硬盘位置

## [1.80.90] 2025-05-23
删除多余URL

## [1.80.89] 2025-05-23
提供privilege权限地图配置

## [1.80.88] 2025-05-22
刷新基准值rest接口增加二次认证

## [1.80.87] 2025-05-22
支持Redfish下Manager资源中Manufacturer属性

## [1.80.86] 2025-05-22
支持Redfish资源NtpService下可以导入NTP组密钥

## [1.80.85] 2025-05-21
支持获取关键处理器身份度量信息和刷新关键处理器身份基准值rest接口

## [1.80.84] 2025-05-21
lastresettime 忽略etag值变化

## [1.80.83] 2025-05-20
redfish System资源ConfigurationModel自定义属性增加字符串长度限制

## [1.80.82] 2025-05-20
修改Redfish下EthernetInterfaces资源Links属性关联的Chassis资源路径

## [1.80.81] 2025-05-20
HttpsCert支持CertificateSigningRequest字段

## [1.80.79] 2025-05-19
PowerConverter Schema文件补充字段定义

## [1.80.78] 2025-05-19
优化正向采集插件

## [1.80.77] 2025-05-19
RAS接口支持配置PrivilegeMap信息

## [1.80.76] 2025-05-17
支持装备测试正向采集特性

## [1.80.75] 2025-05-16
支持Redfish下EthernetInterfaces详细资源

## [1.80.74] 2025-05-16
PowerConverter Schema文件补充字段定义

## [1.80.73] 2025-05-16
CertificateService ActionInfo整改

## [1.80.72] 2025-05-14
Thermal相关资源支持redfish新标准

## [1.80.71] 2025-05-13
新增遥测Schema文件

## [1.80.70] 2025-05-13
遥测ActionInfo URI修改

## [1.80.69] 2025-05-13
修复可观测redfish接口修改Address报错信息缺失

## [1.80.68] 2025-05-10
ProcessorID优先使用新属性ProcessorIDString，兼容通过老属性ProcessorID获取

## [1.80.67] 2025-05-10
修复设置vlan id未生效的问题

## [1.80.66] 2025-05-10
web-rest新增安全启动相关接口

## [1.80.65] 2025-05-10
可观测服务rest接口设置Id为必需字段

## [1.80.64] 2025-05-10
可观测服务redfish接口新增Protocol字段

## [1.80.63] 2025-05-10
修改可观测服务redfish接口与web接口名称

## [1.80.62] 2025-05-09
修复BMC重启过程中NetworkAdapter硬件资源redfish接口@odata.id字段偶现错误问题

## [1.80.61] 2025-05-09
修复生成CSR失败问题

## [1.80.60] 2025-05-09
修复snmp生成CSR失败问题

## [1.80.59] 2025-05-09
支持snmp查询BMC协处理器版本号

## [1.80.58] 2025-05-09
修复WEB生成CSR无提示生成中问题

## [1.80.57] 2025-05-09
mib补充peuboardcpld

## [1.80.56] 2025-05-09
新增遥测测试报文redfish接口ActionInfo

## [1.80.55] 2025-05-09
Chassis支持redfish新标准

## [1.80.54] 2025-05-08
支持收集NPU Device Log

## [1.80.53] 2025-05-08
PrivilegeMap资源新增定制接口相关配置

## [1.80.52] 2025-05-08
修复/redfish/v1/Chassis/:chassisid/PCIeDevices/:id/Functions/:funcid路径大小写敏感问题

## [1.80.51] 2025-05-07
PrivilegeMap资源新增接口服务相关配置

## [1.80.50] 2025-05-07
修改片上内存信息展示

## [1.80.49] 2025-05-07
国密证书redfish查询值修正

## [1.80.48] 2025-05-06
与v2保持一致，redfish事件订阅状态重试次数限定为[3, 10]，重试间隔限定为[60, 600]

## [1.80.47] 2025-05-06
web-rest AdvancedSecurity下新增AllowedLoginInterfaces属性

## [1.80.46] 2025-05-06
修改片上内存信息展示

## [1.80.45] 2025-05-05
支持国密证书管理的北向接口

## [1.80.44] 2025-05-06
修复光模块电流下限阈值为0时显示--问题

## [1.80.43] 2025-05-06
修护v1.json中的URL拼接错误

## [1.80.42] 2025-05-06
回退修复DeviceClass符合redfish规范取值

## [1.80.41] 2025-05-05
CA证书Redfish属性支持兼容性展示策略

## [1.80.40] 2025-04-30
修复DeviceClass符合redfish规范取值

## [1.80.39] 2025-04-30
添加在BIOS阶段，禁止KVM/VNC键盘输入的字段schema说明

## [1.80.38] 2025-04-30
支持遥测属性配置

## [1.80.37] 2025-04-30
支持redfish新标准查询网口SpeedMbps信息

## [1.80.36] 2025-04-30
Rest支持查询tpcm license信息

## [1.80.35] 2025-04-30
支持查询指定PCIEDevices资源信息

## [1.80.34] 2025-04-30
新增网卡PartNumber, SerialNumber属性

## [1.80.33] 2025-04-29
新增所有时间源同步失败告警oid

## [1.80.32] 2025-04-29
修复BMC协处理器获取问题

## [1.80.31] 2025-04-29
支持光模块劣化故障预测功能开关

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