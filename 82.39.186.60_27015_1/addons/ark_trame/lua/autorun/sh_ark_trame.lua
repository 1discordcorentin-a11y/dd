-- oink.industries
-- lua source: addons/ark_trame/lua/autorun/sh_ark_trame.lua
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

ARK_MATATABI = ARK_MATATABI or {}
local E = ARK_MATATABI

E.PREFIXE = "ArkMatatabi"
E.Techniques = E.Techniques or {}
E.NET_FX    = "ArkMatatabi_Fx"
E.NET_ANIM  = "ArkMatatabi_Anim"
E.NET_CLONE = "ArkMatatabi_Clone"
E.DOSSIER_SONS = "slayn/arkaia/arkaia_matatabi/"

E.ANIMS_PROXY = E.ANIMS_PROXY or {}
E.SONS_ANIMS  = E.SONS_ANIMS or {}
E.SONS_TECH   = E.SONS_TECH or {}
E.RDL_SYSTEMES = E.RDL_SYSTEMES or {}
-- 09/12 (FPS) : coupe-circuit des effets lointains des moteurs kuchi, saiken et trame (cl_moteur.lua, API ark_nv2/cl_vue.lua) ;
-- meme convar pour les trois, creee des deux cotes (repliquee) : 1 = loin et derriere la vue : courts non crees, longs differes ;
-- 0 = comme avant (ark_nv2_fx_loin 0 coupe aussi).
CreateConVar("ark_moteurs_fx_loin", "1", { FCVAR_REPLICATED }, "Moteurs kuchi, saiken, trame : effets poses au monde a plus de 3 000 u et derriere la vue : courts non crees, longs differes (1) ; crees comme avant (0)", 0, 1)

function E.AjouterAnims(mdl, seqs)
    for seq, i in pairs(seqs) do
        i.mdl = mdl
        E.ANIMS_PROXY[seq] = i
    end
    if SERVER then util.PrecacheModel(mdl) end
end

function E.AjouterSons(tech, t)
    for seq, reps in pairs(t) do
        E.SONS_ANIMS[seq] = reps
        E.SONS_TECH[seq] = tech
        if SERVER then for _, r in ipairs(reps) do util.PrecacheSound(E.DOSSIER_SONS .. tech .. "/" .. r.son) end end
    end
end

function E.Definir(code, def)
    code = string.lower(code)
    def.code = code
    E.Techniques[code] = def
    if def.pcf then game.AddParticles("particles/" .. def.pcf .. ".pcf") end
    for _, s in ipairs(def.systemes or {}) do PrecacheParticleSystem(s) end
    if SERVER then
        for _, f in ipairs(def.sons or {}) do util.PrecacheSound(E.DOSSIER_SONS .. (def.dossier_sons or code) .. "/" .. f) end
        for _, m in ipairs(def.modeles or {}) do util.PrecacheModel(m) end
    end

    local SWEP = {
        Base = "weapon_base",
        PrintName = "Matatabi",
        Category = "Arkaïa",
        Spawnable = false,
        AdminOnly = true,
        Author = "Arkaïa",
        Instructions = "",
        ViewModel = "",
        WorldModel = "",
        UseHands = false,
        DrawAmmo = false,
        HoldType = "normal",
        Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" },
        Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" },
        ArkMatatabiCode = code,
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
        if SERVER then Action(self, "secondaire") end
    end

    function SWEP:CalcView(ply, pos, ang, fov)
        if def.CalcView then
            local o, a, f = def.CalcView(ply, pos, ang, fov)
            if o then return o, a, f end
        end
        return pos, ang, fov
    end
    function SWEP:Reload() end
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
    function SWEP:DrawWorldModel() end
    weapons.Register(SWEP, "weapon_ark_matatabi_" .. code)
end

function E.CheminSon(code, f) return E.DOSSIER_SONS .. code .. "/" .. f end

local function Charger(dossier)
    for _, f in ipairs(file.Find("ark_trame/" .. dossier .. "/*.lua", "LUA") or {}) do
        if SERVER then AddCSLuaFile("ark_trame/" .. dossier .. "/" .. f) end
        include("ark_trame/" .. dossier .. "/" .. f)
    end
end

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(E.NET_FX)
    util.AddNetworkString(E.NET_ANIM)
    util.AddNetworkString(E.NET_CLONE)
    AddCSLuaFile("ark_trame/sh_proxy.lua")
    include("ark_trame/sh_proxy.lua")
    include("ark_trame/sv_moteur.lua")
    AddCSLuaFile("ark_trame/cl_moteur.lua")
    AddCSLuaFile("ark_trame/cl_proxy_anim.lua")
    AddCSLuaFile("ark_trame/sh_rangs.lua")
    include("ark_trame/sh_rangs.lua")
else
    include("ark_trame/sh_proxy.lua")
    include("ark_trame/cl_moteur.lua")
    include("ark_trame/cl_proxy_anim.lua")
    include("ark_trame/sh_rangs.lua")
end

Charger("donnees")
Charger("anims")
Charger("sons")
Charger("techniques")

