-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_ohirume_hud.lua
-- ═══════════════════════════════════════════════════════════════
--  SPHERES GRAVITATIONNELLES — l'interface du porteur (sub_ohirume)
-- ═══════════════════════════════════════════════════════════════
--
-- Au-dessus de la barre de combat, au centre :
--  · le pouvoir courant (E le fait defiler) ;
--  · 4 boules : pleine = disponible, estompee = utilisee. Une boule qui
--    revient fait un petit « pop », une boule utilisee s'eteint ;
--  · le temps avant la prochaine sphere, et une jauge qui se remplit. Rien
--    quand les quatre sont la.
-- Visible tant que les spheres sont ouvertes ou qu'une sphere recharge ;
-- sortie immediate sinon. L'echeance vient du serveur (ARK_NV LOCAL), le reste
-- se calcule sur CurTime() : aucun message par seconde.
--
-- ark_jutsu_subs se charge avant ark_ui : RNDX et les polices par leur nom,
-- couleurs de la charte. Zero allocation dans le dessin.

if not CLIENT then return end

ARK_OHIRUME = ARK_OHIRUME or {}
local O = ARK_OHIRUME
local NV = O.NV
local RNDX = include("rndx.lua")

-- Couleurs de la charte (UI.TEXT, UI.MUTED, UI.DANGER, UI.SURFACE_2), et leurs
-- scratch mutees en place.
local TEXTE, MUET, ROUGE, FOND = { 232, 238, 246 }, { 146, 160, 181 }, { 226, 84, 84 }, { 26, 33, 45 }
local cTexte, cMuet, cPleine, cVide, cFond, cJauge, cOmbre =
    Color(232, 238, 246), Color(146, 160, 181), Color(226, 84, 84), Color(226, 84, 84),
    Color(26, 33, 45), Color(226, 84, 84), Color(0, 0, 0)

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

-- Etat des boules : instant de leur dernier changement.
local pops, extinctions = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }
local dernierCompte = nil

-- Texte du timer, refait seulement quand le dixieme change.
local texteTimer, cleTimer = "", -1
local function TexteTimer(reste)
    local cle = math.ceil(reste * 10)
    if cle ~= cleTimer then
        cleTimer = cle
        texteTimer = string.format("%.1f s", cle / 10)
    end
    return texteTimer
end

local function easeOutBack(t)
    t = math.Clamp(t, 0, 1)
    local c1, c3 = 1.70158, 2.70158
    local u = t - 1
    return 1 + c3 * u * u * u + c1 * u * u
end

--- Vrai si l'interface doit se montrer (ouvert, ou une sphere recharge).
function O.HudVisible(lp, now)
    if not IsValid(lp) then return false end
    if lp:GetNWBool(NV.OUVERT, false) then return true end
    return lp:GetNWFloat(NV.RECHARGE, 0) > now
end

function O.DessinerHud()
    local lp = LocalPlayer()
    local now = CurTime()
    if not O.HudVisible(lp, now) then
        dernierCompte = nil
        return
    end
    local cfg = O.Config and O.Config()
    if not cfg then return end
    local max = math.Clamp(math.floor(cfg.spheres_max or 4), 1, 4)
    local compte = math.Clamp(lp:GetNWInt(NV.SPHERES, 0), 0, max)

    -- Pop d'une boule qui revient, extinction d'une boule utilisee.
    if dernierCompte then
        if compte > dernierCompte then
            for i = dernierCompte + 1, compte do pops[i] = now end
        elseif compte < dernierCompte then
            for i = compte + 1, dernierCompte do extinctions[i] = now end
        end
    end
    dernierCompte = compte

    local w, h = ScrW(), ScrH()
    local cx = w / 2

    -- Le pouvoir courant.
    local pos = O.POSITIONS[lp:GetNWInt(NV.POS, 1)] or O.POSITIONS[1]
    local libelle = O.LIBELLES[pos] or ""
    cOmbre.a = 200
    draw.SimpleText(libelle, "ArkUI_Small", cx + 1, h - S(cfg.hud_y_libelle) + 1, cOmbre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(libelle, "ArkUI_Small", cx, h - S(cfg.hud_y_libelle), cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Les quatre boules.
    local r = S(cfg.hud_boule) / 2
    local ecart = S(cfg.hud_ecart)
    local largeur = max * r * 2 + (max - 1) * ecart
    local y = h - S(cfg.hud_y_boules)
    for i = 1, max do
        local x = cx - largeur / 2 + r + (i - 1) * (r * 2 + ecart)
        local pleine = i <= compte
        -- Fond de la boule (toujours la).
        cFond.r, cFond.g, cFond.b, cFond.a = FOND[1], FOND[2], FOND[3], 220
        RNDX.DrawCircle(x, y, r * 2, cFond)
        if pleine then
            local k = (now - pops[i]) / (cfg.hud_pop or 0.25)
            local s = k < 1 and easeOutBack(k) or 1
            cPleine.r, cPleine.g, cPleine.b, cPleine.a = ROUGE[1], ROUGE[2], ROUGE[3], 255
            RNDX.DrawCircle(x, y, r * 2 * 0.8 * s, cPleine)
        else
            -- Utilisee : s'eteint, puis reste estompee.
            local k = math.Clamp((now - extinctions[i]) / (cfg.hud_pop or 0.25), 0, 1)
            cVide.r, cVide.g, cVide.b, cVide.a = ROUGE[1], ROUGE[2], ROUGE[3], 255 - 205 * k
            RNDX.DrawCircle(x, y, r * 2 * 0.8, cVide)
        end
    end

    -- Le temps avant la prochaine sphere, et sa jauge.
    local echeance = lp:GetNWFloat(NV.RECHARGE, 0)
    if compte < max and echeance > now then
        local reste = echeance - now
        local duree = math.max(0.01, tonumber(cfg.sphere_recharge) or 1)
        local k = math.Clamp(1 - reste / duree, 0, 1)
        local jl, jh = S(cfg.hud_jauge_l), math.max(2, S(cfg.hud_jauge_h))
        local jy = h - S(cfg.hud_y_timer)
        cFond.r, cFond.g, cFond.b, cFond.a = FOND[1], FOND[2], FOND[3], 220
        RNDX.Draw(jh / 2, cx - jl / 2, jy, jl, jh, cFond)
        cJauge.r, cJauge.g, cJauge.b, cJauge.a = ROUGE[1], ROUGE[2], ROUGE[3], 230
        if k > 0 then RNDX.Draw(jh / 2, cx - jl / 2, jy, jl * k, jh, cJauge) end
        cMuet.r, cMuet.g, cMuet.b, cMuet.a = MUET[1], MUET[2], MUET[3], 255
        draw.SimpleText(TexteTimer(reste), "ArkUI_Small", cx, jy + jh + S(4), cMuet, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    cTexte.r, cTexte.g, cTexte.b = TEXTE[1], TEXTE[2], TEXTE[3]
end

hook.Add("HUDPaint", "ARK_Ohirume_HUD", O.DessinerHud)

