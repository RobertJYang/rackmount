-- Copyright (c) 2025 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local os_link_status = Input[1]
local link_status = Input[2]
local model = Input[3]

if model == 'NPU' then
    return link_status == 'LinkUp' and 'LinkUp' or null
end

if os_link_status and #os_link_status ~= 0 then
    return os_link_status
else
    if link_status == 'Disconnected' then
        return "NoLink"
    else
        return null
    end
end