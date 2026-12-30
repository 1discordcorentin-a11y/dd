-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_chastiefol.lua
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

-- CHASTIEFOL (kenjutsu/chastiefol) : la lance ne se tient pas en main. L'arme ne dessine rien elle-meme (le rendu suit
-- le porteur, rangee ou degainee, cl_chastiefol.lua) et porte l'etat que tout le monde doit voir : le coup en cours et
-- sa date, le vol de la Lance spirituelle (depart, point d'arrivee, heures), la Proliferation (heure, cible, point
-- vise, nombre de lames, fin). Coup et date sont predits chez le porteur : son coup part sans attendre le serveur.
AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
-- Cinq coups a elle : pas d'enchainement classique, pas de garde ni de degainage en main.
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName = "Chastiefol"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_chastiefol/arkaia_chastiefol.mdl"
SWEP.ViewModel = "models/slayn/arkaia/arkaia_chastiefol/arkaia_chastiefol.mdl"
SWEP.Spawnable = false
SWEP.IsArkKenjutsu = true
SWEP.Damage = 52

-- Ce fichier est lu par le chargeur des armes (autorun), AVANT le module de la lance : ARK_CHASTIEFOL se lit a
-- l'appel, jamais au chargement.
function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Coup")
    self:NetworkVar("Int", 1, "ProlifNombre")
    self:NetworkVar("Int", 2, "ProlifGraine")
    self:NetworkVar("Float", 0, "CoupDebut")
    self:NetworkVar("Float", 1, "LancerT")
    self:NetworkVar("Float", 2, "LancerArrivee")
    self:NetworkVar("Float", 3, "ProlifDebut")
    self:NetworkVar("Float", 4, "ProlifFin")
    self:NetworkVar("Float", 5, "VolDebut")
    self:NetworkVar("Float", 6, "VolFin")
    -- sur la monture : la part de vitesse que les ralentissements du porteur retirent (0 = aucune), posee par le
    -- serveur, lue par le pilotage predit (SetupMove de sh_chastiefol.lua)
    self:NetworkVar("Float", 7, "MontureFrein")
    self:NetworkVar("Vector", 0, "LancerDepart")
    self:NetworkVar("Vector", 1, "LancerFin")
    self:NetworkVar("Vector", 2, "ProlifPoint")
    self:NetworkVar("Vector", 3, "VolPos")
    self:NetworkVar("Vector", 4, "VolDir")
    self:NetworkVar("Entity", 0, "ProlifCible")
end

-- la Proliferation est partie et la lance ne s'est pas encore reformee
function SWEP:ProlifEnCours()
    local d = self:GetProlifDebut()
    return d > 0 and self:GetProlifFin() < d
end

-- la Lance spirituelle vole ou n'est pas encore revenue
function SWEP:LancerEnCours()
    local CH = ARK_CHASTIEFOL
    local t = self:GetLancerT()
    if t <= 0 or not CH then return false end
    return CurTime() < self:GetLancerArrivee() + (CH.Plantee() + CH.Retour()) * CH.Cadence()
end

-- le Vol libre : la lance pilotee a la souris n'est pas encore revenue a l'epaule
function SWEP:VolEnCours()
    local d = self:GetVolDebut()
    return d > 0 and self:GetVolFin() < d
end

function SWEP:VolPret(now)
    local CH = ARK_CHASTIEFOL
    if not CH or self:VolEnCours() then return false end
    local f = self:GetVolFin()
    return f <= 0 or now >= f + CH.Num(CH.Cfg(), "vol_recharge", 10)
end

function SWEP:PrimaryAttack()
    local ply, CH = self:GetOwner(), ARK_CHASTIEFOL
    if not IsValid(ply) or not CH then return end
    local now = CurTime()
    if now < self:GetNextPrimaryFire() then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end
    -- pendant le vol, le clic gauche tenu donne l'elan (sv_chastiefol.lua) : pas de coup ; sur la monture, la lance
    -- est sous les pieds
    if self:VolEnCours() or CH.Monte(ply) then return end
    if self:ArkPorteurEntrave(ply) or self:ProlifEnCours() or self:LancerEnCours() then return end
    -- clic droit tenu + clic gauche : la lance part en Vol libre (comme la touche du dupe d'origine)
    if ply:KeyDown(IN_ATTACK2) and ply:GetNWInt("Ark_SelectedSlot", 0) == 0 and self:VolPret(now) then
        self:SetNextPrimaryFire(now + 0.4)
        if SERVER and CH.Piloter then CH.Piloter(ply, self) end
        return
    end

    local k = CH.Prochain(self:GetCoup(), self:GetCoupDebut(), now)
    self:SetCoup(k)
    self:SetCoupDebut(now)
    self:SetNextPrimaryFire(now + CH.COUPS[k].suite * CH.Cadence())
    if SERVER and CH.Lancer then CH.Lancer(ply, self, k) end
end

-- Clic droit tenu : la parade (la lance tournoie devant le porteur, sv_chastiefol.lua), sauf quand un slot de
-- technique est selectionne : le clic droit le lance alors.
function SWEP:SecondaryAttack()
    local ply, CH = self:GetOwner(), ARK_CHASTIEFOL
    if not IsValid(ply) or not CH then return end
    if ply:GetNWInt("Ark_SelectedSlot", 0) ~= 0 then return end
    if not ply:GetNWBool("InKenjutsu", false) or self:ArkPorteurEntrave(ply) or CH.Monte(ply) then return end
    if SERVER and CH.Parade then CH.Parade(ply, self, true) end
end

function SWEP:Think()
    self.BaseClass.Think(self)
    local CH = ARK_CHASTIEFOL
    if CH and CH.PostureVol then CH.PostureVol(self) end
    if SERVER and CH and CH.Tic then CH.Tic(self) end
end

-- rangee puis ressortie, l'arme est neuve : la recharge du Vol libre est gardee par le porteur
function SWEP:Deploy()
    local ply = self:GetOwner()
    if SERVER and IsValid(ply) and ply.ArkChastiefol_VolFin and self:GetVolFin() <= 0 and self:GetVolDebut() <= 0 then
        self:SetVolFin(ply.ArkChastiefol_VolFin)
    end
    return self.BaseClass.Deploy(self)
end

function SWEP:Holster()
    local CH = ARK_CHASTIEFOL
    if SERVER and CH and CH.Ranger then CH.Ranger(self) end
    return self.BaseClass.Holster(self)
end

function SWEP:OnRemove()
    local CH = ARK_CHASTIEFOL
    if SERVER and CH and CH.Ranger then CH.Ranger(self) end
end

function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() end

