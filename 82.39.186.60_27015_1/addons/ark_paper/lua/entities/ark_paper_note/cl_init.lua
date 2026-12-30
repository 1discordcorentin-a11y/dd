-- oink.industries
-- lua source: addons/ark_paper/lua/entities/ark_paper_note/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2028 Arkaïa
-- Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

function ENT:Initialize() end

function ENT:Draw()
    self:DrawModel()
end

