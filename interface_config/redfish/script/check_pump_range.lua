-- Copyright (c) 2025 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local range = ProcessingFlow[6].Destination.LevelPercentRange
if range == nil or not next(range) then
    error(custom_messages.PropertyValueNotEmpty('LevelPercentRange'))
end

if Input == nil then
    return true
end

for i, info in ipairs(Input) do
    if info.ExpectedSpeedPercent < range[1] or info.ExpectedSpeedPercent > range[2] then
        error(custom_messages.ValueOutOfRange('ExpectedSpeedPercent'))
    end
end

return true