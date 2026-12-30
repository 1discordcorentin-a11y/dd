-- oink.industries
-- lua source: addons/ark_minato/lua/autorun/sh_ark_minato.lua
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

ARK_MINATO = ARK_MINATO or {}
local E = ARK_MINATO

E.PREFIXE = "ArkMin"
E.Techniques = E.Techniques or {}
E.NET_FX   = "ArkMin_Fx"
E.NET_ANIM = "ArkMin_Anim"
E.NET_CLONE = "ArkMin_Clone"
E.NET_MAIN = "ArkMin_Main"
E.DOSSIER_SONS = "slayn/arkaia/arkaia_minato/"

function E.Definir(code, def)
    code = string.lower(code)
    def.code = code
    E.Techniques[code] = def
    if def.pcf then
        game.AddParticles("particles/" .. def.pcf .. ".pcf")
    end
    for _, s in ipairs(def.systemes or {}) do ARK_AA.PrecacheSysteme(s) end
    if SERVER then
        for _, f in ipairs(def.sons or {}) do util.PrecacheSound(E.DOSSIER_SONS .. code .. "/" .. f) end
        for _, m in ipairs(def.modeles or {}) do util.PrecacheModel(m) end
    end

    local SWEP = {
        Base = "weapon_base",
        PrintName = def.nom or code,
        Category = "Arkaïa - Minato",
        Spawnable = false,
        AdminOnly = true,
        Author = "Arkaïa",
        Instructions = def.instructions or ("Clic gauche : " .. (def.nom or code)),
        ViewModel = "models/weapons/c_arms.mdl",
        WorldModel = "",
        UseHands = false,
        DrawAmmo = false,
        HoldType = "normal",
        Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" },
        Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" },
        ArkMinatoCode = code,
    }
    function SWEP:Initialize() self:SetHoldType("normal") end
    local function Action(self, quoi)
        local ow = self:GetOwner()
        local c = IsValid(ow) and ow[E.PREFIXE]
        if c and c.code == code and def.Action then
            if not c.fini then def.Action(c, quoi) end
            return true
        end
        return false
    end
    function SWEP:PrimaryAttack()
        if not IsFirstTimePredicted() then return end
        self:SetNextPrimaryFire(CurTime() + 0.3)
        if SERVER and not Action(self, "primaire") then E.Lancer(self:GetOwner(), code) end
    end
    function SWEP:SecondaryAttack()
        if not IsFirstTimePredicted() then return end
        self:SetNextSecondaryFire(CurTime() + 0.3)
        if SERVER and not Action(self, "secondaire") and def.Secondaire then def.Secondaire(self:GetOwner()) end
    end
    function SWEP:Reload()

        if SERVER and def.Rappel and (self.ArkMinR or 0) < CurTime() then
            self.ArkMinR = CurTime() + 0.3
            local ow = self:GetOwner()
            if IsValid(ow) then def.Rappel(ow) end
            return
        end
        if SERVER and def.Mode and (self.ArkMinR or 0) < CurTime() then
            self.ArkMinR = CurTime() + 0.3
            local ow = self:GetOwner()
            if IsValid(ow) and def.Mode(ow, E.Config(code)) then E.Lancer(ow, code) end
        end
    end
    function SWEP:Holster()
        if SERVER then
            local ow = self:GetOwner()
            local c = IsValid(ow) and ow[E.PREFIXE]
            if c and (c.gel or (c.code == code and def.fin_arme)) then E.Annuler(ow, "arme") end
        end
        return true
    end
    function SWEP:OnRemove()
        if SERVER and IsValid(self:GetOwner()) then E.Annuler(self:GetOwner(), "arme retiree") end
    end
    function SWEP:PreDrawViewModel() return true end
    function SWEP:DrawWorldModel() end
    function SWEP:DrawWorldModelTranslucent() end
    weapons.Register(SWEP, "weapon_ark_minato_" .. code)
end

function E.CheminSon(code, f) return E.DOSSIER_SONS .. code .. "/" .. f end

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(E.NET_FX)
    util.AddNetworkString(E.NET_ANIM)
    util.AddNetworkString(E.NET_CLONE)
    util.AddNetworkString(E.NET_MAIN)
    AddCSLuaFile("ark_minato/sh_proxy.lua")
    include("ark_minato/sh_proxy.lua")
    include("ark_minato/sv_moteur.lua")
    AddCSLuaFile("ark_minato/cl_moteur.lua")
    AddCSLuaFile("ark_minato/cl_proxy_anim.lua")
    AddCSLuaFile("ark_minato/cl_main.lua")
else
    include("ark_minato/sh_proxy.lua")
    include("ark_minato/cl_moteur.lua")
    include("ark_minato/cl_proxy_anim.lua")
    include("ark_minato/cl_main.lua")
end

-- 08/12 (Lua envoye aux joueurs) : purement serveur (garde en tete), plus envoye ni inclus chez le client.
local SERVEUR_SEUL = { ["_reactions_hit.lua"] = true, ["_arrivee_sure.lua"] = true }
for _, f in ipairs(file.Find("ark_minato/techniques/*.lua", "LUA") or {}) do
    if SERVER and not SERVEUR_SEUL[f] then AddCSLuaFile("ark_minato/techniques/" .. f) end
    if SERVER or not SERVEUR_SEUL[f] then include("ark_minato/techniques/" .. f) end
end

