-- oink.industries
-- lua source: addons/ark_peche/lua/entities/ark_cuisine_plat.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Plat servi (posé sur une table) : composé à l'affichage, se mange avec E.
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Plat"
ENT.Category = "Arkaia — Cuisine"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Initialize()
  self:SetModel("models/slayn/arkaia/arkaia_peche/arkaia_cuisine_assiette.mdl")
  if SERVER then
    self:PhysicsInitBox(Vector(-11, -7, 0), Vector(11, 7, 4))
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:Wake() end
  else
    self:SetRenderBounds(Vector(-16, -12, -1), Vector(16, 12, 14))
  end
end

if SERVER then
  -- un seul convive à la fois ; le plat disparaît à la fin du repas, il reste si le repas est coupé
  function ENT:Use(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not ARK_PECHE.MangerPlat then return end
    if IsValid(self.ArkMangeur) then return end
    -- les règles qui tiennent deux joueurs à l'écart (équilibrage, convoi…) valent aussi pour un plat posé
    if ARK_InteractionInterdite and IsValid(self.ArkCuisinier) and ARK_InteractionInterdite(ply, self.ArkCuisinier) then return end
    local plat = self.ArkPlat or {r = self:GetNW2String("Recette"), p = self:GetNW2String("Poisson"), e = self:GetNW2Int("Etoiles"), toxique = self:GetNW2Bool("Toxique")}
    self.ArkMangeur = ply
    local ent = self
    ARK_PECHE.MangerPlat(ply, plat,
      function() if IsValid(ent) then ent.ArkMangeur = nil end end,
      function() if IsValid(ent) then ent:Remove() end end,
      function() return IsValid(ent) end)
  end
else
  function ENT:Draw()
    if ARK_PECHE.DessinerPlatEnt then ARK_PECHE.DessinerPlatEnt(self) else self:DrawModel() end
  end
  function ENT:OnRemove()
    if ARK_PECHE.LibererPieces then ARK_PECHE.LibererPieces(self.ArkPieces) end
  end
end

