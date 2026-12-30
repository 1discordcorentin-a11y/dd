-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_dagues_maudites.lua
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

-- LES DAGUES MAUDITES (kenjutsu/dagues) : deux dagues reliees par une chaine. L'arme ne dessine rien elle-meme (le rendu
-- suit le porteur et les dagues en vol, cl_dagues.lua) et porte l'etat que tout le monde doit voir : le coup de la Danse
-- des chaines et sa date (predits chez le porteur), la Capture maudite (depart, direction, cible, accroche, dague
-- plantee, rappel) et l'Execution spectrale (debut, teleportation, fin, echec). Ses deux techniques partent de la barre
-- de techniques sans la ranger (prefixe dagues_). Clic droit (sans slot selectionne) ou E : rappeler la dague plantee.
AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName = "Les Dagues Maudites"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_dagues_maudites/arkaia_dague_maudite.mdl"
SWEP.ViewModel = "models/slayn/arkaia/arkaia_dagues_maudites/arkaia_dague_maudite.mdl"
SWEP.Spawnable = false
SWEP.IsArkKenjutsu = true
SWEP.Damage = 58
SWEP.ArkPrefixeTechniques = "dagues_"

-- Lu par le chargeur des armes (autorun) AVANT le module des dagues : ARK_DAGUES se lit a l'appel, jamais au chargement.
function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Coup")
    self:NetworkVar("Float", 0, "CoupDebut")
    self:NetworkVar("Float", 1, "CapDebut")
    self:NetworkVar("Float", 2, "CapLance")
    self:NetworkVar("Float", 3, "CapAccroche")
    self:NetworkVar("Float", 4, "CapFin")
    self:NetworkVar("Float", 5, "CapRate")
    self:NetworkVar("Float", 6, "CapRappel")
    self:NetworkVar("Float", 7, "CapVitesse")
    self:NetworkVar("Float", 8, "ExeDebut")
    self:NetworkVar("Float", 9, "ExeTp")
    self:NetworkVar("Float", 10, "ExeFin")
    self:NetworkVar("Float", 11, "ExeEchec")
    self:NetworkVar("Vector", 0, "CapDepart")
    self:NetworkVar("Vector", 1, "CapDir")
    self:NetworkVar("Vector", 2, "CapBout")
    self:NetworkVar("Vector", 3, "ExeOrigine")
    self:NetworkVar("Entity", 0, "CapCible")
    self:NetworkVar("Entity", 1, "ExeCible")
end

-- la Capture est partie et la dague n'est pas encore revenue en main
function SWEP:CaptureEnCours()
    local d = self:GetCapDebut()
    return d > 0 and self:GetCapFin() < d
end

-- la dague a manque sa cible et attend d'etre rappelee
function SWEP:DaguePlantee()
    return self:CaptureEnCours() and self:GetCapRate() > 0 and self:GetCapRappel() < self:GetCapRate()
end

-- l'Execution court (concentration -> fin), sans avoir echoue
function SWEP:ExecutionEnCours(now)
    local d = self:GetExeDebut()
    return d > 0 and (now or CurTime()) < self:GetExeFin() and self:GetExeEchec() < d
end

function SWEP:PrimaryAttack()
    local ply, DG = self:GetOwner(), ARK_DAGUES
    if not IsValid(ply) or not DG then return end
    local now = CurTime()
    if now < self:GetNextPrimaryFire() then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end
    -- une dague au bout de sa chaine (Capture) ou le porteur dans son Execution : pas de Danse des chaines
    if self:ArkPorteurEntrave(ply) or self:CaptureEnCours() or self:ExecutionEnCours(now) then return end

    local k = DG.Prochain(self:GetCoup(), self:GetCoupDebut(), now)
    self:SetCoup(k)
    self:SetCoupDebut(now)
    self:SetNextPrimaryFire(now + DG.COUPS[k].suite * DG.Cadence())
    if SERVER and DG.Lancer then DG.Lancer(ply, self, k) end
end

-- Clic droit : rappeler la dague plantee (Capture esquivee), sauf quand un slot de technique est selectionne : le clic
-- droit le lance alors (convention de toutes les armes).
function SWEP:SecondaryAttack()
    local ply, DG = self:GetOwner(), ARK_DAGUES
    if not IsValid(ply) or not DG then return end
    if ply:GetNWInt("Ark_SelectedSlot", 0) ~= 0 then return end
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if SERVER and DG.Rappeler and self:DaguePlantee() then DG.Rappeler(ply, self) end
end

function SWEP:Think()
    self.BaseClass.Think(self)
    local DG = ARK_DAGUES
    if SERVER and DG and DG.Tic then DG.Tic(self) end
end

function SWEP:Holster()
    local DG = ARK_DAGUES
    if SERVER and DG and DG.Ranger then DG.Ranger(self) end
    return self.BaseClass.Holster(self)
end

function SWEP:OnRemove()
    local DG = ARK_DAGUES
    if SERVER and DG and DG.Ranger then DG.Ranger(self) end
end

function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() end

