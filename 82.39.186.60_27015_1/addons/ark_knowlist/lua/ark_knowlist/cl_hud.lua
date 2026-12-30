-- oink.industries
-- lua source: addons/ark_knowlist/lua/ark_knowlist/cl_hud.lua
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

if SERVER then return end

hook.Add("InitPostEntity", "ARK_KnowList_Init", function()
    LocalPlayer().Ark_KnownCharacters = LocalPlayer().Ark_KnownCharacters or {}
end)

include("sh_shared.lua")

function ARK_KnowList_ClientIsKnown(targetEnt)
    if not IsValid(targetEnt) or not targetEnt:IsPlayer() then return false end

    local charId = targetEnt:GetNWInt("CharacterId", 0)

    if charId <= 0 then return false end

    if targetEnt == LocalPlayer() then return true end

    local lp = LocalPlayer()
    if not lp.Ark_KnownCharacters then return false end
    return lp.Ark_KnownCharacters[charId] == true
end

surface.CreateFont("ArkKnowListFont", {
    font = "Chinese Rocks Rg",
    size = 24,
    weight = 700
})

surface.CreateFont("ArkKnowListFontSmall", {
    font = "Poppins",
    size = 13,
    weight = 500
})

-- Colors reutilisees (seul .a varie avec la distance). Evite ~5 Color()
-- neufs par joueur visible par frame. RGB constant, .a ecrit en place.
local C_SHADOW   = Color(0, 0, 0, 255)
local C_NAME     = Color(255, 255, 255, 255)
local C_UNKNOWN  = Color(255, 255, 255, 255)
local C_HPBG     = Color(20, 20, 20, 255)
local C_HPBORDER = Color(0, 0, 0, 255)
local C_HPFILL   = Color(255, 210, 40, 255)

-- Portee d'affichage du nameplate (HU) : plus grand = visible de plus loin.
local KL_VIEW_DIST = 650
local KL_VIEW_DIST_SQR = KL_VIEW_DIST * KL_VIEW_DIST

-- Largeur de "inconnue" mesuree une seule fois (string constante).
local UNKNOWN_W

-- Cache par joueur rafraichi a 10Hz (flags hide, known, nom resolu, mesure
-- texte, offset tete). Le rendu par frame ne fait plus que des maths scalaires
-- + les draws. HP reste lu par frame (barre parfaitement live).
local plyCache = {}
local focus, pending, pendingSince
local nextSelection = 0
local emphasis = {}
local candidates = {}
local focusDot = math.cos(math.rad(8))
local keepDot = math.cos(math.rad(10))
local nearbyDot = math.cos(math.rad(16))
local traceData = { mask = MASK_VISIBLE }
local traceEnd = Vector(0, 0, 0)

-- Invisibilites de ce monde : la plaque ne doit pas trahir un joueur invisible
-- qu'on vise (le trace ne touche pas les joueurs). Seules deux etaient
-- couvertes : l'Eclaireur, la taupe, la liquefaction, la brume Karatachi et
-- Izuno affichaient leur nom a 650 u. Un Byakugan ou un Tenseigan, lui, les
-- voit (cl_hyuga_byakugan.lua) : il garde le nom.
local INVISIBLES = {
    "Ark_PalourdeInvisible", "Ark_Invisible", "Ark_EclaireurInvisible",
    "TaupeDoton_Underground", "Hozuki_Liquefaction_Active", "Ark_KaraBrumeHidden",
    "Ark_IzunoInvisBlinkHidden", "Ark_KamuiIntangActive", "Ark_AburameEssaim",
}

local function Hidden(ply)
    -- Staff, chat, autres dimensions, a terre pendant un convoi : cache pour tout le monde.
    if ARK_StaffCache(ply) or ply:GetNWBool("Ark_IsCat", false)
        or ply:GetNWBool("Ark_KamuiActive", false) or ply:GetNWBool("InMugenRealm", false)
        or ply:GetNWBool("Ark_ConvoiTombe", false) then
        return true
    end
    -- Dans une autre salle des Poings du Hakke que nous (cl_hyuga_hakke.lua).
    if ARK_HakkeCache ~= nil and ARK_HakkeCache(ply) then return true end
    -- Hors de l'illusion ou nous sommes (genjutsu, cl_sub_genjutsu.lua) : son nom disparait avec lui.
    if ARK_GenjutsuCache ~= nil and ARK_GenjutsuCache(ply) then return true end
    local invisible = false
    for i = 1, #INVISIBLES do
        if ply:GetNWBool(INVISIBLES[i], false) then invisible = true break end
    end
    local lp = LocalPlayer()
    -- Agent des forces speciales dans l'ombre (NW2, ArkFS_Ombre) : son nom ne le trahit plus (18/11/2026,
    -- « les joueurs voient nos noms »). Ses camarades du meme village, qui le voient en silhouette, le gardent.
    if not invisible and ply:GetNW2Bool("ArkFS_Ombre", false) then
        local FS = ARK_FS
        if FS and IsValid(lp) and FS.EstMembre(lp) and FS.Village(lp) == FS.Village(ply) then return false end
        invisible = true
    end
    if not invisible then return false end
    return not (ARK_HyugaVisionActive and IsValid(lp) and ARK_HyugaVisionActive(lp))
end

hook.Add("EntityRemoved", "ARK_KnowList_CachePurge", function(ent)
    plyCache[ent] = nil
    emphasis[ent] = nil
    if focus == ent then focus = nil end
    if pending == ent then pending = nil end
end)

-- Vector scratch pour ToScreen (zero alloc par frame).
local scratchHead = Vector(0, 0, 0)

local function DrawCharacterName(ply, localPly, lx, ly, lz, now)
    local pos = ply:GetPos()
    local px, py, pz = pos.x, pos.y, pos.z

    -- Cull distance EN PREMIER (scalaire, aucun alloc/NW/ToScreen).
    local dx0, dy0, dz0 = px - lx, py - ly, pz - lz
    if dx0 * dx0 + dy0 * dy0 + dz0 * dz0 > KL_VIEW_DIST_SQR then return end

    local c = plyCache[ply]
    if not c then c = { t = 0 } plyCache[ply] = c end
    if not emphasis[ply] and (c.show or 0) <= 0 then return end
    if now >= c.t then
        c.t = now + 0.1
        c.hidden = Hidden(ply)
        if not c.hidden then
            c.known = ARK_KnowList_ClientIsKnown(ply)
            -- plaque au-dessus de la tete : « ???? » meme pour le staff, sauf en mode staff
            c.name  = KL_DisplayName(localPly, ply, true)
            -- Agent des forces speciales MASQUE : son nom de code au lieu de « ???? » (Slayn, 20/11/2026).
            -- Demasque, il redevient un joueur comme un autre : son nom s'il est connu, « ??? » sinon (Slayn,
            -- 21/11 : « on voit leur nom de force speciale meme demasques »). Le test sur « ??? » seul prenait
            -- l'inconnu demasque et laissait le masque d'un joueur connu (« ???? », ARK_NOM_MASQUE). Mode staff :
            -- le staff garde « Prenom (anonyme) ». Dans l'ombre, Hidden() le cache toujours en entier.
            if (c.name == "???" or c.name == ARK_NOM_MASQUE) and ARK_EstMasque and ARK_EstMasque(ply)
               and ARK_FS and ARK_FS.NomCode then
                local code = ARK_FS.NomCode(ply)
                if code ~= "" then c.name = code end
            end
            surface.SetFont("ArkKnowListFont")
            c.w, c.h = surface.GetTextSize(c.name)
            c.headZ = ply:OBBMaxs().z + 25
        end
    end
    if c.hidden then c.show, c.detail = 0, 0 return end

    local hz = pz + (c.headZ or 89)

    local target = emphasis[ply] or 0
    local step = math.min(FrameTime(), 0.1) / 0.18
    c.show = math.Approach(c.show or 0, target, step)
    c.detail = math.Approach(c.detail or 0, ply == focus and 1 or 0, step)
    if c.show <= 0 then return end

    -- Alpha depuis la distance pieds -> tete (meme origine qu'avant).
    local ddx, ddy, ddz = px - lx, py - ly, hz - lz
    local dist = math.sqrt(ddx * ddx + ddy * ddy + ddz * ddz)
    local alpha = 255 - (dist / KL_VIEW_DIST) * 255
    if alpha <= 0 then return end
    if alpha > 255 then alpha = 255 end
    alpha = alpha * c.show

    scratchHead.x, scratchHead.y, scratchHead.z = px, py, hz
    local scrPos = scratchHead:ToScreen()
    if not scrPos.visible then return end

    local known, charName, w, h = c.known, c.name, c.w, c.h

    local nameY = known and (scrPos.y - h / 2) or (scrPos.y - h / 2 + 10)

    C_SHADOW.a = alpha
    draw.SimpleText(
        charName,
        "ArkKnowListFont",
        scrPos.x + 1 - w / 2,
        nameY + 1,
        C_SHADOW
    )

    C_NAME.a = alpha
    draw.SimpleText(
        charName,
        "ArkKnowListFont",
        scrPos.x - w / 2,
        nameY,
        C_NAME
    )

    if not known then
        if not UNKNOWN_W then
            surface.SetFont("ArkKnowListFontSmall")
            UNKNOWN_W = surface.GetTextSize("inconnue")
        end

        C_UNKNOWN.a = alpha
        draw.SimpleText(
            "inconnue",
            "ArkKnowListFontSmall",
            scrPos.x - UNKNOWN_W / 2,
            nameY + h - 2,
            C_UNKNOWN
        )
    end

    if known and c.detail > 0 then
        alpha = alpha * c.detail
        local hp    = ply:GetNWInt("Ark_HP", 0)
        local maxhp = ply:GetNWInt("Ark_MaxHP", 100)
        maxhp = math.max(maxhp, 1)
        local ratio = math.Clamp(hp / maxhp, 0, 1)

        local barWidth  = 90
        local barHeight = 10

        local bx = scrPos.x - barWidth / 2
        local by = scrPos.y + h / 2 + 4

        -- Bordure noire legere autour de la barre
        C_HPBORDER.a = alpha
        draw.RoundedBox(3, bx - 1, by - 1, barWidth + 2, barHeight + 2, C_HPBORDER)

        C_HPBG.a = alpha
        draw.RoundedBox(2, bx, by, barWidth, barHeight, C_HPBG)

        -- Remplissage jaune opaque
        C_HPFILL.a = alpha
        draw.RoundedBox(
            2,
            bx + 1,
            by + 1,
            (barWidth - 2) * ratio,
            barHeight - 2,
            C_HPFILL
        )
    end
end

-- Active set 5Hz : seuls les joueurs a portee (650u) sont candidats au rendu.
-- La boucle HUDPaint n'itere plus les 40-48 connectes par frame. Les dormants
-- sont exclus (leur position est perimee : plaque fantome derriere les murs).
local activeSet = {}
local activeN = 0

timer.Create("ARK_KnowList_ActiveSet", 0.2, 0, function()
    activeN = 0
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local lpPos = lp:GetPos()
    for _, ply in player.Iterator() do   -- meme liste, meme ordre, sans copie 5 fois/s (19/12/2026)
        if ply ~= lp and IsValid(ply) and not ply:IsDormant()
           and lpPos:DistToSqr(ply:GetPos()) < KL_VIEW_DIST_SQR then
            activeN = activeN + 1
            activeSet[activeN] = ply
        end
    end
    for i = activeN + 1, #activeSet do activeSet[i] = nil end
end)

-- Selection a 10 Hz, trois tests de visibilite maximum par passage.
-- Les positions du HUD et les fondus restent recalcules a chaque image.
local cvCone   -- coupe-circuit serveur ark_hud_noms_cone (sh_ark_hud_reglages.lua) : 0 = Hidden() d'abord, comme avant
local function SelectLookTarget(lp, eye, aim, now)
    if now < nextSelection then return end
    nextSelection = now + 0.1
    cvCone = cvCone or GetConVar("ark_hud_noms_cone")
    local apres = cvCone == nil or cvCone:GetBool()
    table.Empty(candidates)
    table.Empty(emphasis)
    local lpPos = lp:GetPos()
    for i = 1, activeN do
        local ply = activeSet[i]
        -- 09/12/2026 (FPS) : Hidden() (une quinzaine de lectures reseau) seulement pour qui est dans le
        -- cone de 16 degres, apres les tests de distance et d'angle. Meme liste de candidats qu'avant ;
        -- l'affichage refait de toute facon son propre Hidden() (DrawCharacterName).
        if IsValid(ply) and ply:Alive() and not ply:IsDormant() and (apres or not Hidden(ply)) then
            local pos = ply:GetPos()
            if lpPos:DistToSqr(pos) <= KL_VIEW_DIST_SQR then
                local z = pos.z + ply:OBBMaxs().z * 0.75
                local x, y, dz = pos.x - eye.x, pos.y - eye.y, z - eye.z
                local distance = math.sqrt(x*x + y*y + dz*dz)
                local dot = distance > 0 and (aim.x*x + aim.y*y + aim.z*dz) / distance or -1
                if dot >= nearbyDot and (not apres or not Hidden(ply)) then
                    candidates[#candidates + 1] = {ply = ply, dot = dot, z = z, distance = distance}
                end
            end
        end
    end
    table.sort(candidates, function(a, b)
        if a.dot == b.dot then return a.distance < b.distance end
        return a.dot > b.dot
    end)
    local best, bestDot, retained, retainedDot
    traceData.start, traceData.filter = eye, lp
    for i = 1, math.min(3, #candidates) do
        local c = candidates[i]
        local pos = c.ply:GetPos()
        traceEnd.x, traceEnd.y, traceEnd.z = pos.x, pos.y, c.z
        traceData.endpos = traceEnd
        local tr = util.TraceLine(traceData)
        if not tr.StartSolid and (not tr.Hit or tr.Entity == c.ply) then
            emphasis[c.ply] = 0.35
            if not best and c.dot >= focusDot then best, bestDot = c.ply, c.dot end
            if c.ply == focus and c.dot >= keepDot then retained, retainedDot = focus, c.dot end
        end
    end
    if retained and (not best or best == retained or bestDot < retainedDot + 0.006) then
        focus = retained
        pending = nil
    elseif best == focus then
        pending = nil
    elseif best then
        if pending ~= best then pending, pendingSince = best, now end
        focus = retained
        if now - pendingSince >= 0.12 then focus, pending = best, nil end
    else
        focus, pending = nil, nil
    end
    if focus then emphasis[focus] = 1 end
end

hook.Add("HUDPaint", "DrawKnowListNameAboveHeads", function()
    if _G.ARK_CINEMA_ACTIVE then return end
    if activeN == 0 then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    -- La camera reelle fait autorite, y compris en troisieme personne libre.
    local lpPos   = lp:GetPos()
    local eyePos  = EyePos()
    local aimVec  = EyeAngles():Forward()
    local now     = RealTime()
    SelectLookTarget(lp, eyePos, aimVec, now)

    local lx, ly, lz = lpPos.x, lpPos.y, lpPos.z

    for i = 1, activeN do
        local ply = activeSet[i]
        -- IsValid+Alive par frame : disparition instantanee a la mort.
        if IsValid(ply) and ply:Alive() and not ply:IsDormant() then
            DrawCharacterName(ply, lp, lx, ly, lz, now)
        end
    end
end)

