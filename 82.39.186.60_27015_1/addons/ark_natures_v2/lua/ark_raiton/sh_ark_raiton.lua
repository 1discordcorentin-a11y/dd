-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/sh_ark_raiton.lua
-- Raiton (Arkaia) -> prototype local : noyau partage.
--
-- RACCORDEMENT ARKAIA (natures V2, 04/12/2026). Ce fichier n'est plus dans autorun/ : le socle des natures V2
-- (autorun/!sh_ark_natures_v2.lua) le charge en modes 1 et 2 seulement. Retouches du kit, toutes marquees « Arkaia » :
--   · pas d'arme : Definir n'enregistre plus de SWEP (E.ARMES). Le depart passe par la barre de combat ;
--   · cibles, identifiant de degats et paiement (chakra, recharge) delegues a des crochets que remplit
--     ark_nv2/raccords/sv_raiton.lua (E.CibleValide, E.IdJutsu, E.Payer) ;
--   · commandes de banc (lancer gratuit) coupees (E.COMMANDES_BANC) ;
--   · Kirin : chargement d'arkaia_storm_kirin retire (jamais affiche).
-- Le rendu (effets, animations, sons) n'est pas touche.
-- Moteur repris du kit Matatabi (lui-meme copie d'ark_storm_local, non modifies) : un cast = un contexte (ctx), effets PCF seulement, anims du jeu
-- jouees sur le joueur par corps proxy. Chaque technique est un fichier lua/ark_raiton/techniques/<code>.lua qui appelle ARK_RAITON.Definir(code, def).
-- Un SWEP par technique : weapon_ark_raiton_<code>. Donnees generees par D:\ss_raiton\outils\ (ne pas editer a la main) :
--   lua/ark_raiton/anims/<tech>.lua    (anims_raiton.py : sequences du modele d'anims de la technique)
--   lua/ark_raiton/sons/<tech>.lua     (sons_raiton.py : reperes sonores des banques SndEvent du jeu)
--   lua/ark_raiton/donnees/roches.lua  (construire_roches.py : poses par image des rochers, tirees des Anm d'origine)

ARK_RAITON = ARK_RAITON or {}
local E = ARK_RAITON

E.PREFIXE = "ArkRaiton"
E.Techniques = E.Techniques or {}
E.NET_FX    = "ArkRaiton_Fx"
E.NET_ANIM  = "ArkRaiton_Anim"
E.NET_CLONE = "ArkRaiton_Clone"
E.DOSSIER_SONS = "slayn/arkaia/arkaia_raiton/"

E.ANIMS_PROXY = E.ANIMS_PROXY or {}   -- seq -> { mdl, duree, boucle, haut }
E.SONS_ANIMS  = E.SONS_ANIMS or {}    -- seq -> { {t, son, hauteur, condition}, ... }
E.SONS_TECH   = E.SONS_TECH or {}     -- seq -> tech (dossier sound/<DOSSIER_SONS><tech>/)
E.RDL_SYSTEMES = E.RDL_SYSTEMES or {}
-- 09/12 (FPS) : coupe-circuit des effets lointains non crees chez les clients (ark_nv2/cl_vue.lua, V.FxLoin) ; meme convar pour les
-- trois natures (Suiton, Raiton, Doton), creee ici des deux cotes (repliquee) : 1 = loin et derriere la vue : courts non crees, longs differes ; 0 = comme avant.
CreateConVar("ark_nv2_fx_loin", "1", { FCVAR_REPLICATED }, "Natures V2 : effets poses au monde a plus de 3 000 u et derriere la vue : courts non crees, longs differes (1) ; crees comme avant (0)", 0, 1)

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

-- def : { nom, pcf (fichier sans extension), systemes = {noms}, sons = {fichiers}, modeles = {mdl},
-- dossier_sons, Lancer = function(ctx) ... end, commun = {...}, niveaux = { [1] = {...} } }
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

    -- Arkaia : pas d'arme. Celles du kit etaient Spawnable et AdminOnly = false, lancaient toujours au niveau 1 et ne
    -- demandaient jamais si le joueur possedait la technique. Le depart passe par la barre de combat (N.Brancher).
    if not E.ARMES then return end

    local SWEP = {
        Base = "weapon_base",
        PrintName = def.nom or code,
        Category = "Arkaïa - Raiton",
        Spawnable = not def.sans_arme,
        AdminOnly = false,
        Author = "Arkaïa",
        Instructions = "Clic gauche : " .. (def.nom or code),
        ViewModel = "",
        WorldModel = "",
        UseHands = false,
        DrawAmmo = false,
        HoldType = "normal",
        Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" },
        Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" },
        ArkRaitonCode = code,
    }
    function SWEP:Initialize() self:SetHoldType("normal") end
    function SWEP:PrimaryAttack()
        if not IsFirstTimePredicted() then return end
        self:SetNextPrimaryFire(CurTime() + 0.3)
        if SERVER then E.Lancer(self:GetOwner(), code) end
    end
    function SWEP:SecondaryAttack() end
    function SWEP:Reload() end
    function SWEP:Holster()
        if SERVER then
            local ow = self:GetOwner()
            local c = IsValid(ow) and ow[E.PREFIXE]
            if c and c.gel then E.Annuler(ow, "arme") end
        end
        return true
    end
    function SWEP:OnRemove()
        if SERVER and IsValid(self:GetOwner()) then E.Annuler(self:GetOwner(), "arme retiree") end
    end
    function SWEP:DrawWorldModel() end
    weapons.Register(SWEP, "weapon_ark_raiton_" .. code)
end

function E.CheminSon(code, f) return E.DOSSIER_SONS .. code .. "/" .. f end

local function Charger(dossier)
    for _, f in ipairs(file.Find("ark_raiton/" .. dossier .. "/*.lua", "LUA") or {}) do
        if SERVER then AddCSLuaFile("ark_raiton/" .. dossier .. "/" .. f) end
        include("ark_raiton/" .. dossier .. "/" .. f)
    end
end

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(E.NET_FX)
    util.AddNetworkString(E.NET_ANIM)
    util.AddNetworkString(E.NET_CLONE)
    AddCSLuaFile("ark_raiton/sh_proxy.lua")
    include("ark_raiton/sh_proxy.lua")
    include("ark_raiton/sv_moteur.lua")
    include("ark_raiton/sv_mudras.lua")
    AddCSLuaFile("ark_raiton/cl_moteur.lua")
    AddCSLuaFile("ark_nv2/cl_moteur_nature.lua")
    AddCSLuaFile("ark_raiton/cl_proxy_anim.lua")
    AddCSLuaFile("ark_raiton/sh_raiton_rangs.lua")
    include("ark_raiton/sh_raiton_rangs.lua")
else
    include("ark_raiton/sh_proxy.lua")
    include("ark_raiton/cl_moteur.lua")
    include("ark_raiton/cl_proxy_anim.lua")
    include("ark_raiton/sh_raiton_rangs.lua")
end

Charger("donnees")
Charger("anims")
Charger("sons")
Charger("techniques")

