-- Copyright (c) 2026 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.

local cjson = require 'cjson'
local log = require 'mc.logging'
local m = {}

function m.get_simple_portproperties(system_id, paths)
    local ok, npu_objs, npu_port_objs, key_str
    local processor_map = {}
    -- NPU 路径 "/bmc/kepler/Systems/1/Processors/NPU/:ID"
    ok, npu_objs = pcall(mdb.get_sub_objects, bus, "/bmc/kepler/Systems/" .. system_id .. "/Processors/NPU/",
        'bmc.kepler.Systems.Processor')
    if ok then
        for _, npu_obj in pairs(npu_objs) do
            -- NPUPort 路径 "/bmc/kepler/Systems/1/Processors/NPU/:ID/Ports/:ID"
            ok, npu_port_objs = pcall(mdb.get_sub_objects, bus, npu_obj.path, 'bmc.kepler.Systems.Processor.Port', 2)
            if ok then
                for _, npu_port_obj in pairs(npu_port_objs) do
                    key_str = string.format("%s%s", npu_obj.Name, npu_port_obj.Id)
                    processor_map[key_str] = { npu_obj.Name, npu_port_obj.PortId, npu_port_obj.IODieId }
                end
            end
        end
    end

    local port_properties = cjson.json_object_new_array()
    for _, path in pairs(paths) do
        local basic_attribute_info = cjson.json_object_new_object()
        local ok, obj = pcall(mdb.get_object, bus, path, 'bmc.kepler.Systems.NetworkPort')
        if ok and obj then
            basic_attribute_info.PortId = obj.PortID + 1
            basic_attribute_info.LinkStatus = obj.LinkStatus
            basic_attribute_info.CableConnection = cjson.null
            basic_attribute_info.RelatedProcessorPorts = m.get_port_related_processor_port(path, processor_map)
        end
        port_properties[#port_properties + 1] = basic_attribute_info
    end
    return port_properties
end

function m.get_port_related_processor_port(port_path, processor_map)
    local related_key_str, transceiver_Lane
    local related_processor_ports = cjson.json_object_new_array()
    local ok, obj = pcall(mdb.get_object, bus, port_path, "bmc.kepler.Systems.NetworkPort.RelatedItems")
    if ok and obj then
        for _, processor_port in pairs(obj.ProcessorPorts) do
            related_key_str = string.format("%s%s", processor_port[1], processor_port[2])
            if processor_map[related_key_str] then
                transceiver_Lane = cjson.json_object_new_object()
                transceiver_Lane.ProcessorSilkText = processor_map[related_key_str][1]
                transceiver_Lane.PortId = processor_map[related_key_str][2]
                transceiver_Lane.IODieId = processor_map[related_key_str][3]
                related_processor_ports[#related_processor_ports + 1] = transceiver_Lane
            end
        end
    end
    return related_processor_ports
end

local TRANSCEIVER_URL_PATTERN <const> = "/UI/Rest/System/Boards/UBInterfaceCard/%s/Transceivers/%s"
function m.get_transceiver_urls(presence, id, network_adapter)
    local result = cjson.json_object_new_array()
    for k, v in pairs(presence or {}) do
        if v == 1 then
            result[#result + 1] = string.format(TRANSCEIVER_URL_PATTERN, network_adapter, id[k])
        end
    end
    table.sort(result, function(url_1, url_2)
        if string.match(url_1, '/([^/]+)$') and string.match(url_2, '/([^/]+)$') then
            local a = string.match(url_1, '/([^/]+)$')
            local b = string.match(url_2, '/([^/]+)$')
            return tonumber(a) < tonumber(b)
        end
        return url_1 < url_2
    end)
    return result
end

function m.get_portid(paths, portnum)
    for _, path in pairs(paths) do
        local ok, obj = pcall(mdb.get_object, bus, path, 'bmc.kepler.Systems.NetworkPort')
        if ok and obj and obj.PortID == portnum - 1 then
            obj = mdb.get_object(bus, path, 'bmc.kepler.Object.Properties')
            return obj.ObjectName
        end
    end
end

function m.get_transceivers_path(paths, id)
    for _, path in pairs(paths) do
        local ok, obj = pcall(mdb.get_object, bus, path, 'bmc.kepler.Systems.OpticalModule')
        if ok and obj and obj.Id == tonumber(id) and obj.Presence == 1 then
            return path
        end
    end
    return ''
end

function m.get_port_mappings(port_paths, trans_paths)
    local ok, obj
    local port_mappings = cjson.json_object_new_array()
    local trans_map = {}
    for _, path in pairs(trans_paths) do
        ok, obj = pcall(mdb.get_object, bus, path, 'bmc.kepler.Systems.OpticalModule')
        trans_map[obj.SilkText] = obj.Id
    end
    for _, path in pairs(port_paths) do
        local port_map = cjson.json_object_new_object()
        ok, obj = pcall(mdb.get_object, bus, path, 'bmc.kepler.Systems.NetworkPort')
        if ok and obj and obj.PortID then
            port_map.PortId = obj.PortID
        else
            goto continue
        end
        ok, obj = pcall(mdb.get_object, bus, path, 'bmc.kepler.Systems.NetworkPort.RelatedItems')
        if ok and obj and obj.TransceiverLanes then
            local lane_map = cjson.json_object_new_array()
            for i, lane in pairs(obj.TransceiverLanes) do
                local transceiver_lane = cjson.json_object_new_object()
                transceiver_lane.PortLaneId = i
                local transceiver = cjson.json_object_new_object()
                transceiver.SilkText = lane[1]
                local id = tonumber(trans_map[lane[1]])
                transceiver.Id = id
                -- 默认值255 代表 不支持，传参null
                transceiver.LaneId = lane[2] ~= 255 and lane[2] or nil
                transceiver_lane.Transceiver = transceiver
                lane_map[#lane_map + 1] = transceiver_lane
            end
            port_map.LaneMap = lane_map
        else
            goto continue
        end
        port_mappings[#port_mappings + 1] = port_map
        ::continue::
    end
    return port_mappings
end

return m
