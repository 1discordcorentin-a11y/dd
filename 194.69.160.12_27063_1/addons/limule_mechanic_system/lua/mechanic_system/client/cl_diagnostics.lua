-- oink.industries
-- lua source: addons/limule_mechanic_system/lua/mechanic_system/client/cl_diagnostics.lua
-- LBDH : fenêtre de diagnostic (clic droit de la clé), LimuleLib v3.
-- Ce que le serveur sait vraiment du véhicule (message lbdh_mecano.diag, typé) : état général, carburant (pas pour
-- les chars : Gredwitch ne le gère pas, l'ancien « 100 L » était inventé), roues crevées, feu ou fumée,
-- et ce qu'il y a à faire. La liste de composants n'était plus affichée (et en partie fictive) : elle est refaite.
-- LBDH : plus de ligne « Moteur » : elle redisait la barre (fraction de PV) avec d'autres seuils.
-- Fermée à la mort, au changement d'arme, ou au-delà de max(400, Rupture + 150) unités du point le plus proche du
-- véhicule (le serveur fait le diagnostic jusqu'à Rupture, réglable jusqu'à 600).
local M = LimuleMechanic
local UI = Limule.UI
local S = UI.S
local A = M.A

local GENRE_NOM = { "lbdh_mecano.genre.vehicule", "lbdh_mecano.genre.roue", "lbdh_mecano.genre.char", "lbdh_mecano.genre.lvs" }

local function couleurFrac(C, f)
    if f >= 0.7 then return C.Ok end
    if f >= 0.3 then return C.Warn end
    return C.Bad
end

local function nombre(n)
    n = math.Round(tonumber(n) or 0)
    local s = tostring(math.abs(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
    return (n < 0 and "-" or "") .. out
end

-- Lignes d'organes : { icône, nom, texte d'état, gravité 0 ok / 1 warn / 2 bad }.
local function lignes(d)
    local L = {}
    if d.rouesTotal > 0 then
        if d.roues > 0 then
            L[#L + 1] = { "tire", M.T("lbdh_mecano.diag.roues"), Limule.Plural("lbdh_mecano.diag.crevees", d.roues), 2 }
        else
            L[#L + 1] = { "tire", M.T("lbdh_mecano.diag.roues"), M.T("lbdh_mecano.diag.intactes"), 0 }
        end
    end
    if d.genre ~= 4 then
        local feu = { M.T("lbdh_mecano.diag.aucun"), M.T("lbdh_mecano.diag.fumee"), M.T("lbdh_mecano.diag.en_feu") }
        L[#L + 1] = { "fire", M.T("lbdh_mecano.diag.feu"), feu[d.feu + 1] or feu[1], d.feu }
    end
    return L
end

function M.OuvrirDiagnostic(d)
    local K = M.K()
    local ent = d.ent
    local avecCarburant = d.carburant ~= nil and (d.carburantMax or 0) > 0
    local L = lignes(d)
    local conseil = (d.roues > 0 and "lbdh_mecano.diag.conseil_roue")
        or ((d.pv < d.pvMax - 0.5 or d.feu > 0) and "lbdh_mecano.diag.conseil_coque") or "lbdh_mecano.diag.conseil_ok"

    -- un LVS n'a ni roues ni feu suivis : pas de section « ORGANES » vide
    local hauteur = 76 + 24 + 64 + (avecCarburant and 74 or 0) + (#L > 0 and (34 + #L * 46) or 0) + 52
    local f = K.Fenetre({
        titre = M.T("lbdh_mecano.diag.titre"),
        sousTitre = M.T(GENRE_NOM[d.genre] or GENRE_NOM[1]),
        icone = "magnifying-glass",
        largeur = 520, hauteur = hauteur,
    })
    local corps = f:Corps()
    local p = vgui.Create("EditablePanel", corps)
    p:Dock(FILL)

    p.Think = function()
        local lp = LocalPlayer()
        if f.closing then return end
        local wep = IsValid(lp) and lp:GetActiveWeapon()
        if not IsValid(ent) or not IsValid(wep) or wep:GetClass() ~= M.ARME then return f:Fermer() end
        local oeil = lp:EyePos()
        local pt = ent.NearestPoint and ent:NearestPoint(oeil) or ent:GetPos()
        local portee = math.max(400, (tonumber(M.Cfg("Rupture")) or 250) + 150)
        if pt:DistToSqr(oeil) > portee * portee then f:Fermer() end
    end

    p.Paint = function(_, w, h)
        local C = UI.Colors
        local y = 0
        -- État général
        local frac = d.pvMax > 0 and math.Clamp(d.pv / d.pvMax, 0, 1) or 0
        K.Texte(M.T("lbdh_mecano.diag.structure"), 15, 700, 0, y, C.Text3)
        K.Texte(M.T("lbdh_mecano.diag.pv", { a = nombre(d.pv), b = nombre(d.pvMax) }), 19, 600, w, y - S(2), C.Text, TEXT_ALIGN_RIGHT)
        y = y + S(30)
        K.Barre(0, y, w, S(10), frac, couleurFrac(C, frac))
        y = y + S(34)
        -- Carburant
        if avecCarburant then
            local fc = math.Clamp(d.carburant / d.carburantMax, 0, 1)
            K.Texte(M.T("lbdh_mecano.diag.carburant"), 15, 700, 0, y, C.Text3)
            K.Texte(M.T("lbdh_mecano.diag.litres", { a = nombre(d.carburant), b = nombre(d.carburantMax) }), 19, 600, w, y - S(2),
                C.Text, TEXT_ALIGN_RIGHT)
            y = y + S(30)
            K.Barre(0, y, w, S(10), fc, fc < 0.15 and C.Bad or C.Info)
            y = y + S(34)
        end
        -- Organes (roues, feu)
        local lh = S(46)
        if #L > 0 then
            K.Texte(M.T("lbdh_mecano.diag.organes"), 15, 700, 0, y, C.Text3)
            y = y + S(28)
            K.Carte(0, y, w, lh * #L, C.Surface1, C.Line)
        end
        for i, l in ipairs(L) do
            local cy = y + (i - 1) * lh + lh / 2
            if i > 1 then
                surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, C.Line.a or 255)
                surface.DrawRect(S(14), y + (i - 1) * lh, w - S(28), 1)
            end
            local col = (l[4] == 2 and C.Bad) or (l[4] == 1 and C.Warn) or C.Ok
            UI.DrawIcon(l[1], S(30), cy, 20, C.Text2)
            K.TexteMid(l[2], 19, 500, S(52), cy, C.Text)
            local tw = UI.TextW(l[3], K.Font(19, 600))
            K.TexteMid(l[3], 19, 600, w - S(16), cy, col, TEXT_ALIGN_RIGHT)
            UI.Dot(w - S(16) - tw - S(12), cy, S(8), col)
        end
        if #L > 0 then y = y + lh * #L + S(18) end
        -- Ce qu'il y a à faire
        UI.DrawIcon("info", S(8), y + S(10), 16, C.Text3)
        K.Paragraphe(M.T(conseil), 15, 500, S(24), y, w - S(24), C.Text2)
    end
end

A.Net.Receive("diag", function(d)
    if not IsValid(d.ent) then return end
    M.OuvrirDiagnostic(d)
end)

