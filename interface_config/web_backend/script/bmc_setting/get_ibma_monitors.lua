-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local result = cjson.json_object_new_object()
result.Members = cjson.json_object_new_array()
local sub_monitor_index = 1
for k, v in pairs(Input) do
    if type(v) ~= "userdata" then
        goto continue
    end
    if type(v.TimerActionStatus) == 'userdata' and #v.TimerActionStatus == 0 then
        v.TimerActionStatus = cjson.null
    end
    v['Id'] = k
    result.Members[sub_monitor_index] = v
    sub_monitor_index = sub_monitor_index + 1
    ::continue::
end
result.Count = sub_monitor_index - 1
return result
