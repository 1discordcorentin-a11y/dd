-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_sceau_barriere.lua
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

--
-- Cote client du Sceau de Barriere : les sons, et le plan d'ecran.

if not CLIENT then return end

-- ───────────────────────────────────────────────────────────────
-- Sons : audibles sur TOUTE la map, et arretables
-- ───────────────────────────────────────────────────────────────
-- Le message part en net.Broadcast (aucun filtre PVS ni distance), et le son
-- est joue par un CSoundPatch cree sur le joueur LOCAL : la source est alors
-- confondue avec l'oreille de l'auditeur, donc aucune attenuation de distance
-- n'est possible, ou que soit le lanceur. SetSoundLevel(0) (SNDLVL_NONE)
-- supprime en plus toute courbe d'attenuation.
--
-- Un CSoundPatch se coupe avec :Stop(), contrairement a surface.PlaySound et
-- a sound.Play(loop, pos) : le son reste donc interruptible a tout moment.

local ACTIVE = {}

local function StopKey(key)
    local s = ACTIVE[key]
    if not s then return end

    ACTIVE[key] = nil
    if s.snd then s.snd:Stop() end
end

local function StopAllSounds()
    local keys = {}
    for key in pairs(ACTIVE) do keys[#keys + 1] = key end
    for i = 1, #keys do StopKey(keys[i]) end
end

net.Receive("ARK_SceauBarriere_Sound", function()
    local key   = net.ReadString()
    local start = net.ReadBool()

    if key == "" then return end

    if not start then
        StopKey(key)
        return
    end

    local path   = net.ReadString()
    local volume = math.Clamp(net.ReadFloat() or 1, 0, 1)
    local maxDur = math.Clamp(net.ReadFloat() or 10, 0.1, 300)

    -- Un nouveau depart sur la meme cle coupe l'ancien : jamais deux fois le
    -- meme son en parallele.
    StopKey(key)

    if path == "" or volume <= 0 then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local snd = CreateSound(lp, path)
    if not snd then return end

    snd:SetSoundLevel(0)
    snd:PlayEx(volume, 100)

    ACTIVE[key] = { snd = snd }

    -- Backstop : si le message d'arret se perd, le son ne tourne jamais
    -- indefiniment.
    timer.Simple(maxDur, function() StopKey(key) end)
end)

-- ───────────────────────────────────────────────────────────────
-- Plan d'ecran (transition facon anime)
-- ───────────────────────────────────────────────────────────────
-- Fondu au noir, l'image du sceau apparait dessus, puis retour progressif au
-- jeu. Le serveur n'envoie qu'un message d'OUVERTURE, jamais de fermeture.
--
-- C'est la garantie centrale demandee : il n'existe AUCUN chemin ou un joueur
-- reste avec l'ecran noir. Ni la deconnexion du lanceur, ni sa mort, ni une
-- sortie de portee pendant le plan ne peuvent bloquer la fermeture, puisque la
-- fermeture ne depend d'aucun evenement distant. Quatre remparts, du plus
-- courant au plus improbable :
--
--   1. l'horloge est RealTime(), jamais CurTime() : RealTime avance meme si le
--      serveur bloque, si le tick s'effondre ou si la partie est en pause ;
--   2. la fin est calculee A L'OUVERTURE et le hook de rendu se RETIRE lui-meme
--      des qu'elle est atteinte — le hook n'existe donc pas hors de la fenetre
--      du plan, et rien n'est dessine (ni meme teste) le reste du temps ;
--   3. un timer de securite ferme le plan meme si le hook de rendu cessait
--      d'etre appele (retire par un tiers, rendu suspendu) ;
--   4. toutes les durees recues sont bornees par des constantes LOCALES : aucune
--      valeur venue du reseau ne peut produire un ecran noir interminable.
--
-- Et en dernier recours, un changement de personnage referme le plan aussi.

local PLATE_MAT_PATH = "arkaia/slayn/158/yamanaka.png"

-- Repli sur les dimensions natives connues de l'image si le materiau ne sait pas
-- les rendre. Elles ne servent QU'AU RATIO du cadrage "cover" : l'image n'est
-- jamais etiree pour epouser la fenetre.
local PLATE_FALLBACK_W = 1536
local PLATE_FALLBACK_H = 1024

local PLATE_MAX_DURATION   = 8      -- plafond dur du plan (s)
local PLATE_MIN_FADE       = 0.15   -- plancher des fondus (s) : jamais de coupe seche
local PLATE_BACKSTOP_MARGE = 1      -- marge du timer de secours (s)

local PLATE_HOOK  = "ZZZ_ArkSceauBarriere_Plate"
local PLATE_TIMER = "ArkSceauBarriere_PlateBackstop"

-- Materiau charge UNE seule fois, puis memorise — jamais un Material() par frame.
-- `false` memorise aussi l'ECHEC : sans lui, un materiau manquant serait
-- re-resolu a chaque frame du plan.
local plateMat
local plateW, plateH = PLATE_FALLBACK_W, PLATE_FALLBACK_H

local function GetPlateMat()
    if plateMat ~= nil then return plateMat or nil end

    local m = Material(PLATE_MAT_PATH, "smooth noclamp")
    plateMat = (m and not m:IsError()) and m or false
    if not plateMat then return nil end

    -- Dimensions lues sur le materiau lui-meme : si l'image est remplacee par
    -- une autre, le cadrage suit sans toucher au code. Les constantes ne servent
    -- que de repli quand le materiau ne les expose pas.
    local w, h = m:Width(), m:Height()
    if isnumber(w) and isnumber(h) and w >= 8 and h >= 8 then
        plateW, plateH = w, h
    end

    return plateMat
end

local plate = nil

local function StopPlate()
    plate = nil
    hook.Remove("DrawOverlay", PLATE_HOOK)
    timer.Remove(PLATE_TIMER)
end

-- Rechargement a chaud du fichier : l'etat `plate` repart a nil, mais le hook de
-- rendu du chunk PRECEDENT porte le meme nom et tourne encore sur son propre
-- etat. Il se retirerait tout seul en fin de plan, mais on ne laisse aucun
-- chemin au hasard des qu'il s'agit d'un ecran noir : on le retire ici, au
-- chargement. Hors rechargement, c'est un no-op.
StopPlate()

-- Fondu doux aux deux extremites (derivee nulle) : le plan ne peut ni apparaitre
-- ni disparaitre d'un coup.
local function Smooth(t)
    t = math.Clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

-- Opacite du plan : montee, palier, descente.
local function PlateAlpha(p, elapsed)
    if elapsed < p.fadeIn then
        return Smooth(elapsed / p.fadeIn)
    end

    local outStart = p.duration - p.fadeOut
    if elapsed > outStart then
        return Smooth((p.duration - elapsed) / p.fadeOut)
    end

    return 1
end

local function DrawPlate()
    local p = plate
    if not p then
        -- Etat efface sans passer par StopPlate : on se retire quand meme.
        hook.Remove("DrawOverlay", PLATE_HOOK)
        return
    end

    local elapsed = RealTime() - p.start
    if elapsed >= p.duration then
        StopPlate()
        return
    end

    local alpha = math.floor(255 * PlateAlpha(p, elapsed))
    if alpha <= 0 then return end

    local w, h = ScrW(), ScrH()

    -- Aplat noir d'abord : selon le ratio de la fenetre l'image peut ne pas la
    -- couvrir entierement, et le plan doit rester opaque de bord a bord.
    surface.SetDrawColor(0, 0, 0, alpha)
    surface.DrawRect(0, 0, w, h)

    local mat = GetPlateMat()
    if not mat then return end

    -- Cadrage "cover" : l'image est agrandie jusqu'a couvrir la fenetre et
    -- deborde sur l'axe le plus long. Le ratio natif est conserve — un
    -- DrawTexturedRect(0, 0, w, h) la deformerait sur tout ecran qui n'est pas
    -- au ratio de l'image.
    local scale  = math.max(w / plateW, h / plateH)
    local dw, dh = plateW * scale, plateH * scale

    surface.SetMaterial(mat)
    surface.SetDrawColor(255, 255, 255, alpha)
    surface.DrawTexturedRect((w - dw) * 0.5, (h - dh) * 0.5, dw, dh)
end

net.Receive("ARK_SceauBarriere_Plate", function()
    local duration = tonumber(net.ReadFloat()) or 0
    local fadeIn   = tonumber(net.ReadFloat()) or 0
    local fadeOut  = tonumber(net.ReadFloat()) or 0

    -- Bornage local avant toute chose : la duree du plan ne depend jamais
    -- entierement d'une valeur recue.
    duration = math.Clamp(duration, 0, PLATE_MAX_DURATION)
    -- Ecrit en positif pour rejeter aussi NaN : "nan <= 0" vaut faux, donc une
    -- duree NaN aurait franchi ce filtre, et NaN defait ensuite TOUS les remparts
    -- d'un coup (comparaison de fin toujours fausse, alpha plein, timer jamais
    -- declenche) = ecran noir definitif.
    if not (duration > 0) then return end

    fadeIn  = math.Clamp(fadeIn,  PLATE_MIN_FADE, duration)
    fadeOut = math.Clamp(fadeOut, PLATE_MIN_FADE, duration)

    -- Les deux fondus ne peuvent pas se chevaucher : sinon l'opacite pleine
    -- n'est jamais atteinte et le plan fait un aller-retour incoherent.
    if fadeIn + fadeOut > duration then
        local k = duration / (fadeIn + fadeOut)
        fadeIn, fadeOut = fadeIn * k, fadeOut * k
    end

    -- Un second plan remplace le premier : jamais deux plans superposes.
    StopPlate()

    plate = {
        start    = RealTime(),
        duration = duration,
        fadeIn   = fadeIn,
        fadeOut  = fadeOut,
    }

    -- Hook de rendu pose A L'OUVERTURE et retire a la fermeture : hors de la
    -- fenetre du plan, il n'y a strictement rien a dessiner ni a evaluer.
    -- DrawOverlay est la derniere couche de rendu (deja utilisee par l'ecran de
    -- mort et l'overlay de KO), donc le plan passe bien par-dessus le HUD.
    hook.Add("DrawOverlay", PLATE_HOOK, DrawPlate)

    timer.Create(PLATE_TIMER, duration + PLATE_BACKSTOP_MARGE, 1, StopPlate)
end)

-- Ni un changement de map, ni une deconnexion, ni un changement de personnage
-- ne doit laisser un son en cours ou un plan a l'ecran.
hook.Add("ShutDown", "SceauBarriere_Shutdown", function()
    StopAllSounds()
    StopPlate()
end)

-- PAS de hook "ARK_OnCharacterSelected" ici : ce hook n'est lance que par des
-- fichiers sv_ (sv_characters_net, sv_characters_sql, sv_combat_menu), il ne
-- part donc JAMAIS cote client et le rempart serait purement decoratif.
-- Le changement de personnage est deja couvert par deux mecanismes reels :
--   1. le serveur appelle son propre Cleanup sur ARK_OnCharacterSelected, ce qui
--      coupe les sons et retire le plan par message reseau ;
--   2. le timer de backstop pose a la reception du plan (PLATE_TIMER) le retire
--      de toute facon a l'echeance, meme si aucun message n'arrive jamais.
-- Filet supplementaire, celui-la cote client et reellement declenche : si le
-- joueur local devient invalide ou meurt pendant le plan, on rend l'ecran.
hook.Add("Think", "SceauBarriere_LocalGuard", function()
    if not plate then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then
        -- Uniquement l'ecran : StopAllSounds couperait AUSSI le rituel d'un autre
        -- lanceur, alors que ce garde ne parle que du plan du joueur local.
        StopPlate()
    end
end)

-- La mini-cinematique de fin de grossissement a ete SUPPRIMEE (demande du
-- proprietaire) : plus aucun plan force chez les joueurs quand la barriere
-- finit de monter. Le message reseau ARK_SceauBarriere_Cine n'existe plus.

