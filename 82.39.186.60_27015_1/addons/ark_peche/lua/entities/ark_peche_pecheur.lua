-- oink.industries
-- lua source: addons/ark_peche/lua/entities/ark_peche_pecheur.lua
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

-- LE PÊCHEUR : PNJ qui vend les cannes à pêche en ryos (sh_boutique.lua). E ouvre le carnet sur l'onglet
-- Cannes en mode achat. Le staff le pose (menu Q, Entités, « Arkaia — Pêche ») puis le rend permanent
-- (PermaProps) : il se reconstruit entièrement depuis sa classe. Même corps et même pose que les vendeurs.
-- Fichier d'entité : un redémarrage du serveur est nécessaire à chaque modification.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pêcheur (cannes à pêche)"
ENT.Category = "Arkaia — Pêche"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true

local MODELE = "models/arkaia/slayn/1090/naruto_pnj/pnj_food.mdl"

function ENT:ArkPoseRepos()
  local idle = self:SelectWeightedSequence(ACT_IDLE)
  if idle and idle >= 0 then
    self:ResetSequence(idle)
    self:SetCycle(0)
    self:SetPlaybackRate(1)
  end
  for _, nom in ipairs({"idle_all_01", "idle_all", "Idle01", "idle", "idle_subtle"}) do
    local seq = self:LookupSequence(nom)
    if seq and seq >= 0 then
      self:ResetSequence(seq)
      self:SetCycle(0)
      self:SetPlaybackRate(1)
      return
    end
  end
end

if SERVER then
  function ENT:Initialize()
    self:SetModel(MODELE)
    self:PhysicsInit(SOLID_BBOX)
    self:SetSolid(SOLID_BBOX)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetUseType(SIMPLE_USE)
    self:ArkPoseRepos()
    self:DropToFloor()
  end

  function ENT:Use(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if ply:GetPos():DistToSqr(self:GetPos()) > 22500 then return end
    if (ply.ArkPecheurUseA or 0) > CurTime() then return end
    ply.ArkPecheurUseA = CurTime() + 0.5
    local P = ARK_PECHE
    if not P or not P.OuvrirBoutique then
      -- pêche en veille (contenu Workshop absent) : rien à vendre
      if ARK_SendNotification then ARK_SendNotification(ply, "Pêche", "Le pêcheur n'a rien à vendre.", "warning", 3) end
      return
    end
    P.OuvrirBoutique(ply)
  end
else
  function ENT:Draw() self:DrawModel() end

  local function Inscrire()
    if not ARK_LABEL3D or not ARK_LABEL3D.RegisterEntityClass then return end
    ARK_LABEL3D.RegisterEntityClass("ark_peche_pecheur", 100, 400, function(_, tOut)
      tOut.titre = "Pêcheur"
      tOut.sous = "Cannes à pêche"
      tOut.touche = "E"
      tOut.verbe = "Acheter"
      return true
    end)
  end
  hook.Add("InitPostEntity", "ArkPeche_Pecheur_Label3D", Inscrire)
  if ARK_LABEL3D then Inscrire() end
end

