-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/autorun/sh_ark_ermite.lua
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

ARK_ERMITE = ARK_ERMITE or {}
local E = ARK_ERMITE

E.PREFIXE = "ArkErm"
E.Techniques = E.Techniques or {}
E.NET_FX   = "ArkErm_Fx"
E.NET_ANIM = "ArkErm_Anim"
E.NET_CLONE = "ArkErm_Clone"
E.DOSSIER_SONS = "slayn/arkaia/arkaia_ermite_01/"

-- PRECACHE DES SYSTEMES DE PARTICULES. Au chargement du Lua, le jeu n'a pas encore initialise les
-- particules : un precache fait a ce moment repond « unknown particle system ». Les systemes sont donc
-- notes au chargement et precaches a InitPostEntity (regle du depot, CLAUDE.md §9) ; apres lui (fichier
-- recharge a chaud), tout de suite. COTE CLIENT SEULEMENT : les moteurs ne creent leurs effets que chez les
-- clients (messages ..._Fx) ; le serveur n'en lance aucun et repondait « unknown particle system » pour rien.
E.SYSTEMES_PRECACHE = E.SYSTEMES_PRECACHE or {}
function E.PrecacheSysteme(s)
    if SERVER or not isstring(s) or s == "" or E.SYSTEMES_PRECACHE[s] then return end
    E.SYSTEMES_PRECACHE[s] = true
    if E.PrecachePret then PrecacheParticleSystem(s) end
end
hook.Add("InitPostEntity", E.PREFIXE .. "_Precache", function()
    E.PrecachePret = true
    for s in pairs(E.SYSTEMES_PRECACHE) do PrecacheParticleSystem(s) end
end)

function E.Definir(code, def)
    code = string.lower(code)
    def.code = code
    E.Techniques[code] = def
    if def.pcf then
        game.AddParticles("particles/" .. def.pcf .. ".pcf")
    end
    for _, s in ipairs(def.systemes or {}) do E.PrecacheSysteme(s) end
    if SERVER then
        for _, f in ipairs(def.sons or {}) do util.PrecacheSound(E.DOSSIER_SONS .. code .. "/" .. f) end
        for _, m in ipairs(def.modeles or {}) do util.PrecacheModel(m) end
    end

    local SWEP = {
        Base = "weapon_base",
        PrintName = def.nom or code,
        Category = "Arkaïa - Ermite Crapaud",
        Spawnable = false,
        AdminOnly = true,
        Author = "Arkaïa",
        Instructions = "Clic gauche : " .. (def.nom or code),
        ViewModel = "models/weapons/c_arms.mdl",
        WorldModel = "",
        UseHands = false,
        DrawAmmo = false,
        HoldType = "normal",
        Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" },
        Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" },
        ArkErmiteCode = code,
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
    function SWEP:PreDrawViewModel() return true end
    function SWEP:DrawWorldModel() end
    function SWEP:DrawWorldModelTranslucent() end
    weapons.Register(SWEP, "weapon_ark_ermite_" .. code)
end

function E.CheminSon(code, f) return E.DOSSIER_SONS .. code .. "/" .. f end

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(E.NET_FX)
    util.AddNetworkString(E.NET_ANIM)
    util.AddNetworkString(E.NET_CLONE)
    AddCSLuaFile("ark_ermite/sh_proxy.lua")
    include("ark_ermite/sh_proxy.lua")
    include("ark_ermite/sv_moteur.lua")
    AddCSLuaFile("ark_ermite/cl_moteur.lua")
    AddCSLuaFile("ark_ermite/cl_proxy_anim.lua")
    AddCSLuaFile("ark_ermite/cl_crapauds.lua")
else
    include("ark_ermite/sh_proxy.lua")
    include("ark_ermite/cl_moteur.lua")
    include("ark_ermite/cl_proxy_anim.lua")
    include("ark_ermite/cl_crapauds.lua")
end

-- 08/12 (Lua envoye aux joueurs) : purement serveur (garde en tete), plus envoye ni inclus chez le client.
local SERVEUR_SEUL = { ["_reactions_hit.lua"] = true }
for _, f in ipairs(file.Find("ark_ermite/techniques/*.lua", "LUA") or {}) do
    if SERVER and not SERVEUR_SEUL[f] then AddCSLuaFile("ark_ermite/techniques/" .. f) end
    if SERVER or not SERVEUR_SEUL[f] then include("ark_ermite/techniques/" .. f) end
end

