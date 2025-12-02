-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local sessions = Input
local count = 0
if sessions == nil or sessions == null then
    return 0
end
for _, session in pairs(sessions) do
    -- 当前kvm的sessiontype在资源树上为kvm(shared)或kvm(private),managers下面的默认为主机1的信息
    if session.SessionType ~= null and string.sub(session.SessionType, 1, 3) == 'KVM' and (session.SystemId == 1 or session.SystemId == null) then
        count = count + 1
    end
end
return count