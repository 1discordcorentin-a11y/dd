-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_piece_avarice.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
-- LA PIECE D'AVARICE (kenjutsu/piece) : une piece d'or tenue entre le pouce et l'index.
--   clic gauche   pile ou face (kenjutsu/piece/sv_piece.lua : tirage et annonce ; cl_piece.lua : vol et bras)
--   clic droit    lancer une piece a qui l'on vise, ou au sol (entite ark_piece_avarice, ramassable avec E) ;
--                 quand un slot de technique est selectionne, le clic droit le lance
-- Elle ne frappe pas. Rangee, elle est dans la poche : rien au dos ni a la ceinture.
AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
-- Ses clics font autre chose que frapper : pas d'enchainement ni de garde classiques.
SWEP.ArkClassicKenjutsu = false
SWEP.PrintName = "Pièce d'Avarice"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_piece_avarice/arkaia_piece_avarice.mdl"
SWEP.Spawnable = false
SWEP.IsArkKenjutsu = true
SWEP.Damage = 0
SWEP.ModelScale = 1

-- Placement d'origine dans la main droite (repere de l'os), trouve au banc ; l'editeur de position le remplace.
SWEP.HandOffsetForward = 3.3
SWEP.HandOffsetRight = 0.3
SWEP.HandOffsetUp = -1.7
SWEP.HandRotRight = 0
SWEP.HandRotUp = 0
SWEP.HandRotForward = 90

function SWEP:SetupDataTables()
    -- debut du dernier pile ou face (0 = aucun), son resultat (1 face, 2 pile) et son numero : le vol se rejoue
    -- chez chaque client a partir de ces trois valeurs
    self:NetworkVar("Float", 0, "LancerT")
    self:NetworkVar("Int", 0, "LancerRes")
    self:NetworkVar("Int", 1, "LancerNo")
    -- dernier jet d'une piece
    self:NetworkVar("Float", 1, "JetT")
end

function SWEP:Initialize()
    self.BaseClass.Initialize(self)
    self:SetHoldType("normal")
end

local function PI() return ARK_PIECE end

function SWEP:PrimaryAttack()
    local ply, P = self:GetOwner(), PI()
    if not IsValid(ply) or not P then return end
    if not ply:GetNWBool("InKenjutsu", false) or self:ArkPorteurEntrave(ply) then return end
    if P.Occupee(self) then return end
    self:SetNextPrimaryFire(CurTime() + P.Num("lancer_delai"))
    self:SetNextSecondaryFire(CurTime() + P.DureeLancer())
    if SERVER then P.Lancer(ply, self) end
end

function SWEP:SecondaryAttack()
    local ply, P = self:GetOwner(), PI()
    if not IsValid(ply) or not P then return end
    if ply:GetNWInt("Ark_SelectedSlot", 0) ~= 0 then return end
    if not ply:GetNWBool("InKenjutsu", false) or self:ArkPorteurEntrave(ply) then return end
    if P.Occupee(self) then return end
    self:SetNextSecondaryFire(CurTime() + P.Num("jete_delai"))
    self:SetNextPrimaryFire(CurTime() + math.min(P.Num("jete_delai"), 0.8))
    if SERVER then P.Jeter(ply, self) end
end

function SWEP:Reload()
end

if CLIENT then
    function SWEP.ArkPoseMain(pos, ang, t)
        pos = pos + ang:Forward() * t.HandOffsetForward
                  + ang:Right() * t.HandOffsetRight
                  + ang:Up() * t.HandOffsetUp
        ang:RotateAroundAxis(ang:Right(), t.HandRotRight)
        ang:RotateAroundAxis(ang:Up(), t.HandRotUp)
        ang:RotateAroundAxis(ang:Forward(), t.HandRotForward)
        return pos, ang
    end

    function SWEP:DrawWorldModel()
        local P = PI()
        if P and P.Dessiner then
            P.Dessiner(self)
        else
            self:DrawModel()
        end
    end
end

