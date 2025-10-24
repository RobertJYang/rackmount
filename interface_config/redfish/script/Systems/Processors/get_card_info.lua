-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local id = string.lower(Uri.processorid)
local slot, info = string.match(id, 'npu(%d)-(%d)')
if slot and info then
    return '/Expand/NpuCardNpu/redfish/v1/Systems/' .. Uri.systemid .. '/Processors/' .. Uri.processorid
elseif string.match(id, 'gpu%d+') then
    return '/Expand/Gpu/redfish/v1/Systems/' .. Uri.systemid .. '/Processors/' .. Uri.processorid
elseif string.match(id, 'npu%d+') then
    return '/Expand/Npu/redfish/v1/Systems/' .. Uri.systemid .. '/Processors/' .. Uri.processorid
else
    return '/Expand/Cpu/redfish/v1/Systems/' .. Uri.systemid .. '/Processors/' .. Uri.processorid
end