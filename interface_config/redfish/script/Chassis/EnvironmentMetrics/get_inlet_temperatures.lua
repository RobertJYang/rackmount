-- Copyright (c) 2026 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local res = cjson.json_object_new_object()

res.Reading = math.floor(ProcessingFlow[3].Destination.ReadingDisplay * 100) /100
res.DataSourceUri = '/redfish/v1/Chassis/' .. Uri.chassisid .. '/Sensors/' ..
    string.format(string.gsub(ProcessingFlow[4].Destination.SensorName, " ", "") ..
    '.' .. ProcessingFlow[4].Destination.SensorNumber)

return res
