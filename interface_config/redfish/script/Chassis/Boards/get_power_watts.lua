-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local board_type = ProcessingFlow[2].Destination.BoardType
local valid_type = {CpuBoard = true, NpuBoard = true}

-- 支持NPU卡获取功耗
if board_type == "PCIeCard" then
    local board_position = ProcessingFlow[13].Destination.ObjectIdentifier[4]
    local npucard_identifiers = ProcessingFlow[21].Destination.ObjectIdentifier
    local npucard_powerwatts = ProcessingFlow[22].Destination.PowerWatts

    if not npucard_identifiers or not npucard_powerwatts then
        return null
    end
    for i = 1, #npucard_identifiers do
        if npucard_identifiers[i][4] == board_position then
            if npucard_powerwatts[i] == 0 or npucard_powerwatts[i] >= 16384 then
                return null
            end
            return npucard_powerwatts[i] / 10
        end
    end
end

if not valid_type[board_type] then
    return null
end

local power_watts = ProcessingFlow[2].Destination.PowerWatts
if board_type == 'NpuBoard' then
    power_watts = ProcessingFlow[14].Destination.PowerWatts
end

-- 当两个npu功率都无法获取时，NpuBoard的功率为65535
if power_watts == 0 or power_watts == 65535 then
    return null
end

return power_watts