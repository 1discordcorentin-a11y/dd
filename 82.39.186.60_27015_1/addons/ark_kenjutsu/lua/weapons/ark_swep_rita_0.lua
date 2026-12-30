-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_rita.lua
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

-- RITA, LA HACHE DIVINE (kenjutsu/rita) : une hache geante tenue d'une main. Coups lourds de hache (comboAnims de son
-- entree ARK_SWORD_CONFIG, pas l'enchainement commun du katana), degats portes par le soleil (plus forts a midi). Ses
-- techniques solaires (Soleil ardent, Armure solaire, Pression solaire) partent de la barre de techniques sans la ranger
-- (prefixe rita_). E : Charge & Fire, ou lacher le soleil chevauche, ou l'invulnerabilite de l'armure (sv_rita.lua).
-- Modele : « Escanor Axe "Rhitta" » par Yelcom (Sketchfab), CC-BY 4.0.
AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName = "Rita"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_rita/arkaia_rita.mdl"
SWEP.Spawnable = false
SWEP.IsArkKenjutsu = true
SWEP.Damage = 70
SWEP.ArkPrefixeTechniques = "rita_"

-- pas de coup pendant que le soleil ardent attend son ordre (le clic gauche le lance) ni pendant qu'on le chevauche
local function SoleilOccupe(ply)
    local s = SERVER and ply.ArkRita_Soleil or ply.ArkRita_SoleilCl
    if not IsValid(s) then return false end
    local e = s:GetEtat()
    return e <= s.ETATS.ATTENTE or e == s.ETATS.MONTURE
end

local SON = "slayn/arkaia/arkaia_rita/"
function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    if IsValid(ply) and SoleilOccupe(ply) then return end
    local avant = self.NextAttack
    self.BaseClass.PrimaryAttack(self)
    -- le souffle de la hache, quand un coup part vraiment
    if SERVER and IsValid(ply) and self.NextAttack ~= avant then
        if self.ComboIsFinisher then ply:EmitSound(SON .. "hache_lourd.wav", 85, 100, 1)
        else ply:EmitSound(SON .. "hache_coup_" .. math.random(1, 3) .. ".wav", 80, 100 + math.random(-4, 4), 0.95) end
    end
end

-- clic droit : seulement le lancement du slot de technique selectionne (gere par le menu de combat)
function SWEP:SecondaryAttack() end

-- les degats des coups suivent le soleil (ARK_RITA.Puissance : pleins a midi)
function SWEP:DoSlash(...)
    local m = self.ComboDmgMult or 1
    local p = ARK_RITA and ARK_RITA.Puissance and ARK_RITA.Puissance() or 1
    self.ComboDmgMult = m * p
    local a, b, c = self.BaseClass.DoSlash(self, ...)
    self.ComboDmgMult = m
    return a, b, c
end

