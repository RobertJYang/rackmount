-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

if ProcessingFlow[2].Destination.FunctionClass ~= 3 then
    return lua_nil
end

local board_part_number = ProcessingFlow[17].Destination.BoardPartNumber

if board_part_number == nil or board_part_number == '' then
    return lua_nil
end

local seg1, seg2, seg3, seg4 = board_part_number:match("^(%S+)-(%S+)-(%S+)-(%S+)$")
if seg1 == nil then
    return lua_nil
end

return seg3
