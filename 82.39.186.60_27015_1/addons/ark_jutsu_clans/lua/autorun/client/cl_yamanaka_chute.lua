-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_yamanaka_chute.lua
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

-- Chute de l'Esprit — ce que la victime ressent.
--
-- Trois couches, et aucune ne lui retire le controle :
--   CAMERA  le sol se derobe. Plongee, roulis, champ qui s'ouvre, puis un
--           balancement qui s'amortit. Aucun deplacement reel, aucun degat :
--           une chute RESSENTIE.
--   VISEE   une derive lente du lacet, a corriger en permanence.
--   ECRAN   flou de mouvement, desaturation violette, vignette qui respire.
--
-- La rotation du deplacement, elle, n'est pas ici : elle doit tourner en
-- prediction, donc elle vit dans sh_yamanaka_chute.lua.
--
-- AUCUN HOOK PERMANENT. Les quatre hooks sont poses a la reception et retires
-- a l'echeance (OPTIMISATION.md §1) : quand personne n'est desoriente sur le
-- serveur, ce fichier ne coute rien du tout.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_YAM_CHUTE = ARK_YAM_CHUTE or {}

local H_VIEW  = "ARK_Chute_View"
local H_MOVE  = "ARK_Chute_Aim"
local H_PP    = "ARK_Chute_PP"
local H_HUD   = "ARK_Chute_HUD"

-- Etat GLOBAL : un lua_refresh en plein effet doit retrouver l'echeance, sinon
-- les hooks reinstalles n'ont plus rien pour s'arreter.
ARK_YAM_CHUTE.CL = ARK_YAM_CHUTE.CL or {}
local E = ARK_YAM_CHUTE.CL

local COL_VIOLET = Color(168, 106, 226)

-- En BOUCLE : toujours emis sur une entite, toujours coupe par StopSound.
local SND_COEUR = "player/heartbeat1.wav"

-- Table de post-process HOISTEE : mat_colourmodify garde les cles d'un appel a
-- l'autre, une table partagee ferait heriter les valeurs d'un autre effet
-- (OPTIMISATION.md §2).
local PP = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

local sc_voile = Color(0, 0, 0, 0)

-- Scratch de vue : une chute a la fois, zero allocation par frame.
local _vue = { origin = Vector(), angles = Angle(), fov = 90, drawviewer = true }

local function Fini()
    return not E.fin or CurTime() >= E.fin
end

local function Arreter()
    -- Couper le battement AVANT tout le reste : c'est le seul effet qui
    -- survivrait a la fin de la technique.
    local lp = LocalPlayer()
    if IsValid(lp) then lp:StopSound(SND_COEUR) end

    E.fin = nil
    hook.Remove("CalcView", H_VIEW)
    hook.Remove("CreateMove", H_MOVE)
    hook.Remove("RenderScreenspaceEffects", H_PP)
    hook.Remove("HUDPaint", H_HUD)
end

ARK_YAM_CHUTE.Arreter = Arreter

-- Progression 0 → 1 sur toute la duree.
local function Avancement()
    if not E.fin or not E.total or E.total <= 0 then return 1 end
    return math.Clamp(1 - (E.fin - CurTime()) / E.total, 0, 1)
end

-- ───────────────────────────────────────────────────────────────
-- La chute
-- ───────────────────────────────────────────────────────────────
-- Profil en deux temps, et c'est lui qui fait tout le ressenti :
--   0 → 0.22   LE DECROCHAGE. La camera plonge d'un coup, le champ s'ouvre.
--              C'est la seconde ou le sol disparait sous les pieds.
--   0.22 → 1   LE BALANCEMENT. Un tangage-roulis qui oscille et s'amortit,
--              comme quelqu'un qui cherche son equilibre. Il tombe exactement
--              a zero a l'echeance, pour que la camera revienne sans a-coup.
--
-- Une secousse constante sur toute la duree aurait donne du bruit ; c'est la
-- COURBE qui se lit comme une chute.
local function Profil()
    local t = Avancement()

    local decrochage = math.Clamp(t / 0.18, 0, 1)
    decrochage = decrochage * decrochage * (3 - 2 * decrochage)

    -- PLATEAU puis relachement, et surtout PAS une decroissance continue.
    --
    -- La premiere version amortissait en (1 - t)^2 : a 40 % de la duree
    -- l'intensite etait deja tombee au tiers, a 60 % il ne restait rien. Sur
    -- une technique de 3 s, l'ecran ne bougeait qu'une seconde — alors que la
    -- rotation du deplacement, elle, tenait un plateau jusqu'au dernier tiers.
    -- Les deux couches ne duraient pas la meme chose, et c'est la couche VUE,
    -- celle qu'on remarque, qui lachait la premiere.
    --
    -- Desormais l'intensite tient a fond jusqu'a 65 % puis se relache en
    -- douceur : meme forme que la rotation, et la cible sent l'effet pendant
    -- toute la duree qu'annonce la config.
    local amorti = 1
    if t > 0.65 then
        local k = (t - 0.65) / 0.35
        amorti = 1 - (k * k * (3 - 2 * k))
    end

    -- Oscillation lente, dephasee entre tangage et roulis pour que le
    -- mouvement soit elliptique et non un simple va-et-vient.
    local osc = math.sin(t * math.pi * 5.5)
    local osc2 = math.sin(t * math.pi * 3.7 + 1.2)

    return decrochage, amorti, osc, osc2
end

-- ───────────────────────────────────────────────────────────────
-- Reception
-- ───────────────────────────────────────────────────────────────
net.Receive("ARK_Chute_Debut", function()
    local duree = net.ReadFloat()
    if not duree or duree <= 0 then return end

    E.fin        = CurTime() + duree
    E.total      = duree
    E.derive     = net.ReadUInt(6)
    E.profondeur = net.ReadUInt(8)
    E.tangage    = net.ReadUInt(7)
    E.roulis     = net.ReadUInt(7)
    E.fovBonus   = net.ReadUInt(7)

    -- Sens de la derive tire une fois : subir toujours la meme la rendrait
    -- compensable de memoire.
    E.sens = (math.random(2) == 1) and 1 or -1

    -- Le souffle de la chute part deja du serveur sur la victime (SND_FALL).
    -- Ici on ne pose QUE le battement, et via EmitSound.
    --
    -- `player/heartbeat1.wav` EST UN SON EN BOUCLE. Il etait joue en
    -- `surface.PlaySound`, qui ne rend aucune poignee : le battement ne
    -- s'arretait donc JAMAIS, il restait dans la tete du joueur pour le reste
    -- de sa session. Les trois autres systemes du depot qui s'en servent
    -- (frenesie, berserker, chidori) l'appairent tous a un StopSound — c'est
    -- la seule facon correcte de l'employer.
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(SND_COEUR, 60, 100, 0.55) end

    -- ── Camera ────────────────────────────────────────────────
    -- Priorite -32767, juste APRES ARK_CINE (-32768) : une cinematique en cours
    -- garde la main, ce qui est le bon ordre — on ne secoue pas un plan
    -- scenarise. On reconstruit la vue de jeu par ARK_GetArkCameraTPSView, le
    -- meme helper qu'utilise ARK_CINE, puis on y ajoute l'offset : c'est la
    -- seule facon de composer avec ArkCam, puisque le premier hook qui rend une
    -- valeur gagne et qu'il n'existe aucun post-traitement.
    hook.Add("CalcView", H_VIEW, function(ply, origin, angles, fov)
        if Fini() then Arreter() return end
        if ply ~= LocalPlayer() or not IsValid(ply) or not ply:Alive() then
            Arreter()
            return
        end

        local base = ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(ply, angles, fov)
        if not base then
            _vue.origin:Set(origin)
            _vue.angles:Set(angles)
            _vue.fov = fov
        else
            _vue.origin:Set(base.origin)
            _vue.angles:Set(base.angles)
            _vue.fov = base.fov
        end

        local decrochage, amorti, osc, osc2 = Profil()

        -- Le sol se derobe : la camera descend et le champ s'ouvre.
        _vue.origin.z = _vue.origin.z - E.profondeur * decrochage * amorti

        _vue.angles.p = _vue.angles.p + E.tangage * decrochage * amorti * (0.55 + osc * 0.45)
        _vue.angles.r = _vue.angles.r + E.roulis  * decrochage * amorti * osc2

        _vue.fov = _vue.fov + E.fovBonus * decrochage * amorti
        _vue.drawviewer = true

        return _vue
    end)

    -- ── Derive de visee ───────────────────────────────────────
    -- Dans CreateMove et non en modifiant EyeAngles : c'est le chemin PREDIT,
    -- celui qu'utilise n'importe quel recul d'arme. Modifier les angles en
    -- dehors se fait ecraser au tick suivant et produit un tremblement.
    hook.Add("CreateMove", H_MOVE, function(cmd)
        if Fini() then return end
        if E.derive <= 0 then return end

        local _, amorti = Profil()

        -- Increment par frame, pas valeur absolue : une derive s'accumule, elle
        -- ne se pose pas. C'est ce qui oblige a corriger en continu au lieu de
        -- compenser une fois.
        local ang = cmd:GetViewAngles()
        ang.y = ang.y + E.sens * E.derive * amorti * FrameTime()
        cmd:SetViewAngles(ang)
    end)

    -- ── Ecran ─────────────────────────────────────────────────
    hook.Add("RenderScreenspaceEffects", H_PP, function()
        if Fini() then Arreter() return end

        local decrochage, amorti = Profil()
        local f = decrochage * amorti

        DrawMotionBlur(0.55 - f * 0.35, 0.35 + f * 0.45, 0.006)

        PP["$pp_colour_colour"]     = 1 - f * 0.55
        PP["$pp_colour_contrast"]   = 1 + f * 0.22
        PP["$pp_colour_brightness"] = -f * 0.04
        PP["$pp_colour_addb"]       = f * 0.12
        PP["$pp_colour_addr"]       = f * 0.05
        DrawColorModify(PP)
    end)

    -- ── Vignette ──────────────────────────────────────────────
    -- Dessinee et non `pp_vignette` : le post-process moteur est un
    -- interrupteur binaire sans fondu, inutilisable pour une intensite qui
    -- varie en continu — et il SURVIT a la mort et au respawn.
    hook.Add("HUDPaint", H_HUD, function()
        if Fini() then Arreter() return end

        local decrochage, amorti = Profil()
        local f = decrochage * amorti
        if f <= 0.01 then return end

        local w, h = ScrW(), ScrH()
        local n = 22
        local bande = h * 0.34 * f

        for i = 1, n do
            local k = i / n
            sc_voile.r, sc_voile.g, sc_voile.b = 12, 4, 22
            sc_voile.a = math.floor(math.Clamp(k * k * 165 * f, 0, 255))
            surface.SetDrawColor(sc_voile)

            local t = bande * (1 - k)
            surface.DrawRect(0, 0, w, t)
            surface.DrawRect(0, h - t, w, t)
            surface.DrawRect(0, 0, t * 1.7, h)
            surface.DrawRect(w - t * 1.7, 0, t * 1.7, h)
        end
    end)
end)

-- ───────────────────────────────────────────────────────────────
-- Filets
-- ───────────────────────────────────────────────────────────────
-- Le CalcView et le RenderScreenspaceEffects se coupent deja seuls a
-- l'echeance. Ce hook ne couvre que le cas ou AUCUN des deux ne tourne (joueur
-- mort, donc plus de rendu de vue) alors que CreateMove, lui, continue.
hook.Add("Think", "ARK_Chute_Filet", function()
    if not E.fin then return end
    if CurTime() >= E.fin then Arreter() return end

    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then Arreter() end
end)

-- Rechargement a chaud : les anciens hooks ont ete remplaces, l'echeance
-- conservee ne pilote plus rien. On coupe proprement plutot que de laisser une
-- camera penchee que rien ne redressera.
if E.fin then Arreter() end

hook.Add("ShutDown", "ARK_Chute_Shutdown", Arreter)

