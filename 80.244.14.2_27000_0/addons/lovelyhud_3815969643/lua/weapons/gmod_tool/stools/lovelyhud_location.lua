-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/weapons/gmod_tool/stools/lovelyhud_location.lua
--[[
    lovelyHud – Locations tool (toolgun). Admins only.

    Not in the spawn menu: admins get it from the !hud menu (Locations tab), which also lists the
    areas and sets how high they reach. Left click the first corner of an area, then the opposite
    corner, and give it a name: players in that area see the name on their HUD. Right click removes
    the area you're looking at, reload starts over. While you hold the tool, every area shows up as
    a box with its name.
]]

TOOL.Category = "lovelyHud"
TOOL.Name = "#tool.lovelyhud_location.name"
TOOL.AddToMenu = false
TOOL.ClientConVar = { height = "300" }

TOOL.Information = {
    { name = "left", stage = 0 },
    { name = "left_next", stage = 1 },
    { name = "right" },
    { name = "reload" },
}

local function Allowed(ply)
    return LovelyHud ~= nil and LovelyHud.Config.Locations ~= false and LovelyHud.IsAdmin(ply)
end

-- Admins may use it on the world even where prop protection says no, and nobody else at all
hook.Add("CanTool", "LovelyHud_Locations", function(ply, _, tool)
    if tool == "lovelyhud_location" then return Allowed(ply) end
end)

-- The box between the first corner and a second point, as high as set
local function Box(a, b, height)
    return Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z) - 16),
        Vector(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z) + height)
end

function TOOL:LeftClick(trace)
    if not Allowed(self:GetOwner()) then return false end
    if CLIENT then return true end

    local weapon = self:GetWeapon()
    if self:GetStage() == 0 then
        weapon:SetNWVector("LovelyHudCorner", trace.HitPos)
        self:SetStage(1)
        return true
    end

    self:SetStage(0)
    local height = math.Clamp(self:GetClientNumber("height", 300), 32, 4000)
    return LovelyHud.AskZoneName(self:GetOwner(), Box(weapon:GetNWVector("LovelyHudCorner"), trace.HitPos, height))
end

function TOOL:RightClick(trace)
    if not Allowed(self:GetOwner()) then return false end
    if CLIENT then return true end
    return LovelyHud.RemoveZoneAt(self:GetOwner(), trace.HitPos)
end

function TOOL:Reload()
    if CLIENT then return true end
    self:SetStage(0)
    return true
end

-- the stage belongs to the toolgun, so other tools don't start with a corner already set
function TOOL:Holster()
    if SERVER then self:SetStage(0) end
end

if SERVER then return end

-- The toolgun's texts in lovelyHud's language, again whenever that changes
local function Phrases()
    local L = LovelyHud and LovelyHud.L or function(text) return text end
    language.Add("tool.lovelyhud_location.name", L"Locations")
    language.Add("tool.lovelyhud_location.desc", L"Mark areas of the map and name them. Players see the area they're in on their HUD.")
    language.Add("tool.lovelyhud_location.left", L"Click the first corner of an area")
    language.Add("tool.lovelyhud_location.left_next", L"Click the opposite corner, then name the area")
    language.Add("tool.lovelyhud_location.right", L"Remove the area you're looking at")
    language.Add("tool.lovelyhud_location.reload", L"Start over")
end
Phrases()
hook.Add("LovelyHud_LanguageChanged", "LovelyHud_LocationTool", Phrases)

------------------------------------------------------------------------
-- What you see while holding it: every area as a box, the new one in green
------------------------------------------------------------------------

local AREA, AIMED, NEW = Color(90, 200, 255, 140), Color(255, 210, 60), Color(110, 255, 140)
local NEW_FILL = Color(110, 255, 140, 22)

local function HeldTool()
    local ply = LocalPlayer()
    local weapon = IsValid(ply) and ply:GetActiveWeapon()
    if not IsValid(weapon) or weapon:GetClass() ~= "gmod_tool" or weapon:GetMode() ~= "lovelyhud_location" then return end
    return weapon
end

-- The box being marked right now (from the first corner to where you aim)
local function Marking(weapon)
    if weapon:GetNWInt("Stage", 0) ~= 1 then return end
    local cvar = GetConVar("lovelyhud_location_height")
    return Box(weapon:GetNWVector("LovelyHudCorner"), LocalPlayer():GetEyeTrace().HitPos, cvar and cvar:GetFloat() or 300)
end

hook.Add("PostDrawTranslucentRenderables", "LovelyHud_LocationTool", function(_, skybox)
    if skybox then return end
    local weapon = HeldTool()
    if not weapon or not LovelyHud.ZoneAt then return end

    local aimed = LovelyHud.ZoneAt(LocalPlayer():GetEyeTrace().HitPos)
    cam.IgnoreZ(true) -- through walls, so you see where an area ends
    for _, zone in ipairs(LovelyHud.Zones) do
        render.DrawWireframeBox(vector_origin, angle_zero, zone.min, zone.max, zone == aimed and AIMED or AREA, false)
    end
    cam.IgnoreZ(false)

    local min, max = Marking(weapon)
    if min then
        render.SetColorMaterial()
        render.DrawBox(vector_origin, angle_zero, min, max, NEW_FILL, false)
        render.DrawWireframeBox(vector_origin, angle_zero, min, max, NEW, false)
    end
end)

function TOOL:DrawHUD()
    if not LovelyHud.ZoneAt then return end
    local D = LovelyHud.Draw
    local S = D.S
    local badge = Color(0, 0, 0, 170)
    local aimed = LovelyHud.ZoneAt(LocalPlayer():GetEyeTrace().HitPos)

    -- each area's name over its middle
    for _, zone in ipairs(LovelyHud.Zones) do
        local screen = ((zone.min + zone.max) / 2):ToScreen()
        if screen.visible then
            local font = "LovelyHud_Value"
            local w, h = D.TextWidth(zone.name, font) + S(20), D.FontHeight(font) + S(8)
            D.RoundedBox(math.floor(h / 2), screen.x - w / 2, screen.y - h / 2, w, h, badge)
            D.Text(zone.name, font, screen.x, screen.y, zone == aimed and AIMED or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- the size of the new area next to the crosshair
    local min, max = Marking(self:GetWeapon())
    if min then
        local size = max - min
        local text = string.format("%d × %d m", math.Round(size.x / 52.49), math.Round(size.y / 52.49))
        D.Text(text, "LovelyHud_Value", ScrW() / 2 + S(18), ScrH() / 2 + S(18), NEW)
    end
end

