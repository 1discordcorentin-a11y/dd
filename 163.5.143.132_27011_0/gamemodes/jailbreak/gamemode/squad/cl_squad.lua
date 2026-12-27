-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/squad/cl_squad.lua
-- Squad menu in HTML (markup in cl_squad_markup.lua). F3 opens / closes it (server hook ShowSpare1).
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local panel, ready, state = nil, false, nil

local function Players()
    local me, list = LocalPlayer(), {}
    local sizes = {}
    for _, p in ipairs(player.GetAll()) do
        local id = p:GetNW2Int("jb_squad", 0)
        if id ~= 0 then sizes[id] = (sizes[id] or 0) + 1 end
    end
    local mine = me:GetNW2Int("jb_squad", 0)
    local myCamp = JailBreak:SquadCamp(me)
    for _, p in ipairs(player.GetAll()) do
        if p ~= me then
            local sq = p:GetNW2Int("jb_squad", 0)
            local camp = JailBreak:SquadCamp(p)
            list[#list + 1] = {
                id = p:EntIndex(), n = p:Nick(), friend = p:GetFriendStatus() == "friend",
                role = JailBreak:TeamThemeKey(p:Team()), avatar = p:GetNW2String("jb_avatar", ""),
                squad = sq ~= 0 and sizes[sq] or 0, mine = sq ~= 0 and sq == mine,
                other = myCamp ~= nil and camp ~= nil and camp ~= myCamp, -- other side: cannot be invited
            }
        end
    end
    return list
end

local function Push()
    if not ready or not IsValid(panel) or not state then return end
    local data = table.Copy(state)
    data.players = Players()
    data.meName = LocalPlayer():Nick()
    data.meAvatar = LocalPlayer():GetNW2String("jb_avatar", "")
    JailBreak.UI:Push(panel, "squad", data)
end

local function Send(action, id)
    net.Start("JailBreak:Squad")
    net.WriteString(action)
    net.WriteUInt(math.Clamp(tonumber(id) or 0, 0, 255), 8)
    net.SendToServer()
end

function JailBreak:CloseSquadMenu()
    if IsValid(panel) then panel:Remove() end
    panel, ready = nil, false
end

function JailBreak:OpenSquadMenu()
    self:CloseSquadMenu()
    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("squad", panel, function() JailBreak:CloseSquadMenu() end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:MakePopup() -- keyboard too: the search field
    panel.OnDocumentReady = function(s)
        s:AddFunction("jb", "action", function(action, id) Send(tostring(action), id) end)
        s:AddFunction("jb", "close", function() JailBreak:CloseSquadMenu() end)
        ready = true
        Push()
    end
    local m = self.SquadMarkup
    panel:SetHTML(self.UI:Document(m.body, m.css, m.js))
    Send("state", 0)
end

net.Receive("JailBreak:SquadToggle", function()
    if IsValid(panel) then JailBreak:CloseSquadMenu() else JailBreak:OpenSquadMenu() end
end)

net.Receive("JailBreak:SquadState", function()
    state = util.JSONToTable(net.ReadString())
    Push()
end)

-- Escape closes the menu instead of opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function(self)
    if IsValid(panel) then
        self:CloseSquadMenu()
        return false
    end
end, "Squad_Escape")

-- Player list (teams, squads, new players) refreshed while the menu is open
timer.Create("JailBreak:Squad_UI", 1, 0, function() if IsValid(panel) then Push() end end)

-- Mates data from the server (squad/sv_squad.lua), used by the HUD and the markers
local mates = {}
net.Receive("JailBreak:SquadMates", function()
    mates = util.JSONToTable(net.ReadString()) or {}
end)

local UNIT_TO_M = 0.01905

-- Position of a mate: the entity when it is up to date on the client, the server copy otherwise
local function MatePos(m)
    local p = Entity(m.id)
    if IsValid(p) and not p:IsDormant() then return p:GetPos(), p end
    return Vector(m.x, m.y, m.z), p
end

-- Mates for the HUD stack (hud/cl_hud.lua): everybody of my squad but me, in squad order
function JailBreak:SquadHUDMates()
    local me, list = LocalPlayer(), {}
    if self:SquadId(me) == 0 then return list end
    for _, m in ipairs(mates) do
        local p = Entity(m.id)
        if m.id ~= me:EntIndex() and IsValid(p) and p:IsPlayer() then
            local pos = MatePos(m)
            list[#list + 1] = {
                id = m.id, n = p:Nick(), slot = m.slot, role = self:TeamThemeKey(m.team),
                hp = math.Clamp(math.ceil(m.hp / m.max * 100), 0, 100), ar = math.Clamp(m.ar, 0, 100),
                dist = math.floor(me:GetPos():Distance(pos) * UNIT_TO_M), dead = not m.alive, helmet = m.h == true,
            }
        end
    end
    return list
end

-- Marker above the head of each mate, seen through walls: squad color dot, name, distance.
-- Anchored on the head bone, and the whole marker is laid out UPWARD from that point in pixels,
-- so it stays on the head at any distance (before, a world offset + centered text slid onto the body far away).
local colors = {}
local function SquadColor(slot)
    colors[slot] = colors[slot] or JailBreak:ThemeColor("squad-" .. slot)
    return colors[slot]
end
JailBreak.SquadColor = SquadColor
local SHADOW = Color(0, 0, 0, 200)
local HEAD_UP = Vector(0, 0, 9) -- from the head bone to just above the hair

-- World point right above the head of a mate
local function HeadAnchor(m)
    local p = Entity(m.id)
    if IsValid(p) and not p:IsDormant() then
        local fallen = JailBreak:FallenHead(p) -- tased, lying on the floor
        if fallen then return fallen + HEAD_UP, p:GetPos() end
        local bone = p:LookupBone("ValveBiped.Bip01_Head1")
        if bone then
            local pos = p:GetBonePosition(bone)
            if pos and pos ~= p:GetPos() then return pos + HEAD_UP, p:GetPos() end
        end
        return p:GetPos() + Vector(0, 0, p:OBBMaxs().z + 2), p:GetPos()
    end
    local feet = Vector(m.x, m.y, m.z)
    return feet + Vector(0, 0, 74), feet
end

JailBreak.AddHook("HUDPaint", function(self)
    local me = LocalPlayer()
    if self:SquadId(me) == 0 or not me:Alive() or self:OnDuty(me) then return end -- on duty: the staff ESP shows everybody
    local font = self:Font("Barlow Condensed", 22)
    surface.SetFont(font)
    for _, m in ipairs(mates) do
        local p = Entity(m.id)
        if m.alive and m.id ~= me:EntIndex() and IsValid(p) and p:IsPlayer() then
            local head, feet = HeadAnchor(m)
            local sp = head:ToScreen()
            if sp.visible then
                local text = p:Nick() .. " · " .. math.floor(me:GetPos():Distance(feet) * UNIT_TO_M) .. " m"
                local w, h = surface.GetTextSize(text)
                local r = math.max(4, math.floor(h * 0.24))
                local col = SquadColor(m.slot)
                local ax, ay = math.floor(sp.x), math.floor(sp.y)
                -- small arrow whose tip is the anchor, then the dot + text row above it
                draw.NoTexture()
                surface.SetDrawColor(col)
                surface.DrawPoly({ { x = ax - 5, y = ay - 7 }, { x = ax + 5, y = ay - 7 }, { x = ax, y = ay - 1 } })
                local cy = ay - 9 - math.ceil(h / 2)
                local x = ax - math.floor((w + r * 2 + 6) / 2)
                self:DrawCircle(x + r, cy, r + 1.5, SHADOW)
                self:DrawCircle(x + r, cy, r, col)
                draw.SimpleTextOutlined(text, font, x + r * 2 + 6, cy, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, SHADOW)
            end
        end
    end
end, "Squad_Markers")

