-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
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
        local pos = mdb.get_object(bus, path, 'bmc.kepler.Object.Properties').ObjectIdentifier[4]
        if pos == port_position then
            local component_obj = mdb.get_object(bus, path, 'bmc.kepler.Systems.Component')
            if component_obj.Type == COMPONENT_TYPE_PORT and component_obj.Name == target_name then
                return get_port_component_health(component_obj.Health)
            end
        end
    end
    return cjson.null
end

return m
