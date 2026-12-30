-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_lames_ailees.lua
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

-- ENKETSU, LE SANG D'ENCRE (kenjutsu/lames_ailees) : l'arme ne se tient pas en main. Elle ne dessine rien elle-meme
-- (le rendu suit le porteur, rangees ou degainees, cl_lames_ailees.lua) et porte l'etat que tout le monde doit voir :
-- le coup en cours et sa date, la chaine (depart, direction, cible, accroche, fin), la fin des bonus d'une capture.
-- Le coup et sa date sont predits chez le porteur : son coup part sans attendre le serveur.
AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
-- Cinq coups a elle : pas d'enchainement classique (quatre coups), pas de garde ni de degainage en main.
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName = "Enketsu - Le Sang d'Encre"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_lame_ailee_blanche/arkaia_lame_ailee_blanche.mdl"
SWEP.ViewModel = "models/slayn/arkaia/arkaia_lame_ailee_blanche/arkaia_lame_ailee_blanche.mdl"
SWEP.Spawnable = false
SWEP.IsArkKenjutsu = true
SWEP.Damage = 60

-- Ce fichier est lu par le chargeur des armes (autorun), AVANT le module des lames : ARK_LAMES_AILEES se lit a
-- l'appel, jamais au chargement.
function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Coup")
    self:NetworkVar("Float", 0, "CoupDebut")
    self:NetworkVar("Float", 1, "ChaineDebut")
    self:NetworkVar("Float", 2, "ChaineAccroche")
    self:NetworkVar("Float", 3, "ChaineFin")
    self:NetworkVar("Float", 4, "ChaineRate")
    self:NetworkVar("Float", 5, "BonusFin")
    self:NetworkVar("Float", 6, "VolFin")
    self:NetworkVar("Vector", 0, "ChaineDepart")
    self:NetworkVar("Vector", 1, "ChaineDir")
    self:NetworkVar("Vector", 2, "ChaineBout")
    self:NetworkVar("Entity", 0, "ChaineCible")
end

-- la chaine est partie et pas encore revenue
function SWEP:ChaineEnCours()
    local d = self:GetChaineDebut()
    return d > 0 and self:GetChaineFin() < d
end

function SWEP:PrimaryAttack()
    local ply, LA = self:GetOwner(), ARK_LAMES_AILEES
    if not IsValid(ply) or not LA then return end
    local now = CurTime()
    if now < self:GetNextPrimaryFire() then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end
    if self:ArkPorteurEntrave(ply) or self:ChaineEnCours() then return end

    local k = LA.Prochain(self:GetCoup(), self:GetCoupDebut(), now)
    self:SetCoup(k)
    self:SetCoupDebut(now)
    self:SetNextPrimaryFire(now + LA.COUPS[k].suite * LA.Cadence())
    if SERVER and LA.Lancer then LA.Lancer(ply, self, k) end
end

-- Clic droit tenu : la parade (comme la garde des armes classiques, sv_lames_ailees.lua), sauf quand un slot de
-- technique est selectionne : le clic droit le lance alors.
function SWEP:SecondaryAttack()
    local ply, LA = self:GetOwner(), ARK_LAMES_AILEES
    if not IsValid(ply) or not LA then return end
    if ply:GetNWInt("Ark_SelectedSlot", 0) ~= 0 then return end
    if not ply:GetNWBool("InKenjutsu", false) or self:ArkPorteurEntrave(ply) then return end
    if SERVER and LA.Parade then LA.Parade(ply, self, true) end
end

function SWEP:Think()
    self.BaseClass.Think(self)
    local LA = ARK_LAMES_AILEES
    if SERVER and LA and LA.Tic then LA.Tic(self) end
end

function SWEP:Holster()
    local LA = ARK_LAMES_AILEES
    if SERVER and LA and LA.Ranger then LA.Ranger(self) end
    return self.BaseClass.Holster(self)
end

function SWEP:OnRemove()
    local LA = ARK_LAMES_AILEES
    if SERVER and LA and LA.Ranger then LA.Ranger(self) end
end

function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() end

