-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at:
--         http://license.coscl.org.cn/MulanPSL2
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local status_map = {
    'UnconfiguredGood', 'UnconfiguredBad', 'HotSpareDrive', 'Offline', 'Failed', 'Rebuilding',
    'Online', 'GettingCopied', 'JBOD', 'UnconfiguredShielded', 'HotSpareShielded',
    'ConfiguredShielded', 'Foreign', 'Active', 'Standby', 'Sleep', 'DSTInProgress',
    'SMARTOfflineDataCollection', 'SCTCommand', 'Online', 'Raw', 'Ready', 'NotSupported',
    'PredictiveFailure', 'Diagnosing', 'Incompatible', 'EraseInProgress'
}

local status = ProcessingFlow[2].Destination.FirmwareStatus

return status_map[status + 1] or cjson.null
