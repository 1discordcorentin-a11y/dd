-- oink.industries
-- lua source: addons/ark_festival/lua/ark_festival/cl_courses.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────


-- Le coureur : son chrono, ses étapes, l'abandon (R maintenu), les verrous prédits.
--
-- Rien n'est jugé ici : le serveur mesure le temps et les étapes. Les crochets n'existent que le
-- temps d'une course, et seulement chez celui qui court.

if not CLIENT then return end

local F = ARK_FESTIVAL
local PH = F.PHASE
local S, COL = F.S, F.COL

local C = { phase = PH.RIEN }
F.Course = C
local NOM = "ARK_Fest_Course"

-- ── Les mêmes refus que le serveur, pour ne rien prédire de faux ────────────

-- Les coureurs se traversent : la caméra de jeu les traverse aussi (cl_ark_camera.lua). Sinon, dès qu'une chute les
-- remet au même point, elle bute dans l'autre et l'écran tremble jusqu'à l'arrivée.
ARK_CAM_TRAVERSE = ARK_CAM_TRAVERSE or {}

local function Verrouiller(oui)
    ARK_CAM_TRAVERSE[NOM] = oui and true or nil
    if oui then
        hook.Add("Ark_DeplacementRefuse", NOM, function(ply) if ply == LocalPlayer() then return true end end)
        hook.Add("StartCommand", NOM, function(ply, cmd) if ply == LocalPlayer() then cmd:RemoveKey(IN_DUCK) end end)
    else
        hook.Remove("Ark_DeplacementRefuse", NOM)
        hook.Remove("StartCommand", NOM)
    end
end

-- ── Affichage ───────────────────────────────────────────────────────────────

local rDepuis = nil
local txtTemps, txtA = "", -1        -- le temps est récrit dix fois par seconde, pas à chaque image

local function Etapes(cx, y, n, fait, a)
    if n <= 0 then return end
    local w, g = math.min(S(26), S(300) / n), S(5)
    local x = cx - (n * w + (n - 1) * g) / 2
    for i = 1, n do
        if i <= fait then surface.SetDrawColor(COL.GLACE.r, COL.GLACE.g, COL.GLACE.b, a)
        else surface.SetDrawColor(255, 255, 255, 56 * a / 255) end
        surface.DrawRect(x + (i - 1) * (w + g), y, w, S(3))
    end
end

local function Peindre()
    if _G.ARK_CINEMA_ACTIVE or not ARK_UI then return end
    local a = 255 * math.Clamp((SysTime() - C.vu) / 0.25, 0, 1)
    local cx, y = ScrW() / 2, S(72)
    local M, H = TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP

    if C.phase == PH.FINI then
        F.Voile(cx, ScrH() * 0.36, S(760), S(300), 210 * a / 255)
        F.Texte(C.titre, "ARK_Fest_Sur", cx, ScrH() * 0.36 - S(62), COL.GLACE, M, H, a)
        F.Texte(C.tempsTxt, "ARK_Fest_Grand", cx, ScrH() * 0.36 - S(50), COL.BLANC, M, H, a)
        F.Texte(C.verdict, "ARK_Fest_CorpsB", cx, ScrH() * 0.36 + S(46), C.record and COL.OR or COL.TEXTE, M, H, a)
        return
    end

    F.Voile(cx, y + S(34), S(560), S(210), 235 * a / 255)
    if C.phase == PH.COURSE then
        local t = math.max(0, CurTime() - C.t0)
        local d = math.floor(t * 10)
        if d ~= txtA then txtA, txtTemps = d, F.Temps(t) end
        F.Texte(txtTemps, "ARK_Fest_Chrono", cx, y - S(12), COL.BLANC, M, H, a)
        if C.etapes > 0 then Etapes(cx, y + S(50), C.etapes, C.etape, a)
        elseif C.delai > 0 and C.delai - t < 60 then
            F.Texte("Sortie auto dans " .. math.max(0, math.ceil(C.delai - t)) .. " s", "ARK_Fest_Petit", cx, y + S(46), COL.OR, M, H, a)
        end
    else
        local pret = C.phase == PH.PRET
        F.Texte(C.titre, "ARK_Fest_Sur", cx, y, COL.GLACE, M, H, a)
        F.Texte(pret and "Le chrono part avec toi" or C.consigne, "ARK_Fest_CorpsB", cx, y + S(18), COL.TEXTE, M, H, a)
    end

    -- R maintenu : la touche se remplit. En bas à droite, loin de l'action.
    local tenu = input.IsButtonDown(KEY_R) and not vgui.CursorVisible() and not gui.IsGameUIVisible()
    if tenu then rDepuis = rDepuis or SysTime() else rDepuis = nil end
    local k = rDepuis and math.Clamp((SysTime() - rDepuis) / F.MAINTIEN, 0, 1) or 0
    local h = S(26)
    local by = y + (C.phase == PH.COURSE and S(66) or S(50))
    surface.SetFont("ARK_Fest_Petit")
    local wt = surface.GetTextSize("Maintenir pour abandonner")
    local wk = F.LargeurTouche(C.toucheR, h)
    local x = cx - (wk + S(8) + wt) / 2
    F.Touche(C.toucheR, x, by, h, a * 0.85, k)
    F.Texte("Maintenir pour abandonner", "ARK_Fest_Petit", x + wk + S(8), by + h / 2, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
end

local function Arreter()
    C.phase = PH.RIEN
    hook.Remove("HUDPaint", NOM)
    Verrouiller(false)
end

net.Receive(F.NET.COURSE, function()
    local phase, rang = net.ReadUInt(3), net.ReadUInt(4)
    local avant = C.phase
    C.phase = phase
    local id = F.ORDRE[rang]
    if phase == PH.COURSE then
        C.t0, C.etape, C.etapes = net.ReadDouble(), net.ReadUInt(6), net.ReadUInt(6)
        C.delai, C.partiel = net.ReadUInt(12), net.ReadFloat()
    elseif phase == PH.FINI then
        local temps = net.ReadFloat()
        local place = net.ReadUInt(6)
        C.record = net.ReadBool()
        C.tempsTxt = F.Temps(temps)
        C.verdict = C.record and "Meilleur temps de la soirée" or place == 0 and "Ton record du soir tient toujours"
            or (place == 1 and "Tu gardes la première place") or (place .. "e de la soirée")
    end
    local verrou = net.ReadBool()
    if phase == PH.RIEN or not id then Arreter() return end
    C.titre = string.upper(F.DEF[id].nom)
    C.consigne = id == "parcours" and "Va sur la ligne de départ" or "Avance dans le passage"
    C.toucheR = string.upper(input.LookupBinding("+reload") or "R")
    if avant ~= phase then C.vu = SysTime() end
    if avant == PH.RIEN then
        hook.Add("HUDPaint", NOM, Peindre)
    end
    Verrouiller(verrou)                         -- rien avant d'être entré dans le stand
end)

hook.Add("ARK_Fest_Eteint", NOM, Arreter)

