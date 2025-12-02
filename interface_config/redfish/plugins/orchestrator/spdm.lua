-- Copyright (c) 2025 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local m = {}

local TRUSTED_COMPONENT_PATH_FMT = "/bmc/kepler/Chassis/(%d+)/TrustedComponents/([_%w]+)"
local TRUSTED_COMPONENT_CERT_PATH_FMT = "/bmc/kepler/Chassis/(%d+)/TrustedComponents/([_%w]+)/Certificates/(%d+)"

function m.get_trusted_components(chassis_id, components)
    local uri_prefix = '/redfish/v1/Chassis/' .. chassis_id .. '/TrustedComponents/'
    local members = {}
    local count = 0

    local component_name

    if components then
        for _, v in pairs(components) do
            _, component_name = string.match(v, TRUSTED_COMPONENT_PATH_FMT)
            count = count + 1
            members[count] = {["@odata.id"] = uri_prefix .. component_name}
        end
    end

    return {count = count, members = members}
end

function m.get_certificates(chassis_id, trusted_component_id, certs)
    local uri_prefix = '/redfish/v1/Chassis/' .. chassis_id .. '/TrustedComponents/' .. trusted_component_id
        .. '/Certificates/'
    local members = {}
    local count = 0

    local slot_id
    if certs then
        for _, v in pairs(certs) do
            _, _, slot_id = string.match(v, TRUSTED_COMPONENT_CERT_PATH_FMT)
            count = count + 1
            members[count] = {["@odata.id"] = uri_prefix .. tostring(slot_id)}
        end
    end

    return {count = count, members = members}
end

return m