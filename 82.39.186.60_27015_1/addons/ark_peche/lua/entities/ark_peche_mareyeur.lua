-- oink.industries
-- lua source: addons/ark_peche/lua/entities/ark_peche_mareyeur.lua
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

-- LE MAREYEUR (Slayn, 15/11/2026) : PNJ qui achète les poissons du sac en ryos (sv_arkaia.lua, P.VendrePoissons).
-- Les poissons vendus remplissent le coffre de cuisine du village du vendeur (« Coffre cuisine Konoha / Kiri »).
-- E une fois : ce qu'on va toucher ; une seconde fois dans les 6 s : la vente. Posé par le code à côté de chaque
-- pêcheur (sv_arkaia.lua, P.PoserMareyeurs) : rien à poser à la main. Même corps que le pêcheur.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mareyeur (achète les poissons)"
ENT.Category = "Arkaia — Pêche"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true

local MODELE = "models/arkaia/slayn/1090/naruto_pnj/pnj_food.mdl"

function ENT:ArkPoseRepos()
  for _, nom in ipairs({"idle_all_01", "idle_all", "Idle01", "idle", "idle_subtle"}) do
    local seq = self:LookupSequence(nom)
    if seq and seq >= 0 then
      self:ResetSequence(seq)
      self:SetCycle(0)
      self:SetPlaybackRate(1)
      return
    end
  end
  local idle = self:SelectWeightedSequence(ACT_IDLE)
  if idle and idle >= 0 then self:ResetSequence(idle) end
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
    if (ply.ArkMareyeurUseA or 0) > CurTime() then return end
    ply.ArkMareyeurUseA = CurTime() + 0.5
    local P = ARK_PECHE
    if not P or not P.VendrePoissons then
      if ARK_SendNotification then ARK_SendNotification(ply, "Pêche", "Le mareyeur n'achète rien pour l'instant.", "warning", 3) end
      return
    end
    P.VendrePoissons(ply, self)
  end
else
  function ENT:Draw() self:DrawModel() end

  local function Inscrire()
    if not ARK_LABEL3D or not ARK_LABEL3D.RegisterEntityClass then return end
    ARK_LABEL3D.RegisterEntityClass("ark_peche_mareyeur", 100, 400, function(_, tOut)
      tOut.titre = "Mareyeur"
      tOut.sous = "Achète tes poissons"
      tOut.touche = "E"
      tOut.verbe = "Vendre"
      return true
    end)
  end
  hook.Add("InitPostEntity", "ArkPeche_Mareyeur_Label3D", Inscrire)
  if ARK_LABEL3D then Inscrire() end
end

