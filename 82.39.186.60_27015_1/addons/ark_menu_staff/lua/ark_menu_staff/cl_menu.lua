-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/cl_menu.lua
-- ============================================================================
--  MENU STAFF ARKAIA — moteur du menu (client)
--
--  Menu vertical en haut à gauche, piloté au clavier (façon RageUI) :
--    ↑ ↓ naviguer · ← → changer une valeur · Entrée valider · Retour revenir
--  Le joueur garde la souris et peut se déplacer (ZQSD) menu ouvert : on ne
--  prend PAS le clavier, on lit les flèches / Entrée / Retour et on bloque
--  seulement leurs binds (les flèches tournent la vue par défaut).
--
--  Un écran = une fonction (cl_ecrans.lua) qui rend { titre, compteur, lignes,
--  recherche }. Les lignes sont préparées UNE fois à l'entrée de l'écran (et à
--  chaque réponse du serveur) : le dessin ne fait que lire, zéro allocation.
-- ============================================================================

ARK_MS = ARK_MS or {}
local MS = ARK_MS
MS.M = MS.M or { ouvert = false, pile = {}, filtre = "", confirme = nil }
local M = MS.M

local RNDX = include("rndx.lua")

-- ----------------------------------------------------------------------------
-- Échelle, polices, couleurs (charte « RageUI » demandée, repères ARK_UI)
-- ----------------------------------------------------------------------------
local ech = ScrH() / 1080
local function S(v) return math.max(1, math.floor(v * ech + 0.5)) end
MS.S = S

local function Polices()
    ech = ScrH() / 1080
    -- Roboto (livrée avec GMod) : même rendu que la référence, et les espaces ne sautent pas (Poppins les mangeait)
    surface.CreateFont("ArkMS_Ligne",  { font = "Roboto",        size = S(17),   weight = 400, antialias = true, extended = true })
    surface.CreateFont("ArkMS_Barre",  { font = "Roboto Medium", size = S(14),   weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkMS_Compte", { font = "Roboto Black",  size = S(30),   weight = 900, antialias = true, extended = true })
    surface.CreateFont("ArkMS_Desc",   { font = "Roboto",        size = S(15),   weight = 400, antialias = true, extended = true })
    surface.CreateFont("ArkMS_DescB",  { font = "Roboto",        size = S(15),   weight = 400, antialias = true, extended = true })
    surface.CreateFont("ArkMS_Sous",   { font = "Roboto",        size = S(11),   weight = 400, antialias = true, extended = true })
    surface.CreateFont("ArkMS_Pastille", { font = "Roboto Bold", size = S(12),   weight = 700, antialias = true, extended = true })
    surface.CreateFont("ArkMS_Sep",    { font = "Roboto Medium", size = S(12),   weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkMS_Logo",   { font = "Chinese Rocks Rg", size = S(54),   weight = 500, antialias = true, extended = true })
end
Polices()

local C = {
    vert      = Color(46, 139, 54),
    vertClair = Color(126, 224, 138),
    violet    = Color(180, 156, 255),
    rouge     = Color(255, 100, 100),
    rougePas  = Color(214, 69, 69),
    texte     = Color(238, 241, 244),
    gris      = Color(139, 147, 158),
    grisClair = Color(195, 201, 209),
    grisFonce = Color(127, 136, 147),
    ligne     = Color(8, 10, 12, 178),
    ligneSep  = Color(255, 255, 255, 11),
    barre     = Color(0, 0, 0, 219),
    descFond  = Color(8, 10, 12, 209),
    sepFond   = Color(0, 0, 0, 204),
    verrouSel = Color(60, 65, 72),
    voileBan  = Color(16, 17, 19, 205),
    blanc     = Color(255, 255, 255),
    lueur     = Color(255, 255, 255, 16),
    ombre     = Color(0, 0, 0, 140),
    cadreRech = Color(46, 139, 54, 230),
    rechFond  = Color(20, 22, 25, 214),
    staff     = Color(185, 166, 255),
    noir      = Color(0, 0, 0, 230),
}
MS.C = C
local scA, scB = Color(0, 0, 0), Color(0, 0, 0)
local function CA(sc, col, a) sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, a return sc end

local MAT_LOGO     = Material("slayn/arkaia/arkaia_menustaff/arkaia_logo_texte.png", "smooth mips")
local MAT_SHURIKEN = Material("slayn/arkaia/arkaia_menustaff/arkaia_shuriken.png", "smooth mips")
local MAT_GRAD_B   = Material("vgui/gradient-d")
local MAT_LOUPE    = Material("icon16/magnifier.png")
local MAT_CADENAS  = Material("icon16/lock.png")
local MAT_COCHE    = Material("icon16/tick.png")
local icones = {}
local function Icone(chemin)
    if not chemin then return nil end
    local m = icones[chemin]
    if not m then m = Material(chemin) icones[chemin] = m end
    return m
end
MS.Icone = Icone

-- ----------------------------------------------------------------------------
-- Géométrie (1080p) : celle de la maquette, x S()
-- ----------------------------------------------------------------------------
local G = {}
local function Geometrie()
    G.x, G.y, G.w = S(32), S(32), S(432)
    G.hBan, G.hBarre, G.hLigne, G.hSep = S(100), S(44), S(42), S(24)
    G.pad, G.ic, G.gapIc = S(12), S(16), S(10)
    G.hRech, G.ecart = S(40), S(4)
    G.maxLignes = 10
end
Geometrie()
hook.Add("OnScreenSizeChanged", "ArkMS_Echelle", function()
    Polices() Geometrie()
    if M.ouvert then MS.Rafraichir() end
end)

-- ----------------------------------------------------------------------------
-- Texte des descriptions : segments colorés préparés à la construction
--   MS.D("Objet : ", MS.V("kunai"), " · Poids : ", MS.N("0,4 kg"))
-- ----------------------------------------------------------------------------
function MS.V(t) return { tostring(t), C.violet } end
function MS.N(t) return { tostring(t), C.vertClair } end
function MS.R(t) return { tostring(t), C.rouge } end
function MS.B(t) return { tostring(t), C.grisClair, "ArkMS_DescB" } end
function MS.D(...)
    local l = {}
    for i = 1, select("#", ...) do
        local s = select(i, ...)
        if istable(s) then l[#l + 1] = s else l[#l + 1] = { tostring(s), Color(166, 173, 183) } end
    end
    return l
end

-- surface.GetTextSize ignore les espaces en fin de texte : on les ajoute à la main (police déjà posée)
local function Largeur(txt)
    local w = surface.GetTextSize(txt)
    local fin = #txt - #(string.match(txt, "^(.-)%s*$") or txt)
    if fin > 0 then w = w + fin * (surface.GetTextSize("a a") - surface.GetTextSize("aa")) end
    return w
end
MS.Largeur = Largeur

-- découpe une description (liste de lignes de segments) à la largeur du menu
local function Couper(lignes, largeur)
    local sortie = {}
    for _, segs in ipairs(lignes or {}) do
        local cur, x = {}, 0
        for _, sg in ipairs(segs) do
            local police = sg[3] or "ArkMS_Desc"
            surface.SetFont(police)
            local tete = #sg[1] - #(string.match(sg[1], "^%s*(.-)$") or "")
            if tete > 0 and x > 0 then x = x + Largeur("a" .. string.rep(" ", tete)) - Largeur("a") end
            for mot, blanc in string.gmatch(sg[1], "([^%s]+)(%s*)") do
                local m = mot .. blanc
                local w = Largeur(m)
                if x + w > largeur and x > 0 then
                    sortie[#sortie + 1] = cur
                    cur, x = {}, 0
                end
                cur[#cur + 1] = { m, sg[2], police, x }
                x = x + w
            end
        end
        sortie[#sortie + 1] = cur
    end
    return sortie
end

-- ----------------------------------------------------------------------------
-- Préparation d'un écran
-- ----------------------------------------------------------------------------
--  Ligne : { t, ic, desc, type = "sous"|"action"|"bascule"|"choix"|"info"|"sep"|"saisie",
--            ouvrir = fn(), action = id, cible = ply, etat = bool, valeurs = { {t,v} }, idx,
--            verrou = "raison", danger, badge, droite = "texte", couleur, staff, onEntree = fn(ligne) }
local function Preparer(ecran)
    local largeurTexte = G.w - G.pad * 2 - G.ic - G.gapIc
    for _, l in ipairs(ecran.lignes) do
        local police = l.type == "sep" and "ArkMS_Sep" or "ArkMS_Ligne"
        surface.SetFont(police)
        local reserve = 0
        if l.type == "sous" then reserve = S(28) end
        if l.type == "bascule" then reserve = S(28) end
        if l.type == "choix" then
            local v = l.valeurs and l.valeurs[l.idx or 1]
            l.valTexte = v and v.t or "—"
            reserve = surface.GetTextSize(l.valTexte) + S(44)
        end
        if l.droite then reserve = math.max(reserve, surface.GetTextSize(l.droite) + S(16)) end
        if l.badge then reserve = reserve + S(30) end
        if l.verrou then reserve = reserve + S(24) end
        l.mat = Icone(l.ic)
        -- préfixe [id] gris + nom + suffixe « | pseudo » gris (liste des joueurs)
        local dispo = largeurTexte - reserve
        local t = l.t or ""
        if l.prefixe then dispo = dispo - Largeur(l.prefixe .. " ") end
        local tw = surface.GetTextSize(t)
        if tw > dispo then
            while #t > 1 and surface.GetTextSize(t .. "…") > dispo do t = string.sub(t, 1, #t - 1) end
            t = t .. "…"
            l.suffixeVu = nil
        elseif l.suffixe then
            local reste = dispo - tw
            local s = " " .. l.suffixe
            if surface.GetTextSize(s) > reste then
                while #s > 2 and surface.GetTextSize(s .. "…") > reste do s = string.sub(s, 1, #s - 1) end
                s = (#s > 2) and (s .. "…") or nil
            end
            l.suffixeVu = s
        end
        l.tVu = t
        l.prefixeW = l.prefixe and Largeur(l.prefixe .. " ") or 0
        l.tW = surface.GetTextSize(t)
    end
end

local function Haut() return M.pile[#M.pile] end
MS.Haut = Haut

-- majuscules avec accents (string.upper ne touche qu'à l'ASCII)
local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["î"] = "Î",
                  ["ï"] = "Ï", ["ô"] = "Ô", ["û"] = "Û", ["ù"] = "Ù", ["ç"] = "Ç", ["ō"] = "Ō", ["ū"] = "Ū" }
function MS.Maj(s)
    s = string.upper(s)
    for min, maj in pairs(ACCENTS) do s = string.gsub(s, min, maj) end
    return s
end

function MS.Rafraichir(garderSel)
    local e = Haut()
    if not e then return end
    local ok, res = pcall(e.fn, e.arg, e)
    if not ok then
        ErrorNoHalt("[ArkMS] écran " .. tostring(e.id) .. " : " .. tostring(res) .. "\n")
        res = { titre = "Erreur", lignes = { { t = "Écran indisponible", ic = "icon16/error.png", type = "info" } } }
    end
    e.vue = res
    res.titreMaj = MS.Maj(res.titre or "")
    if res.recherche then table.insert(res.lignes, 1, { type = "recherche", t = res.recherche }) end
    Preparer(res)
    local n = #res.lignes
    e.total = n
    -- à l'entrée : 1er résultat choisi (↑ remonte sur la recherche)
    if not garderSel then e.sel = e.sel or ((res.recherche and n >= 2) and 2 or 1) end
    e.sel = math.Clamp(e.sel or 1, 1, math.max(1, n))
    -- jamais sur un séparateur
    local l = res.lignes[e.sel]
    if l and l.type == "sep" then
        for i = e.sel, n do local x = res.lignes[i] if not x or x.type ~= "sep" then e.sel = i break end end
    end
    e.haut = e.haut or 1
    e.compteurTxt = res.compteur or (e.sel .. " / " .. n)
    MS.PreparerDesc()
end

function MS.Ouvrir(id, arg)
    local def = MS.Ecrans[id]
    if not def then return end
    M.pile[#M.pile + 1] = { id = id, fn = def, arg = arg, haut = 1, filtre = "" }
    M.confirme = nil
    MS.Rafraichir()
end

function MS.Afficher(etat)
    if etat == M.ouvert then return end
    if etat then
        if not MS.EstStaff(LocalPlayer()) then return end
        M.ouvert = true
        M.pile = {}
        MS.Ouvrir("accueil")
        M.anim = 0
        surface.PlaySound("ui/buttonclickrelease.wav")
        hook.Run("ArkMS_Ouvert")
    else
        M.ouvert = false
        M.confirme = nil
        MS.FermerSaisie()
        surface.PlaySound("ui/buttonclick.wav")
    end
end
function MS.Basculer() MS.Afficher(not M.ouvert) end

function MS.Retour()
    if M.confirme then M.confirme = nil MS.PreparerDesc() return end
    if #M.pile <= 1 then MS.Afficher(false) return end
    M.pile[#M.pile] = nil
    M.confirme = nil
    MS.Rafraichir(true)
    surface.PlaySound("ui/buttonrollover.wav")
end

-- ligne sélectionnée (nil = la ligne de recherche)
local function LigneSel()
    local e = Haut()
    if not e or not e.vue then return nil, e end
    return e.vue.lignes[e.sel], e
end
MS.LigneSel = LigneSel

-- ----------------------------------------------------------------------------
-- Description de la ligne sélectionnée (préparée à chaque déplacement)
-- ----------------------------------------------------------------------------
function MS.PreparerDesc()
    local l, e = LigneSel()
    local desc
    if M.saisie then
        desc = { MS.D(MS.B(M.saisie.titre .. " : "), { M.saisie.texte .. "_", C.blanc }) }
        if M.saisie.aide then desc[2] = MS.D(M.saisie.aide) end
    elseif M.confirme and l and M.confirme == l then
        desc = { MS.D(MS.R(l.confirmeTexte or ("Appuie encore sur Entrée pour confirmer : " .. (l.t or "")))) }
    elseif l and l.verrou then
        desc = { MS.D(MS.R(l.verrou)) }
    elseif l and (l.desc or l.descFn) then
        -- texte simple, une ligne de segments (MS.D) ou plusieurs lignes ; descFn = selon la valeur choisie
        local d = l.descFn and l.descFn(l) or l.desc
        if isstring(d) then desc = { MS.D(d) }
        elseif istable(d[1]) and istable(d[1][1]) then desc = d
        else desc = { d } end
    elseif l and l.type == "recherche" then
        desc = { MS.D(e.vue.rechercheAide or "Entrée pour taper. La liste se filtre à chaque lettre ; ↓ pour descendre dans les résultats.") }
    end
    M.desc = desc and Couper(desc, G.w - G.pad * 2) or nil
end

-- ----------------------------------------------------------------------------
-- Saisie de texte (recherche, motif, message) : petit champ invisible qui
-- prend le clavier le temps de la frappe, et rend la main sur Entrée / Échap.
-- ----------------------------------------------------------------------------
function MS.FermerSaisie(valider)
    local s = M.saisie
    if not s then return end
    M.saisie = nil
    if IsValid(s.panneau) then s.panneau:Remove() end
    if valider and s.ok then s.ok(s.texte) end
    if not valider and s.annule then s.annule() end
    MS.PreparerDesc()
end

function MS.Saisir(titre, depart, ok, opts)
    MS.FermerSaisie()
    opts = opts or {}
    local s = { titre = titre, texte = depart or "", ok = ok, aide = opts.aide, annule = opts.annule, live = opts.live }
    M.saisie = s
    local p = vgui.Create("EditablePanel")
    p:SetSize(1, 1) p:SetPos(-10, -10)
    p:MakePopup()
    p:SetMouseInputEnabled(false)
    p:SetKeyboardInputEnabled(true)
    local champ = vgui.Create("DTextEntry", p)
    champ:SetSize(1, 1)
    champ:SetText(s.texte)
    champ:SetCaretPos(#s.texte)
    champ:RequestFocus()
    champ.OnChange = function(self)
        local t = self:GetValue() or ""
        if #t > (opts.max or 120) then t = string.sub(t, 1, opts.max or 120) self:SetText(t) self:SetCaretPos(#t) end
        s.texte = t
        if s.live then s.live(t) end
        MS.PreparerDesc()
    end
    champ.OnEnter = function() MS.FermerSaisie(true) end
    champ.OnKeyCodeTyped = function(self, code)
        if code == KEY_ESCAPE then
            timer.Simple(0, function() if gui.IsGameUIVisible() then gui.HideGameUI() end end)
            MS.FermerSaisie(false)
            return true
        end
    end
    champ.OnLoseFocus = function() timer.Simple(0, function() if M.saisie == s then MS.FermerSaisie(true) end end) end
    s.panneau = p
    MS.PreparerDesc()
end

-- ----------------------------------------------------------------------------
-- Clavier
-- ----------------------------------------------------------------------------
local function Deplacer(d)
    local e = Haut()
    if not e or not e.vue then return end
    local n = e.total
    if n == 0 then return end
    local i = e.sel
    for _ = 1, n do
        i = i + d
        if i < 1 then i = n elseif i > n then i = 1 end
        local l = e.vue.lignes[i]
        if not l or l.type ~= "sep" then break end
    end
    e.sel = i
    if e.sel < e.haut then e.haut = e.sel end
    if e.sel > e.haut + G.maxLignes - 1 then e.haut = e.sel - G.maxLignes + 1 end
    if not e.vue.compteur then e.compteurTxt = e.sel .. " / " .. n end
    M.confirme = nil
    MS.PreparerDesc()
    surface.PlaySound("ui/buttonrollover.wav")
end

local function Changer(d)
    local l = LigneSel()
    if not l or l.type ~= "choix" or l.verrou or not l.valeurs or #l.valeurs == 0 then return end
    l.idx = ((l.idx or 1) - 1 + d) % #l.valeurs + 1
    if l.onChange then l.onChange(l, l.valeurs[l.idx]) end
    M.confirme = nil
    Preparer(Haut().vue)
    MS.PreparerDesc()
    surface.PlaySound("ui/buttonrollover.wav")
end

local function Valider()
    local l, e = LigneSel()
    if not e then return end
    if not l then return end
    if l.type == "recherche" then
        MS.Saisir("Recherche", e.filtre or "", function(t) e.filtre = t MS.Rafraichir(true) end,
            { live = function(t) e.filtre = t MS.Rafraichir(true) end, max = 32 })
        return
    end
    if l.verrou then surface.PlaySound("buttons/button10.wav") return end
    if l.type == "sep" or (l.type == "info" and not l.onEntree) then return end
    if l.confirmer and M.confirme ~= l then
        M.confirme = l
        MS.PreparerDesc()
        surface.PlaySound("buttons/blip1.wav")
        return
    end
    M.confirme = nil
    surface.PlaySound("ui/buttonclickrelease.wav")
    if l.type == "sous" and l.ouvrir then l.ouvrir(l) return end
    if l.onEntree then l.onEntree(l) return end
    if l.action then
        local v = l.valeurs and l.valeurs[l.idx or 1]
        if l.saisie then
            MS.Saisir(l.saisie, "", function(t) MS.Envoyer(l.action, l.cible, l.idx or 0, t, l.arg) end,
                { aide = l.saisieAide or "Entrée pour envoyer, Échap pour annuler.", max = 200 })
            return
        end
        MS.Envoyer(l.action, l.cible, l.idx or 0, "", l.arg)
        if l.type == "bascule" then l.etat = not l.etat end
    end
    MS.PreparerDesc()
end

local TOUCHES = {
    [KEY_UP] = function() Deplacer(-1) end,
    [KEY_DOWN] = function() Deplacer(1) end,
    [KEY_LEFT] = function() Changer(-1) end,
    [KEY_RIGHT] = function() Changer(1) end,
    [KEY_ENTER] = Valider, [KEY_PAD_ENTER] = Valider,
    [KEY_BACKSPACE] = MS.Retour,
}
local REPETE = { [KEY_UP] = true, [KEY_DOWN] = true, [KEY_LEFT] = true, [KEY_RIGHT] = true }
local etatTouche, prochaineRep = {}, {}

-- appel direct (banc de test, autres addons) : MS.Appuyer(KEY_DOWN)
function MS.Appuyer(code)
    local f = TOUCHES[code]
    if f and M.ouvert and not M.saisie then f() end
end

local chatOuvert = false
hook.Add("StartChat", "ArkMS_Chat", function() chatOuvert = true end)
hook.Add("FinishChat", "ArkMS_Chat", function() chatOuvert = false end)

local function ClavierLibre()
    if M.saisie or chatOuvert or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end
    local f = vgui.GetKeyboardFocus()
    return not IsValid(f)
end

hook.Add("Think", "ArkMS_Clavier", function()
    -- touche d'ouverture (si ark_keybindings ne la gère pas) : cl_ouverture.lua
    if not M.ouvert then return end
    if not ClavierLibre() then
        for k in pairs(TOUCHES) do etatTouche[k] = input.IsKeyDown(k) end
        return
    end
    local t = RealTime()
    for k, f in pairs(TOUCHES) do
        local bas = input.IsKeyDown(k)
        if bas and not etatTouche[k] then
            f()
            prochaineRep[k] = t + 0.35
        elseif bas and REPETE[k] and t >= (prochaineRep[k] or 0) then
            f()
            prochaineRep[k] = t + 0.065
        end
        etatTouche[k] = bas
    end
end)

-- les flèches tournent la vue par défaut (+left/+right/+forward/+back) : bloquées menu ouvert
local BLOQUE = { [KEY_UP] = true, [KEY_DOWN] = true, [KEY_LEFT] = true, [KEY_RIGHT] = true,
                 [KEY_ENTER] = true, [KEY_PAD_ENTER] = true, [KEY_BACKSPACE] = true }
hook.Add("PlayerBindPress", "ArkMS_Bloque", function(_, bind, presse, code)
    if M.ouvert and code and BLOQUE[code] then return true end
end)

-- ----------------------------------------------------------------------------
-- Dessin
-- ----------------------------------------------------------------------------
local fleche = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local function Triangle(x, y, taille, dir, col)
    -- dir = 1 droite, -1 gauche ; pointe en (x, y)
    local h = taille
    fleche[1].x, fleche[1].y = x, y
    fleche[2].x, fleche[2].y = x - dir * h, y + h * (dir == 1 and 0.62 or -0.62)
    fleche[3].x, fleche[3].y = x - dir * h, y - h * (dir == 1 and 0.62 or -0.62)
    surface.SetDrawColor(col)
    draw.NoTexture()
    surface.DrawPoly(fleche)
end
-- flèche « → » / « ← » : le caractère, comme la référence (x = bord extérieur)
local function Fleche(x, y, dir, col)
    draw.SimpleText(dir == 1 and "→" or "←", "ArkMS_Ligne", x, y, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
MS.Fleche = Fleche

local function DessinerBanniere(x, y, w, h)
    RNDX.DrawBlur(x, y, w, h, RNDX.NO_BL + RNDX.NO_BR, S(4), S(4), 0, 0)
    RNDX.Draw(S(4), x, y, w, h, C.voileBan, RNDX.NO_BL + RNDX.NO_BR)
    -- filigrane : le shuriken du logo, presque invisible
    if not MAT_SHURIKEN:IsError() then
        surface.SetMaterial(MAT_SHURIKEN)
        surface.SetDrawColor(255, 255, 255, 9)
        render.SetScissorRect(x, y, x + w, y + h, true)
        surface.DrawTexturedRectRotated(x + w - S(50), y + S(42), S(150), S(150), -14)
        render.SetScissorRect(0, 0, 0, 0, false)
    end
    draw.SimpleText(MS.Config.SousTitre or "Menu du staff", "ArkMS_Sous", x + w / 2, y + S(19), CA(scB, C.blanc, 184), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if not MAT_LOGO:IsError() then
        local lh = S(62)
        local lw = lh * (MAT_LOGO:Width() / math.max(1, MAT_LOGO:Height()))
        surface.SetMaterial(MAT_LOGO)
        surface.SetDrawColor(0, 0, 0, 120)
        surface.DrawTexturedRect(x + (w - lw) / 2, y + S(33), lw, lh)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(x + (w - lw) / 2, y + S(31), lw, lh)
    else
        draw.SimpleText("ARKAIA", "ArkMS_Logo", x + w / 2, y + S(64), C.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- barre de recherche : 1re ligne des écrans qui ont une liste à fouiller (joueurs, reports, journal)
local function DessinerRecherche(l, x, y, w, h, sel)
    local e = Haut()
    local f = e and e.filtre or ""
    local v = e and e.vue or {}
    RNDX.Draw(0, x, y, w, h, sel and C.vert or C.rechFond)
    local saisieEnCours = M.saisie and M.saisie.titre == "Recherche"
    if saisieEnCours then RNDX.DrawOutlined(0, x, y, w, h, C.cadreRech, math.max(1, S(1.5))) end
    surface.SetMaterial(MAT_LOUPE)
    surface.SetDrawColor(255, 255, 255, 230)
    surface.DrawTexturedRect(x + G.pad, y + h / 2 - S(8), S(16), S(16))
    local txt = (f ~= "" and f) or l.t
    if saisieEnCours and math.floor(RealTime() * 2) % 2 == 0 then
        if M.filtreCurseurDe ~= f then M.filtreCurseurDe = f M.filtreCurseur = f .. "_" end
        txt = M.filtreCurseur
    end
    draw.SimpleText(txt, "ArkMS_Desc", x + G.pad + S(26), y + h / 2,
        (f ~= "" or saisieEnCours) and C.blanc or (sel and CA(scA, C.blanc, 220) or C.gris), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if v.rechercheNb then
        draw.SimpleText(v.rechercheNb, "ArkMS_Desc", x + w - G.pad, y + h / 2, sel and C.blanc or C.grisClair, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

local function DessinerLigne(l, x, y, w, h, sel)
    if l.type == "recherche" then return DessinerRecherche(l, x, y, w, h, sel) end
    if l.type == "sep" then
        RNDX.Draw(0, x, y, w, h, C.sepFond)
        draw.SimpleText(l.tVu or "", "ArkMS_Sep", x + G.pad, y + h / 2, C.grisFonce, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return
    end
    local confirme = (M.confirme == l)
    if sel then
        RNDX.Draw(0, x, y, w, h, confirme and C.rougePas or (l.verrou and C.verrouSel or C.vert))
    else
        RNDX.Draw(0, x, y, w, h, C.ligne)
        RNDX.Draw(0, x, y, w, 1, C.ligneSep)
    end
    local cy = y + h / 2
    local tx = x + G.pad
    local estompe = l.verrou and 110 or 255
    if l.mat then
        surface.SetMaterial(l.mat)
        surface.SetDrawColor(255, 255, 255, estompe)
        surface.DrawTexturedRect(tx, cy - G.ic / 2, G.ic, G.ic)
        tx = tx + G.ic + G.gapIc
    end
    local colT = l.couleur or (l.staff and C.staff) or (l.danger and not sel and C.rouge) or C.texte
    if l.prefixe then
        draw.SimpleText(l.prefixe, "ArkMS_Ligne", tx, cy, sel and CA(scA, C.blanc, 210) or C.grisClair, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        tx = tx + l.prefixeW
    end
    draw.SimpleText(l.tVu or "", "ArkMS_Ligne", tx, cy, CA(scB, colT, estompe), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if l.suffixeVu then
        draw.SimpleText(l.suffixeVu, "ArkMS_Ligne", tx + l.tW, cy, sel and CA(scA, C.blanc, 200) or C.gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- côté droit
    local rx = x + w - G.pad
    if l.type == "sous" then
        Fleche(rx, cy, 1, CA(scA, C.texte, l.verrou and 110 or 230))
        rx = rx - S(24)
    elseif l.type == "bascule" then
        local b = S(16)
        local bx, by = rx - b, cy - b / 2
        if l.etat then
            RNDX.Draw(S(3), bx, by, b, b, C.blanc)
            surface.SetMaterial(MAT_COCHE)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(bx, by, b, b)
        else
            RNDX.DrawOutlined(S(3), bx, by, b, b, CA(scA, C.blanc, 190), math.max(1, S(1.5)))
        end
        rx = bx - S(10)
    elseif l.type == "choix" then
        local colF = sel and C.blanc or CA(scA, C.texte, 115)
        Fleche(rx, cy, 1, colF)
        local vx = rx - S(24)
        draw.SimpleText(l.valTexte or "", "ArkMS_Ligne", vx, cy, sel and C.blanc or (l.valCouleur or C.texte), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        surface.SetFont("ArkMS_Ligne")
        local vw = surface.GetTextSize(l.valTexte or "")
        Fleche(vx - vw - S(8), cy, -1, colF)
        rx = vx - vw - S(36)
    end
    if l.droite then
        draw.SimpleText(l.droite, "ArkMS_Ligne", rx, cy, sel and C.blanc or (l.droiteCouleur or C.grisClair), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        surface.SetFont("ArkMS_Ligne")
        rx = rx - surface.GetTextSize(l.droite) - S(8)
    end
    if l.verrou then
        surface.SetMaterial(MAT_CADENAS)
        surface.SetDrawColor(255, 255, 255, 200)
        surface.DrawTexturedRect(rx - S(14), cy - S(7), S(14), S(14))
        rx = rx - S(22)
    end
    if l.badge then
        local txt = tostring(l.badge)
        surface.SetFont("ArkMS_Pastille")
        local bw = math.max(S(20), surface.GetTextSize(txt) + S(12))
        local bh = S(18)
        RNDX.Draw(bh / 2, rx - bw, cy - bh / 2, bw, bh, C.rougePas)
        draw.SimpleText(txt, "ArkMS_Pastille", rx - bw / 2, cy, C.blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

local function Dessiner()
    if not M.ouvert then return end
    local e = Haut()
    if not e or not e.vue then return end
    local v = e.vue
    M.anim = math.min(1, (M.anim or 0) + FrameTime() * 7)
    local x, y, w = G.x, G.y, G.w
    y = y - math.floor((1 - M.anim) * S(10))

    DessinerBanniere(x, y, w, G.hBan)
    y = y + G.hBan

    -- barre de titre
    RNDX.Draw(0, x, y, w, G.hBarre, C.barre)
    draw.SimpleText(v.titreMaj or "", "ArkMS_Barre", x + G.pad, y + G.hBarre / 2, C.blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local compteur = e.compteurTxt or ""
    local cx = x + w - G.pad
    draw.SimpleTextOutlined(compteur, v.compteur and "ArkMS_Compte" or "ArkMS_Barre", cx, y + G.hBarre / 2, C.blanc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 2, C.noir)
    if v.compteurIc then
        surface.SetFont(v.compteur and "ArkMS_Compte" or "ArkMS_Barre")
        local cw = surface.GetTextSize(compteur)
        surface.SetMaterial(Icone(v.compteurIc))
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(cx - cw - S(22), y + G.hBarre / 2 - S(8), S(16), S(16))
    end
    y = y + G.hBarre

    -- lignes
    local lignes = v.lignes
    local n = #lignes
    local fin = math.min(n, e.haut + G.maxLignes - 1)
    local y0 = y
    for i = e.haut, fin do
        local l = lignes[i]
        local h = l.type == "sep" and G.hSep or G.hLigne
        DessinerLigne(l, x, y, w, h, i == e.sel)
        y = y + h
    end
    if n == 0 then
        RNDX.Draw(0, x, y, w, G.hLigne, C.ligne)
        draw.SimpleText(v.vide or "Rien ici pour l'instant.", "ArkMS_Ligne", x + G.pad, y + G.hLigne / 2, C.gris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        y = y + G.hLigne
    end
    -- barre de défilement
    if n > G.maxLignes then
        local hTot = y - y0
        local hb = math.max(S(20), hTot * G.maxLignes / n)
        local yb = y0 + (hTot - hb) * ((e.haut - 1) / math.max(1, n - G.maxLignes))
        RNDX.Draw(S(2), x + w - S(5), yb + S(2), S(3), hb - S(4), CA(scA, C.blanc, 90))
    end

    -- description
    if M.desc and #M.desc > 0 then
        y = y + G.ecart
        local lh = S(21)
        local hD = S(19) + #M.desc * lh
        RNDX.Draw(0, x, y, w, hD, C.descFond)
        local ty = y + S(10) + lh / 2
        for _, lig in ipairs(M.desc) do
            for _, sg in ipairs(lig) do
                draw.SimpleText(sg[1], sg[3], x + G.pad + sg[4], ty, sg[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            ty = ty + lh
        end
        y = y + hD
    end

end
hook.Add("HUDPaint", "ArkMS_Dessin", Dessiner)

