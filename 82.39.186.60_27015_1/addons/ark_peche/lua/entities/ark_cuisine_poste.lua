-- oink.industries
-- lua source: addons/ark_peche/lua/entities/ark_cuisine_poste.lua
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

-- Poste de cuisine (base) : les 5 postes héritent de cette entité et fixent ENT.ArkPoste.
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Poste de cuisine"
ENT.Category = "Arkaia — Cuisine"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.ArkPoste = "planche"
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Initialize()
  -- pêche en veille (contenu Workshop absent) : le poste reste vide plutôt que de faire une erreur
  local p = ARK_PECHE and ARK_PECHE.Postes and ARK_PECHE.Postes[self.ArkPoste]
  if not p then return end
  self:SetModel(p.modele)
  if SERVER then
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    -- on passe au travers (Slayn, 15/11/2026 : « on reste bloqué sur les postes ») ; le regard et E l'atteignent toujours
    self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:Wake() phys:EnableMotion(false) end
  end
end

function ENT:SpawnFunction(ply, tr, classe)
  if not tr.Hit then return end
  local e = ents.Create(classe)
  e:SetPos(tr.HitPos)
  e:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))
  e:Spawn()
  return e
end

if SERVER then
  function ENT:Use(ply)
    if IsValid(ply) and ply:IsPlayer() and ARK_PECHE.OuvrirPoste then ARK_PECHE.OuvrirPoste(ply, self) end
  end
else
  function ENT:Draw()
    -- poste de restaurant posé sur le prop de cuisine de la map : le meuble est déjà dessiné par la map
    if not self:GetNW2Bool("ArkSurProp") then self:DrawModel() end
    if ARK_PECHE.DessinerPoste then ARK_PECHE.DessinerPoste(self) end
  end
  function ENT:DrawTranslucent()
    if ARK_PECHE.DessinerPosteTranslucide then ARK_PECHE.DessinerPosteTranslucide(self) end
  end
end

