-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

if Input == true then
    if ProcessingFlow[43].Destination.LeakPowerPolicy == 0 then
        return 'ManualPowerOff'
    elseif ProcessingFlow[43].Destination.LeakPowerPolicy == 1 then
        return 'AutoPowerOff'
    end
end
-- 不存在资源树路径或者为false时,不显示该LeakStrategy属性
return lua_nil
