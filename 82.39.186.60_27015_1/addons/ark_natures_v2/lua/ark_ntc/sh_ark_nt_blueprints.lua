-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/sh_ark_nt_blueprints.lua
-- ───────────────────────────────────────────────────────────────
-- Blueprints et Animation Blueprints des natures : spécification relue dans
-- les paquets cuits (blueprints.json, rapport
-- rapports/dragons_blueprints.md) et relais serveur -> clients.
--   * BP_Parent / BP_Suiton_Jet : ancre de rayon (os + décalage, visée),
--     jet d'eau (trace, taille, dispatcher OnHit) ;
--   * Katon_A_Dragon / Dragon_Katon_Ult / Dragon_Suiton_Ult : maillage animé
--     (models/arkaia_nt/dragons) + systèmes Niagara embarqués -> PCF livrés ;
--   * ABP_Projectile et enfants : porteurs CharacterSimple (mouvement : serveur,
--     sv_ark_nt_acteurs.lua ; visuels : cl_ark_nt_blueprints.lua).
-- Relais : dans nanos, CallBlueprintEvent / CallAnimationBlueprintEvent /
-- SetMaterial du serveur atteignent les clients (ActiveTrail, SetRelative*
-- du requin ne sont appelés que par le serveur) : le serveur les renvoie ici
-- aux clients (« __bpev », « __abpev », « __mat »), rejoués aux arrivants.
-- Aucun VFX en Lua : le Lua pose des MDL et lance / place des systèmes PCF.
-- ───────────────────────────────────────────────────────────────

ARK_NTC = ARK_NTC or {}
local C = ARK_NTC.Config
local UE = ARK_NTC.UE
local R = ARK_NTC.Reseau
local K = ARK_NTC.Classes
local V, Rot = UE.Vector, UE.Rotator

local BP = ARK_NTC.BP or {}
ARK_NTC.BP = BP

-- porteurs CharacterSimple (CharacterSimple nanos : maillage tourné de (0,-90,0), déduit)
C.PROJECTILE = C.PROJECTILE or {}
C.PROJECTILE.demi_capsule = 4.29          -- cm : rayon de SK_ITM_Baseball (bornes du maillage) ; x échelle de l'acteur
C.PROJECTILE.rotation_maillage = {0, -90, 0}
C.PROJECTILE.pas = 45                     -- MaxStepHeight par défaut (CharacterMovementComponent)
C.PROJECTILE.angle_sol = 44.765           -- WalkableFloorAngle par défaut
C.PROJECTILE.accel = 2048                 -- MaxAcceleration par défaut
C.PROJECTILE.freinage = 2048              -- BrakingDecelerationWalking par défaut

-- Composants des Blueprints d'acteur (gabarits SCS relus : repère relatif à la racine, cm / degrés P,Y,R)
BP.MODELE_DRAGON = "models/arkaia_nt/dragons/sk_wep_eff_d28dragon.mdl"
BP.SPEC = {
    BP_Parent = {rayon = true, vitesse_rotation = 0, os = "None"},
    BP_Suiton_Jet = {rayon = true, jet = true, vitesse_rotation = 0, os = "None", portee = 3900, taille_ref = 1450,
        taille_defaut = 2},
    Katon_A_Dragon = {dragon = true, peau = 0, sequence = "attackloop", niagara = {
        {nom = "NS_Katon_Rang_A_DragonFlammes", actif = true},
        {nom = "NS_Katon_Rang_A_FireHead", actif = true, echelle = {4, 4, 4}},
        {nom = "NS_Katon_Rang_A_Trail", actif = true, rot = {0, 0, -180}},
        {nom = "NS_Rang_A_Eyes", actif = true, pos = {0, 590, 0}, parametres = {Opacity = 0}},
    }},
    Dragon_Katon_Ult = {dragon = true, peau = 1, sequence = "attackloop", niagara = {
        {nom = "NS_Katon_Rang_S_plus__Trail", actif = false, pos = {0, 253.71701, -92.34544}, rot = {0, 0, -160},
         evenement = "ActiveTrail"},
    }},
    Dragon_Suiton_Ult = {dragon = true, peau = 2, sequence = "attackloop", niagara = {
        {nom = "NS_Suiton_Rang_S_plus__Trail", alias = {"NS_Suiton_Rang_S+_Trail"}, actif = false,
         pos = {0, 253.71701, -92.34544}, rot = {0, 0, -160}, evenement = "ActiveTrail"},
    }},
}
-- SetMaterial(…, -1) : peau du modèle dragon selon le matériau
BP.PEAU_MATERIAU = {M_Texture_Dragon_02 = 1, M_Texture_Dragon_Suiton_02 = 2}

-- maillages portés par les CharacterSimple
BP.PORTEURS = {
    ArkaiaCore__ArkaiaChara__Items__Baseball__Meshes__SK_ITM_Baseball = {invisible = true},   -- M_Transparent
    ArkaiaCore__ArkaiaChara__Items__Egg__Shark__Shark_Default__Meshes__SK_ITM_Shark = {
        modele = "models/arkaia_nt/dragons/sk_itm_shark.mdl", sequence = "swim_loop"},
}

-- événements visuels relayés aux clients (les autres restent côté serveur)
BP.RELAIS_BP = {ActiveTrail = true, SetLocation = true, SetBone = true, SetRotationSpeed = true,
    SetRotateCharacter = true, SetRotation = true, SetUseControlRotation = true}
BP.RELAIS_ABP = {SetRelativeRotation = true, SetRelativeLocation = true}

-- RInterpTo_Constant d'Unreal (par composante, vitesse <= 0 : saut immédiat)
function BP.RInterpConst(cur, cible, dt, vit)
    if not dt or dt <= 0 then return cur end
    if not vit or vit <= 0 then return Rot(cible.Pitch, cible.Yaw, cible.Roll) end
    local m = vit * dt
    local function c(a, b)
        local d = UE.NormaliseAxe(b - a)
        if d > m then d = m elseif d < -m then d = -m end
        return UE.NormaliseAxe(a + d)
    end
    return Rot(c(cur.Pitch, cible.Pitch), c(cur.Yaw, cible.Yaw), c(cur.Roll, cible.Roll))
end

local function Valide(e) return e and e.IsValid and e:IsValid() end
BP.Valide = Valide

-- repère d'un rayon (BP_Parent.OnLocation) : os du perso (ou son centre) + rotation du BP * Location
function BP.PositionRayon(perso, sOs, rot, decalage)
    local base
    if sOs and sOs ~= "" and sOs ~= "None" then base = perso:GetSocketTransform(sOs).Location else base = perso:GetLocation() end
    return base + rot:RotateVector(decalage or V(0, 0, 0))
end

-- Dispatchers de Blueprint (BindBlueprintEventDispatcher) : mémorisés, appelés par l'émulation
local Acteur = ARK_NTC.Acteur
function Acteur:BindBlueprintEventDispatcher(sEv, fn)
    if type(fn) ~= "function" then return end
    local d = rawget(self, "__dispatchers") or {}
    rawset(self, "__dispatchers", d)
    d[sEv] = d[sEv] or {}
    table.insert(d[sEv], fn)
end
function Acteur:UnbindBlueprintEventDispatcher(sEv, fn)
    local d = rawget(self, "__dispatchers")
    if not d or not d[sEv] then return end
    for i = #d[sEv], 1, -1 do if fn == nil or d[sEv][i] == fn then table.remove(d[sEv], i) end end
end
function BP.Diffuser(self, sEv, ...)
    local d = rawget(self, "__dispatchers")
    if not d or not d[sEv] then return end
    local l = {}
    for i, fn in ipairs(d[sEv]) do l[i] = fn end
    for _, fn in ipairs(l) do ARK_NTC.ClassLib.Appeler(fn, self, ...) end
end

-- Relais serveur -> clients ---------------------------------------------------------------

local MAX_JOURNAL = 24
local function Journaliser(self, entree)
    local j = rawget(self, "__journalVisuel") or {}
    rawset(self, "__journalVisuel", j)
    if #j >= MAX_JOURNAL then table.remove(j, 1) end
    j[#j + 1] = entree
end

if SERVER then
    local appelBP = Acteur.CallBlueprintEvent
    function Acteur:CallBlueprintEvent(sEv, ...)
        local nom = ARK_NTC.NomAsset(rawget(self, "__modele"))
        local spec = BP.SPEC[nom]
        local f = self.__EvenementsBP and self.__EvenementsBP[sEv]
        local r
        if f then
            r = f(self, ...)
        elseif not (spec and BP.RELAIS_BP[sEv]) then
            r = appelBP(self, sEv, ...)
        end
        if spec and BP.RELAIS_BP[sEv] and rawget(self, "__replique") then
            local args = {n = select("#", ...), ...}
            Journaliser(self, {"__bpev", sEv, args})
            R.Envoyer("__bpev", true, self, sEv, ...)
        end
        return r
    end

    function BP.RelaisABP(self, sEv, ...)
        if not BP.RELAIS_ABP[sEv] or not rawget(self, "__replique") then return end
        local args = {n = select("#", ...), ...}
        Journaliser(self, {"__abpev", sEv, args})
        R.Envoyer("__abpev", true, self, sEv, ...)
    end

    local matActeur = Acteur.SetMaterial
    function Acteur:SetMaterial(sMat, nIndex)
        matActeur(self, sMat, nIndex)
        if rawget(self, "__replique") then
            Journaliser(self, {"__mat", sMat, {n = 1, nIndex}})
            R.Envoyer("__mat", true, self, sMat, nIndex)
        end
    end

    -- arrivants : état visuel des acteurs vivants rejoué après leur création (__ent+ d'EnvoyerActeurs)
    hook.Add("PlayerInitialSpawn", "ArkNT_BP_Journal", function(ply)
        timer.Simple(2.5, function()
            if not IsValid(ply) then return end
            for _, obj in pairs(ARK_NTC.ClassLib.Instances) do
                local j = type(obj) == "table" and rawget(obj, "__journalVisuel")
                if j and obj:IsValid() then
                    for _, e in ipairs(j) do
                        R.Envoyer(e[1], {ply}, obj, e[2], (unpack or table.unpack)(e[3], 1, e[3].n or #e[3]))
                    end
                end
            end
        end)
    end)
end

