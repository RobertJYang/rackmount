-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local version = ProcessingFlow[1].Destination.RegistryVersion
local a, b, c = string.match(version, 'V(%d).(%d)(%d)')
if a ~= nil and b ~= nil and c ~= nil then
    return string.format('/redfish/v1/Registries/BiosAttributeRegistry.v%s_%s_%s', a, b, c)
else
    return nil
end
