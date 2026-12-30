-- oink.industries
-- lua source: addons/ark_minato/lua/weapons/weapon_ark_aa.lua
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

SWEP.PrintName = "Auto-attaques (test)"
SWEP.Category = "Arkaïa"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 0

SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}

function SWEP:Initialize()
    self:SetHoldType("fist")
end

function SWEP:Think()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    local armes = ARK_AA.Config.ARMES[ply:GetNW2String("ArkAA_Style", ARK_AA.Config.STYLE_DEFAUT)]
    local tenue = armes and armes.prise or "fist"
    if self:GetHoldType() ~= tenue then self:SetHoldType(tenue) end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.05)
    if SERVER then ARK_AA.Attaquer(self:GetOwner()) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if CLIENT then return end
    local ply = self:GetOwner()
    local l = table.GetKeys(ARK_AA.Styles)
    table.sort(l)
    local i = table.KeyFromValue(l, ARK_AA.Etat(ply).style) or 0
    local style = l[i % #l + 1]
    ARK_AA.ChoisirStyle(ply, style, 1)
    ply:ChatPrint("Style : " .. style)
end

function SWEP:Reload()
    if CLIENT or (self.ProchainStade or 0) > CurTime() then return end
    self.ProchainStade = CurTime() + 0.4
    local ply = self:GetOwner()
    local s = ARK_AA.Etat(ply)
    local conf = ARK_AA.Styles[s.style] or {}
    local stade = conf[s.stade + 1] and s.stade + 1 or 1
    ARK_AA.ChoisirStyle(ply, s.style, stade)
    ply:ChatPrint("Style : " .. s.style .. ", stade " .. stade)
end

if CLIENT then
    function SWEP:DrawHUD()
        if _G.ARK_ECRAN_VIDE then return end   -- écran vide (F6)
        local ply = self:GetOwner()
        if not IsValid(ply) then return end
        local txt = string.format("%s · stade %d", ply:GetNW2String("ArkAA_Style", ARK_AA.Config.STYLE_DEFAUT), ply:GetNW2Int("ArkAA_Stade", 1))
        draw.SimpleTextOutlined(txt, "DermaLarge", ScrW() / 2, ScrH() - 130, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
        draw.SimpleTextOutlined("clic gauche : combo · clic droit : style · R : stade", "DermaDefault", ScrW() / 2, ScrH() - 100, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)

        local E = ARK_AA.Config.ENDURANCE
        local r = math.Clamp(ARK_AA.Endurance(ply) / E.max, 0, 1)
        local w, x, y = 220, ScrW() / 2 - 110, ScrH() - 86
        surface.SetDrawColor(0, 0, 0, 170)
        surface.DrawRect(x - 1, y - 1, w + 2, 8)
        surface.SetDrawColor(r * E.max >= E.cout and Color(240, 200, 60) or Color(200, 60, 50))
        surface.DrawRect(x, y, w * r, 6)
    end
end

