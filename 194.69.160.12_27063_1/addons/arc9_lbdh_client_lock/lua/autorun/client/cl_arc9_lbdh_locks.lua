-- oink.industries
-- lua source: addons/arc9_lbdh_client_lock/lua/autorun/client/cl_arc9_lbdh_locks.lua
--[[
    ARC9 LBDH - Verrou des reglages client (config imposee cote serveur)

    Ces reglages sont des convars CLIENT (chaque joueur a la sienne) : le
    serveur ne peut pas les repliquer de force. Ce fichier tourne sur le
    client (envoye par le serveur) et VERROUILLE les valeurs voulues : si un
    joueur essaie de les changer, elles reviennent automatiquement.

      1) arc9_fx_adsblur_new  -> 0   (le flou d'ADS rendait les lunettes floues)
      2) arc9_vm_*            -> defaut (viewmodel force en "config de base",
                                         le joueur ne peut plus le bouger)
      3) arc9_cross_enable    -> 0   (crosshair ARC9 desactive, non activable)
      4) viewmodel_fov        -> defaut (17/09)

    Pourquoi le 4, et pourquoi une ronde permanente (17/09) : un joueur a
    signale « le viseur n'est pas droit quand on vise, il est decale sur la
    droite » sur le x7 du Kar98k. Le viseur est sain (ses valeurs sont celles
    de l'addon d'origine, verifiees au bit pres) ; c'est le VIEWMODEL qui se
    deplace. arc9_vm_addx le fait de cote, arc9_vm_addz en profondeur,
    viewmodel_fov par la perspective : la lunette part sur le cote pendant que
    l'image et le reticule restent alignes sur l'oeil. Reproduit en jeu.
    (GMod n'a pas de reglage de main gauche : rien a verrouiller de ce cote.)

    Pour lever un verrou : retirer la convar de la liste correspondante.
    Installation : deposer l'addon, redemarrer le serveur.
]]--

if SERVER then return end

-- 1 + 3 : convars a forcer a 0 (flou d'ADS/RT + crosshair ARC9).
-- On verrouille toute la famille "flou" pour qu'aucune ne puisse le reactiver.
local FORCED_OFF = {
    "arc9_fx_adsblur_new",    -- flou d'ADS (le principal, actif par defaut) *demande*
    "arc9_fx_adsblur_always", -- flou d'ADS permanent (deja 0 par defaut, verrouille)
    "arc9_fx_rtblur",         -- flou derriere l'arme (deja 0 par defaut, verrouille)
    "arc9_cross_enable",      -- crosshair ARC9 *demande*
}

-- 2 + 4 : reglages remis a LEUR config de base. Chaque convar est ramenee a son
-- propre defaut (lu a l'execution, donc pas de valeur en dur a maintenir).
local VM_DEFAULT = {
    "arc9_vm_bobstyle",
    "arc9_vm_cambob",
    "arc9_vm_cambobwalk",
    "arc9_vm_cambobintensity",
    "arc9_vm_addx",           -- offset X du viewmodel : decale la lunette de cote
    "arc9_vm_addy",           -- offset Y du viewmodel
    "arc9_vm_addz",           -- offset Z du viewmodel
    "arc9_vm_camstrength",
    "arc9_vm_camrollstrength",
    "viewmodel_fov",          -- champ de vision du viewmodel (convar moteur)
}

-- Une correction sur ces reglages veut dire que le joueur les avait CHANGES
-- (leur valeur voulue est leur propre defaut) : on le signale une fois au
-- serveur, pour retrouver la cause d'une lunette decalee sans rien demander au
-- joueur. Les convars de FORCED_OFF, elles, sont corrigees chez tout le monde
-- (arc9_fx_adsblur_new vaut 1 par defaut) : les signaler ne dirait rien.
local SIGNALE = {}
for _, name in ipairs(VM_DEFAULT) do SIGNALE[name] = true end

local Forced = {}    -- nom de convar -> valeur imposee (string)
local Installed = {} -- nom de convar -> callback deja pose
local Vus = {}       -- nom de convar -> valeur fautive, en attente d'envoi
local Planifie = false -- envoi programme
local Envoye = false   -- un seul signalement par session

local function contexte()
    -- Le champ de vision du joueur et sa resolution ne sont PAS imposes, mais
    -- ils changent la perspective de la visee : utiles pour comprendre une
    -- plainte, donc joints a la ligne de journal.
    local fov = GetConVar("fov_desired")
    return string.format("(fov=%s ecran=%dx%d)", fov and fov:GetString() or "?", ScrW(), ScrH())
end

local function signaler(name, valeur)
    if not SIGNALE[name] or Envoye then return end
    Vus[name] = string.sub(tostring(valeur), 1, 16)

    if Planifie then return end
    Planifie = true
    -- On laisse 10 s aux autres corrections pour s'accumuler : un joueur qui a
    -- bouge trois curseurs tient dans une seule ligne de journal.
    timer.Simple(10, function()
        local l = {}
        for n, v in pairs(Vus) do l[#l + 1] = n .. "=" .. v end
        table.sort(l)
        l[#l + 1] = contexte()

        Envoye = true
        net.Start("ARC9LBDH_VerrouSignal")
            net.WriteString(string.sub(table.concat(l, " "), 1, 180))
        net.SendToServer()
    end)
end

local function enforce(name)
    local target = Forced[name]
    if not target then return end

    local cv = GetConVar(name)
    if cv and cv:GetString() ~= target then
        signaler(name, cv:GetString())
        RunConsoleCommand(name, target)
    end
end

local function buildTargets()
    for _, name in ipairs(FORCED_OFF) do
        Forced[name] = "0"
    end

    for _, name in ipairs(VM_DEFAULT) do
        local cv = GetConVar(name)
        if cv then Forced[name] = cv:GetDefault() end
    end
end

local function install(name)
    if Installed[name] then return end
    if not GetConVar(name) then return end

    Installed[name] = true
    cvars.AddChangeCallback(name, function(_, _, new)
        -- On ne recorrige que si la nouvelle valeur n'est pas la valeur voulue,
        -- au frame suivant, pour eviter toute recursion dans le callback.
        if new ~= Forced[name] then
            timer.Simple(0, function() enforce(name) end)
        end
    end, "arc9_lbdh_lock")
end

local function apply()
    buildTargets()
    for name in pairs(Forced) do
        enforce(name)
        install(name)
    end
end

-- L'ordre de chargement des autoruns n'est pas garanti : les convars ARC9
-- peuvent ne pas exister au premier passage. On applique tout de suite, a
-- l'entree en jeu, puis on RESTE en veille : une ronde lente (une quinzaine de
-- convars relues toutes les 5 s) rattrape aussi ce qui change apres le
-- chargement -- config rejouee, autre addon, reglage remis a la main --, ce que
-- les 8 essais d'origine laissaient passer.
apply()
hook.Add("InitPostEntity", "arc9_lbdh_lock_init", apply)

timer.Create("arc9_lbdh_lock_ronde", 5, 0, apply)

----------------------------------------------------------------
-- Conséquence du verrou 3 : la croix du moteur
----------------------------------------------------------------
-- Couper arc9_cross_enable fait disparaître le réticule d'ARC9, mais pas tout
-- réticule : la base ARC9 déclare SWEP.DrawCrosshair = true, et son
-- DoDrawCrosshair (arc9_base/cl_hud.lua) ne RETOURNE RIEN quand le réticule est
-- coupé. GMod comprend alors « le SWEP n'a rien dessiné » et pose SA croix
-- blanche à la place. D'où une croix dès qu'une arme ARC9 est en main, alors
-- qu'on n'en voulait aucune (signalé le 02/10 : « pourquoi j'ai un crosshair
-- avec une arme alors que de base j'en ai pas »).
--
-- On rend true dans ce cas : pour le moteur, le SWEP s'est occupé du réticule,
-- et il n'en dessine pas. Quand le verrou est levé, l'ancienne fonction reprend
-- la main et le réticule d'ARC9 revient.
local function corrigerCroix()
    local base = weapons.GetStored("arc9_base")

    if not base or base.LBDH_CroixCorrigee then return end

    local cross = GetConVar("arc9_cross_enable")
    if not cross then return end

    base.LBDH_CroixCorrigee = true

    local ancien = base.DoDrawCrosshair

    function base:DoDrawCrosshair(x, y)
        if not cross:GetBool() then return true end
        if ancien then return ancien(self, x, y) end
    end
end

corrigerCroix()
hook.Add("InitPostEntity", "arc9_lbdh_croix_init", corrigerCroix)
timer.Create("arc9_lbdh_croix_ronde", 5, 0, corrigerCroix)

