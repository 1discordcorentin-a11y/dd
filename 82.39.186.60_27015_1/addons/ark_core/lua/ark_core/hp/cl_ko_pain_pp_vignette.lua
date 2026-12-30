-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/hp/cl_ko_pain_pp_vignette.lua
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

if not CLIENT then return end

local wasPain = false

local bootVignetteCleared = false

local function getCV(name)
    return GetConVar(name)
end

-- `pp_vignette` n'est PAS un post-process standard de GMod : il n'existe que si
-- un addon le cree. Sans lui, chaque RunConsoleCommand ecrivait
-- « Unknown command: pp_vignette » dans la console (3 fois a l'arrivee) et la
-- vignette de douleur ne s'affichait de toute facon pas. On n'envoie donc les
-- commandes que si la variable existe : aucun changement visuel, zero erreur.
local function hasVignette()
    return ConVarExists("pp_vignette")
end

local function clearPainVignette()
    if not hasVignette() then return end
    RunConsoleCommand("pp_vignette", "0")
    local cvP = getCV("pp_vignette_passes")
    if cvP then
        RunConsoleCommand("pp_vignette_passes", "0")
    end
end

local function applyPainVignette()
    if not hasVignette() then return end
    RunConsoleCommand("pp_vignette", "1")
    RunConsoleCommand("pp_vignette_passes", "5")
end

local function syncVignetteFromPainState(inPain)
    if inPain then
        applyPainVignette()
    else
        clearPainVignette()
    end
end

hook.Add("InitPostEntity", "Ark_PainVignette_ForceOffOnJoin", function()
    bootVignetteCleared = false
    timer.Simple(0, function()
        clearPainVignette()
    end)
    timer.Simple(1, function()
        clearPainVignette()
    end)
    -- Variable absente apres le chargement complet : la boucle a 5 Hz ne sert a
    -- rien, on la retire.
    timer.Simple(2, function()
        if not hasVignette() then timer.Remove("Ark_PainVignettePP") end
    end)
end)

hook.Add("PlayerSpawn", "Ark_PainVignette_ForceOffOnSpawn", function(ply)
    if not IsValid(ply) or ply ~= LocalPlayer() then return end
    bootVignetteCleared = false
    timer.Simple(0, function()
        if IsValid(LocalPlayer()) then clearPainVignette() end
    end)
    timer.Simple(0.5, function()
        if IsValid(LocalPlayer()) then clearPainVignette() end
    end)
end)

-- Edge-detection a 5Hz au lieu d'un Think par frame : l'etat KO ne change
-- pas plus vite, la vignette s'allume/s'eteint avec <=200ms d'ecart —
-- imperceptible sur un fondu de douleur.
timer.Create("Ark_PainVignettePP", 0.2, 0, function()
    local ply = LocalPlayer()
    if not IsValid(ply) then
        if wasPain then
            clearPainVignette()
            wasPain = false
        end
        return
    end

    local inPain = ply:Alive() and ply:GetNWBool("Ark_KO", false)
        and not (ARK_CONVOI and ARK_CONVOI.CameraTombe and ARK_CONVOI.CameraTombe())

    if not bootVignetteCleared and not inPain then
        clearPainVignette()
        bootVignetteCleared = true
    end

    if inPain == wasPain then return end

    syncVignetteFromPainState(inPain)
    wasPain = inPain
end)

