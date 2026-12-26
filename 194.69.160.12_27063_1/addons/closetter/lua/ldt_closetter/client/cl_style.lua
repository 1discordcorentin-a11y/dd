-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/client/cl_style.lua
--[[----------------------------------------------------------------------------
    LBDH : outils de dessin de l'armoire. Montserrat (la police du serveur),
    formes aux bords adoucis (maillages à frange d'un pixel, comme le HUD de
    capture), rendu du soldat dans un panneau, lignes de réglage « ‹ valeur › ».
------------------------------------------------------------------------------]]

local A = {}
LDT_Closetter.Arm = A

local H = function() return ScrH() end
function A.S(v) return math.max(1, math.Round(v * H() / 1080)) end
local S = A.S

A.C = {
    fond = Color(22, 22, 27, 252), bandeau = Color(27, 27, 33), panel = Color(32, 32, 38), panel2 = Color(40, 40, 47),
    survol = Color(48, 48, 56), ligne = Color(255, 255, 255, 14), texte = Color(236, 234, 229), dim = Color(164, 162, 156),
    mute = Color(112, 110, 105), or_ = Color(210, 160, 50), orClair = Color(226, 182, 80), surOr = Color(26, 22, 14),
    rouge = Color(214, 88, 76), tuile = Color(31, 31, 38), verre = Color(255, 255, 255, 10), verre2 = Color(255, 255, 255, 20),
    tuileOr = Color(44, 38, 26), voile = Color(10, 10, 13, 235), boite = Color(24, 24, 29, 240),
}
local C = A.C

-- Montserrat Medium et SemiBold, livrées par l'addon (resource/fonts, montserrat_*.ttf,
-- licence OFL). Pas les « LBDH Montserrat » du pack : leurs avances de glyphes sont
-- fausses à petite taille (« Fusil ier », « Coi ffure »), ni « Montserrat » + poids,
-- que Windows synthétise. Essai comparatif du 25/10 : data/ebauche_ui/polices.png.
local function Famille(suffixe)
    if file.Exists("resource/fonts/montserrat_" .. string.lower(suffixe) .. ".ttf", "GAME") then return "Montserrat " .. suffixe end
    return "Montserrat"
end
local FA = "Font Awesome 6 Free Solid"
local function Polices()
    -- Graisse forte : famille « Montserrat » en 600, PAS le fichier « Montserrat SemiBold » livré, dont les
    -- avances de glyphes sont fausses dans GMod (« Legionof Merit », « Va riante », « Pa ntalon ») ; banc
    -- d'essai du 26/10 : data/ebauche_ui/polices3.jpg. Cette famille rend ~8 % plus grand à taille égale.
    local MED, SEMI = Famille("Medium"), "Montserrat"
    local function P(nom, fam, px, gr) surface.CreateFont(nom, { font = fam, size = S(px), weight = gr, antialias = true, extended = true }) end
    -- tailles revues à la hausse le 25/10 (« c'est vraiment tout petit ») : pas de texte sous 15 px en 1080p
    P("LBDHArm_Titre", SEMI, 24, 600) P("LBDHArm_Nom", SEMI, 29, 600) P("LBDHArm_Section", SEMI, 14, 600)
    P("LBDHArm_Txt", MED, 18, 500) P("LBDHArm_TxtG", SEMI, 17, 600) P("LBDHArm_Petit", MED, 16, 500) P("LBDHArm_Mini", MED, 15, 500)
    P("LBDHArm_Fa", FA, 17, 900) P("LBDHArm_FaP", FA, 14, 900) P("LBDHArm_FaG", FA, 21, 900) P("LBDHArm_FaRail", FA, 24, 900)
    P("LBDHArm_Grand", SEMI, 35, 600) P("LBDHArm_Etiq", SEMI, 16, 600) P("LBDHArm_TitreP", SEMI, 20, 600)
end
Polices()
hook.Add("OnScreenSizeChanged", "LDT_Closetter_ArmPolices", function() Polices() if A.V3 then A.PolicesV3() end end)

--------------------------------------------------------------------------------
-- LimuleLib v3 (06/11, « refais l'armoire avec la lib v3 ») : la palette graphite et l'or du thème v3
-- (Limule.UI.Colors, or LBDH posé par lbdh_limule3), la police Manrope et les icônes Phosphor livrées
-- par la lib, les coins arrondis par texture de la lib (UI.RoundRect : cinq quads tirés d'une texture
-- lissée, au lieu d'un maillage recalculé à chaque appel : bien moins cher à chaque image), et les
-- préférences de son du joueur (limule_ui_sounds, limule_ui_sounds_volume). Mêmes fonctions A.* qu'avant :
-- tous les écrans de l'armoire suivent. La lib se charge APRÈS l'armoire (autorun limule3_loader) : le
-- pont est posé à la première ouverture (A.BrancherV3). Sans la v3, l'ancien style reste tel quel.
-- On ne touche à AUCUN fichier de la lib (cf. lbdh_limule3).
--------------------------------------------------------------------------------
-- glyphes Font Awesome de l'armoire -> icônes Phosphor
local PHOSPHOR = {
    [0xf00d] = "x", [0xf053] = "caret-left", [0xf054] = "caret-right", [0xf1f8] = "trash", [0xf0c7] = "floppy-disk",
    [0xf005] = "star", [0xf00c] = "check", [0xf023] = "lock", [0xf2ea] = "arrow-counter-clockwise", [0xf807] = "hard-hat",
    [0xf553] = "t-shirt", [0xf552] = "toolbox", [0xf5a2] = "medal", [0xf183] = "person", [0xf0c5] = "copy",
    [0xf05e] = "prohibit", [0xf554] = "person-simple-walk", [0xf256] = "hand-palm", [0xf017] = "clock",
    [0xf290] = "backpack", [0xf0f4] = "coffee", [0xf0ad] = "wrench", [0xf1e2] = "bomb", [0xf1fb] = "paint-brush",
    [0xf3ed] = "shield", [0xf06e] = "eye", [0xf007] = "user",
}
local function LimuleUI()
    local UI = Limule and Limule.UI
    return UI and UI.Colors and UI.Colors.Accent and UI.RoundRect and UI.DrawIcon and UI.Icon and UI or nil
end
-- Manrope (graisses livrées par la lib) ; ×1,1 : à taille GDI égale, Manrope sort plus petite que Montserrat
-- Tailles de Manrope que GMod espace mal (banc du 06/11, data/ebauche_ui/avap/banc_manrope.jpg) : 18 px dans toutes
-- les graisses (« Mes te nues », « Mett re »), 16-17 px en Medium et SemiBold (espaces entre les mots perdus), 22 px en
-- Medium (serré). On passe à la taille saine la plus proche.
local function PxSain(px, gr)
    if px == 18 then return 19 end
    if (px == 16 or px == 17) and gr < 700 then return 15 end
    if px == 22 and gr == 500 then return 21 end
    return px
end
function A.PolicesV3()
    if not file.Exists("resource/fonts/limule-manrope-medium.ttf", "GAME") then return end
    local MED, SEMI, BOLD = "Manrope Medium", "Manrope SemiBold", "Manrope"
    local function P(nom, fam, px, gr) surface.CreateFont(nom, { font = fam, size = PxSain(S(px * 1.1), gr), weight = gr, antialias = true, extended = true }) end
    P("LBDHArm_Titre", BOLD, 28, 700) P("LBDHArm_Nom", BOLD, 32, 700) P("LBDHArm_Section", BOLD, 16, 700)
    P("LBDHArm_Txt", MED, 18, 500) P("LBDHArm_TxtG", SEMI, 17, 600) P("LBDHArm_Petit", MED, 16, 500) P("LBDHArm_Mini", MED, 15, 500)
    P("LBDHArm_Grand", BOLD, 38, 700) P("LBDHArm_Etiq", SEMI, 16, 600)
    -- titre du bandeau quand le grade est trop long pour LBDHArm_Titre (« Unteroffizier ohne Portepee »)
    P("LBDHArm_TitreP", BOLD, 22, 700)
end
-- Palette v3 recopiée dans A.C (même table : les panneaux la gardent en local, elle est remplie sur place). Refaite
-- à chaque ouverture et quand le thème de la lib change (07/11 : elle n'était lue qu'une fois, à la 1re ouverture).
function A.CouleursV3()
    local UI = A.V3
    if not UI then return end
    local K = UI.Colors
    local function Op(c, a) return Color(c.r, c.g, c.b, a or 255) end
    C.fond, C.bandeau, C.panel, C.panel2 = Op(K.Bg, 252), Op(K.Surface1), Op(K.Surface2), Op(K.Surface3)
    C.survol, C.ligne = Op(K.Hover), Op(K.Line)
    C.texte, C.dim, C.mute = Op(K.Text), Op(K.Text2), Op(K.Text3)
    C.or_, C.orClair, C.surOr, C.rouge = Op(K.Accent), Op(K.AccentHover), Op(K.OnAccent), Op(K.Bad)
    C.tuile = Op(K.Surface2)
    C.tuileOr = UI.Mix and Op(UI.Mix(K.Surface2, K.Accent, 0.16)) or C.tuileOr
    C.voile, C.boite = Op(K.Bg, 235), Op(K.Surface1, 244)
    -- l'ancien « verre » (blanc translucide, laiteux sur la toile) devient le graphite opaque des cartes
    C.verre, C.verre2 = Op(K.Surface2), Op(K.Hover)
end
function A.BrancherV3()
    local UI = LimuleUI()
    if not UI then return A.V3 end
    local premier = not A.V3
    A.V3 = UI
    A.CouleursV3()
    if premier then A.PolicesV3() end
    return UI
end
hook.Add("Limule.UI.ThemeChanged", "LDT_Closetter_ArmCouleurs", function() if A.V3 then A.CouleursV3() end end)
-- Teinte opaque (UI.Mix de la lib, sinon le même calcul) : base mélangée avec col à t (0 à 1)
function A.Mix(base, col, t)
    if A.V3 and A.V3.Mix then return A.V3.Mix(base, col, t) end
    return Color(math.Round(base.r + (col.r - base.r) * t), math.Round(base.g + (col.g - base.g) * t), math.Round(base.b + (col.b - base.b) * t))
end

A.G = { x = utf8.char(0xf00d), gauche = utf8.char(0xf053), droite = utf8.char(0xf054), poubelle = utf8.char(0xf1f8),
    save = utf8.char(0xf0c7), etoile = utf8.char(0xf005), check = utf8.char(0xf00c), lock = utf8.char(0xf023), retour = utf8.char(0xf2ea),
    casque = utf8.char(0xf807), chemise = utf8.char(0xf553), caisse = utf8.char(0xf552), medaille = utf8.char(0xf5a2), personne = utf8.char(0xf183),
    copie = utf8.char(0xf0c5), aucun = utf8.char(0xf05e) }

-- Icônes (28/10) : Font Awesome n'est livré par aucun pack (il ne s'affichait que chez qui l'a installé dans
-- Windows). Chaque glyphe utilisé est une image : materials/lbdh/armoire/glyphes/<code>.png (MS1, 64 px,
-- dessins Font Awesome Free, CC BY 4.0). Une police d'icônes demandée ici dessine l'image, de la taille de
-- la police ; sans l'image, repli sur la police.
local TAILLES_FA = { LBDHArm_Fa = 17, LBDHArm_FaP = 14, LBDHArm_FaG = 21, LBDHArm_FaRail = 24, LBDHArm_FaVide = 34 }
local glyphes = {}
local function Glyphe(t)
    local m = glyphes[t]
    if m == nil then
        local code = utf8.codepoint(t, 1)
        m = code and Material(string.format("lbdh/armoire/glyphes/%x.png", code), "smooth mips") or nil
        if not m or m:IsError() then m = false end
        glyphes[t] = m
    end
    return m or nil
end
function A.Texte(t, f, x, y, col, ax, ay)
    local px = TAILLES_FA[f]
    if px and A.V3 and t and t ~= "" then
        local nom = PHOSPHOR[utf8.codepoint(t, 1)]
        if nom then
            local s = S(px)
            local cx = (ax == TEXT_ALIGN_CENTER and x) or (ax == TEXT_ALIGN_RIGHT and x - s / 2) or x + s / 2
            local cy = (ay == TEXT_ALIGN_CENTER and y) or (ay == TEXT_ALIGN_BOTTOM and y - s / 2) or y + s / 2
            -- DrawIcon met la taille à l'échelle de la lib (plancher 0,8, réglage limule_ui_scale), l'armoire suit la
            -- hauteur d'écran seule : on lui passe la taille qui redonne S(px) pixels (07/11 : en 768p, icônes de 14 px
            -- au lieu de 12, collées au texte des boutons). Entière : la lib garde une police par taille.
            local taille = math.max(1, math.Round(s / math.max(A.V3.Scale or 1, 0.1)))
            A.V3.DrawIcon(nom, math.Round(cx), math.Round(cy), taille, col, "bold")
            return
        end
    end
    local m = px and t and t ~= "" and Glyphe(t)
    if m then
        local s = S(px)
        local gx = (ax == TEXT_ALIGN_CENTER and x - s / 2) or (ax == TEXT_ALIGN_RIGHT and x - s) or x
        local gy = (ay == TEXT_ALIGN_CENTER and y - s / 2) or (ay == TEXT_ALIGN_BOTTOM and y - s) or y
        surface.SetDrawColor(col)
        surface.SetMaterial(m)
        surface.DrawTexturedRect(math.Round(gx), math.Round(gy), s, s)
        return
    end
    draw.SimpleText(t, f, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end
function A.Rect(x, y, w, h, col) surface.SetDrawColor(col) surface.DrawRect(x, y, w, h) end

-- Coupe un texte trop long avec « … »
function A.Couper(t, f, largeur)
    surface.SetFont(f)
    if surface.GetTextSize(t) <= largeur then return t end
    while #t > 1 and surface.GetTextSize(t .. "…") > largeur do t = string.gsub(t, "[%z\1-\127\194-\244][\128-\191]*$", "") end
    return t .. "…"
end

-- Coupe un texte en lignes de `largeur` au plus (aux espaces) ; au-delà de `max` lignes, la
-- dernière finit par « … ». Un mot plus long que la ligne est coupé lui aussi.
function A.Lignes(t, f, largeur, max)
    surface.SetFont(f)
    local lignes, cur = {}, ""
    for mot in string.gmatch(tostring(t or ""), "%S+") do
        local essai = cur == "" and mot or (cur .. " " .. mot)
        if surface.GetTextSize(essai) <= largeur then
            cur = essai
        else
            if cur ~= "" then lignes[#lignes + 1] = cur end
            cur = mot
            while surface.GetTextSize(cur) > largeur and #cur > 1 do
                -- mot trop long : on le casse
                local coupe = cur
                while #coupe > 1 and surface.GetTextSize(coupe) > largeur do coupe = string.gsub(coupe, "[%z\1-\127\194-\244][\128-\191]*$", "") end
                lignes[#lignes + 1] = coupe
                cur = string.sub(cur, #coupe + 1)
            end
        end
    end
    if cur ~= "" then lignes[#lignes + 1] = cur end
    if #lignes > max then
        local reste = table.concat(lignes, " ", max)
        for i = #lignes, max, -1 do lignes[i] = nil end
        lignes[max] = A.Couper(reste, f, largeur)
    end
    return lignes
end

-- Texte centré sur 1 ou 2 lignes dans une boîte (cx, cy = centre) : police normale si ça tient,
-- sinon police réduite ; jamais coupé au milieu d'un mot tant qu'il y a la place
function A.TexteBloc(t, cx, cy, largeur, col, fGrand, fPetit, max)
    max = max or 2
    local f = fGrand
    local lignes = A.Lignes(t, f, largeur, 99)
    if #lignes > max and fPetit then
        f = fPetit
        lignes = A.Lignes(t, f, largeur, max)
    elseif #lignes > max then
        lignes = A.Lignes(t, f, largeur, max)
    end
    surface.SetFont(f)
    local _, lh = surface.GetTextSize("Ag")
    local y0 = cy - (#lignes * lh) / 2
    for i, l in ipairs(lignes) do
        draw.SimpleText(l, f, cx, y0 + (i - 1) * lh, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
end

-- Texte aux lettres espacées (titres en capitales)
function A.Espace(t, f, x, y, col, esp, ay)
    surface.SetFont(f)
    local cx = x
    for _, c in utf8.codes(t) do
        local ch = utf8.char(c)
        draw.SimpleText(ch, f, cx, y, col, TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
        cx = cx + surface.GetTextSize(ch) + esp
    end
    return cx - esp - x
end

local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ" }
function A.Maj(s)
    s = string.upper(tostring(s or ""))
    for min, maj in pairs(ACCENTS) do s = string.gsub(s, min, maj) end
    return s
end

-- Sons de l'armoire (sound/lbdh/armoire, découpés depuis sa banque « Son interface ») :
-- survol, clic, page (boîte ouverte), retour (boîte fermée), ouvrir / fermer (l'armoire),
-- piece (une pièce change), tenue (une tenue complète), enregistrer.
local VOLUMES = { survol = 0.16, clic = 0.35, page = 0.4, retour = 0.3, ouvrir = 0.5, fermer = 0.4, piece = 0.45, tenue = 0.5, enregistrer = 0.45 }
-- 04/11 (retour du test : « gresillement hardcore quand on rentre dans l'armoire ») : un meme son rejoue en rafale (survol
-- a chaque reconstruction des cartes sous la souris) se superposait sur CHAN_STATIC -> un son ne repart pas avant
-- INTERVALLE secondes
local INTERVALLE = { survol = 0.12 }
local dernier = {}
function A.Son(nom)
    nom = nom or "piece"
    local p = LocalPlayer()
    if not IsValid(p) then return end
    local t = RealTime()
    if dernier[nom] and t - dernier[nom] < (INTERVALLE[nom] or 0.06) then return end
    dernier[nom] = t
    local chemin = "lbdh/armoire/" .. nom .. ".wav"
    -- préférences de son de LimuleLib v3 : coupés, ou volume du joueur (0,6 par défaut = volume d'origine)
    local mul = 1
    if A.V3 then
        local P = Limule and Limule.Prefs
        if P and P.Get then
            -- 3.0.4 : préférences dans data/limule/prefs.json, plus de convars
            if P.Get("ui.sounds", true) == false then return end
            mul = math.Clamp(tonumber(P.Get("ui.sounds_volume", 0.6)) or 0.6, 0, 1) / 0.6
        else
            local on, vol = GetConVar("limule_ui_sounds"), GetConVar("limule_ui_sounds_volume")
            if on and not on:GetBool() then return end
            if vol then mul = math.Clamp(vol:GetFloat(), 0, 1) / 0.6 end
        end
    end
    if file.Exists("sound/" .. chemin, "GAME") then
        p:EmitSound(chemin, 0, 100, math.Clamp((VOLUMES[nom] or 0.4) * mul, 0, 1), CHAN_STATIC)
    elseif nom == "piece" then
        p:EmitSound("npc/combine_soldier/gear" .. math.random(1, 6) .. ".wav", 0, 100, 0.35, CHAN_STATIC)
    end
end

--------------------------------------------------------------------------------
-- Rectangles arrondis anticrénelés : un éventail de triangles depuis le centre,
-- une frange d'un pixel dont l'alpha tombe à 0 le long du contour.
--------------------------------------------------------------------------------
local MAT = CreateMaterial("lbdh_armoire_aa", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$translucent"] = "1", ["$ignorez"] = "1", ["$nocull"] = "1",
})
local P = Vector()
local function Sommet(x, y, r, g, b, a)
    P:SetUnpacked(x, y, 0)
    mesh.Position(P)
    mesh.Color(r, g, b, a)
    mesh.AdvanceVertex()
end

local function Coin(pts, cx, cy, d, ra)
    if ra <= 0.5 then pts[#pts + 1] = cx pts[#pts + 1] = cy return end
    for k = 0, 6 do
        local t = math.rad(d + k * 15)
        pts[#pts + 1] = cx + math.cos(t) * ra
        pts[#pts + 1] = cy + math.sin(t) * ra
    end
end

-- Sommet d'un dégradé horizontal dg = { x, w, c1, c2 } (x local, px écran, ox origine écran du panneau)
local function SommetDg(dg, ox, px, py, a)
    local t = math.Clamp((px - ox - dg.x) / math.max(dg.w, 1), 0, 1)
    local c1, c2 = dg.c1, dg.c2
    Sommet(px, py, c1.r + (c2.r - c1.r) * t, c1.g + (c2.g - c1.g) * t, c1.b + (c2.b - c1.b) * t, a)
end

-- Polygone en éventail depuis (cx, cy) (coordonnées locales du panneau), frange d'un pixel sur le contour.
-- dg (facultatif) = { x, w, c1, c2 } : dégradé horizontal de c1 (en x) à c2 (en x + w), une couleur par sommet.
function A.Poly(pnl, cx, cy, pts, col, dg)
    local a = col.a or 255
    local n = #pts / 2
    if a <= 0 or n < 3 then return end
    local ox, oy = pnl:LocalToScreen(0, 0)
    local r, g, b = col.r, col.g, col.b
    -- sens du contour, pour les normales extérieures
    local aire = 0
    for i = 1, n do
        local j = i % n + 1
        aire = aire + pts[i * 2 - 1] * pts[j * 2] - pts[j * 2 - 1] * pts[i * 2]
    end
    local sgn = aire >= 0 and 1 or -1
    local ex, ey = {}, {}
    for i = 1, n do
        local ip, inx = (i - 2) % n + 1, i % n + 1
        local x, y = pts[i * 2 - 1], pts[i * 2]
        local ax, ay = x - pts[ip * 2 - 1], y - pts[ip * 2]
        local bx, by = pts[inx * 2 - 1] - x, pts[inx * 2] - y
        local la, lb = math.max(math.sqrt(ax * ax + ay * ay), 1e-6), math.max(math.sqrt(bx * bx + by * by), 1e-6)
        local n1x, n1y = ay / la * sgn, -ax / la * sgn
        local n2x, n2y = by / lb * sgn, -bx / lb * sgn
        local mx, my = n1x + n2x, n1y + n2y
        local ml = math.sqrt(mx * mx + my * my)
        if ml < 1e-6 then mx, my, ml = n1x, n1y, 1 end
        mx, my = mx / ml, my / ml
        local k = 1 / math.max(mx * n1x + my * n1y, 0.5)
        ex[i], ey[i] = x + mx * k, y + my * k
    end
    render.SetMaterial(MAT)
    mesh.Begin(MATERIAL_TRIANGLES, n * 3)
    for i = 1, n do
        local j = i % n + 1
        local x1, y1, x2, y2 = ox + pts[i * 2 - 1], oy + pts[i * 2], ox + pts[j * 2 - 1], oy + pts[j * 2]
        local e1x, e1y, e2x, e2y = ox + ex[i], oy + ey[i], ox + ex[j], oy + ey[j]
        if dg then
            SommetDg(dg, ox, ox + cx, oy + cy, a) SommetDg(dg, ox, x1, y1, a) SommetDg(dg, ox, x2, y2, a)
            SommetDg(dg, ox, x1, y1, a) SommetDg(dg, ox, e1x, e1y, 0) SommetDg(dg, ox, e2x, e2y, 0)
            SommetDg(dg, ox, x1, y1, a) SommetDg(dg, ox, e2x, e2y, 0) SommetDg(dg, ox, x2, y2, a)
            continue
        end
        Sommet(ox + cx, oy + cy, r, g, b, a) Sommet(x1, y1, r, g, b, a) Sommet(x2, y2, r, g, b, a)
        Sommet(x1, y1, r, g, b, a) Sommet(e1x, e1y, r, g, b, 0) Sommet(e2x, e2y, r, g, b, 0)
        Sommet(x1, y1, r, g, b, a) Sommet(e2x, e2y, r, g, b, 0) Sommet(x2, y2, r, g, b, a)
    end
    mesh.End()
end

-- Rectangle arrondi (rayon ra), bords adoucis, dans le panneau `pnl`. Avec la v3 : UI.RoundRect (texture
-- lissée de la lib, cinq quads), rayon des boîtes ramené à celui de la lib (pilules et disques gardés).
function A.Arrondi(pnl, x, y, w, h, ra, col)
    if w <= 0 or h <= 0 then return end
    if A.V3 then
        ra = math.Clamp(ra or 0, 0, math.min(w, h) / 2)
        if ra < math.min(w, h) / 2 - 1 then ra = math.min(ra, S(10)) end
        A.V3.RoundRect(x, y, w, h, ra, col)
        return
    end
    A.ArrondiMaillage(pnl, x, y, w, h, ra, col)
end
-- Boîte arrondie avec un contour (ép. e) : le contour en `bord`, l'intérieur en `fond` (piste C du 06/11)
function A.Contour(pnl, x, y, w, h, ra, fond, bord, e)
    e = e or 1
    A.Arrondi(pnl, x, y, w, h, ra, bord)
    A.Arrondi(pnl, x + e, y + e, w - e * 2, h - e * 2, math.max(ra - e, 0), fond)
end
function A.ArrondiMaillage(pnl, x, y, w, h, ra, col)
    if w <= 0 or h <= 0 then return end
    ra = math.Clamp(ra or 0, 0, math.min(w, h) / 2)
    local pts = {}
    Coin(pts, x + w - ra, y + ra, -90, ra)
    Coin(pts, x + w - ra, y + h - ra, 0, ra)
    Coin(pts, x + ra, y + h - ra, 90, ra)
    Coin(pts, x + ra, y + ra, 180, ra)
    A.Poly(pnl, x + w / 2, y + h / 2, pts, col)
end
-- Rectangle arrondi en dégradé horizontal (c1 à gauche, c2 à droite), bords lissés : remplace un dégradé rogné au
-- pochoir, dont les coins sortaient en escalier (le pochoir est binaire au pixel, la frange n'y servait à rien)
function A.ArrondiDegrade(pnl, x, y, w, h, ra, c1, c2)
    if w <= 0 or h <= 0 then return end
    ra = math.Clamp(ra or 0, 0, math.min(w, h) / 2)
    local pts = {}
    Coin(pts, x + w - ra, y + ra, -90, ra)
    Coin(pts, x + w - ra, y + h - ra, 0, ra)
    Coin(pts, x + ra, y + h - ra, 90, ra)
    Coin(pts, x + ra, y + ra, 180, ra)
    A.Poly(pnl, x + w / 2, y + h / 2, pts, color_white, { x = x, w = w, c1 = c1, c2 = c2 })
end
-- Trait lissé de (x1, y1) à (x2, y2), épaisseur ep : un quadrilatère à frange d'un pixel (surface.DrawLine n'a aucun
-- lissage : escaliers sur les obliques, épaisseur qui variait avec l'angle). prolonge : déborde de ep / 2 aux deux
-- bouts, pour que deux traits d'une même couleur OPAQUE se rejoignent sans encoche au coude.
function A.Trait(pnl, x1, y1, x2, y2, ep, col, prolonge)
    local dx, dy = x2 - x1, y2 - y1
    local l = math.sqrt(dx * dx + dy * dy)
    if l < 0.5 then return end
    local ux, uy = dx / l, dy / l
    if prolonge then
        x1, y1, x2, y2 = x1 - ux * ep / 2, y1 - uy * ep / 2, x2 + ux * ep / 2, y2 + uy * ep / 2
    end
    local nx, ny = -uy * ep / 2, ux * ep / 2
    A.Poly(pnl, (x1 + x2) / 2, (y1 + y2) / 2, { x1 + nx, y1 + ny, x2 + nx, y2 + ny, x2 - nx, y2 - ny, x1 - nx, y1 - ny }, col)
end

-- Masques des quatre coins d'un rectangle (x, y, w, h) : ce qui dépasse d'un arrondi
-- de rayon ra est recouvert de `col` (pour arrondir un rendu 3D ou une image).
function A.Coins(pnl, x, y, w, h, ra, col)
    -- coin, angle de départ du quart de cercle (écran : y vers le bas), sens vers l'intérieur
    local coins = { { x + w, y, 270, -1, 1 }, { x + w, y + h, 0, -1, -1 }, { x, y + h, 90, 1, -1 }, { x, y, 180, 1, 1 } }
    for _, c in ipairs(coins) do
        local px, py, d, sx, sy = c[1], c[2], c[3], c[4], c[5]
        local acx, acy = px + sx * ra, py + sy * ra
        local pts = { px, py }
        for k = 0, 6 do
            local t = math.rad(d + k * 15)
            pts[#pts + 1] = acx + math.cos(t) * ra
            pts[#pts + 1] = acy + math.sin(t) * ra
        end
        A.Poly(pnl, px, py, pts, col)
    end
end

-- Titre de section : petit, gris, en capitales
function A.Section(parent, titre, premier)
    local p = parent:Add("DPanel")
    p:Dock(TOP)
    p:DockMargin(0, premier and 0 or S(18), 0, S(8))
    p:SetTall(S(16))
    p.Paint = function(_, w, h) A.Texte(A.Maj(titre), "LBDHArm_Section", 0, h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    return p
end

--------------------------------------------------------------------------------
-- Le soldat : un modèle client par armoire, habillé à la demande avant chaque rendu
--------------------------------------------------------------------------------
function A.Os(ent, nom, defaut)
    local b = ent:LookupBone(nom)
    local m = b and ent:GetBoneMatrix(b)
    return m and m:GetTranslation() or defaut or Vector(0, 0, 40)
end

-- Éclairage d'atelier : lumière chaude de face et d'en haut, contre-jour léger.
function A.Eclairer(cible)
    render.SuppressEngineLighting(true)
    render.SetLightingOrigin(cible)
    render.ResetModelLighting(0.30, 0.29, 0.28)
    render.SetModelLighting(BOX_FRONT, 1.0, 0.94, 0.84)
    render.SetModelLighting(BOX_TOP, 0.9, 0.86, 0.8)
    render.SetModelLighting(BOX_LEFT, 0.55, 0.55, 0.6)
    render.SetModelLighting(BOX_RIGHT, 0.22, 0.22, 0.25)
    render.SetModelLighting(BOX_BACK, 0.6, 0.52, 0.4)
    render.SetModelLighting(BOX_BOTTOM, 0.1, 0.1, 0.1)
end

-- Zone de rognage d'un panneau : le DScrollPanel qui le contient (A.Defilement).
-- Rend le rectangle écran { x1, y1, x2, y2 } et pose le ciseau, ou false ; "hors" si le
-- panneau est entièrement en dehors (rien à dessiner). cam.Start3D pose son propre
-- ciseau sur son rectangle : A.Rendu reçoit donc le rognage pour en faire l'intersection.
function A.Rognage(pnl)
    if pnl.LBDH_RognageCache == nil then
        local p = pnl:GetParent()
        while IsValid(p) and not p.LBDH_Clip do p = p:GetParent() end
        pnl.LBDH_RognageCache = IsValid(p) and p or false
    end
    local sc = pnl.LBDH_RognageCache
    if not sc or not IsValid(sc) then return false end
    local x, y = sc:LocalToScreen(0, 0)
    local r = { x1 = x, y1 = y, x2 = x + sc:GetWide(), y2 = y + sc:GetTall() }
    local px, py = pnl:LocalToScreen(0, 0)
    if px >= r.x2 or py >= r.y2 or px + pnl:GetWide() <= r.x1 or py + pnl:GetTall() <= r.y1 then return "hors" end
    render.SetScissorRect(r.x1, r.y1, r.x2, r.y2, true)
    return r
end
function A.ReRognage(r) if istable(r) then render.SetScissorRect(r.x1, r.y1, r.x2, r.y2, true) end end
function A.FinRognage(r) if r then render.SetScissorRect(0, 0, 0, 0, false) end end

-- Distance de caméra pour qu'une hauteur donnée (unités) remplisse une fenêtre w×h : dans un
-- cam.Start3D à fenêtre réduite, le fov est l'horizontal, le vertical vaut 2·atan(tan(fov/2)·h/w).
function A.Distance(hauteur, w, h, fov)
    return hauteur / (2 * math.tan(math.rad((fov or 30) / 2)) * h / math.max(w, 1))
end

-- Matériaux de la tête seule (visage, yeux, bouche, cheveux, barbe), par nom de fichier : pour les
-- vignettes de visage, sans chemise ni coiffure
local function EstTete(nom)
    local b = string.lower(string.match(nom, "([^/\\]+)$") or nom)
    if string.find(b, "wear", 1, true) or string.find(b, "helmet", 1, true) or string.find(b, "hat", 1, true) or string.find(b, "cap", 1, true) then return false end
    for _, m in ipairs({ "face", "eye", "mouth", "teeth", "tongue", "hair", "beard", "brow", "mustache", "head" }) do
        if string.find(b, m, 1, true) then return true end
    end
    return false
end
A.EstTete = EstTete

-- Rend `ent` dans le panneau `pnl` (coordonnées locales x, y, w, h) : `hauteur` d'unités
-- visibles de haut en bas, centrée sur `cible`, quel que soit le format de la fenêtre.
-- `pnl` peut être un faux panneau (cache des vignettes). opts.tete : la tête seule.
function A.Rendu(pnl, ent, x, y, w, h, cible, hauteur, fov, lacet, hausse, rognage, opts)
    local sx, sy = pnl:LocalToScreen(x, y)
    local dir = Angle(hausse or 0, lacet or 25, 0):Forward()
    local pos = cible + dir * A.Distance(hauteur, w, h, fov or 30)
    cam.Start3D(pos, (cible - pos):Angle(), fov or 30, sx, sy, w, h, 4, 2000)
    if istable(rognage) then
        render.SetScissorRect(math.max(sx, rognage.x1), math.max(sy, rognage.y1), math.min(sx + w, rognage.x2), math.min(sy + h, rognage.y2), true)
    end
    A.Eclairer(cible)
    ent:SetEyeTarget(pos)
    local masques
    if opts and opts.tete then
        masques = true
        for k, m in ipairs(ent:GetMaterials()) do
            if not EstTete(m) then render.MaterialOverrideByIndex(k - 1, A.Invisible) end
        end
    end
    ent:DrawModel()
    if masques then render.MaterialOverrideByIndex() end
    render.SuppressEngineLighting(false)
    cam.End3D()
end

-- Rend la pièce seule (voir cl_pieces.lua) : tous les autres matériaux du modèle invisibles.
-- `ent` doit déjà porter la pièce (A.Habiller avec la tenue d'essai).
local INVISIBLE = CreateMaterial("lbdh_armoire_invisible", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$alpha"] = "0", ["$translucent"] = "1", ["$no_draw"] = "1",
})
local matsParModele = {}
A.Invisible = INVISIBLE

--------------------------------------------------------------------------------
-- Cache des vignettes 3D : chaque vignette est rendue une seule fois (deux fois plus grande, donc
-- lissée) dans un atlas, puis recopiée en 2D à chaque image. Elle n'est re-rendue que si sa clé change
-- (tenue modifiée). Au plus 4 nouveaux rendus par image.
-- 16/12 (son retour : « les images on les charge toujours sur le moment, ça lag toujours dans l'armoire ») :
--   - jusqu'à 3 pages de 2048² (une seule avant, vidée en entier une fois pleine, soit une trentaine de vignettes) ;
--     pleine, on vide la page la moins récemment vue, pas tout ;
--   - la vignette d'une pièce seule (son maillage, la même quelle que soit la tenue) est gardée en PNG dans
--     data/lbdh_armoire/vignettes/ et relue aux ouvertures suivantes : plus besoin de son maillage ni de son rendu.
--------------------------------------------------------------------------------
local ATLAS = { t = 2048, pages = {}, max = 3, cache = {}, budget = 0, image = -1 }
local function NouvellePage(i)
    local nom = i == 1 and "lbdh_armoire_atlas" or ("lbdh_armoire_atlas" .. i)
    local p = { x = 0, y = 0, ligne = 0, vu = 0, cles = {} }
    p.rt = GetRenderTargetEx(nom, ATLAS.t, ATLAS.t, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
    p.mat = CreateMaterial(nom .. "_mat", "UnlitGeneric", { ["$basetexture"] = nom, ["$translucent"] = "1", ["$vertexalpha"] = "1", ["$vertexcolor"] = "1", ["$ignorez"] = "1" })
    ATLAS.pages[i] = p
    return p
end
local function Atlas()
    if not ATLAS.courante then ATLAS.courante = NouvellePage(1) end
    return ATLAS
end
-- Une case de w × h : dans la page en cours, sinon une nouvelle page, sinon la page la moins récemment vue, vidée
local function Place(w, h)
    local at = Atlas()
    local p = at.courante
    if p.x + w > at.t then p.x, p.y, p.ligne = 0, p.y + p.ligne, 0 end
    if p.y + h > at.t then
        if #at.pages < at.max then
            p = NouvellePage(#at.pages + 1)
        else
            p = nil
            for _, q in ipairs(at.pages) do if q ~= at.courante and (not p or q.vu < p.vu) then p = q end end
            p = p or at.courante
            for cle in pairs(p.cles) do at.cache[cle] = nil end
            p.cles, p.x, p.y, p.ligne = {}, 0, 0, 0
        end
        at.courante = p
    end
    local x, y = p.x, p.y
    p.x = p.x + w
    p.ligne = math.max(p.ligne, h)
    return p, x, y
end
function A.ViderCache()
    ATLAS.cache = {}
    for _, p in ipairs(ATLAS.pages) do p.cles, p.x, p.y, p.ligne = {}, 0, 0, 0 end
end

-- Vignettes gardées sur le disque (pièce seule) : nom du fichier -> existe ; matériaux relus
local DOSSIER_VIG = "lbdh_armoire/vignettes"
-- v2 (19/12) : des PNG de la v1 avaient été rendus avec un matériau resté presque transparent (voir A.RenduMaillage)
local VERSION_VIG = "v2"
local existeVig = {}
function A.FichierVignette(base) return DOSSIER_VIG .. "/" .. base .. "_" .. VERSION_VIG .. ".png" end
function A.VignetteSurDisque(f)
    if existeVig[f] == nil then existeVig[f] = file.Exists(f, "DATA") end
    return existeVig[f]
end
local function LirePng(f)
    for _, pre in ipairs({ "data/", "../data/" }) do
        local m = Material(pre .. f, "smooth")
        if m and not m:IsError() then return m end
    end
end
-- grand ménage au premier usage de la session si le dossier déborde (changements de résolution, vieux modèles)
local menageFait
local function Menage()
    menageFait = true
    local fichiers = file.Find(DOSSIER_VIG .. "/*.png", "DATA") or {}
    -- 19/12 : les fichiers d'une ancienne version partent, 10 par dixième de seconde (sans gel)
    local vieux, fin = {}, "_" .. VERSION_VIG .. ".png"
    for _, f in ipairs(fichiers) do
        if #fichiers > 3000 or string.sub(f, -#fin) ~= fin then vieux[#vieux + 1] = f end
    end
    if #fichiers > 3000 then existeVig = {} end
    if #vieux == 0 then return end
    local i = 0
    timer.Create("LDT_Closetter_MenageVignettes", 0.1, 0, function()
        for _ = 1, 10 do
            i = i + 1
            if not vieux[i] then timer.Remove("LDT_Closetter_MenageVignettes") return end
            file.Delete(DOSSIER_VIG .. "/" .. vieux[i])
        end
    end)
end

-- Icône pré-rendue d'une pièce (materials/lbdh/armoire/icones/<cle>.png), ou nil
local ICONES = {}
function A.CleIcone(nom)
    nom = string.lower(tostring(nom or ""))
    nom = string.gsub(nom, "\\", "/")
    nom = string.match(nom, "([^/]*)$") or nom
    nom = string.gsub(nom, "%.smd$", "")
    nom = string.gsub(nom, "%.dmx$", "")
    nom = string.gsub(nom, "[^%w_%-]", "_")
    return nom
end
-- clé d'icône d'une pièce : son sous-modèle + l'empreinte de ses matériaux (deux modèles qui ont un
-- « rank_01.smd » différent ne partagent pas l'icône)
function A.CleIconePiece(sub, pc)
    if not sub or not pc or not pc.mats then return nil end
    local mats = {}
    for m in pairs(pc.mats) do mats[#mats + 1] = string.lower(string.match(m, "([^/\\]+)$") or m) end
    table.sort(mats)
    return A.CleIcone(sub) .. "-" .. util.CRC(table.concat(mats, ";"))
end
-- Icône d'un grade ou d'un insigne de branche d'après son nom affiché (cl_icones_libelles.lua, généré) : pour une
-- pièce qui n'a pas d'icône à elle (30/10 : les galons du manteau US sortaient en rendu direct, la manche et
-- l'équipement autour). Rend la clé d'icône ou nil.
function A.CleIconeLibelle(groupe, nom)
    local T = LDT_Closetter.IconesLibelle
    if not T or not nom or not groupe then return nil end
    nom = string.gsub(nom, " %d+$", "")
    local cat
    if groupe == "Grade sur le calot" then cat = "calot"
    elseif groupe == "Grade sur le casque" or groupe == "Bande du casque" then cat = "casque"
    elseif groupe == "Insigne de branche" then cat = "branche"
    elseif string.find(groupe, "^Grade") then cat = "grade" end
    if not cat then return nil end
    return (T[cat] and T[cat][nom]) or (cat ~= "branche" and T.grade and T.grade[nom]) or nil
end
function A.Icone(cle)
    if not cle then return nil end
    if ICONES[cle] == nil then
        -- icônes identiques regroupées (cl_icones_alias.lua, généré)
        local fichier = (LDT_Closetter.IconesAlias or {})[cle] or cle
        local chemin = "lbdh/armoire/icones/" .. fichier .. ".png"
        ICONES[cle] = file.Exists("materials/" .. chemin, "GAME") and Material(chemin, "smooth mips") or false
    end
    return ICONES[cle] or nil
end

-- Signature d'une tenue (pour les clés du cache)
function A.Signature(t)
    local p = { t.modele or "", t.skin or 0 }
    for id = 0, 40 do if t.bg[id] then p[#p + 1] = id .. "=" .. t.bg[id] end end
    if t.aj then
        -- ordre fixe : pairs ne rend pas forcément le même ordre d'une copie à l'autre
        local q = {}
        for k, v in pairs(t.aj) do q[#q + 1] = "a" .. tostring(k) .. "=" .. tostring(v) end
        table.sort(q)
        for _, e in ipairs(q) do p[#p + 1] = e end
    end
    return table.concat(p, ",")
end
-- Signature de la tenue en cours de l'armoire, calculée une fois par image : clé des vignettes sans copier ni
-- rhabiller le soldat à chaque image (07/11)
function A.SignatureArmoire(par)
    local f = FrameNumber()
    if par.lbdhSigImage ~= f or par.lbdhSigTenue ~= par.tenue then
        par.lbdhSigImage, par.lbdhSigTenue = f, par.tenue
        par.lbdhSig = A.Signature(par.tenue)
    end
    return par.lbdhSig
end

-- L'image `cle` (rw × rh), rendue d'abord si besoin avec dessin(fauxPanneau, sx, sy, sw, sh) ; `png` (facultatif) :
-- fichier de data où elle est gardée (relu s'il existe, écrit après le rendu). Rend l'entrée du cache, ou nil si le
-- budget de l'image est épuisé (au plus 4 rendus ou relectures par image).
local FAUX = { LocalToScreen = function(_, a, b) return a, b end }
local matsVig = {}
--------------------------------------------------------------------------------
-- Mesure (16/12 soir, son retour : « ça bug toujours, c'est pas fluide ») : `lbdh_armoire_mesure 1` dans la console,
-- puis ouvrir l'armoire et naviguer. Chaque seconde, une ligne dans la console et dans data/lbdh_armoire/mesure.txt : images par
-- seconde, pire image, vignettes rendues / relues, PNG écrits, tâche de fond, calculs util.GetModelMeshes. 0 = coupé.
--------------------------------------------------------------------------------
local cvMesure = CreateClientConVar("lbdh_armoire_mesure", "0", false, false, "Armoire : une ligne de mesure par seconde dans la console (1 = oui)", 0, 1)
local MES = { rendus = 0, rendusT = 0, relus = 0, png = 0, pngT = 0, fondT = 0, images = 0, pire = 0, t = 0 }
A.Mesure = MES
local function Ms(x) return string.format("%.1f", x * 1000) end
function A.MesureImage()
    if not cvMesure:GetBool() then return end
    local ft = FrameTime()
    MES.images = MES.images + 1
    if ft > MES.pire then MES.pire = ft end
    local maintenant = RealTime()
    if MES.t == 0 then MES.t = maintenant end
    if maintenant - MES.t < 1 then return end
    local PZ = LDT_Closetter.Pieces
    local pm = PZ and PZ.mesure or {}
    local av = MES.pz or {}
    local ligne = string.format("[armoire] %.1f s : %d img/s, pire image %s ms | vignettes : %d rendues (%s ms), %d relues, %d PNG écrits (%s ms) | fond %s ms | GetModelMeshes %d (%s ms) · pièces %d · maillages %d",
        maintenant - MES.t, math.Round(MES.images / (maintenant - MES.t)), Ms(MES.pire), MES.rendus, Ms(MES.rendusT), MES.relus, MES.png, Ms(MES.pngT), Ms(MES.fondT),
        (pm.gmm or 0) - (av.gmm or 0), Ms((pm.gmmT or 0) - (av.gmmT or 0)), (pm.pieces or 0) - (av.pieces or 0), (pm.maillages or 0) - (av.maillages or 0))
    print(ligne)
    -- aussi dans data/lbdh_armoire/mesure.txt (lisible sans console.log)
    file.CreateDir("lbdh_armoire")
    file.Append("lbdh_armoire/mesure.txt", os.date("%d/%m %H:%M:%S ") .. ligne .. "\n")
    MES.pz = { gmm = pm.gmm, gmmT = pm.gmmT, pieces = pm.pieces, maillages = pm.maillages }
    MES.rendus, MES.rendusT, MES.relus, MES.png, MES.pngT, MES.fondT, MES.images, MES.pire, MES.t = 0, 0, 0, 0, 0, 0, 0, 0, maintenant
end

function A.VignettePrete(cle, rw, rh, dessin, png)
    local at = Atlas()
    local e = at.cache[cle]
    if e then return e end
    if FrameNumber() ~= at.image then at.image, at.budget = FrameNumber(), 0 end
    if at.budget >= 4 then return end
    at.budget = at.budget + 1
    if png and A.VignetteSurDisque(png) then
        local m = matsVig[png]
        MES.relus = MES.relus + 1
        if not m then
            -- 19/12 (son retour : des cases d'un aplat de couleur) : la copie du matériau (CreateMaterial + SetTexture)
            -- n'affichait que le pixel du centre de l'image, étiré sur toute la case. Le matériau du PNG est dessiné tel
            -- quel, comme les icônes des grades.
            m = LirePng(png)
            if m then matsVig[png] = m end
        end
        if m then
            e = { mat = m }
            at.cache[cle] = e
            return e
        end
        -- fichier illisible : on repasse par le rendu (à l'image suivante)
        existeVig[png] = false
        return
    end
    local t0 = SysTime()
    local sw, sh = math.min(math.ceil(rw * 2), 512), math.min(math.ceil(rh * 2), 512)
    local p, px, py = Place(sw, sh)
    e = { p = p, x = px, y = py, w = sw, h = sh }
    -- le masque arrondi de la tuile (pochoir) ne doit pas s'appliquer dans l'atlas
    local masque = A.MasqueActif
    if masque then render.SetStencilEnable(false) end
    render.SetScissorRect(0, 0, 0, 0, false)
    local data
    render.PushRenderTarget(p.rt)
        -- efface la case seule (Clear agit sur la zone d'affichage courante)
        render.SetViewPort(px, py, sw, sh)
        render.Clear(0, 0, 0, 0, true, true)
        render.SetViewPort(0, 0, at.t, at.t)
        render.SetWriteDepthToDestAlpha(false)
        render.OverrideAlphaWriteEnable(true, true)
        dessin(FAUX, px, py, sw, sh)
        render.OverrideAlphaWriteEnable(false)
        render.SetWriteDepthToDestAlpha(true)
        MES.rendus = MES.rendus + 1
        MES.rendusT = MES.rendusT + (SysTime() - t0)
        if png then
            local t1 = SysTime()
            local ok, d = pcall(render.Capture, { format = "png", x = px, y = py, w = sw, h = sh, alpha = true })
            if ok then data = d end
            MES.pngT = MES.pngT + (SysTime() - t1)
        end
    render.PopRenderTarget()
    if masque then render.SetStencilEnable(true) end
    if data and #data > 0 then
        local t1 = SysTime()
        if not menageFait then Menage() end
        file.CreateDir(DOSSIER_VIG)
        file.Write(png, data)
        existeVig[png] = file.Exists(png, "DATA")
        MES.png = MES.png + 1
        MES.pngT = MES.pngT + (SysTime() - t1)
    end
    p.cles[cle] = true
    at.cache[cle] = e
    return e
end

-- Recopie en 2D, dans `pnl` (x, y, w, h locaux), une entrée de VignettePrete rendue en rw × rh : centrée et rognée
-- si la case est un peu plus petite que le rendu (barre de défilement de la boîte)
function A.DessinerVignette(pnl, e, x, y, w, h, rw, rh)
    local mat, u0, v0, u1, v1
    if e.mat then
        mat, u0, v0, u1, v1 = e.mat, 0, 0, 1, 1
    else
        local t = ATLAS.t
        mat, u0, v0, u1, v1 = e.p.mat, e.x / t, e.y / t, (e.x + e.w) / t, (e.y + e.h) / t
        e.p.vu = FrameNumber()
    end
    if rw and rw > w then local c = (u1 - u0) * (1 - w / rw) / 2 u0, u1 = u0 + c, u1 - c end
    if rh and rh > h then local c = (v1 - v0) * (1 - h / rh) / 2 v0, v1 = v0 + c, v1 - c end
    render.PushFilterMin(TEXFILTER.LINEAR)
    render.PushFilterMag(TEXFILTER.LINEAR)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
    surface.SetMaterial(mat)
    -- alpha prémultiplié : pendant un fondu (SetAlpha du panneau), le multiplicateur ne baisse que l'alpha ; la couleur
    -- doit baisser d'autant, sinon l'image s'ajoute au fond et clignote en surbrillance (07/11)
    local m = surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1
    surface.SetDrawColor(255 * m, 255 * m, 255 * m, 255)
    surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
    render.OverrideBlend(false)
    render.PopFilterMag()
    render.PopFilterMin()
end

-- Dessine dans `pnl` (x, y, w, h locaux) l'image en cache sous `cle`, en la rendant d'abord si besoin
-- avec dessin(fauxPanneau, sx, sy, sw, sh). Rend false si l'image n'est pas encore prête.
-- opts (facultatif) : rw, rh = taille du rendu si elle diffère de la case ; png = fichier où la garder
function A.VignetteCache(pnl, cle, x, y, w, h, dessin, opts)
    local rw, rh = opts and opts.rw or w, opts and opts.rh or h
    local e = A.VignettePrete(cle, rw, rh, dessin, opts and opts.png)
    if not e then return false end
    A.DessinerVignette(pnl, e, x, y, w, h, rw, rh)
    return true
end
function A.RenduPiece(pnl, ent, x, y, w, h, piece, lacet, rognage)
    local PZ = LDT_Closetter.Pieces
    local sx, sy = pnl:LocalToScreen(x, y)
    -- l'amas principal de la pièce (une seule médaille), de face et redressé, à fov serré
    local pos, ang, cible, fov = PZ.CadrageVignette(ent, piece, w, h, lacet)
    local modele = ent:GetModel()
    local mats = matsParModele[modele]
    if not mats then mats = ent:GetMaterials() matsParModele[modele] = mats end
    cam.Start3D(pos, ang, fov, sx, sy, w, h, 0.5, 2000)
    if istable(rognage) then
        render.SetScissorRect(math.max(sx, rognage.x1), math.max(sy, rognage.y1), math.min(sx + w, rognage.x2), math.min(sy + h, rognage.y2), true)
    end
    A.Eclairer(cible)
    -- au-delà de 32 matériaux, l'écrasement par indice n'agit plus : les autres groupes qui peuvent être retirés le
    -- sont le temps du rendu, et un skin qui envoie un matériau au-delà du 32e (visage d'un autre teint) est remplacé
    -- par le skin 0 (sinon de la peau ou une veste entourait la pièce)
    local skin, remis = ent:GetSkin(), nil
    if #mats > 32 then
        remis = {}
        for _, g in ipairs(ent:GetBodyGroups()) do
            if piece.id and g.id ~= piece.id and g.num > 1 then
                for k = 0, g.num - 1 do
                    if (g.submodels[k] or "") == "" then
                        if ent:GetBodygroup(g.id) ~= k then remis[g.id] = ent:GetBodygroup(g.id) ent:SetBodygroup(g.id, k) end
                        break
                    end
                end
            end
        end
        if skin ~= 0 and PZ.SkinsHauts(modele)[skin] then ent:SetSkin(0) end
    end
    for i, m in ipairs(mats) do
        if not piece.mats[m] then render.MaterialOverrideByIndex(i - 1, INVISIBLE) end
    end
    ent:DrawModel()
    render.MaterialOverrideByIndex()
    if remis then
        for id, v in pairs(remis) do ent:SetBodygroup(id, v) end
        ent:SetSkin(skin)
    end
    render.SuppressEngineLighting(false)
    cam.End3D()
end

-- Vignette de la pièce SEULE (10/11) : son maillage propre (PZ.Maillage), sans le soldat. Lumière de studio venant
-- de la caméra : la pièce peut être vue de dos (sac, gourde), l'éclairage fixe d'A.Eclairer la laisserait à l'ombre.
function A.RenduMaillage(pnl, x, y, w, h, ma, piece, lacet)
    local PZ = LDT_Closetter.Pieces
    local sx, sy = pnl:LocalToScreen(x, y)
    local pos, ang, cible, fov = PZ.CadrageMaillage(ma, piece, w, h, lacet)
    cam.Start3D(pos, ang, fov, sx, sy, w, h, 0.5, 2000)
    render.SuppressEngineLighting(true)
    render.SetLightingOrigin(cible)
    render.ResetModelLighting(0.46, 0.45, 0.43)
    render.SetModelLighting(BOX_TOP, 0.95, 0.92, 0.86)
    render.SetModelLighting(BOX_BOTTOM, 0.16, 0.16, 0.16)
    local dir = (pos - cible):GetNormalized()
    local cote = dir:Cross(Vector(0, 0, 1))
    render.SetLocalModelLights({
        { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.05, 1.0, 0.92), dir = -(dir + cote * 0.55 + Vector(0, 0, 0.45)):GetNormalized() },
        { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.32, 0.34, 0.4), dir = -(dir - cote * 0.9):GetNormalized() },
    })
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    -- 19/12 (son retour : « Pantalon de sortie foncé » sans image) : le moteur garde dans $alpha du matériau la
    -- transparence du dernier modèle dessiné avec lui (un modèle presque invisible : 3/255). Un maillage dessiné ensuite
    -- la reprend : vignette vide ou fantôme. Opaque le temps du rendu, puis remis.
    for _, m in ipairs(ma.meshes) do
        local mat, voulu = m.mat, m.alpha or 1
        local alpha = mat:GetFloat("$alpha")
        local change = alpha and math.abs(alpha - voulu) > 0.002
        if change then mat:SetFloat("$alpha", voulu) end
        render.SetMaterial(mat)
        m.mesh:Draw()
        if change then mat:SetFloat("$alpha", alpha) end
    end
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
    cam.End3D()
end

-- Masque arrondi (stencil) : tout ce qui est dessiné entre MasqueArrondi et FinMasque reste
-- dans le rectangle arrondi (rendus 3D compris). Remplace les caches de coins, qui faisaient
-- des carrés sombres sur un fond qui n'est plus uni.
function A.MasqueArrondi(pnl, x, y, w, h, ra)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_NEVER)
    render.SetStencilFailOperation(STENCIL_REPLACE)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    -- forme exacte (le stencil s'écrit sur tout pixel touché : la texture de la v3 laisserait des coins carrés)
    A.ArrondiMaillage(pnl, x, y, w, h, ra, Color(255, 255, 255, 255))
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilFailOperation(STENCIL_KEEP)
    A.MasqueActif = true
end
function A.FinMasque()
    render.SetStencilEnable(false)
    A.MasqueActif = false
end

-- Habille le modèle client : { modele, skin, bg = { [id] = valeur } }
function A.Habiller(ent, tenue)
    if tenue.modele and ent:GetModel() ~= tenue.modele then ent:SetModel(tenue.modele) end
    ent:SetSkin(tenue.skin or 0)
    for id, v in pairs(tenue.bg or {}) do ent:SetBodygroup(id, v) end
    ent:SetupBones()
end

--------------------------------------------------------------------------------
-- Ligne de réglage : libellé à gauche, « ‹ valeur › » à droite.
-- d = { libelle, valeurs = { { v = ..., nom = "..." }, ... }, courant = fn -> v,
--       choisir = fn(v), apercu = fn(v ou nil) }
--------------------------------------------------------------------------------
local LIGNE = {}
function LIGNE:Init()
    self:Dock(TOP)
    self:DockMargin(0, 0, 0, S(6))
    self:SetTall(S(44))
    self:SetText("")
    self:SetCursor("hand")
    local me = self
    for _, sens in ipairs({ -1, 1 }) do
        local b = self:Add("DButton")
        b:SetText("")
        b:SetCursor("hand")
        b:SetSize(S(34), S(44))
        b.Paint = function(bt, w, h)
            local survol = bt:IsHovered()
            if survol then A.Arrondi(bt, S(4), S(7), w - S(8), h - S(14), S(6), C.survol) end
            A.Texte(sens < 0 and A.G.gauche or A.G.droite, "LBDHArm_Fa", w / 2, h / 2, survol and C.or_ or C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() me:Decaler(sens) end
        b.OnCursorEntered = function() if me.d and me.d.apercu then me.d.apercu(me:Voisin(sens)) end end
        b.OnCursorExited = function() if me.d and me.d.apercu then me.d.apercu(nil) end end
        if sens < 0 then self.gauche = b else self.droite = b end
    end
end
function LIGNE:SetDonnees(d) self.d = d end
function LIGNE:Index()
    local c = self.d.courant()
    for i, e in ipairs(self.d.valeurs) do if e.v == c then return i end end
    return 1
end
function LIGNE:Voisin(sens)
    local n = #self.d.valeurs
    local i = (self:Index() - 1 + sens) % n + 1
    return self.d.valeurs[i].v
end
function LIGNE:Decaler(sens)
    if not self.d then return end
    self.d.choisir(self:Voisin(sens))
    if self.d.apercu then self.d.apercu(nil) end
end
function LIGNE:DoClick() self:Decaler(1) end
function LIGNE:PerformLayout(w, h)
    self.gauche:SetPos(w - S(260), 0)
    self.droite:SetPos(w - S(34), 0)
end
function LIGNE:Paint(w, h)
    local d = self.d
    if not d then return end
    A.Arrondi(self, 0, 0, w, h, S(8), self:IsHovered() and C.panel2 or C.panel)
    A.Texte(A.Couper(d.libelle, "LBDHArm_Txt", w - S(280)), "LBDHArm_Txt", S(14), h / 2, C.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local e = d.valeurs[self:Index()]
    A.Texte(A.Couper(e and e.nom or "", "LBDHArm_TxtG", S(180)), "LBDHArm_TxtG", w - S(147), h / 2, C.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
vgui.Register("LDT_Closetter_Ligne", LIGNE, "DButton")

-- Bouton arrondi : glyphe, libellé, principal (doré)
local BTN = {}
function BTN:Init() self:SetText("") self:SetCursor("hand") end
function BTN:SetDonnees(glyphe, libelle, principal, clic) self.g, self.l, self.p, self.clic = glyphe, libelle, principal, clic end
function BTN:Paint(w, h)
    local survol = self:IsHovered()
    A.Arrondi(self, 0, 0, w, h, S(8), self.p and (survol and C.orClair or C.or_) or (survol and C.survol or C.panel2))
    local col = self.p and C.surOr or C.texte
    surface.SetFont("LBDHArm_TxtG")
    local tw = surface.GetTextSize(self.l or "")
    local total = tw + (self.g and S(24) or 0)
    local x = (w - total) / 2
    if self.g then A.Texte(self.g, "LBDHArm_Fa", x, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) x = x + S(24) end
    A.Texte(self.l or "", "LBDHArm_TxtG", x, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
function BTN:DoClick() if self.clic then A.Son("clic") self.clic() end end
vgui.Register("LDT_Closetter_Bouton", BTN, "DButton")

-- Barre de défilement fine
function A.Defilement(parent)
    local sc = parent:Add("DScrollPanel")
    sc.LBDH_Clip = true
    local bar = sc:GetVBar()
    bar:SetWide(S(4))
    bar.Paint = nil
    bar.btnUp.Paint = nil
    bar.btnDown.Paint = nil
    bar.btnGrip.Paint = function(me, w, h) A.Arrondi(me, 0, 0, w, h, S(2), C.mute) end
    return sc
end

-- Cadrage : le point visé et la hauteur visible (unités), pour A.Rendu
function A.Cadrage(ent, cadrage)
    -- visage seul (variantes de visage)
    if cadrage == "visage" then return A.Os(ent, "ValveBiped.Bip01_Head1") + Vector(1, 0, 0.5), 11 end
    -- visage et coiffure (variantes qui changent aussi le calot)
    if cadrage == "visagecoiffe" then return A.Os(ent, "ValveBiped.Bip01_Head1") + Vector(1, 0, 2.2), 14.5 end
    if cadrage == "tete" then return A.Os(ent, "ValveBiped.Bip01_Head1") + Vector(0, 0, 1), 24 end
    if cadrage == "portrait" then return A.Os(ent, "ValveBiped.Bip01_Head1") + Vector(0, 0, -1), 20 end
    if cadrage == "buste" then return A.Os(ent, "ValveBiped.Bip01_Spine2") + Vector(0, 0, 5), 40 end
    if cadrage == "bas" then return A.Os(ent, "ValveBiped.Bip01_Pelvis") + Vector(0, 0, -2), 42 end
    return Vector(0, 0, 37), 84
end

-- Taille de rendu des vignettes des boîtes (16/12) : celle d'une boîte sans barre de défilement. Avec la barre, la case
-- a 2 px de moins : la même image y est rognée, au lieu d'un second rendu sous une autre clé (et la préparation en
-- tâche de fond, qui ne connaît pas la boîte, prépare la bonne taille).
function A.TailleVignette(iw, ih)
    local cw = math.floor((S(430) - S(32) - S(10)) / 2) - 2
    if math.abs(iw - cw) <= S(8) then return math.max(iw, cw), ih end
    return iw, ih
end

-- Image d'une vignette : icône PNG, pièce seule (son PNG gardé, sinon son maillage), ou soldat habillé. Avec `pnl`,
-- elle est dessinée en (1, 1, iw, ih) ; sans, seulement préparée (tâche de fond : rien n'est mis en file de calcul).
-- Rend "pret", "attente" (pièce ou maillage pas encore connus) ou "budget" (plus de rendu possible à cette image).
local function ImageTuile(pnl, d, ent, iw, ih, rw, rh)
    local fond = pnl == nil
    local cleI = d.icone
    if isfunction(cleI) then cleI = cleI(fond) end
    local icone = cleI and A.Icone(cleI)
    if icone then
        if pnl then
            -- icône pré-rendue (grades, décorations, écussons…) : nette et alignée
            -- la pièce occupe 80 % du PNG (icones_post.py) : carré agrandi pour qu'elle, et non le PNG, tienne
            -- dans la hauteur ; un ruban (large et plat) remplit ainsi la largeur
            local c = math.min(iw - S(10), ih * 1.18)
            surface.SetMaterial(icone)
            surface.SetDrawColor(255, 255, 255, 255)
            render.PushFilterMin(TEXFILTER.ANISOTROPIC) render.PushFilterMag(TEXFILTER.ANISOTROPIC)
            surface.DrawTexturedRect(1 + (iw - c) / 2, 1 + (ih - c) / 2, c, c)
            render.PopFilterMag() render.PopFilterMin()
        end
        return "pret"
    end
    -- la tenue d'essai et l'habillage ne se font qu'au rendu (image absente du cache), plus à chaque image
    local pc
    if d.piece and not d.dessin then
        pc = d.piece(fond)
        -- la pièce se calcule encore : la vignette se remplit dès qu'elle est connue
        if pc == nil then return "attente" end
    end
    -- la pièce seule (10/11), par son maillage : la même image quelle que soit la tenue, gardée en PNG (16/12)
    local seule, ma, png, provisoire = false, nil, nil, false
    if pc and pc.centre and d.maillage and not d.dessin then
        if d.pngVig == nil then
            d.pngVig = d.nomVig and A.FichierVignette(d.nomVig() .. "_" .. (d.lacetPiece or 0) .. "_" .. rw .. "x" .. rh) or false
        end
        png = d.pngVig or nil
        if png and A.VignetteSurDisque(png) then
            seule = true
        else
            -- son maillage se construit encore (un par image) ; false : pas de maillage propre, l'ancien rendu
            ma = d.maillage(fond)
            if ma == nil then
                -- 18/12 : le maillage se construit encore ; la tuile affichée montre en attendant la pièce sur le
                -- soldat (rendu habituel), plutôt qu'une case vide. La tâche de fond, elle, attend le vrai.
                if fond then return "attente" end
                provisoire = true
            end
            seule = ma and true or false
        end
    end
    -- clé stable (16/12) : la même vignette d'une boîte rouverte reprend son image (la clé était la table de la
    -- vignette, refaite à chaque boîte : tout était re-rendu à chaque point ouvert)
    local cle
    if seule then
        cle = "seule|" .. (png or tostring(ma)) .. "|" .. rw .. "x" .. rh
    else
        cle = (d.cle or tostring(d)) .. "|" .. A.SignatureArmoire(d.armoire) .. "|" .. rw .. "x" .. rh .. (provisoire and "|prov" or "")
    end
    local e = A.VignettePrete(cle, rw, rh, function(fp, sx, sy, sw, sh)
        if seule then
            A.RenduMaillage(fp, sx, sy, sw, sh, ma, pc, d.lacetPiece)
            return
        end
        local tenue = d.armoire:TenueCourante()
        if d.essai then d.essai(tenue) end
        A.Habiller(ent, tenue)
        if d.dessin then
            d.dessin(fp, sx, sy, sw, sh, nil)
        elseif pc and pc.centre then
            A.RenduPiece(fp, ent, sx, sy, sw, sh, pc, d.lacet or 30, nil)
        else
            local cible, hauteur = A.Cadrage(ent, d.cadrage)
            A.Rendu(fp, ent, sx, sy, sw, sh, cible, hauteur, 30, d.lacet or 26, 6, nil, { tete = d.tete })
        end
        -- vignette « Modèle » : le soldat des vignettes reprend le modèle porté (il n'est plus rhabillé à
        -- chaque image, et les ajouts de tenue lisent son modèle)
        local m0 = d.armoire.tenue and d.armoire.tenue.modele
        if m0 and ent:GetModel() ~= m0 then ent:SetModel(m0) end
    end, seule and png or nil)
    if not e then return "budget" end
    if pnl then A.DessinerVignette(pnl, e, 1, 1, iw, ih, rw, rh) end
    return provisoire and "attente" or "pret"
end
A.ImageTuile = ImageTuile

--------------------------------------------------------------------------------
-- Vignette : la pièce seule (d.piece), ou le soldat avec la pièce (d.cadrage), ou « Sans »
-- (d.vide) ; bandeau de nom, coche dorée si portée ; survol = aperçu.
-- d = { armoire, essai = fn(tenue), cadrage, piece = fn -> pièce ou nil, vide, legende, lacet,
--       choisi = fn, clic = fn, survol = fn(entre), dessin = fn(pnl, x, y, w, h, rognage) facultatif }
--------------------------------------------------------------------------------
local TUILE = {}
function TUILE:Init() self:SetText("") self:SetCursor("hand") end
function TUILE:SetDonnees(d) self.d = d end
function TUILE:Paint(w, h)
    local d = self.d
    if not d then return end
    local rogne = A.Rognage(self)
    if rogne == "hors" then return end
    local choisi = d.choisi and d.choisi()
    local survol = self:IsHovered()
    -- v3 : bandeau de légende plus haut (deux lignes de 19 px finissaient à 4 px du bord)
    local bandeau = A.V3 and S(52) or S(46)
    -- v3 : l'image reste dans le contour (liseré or de 2 px sur la vignette choisie), même rayon que lui
    local e = A.V3 and (choisi and S(2) or 1) or 0
    local mra = A.V3 and (S(10) - e) or S(8)
    if A.V3 then
        -- survol : un contour or d'1 px (le liseré plat sous l'image faisait doublon et cassait l'arrondi)
        A.Contour(self, 0, 0, w, h, S(10), choisi and C.tuileOr or (survol and C.panel2 or C.tuile), (choisi or survol) and C.or_ or C.ligne, e)
    else
        A.Arrondi(self, 0, 0, w, h, S(8), choisi and C.tuileOr or (survol and C.panel2 or C.tuile))
    end
    local ent = d.armoire:Modele()
    if d.vide then
        -- « Aucun » : un rond barré, pas de mot répété au-dessus de la légende
        if A.V3 then
            A.Texte(A.G.aucun, "LBDHArm_FaVide", w / 2, (h - bandeau) / 2, C.mute, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            A.Texte(A.G.aucun, "LBDHArm_FaRail", w / 2, (h - bandeau) / 2, Color(255, 255, 255, 60), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    elseif IsValid(ent) then
        A.MasqueArrondi(self, e, e, w - e * 2, h - e * 2, mra)
        local iw, ih = w - 2, h - bandeau
        local rw, rh = A.TailleVignette(iw, ih)
        ImageTuile(self, d, ent, iw, ih, rw, rh)
        A.FinMasque()
        A.ReRognage(rogne)
    end
    -- bas de vignette teinté (ancien style seul ; en v3, plus de 2e masque posé pour rien)
    if not A.V3 then
        A.MasqueArrondi(self, 0, 0, w, h, S(8))
        A.Rect(0, h - bandeau, w, bandeau, choisi and C.or_ or Color(255, 255, 255, 6))
        A.FinMasque()
    end
    -- légende sur deux lignes au besoin (plus de « Meritorious unit commenda… »)
    A.TexteBloc(d.legende or "", w / 2, h - bandeau / 2, w - S(16), choisi and (A.V3 and C.or_ or C.surOr) or C.texte, "LBDHArm_Petit", "LBDHArm_Mini", 2)
    if choisi then
        A.Arrondi(self, S(8), S(8), S(26), S(26), S(13), C.or_)
        A.Texte(A.G.check, "LBDHArm_Fa", S(21), S(21), C.surOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if survol and not choisi and not A.V3 then
        -- liseré doré discret au survol
        A.Rect(S(8), h - bandeau - S(2), w - S(16), S(2), C.or_)
    end
    A.FinRognage(rogne)
end
function TUILE:DoClick() if self.d and self.d.clic then A.Son("clic") self.d.clic() end end
function TUILE:OnCursorEntered() A.Son("survol") if self.d and self.d.survol then self.d.survol(true) end end
function TUILE:OnCursorExited() if self.d and self.d.survol then self.d.survol(false) end end
vgui.Register("LDT_Closetter_Tuile", TUILE, "DButton")

--------------------------------------------------------------------------------
-- Préparation en tâche de fond (16/12, son retour : « les images on les charge toujours sur le moment ») : dès
-- l'ouverture, et après chaque changement de tenue, les vignettes de TOUS les points du soldat (boîtes ouvertes ou
-- non) sont préparées une à une, puis les textures de toutes les pièces sont chargées, une par image. Passer d'un
-- point à l'autre ne rend plus rien : les images sont déjà là, et l'aperçu au survol trouve ses textures chargées.
-- Au plus une opération lourde par image (rendu, relecture d'un PNG ou d'un maillage, chargement d'un matériau),
-- après celles des vignettes visibles (PaintOver de l'armoire). Rien n'est calculé : une pièce jamais vue sur ce PC
-- (ni dans le cache du serveur) attend qu'on ouvre sa boîte, comme avant.
--------------------------------------------------------------------------------
local BUDGET_FOND = 0.002   -- secondes par image pour les vérifications légères
function A.Prechauffer(par)
    A.MesureImage()
    local t = SysTime()
    A.PrechaufferPas(par)
    MES.fondT = MES.fondT + (SysTime() - t)
end
function A.PrechaufferPas(par)
    local rp, ct = par.right, par.center
    if not IsValid(rp) or not IsValid(ct) or not rp.Donnees or not ct.points then return end
    if SysTime() - (par.ouverture or 0) < 0.6 then return end
    -- 16/12 soir : en pause pendant un clic et juste après, et dans l'image d'un calcul de pièce (cl_pieces.lua)
    local PZ = LDT_Closetter.Pieces
    if PZ and PZ.Calme and not PZ.Calme() then return end
    local ent = par:Modele()
    if not IsValid(ent) then return end
    local sig = A.SignatureArmoire(par)
    local pf = par.lbdhPrep
    if not pf or pf.sig ~= sig or pf.points ~= ct.points then
        pf = { sig = sig, points = ct.points, liste = {}, i = 1, mats = {}, matsVus = (pf and pf.matsVus) or {}, j = 1, tours = 0 }
        par.lbdhPrep = pf
        local function Ajouter(p)
            if p.sous then
                for _, sp in ipairs(p.sous) do Ajouter(sp) end
                return
            end
            for _, d in ipairs(rp:Donnees(p) or {}) do pf.liste[#pf.liste + 1] = d end
        end
        for _, p in ipairs(ct.points) do Ajouter(p) end
    end
    local rw, rh = A.TailleVignette(math.floor((S(430) - S(32) - S(10)) / 2) - 2, S(190) - (A.V3 and S(52) or S(46)))
    local t0 = SysTime()
    -- 1. les vignettes
    while pf.i <= #pf.liste do
        local d = pf.liste[pf.i]
        if not d.vide then
            if FrameNumber() ~= ATLAS.image then ATLAS.image, ATLAS.budget = FrameNumber(), 0 end
            local avant = ATLAS.budget
            local etat = ImageTuile(nil, d, ent, rw, rh, rw, rh)
            if etat == "budget" then return end
            if etat == "attente" then pf.attente = true end
            -- textures de la pièce, à charger ensuite
            local pc = d.piece and d.piece(true)
            if pc and pc.mats then
                for m in pairs(pc.mats) do
                    if not pf.matsVus[m] then pf.matsVus[m] = true pf.mats[#pf.mats + 1] = m end
                end
            end
            pf.i = pf.i + 1
            if ATLAS.budget > avant then return end
        else
            pf.i = pf.i + 1
        end
        if SysTime() - t0 > BUDGET_FOND then return end
    end
    -- 2. les textures des pièces : charger le matériau et ses textures maintenant plutôt qu'au premier survol
    if pf.j <= #pf.mats then
        local m = Material(pf.mats[pf.j])
        if m and not m:IsError() then m:Width() end
        pf.j = pf.j + 1
        return
    end
    -- 3. des pièces attendaient leur calcul (boîte ouverte entre-temps) : un nouveau tour, 2 s plus tard, trois au plus
    if pf.attente and pf.tours < 3 then
        pf.prochain = pf.prochain or RealTime() + 2
        if RealTime() >= pf.prochain then pf.i, pf.attente, pf.prochain, pf.tours = 1, nil, nil, pf.tours + 1 end
    end
end

-- Petite pilule discrète (cadrages, poses) : texte ou glyphe, dorée quand active
local PIL = {}
function PIL:Init() self:SetText("") self:SetCursor("hand") end
-- d = { texte, glyphe, actif = fn, clic = fn }
function PIL:SetDonnees(d)
    self.d = d
    surface.SetFont("LBDHArm_Mini")
    local tw = surface.GetTextSize(d.texte or "")
    self:SetSize(tw + S(28) + (d.glyphe and S(20) or 0), S(34))
end
function PIL:Paint(w, h)
    local d = self.d
    if not d then return end
    local actif = d.actif and d.actif()
    local survol = self:IsHovered()
    if A.V3 then
        -- segment d'une barre de la lib (06/11) : le choix actif en relief, texte doré ; la barre est dessinée derrière
        if actif or survol then A.Arrondi(self, S(2), S(2), w - S(4), h - S(4), (h - S(4)) / 2, actif and C.panel2 or C.survol) end
        local col = actif and C.or_ or (survol and C.texte or C.dim)
        A.Texte(d.texte or "", "LBDHArm_Mini", w / 2, h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    A.Arrondi(self, 0, 0, w, h, h / 2, actif and C.verre2 or (survol and C.verre2 or C.verre))
    local col = actif and C.or_ or (survol and C.texte or C.dim)
    local x = S(14)
    if d.glyphe then A.Texte(d.glyphe, "LBDHArm_FaP", x, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) x = x + S(20) end
    A.Texte(d.texte or "", "LBDHArm_Mini", x, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
function PIL:DoClick() if self.d and self.d.clic then A.Son("clic") self.d.clic() end end
vgui.Register("LDT_Closetter_Pilule", PIL, "DButton")

-- Grille d'enfants de taille fixe, `colonnes` par ligne, ancrée en haut
function A.Grille(parent, colonnes, hauteur, n, fabrique)
    local g = parent:Add("DPanel")
    g:Dock(TOP)
    g.Paint = nil
    local lignes = math.ceil(n / colonnes)
    g:SetTall(math.max(0, lignes * hauteur + (lignes - 1) * S(10)))
    g.enfants = {}
    for i = 1, n do g.enfants[i] = fabrique(g, i) end
    g.PerformLayout = function(me, w, h)
        local cw = (w - (colonnes - 1) * S(10)) / colonnes
        for i, e in ipairs(me.enfants) do
            local c, l = (i - 1) % colonnes, math.floor((i - 1) / colonnes)
            e:SetPos(math.floor(c * (cw + S(10))), l * (hauteur + S(10)))
            e:SetSize(math.floor(cw), hauteur)
        end
    end
    return g
end

