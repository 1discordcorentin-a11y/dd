-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/forge/ark_forge_ui.lua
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
-- Arkaïa — Forge — UI Derma native (table paramétrique). Kit Atelier réutilisé.
-- Commande : ark_forge
-- ───────────────────────────────────────────────────────────────

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(232, 106, 90), Color(232, 221, 201), Color(240, 176, 160), Color(188, 214, 160) }

ArkForge = ArkForge or {}
local L = ArkForge.Logic
local D = ArkForge.Data

ArkForge.FX = true

-- ---------------- Géométrie (fractions du stage 16/9) ----------------
local GEO = {
    bg       = { 0.0539, 0.0000, 0.8922, 1.0000 },
    title    = { 0.093, 0.19 },              -- "Forge" en texte JANSINA
    -- L'AIDE ET LE CARNET VONT AVEC LA CROIX, PAS DANS LE PANNEAU.
    --
    --  Ils etaient a x 0.8752, y 0.2300 et 0.2720 — repris tels quels de
    --  l'Atelier, ou cette place est libre. A la Forge elle ne l'est PAS : le
    --  slot Huile occupe x 0.8622..0.8934, y 0.2435..0.2991. Les deux
    --  pastilles tombaient dessus, et celle du carnet affiche « - » quand
    --  aucune piste n'est ouverte : le coin ressemblait a deux boutons de
    --  quantite poses sur l'emplacement.
    --
    --  ON NE LES DESCEND PAS A DROITE DU SLOT : il reste 0.0131 du stage entre
    --  lui et le bord du panneau, une pastille en demande 0.0200. Le panneau de
    --  la Forge est plein — nom, rarete, deux emplacements, deux series de
    --  reglages, la progression et le bouton.
    --
    --  Leur place est avec les CONTROLES DE FENETRE. Ce ne sont pas des
    --  reglages de la recette : ils ouvrent et ferment des pages, comme la
    --  croix. On les aligne donc sur elle, a sa gauche, ou la bande est vide.
    help     = { 0.8290, 0.1620, 0.0200, 0.0280 },
    close    = { 0.9055, 0.1588, 0.0167, 0.0296 },
    panel    = { 0.6721, 0.2222, 0.2344, 0.5556 },
    name     = { 0.6892, 0.2407 },
    rarity   = { 0.6892, 0.2760 },
    equipA   = { 0.8122, 0.2435, 0.03125, 0.0556 }, -- slot Équipement
    equipB   = { 0.8622, 0.2435, 0.03125, 0.0556 }, -- slot Huile (bonus)
    sep1     = { 0.6892, 0.3120, 0.1980 }, -- séparateurs blancs 50 %
    sep2     = { 0.6892, 0.5700, 0.1980 },
    sep3     = { 0.6892, 0.6500, 0.1980 },
    prog     = { 0.3438, 0.7020, 0.3130, 0.1231 },
    lvlCirc  = { 0.3669, 0.73889, 0.0422, 0.0741 },
    lvlLabel = { 0.4219, 0.7710 },
    xpRail   = { 0.4216, 0.7863, 0.2016, 0.0194 },
    xpFill   = { 0.42188, 0.78519, 0.20102, 0.01852 },
    preview  = { 0.4219, 0.3630, 0.1562, 0.2776 },
    rail     = { 0.3093, 0.3043, 0.0062, 0.4370 },
    thumbW   = 0.0057, thumbH = 0.0778,
    toast    = { 0.3471, 0.1850, 0.3057, 0.0472 },
    craftBtn = { 0.7395, 0.7150, 0.0990, 0.0398 },
    filterX0 = 0.0896, filterStep = 0.02712, filterY = 0.3010, filterW = 0.0240, filterH = 0.0407,
    -- slots recette 2x2 : colonnes + lignes (80 px)
    slotW = 0.0417, slotH = 0.074,
    colL = 0.730, colR = 0.8066,
    rowA = 0.340, rowB = 0.450, -- Métal/Métal ; Combustible/Additif
    tempLabelY = 0.546, tempY = 0.588,
    workLabelY = 0.628, workY = 0.668,
    segLabelX = 0.6898, segPanelX = 0.6898, segPanelW = 0.1980,
}
-- inventaire : mêmes cases que l'Atelier (4x4)
local INV_COLX = { 0.08971, 0.14568, 0.20166, 0.25763 }
local INV_ROWY = { 0.34729, 0.44928, 0.55127, 0.65326 }
local INV_W, INV_H = 0.0474, 0.08704
local GRID_COLS, GRID_ROWS = 4, 4

local FILTERS = {
    { id = "ressources",    icon = "filtre_ressources",       label = "Ressources" },
    { id = "crafts_connus", icon = "filtre_recettes_connues", label = "Recettes" },
    { id = "alliages",      icon = "filtre_alliages",         label = "Alliages" },
    { id = "composants",    icon = "filtre_composants",       label = "Composants" },
    { id = "katanas",       icon = "filtre_katanas",          label = "Katanas" },
    { id = "armures",       icon = "filtre_armures",          label = "Armures" },
}
-- CES NOMS SONT CEUX DU POSTE, PAS CEUX DE L'ÉCRAN.
--
-- `sh_craft_stations` déclare `{ metal1, metal2, combustible, additif }`, plus
-- `equipement` et `bonus` : c'est le vocabulaire des recettes ET celui que le
-- pont lit pour construire la pose (`for _, nom in ipairs(P.slots) do
-- p.slots[nom] = L.slots[nom] end`).
--
-- L'écran avait dérivé vers l'anglais — `fuel`, `additive`, `equipment`,
-- `booster`. Le joueur posait donc son charbon dans `L.slots.fuel`, la case le
-- dessinait, et le pont allait chercher `L.slots.combustible` : VIDE. Le
-- combustible et l'additif tombaient avant même d'être encodés. Les
-- vingt-neuf recettes de la Forge en demandent un — la Forge entière était
-- donc impossible, sans un mot, et `piece_or` n'était que le cas signalé.
--
-- `equipement` et `bonus` avaient le défaut en miroir : posés sous le bon nom
-- par le pont, relus sous le mauvais par l'écran — jamais dessinés, jamais
-- retirables au clic droit.
--
-- Un banc compare maintenant ces clés à celles du poste : `banc_clic_bouton`.
local RECIPE_SLOTS = { "metal1", "metal2", "combustible", "additif" }
local SLOT_LABEL = { metal1 = "Métal", metal2 = "Métal", combustible = "Combustible", additif = "Additif" }

-- ---------------- Helpers ----------------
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
local function M(p) if not matCache[p] then matCache[p] = Material(p, "smooth noclamp") end return matCache[p] end
local function drawMat(p, x, y, w, h, col)
    local m = M(p); if m:IsError() then return end
    surface.SetMaterial(m); surface.SetDrawColor(col or color_white); surface.DrawTexturedRect(x, y, w, h)
end
local SX, SY, SW, SH = 0, 0, 1, 1
local function X(f) return SX + f * SW end
local function Y(f) return SY + f * SH end
local function W(f) return f * SW end
local function H(f) return f * SH end
local function R(g) return X(g[1]), Y(g[2]), W(g[3]), H(g[4]) end
local FONT_LUT = {}
for _, _s in ipairs({ 12, 14, 15, 16, 17, 18, 20, 24, 30, 40, 48, 110 }) do FONT_LUT[_s] = "ArkForge_" .. _s end
local function F(s) return FONT_LUT[s] or ArkForge.Font(s) end
local function approach(c, t, r) return c + (t - c) * math.min(1, FrameTime() * r) end

-- LE CONTEXTE DU VOILE, ALLOUE UNE FOIS.
--
--  Le tutoriel et le carnet sont dessines par `cl_craft_overlay.lua`, DANS ce
--  `Paint` : ils recoivent le stage et les helpers de cet ecran, et rendent
--  donc dans son repere, a son echelle. Construire cette table dans `Paint`
--  serait une allocation par frame (OPTIMISATION.md §2).
local OV = { poste = "forge", W = W, H = H, F = F }
local function OVCTX(mx, my)
    OV.SX, OV.SY, OV.SW, OV.SH = SX, SY, SW, SH
    OV.mx, OV.my = mx, my
    return OV
end

local SND = {
    open      = "arkaia/forge/ark_forge_ui_open.wav",   close  = "arkaia/forge/ark_forge_ui_close.wav",
    tab       = "arkaia/forge/ark_forge_ui_tab.wav",    hover  = "arkaia/forge/ark_forge_ui_hover.wav",
    error     = "arkaia/forge/ark_forge_ui_error.wav",  drop   = "arkaia/forge/ark_forge_inv_drop.wav",
    remove    = "arkaia/forge/ark_forge_inv_remove.wav", add   = "arkaia/forge/ark_forge_inv_add.wav",
    equip     = "arkaia/forge/ark_forge_equip_place.wav", recipe = "arkaia/forge/ark_forge_recipe_fill.wav",
    success   = "arkaia/forge/ark_forge_craft_success.wav",
    upsuccess = "arkaia/forge/ark_forge_upgrade_success.wav",
    upfail    = "arkaia/forge/ark_forge_upgrade_fail.wav", levelup = "arkaia/forge/ark_forge_levelup.wav",
}

local MAT_GLOW = Material("sprites/light_glow02_add")
local COL = {
    text = Color(214, 210, 198), textDim = Color(214, 210, 198, 190), name = Color(236, 236, 236),
    rarity = Color(201, 194, 176), toastOk = Color(226, 244, 204), toastBad = Color(246, 210, 198),
    xpFill = Color(203, 144, 63), qty = Color(255, 255, 255), unknown = Color(255, 255, 255, 107),
    sel = Color(255, 215, 94), insuf = Color(220, 50, 50, 217),
    slotLbl = Color(170, 160, 145), btnActive = Color(224, 138, 42), red = Color(210, 60, 40),
}
-- Le « ? » et la pastille du carnet : memes tons que les anneaux de l'Atelier,
-- pour que les trois postes se ressemblent la ou ils font la meme chose.
local C_OVBORD   = Color(255, 255, 255, 38)
local C_OVFOND   = Color(0, 0, 0, 102)
local C_OVACCENT = Color(255, 200, 140, 230)

local RARITY_COLORS = {
    ["Commun"] = Color(138, 138, 138), ["Rare"] = Color(63, 127, 214),
    ["Épique"] = Color(154, 79, 214), ["Légendaire"] = Color(224, 165, 42),
}
local C_HELPB = Color(0, 0, 0, 102)
local C_TIP = Color(196, 190, 176)
local C_TIPTX = Color(17, 17, 17)
-- La fiche des emplacements : UNE table, que `ARK_CRAFT.FicheCase` ne reecrit
-- que quand l'emplacement survole ou le stock change.
local FICHE_SLOT = {}
local C_GLOWMUT = Color(255, 140, 60)
local C_LBL = Color(255, 255, 255)
local C_LBLSH = Color(0, 0, 0, 130)
-- Les recettes de la liste : fabricable, ou verrouillee par le niveau.
local C_ICOREC = Color(205, 205, 205, 200)
local C_ICOVER = Color(110, 110, 110, 150)
local C_VERROU = Color(255, 200, 110)
local C_TAB = Color(255, 255, 255, 255)
local C_SLOTHOV = Color(255, 205, 120, 150)
local C_INSUFBG = Color(120, 20, 20, 90)
local C_VEIL = Color(10, 8, 6, 90)
local C_BTNBG = Color(26, 22, 18, 235)
local C_BTNBGH = Color(224, 138, 42, 60)
local C_BTNBGA = Color(224, 138, 42, 120)
local C_BTNBORD = Color(224, 138, 42, 150)
local C_BTNBORDD = Color(150, 140, 120, 90)
-- séparateurs + boutons segmentés (Température / Type de travail)
local C_SEP     = Color(255, 255, 255, 128)  -- traits blancs 50 %
local C_SEGBG   = Color(24, 22, 18, 235)     -- fond bouton
local C_SEGBGA  = Color(168, 115, 0, 36)     -- fond actif
local C_SEGBORD = Color(255, 255, 255, 204)  -- bord blanc par défaut
local C_SEGBORDH = Color(240, 196, 106)      -- bord survol
local C_SEGBORDA = Color(224, 165, 42)       -- bord actif (orange)
local C_SEGTX   = Color(255, 255, 255)

-- ---------------- État UI ----------------
local UI = {}

local function showToast(ok, text, dur)
    UI.toast = { text = text, col = ok and COL.toastOk or COL.toastBad, shownAt = CurTime(), untilT = CurTime() + (dur or 1.8) }
end

local function checkRecipe()
    if UI.result then return end
    L.matched = L.FindMatch()
end

-- ---------------- Ouverture / fermeture ----------------
local function closeMenu()
    if IsValid(UI.frame) then surface.PlaySound(SND.close) UI.frame:Remove() end
    UI.frame = nil
end

local function buildMenu()
    if IsValid(UI.frame) then UI.frame:Remove() end
    ArkForge.RebuildFonts()
    UI = { frame = nil, openTime = CurTime(), embers = {}, hoverAmt = {}, filterAmt = {},
        scrollVis = L.scrollRow, xpVis = math.Clamp(L.xp.current / math.max(1, L.xp.required), 0, 1) }
    L.matched = nil
    ARK_CRAFT.RemettreLot("forge")

    local fr = vgui.Create("DFrame")
    UI.frame = fr
    fr:SetSize(ScrW(), ScrH()); fr:SetPos(0, 0); fr:SetTitle(""); fr:ShowCloseButton(false)
    fr:SetDraggable(false); fr:MakePopup()
    fr.startBlur = SysTime()

    -- LE TUTORIEL S'OUVRE SEUL A LA PREMIERE UTILISATION DU METIER, et jamais
    -- ensuite : il reste sous le bouton « ? ». L'etat est en base, par
    -- personnage et par metier.
    --
    -- LE DELAI ATTEND LE SERVEUR : tant que `ARK_Craft_Metiers` n'est pas
    -- arrive, `TutoVu` repond « vu » par prudence.
    timer.Simple(0.35, function()
        if not IsValid(fr) then return end
        if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.PeutEtreAuto("forge") then
            if ARK_CRAFT.Overlay then ARK_CRAFT.Overlay.Ouvrir("forge", "tuto") end
        end
    end)

    -- ==== rects par frame ====
    local memoFrame, memoList, memoInv = -1, nil, nil
    -- Les 16 cases ne dependent que de la zone de l'ecran : refaites quand elle bouge,
    -- pas a chaque image (17 tables). Lecture seule : personne ne les modifie.
    local invSX, invSY, invSW, invSH
    local function frameData()
        local fn = FrameNumber()
        if fn ~= memoFrame then
            memoFrame = fn
            SX, SY, SW, SH = ArkForge.StageRect()
            memoList = L.InvList()
            local maxR = math.max(0, math.ceil(#memoList / GRID_COLS) - GRID_ROWS)
            if L.scrollRow > maxR then L.scrollRow = maxR end
            if not memoInv or SX ~= invSX or SY ~= invSY or SW ~= invSW or SH ~= invSH then
                invSX, invSY, invSW, invSH = SX, SY, SW, SH
                memoInv = {}
                for r = 1, 4 do for c = 1, 4 do
                    memoInv[(r - 1) * 4 + c] = { X(INV_COLX[c]), Y(INV_ROWY[r]), W(INV_W), H(INV_H) }
                end end
            end
        end
        return memoList, memoInv
    end
    local function hitRect(mx, my, r) return mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] end
    local function maxScrollRow() local l = frameData() return math.max(0, math.ceil(#l / GRID_COLS) - GRID_ROWS) end
    local function filterRect(i) return X(GEO.filterX0 + (i - 1) * GEO.filterStep), Y(GEO.filterY), W(GEO.filterW), H(GEO.filterH) end

    -- rects des slots recette (metal1, metal2, combustible, additif)
    local function recipeSlotRect(name)
        local sw, sh = W(GEO.slotW), H(GEO.slotH)
        if name == "metal1" then return X(GEO.colL), Y(GEO.rowA), sw, sh end
        if name == "metal2" then return X(GEO.colR), Y(GEO.rowA), sw, sh end
        if name == "combustible" then return X(GEO.colL), Y(GEO.rowB), sw, sh end
        if name == "additif" then return X(GEO.colR), Y(GEO.rowB), sw, sh end
    end
    -- boutons température / travail
    local function segRects(list, y)
        local n = #list
        local gap = W(0.01042) -- 20 px
        local totalW = W(GEO.segPanelW) - gap * (n - 1)
        local bw = totalW / n
        local bh = H(0.028)
        local rects = {}
        for i = 1, n do rects[i] = { X(GEO.segPanelX) + (i - 1) * (bw + gap), Y(y), bw, bh } end
        return rects, bh
    end
    local function tempRects() return segRects(D.TEMPERATURES, GEO.tempY) end
    local function workRects() return segRects(D.WORKS, GEO.workY) end

    -- ==== PAINT ====
    fr.Paint = function(s, w, h)
        SX, SY, SW, SH = ArkForge.StageRect()
        ArkForge.RebuildFonts()
        local now = CurTime()
        local ft = math.Clamp((now - UI.openTime) / 0.35, 0, 1)
        UI.scrollVis = approach(UI.scrollVis or L.scrollRow, L.scrollRow, 15)
        if math.abs(UI.scrollVis - L.scrollRow) < 0.004 then UI.scrollVis = L.scrollRow end
        UI.xpVis = approach(UI.xpVis or 0, math.Clamp(L.xp.current / math.max(1, L.xp.required), 0, 1), 9)
        local mx, my = gui.MouseX(), gui.MouseY()

        Derma_DrawBackgroundBlur(s, s.startBlur)
        C_VEIL.a = 90 * ft
        draw.RoundedBox(0, 0, 0, w, h, C_VEIL)
        surface.SetAlphaMultiplier(ft)

        drawMat("ark_forge/ark_forge_ark_tab_Background.png", R(GEO.bg))
        -- foyer rouge (chaleur) qui respire
        if ArkForge.FX then
            local gp = 0.72 + 0.28 * math.sin(now * 0.9)
            local gw = W(0.40) * (0.96 + 0.04 * gp)
            C_GLOWMUT.r, C_GLOWMUT.g, C_GLOWMUT.b = 120 * gp, 30 * gp, 16 * gp
            surface.SetMaterial(MAT_GLOW); surface.SetDrawColor(C_GLOWMUT)
            surface.DrawTexturedRect(X(0.52) - gw / 2, Y(0.58) - gw * 0.31, gw, gw * 0.62)
        end
        -- titre "Forge" (texte)
        C_LBLSH.a = 150 * ft
        draw.SimpleText("Forge", F(48), X(GEO.title[1]) + W(0.0015), Y(GEO.title[2]) + H(0.002), C_LBLSH, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Forge", F(48), X(GEO.title[1]), Y(GEO.title[2]), C_LBL, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- filtres (6)
        for i, f in ipairs(FILTERS) do
            local fx, fy, fw, fh = filterRect(i)
            local active = L.currentFilter == f.id
            local hover = mx >= fx and mx <= fx + fw and my >= fy and my <= fy + fh
            local tgt = active and 1 or (hover and 0.70 or 0.45)
            UI.filterAmt[i] = approach(UI.filterAmt[i] or tgt, tgt, 12)
            drawMat("ark_forge/ark_forge_ark_slot_filtre.png", fx, fy, fw, fh)
            C_TAB.a = 255 * UI.filterAmt[i]
            drawMat("ark_forge/icons_ui/ark_forge_" .. f.icon .. ".png", fx + fw * 0.09, fy + fh * 0.09, fw * 0.82, fh * 0.82, C_TAB)
        end

        -- inventaire (défilement fluide)
        local list, invR = frameData()
        local cellW, cellH = invR[1][3], invR[1][4]

        -- LA COLONNE NE MENT PAS. Tant que le serveur n'a pas dit ce que ce poste
        -- sait utiliser, on n'affiche RIEN plutot que tout le sac : repondre
        -- « oui » par defaut montrait des ressources d'un autre poste le temps
        -- que le paquet arrive.
        local msgCol = ARK_CRAFT.MessageColonne and ARK_CRAFT.MessageColonne("forge")
        -- Et le message d'un filtre de RECETTES vide : « Aucun craft connu
        -- dans cette categorie ». Sans lui, la colonne vide laisserait
        -- croire a un bug alors qu'elle dit la verite.
        if not msgCol and L.MessageListe then msgCol = L.MessageListe(list) end
        local colX = { invR[1][1], invR[2][1], invR[3][1], invR[4][1] }
        local rowTop, rowH = invR[1][2], invR[5][2] - invR[1][2]
        local sv = UI.scrollVis
        local firstRow = math.floor(sv + 0.0001)
        local yShift = (sv - firstRow) * rowH
        local boxB = invR[13][2] + cellH
        render.SetScissorRect(math.floor(colX[1] - 2), math.floor(rowTop - 2), math.ceil(colX[4] + cellW + 2), math.ceil(boxB + 2), true)
        for srow = 0, 4 do
            local lrow = firstRow + srow
            local ry0 = rowTop + srow * rowH - yShift
            for col = 0, 3 do
                local listIdx = lrow * GRID_COLS + col + 1
                local it = list[listIdx]
                local rx = colX[col + 1]
                local hovTgt = (it and mx >= rx and mx <= rx + cellW and my >= ry0 and my <= ry0 + cellH) and 1 or 0
                local ha = approach(UI.hoverAmt[listIdx] or 0, hovTgt, 16)
                if ha < 0.01 and hovTgt == 0 then UI.hoverAmt[listIdx] = nil else UI.hoverAmt[listIdx] = ha end
                local ry = ry0 - ha * 3 * SW / 1920
                drawMat("ark_forge/ark_forge_slot_inventaire_craft.png", rx, ry, cellW, cellH)
                if ha > 0.01 then
                    draw.NoTexture() C_SLOTHOV.a = 150 * ha
                    surface.SetDrawColor(C_SLOTHOV)
                    surface.DrawOutlinedRect(rx + cellW * 0.03, ry + cellH * 0.03, cellW * 0.94, cellH * 0.94, math.max(1, math.Round(2 * SW / 1920)))
                end
                if it then
                    if it.kind == "res" then
                        local info = L.Items[it.id]
                        if info and info.iconSrc then drawMat(info.iconSrc, rx + cellW * 0.14, ry + cellH * 0.14, cellW * 0.72, cellH * 0.72) end
                        draw.SimpleText(L.AvailableQty(it.id), F(16), rx + cellW * 0.93, ry + cellH * 0.94, COL.qty, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                    elseif it.kind == "recipe" then
                        local r = L.RecipeById[it.id]
                        local info = L.Items[r.output.id]
                        drawMat("ark_forge/ark_forge_slot_inventaire_craft.png", rx, ry, cellW, cellH, Color(150, 150, 150))
                        -- UNE RECETTE VERROUILLEE SE VOIT : icone assombrie et
                        -- le niveau requis dans le coin. Elle reste cliquable.
                        local teinte = it.verrou and C_ICOVER or C_ICOREC
                        if info and info.iconSrc then drawMat(info.iconSrc, rx + cellW * 0.14, ry + cellH * 0.14, cellW * 0.72, cellH * 0.72, teinte) end
                        if it.verrou then
                            draw.SimpleText("Niv. " .. tostring(it.requis or 1), F(14), rx + cellW * 0.93, ry + cellH * 0.94, C_VERROU, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                        end
                    else -- equip
                        local info = L.Items[it.id]
                        if info and info.iconSrc then drawMat(info.iconSrc, rx + cellW * 0.14, ry + cellH * 0.14, cellW * 0.72, cellH * 0.72) end
                        draw.SimpleText(L.equipInv[it.id] or 0, F(16), rx + cellW * 0.93, ry + cellH * 0.94, COL.qty, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                    end
                    if UI.tooltip and UI.tooltip.pinned and UI.tooltip.listIndex == listIdx then
                        draw.NoTexture() surface.SetDrawColor(COL.sel)
                        surface.DrawOutlinedRect(rx + cellW * 0.06, ry + cellH * 0.06, cellW * 0.88, cellH * 0.88, math.max(1, math.Round(2 * SW / 1920)))
                    end
                    if UI.missFlash and UI.missFlash > now then
                        draw.NoTexture() surface.SetDrawColor(COL.insuf)
                        surface.DrawOutlinedRect(rx + cellW * 0.06, ry + cellH * 0.06, cellW * 0.88, cellH * 0.88, 2)
                    end
                end
            end
        end
        render.SetScissorRect(0, 0, 0, 0, false)

        if msgCol then
            draw.SimpleText(msgCol, F(18), invR[1][1] + (invR[#invR][1] + cellW - invR[1][1]) / 2,
                invR[1][2] + (invR[#invR][2] + cellH - invR[1][2]) / 2, COL.textDim,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- scrollbar
        drawMat("ark_forge/ark_forge_defilement_rail_statique.png", R(GEO.rail))
        local maxRow = maxScrollRow()
        local ratio = maxRow > 0 and math.Clamp(UI.scrollVis / maxRow, 0, 1) or 0
        local rlx, rly, _, rlh = R(GEO.rail)
        local thH = H(GEO.thumbH)
        drawMat("ark_forge/ark_forge_defilement_curseur_dynamique.png", X(0.3096), rly + (rlh - thH) * ratio, W(GEO.thumbW), thH)

        -- panneau droit
        drawMat("ark_forge/ark_forge_panneau_fond_statique.png", R(GEO.panel))
        local upgrade = L.IsUpgrade()
        L.matched = L.FindMatch()
        local known = L.matched and L.discovered[L.matched.id]

        -- nom / rareté (aperçu recette connue seulement)
        local nameTxt, rarTxt, rarCol = "????", "???", COL.rarity
        if L.matched and known then
            local o = L.Items[L.matched.output.id]
            nameTxt = ARK_CRAFT.NomAffichable(L.matched)
            rarTxt = o and o.rarity or ""
            rarCol = RARITY_COLORS[rarTxt] or COL.rarity
        end
        draw.SimpleText(nameTxt, F(40), X(GEO.name[1]), Y(GEO.name[2]), COL.name, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(rarTxt, F(16), X(GEO.rarity[1]), Y(GEO.rarity[2]), rarCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        -- LE TIER ET LE NIVEAU REQUIS, sous la rarete : c'est ce qui dit au
        -- joueur quand il pourra fabriquer ce qu'il consulte.
        if L.matched and known then
            local palTxt, palCol = ARK_CRAFT.LignePalier(L.matched.id, "forge")
            if palTxt then
                draw.SimpleText(palTxt, F(16), X(GEO.rarity[1]), Y(GEO.rarity[2]) + H(0.026), palCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end

        -- helper de dessin d'un slot
        local function drawSlot(x, y, sw, sh, content, label, accept)
            drawMat("ark_forge/ark_forge_slot_inventaire_craft.png", x, y, sw, sh)
            local hov = mx >= x and mx <= x + sw and my >= y and my <= y + sh
            if hov and accept then
                draw.NoTexture() C_SLOTHOV.a = 150 surface.SetDrawColor(C_SLOTHOV)
                surface.DrawOutlinedRect(x + sw * 0.03, y + sh * 0.03, sw * 0.94, sh * 0.94, math.max(1, math.Round(2 * SW / 1920)))
            end
            if content then
                local info = L.Items[content.id]
                if info and info.iconSrc then drawMat(info.iconSrc, x + sw * 0.14, y + sh * 0.14, sw * 0.72, sh * 0.72) end
                if content.qty and content.qty > 1 or (content.qty and not content.equip) then
                    draw.SimpleText(content.qty, F(16), x + sw * 0.93, y + sh * 0.94, COL.qty, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                end
                if content.short then -- stock insuffisant
                    draw.RoundedBox(0, x + sw * 0.06, y + sh * 0.06, sw * 0.88, sh * 0.88, C_INSUFBG)
                end
            elseif label then
                draw.SimpleText(label, F(14), x + sw / 2, y + sh / 2, COL.slotLbl, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            return hov
        end

        -- 4 slots recette (2x2) + labels au-dessus
        for _, sn in ipairs(RECIPE_SLOTS) do
            local sx, sy, sw, sh = recipeSlotRect(sn)
            draw.SimpleText(SLOT_LABEL[sn], F(14), sx + sw / 2, sy - H(0.016), COL.slotLbl, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            local c = L.slots[sn]
            local content = nil
            if not ARK_CRAFT.CaseValide(c) then
                ARK_CRAFT.CaseSePlaindre("forge/slot:" .. tostring(sn), c)
            elseif c then
                local n = ARK_CRAFT.CaseQuantite(c)
                content = { id = c.res, qty = n, short = (L.resources[c.res] or 0) < n }
            end
            drawSlot(sx, sy, sw, sh, content, nil, true)
        end

        -- séparateurs blancs (50 %)
        do
            local st = math.max(1, math.Round(1.5 * SH / 1080))
            draw.NoTexture() surface.SetDrawColor(C_SEP)
            surface.DrawRect(X(GEO.sep1[1]), Y(GEO.sep1[2]), W(GEO.sep1[3]), st)
            surface.DrawRect(X(GEO.sep2[1]), Y(GEO.sep2[2]), W(GEO.sep2[3]), st)
            surface.DrawRect(X(GEO.sep3[1]), Y(GEO.sep3[2]), W(GEO.sep3[3]), st)
        end

        -- slots Équipement + Huile (toujours affichés)
        do
            local ex, ey, ew, eh = R(GEO.equipA)
            draw.SimpleText("Équipement", F(12), ex + ew / 2, ey - H(0.014), COL.slotLbl, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            local c = L.slots.equipement
            -- L'emplacement d'equipement : pas de quantite, et son catalogue est
            -- indexe par la cle d'ARTISANAT, pas par l'identifiant serveur.
            local contenuEquip = nil
            if not ARK_CRAFT.CaseValide(c) then
                ARK_CRAFT.CaseSePlaindre("forge/equipement", c)
            elseif c and c.equip then
                contenuEquip = { id = ARK_CRAFT.CaseCleEquip(c), equip = true }
            end
            drawSlot(ex, ey, ew, eh, contenuEquip, nil, true)
            local bx, by, bw, bh = R(GEO.equipB)
            draw.SimpleText("Huile", F(12), bx + bw / 2, by - H(0.014), COL.slotLbl, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            local b = L.slots.bonus
            -- L'huile est posee par le pont sous la forme { res, n }
            -- (`PlaceBooster`) : lire `b.id` laissait la case vide a l'ecran.
            drawSlot(bx, by, bw, bh, b and { id = b.res or b.id, qty = 1, equip = true } or nil, nil, true)
        end

        -- segmented buttons helper
        local function drawSeg(list, rects, bh, current, setLabelY, title)
            draw.SimpleText(title, F(16), X(GEO.segLabelX), Y(setLabelY), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            local bt = math.max(1, math.Round(1.5 * SW / 1920))
            for i, v in ipairs(list) do
                local r = rects[i]
                local sel = current == v
                local hov = mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4]
                draw.RoundedBox(0, r[1], r[2], r[3], r[4], sel and C_SEGBGA or C_SEGBG)
                draw.NoTexture()
                surface.SetDrawColor(sel and C_SEGBORDA or (hov and C_SEGBORDH or C_SEGBORD))
                surface.DrawOutlinedRect(r[1], r[2], r[3], r[4], bt)
                draw.SimpleText(v, F(15), r[1] + r[3] / 2, r[2] + r[4] / 2, C_SEGTX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        local tR, tBh = tempRects()
        drawSeg(D.TEMPERATURES, tR, tBh, L.temperature, GEO.tempLabelY, "Température")
        local wR, wBh = workRects()
        drawSeg(D.WORKS, wR, wBh, L.work, GEO.workLabelY, "Type de travail")

        -- bouton principal
        local bx, by, bw, bh = R(GEO.craftBtn)
        local canCraft = L.CanCraft()
        local bHover = mx >= bx and mx <= bx + bw and my >= by and my <= by + bh
        if bHover and canCraft then local gw = bw * 0.02 bx, by, bw, bh = bx - gw / 2, by - gw / 2, bw + gw, bh + gw end
        local bcol = canCraft and 255 or 140
        drawMat("ark_forge/ark_forge_bouton_fabriquer_fond_normal.png", bx, by, bw, bh, Color(bcol, bcol, bcol, canCraft and 255 or 191))
        -- LE BOUTON DIT LE VERROU : « Niveau 5 en Forgeron requis — votre
        -- niveau : 3 », en petit pour tenir sur le bouton, tant que le niveau
        -- manque. Il redevient « Tester » a la montee de niveau.
        local lbl = L.TexteBouton and L.TexteBouton("Tester") or "Tester"
        local lblF = (lbl == "Tester") and F(40) or ARK_CRAFT.PoliceQuiTient(F, lbl, bw * 0.94, 20, 12)
        C_LBLSH.a = canCraft and 130 or 80
        draw.SimpleText(lbl, lblF, bx + bw / 2, by + bh / 2 + math.max(1, math.Round(3 * SW / 1920)), C_LBLSH, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(lbl, lblF, bx + bw / 2, by + bh / 2, canCraft and C_LBL or Color(255, 255, 255, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        if ARK_CRAFT.Overlay then
            local qx, qy, qw, qh = R(GEO.craftBtn)
            ARK_CRAFT.Overlay.Quantite(OVCTX(mx, my), "forge", qx, qy, qw, qh,
                X(GEO.panel[1] + GEO.panel[3]))
        end

        -- ---- le detail des chances, ou le verrou de niveau ----
        --
        --  LE TAUX MAISON QUI VIVAIT ICI DISAIT FAUX. Il lisait
        --  `L.matched.chance`, une valeur de table cliente : elle ignorait la
        --  MAITRISE — le bonus s'appliquait bel et bien a la fabrication, mais
        --  le joueur ne le voyait nulle part et lisait un taux inferieur au
        --  sien. Le detail vient maintenant du serveur, du meme calcul que
        --  celui qui tranche.
        -- LA BANDE DES CHANCES : entre les derniers reglages et le bouton.
        --
        --  Elle etait posee a `by - H(0.022)`, une hauteur fixe qui ne savait
        --  rien de ce qu'il y avait au-dessus : elle tombait sur les boutons du
        --  type de travail. On la calcule ici depuis LES DEUX voisins, si bien
        --  qu'elle ne peut plus mordre sur eux — la place lui est donnee.
        do
            local ctxOv = OVCTX(mx, my)
            local bx2, by2, bw2, bh2 = ARK_CRAFT.Overlay.BandeEtat(ctxOv,
                wR[1][2] + wBh, Y(GEO.craftBtn[2]),
                X(GEO.segPanelX), W(GEO.segPanelW))
            ARK_CRAFT.Overlay.LigneEtat(ctxOv, "forge", bx2, by2, bw2, bh2, "Huile")
        end

        -- aperçu central
        local pv = { R(GEO.preview) }
        if UI.result and UI.result.untilT > now then
            local o = L.Items[UI.result.recipe.output.id]
            local age = 2 - (UI.result.untilT - now)
            if ArkForge.FX and age < 1 then
                local fcx, fcy = pv[1] + pv[3] / 2, pv[2] + pv[4] * 0.45
                for k = 0, 1 do
                    local tw = age - k * 0.13
                    if tw > 0 and tw < 0.6 then
                        local prr = tw / 0.6
                        surface.DrawCircle(fcx, fcy, W(0.011) + prr * W(0.075), 255, 150, 90, 240 * (1 - prr))
                    end
                end
                local prr = math.min(1, age / 0.8)
                C_GLOWMUT.r, C_GLOWMUT.g, C_GLOWMUT.b = 255 * (1 - prr), 180 * (1 - prr), 90 * (1 - prr)
                surface.SetMaterial(MAT_GLOW) surface.SetDrawColor(C_GLOWMUT)
                for i = 0, 19 do
                    local ang = math.pi * 2 * (i / 20) + i * 0.09
                    local dist = (52 + (i % 5) * 18) * SW / 1920 * (1 - (1 - prr) * (1 - prr))
                    local sz = math.max(2, (5 + (i % 3) * 3) * SW / 1920)
                    surface.DrawTexturedRect(fcx + math.cos(ang) * dist - sz * 3, fcy + math.sin(ang) * dist - sz * 3, sz * 6, sz * 6)
                end
            end
            if o and o.iconSrc then
                local side = math.min(pv[3] * 0.7, pv[4] * 0.82) * (0.72 + 0.28 * math.min(1, age / 0.28))
                drawMat(o.iconSrc, pv[1] + (pv[3] - side) / 2, pv[2] + (pv[4] * 0.86 - side) / 2, side, side)
            end
            draw.SimpleText(ARK_CRAFT.NomAffichable(UI.result.recipe), F(24), pv[1] + pv[3] / 2, pv[2] + pv[4] * 0.94, COL.name, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            if UI.result then UI.result = nil end
            if L.matched and known then
                local o = L.Items[L.matched.output.id]
                if o and o.iconSrc then
                    local side = math.min(pv[3] * 0.7, pv[4] * 0.82)
                    local fy = math.sin(now * 1.3) * H(0.004)
                    drawMat(o.iconSrc, pv[1] + (pv[3] - side) / 2, pv[2] + (pv[4] - side) / 2 + fy, side, side)
                end
            else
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

        -- progression / niveau / XP
        drawMat("ark_forge/ark_forge_progression_statique.png", R(GEO.prog))
        local cx, cy, cw, ch = R(GEO.lvlCirc)
        drawMat("ark_forge/ark_forge_slot_niveaux.png", cx, cy, cw, ch)
        draw.SimpleText(L.xp.level, F(48), cx + cw / 2, cy + ch / 2, COL.name, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Niveaux de Forge", F(16), X(GEO.lvlLabel[1]), Y(GEO.lvlLabel[2]), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if UI.xpStrC ~= L.xp.current or UI.xpStrR ~= L.xp.required then
            UI.xpStr = L.xp.current .. "/" .. L.xp.required
            UI.xpStrC, UI.xpStrR = L.xp.current, L.xp.required
        end
        draw.SimpleText(UI.xpStr, F(16), X(0.59323), Y(GEO.lvlLabel[2]), COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local rlx2, rly2, rlw2, rlh2 = R(GEO.xpRail)
        drawMat("ark_forge/ark_forge_barre_xp_rail_vide.png", rlx2, rly2, rlw2, rlh2)
        local fillH = H(GEO.xpFill[4])
        local fillW = W(GEO.xpFill[3]) * UI.xpVis
        if fillW > 0 then
            draw.NoTexture() surface.SetDrawColor(COL.xpFill)
            surface.DrawRect(X(GEO.xpFill[1]), rly2 + (rlh2 - fillH) / 2, fillW, fillH)
        end
        drawMat("ark_forge/ark_forge_barre_xp_top_line.png", rlx2, rly2 - math.max(1, math.Round(1.5 * SW / 1920)), rlw2, rlh2)

        -- croix
        local clx, cly, clw, clh = R(GEO.close)
        local clHov = mx >= clx and mx <= clx + clw and my >= cly and my <= cly + clh
        local ccs = W(21 / 1920)
        drawMat("ark_forge/ark_forge_fermer.png", clx + (clw - ccs) / 2, cly + (clh - ccs) / 2, ccs, ccs, clHov and color_white or Color(220, 220, 220))

        -- ---- aide et carnet ----
        --
        --  LE « ? » ROUVRE LE TUTORIEL, que le joueur a vu une fois a sa
        --  premiere visite. La pastille du dessous porte le nombre de pistes
        --  ouvertes : c'est la seule chose qu'il veut savoir d'un coup d'oeil,
        --  et elle l'avertit quand son carnet se remplit.
        local hx, hy, hw, hh = R(GEO.help)
        local hHov = mx >= hx and mx <= hx + hw and my >= hy and my <= hy + hh
        draw.RoundedBox(hw / 2, hx, hy, hw, hh, C_OVBORD)
        draw.RoundedBox(math.max(1, (hw - 2) / 2), hx + 1, hy + 1, hw - 2, hh - 2, C_OVFOND)
        draw.SimpleText("?", F(18), hx + hw / 2, hy + hh / 2,
            hHov and COL.text or Color(150, 143, 129), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- LA PASTILLE DU CARNET N'EST PLUS DESSINEE : il n'y a plus de piste a
        -- suivre, toutes les recettes se lisent dans la liste (16 septembre 2026).

        -- braises
        if ArkForge.FX then
            if #UI.embers < 14 then
                UI.embers[#UI.embers + 1] = { x = math.Rand(0.44, 0.60), y = math.Rand(0.62, 0.76), s = math.Rand(1, 2.4), v = math.Rand(0.010, 0.028), a = math.Rand(50, 120), born = now }
            end
            surface.SetMaterial(MAT_GLOW)
            for _, e in ipairs(UI.embers) do
                local age = now - e.born
                local ey = e.y - e.v * age
                if ey < 0.42 then e.born = now e.y = math.Rand(0.64, 0.76) e.x = math.Rand(0.44, 0.60) ey = e.y end
                local fade = math.Clamp(1 - (e.y - ey) / 0.28, 0, 1) * (e.a / 255)
                C_GLOWMUT.r, C_GLOWMUT.g, C_GLOWMUT.b = 255 * fade, 110 * fade, 40 * fade
                surface.SetDrawColor(C_GLOWMUT)
                local gs = math.max(3, e.s * SW / 1920 * 8)
                surface.DrawTexturedRect(X(e.x) - gs / 2, Y(ey) - gs / 2, gs, gs)
            end
        end

        -- toast
        if UI.toast then
            if UI.toast.untilT < now then UI.toast = nil
            else
                local tx, ty, tw, th = R(GEO.toast)
                local aIn = math.min(1, (now - UI.toast.shownAt) / 0.16)
                local aOut = math.Clamp((UI.toast.untilT - now) / 0.22, 0, 1)
                surface.SetAlphaMultiplier(ft * math.min(aIn, aOut))
                ty = ty - (1 - aIn) * H(0.012)
                drawMat("ark_forge/ark_forge_pop_up_craft.png", tx, ty, tw, th)
                draw.SimpleText(UI.toast.text, F(18), tx + tw / 2, ty + th / 2, UI.toast.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                surface.SetAlphaMultiplier(ft)
            end
        end

        -- failpop RP
        if UI.failpop then
            if UI.failpop.untilT < now then UI.failpop = nil
            else
                local fw2 = W(0.22)
                local fx = SX + SW / 2 - fw2 / 2
                local aIn = math.min(1, (now - UI.failpop.shownAt) / 0.2)
                surface.SetAlphaMultiplier(ft * aIn)
                local fy = Y(0.30) - (1 - aIn) * H(0.013)
                local lineH = H(0.026)
                local nL = 2 + (UI.failpop.lost ~= "" and 1 or 0) + (UI.failpop.kept ~= "" and 1 or 0)
                local fh2 = H(0.05) + nL * lineH
                draw.RoundedBox(0, fx, fy, fw2, fh2, C_BTNBG)
                draw.NoTexture() surface.SetDrawColor(122, 42, 34) surface.DrawOutlinedRect(fx, fy, fw2, fh2, math.max(1, math.Round(2 * SW / 1920)))
                local cy2 = fy + H(0.02)
                draw.SimpleText(UI.failpop.title or "Échec", F(24), fx + fw2 / 2, cy2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                cy2 = cy2 + lineH * 1.3
                draw.SimpleText(UI.failpop.rp, F(16), fx + fw2 / 2, cy2, _CP[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                cy2 = cy2 + lineH
                if UI.failpop.lost ~= "" then draw.SimpleText("Perdu : " .. UI.failpop.lost, F(15), fx + fw2 / 2, cy2, _CP[3], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) cy2 = cy2 + lineH end
                if UI.failpop.kept ~= "" then draw.SimpleText("Conservé : " .. UI.failpop.kept, F(15), fx + fw2 / 2, cy2, _CP[4], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
                surface.SetAlphaMultiplier(ft)
            end
        end

        -- tooltip
        if UI.tooltip then
            local tt = UI.tooltip
            local tw2 = W(0.1505)
            local th2 = tw2 * 126 / 289
            local gap = W(0.003)
            local tx = tt.sx + tt.swd + gap
            if tx + tw2 > SX + SW then tx = tt.sx - tw2 - gap end
            if tx < SX then tx = SX + gap end
            local ty = tt.sy + tt.shd * 0.5
            if ty + th2 > SY + SH then ty = SY + SH - th2 - gap end
            if ty < SY then ty = SY + gap end
            drawMat("ark_forge/ark_forge_pop_up.png", tx, ty, tw2, th2)
            draw.SimpleText(tt.title, F(24), tx + tw2 * 0.0588, ty + th2 * 0.1508, C_TIPTX, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            if tt.rarity then draw.SimpleText(tt.rarity, F(20), tx + tw2 * 0.6055, ty + th2 * 0.1865, RARITY_COLORS[tt.rarity] or C_TIPTX, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
            if tt.line2 then draw.SimpleText(tt.line2, F(16), tx + tw2 * 0.0657, ty + th2 * 0.3333, C_TIPTX, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
            if tt.line3 then draw.SimpleText(tt.line3, F(16), tx + tw2 * 0.0657, ty + th2 * 0.5635, tt.col3 or C_TIPTX, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
        end

        -- fantôme de drag
        if UI.drag and UI.drag.moving then
            local info = L.Items[UI.drag.id]
            if info and info.iconSrc then
                local gs = W(0.028)
                drawMat(info.iconSrc, mx - gs / 2, my - gs / 2, gs, gs, Color(255, 255, 255, 220))
            end
        end

        -- ---- tutoriel et carnet, par-dessus tout ----
        --
        --  EN DERNIER DANS LE `PAINT`, et volontairement : le voile assombrit
        --  tout ce qui precede. Le poser plus haut le ferait recouvrir par les
        --  infobulles et le fantome de glissement.
        if ARK_CRAFT.Overlay then
            ARK_CRAFT.Overlay.Dessiner(OVCTX(mx, my))
        end

        surface.SetAlphaMultiplier(1)
    end

    -- ==== SOURIS ====
    local function invAt(mx, my)
        local list, invR = frameData()
        for i = 1, 16 do if hitRect(mx, my, invR[i]) then return list[L.scrollRow * GRID_COLS + i], i end end
    end
    local function slotAt(mx, my) -- retourne nom du slot recette/equipement/bonus sous la souris
        for _, sn in ipairs(RECIPE_SLOTS) do local x, y, w2, h2 = recipeSlotRect(sn) if mx >= x and mx <= x + w2 and my >= y and my <= y + h2 then return sn end end
        local ex, ey, ew, eh = R(GEO.equipA) if mx >= ex and mx <= ex + ew and my >= ey and my <= ey + eh then return "equipement" end
        local bx, by, bw, bh = R(GEO.equipB) if mx >= bx and mx <= bx + bw and my >= by and my <= by + bh then return "bonus" end

    end

    fr.OnMousePressed = function(s, code)
        local mx, my = gui.MouseX(), gui.MouseY()
        -- LE VOILE MANGE LE CLIC EN PREMIER. Tant qu'il est ouvert, rien de ce
        -- qui est dessous ne bouge : un clic manque a cote de la carte
        -- deplacerait un ingredient, et le joueur trouverait sa pose changee en
        -- la refermant.
        if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Actif() then
            ARK_CRAFT.Overlay.Clic(OVCTX(mx, my), code)
            return
        end

        -- croix
        if hitRect(mx, my, { R(GEO.close) }) then closeMenu() return end
        -- aide
        if hitRect(mx, my, { R(GEO.help) }) then
            if ARK_CRAFT.Overlay then ARK_CRAFT.Overlay.Ouvrir("forge", "tuto") end
            surface.PlaySound(SND.tab)
            return
        end
        -- filtres
        for i, f in ipairs(FILTERS) do
            local fx, fy, fw, fh = filterRect(i)
            if mx >= fx and mx <= fx + fw and my >= fy and my <= fy + fh then
                if L.currentFilter ~= f.id then L.currentFilter = f.id L.scrollRow = 0 UI.tooltip = nil surface.PlaySound(SND.tab) end
                return
            end
        end
        -- température / travail
        -- LE REGLAGE FAIT PARTIE DE LA POSE. Il appelait `checkRecipe`, qui ne
        -- demande rien au serveur : changer la température ne redemandait donc
        -- jamais l'aperçu, et la table restait jugée sur son état d'avant.
        -- `Reevaluer` est ce qui interroge le serveur.
        local tR = tempRects()
        for i, v in ipairs(D.TEMPERATURES) do if hitRect(mx, my, tR[i]) then L.temperature = v surface.PlaySound(SND.tab) L.Reevaluer() return end end
        local wR = workRects()
        for i, v in ipairs(D.WORKS) do if hitRect(mx, my, wR[i]) then L.work = v surface.PlaySound(SND.tab) L.Reevaluer() return end end
        local qx, qy, qw, qh = R(GEO.craftBtn)
        if code == MOUSE_LEFT and ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.ClicQuantite(OVCTX(mx, my), "forge",
                qx, qy, qw, qh, X(GEO.panel[1] + GEO.panel[3])) then
            surface.PlaySound(SND.tab)
            return
        end
        -- bouton Forger/Améliorer
        local bx, by, bw, bh = R(GEO.craftBtn)
        if mx >= bx and mx <= bx + bw and my >= by and my <= by + bh then
            -- On journalise AVANT le test : un clic qui n'envoie rien est
            -- justement celui qu'on cherche.
            if ARK_CRAFT.DiagClic then ARK_CRAFT.DiagClic("forge", L) end
            -- LE SERVEUR TRANCHE. On envoie la pose telle qu'elle est posée ;
            -- s'il n'y a pas d'aperçu, ou s'il date, c'est lui qui le dira. Il
            -- ne prend rien quand la combinaison est fausse.
            local parti, motif = L.TenterCraft(function(res)
                    if res.ok then
                        surface.PlaySound(res.upgrade and SND.upsuccess or SND.success)
                        if res.levelUp then timer.Simple(0.35, function() surface.PlaySound(SND.levelup) end) end
                        UI.result = { recipe = res.recipe, untilT = CurTime() + 2 }
                        showToast(true, (res.upgrade and (res.first and "Amélioration découverte : " or "Amélioration réussie : ") or (res.first and "Recette découverte : " or "Forgé : ")) .. ARK_CRAFT.NomAffichable(res.recipe)
                            .. ARK_CRAFT.SuffixeLot(res), (res.faits or 1) < (res.demande or 1) and 3.5 or nil)
                    elseif res.etat == "rate" then
                        -- Le seul échec qui coûte : la recette était bonne, le
                        -- feu non. C'est là que le panneau des pertes a un sens.
                        surface.PlaySound(SND.upfail)
                        local titre, pied = ARK_CRAFT.MessageEchec(res.upgrade, res.technique)
                        UI.failpop = { title = titre, foot = pied, rp = res.rp, lost = table.concat(res.lost, ", "), kept = table.concat(res.kept, ", "), shownAt = CurTime(), untilT = CurTime() + 4 }
                    else
                        -- Tout le reste — rien ne correspond, ressources
                        -- manquantes, mauvais métier, sac trop lourd — se dit
                        -- avec les mots du serveur. AUCUN de ces refus ne
                        -- nomme une recette que le joueur n'a pas découverte.
                        surface.PlaySound(SND.error)
                        showToast(false, (isstring(res.rp) and res.rp ~= "") and res.rp or "Rien ne se produit.", 3.5)
                    end
                    checkRecipe()
                end)
            -- Un clic qui ne part pas se dit AUSSI. C'est ce silence qui a fait
            -- croire à un poste cassé.
            if not parti then
                surface.PlaySound(SND.error)
                showToast(false, motif, 2.5)
            end
            return
        end
        -- slot recette/equipement/bonus : clic
        local sn = slotAt(mx, my)
        if sn then
            if code == MOUSE_RIGHT then if L.slots[sn] then surface.PlaySound(SND.remove) end L.RemoveSlot(sn) checkRecipe()
            elseif code == MOUSE_LEFT then
                if sn == "bonus" then
                    if L.slots.bonus then L.RemoveSlot("bonus") surface.PlaySound(SND.remove)
                    else
                        local pose, motif = L.PlaceBooster()
                        if pose then surface.PlaySound(SND.equip)
                        elseif motif then surface.PlaySound(SND.error) showToast(false, motif, 2.5) end
                    end
                elseif sn == "equipement" then
                    if L.slots.equipement then L.RemoveSlot("equipement") surface.PlaySound(SND.remove) checkRecipe() end
                else -- +1 de la même matière déjà posée
                    local c = L.slots[sn]
                    if c then L.AddSlotQty(sn, 1) surface.PlaySound(SND.add) end
                end
                checkRecipe()
            end
            return
        end
        if code ~= MOUSE_LEFT then return end
        -- inventaire : début drag / pin
        local it, i = invAt(mx, my)
        if it then UI.drag = { item = it, id = it.id, kind = it.kind, invIndex = i, startX = mx, startY = my, moving = false } return end
        UI.tooltip = nil
    end

    fr.OnMouseReleased = function(s, code)
        if code ~= MOUSE_LEFT then return end
        local mx, my = gui.MouseX(), gui.MouseY()
        local d = UI.drag; UI.drag = nil
        if not d then return end
        if d.moving then
            -- drop sur un slot
            -- UN SEUL CHEMIN, ET IL PARLE. Les trois branches d'avant
            -- refusaient en silence : `manche_renforce` refuse sur l'Additif,
            -- le joueur voyait sa piece revenir sans savoir pourquoi.
            local sn = slotAt(mx, my)
            if sn then
                local pose, motif = L.Deposer(sn, d)
                if pose then
                    surface.PlaySound((sn == "equipement" or sn == "bonus")
                        and SND.equip or SND.drop)
                    checkRecipe()
                elseif motif then
                    surface.PlaySound(SND.error)
                    showToast(false, motif, 2.5)
                end
            end
            return
        end
        -- clic simple
        if d.kind == "recipe" then
            local r = L.RecipeById[d.id]
            local ok, missing = L.AutoPlace(r)
            if ok then surface.PlaySound(SND.recipe) checkRecipe()
            else UI.missFlash = CurTime() + 0.6 surface.PlaySound(SND.error) showToast(false, "Ressources manquantes : " .. table.concat(missing or {}, ", ")) end
        elseif d.kind == "equip" then
            -- Le raccourci au clic simple est un dépôt comme un autre : il dit
            -- pourquoi il n'aboutit pas.
            local pose, motif = L.PlaceEquip(d.id)
            if pose then surface.PlaySound(SND.equip) checkRecipe()
            elseif motif then surface.PlaySound(SND.error) showToast(false, motif, 2.5) end
        elseif d.kind == "res" then
            local info = L.Items[d.id]
            local list, invR = frameData()
            local r = invR[d.invIndex]
            UI.tooltip = { pinned = true, listIndex = L.scrollRow * GRID_COLS + d.invIndex,
                sx = r[1], sy = r[2], swd = r[3], shd = r[4], title = info.label, rarity = info.rarity,
                line2 = (ARK_CRAFT.LigneUtilisations and ARK_CRAFT.LigneUtilisations(d.id))
                    or ("Type : " .. info.type),
                line3 = "Utilité : " .. info.util }
        end
    end

    fr.OnMouseWheeled = function(s, delta)
        if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Molette(delta) then return true end
        if ARK_CRAFT.Overlay and ARK_CRAFT.Overlay.Actif() then return true end
        local mx, my = gui.MouseX(), gui.MouseY()
        local sn = slotAt(mx, my)
        if sn and (sn == "metal1" or sn == "metal2" or sn == "combustible" or sn == "additif") then
            L.AddSlotQty(sn, delta) surface.PlaySound(delta > 0 and SND.add or SND.remove) checkRecipe() return true
        end
        local maxRow = maxScrollRow()
        local nr = math.Clamp(L.scrollRow - delta, 0, maxRow)
        if nr ~= L.scrollRow then L.scrollRow = nr UI.tooltip = nil end
        return true
    end

    fr.Think = function(s)
        local mx, my = gui.MouseX(), gui.MouseY()
        if UI.drag and not UI.drag.moving then
            if math.abs(mx - UI.drag.startX) + math.abs(my - UI.drag.startY) > 6 then UI.drag.moving = true UI.tooltip = nil end
        end
        if not (UI.tooltip and UI.tooltip.pinned) and not (UI.drag and UI.drag.moving) then
            SX, SY, SW, SH = ArkForge.StageRect()
            local it, i = invAt(mx, my)
            local found
            if it then
                local list, invR = frameData()
                local r = invR[i]
                if it.kind == "res" then
                    local info = L.Items[it.id]
                    found = { sx = r[1], sy = r[2], swd = r[3], shd = r[4], listIndex = L.scrollRow * GRID_COLS + i, title = info.label, rarity = info.rarity,
                        line2 = (ARK_CRAFT.LigneUtilisations and ARK_CRAFT.LigneUtilisations(it.id))
                            or ("Type : " .. info.type),
                        line3 = "Utilité : " .. info.util }
                elseif it.kind == "equip" then
                    local info = L.Items[it.id]
                    found = { sx = r[1], sy = r[2], swd = r[3], shd = r[4], title = info.label, rarity = info.rarity, line2 = "Type : " .. info.type, line3 = "Cliquer pour placer dans Équipement" }
                elseif it.kind == "recipe" then
                    local rr = L.RecipeById[it.id]
                    local l2 = rr.upgrade and "Amélioration" or "Fabrication"
                    if it.verrou then l2 = l2 .. " — niveau " .. tostring(it.requis or 1) .. " requis" end
                    found = { sx = r[1], sy = r[2], swd = r[3], shd = r[4], title = ARK_CRAFT.NomAffichable(rr), line2 = l2, line3 = "Cliquer pour consulter" }
                end
            end
            -- LES EMPLACEMENTS REMPLIS SE LISENT AUSSI. Une recette cliquee les
            -- remplit, et l'icone seule ne dit pas quelle matiere manque.
            if not found and ARK_CRAFT.FicheCase then
                local sn = slotAt(mx, my)
                if sn and L.slots[sn] then
                    found = ARK_CRAFT.FicheCase(FICHE_SLOT, sn, L.slots[sn], L.slots)
                    if found then
                        if sn == "equipement" then found.sx, found.sy, found.swd, found.shd = R(GEO.equipA)
                        elseif sn == "bonus" then found.sx, found.sy, found.swd, found.shd = R(GEO.equipB)
                        else found.sx, found.sy, found.swd, found.shd = recipeSlotRect(sn) end
                    end
                end
            end
            UI.tooltip = found
        end

        -- son de survol (edge-detect, throttlé)
        SX, SY, SW, SH = ArkForge.StageRect()
        local key
        for i = 1, #FILTERS do local fx, fy, fw, fh = filterRect(i) if mx >= fx and mx <= fx + fw and my >= fy and my <= fy + fh then key = "f" .. i break end end
        if not key then local sn = slotAt(mx, my) if sn then key = "s_" .. sn end end
        if not key then local it, ii = invAt(mx, my) if it then key = "inv" .. ii end end
        if not key then local tR = tempRects() for i = 1, #tR do if hitRect(mx, my, tR[i]) then key = "t" .. i break end end end
        if not key then local wR = workRects() for i = 1, #wR do if hitRect(mx, my, wR[i]) then key = "w" .. i break end end end
        if not key then local bx, by, bw, bh = R(GEO.craftBtn) if mx >= bx and mx <= bx + bw and my >= by and my <= by + bh then key = "btn" end end
        local nowT = CurTime()
        if key and key ~= UI.hoverKey and nowT - (UI.hoverT or 0) > 0.05 then surface.PlaySound(SND.hover) UI.hoverT = nowT end
        UI.hoverKey = key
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
        -- ECHAP FERME LE VOILE AVANT L'ECRAN, comme la carte l'annonce en bas.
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
end

-- L'ÉCRAN S'OUVRE DEVANT LE POSTE, PAS DEPUIS LA CONSOLE. Le prototype
-- l'ouvrait par une commande, de n'importe où : on forgeait en pleine forêt.
-- C'est maintenant l'entité qui le demande, et le serveur revérifie la présence
-- du poste à chaque fabrication.
--
-- La commande a disparu pour une seconde raison : `ark_forge` était DÉJÀ le nom d'un
-- addon de ce serveur.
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

hook.Add("ARK_Craft_Ouvrir", "ArkForge_Ouvrir", function(poste)
    if poste ~= "forge" then return end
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
        hook.Run("ARK_Craft_MetierAChoisir", "forge")
        return
    end

    buildMenu()
end)

concommand.Add("ark_forge_fx", function(_, _, a) ArkForge.FX = tobool(a[1]) print("[ARK - Forge] FX = " .. tostring(ArkForge.FX)) end)

-- Fermeture demandée par la veille : mort, poste disparu, ou éloignement.
hook.Add("ARK_Craft_Fermer", "ArkForge_Fermer", function()
    if IsValid(UI.frame) then UI.frame:Remove() end
end)

