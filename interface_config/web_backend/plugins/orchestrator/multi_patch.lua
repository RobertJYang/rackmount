-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2. 
-- You may obtain a copy of Mulan PSL v2 at: 
--         http://license.coscl.org.cn/MulanPSL2 
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, 
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, 
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE. 
-- See the Mulan PSL v2 for more details. 

local mdb_service = require 'mc.mdb.mdb_service'
local log = require 'mc.logging'
local json = require 'cjson'

local ETH_OBJ_PATH<const> = '/bmc/kepler/Managers/1/EthernetInterfaces'
local ETH_OBJ_INTERFACE<const> = 'bmc.kepler.Managers.EthernetInterfaces' 
local ETH_PORT_INTERFACE<const> = 'bmc.kepler.Managers.EthernetInterfaces.MgmtPort'

local m = {}
local mdb_setting = {
    IsValidId = false,
    GroupId = 0,
    EthernetInterfaces = {
        Path = "",
        Interface = "",
        PortId = "PortId",
        VLANEnable = "VLANEnable"
    },
    Ipv4 = {
        Path = "",
        Interface = ""
    },
    Ipv6 = {
        Path = "",
        Interface = "",
        IpMode = "IpMode",
        IpAddr = "IpAddr",
        DefaultGateway = "DefaultGateway",
        SetIpAddr = "SetIpAddr",
        SetDefaultGateway = "SetDefaultGateway" 
    },
    NetworkConfig = {
        mode = "",
        portId = 0,
        vlanEnable = "",
        vlanId = 0
    }
}

-- 用于web页面和资源树类型的相互转化
local type_switch_table = {
    mdb_to_web = {
        Lom = 'LOM',
        Dedicated = 'Dedicated',
        ExternalPCIe = 'ExternalPCIe',
        Ocp = 'OCP',
        Ocp2 = 'OCP2',
        Aggregation = 'Aggregation',
        FlexIO = 'FlexIO'
    },
    web_to_mdb = {
        LOM = 'Lom',
        Dedicated = 'Dedicated',
        ExternalPCIe = 'ExternalPCIe',
        OCP = 'Ocp',
        OCP2 = 'Ocp2',
        Aggregation = 'Aggregation',
        FlexIO = 'FlexIO'
    }
}

local function get_netinterface_object(mdb, bus, mdb_path, interface_name)
    local ok, netinterface_object = pcall(function()
        return mdb.get_object(bus, mdb_path, interface_name)
    end)
    if not ok then
        return nil
    end
    return netinterface_object
end

local function get_mac_patched_ethgroup_object(mdb, bus, mdb_path, interface_name, mac_id)
    local netinterface_object = get_netinterface_object(mdb, bus, mdb_path, interface_name)
    if netinterface_object ~= nil and netinterface_object.OutType == 2 then
        local net_mac = netinterface_object.Mac
        if net_mac == mac_id then
            return netinterface_object 
        end
    end 
    return nil 
end 

-- 获取和当前mac地址匹配的资源树对象，若没有匹配上就返回nil 
local function get_mac_patched_eth_object(mdb, bus, mdb_path, interface_name, mac_id)
    local netinterface_object = get_netinterface_object(mdb, bus, mdb_path, interface_name)
    
    if netinterface_object ~= nil then
        local net_mac = netinterface_object.Mac
        log:notice("[multi_patch] netmac = %s, macid = %s", net_mac, mac_id)
        if net_mac == mac_id then
            return netinterface_object 
        end
    end
    
    return nil
end

-- 获取和当前port_id匹配的资源树对象，若没有匹配上就返回nil 
local function get_port_id_patched_eth_object(mdb, bus, mdb_path, interface_name, port_id)
    local netinterface_object = get_netinterface_object(mdb, bus, mdb_path, interface_name)
    if netinterface_object ~= nil then
        if port_id == netinterface_object.ActivePortId then
            return netinterface_object
        end
    end
    return nil
end

local function patch_mac_to_ethgroup(mdb, bus, mdb_path, interface_name, mac_id)
    local ok, rsp = pcall(mdb_service.get_sub_paths, bus, mdb_path .. "/EthGroup", 1, {interface_name})
    
    if not ok then
        log:debug('Incorrect parent path or interface, path = %s, interface = %s', mdb_path, interface_name)
        return false
    end
    for _, sub_path in pairs(rsp.SubPaths) do
        log:notice("[multi_patch] patch_mac_to_ethgroup sub_path is %s", sub_path)
        local ethgroup_object = get_mac_patched_ethgroup_object(mdb, bus, sub_path, interface_name, mac_id)
        if ethgroup_object ~= nil then
            if ethgroup_object.OutType == 2 and ethgroup_object.Status then
                mdb_setting.IsValidId = true
                mdb_setting.GroupId = ethgroup_object.GroupId
                mdb_setting.EthernetInterfaces.Path = sub_path
                mdb_setting.EthernetInterfaces.Interface = "bmc.kepler.Managers.EthernetInterfaces.EthGroup"
                mdb_setting.EthernetInterfaces.PortId = "ActivePortId"
                mdb_setting.EthernetInterfaces.VLANEnable = "VLANEnabled"
                mdb_setting.Ipv4.Path = sub_path
                mdb_setting.Ipv4.Interface = "bmc.kepler.Managers.EthernetInterfaces.EthGroup"
                mdb_setting.Ipv6.Path = sub_path 
                mdb_setting.Ipv6.Interface = "bmc.kepler.Managers.EthernetInterfaces.EthGroup"
                mdb_setting.Ipv6.IpMode = "Ipv6Mode" 
                mdb_setting.Ipv6.IpAddr = "Ipv6Addr"
                mdb_setting.Ipv6.DefaultGateway = "Ipv6DefaultGateway"
                mdb_setting.Ipv6.SetIpAddr = "SetIpv6Addr"
                mdb_setting.Ipv6.SetDefaultGateway = "SetIpv6DefaultGateway"
                return true
            end
        end
    end

    mdb_setting.IsValidId = false
    return false
end

local function patch_mac_to_eth(mdb, bus, mdb_path, interface_name, mac_id)
    local netinterface_object = get_mac_patched_eth_object(mdb, bus, mdb_path, interface_name, mac_id)
    if netinterface_object ~= nil and netinterface_object.Status then
        mdb_setting.IsValidId = true
        mdb_setting.GroupId = 0
        mdb_setting.EthernetInterfaces.Path = mdb_path
        mdb_setting.EthernetInterfaces.Interface = "bmc.kepler.Managers.EthernetInterfaces"
        mdb_setting.Ipv4.Path = mdb_path .. "/Ipv4"
        mdb_setting.Ipv4.Interface = "bmc.kepler.Managers.EthernetInterfaces.Ipv4"
        mdb_setting.Ipv6.Path = mdb_path .. "/Ipv6"
        mdb_setting.Ipv6.Interface = "bmc.kepler.Managers.EthernetInterfaces.Ipv6"
        return true
    end
    return false
end 

function m.patch_eth_info(mac_id)
    local mdb_path = "/bmc/kepler/Managers/1/EthernetInterfaces"
    local interface_name = "bmc.kepler.Managers.EthernetInterfaces"
    if mac_id == nil then
        mdb_setting.IsValidId = true
        mdb_setting.GroupId = 0
        mdb_setting.EthernetInterfaces.Path = mdb_path
        mdb_setting.EthernetInterfaces.Interface = "bmc.kepler.Managers.EthernetInterfaces"
        mdb_setting.Ipv4.Path = mdb_path .. "/Ipv4"
        mdb_setting.Ipv4.Interface = "bmc.kepler.Managers.EthernetInterfaces.Ipv4"
        mdb_setting.Ipv6.Path = mdb_path .. "/Ipv6"
        mdb_setting.Ipv6.Interface = "bmc.kepler.Managers.EthernetInterfaces.Ipv6"
        return mdb_setting
    end

    -- 检查是否符合旧情况：符合Interfaces的Mac 
    if patch_mac_to_eth(mdb, bus, mdb_path, interface_name, mac_id) then
        return mdb_setting
    end 
    -- 检查是否符合组信息挂载在EthGroup子目录下的情况
    if patch_mac_to_ethgroup(mdb, bus, mdb_path, "bmc.kepler.Managers.EthernetInterfaces.EthGroup", mac_id) then
        return mdb_setting
    end
    mdb_setting.IsValidId = false
    return mdb_setting 
end

local function get_portid_by_type(port_id, port)
    local port_obj = mdb.get_sub_objects(bus, ETH_OBJ_PATH, ETH_PORT_INTERFACE)
    local type = port.Type
    local device_port_id = port.PortNumber
    if type ~= nil then
        local type_valid = false
        for _, obj in pairs(port_obj) do
            if type_switch_table.web_to_mdb[type] == obj.Type then
                type_valid = true
                break
            end
        end
        if not type_valid then
            error(custom_messages.InvalidValue(type, "Type"))
        end
    end

    if not type or not device_port_id then
        return port_id
    end
    for _, obj in pairs(port_obj) do
        if device_port_id == obj.DevicePortId and type_switch_table.web_to_mdb[type] == obj.Type then
            port_id = obj.Id
            return port_id
        end
    end
    error(custom_messages.PortNotExist(type, device_port_id))
end
    
local function set_network_config(port, mode, net_mode, port_id)
    if mode then
        net_mode = tostring(mode)
    end
    if port then
        port_id = get_portid_by_type(port_id, port)
    end
    return {net_mode, port_id} 
end

local function handler_egroup_network_port(obj, network_port, mode, mdb_setting_array)
    local eth_group_mdb_setting = mdb_setting
    local ok, rsp = pcall(mdb_service.get_sub_paths, bus, ETH_OBJ_PATH .. "/EthGroup", 1, {ETH_PORT_INTERFACE})
    
    if not ok then
        log:error('Invalid path, err(%s)', rsp)
    return false
    end
    for _, sub_path in pairs(rsp.SubPaths) do
        local ethgroup_object = get_port_id_patched_eth_object(mdb, bus, sub_path,
        "bmc.kepler.Managers.EthernetInterfaces.EthGroup", obj.id)
        if ethgroup_object ~= nil then
            eth_group_mdb_setting.EthernetInterfaces.Path = sub_path
            eth_group_mdb_setting.EthernetInterfaces.Interface = ETH_PORT_INTERFACE
            local network_config = set_network_config(network_port, mode, ethgroup_object.NetMode,
            ethgroup_object.ActivePortId)
            eth_group_mdb_setting.NetworkConfig.mode = network_config[1]
            eth_group_mdb_setting.NetworkConfig.port_id = network_config[2]
            eth_group_mdb_setting.NetworkConfig.vlan_enable = ethgroup_object.VLANEnabled
            eth_group_mdb_setting.NetworkConfig.vlan_id = ethgroup_object.VLANId
            table.insert(mdb_setting_array, eth_group_mdb_setting)
        end
    end    
end 

local function handler_network_ports(obj, net_interface_object, mode, network_port, mdb_setting_array)
    if obj.id == net_interface_object.PortId then
        local eth_interface_mdb_setting = mdb_setting
        eth_interface_mdb_setting.EthernetInterfaces.Path = ETH_OBJ_PATH
        eth_interface_mdb_setting.EthernetInterfaces.Interface = ETH_PORT_INTERFACE
        local network_config = set_network_config(network_port, mode, net_interface_object.NetMode,
        net_interface_object.PortId)
        eth_interface_mdb_setting.NetworkConfig.mode = network_config[1]
        eth_interface_mdb_setting.port_id = network_config[2]
        eth_interface_mdb_setting.vlan_enable = net_interface_object.VLANEnable
        eth_interface_mdb_setting.vlan_id = net_interface_object.VLANId
        table.insert(mdb_setting_array, eth_interface_mdb_setting)
    else
        handler_egroup_network_port(obj, network_port, mode, mdb_setting_array)
    end    
end 

-- 此方法只修改多网口组端口数据 
function m.patch_network_ports(network_ports, mode)
    local port_obj = mdb.get_sub_objects(bus, ETH_OBJ_PATH, ETH_PORT_INTERFACE)
    local net_interface_object = get_netinterface_object(mdb, bus, ETH_OBJ_PATH, ETH_PORT_INTERFACE)
    local mdb_setting_array = {}
    for _, network_port in pairs(network_ports) do
        local type = network_port.Type
        local device_port_id = network_port.PortNumber
        for _, obj in pairs(port_obj) do
            if device_port_id == obj.DevicePortId and tostring(type) == obj.Type then
                handler_network_ports(obj, net_interface_object, mode, network_port, mdb_setting_array)
            end
        end
    end
    
    return mdb_setting_array
end

return m   