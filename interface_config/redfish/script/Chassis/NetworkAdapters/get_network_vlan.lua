-- Copyright (c) 2025 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local ret_array = ProcessingFlow[4].Destination.Members

if #ret_array ~= 1 then
    return lua_nil
end

local ret_vlan={}
ret_vlan.VlanId = tonumber(ProcessingFlow[5].Destination.VLANId)
ret_vlan.VlanEnabled = ProcessingFlow[5].Destination.VLANEnabled
ret_vlan.VLANPriority = ProcessingFlow[5].Destination.VLANPriority

return ret_vlan