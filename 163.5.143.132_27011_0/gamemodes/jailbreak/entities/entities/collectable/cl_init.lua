-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/collectable/cl_init.lua
include("shared.lua")

-- Highlight of the resources (user 2026-12-27): coloured outline and soft glow that pulse, name when the player is close.
-- Not visible through walls. No dynamic light and no halo library: only a few extra draws, and only for near resources.
-- SETTINGS: gamemode/!config/sh_objets_affichage.lua
local C = JailBreak and JailBreak.Config and JailBreak.Config.ObjetsAffichage or {}
local function Reglage(nom, defaut) -- a missing line in the config: the usual value
    if C[nom] == nil then return defaut end
    return C[nom]
end

local LIGHT = Reglage("surbrillance", true)
local SHOW = Reglage("distance_contour", 1100)
local NAME = Reglage("distance_nom", 170)
local GLOW = Reglage("force_lueur", 80)

-- The class is only known by the server: the model tells which resource it is (same list as init.lua).
-- Old model, name in the config, usual name and colour. hr_cr_*: Blender models of the map (v29)
local INFO = {}
for id, t in pairs({
    wood = { "models/props_junk/wood_pallet001a_chunka.mdl", "bois", "Bois", Color(255, 160, 60) },
    plastic = { "models/props_junk/plasticcrate01a.mdl", "plastique", "Plastique", Color(86, 178, 255) },
    metal = { "models/props_c17/metalpot001a.mdl", "metal", "Métal", Color(70, 235, 225) },
    hinge = { "models/props_c17/trappropeller_lever.mdl", "charniere", "Charnière", Color(255, 225, 60) },
    gunpowder = { "models/props_lab/jar01b.mdl", "poudre", "Poudre", Color(255, 104, 84) },
    glue = { "models/props_junk/garbage_plasticbottle002a.mdl", "colle", "Colle", Color(140, 235, 130) },
    cloth = { "models/props_junk/garbage_newspaper001a.mdl", "tissu", "Tissu", Color(214, 150, 255) },
    wepkits = { "models/items/item_item_crate.mdl", "kit_arme", "Kit d'arme", Color(255, 90, 200) },
}) do
    local o = C.objets and C.objets[t[2]] or {}
    local info = { o.nom or t[3], o.couleur or t[4] }
    INFO[t[1]] = info
    INFO["models/haute_roche/hr_cr_" .. id .. ".mdl"] = info
end
local UNKNOWN = { "Ressource", Color(255, 255, 255) }

local glow = Material("sprites/light_glow02_add")
local flat = CreateMaterial("jb_res_outline", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$model"] = "1" })

surface.CreateFont("JB_ResName", { font = "Roboto", size = 44, weight = 800, antialias = true, extended = true })

ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Info()
    local model = self:GetModel()
    if self.JBModel ~= model then
        self.JBModel, self.JBInfo = model, INFO[string.lower(model or "")] or UNKNOWN
    end
    return self.JBInfo
end

function ENT:Draw()
    local dist = EyePos():Distance(self:GetPos())
    if not LIGHT or dist > SHOW then self:DrawModel() return end

    -- The model marks its pixels in the stencil, then a slightly bigger flat copy is drawn around them only
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    self:DrawModel()

    local col = self:Info()[2]
    local pulse = 0.75 + 0.25 * math.sin(CurTime() * 3.2)
    local size = self:OBBMaxs() - self:OBBMins()
    local grow = 2 * math.Clamp(dist / 220, 0.6, 2.6) -- about the same width on screen at any distance
    local scale = Vector(1 + grow / math.max(size.x, 3), 1 + grow / math.max(size.y, 3), 1 + grow / math.max(size.z, 3))
    local center = self:OBBCenter()
    local m = Matrix()
    m:Translate(center - Vector(center.x * scale.x, center.y * scale.y, center.z * scale.z))
    m:Scale(scale)
    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    self:EnableMatrix("RenderMultiply", m)
    render.SuppressEngineLighting(true)
    render.MaterialOverride(flat)
    render.SetColorModulation(col.r / 255 * pulse, col.g / 255 * pulse, col.b / 255 * pulse)
    self:DrawModel()
    render.SetColorModulation(1, 1, 1)
    render.MaterialOverride()
    render.SuppressEngineLighting(false)
    self:DisableMatrix("RenderMultiply")
    render.SetStencilEnable(false)
end

function ENT:DrawTranslucent()
    local center = self:WorldSpaceCenter()
    local dist = EyePos():Distance(center)
    if dist > math.max(SHOW, NAME) then return end
    local info = self:Info()
    local col = info[2]
    if LIGHT and dist < SHOW then
        local fade = math.Clamp((SHOW - dist) / 250, 0, 1)
        local pulse = 0.6 + 0.4 * math.sin(CurTime() * 3.2)
        render.SetMaterial(glow)
        local size = math.Clamp(self:BoundingRadius() * 1.6, 14, 26) + 5 * pulse
        render.DrawSprite(center, size, size, Color(col.r, col.g, col.b, GLOW * fade * pulse * math.Clamp(dist / 180, 0.25, 1)))
    end

    if dist > NAME then return end
    local alpha = 255 * math.Clamp((NAME - dist) / 40, 0, 1)
    local top = center + Vector(0, 0, (self:OBBMaxs().z - self:OBBMins().z) / 2 + 9)
    cam.Start3D2D(top, Angle(0, EyeAngles().y - 90, 90), 0.1)
        draw.SimpleTextOutlined(info[1], "JB_ResName", 0, 0, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(col.r * 0.25, col.g * 0.25, col.b * 0.25, alpha))
    cam.End3D2D()
end

