-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local p1 = string.find(Uri.nicid, 'Port')
local type = string.sub(Uri.nicid, 1, p1 - 1)
if string.lower(type) == 'dedicated' then
    if ProcessingFlow[9].Destination.VLANEnable == false then
        return 0
    end
    return ProcessingFlow[9].Destination.VLANId
else
    if ProcessingFlow[5].Destination.VLANEnable == false then
        return 0
    end
    return ProcessingFlow[5].Destination.VLANId
end