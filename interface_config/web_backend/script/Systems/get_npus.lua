-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local arr = Input
table.sort(arr, function(a, b)
    return (10 * (tonumber(string.match(a.Name, 'NPU(%d+)-%d+')) or 0) +
            (tonumber(string.match(a.Name, 'NPU%d+-(%d+)'))) or 0) <
        (10 * (tonumber(string.match(b.Name, 'NPU(%d+)')) or 0) +
            (tonumber(string.match(b.Name, 'NPU%d+-(%d+)')) or 0))
end)
return arr
