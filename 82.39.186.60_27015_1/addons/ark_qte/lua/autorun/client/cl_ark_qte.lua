-- oink.industries
-- lua source: addons/ark_qte/lua/autorun/client/cl_ark_qte.lua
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
--  ARK_QTE — moteur de QTE générique (client)
--  Lib autonome : aucune dépendance ark_core, fonctionne en singleplayer.
--  API :
--    ARK_QTE.Start(cfg)  -> panel   (cfg : voir DEFAULTS plus bas)
--    ARK_QTE.IsActive()  -> bool
--    ARK_QTE.Abort()
--  Types de manche : "ring" (précision souris), "bar" (timing ESPACE),
--                    "sequence" (flèches), "mash" (martèlement ESPACE)
--  Résultat (onFinish) : { success, aborted, grade, score, precision,
--                          perfects, goods, misses, rounds, duration }
-- ============================================================================

if SERVER then return end

ARK_QTE = ARK_QTE or {}
ARK_QTE.Version = 1

-- ----------------------------------------------------------------------------
-- Fonts (recréées au changement de résolution)
-- ----------------------------------------------------------------------------

local function ScaleH(v)
    return math.max(1, math.Round(v * (ScrH() / 1080)))
end

local function CreateFonts()
    local defs = {
        { "ARK_QTE_Title",  "Chinese Rocks Rg",  46 },
        { "ARK_QTE_Sub",    "Chinese Rocks Rg",  26 },
        { "ARK_QTE_Banner", "Chinese Rocks Rg",  62 },
        { "ARK_QTE_Huge",   "Chinese Rocks Rg", 120 },
        { "ARK_QTE_Float",  "Chinese Rocks Rg",  40 },
        { "ARK_QTE_Info",   "Rajdhani SemiBold", 24 },
        { "ARK_QTE_Small",  "Rajdhani SemiBold", 18 },
        { "ARK_QTE_Num",    "Chakra Petch",      24 },
        { "ARK_QTE_NumBig", "Chakra Petch",      42 },
        { "ARK_QTE_Key",    "Chakra Petch",      30 },
    }
    for _, d in ipairs(defs) do
        surface.CreateFont(d[1], {
            font      = d[2],
            size      = ScaleH(d[3]),
            weight    = 600,
            antialias = true,
            extended  = true,
        })
    end
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_QTE_Fonts", CreateFonts)

-- ----------------------------------------------------------------------------
-- Palette / matériaux (hoistés, cf. OPTIMISATION.md §2)
-- ----------------------------------------------------------------------------

local COL_BG        = Color(6, 13, 20, 236)
local COL_ACCENT    = Color(62, 205, 210)
local COL_ACCENT_D  = Color(30, 96, 102)
local COL_AMBER     = Color(238, 178, 62)
local COL_RED       = Color(232, 84, 84)
local COL_GREEN     = Color(96, 214, 130)
local COL_GOLD      = Color(255, 208, 88)
local COL_TEXT      = Color(226, 238, 240)
local COL_TEXT_DIM  = Color(132, 158, 166)
local COL_WHITE     = Color(255, 255, 255)
local COL_BLACK     = Color(0, 0, 0)

local GRADE_COLS = { S = COL_GOLD, A = COL_ACCENT, B = COL_GREEN, C = COL_AMBER, D = COL_RED }

local MAT_BLUR   = Material("pp/blurscreen")
-- sprite HL2 de base (garanti sans TF2/CSS montés)
local MAT_GLOW   = Material("sprites/light_glow02_add")
local MAT_GRAD_U = Material("gui/gradient_up")
local MAT_GRAD_D = Material("gui/gradient_down")

-- scratchs de couleur (zéro alloc par frame). Certaines sont dédiées à un effet
-- (sc_grid, sc_scan, sc_ecg…) ; sc_misc / sc_band / sc_ring / sc_glow / sc_text /
-- sc_pip sont PARTAGÉES entre plusieurs sites. Invariant : toujours consommer
-- immédiatement (SetDrawColor / SimpleText copient la couleur à l'appel) — jamais
-- conserver une référence au-delà du draw, ni re-muter entre SetCol et le draw.
local sc_grid    = Color(70, 160, 170, 14)
local sc_glow    = Color(0, 0, 0, 0)
local sc_ring    = Color(0, 0, 0, 0)
local sc_dot     = Color(0, 0, 0, 0)
local sc_text    = Color(0, 0, 0, 0)
local sc_shadow  = Color(0, 0, 0, 180)
local sc_band    = Color(0, 0, 0, 0)
local sc_flash   = Color(255, 255, 255, 0)
local sc_vred    = Color(180, 30, 30, 0)
local sc_part    = Color(0, 0, 0, 0)
local sc_scan    = Color(120, 220, 225, 7)
local sc_chroma1 = Color(255, 60, 60, 70)
local sc_chroma2 = Color(60, 230, 235, 70)
local sc_timer   = Color(0, 0, 0, 0)
local sc_pip     = Color(0, 0, 0, 0)
local sc_ecg     = Color(62, 205, 210, 70)
local sc_misc    = Color(0, 0, 0, 0)

local function SetCol(sc, base, a)
    sc.r, sc.g, sc.b, sc.a = base.r, base.g, base.b, a or base.a
    return sc
end

-- ----------------------------------------------------------------------------
-- Easing pur Lua (aucune dépendance)
-- ----------------------------------------------------------------------------

local function easeOutCubic(t) local u = 1 - t return 1 - u * u * u end
local function easeOutQuint(t) local u = 1 - t return 1 - u * u * u * u * u end
local function easeInCubic(t) return t * t * t end
local function easeOutBack(t)
    local c1, c3 = 1.70158, 2.70158
    local u = t - 1
    return 1 + c3 * u * u * u + c1 * u * u
end
local function pingpong(t)
    t = t % 2
    return t < 1 and t or (2 - t)
end

-- ----------------------------------------------------------------------------
-- Primitives de dessin (pools de polygones réutilisés, zéro alloc par frame)
-- ----------------------------------------------------------------------------

local CIRCLE_SEGS = 48
local UNIT = {}
for i = 1, CIRCLE_SEGS do
    local a = (i / CIRCLE_SEGS) * math.pi * 2
    UNIT[i] = { math.cos(a), math.sin(a) }
end

local WPOOL = {}
local function GetPoly(n)
    local t = WPOOL[n]
    if not t then
        t = {}
        for i = 1, n do t[i] = { x = 0, y = 0 } end
        WPOOL[n] = t
    end
    return t
end

local function DrawFilledCircle(cx, cy, r, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    local poly = GetPoly(CIRCLE_SEGS)
    for i = 1, CIRCLE_SEGS do
        poly[i].x = cx + UNIT[i][1] * r
        poly[i].y = cy + UNIT[i][2] * r
    end
    surface.DrawPoly(poly)
end

local function StencilInnerCircle(cx, cy, r)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    DrawFilledCircle(cx, cy, r, COL_WHITE)
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
end

local function DrawRing(cx, cy, r, thickness, col)
    StencilInnerCircle(cx, cy, math.max(0, r - thickness))
    DrawFilledCircle(cx, cy, r, col)
    render.SetStencilEnable(false)
end

-- Arc d'anneau (jauge circulaire) : secteur clippé par le stencil de l'anneau
local function DrawRingArc(cx, cy, r, thickness, a0, a1, col)
    if a1 <= a0 then return end
    StencilInnerCircle(cx, cy, math.max(0, r - thickness))
    local span = a1 - a0
    local segs = math.Clamp(math.ceil((span / (math.pi * 2)) * CIRCLE_SEGS), 2, CIRCLE_SEGS)
    local poly = GetPoly(segs + 2)
    poly[1].x, poly[1].y = cx, cy
    local rr = r + 2
    for i = 0, segs do
        local a = a0 + span * (i / segs)
        local pt = poly[i + 2]
        pt.x = cx + math.cos(a) * rr
        pt.y = cy + math.sin(a) * rr
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(poly)
    render.SetStencilEnable(false)
end

-- Parallélogramme penché (bannières, style maquette)
local function DrawSkewRect(x, y, w, h, skew, col)
    local poly = GetPoly(4)
    poly[1].x, poly[1].y = x + skew, y
    poly[2].x, poly[2].y = x + w + skew, y
    poly[3].x, poly[3].y = x + w - skew, y + h
    poly[4].x, poly[4].y = x - skew, y + h
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(poly)
end

local function DrawGlow(cx, cy, size, col)
    surface.SetMaterial(MAT_GLOW)
    surface.SetDrawColor(col)
    surface.DrawTexturedRect(cx - size, cy - size, size * 2, size * 2)
end

local function DrawTextS(text, font, x, y, col, ax, ay)
    sc_shadow.a = math.min(180, (col.a or 255) * 0.75)
    draw.SimpleText(text, font, x + 2, y + 2, sc_shadow, ax, ay)
    draw.SimpleText(text, font, x, y, col, ax, ay)
end

local function PlaySnd(path, pitch, vol)
    local lp = LocalPlayer()
    if IsValid(lp) then
        lp:EmitSound(path, 60, pitch or 100, vol or 0.55, CHAN_STATIC)
    end
end

-- ----------------------------------------------------------------------------
-- Sons (stock GMod = garantis partout ; surchargeables via cfg.sounds)
-- ----------------------------------------------------------------------------

local SOUNDS = {
    spawn   = { "buttons/blip1.wav",             150, 0.40 },
    tick    = { "buttons/blip1.wav",             110, 0.35 },
    tickend = { "buttons/blip2.wav",             120, 0.45 },
    perfect = { "buttons/combine_button7.wav",   165, 0.70 },
    good    = { "buttons/combine_button7.wav",   120, 0.60 },
    miss    = { "buttons/button10.wav",           90, 0.65 },
    key     = { "buttons/lightswitch2.wav",      140, 0.50 },
    keybad  = { "common/wpn_denyselect.wav",      95, 0.55 },
    mash    = { "buttons/lightswitch2.wav",      100, 0.35 },
    banner  = { "buttons/button9.wav",           130, 0.35 },
    stamp   = { "buttons/button17.wav",          120, 0.70 },
    win     = { "garrysmod/content_downloaded.wav", 110, 0.70 },
    lose    = { "buttons/button10.wav",           70, 0.70 },
}

-- ----------------------------------------------------------------------------
-- Paramètres par type / difficulté (1 = facile, 2 = normal, 3 = dur)
-- ----------------------------------------------------------------------------

-- ring.ringDur / ring.goodPx et les durées d'étapes de p:Think (intro 0,7 s,
-- annonce 0,55 s, pause 0,6 s) sont reprises par sv_ark_qte.lua, qui refuse un
-- résultat arrivé plus vite qu'un QTE réellement joué : les raccourcir ici
-- impose de les raccourcir là-bas, sinon les joueurs rapides seraient refusés.
local TUNING = {
    ring = {
        ringDur    = { 1.7, 1.25, 0.95 },   -- durée de rétraction de l'anneau
        grace      = 0.16,                  -- fenêtre après contact avant "trop tard"
        perfectPx  = { 10, 8, 6 },          -- |r - cible| en px 1080p
        goodPx     = { 30, 24, 18 },
        limit      = { 4.5, 4.0, 3.5 },
    },
    bar = {
        speed      = { 0.55, 0.78, 1.0 },   -- allers-retours par seconde
        zoneW      = { 0.22, 0.16, 0.11 },  -- largeur zone verte (fraction de barre)
        limit      = { 6, 5, 4.5 },
    },
    sequence = {
        len        = { 4, 5, 6 },
        limit      = { 5.5, 5.0, 4.5 },
        maxErrors  = 1,
    },
    mash = {
        inc        = { 0.115, 0.09, 0.075 }, -- gain de jauge par pression
        decay      = { 0.14, 0.20, 0.27 },   -- perte de jauge par seconde
        limit      = { 7, 6.5, 6 },
    },
    chase = {
        radius     = { 52, 44, 36 },         -- rayon de capture autour de la cible (px 1080p)
        needTime   = { 2.0, 2.4, 2.8 },      -- temps cumulé à rester dessus
        decay      = 0.35,                   -- perte de progression hors de la cible (fraction/s)
        speed      = { 0.55, 0.75, 0.95 },   -- vitesse de déplacement de la cible
        limit      = { 9, 8.5, 8 },
    },
    rhythm = {
        beats      = { 4, 5, 6 },            -- pulsations à jouer
        period     = { 0.9, 0.75, 0.62 },    -- intervalle entre pulsations (s)
        perfectFrac = 0.09,                  -- fenêtre parfaite (fraction de période)
        goodFrac   = 0.20,
    },
    hold = {
        fillTime   = { 1.5, 1.3, 1.1 },      -- temps de remplissage ESPACE maintenu
        zoneStart  = { 0.60, 0.65, 0.70 },   -- début de la zone verte (fraction)
        zoneW      = { 0.24, 0.19, 0.15 },   -- largeur de la zone verte
        limit      = { 6, 5.5, 5 },
    },
    memory = {
        len        = { 4, 5, 6 },
        showPer    = 0.55,                   -- durée d'affichage par flèche
        limit      = { 9, 9.5, 10 },
        maxErrors  = 1,
    },
    targets = {
        count      = { 4, 5, 6 },            -- cibles à cliquer dans l'ordre
        limit      = { 6, 5.5, 5 },
        maxErrors  = 1,
    },
}

local TYPE_LABELS = {
    ring     = "PRECISION",
    bar      = "TIMING",
    sequence = "SEQUENCE",
    mash     = "INTENSITE",
    chase    = "POURSUITE",
    rhythm   = "RYTHME",
    hold     = "DOSAGE",
    memory   = "MEMOIRE",
    targets  = "ENCHAINEMENT",
}

local TYPE_HINTS = {
    ring     = "Cliquez sur le marqueur quand l'anneau ambre le rejoint",
    bar      = "Cliquez (ou ESPACE) quand le curseur traverse la zone",
    sequence = "Reproduisez la séquence avec les flèches directionnelles",
    mash     = "Martelez le CLIC (ou ESPACE) pour remplir la jauge",
    chase    = "Gardez le curseur sur la cible mobile pour remplir la jauge",
    rhythm   = "Cliquez (ou ESPACE) en rythme, quand l'anneau touche le marqueur",
    hold     = "MAINTENEZ le clic puis relachez dans la zone verte",
    memory   = "Memorisez la sequence, puis reproduisez-la de tete",
    targets  = "Cliquez les cibles dans l'ordre, le plus vite possible",
}

-- pool par défaut 100% SOURIS : le clavier (flèches/espace) n'est pas fiable
-- quand plusieurs popups coexistent — sequence/memory restent disponibles
-- explicitement mais ne sont plus tirés par "mixed"
local ALL_TYPES = { "ring", "bar", "mash", "chase", "rhythm", "hold", "targets" }

local ARROW_KEYS = { KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT }
local ARROW_DIRS = { [KEY_UP] = 0, [KEY_RIGHT] = 1, [KEY_DOWN] = 2, [KEY_LEFT] = 3 }

-- Clavier lu en BRUT (input.IsKeyDown + détection de front) : le focus VGUI
-- n'est pas fiable quand plusieurs popups coexistent (dossier médical ouvert
-- derrière le QTE, DermaMenu qui rend le focus…) — le jeu ne doit jamais
-- dépendre de qui a le focus.
local function KeyEdge(p, key)
    local down = input.IsKeyDown(key)
    local was = p.KeyWas[key]
    p.KeyWas[key] = down
    return down and not was
end

-- trajectoire de la cible du mode "chase" (lissajous borné au terrain)
local function ChaseTargetPos(p, r, act)
    local cx = (p.FieldX0 + p.FieldX1) * 0.5
    local cy = (p.FieldY0 + p.FieldY1) * 0.5
    local ax = (p.FieldX1 - p.FieldX0) * 0.32
    local ay = (p.FieldY1 - p.FieldY0) * 0.30
    local t = act * r.speed
    return cx + math.sin(t * 1.3 + r.seedA) * ax * math.sin(t * 0.4 + r.seedB),
           cy + math.sin(t * 1.7 + r.seedB) * ay * math.cos(t * 0.6 + r.seedA)
end

-- ----------------------------------------------------------------------------
-- Pools d'effets (particules 2D, textes flottants, ondes) — préalloués
-- ----------------------------------------------------------------------------

local MAX_PARTS, MAX_FLOATS, MAX_RIPPLES = 96, 12, 12

local function NewPools()
    local parts, floats, ripples = {}, {}, {}
    for i = 1, MAX_PARTS do
        parts[i] = { active = false, x = 0, y = 0, vx = 0, vy = 0, life = 0, tlife = 1,
                     size = 4, r = 255, g = 255, b = 255, drag = 2, grav = 0 }
    end
    for i = 1, MAX_FLOATS do
        floats[i] = { active = false, text = "", x = 0, y = 0, t0 = 0, dur = 1, col = COL_WHITE, font = "ARK_QTE_Float" }
    end
    for i = 1, MAX_RIPPLES do
        ripples[i] = { active = false, x = 0, y = 0, t0 = 0, dur = 0.5, r0 = 10, r1 = 80, thick = 3, col = COL_WHITE }
    end
    return parts, floats, ripples
end

-- ============================================================================
-- Panel principal
-- ============================================================================

local DEFAULTS = {
    title      = "SYSTEME QTE",
    subtitle   = "",
    rounds     = 5,
    types      = "mixed",           -- "mixed" | "ring" | {"ring","bar",...}
    difficulty = 2,
    passRatio  = 0.5,
    decorECG   = true,
}

-- LES QTE QUI NE PASSENT PAS PAR CE MOTEUR.
--
-- Une vingtaine d'effets d'ecran (ARK_FX, boue Deiton, encre Inkuton, flashs,
-- voiles...) s'effacent tant que IsActive() repond vrai. Or le combat mental
-- de la Transposition Yamanaka dessine sa propre sequence dans le HUD, sans
-- ouvrir ce panneau : IsActive() repondait faux, et la boue d'un Deiton
-- recouvrait la sequence que le possede devait lire. Un QTE dessine ailleurs
-- se declare donc ici, par une fonction qui dit s'il est a l'ecran, et compte
-- alors comme un QTE ouvert pour tous ceux qui posent la question.
--
-- Table creee au besoin des deux cotes : un addon charge avant ark_qte peut
-- deja s'y inscrire, et `ARK_QTE = ARK_QTE or {}` la conserve.
ARK_QTE.Externes = ARK_QTE.Externes or {}

function ARK_QTE.IsActive()
    if IsValid(ARK_QTE.Panel) then return true end
    for _, aLEcran in pairs(ARK_QTE.Externes) do
        if aLEcran() then return true end
    end
    return false
end

function ARK_QTE.Abort()
    if IsValid(ARK_QTE.Panel) then
        ARK_QTE.Panel:CloseOut(true)
    end
end

-- ESC n'atteint JAMAIS OnKeyCodePressed : le moteur Source consomme la touche pour
-- ouvrir le GameUI avant le routage clavier VGUI. On intercepte donc l'ouverture du
-- menu pause : QTE actif -> abandon (ou fermeture normale sur l'écran de résultats)
-- et on empêche le menu de s'ouvrir par-dessus.
local function EchapQTE()
    local p = ARK_QTE.Panel
    if not IsValid(p) then
        -- deja quitte par la touche lue en direct : on avale cet ECHAP-ci,
        -- sinon le menu du serveur s'ouvrirait derriere
        if RealTime() - (ARK_QTE.EchapT or -9) < 0.4 then return true end
        return
    end
    p:CloseOut(p.Stage ~= "results")
    ARK_QTE.EchapT = RealTime()
    return true
end

-- Deux portes : le hook moteur, et la demande du menu echap maison — celui-ci
-- est enregistre avant nous et renvoie false sur tous ses chemins, donc sans
-- elle la chaine s'arretait chez lui et ECHAP n'ouvrait que son menu.
hook.Add("ARK_EscapeCapture", "ARK_QTE_EscAbort", EchapQTE)
hook.Add("OnPauseMenuShow", "ARK_QTE_EscAbort", function()
    if EchapQTE() then return false end
end)

function ARK_QTE.Start(cfg)
    cfg = cfg or {}
    for k, v in pairs(DEFAULTS) do
        if cfg[k] == nil then cfg[k] = v end
    end
    cfg.difficulty = math.Clamp(math.Round(cfg.difficulty), 1, 3)
    cfg.rounds = math.Clamp(math.Round(cfg.rounds), 1, 20)

    if IsValid(ARK_QTE.Panel) then
        ARK_QTE.Panel:CloseOut(true)
    end

    local scrW, scrH = ScrW(), ScrH()
    local p = vgui.Create("EditablePanel")
    ARK_QTE.Panel = p
    p:SetSize(scrW, scrH)
    p:SetPos(0, 0)
    p:MakePopup()
    p:SetKeyboardInputEnabled(true)
    p:SetMouseInputEnabled(true)
    p:RequestFocus()
    p:SetCursor("blank")
    if gui.IsGameUIVisible() then gui.HideGameUI() end

    p.Cfg = cfg
    p.Clock = 0
    p.LastReal = RealTime()
    p.HitstopEnd = 0
    p.Shake = 0
    p.Flash = 0
    p.RedFlash = 0
    p.Score = 0
    p.ScoreShown = 0
    p.Combo = 0
    p.ComboPop = 0
    p.Perfects, p.Goods, p.Misses = 0, 0, 0
    p.RoundResults = {}
    p.Finished = false
    p.StartedAt = RealTime()
    p.LastTickSecond = -1
    -- ECHAP deja tenu a l'ouverture ne ferme rien : il faut un nouvel appui
    p.KeyWas = { [KEY_ESCAPE] = input.IsKeyDown(KEY_ESCAPE) }
    p.Parts, p.Floats, p.Ripples = NewPools()
    p.FooterLabel = string.format("MANCHE 1 / %d", cfg.rounds)
    p.PrecisionLabel = string.format("PRECISION  0 / %d", cfg.rounds)
    p.ComboLabel = ""

    -- zone de jeu (entre header et footer)
    p.FieldX0 = scrW * 0.08
    p.FieldX1 = scrW * 0.92
    p.FieldY0 = ScaleH(170)
    p.FieldY1 = scrH - ScaleH(160)

    -- sons fusionnés
    p.Sounds = {}
    for k, v in pairs(SOUNDS) do
        p.Sounds[k] = (cfg.sounds and cfg.sounds[k]) or v
    end

    -- ------------------------------------------------------------------
    -- Construction des manches
    -- ------------------------------------------------------------------
    local typeList
    if istable(cfg.types) then
        typeList = cfg.types
    elseif cfg.types == "mixed" then
        typeList = ALL_TYPES
    else
        typeList = { cfg.types }
    end

    local d = cfg.difficulty
    p.Rounds = {}
    for i = 1, cfg.rounds do
        local ty = typeList[((i - 1) % #typeList) + 1]
        if cfg.types == "mixed" then
            ty = typeList[math.random(#typeList)]
        end
        if not TUNING[ty] then ty = "ring" end
        local tun = TUNING[ty]
        -- rhythm n'a pas de limit dans le tuning (calculée depuis beats*period
        -- plus bas) : ne jamais indexer tun.limit sans garde
        local r = { type = ty, limit = cfg.timeLimit or (tun.limit and tun.limit[d]) or 6 }
        if ty == "ring" then
            r.ringDur   = tun.ringDur[d]
            -- la vraie deadline d'une manche ring = contact + grâce (sinon le HUD
            -- afficherait du temps restant après le TROP TARD)
            r.limit     = math.min(r.limit, tun.ringDur[d] + tun.grace)
            r.perfectPx = ScaleH(tun.perfectPx[d])
            r.goodPx    = ScaleH(tun.goodPx[d])
            r.x = math.Rand(p.FieldX0 + ScaleH(120), p.FieldX1 - ScaleH(120))
            r.y = math.Rand(p.FieldY0 + ScaleH(120), p.FieldY1 - ScaleH(120))
        elseif ty == "bar" then
            r.speed = tun.speed[d]
            r.zoneW = tun.zoneW[d]
            r.zoneX = math.Rand(0.12, 0.88 - tun.zoneW[d])
        elseif ty == "sequence" then
            r.seq = {}
            for k = 1, tun.len[d] do
                r.seq[k] = ARROW_KEYS[math.random(4)]
            end
        elseif ty == "mash" then
            r.inc, r.decay = tun.inc[d], tun.decay[d]
        elseif ty == "chase" then
            r.radius   = ScaleH(tun.radius[d])
            r.needTime = tun.needTime[d]
            r.decay    = tun.decay
            r.speed    = tun.speed[d]
            r.seedA    = math.Rand(0, math.pi * 2)
            r.seedB    = math.Rand(0, math.pi * 2)
        elseif ty == "rhythm" then
            r.beats  = tun.beats[d]
            r.period = tun.period[d]
            r.limit  = cfg.timeLimit or ((r.beats + 1.5) * r.period + 1)
        elseif ty == "hold" then
            r.fillTime  = tun.fillTime[d]
            r.zoneStart = tun.zoneStart[d]
            r.zoneW     = tun.zoneW[d]
        elseif ty == "memory" then
            r.seq = {}
            for k = 1, tun.len[d] do
                r.seq[k] = ARROW_KEYS[math.random(4)]
            end
            r.showPer = tun.showPer
        elseif ty == "targets" then
            -- cibles écartées les unes des autres, dans la zone de jeu
            r.pts = {}
            local minDist = ScaleH(150)
            for k = 1, tun.count[d] do
                local x, y
                for _ = 1, 40 do
                    x = math.Rand(p.FieldX0 + ScaleH(80), p.FieldX1 - ScaleH(80))
                    y = math.Rand(p.FieldY0 + ScaleH(80), p.FieldY1 - ScaleH(80))
                    local okDist = true
                    for _, q in ipairs(r.pts) do
                        if math.Distance(x, y, q.x, q.y) < minDist then
                            okDist = false
                            break
                        end
                    end
                    if okDist then break end
                end
                r.pts[k] = { x = x, y = y }
            end
        end
        p.Rounds[i] = r
    end

    -- espacer les marqueurs ring consécutifs trop proches
    local prev
    for _, r in ipairs(p.Rounds) do
        if r.type == "ring" then
            if prev and math.Distance(prev.x, prev.y, r.x, r.y) < ScaleH(220) then
                r.x = math.Clamp(r.x + ScaleH(260) * (r.x > (p.FieldX0 + p.FieldX1) * 0.5 and -1 or 1),
                    p.FieldX0 + ScaleH(120), p.FieldX1 - ScaleH(120))
            end
            prev = r
        end
    end

    p.RoundIdx = 0
    p.Stage = "intro"
    p.StageStart = 0

    -- ------------------------------------------------------------------
    -- Helpers d'état
    -- ------------------------------------------------------------------

    function p:Snd(key)
        local s = self.Sounds[key]
        if s then PlaySnd(s[1], s[2], s[3]) end
    end

    function p:SetStage(s)
        self.Stage = s
        self.StageStart = self.Clock
    end

    function p:SpawnParticles(x, y, n, col, speed)
        local spawned = 0
        for i = 1, MAX_PARTS do
            local pt = self.Parts[i]
            if not pt.active then
                pt.active = true
                pt.x, pt.y = x, y
                local a = math.Rand(0, math.pi * 2)
                local v = math.Rand(0.3, 1) * (speed or ScaleH(420))
                pt.vx, pt.vy = math.cos(a) * v, math.sin(a) * v
                pt.tlife = math.Rand(0.35, 0.7)
                pt.life = pt.tlife
                pt.size = math.Rand(2, 5) * (ScrH() / 1080)
                pt.r, pt.g, pt.b = col.r, col.g, col.b
                pt.drag = 3.2
                pt.grav = ScaleH(260)
                spawned = spawned + 1
                if spawned >= n then break end
            end
        end
    end

    function p:SpawnFloat(text, x, y, col, font)
        for i = 1, MAX_FLOATS do
            local f = self.Floats[i]
            if not f.active then
                f.active = true
                f.text, f.x, f.y = text, x, y
                f.t0, f.dur = self.Clock, 0.9
                f.col = col
                f.font = font or "ARK_QTE_Float"
                return
            end
        end
    end

    function p:SpawnRipple(x, y, r0, r1, dur, col, thick)
        for i = 1, MAX_RIPPLES do
            local rp = self.Ripples[i]
            if not rp.active then
                rp.active = true
                rp.x, rp.y = x, y
                rp.t0, rp.dur = self.Clock, dur
                rp.r0, rp.r1 = r0, r1
                rp.thick = thick or ScaleH(3)
                rp.col = col
                return
            end
        end
    end

    -- ------------------------------------------------------------------
    -- Déroulé des manches
    -- ------------------------------------------------------------------

    function p:StartRound(i)
        self.RoundIdx = i
        local r = self.Rounds[i]
        self.RState = { desc = r }
        if r.type == "bar" then
            self.RState.t0 = 0
        elseif r.type == "sequence" then
            self.RState.pos = 1
            self.RState.errors = 0
            self.RState.popClock = -10
            self.RState.countTxt = string.format("0 / %d", #r.seq)
        elseif r.type == "mash" then
            self.RState.gauge = 0
            self.RState.pressPop = -10
        elseif r.type == "chase" then
            self.RState.progress = 0
            self.RState.inside = false
        elseif r.type == "rhythm" then
            self.RState.beatDone = {}   -- [k] = "perfect"|"good"|"miss"
            self.RState.hitCount = 0
        elseif r.type == "hold" then
            self.RState.gauge = 0
            self.RState.holding = false
            self.RState.released = false
        elseif r.type == "memory" then
            self.RState.pos = 1
            self.RState.errors = 0
            self.RState.popClock = -10
            self.RState.phase = "show"
            self.RState.countTxt = string.format("0 / %d", #r.seq)
        elseif r.type == "targets" then
            self.RState.tIdx = 1
            self.RState.errors = 0
            self.RState.popClock = -10
        end
        -- labels memoïsés (jamais de string.format dans Paint)
        self.BannerLabel = string.format("MANCHE %d  —  %s", i, TYPE_LABELS[r.type] or "")
        self.FooterLabel = string.format("MANCHE %d / %d", i, #self.Rounds)
        self:SetStage("round_intro")
        self:Snd("banner")
    end

    function p:BeginActive()
        self:SetStage("active")
        self.RState.activeStart = self.Clock
        self.LastTickSecond = -1
        if self.RState.desc.type == "ring" then
            self:Snd("spawn")
            self:SpawnRipple(self.RState.desc.x, self.RState.desc.y,
                ScaleH(10), ScaleH(90), 0.45, COL_ACCENT)
        end
    end

    -- outcome : "perfect" | "good" | "miss"
    function p:Resolve(outcome, label, fx, fy)
        local r = self.RState.desc
        fx = fx or (self.FieldX0 + self.FieldX1) * 0.5
        fy = fy or (self.FieldY0 + self.FieldY1) * 0.45

        local base = 0
        if outcome == "perfect" then
            base = 150
            self.Perfects = self.Perfects + 1
            self.Combo = self.Combo + 1
            self.Flash = 1
            self.Shake = math.max(self.Shake, ScaleH(4))
            self.HitstopEnd = RealTime() + 0.07
            self:Snd("perfect")
            self:SpawnParticles(fx, fy, 22, COL_GOLD)
            self:SpawnRipple(fx, fy, ScaleH(16), ScaleH(150), 0.5, COL_GOLD)
            self:SpawnRipple(fx, fy, ScaleH(10), ScaleH(90), 0.35, COL_WHITE)
            self:SpawnFloat(label or "PARFAIT !", fx, fy - ScaleH(46), COL_GOLD)
        elseif outcome == "good" then
            base = 75
            self.Goods = self.Goods + 1
            self.Combo = self.Combo + 1
            self.HitstopEnd = RealTime() + 0.045
            self:Snd("good")
            self:SpawnParticles(fx, fy, 12, COL_ACCENT)
            self:SpawnRipple(fx, fy, ScaleH(14), ScaleH(100), 0.4, COL_ACCENT)
            self:SpawnFloat(label or "BIEN", fx, fy - ScaleH(46), COL_ACCENT)
        else
            self.Misses = self.Misses + 1
            self.Combo = 0
            self.RedFlash = 1
            self.Shake = math.max(self.Shake, ScaleH(11))
            self:Snd("miss")
            self:SpawnParticles(fx, fy, 10, COL_RED, ScaleH(240))
            self:SpawnFloat(label or "RATE", fx, fy - ScaleH(46), COL_RED)
        end

        if base > 0 then
            self.Score = self.Score + math.Round(base * (1 + math.min(self.Combo - 1, 12) * 0.08))
            self.ComboPop = self.Clock
        end

        local rr = {
            type = r.type,
            outcome = outcome,
            timeTaken = self.Clock - (self.RState.activeStart or self.Clock),
        }
        self.RoundResults[self.RoundIdx] = rr
        self.PrecisionLabel = string.format("PRECISION  %d / %d", self.Perfects + self.Goods, #self.Rounds)
        self.ComboLabel = string.format("COMBO  x%d", self.Combo)
        if self.Cfg.onRound then
            local ok, err = pcall(self.Cfg.onRound, self.RoundIdx, rr)
            if not ok then ErrorNoHalt("[ARK_QTE] onRound: " .. tostring(err) .. "\n") end
        end

        self.LastOutcome = outcome
        self:SetStage("resolve")
    end

    function p:FinishAll()
        local n = #self.Rounds
        local precision = n > 0 and ((self.Perfects + self.Goods * 0.6) / n) or 0
        local grade = precision >= 0.93 and "S"
            or precision >= 0.78 and "A"
            or precision >= 0.58 and "B"
            or precision >= 0.35 and "C"
            or "D"
        self.Result = {
            success   = precision >= self.Cfg.passRatio,
            aborted   = false,
            grade     = grade,
            score     = self.Score,
            precision = math.Round(precision, 3),
            perfects  = self.Perfects,
            goods     = self.Goods,
            misses    = self.Misses,
            rounds    = n,
            duration  = math.Round(RealTime() - self.StartedAt, 2),
        }
        local res = self.Result
        self.ResultLines = {
            string.format("Parfaits   %d", res.perfects),
            string.format("Bons       %d", res.goods),
            string.format("Rates      %d", res.misses),
            string.format("Precision  %d%%", math.Round(res.precision * 100)),
            string.format("Score      %d", res.score),
        }
        self:SetStage("results")
        self.StampSounded = false
    end

    function p:CloseOut(aborted)
        if self.Finished then
            if IsValid(self) then self:Remove() end
            return
        end
        self.Finished = true
        -- un résultat déjà calculé (FinishAll passé) est final : un ESC sur l'écran
        -- de résultats ne le transforme pas en abandon
        local res = self.Result
        if not res then
            res = {
                success = false, aborted = true, grade = "D",
                score = self.Score, precision = 0,
                perfects = self.Perfects, goods = self.Goods, misses = self.Misses,
                rounds = #self.Rounds,
                duration = math.Round(RealTime() - self.StartedAt, 2),
            }
        end
        if self.Cfg.onFinish then
            local ok, err = pcall(self.Cfg.onFinish, res)
            if not ok then ErrorNoHalt("[ARK_QTE] onFinish: " .. tostring(err) .. "\n") end
        end
        self:Remove()
    end

    function p:OnRemove()
        if not self.Finished then
            -- fermeture externe (Remove direct) : notifier — résultat calculé si
            -- disponible, sinon abandon
            self.Finished = true
            if self.Cfg.onFinish then
                pcall(self.Cfg.onFinish, self.Result or {
                    success = false, aborted = true, grade = "D",
                    score = self.Score, precision = 0,
                    perfects = self.Perfects, goods = self.Goods, misses = self.Misses,
                    rounds = #self.Rounds,
                    duration = math.Round(RealTime() - self.StartedAt, 2),
                })
            end
        end
        if ARK_QTE.Panel == self then ARK_QTE.Panel = nil end
    end

    -- ------------------------------------------------------------------
    -- Logique frame
    -- ------------------------------------------------------------------

    function p:Think()
        -- filet : si le GameUI est visible malgré OnPauseMenuShow (vieux build,
        -- autre addon), on ferme le QTE plutôt que de le laisser tourner dessous
        if gui.IsGameUIVisible() then
            self:CloseOut(self.Stage ~= "results")
            return
        end
        local now = RealTime()
        local dt = math.min(now - self.LastReal, 0.1)
        self.LastReal = now
        local ts = now < self.HitstopEnd and 0.06 or 1
        dt = dt * ts
        self.Clock = self.Clock + dt

        self.Shake = math.max(0, self.Shake - self.Shake * dt * 9 - dt * 2)
        self.Flash = math.max(0, self.Flash - dt * 5)
        self.RedFlash = math.max(0, self.RedFlash - dt * 3.2)
        self.ScoreShown = self.ScoreShown + (self.Score - self.ScoreShown) * math.min(dt * 10, 1)

        -- FOCUS : un autre popup (dossier médical, DermaMenu qui se referme)
        -- peut voler le focus clavier — dans ce cas les touches sont consommées
        -- par le VGUI et n'atteignent NI OnKeyCodePressed NI input.IsKeyDown.
        -- On reprend le focus en continu : le QTE est toujours le popup actif.
        if vgui.GetKeyboardFocus and vgui.GetKeyboardFocus() ~= self then
            self:SetKeyboardInputEnabled(true)
            self:RequestFocus()
        end

        -- ECHAP lu en direct, en filet des crochets (EchapQTE) : quitter un QTE
        -- doit marcher a tout moment, meme si un addon coupe la chaine
        if KeyEdge(self, KEY_ESCAPE) then
            ARK_QTE.EchapT = RealTime()
            self:CloseOut(self.Stage ~= "results")
            return
        end

        -- clavier poll (filet quand le focus est à nous mais l'event raté)
        if self.Cfg.cancelKey and KeyEdge(self, self.Cfg.cancelKey) then
            self:CloseOut(self.Stage ~= "results")
            return
        end
        if KeyEdge(self, KEY_SPACE) then self:OnGameKey(KEY_SPACE) end
        if KeyEdge(self, KEY_ENTER) then self:OnGameKey(KEY_ENTER) end
        for i = 1, 4 do
            if KeyEdge(self, ARROW_KEYS[i]) then self:OnGameKey(ARROW_KEYS[i]) end
        end
        if not IsValid(self) then return end -- OnGameKey peut avoir fermé le panel

        -- particules
        for i = 1, MAX_PARTS do
            local pt = self.Parts[i]
            if pt.active then
                pt.life = pt.life - dt
                if pt.life <= 0 then
                    pt.active = false
                else
                    pt.vx = pt.vx - pt.vx * pt.drag * dt
                    pt.vy = pt.vy - pt.vy * pt.drag * dt + pt.grav * dt
                    pt.x = pt.x + pt.vx * dt
                    pt.y = pt.y + pt.vy * dt
                end
            end
        end

        local st = self.Stage
        local el = self.Clock - self.StageStart

        if st == "intro" then
            if el >= 0.7 then self:StartRound(1) end

        elseif st == "round_intro" then
            if el >= 0.55 then self:BeginActive() end

        elseif st == "active" then
            local rs = self.RState
            local r = rs.desc
            local act = self.Clock - rs.activeStart
            local remain = r.limit - act

            -- tics de fin de temps
            local sec = math.floor(remain)
            if remain <= 3 and sec ~= self.LastTickSecond and remain > 0 then
                self.LastTickSecond = sec
                self:Snd(sec <= 0 and "tickend" or "tick")
            end

            if r.type == "ring" then
                local t = act / r.ringDur
                if t >= 1 + (TUNING.ring.grace / r.ringDur) then
                    self:Resolve("miss", "TROP TARD", r.x, r.y)
                end

            elseif r.type == "mash" then
                rs.gauge = math.max(0, rs.gauge - r.decay * dt)

            elseif r.type == "chase" then
                local tx, ty2 = ChaseTargetPos(self, r, act)
                local mx, my = self:CursorPos()
                rs.inside = math.Distance(mx, my, tx, ty2) <= r.radius
                if rs.inside then
                    rs.progress = math.min(1, rs.progress + dt / r.needTime)
                    if (rs.nextTick or 0) < self.Clock then
                        rs.nextTick = self.Clock + 0.18
                        self:Snd("mash")
                    end
                    if rs.progress >= 1 then
                        local frac = act / r.limit
                        self:Resolve(frac <= 0.62 and "perfect" or "good",
                            frac <= 0.62 and "PARFAIT !" or "BIEN", tx, ty2)
                    end
                else
                    rs.progress = math.max(0, rs.progress - dt * r.decay)
                end

            elseif r.type == "rhythm" then
                local goodW = r.period * TUNING.rhythm.goodFrac
                for k = 1, r.beats do
                    if not rs.beatDone[k] and act > k * r.period + goodW then
                        rs.beatDone[k] = "miss"
                        self:Snd("keybad")
                        self.Shake = math.max(self.Shake, ScaleH(4))
                    end
                end
                local curBeat = math.floor(act / r.period + 0.5)
                if curBeat ~= rs.lastBeatSnd and curBeat >= 1 and curBeat <= r.beats
                    and math.abs(act - curBeat * r.period) < dt * 2 then
                    rs.lastBeatSnd = curBeat
                    self:Snd("spawn")
                end
                if act > r.beats * r.period + goodW + 0.1 then
                    self.EvalRhythmEnd(self)
                end

            elseif r.type == "hold" then
                local held = input.IsKeyDown(KEY_SPACE) or input.IsMouseDown(MOUSE_LEFT)
                if held then rs.holding = true end
                if rs.holding and not rs.released then
                    if held then
                        rs.gauge = rs.gauge + dt / r.fillTime
                        if rs.gauge >= 1.02 then
                            rs.released = true
                            self:Resolve("miss", "SURDOSAGE")
                        elseif (rs.nextTick or 0) < self.Clock then
                            rs.nextTick = self.Clock + 0.1
                            local s = self.Sounds.mash
                            if s then PlaySnd(s[1], 80 + rs.gauge * 90, 0.3) end
                        end
                    else
                        rs.released = true
                        self.EvalHoldRelease(self)
                    end
                end

            elseif r.type == "memory" then
                if rs.phase == "show" and act > (#r.seq * r.showPer + 0.5) then
                    rs.phase = "input"
                    self:Snd("banner")
                end
            end

            if self.Stage == "active" and remain <= 0 then
                local fx, fy
                if r.type == "ring" then fx, fy = r.x, r.y end
                self:Resolve("miss", "TEMPS ECOULE", fx, fy)
            end

        elseif st == "resolve" then
            if el >= 0.6 then
                if self.RoundIdx >= #self.Rounds then
                    self:FinishAll()
                else
                    self:StartRound(self.RoundIdx + 1)
                end
            end

        elseif st == "results" then
            if not self.StampSounded and el >= 0.35 then
                self.StampSounded = true
                self:Snd("stamp")
                self:Snd(self.Result.success and "win" or "lose")
                self.Shake = ScaleH(8)
            end
            if el >= 12 then self:CloseOut(false) end
        end

        -- failsafe global : jamais un overlay bloqué à vie
        if now - self.StartedAt > (#self.Rounds * 12 + 60) then
            self:CloseOut(true)
        end
    end

    -- ------------------------------------------------------------------
    -- Inputs
    -- ------------------------------------------------------------------

    local function evalRingClick(self, mx, my)
        local rs = self.RState
        local r = rs.desc
        local rT = ScaleH(20)
        local dist = math.Distance(mx, my, r.x, r.y)
        if dist > ScaleH(90) then return end -- clic loin = ignoré (tolérance misclick)

        local t = (self.Clock - rs.activeStart) / r.ringDur
        local r0 = ScaleH(110)
        -- t non clampé : le retard pendant la grâce reste mesurable (sinon tout
        -- clic après contact serait un parfait garanti)
        local cur = r0 + (rT - r0) * t
        local delta = math.abs(cur - rT)
        if delta <= r.perfectPx then
            self:Resolve("perfect", "PARFAIT !", r.x, r.y)
        elseif delta <= r.goodPx then
            self:Resolve("good", "BIEN", r.x, r.y)
        else
            self:Resolve("miss", t > 1 and "TROP TARD" or "TROP TOT", r.x, r.y)
        end
    end

    local function evalBar(self)
        local rs = self.RState
        local r = rs.desc
        local cur = pingpong((self.Clock - rs.activeStart) * r.speed * 2)
        local z0, z1 = r.zoneX, r.zoneX + r.zoneW
        local pc = (z0 + z1) * 0.5
        local pw = r.zoneW * 0.16
        -- même géométrie que le rendu (barre 80% de la zone, centrée)
        local bw = (self.FieldX1 - self.FieldX0) * 0.8
        local fx = (self:GetWide() - bw) * 0.5 + bw * cur
        local fy = (self.FieldY0 + self.FieldY1) * 0.5
        if math.abs(cur - pc) <= pw then
            self:Resolve("perfect", "PARFAIT !", fx, fy)
        elseif cur >= z0 and cur <= z1 then
            self:Resolve("good", "BIEN", fx, fy)
        else
            self:Resolve("miss", "RATE", fx, fy)
        end
    end

    local function evalMash(self)
        local rs = self.RState
        local r = rs.desc
        rs.gauge = math.min(1, rs.gauge + r.inc)
        rs.pressPop = self.Clock
        local s = self.Sounds.mash
        if s then PlaySnd(s[1], 90 + rs.gauge * 70, s[3]) end
        if rs.gauge >= 1 then
            local frac = (self.Clock - rs.activeStart) / r.limit
            local cx = (self.FieldX0 + self.FieldX1) * 0.5
            local cy = (self.FieldY0 + self.FieldY1) * 0.5
            if frac <= 0.6 then
                self:Resolve("perfect", "PARFAIT !", cx, cy)
            else
                self:Resolve("good", "BIEN", cx, cy)
            end
        end
    end

    local function evalSeqKey(self, key)
        local rs = self.RState
        local r = rs.desc
        if ARROW_DIRS[key] == nil then return end
        if key == r.seq[rs.pos] then
            rs.pos = rs.pos + 1
            rs.popClock = self.Clock
            rs.countTxt = string.format("%d / %d", rs.pos - 1, #r.seq)
            self:Snd("key")
            if rs.pos > #r.seq then
                local frac = (self.Clock - rs.activeStart) / r.limit
                local cx = (self.FieldX0 + self.FieldX1) * 0.5
                local cy = (self.FieldY0 + self.FieldY1) * 0.5
                if rs.errors == 0 and frac <= 0.6 then
                    self:Resolve("perfect", "PARFAIT !", cx, cy)
                else
                    self:Resolve("good", "BIEN", cx, cy)
                end
            end
        else
            rs.errors = rs.errors + 1
            rs.errClock = self.Clock
            self:Snd("keybad")
            self.Shake = math.max(self.Shake, ScaleH(5))
            if rs.errors > TUNING.sequence.maxErrors then
                self:Resolve("miss", "SEQUENCE BRISEE")
            end
        end
    end

    local function evalMemKey(self, key)
        local rs = self.RState
        local r = rs.desc
        if rs.phase ~= "input" then return end
        if ARROW_DIRS[key] == nil then return end
        if key == r.seq[rs.pos] then
            rs.pos = rs.pos + 1
            rs.popClock = self.Clock
            rs.countTxt = string.format("%d / %d", rs.pos - 1, #r.seq)
            self:Snd("key")
            if rs.pos > #r.seq then
                local cx = (self.FieldX0 + self.FieldX1) * 0.5
                local cy = (self.FieldY0 + self.FieldY1) * 0.5
                if rs.errors == 0 then
                    self:Resolve("perfect", "PARFAIT !", cx, cy)
                else
                    self:Resolve("good", "BIEN", cx, cy)
                end
            end
        else
            rs.errors = rs.errors + 1
            rs.errClock = self.Clock
            self:Snd("keybad")
            self.Shake = math.max(self.Shake, ScaleH(5))
            if rs.errors > TUNING.memory.maxErrors then
                self:Resolve("miss", "TROU DE MEMOIRE")
            end
        end
    end

    local function evalRhythmPress(self)
        local rs = self.RState
        local r = rs.desc
        local act = self.Clock - rs.activeStart
        local k = math.Clamp(math.Round(act / r.period), 1, r.beats)
        if rs.beatDone[k] then return end -- pulsation déjà jouée/manquée
        local delta = math.abs(act - k * r.period)
        local grade
        if delta <= r.period * TUNING.rhythm.perfectFrac then
            grade = "perfect"
        elseif delta <= r.period * TUNING.rhythm.goodFrac then
            grade = "good"
        else
            grade = "miss"
        end
        rs.beatDone[k] = grade
        if grade == "miss" then
            self:Snd("keybad")
            self.Shake = math.max(self.Shake, ScaleH(4))
        else
            rs.hitCount = rs.hitCount + 1
            self:Snd(grade == "perfect" and "perfect" or "good")
            local ccx = (self.FieldX0 + self.FieldX1) * 0.5
            local ccy = (self.FieldY0 + self.FieldY1) * 0.5
            self:SpawnRipple(ccx, ccy, ScaleH(16), ScaleH(90), 0.35,
                grade == "perfect" and COL_GOLD or COL_ACCENT)
        end
    end

    local function evalRhythmEnd(self)
        local rs = self.RState
        local r = rs.desc
        local perfects, hits = 0, 0
        for k = 1, r.beats do
            local g = rs.beatDone[k]
            if g == "perfect" then perfects = perfects + 1 end
            if g == "perfect" or g == "good" then hits = hits + 1 end
        end
        local ccx = (self.FieldX0 + self.FieldX1) * 0.5
        local ccy = (self.FieldY0 + self.FieldY1) * 0.5
        if hits >= r.beats and perfects >= math.ceil(r.beats * 0.5) then
            self:Resolve("perfect", "PARFAIT !", ccx, ccy)
        elseif hits >= r.beats - 1 then
            self:Resolve("good", "BIEN", ccx, ccy)
        else
            self:Resolve("miss", "HORS RYTHME", ccx, ccy)
        end
    end

    local function evalHoldRelease(self)
        local rs = self.RState
        local r = rs.desc
        local g = rs.gauge
        local z0, z1 = r.zoneStart, r.zoneStart + r.zoneW
        local pc = (z0 + z1) * 0.5
        local pw = r.zoneW * 0.18
        local ccx = (self.FieldX0 + self.FieldX1) * 0.5
        local ccy = (self.FieldY0 + self.FieldY1) * 0.5
        if math.abs(g - pc) <= pw then
            self:Resolve("perfect", "PARFAIT !", ccx, ccy)
        elseif g >= z0 and g <= z1 then
            self:Resolve("good", "BIEN", ccx, ccy)
        else
            self:Resolve("miss", g < z0 and "TROP TOT" or "TROP TARD", ccx, ccy)
        end
    end
    p.EvalRhythmEnd = evalRhythmEnd
    p.EvalHoldRelease = evalHoldRelease

    function p:OnMousePressed(mc)
        if mc ~= MOUSE_LEFT then return end
        self.ClickClock = self.Clock
        if self.Stage == "results" then
            local el = self.Clock - self.StageStart
            if el > 0.8 then self:CloseOut(false) end
            return
        end
        if self.Stage ~= "active" then return end
        local ty = self.RState.desc.type
        local mx, my = self:CursorPos()
        if ty == "ring" then
            evalRingClick(self, mx, my)
        elseif ty == "bar" then
            evalBar(self)
        elseif ty == "mash" then
            evalMash(self)          -- marteler au clic
        elseif ty == "rhythm" then
            evalRhythmPress(self)   -- pulsation au clic
        elseif ty == "targets" then
            local rs = self.RState
            local r = rs.desc
            local hitR = ScaleH(34)
            for k = 1, #r.pts do
                local q = r.pts[k]
                if math.Distance(mx, my, q.x, q.y) <= hitR then
                    if k == rs.tIdx then
                        rs.tIdx = rs.tIdx + 1
                        rs.popClock = self.Clock
                        self:Snd("key")
                        self:SpawnRipple(q.x, q.y, ScaleH(12), ScaleH(70), 0.35, COL_ACCENT)
                        if rs.tIdx > #r.pts then
                            local frac = (self.Clock - rs.activeStart) / r.limit
                            if rs.errors == 0 and frac <= 0.6 then
                                self:Resolve("perfect", "PARFAIT !", q.x, q.y)
                            else
                                self:Resolve("good", "BIEN", q.x, q.y)
                            end
                        end
                    elseif k >= rs.tIdx then
                        rs.errors = rs.errors + 1
                        rs.errClock = self.Clock
                        self:Snd("keybad")
                        self.Shake = math.max(self.Shake, ScaleH(5))
                        if rs.errors > TUNING.targets.maxErrors then
                            self:Resolve("miss", "MAUVAIS ORDRE", q.x, q.y)
                        end
                    end
                    return
                end
            end
        end
    end

    -- Deux chemins d'entrée clavier (focus VGUI capricieux avec plusieurs
    -- popups) : l'event VGUI classique ET le polling de Think. OnGameKey
    -- dédoublonne — un même appui ne compte jamais deux fois.
    function p:OnKeyCodePressed(key)
        if self.Cfg.cancelKey and key == self.Cfg.cancelKey then
            self:CloseOut(self.Stage ~= "results")
            return
        end
        self:OnGameKey(key)
    end

    function p:OnGameKey(key)
        self.LastKeyAt = self.LastKeyAt or {}
        local now = RealTime()
        if (self.LastKeyAt[key] or 0) > now - 0.05 then return end -- même appui vu deux fois
        self.LastKeyAt[key] = now
        if self.Stage == "results" then
            if key == KEY_SPACE or key == KEY_ENTER then
                local el = self.Clock - self.StageStart
                if el > 0.8 then self:CloseOut(false) end
            end
            return
        end
        if self.Stage ~= "active" then return end
        local ty = self.RState.desc.type
        if ty == "bar" and key == KEY_SPACE then
            evalBar(self)
        elseif ty == "mash" and key == KEY_SPACE then
            evalMash(self)
        elseif ty == "rhythm" and key == KEY_SPACE then
            evalRhythmPress(self)
        elseif ty == "sequence" then
            evalSeqKey(self, key)
        elseif ty == "memory" then
            evalMemKey(self, key)
        end
    end

    -- ------------------------------------------------------------------
    -- Rendu
    -- ------------------------------------------------------------------

    p.Paint = ARK_QTE.PaintPanel

    return p
end

-- ============================================================================
-- Rendu (fonction séparée pour la lisibilité — appelée comme méthode Paint)
-- ============================================================================

local STAMP_VEC1, STAMP_VEC2, STAMP_VEC3, STAMP_ANG

local function DrawBlurRect(w, h)
    -- une seule passe : sous le fond alpha ~236, 3 passes seraient indiscernables
    -- pour 3 copies de framebuffer par frame
    surface.SetMaterial(MAT_BLUR)
    surface.SetDrawColor(COL_WHITE)
    MAT_BLUR:SetFloat("$blur", 5)
    MAT_BLUR:Recompute()
    render.UpdateScreenEffectTexture()
    surface.DrawTexturedRect(0, 0, w, h)
end

local ARROW_PTS = { { 0, -1 }, { 0.8, 0.9 }, { -0.8, 0.9 } }
local function DrawArrow(cx, cy, size, dir, col)
    -- dir : 0 = haut, 1 = droite, 2 = bas, 3 = gauche
    local poly = GetPoly(3)
    local a = dir * math.pi * 0.5 - math.pi * 0.5
    local ca, sa = math.cos(a), math.sin(a)
    local pts = ARROW_PTS
    for i = 1, 3 do
        local px, py = pts[i][1] * size, pts[i][2] * size
        poly[i].x = cx + px * ca - py * sa
        poly[i].y = cy + px * sa + py * ca
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(poly)
end

function ARK_QTE.PaintPanel(self, w, h)
    local clock = self.Clock
    local st = self.Stage
    local el = clock - self.StageStart
    local rs = self.RState
    local hintText = nil

    -- décalage screenshake
    local ox, oy = 0, 0
    if self.Shake > 0.4 then
        ox = math.Rand(-1, 1) * self.Shake
        oy = math.Rand(-1, 1) * self.Shake
    end

    -- ---------------- fond ----------------
    DrawBlurRect(w, h)
    surface.SetDrawColor(COL_BG)
    surface.DrawRect(0, 0, w, h)

    -- grille dérivante
    local grid = ScaleH(52)
    local drift = (clock * 6) % grid
    surface.SetDrawColor(sc_grid)
    for x = -grid + drift, w, grid do
        surface.DrawRect(x + ox * 0.3, 0, 1, h)
    end
    for y = -grid + drift * 0.6, h, grid do
        surface.DrawRect(0, y + oy * 0.3, w, 1)
    end

    -- vignette
    surface.SetMaterial(MAT_GRAD_U)
    surface.SetDrawColor(SetCol(sc_misc, COL_BLACK, 160))
    surface.DrawTexturedRect(0, h - ScaleH(240), w, ScaleH(240))
    surface.SetMaterial(MAT_GRAD_D)
    surface.DrawTexturedRect(0, 0, w, ScaleH(240))

    -- balayage scanline
    local scanY = (clock * ScaleH(60)) % (h + ScaleH(300)) - ScaleH(150)
    surface.SetMaterial(MAT_GRAD_D)
    surface.SetDrawColor(sc_scan)
    surface.DrawTexturedRect(0, scanY, w, ScaleH(150))

    -- flash rouge (échec)
    if self.RedFlash > 0 then
        sc_vred.a = 70 * self.RedFlash
        surface.SetMaterial(MAT_GRAD_D)
        surface.SetDrawColor(sc_vred)
        surface.DrawTexturedRect(0, 0, w, h * 0.4)
        surface.SetMaterial(MAT_GRAD_U)
        surface.DrawTexturedRect(0, h * 0.6, w, h * 0.4)
    end

    -- coins décor
    local cb, cl = ScaleH(26), ScaleH(3)
    surface.SetDrawColor(SetCol(sc_misc, COL_ACCENT, 120))
    local m = ScaleH(18)
    surface.DrawRect(m, m, cb, cl)
    surface.DrawRect(m, m, cl, cb)
    surface.DrawRect(w - m - cb, m, cb, cl)
    surface.DrawRect(w - m - cl, m, cl, cb)
    surface.DrawRect(m, h - m - cl, cb, cl)
    surface.DrawRect(m, h - m - cb, cl, cb)
    surface.DrawRect(w - m - cb, h - m - cl, cb, cl)
    surface.DrawRect(w - m - cl, h - m - cb, cl, cb)
    draw.SimpleText("ARKAIA MED-SYS v2.1", "ARK_QTE_Small", w - m - ScaleH(8), h - m - ScaleH(10),
        SetCol(sc_text, COL_TEXT_DIM, 90), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

    -- ECG décoratif (thème médical)
    if self.Cfg.decorECG then
        local ey = h - ScaleH(52)
        local ew = w * 0.26
        local ex = m + ScaleH(6)
        local prevX, prevY
        surface.SetDrawColor(sc_ecg)
        for i = 0, 48 do
            local fx = i / 48
            local tt = (fx * 3 + clock * 0.9) % 1
            local amp = 0
            if tt > 0.42 and tt < 0.5 then
                amp = math.sin((tt - 0.42) / 0.08 * math.pi) * ScaleH(20)
            elseif tt > 0.55 and tt < 0.62 then
                amp = -math.sin((tt - 0.55) / 0.07 * math.pi) * ScaleH(6)
            end
            local px = ex + ew * fx
            local py = ey - amp
            if prevX then surface.DrawLine(prevX, prevY, px, py) end
            prevX, prevY = px, py
        end
    end

    -- ---------------- intro fade global ----------------
    local introK = 1
    if st == "intro" then
        introK = easeOutCubic(math.min(el / 0.6, 1))
    end

    -- ---------------- header ----------------
    local hy = ScaleH(34) - (1 - introK) * ScaleH(60) + oy * 0.4
    local cx = w * 0.5 + ox * 0.4

    DrawTextS(self.Cfg.title, "ARK_QTE_Title", cx, hy, SetCol(sc_text, COL_TEXT, 255 * introK), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    -- divisor + losange
    local dy = hy + ScaleH(52)
    surface.SetDrawColor(SetCol(sc_misc, COL_ACCENT, 130 * introK))
    surface.DrawRect(cx - ScaleH(160), dy, ScaleH(320), ScaleH(2))
    DrawSkewRect(cx - ScaleH(4), dy - ScaleH(3), ScaleH(8), ScaleH(8), ScaleH(2), SetCol(sc_band, COL_AMBER, 220 * introK))

    if self.Cfg.subtitle ~= "" then
        DrawTextS(self.Cfg.subtitle, "ARK_QTE_Sub", cx, dy + ScaleH(10),
            SetCol(sc_text, COL_AMBER, 235 * introK), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- ---------------- timer de manche ----------------
    if st == "active" and rs then
        local r = rs.desc
        local remain = math.max(0, r.limit - (clock - rs.activeStart))
        local frac = remain / r.limit
        local tw = w
        local th = ScaleH(4)
        local ty = ScaleH(148)

        local remainD = math.floor(remain * 10)
        if self._timerVal ~= remainD then
            self._timerVal = remainD
            self._timerTxt = string.format("Temps restant  %.1f s", remainD / 10)
        end
        draw.SimpleText(self._timerTxt, "ARK_QTE_Info",
            cx, ty - ScaleH(26), SetCol(sc_text, COL_TEXT_DIM, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        surface.SetDrawColor(SetCol(sc_misc, COL_ACCENT_D, 90))
        surface.DrawRect(0, ty, tw, th)
        local col = frac > 0.5 and COL_ACCENT or (frac > 0.25 and COL_AMBER or COL_RED)
        local pulse = frac <= 0.25 and (0.7 + 0.3 * math.sin(clock * 14)) or 1
        surface.SetDrawColor(SetCol(sc_timer, col, 255 * pulse))
        surface.DrawRect(0, ty, tw * frac, th)
        DrawGlow(tw * frac, ty + th * 0.5, ScaleH(18), SetCol(sc_glow, col, 140 * pulse))

        hintText = TYPE_HINTS[r.type]
    end

    -- ---------------- zone de jeu par type ----------------
    if st == "active" and rs then
        local r = rs.desc
        local act = clock - rs.activeStart

        if r.type == "ring" then
            -- marqueurs à venir (décor, façon maquette)
            local shown = 0
            for i = self.RoundIdx + 1, #self.Rounds do
                local nx = self.Rounds[i]
                if nx.type == "ring" then
                    shown = shown + 1
                    local pu = 0.55 + 0.2 * math.sin(clock * 2 + i)
                    DrawFilledCircle(nx.x + ox, nx.y + oy, ScaleH(9), SetCol(sc_dot, COL_ACCENT_D, 180 * pu))
                    if shown >= 5 then break end
                end
            end

            local mx, my = r.x + ox, r.y + oy
            local rT = ScaleH(20)
            local r0 = ScaleH(110)
            local t = math.min(act / r.ringDur, 1)
            local cur = r0 + (rT - r0) * t

            -- anneau cible statique (repère)
            DrawRing(mx, my, rT + ScaleH(6), ScaleH(1), SetCol(sc_misc, COL_AMBER, 70))

            -- marqueur
            local pulse = 1 + 0.08 * math.sin(clock * 9)
            DrawGlow(mx, my, ScaleH(46) * pulse, SetCol(sc_glow, COL_ACCENT, 90))
            DrawFilledCircle(mx, my, ScaleH(13) * pulse, COL_ACCENT)
            DrawFilledCircle(mx, my, ScaleH(5), COL_WHITE)

            -- anneau ambre rétractable
            local ringPulse = 200 + 55 * math.sin(clock * 12)
            DrawRing(mx, my, cur, ScaleH(3), SetCol(sc_ring, COL_AMBER, ringPulse))
            DrawGlow(mx, my, cur + ScaleH(8), SetCol(sc_glow, COL_AMBER, 26))

            -- fenêtre parfaite matérialisée quand l'anneau approche
            if math.abs(cur - rT) < r.goodPx * 1.6 then
                DrawRing(mx, my, rT, ScaleH(2), SetCol(sc_misc, COL_GOLD, 160))
            end

        elseif r.type == "bar" then
            local bw = (self.FieldX1 - self.FieldX0) * 0.8
            local bx = (w - bw) * 0.5 + ox
            local byy = (self.FieldY0 + self.FieldY1) * 0.5 + oy
            local bh = ScaleH(26)

            DrawSkewRect(bx, byy - bh * 0.5, bw, bh, ScaleH(10), SetCol(sc_band, COL_BLACK, 160))
            DrawSkewRect(bx, byy - bh * 0.5, bw, ScaleH(2), ScaleH(10), SetCol(sc_misc, COL_ACCENT_D, 200))
            DrawSkewRect(bx, byy + bh * 0.5 - ScaleH(2), bw, ScaleH(2), ScaleH(10), SetCol(sc_misc, COL_ACCENT_D, 200))

            -- zone verte + sliver doré
            local z0 = bx + bw * r.zoneX
            local zw = bw * r.zoneW
            DrawSkewRect(z0, byy - bh * 0.5, zw, bh, ScaleH(10), SetCol(sc_misc, COL_GREEN, 70))
            local pc = z0 + zw * 0.5
            local pw = zw * 0.16
            DrawSkewRect(pc - pw, byy - bh * 0.5, pw * 2, bh, ScaleH(10), SetCol(sc_band, COL_GOLD, 120))

            -- curseur
            local cur = pingpong(act * r.speed * 2)
            local cxx = bx + bw * cur
            DrawGlow(cxx, byy, ScaleH(30), SetCol(sc_glow, COL_ACCENT, 160))
            DrawSkewRect(cxx - ScaleH(3), byy - bh * 0.85, ScaleH(6), bh * 1.7, ScaleH(4), COL_WHITE)

        elseif r.type == "sequence" then
            local n = #r.seq
            local ks = ScaleH(64)
            local gap = ScaleH(18)
            local total = n * ks + (n - 1) * gap
            local x0 = (w - total) * 0.5 + ox
            local yy = (self.FieldY0 + self.FieldY1) * 0.5 - ks * 0.5 + oy

            for i = 1, n do
                local kx = x0 + (i - 1) * (ks + gap)
                local done = i < rs.pos
                local activeKey = i == rs.pos
                local kcol, acol
                if done then
                    kcol, acol = COL_GREEN, COL_GREEN
                elseif activeKey then
                    local pu = 0.6 + 0.4 * math.sin(clock * 8)
                    kcol, acol = SetCol(sc_pip, COL_ACCENT, 255 * pu), COL_WHITE
                else
                    kcol, acol = COL_TEXT_DIM, COL_TEXT_DIM
                end

                local pop = 1
                if done and i == rs.pos - 1 then
                    pop = 1 + 0.25 * (1 - math.min((clock - rs.popClock) / 0.2, 1))
                end
                if rs.errClock and activeKey and clock - rs.errClock < 0.25 then
                    kcol = COL_RED
                    acol = COL_RED
                end

                local half = ks * 0.5 * pop
                local kcx, kcy = kx + ks * 0.5, yy + ks * 0.5
                surface.SetDrawColor(SetCol(sc_band, COL_BLACK, 150))
                surface.DrawRect(kcx - half, kcy - half, half * 2, half * 2)
                surface.SetDrawColor(kcol)
                surface.DrawOutlinedRect(kcx - half, kcy - half, half * 2, half * 2, ScaleH(2))
                DrawArrow(kcx, kcy, ks * 0.24 * pop, ARROW_DIRS[r.seq[i]], acol)
            end

            draw.SimpleText(rs.countTxt or "", "ARK_QTE_Num",
                w * 0.5 + ox, yy + ks + ScaleH(24), SetCol(sc_text, COL_TEXT_DIM, 230),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        elseif r.type == "mash" then
            local ccx = w * 0.5 + ox
            local ccy = (self.FieldY0 + self.FieldY1) * 0.5 + oy
            local rad = ScaleH(96)
            local pop = 1 + 0.05 * (1 - math.min((clock - (rs.pressPop or -10)) / 0.15, 1))
            rad = rad * pop

            DrawRing(ccx, ccy, rad, ScaleH(10), SetCol(sc_misc, COL_ACCENT_D, 130))
            local gcol = rs.gauge > 0.85 and COL_GOLD or COL_ACCENT
            DrawRingArc(ccx, ccy, rad, ScaleH(10), -math.pi * 0.5, -math.pi * 0.5 + rs.gauge * math.pi * 2,
                SetCol(sc_ring, gcol, 255))

            -- tête de jauge
            local ta = -math.pi * 0.5 + rs.gauge * math.pi * 2
            DrawGlow(ccx + math.cos(ta) * rad, ccy + math.sin(ta) * rad, ScaleH(22), SetCol(sc_glow, gcol, 190))

            local pct = math.floor(rs.gauge * 100)
            if rs._pctVal ~= pct then
                rs._pctVal = pct
                rs._pctTxt = pct .. "%"
            end
            draw.SimpleText(rs._pctTxt, "ARK_QTE_NumBig",
                ccx, ccy, SetCol(sc_text, COL_TEXT, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("ESPACE", "ARK_QTE_Small", ccx, ccy + ScaleH(34),
                SetCol(sc_pip, COL_TEXT_DIM, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        elseif r.type == "chase" then
            local tx, ty2 = ChaseTargetPos(self, r, act)
            tx, ty2 = tx + ox, ty2 + oy
            local col = rs.progress > 0.85 and COL_GOLD or COL_ACCENT
            -- zone de capture
            DrawRing(tx, ty2, r.radius, ScaleH(2),
                SetCol(sc_misc, rs.inside and COL_WHITE or COL_ACCENT_D, rs.inside and 220 or 130))
            -- cible
            DrawGlow(tx, ty2, ScaleH(42), SetCol(sc_glow, col, rs.inside and 170 or 90))
            DrawFilledCircle(tx, ty2, ScaleH(12), SetCol(sc_dot, col, 255))
            DrawFilledCircle(tx, ty2, ScaleH(4), COL_WHITE)
            -- jauge de progression autour de la cible
            DrawRingArc(tx, ty2, r.radius + ScaleH(10), ScaleH(5),
                -math.pi * 0.5, -math.pi * 0.5 + rs.progress * math.pi * 2,
                SetCol(sc_ring, col, 255))

        elseif r.type == "rhythm" then
            local ccx = w * 0.5 + ox
            local ccy = (self.FieldY0 + self.FieldY1) * 0.5 + oy
            local rT = ScaleH(24)
            -- marqueur central
            DrawGlow(ccx, ccy, ScaleH(50), SetCol(sc_glow, COL_ACCENT, 90))
            DrawFilledCircle(ccx, ccy, ScaleH(14), COL_ACCENT)
            DrawRing(ccx, ccy, rT + ScaleH(5), ScaleH(1), SetCol(sc_misc, COL_AMBER, 80))
            -- anneau convergent de la prochaine pulsation non jouée
            local nextBeat
            for k = 1, r.beats do
                if not rs.beatDone[k] and act < k * r.period + r.period * TUNING.rhythm.goodFrac then
                    nextBeat = k
                    break
                end
            end
            if nextBeat then
                local tIn = 1 - math.Clamp((nextBeat * r.period - act) / r.period, 0, 1)
                local cur = ScaleH(120) + (rT - ScaleH(120)) * tIn
                DrawRing(ccx, ccy, cur, ScaleH(3), SetCol(sc_ring, COL_AMBER, 220))
            end
            -- pips des pulsations
            local bp = ScaleH(7)
            local bw2 = r.beats * bp * 2 + (r.beats - 1) * ScaleH(8)
            for k = 1, r.beats do
                local g = rs.beatDone[k]
                local col = g == "perfect" and COL_GOLD or g == "good" and COL_GREEN
                    or g == "miss" and COL_RED or COL_TEXT_DIM
                DrawFilledCircle(ccx - bw2 * 0.5 + bp + (k - 1) * (bp * 2 + ScaleH(8)),
                    ccy + ScaleH(58), bp, SetCol(sc_pip, col, g and 255 or 110))
            end

        elseif r.type == "hold" then
            local bw = (self.FieldX1 - self.FieldX0) * 0.7
            local bx = (w - bw) * 0.5 + ox
            local byy = (self.FieldY0 + self.FieldY1) * 0.5 + oy
            local bh = ScaleH(30)
            DrawSkewRect(bx, byy - bh * 0.5, bw, bh, ScaleH(10), SetCol(sc_band, COL_BLACK, 170))
            -- zone verte + sliver doré
            local z0 = bx + bw * r.zoneStart
            local zw = bw * r.zoneW
            DrawSkewRect(z0, byy - bh * 0.5, zw, bh, ScaleH(10), SetCol(sc_misc, COL_GREEN, 80))
            local pc = z0 + zw * 0.5
            local pw2 = zw * 0.18
            DrawSkewRect(pc - pw2, byy - bh * 0.5, pw2 * 2, bh, ScaleH(10), SetCol(sc_band, COL_GOLD, 130))
            -- remplissage
            local fcol = rs.gauge > r.zoneStart + r.zoneW and COL_RED or COL_ACCENT
            DrawSkewRect(bx, byy - bh * 0.5 + ScaleH(4), bw * math.min(rs.gauge, 1), bh - ScaleH(8),
                ScaleH(10), SetCol(sc_ring, fcol, 230))
            DrawGlow(bx + bw * math.min(rs.gauge, 1), byy, ScaleH(26), SetCol(sc_glow, fcol, 160))
            draw.SimpleText(rs.holding and "RELACHEZ DANS LA ZONE VERTE" or "MAINTENEZ ESPACE",
                "ARK_QTE_Small", w * 0.5 + ox, byy + bh + ScaleH(14),
                SetCol(sc_text, COL_TEXT_DIM, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        elseif r.type == "memory" then
            local n = #r.seq
            local ks = ScaleH(64)
            local gap = ScaleH(18)
            local total2 = n * ks + (n - 1) * gap
            local x0 = (w - total2) * 0.5 + ox
            local yy = (self.FieldY0 + self.FieldY1) * 0.5 - ks * 0.5 + oy
            local showing = rs.phase == "show"
            local revealIdx = showing and math.floor(act / r.showPer) + 1 or 0

            for i = 1, n do
                local kx = x0 + (i - 1) * (ks + gap)
                local kcx, kcy = kx + ks * 0.5, yy + ks * 0.5
                surface.SetDrawColor(SetCol(sc_band, COL_BLACK, 150))
                surface.DrawRect(kcx - ks * 0.5, kcy - ks * 0.5, ks, ks)
                local done = not showing and i < rs.pos
                local outline = done and COL_GREEN or COL_TEXT_DIM
                if showing and i == revealIdx then outline = COL_AMBER end
                if rs.errClock and not showing and i == rs.pos and clock - rs.errClock < 0.25 then
                    outline = COL_RED
                end
                surface.SetDrawColor(SetCol(sc_pip, outline, 255))
                surface.DrawOutlinedRect(kcx - ks * 0.5, kcy - ks * 0.5, ks, ks, ScaleH(2))
                if showing and i <= revealIdx then
                    -- phase de mémorisation : la flèche est révélée
                    DrawArrow(kcx, kcy, ks * 0.24, ARROW_DIRS[r.seq[i]], COL_AMBER)
                elseif done then
                    DrawArrow(kcx, kcy, ks * 0.24, ARROW_DIRS[r.seq[i]], COL_GREEN)
                else
                    -- caché : point d'interrogation
                    draw.SimpleText("?", "ARK_QTE_Key", kcx, kcy,
                        SetCol(sc_text, COL_TEXT_DIM, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
            draw.SimpleText(showing and "MEMORISEZ..." or (rs.countTxt or ""), "ARK_QTE_Num",
                w * 0.5 + ox, yy + ks + ScaleH(24), SetCol(sc_text, COL_TEXT_DIM, 230),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        elseif r.type == "targets" then
            -- tracé reliant les cibles déjà cliquées
            surface.SetDrawColor(SetCol(sc_misc, COL_ACCENT_D, 180))
            for k = 1, rs.tIdx - 2 do
                local a, b = r.pts[k], r.pts[k + 1]
                surface.DrawLine(a.x + ox, a.y + oy, b.x + ox, b.y + oy)
            end
            for k = #r.pts, 1, -1 do -- la cible active dessinée en dernier (dessus)
                local q = r.pts[k]
                local qx, qy = q.x + ox, q.y + oy
                if k < rs.tIdx then
                    -- déjà cliquée : point discret
                    DrawFilledCircle(qx, qy, ScaleH(7), SetCol(sc_dot, COL_GREEN, 190))
                else
                    local active = k == rs.tIdx
                    local col = active and COL_AMBER or COL_ACCENT_D
                    local pu = active and (1 + 0.10 * math.sin(clock * 8)) or 1
                    local errFlash = active and rs.errClock and clock - rs.errClock < 0.25
                    if errFlash then col = COL_RED end
                    if active then
                        DrawGlow(qx, qy, ScaleH(44), SetCol(sc_glow, col, 110))
                        DrawRing(qx, qy, ScaleH(26) * pu, ScaleH(2), SetCol(sc_ring, col, 230))
                    end
                    DrawFilledCircle(qx, qy, ScaleH(16) * pu, SetCol(sc_dot, col, active and 235 or 130))
                    draw.SimpleText(tostring(k), "ARK_QTE_Key", qx, qy,
                        active and COL_BLACK or SetCol(sc_text, COL_TEXT, 160),
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end
    end

    -- ---------------- hint ----------------
    if hintText then
        draw.SimpleText(hintText, "ARK_QTE_Info", cx, ScaleH(162) + ScaleH(14),
            SetCol(sc_text, COL_TEXT_DIM, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- ---------------- bannière de manche ----------------
    if st == "round_intro" and rs then
        local k = easeOutCubic(math.min(el / 0.3, 1))
        local slide = (1 - k) * w * 0.25
        local byy = h * 0.42
        local label = self.BannerLabel or ""
        sc_band.r, sc_band.g, sc_band.b, sc_band.a = 10, 26, 36, 220 * k
        DrawSkewRect(w * 0.5 - ScaleH(300) + slide, byy - ScaleH(34), ScaleH(600), ScaleH(68), ScaleH(20), sc_band)
        DrawSkewRect(w * 0.5 - ScaleH(300) + slide, byy - ScaleH(34), ScaleH(600), ScaleH(3), ScaleH(20), SetCol(sc_misc, COL_ACCENT, 255 * k))
        DrawTextS(label, "ARK_QTE_Banner", w * 0.5 + slide * 0.4, byy, SetCol(sc_text, COL_TEXT, 255 * k),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- ---------------- feedback de résolution ----------------
    if st == "resolve" and self.LastOutcome == "miss" then
        -- croix rouge animée au centre
        local k = easeOutCubic(math.min(el / 0.25, 1))
        local sz = ScaleH(46) * k
        local ccx, ccy = w * 0.5 + ox, h * 0.34 + oy
        surface.SetDrawColor(SetCol(sc_misc, COL_RED, 220))
        for i = -1, 1, 2 do
            local poly = GetPoly(4)
            local th = ScaleH(7)
            -- épaisseur sans le facteur i : sinon la barre i = -1 devient
            -- anti-horaire et surface.DrawPoly la cull (croix amputée)
            poly[1].x, poly[1].y = ccx - sz, ccy - sz * i - th * 0.5
            poly[2].x, poly[2].y = ccx + sz, ccy + sz * i - th * 0.5
            poly[3].x, poly[3].y = ccx + sz, ccy + sz * i + th * 0.5
            poly[4].x, poly[4].y = ccx - sz, ccy - sz * i + th * 0.5
            draw.NoTexture()
            surface.DrawPoly(poly)
        end
    end

    -- ---------------- ondes (ripples) ----------------
    for i = 1, MAX_RIPPLES do
        local rp = self.Ripples[i]
        if rp.active then
            local t = (clock - rp.t0) / rp.dur
            if t >= 1 then
                rp.active = false
            else
                local k = easeOutCubic(t)
                DrawRing(rp.x + ox, rp.y + oy, rp.r0 + (rp.r1 - rp.r0) * k, rp.thick,
                    SetCol(sc_ring, rp.col, 255 * (1 - t)))
            end
        end
    end

    -- ---------------- particules ----------------
    for i = 1, MAX_PARTS do
        local pt = self.Parts[i]
        if pt.active then
            local lf = pt.life / pt.tlife
            sc_part.r, sc_part.g, sc_part.b, sc_part.a = pt.r, pt.g, pt.b, 255 * lf
            DrawGlow(pt.x + ox, pt.y + oy, pt.size * 3, sc_part)
            surface.SetDrawColor(sc_part)
            surface.DrawRect(pt.x + ox - pt.size * 0.5, pt.y + oy - pt.size * 0.5, pt.size, pt.size)
        end
    end

    -- ---------------- textes flottants ----------------
    for i = 1, MAX_FLOATS do
        local f = self.Floats[i]
        if f.active then
            local t = (clock - f.t0) / f.dur
            if t >= 1 then
                f.active = false
            else
                local rise = easeOutCubic(t) * ScaleH(46)
                local popK = t < 0.18 and easeOutBack(t / 0.18) or 1
                local a = t > 0.6 and 255 * (1 - (t - 0.6) / 0.4) or 255
                local fy = f.y - rise + oy
                local fxx = f.x + ox
                -- double passe chromatique légère
                sc_chroma1.a = a * 0.25
                sc_chroma2.a = a * 0.25
                draw.SimpleText(f.text, f.font, fxx - ScaleH(2) * popK, fy, sc_chroma1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(f.text, f.font, fxx + ScaleH(2) * popK, fy, sc_chroma2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                DrawTextS(f.text, f.font, fxx, fy, SetCol(sc_text, f.col, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    -- ---------------- footer ----------------
    local fy0 = h - ScaleH(118) + oy * 0.4
    local total = #self.Rounds
    DrawTextS(self.FooterLabel, "ARK_QTE_Sub",
        cx, fy0, SetCol(sc_text, COL_TEXT, 235 * introK), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    -- pips
    local pr = ScaleH(6)
    local pgap = ScaleH(10)
    local pw2 = total * pr * 2 + (total - 1) * pgap
    local px0 = cx - pw2 * 0.5 + pr
    local py = fy0 + ScaleH(40)
    for i = 1, total do
        local rrRes = self.RoundResults[i]
        local col, alpha = COL_TEXT_DIM, 90
        if rrRes then
            if rrRes.outcome == "perfect" then col, alpha = COL_GOLD, 255
            elseif rrRes.outcome == "good" then col, alpha = COL_GREEN, 255
            else col, alpha = COL_RED, 255 end
        elseif i == self.RoundIdx and st == "active" then
            col, alpha = COL_AMBER, 160 + 95 * math.sin(clock * 8)
        end
        DrawFilledCircle(px0 + (i - 1) * (pr * 2 + pgap), py, pr, SetCol(sc_pip, col, alpha))
    end

    draw.SimpleText(self.PrecisionLabel, "ARK_QTE_Sub",
        cx, py + ScaleH(16), SetCol(sc_text, self.Misses > 0 and COL_RED or COL_AMBER, 235 * introK),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

    -- score + combo
    draw.SimpleText("SCORE", "ARK_QTE_Small", m + ScaleH(10), ScaleH(24),
        SetCol(sc_text, COL_TEXT_DIM, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    local sv = math.Round(self.ScoreShown)
    if self._scoreVal ~= sv then
        self._scoreVal = sv
        self._scoreTxt = tostring(sv)
    end
    draw.SimpleText(self._scoreTxt, "ARK_QTE_NumBig", m + ScaleH(10), ScaleH(42),
        SetCol(sc_misc, COL_TEXT, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    if self.Combo >= 2 then
        local popK = 1 + 0.35 * (1 - math.min((clock - self.ComboPop) / 0.25, 1))
        draw.SimpleText(self.ComboLabel, "ARK_QTE_Num",
            w - m - ScaleH(10), ScaleH(30) + ScaleH(6) * (popK - 1),
            SetCol(sc_text, COL_GOLD, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    -- ---------------- écran de résultats ----------------
    if st == "results" and self.Result then
        local res = self.Result
        local k = easeOutCubic(math.min(el / 0.3, 1))
        surface.SetDrawColor(SetCol(sc_misc, COL_BLACK, 190 * k))
        surface.DrawRect(0, 0, w, h)

        -- tampon de grade
        if el >= 0.35 then
            local sk = easeOutBack(math.min((el - 0.35) / 0.3, 1))
            local gcol = GRADE_COLS[res.grade] or COL_TEXT
            local gy = h * 0.34
            local sizeK = 2.2 - 1.2 * sk
            local mtx = self.StampMtx or Matrix()
            self.StampMtx = mtx
            mtx:Identity()
            STAMP_VEC1 = STAMP_VEC1 or Vector(0, 0, 0)
            STAMP_VEC2 = STAMP_VEC2 or Vector(0, 0, 0)
            STAMP_VEC3 = STAMP_VEC3 or Vector(1, 1, 1)
            STAMP_ANG = STAMP_ANG or Angle(0, 0, 0)
            STAMP_VEC1:SetUnpacked(w * 0.5 + ox, gy + oy, 0)
            STAMP_VEC2:SetUnpacked(-(w * 0.5), -gy, 0)
            STAMP_VEC3:SetUnpacked(sizeK, sizeK, 1)
            STAMP_ANG:SetUnpacked(0, -8 * sk, 0)
            mtx:Translate(STAMP_VEC1)
            mtx:Rotate(STAMP_ANG)
            mtx:Scale(STAMP_VEC3)
            mtx:Translate(STAMP_VEC2)
            cam.PushModelMatrix(mtx, true)
            DrawRing(w * 0.5, gy, ScaleH(92), ScaleH(5), SetCol(sc_ring, gcol, 230))
            DrawTextS(res.grade, "ARK_QTE_Huge", w * 0.5, gy, SetCol(sc_text, gcol, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.PopModelMatrix()
            DrawGlow(w * 0.5 + ox, gy + oy, ScaleH(150), SetCol(sc_glow, gcol, 60))
        end

        local verdict = res.success and "TRAITEMENT REUSSI" or "TRAITEMENT ECHOUE"
        DrawTextS(verdict, "ARK_QTE_Banner", w * 0.5, h * 0.52,
            SetCol(sc_text, res.success and COL_GREEN or COL_RED, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- stats staggerées (construites une fois dans FinishAll)
        local lines = self.ResultLines
        local ly = h * 0.60
        for i, line in ipairs(lines) do
            local lk = math.Clamp((el - 0.6 - i * 0.09) / 0.25, 0, 1)
            if lk > 0 then
                draw.SimpleText(line, "ARK_QTE_Info", w * 0.5 - ScaleH(90) + (1 - easeOutCubic(lk)) * ScaleH(40),
                    ly + (i - 1) * ScaleH(30), SetCol(sc_text, COL_TEXT, 255 * lk), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end

        if el > 1.4 then
            local pu = 0.55 + 0.45 * math.sin(clock * 5)
            draw.SimpleText("ESPACE / CLIC POUR CONTINUER", "ARK_QTE_Small", w * 0.5, h * 0.86,
                SetCol(sc_pip, COL_TEXT_DIM, 255 * pu), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ---------------- flash blanc ----------------
    if self.Flash > 0 then
        sc_flash.a = 90 * self.Flash
        surface.SetDrawColor(sc_flash)
        surface.DrawRect(0, 0, w, h)
    end

    -- ---------------- curseur custom ----------------
    if st ~= "results" then
        local mx, my = self:CursorPos()
        local clickK = 1
        if self.ClickClock then
            clickK = 1 - 0.3 * (1 - math.min((clock - self.ClickClock) / 0.15, 1))
        end
        local cr = ScaleH(10) * clickK
        DrawGlow(mx, my, ScaleH(20), SetCol(sc_glow, COL_ACCENT, 90))
        DrawRing(mx, my, cr, ScaleH(2), SetCol(sc_ring, COL_WHITE, 235))
        surface.SetDrawColor(COL_WHITE)
        local tick = ScaleH(5)
        surface.DrawRect(mx - cr - tick, my - 1, tick, 2)
        surface.DrawRect(mx + cr, my - 1, tick, 2)
        surface.DrawRect(mx - 1, my - cr - tick, 2, tick)
        surface.DrawRect(mx - 1, my + cr, 2, tick)
    end
end

-- ============================================================================
-- Intégration réseau (déclenchement par le serveur — voir server/sv_ark_qte.lua)
-- ============================================================================

net.Receive("ARK_QTE_Request", function()
    local token = net.ReadUInt(32)
    local raw = net.ReadString()
    local cfg = util.JSONToTable(raw) or {}
    cfg.onFinish = function(res)
        net.Start("ARK_QTE_Result")
        net.WriteUInt(token, 32)
        net.WriteBool(res.success)
        net.WriteBool(res.aborted)
        net.WriteString(res.grade)
        net.WriteUInt(math.max(0, math.min(res.score, 1000000)), 20)
        net.WriteFloat(res.precision)
        net.WriteUInt(res.perfects, 8)
        net.WriteUInt(res.goods, 8)
        net.WriteUInt(res.misses, 8)
        net.SendToServer()
    end
    ARK_QTE.Start(cfg)
end)

