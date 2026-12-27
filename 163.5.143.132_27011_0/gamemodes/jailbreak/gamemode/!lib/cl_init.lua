-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/!lib/cl_init.lua
local fonttbl = {}
function JailBreak:Font(fontname,size)
    fonttbl[fontname] = fonttbl[fontname] or {}
    if fonttbl[fontname][size] then 
        return fonttbl[fontname][size] 
    end
    surface.CreateFont( fontname.."-"..size, {
        font = fontname,
        extended = false,
        size = self:RespY(size),
    } )
    fonttbl[fontname][size] = fontname.."-"..size
    return fonttbl[fontname][size]
end
local ResponsiveTable = {}
local scrw,scrh = ScrW(),ScrH()
hook.Add("OnScreenSizeChanged","JailBreak:OnScreenSizeChanged",function(self)
	scrw,scrh = ScrW(), ScrH()
end)

function JailBreak:RespX(x)
    if not ResponsiveTable[scrw] or not ResponsiveTable[scrw][x] then 
        ResponsiveTable[scrw] = ResponsiveTable[scrw] or {}
        ResponsiveTable[scrw][x] = x / 1920 * scrw
    end 
    return ResponsiveTable[scrw][x] 
end
function JailBreak:RespY(y)
    if not ResponsiveTable[scrh] or not ResponsiveTable[scrh][y] then 
        ResponsiveTable[scrh] = ResponsiveTable[scrh] or {}
        ResponsiveTable[scrh][y] = y / 1080 * scrh
    end
    return ResponsiveTable[scrh][y] 
end

function JailBreak:GetX()
    return scrw
end

function JailBreak:GetY()
    return scrh
end

function JailBreak:Resp(x,y)
    return self:RespX(x),self:RespY(y)
end

function JailBreak:GetKeyCode_WithAction(action_name)
    return input.GetKeyCode(input.LookupBinding( action_name ) )
end


function JailBreak:ChangeTeam(newteam)
    self:Start(self.NET_CHANGE_TEAM)
        net.WriteUInt(newteam,7)
    net.SendToServer()
end
