-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local enable = ReqBody.Oem["{{OemIdentifier}}"].BootEnable
local priority = ReqBody.Oem["{{OemIdentifier}}"].BootPriority
local priority_code = {
    ['None'] = 0,
    ['Primary'] = 1,
    ['Secondary'] = 2,
    ['All'] = 3
}

if enable == true then
    return 1
else
    return priority_code[priority]
end
