-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_pilon.lua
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

-- LE PILON DE POULET (kenjutsu/pilon) : un gros pilon de viande tenu par l'os, d'une main.
--   clic gauche   on tape avec : coups courts (comboAnims de son entree ARK_SWORD_CONFIG), degats modestes, bruit de
--                 viande ; pas l'enchainement commun du katana
--   clic droit    on mange : le pilon monte a la bouche, une bouchee, on grossit (sv_pilon.lua) ; infini, une bouchee
--                 toutes les bouchee_delai secondes. Quand un slot de technique est selectionne, le clic droit le lance.
-- Modele : « Chicken Leg » de Quaternius (Poly Pizza), CC0.
AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName = "Pilon de poulet"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_pilon/arkaia_pilon.mdl"
SWEP.Spawnable = false
SWEP.IsArkKenjutsu = true
SWEP.Damage = 8

function SWEP:SetupDataTables()
    -- instant du debut de la derniere bouchee (0 = aucune) : le geste se rejoue chez tous a partir de lui
    self:NetworkVar("Float", 0, "BoucheeT")
end

local function PI() return ARK_PILON end

-- pas de coup pendant qu'on mange
function SWEP:PrimaryAttack()
    local ply, P = self:GetOwner(), PI()
    if not IsValid(ply) or not P then return end
    if P.Mange(self) then return end
    local avant = self.NextAttack
    self.BaseClass.PrimaryAttack(self)
    if SERVER and self.NextAttack ~= avant then
        ply:EmitSound(P.SONS.vent, 70, 105 + math.random(-6, 6), 0.8)
    end
end

function SWEP:SecondaryAttack()
    local ply, P = self:GetOwner(), PI()
    if not IsValid(ply) or not P then return end
    if ply:GetNWInt("Ark_SelectedSlot", 0) ~= 0 then return end
    if not ply:GetNWBool("InKenjutsu", false) or self:ArkPorteurEntrave(ply) then return end
    if CurTime() < (self.NextAttack or 0) then return end
    local t = self:GetBoucheeT()
    if t > 0 and CurTime() < t + P.Num("bouchee_delai") then return end
    -- le serveur garde aussi le delai par joueur (une arme rangee puis ressortie repart a zero)
    if SERVER and P.BoucheePermise and not P.BoucheePermise(ply) then return end
    self:SetBoucheeT(CurTime())
    self:SetNextSecondaryFire(CurTime() + P.Num("bouchee_delai"))
    -- pas de coup avant la fin du geste
    self.NextAttack = math.max(self.NextAttack or 0, CurTime() + P.Num("bouchee_duree") * 0.85)
    if SERVER and P.Bouchee then P.Bouchee(ply, self) end
end
-- le bruit du coup qui touche : `sounds` de l'entree ARK_SWORD_CONFIG (viande molle, HL2), joue par la base

if CLIENT then
    -- A LA BOUCHEE, LE PILON PENCHE VERS LA BOUCHE. L'emote leve le poing jusqu'au menton ; tenu droit, le pilon
    -- mettait la viande a la tempe (banc 27/11). Pendant le geste, le reglage de main (perso, staff ou defaut) est
    -- tourne autour de l'os de la main : `bouchee_penche_y` degres autour de la normale de la paume, `bouchee_penche_x`
    -- autour de l'axe des doigts, dosage P.Penche (0 -> 1 -> 0). Autour de la prise : l'os reste dans le poing.
    -- Le dessin reste celui de la base : son accesseur de reglage est enveloppe le temps d'UN dessin. Objets reutilises
    -- (zero allocation par image) ; les objets du cache de la base ne sont jamais modifies.
    local POS, ANG = Vector(), Angle()
    local AXE_X, AXE_Y = Vector(1, 0, 0), Vector(0, 1, 0)
    local origine, dosage, PP = nil, 0, nil
    local function MainPenchee(o, ply, itemID, vMin)
        local pos, ang, s = origine(o, ply, itemID, vMin)
        if not pos or dosage <= 0 then return pos, ang, s end
        POS:Set(pos)
        ANG:Set(ang)
        ANG:RotateAroundAxis(AXE_Y, dosage * PP.Num("bouchee_penche_y"))
        ANG:RotateAroundAxis(AXE_X, dosage * PP.Num("bouchee_penche_x"))
        return POS, ANG, s
    end

    function SWEP:DrawWorldModel(flags)
        local P, O = PI(), ArkSwordOffsets
        local k = P and P.Penche and P.Penche(self) or 0
        if k <= 0 or not O or not O.GetEffectiveHand then return self.BaseClass.DrawWorldModel(self, flags) end
        origine, dosage, PP = O.GetEffectiveHand, k, P
        O.GetEffectiveHand = MainPenchee
        local ok, err = pcall(self.BaseClass.DrawWorldModel, self, flags)
        O.GetEffectiveHand = origine
        dosage = 0
        if not ok then ErrorNoHalt(tostring(err) .. "\n") end
    end
end

