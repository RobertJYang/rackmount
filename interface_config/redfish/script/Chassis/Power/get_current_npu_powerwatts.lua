-- Copyright (c) 2026 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.
--
-- Description: 获取NPU总功耗

local res = 0
local npucard_powerwatts = ProcessingFlow[7].Destination.PowerWatts
local npuboard_powerwatts = ProcessingFlow[9].Destination.PowerWatts
if npucard_powerwatts then
    for _, v in pairs(npucard_powerwatts) do
        if v > 0 and v < 16384 then
            res = res + (v / 10)
        end
    end
end
if npuboard_powerwatts then
    for _, v in pairs(npuboard_powerwatts) do
        if v ~= 0 and v ~= 65535 then
            res = res + v
        end
    end
end

return res ~= 0 and res or null