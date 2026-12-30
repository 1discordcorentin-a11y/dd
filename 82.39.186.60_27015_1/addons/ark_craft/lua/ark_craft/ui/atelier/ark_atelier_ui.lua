-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/atelier/ark_atelier_ui.lua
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

-- ───────────────────────────────────────────────────────────────
-- Arkaïa — Atelier — l'écran de fabrication.
-- Géométrie : fractions du "stage" 16/9 (extraites du rendu HTML réel).
-- Commande : ark_atelier
-- ───────────────────────────────────────────────────────────────

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(232, 106, 90), Color(232, 221, 201), Color(240, 176, 160), Color(188, 214, 160),
    Color(138, 131, 117) }

ArkAtelier = ArkAtelier or {}
local L = ArkAtelier.Logic
local D = ArkAtelier.Data
local LAY = ArkAtelier.Layout

ArkAtelier.FX = true -- effets d'ambiance (braises, shimmer XP)

-- ---------------------------------------------------------------
-- Géométrie (fractions du stage — relevé du DOM réel @1920x1080)
-- ---------------------------------------------------------------
local GEO = {
    bg       = { 0.0539, 0.0000, 0.8922, 1.0000 }, -- ark_tab_Background
    title    = { 0.0932, 0.1667, 0.1088, 0.0639 }, -- Atelier.png
    close    = { 0.9055, 0.1588, 0.0167, 0.0296 },
    help     = { 0.8752, 0.2300, 0.0200, 0.0350 },
    panel    = { 0.6721, 0.2222, 0.2344, 0.5556 }, -- panneau_fond_statique
    name     = { 0.6892, 0.2407 },
    rarity   = { 0.6892, 0.2796 },
    statLbl  = { 0.6898, 0.3092 },
    statL    = { 0.6898, 0.3361 },
    statRx   = 0.8351,                              -- bord droit du stat de droite
    div1     = { 0.6892, 0.3254, 0.1703, 0.0018 },
    div2     = { 0.6892, 0.3708, 0.1703, 0.0018 },
    preview  = { 0.4219, 0.3630, 0.1562, 0.2776 },
    craftBtn = { 0.7395, 0.6819, 0.0990, 0.0398 },
    prog     = { 0.3438, 0.7020, 0.3130, 0.1231 }, -- progression_statique
    lvlCirc  = { 0.3669, 0.73889, 0.0422, 0.0741 }, -- slot_niveaux
    lvlLabel = { 0.4219, 0.7710 },
    xpRail   = { 0.4216, 0.7863, 0.2016, 0.0194 },
    xpFill   = { 0.42188, 0.78519, 0.20102, 0.01852 },
    xpTextRx = 0.6142,                              -- bord droit du "cur/req"
    rail     = { 0.3093, 0.3043, 0.0062, 0.4370 },
    thumbW   = 0.0057, thumbH = 0.0778,
    toast    = { 0.3471, 0.1850, 0.3057, 0.0472 },
    filterX0 = 0.0896, filterStep = 0.02712, filterY = 0.3010,
    filterW  = 0.0240, filterH = 0.0407,
}

local FILTERS = {
    { id = "ressources",     icon = "ark_atelier_f_ressources" },
    { id = "crafts_connus",  icon = "ark_atelier_f_crafts" },
    { id = "cat_materiaux",  icon = "ark_atelier_f_materiaux" },
    { id = "cat_hauts",      icon = "ark_atelier_f_hauts" },
    { id = "cat_bas",        icon = "ark_atelier_f_bas" },
    { id = "cat_bottesgants", icon = "ark_atelier_f_bottesgants" },
    { id = "cat_bagues",     icon = "ark_atelier_f_bagues" },
    { id = "cat_colliers",   icon = "ark_atelier_f_colliers" },
}

local GRID_COLS, GRID_ROWS = 4, 4

-- ---------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------
-- PAS DE `mips` SUR UNE ICONE D'INTERFACE.
--
-- Il a ete ajoute ici le jour ou les icones sont apparues « pixelisees ». Il a
-- reglé ce symptome-la et en a cree un pire : `mips` fait generer des niveaux
-- reduits, et le rendu en choisit un des que l'image est dessinee plus petite
-- que sa taille native — ce qui est TOUJOURS le cas dans une interface. Une
-- icone de 256 px affichee dans une case de 48 est alors tiree d'un niveau de
-- 64 px, puis reagrandie : c'est exactement le flou constate.
--
-- `smooth` seul filtre la reduction sans passer par un niveau intermediaire :
-- l'icone reste nette. C'est le reglage des interfaces, `mips` est celui des
-- surfaces du monde qu'on voit de loin.
local matCache = {}
local function M(path)
    if not matCache[path] then matCache[path] = Material(path, "smooth noclamp") end
    return matCache[path]
end
local function drawMat(path, x, y, w, h, col)
    local m = M(path)
    if m:IsError() then return end
    surface.SetMaterial(m)
    surface.SetDrawColor(col or color_white)
    surface.DrawTexturedRect(x, y, w, h)
end

-- stage courant (recalculé à chaque frame d'ouverture)
local SX, SY, SW, SH = 0, 0, 1, 1
local function X(f) return SX + f * SW end
local function Y(f) return SY + f * SH end
local function W(f) return f * SW end
local function H(f) return f * SH end
local function R(g) return X(g[1]), Y(g[2]), W(g[3]), H(g[4]) end
local FONT_LUT = {}
for _, _sz in ipairs({ 12, 14, 15, 16, 17, 18, 20, 24, 30, 40, 48, 110 }) do FONT_LUT[_sz] = "ArkAtelier_" .. _sz end
local function F(s) return FONT_LUT[s] or ArkAtelier.Font(s) end

-- LE CONTEXTE DU VOILE, ALLOUE UNE FOIS.
--
--  `cl_craft_overlay.lua` dessine dans le repere de l'ecran qui l'appelle : il
--  lui faut le stage et les helpers, pas une copie de la geometrie. Cette table
--  est reutilisee a chaque frame — la construire dans `Paint` serait une
--  allocation par frame, ce qu'OPTIMISATION.md §2 interdit.
local OV = { poste = "atelier", W = W, H = H, F = F }
local function OVCTX(mx, my)
    OV.SX, OV.SY, OV.SW, OV.SH = SX, SY, SW, SH
    OV.mx, OV.my = mx, my
    return OV
end
-- Interpolation cadre-indépendante (fluidité).
local function approach(cur, tgt, rate) return cur + (tgt - cur) * math.min(1, FrameTime() * rate) end
-- Easings (polish) : véloce à lire, aucune alloc.
local function easeOut(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) * (1 - t) end
local function easeOutBack(t)
    t = math.Clamp(t, 0, 1)
    local c1, c3 = 1.70158, 2.70158
    return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end

local SND = {
    open      = "arkaia/atelier/ark_atelier_ui_open.wav",         -- ouverture menu
    ambiance  = "arkaia/atelier/ark_atelier_ambiance.wav",        -- résonance d'ambiance (à l'ouverture)
    close     = "arkaia/atelier/ark_atelier_ui_close.wav",        -- fermeture menu
    tab       = "arkaia/atelier/ark_atelier_ui_tab.wav",          -- changement d'onglet/filtre
    hover     = "arkaia/atelier/ark_atelier_ui_hover.wav",        -- survol bouton/slot
    error     = "arkaia/atelier/ark_atelier_ui_error.wav",        -- ressources insuffisantes / action impossible
    drop      = "arkaia/atelier/ark_atelier_inv_drop.wav",        -- déposer une ressource dans une case
    remove    = "arkaia/atelier/ark_atelier_inv_remove.wav",      -- retirer une ressource
    addunit   = "arkaia/atelier/ark_atelier_inv_add.wav",         -- ajouter une unité à un stack
    equip     = "arkaia/atelier/ark_atelier_equip_place.wav",     -- déposer un équipement en B2
    recipe    = "arkaia/atelier/ark_atelier_recipe_fill.wav",     -- clic recette connue (auto-remplissage)
    success   = "arkaia/atelier/ark_atelier_craft_success.wav",   -- fabrication réussie
    upsuccess = "arkaia/atelier/ark_atelier_upgrade_success.wav", -- amélioration réussie
    upfail    = "arkaia/atelier/ark_atelier_upgrade_fail.wav",    -- amélioration échouée
    levelup   = "arkaia/atelier/ark_atelier_levelup.wav",         -- passage de niveau
    loop      = "arkaia/atelier/ark_atelier_craft_loop.wav",      -- boucle de fabrication (optionnel)
}

-- ---------------------------------------------------------------
-- État UI
-- ---------------------------------------------------------------
local UI = {
    frame = nil,
    openTime = 0,
    toast = nil,        -- { text, col, until }
    lastHint = nil,
    tooltip = nil,      -- { item, x, y, pinned }
    drag = nil,         -- { resId, icon, startX, startY, moving }
    result = nil,       -- { recipe, until }
    failpop = nil,      -- { rp, lost, kept, until }
    tuto = nil,         -- { page } | nil
    missFlash = {},     -- [invIndex] = untilTime (flash rouge recette manquante)
    lvlFlash = 0,
    embers = {},
    thumbDrag = nil,    -- offset du drag de la scrollbar
}

local WHITE_A = Color(255, 255, 255, 255)
local TMP = Color(255, 255, 255, 255)
local C_RECBG = Color(150, 150, 150)
local C_RECUP = Color(255, 200, 140, 230)
local C_RECNE = Color(205, 205, 205, 190)
-- Une recette verrouillee par le niveau : icone assombrie, niveau requis au coin.
local C_RECVER = Color(110, 110, 110, 150)
local C_VERROU = Color(255, 200, 110)
local C_MAXI  = Color(140, 140, 140, 160)
local C_GHOST = Color(255, 255, 255, 220)
-- Sprite additif rond (contenu de base HL2/GMod) : particules douces, pas de carrés.
local MAT_GLOW = Material("sprites/light_glow02_add")
local EMBERG = Color(255, 140, 60)      -- braise (RGB scalé par le fade, additif)
local SPARKG = Color(255, 200, 110)     -- étincelle (idem)
local VEIL   = Color(10, 8, 6, 90)      -- voile d'entrée (alpha animé)
local PULSE  = Color(255, 255, 255, 22) -- respiration bouton craft
local EMBER  = Color(255, 156, 66, 80)  -- braise (alpha animé)
local SPARK  = Color(255, 217, 138, 255)-- étincelle de célébration
local C_INCOMP = Color(220, 40, 40, 90) -- case en manque
local C_TUTOVEIL = Color(0, 0, 0, 140)  -- overlay tutoriel
local C_TGRIDF = Color(224, 138, 42, 71)
local C_TGRIDE = Color(255, 255, 255, 5)
local C_TNAVH = Color(224, 138, 42, 77)
local C_TNAV  = Color(224, 138, 42, 26)
local C_FAILBG = Color(28, 19, 16, 245)
local C_CLOSE = Color(220, 220, 220)
local C_HELPB = Color(0, 0, 0, 102)
local C_HELPBORD = Color(255, 255, 255, 90)
local C_LBL = Color(255, 255, 255, 255)
local C_LBLSH = Color(0, 0, 0, 112)
local C_TIPTITLE = Color(17, 17, 17)
local C_TIPTEXT = Color(17, 17, 17)
-- La fiche des cases de la grille : UNE table, que `ARK_CRAFT.FicheCase` ne
-- reecrit que quand la case survolee ou le stock change.
local FICHE_GRILLE = {}
local RARITY_COLORS = {
    ["Commun"] = Color(138, 138, 138),
    ["Rare"] = Color(63, 127, 214),
    ["Épique"] = Color(154, 79, 214),
    ["Légendaire"] = Color(224, 165, 42),
}
local KIND_TYPE = { raw = "Ressource brute", inter = "Matériau (Atelier)", forge = "Pièce (Forge)" }
local function resUtil(id)
    if D.UTIL and D.UTIL[id] then return D.UTIL[id] end
    local k = D.RESOURCES[id] and D.RESOURCES[id].kind
    if k == "forge" then return "Pièce forgée pour équipements et bijoux" end
    if k == "inter" then return "Matériau d’assemblage" end
    return "Ressource d’artisanat"
end
local COL = {
    text     = Color(214, 210, 198),
    textDim  = Color(214, 210, 198, 190),
    name     = Color(236, 236, 236),
    rarity   = Color(201, 194, 176),
    toast    = Color(239, 232, 212),
    toastOk  = Color(226, 244, 204),
    toastBad = Color(246, 210, 198),
    xpFill   = Color(203, 144, 63),
    btnLabel = Color(43, 32, 19),
    btnLabelDim = Color(43, 32, 19, 153),
    unknown  = Color(255, 255, 255, 107),
    qty      = Color(255, 255, 255),
    max      = Color(224, 165, 42),
    sel      = Color(255, 215, 94),
    selBg    = Color(255, 215, 94, 46),
    insuf    = Color(220, 50, 50, 217),
    insufBg  = Color(120, 20, 20, 64),
}

-- ---------------------------------------------------------------
-- Toast / hint
-- ---------------------------------------------------------------
local function showToast(ok, text, dur)
    UI.toast = { text = text, col = ok and COL.toastOk or COL.toastBad,
        shownAt = CurTime(), untilT = CurTime() + (dur or 1.6) }
end
local function showHint(msg, bad)
    if not msg then UI.lastHint = nil return end
    if msg == UI.lastHint then return end
    UI.lastHint = msg
    showToast(not bad, msg, 4.0) -- HINT_TOAST_MS = 4000
end

-- ---------------------------------------------------------------
-- Vérification recette (port de checkRecipe)
-- ---------------------------------------------------------------
local function checkRecipe()
    if UI.result then return end
    L.matched = L.FindMatch()
    local known = L.matched and L.discovered[L.matched.id]
    if L.matched and not known then
        showHint("Une réaction semble possible…", false)
    elseif L.matched and known then
        UI.lastHint = nil
    else
        local h = L.CraftHint()
        showHint(h and h.msg, h and h.bad)
    end
end

-- ---------------------------------------------------------------
-- Ouverture / fermeture
-- ---------------------------------------------------------------
local function closeMenu()
    if IsValid(UI.frame) then
        surface.PlaySound(SND.close)
        UI.frame:Remove()
    end
    UI.frame = nil
end

local function buildMenu()
    if IsValid(UI.frame) then UI.frame:Remove() end
    ArkAtelier.RebuildFonts()
    L.matched = nil
    ARK_CRAFT.RemettreLot("atelier")
    UI.openTime = CurTime()
    UI.toast, UI.lastHint, UI.tooltip, UI.drag, UI.result, UI.failpop = nil, nil, nil, nil, nil, nil
    UI.embers = {}
    UI.missFlash = {}
    UI.lvlFlash = 0
    UI.thumbDrag = nil
    UI.scrollVis = L.scrollRow          -- position de défilement lissée
    UI.xpVis = math.Clamp(L.xp.current / math.max(1, L.xp.required), 0, 1)
    UI.filterAmt = {}                   -- opacité lissée par filtre
    UI.hoverAmt = {}                    -- survol lissé par case

    local fr = vgui.Create("DFrame")
    UI.frame = fr
    fr:SetSize(ScrW(), ScrH())
    fr:SetPos(0, 0)
    fr:SetTitle("")
    fr:ShowCloseButton(false)
    fr:SetDraggable(false)
    fr:MakePopup()
    fr.startBlur = SysTime()

    -- LE TUTORIEL S'OUVRE SEUL A LA PREMIERE UTILISATION DU METIER, jamais
    -- ensuite. L'etat est en base, par personnage et par metier : ce n'est plus
    -- un cookie, qui vivait sur la machine et ne distinguait pas les
    -- personnages d'un meme joueur.
    --
    -- LE DELAI ATTEND LE SERVEUR. `ARK_Craft_Metiers` part a l'ouverture de
    -- l'ecran ; tant qu'il n'est pas arrive, `TutoVu` repond « vu » par
    -- prudence — mieux vaut l'ouvrir un instant plus tard que le remettre a un
    -- artisan qui l'a deja lu.
    timer.Simple(0.35, function()
        if not IsValid(fr) then return end
        if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.PeutEtreAuto("atelier") then
            if ARK_CRAFT.Overlay then ARK_CRAFT.Overlay.Ouvrir("atelier", "tuto") end
        end
    end)

    -- == memo par frame : liste inventaire + rects des cases (zéro realloc dans Paint/Think) ==
    local memoFrame, memoList, memoInv, memoCraft = -1, nil, nil, nil
    local function frameData()
        local fn = FrameNumber()
        if fn ~= memoFrame then
            memoFrame = fn
            SX, SY, SW, SH = ArkAtelier.StageRect()
            memoList = L.InvList()
            local maxRowClamp = math.max(0, math.ceil(#memoList / GRID_COLS) - GRID_ROWS)
            if L.scrollRow > maxRowClamp then L.scrollRow = maxRowClamp end
            memoInv, memoCraft = {}, {}
            for i, c in ipairs(LAY.invCells) do memoInv[i] = { X(c.x), Y(c.y), W(c.w), H(c.h) } end
            for i, c in ipairs(LAY.craftCells) do memoCraft[i] = { X(c.x), Y(c.y), W(c.w), H(c.h) } end
        end
        return memoList, memoInv, memoCraft
    end
    local function slotRects()
        local _, inv, craft = frameData()
        return inv, craft
    end
    local function hitRect(mx, my, r) return mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] end
    local function filterRect(i)
        return X(GEO.filterX0 + (i - 1) * GEO.filterStep), Y(GEO.filterY), W(GEO.filterW), H(GEO.filterH)
    end

    -- maxScrollRow (port)
    local function maxScrollRow()
        local list = frameData()
        return math.max(0, math.ceil(#list / GRID_COLS) - GRID_ROWS)
    end

    -- Rendu d'une case d'inventaire (contenu). ha = intensité de survol 0..1.
    local function drawInvSlot(rx, ry, rw, rh, it, listIdx, ha, now)
        drawMat("ark_atelier/ark_atelier_slot_inventaire_craft.png", rx, ry, rw, rh)
        if ha > 0.01 then
            draw.NoTexture()
            surface.SetDrawColor(255, 205, 120, 150 * ha)
            surface.DrawOutlinedRect(rx + rw * 0.03, ry + rh * 0.03, rw * 0.94, rh * 0.94, math.max(1, math.Round(2 * SW / 1920)))
        end
        if not it then return end
        local flash = UI.missFlash[listIdx] and UI.missFlash[listIdx] > now
        if it.kind == "res" then
            local res = D.RESOURCES[it.id]
            local left = L.AvailableQty(it.id)
            if res and res.iconSrc then drawMat(res.iconSrc, rx + rw * 0.14, ry + rh * 0.14, rw * 0.72, rh * 0.72) end
            draw.SimpleText(left, F(16), rx + rw * 0.93, ry + rh * 0.94, COL.qty, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            if left <= 0 then
                draw.RoundedBox(0, rx + rw * 0.06, ry + rh * 0.06, rw * 0.88, rh * 0.88, COL.insufBg)
                draw.NoTexture()
                surface.SetDrawColor(COL.insuf) surface.DrawOutlinedRect(rx + rw * 0.06, ry + rh * 0.06, rw * 0.88, rh * 0.88, 2)
            end
        elseif it.kind == "recipe" then
            local rec = L.RecipeById[it.id]
            drawMat("ark_atelier/ark_atelier_slot_inventaire_craft.png", rx, ry, rw, rh, C_RECBG)
            local tint = it.verrou and C_RECVER or (rec.upgrade and C_RECUP or C_RECNE)
            if rec.iconSrc then drawMat(rec.iconSrc, rx + rw * 0.14, ry + rh * 0.14, rw * 0.72, rh * 0.72, tint) end
            if it.verrou then
                draw.SimpleText("Niv. " .. tostring(it.requis or 1), F(14), rx + rw * 0.93, ry + rh * 0.94, C_VERROU, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            end
        else
            local e = L.EquipInfo[it.id]
            local isMax = (e.tier or 1) >= 4
            if e.iconSrc then drawMat(e.iconSrc, rx + rw * 0.14, ry + rh * 0.14, rw * 0.72, rh * 0.72, isMax and C_MAXI or color_white) end
            local badge = isMax and "MAX" or tostring(L.equipInv[it.id] or 0)
            draw.SimpleText(badge, F(16), rx + rw * 0.93, ry + rh * 0.94, isMax and COL.max or COL.qty, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end
        if UI.tooltip and UI.tooltip.pinned and UI.tooltip.listIndex == listIdx then
            draw.NoTexture()
            surface.SetDrawColor(COL.sel)
            surface.DrawOutlinedRect(rx + rw * 0.06, ry + rh * 0.06, rw * 0.88, rh * 0.88, math.max(1, math.Round(2 * SW / 1920)))
        end
        if flash then
            draw.NoTexture()
            surface.SetDrawColor(COL.insuf)
            surface.DrawOutlinedRect(rx + rw * 0.06, ry + rh * 0.06, rw * 0.88, rh * 0.88, 2)
        end
    end

    -- ============================================================
    -- PAINT (tout le rendu, ordre = calques HTML)
    -- ============================================================
    fr.Paint = function(s, w, h)
        SX, SY, SW, SH = ArkAtelier.StageRect()
        ArkAtelier.RebuildFonts()
        local now = CurTime()
        local ft = math.Clamp((now - UI.openTime) / 0.35, 0, 1) -- fondu d'entrée
        -- Lissages
        UI.scrollVis = approach(UI.scrollVis or L.scrollRow, L.scrollRow, 15)
        if math.abs(UI.scrollVis - L.scrollRow) < 0.004 then UI.scrollVis = L.scrollRow end
        UI.xpVis = approach(UI.xpVis or 0, math.Clamp(L.xp.current / math.max(1, L.xp.required), 0, 1), 9)

        -- fond : monde flouté + voile (équivalent du blur demandé)
        Derma_DrawBackgroundBlur(s, s.startBlur)
        VEIL.a = 90 * ft
        draw.RoundedBox(0, 0, 0, w, h, VEIL)

        surface.SetAlphaMultiplier(ft)

        -- fond du menu
        drawMat("ark_atelier/ark_tab_Background.png", R(GEO.bg))
        if ArkAtelier.FX then
            -- Foyer : halo chaud qui respire lentement (équivalent du forgeGlow HTML).
            local gp = 0.72 + 0.28 * math.sin(now * 0.9)
            local gw = W(0.40) * (0.96 + 0.04 * gp)
            local gh = gw * 0.62
            EMBERG.r, EMBERG.g, EMBERG.b = 90 * gp, 42 * gp, 14 * gp
            surface.SetMaterial(MAT_GLOW)
            surface.SetDrawColor(EMBERG)
            surface.DrawTexturedRect(X(0.52) - gw / 2, Y(0.60) - gh / 2, gw, gh)
        end
        -- titre
        drawMat("ark_atelier/ark_atelier_Atelier.png", R(GEO.title))

        -- Cascade d'entrée : chaque zone fond en décalé (gauche -> droite -> centre -> bas).
        local zL = ft * easeOut((now - UI.openTime - 0.02) / 0.30)
        local zR = ft * easeOut((now - UI.openTime - 0.10) / 0.30)
        local zC = ft * easeOut((now - UI.openTime - 0.18) / 0.30)
        local zB = ft * easeOut((now - UI.openTime - 0.26) / 0.30)
        surface.SetAlphaMultiplier(zL)

        -- ---- filtres (8) ----
        local mx, my = gui.MouseX(), gui.MouseY()
        for i, f in ipairs(FILTERS) do
            local fx, fy, fw, fh = filterRect(i)
            local active = L.currentFilter == f.id
            local hover = mx >= fx and mx <= fx + fw and my >= fy and my <= fy + fh
            local tgt = active and 1 or (hover and 0.70 or 0.45)
            UI.filterAmt[i] = approach(UI.filterAmt[i] or tgt, tgt, 12)
            drawMat("ark_atelier/ark_slot_filtre.png", fx, fy, fw, fh)
            WHITE_A.a = 255 * UI.filterAmt[i]
            drawMat("ark_atelier/icons/ui/" .. f.icon .. ".png", fx + fw * 0.09, fy + fh * 0.09, fw * 0.82, fh * 0.82, WHITE_A)
        end

        -- ---- inventaire : défilement fluide (position fractionnaire + scissor) ----
        local list, invR = frameData()
        local cellW, cellH = invR[1][3], invR[1][4]

        -- LA COLONNE NE MENT PAS. Tant que le serveur n'a pas dit ce que ce
        -- poste sait utiliser, on n'affiche RIEN plutot que tout le sac : une
        -- version precedente repondait « oui » par defaut, et l'Atelier montrait
        -- brievement du bronze renforce entre l'ouverture et l'arrivee du
        -- paquet. On dit ou on en est, et on attend.
        local msgCol = ARK_CRAFT.MessageColonne and ARK_CRAFT.MessageColonne("atelier")
        local colX = { invR[1][1], invR[2][1], invR[3][1], invR[4][1] }
        local rowTop = invR[1][2]
        local rowH = invR[5][2] - invR[1][2]
        local sv = UI.scrollVis
        local firstRow = math.floor(sv + 0.0001)
        local yShift = (sv - firstRow) * rowH
        local boxB = invR[13][2] + cellH
        render.SetScissorRect(math.floor(colX[1] - 2), math.floor(rowTop - 2),
            math.ceil(colX[4] + cellW + 2), math.ceil(boxB + 2), true)
        for srow = 0, 4 do
            local lrow = firstRow + srow
            local ry0 = rowTop + srow * rowH - yShift
            for col = 0, 3 do
                local listIdx = lrow * GRID_COLS + col + 1
                local it = list[listIdx]
                local rx = colX[col + 1]
                local hovTgt = (it and not (ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Actif()) and not (UI.drag and UI.drag.moving)
                    and mx >= rx and mx <= rx + cellW and my >= ry0 and my <= ry0 + cellH) and 1 or 0
                local ha = approach(UI.hoverAmt[listIdx] or 0, hovTgt, 16)
                if ha < 0.01 and hovTgt == 0 then UI.hoverAmt[listIdx] = nil else UI.hoverAmt[listIdx] = ha end
                drawInvSlot(rx, ry0 - ha * 3 * SW / 1920, cellW, cellH, it, listIdx, ha, now)
            end
        end
        render.SetScissorRect(0, 0, 0, 0, false)

        if msgCol then
            draw.SimpleText(msgCol, F(20), (colX[1] + colX[4] + cellW) / 2,
                rowTop + (boxB - rowTop) / 2, COL.textDim,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- ---- scrollbar ----
        drawMat("ark_atelier/ark_atelier_defilement_rail_statique.png", R(GEO.rail))
        local maxRow = maxScrollRow()
        local ratio = maxRow > 0 and math.Clamp(UI.scrollVis / maxRow, 0, 1) or 0
        local railX, railY, _, railH = R(GEO.rail)
        local thH = H(GEO.thumbH)
        local thY = railY + (railH - thH) * ratio
        local thHov = mx >= X(0.3096) - W(0.004) and mx <= X(0.3096) + W(GEO.thumbW) + W(0.004) and my >= thY and my <= thY + thH
        drawMat("ark_atelier/ark_atelier_defilement_curseur_dynamique.png", X(0.3096), thY, W(GEO.thumbW), thH, thHov and color_white or C_CLOSE)

        surface.SetAlphaMultiplier(zR)
        -- ---- panneau recette (fond D'ABORD : les cases 3x3 se dessinent dessus) ----
        drawMat("ark_atelier/ark_atelier_panneau_fond_statique.png", R(GEO.panel))

        -- ---- grille de craft (3x3) ----
        local _, craftR = slotRects()
        -- Le pont decide : ingredients, fabrication en cours, et NIVEAU du metier.
        local canCraft = L.CanCraft()
        for i = 1, 9 do
            local r = craftR[i]
            local rx, ry, rw, rh = r[1], r[2], r[3], r[4]
            local hovTgt = (not (ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Actif()) and mx >= rx and mx <= rx + rw and my >= ry and my <= ry + rh) and 1 or 0
            local ck = "c" .. i
            local ha = approach(UI.hoverAmt[ck] or 0, hovTgt, 16)
            if ha < 0.01 and hovTgt == 0 then UI.hoverAmt[ck] = nil else UI.hoverAmt[ck] = ha end
            if ha > 0.01 then ry = ry - ha * 3 * SW / 1920 end
            drawMat("ark_atelier/ark_atelier_slot_inventaire_craft.png", rx, ry, rw, rh)
            if ha > 0.01 then
                draw.NoTexture()
                surface.SetDrawColor(255, 205, 120, 150 * ha)
                surface.DrawOutlinedRect(rx + rw * 0.03, ry + rh * 0.03, rw * 0.94, rh * 0.94, math.max(1, math.Round(2 * SW / 1920)))
            end
            local c = L.grid[i]
            if c then
                if not ARK_CRAFT.CaseValide(c) then
                    -- Une case abimee ne dessine rien et ne plante pas. Aucune
                    -- recette ne peut lui correspondre, donc le bouton reste
                    -- desactive de lui-meme.
                    ARK_CRAFT.CaseSePlaindre("atelier/grille[" .. i .. "]", c)
                elseif c.equip then
                    local e = L.EquipInfo[ARK_CRAFT.CaseCleEquip(c)]
                    if e and e.iconSrc then
                        drawMat(e.iconSrc, rx + rw * 0.14, ry + rh * 0.14, rw * 0.72, rh * 0.72)
                    end
                    draw.SimpleText("T" .. (e and e.tier or 1), F(16), rx + rw * 0.93, ry + rh * 0.94, COL.qty, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                else
                    local n   = ARK_CRAFT.CaseQuantite(c)
                    local res = D.RESOURCES[c.res]
                    if res and res.iconSrc then
                        drawMat(res.iconSrc, rx + rw * 0.14, ry + rh * 0.14, rw * 0.72, rh * 0.72)
                    end
                    draw.SimpleText(n, F(16), rx + rw * 0.93, ry + rh * 0.94, COL.qty, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                    if (L.resources[c.res] or 0) < n then
                        draw.RoundedBox(0, rx + rw * 0.06, ry + rh * 0.06, rw * 0.88, rh * 0.88, C_INCOMP)
                        draw.NoTexture()
                        surface.SetDrawColor(COL.insuf)
                        surface.DrawOutlinedRect(rx + rw * 0.06, ry + rh * 0.06, rw * 0.88, rh * 0.88, 2)
                    end
                end
                if canCraft then
                    draw.NoTexture()
                    surface.SetDrawColor(255, 205, 90, 190 + 53 * math.sin(now * 3.7))
                    surface.DrawOutlinedRect(rx + rw * 0.06, ry + rh * 0.06, rw * 0.88, rh * 0.88, 2)
                end
            end
        end

        -- ---- panneau recette (textes ; le fond est déjà dessiné sous la grille) ----
        local known = L.matched and L.discovered[L.matched.id]
        local upgrade = L.IsUpgradeGrid()
        local nameTxt, rarityTxt, statLTxt, statRTxt = "????", "????", "???", "???"
        if L.matched and known then
            local r = L.matched
            nameTxt = ARK_CRAFT.NomAffichable(r)
            if upgrade then
                local base = L.EquipInfo[r.baseId]
                rarityTxt = (base and ARK_CRAFT.NomAffichable(base) or "") .. "  →  T" .. (r.tier or 1)
                local st = L.MasterySteps()
                local sB = math.Round((L.UPGRADE_RATES[r.tier] or 0) * 100)
                local sBon = st * 2
                local lB = math.Round((L.UPGRADE_FAIL_LOSS[r.tier] or 0) * 100)
                local lRed = st * 3
                statLTxt = "Réussite " .. sB .. (sBon > 0 and ("+" .. sBon .. "=" .. (sB + sBon)) or "") .. "%"
                statRTxt = "Perte " .. lB .. (lRed > 0 and ("−" .. lRed .. "=" .. math.max(0, lB - lRed)) or "") .. "%"
            else
                rarityTxt = r.rarity or ""
                statLTxt = r.statLeft or ""
                statRTxt = r.statRight or ""
            end
        end
        draw.SimpleText(nameTxt, F(40), X(GEO.name[1]), Y(GEO.name[2]), COL.name, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(rarityTxt, F(16), X(GEO.rarity[1]), Y(GEO.rarity[2]), COL.rarity, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        -- LE TIER ET LE NIVEAU REQUIS, a la suite de la rarete sur la meme
        -- ligne : la ligne « Statistique » est juste en dessous.
        if L.matched and known then
            local palTxt, palCol = ARK_CRAFT.LignePalier(L.matched.id, "atelier")
            if palTxt then
                surface.SetFont(F(16))
                local rw16 = surface.GetTextSize(rarityTxt)
                if rarityTxt ~= "" then palTxt = "·  " .. palTxt end
                draw.SimpleText(palTxt, F(16), X(GEO.rarity[1]) + rw16 + (rarityTxt ~= "" and W(0.006) or 0), Y(GEO.rarity[2]), palCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end
        draw.SimpleText("Statistique", F(16), X(GEO.statLbl[1]), Y(GEO.statLbl[2]), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        drawMat("ark_atelier/ark_atelier_separateur.png", R(GEO.div1))
        draw.SimpleText(statLTxt, F(16), X(GEO.statL[1]), Y(GEO.statL[2]), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(statRTxt, F(16), X(0.82395), Y(GEO.statL[2]), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        drawMat("ark_atelier/ark_atelier_separateur.png", R(GEO.div2))

        -- ---- bouton Fabriquer / Améliorer ----
        local bx, by, bw, bh = R(GEO.craftBtn)
        local bHover = mx >= bx and mx <= bx + bw and my >= by and my <= by + bh
        if bHover and not L.crafting then -- lift léger au survol
            local gw2, gh2 = bw * 0.02, bh * 0.06
            bx, by, bw, bh = bx - gw2 / 2, by - gh2 / 2, bw + gw2, bh + gh2
        end
        local bcol = 255
        if not canCraft then bcol = 140 elseif bHover then bcol = 255 end
        TMP.r, TMP.g, TMP.b, TMP.a = bcol, bcol, bcol, canCraft and 255 or 191
        drawMat("ark_atelier/ark_atelier_bouton_fabriquer_fond_normal.png", bx, by, bw, bh, TMP)
        -- respiration douce quand actif
        if canCraft and ArkAtelier.FX then
            local pulse = 0.5 + 0.5 * math.sin(now * (2 * math.pi / 1.7))
            PULSE.a = 22 * pulse
            draw.RoundedBox(0, bx, by, bw, bh, PULSE)
        end
        -- LE BOUTON DIT LE VERROU tant que le niveau manque : « Niveau 5 en
        -- Artisan requis — votre niveau : 3 ». Il redevient le geste a la
        -- montee de niveau.
        local geste = upgrade and "Améliorer" or "Fabriquer"
        local lbl = L.TexteBouton and L.TexteBouton(geste) or geste
        local lblF = (lbl == geste) and F(40) or ARK_CRAFT.PoliceQuiTient(F, lbl, bw * 0.94, 20, 12)
        local la = canCraft and 255 or 153
        C_LBLSH.a = math.floor(112 * la / 255)
        C_LBL.a = la
        local lsh = math.max(1, math.Round(4 * SW / 1920))
        draw.SimpleText(lbl, lblF, bx + bw / 2, by + bh / 2 + lsh, C_LBLSH, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(lbl, lblF, bx + bw / 2, by + bh / 2, C_LBL, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        if ARK_CRAFT.Overlay then
            local qx, qy, qw, qh = R(GEO.craftBtn)
            ARK_CRAFT.Overlay.Quantite(OVCTX(mx, my), "atelier", qx, qy, qw, qh,
                X(GEO.panel[1] + GEO.panel[3]))
        end

        -- LA BANDE DES CHANCES, au-dessus du bouton.
        --
        --  L'Atelier n'a pas de reglages : rien ne surplombe le bouton de ce
        --  cote du panneau. La bande n'en est pas moins RESERVEE — meme calcul
        --  que les deux autres postes, pour que les trois se ressemblent et
        --  qu'un element ajoute un jour au-dessus n'ait pas a redecouvrir le
        --  probleme.
        do
            local ctxOv = OVCTX(mx, my)
            -- L'Atelier n'a pas de reglages : on lui donne comme « bas » une
            -- hauteur de bande au-dessus du bouton. Le calcul reste le meme.
            local hautBouton = Y(GEO.craftBtn[2])
            local bx2, by2, bw2, bh2 = ARK_CRAFT.Overlay.BandeEtat(ctxOv,
                hautBouton - H(0.032), hautBouton,
                X(GEO.panel[1]) + W(0.010), W(GEO.panel[3]) - W(0.020))
            ARK_CRAFT.Overlay.LigneEtat(ctxOv, "atelier", bx2, by2, bw2, bh2, nil)
        end

        surface.SetAlphaMultiplier(zC)
        -- ---- aperçu central ----
        local pv = { R(GEO.preview) }
        if UI.result and UI.result.untilT > now then
            local rec = UI.result.recipe
            -- Célébration (port de fxCelebrate) : ondes de choc + étincelles, ~1s, derrière l'icône.
            local age = 2 - (UI.result.untilT - now)
            if ArkAtelier.FX and age < 1 then
                local fcx, fcy = pv[1] + pv[3] / 2, pv[2] + pv[4] * 0.45
                for k = 0, 1 do
                    local tw = age - k * 0.13
                    if tw > 0 and tw < 0.6 then
                        local prr = tw / 0.6
                        local rad = W(0.011) + prr * W(0.075)
                        local aa = 240 * (1 - prr)
                        surface.DrawCircle(fcx, fcy, rad, 255, 220, 150, aa)
                        surface.DrawCircle(fcx, fcy, math.max(1, rad - 1), 255, 238, 200, aa * 0.7)
                    end
                end
                local prr = math.min(1, age / 0.8)
                local ease = 1 - (1 - prr) * (1 - prr)
                local aa = 255 * (1 - prr)
                local f2 = aa / 255
                SPARKG.r = 255 * f2 SPARKG.g = 200 * f2 SPARKG.b = 110 * f2
                surface.SetMaterial(MAT_GLOW)
                surface.SetDrawColor(SPARKG)
                for i = 0, 23 do
                    local ang = math.pi * 2 * (i / 24) + i * 0.09
                    local dist = (52 + (i % 5) * 18) * SW / 1920 * ease
                    local sz = math.max(2, (4 + (i % 3) * 3) * SW / 1920)
                    local px2 = fcx + math.cos(ang) * dist
                    local py2 = fcy + math.sin(ang) * dist
                    surface.DrawTexturedRect(px2 - sz * 3, py2 - sz * 3, sz * 6, sz * 6)  -- halo
                    surface.DrawTexturedRect(px2 - sz * 1.2, py2 - sz * 1.2, sz * 2.4, sz * 2.4) -- coeur
                end
            end
            if rec.iconSrc then
                local side = math.min(pv[3] * 0.7, pv[4] * 0.82)
                side = side * (0.72 + 0.28 * easeOutBack((age) / 0.28)) -- pop d'apparition
                local rc = RARITY_COLORS[rec.rarity]
                if rc and ArkAtelier.FX then -- aura de rareté derrière le résultat
                    local ap = 0.75 + 0.25 * math.sin(now * 1.8)
                    EMBERG.r, EMBERG.g, EMBERG.b = rc.r * 0.55 * ap, rc.g * 0.55 * ap, rc.b * 0.55 * ap
                    surface.SetMaterial(MAT_GLOW)
                    surface.SetDrawColor(EMBERG)
                    local asz = side * 1.85
                    surface.DrawTexturedRect(pv[1] + pv[3] / 2 - asz / 2, pv[2] + pv[4] * 0.43 - asz / 2, asz, asz)
                end
                drawMat(rec.iconSrc, pv[1] + (pv[3] - side) / 2, pv[2] + (pv[4] * 0.86 - side) / 2, side, side)
            end
            draw.SimpleText(ARK_CRAFT.NomAffichable(rec), F(24), pv[1] + pv[3] / 2, pv[2] + pv[4] * 0.94, COL.name, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            if UI.result then UI.result = nil checkRecipe() end
            if L.matched and known and L.matched.iconSrc then
                local side = math.min(pv[3] * 0.7, pv[4] * 0.82)
                local rc = RARITY_COLORS[L.matched.rarity]
                if rc and ArkAtelier.FX then -- aura de rareté (HTML --aura)
                    local ap = 0.7 + 0.3 * math.sin(now * 1.6)
                    EMBERG.r, EMBERG.g, EMBERG.b = rc.r * 0.45 * ap, rc.g * 0.45 * ap, rc.b * 0.45 * ap
                    surface.SetMaterial(MAT_GLOW)
                    surface.SetDrawColor(EMBERG)
                    local asz = side * 1.8
                    surface.DrawTexturedRect(pv[1] + pv[3] / 2 - asz / 2, pv[2] + pv[4] / 2 - asz / 2, asz, asz)
                end
                -- flottement doux (HTML : float)
                local fy = math.sin(now * 1.3) * H(0.004)
                drawMat(L.matched.iconSrc, pv[1] + (pv[3] - side) / 2, pv[2] + (pv[4] - side) / 2 + fy, side, side)
            elseif not (ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Actif()) then
                -- "????" en vague (lente), comme le HTML
                surface.SetFont(F(110))
                local qw = surface.GetTextSize("?")
                local total = 4 * qw + 3 * W(0.004)
                local x0 = pv[1] + (pv[3] - total) / 2
                for i = 0, 3 do
                    local off = math.sin(now * 1.2 + i * 0.9) * H(0.012)
                    draw.SimpleText("?", F(110), x0 + i * (qw + W(0.004)), pv[2] + pv[4] * 0.42 + off, COL.unknown, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
        end

        surface.SetAlphaMultiplier(zB)
        -- ---- progression / niveau / XP ----
        drawMat("ark_atelier/ark_atelier_progression_statique.png", R(GEO.prog))
        local cx, cy, cw, ch = R(GEO.lvlCirc)
        local flash = UI.lvlFlash > now and (0.5 + 0.5 * math.sin(now * 18)) or 0
        drawMat("ark_atelier/ark_atelier_slot_niveaux.png", cx - cw * flash * 0.06, cy - ch * flash * 0.06,
            cw * (1 + flash * 0.12), ch * (1 + flash * 0.12))
        draw.SimpleText(L.xp.level, F(48), cx + cw / 2, cy + ch / 2, COL.name, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Niveaux", F(16), X(GEO.lvlLabel[1]), Y(GEO.lvlLabel[2]), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if UI.xpStrC ~= L.xp.current or UI.xpStrR ~= L.xp.required then
            UI.xpStr = L.xp.current .. "/" .. L.xp.required
            UI.xpStrC, UI.xpStrR = L.xp.current, L.xp.required
        end
        draw.SimpleText(UI.xpStr, F(16), X(0.59323), Y(GEO.lvlLabel[2]), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local railX, railY2, railW2, railH2 = R(GEO.xpRail)
        drawMat("ark_atelier/ark_atelier_barre_xp_rail_vide.png", railX, railY2, railW2, railH2)
        local fillH = H(GEO.xpFill[4])
        local fillW = W(GEO.xpFill[3]) * UI.xpVis
        if fillW > 0 then
            draw.NoTexture()
            surface.SetDrawColor(COL.xpFill)
            -- centré verticalement dans le rail (le CSS et le rect DOM divergent d'1-2 px)
            surface.DrawRect(X(GEO.xpFill[1]), railY2 + (railH2 - fillH) / 2, fillW, fillH)
        end
        -- Ligne de bord supérieure : posée PAR-DESSUS le remplissage, décalée d'un
        -- cheveu vers le haut (chevauchement du rendu HTML) pour rester visible.
        drawMat("ark_atelier/ark_atelier_barre_xp_top_line.png", railX, railY2 - math.max(1, math.Round(1.5 * SW / 1920)), railW2, railH2)

        surface.SetAlphaMultiplier(ft)
        -- ---- croix + aide ----
        local clx, cly, clw, clh = R(GEO.close)
        local clHover = mx >= clx and mx <= clx + clw and my >= cly and my <= cly + clh
        local ccs = W(21 / 1920)
        drawMat("ark_atelier/ark_atelier_fermer.png", clx + (clw - ccs) / 2, cly + (clh - ccs) / 2, ccs, ccs, clHover and color_white or C_CLOSE)
        local hx, hy, hw, hh = R(GEO.help)
        local hHover = mx >= hx and mx <= hx + hw and my >= hy and my <= hy + hh
        draw.RoundedBox(hw / 2, hx, hy, hw, hh, C_HELPBORD) -- anneau clair
        draw.RoundedBox(math.max(1, (hw - 2) / 2), hx + 1, hy + 1, hw - 2, hh - 2, C_HELPB)
        draw.SimpleText("?", F(18), hx + hw / 2, hy + hh / 2, hHover and COL.text or COL.textDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- LE CARNET, SOUS L'AIDE.
        --
        --  La pastille porte le nombre de pistes ouvertes plutot qu'une icone :
        --  c'est la seule information que le joueur veut d'un coup d'oeil, et
        --  elle lui dit aussi quand son carnet approche de la limite.
        -- LA PASTILLE DU CARNET N'EST PLUS DESSINEE : il n'y a plus de piste a
        -- suivre, toutes les recettes se lisent dans la liste (16 septembre 2026).

        -- ---- braises d'ambiance (foyer central) ----
        if ArkAtelier.FX then
            if #UI.embers < 16 then
                UI.embers[#UI.embers + 1] = { x = math.Rand(0.42, 0.62), y = math.Rand(0.62, 0.78), s = math.Rand(1, 2.6), v = math.Rand(0.010, 0.03), a = math.Rand(40, 110), born = now }
            end
            for _, e in ipairs(UI.embers) do
                local age = now - e.born
                local ey = e.y - e.v * age
                if ey < 0.40 then e.born = now e.y = math.Rand(0.66, 0.78) e.x = math.Rand(0.42, 0.62) ey = e.y end
                local fade = math.Clamp(1 - (e.y - ey) / 0.3, 0, 1)
                local f = (e.a * fade) / 255
                EMBERG.r = 255 * f EMBERG.g = 140 * f EMBERG.b = 60 * f
                surface.SetMaterial(MAT_GLOW)
                surface.SetDrawColor(EMBERG)
                local gs = math.max(3, e.s * SW / 1920 * 8)
                surface.DrawTexturedRect(X(e.x) - gs / 2, Y(ey) - gs / 2, gs, gs)
            end
        end

        -- ---- toast (haut centre) ----
        if UI.toast then
            if UI.toast.untilT < now then
                UI.toast = nil
                UI.lastHint = nil
            else
                local tx, ty, tw, th = R(GEO.toast)
                local aIn = easeOut((now - (UI.toast.shownAt or now)) / 0.16)
                local aOut = math.Clamp((UI.toast.untilT - now) / 0.22, 0, 1)
                local ta = math.min(aIn, aOut)
                surface.SetAlphaMultiplier(ft * ta)
                ty = ty - (1 - aIn) * H(0.012) -- petite descente à l'apparition
                drawMat("ark_atelier/ark_atelier_pop_up_craft.png", tx, ty, tw, th)
                draw.SimpleText(UI.toast.text, F(18), tx + tw / 2, ty + th / 2, UI.toast.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                surface.SetAlphaMultiplier(ft)
            end
        end

        -- ---- popup RP d'échec ----
        if UI.failpop then
            if UI.failpop.untilT < now then
                UI.failpop = nil
            else
                local fIn = easeOut((now - (UI.failpop.shownAt or now)) / 0.2)
                local fOut = math.Clamp((UI.failpop.untilT - now) / 0.3, 0, 1)
                surface.SetAlphaMultiplier(ft * math.min(fIn, fOut))
                local fw2 = W(0.21875)
                local fx = SX + SW / 2 - fw2 / 2
                local fy = Y(0.30) - (1 - fIn) * H(0.013)
                local lineH = H(0.026)
                local nLines = 2 + ((UI.failpop.foot or "") ~= "" and 1 or 0)
                             + (UI.failpop.lost ~= "" and 1 or 0) + (UI.failpop.kept ~= "" and 1 or 0)
                local fh2 = H(0.045) + nLines * lineH
                draw.RoundedBox(0, fx, fy, fw2, fh2, C_FAILBG)
                draw.NoTexture()
                surface.SetDrawColor(122, 42, 34) surface.DrawOutlinedRect(fx, fy, fw2, fh2, math.max(1, math.Round(2 * SW / 1920)))
                local cy2 = fy + H(0.022)
                draw.SimpleText(UI.failpop.title or "Échec de la fabrication", F(24), fx + fw2 / 2, cy2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                cy2 = cy2 + lineH * 1.3
                draw.SimpleText(UI.failpop.rp, F(18), fx + fw2 / 2, cy2, _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                cy2 = cy2 + lineH * 1.2
                if UI.failpop.lost ~= "" then
                    draw.SimpleText("Perdu : " .. UI.failpop.lost, F(16), fx + fw2 / 2, cy2, _CP[3], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    cy2 = cy2 + lineH
                end
                if UI.failpop.kept ~= "" then
                    draw.SimpleText("Conservé : " .. UI.failpop.kept, F(16), fx + fw2 / 2, cy2, _CP[4], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    cy2 = cy2 + lineH
                end
                if (UI.failpop.foot or "") ~= "" then
                    draw.SimpleText(UI.failpop.foot, F(15), fx + fw2 / 2, cy2, _CP[5], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                end
                surface.SetAlphaMultiplier(ft)
            end
        end

        -- ---- tooltip item (pop_up.png 289x126) ----
        if UI.tooltip and not (ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Actif()) then
            local tt = UI.tooltip
            surface.SetAlphaMultiplier(ft * easeOut((now - (tt.shownAt or now)) / 0.12))
            local tw2 = W(0.1505) -- 289/1920
            local th2 = tw2 * 126 / 289
            local gap = W(0.003)
            local tx = tt.sx + tt.swd + gap                       -- à droite du slot
            if tx + tw2 > SX + SW then tx = tt.sx - tw2 - gap end -- flip à gauche
            if tx < SX then tx = SX + gap end
            local ty = tt.sy + tt.shd * 0.5                       -- milieu vertical du slot
            if ty + th2 > SY + SH then ty = SY + SH - th2 - gap end
            if ty < SY then ty = SY + gap end
            drawMat("ark_atelier/ark_atelier_pop_up.png", tx, ty, tw2, th2)
            draw.SimpleText(tt.title, F(24), tx + tw2 * 0.0588, ty + th2 * 0.1508, C_TIPTITLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            if tt.rarity then
                draw.SimpleText(tt.rarity, F(20), tx + tw2 * 0.6055, ty + th2 * 0.1865,
                    RARITY_COLORS[tt.rarity] or C_TIPTITLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
            if tt.line2 then
                draw.SimpleText(tt.line2, F(16), tx + tw2 * 0.0657, ty + th2 * 0.3333, C_TIPTEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
            if tt.line3 then
                draw.SimpleText(tt.line3, F(16), tx + tw2 * 0.0657, ty + th2 * 0.5635, tt.col3 or C_TIPTEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
            surface.SetAlphaMultiplier(ft)
        end

        -- ---- fantôme de drag ----
        if UI.drag and UI.drag.moving and UI.drag.icon then
            local gs = W(0.028)
            drawMat(UI.drag.icon, mx - gs / 2, my - gs / 2, gs, gs, C_GHOST)
        end

        -- ---- tutoriel et carnet (par-dessus tout) ----
        --
        --  LE RENDU EST PARTAGE PAR LES TROIS ECRANS (`cl_craft_overlay.lua`).
        --  Ce n'est pas une fenetre : c'est ce meme `Paint`, a qui on passe la
        --  geometrie de l'Atelier. La carte s'affiche donc dans le repere du
        --  stage, a la bonne echelle, sans que rien ne soit duplique ici.
        --
        --  LE TUTORIEL MAISON QUI VIVAIT ICI EST PARTI. Il avait trois pages
        --  ecrites en dur et son etat tenait dans un `cookie` : local a la
        --  machine, donc jamais revu apres un changement de PC, et surtout
        --  jamais montre au SECOND personnage d'un meme joueur. Il est
        --  desormais par personnage et par metier, en base.
        if ARK_CRAFT.Overlay then
            ARK_CRAFT.Overlay.Dessiner(OVCTX(mx, my))
        end

        surface.SetAlphaMultiplier(1)
    end

    -- ============================================================
    -- SOURIS
    -- ============================================================
    fr.OnMousePressed = function(s, mc)
        local mx, my = gui.MouseX(), gui.MouseY()
        local now = CurTime()

        -- tuto : intercepte tout
        -- LE VOILE MANGE LE CLIC EN PREMIER. Tant qu'il est ouvert, rien de
        -- ce qui est dessous ne doit bouger : un clic manque deplacerait un
        -- ingredient sous la carte, et le joueur trouverait sa grille changee
        -- en la refermant.
        if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Actif() then
            ARK_CRAFT.Overlay.Clic(OVCTX(mx, my), mc)
            return
        end

        if mc ~= MOUSE_LEFT then return end

        -- croix
        local clx, cly, clw, clh = R(GEO.close)
        if hitRect(mx, my, { clx, cly, clw, clh }) then closeMenu() return end
        -- aide
        local hx, hy, hw, hh = R(GEO.help)
        if hitRect(mx, my, { hx, hy, hw, hh }) then
            if ARK_CRAFT.Overlay then ARK_CRAFT.Overlay.Ouvrir("atelier", "tuto") end
            surface.PlaySound(SND.tab)
            return
        end
        -- carnet

        -- filtres
        for i, f in ipairs(FILTERS) do
            local fx, fy, fw, fh = filterRect(i)
            if hitRect(mx, my, { fx, fy, fw, fh }) then
                if L.currentFilter ~= f.id then
                    L.currentFilter = f.id
                    L.scrollRow = 0
                    UI.tooltip = nil
                    surface.PlaySound(SND.tab)
                end
                return
            end
        end

        local qx, qy, qw, qh = R(GEO.craftBtn)
        if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.ClicQuantite(OVCTX(mx, my), "atelier",
                qx, qy, qw, qh, X(GEO.panel[1] + GEO.panel[3])) then
            surface.PlaySound(SND.tab)
            return
        end

        -- bouton craft
        local bx, by, bw, bh = R(GEO.craftBtn)
        if hitRect(mx, my, { bx, by, bw, bh }) then
            L.matched = L.FindMatch() -- source de vérité : la grille ACTUELLE (anti-dupe)
            -- On journalise AVANT le test : un clic qui n'envoie rien est
            -- justement celui qu'on cherche.
            if ARK_CRAFT.DiagClic then ARK_CRAFT.DiagClic("atelier", L) end
            -- LE SERVEUR TRANCHE. `L.matched` n'était que sa dernière réponse à
            -- une grille passée : s'en servir comme autorisation faisait avaler
            -- le clic en silence dès que l'aperçu manquait. Il ne prend rien
            -- quand la combinaison est fausse.
            local parti, motif = L.TenterCraft(function(res)
                    if res.ok then
                        surface.PlaySound(res.upgrade and SND.upsuccess or SND.success)
                        UI.result = { recipe = res.recipe, untilT = CurTime() + 2 }
                        L.matched = nil -- grille vide : aucun match (anti-dupe fenêtre 2s)
                        showToast(true, (res.upgrade and (res.first and "Amélioration découverte : " or "Amélioration réussie : ")
                            or (res.first and "Recette découverte : " or "Fabriqué : ")) .. ARK_CRAFT.NomAffichable(res.recipe)
                            .. ARK_CRAFT.SuffixeLot(res), (res.faits or 1) < (res.demande or 1) and 3.5 or nil)
                        if res.levelUp then UI.lvlFlash = CurTime() + 1.2 surface.PlaySound(SND.levelup) end
                    elseif res.etat == "rate" then
                        -- Le seul échec qui coûte : la recette était bonne, le
                        -- geste non. C'est là que le panneau des pertes a un sens.
                        surface.PlaySound(SND.upfail)
                        local titre, pied = ARK_CRAFT.MessageEchec(res.upgrade, res.technique)
                        UI.failpop = { title = titre, foot = pied,
                            rp = res.rp, lost = table.concat(res.lost, ", "),
                            kept = table.concat(res.kept, ", "), shownAt = CurTime(), untilT = CurTime() + 4 }
                        checkRecipe()
                    else
                        -- Tout le reste — rien ne correspond, ressources
                        -- manquantes, mauvais métier, sac trop lourd — se dit
                        -- avec les mots du serveur. AUCUN de ces refus ne nomme
                        -- une recette que le joueur n'a pas découverte.
                        surface.PlaySound(SND.upfail)
                        showToast(false, (isstring(res.rp) and res.rp ~= "") and res.rp or "Rien ne se produit.", 3.5)
                        checkRecipe()
                    end
                end)
            -- Un clic qui ne part pas se dit AUSSI. C'est ce silence qui a fait
            -- croire à un poste cassé.
            if not parti then
                surface.PlaySound(SND.upfail)
                showToast(false, motif, 2.5)
            end
            return
        end

        -- scrollbar (drag du curseur)
        local railX, railY, railW, railH = R(GEO.rail)
        if mx >= railX - W(0.004) and mx <= railX + railW + W(0.004) and my >= railY and my <= railY + railH then
            UI.thumbDrag = true
            return
        end

        -- grille de craft : clic = retirer 1
        local _, craftR = slotRects()
        for i = 1, 9 do
            if hitRect(mx, my, craftR[i]) then
                if L.RemoveFromCell(i) then
                    surface.PlaySound(SND.remove)
                    checkRecipe()
                end
                return
            end
        end

        -- inventaire : press = début drag potentiel / clic
        local list, invR = frameData()
        for i = 1, 16 do
            if hitRect(mx, my, invR[i]) then
                local it = list[L.scrollRow * GRID_COLS + i]
                if not it then UI.tooltip = nil return end
                if it.kind == "res" then
                    local res = D.RESOURCES[it.id]
                    UI.drag = { item = it, resId = it.id, icon = res and res.iconSrc, startX = mx, startY = my, moving = false, invIndex = i }
                else
                    UI.drag = { item = it, startX = mx, startY = my, invIndex = i }
                end
                return
            end
        end

        UI.tooltip = nil
    end

    fr.OnMouseReleased = function(s, mc)
        if mc ~= MOUSE_LEFT then return end
        UI.thumbDrag = nil
        local mx, my = gui.MouseX(), gui.MouseY()
        local drag = UI.drag
        UI.drag = nil
        if not drag then return end
        local it = drag.item

        if drag.moving and drag.resId then
            -- drop sur une case de craft
            local _, craftR = slotRects()
            for i = 1, 9 do
                if hitRect(mx, my, craftR[i]) then
                    local existed = L.grid[i] and L.grid[i].res == drag.resId
                    -- UN DEPOT REFUSE SE DIT. Sans ca, la piece revient au sac
                    -- et le joueur ne sait pas ce qu'on lui reproche.
                    local pose, motif = L.PlaceResource(i, drag.resId)
                    if pose then
                        surface.PlaySound(existed and SND.addunit or SND.drop)
                        checkRecipe()
                    elseif motif then
                        surface.PlaySound(SND.error)
                        showToast(false, motif, 2.5)
                    end
                    return
                end
            end
            return
        end

        -- clic simple (pas de mouvement) : selon le type d'item
        if not it then return end
        if it.kind == "res" then
            -- sélection + tooltip épinglé
            local res = D.RESOURCES[it.id]
            local r = select(1, slotRects())[drag.invIndex]
            UI.tooltip = {
                pinned = true, invIndex = drag.invIndex,
                listIndex = L.scrollRow * GRID_COLS + drag.invIndex, shownAt = CurTime(),
                sx = r[1], sy = r[2], swd = r[3], shd = r[4],
                title = res.label, rarity = res.rarity or "Commun",
                line2 = (ARK_CRAFT.LigneUtilisations and ARK_CRAFT.LigneUtilisations(it.id))
                    or ("Type : " .. (KIND_TYPE[res.kind] or "Ressource")),
                line3 = "Utilité : " .. resUtil(it.id),
            }
        elseif it.kind == "recipe" then
            local rec = L.RecipeById[it.id]
            local ok, missing = L.AutoPlace(rec)
            if ok then
                surface.PlaySound(SND.recipe)
                checkRecipe()
            else
                UI.missFlash[L.scrollRow * GRID_COLS + drag.invIndex] = CurTime() + 0.6
                surface.PlaySound(SND.error)
                showToast(false, "Ressources manquantes : " .. table.concat(missing or {}, ", "))
            end
        elseif it.kind == "equip" then
            local e = L.EquipInfo[it.id]
            if e and (e.tier or 1) >= 4 then
                surface.PlaySound(SND.error)
                showToast(false, ARK_CRAFT.NomAffichable(e) .. " est déjà au niveau maximal.")
            else
                local pose, motif = L.PlaceEquip(it.id)
                if pose then
                    surface.PlaySound(SND.equip)
                    checkRecipe()
                elseif motif then
                    surface.PlaySound(SND.error)
                    showToast(false, motif, 2.5)
                end
            end
        end
    end

    fr.OnMouseWheeled = function(s, delta)
        if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Molette(delta) then return true end
        if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Actif() then return true end
        local maxRow = maxScrollRow()
        local newRow = math.Clamp(L.scrollRow - delta, 0, maxRow)
        if newRow ~= L.scrollRow then
            L.scrollRow = newRow
            UI.tooltip = nil
        end
        return true
    end

    fr.Think = function(s)
        local mx, my = gui.MouseX(), gui.MouseY()
        -- drag : seuil de mouvement
        if UI.drag and UI.drag.resId and not UI.drag.moving then
            if math.abs(mx - UI.drag.startX) + math.abs(my - UI.drag.startY) > 6 then
                UI.drag.moving = true
                UI.tooltip = nil
            end
        end
        -- son de survol : joué quand la cible survolée change (filtres/bouton/cases/slots)
        do
            local key = nil
            for i = 1, #FILTERS do local fx, fy, fw, fh = filterRect(i)
                if mx >= fx and mx <= fx + fw and my >= fy and my <= fy + fh then key = "f" .. i break end end
            if not key then local bx, by, bw, bh = R(GEO.craftBtn)
                if mx >= bx and mx <= bx + bw and my >= by and my <= by + bh then key = "btn" end end
            if not key then local _, cR = slotRects()
                for i = 1, 9 do local r = cR[i]
                    if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then key = "c" .. i break end end end
            if not key and not (UI.drag and UI.drag.moving) then local list, invR = frameData()
                for i = 1, 16 do local r = invR[i]
                    if list[L.scrollRow * GRID_COLS + i] and mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then key = "i" .. i break end end end
            if key and key ~= UI.lastHoverKey and (CurTime() - (UI.lastHoverAt or 0)) > 0.05 then
                surface.PlaySound(SND.hover) UI.lastHoverAt = CurTime()
            end
            UI.lastHoverKey = key
        end
        -- drag scrollbar
        if UI.thumbDrag and input.IsMouseDown(MOUSE_LEFT) then
            local rx, ry, rw, rh = R(GEO.rail)
            local maxRow = maxScrollRow()
            if maxRow > 0 then
                local thH = H(GEO.thumbH)
                local ratio = math.Clamp((my - ry - thH / 2) / (rh - thH), 0, 1)
                local newRow = math.Round(ratio * maxRow)
                if newRow ~= L.scrollRow then L.scrollRow = newRow UI.tooltip = nil end
            end
        elseif UI.thumbDrag then
            UI.thumbDrag = nil
        end
        -- tooltip au survol (non épinglé) — cases de la grille, puis inventaire
        if not (ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Actif()) and not (UI.tooltip and UI.tooltip.pinned) and not (UI.drag and UI.drag.moving) then
            SX, SY, SW, SH = ArkAtelier.StageRect()
            local list, invR = frameData()
            local found = nil
            -- LES INGREDIENTS POSES SE LISENT AUSSI. Une recette cliquee remplit
            -- la grille, et l'icone seule ne dit pas quelle ressource manque :
            -- la case porte la fiche de la colonne, plus le stock face au besoin.
            -- La grille et la colonne ne se chevauchent pas : la boucle qui suit
            -- ne touche `found` que si la souris est sur une case de la colonne.
            if ARK_CRAFT.FicheCase then
                local _, craftR = slotRects()
                for i = 1, 9 do
                    local r = craftR[i]
                    if hitRect(mx, my, r) then
                        found = ARK_CRAFT.FicheCase(FICHE_GRILLE, i, L.grid[i], L.grid)
                        if found then
                            found.sx, found.sy, found.swd, found.shd = r[1], r[2], r[3], r[4]
                        end
                        break
                    end
                end
            end
            for i = 1, 16 do
                if hitRect(mx, my, invR[i]) then
                    local it = list[L.scrollRow * GRID_COLS + i]
                    if it then
                        local r = invR[i]
                        if it.kind == "res" then
                            local res = D.RESOURCES[it.id]
                            found = { invIndex = i, sx = r[1], sy = r[2], swd = r[3], shd = r[4], title = res.label,
                                rarity = res.rarity or "Commun",
                                line2 = (ARK_CRAFT.LigneUtilisations and ARK_CRAFT.LigneUtilisations(it.id))
                                    or ("Type : " .. (KIND_TYPE[res.kind] or "Ressource")),
                                line3 = "Utilité : " .. resUtil(it.id) }
                        elseif it.kind == "equip" then
                            local e = L.EquipInfo[it.id]
                            found = { invIndex = i, sx = r[1], sy = r[2], swd = r[3], shd = r[4], title = ARK_CRAFT.NomAffichable(e),
                                line2 = "Possédé : " .. (L.equipInv[it.id] or 0),
                                line3 = (e.tier or 1) >= 4 and "Niveau maximal" or "Cliquer pour préparer l’amélioration" }
                        elseif it.kind == "recipe" then
                            local rec = L.RecipeById[it.id]
                            local l2 = rec.upgrade and "Recette d’amélioration" or "Recette de fabrication"
                            if it.verrou then l2 = l2 .. " — niveau " .. tostring(it.requis or 1) .. " requis" end
                            found = { invIndex = i, sx = r[1], sy = r[2], swd = r[3], shd = r[4], title = ARK_CRAFT.NomAffichable(rec),
                                line2 = l2,
                                line3 = "Cliquer pour placer les ingrédients" }
                        end
                    end
                    break
                end
            end
            if found then
                if UI.tooltip and UI.tooltip.invIndex == found.invIndex and UI.tooltip.shownAt then
                    found.shownAt = UI.tooltip.shownAt
                else
                    found.shownAt = CurTime()
                end
            end
            UI.tooltip = found
        end
    end

    -- ── ÉCHAP FERME CET ÉCRAN ──────────────────────────────────────────────
    --
    --  Par la pile d'ÉCHAP d'`ark_ui`, qui est LE chemin du serveur. Le menu
    --  échap maison et la barre de menus interrogent tous les deux
    --  `ARK_EscapeCapture` avant de s'ouvrir : s'il y a preneur, ils s'effacent.
    --
    --  CE QUI NE MARCHAIT PAS. L'écran guettait `gui.IsGameUIVisible()`, c'est-
    --  à-dire le menu de PAUSE de Source. Or ce serveur ne l'ouvre jamais : il
    --  intercepte `OnPauseMenuShow` et affiche le sien à la place. La condition
    --  était donc toujours fausse, le contournement ne partait jamais, et ÉCHAP
    --  ouvrait le menu du serveur par-dessus l'atelier au lieu de le fermer.
    --
    --  Le dernier écran inscrit est le premier fermé : une fenêtre ouverte par-
    --  dessus celle-ci s'en va d'abord, et le second ÉCHAP ferme celle-ci.
    if ARK_UI and ARK_UI.PrendreEchap then
        -- ECHAP FERME LE VOILE AVANT L'ECRAN. Le tutoriel le dit lui-meme en
        -- bas de sa carte : sans cette garde, un joueur qui le referme se
        -- retrouve devant son etabli au lieu de son atelier.
        ARK_UI.PrendreEchap(fr, function()
            if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Echap() then return end
            closeMenu()
        end)
    end

    --  Le menu de pause de Source reste guetté en filet : il peut encore
    --  s'ouvrir par un autre chemin (une liaison de touche à part), et on ne
    --  veut pas d'un écran plein cadre coincé dessous.
    local oldThink = fr.Think
    fr.Think = function(s)
        if gui.IsGameUIVisible() and not gui.IsConsoleVisible() then
            if gui.HideGameMenu then gui.HideGameMenu() end
            closeMenu()
            return
        end
        oldThink(s)
    end
    fr.OnRemove = function() UI.frame = nil end

    checkRecipe()
    surface.PlaySound(SND.open)
    surface.PlaySound(SND.ambiance)
end

-- ---------------------------------------------------------------
-- Ouverture
-- ---------------------------------------------------------------
--
--  L'ÉCRAN S'OUVRE DEVANT L'ÉTABLI, PAS DEPUIS LA CONSOLE. Le prototype
--  l'ouvrait par une commande, de n'importe où : on fabriquait une armure en
--  pleine forêt. C'est maintenant l'entité du poste qui le demande, et le
--  serveur revérifie la présence du meuble à chaque fabrication.
-- L'ÉCRAN S'OUVRE DEVANT LE POSTE, PAS DEPUIS LA CONSOLE.
--
-- ET PAS DU TOUT SI LE PERSONNAGE N'A PAS ENCORE DE MÉTIER : on lui montre
-- d'abord les trois voies. C'est là que le choix se prend — devant l'établi,
-- pas dans un menu à part qu'on ne trouve jamais.
--
-- S'il a un métier qui n'est pas celui-ci, l'écran s'ouvre quand même : il peut
-- regarder, consulter ses recettes, voir ce que fait un forgeron. C'est la
-- FABRICATION que le serveur refuse, pas la curiosité.
--- Un mot au joueur, sans ouvrir de fenêtre.
---
--- `ARK_ShowLocalNotification`, ET SURTOUT PAS `ARK_SendNotification`. Les deux
--- existent, portent le même nom des deux côtés, et ne font pas du tout la même
--- chose :
---
---   serveur : ARK_SendNotification(joueur, titre, texte, type, duree)
---   client  : ARK_SendNotification(titre, texte, type, duree)  -> ENVOIE AU
---             SERVEUR, qui la renverra. Ce n'est pas un affichage.
---
--- Appeler la forme serveur depuis un écran client passe donc le joueur en
--- premier argument d'un `net.WriteString` — d'où le « string expected, got
--- userdata ». Et même sans ce plantage, ça ferait un aller-retour réseau pour
--- afficher trois mots chez soi.
local function notify(msg)
    if ARK_ShowLocalNotification then
        ARK_ShowLocalNotification("Artisanat", msg, "info", 3)
    else
        chat.AddText(Color(220, 180, 90), "[Artisanat] ", color_white, msg)
    end
end

hook.Add("ARK_Craft_Ouvrir", "ArkAtelier_Ouvrir", function(poste)
    if poste ~= "atelier" then return end
    if IsValid(UI.frame) then closeMenu() return end

    -- ON NE PROPOSE PAS UN CHOIX DÉFINITIF SUR UNE INFORMATION MANQUANTE.
    -- Tant que le serveur n'a pas dit ce qu'il en est, « pas de métier » et
    -- « je ne sais pas encore » se ressemblent — et se tromper coûterait à un
    -- joueur le métier qu'il a déjà.
    if not ARK_CRAFT.MetierConnu() then
        notify("Un instant, ta fiche arrive...")
        return
    end

    if not ARK_CRAFT.Metier() then
        hook.Run("ARK_Craft_MetierAChoisir", "atelier")
        return
    end

    buildMenu()
end)

--  Une porte de service pour les essais en jeu. Elle n'ouvre rien de plus que
--  ce que l'établi ouvre : le serveur refusera toute fabrication faite ailleurs
--  que devant un poste.
concommand.Add("ark_atelier_fx", function(_, _, args)
    ArkAtelier.FX = tobool(args[1])
    print("[ARK - Atelier] FX = " .. tostring(ArkAtelier.FX))
end)

-- Fermeture demandée par la veille : mort, poste disparu, ou éloignement.
hook.Add("ARK_Craft_Fermer", "ArkAtelier_Fermer", function()
    if IsValid(UI.frame) then UI.frame:Remove() end
end)

