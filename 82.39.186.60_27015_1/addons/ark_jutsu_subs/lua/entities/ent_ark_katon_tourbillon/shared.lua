-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_katon_tourbillon/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- Tourbillon de feu du Dragon de Feu (sub_katon_ryu) : il attire vers son centre et brule ceux qu'il prend.
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Tourbillon de feu"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Ne")
    self:NetworkVar("Float", 1, "Duree")
    self:NetworkVar("Float", 2, "Rayon")
end

