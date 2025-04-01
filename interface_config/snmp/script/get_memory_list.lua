-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local memory_list = Input

for i = 1, #memory_list do
    -- memory不在位时，设置其他属性为默认值
    if memory_list[i].Presence == 0 then
        memory_list[i].memoryLogic = 0
        memory_list[i].memoryManufacturer = 0
        memory_list[i].memorySize = 0
        memory_list[i].memoryClockRate = 0
        memory_list[i].memoryStatus = 5         -- 5表示不在位
        memory_list[i].memoryLocation = 0
        memory_list[i].memoryDevicename = 0
        memory_list[i].memorySN = 0
    end
    memory_list[i].Presence = nil
end

return memory_list