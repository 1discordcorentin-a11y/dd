-- oink.industries
-- lua source: addons/ark_minato/lua/weapons/weapon_ark_minato_kunai.lua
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

-- KUNAI DU DIEU DE LA FOUDRE : l'arme de la categorie Hiraishin.
--
-- Un objet d'arme comme les autres (sh_items.lua, `kunai_dieu_foudre`) : en main,
-- degaine en mode combat par la touche du kenjutsu. Ses clics ne sont pas ceux d'une
-- lame (ArkClassicKenjutsu = false, comme la Bubulle ou l'Eventail) :
--   clic gauche : l'enchainement au corps a corps (moteur ARK_AA, style Minato) ;
--   clic droit  : lancer un kunai, par la porte des techniques (sub_minato_kunai) ;
--   E           : se teleporter sur le kunai vise (sub_minato_kunai_tp, kunai_dieu_foudre.lua) ;
--   R           : ramasser le kunai proche (kunai_dieu_foudre.lua).
-- Le kunai en main et les postures suivent toute arme dont la classe commence par
-- weapon_ark_minato_ (_kunai_main.lua, _posture.lua). Les techniques restent a apprendre :
-- sans elles, l'arme ne donne que l'enchainement. Equilibrage : ARK_SWORD_CONFIG.Swords.

AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.ArkClassicKenjutsu = false
SWEP.IsArkKenjutsu = true
SWEP.ArkMinatoArme = true
-- Les techniques de la categorie se lancent arme en main, sans la rengainer
-- (sv_combat_menu.lua, porte des techniques).
SWEP.ArkPrefixeTechniques = "sub_minato_"

SWEP.PrintName = "Kunai du Dieu de la Foudre"
SWEP.Category = "Arkaïa - Minato"
SWEP.Instructions = "Clic gauche : enchaînement · clic droit : lancer un kunai · E : téléportation · R : ramasser"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_hirai/minato/kunai_hiraishin.mdl"
SWEP.UseHands = false
SWEP.DrawCrosshair = true

local STYLE = "Minato"
local JID_KUNAI = "sub_minato_kunai"

function SWEP:Initialize()
    self.BaseClass.Initialize(self)
    self:SetHoldType("knife")
end

function SWEP:Deploy()
    local ply = self:GetOwner()
    if not IsValid(ply) then return true end
    if not ply:GetNWBool("InKenjutsu", false) then return false end
    if SERVER and ARK_AA and ARK_AA.ChoisirStyle and ply:GetNW2String("ArkAA_Style", "") ~= STYLE then
        ARK_AA.ChoisirStyle(ply, STYLE, 1)
    end
    return true
end

local function EnTechnique(ply)
    local c = ARK_MINATO and ply[ARK_MINATO.PREFIXE]
    return c ~= nil and not c.fini
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.05)
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or not ARK_AA or not ARK_AA.Attaquer then return end
    if self:ArkPorteurEntrave(ply) or ply.Ark_IsCasting or EnTechnique(ply) then return end
    if ply:GetNW2String("ArkAA_Style", "") ~= STYLE then ARK_AA.ChoisirStyle(ply, STYLE, 1) end
    ARK_AA.Attaquer(ply)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or self:ArkPorteurEntrave(ply) then return end
    local appris = ARK_GetSubJutsuLevel and tonumber(ARK_GetSubJutsuLevel(ply, JID_KUNAI)) or 0
    if appris < 1 then
        if ARK_MINATO and ARK_MINATO.KDF_Refus then ARK_MINATO.KDF_Refus(ply, 6) end
        return
    end
    if ARK_DeclencherTechniqueDirecte then ARK_DeclencherTechniqueDirecte(ply, JID_KUNAI) end
end

-- R et E sont lus par la technique du kunai (KeyPress) : l'arme n'y fait rien.
function SWEP:Reload() end

-- Le kunai en main est dessine par _kunai_main.lua, sur le corps visible (joueur ou proxy).
function SWEP:PreDrawViewModel() return true end
function SWEP:DrawWorldModel() end

if CLIENT then
    local FOND = Color(0, 0, 0, 170)
    local PLEIN, VIDE = Color(240, 200, 60), Color(200, 60, 50)

    -- Endurance de l'enchainement (moteur ARK_AA) : la barre n'apparait que quand elle n'est
    -- pas pleine, juste au-dessus du bandeau des kunai.
    function SWEP:DrawHUD()
        if _G.ARK_ECRAN_VIDE then return end   -- écran vide (F6)
        local ply = self:GetOwner()
        if not IsValid(ply) or not ARK_AA or not ARK_AA.Endurance then return end
        local E = ARK_AA.Config.ENDURANCE
        local endu = ARK_AA.Endurance(ply)
        if endu >= E.max then return end
        local sw, sh = ScrW(), ScrH()
        local w = math.floor(sh * 0.18)
        local x, y = math.floor(sw * 0.5 - w * 0.5), math.floor(sh * 0.84) - 16
        surface.SetDrawColor(FOND)
        surface.DrawRect(x - 1, y - 1, w + 2, 6)
        surface.SetDrawColor(endu >= E.cout and PLEIN or VIDE)
        surface.DrawRect(x, y, math.floor(w * math.Clamp(endu / E.max, 0, 1)), 4)
    end
end

