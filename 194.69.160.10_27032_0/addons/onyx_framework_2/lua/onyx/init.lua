-- oink.industries
-- lua source: addons/onyx_framework_2/lua/onyx/init.lua
-- by p1ng :D

local Run = hook.Run
local IncludeFolder = onyx.IncludeFolder

Run('PreOnyxLoad')

-- non recursive
IncludeFolder('onyx/framework/')
IncludeFolder('onyx/ui/')

-- init modules
do
    local Find = file.Find
    local path = 'onyx/modules/'
    local _, folders = Find(path .. '*', 'LUA')
    for _, name in ipairs(folders) do
        onyx.Include(path .. name .. '/sh_init.lua')
    end
end

Run('PostOnyxLoad')
