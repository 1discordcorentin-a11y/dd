-- oink.industries
-- lua source: addons/ark_combat/lua/weapons/ark_swep_poings.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--
-- LES POINGS — UNE ARME QUI NE FRAPPE PAS.
--
-- Elle n'existe que pour PORTER LA POSTURE. Le moteur d'animation choisit les
-- animations de deplacement d'apres la posture de l'arme tenue : sans arme en
-- main, il n'a rien a lire, et le mode combat en etait justement depourvu — le
-- joueur restait les mains vides, donc sans posture, et la cascade devait tout
-- decider en dur. C'est ce detour qui rendait les transitions cassantes.
--
-- ELLE NE TOUCHE A RIEN D'AUTRE. Les coups partent de la capture de touche
-- (ark_melee), pas de l'arme : les deux tirs sont donc volontairement vides, et
-- la touche continue son chemin comme avant. On ne la lache pas, on ne la voit
-- pas dans l'inventaire, et elle ne se dessine pas.

AddCSLuaFile()

SWEP.PrintName = "Poings"
SWEP.Author    = "Arkaïa"
SWEP.Category  = "Arkaïa"

SWEP.Spawnable      = false
SWEP.AdminSpawnable = false

SWEP.Base      = "weapon_base"
SWEP.Slot      = 0
SWEP.SlotPos   = 0
SWEP.DrawAmmo  = false
SWEP.DrawCrosshair = true

-- Le moteur initialise une animation au Give : il lui faut un modèle valide,
-- même pour une arme invisible. PreDrawViewModel masque ce modèle interne.
SWEP.ViewModel  = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands   = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- Marqueur : les nettoyages d'armes du mode combat s'en servent pour la
-- retirer sans avoir a connaitre son nom de classe.
SWEP.ArkIsPoings = true

function SWEP:Initialize()
    self:PoserPosture()
end

function SWEP:Deploy()
    self:PoserPosture()
    return true
end

-- La posture suit la classe. Relue au deploiement ET par le Think : un joueur
-- qui change de classe ou de nature en plein mode combat doit changer de garde
-- sans avoir a ranger son arme.
function SWEP:PoserPosture()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    local voulue = (ARK_PostureDe and ARK_PostureDe(ply)) or "ark-posture-defaut"
    if self._arkPosture ~= voulue then
        self._arkPosture = voulue
        self:SetHoldType(voulue)
    end
end

function SWEP:Think()
    -- Deux fois par seconde : la classe ne change pas plus vite, et ce Think
    -- tourne pour chaque porteur.
    local now = CurTime()
    if (self._arkProchainCheck or 0) > now then return end
    self._arkProchainCheck = now + 0.5

    self:PoserPosture()
end

-- Les coups appartiennent a la capture de touche, pas a l'arme.
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

-- Ni lachable, ni visible.
function SWEP:CanBeDropped() return false end

if CLIENT then
    function SWEP:PreDrawViewModel() return true end
    function SWEP:DrawWorldModel() end
    function SWEP:DrawWorldModelTranslucent() end
    function SWEP:DrawHUD() end
end

