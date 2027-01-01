-- oink.industries
-- lua source: addons/lp_boucliers/lua/lp_boucliers/cl_boucliers.lua
--[[-------------------------------------------------------------------------
    lp_boucliers : apparence des boucliers (client)
    Chaque bouclier créé reçoit un RenderOverride (rendu propre à l'entité, prioritaire sur le
    dessin de l'addon) : matériau de l'inscription remplacé (bande CRS) ou effacé, et bouclier
    assombri pour le RAID. Rien n'est calculé pour les autres entités.
---------------------------------------------------------------------------]]
local B = LPBoucliers
local cfg = B.Config

-- inscription effacée : matériau entièrement transparent
local vide = CreateMaterial("lp_bouclier_vide", "VertexLitGeneric", {
    ["$basetexture"] = "vgui/white",
    ["$translucent"] = 1,
    ["$alpha"] = 0,
})

local materiaux = {}
local function materiau(nom)
    if not nom then return vide end
    local m = materiaux[nom]
    if m == nil then
        m = Material(nom)
        if not m or m:IsError() then
            print("[lp_boucliers] matériau introuvable : " .. nom .. " (pack de contenu non installé ?)")
            m = false
        end
        materiaux[nom] = m
    end
    return m or nil                       -- introuvable : inscription d'origine conservée
end

local function rendu(self, flags)
    local a = cfg.Apparence[self:GetClass()]
    if not a then self:DrawModel(flags) return end
    local m = materiau(a.materiau)
    if m then render.MaterialOverrideByIndex(a.decal, m) end
    if a.noir then
        local c = self:GetColor()
        render.SetColorModulation(a.noir * c.r / 255, a.noir * c.g / 255, a.noir * c.b / 255)
    end
    self:DrawModel(flags)
    if a.noir then render.SetColorModulation(1, 1, 1) end
    if m then render.MaterialOverrideByIndex(a.decal, nil) end
end

local function equiper(ent)
    if IsValid(ent) and cfg.Apparence[ent:GetClass()] then ent.RenderOverride = rendu end
end

hook.Add("OnEntityCreated", "LPBoucliers", function(ent)
    if cfg.Apparence[ent:GetClass()] then
        timer.Simple(0, function() equiper(ent) end)   -- après l'initialisation de l'entité
    end
end)

-- boucliers déjà présents (rechargement du Lua, entrée dans la zone)
hook.Add("InitPostEntity", "LPBoucliers", function()
    for classe in pairs(cfg.Apparence) do
        for _, e in ipairs(ents.FindByClass(classe)) do equiper(e) end
    end
end)
hook.Add("NetworkEntityCreated", "LPBoucliers", equiper)

