-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

if ProcessingFlow[7].Destination.AddressOrigin ~= 'Static' then
    return {}
end
return {{Address = ProcessingFlow[7].Destination.Address ~= '' and
    ProcessingFlow[7].Destination.Address or
    cjson.null, PrefixLength = ProcessingFlow[7].Destination.PrefixLength ~= 0 and
    ProcessingFlow[7].Destination.PrefixLength or cjson.null}}