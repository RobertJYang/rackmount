-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local mode = ProcessingFlow[6].Destination.AddressOrigin
if mode ~= 'Static' then
    return {
        {}, {
            Address = ProcessingFlow[6].Destination.BackupAddress ~= '' and
                ProcessingFlow[6].Destination.BackupAddress or cjson.null,
            SubnetMask = ProcessingFlow[6].Destination.BackupSubnetMask ~= '' and
                ProcessingFlow[6].Destination.BackupSubnetMask or cjson.null
        }
    }
end

local ipv4_static_address = {
    {
        Address = ProcessingFlow[6].Destination.Address ~= '' and ProcessingFlow[6].Destination.Address or cjson.null,
        SubnetMask = ProcessingFlow[6].Destination.SubnetMask ~= '' and ProcessingFlow[6].Destination.SubnetMask or
            cjson.null,
        Gateway = ProcessingFlow[6].Destination.Gateway ~= '' and ProcessingFlow[6].Destination.Gateway or cjson.null
    }, {
        Address = ProcessingFlow[6].Destination.BackupAddress ~= '' and ProcessingFlow[6].Destination.BackupAddress or
            cjson.null,
        SubnetMask = ProcessingFlow[6].Destination.BackupSubnetMask ~= '' and
            ProcessingFlow[6].Destination.BackupSubnetMask or cjson.null
    }
}

return ipv4_static_address
