-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local byte_array = ProcessingFlow[1].Destination.remoteOEMInfo or {}
if #byte_array == 0 then
    return ''
end
local result = ''
local last_index = #byte_array < byte_array[1] + 1 and #byte_array or byte_array[1] + 1
for i = 2, last_index do
    result = result .. string.char(byte_array[i])
end
return result
