-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/cl_init.lua
include("shared.lua")
JailBreak = JailBreak or {}
JailBreak.Config = JailBreak.Config or {}
local function IncludeCL(path)
    include(path)
 
end

local actions = {
    ["cl_"] = IncludeCL,
    ["sh_"] = IncludeCL,
}

local files,dirs = file.Find("jailbreak/gamemode/*", "LUA")


for k , v in pairs(dirs) do
    local files,_ = file.Find("jailbreak/gamemode/"..v.."/*", "LUA")

    for _, value in pairs(files) do
        local str = string.Left(value, 3)

        if not actions[str] then continue end
        actions[str](v.."/"..value)

    end
end


function GM:ShowTeam() end
