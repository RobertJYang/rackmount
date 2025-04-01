-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

for k, v in pairs(ReqBody.HttpHeaders) do
    if type(k) ~= 'string' then
        error(base_messages.PropertyValueTypeError('******', PropertyName))
    end

    if type(v) ~= 'string' then
        error(base_messages.PropertyValueTypeError('******', PropertyName .. '/' .. k))
    end
end
return true