-- Copyright (c) 2026 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.
local cjson = require 'cjson'
local mdb_service = require 'mc.mdb.mdb_service'
local m = {}

local COMPONENT_TYPE_PORT<const> = 41
local PCIECARD_INTERFACE<const> = 'bmc.kepler.Systems.PCIeDevices.PCIeCard'
local OBJECT_INTERFACE<const> = 'bmc.kepler.Object.Properties'

local function get_port_component_health(health_code)
    local health = {
        [0] = 'OK',
        [1] = 'Warning',
        [2] = 'Warning',
        [3] = 'Critical'
    }

    if health[health_code] == nil then
        return cjson.null
    end

    return health[health_code]
end

function m.get_port_components(port_id, port_position)
    local component_paths = mdb_service.get_sub_paths(bus, '/bmc/kepler/Systems/1/Components', 1,
        { 'bmc.kepler.Systems.Component' }).SubPaths
    local target_name = "Port" .. (port_id + 1)
    for _, path in pairs(component_paths) do
        local pos = mdb.get_object(bus, path, OBJECT_INTERFACE).ObjectIdentifier[4]
        if pos == port_position then
            local component_obj = mdb.get_object(bus, path, 'bmc.kepler.Systems.Component')
            if component_obj.Type == COMPONENT_TYPE_PORT and component_obj.Name == target_name then
                return get_port_component_health(component_obj.Health)
            end
        end
    end
    return cjson.null
end

function m.get_pciefunction(chassisid, pcie_cards, pcie_position)
    local uri_prefix = '/redfish/v1/Chassis/' .. chassisid .. '/PCIeDevices/'
    if not pcie_cards then
        return cjson.null
    end
    for _, v in ipairs(pcie_cards) do
        local ok, pos = pcall(mdb.get_object, bus, v, OBJECT_INTERFACE)
        if not ok then
            -- 对于有多个资源树路径的卡需要跳过查询失败的路径
            log:debug('node id(%s) is invalid, err(%s)', v, pos)
        elseif pos and pos.ObjectIdentifier
                and pos.ObjectIdentifier[4] == pcie_position then
            local ok2, obj = pcall(mdb.get_object, bus, v, PCIECARD_INTERFACE)
            if not ok2 then
                log:debug('get pcie card(%s) failed, err(%s)', v, obj)
            elseif obj and obj.NodeID then
                return {['@odata.id'] = uri_prefix .. obj.NodeID .. '/PCIeFunctions/1'}
            end
        end
    end
    return cjson.null
end

return m
