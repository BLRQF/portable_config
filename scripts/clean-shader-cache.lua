-- 配置：最大缓存大小 (单位：MB)
local MAX_SIZE_MB = 500

local utils = require 'mp.utils'

local function clean_cache()
    local cache_dir = mp.command_native({"expand-path", "~~/cache/shaders_cache"})
    local max_size = MAX_SIZE_MB * 1024 * 1024
    
    -- 读取目录
    local files = utils.readdir(cache_dir, "files")
    if not files then return end

    local file_list = {}
    local total_size = 0

    -- 收集文件信息
    for _, file in ipairs(files) do
        local full_path = cache_dir .. "/" .. file
        local info = utils.file_info(full_path)
        if info then
            table.insert(file_list, {path = full_path, mtime = info.mtime, size = info.size})
            total_size = total_size + info.size
        end
    end

    -- 如果没超过大小，直接返回
    if total_size <= max_size then
        mp.msg.info("Shader cache size is OK.")
        return
    end

    mp.msg.info("Cleaning shader cache...")

    -- 按修改时间排序 (从旧到新)
    table.sort(file_list, function(a, b) return a.mtime < b.mtime end)

    -- 删除文件直到低于阈值
    for _, file in ipairs(file_list) do
        if total_size <= max_size then break end
        
        local ok, err = os.remove(file.path)
        if ok then
            total_size = total_size - file.size
            mp.msg.verbose("Deleted: " .. file.path)
        end
    end
end

-- 在 mpv 启动时运行一次
mp.register_event("file-loaded", clean_cache)