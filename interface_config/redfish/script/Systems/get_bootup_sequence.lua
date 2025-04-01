-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local bootorder = ProcessingFlow[1].Destination.BootOrder
local switch_table = {
    HardDiskDrive = 'Hdd',
    DVDROMDrive = 'Cd',
    PXE = 'Pxe',
    Others = 'Others'
}
local res_order = {}
for _, v in ipairs(bootorder) do
    if switch_table[v] ~= nil then
        res_order[#res_order + 1] = switch_table[v]
    end
end
return res_order
