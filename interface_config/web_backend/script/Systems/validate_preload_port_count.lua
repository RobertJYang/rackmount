-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

-- 校验当前网卡是否具备PortConfig接口
if ProcessingFlow[3].Destination == nil or ProcessingFlow[3].Destination.Path == '' then
    error(custom_messages.PropertyModificationNotSupported('PreloadPortCount'))
end

-- 校验设置值是否在AllowableValues范围内
local allowable = ProcessingFlow[4].Destination.PreloadPortCountAllowableValues
if allowable then
    local found = false
    for _, v in ipairs(allowable) do
        if v == Input then
            found = true
            break
        end
    end
    if not found then
        error(base_messages.PropertyValueNotInList(Input, 'PreloadPortCount'))
    end
end

return true
