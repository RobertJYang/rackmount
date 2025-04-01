-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local log = {}
for i, items in ipairs(Input) do
    item = items['Params']
    log[i] = {
        ID = item[1]['Value'],
        Time = item[2]['Value'],
        Interface = item[3]['Value'],
        UserName = item[4]['Value'],
        IPAddress = item[5]['Value'],
        Host = item[6]['Value'],
        Content = item[7]['Value']
    }
end
return log
