-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

if ReqBody.VmmControlType == 'Connect' and ReqBody.Image == nil then
    local err = base_messages.PropertyMissing('Image')
    err.RelatedProperties = {'#/Image'}
    error(err)
end

if ReqBody.VmmControlType == 'Disconnect' and ReqBody.Image ~= nil then
    local err = base_messages.PropertyUnknown('Image')
    err.RelatedProperties = {'#/Image'}
    error(err)
end

return true