-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_podium.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LE PODIUM : les places, les temps, les gains. Une bande au bas de l'écran, la course reste visible derrière.

if SERVER then return end

local L = ARK_LUGE
local S, COL = L.S, L.COL
local max, min = math.max, math.min
local GA, DR, CE, HA, BA = TEXT_ALIGN_LEFT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, TEXT_ALIGN_BOTTOM

local function Entree(p, retard) return 1 - (1 - max(0, min(1, (RealTime() - p.ouvert - retard) / 0.55))) ^ 3 end

-- les trois premiers : deuxième à gauche, premier au centre, troisième à droite
local ORDRE = { { 2, -1, 0.35, 118 }, { 1, 0, 0.75, 164 }, { 3, 1, 0.1, 84 } }

local function Dessiner()
    local p = L.Podium
    if not p then
        hook.Remove("HUDPaint", "ARK_Luge_Podium")
        return
    end
    if _G.ARK_ECRAN_VIDE then return end
    local w, h = ScrW(), ScrH()
    local UI = ARK_UI
    local fondu = min(1, max(0, (p.fin - CurTime()) / 0.5))
    local a = 255 * Entree(p, 0) * fondu

    surface.SetDrawColor(8, 12, 20, a)
    surface.SetMaterial(L.DegradeBas)
    surface.DrawTexturedRect(0, h * 0.42, w, h * 0.58)
    surface.DrawTexturedRect(0, h * 0.5, w, h * 0.5)
    surface.SetMaterial(L.DegradeHaut)
    surface.SetDrawColor(8, 12, 20, 190 * a / 255)
    surface.DrawTexturedRect(0, 0, w, S(170))

    local cx, bas = w / 2, h - S(170)
    local lw = S(250)
    for _, o in ipairs(ORDRE) do
        local r = p.l[o[1]]
        if r and r.temps > 0 then
            local k = Entree(p, o[3])
            local x, hh = cx + o[2] * (lw + S(10)), S(o[4]) * k
            local y = bas - hh
            local al = a * k
            if UI then
                UI.Draw(S(8), x - lw / 2, y, lw, hh, L.C(COL.VERRE, 214 * al / 255), UI.NO_BL + UI.NO_BR)
                UI.Draw(0, x - lw / 2 + S(8), y, lw - S(16), S(2), L.C(r.place == 1 and COL.OR or COL.BLANC, (r.place == 1 and 255 or 90) * al / 255))
            end
            L.Ecrire(tostring(r.place), "ARK_Luge_Gros", x, y + S(8), r.place == 1 and COL.OR or COL.TEXTE, CE, HA, al)
            -- au-dessus de la marche : le nom, le temps, le gain
            local col = r.moi and COL.GLACE or COL.BLANC
            local pr, n = L.Couper(r.nom)
            local tw = min(lw, L.Large(pr .. " ", "ARK_Luge_Corps") + L.Large(n, "ARK_Luge_CorpsB"))
            if r.gain > 0 then L.Texte("+" .. L.Ryos(r.gain) .. " ryos", "ARK_Luge_Moyen", x, y - S(10), COL.OR, CE, BA, al) end
            L.Texte(L.Chrono(r.temps), "ARK_Luge_Chiffre", x, y - S(46), COL.TEXTE, CE, BA, al)
            L.Nom(r.nom, "ARK_Luge_Corps", "ARK_Luge_CorpsB", x - tw / 2, y - S(98), col, lw, al)
        end
    end

    -- les suivants, sur une ligne
    local pas = lw + S(10)
    local x, y = cx - lw * 1.5 - S(10), bas + S(22)
    local n = 0
    for i = 4, #p.l do
        local r = p.l[i]
        local col = r.moi and COL.GLACE or COL.PALE
        local px, py = x + (n % 3) * pas, y + math.floor(n / 3) * S(26)
        if n < 12 then
            L.Texte(r.temps > 0 and L.Rang(r.place) or "-", "ARK_Luge_Chiffre", px, py, col, GA, HA, a)
            L.Nom(r.nom, "ARK_Luge_Petit", "ARK_Luge_Petit", px + S(34), py + S(1), col, S(130), a)
            L.Texte(r.temps > 0 and L.Chrono(r.temps) or "pas arrivé", "ARK_Luge_Petit", px + lw, py + S(1), col, DR, HA, a)
        end
        n = n + 1
    end
    L.Texte("Arrivée", "ARK_Luge_Titre", cx, S(40), COL.BLANC, CE, HA, a)
end

L.DegradeBas, L.DegradeHaut = Material("vgui/gradient-d"), Material("vgui/gradient-u")

function L.AllumerPodium(p)
    for _, r in ipairs(p.l) do if r.moi and r.place <= 3 and r.temps > 0 then p.gagne = true end end
    surface.PlaySound(p.gagne and "ark_peche/cuisine_parfait.wav" or "buttons/bell1.wav")
    hook.Add("HUDPaint", "ARK_Luge_Podium", Dessiner)
end

