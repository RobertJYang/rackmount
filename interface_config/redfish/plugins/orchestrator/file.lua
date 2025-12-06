-- Copyright (c) 2024 Huawei Technologies Co., Ltd.
-- openUBMC is licensed under Mulan PSL v2.
-- You can use this software according to the terms and conditions of the Mulan PSL v2.
-- You may obtain a copy of Mulan PSL v2 at: http://license.coscl.org.cn/MulanPSL2
--
-- THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
-- EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
-- MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
-- See the Mulan PSL v2 for more details.
local utils_file = require 'utils.file'
local log = require 'mc.logging'
local cjson = require 'cjson'
local context = require 'mc.context'
local mc_utils = require 'mc.utils'

local FILE_EXIST_MODE = 0
local RACKMOUNT_TMP_PATH = '/dev/shm/rackmount/'
local SECBOX_USER_UID = 104
local SECBOX_USER_GID = 104

local m = {}

local function get_file_content(path)
    local ok
    local ctx = context.get_context()
    local capability_obj = mdb.get_object(bus, '/bmc/kepler/Managers/1/Security/File', 'bmc.kepler.Managers.Security.File')

    if not capability_obj then
        log:error('get capability obj failed')
        return
    end

    local path_exist = capability_obj:Access(ctx, path, FILE_EXIST_MODE)
    if not path_exist or not path_exist.Result then
        log:error('access file failed or file not exist')
        return
    end

    local tmp_path_exist = capability_obj:Access(ctx, RACKMOUNT_TMP_PATH, FILE_EXIST_MODE)
    if not tmp_path_exist or not tmp_path_exist.Result then
        mc_utils.mkdir(RACKMOUNT_TMP_PATH, mc_utils.S_IRWXU | mc_utils.S_IRGRP | mc_utils.S_IXGRP)
    end

    local file_name = string.match(path, ".*/([^/]+)")
    if not file_name then
        log:error('get file name failed')
        return
    end

    local tmp_path = RACKMOUNT_TMP_PATH .. file_name
    ok = pcall(function ()
        -- 注意这里要给沙箱权限，不然打不开文件
        capability_obj:Copy(ctx, path, tmp_path, SECBOX_USER_UID, SECBOX_USER_GID)
    end)
    if not ok then
        log:error('copy file to tmp path failed')
        return
    end

    local file = utils_file.open_s(tmp_path, 'r')
    if not file then
        log:error('Open file failed')
        mc_utils.remove_file(tmp_path)
        return
    end
    local data = file:read('*a')
    file:close()
    mc_utils.remove_file(tmp_path)

    return data
end

function m.get_file_json(path)
    local content = get_file_content(path)
    if not content then
        error(base_messages.InternalError())
    end
    return cjson.json_object_ordered_decode(content)
end

function m.get_message_json(path)
    local src = m.get_file_json(path)
    local obj = cjson.json_object_new_object()
    for k, v in pairs(src.Messages or {}) do
        local one = cjson.json_object_new_object()
        one.Description = v.Description
        one.Message = v.Message
        one.Severity = v.Severity
        one.NumberOfArgs = v.NumberOfArgs
        one.ParamTypes = v.ParamTypes
        one.Resolution = v.Resolution
        obj[k] = one
    end
    return obj
end

return m