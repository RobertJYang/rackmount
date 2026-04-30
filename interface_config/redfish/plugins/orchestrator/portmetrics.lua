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
local m = {}

local function format_data(data)
    if data == 65535 or data == nil then
        return cjson.null
    end
    return tonumber(string.format("%.4f", data))
end

function m.get_port_metris_info(Input)
    local tx_power = {}
    local current = Input
    local all_invalid = true
    for _, value in ipairs(current) do
        if value ~= 65535 and value ~= nil then
            all_invalid = false
            break
        end
    end
    if all_invalid then
        return cjson.null
    end
    for i, value in ipairs(current) do
        tx_power[i] = format_data(value)
    end
    return tx_power
end

return m
