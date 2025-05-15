-- Copyright (c) 2025 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local m = {}

local function get_fans(list)
    local res = {}
    for _, path in pairs(list) do
        local ok, fan_obj = pcall(mdb.get_object, bus, path, 'bmc.kepler.Systems.Fan')
        if not ok then
            goto continue
        end
        res[fan_obj.FanId] = fan_obj

        ::continue::
    end
    return res
end

function m.get_fan_state(fan_info)
    if fan_info.IsTwins then
        if fan_info.RearPresence == 0 and fan_info.FrontPresence == 0 then
            return 2
        elseif fan_info.FrontSpeed == 0 and fan_info.RearSpeed == 0 then
            return 1
        else
            return 0
        end
    else
        if fan_info.RearPresence == 0 then
            return 2
        elseif fan_info.RearSpeed == 0 then
            return 1
        else
            return 0
        end
    end
end

local state = {
    [0] = 'Enabled',
    [1] = 'StandbyOffline',
    [2] = 'Absent'
}

function m.get_state_by_code(state_code)
    if not state[state_code] then
        return cjson.null
    end

    return state[state_code]
end

local health = {
    [0] = 'OK',
    [1] = 'Warning',
    [2] = 'Warning',
    [3] = 'Critical'
}

function m.get_health_by_code(health_code)
    if not health[health_code] then
        return cjson.null
    end

    return health[health_code]
end

local function contains_value(fan_slots, target)
    for _, value in ipairs(fan_slots) do
        if value == target then
            return true
        end
    end
    return false
end

function m.get_fan_status(fan_slots, fan_list)
    local fans = get_fans(fan_list)
    local state_code = 0
    local health = 0

    for _, obj in pairs(fans) do
        if contains_value(fan_slots, obj.slot) then
            local fan_state = m.get_fan_state(obj)
            if fan_state > state_code then
                state_code = fan_state
            end
            if obj.Health and obj.Health > health then
                health = obj.Health
            end
        end
    end

    local state = m.get_state_by_code(state_code)

    local status_obj = cjson.json_object_new_object()
    status_obj["State"] = state
    status_obj["Health"] = state == "Absent" and cjson.null or m.get_health_by_code(health)

    return status_obj
end

return m
