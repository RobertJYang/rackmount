-- Copyright (c) 2026 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

if Input == 'CPU' then 
    local systemid = Uri.systemid
    local processorid = Uri.processorid
    local base = "/redfish/v1/Systems/" .. systemid .. "/Processors/" .. processorid .. "/ProcessorMetrics"

    return {
        ["#ProcessorMetrics.ClearCurrentPeriod"] = {
            target = base .. "/Actions/ProcessorMetrics.ClearCurrentPeriod",
            ["@Redfish.ActionInfo"] = base .. "/ClearCurrentPeriodActionInfo"
        }
    }
else
    return lua_nil
end
