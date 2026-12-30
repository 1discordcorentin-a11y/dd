-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_bedview.lua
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

-- ============================================================================
--  ARK_MEDICAL — vue patient (client)
--  Allongé sur un lit : caméra ORBITALE libre (la souris tourne autour du lit)
--  + carte "SUIVI PATIENT" (ECG, PV, blessures, acte en cours, facture).
--  Le CORPS, lui, ne pivote jamais : le rendu de tout joueur au lit est
--  verrouillé sur le yaw du lit via SetRenderAngles (NWEntity ArkMed_BedEnt,
--  visible par tous les clients) — geler la vue via CreateMove tuait la
--  caméra ET ne verrouillait le corps que pour le patient lui-même.
--  Relâchement sur preuves LOCALES (lit invalide, movetype rendu, mort) :
--  jamais d'état collant même si le net de sortie se perd.
-- ============================================================================

if SERVER then return end

local active = false
local bedEnt = NULL

local COL_CARD     = Color(8, 18, 27, 235)
local COL_ACCENT   = Color(62, 205, 210)
local COL_AMBER    = Color(238, 178, 62)
local COL_RED      = Color(232, 84, 84)
local COL_GREEN    = Color(96, 214, 130)
local COL_DARKRED  = Color(140, 34, 34)
local COL_TEXT     = Color(226, 238, 240)
local COL_TEXT_DIM = Color(132, 158, 166)
local COL_HP       = Color(226, 62, 78)

local sc_a = Color(0, 0, 0, 0)
local sc_ecg = Color(62, 205, 210, 200)
local function SetCol(sc, base, a)
    sc.r, sc.g, sc.b, sc.a = base.r, base.g, base.b, a or base.a
    return sc
end

local function ScaleH(v)
    return math.max(1, math.Round(v * (ScrH() / 1080)))
end

local VEC_CAM_UP = Vector(0, 0, 0)
local ORBIT_ANG  = Angle(0, 0, 0) -- scratch : zéro allocation par frame

local function StillValid()
    if not active then return false end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return false end
    if not IsValid(bedEnt) then return false end
    -- preuve locale : le serveur nous rend la marche à la libération
    if lp:GetMoveType() ~= MOVETYPE_NONE then return false end
    return true
end

net.Receive("ARK_MED_BedView", function()
    local on = net.ReadBool()
    bedEnt = net.ReadEntity()
    active = on
end)

-- ----------------------------------------------------------------------------
-- Caméra orbitale libre autour du lit (coût ~0 inactif : early-out immédiat)
-- ----------------------------------------------------------------------------

hook.Add("CalcView", "ARK_Med_BedView", function(ply, _, _, fov)
    if not StillValid() then
        active = false
        return
    end
    local t = RealTime()
    local bp = bedEnt:GetPos()
    VEC_CAM_UP.z = 46
    local target = bp + VEC_CAM_UP

    -- la souris pilote l'orbite (pitch clampé : jamais sous le lit)
    local ea = ply:EyeAngles()
    ORBIT_ANG.p = math.Clamp(ea.p, 8, 72)
    ORBIT_ANG.y = ea.y
    local dist = 128 + math.sin(t * 0.4) * 6 -- respiration légère
    local camPos = target - ORBIT_ANG:Forward() * dist

    -- jamais dans un mur : on recule la caméra jusqu'au premier obstacle
    local tr = util.TraceLine({ start = target, endpos = camPos, mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then camPos = tr.HitPos + tr.HitNormal * 6 end

    return { origin = camPos, angles = (target - camPos):Angle(),
        fov = fov * 0.92, drawviewer = true }
end)

-- ----------------------------------------------------------------------------
-- Verrou du corps : TOUT joueur au lit est rendu sur le yaw du lit, chez tous
-- les clients (l'anim full-body suit les eye angles, la souris ferait pivoter
-- le corps allongé). Reset OBLIGATOIRE à la sortie : SetRenderAngles colle.
-- ----------------------------------------------------------------------------

local lockedAng = Angle(0, 0, 0)
-- clés faibles : un joueur qui déconnecte ne reste pas référencé ici
local lockedPlys = setmetatable({}, { __mode = "k" })
local BED_YAW = ARK_MEDICAL.Config.bed.lie_yaw_offset or 45

-- ACTIVE SET (OPTIMISATION.md §2) : PrePlayerDraw tourne PAR JOUEUR RENDU et
-- PAR FRAME. Y lire une NWEntity pour chaque joueur à l'écran, c'est des
-- milliers de lectures réseau par seconde pour un lit occupé une fois par
-- heure. On balaie à 4 Hz, le hook ne consulte plus qu'une table locale et
-- sort immédiatement quand personne n'est alité.
local bedded = {}
local nextScan = 0
local function ScanBeds()
    local n = 0
    for k in pairs(bedded) do bedded[k] = nil end
    for _, pl in ipairs(player.GetAll()) do
        local bed = pl:GetNWEntity("ArkMed_BedEnt")
        if IsValid(bed) then
            bedded[pl] = bed
            n = n + 1
        end
    end
    return n
end

-- Libération du verrou — deux pièges appris à chaud le 14/08 :
--
--  · certains builds refusent SetRenderAngles(nil) (« Angle expected, got
--    nil ») alors que c'est la seule façon documentée de lever l'override →
--    on tente nil une fois, puis on bascule en miroir permanent ;
--  · le miroir ne doit JAMAIS lire GetAngles()/GetRenderAngles() : une fois
--    l'override posé, ils renvoient l'angle FORCÉ — rétroaction, le corps
--    reste figé sur le premier angle capturé (tout le serveur l'a vécu).
--    Source sûre : le vecteur de visée, réseau, jamais affecté par le rendu.
--
--  · et surtout, PAS de « filet » sur GetRenderAngles() ~= nil : sur un
--    joueur cette fonction ne renvoie jamais nil, un tel filet capture tout
--    le monde.
local nilAccepte = true

hook.Add("PrePlayerDraw", "ARK_Med_BedBodyLock", function(ply)
    -- balayage 4 Hz, hors du chemin par-joueur
    local rt = RealTime()
    if rt > nextScan then
        nextScan = rt + 0.25
        ScanBeds()
    end
    -- personne d'alité ET aucun verrou à lever : coût nul
    if not next(bedded) and not next(lockedPlys) then return end

    local bed = bedded[ply]
    if IsValid(bed) then
        lockedAng.y = bed:GetAngles().y + BED_YAW
        ply:SetRenderAngles(lockedAng)
        lockedPlys[ply] = true
    elseif lockedPlys[ply] then
        if nilAccepte then
            if pcall(ply.SetRenderAngles, ply, nil) then
                lockedPlys[ply] = nil
                return
            end
            nilAccepte = false
        end
        -- Miroir : le corps suit la visée (clés faibles, la déco nettoie).
        local a = ply:GetAimVector():Angle()
        ply:SetRenderAngles(Angle(0, a.y, 0))
    end
end)

-- ----------------------------------------------------------------------------
-- Carte "SUIVI PATIENT" (HUDPaint, early-out inactif)
-- ----------------------------------------------------------------------------

local function DrawECG(x, y, w2, clock)
    local prevX, prevY
    surface.SetDrawColor(sc_ecg)
    for i = 0, 40 do
        local fx = i / 40
        local tt = (fx * 2.4 + clock * 1.1) % 1
        local amp = 0
        if tt > 0.42 and tt < 0.5 then
            amp = math.sin((tt - 0.42) / 0.08 * math.pi) * ScaleH(16)
        elseif tt > 0.55 and tt < 0.62 then
            amp = -math.sin((tt - 0.55) / 0.07 * math.pi) * ScaleH(5)
        end
        local px = x + w2 * fx
        local py = y - amp
        if prevX then surface.DrawLine(prevX, prevY, px, py) end
        prevX, prevY = px, py
    end
end

hook.Add("HUDPaint", "ARK_Med_BedView", function()
    if not StillValid() then return end
    local lp = LocalPlayer()
    local clock = RealTime()
    local scrW = ScrW()

    local cw = ScaleH(360)
    local x = scrW - cw - ScaleH(30)
    local y = ScaleH(120)
    local state = ARK_MEDICAL_UI and ARK_MEDICAL_UI.SelfState

    -- hauteur dynamique selon le nombre de blessures
    local nInj = state and state.inj and #state.inj or 0
    local ch = ScaleH(240) + nInj * ScaleH(34)

    draw.RoundedBox(ScaleH(8), x, y, cw, ch, COL_CARD)
    surface.SetDrawColor(SetCol(sc_a, COL_ACCENT, 200))
    surface.DrawRect(x, y, cw, ScaleH(3))

    draw.SimpleText("SUIVI PATIENT", "ARK_MED_Title", x + cw * 0.5, y + ScaleH(14),
        COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    -- ECG
    DrawECG(x + ScaleH(24), y + ScaleH(84), cw - ScaleH(48), clock)

    -- PV
    local hp = lp:GetNWInt("Ark_HP", lp:Health())
    local maxHP = math.max(1, lp:GetNWInt("Ark_MaxHP", 100))
    local frac = math.Clamp(hp / maxHP, 0, 1)
    local bx, by, bw2, bh = x + ScaleH(24), y + ScaleH(104), cw - ScaleH(48), ScaleH(14)
    draw.RoundedBox(ScaleH(4), bx, by, bw2, bh, SetCol(sc_a, COL_DARKRED, 120))
    draw.RoundedBox(ScaleH(4), bx, by, bw2 * frac, bh, COL_HP)
    draw.SimpleText(hp .. " / " .. maxHP, "ARK_MED_Small", x + cw * 0.5, by + bh * 0.5,
        COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- blessures
    local ly = y + ScaleH(136)
    draw.SimpleText("BLESSURES", "ARK_MED_Small", bx, ly, COL_TEXT_DIM)
    ly = ly + ScaleH(24)
    if state and state.inj then
        for _, inj in ipairs(state.inj) do
            local def = ARK_MEDICAL.Injuries[inj.id]
            if def then
                local col = inj.t and COL_GREEN
                    or (def.effects and def.effects.amputated and COL_DARKRED)
                    or (def.severity >= 3 and COL_RED or COL_AMBER)
                local pulse = (not inj.t and def.severity >= 3)
                    and (170 + 85 * math.sin(clock * 6)) or 255
                draw.RoundedBox(ScaleH(3), bx, ly + ScaleH(4), ScaleH(8), ScaleH(8),
                    SetCol(sc_a, col, pulse))
                draw.SimpleText(def.name, "ARK_MED_Small", bx + ScaleH(18), ly,
                    SetCol(sc_a, COL_TEXT, inj.t and 140 or 255))
                draw.SimpleText(inj.t and "soignee" or string.format("%d/%d", inj.p or 0, #def.acts),
                    "ARK_MED_Small", x + cw - ScaleH(24), ly,
                    inj.t and COL_GREEN or COL_TEXT_DIM, TEXT_ALIGN_RIGHT)
                ly = ly + ScaleH(30)
            end
        end
        if nInj == 0 then
            draw.SimpleText("aucune", "ARK_MED_Small", bx + ScaleH(18), ly, COL_TEXT_DIM)
            ly = ly + ScaleH(30)
        end
    end

    -- facture
    if state and state.inv and state.inv.total and state.inv.total > 0 then
        local cur = ARK_MEDICAL.Config.billing.currency_label
        draw.SimpleText("FACTURE  " .. state.inv.total .. " " .. cur ..
            (state.inv.paid and "  (payee)" or ""), "ARK_MED_Info",
            bx, ly + ScaleH(6), state.inv.paid and COL_GREEN or COL_AMBER)
        ly = ly + ScaleH(34)
    end

    -- hint
    local pu = 0.6 + 0.4 * math.sin(clock * 4)
    draw.SimpleText("SAUT pour vous relever", "ARK_MED_Small", x + cw * 0.5,
        y + ch - ScaleH(22), SetCol(sc_a, COL_TEXT_DIM, 255 * pu),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

