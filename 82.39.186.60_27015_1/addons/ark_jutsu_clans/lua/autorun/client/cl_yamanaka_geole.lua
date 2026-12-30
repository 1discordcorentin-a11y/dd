-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_yamanaka_geole.lua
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

-- Geole de Paille — ce que voit le Yamanaka dans son pantin.
--
-- Le joueur est REELLEMENT a la position du pantin (le serveur l'y a place et
-- l'a rendu invisible). Il n'y a donc rien a truquer cote vue : la camera est
-- simplement recalee sur la tete du pantin plutot que sur un corps qu'on ne
-- voit pas, et l'ecran prend la teinte du bois et de la paille.
--
-- Aucun hook permanent : tout est pose a l'entree et retire a la sortie.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_GEOLE_CL = ARK_GEOLE_CL or {}
local E = ARK_GEOLE_CL

local H_VIEW = "ARK_Geole_View"
local H_PP   = "ARK_Geole_PP"
local H_HUD  = "ARK_Geole_HUD"

local COL_VIOLET = Color(168, 106, 226)
local COL_DIM    = Color(146, 136, 164)

local PP = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

local sc_txt = Color(255, 255, 255, 255)
local _vue   = { origin = Vector(), angles = Angle(), fov = 90, drawviewer = false }
local _hull  = { start = Vector(), endpos = Vector(),
                 mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5) }

local FONT = "ArkGeole_Info"
local function BuildFont()
    surface.CreateFont(FONT, {
        font = "Chinese Rocks Rg", extended = true,
        size = math.max(14, math.floor(ScrH() / 1080 * 22)),
        weight = 500, antialias = true,
    })
end
BuildFont()
hook.Add("OnScreenSizeChanged", "ArkGeole_Font", BuildFont)

local function Arreter()
    timer.Remove("ArkGeole_Resolution")
    E.actif = false
    E.pantin = nil
    hook.Remove("CalcView", H_VIEW)
    hook.Remove("RenderScreenspaceEffects", H_PP)
    hook.Remove("HUDPaint", H_HUD)
end

-- 19/12 : chat ouvert, la touche de sortie ne compte pas (taper un « g » dans un message sortait du pantin).
-- Meme drapeau que cl_revive.lua ; remis a faux a l'entree, au cas ou un FinishChat se serait perdu.
local chatOuvert = false
hook.Add("StartChat", "ArkGeole_ChatOuvert", function() chatOuvert = true end)
hook.Add("FinishChat", "ArkGeole_ChatFerme", function() chatOuvert = false end)

local function Entrer(pantin)
    E.actif  = true
    chatOuvert = false
    E.pantin = pantin
    E.t0     = CurTime()

    surface.PlaySound("physics/wood/wood_box_impact_soft2.wav")

    -- Aucune priorite n'est passee a hook.Add (le 4e argument ne serait lu que par
    -- une bibliotheque de crochets a priorites, absente du depot) : l'ordre face a
    -- ARK_CINE n'est pas garanti. Meme motif que la Chute de l'Esprit.
    hook.Add("CalcView", H_VIEW, function(ply, origin, angles, fov)
        if not E.actif then Arreter() return end
        if ply ~= LocalPlayer() or not IsValid(ply) or not ply:Alive() then
            Arreter()
            return
        end

        local p = E.pantin
        if not IsValid(p) then Arreter() return end

        -- Ancrage sur la TETE du pantin, pas sur son origine (qui est a ses
        -- pieds) : sinon on regarde le monde depuis le sol.
        local haut = p:OBBMaxs().z
        local eye  = p:GetPos() + Vector(0, 0, haut * 0.85 + 6)

        -- Vue a la troisieme personne, derriere la tete. Le joueur doit voir
        -- son pantin : c'est ce qui lui rappelle qu'il n'est pas dans son
        -- corps, et ce qui lui montre qu'on est en train de le frapper.
        local recul = 74
        local dir   = angles:Forward()

        _hull.start  = eye
        _hull.endpos = eye - dir * recul
        _hull.filter = { ply, p }
        _hull.mask   = MASK_SOLID

        local tr = util.TraceHull(_hull)
        local pos = tr.Hit and (tr.HitPos + tr.HitNormal * 4) or _hull.endpos

        _vue.origin:Set(pos)
        _vue.angles:Set(angles)
        _vue.fov = (ARK_CamFov and ARK_CamFov(fov) or fov)
        _vue.drawviewer = true

        return _vue
    end)

    hook.Add("RenderScreenspaceEffects", H_PP, function()
        if not E.actif then Arreter() return end

        -- Fondu d'entree : l'esprit met un instant a s'installer dans le bois.
        local f = math.Clamp((CurTime() - E.t0) / 0.8, 0, 1)
        local k = 1 - f

        DrawMotionBlur(0.6 - k * 0.3, 0.25 + k * 0.5, 0.008)

        -- Teinte de paille : desature et tire vers l'ambre. On ne voit plus le
        -- monde avec des yeux, mais a travers un pantin.
        PP["$pp_colour_colour"]     = 0.72
        PP["$pp_colour_contrast"]   = 1.06
        PP["$pp_colour_brightness"] = -0.02 - k * 0.06
        PP["$pp_colour_addr"]       = 0.045
        PP["$pp_colour_addg"]       = 0.02
        DrawColorModify(PP)
    end)

    hook.Add("HUDPaint", H_HUD, function()
        if not E.actif then Arreter() return end
        if _G.ARK_ECRAN_VIDE then return end   -- écran vide (F6)

        local w, h = ScrW(), ScrH()
        local s = math.max(1, ScrH() / 1080)

        sc_txt.r, sc_txt.g, sc_txt.b, sc_txt.a = COL_VIOLET.r, COL_VIOLET.g, COL_VIOLET.b, 220
        draw.SimpleText("ESPRIT DANS LE PANTIN", FONT, w * 0.5, 40 * s,
            sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        sc_txt.r, sc_txt.g, sc_txt.b, sc_txt.a = COL_DIM.r, COL_DIM.g, COL_DIM.b, 170
        draw.SimpleText("Votre corps est resté là-bas   ·   relancez la technique ou appuyez sur G pour revenir",
            FONT, w * 0.5, h - 46 * s, sc_txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end)
end

net.Receive("ARK_Geole_State", function()
    local actif = net.ReadBool()
    local p     = net.ReadEntity()
    local idx   = net.ReadUInt(13)

    if not actif then
        timer.Remove("ArkGeole_Resolution")
        Arreter()
        return
    end

    if IsValid(p) then
        timer.Remove("ArkGeole_Resolution")
        Entrer(p)
        return
    end

    -- ENTITE PAS ENCORE ARRIVEE. La portee etant illimitee, le pantin etait
    -- hors du PVS jusqu'a la teleportation : le message peut precéder sa
    -- replication. On la retente pendant deux secondes plutot que d'abandonner
    -- — sinon le joueur se retrouve deplace dans son pantin, mais avec sa
    -- camera restee sur place et aucune interface.
    if idx <= 0 then return end

    local essais = 0
    timer.Create("ArkGeole_Resolution", 0.05, 40, function()
        essais = essais + 1

        local e = Entity(idx)
        if IsValid(e) and e:GetClass() == "ent_yamanaka_pantin" then
            timer.Remove("ArkGeole_Resolution")
            Entrer(e)
        elseif essais >= 40 then
            -- Deux secondes sans rien : on previent le serveur plutot que de
            -- laisser le joueur coince, invisible et immobile, sans image.
            net.Start("ARK_Geole_Rompre")
            net.SendToServer()
        end
    end)
end)

-- Touche de sortie, lue EN BRUT.
--
-- Relancer la technique reste la voie normale. Mais elle traverse une
-- quarantaine de gardes cote serveur, et il suffit qu'une seule s'applique
-- pour laisser le joueur enferme dans son pantin. `input.IsKeyDown` ne depend
-- d'aucun focus VGUI ni d'aucun bind : c'est la lecture qu'on ne peut pas lui
-- confisquer. Seuls le chat et la console ouverts la suspendent (voir chatOuvert).
local gPrev = false

hook.Add("Think", "ArkGeole_Sortie", function()
    if not E.actif then gPrev = false return end

    local down = input.IsKeyDown(KEY_G)
    if down and not gPrev and not chatOuvert and not gui.IsConsoleVisible() then
        net.Start("ARK_Geole_Rompre")
        net.SendToServer()
    end
    gPrev = down
end)

-- Filet LOCAL, sans reseau : un etat qui deplace la camera ne doit jamais
-- pouvoir rester colle si un message se perd. Le hook ne coute qu'un test tant
-- que la technique dort.
hook.Add("Think", "ArkGeole_Filet", function()
    if not E.actif then return end

    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not IsValid(E.pantin) then Arreter() end
end)

-- Rechargement a chaud : les hooks poses ont ete remplaces, l'etat conserve ne
-- pilote plus rien. On coupe plutot que de laisser une camera orpheline.
if E.actif then Arreter() end

hook.Add("ShutDown", "ArkGeole_Shutdown", Arreter)

