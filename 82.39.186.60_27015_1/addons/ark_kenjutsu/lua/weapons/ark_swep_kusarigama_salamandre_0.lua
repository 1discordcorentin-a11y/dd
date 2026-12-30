-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_kusarigama_salamandre.lua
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

-- LES FAUCILLES DE LA SALAMANDRE (kenjutsu/kusarigama) : deux faucilles reliees par une longue chaine. L'arme ne
-- dessine rien elle-meme (cl_kusarigama.lua suit le porteur) et porte l'etat que tout le monde doit voir : le coup du
-- M1 et sa date (predits chez le porteur), le debut et la fin de Gorenougi (E, sv_sword_core -> sv_kusarigama.lua).
AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName = "Les faucilles de la salamandre"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_kusarigama/arkaia_kusarigama_faucille.mdl"
SWEP.ViewModel = "models/slayn/arkaia/arkaia_kusarigama/arkaia_kusarigama_faucille.mdl"
SWEP.Spawnable = false
SWEP.IsArkKenjutsu = true
SWEP.Damage = 48

-- Lu par le chargeur des armes (autorun) AVANT le module : ARK_KUSARIGAMA se lit a l'appel, jamais au chargement.
function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Coup")
    self:NetworkVar("Float", 0, "CoupDebut")
    self:NetworkVar("Float", 1, "EvDebut")
    self:NetworkVar("Float", 2, "EvFin")
end

-- Gorenougi en cours (du debut au retour de la faucille)
function SWEP:EventailEnCours(now)
    local d = self:GetEvDebut()
    return d > 0 and (now or CurTime()) < self:GetEvFin()
end

function SWEP:PrimaryAttack()
    local ply, KS = self:GetOwner(), ARK_KUSARIGAMA
    if not IsValid(ply) or not KS then return end
    local now = CurTime()
    if now < self:GetNextPrimaryFire() then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end
    if self:ArkPorteurEntrave(ply) or self:EventailEnCours(now) then return end

    local k = KS.Prochain(self:GetCoup(), self:GetCoupDebut(), now)
    self:SetCoup(k)
    self:SetCoupDebut(now)
    self:SetNextPrimaryFire(now + KS.COUPS[k].suite * KS.Cadence())
    if SERVER and KS.Lancer then KS.Lancer(ply, self, k) end
end

-- Clic droit : rien a lui (comme les dagues) ; avec un slot de technique selectionne, la barre le lance elle-meme.
function SWEP:SecondaryAttack() end

function SWEP:Think()
    self.BaseClass.Think(self)
    local KS = ARK_KUSARIGAMA
    if SERVER and KS and KS.Tic then KS.Tic(self) end
end

function SWEP:Holster()
    local KS = ARK_KUSARIGAMA
    if SERVER and KS and KS.Ranger then KS.Ranger(self) end
    return self.BaseClass.Holster(self)
end

function SWEP:OnRemove()
    local KS = ARK_KUSARIGAMA
    if SERVER and KS and KS.Ranger then KS.Ranger(self) end
end

function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() end

