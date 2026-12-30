-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/cam/cl_ark_cinematic.lua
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

-- Helper de cinématique caméra.
--
-- RÈGLE : une cinématique PART de la caméra de jeu et y REVIENT. Jamais de
-- coupe sèche à l'entrée ni à la sortie — c'est ce qui fait la fluidité des
-- caméras de transformation. Concrètement, à chaque frame on recalcule la vue
-- TPS qu'ArkCam AURAIT produite (ARK_GetArkCameraTPSView, qui suit la souris
-- du joueur en temps réel) et on interpole entre elle et la vue scénarisée :
-- entrée en fondu, sortie en fondu, aucun saut même si le joueur bouge.
--
-- Le hook s'installe en priorité négative pour passer avant ArkCam, et se
-- retire tout seul à la fin (un hook de rendu permanent pour un one-shot est
-- interdit, cf. OPTIMISATION.md).

if not CLIENT then return end

ARK_CINE = ARK_CINE or {}

local HOOK_NAME = "ARK_Cine_CalcView"

-- Accélération/décélération douce (dérivée nulle aux extrémités).
local function Smooth(t)
    t = math.Clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

-- Scratch réutilisés : une cinématique à la fois, zéro alloc par frame.
local _view   = { origin = Vector(), angles = Angle(), fov = 90, drawviewer = true }
local _cine   = { origin = Vector(), angles = Angle(), fov = 90 }
local _hull   = { start = Vector(), endpos = Vector(), mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4) }

local active = nil

--- Un plan est-il en cours ? (ArkCam lui cede la camera.)
function ARK_CINE.Actif() return active ~= nil end

function ARK_CINE.Stop()
    if not active then return end
    active = nil
    hook.Remove("CalcView", HOOK_NAME)

    -- Un clignement PROGRAMMÉ mais pas encore parti n'a plus d'objet : le plan
    -- s'est arrêté avant (mort, changement de carte). On annule le départ.
    --
    -- ON NE TOUCHE PAS AU CLIGNEMENT DÉJÀ EN COURS, et c'est important : à la
    -- fin normale d'un plan, `Stop` passe PENDANT le clignement — c'est même
    -- tout l'intérêt, il couvre ce moment précis. L'interrompre ici rouvrirait
    -- les paupières pile sur le raccord qu'on voulait cacher.
    timer.Remove("ARK_Cine_BlinkStart")
end

-- ── Le clignement ───────────────────────────────────────────────────────────
--
--  DEUX PAUPIÈRES QUI SE FERMENT ET SE ROUVRENT, pas un fondu au noir. La
--  différence se voit : un fondu assombrit tout l'écran d'un coup, un
--  clignement pince — le haut descend, le bas monte, et ça se referme sur une
--  ligne. C'est ce mouvement-là qu'on reconnaît comme un œil.
--
--  La fermeture est RAPIDE et l'ouverture LENTE, comme un vrai clignement : on
--  ferme en un tiers du temps, on rouvre sur les deux tiers restants.

local BLINK_HOOK = "ARK_Cine_Blink"

local clin = nil          -- { debut, duree }

local function BlinkCourbe(t)
    -- 0 = ouvert, 1 = fermé. Fermeture sur 35 %, ouverture sur le reste.
    if t < 0.35 then return Smooth(t / 0.35) end
    return 1 - Smooth((t - 0.35) / 0.65)
end

--- Déclenche un clignement. `duree` : sa durée totale ; `delai` : dans combien
--- de temps il commence.
function ARK_CINE.Cligner(duree, delai)
    duree = math.max(0.05, tonumber(duree) or 0.5)
    delai = math.max(0, tonumber(delai) or 0)

    timer.Create("ARK_Cine_BlinkStart", delai, 1, function()
        clin = { debut = CurTime(), duree = duree }

        -- POSÉ SEULEMENT LE TEMPS DU CLIGNEMENT. Un crochet de rendu permanent
        -- pour un événement d'une demi-seconde, c'est un test par image et par
        -- joueur, pour rien (OPTIMISATION.md).
        hook.Add("HUDPaintBackground", BLINK_HOOK, function()
            local c = clin
            if not c then hook.Remove("HUDPaintBackground", BLINK_HOOK) return end

            local t = (CurTime() - c.debut) / c.duree
            if t >= 1 then
                clin = nil
                hook.Remove("HUDPaintBackground", BLINK_HOOK)
                return
            end

            local k = BlinkCourbe(t)
            if k <= 0.001 then return end

            -- Les deux paupières, plus qu'à moitié chacune : elles se
            -- chevauchent au plus fermé, sinon on verrait une fente claire au
            -- milieu au moment précis où l'écran doit être noir.
            local w, h = ScrW(), ScrH()
            local p = h * 0.52 * k

            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawRect(0, 0, w, p)
            surface.DrawRect(0, h - p, w, p)
        end)
    end)
end

--[[
    ARK_CINE.Play(opts)

    opts.duration  : durée totale en secondes (défaut 4)
    opts.blendIn   : durée du fondu depuis la caméra de jeu (défaut 0.6)
    opts.blendOut  : durée du fondu de retour (défaut 0.9)
    opts.shot      : function(ply, t, base) -> origin, angles, fov
                     t = progression 0→1 sur la partie scénarisée.
                     base = vue de jeu courante (lecture seule).
    opts.onEnd     : callback optionnel en fin de cinématique.
    opts.blink     : durée d'un CLIGNEMENT qui couvre le retour (0 = aucun).
    opts.libre     : vue posée loin du joueur (point de vue du staff) : pas de
                     garde anti-mur depuis les yeux du joueur, qui la ramènerait
                     contre le premier mur entre eux.

    LE CLIGNEMENT, ET POURQUOI IL VAUT MIEUX QU'UN FONDU DE CAMÉRA. Ramener la
    caméra en interpolant, c'est montrer le trajet : l'œil suit le mouvement et
    comprend qu'on l'a déplacé. Un clignement ne montre RIEN — les paupières se
    ferment sur le plan et se rouvrent sur le jeu, et le cerveau recolle les
    deux images tout seul, comme il le fait mille fois par jour.

    Il se déclenche avant la fin pour que le noir soit complet À l'instant du
    retour, et se rouvre après : le raccord tombe dans l'obscurité.

    La vue renvoyée par `shot` est clampée à la géométrie : jamais de caméra
    dans un mur, même si le joueur est dos à un obstacle.
]]
function ARK_CINE.Play(opts)
    if not istable(opts) or not isfunction(opts.shot) then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local duration = math.max(0.1, tonumber(opts.duration) or 4)
    local blendIn  = math.max(0, tonumber(opts.blendIn) or 0.6)
    local blendOut = math.max(0, tonumber(opts.blendOut) or 0.9)
    -- Les fondus ne peuvent pas se chevaucher : sinon la vue scénarisée
    -- n'est jamais atteinte et le mouvement devient incohérent.
    if blendIn + blendOut > duration then
        local k = duration / (blendIn + blendOut)
        blendIn, blendOut = blendIn * k, blendOut * k
    end

    local blink = math.max(0, tonumber(opts.blink) or 0)

    ARK_CINE.Stop()
    active = {
        start = CurTime(), duration = duration,
        blendIn = blendIn, blendOut = blendOut,
        shot = opts.shot, onEnd = opts.onEnd,
        blink = blink, libre = opts.libre == true,
    }

    -- LE CLIGNEMENT COUVRE LE RACCORD, il ne le suit pas. Il commence assez
    -- tôt pour que l'écran soit NOIR au moment où la caméra rentre : fermeture
    -- pendant la fin du plan, ouverture une fois revenu au jeu.
    if blink > 0 then ARK_CINE.Cligner(blink, duration - blink * 0.45) end

    hook.Add("CalcView", HOOK_NAME, function(viewPly, origin, angles, fov)
        local a = active
        if not a then return end
        -- Le joueur mort rend la camera : c'est ICI que le filet doit vivre, pas
        -- dans un hook exterieur. Ce test tourne deja a chaque frame de
        -- cinematique, l'ajout ne coute rien, et il ne peut pas etre rate.
        if viewPly ~= LocalPlayer() or not IsValid(viewPly) or not viewPly:Alive() then
            ARK_CINE.Stop()
            return
        end

        local elapsed = CurTime() - a.start
        if elapsed >= a.duration then
            local cb = a.onEnd
            ARK_CINE.Stop()
            if cb then cb() end
            -- ArkCam a pu ceder cette frame-ci (cinematique encore active quand il
            -- est passe) : rendre la vue de jeu, sinon une frame a la 1re personne.
            return ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(viewPly, angles, fov) or nil
        end

        -- Vue de jeu de CETTE frame (suit la souris) : départ et arrivée.
        local base = ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(viewPly, angles, fov)
        if not base then
            base = { origin = origin, angles = angles, fov = fov, drawviewer = true }
        end

        -- Poids de la vue scénarisée : 0 = caméra de jeu, 1 = plan cadré.
        local weight = 1
        if elapsed < a.blendIn and a.blendIn > 0 then
            weight = Smooth(elapsed / a.blendIn)
        elseif a.blendOut > 0 and elapsed > a.duration - a.blendOut then
            weight = Smooth((a.duration - elapsed) / a.blendOut)
        end

        -- Progression du plan lui-même, indépendante des fondus.
        local t = math.Clamp(elapsed / a.duration, 0, 1)
        local cOrigin, cAngles, cFov = a.shot(viewPly, t, base)
        if not cOrigin then return base end

        _cine.origin = cOrigin
        _cine.angles = cAngles or base.angles
        _cine.fov    = tonumber(cFov) or base.fov

        -- Anti-mur sur la position scénarisée uniquement (la vue de jeu est
        -- déjà clampée par ArkCam).
        if not a.libre then
            _hull.start  = viewPly:EyePos()
            _hull.endpos = _cine.origin
            _hull.filter = viewPly
            _hull.mask   = MASK_SOLID
            local tr = util.TraceHull(_hull)
            if tr.Hit then
                _cine.origin = tr.HitPos + tr.HitNormal * 5
            end
        end

        _view.origin     = LerpVector(weight, base.origin, _cine.origin)
        _view.angles     = LerpAngle(weight, base.angles, _cine.angles)   -- gère le passage 359°→0°
        _view.fov        = Lerp(weight, base.fov, _cine.fov)
        _view.drawviewer = true
        return _view
    end, -32768)   -- avant ArkCam_CalcView
end

-- Filet de securite : jamais de camera bloquee.
--
-- Il y avait ici un hook "ARK_OnCharacterSelected" cense couvrir la mort et le
-- changement de personnage. Il ne servait A RIEN : ce hook n'est lance que par
-- des fichiers sv_ (sv_characters_net, sv_characters_sql, sv_combat_menu), il
-- ne part donc jamais cote client. Le filet annonce n'existait pas.
--
-- Le filet vit desormais dans le CalcView lui-meme (voir plus haut) : c'est le
-- SEUL endroit garanti de tourner pendant une cinematique, donc le seul qui ne
-- puisse pas etre rate. Il coupe des que le joueur local devient invalide ou
-- meurt, et la duree maximale du plan y met fin de toute facon.
--
-- On n'ajoute deliberement PAS de hook "PlayerSpawn" ici : GM:PlayerSpawn est un
-- hook SERVEUR, s'y fier cote client reproduirait exactement le defaut qu'on
-- vient de corriger. (Deux fichiers client du projet en dependent pourtant :
-- ark_core/hp/cl_ko_pain_pp_vignette.lua et ark_kenjutsu cl_kenjutsu_back.lua —
-- a verifier un jour, hors sujet ici.)
--
-- ShutDown, lui, se declenche bien cote client : la cinematique ne survit pas au
-- changement de map.
hook.Add("ShutDown", "ARK_Cine_ResetOnShutdown", function() ARK_CINE.Stop() end)

