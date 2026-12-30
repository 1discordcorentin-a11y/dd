-- oink.industries
-- lua source: addons/ark_saiken/lua/autorun/sh_ark_saiken.lua
-- RACCORDEMENT ARKAIA (05/12/2026). Kit Saiken de Toshi (livraison saiken_20261203). Le rendu (effets, anims, sons,
-- proxy) n'est pas touche. Retouches, toutes marquees « Arkaia » :
--   · pas d'arme : Definir n'enregistre plus de SWEP (E.ARMES). Les armes du kit etaient Spawnable et AdminOnly = false,
--     lancaient au niveau 1 et ignoraient chakra et recharge ; le depart passe par la barre de combat ;
--   · ark_saiken/sv_arkaia.lua (serveur) : branchement sur la barre (ARK_JUTSU_HANDLER), heritage Saiken, valeurs du
--     panel, degats par CombatDamage, controles par ARK_CC, ralentis par ARK_ApplySlow, cibles du serveur ;
--   · commandes d'essai coupees (E.COMMANDES_BANC, vrai seulement au banc) ;
--   · la globale des signes est ARK_MUDRAS_NV2 (« ARK_MUDRAS » est la liste des signes des parchemins).
--
-- Saiken (Yugito) -> Arkaia (prototype local) : noyau partage.
-- Moteur repris de l'addon ark_storm_local (non modifie, copie renommee pour coexister) : un cast = un contexte,
-- effets PCF seulement, anims du jeu jouees sur le joueur par corps proxy.
-- Chaque technique est un fichier lua/ark_saiken/techniques/<code>.lua qui appelle
-- ARK_SAIKEN.Definir(code, def). Un SWEP par technique : weapon_ark_saiken_<code>.
-- Donnees generees par D:\ss_saiken\outils\ (ne pas editer a la main) :
--   lua/ark_saiken/anims/<tech>.lua  (anims_matatabi.py : sequences du modele d'anims de la technique)
--   lua/ark_saiken/sons/<tech>.lua   (sons_matatabi.py : reperes sonores des banques SndEvent du jeu)

ARK_SAIKEN = ARK_SAIKEN or {}
local E = ARK_SAIKEN

E.PREFIXE = "ArkSaiken"
E.Techniques = E.Techniques or {}
E.NET_FX    = "ArkSaiken_Fx"
E.NET_ANIM  = "ArkSaiken_Anim"
E.NET_CLONE = "ArkSaiken_Clone"
E.DOSSIER_SONS = "slayn/arkaia/arkaia_saiken/"

E.ANIMS_PROXY = E.ANIMS_PROXY or {}   -- seq -> { mdl, duree, boucle, haut }
E.SONS_ANIMS  = E.SONS_ANIMS or {}    -- seq -> { {t, son, hauteur, condition}, ... }
E.SONS_TECH   = E.SONS_TECH or {}     -- seq -> tech (dossier sound/<DOSSIER_SONS><tech>/)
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

    -- Arkaia : pas d'arme (voir l'en-tete). La camera et les clics de la forme pilotable passent par
    -- techniques/_forme_pilotable.lua (hook CalcView, StartCommand du moteur).
    if not E.ARMES then return end
    local SWEP = {
        Base = "weapon_base",
        PrintName = def.nom or code,
        Category = "Arkaïa - Saiken",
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
        ArkSaikenCode = code,
    }
    function SWEP:Initialize() self:SetHoldType("normal") end
    -- Pendant un cast de cette technique, les clics vont a def.Action(ctx, "primaire" | "secondaire") (forme du Nibi :
    -- combo, technique) ; sinon clic gauche = lancer.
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
    -- camera propre a la technique (forme du Nibi : 3e personne eloignee) : methode de l'arme, pas un hook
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
    weapons.Register(SWEP, "weapon_ark_saiken_" .. code)
end

function E.CheminSon(code, f) return E.DOSSIER_SONS .. code .. "/" .. f end

local function Charger(dossier)
    for _, f in ipairs(file.Find("ark_saiken/" .. dossier .. "/*.lua", "LUA") or {}) do
        if SERVER then AddCSLuaFile("ark_saiken/" .. dossier .. "/" .. f) end
        include("ark_saiken/" .. dossier .. "/" .. f)
    end
end

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(E.NET_FX)
    util.AddNetworkString(E.NET_ANIM)
    util.AddNetworkString(E.NET_CLONE)
    AddCSLuaFile("ark_saiken/sh_proxy.lua")
    include("ark_saiken/sh_proxy.lua")
    include("ark_saiken/sv_moteur.lua")
    include("ark_saiken/sv_arkaia.lua")          -- Arkaia : branchement sur le serveur (barre, heritage, degats, controles)
    AddCSLuaFile("ark_saiken/cl_moteur.lua")
    AddCSLuaFile("ark_saiken/cl_proxy_anim.lua")
    AddCSLuaFile("ark_saiken/sh_saiken_rangs.lua")
    AddCSLuaFile("ark_saiken/fx/cl_sk.lua")
    AddCSLuaFile("ark_saiken/fx/cl_sk_evt.lua")
    AddCSLuaFile("ark_saiken/fx/cl_sk_coups.lua")
    include("ark_saiken/sh_saiken_rangs.lua")
else
    include("ark_saiken/sh_proxy.lua")
    include("ark_saiken/cl_moteur.lua")
    include("ark_saiken/cl_proxy_anim.lua")
    include("ark_saiken/sh_saiken_rangs.lua")
    include("ark_saiken/fx/cl_sk.lua")
    include("ark_saiken/fx/cl_sk_evt.lua")
end

Charger("donnees")
Charger("anims")
Charger("sons")
Charger("techniques")

