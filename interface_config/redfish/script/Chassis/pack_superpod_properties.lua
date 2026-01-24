-- Copyright (c) 2026 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local properties_list = {}

if Input[1] and Input[1] ~= null then
    properties_list[#properties_list + 1] = {"TopologyType", Input[1]} 
end
if Input[2] and Input[2] ~= null then
    properties_list[#properties_list + 1] = {"IsUBFabricMode", Input[2]} 
end
if Input[3] and Input[3] ~= null then
    properties_list[#properties_list + 1] = {"IsUBControlNode", Input[3]} 
end

return properties_list