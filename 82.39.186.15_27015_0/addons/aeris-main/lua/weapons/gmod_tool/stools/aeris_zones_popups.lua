-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/gmod_tool/stools/aeris_zones_popups.lua
TOOL.Category = "Aeris"
TOOL.Name = "#tool.aeris_zones_popups.name"

TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
}

if CLIENT then
    language.Add("tool.aeris_zones_popups.name", "Portail de zone")
    language.Add("tool.aeris_zones_popups.desc", "Place un portail directionnel pour les popups de zone")
    language.Add("tool.aeris_zones_popups.left", "Valider l'étape")
    language.Add("tool.aeris_zones_popups.right", "Étape précédente")
    language.Add("tool.aeris_zones_popups.reload", "Réinitialiser")
end

local STEP_POINT_1 = 1
local STEP_POINT_2 = 2
local STEP_DIRECTION = 3

local COL_CURRENT = Color(80, 180, 255)
local COL_CURRENT_FILL = Color(80, 180, 255, 25)
local COL_SAVED = Color(90, 220, 120)
local COL_SAVED_FILL = Color(90, 220, 120, 18)
local COL_ARROW = Color(255, 210, 70)
local COL_POINT = Color(255, 255, 255)

local placement = {
    step = STEP_POINT_1,
    point1 = nil,
    point2 = nil,
}

local function CanUse(ply)
    return IsValid(ply) and Aeris and Aeris.IsAdmin and Aeris:IsAdmin(ply)
end

local function Notify(ply, text, ntype)
    if SERVER then
        DarkRP.notify(ply, ntype or 1, 4, text)
        return
    end

    notification.AddLegacy(text, ntype or NOTIFY_GENERIC, 4)
end

local function ResetPlacement()
    placement.step = STEP_POINT_1
    placement.point1 = nil
    placement.point2 = nil
end

local function DirectionFromCenter(center, hitPos)
    local dir = hitPos - center
    dir.z = 0

    if dir:LengthSqr() < 1 then
        dir = hitPos - center
    end

    if dir:LengthSqr() < 0.0001 then
        return nil
    end

    return dir:GetNormalized()
end

local function GetBoxCenter(mins, maxs)
    return (mins + maxs) * 0.5
end

local function CopyConfig(name, point1, point2, direction)
    local lua = Aeris.ZonesPopups.FormatZoneConfig(name, point1, point2, direction)

    SetClipboardText(lua)
    print("\n[Zones Popups] Colle ceci dans aeris/modules/zones_popups/shared/config.lua :\n")
    print(lua)
    print("")

    chat.AddText(Color(80, 180, 255), "[Zones] ", color_white, "Config copiée dans le presse-papiers.")
    Notify(LocalPlayer(), "Config du portail copiée dans le presse-papiers", NOTIFY_GENERIC)
end

local function FinishPlacement(point1, point2, direction)
    Derma_StringRequest(
        "Portail de zone",
        "Nom affiché sur le popup :",
        "",
        function(name)
            name = string.Trim(name or "")
            if name == "" then
                name = "Zone"
            end

            CopyConfig(name, point1, point2, direction)
            ResetPlacement()
        end
    )
end

function TOOL:LeftClick(trace)
    if not trace then return false end
    if (self.NextClick or 0) > CurTime() then return false end
    self.NextClick = CurTime() + 0.15

    local ply = self:GetOwner()
    if not CanUse(ply) then
        if SERVER then
            Notify(ply, "Tu dois être admin pour placer un portail de zone", 1)
        end
        return false
    end

    if SERVER then return true end
    if not Aeris.ZonesPopups or not Aeris.ZonesPopups.AABBFromPoints then return false end

    local hitPos = Vector(trace.HitPos)

    if placement.step == STEP_POINT_1 then
        placement.point1 = hitPos
        placement.step = STEP_POINT_2
        Notify(ply, "Coin 1 placé. Clique le coin opposé.", NOTIFY_GENERIC)
        return true
    end

    if placement.step == STEP_POINT_2 then
        if hitPos:DistToSqr(placement.point1) < 64 then
            Notify(ply, "Les deux coins sont trop proches", NOTIFY_ERROR)
            return false
        end

        placement.point2 = hitPos
        placement.step = STEP_DIRECTION
        Notify(ply, "Zone définie. Clique vers l'intérieur du lieu.", NOTIFY_GENERIC)
        return true
    end

    local mins, maxs = Aeris.ZonesPopups.AABBFromPoints(placement.point1, placement.point2)
    local center = GetBoxCenter(mins, maxs)
    local direction = DirectionFromCenter(center, hitPos)
    if not direction then
        Notify(ply, "Direction invalide, clique plus loin du centre", NOTIFY_ERROR)
        return false
    end

    FinishPlacement(placement.point1, placement.point2, direction)
    return true
end

function TOOL:RightClick()
    local ply = self:GetOwner()
    if not CanUse(ply) then return false end
    if SERVER then return true end

    if placement.step == STEP_DIRECTION then
        placement.step = STEP_POINT_2
        placement.point2 = nil
        Notify(ply, "Direction annulée. Replace le second coin.", NOTIFY_GENERIC)
        return true
    end

    if placement.step == STEP_POINT_2 then
        ResetPlacement()
        Notify(ply, "Placement réinitialisé.", NOTIFY_GENERIC)
        return true
    end

    return false
end

function TOOL:Reload()
    local ply = self:GetOwner()
    if not CanUse(ply) then return false end
    if SERVER then return true end

    if placement.step == STEP_POINT_1 and not placement.point1 then
        return false
    end

    ResetPlacement()
    Notify(ply, "Placement réinitialisé.", NOTIFY_GENERIC)
    return true
end

function TOOL:Holster()
    return true
end

if CLIENT then
    local function RY(x)
        return ScrH() * (x / 1080)
    end

    local STEP_TEXT = {
        [STEP_POINT_1] = "Étape 1/3 — Clique le premier coin de la zone",
        [STEP_POINT_2] = "Étape 2/3 — Clique le coin opposé",
        [STEP_DIRECTION] = "Étape 3/3 — Clique vers l'intérieur (direction d'entrée)",
    }

    local function GetAimPos(ply)
        local tr = ply:GetEyeTrace()
        return tr.HitPos
    end

    local function DrawArrow(origin, dir, length, color)
        local tip = origin + dir * length
        local ang = dir:Angle()
        local back = tip - dir * (length * 0.22)
        local right = ang:Right() * (length * 0.12)

        render.DrawLine(origin, tip, color, true)
        render.DrawLine(tip, back + right, color, true)
        render.DrawLine(tip, back - right, color, true)
    end

    local function DrawZoneBox(mins, maxs, lineColor, fillColor, direction)
        render.SetColorMaterial()
        render.DrawBox(vector_origin, angle_zero, mins, maxs, fillColor)
        render.DrawWireframeBox(vector_origin, angle_zero, mins, maxs, lineColor, true)

        if not direction then return end

        local center = GetBoxCenter(mins, maxs)
        local size = maxs - mins
        local length = math.max(80, math.max(size.x, size.y) * 0.65)
        DrawArrow(center, direction, length, COL_ARROW)
    end

    function TOOL:DrawHUD()
        local ply = LocalPlayer()
        if not CanUse(ply) then
            draw.SimpleTextOutlined(
                "Réservé aux admins",
                "DermaLarge",
                ScrW() / 2,
                ScrH() - RY(90),
                Color(255, 90, 90),
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER,
                2,
                color_black
            )
            return
        end

        local font = (Aeris and Aeris.Font) and Aeris:Font(24, "Bold") or "DermaLarge"
        draw.SimpleTextOutlined(
            STEP_TEXT[placement.step] or "",
            font,
            ScrW() / 2,
            ScrH() - RY(90),
            color_white,
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER,
            2,
            color_black
        )
    end

    hook.Add("PostDrawTranslucentRenderables", "Aeris.ZonesPopups.ToolPreview", function(_, bSkybox)
        if bSkybox then return end

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" then return end
        if wep:GetMode() ~= "aeris_zones_popups" then return end
        if not Aeris.ZonesPopups or not Aeris.ZonesPopups.AABBFromPoints then return end

        cam.IgnoreZ(true)

        local zones = Aeris.ZonesPopups.Config and Aeris.ZonesPopups.Config.Zones or {}
        for _, zone in ipairs(zones) do
            local mins, maxs = Aeris.ZonesPopups.GetZoneAABB(zone)
            if mins then
                DrawZoneBox(mins, maxs, COL_SAVED, COL_SAVED_FILL, Aeris.ZonesPopups.GetZoneDirection(zone))
            end
        end

        local aimPos = GetAimPos(ply)

        if placement.step == STEP_POINT_1 then
            render.DrawWireframeSphere(aimPos, 8, 10, 10, COL_POINT, true)
        elseif placement.step == STEP_POINT_2 and placement.point1 then
            render.DrawWireframeSphere(placement.point1, 8, 10, 10, COL_POINT, true)
            render.DrawWireframeSphere(aimPos, 8, 10, 10, COL_CURRENT, true)

            local mins, maxs = Aeris.ZonesPopups.AABBFromPoints(placement.point1, aimPos)
            DrawZoneBox(mins, maxs, COL_CURRENT, COL_CURRENT_FILL)
        elseif placement.step == STEP_DIRECTION and placement.point1 and placement.point2 then
            local mins, maxs = Aeris.ZonesPopups.AABBFromPoints(placement.point1, placement.point2)
            local center = GetBoxCenter(mins, maxs)
            local direction = DirectionFromCenter(center, aimPos)
            DrawZoneBox(mins, maxs, COL_CURRENT, COL_CURRENT_FILL, direction)
        end

        cam.IgnoreZ(false)
    end)

    function TOOL.BuildCPanel(panel)
        panel:Help("Outil de placement des portails directionnels.")
        panel:Help("1. Premier coin de la zone")
        panel:Help("2. Coin opposé")
        panel:Help("3. Direction d'entrée : clique du côté intérieur (vers le village)")
        panel:Help("Le popup ne se déclenche que dans ce sens. La config est copiée dans le presse-papiers.")
        panel:Help("Clic droit : étape précédente. R : tout réinitialiser.")
    end
end

