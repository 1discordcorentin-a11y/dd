-- oink.industries
-- lua source: addons/ark_inventaire/lua/ark_inventaire/cl_inv_menu.lua
-- ═══════════════════════════════════════════════════════════════
--  ARK_INV — l'ecran
-- ═══════════════════════════════════════════════════════════════
--
-- La geometrie vient de la maquette, en fractions du cadre 16/9. Rien n'est
-- mesure au jugé : chaque nombre est celui du fichier livre.
--
-- CE QUI CHANGE PAR RAPPORT A L'ANCIEN ECRAN, ET C'EST TOUT LE SUJET :
--
--   - il n'y a plus UN PANNEAU PAR CASE. L'ancien detruisait et recreait ~230
--     panneaux Derma a chaque rafraichissement, dont une DModelPanel par objet,
--     chacune creant une entite et un cam.Start3D par image. Ici tout est
--     dessine dans un seul Paint, a partir d'une liste recalculee.
--   - il ne se RECONSTRUIT jamais. L'ancien appelait content:Clear() a chaque
--     message serveur, et un equipement en declenchait deux a trois d'affilee.
--   - il n'ATTEND pas le serveur. Ce qu'on voit vient de ARK_INV.Etat, qui
--     empile les gestes en vol par-dessus la verite connue.

if not CLIENT then return end

ARK_INV = ARK_INV or {}
if not ARK_INV.Actions then include("ark_inventaire/cl_inv_actions.lua") end
local ETAT   = ARK_INV.Etat
local RESEAU = ARK_INV.Reseau
local CAT    = ARK_INV.Cat

-- Fermer l'ancienne instance avant un rechargement client.
if ARK_INV.Fermer then ARK_INV.Fermer() end

local function Vue()
    return ARK_INV.Apercu and ARK_INV.Apercu.vue or ETAT.Vue()
end

-- ── LA GEOMETRIE DE LA MAQUETTE ───────────────────────────────────────────
local GEO = {
    close   = { 0.95917, 0.03000, 0.02083, 0.03704 },
    pp      = { 0.03409, 0.02728, 0.07765, 0.13805 },
    name    = { 0.11458, 0.05370 },
    lvl     = { 0.11927, 0.09649 },
    ryoIco  = { 0.11822, 0.12315, 0.01172, 0.02083 },
    ryo     = { 0.13349, 0.12500 },
    ryoClic = { 0.11500, 0.11900, 0.18000, 0.03400 },
    tabObj  = { 0.03073, 0.26800, 0.03940, 0.02240 },
    tabSep  = { 0.07250, 0.26830, 0.01220, 0.02170 },
    tabCos  = { 0.08700, 0.26800, 0.07560, 0.02240 },
    -- Troisieme onglet (14/11/2026) : meme ecart que entre les deux premiers.
    tabSep2 = { 0.16500, 0.26830, 0.01220, 0.02170 },
    tabSkin = { 0.17950, 0.26800, 0.03900, 0.02240 },
    compt   = { 0.37250, 0.30815, 0.06500, 0.04700 },
    count   = { 0.38250, 0.32050 },
    grid    = { 0.03073, 0.37315, 0.40677, 0.49965 },
    scroll  = { 0.44375, 0.37870, 0.00417, 0.49444 },
    model   = { 0.53300, 0.06340, 0.36000, 0.90000 },
    recherche = { 0.25500, 0.26000, 0.18300, 0.03300 },
    stats = { 0.12500, 0.88800, 0.22000, 0.04200 },
    marche = { 0.35700, 0.88800, 0.08100, 0.04200 },
    academie = { 0.03073, 0.88800, 0.08700, 0.04200 },   -- ouvre le Livre de l'Academie
}
local FILTER_Y, FILTER_W, FILTER_H = 0.30900, 0.02660, 0.04530
local FILTER_X = { 0.03073, 0.06303, 0.09533, 0.12763, 0.15993 }

-- Les cases d'equipement : { gauche, haut, largeur, hauteur, rotation }
-- Huit par onglet, plus trois dans l'onglet cosmetique : catalyseur et empreintes
-- a mi-hauteur de chaque cote, dans le creux entre la 3e et la 4e case, et l'aura
-- de recharge au-dessus de la tete. Un
-- onglet n'utilise que les cases de sa liste (CAT.EQUIP) : voir NbCases.
local EQUIP = {
    { 0.61782, 0.71605, 0.05495, 0.10070,   -3.42 },
    { 0.79457, 0.72123, 0.05495, 0.10070, -176.58 },
    { 0.79888, 0.58893, 0.06496, 0.11902,  166.25 },
    { 0.79570, 0.32770, 0.06496, 0.11902, -149.34 },
    { 0.76040, 0.20793, 0.05495, 0.10070, -166.51 },
    { 0.59681, 0.58375, 0.06496, 0.11902,   13.75 },
    { 0.59482, 0.31810, 0.06496, 0.11902,  -30.66 },
    { 0.64756, 0.20393, 0.05495, 0.10070,  -13.49 },
    { 0.58700, 0.45900, 0.05495, 0.10070,   -8.00 },
    { 0.80900, 0.46300, 0.05495, 0.10070,  172.00 },
    -- 11 : aura de recharge (onglet cosmetique), au-dessus de la tete du mannequin
    { 0.71950, 0.08500, 0.05495, 0.10070,    0.00 },
}
-- Plus d'air autour du mannequin, avec la meme geometrie pour le clic et le dessin.
for _, e in ipairs(EQUIP) do
    e[1] = e[1] + (e[1] < 0.72 and -0.035 or 0.035) - e[3] * 0.06
    e[2] = e[2] - e[4] * 0.06
    e[3], e[4] = e[3] * 1.12, e[4] * 1.12
end
local GRID_COLS   = 6
local SLOT_ASPECT = 132 / 128
local GRID_SLOTS  = 40

local ICONES_FILTRE = {
    menu      = "ark_inventaire/cat/ark_inv_cat_menu.png",
    tenue     = "ark_inventaire/cat/ark_inv_cat_tenue.png",
    shuriken  = "ark_inventaire/cat/ark_inv_cat_shuriken.png",
    nutrition = "ark_inventaire/cat/ark_inv_cat_nutrition.png",
    hammer    = "ark_inventaire/cat/ark_inv_cat_hammer.png",
}

local SND = {
    open = "arkaia/inventaire/ark_inv_open.wav", close = "arkaia/inventaire/ark_inv_close.wav",
    hover = "arkaia/inventaire/ark_inv_hover.wav", select = "arkaia/inventaire/ark_inv_select.wav",
    toggle = "arkaia/inventaire/ark_inv_toggle.wav", equip = "arkaia/inventaire/ark_inv_equip.wav",
    unequip = "arkaia/inventaire/ark_inv_unequip.wav", popup = "arkaia/inventaire/ark_inv_popup.wav",
    error = "arkaia/inventaire/ark_inv_error.wav",
}
-- Originaux a gain reduit : legerement au-dessus des fichiers doux (0.30 / 0.12).

local REPERES = {
    main = { "Épée", "katana" }, gants = { "Gants", "gants" },
    collier = { "Collier", "collier" }, bague = { "Bague", "bague" },
    kunai = { "Kunai", "kunai" }, haut = { "Haut", "haut" },
    bas = { "Pantalon", "bas" }, bottes = { "Bottes", "bottes" },
    masque = { "Masque", "masque" }, vetement = { "Tenue", "tenue" },
    pet = { "Compagnon", "pet" }, accessoire = { "Accessoire 1", "masque" },
    chapeau = { "Chapeau", "chapeau" }, sac_a_dos = { "Sac à dos", "sac" },
    animal = { "Animal", "pet" }, accessoire2 = { "Accessoire 2", "masque" },
    -- Le 3e champ : chemin complet du repere quand il n'est pas dans ark_inventaire/reperes
    -- (ceux-ci sont livres avec les effets, article Workshop des particules).
    catalyseur = { "Catalyseur", "catalyseur", "slayn/arkaia/arkaia_catalyseurs/ui/repere_catalyseur.png" },
    empreinte = { "Empreintes", "empreinte", "slayn/arkaia/arkaia_catalyseurs/ui/repere_empreinte.png" },
    aura = { "Aura", "aura", "slayn/arkaia/arkaia_catalyseurs/ui/repere_aura.png" },
}
for _, r in pairs(REPERES) do r[3] = r[3] or ("ark_inventaire/reperes/" .. r[2] .. ".png") end

-- ZERO ALLOCATION DANS LE CHEMIN DE RENDU. Les couleurs sont hoistees et
-- reutilisees ; une Color() par image, sur quarante cases, c'est quarante
-- tables jetees au ramasse-miettes a chaque frame.
local C_BLANC   = Color(255, 255, 255)
local C_OR      = Color(255, 195, 0)
local C_VOILE   = Color(6, 5, 4, 200)
local C_CUR     = Color(221, 221, 221)
local C_MAX     = Color(255, 255, 255, 138)
local C_SURVOL  = Color(255, 205, 120, 150)
local C_NOIR    = Color(0, 0, 0)
local C_SCRATCH = Color(255, 255, 255)
local function C(r, g, b, a)
    C_SCRATCH.r, C_SCRATCH.g, C_SCRATCH.b, C_SCRATCH.a = r, g, b, a or 255
    return C_SCRATCH
end

-- ── LE CADRE ──────────────────────────────────────────────────────────────
local SX, SY, SW, SH = 0, 0, 1, 1
local function X(f) return SX + f * SW end
local function Y(f) return SY + f * SH end
local function W(f) return f * SW end
local function H(f) return f * SH end
local function R(g) return X(g[1]), Y(g[2]), W(g[3]), H(g[4]) end
local function F(s) return ARK_INV.Font(s) end
local function FL(s) return "ArkInv_Lecture_" .. s end
local function inRect(mx, my, x, y, w, h) return mx >= x and mx <= x + w and my >= y and my <= y + h end
local function approach(c, t, r) return c + (t - c) * (1 - math.exp(-RealFrameTime() * r)) end

-- LES MATERIAUX SE CHARGENT UNE FOIS. L'ancien ecran rappelait Material() a
-- chaque ouverture et trois fois par rafraichissement.
local MAT_PLEIN = Material("vgui/white")
local MAT_DEGRADE = Material("vgui/gradient-d")
local matCache = {}
local function M(p)
    local m = matCache[p]
    if m == nil then
        -- Les cadres sont livres en 4x : filtrer leur reduction evite que les
        -- traits fins scintillent pendant le defilement et les rotations.
        m = Material(p, "smooth mips")
        matCache[p] = m
    end
    -- On ne dessine JAMAIS un materiau d'erreur : le damier rose au milieu de
    -- l'ecran est pire qu'une case vide.
    if m:IsError() then return nil end
    return m
end

local function img(p, x, y, w, h, col)
    local m = M(p)
    if not m then return end
    surface.SetMaterial(m)
    surface.SetDrawColor(col or C_BLANC)
    surface.DrawTexturedRect(x, y, w, h)
end

local function imgRot(p, cx, cy, w, h, ang, col)
    local m = M(p)
    if not m then return end
    surface.SetMaterial(m)
    surface.SetDrawColor(col or C_BLANC)
    surface.DrawTexturedRectRotated(cx, cy, w, h, -ang)
end

local function DimensionsMateriau(m)
    -- $realwidth/$realheight existent sur les PNG importes, mais peuvent
    -- etre absents (nil) sur une cible de rendu ou un materiau VMT.
    -- Capturer d'abord : certaines fonctions C ne rendent AUCUNE valeur.
    -- tonumber(m:GetInt(...)) recoit alors zero argument, meme avec « or 0 ».
    local mw, mh = m:GetInt("$realwidth"), m:GetInt("$realheight")
    mw, mh = tonumber(mw) or 0, tonumber(mh) or 0
    if mw <= 0 or mh <= 0 then
        mw, mh = m:Width(), m:Height()
        mw, mh = tonumber(mw) or 1, tonumber(mh) or 1
    end
    return math.max(1, mw), math.max(1, mh)
end

local function imgContenue(p, x, y, w, h, col)
    local m = M(p)
    if not m then return end
    local mw, mh = DimensionsMateriau(m)
    local scale = math.min(w / math.max(1, mw), h / math.max(1, mh))
    img(p, x + (w - mw * scale) / 2, y + (h - mh * scale) / 2, mw * scale, mh * scale, col)
end

-- Texte a interlettrage, comme la maquette. On mesure caractere par caractere ;
-- ces chaines sont courtes et ne changent qu'a l'achat.
local function texteEspace(txt, taille, x, y, col, em)
    local f = F(taille)
    surface.SetFont(f)
    local extra = (em or 0) * taille * (SW / 1920)
    local cx = x
    for i = 1, #txt do
        local ch = txt:sub(i, i)
        draw.SimpleText(ch, f, cx, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        cx = cx + surface.GetTextSize(ch) + extra
    end
    return cx
end

-- IL FOND DU NOIR VERS LA RARETE, PAS DE TRANSPARENT VERS OPAQUE.
--
-- Je faisais varier l'ALPHA en gardant la teinte : le haut de la case laissait
-- donc passer le decor, et toute la case etait la couleur de rarete delavee. La
-- maquette peint du noir OPAQUE en haut vers la couleur OPAQUE en bas — le fond
-- ne traverse jamais, et c'est ce qui donne aux cases leur profondeur.
--
-- Les arguments restent NUMERIQUES a dessein : le helper de couleur du fichier
-- rend une table de brouillon unique et partagee, donc deux couleurs passees a
-- la meme fonction s'effondreraient sur la derniere ecrite.
local function FondRarete(cx, cy, w, h, rar, ang, survol)
    -- Fond natif sous le cadre dessine d'origine : pas de nouvel habillage.
    surface.SetMaterial(MAT_PLEIN)
    surface.SetDrawColor(10, 8, 9, 245)
    surface.DrawTexturedRectRotated(cx, cy, w, h, -(ang or 0))
    if rar then
        surface.SetMaterial(MAT_DEGRADE)
        local force = survol and 0.80 or 0.65
        surface.SetDrawColor(rar.r * force, rar.g * force, rar.b * force, 210)
        surface.DrawTexturedRectRotated(cx, cy, w, h, -(ang or 0))
    end
end

local function couper(txt, font, maxw)
    surface.SetFont(font)
    local lignes, cur = {}, ""
    for _, mot in ipairs(string.Explode(" ", txt or "")) do
        local essai = cur == "" and mot or (cur .. " " .. mot)
        if surface.GetTextSize(essai) > maxw and cur ~= "" then
            lignes[#lignes + 1] = cur ; cur = mot
        else
            cur = essai
        end
    end
    if cur ~= "" then lignes[#lignes + 1] = cur end
    return lignes
end

-- ── L'ETAT DE L'ECRAN ─────────────────────────────────────────────────────
local ui, frame

-- Hoistee : trois paires reconstruites a chaque image dans le chemin de rendu.
local BOUTONS_FICHE = {
    { "delete", "ark_inventaire/ark_inv_delete.png" },
    { "give",   "ark_inventaire/ark_inv_give.png"   },
    { "sell",   "ark_inventaire/ark_inv_sell.png"   },
}

local function snd(s)
    local lp = LocalPlayer()
    if sound and sound.Play and IsValid(lp) then
        sound.Play(s, lp:GetPos(), 0, 100, s == SND.hover and 0.16 or 0.38)
    else
        surface.PlaySound(string.gsub(s, "inventaire/", "inventaire/doux/"))
    end
end

local function Survol(cle)
    if cle and cle ~= ui.survol and CurTime() - (ui.survolT or 0) > 0.15 then
        snd(SND.hover) ; ui.survolT = CurTime()
    end
    ui.survol = cle
end

-- ── LA LISTE VISIBLE ──────────────────────────────────────────────────────
--
-- Recalculee a la demande depuis l'etat affiche, et MISE EN CACHE tant que ni
-- l'inventaire ni le filtre n'ont bouge : la recomposer a chaque image ferait
-- quarante tables par frame pour rien.
local function Signature(vue)
    -- ELLE DOIT VOIR CE QUI EST DANS LA CASE, PAS SEULEMENT COMBIEN.
    -- Elle ne melait que l'indice et la quantite : echanger deux objets de meme
    -- quantite donnait la meme somme, et la grille restait figee sur l'ancien
    -- agencement jusqu'a ce qu'autre chose bouge.
    local n = 0
    for i, s in pairs(vue.bag or {}) do
        local id = tostring(s.item)
        n = n + i * 31 + (s.qty or 1) * 7 + #id * 13
            + (string.byte(id, 1) or 0) + (string.byte(id, -1) or 0) * 3
    end
    return n .. "|" .. ui.onglet .. "|" .. ui.filtre .. "|" .. tostring(vue.main) .. "|" .. (ui.recherche or "")
end

-- LE SAC N'A PAS DE PLAFOND, LA GRILLE SUIT.
--
-- GRID_SLOTS est la taille de la maquette, pas une capacite : rien ne borne
-- l'index cote serveur. Le rangement dans la premiere case libre balaye sans
-- limite (sv_inventory_core FindFreeSlot, et une quinzaine d'autres chemins :
-- boutiques, craft, missions, commandes SAM), et le menage de tier renvoie
-- l'equipement hors grade dans le sac par ce meme chemin. Un index au-dela de
-- 40 est donc normal, il est persiste tel quel en base, et il revient identique
-- a la reconnexion. S'arreter a 40 pour dessiner, c'est perdre l'objet de vue
-- pour de bon. L'ancien ecran grandissait deja sur l'index le plus haut occupe.
local function BorneGrille(vue)
    local n = GRID_SLOTS
    for i in pairs(vue.bag or {}) do
        if i > n then n = i end
    end
    return n
end

-- ── L'ONGLET DES SKINS DE KATANA ──────────────────────────────────────────
--
-- Un skin de katana n'est pas un objet du sac : c'est un deblocage du COMPTE
-- (ArkBoutique.Unlocks), porte par le personnage (NW Ark_KatanaSkinID). L'onglet
-- montre ceux du compte, la lame d'origine en tete ; un clic equipe, un clic sur
-- celui qu'on porte le retire. Le serveur verifie le deblocage
-- (sv_katana_skin.lua) : rien ne se decide ici.
local function SkinsDispo()
    return ArkKatanaSkins ~= nil and ArkKatanaSkins.List ~= nil and not ARK_INV.Apercu
end

local function SkinPorte()
    local lp = LocalPlayer()
    return IsValid(lp) and lp:GetNWString("Ark_KatanaSkinID", "") or ""
end

-- Le geste part tout de suite a l'ecran : le skin vise passe pour porte le
-- temps que le serveur reponde (ou une seconde et demie au plus).
local function SkinAffiche()
    local p = SkinPorte()
    local v = ui.skinVise
    if v and CurTime() < v.t and v.id ~= p then return v.id, true end
    return p, false
end

-- La lame d'origine se montre avec le katana tenu s'il porte des skins.
local function PorteurAffiche(vue)
    local m = vue and vue.main
    if m and ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(m) then return m end
    return "katana_1"
end

local function ListeSkins(vue)
    local unl = ArkBoutique and ArkBoutique.Unlocks
    local porte = SkinPorte()
    local sig = tostring(unl) .. "|" .. porte .. "|" .. (ui.recherche or "") .. "|" .. tostring(vue.main)
    if ui.skinsSig == sig and ui.skinsListe and CurTime() < (ui.skinsVerifier or 0) then return ui.skinsListe end
    -- relue de temps en temps : un nom de catalogue arrive apres coup
    ui.skinsVerifier = CurTime() + 2

    local out, total, possedes = {}, 0, 0
    local q = ui.recherche or ""
    if q == "" then
        local base = PorteurAffiche(vue)
        out[1] = { skin = true, id = "", item = base, cfg = CAT.Fiche(base), nom = "Lame d'origine" }
    end
    local vus = {}
    for _, s in ipairs(ArkKatanaSkins.List) do
        local id = s.boutique_id
        if id and not vus[id] then
            vus[id] = true
            total = total + 1
            -- Le skin PORTE s'affiche toujours, meme sans deblocage au compte
            -- (cadeau du staff, ancien equipement) : il reste equipe, le joueur
            -- doit le voir la ou il s'attend a le trouver.
            local possede = unl and unl[id] == true
            if possede then possedes = possedes + 1 end
            if possede or id == porte then
                local cfg = CAT.Fiche(id)
                local nom = (cfg and cfg.name) or s.name or id
                if q == "" or string.find(string.lower(nom), q, 1, true) then
                    out[#out + 1] = { skin = true, id = id, item = id, nom = nom,
                        cfg = cfg or { name = nom, model = s.model, skin = s.skin or 0, rarity = "commun" } }
                end
            end
        end
    end
    -- Des rangees pleines, comme la grille du sac.
    local cible = math.max(24, math.ceil(#out / GRID_COLS) * GRID_COLS)
    while #out < cible do out[#out + 1] = {} end
    ui.skinsSig, ui.skinsListe, ui.skinsTotal, ui.skinsPossedes = sig, out, total, possedes
    return out
end

local function Liste(vue)
    if ui.onglet == "skins" then return ListeSkins(vue) end
    local sig = Signature(vue)
    if ui.listeSig == sig and CurTime() < (ui.listeVerifier or 0) then return ui.liste end
    ui.listeVerifier = CurTime() + 0.25

    local out = {}
    for i = 1, BorneGrille(vue) do
        local s = vue.bag[i]
        local cfg = s and CAT.Fiche(s.item)
        local garde
        if not s then
            -- Une case vide n'a de sens que sans filtre : sous filtre, la grille
            -- se recompacte, comme la maquette le fait.
            garde = (ui.filtre == "menu" and (ui.recherche or "") == "")
        else
            garde = (CAT.Onglet(cfg) == ui.onglet)
                and (ui.filtre == "menu" or CAT.Categorie(cfg) == ui.filtre)
            if garde and (ui.recherche or "") ~= "" then
                garde = string.find(string.lower(cfg and cfg.name or s.item), ui.recherche, 1, true) ~= nil
            end
        end
        if garde then out[#out + 1] = { slot = i, pile = s, cfg = cfg } end
    end
    -- Deux rangees apres le dernier objet, meme sous un filtre vide.
    -- Les cases ajoutees pointent uniquement vers des emplacements libres du sac.
    local dernier, utilises = 0, {}
    for n, c in ipairs(out) do
        utilises[c.slot] = true
        if c.pile then dernier = n end
    end
    local cible = math.max(24, math.ceil(dernier / GRID_COLS) * GRID_COLS + GRID_COLS * 2)
    cible = math.ceil(math.max(cible, #out) / GRID_COLS) * GRID_COLS
    local libre = 1
    while #out < cible do
        while vue.bag[libre] or utilises[libre] do libre = libre + 1 end
        if libre > 65535 then break end
        out[#out + 1] = { slot = libre }
        utilises[libre] = true
    end
    ui.listeSig, ui.liste = sig, out
    return out
end

local function Metriques()
    local ecartX = W(7 / 1920)
    local ecartY = W(9 / 1920)
    local cw = (W(GEO.grid[3]) - (GRID_COLS - 1) * ecartX) / GRID_COLS
    local ch = cw * SLOT_ASPECT
    local x0, y0 = X(GEO.grid[1]), Y(GEO.grid[2])
    local hauteur = H(GEO.grid[4])
    local rangees = math.max(1, math.floor((hauteur + ecartY) / (ch + ecartY)))
    return cw, ch, x0, y0, ecartX, ecartY, hauteur, rangees
end

local function MaxDefilement(vue)
    local _, _, _, _, _, _, _, rangees = Metriques()
    return math.max(0, math.ceil(#Liste(vue) / GRID_COLS) - rangees)
end

local function Cases(vue, defilement)
    local cw, ch, x0, y0, ecartX, ecartY, hauteur = Metriques()
    local liste = Liste(vue)
    local out = {}
    for i = 1, #liste do
        local r = math.floor((i - 1) / GRID_COLS)
        local c = (i - 1) % GRID_COLS
        local y = math.Round(y0 + (r - defilement) * (ch + ecartY))
        if y + ch > y0 - 1 and y < y0 + hauteur + 1 then
            local e = liste[i]
            out[#out + 1] = { x = x0 + c * (cw + ecartX), y = y, w = cw, h = ch,
                              slot = e.slot, pile = e.pile, cfg = e.cfg,
                              skin = e.skin, id = e.id, item = e.item, nom = e.nom }
        end
    end
    return out, cw, ch, x0, y0, hauteur
end

-- Nombre de cases de l'onglet courant : huit pour les objets, dix pour les
-- cosmetiques. Une case au-dela de la liste n'est ni dessinee ni cliquable.
-- L'onglet des skins montre les cases des objets : celle de l'arme surtout.
local function OngletEquip()
    return ui.onglet == "skins" and "objet" or ui.onglet
end

local function NbCases()
    local l = ui and CAT.EQUIP[OngletEquip()]
    return math.min(l and #l or 8, #EQUIP)
end

local function EquipSous(mx, my)
    for i = 1, NbCases() do
        local e = EQUIP[i]
        local cx, cy = X(e[1]) + W(e[3]) / 2, Y(e[2]) + H(e[4]) / 2
        local hw, hh = W(e[3]) / 2, H(e[4]) / 2
        local a = math.rad(e[5])
        local dx, dy = mx - cx, my - cy
        local rx, ry = dx * math.cos(a) + dy * math.sin(a), -dx * math.sin(a) + dy * math.cos(a)
        if math.abs(rx) <= hw and math.abs(ry) <= hh then return i end
    end
end

local function RectFiltre(i) return X(FILTER_X[i]), Y(FILTER_Y), W(FILTER_W), H(FILTER_H) end

-- L'emplacement du jeu derriere la i-eme case de l'onglet courant.
local function SlotDe(i)
    local l = CAT.EQUIP[OngletEquip()]
    return l and l[i] or nil
end

local function ObjetEquipe(vue, def)
    if not def then return nil end
    if def.type == "main" then return vue.main end
    return vue.equipment and vue.equipment[def.slot] or nil
end

-- EN COMBAT, CE QU'ON PORTE NE SE RETIRE PAS. Le serveur tranche
-- (ArkInventory.RefusRetraitEnCombat) ; ici, seulement le confort : la case est
-- grisee, et le geste part sans etre joue d'avance pour que le serveur dise
-- pourquoi et combien de temps encore. Les regles sont celles d'ark_inventory
-- (ArkInventoryUtils), relues a l'appel : cet addon se charge avant lui.
local function EnCombatVerrouille()
    local U = ArkInventoryUtils
    if ARK_INV.Apercu or not (U and U.VerrouCombatActif) then return false end
    return U.VerrouCombatActif(LocalPlayer())
end

local function SlotVerrouille(def)
    local U = ArkInventoryUtils
    if not (def and U and U.SlotVerrouilleEnCombat) then return false end
    return U.SlotVerrouilleEnCombat(def.type, def.slot)
end

-- Vrai si toucher a cette case ferait quitter le corps a une piece portee.
function ARK_INV.CaseVerrouillee(vue, def)
    return SlotVerrouille(def) and ObjetEquipe(vue, def) ~= nil and EnCombatVerrouille()
end

-- ── LE MODELE 3D ──────────────────────────────────────────────────────────
--
-- UN SEUL, cree a l'ouverture et detruit a la fermeture. L'ancien ecran en
-- creait un PAR CASE OCCUPEE, recree a chaque rafraichissement — autant
-- d'entites clientes et autant de cam.Start3D par image.
-- La pose demandee en priorite, puis les attentes compatibles des autres modeles.
local SEQS = { "pose_standing_01", "arkaia_idle_pose_custom", "idle_subtle", "idle_all_01", "menu_combine_idle",
               "idle", "cidle_all", "idle_fist" }

-- ── LE MANNEQUIN ──────────────────────────────────────────────────────────
--
-- Le corps et les accessoires suivent le joueur ; la tete est habillee avec
-- la fonction commune du Character Creator et ses donnees synchronisees.

-- Un modele porte jusqu'a une poignee de sous-materiaux ; on les recopie tous,
-- c'est la que sont la peau, les yeux et la couleur de cheveux.
local function CopierSousMateriaux(src, dst)
    if not (IsValid(src) and IsValid(dst)) then return end
    local mats = src:GetMaterials()
    for i = 1, (mats and #mats or 0) do
        local sm = src:GetSubMaterial(i - 1)
        if sm and sm ~= "" then dst:SetSubMaterial(i - 1, sm) end
    end
end

local function CopierBodygroups(src, dst)
    if not (IsValid(src) and IsValid(dst)) then return end
    for i = 0, dst:GetNumBodyGroups() - 1 do
        dst:SetBodygroup(i, src:GetBodygroup(i) or 0)
    end
end

local function BatirModele()
    local lp = LocalPlayer()
    if not IsValid(lp) then return nil end

    local corps = ClientsideModel(lp:GetModel() or "models/player/kleiner.mdl", RENDERGROUP_OPAQUE)
    if not IsValid(corps) then return nil end
    corps:SetNoDraw(true)
    corps:SetPos(vector_origin)
    corps:SetSkin(lp:GetSkin() or 0)
    CopierBodygroups(lp, corps)
    CopierSousMateriaux(lp, corps)
    corps.GetPlayerColor = function() return lp:GetPlayerColor() end

    -- « Bad pstudiohdr » veut dire en-tete de modele absent, pas mauvaise
    -- sequence : on ne demande une sequence que si le modele repond.
    if (corps:GetSequenceCount() or 0) > 0 then
        local seq = 0
        for _, nom in ipairs(SEQS) do
            local k = corps:LookupSequence(nom)
            if k and k >= 0 then seq = k break end
        end
        corps:ResetSequence(seq) ; corps:SetCycle(0) ; corps:SetPlaybackRate(1)
    end

    -- TOUT CE QUE LE JOUEUR PORTE, sans avoir a le nommer : la tete, les
    -- cheveux quand ils sont une entite ; les cosmetiques portes n'en sont pas
    -- (voir LES COSMETIQUES PORTES plus bas). On clone
    -- ses enfants tels quels et on les fusionne aux os du corps.
    local piece = { corps }
    local tete
    local apparence = ArkPlayerModels and ArkPlayerModels[lp:EntIndex()]
    local habiller = apparence and ARK_HabillerTete and IsValid(lp.ARKHead)
    local aCopier = {}
    if IsValid(lp.ARKHead) then aCopier[#aCopier + 1] = lp.ARKHead end
    for _, e in ipairs(lp:GetChildren() or {}) do
        if IsValid(e) and e ~= lp.ARKHead and
            (not habiller or e ~= lp.ARKHead.ArkCheveux) and
            not (IsValid(lp.ARKHead) and (e == lp.ARKHead._ArkPil or e == lp.ARKHead._ArkPil2)) and e:GetModel() and e:GetClass() == "class C_BaseFlex" then
            aCopier[#aCopier + 1] = e
        end
    end

    for _, src in ipairs(aCopier) do
        local c = ClientsideModel(src:GetModel(), RENDERGROUP_OPAQUE)
        if IsValid(c) then
            c:SetNoDraw(true)
            c:SetParent(corps)
            c:AddEffects(EF_BONEMERGE)
            c:SetSkin(src:GetSkin() or 0)
            CopierBodygroups(src, c)
            CopierSousMateriaux(src, c)
            c:SetFlexScale(src:GetFlexScale()) -- meme echelle des formes que la tete du monde
            if src.GetPlayerColor then c.GetPlayerColor = function() return src:GetPlayerColor() end end
            if src == lp.ARKHead then tete = c end
            -- Les expressions du visage sont portees par l'entite, pas par le
            -- modele : sans elles, le visage repart neutre.
            if src.ARK_Flexes then
                c.ARK_Flexes = src.ARK_Flexes
                for nom, poids in pairs(src.ARK_Flexes) do
                    local id = c:GetFlexIDByName(nom)
                    if id and id >= 0 then c:SetFlexWeight(id, poids or 0) end
                end
            end
            piece[#piece + 1] = c
        end
    end

    -- Meme habillage que le Character Creator : peau, iris, marques et cheveux separes.
    if habiller and IsValid(tete) then
        ARK_HabillerTete(tete, corps, {
            owner = lp, subMats = apparence.subMats, hairBG = apparence.hairBG,
            skin = apparence.skin, bodySkin = lp:GetSkin(), flexes = apparence.flexes
        })
        if IsValid(tete.ArkCheveux) then
            tete.ArkCheveux:SetNoDraw(true)
            -- Le RenderOverride du monde masque les cheveux des tetes en NoDraw.
            tete.ArkCheveux.RenderOverride = nil
            piece[#piece + 1] = tete.ArkCheveux
        end
    end
    corps.ArkPieces, corps.ArkTete = piece, tete
    return corps
end

-- ── LES COSMETIQUES PORTES ────────────────────────────────────────────────
--
-- ACCESSOIRES, CHAPEAU, MASQUE ET SAC NE SONT PAS DES ENFANTS DU JOUEUR. Leurs
-- renderers (ark_accessories, ark_items) les dessinent a la main dans
-- PostPlayerDraw, sans parent ni fusion aux os : le clonage des enfants
-- ci-dessus ne les a jamais vus. Le mannequin ne montrait donc que la tenue,
-- et un cosmetique equipe restait invisible dans l'apercu (« je place mes
-- cosmetiques et je ne vois rien », « le chapeau d'Oto ne s'affiche pas »).
--
-- On les pose ici sur les os du MANNEQUIN, avec la meme resolution que le
-- monde (ArkAccessoryOffsets:GetEffective : perso > global > config) : ce que
-- l'apercu montre, c'est ce que les autres voient. La liste suit la VUE de
-- l'inventaire, gestes en vol compris : l'objet apparait au clic, sans
-- attendre l'aller-retour serveur.
local COSM_SLOTS = { "accessoire", "accessoire2", "chapeau", "masque", "sac_a_dos" }
local OS_TETE = "ValveBiped.Bip01_Head1"
-- Repli du renderer des sacs (cl_hats_system) quand l'objet n'en porte pas.
local SAC_POS, SAC_ANG = Vector(-8, 0, 0), Angle(0, 90, 0)
local ECH_UN = Vector(1, 1, 1)
-- Tampons du dessin, reutilises a chaque image.
local tPos, tEch = Vector(), Vector()

local function RetirerCosmetiques(m)
    local l = m.ArkCosm
    if l then
        for i = 1, #l do
            if IsValid(l[i].ent) then l[i].ent:Remove() end
        end
    end
    m.ArkCosm, m.ArkCosmSig = nil, nil
end

-- Rend true quand la liste a ete refaite : le portrait doit alors etre recuit.
-- Une fiche encore absente (le catalogue arrive par vagues) change la
-- signature le jour ou elle arrive : l'objet se pose au passage suivant.
local function HabillerCosmetiques(m, vue)
    if not IsValid(m) then return false end
    local eq = vue and vue.equipment or {}
    local sig = ""
    for _, slot in ipairs(COSM_SLOTS) do
        local id = eq[slot]
        sig = sig .. "|" .. tostring(id) .. ((isstring(id) and CAT.Fiche(id)) and "+" or "")
    end
    if sig == m.ArkCosmSig then return false end

    RetirerCosmetiques(m)
    local l = {}
    for _, slot in ipairs(COSM_SLOTS) do
        local id = eq[slot]
        local cfg = isstring(id) and id ~= "" and CAT.Fiche(id) or nil
        local mdl = istable(cfg) and ((slot == "sac_a_dos" and cfg.backpackModel) or cfg.model) or nil
        if isstring(mdl) and mdl ~= "" then
            local e = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
            if IsValid(e) then
                e:SetNoDraw(true)
                l[#l + 1] = { ent = e, slot = slot, cfg = cfg, mdl = mdl, cache = {} }
            end
        end
    end
    m.ArkCosm, m.ArkCosmSig = l, sig
    m.ArkSid = m.ArkSid or LocalPlayer():SteamID64()
    return true
end

-- Index d'os garde par mannequin : LookupBone parcourt les os par leur nom.
local function OsMannequin(m, nom, repli)
    local c = m.ArkOs
    if not c then c = {} m.ArkOs = c end
    local b = c[nom]
    if not b then
        b = m:LookupBone(nom) or (repli and m:LookupBone(repli))
        if not b then return end
        c[nom] = b
    end
    local mat = m:GetBoneMatrix(b)
    if not mat then return end
    return mat:GetTranslation(), mat:GetAngles()
end

-- ── LA COUVERTURE : CE QUE DIT L'ALPHA D'UNE CUISSON ──────────────────────
--
-- UNE CUISSON (vignette d'objet, portrait) SE DESSINE TRANSLUCIDE : l'alpha de
-- sa cible dit ce qui se voit. Et le moteur ne l'y ecrit pas comme on le croit.
--   * $alphatest, $translucent : il n'ecrit PAS l'alpha du tout
--     (EnableAlphaWrites(bFullyOpaque) de VertexLitGeneric). La cible reste a
--     l'alpha 0 du Clear et la piece s'efface a l'ecran : l'araignee, des
--     dizaines de masques, des armes, case vide quel que soit le cadrage ;
--   * materiau opaque : il ecrit l'alpha de sa TEXTURE, que certaines tenues
--     emploient a autre chose. Presque zero : la tenue s'efface aussi.
-- Forcer l'ecriture pendant le dessin ne suffit pas : la valeur reste fausse
-- sur ces opaques, une couche $additive y devient une plaque noire, et une
-- piece translucide fait baisser l'opacite de ce qu'elle recouvre.
--
-- On repasse donc sur le modele une SECONDE fois, sans toucher a l'image :
-- couleur coupee, alpha seul, sans test de profondeur, chaque piece selon sa
-- nature :
--   * opaque          -> un blanc uni : alpha 1 ;
--   * $alphatest, $translucent -> son propre materiau : l'alpha de sa
--                        texture, decoupe comprise ;
--   * $additive       -> rien : une lueur n'est pas une surface.
-- L'alpha s'y compose « par-dessus » (a + fond x (1 - a)) : une piece ne fait
-- jamais baisser l'opacite de ce qu'elle recouvre.
--
-- Un modele qui n'est QUE lueur (lame d'energie, fantome) n'a aucune surface a
-- couvrir : sa vignette s'AJOUTE au fond, comme dans le monde (p.matAdd).

-- Drapeaux des materiaux (MaterialVarFlags_t du moteur).
local MV_NO_DRAW, MV_VERTEXALPHA, MV_ADDITIVE, MV_ALPHATEST = 4, 32, 128, 256
local MV_NOCULL, MV_TRANSLUCENT = 8192, 2097152
-- Un modele porte au plus 32 materiaux (MAXSTUDIOSKINS). Garde-fou : au-dela,
-- rien n'est surcharge et la seconde passe saute ce modele.
local COUV_MAX = 32

-- Sans ces fonctions (branche du jeu trop ancienne), la cuisson reste celle
-- d'avant : une seule passe.
local COUVERTURE = (render.MaterialOverrideByIndex and render.OverrideBlend
    and render.OverrideColorWriteEnable and render.OverrideAlphaWriteEnable
    and BLEND_ONE ~= nil) and true or false

local matCouvre, matCouvre2F, matSaute
local couvertures = {}

-- La liste d'un modele : [index + 1] = le materiau qui prend sa place dans la
-- seconde passe, ou false pour garder le sien ; .lueur = aucune surface, que
-- de l'additif. Retenue par modele, sauf pour une entite qui porte ses propres
-- sous-materiaux (tete et cheveux du portrait) : jugee sur eux a chaque
-- cuisson, jamais sur la liste retenue d'un autre. Nil tant que le modele n'a
-- pas livre ses materiaux. Ne tourne qu'aux cuissons, jamais par image.
local function Couverture(e)
    local mats = e:GetMaterials()
    local n = istable(mats) and #mats or 0
    if n == 0 then return nil end
    local propre = true
    for i = 0, n - 1 do
        local s = e:GetSubMaterial(i)
        if isstring(s) and s ~= "" then propre = false break end
    end
    local mdl = e:GetModel()
    local l = propre and mdl and couvertures[mdl]
    if l then return l end
    if not matCouvre then
        matCouvre = CreateMaterial("ArkInvCouvre", "UnlitGeneric", {
            ["$basetexture"] = "color/white", ["$model"] = 1,
        })
        matCouvre2F = CreateMaterial("ArkInvCouvre2F", "UnlitGeneric", {
            ["$basetexture"] = "color/white", ["$model"] = 1, ["$nocull"] = 1,
        })
        matSaute = CreateMaterial("ArkInvSaute", "UnlitGeneric", {
            ["$basetexture"] = "color/white", ["$model"] = 1, ["$no_draw"] = 1,
        })
    end
    l = { n = n }
    local lueur, surfaces = false, false
    for i = 1, n do
        local nom = e:GetSubMaterial(i - 1)
        if not isstring(nom) or nom == "" then nom = mats[i] end
        local m = Material(nom)
        local f = m and m:GetInt("$flags") or 0
        local a = m and m:GetFloat("$alpha") or 1
        if not m or m:IsError() then
            -- Materiau introuvable sous ce nom : on ne sait pas ce qu'il est.
            -- Il garde le sien, ce qui ne fait jamais pire qu'avant.
            l[i] = false
            surfaces = true
        elseif bit.band(f, MV_NO_DRAW) ~= 0 then
            l[i] = matSaute
        elseif bit.band(f, MV_ADDITIVE) ~= 0 then
            l[i] = matSaute
            lueur = true
        elseif bit.band(f, MV_ALPHATEST + MV_TRANSLUCENT + MV_VERTEXALPHA) ~= 0 or a < 1 then
            l[i] = false
            surfaces = true
        else
            -- Blanc sur les memes faces que l'original : une piece a une seule
            -- face, vue de dos, n'est pas dessinee et ne doit pas se couvrir.
            l[i] = bit.band(f, MV_NOCULL) ~= 0 and matCouvre2F or matCouvre
            surfaces = true
        end
    end
    l.lueur = lueur and not surfaces
    if propre and mdl then couvertures[mdl] = l end
    return l
end

-- Seconde passe en cours ? Pose par DebutCouverture seulement : hors
-- cuisson, dessiner une piece reste un simple DrawModel, sans allocation.
local couvrir, indicesPoses = false, 0

-- Tout dessin de piece passe ici (corps, cosmetiques, vignette) : le portrait
-- refait ainsi sa seconde passe avec le code meme de son dessin.
local function DessinerEntite(e)
    if couvrir then
        local l = Couverture(e)
        -- Materiaux pas encore lus, ou lueur pure : rien a ajouter a l'alpha.
        if not l or l.lueur or l.n > COUV_MAX then return end
        -- Compte AVANT de poser : si une pose echoue, FinCouverture leve
        -- quand meme celles qui ont pris.
        if l.n > indicesPoses then indicesPoses = l.n end
        for i = 1, l.n do render.MaterialOverrideByIndex(i - 1, l[i] or nil) end
    end
    e:DrawModel()
end

local function DebutCouverture()
    couvrir = true
    render.OverrideColorWriteEnable(true, false)
    render.OverrideAlphaWriteEnable(true, true)
    -- Meme fondu pour la couleur (coupee) et l'alpha : a + fond x (1 - a).
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
    cam.IgnoreZ(true)
end

-- Apres CHAQUE DebutCouverture, erreur ou pas (voir PasseCouverture) : un
-- materiau de couverture laisse pose repeindrait en blanc, a son index, tous
-- les modeles que le jeu dessine ensuite. Les etats deja eprouves d'abord,
-- les surcharges par index en dernier : si l'une d'elles etait refusee, le
-- reste serait tout de meme rendu.
local function FinCouverture()
    couvrir = false
    cam.IgnoreZ(false)
    render.OverrideBlend(false)
    render.OverrideAlphaWriteEnable(false, false)
    render.OverrideColorWriteEnable(false, false)
    local n = indicesPoses
    indicesPoses = 0
    for i = 0, n - 1 do render.MaterialOverrideByIndex(i, nil) end
end

-- La seconde passe d'une cuisson : dessin(arg) rejoue sous la couverture.
-- Tout y est protege et FinCouverture tourne quoi qu'il arrive. Si le moteur
-- refuse l'une de ces fonctions, on le dit UNE fois et les cuissons reviennent
-- a une seule passe, celle d'avant, pour la session : jamais une vignette
-- perdue ni une erreur par image a cause de cette passe.
local function PasseCouverture(dessin, arg)
    if not COUVERTURE then return end
    local ok, err = pcall(DebutCouverture)
    if ok then ok, err = pcall(dessin, arg) end
    local fin, errFin = pcall(FinCouverture)
    if ok and fin then return end
    COUVERTURE = false
    ErrorNoHalt("[Inventaire] Seconde passe des cuissons coupee : "
        .. tostring(ok and errFin or err) .. "\n")
end

local function DessinerCosmetiques(m)
    local l = m.ArkCosm
    if not l or #l == 0 then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local offs = ArkAccessoryOffsets
    -- Les offsets sont calibres pour un corps a l'echelle 0.85 : le monde les
    -- corrige par ce rapport, le mannequin (echelle 1) de la meme facon.
    local ratio = m:GetModelScale() / 0.85

    for i = 1, #l do
        local c = l[i]
        local e, cfg = c.ent, c.cfg
        local pos, ang, ech, teinte

        if not IsValid(e) then
            pos = nil
        elseif c.slot == "masque" then
            -- Base historique du masque (os de la tete + avancee fixe), puis le
            -- delta PERSO seul, compose comme ArkInventory_DrawMask.
            if ARK_MaskBaseTransform then pos, ang = ARK_MaskBaseTransform(m, c.mdl) end
            local po = pos and offs and offs.PlayerOffsets and offs.PlayerOffsets[m.ArkSid]
            local d = po and po[c.mdl]
            if not d and offs and offs.GetMaskDefault then d = offs:GetMaskDefault(c.mdl, m) end
            if d then
                local dp, da = d.pos, d.ang
                if dp then
                    local f, r, u = ang:Forward(), ang:Right(), ang:Up()
                    f:Mul(dp.x or 0) r:Mul(dp.y or 0) u:Mul(dp.z or 0)
                    pos:Add(f) pos:Add(r) pos:Add(u)
                end
                if da then
                    ang:RotateAroundAxis(ang:Up(), da.w or 0)
                    ang:RotateAroundAxis(ang:Right(), da.p or 0)
                    ang:RotateAroundAxis(ang:Forward(), da.r or 0)
                end
                if d.scale then
                    tEch:SetUnpacked(d.scale.x or 1, d.scale.y or 1, d.scale.z or 1)
                    ech = tEch
                end
            end
        elseif c.slot == "sac_a_dos" then
            -- Sac, cape, jarre : os du dos et placement porte par l'objet, comme
            -- ark_items — y compris le reglage fait a l'editeur (marque `dos`,
            -- perso > global). Sans lui, l'inventaire montrait la cape a sa place
            -- d'origine pendant que le monde la montrait a la place reglee.
            local p, a, s, nomOs
            if offs and offs.GetEffective then p, a, s, nomOs = offs:GetEffective(lp, c.mdl, c.cache, true) end
            if not p and offs and offs.GetDefaultVectors then p, a, s, nomOs = offs:GetDefaultVectors(c.mdl, true, c.cache) end
            local oPos, oAng
            if p and a and nomOs and nomOs ~= "ValveBiped.Bip01_Spine2" then
                oPos, oAng = OsMannequin(m, nomOs)
            else
                oPos, oAng = OsMannequin(m, "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine")
            end
            if oPos then
                if p and a then
                    pos, ang = LocalToWorld(p, a, oPos, oAng)
                    tEch:SetUnpacked(s.x, s.y, s.z)
                else
                    pos, ang = LocalToWorld(cfg.backpackPos or SAC_POS, cfg.backpackAng or SAC_ANG, oPos, oAng)
                    local k = cfg.scale or 1
                    tEch:SetUnpacked(k, k, k)
                end
                ech = tEch
            end
        else
            -- Accessoires et chapeau : la cascade perso > global > config.
            local p, a, s, nomOs
            if offs and offs.GetEffective then
                local cache = offs.GetRenderCache and offs:GetRenderCache(lp, c.mdl, c.cache)
                if not offs.GetRenderCache then cache = c.cache end
                p, a, s, nomOs = offs:GetEffective(lp, c.mdl, cache)
            end
            local oPos, oAng = OsMannequin(m, nomOs or OS_TETE)
            if oPos then
                if c.slot == "chapeau" and not (p and a) then
                    -- Chapeau sans aucun reglage : placement et taille de l'objet.
                    pos, ang = LocalToWorld(cfg.hatPos or vector_origin, cfg.hatAng or angle_zero, oPos, oAng)
                    local k = cfg.scale or 1
                    tEch:SetUnpacked(k, k, k)
                else
                    -- bNotScale : l'accessoire garde sa taille quel que soit le corps.
                    local base = c.slot ~= "chapeau" and ArkAccessories and ArkAccessories.Config
                        and ArkAccessories.Config["tMaskOffsets"] and ArkAccessories.Config["tMaskOffsets"][c.mdl]
                    local r = (base and base.bNotScale) and 1 or ratio
                    local sc = s or ECH_UN
                    tPos:Set(p or vector_origin)
                    tPos:Mul(r)
                    pos, ang = LocalToWorld(tPos, a or angle_zero, oPos, oAng)
                    tEch:SetUnpacked(sc.x * r, sc.y * r, sc.z * r)
                end
                ech = tEch
            end
            if c.slot ~= "chapeau" then
                -- Le skin diffuse par le serveur fait foi (le brassard d'academie
                -- y porte la couleur de l'equipe).
                local t = ArkAccessories and ArkAccessories.tModels and ArkAccessories.tModels[m.ArkSid]
                local sync = t and t[c.mdl]
                local skin = (sync and sync.iSkin) or cfg.skin or 0
                if e:GetSkin() ~= skin then e:SetSkin(skin) end
                teinte = ARK_BRASSARD and ARK_BRASSARD.Couleur and ARK_BRASSARD.Couleur(c.mdl, skin)
            end
        end

        if pos and ang then
            e:SetPos(pos)
            e:SetAngles(ang)
            if ArkAccessories and ArkAccessories.ApplyRenderScale then
                ArkAccessories.ApplyRenderScale(e, ech or ECH_UN)
            end
            e:SetupBones()
            if teinte then render.SetColorModulation(teinte.r / 255, teinte.g / 255, teinte.b / 255) end
            DessinerEntite(e)
            if teinte then render.SetColorModulation(1, 1, 1) end
        end
    end
end

-- On dessine le corps ET tout ce qui lui est accroche : une entite fusionnee
-- aux os n'est PAS dessinee par le DrawModel de son parent.
local function DessinerCorps(m)
    local p = m.ArkPieces
    if not p then DessinerEntite(m) return end
    for i = 1, #p do
        if IsValid(p[i]) then
            p[i]:SetupBones()
            DessinerEntite(p[i])
            -- la pilosite du visage, juste apres la tete qui la porte (deux modeles
            -- depuis le 12/12 : Preparer rend jusqu'a deux barbes)
            if p[i] == m.ArkTete and ARK_PILOSITE and ARK_PILOSITE.Preparer then
                local poil, poil2 = ARK_PILOSITE.Preparer(p[i], true)
                if poil then DessinerEntite(poil) end
                if poil2 then DessinerEntite(poil2) end
            end
        end
    end
end

-- Le corps d'abord, les cosmetiques ensuite : c'est l'ordre du monde, qui les
-- pose en PostPlayerDraw sur un joueur deja dessine. Un materiau translucide
-- dessine AVANT le corps n'ecrit pas la profondeur : le corps passerait
-- par-dessus et le cacherait. Les os sont deja montes par l'appelant.
local function DessinerPieces(m)
    DessinerCorps(m)
    DessinerCosmetiques(m)
end

local function DessinerModele(m, x, y, w, h)
    if not IsValid(m) then return end
    local mn, mx = m:GetRenderBounds()
    local centre = Vector((mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, (mn.z + mx.z) * 0.5)
    local haut = mx.z - mn.z
    local fov = 34
    local dist = (haut * 0.5) / math.tan(math.rad(fov / 2)) * 1.08
    local pos = centre + Vector(dist, 0, haut * 0.03)
    m:SetAngles(Angle(0, 335, 0))
    m:SetupBones()
    cam.Start3D(pos, (centre - pos):Angle(), fov, x, y, w, h)
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(0.30, 0.28, 0.26)
        render.SetModelLighting(0, 1.15, 1.08, 0.98)
        render.SetModelLighting(4, 1.25, 1.18, 1.06)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
        DessinerPieces(m)
        render.SuppressEngineLighting(false)
    cam.End3D()
end

-- ── LE PORTRAIT DU CERCLE ─────────────────────────────────────────────────
--
-- LE MEME MODELE, PAS UN SECOND. Une entite cliente de plus, c'est un squelette
-- de plus a animer et une passe 3D de plus par image. On reutilise celui du
-- grand affichage, cadre autrement.
--
-- ET IL EST CUIT UNE SEULE FOIS. Le visage ne bouge pas pendant qu'on est dans
-- l'inventaire : le rendre a chaque image serait un second cam.Start3D pour une
-- image identique soixante fois par seconde. On le peint dans une cible de
-- rendu a l'ouverture, et ensuite ce n'est plus qu'une texture.
--
-- LA CIBLE EST NOMMEE UNE FOIS POUR TOUTES. GetRenderTarget alloue une texture
-- GLOBALE et definitive par nom : un nom qui embarquerait le joueur ou une
-- version fuirait a chaque ouverture. Un seul nom, reutilise.
local RT_PORTRAIT = 256
local rtPortrait

local function CuirePortrait(m)
    if not IsValid(m) then return end
    if (m:GetSequenceCount() or 0) <= 0 then return end
    rtPortrait = rtPortrait or GetRenderTargetEx("ArkInvPortrait", RT_PORTRAIT, RT_PORTRAIT,
        RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE, bit.bor(2, 4, 8), 0, IMAGE_FORMAT_BGRA8888)

    -- On vise l'os de la tete plutot que le haut de la boite englobante : une
    -- coiffure haute ou un chapeau decalerait le cadrage sinon.
    m:SetAngles(Angle(0, 0, 0))
    m:SetupBones()
    local os_ = m:LookupBone("ValveBiped.Bip01_Head1")
    local cible
    if os_ then
        local mat = m:GetBoneMatrix(os_)
        cible = mat and mat:GetTranslation() or nil
    end
    if not cible then
        local mn, mx = m:GetRenderBounds()
        cible = Vector((mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, mx.z - (mx.z - mn.z) * 0.12)
    end

    cible = cible + Vector(0, 0, 1)
    local pos = cible + Vector(22, 0, 0)
    render.PushRenderTarget(rtPortrait)
        render.Clear(0, 0, 0, 0, true, true)
        cam.Start3D(pos, (cible - pos):Angle(), 32, 0, 0, RT_PORTRAIT, RT_PORTRAIT)
            render.SetWriteDepthToDestAlpha(false)
            render.SuppressEngineLighting(true)
            render.ResetModelLighting(0.32, 0.30, 0.28)
            render.SetModelLighting(0, 1.25, 1.18, 1.08)
            render.SetModelLighting(4, 1.30, 1.24, 1.12)
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)
            DessinerPieces(m)
            -- Seconde passe : la couverture (voir Couverture). Des cheveux ou un
            -- accessoire $alphatest, un tissu dont la texture porte un alpha,
            -- s'effacaient de ce portrait, translucide lui aussi.
            PasseCouverture(DessinerPieces, m)
            render.SuppressEngineLighting(false)
            render.SetWriteDepthToDestAlpha(true)
        cam.End3D()
    render.PopRenderTarget()

    -- Un materiau par cible, batie une fois : on lie l'OBJET texture, jamais son
    -- nom — un nom ne se lie que si la texture est deja chargee.
    if not ui.matPortrait then
        ui.matPortrait = CreateMaterial("ArkInvPortraitMat", "UnlitGeneric", {
            ["$basetexture"] = "color/white",
            ["$translucent"] = 1,
            ["$vertexalpha"] = 1,
        })
    end
    ui.matPortrait:SetTexture("$basetexture", rtPortrait)
    ui.portraitPret = true
end

-- ── L'ICONE D'UN OBJET ────────────────────────────────────────────────────
--
-- UN OBJET N'EST PAS UNE IMAGE, C'EST UN MODELE. Quatorze fiches sur 561
-- portent un champ `icon` ; toutes les autres n'ont qu'un `model`. L'ancien
-- ecran s'en sortait avec une DModelPanel par case — une entite et une passe 3D
-- par case et par image, recreees a chaque rafraichissement. C'est precisement
-- ce qu'on ne veut plus.
--
-- ON CUIT CHAQUE MODELE UNE FOIS dans une cible de rendu, et ensuite ce n'est
-- plus qu'une texture. Une case coute alors exactement ce que coute une image.
--
-- LE JEU DE CIBLES EST FIXE. GetRenderTargetEx alloue une texture GLOBALE et
-- DEFINITIVE par nom : une cible par objet ferait fuir la memoire video a
-- chaque nouvel objet rencontre. On en garde un nombre fixe, prete a l'objet le
-- plus recemment vu et reprise au plus ancien.
-- 96 et non plus 64 : un coffre ouvert a cote du sac affiche facilement plus
-- de soixante objets differents a la fois.
-- Chrono d'ouverture (console : ark_chrono_menus 1) — voir ARK_INV.Ouvrir.
local CHRONO = CreateClientConVar("ark_chrono_menus", "0", true, false,
    "Affiche en console le temps d'ouverture des menus (inventaire, coffres).")

local ICO_RES, ICO_NB = 256, 96
local icoPool, icoParObjet, icoFile = {}, {}, {}
-- Une vignette vue il y a moins de ce delai est A L'ECRAN : on ne la reprend
-- pas pour une autre. Sans cette regle, plus d'objets visibles que de cibles
-- faisait tourner la file sans fin — chaque image recuisait ce qu'elle venait
-- d'ecraser, un modele charge a chaque fois.
local ICO_A_L_ECRAN = 0.5

local function IcoSlot(id)
    local e = icoParObjet[id]
    if e then e.vu = CurTime() return e end

    local libre, vieux, vieuxT
    for k = 1, ICO_NB do
        local p = icoPool[k]
        if not p then
            icoPool[k] = { index = k }
            libre = icoPool[k]
            break
        end
        if not p.id then libre = p break end
        if not vieuxT or p.vu < vieuxT then vieux, vieuxT = p, p.vu end
    end

    local p = libre or vieux
    if not p then return nil end
    if not libre and vieuxT and CurTime() - vieuxT < ICO_A_L_ECRAN then return nil end
    if p.id then icoParObjet[p.id] = nil end
    if IsValid(p.ent) then p.ent:Remove() end
    p.ent = nil
    p.id, p.vu, p.pret, p.essais, p.echec = id, CurTime(), false, 0, false
    p.amorce = nil
    p.matDisque, p.disqueVu = nil, nil
    p.sigModele, p.sigSkin = nil, nil
    p.aRefaire, p.rev = false, nil
    p.cfg = nil
    icoParObjet[id] = p
    icoFile[#icoFile + 1] = p
    return p
end

-- Remet une vignette en file. Une vignette a REFAIRE passe devant : c'est
-- celle qu'on est en train de regler, sa case doit suivre le geste.
local function Remettre(p)
    if p.aRefaire then table.insert(icoFile, 1, p) else icoFile[#icoFile + 1] = p end
end

local function Abandonner(p)
    p.echec, p.pret, p.aRefaire = true, true, false
end

-- La pose et la camera viennent du module de cadrage : le meme calcul que
-- l'apercu de l'editeur et que les cases des coffres, cadrage automatique
-- compris. Le repli ne sert que si ce module manquait.
local function PoserModele(ent, id, cfg)
    if ARK_ITEMRENDER and ARK_ITEMRENDER.PoserPourIcone then
        return ARK_ITEMRENDER.PoserPourIcone(ent, id, cfg)
    end
    if cfg.skin then ent:SetSkin(cfg.skin) end
    ent:SetPos(Vector(0, 0, 30))
    ent:SetAngles(Angle(0, 90, 0))
    ent:SetupBones()
    local camPos = Vector(45, 12, 35)
    return camPos, (Vector(0, 0, 35) - camPos):Angle(), 60
end

-- La cuisson : une seule par image, et JAMAIS pendant le dessin — pousser une
-- cible de rendu dans une passe en cours la casse.
-- ── LES VIGNETTES SE GARDENT SUR LE DISQUE ────────────────────────────────
--
-- Cuire une vignette demande le MODELE de l'objet, et le premier chargement
-- d'un modele coute cher : jusqu'a 300 ms mesures en jeu (ark_chrono_menus).
-- A chaque session, ouvrir un gros coffre rechargeait donc des dizaines de
-- modeles ; les cases se remplissaient lentement, et on rouvrait le coffre pour
-- voir le reste. Une vignette cuite est maintenant ECRITE dans data/ et relue
-- telle quelle aux sessions suivantes : une petite image, sans aucun modele.
-- La cle suit l'objet, son modele, son skin et son cadrage : un reglage change
-- de cle, donc se recuit.
local DOSSIER_VIG = "arkaia_vignettes"
file.CreateDir(DOSSIER_VIG)

-- Les vignettes fraichement cuites attendent ici leur ecriture sur le disque.
-- La lecture d'une cible de rendu (render.Capture) se fait PENDANT le rendu
-- (PostRender), une par image ; si le jeu la refuse, on cesse d'ecrire pour la
-- session sans rien toucher aux vignettes elles-memes.
local aCapturer, captureCoupee = {}, false
hook.Add("PostRender", "ArkInv_CapturerVignettes", function()
    local e = aCapturer[1]
    if not e then return end
    table.remove(aCapturer, 1)
    if captureCoupee then aCapturer = {} return end
    local p = e.p
    -- la cible a pu etre reprise ou recuite depuis : on n'ecrit que l'image
    -- qu'on croit ecrire
    if p.id ~= e.id or p.rev ~= e.rev or not p.rt or not p.pret then return end
    render.PushRenderTarget(p.rt)
    local ok, donnees = pcall(render.Capture, { format = "png", x = 0, y = 0, w = ICO_RES, h = ICO_RES, alpha = true })
    render.PopRenderTarget()
    if not ok or not isstring(donnees) or donnees == "" then
        captureCoupee = true
        return
    end
    file.Write(DOSSIER_VIG .. "/" .. e.nom, donnees)
end)

-- L'EMPREINTE DU CADRAGE entre dans le nom du fichier (10/11/2026). La revision ci-dessous
-- repart a zero a chaque session : un cadrage change (reglage pose dans une session precedente,
-- cadrage automatique des armes) relisait l'ANCIENNE image sur le disque, pour toujours. Avec le
-- reglage de l'objet, celui de sa categorie et la version du cadrage automatique dans la cle,
-- toute modification donne un autre fichier, et l'image est recuite une fois.
local function Empreinte(id)
    local R = ARK_ITEMRENDER
    if not R then return "" end
    local function S(r)
        if not r then return "-" end
        return string.format("%.2f,%.2f,%.2f,%.1f,%.1f,%.1f,%.3f,%.3f", r.px or 0, r.py or 0, r.pz or 0,
            r.dp or 0, r.dy or 0, r.dr or 0, r.zoom or 1, r.scale or 1)
    end
    local cat = R.CategoryOf and R.CategoryOf(id)
    return S(R.Offsets and R.Offsets[id]) .. "/" .. S(cat and R.Categories and R.Categories[cat])
        .. "/" .. tostring(R.CADRAGE_AUTO_VERSION or 1)
end

local function CleDisque(id, cfg)
    local rev = ARK_ITEMRENDER and ARK_ITEMRENDER.RevDe and ARK_ITEMRENDER.RevDe(id) or 0
    return util.CRC(tostring(id) .. "|" .. tostring(cfg.model) .. "|" .. tostring(cfg.skin or 0) .. "|" .. tostring(rev)
        .. "|" .. Empreinte(id)), rev
end

--- Charge la vignette deja cuite d'une session precedente. Vrai si trouvee.
local function LireDisque(p, cfg)
    local cle, rev = CleDisque(p.id, cfg)
    for _, suffixe in ipairs({ "", "_l" }) do
        local chemin = DOSSIER_VIG .. "/" .. cle .. suffixe .. ".png"
        if file.Exists(chemin, "DATA") then
            local m = Material("../data/" .. chemin, "smooth mips")
            if m and not m:IsError() then
                p.lueur = suffixe == "_l"
                if p.lueur then
                    -- une lueur s'ajoute au fond (voir Couverture) : meme image,
                    -- materiau additif
                    local add = CreateMaterial("ArkInvVigD_" .. cle, "UnlitGeneric", {
                        ["$basetexture"] = "color/white", ["$additive"] = 1, ["$vertexcolor"] = 1,
                    })
                    add:SetTexture("$basetexture", m:GetTexture("$basetexture"))
                    m = add
                end
                p.matDisque, p.rev = m, rev
                return true
            end
        end
    end
    return false
end

local function CuireEtape()
    local p = table.remove(icoFile, 1)
    if not p or not p.id then return end
    -- Deja cuite et a jour : un doublon reste dans la file, rien a refaire.
    if p.pret and not p.aRefaire then return end
    local cfg = p.cfg or CAT.Fiche(p.id)
    local mdl = cfg and cfg.model
    if not mdl or mdl == "" then Abandonner(p) return end
    -- deja cuite lors d'une session precedente : on la relit, sans modele
    if not p.disqueVu and not IsValid(p.ent) then
        p.disqueVu = true
        if not (ARK_ITEMRENDER and ARK_ITEMRENDER.Live and ARK_ITEMRENDER.Live[p.id]) and LireDisque(p, cfg) then
            p.pret, p.aRefaire, p.echec = true, false, false
            return
        end
    end
    local ent = p.ent
    if not IsValid(ent) then
        ent = ClientsideModel(mdl, RENDERGROUP_OTHER)
        if not IsValid(ent) then
            p.essais = (p.essais or 0) + 1
            if p.essais <= 20 then Remettre(p) else Abandonner(p) end
            return
        end
        p.ent = ent
        ent:SetNoDraw(true)
        if ent.SetIK then ent:SetIK(false) end
        if ent.LookupSequence then
            for _, nom in ipairs({ "walk_all", "WalkUnarmed_all", "walk_all_moderate", "idle", "idle_all_01" }) do
                local seq = ent:LookupSequence(nom)
                if seq and seq > 0 then ent:ResetSequence(seq) ent:SetCycle(0) break end
            end
        end
        ent:SetupBones()
        p.amorce = CurTime() + 0.05
        Remettre(p)
        return
    elseif CurTime() < (p.amorce or 0) then
        Remettre(p)
        return
    end
    ent:SetNoDraw(true)

    -- Les bornes servent ici a verifier le chargement. Le recentrage, lui, ne
    -- vaut que pour un objet SANS reglage, et vit dans le module de cadrage :
    -- l'appliquer ici d'office annulerait le cadrage enregistre sur le serveur.
    local mn, mx = ent:GetRenderBounds()
    local taille = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z)

    -- UNE BOITE PLATE VEUT DIRE « PAS ENCORE CHARGE ». On repasse plus tard
    -- plutot que de cuire du vide et de le declarer bon : sans cette reprise,
    -- une case ouverte trop tot restait vide toute la session.
    if taille <= 0 then
        ent:Remove()
        p.ent = nil
        p.essais = (p.essais or 0) + 1
        if p.essais <= 20 then Remettre(p) else Abandonner(p) end
        return
    end

    -- La revision cuite : la case la compare a chaque image pour savoir si
    -- son reglage a bouge depuis (editeur, diffusion du serveur).
    p.rev = ARK_ITEMRENDER and ARK_ITEMRENDER.RevDe and ARK_ITEMRENDER.RevDe(p.id) or 0
    local camPos, camAng, fov = PoserModele(ent, p.id, cfg)

    if not p.rt then
        p.rt = GetRenderTargetEx("ArkInvIcone256_" .. p.index, ICO_RES, ICO_RES,
            RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
            bit.bor(2, 4, 8), 0, IMAGE_FORMAT_BGRA8888)
        p.mat = CreateMaterial("ArkInvIcone256Mat_" .. p.index, "UnlitGeneric", {
            ["$basetexture"] = "color/white",
            ["$translucent"] = 1,
            ["$vertexalpha"] = 1,
            ["$vertexcolor"] = 1,
        })
        p.mat:SetTexture("$basetexture", p.rt)
        -- La meme cible, AJOUTEE au fond au lieu de le recouvrir : la vignette
        -- d'un modele qui n'est que lueur (voir Couverture).
        p.matAdd = CreateMaterial("ArkInvIcone256Add_" .. p.index, "UnlitGeneric", {
            ["$basetexture"] = "color/white",
            ["$additive"] = 1,
            ["$vertexcolor"] = 1,
        })
        p.matAdd:SetTexture("$basetexture", p.rt)
    end
    local targetActive, cameraActive, lueur = false, false, false
    local ok, err = xpcall(function()
        render.PushRenderTarget(p.rt) targetActive = true
        render.Clear(0, 0, 0, 0, true, true)
        -- Plans proche et lointain de l'ancien apercu (DModelPanel) : ce qui
        -- se regle dans une case se retrouve a l'identique dans l'autre.
        cam.Start3D(camPos, camAng, fov, 0, 0, ICO_RES, ICO_RES, 5, 4096) cameraActive = true
        render.SetWriteDepthToDestAlpha(false)
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(0.42, 0.40, 0.38)
        render.SetModelLighting(0, 1.30, 1.24, 1.16)
        render.SetModelLighting(4, 1.35, 1.30, 1.22)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
        ent:DrawModel()
        -- Seconde passe : l'alpha seul (voir Couverture). Une lueur pure n'en
        -- a pas besoin, sa vignette s'ajoute au fond.
        local l = Couverture(ent)
        lueur = l ~= nil and l.lueur
        if l and not l.lueur then PasseCouverture(DessinerEntite, ent) end
    end, debug.traceback)
    render.SuppressEngineLighting(false)
    render.SetWriteDepthToDestAlpha(true)
    if cameraActive then cam.End3D() end
    if targetActive then render.PopRenderTarget() end
    -- Retenu a chaque cuisson, avec l'image qu'il decrit (voir IconeObjet).
    p.lueur = lueur
    if not ok then
        p.echec = true
        ErrorNoHalt("[Inventaire] Vignette indisponible : " .. tostring(err) .. "\n")
    end
    -- Pendant un reglage, le modele reste : la case se recuit a chaque geste,
    -- et le recreer couterait a chaque fois un chargement et une amorce.
    if not (ARK_ITEMRENDER and ARK_ITEMRENDER.Live and ARK_ITEMRENDER.Live[p.id]) then
        ent:Remove()
        p.ent = nil
    end
    -- l'image cuite partira sur le disque pour les sessions suivantes (pas
    -- pendant un reglage : chaque geste recuit). Voir CapturerVignettes.
    if ok and not (ARK_ITEMRENDER and ARK_ITEMRENDER.Live and ARK_ITEMRENDER.Live[p.id]) then
        local cle = CleDisque(p.id, cfg)
        aCapturer[#aCapturer + 1] = { p = p, id = p.id, rev = p.rev, nom = cle .. (lueur and "_l" or "") .. ".png" }
    end
    -- la cuisson fraiche remplace l'image relue du disque
    p.matDisque = nil
    p.pret, p.aRefaire = true, false
end

-- Les chemins d'icone a resoudre (voir CheminIcone) : jamais dans le dessin.
local aResoudre, enAttente = {}, {}
local ResoudreIcones

-- UNE ETAPE PAR IMAGE, ET UNE PAUSE APRES UNE ETAPE LOURDE. Creer le modele
-- d'un objet le lit depuis le disque la premiere fois : quelques millisecondes,
-- parfois plusieurs dizaines. Enchainees image apres image, ces lectures
-- faisaient tomber l'ecran a quelques images par seconde. Apres une etape qui
-- a coute, on laisse passer quelques images ; les vignettes arrivent un peu
-- moins vite, mais le jeu reste fluide. Plusieurs fenetres peuvent demander
-- une cuisson dans la meme image (sac + coffre) : une seule passe.
--
-- PLUSIEURS ETAPES LEGERES PAR IMAGE. Une etape sur un modele deja en memoire
-- coute une fraction de milliseconde : n'en faire qu'une par image laissait des
-- cases vides plusieurs secondes a l'ouverture d'un coffre. On enchaine donc
-- les etapes dans un budget de 4 ms ; une etape LOURDE (modele lu sur le
-- disque) arrete l'image et laisse souffler la suivante.
local BUDGET_CUISSON = 0.004
local cuissonImage, cuissonPause = -1, 0
local cuissonChrono = nil   -- { debut, n } pendant une premiere ouverture chronometree
local function CuireUneIcone()
    local f = FrameNumber()
    if f == cuissonImage then return end
    cuissonImage = f
    local t0 = SysTime()
    if t0 < cuissonPause then return end
    if ResoudreIcones then ResoudreIcones() end
    -- chaque vignette passe au plus une fois par image (une vignette en
    -- amorce se remet en file : sans cette borne on la reprendrait en boucle)
    for _ = 1, #icoFile do
        local ts = SysTime()
        CuireEtape()
        if cuissonChrono then cuissonChrono.n = cuissonChrono.n + 1 end
        local d = SysTime() - ts
        if d > 0.012 then
            cuissonPause = SysTime() + math.min(0.1, d)
            break
        end
        if SysTime() - t0 > BUDGET_CUISSON then break end
    end
    if cuissonChrono and not icoFile[1] then
        print(string.format("[Chrono inventaire] vignettes : file videe en %.1f s", SysTime() - cuissonChrono.debut))
        cuissonChrono = nil
    end
end

-- Rend le materiau a dessiner pour cet objet, ou nil s'il n'est pas encore
-- cuit. Une case sans icone reste vide une image ou deux, jamais un damier.
-- LE DEPOT A DEJA SON RESOLVEUR D'ICONES, ET JE L'IGNORAIS.
--
-- ArkItem_GetIconStem retombe sur « ark_entities/<identifiant> », et
-- materials/ark_entities/ porte des dizaines de fichiers nommes ainsi. Sans ce
-- repli, tout objet sans modele — bagues, colliers — restait en case vide alors
-- que son icone etait sur le disque. Et il faut essayer le chemin nu, puis .png,
-- puis .vmt : les trois formes existent dans le contenu.
--
-- La resolution est retenue par objet : jamais refaite dans le chemin de rendu.
--
-- Remise a zero COMPLETE seulement quand ARK_ITEMRENDER.Version change (fusion
-- du catalogue). Un reglage de cadrage, lui, ne refait que la vignette de son
-- objet : voir la revision comparee dans IconeObjet.
local cheminIcone = {}
local versionIcones = -1
local function ActualiserIcones()
    local version = ARK_ITEMRENDER and ARK_ITEMRENDER.Version or 0
    if version == versionIcones then return end
    versionIcones = version
    cheminIcone, icoParObjet, icoFile = {}, {}, {}
    aResoudre, enAttente = {}, {}
    for _, p in ipairs(icoPool) do
        if IsValid(p.ent) then p.ent:Remove() end
        p.ent = nil
        p.id, p.pret, p.echec = nil, false, false
        p.aRefaire, p.rev, p.sigModele, p.sigSkin = false, nil, nil, nil
        p.matDisque, p.disqueVu = nil, nil
    end
    if ui then ui.listeSig = nil end
end
-- CHERCHER UN FICHIER COUTE, SURTOUT QUAND IL N'EXISTE PAS. Jusqu'a trois
-- Material() par objet, dont la plupart echouent apres avoir parcouru tout le
-- contenu monte — et c'etait fait EN DESSINANT, pour chaque case pas encore
-- cuite, a la premiere image de l'ouverture. Dans le dessin on ne fait plus
-- que mettre l'objet en file ; la recherche se fait dans le Think, quelques
-- millisecondes par image au plus (ResoudreIcones). `immediat` : hors dessin.
local function CheminIcone(id, immediat)
    if not id then return nil end
    local c = cheminIcone[id]
    if c ~= nil then return c or nil end
    if not immediat then
        if not enAttente[id] then
            enAttente[id] = true
            aResoudre[#aResoudre + 1] = id
        end
        return nil
    end
    local cfg = CAT.Fiche(id)
    local souche = cfg and cfg.icon or (ArkItem_GetIconStem and ArkItem_GetIconStem(id))
        or ("ark_entities/" .. tostring(id))
    for _, essai in ipairs({ souche, souche .. ".png", souche .. ".vmt" }) do
        local m = Material(essai, "smooth mips")
        if m and not m:IsError() then
            cheminIcone[id] = essai
            return essai
        end
    end
    cheminIcone[id] = false
    return nil
end

ResoudreIcones = function()
    local t0 = SysTime()
    while aResoudre[1] and SysTime() - t0 < 0.002 do
        local id = table.remove(aResoudre, 1)
        enAttente[id] = nil
        CheminIcone(id, true)
    end
end

local function IconeObjet(cfg, id)
    if not cfg then return nil end
    -- Une illustration explicitement choisie dans le catalogue est prioritaire.
    if cfg.icon and cfg.icon ~= "" then
        local c = CheminIcone(id)
        if c then return nil, c end
    end
    if id and cfg.model and cfg.model ~= "" then
        local p = IcoSlot(id)
        -- Un achat web peut preceder la synchronisation du catalogue inventaire.
        if p then p.cfg = cfg end
        -- Modele ou skin de la fiche changes : on recuit. Compare champ par
        -- champ, sans batir de chaine : ce test tourne a chaque image pour
        -- chaque case.
        local skin = cfg.skin or 0
        if p and p.sigModele ~= nil and (p.sigModele ~= cfg.model or p.sigSkin ~= skin) then
            if IsValid(p.ent) then p.ent:Remove() end
            p.ent = nil
            p.pret, p.echec, p.amorce, p.essais, p.aRefaire = false, false, nil, 0, false
            p.matDisque, p.disqueVu = nil, nil
            icoFile[#icoFile + 1] = p
        end
        if p then p.sigModele, p.sigSkin = cfg.model, skin end
        if p and p.pret and not p.echec then
            -- Son cadrage a bouge (editeur, diffusion du serveur) : la case
            -- repasse EN TETE de file et GARDE son image en attendant. Pas de
            -- « … » : la nouvelle remplace l'ancienne des qu'elle est cuite.
            if not p.aRefaire and ARK_ITEMRENDER and ARK_ITEMRENDER.RevDe
                and p.rev ~= ARK_ITEMRENDER.RevDe(id) then
                p.aRefaire, p.disqueVu = true, nil
                table.insert(icoFile, 1, p)
            end
            -- Une lueur s'ajoute au fond (voir Couverture) ; le troisieme retour
            -- le dit au dessin, qui l'estompe alors par sa couleur.
            if p.matDisque then return p.matDisque, nil, p.lueur end
            return p.lueur and p.matAdd or p.mat, nil, p.lueur
        end
    end
    local c = CheminIcone(id)
    if c then return nil, c end
    return nil
end

-- Dessine l'icone d'un objet, quelle que soit sa forme : une image quand la
-- fiche en donne une, la cuisson du modele sinon.
local function DessinerIcone(cfg, id, x, y, w, h, col, angle)
    local mat, chemin, lueur = IconeObjet(cfg, id)
    if chemin then mat = M(chemin) end
    if not mat then return end
    -- Respecter le ratio des illustrations non carrees.
    local mw, mh = DimensionsMateriau(mat)
    local ratio = math.min(w / math.max(1, mw), h / math.max(1, mh))
    local iw, ih = mw * ratio, mh * ratio
    surface.SetMaterial(mat)
    if lueur then
        -- Une lueur s'AJOUTE au fond : son alpha n'y compte pas. Une case en
        -- attente ou un fondu d'ouverture l'estompent donc par sa couleur.
        local c = col or C_BLANC
        local k = c.a / 255 * (surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1)
        surface.SetDrawColor(c.r * k, c.g * k, c.b * k, 255)
    else
        surface.SetDrawColor(col or C_BLANC)
    end
    if angle then
        surface.DrawTexturedRectRotated(x + w / 2, y + h / 2, iw, ih, -angle)
    else
        surface.DrawTexturedRect(x + (w - iw) / 2, y + (h - ih) / 2, iw, ih)
    end
    return true
end

-- ── LA FICHE D'OBJET ──────────────────────────────────────────────────────
-- Le HDV partage les vignettes et leurs cadrages, sans créer un modèle par carte.
ARK_INV.DessinerVignette = DessinerIcone
ARK_INV.ChargerVignette = function()
    ActualiserIcones()
    CuireUneIcone()
end

-- La case montre-t-elle le MODELE de l'objet ? Une illustration choisie dans
-- le catalogue passe avant lui : regler son cadrage n'y changerait rien.
local function MontreModele(cfg, id)
    if not cfg or not cfg.model or cfg.model == "" then return false end
    return not (cfg.icon and cfg.icon ~= "" and CheminIcone(id, true))
end

-- Le cadrage de la vignette vaut pour TOUS les joueurs : reserve au
-- superadmin (le serveur revalide a l'enregistrement), jamais dans l'apercu
-- local, et seulement quand la case montre le modele.
local function PeutCadrer(id, cfg)
    if ARK_INV.Apercu or not id then return false end
    if not (ARK_ITEMRENDER and ARK_ITEMRENDER.CanEdit and ARK_ITEMRENDER.OpenEditor) then return false end
    return ARK_ITEMRENDER.CanEdit() and MontreModele(cfg, id)
end

-- L'inventaire RESTE OUVERT : l'editeur s'y accroche, et c'est la vraie case
-- de la grille qu'on regarde bouger pendant le reglage.
local function Cadrer(id)
    if PeutCadrer(id, CAT.Fiche(id)) then ARK_ITEMRENDER.OpenEditor(id) end
end

-- Pour l'editeur de cadrage : la taille REELLE d'une icone de la grille (meme
-- calcul que Metriques, a 72 % de la case), et le panneau de l'inventaire
-- auquel il s'accroche.
function ARK_INV.TailleIconeCase()
    local _, _, sw = ARK_INV.StageRect()
    local cw = (GEO.grid[3] * sw - (GRID_COLS - 1) * sw * 7 / 1920) / GRID_COLS
    return cw * 0.72
end

function ARK_INV.Panneau()
    return IsValid(frame) and frame or nil
end

-- Rend les modeles gardes pendant un reglage (voir CuireUneIcone), une fois
-- le reglage termine. Appele par l'editeur : si l'inventaire est ferme, plus
-- rien ne recuirait la vignette, et le modele resterait en memoire jusqu'a la
-- prochaine fermeture. Une vignette jamais cuite garde le sien ; une vignette
-- a refaire le recreera a sa cuisson, sans perdre son image en attendant.
function ARK_INV.LibererModelesVignettes()
    local live = ARK_ITEMRENDER and ARK_ITEMRENDER.Live or {}
    for _, p in ipairs(icoPool) do
        if IsValid(p.ent) and p.pret and not (p.id and live[p.id]) then
            p.ent:Remove()
            p.ent = nil
        end
    end
end

local Equiper
local function EditeurPosition(id, cfg)
    if not cfg then return end
    if cfg.equipable == "masque" and cfg.model and ArkMask_OpenOffsetEditor then
        return function() ArkMask_OpenOffsetEditor(cfg.model, "perso") end
    -- Pas les animaux : un compagnon marche a cote du joueur (ark_animals),
    -- il n'a aucune position sur le corps a regler.
    elseif cfg.model and cfg.equipable and cfg.equipable ~= "animal" and ArkAccessories
        and ArkAccessories.IsAccessoryType and ArkAccessories.IsAccessoryType(cfg.equipable) then
        if ArkAccessory_OpenOffsetEditor then
            return function() ArkAccessory_OpenOffsetEditor(cfg.model, "perso") end
        elseif ARK_OffsetGlobalPanel_OpenForItem then
            return function() ARK_OffsetGlobalPanel_OpenForItem("perso", cfg.model) end
        end
    elseif ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(id) and ArkKatana_OpenOffsetEditor then
        return function() ArkKatana_OpenOffsetEditor() end
    elseif cfg.isSword and ArkSword_OpenOffsetEditor then
        return function() ArkSword_OpenOffsetEditor(id) end
    end
end

local function ModifierPosition(id)
    if ARK_INV.Apercu then return end
    local ouvrir = EditeurPosition(id, CAT.Fiche(id))
    if not ouvrir then return end
    -- Le gizmo travaille sur le personnage porte, dans le monde.
    ARK_INV.Fermer()
    ouvrir()
end

local function OuvrirFiche(rect, slot, pile, cfg)
    -- Les cases peuvent avoir ete creees avant la reception du catalogue.
    cfg = CAT.Fiche(pile.item) or cfg
    local sw = SW / 1920
    local pw = W(0.22)
    local padX, gap = pw * 0.072, pw * 0.05
    local lignes = couper(cfg and (cfg.description or "Aucune description.") or
        "Informations de cet objet indisponibles pour le moment.", FL(18), pw - padX * 2)
    local ligneUtilisation = ARK_CRAFT and ARK_CRAFT.LigneUtilisations
        and ARK_CRAFT.LigneUtilisations(pile.item)
    -- Plafond de potions portees : simple rappel, compte une fois a l'ouverture
    -- de la fiche. C'est le serveur qui refuse (sh_inventory_potions.lua).
    local POT = ArkInventory and ArkInventory.Potions
    local palierPotion = POT and POT.Palier(pile.item)
    local maxPotions = palierPotion and POT.Plafond(palierPotion) or 0
    if maxPotions > 0 then
        local portees = string.format("%d / %d sur toi",
            POT.Compter(ArkInventory.ClientData, palierPotion), maxPotions)
        ligneUtilisation = ligneUtilisation and (ligneUtilisation .. "  ·  " .. portees) or portees
    end
    local utilisations = ligneUtilisation
        and couper(ligneUtilisation, FL(18), pw - padX * 2) or {}
    local noms = couper(cfg and cfg.name or "Objet", "ArkInv_TitreFiche", pw - padX * 2)
    local lhNom, lhPetit, pad = (#noms * 27 + 24) * sw, 25 * sw, 22 * sw
    local bw = (pw - padX * 2 - gap) / 2
    local bh = 32 * sw
    local position = EditeurPosition(pile.item, cfg) ~= nil
    local cadrage = PeutCadrer(pile.item, cfg)
    local menuActions = not ARK_INV.Apercu and ARK_INV.Actions.Ouvrir(slot, pile.item, true)
    local actions = ARK_INV.Actions.Principales(cfg, position, menuActions and #menuActions.options > 0,
        pile.item, cadrage)
    local rangeesBoutons = math.ceil(#actions / 2)
    local stats, hauteurStats = {}, 0
    local inv = ArkInventory or {}
    local repli = {CRIT_CHANCE = "Chance de critique", CRIT_DAMAGE_PERCENT = "Dégâts critiques",
        VITALITY = "Vitalité", CHAKRA = "Chakra max", ARMOR = "Armure", SPEED = "Vitesse",
        CHAKRA_POWER = "Résistance aux jutsu", MAX_WEIGHT = "Charge maximale"}
    local cles = {}
    for cle in pairs(cfg and cfg.stats or {}) do cles[#cles + 1] = cle end
    table.sort(cles, function(a, b)
        local ordre = inv.StatSortOrder or {}
        if (ordre[a] or 999) ~= (ordre[b] or 999) then return (ordre[a] or 999) < (ordre[b] or 999) end
        return a < b
    end)
    for _, cle in ipairs(cles) do
        local valeur = cfg.stats[cle]
        local libelle = (inv.StatLabelFR and inv.StatLabelFR[cle]) or repli[cle] or cle
        if isnumber(valeur) then
            if inv.GetEquipStatValue then valeur = inv.GetEquipStatValue(pile.item, cle, valeur)
            elseif ARK_EQ and ARK_EQ.Values then
                valeur = tonumber(ARK_EQ.Values["equip_" .. pile.item .. "_" .. cle .. "_lv1"]) or valeur
            end
            valeur = inv.FormatStatValue and inv.FormatStatValue(cle, valeur) or
                string.format("%+g%s", valeur, (cle == "CRIT_CHANCE" or cle == "CRIT_DAMAGE_PERCENT") and "%" or "")
        elseif istable(valeur) then
            local actifs = {}
            for k, v in pairs(valeur) do if v then actifs[#actifs + 1] = tostring(k) end end
            table.sort(actifs)
            valeur = table.concat(actifs, ", ")
        else valeur = tostring(valeur) end
        local texte = couper(libelle .. " : " .. valeur, FL(18), pw - padX * 2)
        for _, ligne in ipairs(texte) do stats[#stats + 1] = ligne end
    end
    local couleursStats = {}
    local comparaison = ARK_INV.Actions.Comparaison(Vue(), pile.item, cfg)
    if #comparaison > 0 then
        stats[#stats + 1] = "Différence avec l'équipement porté :"
        for _, ligne in ipairs(comparaison) do
            for _, texte in ipairs(couper(ligne.texte, FL(18), pw - padX * 2)) do
                stats[#stats + 1] = texte
                couleursStats[#stats] = ligne.gain and C(25, 91, 45) or C(151, 37, 30)
            end
        end
    end
    if #stats > 0 then hauteurStats = (#stats * 26 + 34) * sw end
    local hauteurUtilisations = #utilisations > 0 and (#utilisations * lhPetit + 6 * sw) or 0
    local contenu = pad + lhNom + 5 * sw + lhPetit + #lignes * lhPetit
        + hauteurUtilisations + 40 * sw + bh * 2 + pad
    contenu = contenu + hauteurStats
    contenu = contenu + (rangeesBoutons - 2) * (bh + 8 * sw)
    local ph = math.min(H(0.86), math.max(pw * 144 / 289, contenu))

    local px = rect.x + rect.w + 6 * sw
    local py = rect.y
    if px + pw > SX + SW then px = rect.x - pw + rect.w * 0.45 end
    if px < SX then px = SX + W(0.004) end
    if py + ph > SY + SH then py = SY + SH - ph - H(0.006) end
    if py < SY then py = SY + H(0.006) end

    -- LA CARTE DES BOUTONS REPART A ZERO. Le premier change de cle selon
    -- l'objet — « detruire » ou « consommer » — et l'ancienne cle garderait
    -- sinon la meme position : un seul clic declencherait les deux, dans un
    -- ordre que rien ne garantit.
    ui.boutons = nil
    ui.fiche = { slot = slot, pile = pile, cfg = cfg, x = px, y = py, w = pw, h = ph,
                 padX = padX, gap = gap, lignes = lignes, lhNom = lhNom, lhPetit = lhPetit,
                 pad = pad, bw = bw, bh = bh, type = CAT.Type(cfg), noms = noms,
                 source = rect, utilisations = utilisations }
    ui.fiche.stats, ui.fiche.scroll, ui.fiche.maxScroll = stats, 0, math.max(0, contenu - ph)
    ui.fiche.position, ui.fiche.rangeesBoutons = position, rangeesBoutons
    ui.fiche.couleursStats = couleursStats
    ui.fiche.actions = actions
    snd(SND.popup)
end

local function FermerFiche() ui.fiche = nil ; ui.boutons = nil end

function ARK_INV.Rechercher(texte)
    if not ui then return end
    ui.recherche = string.lower(string.sub(tostring(texte or ""), 1, 64))
    ui.defilement, ui.defVis, ui.scrollA, ui.listeSig = 0, 0, nil, nil
    FermerFiche()
end

-- ── LE DESSIN ─────────────────────────────────────────────────────────────
local AUCUN_FILTRE = {}

local function DessinerAideSkins(vue, survol)
    local porte = SkinAffiche()
    local sid = survol and survol.id or false
    if ui.aideTexte == nil or ui.aideSurvol ~= sid or ui.aidePorte ~= porte
        or ui.aideMain ~= vue.main or ui.aideW ~= SW then
        local aide
        if survol and survol.id == porte then
            aide = survol.nom .. (survol.id == "" and "  ·  portée" or "  ·  porté, clic pour retirer")
        elseif survol then
            aide = survol.nom .. "  ·  clic pour équiper"
        else
            aide = "Skins de katana du compte : un clic pour équiper"
            if not (vue.main and ArkKatanaSkins:PorteDesSkins(vue.main)) then
                aide = aide .. " (visible avec un katana en main)"
            end
        end
        ui.aideTexte = couper(aide, FL(16), W(0.335))[1] or aide
        ui.aideSurvol, ui.aidePorte, ui.aideMain, ui.aideW = sid, porte, vue.main, SW
    end
    draw.SimpleText(ui.aideTexte, FL(16), X(FILTER_X[1]), Y(FILTER_Y) + H(FILTER_H) / 2,
        C(205, 194, 169), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function Peindre(w, h)
    ui.premierePeinture = true
    SX, SY, SW, SH = ARK_INV.StageRect()
    ARK_INV.RebuildFonts()

    local vue = Vue()
    if not vue then return end

    local t = math.Clamp((SysTime() - ui.ouvertA) / 0.22, 0, 1)
    t = 1 - (1 - t) ^ 3
    local mx, my = gui.MouseX(), gui.MouseY()
    if ui.fiche and inRect(mx, my, ui.fiche.x, ui.fiche.y, ui.fiche.w, ui.fiche.h) then
        mx, my = -10000, -10000
    end


    Derma_DrawBackgroundBlur(frame, ui.flou)
    C_VOILE.a = 200 * t
    surface.SetAlphaMultiplier(1)
    draw.RoundedBox(0, 0, 0, w, h, C_VOILE)
    surface.SetAlphaMultiplier(t)

    -- La texture source assure la coherence avec les autres ecrans Arkaia.
    img("ark_inventaire/ark_inv_back_inv.png", SX, SY, SW, SH)
    if ARK_INV.Apercu then
        draw.SimpleText("APERÇU LOCAL • objets de démonstration", F(18),
            X(0.03), Y(0.93), C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- Le profil
    local lp = LocalPlayer()
    -- Le portrait vient AVANT le cadre : l'anneau se pose par-dessus.
    if ui.portraitPret and ui.matPortrait then
        local px, py, pw, ph = R(GEO.pp)
        -- Legerement rentre, pour que la tete reste dans l'anneau.
        -- Disque texture avec UV : ni buste carre hors du cercle, ni stencil global.
        local m2 = pw * 0.12
        if ui.portraitLargeur ~= SW then
            ui.portraitLargeur, ui.portraitDisque = SW, {}
            for i = 0, 63 do
                local a = i * math.pi * 2 / 64
                local u, v = 0.5 + math.cos(a) * 0.5, 0.5 + math.sin(a) * 0.5
                ui.portraitDisque[#ui.portraitDisque + 1] = {
                    x = px + m2 + u * (pw - m2 * 2), y = py + m2 + v * (ph - m2 * 2), u = u, v = v,
                }
            end
        end
        surface.SetMaterial(ui.matPortrait)
        surface.SetDrawColor(C_BLANC)
        surface.DrawPoly(ui.portraitDisque)
    end
    img("ark_inventaire/ark_inv_pp.png", R(GEO.pp))
    draw.SimpleText(lp:GetNWString("CharacterName", lp:Nick()), F(48),
        X(GEO.name[1]), Y(GEO.name[2]), C_BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    texteEspace("Niveau " .. lp:GetNWInt("CharacterLevel", 1), 16,
        X(GEO.lvl[1]), Y(GEO.lvl[2]), C_OR, 0.39)
    img("ark_inventaire/ark_inv_ryos.png", R(GEO.ryoIco))
    -- CharacterMoney, et pas autre chose : c'est le nom que dix-neuf endroits du
    -- depot utilisent. « ArkRyos » et « RyosAmount » existent aussi, sur un ou
    -- deux appelants isoles, et n'auraient affiche que zero.
    texteEspace(string.Comma(lp:GetNWInt("CharacterMoney", 0)), 24,
        X(GEO.ryo[1]), Y(GEO.ryo[2]),
        (inRect(mx, my, R(GEO.ryoClic)) or
            (ArkInventory and (ArkInventory.RyosHintUntil or 0) > CurTime())) and C_OR or C_BLANC, 0.08)

    -- Les onglets
    local objActif = ui.onglet == "objet"
    ui.tabO = approach(ui.tabO or 1, objActif and 1 or 0.4, 12)
    ui.tabC = approach(ui.tabC or 0.4, ui.onglet == "cosm" and 1 or 0.4, 12)
    ui.tabS = approach(ui.tabS or 0.4, ui.onglet == "skins" and 1 or 0.4, 12)
    -- R() REND QUATRE VALEURS, ET LUA N'EN GARDE QU'UNE AU MILIEU D'UNE LISTE.
    --
    -- `img(p, R(geo), couleur)` ne passait donc que le X, et la couleur
    -- atterrissait a la place de la hauteur : erreur Lua, et le dessin
    -- s'arretait la — tout ce qui suit dans Peindre ne se dessinait jamais.
    -- Un multi-retour ne s'etale qu'en DERNIERE position.
    local tox, toy, tow, toh = R(GEO.tabObj)
    img("ark_inventaire/ark_inv_objet.png", tox, toy, tow, toh, C(255, 255, 255, 255 * ui.tabO))
    img("ark_inventaire/ark_inv_separation.png", R(GEO.tabSep))
    local tcx, tcy, tcw, tch = R(GEO.tabCos)
    img("ark_inventaire/ark_inv_cosmetique.png", tcx, tcy, tcw, tch, C(255, 255, 255, 255 * ui.tabC))
    -- Le troisieme onglet n'a pas d'image a la maquette : meme police que les
    -- deux autres (JANSINA), meme hauteur de lettre, meme fondu.
    if SkinsDispo() then
        img("ark_inventaire/ark_inv_separation.png", R(GEO.tabSep2))
        draw.SimpleText("SKINS", "ArkInv_Onglet", X(GEO.tabSkin[1]), Y(GEO.tabSkin[2]) - H(2 / 1080),
            C(255, 255, 255, 255 * ui.tabS), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    -- Les filtres ; l'onglet des skins n'en a pas (sa ligne d'aide prend la place,
    -- dessinee apres la grille).
    for i, f in ipairs(ui.onglet == "skins" and AUCUN_FILTRE or CAT.FILTRES) do
        local fx, fy, fw, fh = RectFiltre(i)
        local actif = ui.filtre == f
        local gw, gh = fw * (actif and 1.12 or 1), fh * (actif and 1.12 or 1)
        local gx, gy = fx - (gw - fw) / 2, fy - (gh - fh) / 2
        img("ark_inventaire/ark_inv_minii_slot.png", gx, gy, gw, gh)
        local cible = (actif or inRect(mx, my, fx, fy, fw, fh)) and 1 or 0.5
        ui.filtreAmt[i] = approach(ui.filtreAmt[i] or cible, cible, 12)
        local isz = math.min(gw, gh) * 0.52
        imgContenue(ICONES_FILTRE[f], gx + (gw - isz) / 2, gy + (gh - isz) / 2, isz, isz,
            C(255, 255, 255, 255 * ui.filtreAmt[i]))
    end

    -- Le compteur X/40 — le total suit la grille, sinon il annonce 40/40 sur un
    -- sac qui en porte 47, et les sept derniers passent a la trappe.
    local borne = BorneGrille(vue)
    local occupees = 0
    if ui.onglet == "skins" then
        ListeSkins(vue)
        occupees, borne = ui.skinsPossedes or 0, ui.skinsTotal or 0
    else
        for i = 1, borne do
            local s = vue.bag[i]
            if s and CAT.Onglet(CAT.Fiche(s.item)) == ui.onglet then occupees = occupees + 1 end
        end
    end
    img("ark_inventaire/ark_inv_minislot_compt.png", R(GEO.compt))
    do
        -- CENTRE DANS SON CADRE, comme la maquette : cale a gauche, le nombre
        -- sortait du cartouche des que le sac depassait deux chiffres.
        local cur, maxs = tostring(occupees), "/" .. borne
        local ex = 0.17 * 24 * (SW / 1920)
        surface.SetFont(F(24))
        local function largeur(t)
            local w = 0
            for i = 1, #t do w = w + surface.GetTextSize(t:sub(i, i)) + ex end
            return w
        end
        local _, fh = surface.GetTextSize("0")
        local total = largeur(cur) + largeur(maxs) - ex
        local sx = X(GEO.compt[1]) + W(GEO.compt[3]) / 2 - total / 2
        local sy = Y(GEO.compt[2]) + H(GEO.compt[4]) / 2 - fh / 2
        local nx = texteEspace(cur, 24, sx, sy, C_CUR, 0.17)
        texteEspace(maxs, 24, nx, sy, C_MAX, 0.17)
    end

    -- La grille
    local cases, cw, ch, gx0, gy0, gh0 = Cases(vue, ui.defVis)
    local skinSurvol
    -- Deux pixels de marge, comme la maquette : cale pile, la decoupe rognait
    -- le bord du cadre des colonnes extremes et de la rangee du haut.
    render.SetScissorRect(math.floor(gx0 - 2), math.floor(gy0 - 2),
        math.ceil(gx0 + W(GEO.grid[3]) + 2), math.ceil(gy0 + gh0 + 2), true)
    -- L'ORDRE DE LA MAQUETTE : le fond de rarete d'ABORD, en pleine case et
    -- rentre de 8 %, du noir vers la couleur ; puis un voile gris qui le
    -- desature ; puis le CADRE par-dessus ; puis l'objet.
    for _, c in ipairs(cases) do
        local survole = inRect(mx, my, c.x, c.y, c.w, c.h)
        local rentre = c.w * 0.08
        local rar = (c.pile or c.skin) and CAT.CouleurRarete(c.cfg) or nil
        FondRarete(c.x + c.w / 2, c.y + c.h / 2,
            c.w - rentre * 2, c.h - rentre * 2, rar, 0, survole)
        img("ark_inventaire/ark_inv_slot_inv.png", c.x, c.y, c.w, c.h)
        if c.skin then
            if survole then skinSurvol = c end
            local porte, enVol = SkinAffiche()
            local estPorte = c.id == porte
            local isz = c.w * 0.72
            DessinerIcone(c.cfg, c.item, c.x + (c.w - isz) / 2, c.y + (c.h - isz) / 2, isz, isz,
                C(255, 255, 255, (estPorte and enVol) and 150 or 255))
            local p = icoParObjet[c.item]
            if not c.cfg or (c.cfg.model and p and not p.pret) then
                draw.SimpleText("…", FL(18), c.x + c.w / 2, c.y + c.h / 2, C(205, 194, 169), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            if estPorte or survole then
                draw.NoTexture()
                surface.SetDrawColor(estPorte and C_OR or C_SURVOL)
                surface.DrawOutlinedRect(c.x + c.w * 0.04, c.y + c.h * 0.04,
                    c.w * 0.92, c.h * 0.92, math.max(1, math.Round((estPorte and 3 or 2) * SW / 1920)))
            end
            if estPorte then
                draw.SimpleText("PORTÉ", F(14), c.x + c.w / 2, c.y + c.h * 0.86, C_OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        elseif c.pile then
            -- Une case en attente s'estompe : le geste est parti, le serveur n'a
            -- pas encore repondu, et on ne ment pas sur le resultat.
            local a = ETAT.EnAttente("sac:" .. c.slot) and 90 or 255
            local isz = c.w * 0.72
            DessinerIcone(c.cfg, c.pile.item,
                c.x + (c.w - isz) / 2, c.y + (c.h - isz) / 2, isz, isz,
                C(255, 255, 255, a))
            if not c.cfg or (c.cfg.model and icoParObjet[c.pile.item] and not icoParObjet[c.pile.item].pret) then
                draw.SimpleText("…", FL(18), c.x + c.w / 2, c.y + c.h / 2, C(205, 194, 169), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            elseif c.cfg.model and icoParObjet[c.pile.item] and icoParObjet[c.pile.item].echec then
                draw.SimpleText("?", FL(18), c.x + c.w / 2, c.y + c.h / 2, C(205, 194, 169), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            if (c.pile.qty or 1) > 1 then
                draw.SimpleText("x" .. c.pile.qty, F(16), c.x + c.w * 0.90, c.y + c.h * 0.86,
                    C_BLANC, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            -- d'autres systemes marquent la case (15/11/2026 : peremption des poissons et des plats, ark_peche)
            hook.Run("ArkInv_DessinerCase", c.pile.item, c.x, c.y, c.w, c.h)
            -- Il reste PENDANT le glissement : c'est le seul repere de la case
            -- visee, et le retirer aveuglait le geste.
            if survole then
                draw.NoTexture()
                surface.SetDrawColor(C_SURVOL)
                surface.DrawOutlinedRect(c.x + c.w * 0.04, c.y + c.h * 0.04,
                    c.w * 0.92, c.h * 0.92, math.max(1, math.Round(2 * SW / 1920)))
            end
        end
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    if ui.onglet == "skins" then DessinerAideSkins(vue, skinSurvol) end

    -- La barre de defilement
    -- LE RAIL EST TOUJOURS LA, meme quand il n'y a rien a faire defiler : la
    -- maquette le dessine sans condition, et le curseur se pose en haut. Le
    -- masquer vidait toute la colonne droite de la grille sur l'onglet
    -- Cosmetique ou sous un filtre etroit.
    do
        local maxDef = MaxDefilement(vue)
        local sx, sy, sw2, sh2 = R(GEO.scroll)
        img("ark_inventaire/ark_inv_scroll_back.png", sx, sy, sw2, sh2)
        local ph = sh2 * 0.175
        local ratio = maxDef > 0 and math.Clamp(ui.defVis / maxDef, 0, 1) or 0
        img("ark_inventaire/ark_inv_scroll_top.png", sx, sy + (sh2 - ph) * ratio, sw2, ph)
    end

    local bx, by, bw, bh = R(GEO.stats)
    draw.RoundedBox(0, bx, by, bw, bh, C(18, 15, 15, 230))
    surface.SetDrawColor(160, 142, 108, 180) surface.DrawOutlinedRect(bx, by, bw, bh)
    draw.SimpleText("Statistiques équipées", F(20), bx + bw / 2, by + bh / 2, C_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if ArkHDV and ArkHDV.Open then
        local hx,hy,hw,hh=R(GEO.marche)
        draw.RoundedBox(0,hx,hy,hw,hh,C(18,15,15,230))
        surface.SetDrawColor(160,142,108,180) surface.DrawOutlinedRect(hx,hy,hw,hh)
        draw.SimpleText("Marché",F(20),hx+hw/2,hy+hh/2,C_BLANC,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    if ARK_ACADEMY and ARK_ACADEMY.Livre and ARK_ACADEMY.Livre.Ouvrir then
        local ax,ay,aw,ah=R(GEO.academie)
        draw.RoundedBox(0,ax,ay,aw,ah,C(18,15,15,230))
        surface.SetDrawColor(160,142,108,180) surface.DrawOutlinedRect(ax,ay,aw,ah)
        draw.SimpleText("Académie",F(20),ax+aw/2,ay+ah/2,C_BLANC,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    -- Le modele et ses huit cases
    DessinerModele(ui.mdl, R(GEO.model))
    -- LE cam.End3D REMET LE MULTIPLICATEUR A 1. Sans cette ligne, tout ce qui
    -- vient apres — les huit cases, la croix, le fantome, la fiche — apparait
    -- d'un coup a pleine opacite pendant que le reste monte en fondu. L'ecran
    -- s'ouvrait en deux temps.
    surface.SetAlphaMultiplier(t)
    -- CE SONT LES MEMES CASES QUE LA GRILLE, tournees. J'y avais mis
    -- « slot_select », une image de 1156x576 — un bandeau deux fois plus large
    -- que haut — ecrasee dans un carre : d'ou les rectangles beiges.
    local iSurvol = EquipSous(mx, my)
    local enCombat = EnCombatVerrouille()
    for i = 1, NbCases() do
        local e = EQUIP[i]
        local ew, eh = W(e[3]), H(e[4])
        local ccx, ccy = X(e[1]) + ew / 2, Y(e[2]) + eh / 2
        local def = SlotDe(i)
        local repere = REPERES[def.slot]
        local id = ObjetEquipe(vue, def)
        FondRarete(ccx, ccy, ew * 0.82, eh * 0.82,
            id and CAT.CouleurRarete(CAT.Fiche(id)) or nil, e[5], iSurvol == i)
        imgRot("ark_inventaire/ark_inv_slot_inv.png", ccx, ccy, ew, eh, e[5])
        if id then
            local isz = math.min(ew, eh) * (def.slot == "kunai" and 0.82 or 0.58)
            DessinerIcone(CAT.Fiche(id), id, ccx - isz / 2, ccy - isz / 2, isz, isz, nil, ((e[5] + 90) % 180) - 90)
            -- En combat, la piece portee est grisee : elle ne se retire pas.
            if enCombat and SlotVerrouille(def) then
                imgRot("ark_inventaire/ark_inv_slot_inv.png", ccx, ccy, ew, eh, e[5], C(6, 5, 4, 150))
            end
        elseif repere then
            local isz = math.min(ew, eh) * (def.slot == "kunai" and 0.70 or 0.46)
            imgRot(repere[3],
                ccx, ccy, isz, isz, ((e[5] + 90) % 180) - 90,
                C(255, 255, 255, iSurvol == i and 210 or 125))
        end

    end

    -- L'objet glisse suit le curseur
    local clx, cly, clw, clh = R(GEO.close)
    img("ark_inventaire/ark_inv_exit.png", clx, cly, clw, clh,
        inRect(mx, my, clx, cly, clw, clh) and C_BLANC or C(220, 220, 220, 255))

    -- La fiche d'objet
    if ui.fiche then
        local p, cfg = ui.fiche, ui.fiche.cfg
        local sw = SW / 1920
        local mx, my = gui.MouseX(), gui.MouseY()
        img("ark_inventaire/ark_inv_slot_select.png", p.x, p.y, p.w, p.h)

        local ay = p.y + p.h - p.bh * p.rangeesBoutons - 8 * sw * (p.rangeesBoutons - 1) - p.pad * 1.3
        render.SetScissorRect(math.floor(p.x + p.padX - 4 * sw), math.floor(p.y + p.pad - 6 * sw),
            math.ceil(p.x + p.w - p.padX + 4 * sw), math.floor(ay - 24 * sw), true)
        local tx, ty = p.x + p.padX, p.y + p.pad - p.scroll
        -- La rarete a sa ligne : un nom long ne la pousse plus hors de la fiche.
        local rarete = CAT.CouleurRarete(cfg)
        local encre = C(math.floor(rarete.r * 0.48), math.floor(rarete.g * 0.40), math.floor(rarete.b * 0.36))
        for i, nom in ipairs(p.noms) do
            draw.SimpleText(nom, "ArkInv_TitreFiche", tx, ty + (i - 1) * 27 * sw, encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        local ry = ty + #p.noms * 27 * sw
        surface.SetDrawColor(18, 15, 16, 235)
        surface.DrawRect(tx - 3 * sw, ry, p.w - p.padX * 2 + 6 * sw, 23 * sw)
        draw.SimpleText(CAT.RARETE[CAT.Rarete(cfg)].nom, F(18),
            tx + 4 * sw, ry + 2 * sw, C(rarete.r, rarete.g, rarete.b), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        ty = ty + p.lhNom + 5 * sw

        -- La ligne de type, que la maquette pose entre la rarete et le texte.
        draw.SimpleText(p.type or "", FL(18), tx, ty, C(48, 43, 36), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        ty = ty + p.lhPetit

        for _, l in ipairs(p.lignes) do
            draw.SimpleText(l, FL(18), tx, ty, C(12, 10, 8), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            ty = ty + p.lhPetit
        end
        if #p.utilisations > 0 then
            ty = ty + 6 * sw
            for _, l in ipairs(p.utilisations) do
                draw.SimpleText(l, FL(18), tx, ty, C(126, 82, 25), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                ty = ty + p.lhPetit
            end
        end
        if #p.stats > 0 then
            ty = ty + 10 * sw
            surface.SetDrawColor(75, 63, 43, 110)
            surface.DrawRect(tx, ty, p.w - p.padX * 2, math.max(1, sw))
            ty = ty + 5 * sw
            draw.SimpleText("Statistiques", F(18), tx, ty, C(52, 36, 20), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            ty = ty + 24 * sw
            for i, ligne in ipairs(p.stats) do
                draw.SimpleText(ligne, FL(18), tx, ty, p.couleursStats[i] or C(12, 10, 8), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                ty = ty + 26 * sw
            end
        end
        render.SetScissorRect(0, 0, 0, 0, false)

        -- LES BOUTONS SONT ANCRES EN BAS DE LA CARTE, pas colles au texte : une
        -- description courte les faisait remonter au milieu du vide.
        --
        -- ET LE PREMIER CHANGE DE ROLE. Sur un objet consommable, ce n'est plus
        -- « detruire » mais « consommer » — c'est la maquette qui le dit, et
        -- c'est ce qui donne acces a la nourriture depuis l'inventaire.
        local ax = tx
        if ARK_INV.Apercu then
            draw.SimpleText("Aperçu : actions désactivées", FL(12), tx, ay - 20 * sw,
                C(70, 64, 53), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        ui.boutons = ui.boutons or {}
        local actions = p.resume and {{"close", "Fermer"}} or p.actions
        local raisonSurvol
        for i, b in ipairs(actions) do
            local ax, ay = tx + ((i - 1) % 2) * (p.bw + p.gap),
                ay + math.floor((i - 1) / 2) * (p.bh + 8 * sw)
            local survole = inRect(mx, my, ax, ay, p.bw, p.bh)
            local actif = b[1] == "close" or (cfg ~= nil and not ARK_INV.Apercu and
                (b[1] ~= "equip" or cfg.isSword or cfg.isCanne or cfg.equipable) and
                (b[1] ~= "delete" or not cfg.no_destroy) and
                (b[1] ~= "drop" or (cfg.scroll and ARK_Scroll_OpenDropDialog ~= nil) or
                    (not cfg.scroll and not cfg.no_drop)))
            local raison = ARK_INV.Actions.Raison(b[1], cfg, p.pile.item)
            if raison then actif = false end
            if survole and not actif then raisonSurvol = raison or "Action indisponible pour cet objet" end
            draw.RoundedBox(0, ax, ay, p.bw, p.bh,
                actif and (survole and C(65, 48, 34) or C(18, 16, 13)) or C(134, 128, 115))
            surface.SetDrawColor(190, 161, 103, actif and 150 or 45)
            surface.DrawRect(ax, ay, p.bw, math.max(1, sw))
            draw.SimpleText(b[2], F(16), ax + p.bw / 2, ay + p.bh / 2,
                actif and C_BLANC or C(185, 178, 164), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local r = ui.boutons[b[1]] or {}
            r[1], r[2], r[3], r[4], r.actif = ax, ay, p.bw, p.bh, actif
            ui.boutons[b[1]] = r
            ax = ax + p.bw + p.gap
        end
        if raisonSurvol then
            draw.SimpleText(raisonSurvol, FL(12), tx, ay - 18 * sw, C(100, 38, 24), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    -- LE FANTOME PASSE EN DERNIER : dessine avant la croix et la fiche, il
    -- glissait dessous des qu'on approchait du bord de l'ecran.
    -- LE FANTOME EST UNE CASE, PAS UNE ICONE : la maquette traine le degrade de
    -- rarete dans le cadre de case, a taille fixe.
    if ui.glisse and ui.glisse.actif then
        local rar = CAT.CouleurRarete(ui.glisse.cfg)
        local gs = W(0.035)
        FondRarete(mx, my, gs * 0.84, gs * 0.84, rar, 0)
        img("ark_inventaire/ark_inv_slot_inv.png", mx - gs / 2, my - gs / 2, gs, gs)
        DessinerIcone(ui.glisse.cfg, ui.glisse.pile.item,
            mx - gs * 0.35, my - gs * 0.35, gs * 0.7, gs * 0.7)
    end


    surface.SetAlphaMultiplier(1)
end

-- ── LES GESTES ────────────────────────────────────────────────────────────
--
-- Chaque geste part TOUT DE SUITE a l'ecran. Le serveur suit, et sa reponse
-- confirme ou corrige. Rien n'attend ici.

local function PremiereCaseLibre(vue)
    local i = 1
    while vue.bag[i] do i = i + 1 end
    return i
end

-- Le tier est verifiable ici : autant ne pas poser au serveur une question dont
-- on connait deja la reponse — il refuserait, et renverrait tout l'inventaire.
local function TierOk(id)
    if not ARK_CanEquipTier then return true end
    return ARK_CanEquipTier(LocalPlayer():GetNWString("CharacterGrade", "genin"), id)
end

Equiper = function(slotSac, pile, cfg, iCase, destination)
    if ARK_INV.Apercu then return end
    local def = destination or SlotDe(iCase)
    if not def then return end

    -- LA FICHE PEUT MANQUER, ET ELLE PEUT ARRIVER APRES.
    --
    -- Le catalogue se synchronise par vagues : le serveur en porte plus de
    -- 1700, un client fraichement connecte n'en a qu'une partie, et le
    -- rattrapage s'etale sur une minute et demie. Un objet dont la fiche n'est
    -- pas encore la s'affiche quand meme — mieux vaut une case occupee qu'un
    -- trou — mais l'equiper indexait alors une table nil.
    --
    -- On RELIT plutot que de simplement tester : la liste est mise en cache sur
    -- une signature qui ignore le catalogue, donc une fiche arrivee entre-temps
    -- n'y entrerait jamais.
    cfg = istable(cfg) and cfg or CAT.Fiche(pile and pile.item)
    if not istable(cfg) then snd(SND.error) return end
    local attendu = (def.type == "main") and "arme" or def.slot
    -- une canne a peche (ark_peche) se porte a la place de l'arme
    local compatible = (def.type == "main") and (cfg.isSword or cfg.isCanne)
        or (cfg.equipable == attendu)
        or (cfg.equipable == "accessoire" and (def.slot == "accessoire" or def.slot == "accessoire2"))
    if not compatible then snd(SND.error) return end
    if not TierOk(pile.item) then snd(SND.error) return end

    local n = (def.slot == "kunai") and (pile.qty or 1) or 1
    -- En combat, prendre la place d'une piece portee la renverrait au sac.
    if ARK_INV.CaseVerrouillee and ARK_INV.CaseVerrouillee(Vue(), def) then
        RESEAU.DemanderSansAvance("bag", slotSac, def.type, def.slot, pile.item, n)
        snd(SND.error)
        return
    end
    RESEAU.Equiper(slotSac, pile.item, n, def.slot, def.type)
    snd(SND.equip)
end

local function Desequiper(vue, iCase)
    if ARK_INV.Apercu then return end
    local def = SlotDe(iCase)
    if not def then return end
    local id = ObjetEquipe(vue, def)
    if not id then return end
    if ARK_INV.CaseVerrouillee(vue, def) then
        RESEAU.DemanderSansAvance(def.type, def.slot, "bag", PremiereCaseLibre(vue), id, 1)
        snd(SND.error)
        return
    end
    RESEAU.Desequiper(def.slot, def.type, id, PremiereCaseLibre(vue))
    snd(SND.unequip)
end

local function EquiperAutomatiquement(vue, slot, pile, cfg)
    if not cfg then return end
    local premier
    for i, def in ipairs(CAT.EQUIP[OngletEquip()]) do
        local compatible = (def.type == "main" and (cfg.isSword or cfg.isCanne)) or
            (def.type ~= "main" and (cfg.equipable == def.slot or
                (cfg.equipable == "accessoire" and def.slot == "accessoire2")))
        if compatible then
            premier = premier or i
            if not ObjetEquipe(vue, def) then premier = i break end
        end
    end
    if premier then Equiper(slot, pile, cfg, premier) end
end

-- ── LES ENTREES ───────────────────────────────────────────────────────────
local function JeterAuSol(p)
    if ARK_INV.Apercu then return end
    local cfg = CAT.Fiche(p.pile.item)
    if not cfg then return end
    if cfg.scroll then
        if ARK_Scroll_OpenDropDialog then ARK_Scroll_OpenDropDialog(p.slot, p.pile.item) end
        return
    end
    if cfg.no_drop then return end
    local personnage = LocalPlayer():GetNWInt("CharacterId", 0)
    local function Envoyer(texte)
        if LocalPlayer():GetNWInt("CharacterId", 0) ~= personnage then return end
        local nombre = tonumber(texte)
        if not nombre or nombre ~= nombre or nombre < 1 or nombre == math.huge then return end
        local vue = Vue()
        local courant = vue and vue.bag[p.slot]
        local fiche = CAT.Fiche(p.pile.item)
        if not courant or courant.item ~= p.pile.item or not fiche or fiche.no_drop or fiche.scroll then return end
        RESEAU.Jeter(p.slot, math.min(math.floor(nombre), courant.qty or 1, 9999))
    end
    local quantite = p.pile.qty or 1
    if quantite <= 1 then Envoyer(1) return end
    ARK_PAPIER.Prompt{title = "Jeter au sol", text = "Quantité à jeter (1 à " .. quantite .. ").",
        numeric = true, value = "1", confirm = "Jeter", onConfirm = Envoyer}
end

-- Un clic sur un skin l'equipe ; sur celui qu'on porte (ou sur la lame d'origine),
-- il le retire. Meme cadence que le serveur (0,5 s), qui refuse en silence.
local function ChoisirSkin(c)
    if ARK_INV.Apercu or not c or not c.skin then return end
    if util.NetworkStringToID("ARK_Katana_EquipSkin") == 0 then return end
    if CurTime() < (ui.skinProchain or 0) then return end
    local porte = SkinAffiche()
    local retirer = c.id == "" or c.id == porte
    if retirer and porte == "" then return end
    ui.skinProchain = CurTime() + 0.6
    if retirer then
        net.Start("ARK_Katana_UnequipSkin") net.SendToServer()
        ui.skinVise = { id = "", t = CurTime() + 1.5 }
        snd(SND.unequip)
    else
        net.Start("ARK_Katana_EquipSkin") net.WriteString(c.id) net.SendToServer()
        ui.skinVise = { id = c.id, t = CurTime() + 1.5 }
        snd(SND.equip)
    end
end

-- LA BARRE DE DEFILEMENT SE PREND A LA SOURIS (report #64, 27/11/2026) : elle etait dessinee mais seule la
-- molette faisait defiler. Zone de prise un peu plus large que le rail dessine (8 px a 1080p).
local function SurRail(mx, my)
    local sx, sy, sw2, sh2 = R(GEO.scroll)
    local marge = W(0.008)
    return inRect(mx, my, sx - marge, sy, sw2 + 2 * marge, sh2)
end

-- Ligne de defilement sous le curseur (meme calcul que le dessin du curseur de la barre).
local function DefilerVers(vue, my)
    local maxDef = MaxDefilement(vue)
    if maxDef <= 0 then return end
    local _, sy, _, sh2 = R(GEO.scroll)
    local ph = sh2 * 0.175
    local n = math.Round(math.Clamp((my - sy - ph / 2) / math.max(1, sh2 - ph), 0, 1) * maxDef)
    if n ~= ui.defilement then
        ui.defilement, ui.defVis, ui.scrollA = n, n, nil
        ui.cibleSurvol = nil
        FermerFiche()
    end
end

local function Clic(code)
    if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end
    SX, SY, SW, SH = ARK_INV.StageRect()
    local mx, my = gui.MouseX(), gui.MouseY()
    local vue = Vue()
    if not vue then return end

    if code == MOUSE_RIGHT then
        if ui.fiche and inRect(mx, my, ui.fiche.x, ui.fiche.y, ui.fiche.w, ui.fiche.h) then return end
        local ie = EquipSous(mx, my)
        if ie then
            local id = ObjetEquipe(vue, SlotDe(ie))
            local fiche = id and CAT.Fiche(id)
            local position = not ARK_INV.Apercu and id and EditeurPosition(id, fiche)
            -- Le superadmin a aussi le cadrage ici : c'est le seul chemin vers
            -- l'icone d'un objet PORTE (un compagnon equipe n'est pas dans le
            -- sac). Pour un joueur, rien ne change : pas de menu, le clic droit
            -- desequipe comme avant.
            local cadrage = id and PeutCadrer(id, fiche)
            if position or cadrage then
                FermerFiche()
                local menu = ARK_PAPIER.Menu()
                -- Le menu est une fenêtre à part : si l'inventaire a été fermé entre-temps
                -- (ui = nil), le clic ne doit rien faire au lieu de planter dans SlotDe.
                local function siInventaireOuvert(fn) return function() if not ui then return end fn() end end
                if position then
                    menu:AddOption("Modifier la position", siInventaireOuvert(function() ModifierPosition(id) end))
                end
                if cadrage then
                    menu:AddOption("Cadrer l'icône (pour tous)", siInventaireOuvert(function() Cadrer(id) end))
                end
                local verrou = ARK_INV.CaseVerrouillee(vue, SlotDe(ie))
                local option = menu:AddOption(verrou and "Déséquiper : impossible en combat" or "Déséquiper",
                    siInventaireOuvert(function()
                    local courant = Vue()
                    if courant and ObjetEquipe(courant, SlotDe(ie)) == id then Desequiper(courant, ie) end
                end))
                if verrou and option and option.SetEnabled then option:SetEnabled(false) end
                menu:Open()
            else Desequiper(vue, ie) FermerFiche() end
            return
        end
        if inRect(mx, my, R(GEO.grid)) then
            for _, c in ipairs(Cases(vue, ui.defVis or ui.defilement)) do
                if c.pile and inRect(mx, my, c.x, c.y, c.w, c.h) then
                    OuvrirFiche(c, c.slot, c.pile, c.cfg)
                    return
                end
            end
        end
        return
    end

    if ui.fiche then
        local p = ui.fiche
        if ui.boutons then
            for act, r in pairs(ui.boutons) do
                if inRect(mx, my, r[1], r[2], r[3], r[4]) then
                    if not r.actif then return end
                    local courant = vue.bag[p.slot]
                    if act ~= "close" and (not p.cfg or not courant or courant.item ~= p.pile.item) then
                        FermerFiche() return
                    end
                    if act == "position" then
                        ModifierPosition(p.pile.item)
                        return
                    elseif act == "cadrage" then
                        Cadrer(p.pile.item)
                    elseif act == "more" then
                        ARK_INV.Actions.Ouvrir(p.slot, p.pile.item)
                    elseif act == "drop" then
                        JeterAuSol(p)
                    elseif act == "read" then
                        if p.cfg.scroll then
                            net.Start("ARK_Scroll_RequestOpen")
                            net.WriteUInt(p.slot, 16)
                            net.SendToServer()
                        elseif ARK_MED_DOCS and ARK_MED_DOCS.Lire then
                            ARK_MED_DOCS.Lire(p.slot)
                        end
                    elseif act == "consume" then
                        RESEAU.Consommer(p.slot)
                        snd(SND.select)
                    elseif act == "delete" then
                        ARK_INV.Actions.Detruire(p.slot, p.pile.item)
                        snd(SND.select)
                    elseif act == "equip" then
                        EquiperAutomatiquement(vue, p.slot, p.pile, p.cfg)
                    end
                    FermerFiche() ; return
                end
            end
        end
        if inRect(mx, my, p.x, p.y, p.w, p.h) then return end
        FermerFiche()
    end

    if inRect(mx, my, R(GEO.close)) then ARK_INV.Fermer() return end
    if inRect(mx,my,R(GEO.marche)) and not ARK_INV.Apercu and ArkHDV and ArkHDV.Open then
        ARK_INV.Fermer() ArkHDV.Open() return
    end
    -- le Livre de l'Academie, lisible partout (cours, revisions)
    if inRect(mx,my,R(GEO.academie)) and not ARK_INV.Apercu and ARK_ACADEMY and ARK_ACADEMY.Livre and ARK_ACADEMY.Livre.Ouvrir then
        ARK_INV.Fermer() ARK_ACADEMY.Livre.Ouvrir() return
    end
    if inRect(mx, my, R(GEO.stats)) then
        local x, y, w, h = R(GEO.stats)
        OuvrirFiche({x=x,y=y,w=w,h=h}, nil, {item="__resume_equipement"}, {
            name="Statistiques équipées", description="Somme des bonus numériques des objets portés, hors effets temporaires et attributs du personnage.",
            stats=ARK_INV.Actions.Totaux(vue)
        })
        ui.fiche.resume = true
        return
    end
    if inRect(mx, my, R(GEO.ryoClic)) then
        if not ARK_INV.Apercu and ArkInventory and ArkInventory.OuvrirPoseDeRyos then
            ArkInventory.RyosHintUntil = 0
            ArkInventory.OuvrirPoseDeRyos()
        end
        return
    end

    if inRect(mx, my, R(GEO.tabObj)) then
        if ui.onglet ~= "objet" then ui.onglet, ui.defilement = "objet", 0 snd(SND.toggle) end return
    end
    if inRect(mx, my, R(GEO.tabCos)) then
        if ui.onglet ~= "cosm" then ui.onglet, ui.defilement = "cosm", 0 snd(SND.toggle) end return
    end
    if SkinsDispo() and inRect(mx, my, R(GEO.tabSkin)) then
        if ui.onglet ~= "skins" then ui.onglet, ui.defilement = "skins", 0 snd(SND.toggle) end return
    end

    for i, f in ipairs(ui.onglet == "skins" and AUCUN_FILTRE or CAT.FILTRES) do
        if inRect(mx, my, RectFiltre(i)) then
            if ui.filtre ~= f then ui.filtre, ui.defilement = f, 0 snd(SND.select) end return
        end
    end

    local ie = EquipSous(mx, my)
    if ie then
        if ObjetEquipe(vue, SlotDe(ie)) then Desequiper(vue, ie) end
        return
    end

    if code ~= MOUSE_LEFT then return end

    if SurRail(mx, my) and MaxDefilement(vue) > 0 then
        ui.railGlisse = true
        DefilerVers(vue, my)
        return
    end

    if ui.onglet == "skins" then
        for _, c in ipairs(Cases(vue, ui.defVis or ui.defilement)) do
            if c.skin and inRect(mx, my, c.x, c.y, c.w, c.h) then ChoisirSkin(c) return end
        end
        return
    end

    for _, c in ipairs(Cases(vue, ui.defVis or ui.defilement)) do
        if c.pile and inRect(mx, my, c.x, c.y, c.w, c.h) then
            ui.glisse = { slot = c.slot, pile = c.pile, cfg = c.cfg, rect = c,
                          x0 = mx, y0 = my, w = c.w, actif = false }
            return
        end
    end
end

local function Relache(code)
    if code ~= MOUSE_LEFT then return end
    ui.railGlisse = nil
    SX, SY, SW, SH = ARK_INV.StageRect()
    local mx, my = gui.MouseX(), gui.MouseY()
    local g = ui.glisse ; ui.glisse = nil
    if not g then return end
    local vue = Vue()
    if not vue then return end

    if g.actif then
        if ARK_INV.Apercu then return end
        local actuelle = vue.bag and vue.bag[g.slot]
        if not actuelle or actuelle.item ~= g.pile.item then return end
        local cfg = CAT.Fiche(actuelle.item)
        if cfg and cfg.equipable == "vetement" then
            -- Une case du sac reste une destination de rangement, même la case
            -- d'origine. Partout ailleurs, la tenue va sur le personnage.
            for _, c in ipairs(Cases(vue, ui.defVis or ui.defilement)) do
                if inRect(mx, my, c.x, c.y, c.w, c.h) then
                    if c.slot ~= g.slot then
                        RESEAU.Deplacer(g.slot, c.slot, actuelle.item, actuelle.qty or 1)
                        snd(SND.select)
                    end
                    return
                end
            end
            Equiper(g.slot, actuelle, cfg, nil, {slot="vetement", type="equip"})
            return
        end
        local ie = EquipSous(mx, my)
        if ie then
            Equiper(g.slot, g.pile, g.cfg, ie)
            return
        end
        -- Lache sur une autre case du sac : on deplace.
        for _, c in ipairs(Cases(vue, ui.defVis or ui.defilement)) do
            if inRect(mx, my, c.x, c.y, c.w, c.h) and c.slot ~= g.slot then
                RESEAU.Deplacer(g.slot, c.slot, g.pile.item, g.pile.qty or 1)
                snd(SND.select)
                return
            end
        end
        return
    end

    -- La fiche est reservee au clic droit ; le clic gauche sert au glisser-deposer.
end

-- ── OUVERTURE ET FERMETURE ────────────────────────────────────────────────
function ARK_INV.Ouvert() return IsValid(frame) end

-- Retirer le corps ne retire pas ses enfants clones : chacun est une entite
-- cliente a part, et l'oublier c'est une fuite a chaque ouverture.
local function DetruireModele(m)
    if not IsValid(m) then return end
    RetirerCosmetiques(m)
    for _, e in ipairs(m.ArkPieces or {}) do
        if IsValid(e) and e ~= m then e:Remove() end
    end
    m:Remove()
end

local function SignaturePersonnage()
    local lp = LocalPlayer()
    if not IsValid(lp) then return "" end
    return tostring(lp:GetModel()) .. ":" .. tostring(lp.GetSkin and lp:GetSkin() or 0)
        .. ":" .. tostring(lp.ARKHead)
        .. ":" .. tostring(ArkPlayerModels and lp.EntIndex and ArkPlayerModels[lp:EntIndex()])
end

function ARK_INV.Fermer()
    if ui and ui.musique then ui.musique:Stop() ui.musique = nil end
    for _, p in ipairs(icoPool) do
        if IsValid(p.ent) then p.ent:Remove() end
        p.ent = nil
    end
    if ui and ARK_INV.Garde then
        ARK_INV.Garde.onglet, ARK_INV.Garde.filtre = ui.onglet, ui.filtre
        ARK_INV.Garde.defilement = ui.defilement
    end
    if ui then DetruireModele(ui.mdl) end
    if IsValid(frame) then
        snd(SND.close)
        frame:Remove()
    end
    frame, ui = nil, nil
    ARK_INV.Apercu = nil
end

-- OUVRIR N'OUVRE QUE. Ce fut une bascule, et ca cassait /dropmoney : le serveur
-- repond a la commande par DEUX messages a la suite (ArkInventory_Open puis
-- ARK_DropMoney_Hint), et les deux passent par ArkInventory.OpenMenu. Le premier
-- ouvrait, le second refermait dans la meme image. Tout ce qui appelle OpenMenu
-- dans le depot veut ouvrir ; la bascule est le seul travail de la touche.
-- L'inventaire ouvert sur l'onglet des skins de katana : c'est la qu'ils
-- s'equipent desormais (menu du katana, commande de la boutique).
-- Rend vrai si l'onglet est a l'ecran.
function ARK_INV.OuvrirSkins()
    if not SkinsDispo() then return false end
    if ui then
        if ui.onglet ~= "skins" then ui.onglet, ui.defilement = "skins", 0 end
        FermerFiche()
        return true
    end
    ARK_INV.Garde = ARK_INV.Garde or { onglet = "objet", filtre = "menu", defilement = 0 }
    ARK_INV.Garde.onglet, ARK_INV.Garde.defilement = "skins", 0
    ARK_INV.Ouvrir()
    return ui ~= nil
end

function ARK_INV.Ouvrir()
    if not ARK_CLIENT_CONTEXT or not ARK_CLIENT_CONTEXT.AllowUI() then return end
    if IsValid(frame) then return end
    if not Vue() then
        print("[ARK Inventaire] Aucun inventaire charge. En solo : ark_inventaire_apercu")
        return
    end
    ARK_INV.RebuildFonts()

    -- CE QUE LE JOUEUR AVAIT CHOISI SURVIT A LA FERMETURE.
    --
    -- Dans la livraison, l'onglet, le filtre et la ligne de defilement vivent
    -- dans le module de logique, que ni l'ouverture ni la fermeture ne touchent
    -- — la preuve est que l'animation de defilement s'amorce sur la valeur
    -- conservee. Les remettre a zero a chaque ouverture obligeait a re-filtrer
    -- et a re-descendre a chaque fois qu'on rouvre le sac.
    ARK_INV.Garde = ARK_INV.Garde or { onglet = "objet", filtre = "menu", defilement = 0 }
    local g = ARK_INV.Garde
    if g.onglet == "skins" and not (ArkKatanaSkins and ArkKatanaSkins.List) then g.onglet = "objet" end
    ui = { onglet = g.onglet, filtre = g.filtre, defilement = g.defilement,
           defVis = g.defilement, filtreAmt = {}, ouvertA = SysTime(), flou = SysTime() }
    ui.modeleCharge = false
    ui.portraitActualiserJusqua = CurTime() + 2
    if CHRONO:GetBool() then
        ui.chrono = { debut = SysTime(), images = 0 }
        cuissonChrono = { debut = SysTime(), n = 0 }
    end

    frame = vgui.Create("EditablePanel")
    local instanceUi = ui
    if sound and sound.PlayFile then
        sound.PlayFile("sound/ark_perso/ark_perso_bg_music_nature.mp3", "noplay", function(ch)
            if not ch then return end
            if ui ~= instanceUi or not IsValid(frame) then ch:Stop() return end
            instanceUi.musique = ch
            ch:EnableLooping(true)
            ch:SetVolume(0.18)
            ch:Play()
        end)
    end
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:MakePopup()
    -- LE CLAVIER RESTE AU JEU. L'ancien ecran le capturait et ne le rendait
    -- jamais : le joueur ne pouvait plus parler, et ses binds ouvraient des
    -- menus par-dessus.
    frame:SetKeyboardInputEnabled(false)
    if vgui.GetControlTable then
        local recherche = vgui.Create("DTextEntry", frame)
        ui.champRecherche = recherche
        recherche:SetFont(FL(16))
        recherche:SetUpdateOnType(true)
        recherche:SetKeyboardInputEnabled(true)
        recherche.OnValueChange = function(_, value) if ui == instanceUi then ARK_INV.Rechercher(value) end end
        recherche.Paint = function(self, w, h)
            draw.RoundedBox(0, 0, 0, w, h, C(18, 15, 15, 220))
            surface.SetDrawColor(140, 126, 106, 170) surface.DrawOutlinedRect(0, 0, w, h)
            self:DrawTextEntryText(C_BLANC, C(110, 71, 35), C_BLANC)
            if self:GetText() == "" and not self:HasFocus() then
                draw.SimpleText("Rechercher…", FL(16), 8, h / 2, C(180, 172, 155), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        local x, y, w, h = R(GEO.recherche)
        recherche:SetPos(x,y) recherche:SetSize(w,h)
    end
    gui.HideGameUI()

    frame.Paint = function(self, w, h)
        if self ~= frame or ui ~= instanceUi then return end
        render.PushFilterMin(TEXFILTER.ANISOTROPIC)
        render.PushFilterMag(TEXFILTER.LINEAR)
        local tDessin = ui.chrono and SysTime()
        local ok, err = xpcall(function() Peindre(w, h) end, debug.traceback)
        local ch = ui.chrono
        if ch then
            ch.images = ch.images + 1
            local maintenant = SysTime()
            if ch.images == 1 then
                print(string.format("[Chrono inventaire] ouverture -> premiere image : %d ms (dessin %d ms)",
                    math.floor((maintenant - ch.debut) * 1000), math.floor((maintenant - tDessin) * 1000)))
            elseif ch.precedente and maintenant - ch.precedente > 0.06 then
                print(string.format("[Chrono inventaire] image lente a %d ms : %d ms", math.floor((maintenant - ch.debut) * 1000),
                    math.floor((maintenant - ch.precedente) * 1000)))
            end
            ch.precedente = maintenant
            if maintenant - ch.debut > 4 then ui.chrono = nil end
        end
        -- Toujours rendre l'etat 2D au moteur, meme si un objet echoue.
        -- Sinon chaque image empile deux filtres de plus jusqu'a overflow.
        render.PopFilterMag()
        render.PopFilterMin()
        render.SetScissorRect(0, 0, 0, 0, false)
        surface.SetAlphaMultiplier(1)
        if not ok then
            ARK_INV.Fermer()
            ErrorNoHalt("[ARK Inventaire] Rendu interrompu : " .. tostring(err) .. "\n")
        end
    end
    frame.OnMousePressed = function(_, code) Clic(code) end
    frame.OnMouseReleased = function(_, code) Relache(code) end
    frame.OnMouseWheeled = function(_, delta)
        local p = ui.fiche
        if p and inRect(gui.MouseX(), gui.MouseY(), p.x, p.y, p.w, p.h) then
            p.scroll = math.Clamp(p.scroll - delta * W(0.02), 0, p.maxScroll)
            return true
        end
        local vue = Vue()
        if not vue then return true end
        local n = math.Clamp(ui.defilement - delta, 0, MaxDefilement(vue))
        if n ~= ui.defilement then
            ui.scrollDepart, ui.scrollA = ui.defVis, SysTime()
            ui.defilement = n
            ui.cibleSurvol = nil
            FermerFiche()
        end
        return true
    end
    frame.Think = function(self)
        if self ~= frame or ui ~= instanceUi then return end
        if IsValid(ui.champRecherche) then
            ui.champRecherche:SetVisible(not ui.fiche)
            SX, SY, SW, SH = ARK_INV.StageRect()
            local x,y,w,h = R(GEO.recherche)
            ui.champRecherche:SetPos(x,y) ui.champRecherche:SetSize(w,h)
        end
        -- LE MANNEQUIN ATTEND QUE LE MENU SOIT A L'ECRAN. L'ecran s'ouvre en
        -- fondu depuis une transparence totale ; construire le mannequin des la
        -- deuxieme image (copie du modele, tete habillee, cosmetiques) gardait
        -- l'ecran invisible tout le temps de cette construction, puis il
        -- surgissait d'un coup : « le menu met du temps a s'afficher ». Le
        -- fondu dure 0,22 s ; le mannequin arrive juste apres.
        if ui.premierePeinture and not ui.modeleCharge and SysTime() - ui.ouvertA >= 0.25 then
            ui.modeleCharge = true
            local tM = ui.chrono and SysTime()
            ui.mdl = BatirModele()
            if tM then print(string.format("[Chrono inventaire] mannequin : %d ms", math.floor((SysTime() - tM) * 1000))) end
            ui.signaturePersonnage = SignaturePersonnage()
            ui.portraitActualiserJusqua = CurTime() + 2
            return
        end
        if frame:GetWide() ~= ScrW() or frame:GetTall() ~= ScrH() then
            frame:SetSize(ScrW(), ScrH())
            FermerFiche()
        end
        if gui.IsGameUIVisible() and not gui.IsConsoleVisible() then
            gui.HideGameUI() ; ARK_INV.Fermer() ; return
        end
        if IsValid(ui.mdl) and (ui.mdl:GetSequenceCount() or 0) > 0 then
            ui.mdl:FrameAdvance(FrameTime())
        end
        -- LA CUISSON SE FAIT ICI, JAMAIS DANS LE DESSIN. Pousser une cible de
        -- rendu a l'interieur d'une passe en cours la casse — c'est la lecon
        -- ecrite noir sur blanc dans le systeme de marques du visage. Le Think
        -- est hors passe de rendu.
        ActualiserIcones()
        if ui.fiche and not ui.fiche.cfg then
            local p = ui.fiche
            local cfg = CAT.Fiche(p.pile.item)
            if cfg then OuvrirFiche(p.source, p.slot, p.pile, cfg) end
        end
        if ui.modeleCharge and CurTime() >= (ui.verifierPersonnage or 0) then
            ui.verifierPersonnage = CurTime() + 0.25
            -- Les cosmetiques suivent l'equipement (gestes en vol compris) ; s'ils
            -- changent, le portrait est recuit ici, hors de toute passe de rendu.
            -- Un mannequin que la tenue va faire detruire juste dessous n'est pas
            -- habille pour rien.
            if ui.signaturePersonnage == SignaturePersonnage() and HabillerCosmetiques(ui.mdl, Vue()) then
                ui.portraitPret = false
            end
            if ui.signaturePersonnage ~= SignaturePersonnage() then
                DetruireModele(ui.mdl)
                ui.mdl, ui.modeleCharge, ui.portraitPret, ui.portraitFinal = nil, false, false, false
                return
            end
        end
        -- Les textures du visage peuvent etre cuites de facon differee.
        if not ui.portraitPret or (not ui.portraitFinal and CurTime() >= ui.portraitActualiserJusqua) then
            if ui.portraitPret then ui.portraitFinal = true end
            local tP = ui.chrono and not ui.portraitPret and SysTime()
            CuirePortrait(ui.mdl)
            if tP then print(string.format("[Chrono inventaire] portrait : %d ms", math.floor((SysTime() - tP) * 1000))) end
        end
        -- Une icone par image : c'est court, mais ca reste un changement de
        -- cible de rendu, et en enchainer quarante d'un coup se verrait.
        CuireUneIcone()
        SX, SY, SW, SH = ARK_INV.StageRect()
        if ui.scrollA then
            local progression = math.Clamp((SysTime() - ui.scrollA) / 0.10, 0, 1)
            local t = progression * (2 - progression)
            ui.defVis = ui.scrollDepart + (ui.defilement - ui.scrollDepart) * t
            if progression >= 1 then ui.scrollA = nil ui.defVis = ui.defilement end
        else
            ui.defVis = ui.defilement
        end
        local mx, my = gui.MouseX(), gui.MouseY()
        -- curseur de la barre tenu : il suit la souris tant que le bouton reste enfonce (relache hors fenetre compris)
        if ui.railGlisse then
            local vueRail = input.IsMouseDown(MOUSE_LEFT) and Vue()
            if vueRail then DefilerVers(vueRail, my) else ui.railGlisse = nil end
        end
        -- Une fiche reste accessible en passant de l'objet a ses boutons.
        local surFiche = ui.fiche and inRect(mx, my, ui.fiche.x, ui.fiche.y, ui.fiche.w, ui.fiche.h)
        if surFiche then Survol("fiche") return end
        -- Seuil de glissement : en deca, c'est un clic, pas un deplacement.
        if ui.glisse and not ui.glisse.actif then
            if math.abs(mx - ui.glisse.x0) + math.abs(my - ui.glisse.y0) > 6 then
                ui.glisse.actif = true ; FermerFiche()
            end
        end
        local cle
        if inRect(mx, my, R(GEO.close)) then cle = "x"
        elseif inRect(mx, my, R(GEO.ryoClic)) then cle = "ryos"
        elseif inRect(mx, my, R(GEO.tabObj)) then cle = "to"
        elseif inRect(mx, my, R(GEO.tabCos)) then cle = "tc"
        elseif SkinsDispo() and inRect(mx, my, R(GEO.tabSkin)) then cle = "ts" end
        if not cle and ui.onglet ~= "skins" then
            for i = 1, #CAT.FILTRES do
                if inRect(mx, my, RectFiltre(i)) then cle = "f" .. i break end
            end
        end
        if not cle then
            local ie = EquipSous(mx, my)
            if ie then cle = "e" .. ie end
        end
        -- LA ZONE LA PLUS SURVOLEE DE L'ECRAN ETAIT MUETTE. La maquette balaye
        -- aussi la grille pour poser sa cle de survol ; je m'arretais aux cases
        -- d'equipement.
        if not cle then
            local vue = Vue()
            if vue then
                for _, c in ipairs(Cases(vue, ui.defVis or ui.defilement)) do
                    if c.pile and inRect(mx, my, c.x, c.y, c.w, c.h) then
                        cle = "s" .. c.slot
                        break
                    end
                    if c.skin and inRect(mx, my, c.x, c.y, c.w, c.h) then
                        cle = "k" .. c.id
                        break
                    end
                end
            end
        end
        Survol(cle)
    end
    frame.OnRemove = function(self)
        if instanceUi.musique then instanceUi.musique:Stop() instanceUi.musique = nil end
        -- Panel:Remove est differe dans le moteur. L'ancien OnRemove peut
        -- arriver APRES l'ouverture suivante : il ne doit pas toucher celle-ci.
        DetruireModele(instanceUi.mdl)
        if frame == self then
            frame, ui = nil, nil
            ARK_INV.Apercu = nil
        end
    end

    snd(SND.open)
end

-- LES IMAGES DES ECRANS SE CHARGENT AVANT LA PREMIERE OUVERTURE. Dessiner
-- l'inventaire la premiere fois lisait toutes ses images sur le disque (dont un
-- fond de 1920 x 1080) : 519 ms pour une seule image mesuree en jeu, ecran fige.
-- On les charge en tache de fond juste apres l'arrivee, quelques-unes par
-- image ; la premiere ouverture les trouve pretes.
local function PrechargerImages()
    local liste = {}
    local function Ajouter(dossier, dossierMat)
        for _, f in ipairs(file.Find("materials/" .. dossier .. "/*.png", "GAME") or {}) do
            liste[#liste + 1] = dossierMat .. "/" .. f
        end
    end
    Ajouter("ark_inventaire", "ark_inventaire")
    Ajouter("ark_inventaire/cat", "ark_inventaire/cat")
    Ajouter("ark_inventaire/reperes", "ark_inventaire/reperes")
    Ajouter("ark_inventory/coffre", "ark_inventory/coffre")
    local i = 0
    timer.Create("ArkInv_PrechargerImages", 0.05, 0, function()
        for _ = 1, 3 do
            i = i + 1
            local p = liste[i]
            if not p then timer.Remove("ArkInv_PrechargerImages") return end
            if p:find("^ark_inventaire/") then M(p) else Material(p) end
        end
    end)
end
hook.Add("InitPostEntity", "ArkInv_PrechargerImages", function() timer.Simple(8, PrechargerImages) end)

-- LA BASCULE, ET RIEN D'AUTRE. C'est ce que veut la touche du joueur : ouvrir si
-- c'est ferme, fermer si c'est ouvert. Aucun message reseau ne passe par ici.
function ARK_INV.Basculer()
    if IsValid(frame) then ARK_INV.Fermer() else ARK_INV.Ouvrir() end
end

-- Un instantane serveur ne reconstruit RIEN : l'ecran lit l'etat a chaque
-- image. On invalide seulement le cache de liste.
hook.Add("ArkInventaire_Synchro", "ArkInv_Menu_Rafraichir", function()
    if ui then ui.listeSig = nil end
end)

concommand.Add("ark_inventaire", function() ARK_INV.Basculer() end)

