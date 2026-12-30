-- oink.industries
-- lua source: addons/ark_paper/lua/entities/ark_paper_note/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2028 Arkaïa
-- Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Note (Papier)"
ENT.Author    = "Arkaïa"
ENT.Category  = "Arkaïa | RP"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "NoteText")
    self:NetworkVar("Int",    0, "NoteId")
end

