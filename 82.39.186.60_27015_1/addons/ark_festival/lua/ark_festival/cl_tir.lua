-- oink.industries
-- lua source: addons/ark_festival/lua/ark_festival/cl_tir.lua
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


-- Le tireur : son temps, ses points, et un repère là où la boule va tomber.
--
-- Rien n'est compté ici. Les crochets n'existent que le temps d'une partie, chez celui qui joue.

if not CLIENT then return end

local F = ARK_FESTIVAL
local PH = F.PHASE
local S, COL = F.S, F.COL
local NOM = "ARK_Fest_Tir"

local C = { phase = PH.RIEN, score = 0, fin = 0 }

-- ── Où tombe la boule ───────────────────────────────────────────────────────
--
-- La caméra du jeu est derrière l'épaule : sans repère, on vise à côté. Un seul tracé par image, sur
-- la corde de la trajectoire à la distance des cibles (un cinquième de seconde de vol).

local VOL = 0.2
local tr = { mins = Vector(-3, -3, -3), maxs = Vector(3, 3, 3), mask = MASK_SHOT_HULL, output = {} }
local function Repere(a)
    local N, lp = ARK_NEIGE, LocalPlayer()
    if not N or not N.Depart then return end
    local pos, vel = N.Depart(lp)
    local corde = vel * VOL
    corde.z = corde.z - 0.5 * GetConVarNumber("sv_gravity") * VOL * VOL
    tr.start, tr.endpos, tr.filter = pos, pos + corde * 2, lp
    util.TraceHull(tr)
    local p = tr.output.HitPos:ToScreen()
    if not p.visible then return end
    local touche = IsValid(tr.output.Entity) and tr.output.Entity:GetClass() == "ark_festival_cible"
    local c = touche and COL.OR or COL.BLANC
    local x, y, l, v = math.floor(p.x), math.floor(p.y), S(5), S(6)
    for i = 1, 2 do                                    -- une ombre, puis le trait
        if i == 1 then surface.SetDrawColor(4, 8, 14, 150 * a) else surface.SetDrawColor(c.r, c.g, c.b, 240 * a) end
        local o = i == 1 and 1 or 0
        surface.DrawRect(x - v - l + o, y + o, l, 2)
        surface.DrawRect(x + v + o, y + o, l, 2)
        surface.DrawRect(x + o, y - v - l + o, 2, l)
        surface.DrawRect(x + o, y + v + o, 2, l)
    end
end

-- ── Affichage ───────────────────────────────────────────────────────────────

local txtT, txtA = "", -1

local function Peindre()
    if _G.ARK_CINEMA_ACTIVE or not ARK_UI then return end
    local k = math.Clamp((SysTime() - C.vu) / 0.25, 0, 1)
    local a = 255 * k
    local cx, y = ScrW() / 2, S(72)
    local M, H = TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP

    if C.phase == PH.FINI then
        local cy = ScrH() * 0.36
        F.Voile(cx, cy, S(760), S(300), 210 * k)
        F.Texte("TIR AUX BOULES", "ARK_Fest_Sur", cx, cy - S(62), COL.GLACE, M, H, a)
        F.Texte(C.total, "ARK_Fest_Grand", cx, cy - S(50), COL.BLANC, M, H, a)
        F.Texte(C.verdict, "ARK_Fest_CorpsB", cx, cy + S(46), C.record and COL.OR or COL.TEXTE, M, H, a)
        return
    end

    local lp = LocalPlayer()
    local combat = lp:GetNWBool("InCombatMode", false) or lp:GetNWBool("InKenjutsu", false)
    if not combat then Repere(k) end
    F.Voile(cx, y + S(34), S(560), S(210), 235 * k)
    if C.phase == PH.PRET then
        F.Texte("TIR AUX BOULES", "ARK_Fest_Sur", cx, y, COL.GLACE, M, H, a)
        F.Texte(combat and "Quitte le mode combat pour lancer" or "Le temps part à ta première boule", "ARK_Fest_CorpsB",
            cx, y + S(18), combat and COL.OR or COL.TEXTE, M, H, a)
        return
    end
    local reste = math.max(0, C.fin - CurTime())
    local d = math.ceil(reste * 10)
    if d ~= txtA then txtA, txtT = d, F.Temps(reste) end
    F.Texte(txtT, "ARK_Fest_Chrono", cx, y - S(12), COL.BLANC, M, H, a)
    local f = math.Clamp((SysTime() - (C.gagneA or 0)) / 0.7, 0, 1)
    F.Texte(C.total, "ARK_Fest_CorpsB", cx, y + S(46), f < 1 and COL.OR or COL.TEXTE, M, H, a)
    if f < 1 then
        F.Texte(C.gagne, "ARK_Fest_Chrono", cx, ScrH() * 0.4 - S(26) * f, COL.OR, M, H, 255 * (1 - f * f))
    end
end

local function Arreter()
    C.phase, C.score = PH.RIEN, 0
    hook.Remove("HUDPaint", NOM)
end

net.Receive(F.NET.TIR, function()
    local phase, avant = net.ReadUInt(3), C.phase
    C.phase = phase
    if phase == PH.RIEN or phase == PH.ATTENTE then Arreter() return end
    if phase == PH.COURSE or phase == PH.FINI then
        local score, place
        C.fin, score, place, C.record = net.ReadDouble(), net.ReadUInt(8), net.ReadUInt(6), net.ReadBool()
        if phase == PH.COURSE and score > C.score then
            C.gagne, C.gagneA = "+" .. (score - C.score), SysTime()
            surface.PlaySound(score - C.score > 1 and "buttons/bell1.wav" or "buttons/lightswitch2.wav")
        end
        C.score = score
        C.total = F.Valeur("tir", score)
        C.verdict = C.record and "Meilleur score de la soirée" or place == 63 and "Ce sera pour la prochaine"
            or place == 0 and "Ton record du soir tient toujours" or place == 1 and "Tu gardes la première place" or (place .. "e de la soirée")
    end
    if phase == PH.PRET then C.score, C.total = 0, F.Valeur("tir", 0) end
    if avant ~= phase then C.vu = SysTime() end
    hook.Add("HUDPaint", NOM, Peindre)
end)

hook.Add("ARK_Fest_Eteint", NOM, Arreter)

