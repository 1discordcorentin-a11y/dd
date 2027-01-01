-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/cl_ui.lua
--[[-------------------------------------------------------------------------
    lp_telephone : moteur d'interface (CLIENT) — v1.1
    Tout est dessiné en « unités maquette » (écran 390 × 844) mises à l'échelle
    de la hauteur d'écran : UI.U(v).

    Effets :
      - verre dépoli (flou de ce qui est derrière, coins arrondis) : UI.Verre
      - ouverture d'une appli depuis son icône (zoom), retour à l'accueil (réduction)
      - poussée / retour entre écrans, fondu
      - îlot dynamique pour les notifications (se déploie puis se replie)
      - barre d'accueil cliquable (comme un iPhone), vibration visible du téléphone
      - ondes au clic, apparitions en ressort, mise à l'échelle par matrice

    Souris libre tant que le téléphone est sorti ; le clavier n'est pris que
    pendant la saisie (on peut marcher le téléphone en main).
---------------------------------------------------------------------------]]
local cfg = LPTel.Config
local OP = LPTel.OP
local UI = LPTel.UI or {}
LPTel.UI = UI
UI.Ecrans = UI.Ecrans or {}

local floor, min, max, sin, cos, abs, pi = math.floor, math.min, math.max, math.sin, math.cos, math.abs, math.pi
local K = 1
local function U(v) return floor(v * K + 0.5) end
UI.U = U
function UI.Facteur() return K end

---------------------------------------------------------------- courbes
local function borne(t) return t < 0 and 0 or (t > 1 and 1 or t) end
function UI.Sortie(t) t = borne(t) return 1 - (1 - t) ^ 3 end
function UI.Ressort(t) -- dépasse légèrement puis revient (easeOutBack)
    t = borne(t)
    local c1 = 1.45
    local c3 = c1 + 1
    return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end
function UI.Doux(t) t = borne(t) return t * t * (3 - 2 * t) end
function UI.Lerp(t, a, b) return a + (b - a) * t end
local Sortie, Ressort = UI.Sortie, UI.Ressort

---------------------------------------------------------------- couleurs
-- 1.7.0 : palette Liberty Paris. Les anciennes clés sont gardées (tous les écrans les utilisent).
UI.C = {
    Ecran = { 11, 20, 40 }, Fond2 = { 11, 20, 40 }, Carte = { 19, 30, 54 }, CarteClaire = { 27, 41, 66 },
    Survol = { 27, 41, 66 }, Ligne = { 34, 48, 77 }, Champ = { 19, 30, 54 },
    Texte = { 243, 239, 227 }, Gris = { 155, 164, 185 }, Doux = { 155, 164, 185 },
    Bleu = { 10, 132, 255 }, BleuF = { 0, 100, 225 }, BleuC = { 64, 156, 255 },
    Vert = { 48, 209, 88 }, Rouge = { 255, 69, 58 }, Ambre = { 255, 159, 10 }, Violet = { 191, 90, 242 },
    Jaune = { 255, 214, 10 }, Indigo = { 94, 92, 230 }, Rose = { 255, 55, 95 }, Sarcelle = { 64, 200, 224 },
    Cyan = { 100, 210, 255 }, Menthe = { 99, 230, 226 }, GrisSys = { 142, 142, 147 }, Marron = { 172, 142, 104 },
    Corps = { 6, 6, 8 }, Noir = { 0, 0, 0 }, Blanc = { 255, 255, 255 },
    BulleAutre = { 34, 48, 77 },
}
local C = UI.C
C.Or = { 198, 163, 94 }
function UI.Melange(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end
local Melange = UI.Melange

---------------------------------------------------------------- polices
local POLICES = { [300] = "LP Manrope Light", [400] = "LP Manrope", [500] = "LP Manrope Medium",
    [600] = "LP Manrope SemiBold", [700] = "LP Manrope Bold", [800] = "LP Manrope ExtraBold" }
UI.F = {}
local DEFS = {
    Statut = { 700, 16 }, Petit = { 500, 13 }, PetitG = { 700, 13 }, Micro = { 700, 12 },
    Texte = { 500, 16 }, TexteG = { 600, 16 }, Nom = { 700, 16 }, Lien = { 600, 16 },
    Titre = { 800, 33 }, TitreBar = { 700, 17 }, Moyen = { 700, 19 }, Grand = { 300, 34 }, Enorme = { 300, 46 },
    Heure = { 300, 96 }, Date = { 600, 20 }, Bouton = { 700, 16 }, Chiffre = { 400, 32 }, Lettres = { 700, 9 },
    Initiales = { 700, 17 }, InitialesP = { 700, 13 }, InitialesG = { 300, 40 }, Ile = { 700, 14 }, IleFin = { 500, 13 },
    Icone = { 600, 12 }, Badge = { 700, 12 }, Section = { 600, 13 }, Widget = { 700, 13 }, Montant = { 700, 26 },
}
local icones = {}
local function polices()
    K = max(0.5, (ScrH() * 0.68) / 868)
    for nom, d in pairs(DEFS) do
        surface.CreateFont("LPTel." .. nom, { font = POLICES[d[1]] or "Roboto", size = U(d[2]), weight = d[1], extended = true, antialias = true })
        UI.F[nom] = "LPTel." .. nom
    end
    icones = {}
end
polices()
hook.Add("OnScreenSizeChanged", "LPTel.UI", function() polices() if UI.Ouvert() then UI.Fermer(true) end end)

---------------------------------------------------------------- icônes (police LP Icones = Lucide)
local GLYPHES = {
    phone = 57651, settings = 57684, message = 57622, contact = 57500, users = 57764, userplus = 57762, user = 57759,
    send = 57682, search = 57681, plus = 57661, x = 57778, check = 57452, lock = 57611, unlock = 57612,
    left = 57454, right = 57455, back = 57416, bell = 57433, belloff = 57434, vibrate = 57891, mute = 57772,
    volume = 57771, image = 57590, palette = 57821, smartphone = 57699, trash = 57742, pencil = 57849, delete = 57518,
    hash = 57583, moon = 57630, key = 58531, swap = 57930, down = 58453, msgplus = 58727, bank = 57914,
    siren = 58095, megaphone = 57909, map = 57617, nav = 57635, shield = 57854, card = 58903, refresh = 57670,
    up = 58017, camera = 57444, wallet = 57860,
    appel = 57652, entrant = 57654, sortant = 57657, manque = 57655, micoff = 57625, mic = 57624,
    clavier = 57577, info = 57593, horloge = 57479, etoile = 57718,
}
local glyphe = {}
for k, v in pairs(GLYPHES) do glyphe[k] = utf8.char(v) end
local function policeIcone(taille)
    local t = max(6, U(taille))
    if not icones[t] then
        surface.CreateFont("LPTel.Ico" .. t, { font = "LP Icones", size = t, weight = 400, extended = true, antialias = true })
        icones[t] = "LPTel.Ico" .. t
    end
    return icones[t]
end
function UI.Ico(nom, cx, cy, taille, c, a)
    local g = glyphe[nom]
    if not g then return end
    surface.SetFont(policeIcone(taille))
    local w, h = surface.GetTextSize(g)
    surface.SetTextColor(c[1], c[2], c[3], a or 255)
    surface.SetTextPos(floor(cx - w / 2 + 0.5), floor(cy - h / 2 + 0.5))
    surface.DrawText(g)
end

-- icône tournée de « deg » degrés autour de son centre (ex. combiné « raccrocher » à 135°) ; pnl = panneau en cours de dessin
function UI.IcoTourne(pnl, nom, cx, cy, taille, c, a, deg)
    local x, y = pnl:LocalToScreen(cx, cy)
    local m = Matrix()
    m:Translate(Vector(x, y, 0))
    m:Rotate(Angle(0, deg or 0, 0))
    m:Translate(Vector(-x, -y, 0))
    cam.PushModelMatrix(m, true)
    UI.Ico(nom, cx, cy, taille, c, a)
    cam.PopModelMatrix()
end

---------------------------------------------------------------- dessin de base
local H = LPHud
function UI.Boite(x, y, w, h, r, c, a) H.Boite(x, y, w, h, r, c, a) end
function UI.Texte(t, f, x, y, c, a, al) return H.Texte(t, f, x, y, c, a, al) end
function UI.TexteV(t, f, x, cy, c, a, al) return H.Texte(t, f, x, cy - H.Hauteur(f) / 2, c, a, al) end
function UI.Couper(t, f, w) return H.Couper(t, f, w) end
function UI.Lignes(t, f, w, n) return H.Lignes(t, f, w, n) end
function UI.Haut(f) return H.Hauteur(f) end
function UI.Larg(t, f) return H.Largeur(t, f) end

-- ombre douce sous une forme arrondie
function UI.Ombre(x, y, w, h, r, force, decalage)
    force, decalage = force or 1, decalage or 0
    for i = 6, 1, -1 do
        local e = i * U(3)
        UI.Boite(x - e, y - e + decalage * i / 6, w + e * 2, h + e * 2, r + e, C.Noir, 10 * force)
    end
end

-- dégradé vertical (du haut c1 vers le bas c2), rectangle
local GRAD_BAS = Material("gui/gradient_down")
local GRAD_HAUT = Material("gui/gradient_up")
function UI.Degrade(x, y, w, h, c1, c2, a)
    a = a or 255
    surface.SetDrawColor(c2[1], c2[2], c2[3], a)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(GRAD_BAS)
    surface.SetDrawColor(c1[1], c1[2], c1[3], a)
    surface.DrawTexturedRect(x, y, w, h)
end
function UI.Voile(x, y, w, h, c, a, versLeHaut) -- couleur qui s'efface (pour les reflets et fondus)
    surface.SetMaterial(versLeHaut and GRAD_HAUT or GRAD_BAS)
    surface.SetDrawColor(c[1], c[2], c[3], a)
    surface.DrawTexturedRect(x, y, w, h)
end

-- rectangle arrondi aux coins choisis (haut-gauche, haut-droit, bas-gauche, bas-droit)
local colEx = Color(0, 0, 0)
function UI.BoiteEx(x, y, w, h, r, c, a, hg, hd, bg, bd)
    if w <= 0 or h <= 0 then return end
    colEx.r, colEx.g, colEx.b, colEx.a = c[1], c[2], c[3], a or 255
    draw.RoundedBoxEx(min(floor(r + 0.5), floor(w / 2), floor(h / 2)), floor(x + 0.5), floor(y + 0.5), floor(w + 0.5), floor(h + 0.5), colEx, hg, hd, bg, bd)
end

-- 1.7.0 : dégradé vertical (c1 en haut → c2 en bas) dans un rectangle arrondi (icônes, cartes)
function UI.DegradeArrondi(x, y, w, h, r, c1, c2, a)
    a = a or 255
    x, y, w, h = floor(x + 0.5), floor(y + 0.5), floor(w + 0.5), floor(h + 0.5)
    r = min(floor(r + 0.5), floor(w / 2), floor(h / 2))
    UI.Boite(x, y, w, h, r, c2, a)
    if h <= r * 2 + 1 then return end
    -- bande du haut (coins arrondis), presque opaque
    UI.BoiteEx(x, y, w, r, r, c1, a * (1 - r / h), true, true, false, false)
    surface.SetMaterial(GRAD_BAS)
    surface.SetDrawColor(c1[1], c1[2], c1[3], a)
    -- milieu, pleine largeur
    surface.DrawTexturedRectUV(x, y + r, w, h - r * 2, 0, r / h, 1, (h - r) / h)
    -- bas, sans les coins (ils gardent la couleur du bas)
    surface.DrawTexturedRectUV(x + r, y + h - r, w - r * 2, r, 0, (h - r) / h, 1, 1)
end

-- carré arrondi « brillant » (icônes d'applis, pastilles) : style iOS, dégradé clair → couleur, reflet fin en haut
function UI.Brillant(x, y, w, h, r, c, a)
    a = a or 255
    UI.DegradeArrondi(x, y, w, h, r, Melange(c, C.Blanc, 0.26), Melange(c, C.Noir, 0.06), a)
    UI.Boite(x + r * 0.8, y + 1, w - r * 1.6, 1, 0, C.Blanc, a * 0.22)
end

-- symbole « gras » (trait épaissi d'un pixel) : icônes d'applis, plus proches des symboles iOS
function UI.IcoGras(nom, cx, cy, taille, c, a)
    UI.Ico(nom, cx - 0.5, cy, taille, c, a)
    UI.Ico(nom, cx + 0.5, cy, taille, c, a)
    if taille >= 22 then
        UI.Ico(nom, cx - 0.5, cy + 1, taille, c, a)
        UI.Ico(nom, cx + 0.5, cy + 1, taille, c, a)
    end
end

-- icône d'appli (accueil, dock, notifications) : d = côté, app = { icone, fond }
function UI.IconeApp(x, y, d, app, a, sansOmbre)
    a = a or 255
    local r = d * 0.235
    if not sansOmbre then UI.Boite(x, y + U(2), d, d, r, C.Noir, a * 0.16) end
    UI.Brillant(x, y, d, d, r, app.fond, a)
    UI.IcoGras(app.icone, x + d / 2, y + d / 2, d / K * 0.5, C.Blanc, a)
end

---------------------------------------------------------------- formes arrondies (stencil)
local poly = {}
local function polyArrondi(x, y, w, h, r)
    r = min(r, w / 2, h / 2)
    local n, seg = 0, max(3, min(12, math.ceil(r / 2)))
    local coins = { { x + w - r, y + r, -pi / 2 }, { x + w - r, y + h - r, 0 }, { x + r, y + h - r, pi / 2 }, { x + r, y + r, pi } }
    for c = 1, 4 do
        local cx, cy, a0 = coins[c][1], coins[c][2], coins[c][3]
        for i = 0, seg do
            local a = a0 + (pi / 2) * (i / seg)
            n = n + 1
            local v = poly[n] or {}
            v.x, v.y = cx + cos(a) * r, cy + sin(a) * r
            poly[n] = v
        end
    end
    for i = n + 1, #poly do poly[i] = nil end
    return poly
end
UI.PolyArrondi = polyArrondi

-- Verre dépoli : flou de ce qui est déjà dessiné derrière (fond d'écran), dans une forme arrondie.
-- pnl = panneau en cours de dessin (pour la position à l'écran). Imbriqué dans le masque de l'écran (stencil 1).
local FLOU = Material("pp/blurscreen")
local copieImage = -1
UI.Flou = true
function UI.Verre(pnl, x, y, w, h, r, teinte, a, intensite)
    a = a or 200
    if UI.Flou and not UI.SansFlou and not UI.transition and (UI.niveauEchelle or 0) == 0 and IsValid(pnl) and not pnl.entrainement then
        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_INCR)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        render.OverrideColorWriteEnable(true, false)
        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawPoly(polyArrondi(x, y, w, h, r))
        render.OverrideColorWriteEnable(false, false)
        render.SetStencilReferenceValue(2)
        render.SetStencilPassOperation(STENCIL_KEEP)
        local sx, sy = pnl:LocalToScreen(0, 0)
        surface.SetMaterial(FLOU)
        surface.SetDrawColor(255, 255, 255, 255)
        if copieImage ~= FrameNumber() then render.UpdateScreenEffectTexture() copieImage = FrameNumber() end
        for i = 1, 3 do
            FLOU:SetFloat("$blur", (intensite or 6) * i / 3)
            FLOU:Recompute()
            surface.DrawTexturedRect(-sx, -sy, ScrW(), ScrH())
        end
        -- retour au masque de l'écran
        render.SetStencilPassOperation(STENCIL_DECR)
        render.OverrideColorWriteEnable(true, false)
        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawPoly(polyArrondi(x, y, w, h, r))
        render.OverrideColorWriteEnable(false, false)
        render.SetStencilReferenceValue(1)
        render.SetStencilPassOperation(STENCIL_KEEP)
    end
    UI.Boite(x, y, w, h, r, teinte or C.Carte, a)
    UI.Boite(x + r * 0.6, y, w - r * 1.2, 1, 0, C.Blanc, 22)
end

-- dessin mis à l'échelle autour de (cx, cy) (coordonnées du panneau)
function UI.Echelle(pnl, cx, cy, s, fn)
    if abs(s - 1) < 0.001 then return fn() end
    local x, y = pnl:LocalToScreen(cx, cy)
    local m = Matrix()
    m:Translate(Vector(x, y, 0))
    m:Scale(Vector(s, s, 1))
    m:Translate(Vector(-x, -y, 0))
    cam.PushModelMatrix(m, true)
    UI.niveauEchelle = (UI.niveauEchelle or 0) + 1
    local ok, err = pcall(fn)
    UI.niveauEchelle = UI.niveauEchelle - 1
    cam.PopModelMatrix()
    if not ok then ErrorNoHalt(err .. "\n") end
end

---------------------------------------------------------------- avatars, dates, fonds d'écran
local PALETTE = { { 10, 132, 255 }, { 255, 149, 0 }, { 48, 190, 90 }, { 175, 82, 222 }, { 255, 55, 95 }, { 50, 173, 230 }, { 142, 142, 147 }, { 94, 92, 230 } }
function UI.Initiales(nom)
    nom = tostring(nom or "")
    if nom == "" or string.match(nom, "^[%d%s%+]+$") then return "" end
    local mots = {}
    for m in string.gmatch(nom, "%S+") do mots[#mots + 1] = m end
    local function premiere(s) return string.upper(string.match(s, "^[%z\1-\127\194-\244][\128-\191]*") or "") end
    return premiere(mots[1]) .. (mots[2] and premiere(mots[2]) or "")
end
function UI.CouleurDe(cle)
    local h = tonumber(util.CRC(tostring(cle or ""))) or 0
    return PALETTE[(h % #PALETTE) + 1]
end
function UI.Avatar(cx, cy, d, nom, numero, a)
    local c = UI.CouleurDe(numero or nom)
    -- disque plein (teinte iOS légèrement assombrie)
    UI.Boite(cx - d / 2, cy - d / 2, d, d, d / 2, Melange(c, C.Noir, 0.08), a)
    local ini = UI.Initiales(nom)
    if ini == "" then
        UI.Ico("user", cx, cy, d * 0.5 / K, C.Texte, a)
    else
        local f = d >= U(70) and UI.F.InitialesG or (d >= U(42) and UI.F.Initiales or UI.F.InitialesP)
        UI.TexteV(ini, f, cx, cy, C.Texte, a, 1)
    end
end

local matsFonds = {}
function UI.MatFond(i)
    i = (i or 0) + 1
    if matsFonds[i] == nil then
        local m = Material("libertyparis/telephone/fond_" .. (i - 1) .. ".png", "smooth mips")
        matsFonds[i] = (m and not m:IsError()) and m or false
    end
    return matsFonds[i]
end
-- 1.7.0 : fonds d'écran dessinés (dégradés profonds façon iOS) : base verticale + halos de couleur doux.
-- Mêmes teintes que les anciens fonds (Toits de Paris = bleu, Nuit, Aube = violet / corail, Seine = sarcelle).
-- halo = { x, y (0 à 1), rayon (× largeur), couleur, opacité }
local FONDS = {
    [0] = { haut = { 6, 14, 38 }, bas = { 12, 36, 84 }, halos = {
        { 0.88, 0.10, 0.85, { 38, 108, 255 }, 170 }, { 0.05, 0.92, 0.85, { 18, 168, 205 }, 140 }, { 0.45, 0.55, 0.55, { 86, 64, 210 }, 80 } } },
    [1] = { haut = { 3, 4, 9 }, bas = { 9, 10, 22 }, halos = {
        { 0.82, 0.04, 0.85, { 64, 52, 178 }, 150 }, { 0.12, 0.98, 0.75, { 128, 34, 112 }, 100 } } },
    [2] = { haut = { 26, 17, 56 }, bas = { 84, 32, 78 }, halos = {
        { 0.12, 1.02, 0.95, { 255, 138, 92 }, 190 }, { 0.30, 0.80, 0.62, { 217, 80, 111 }, 150 }, { 0.96, 0.06, 0.85, { 91, 63, 209 }, 170 } } },
    [3] = { haut = { 3, 26, 30 }, bas = { 8, 48, 58 }, halos = {
        { 0.90, 0.12, 0.85, { 26, 172, 158 }, 160 }, { 0.08, 0.92, 0.85, { 36, 116, 200 }, 130 }, { 0.50, 0.58, 0.50, { 64, 190, 118 }, 70 } } },
}
-- halo doux : disques concentriques très transparents (le dessin direct en fait peu ; la version mise en cache, beaucoup)
local function halo(cx, cy, R, c, a, couches)
    local s = 1 - (1 - math.Clamp(a / 255, 0, 0.98)) ^ (1 / couches)
    for k = 0, couches - 1 do
        local r = R * (1 - k / couches)
        UI.Boite(cx - r, cy - r, r * 2, r * 2, r, c, 255 * s)
    end
end
local function dessinerFond(i, x, y, w, h, a, couches)
    local f = FONDS[i or 0] or FONDS[0]
    UI.Degrade(x, y, w, h, f.haut, f.bas, a)
    for _, l in ipairs(f.halos) do halo(x + w * l[1], y + h * l[2], w * l[3], l[4], (a or 255) / 255 * l[5], couches) end
end

-- Mise en cache : chaque fond est dessiné UNE fois dans une texture (512 × 1024, 90 couches par halo : pas de
-- marches visibles), puis affiché en une seule image. Préparé hors de l'interface (hook PostRender, contexte 2D
-- propre). En cas d'échec, dessin direct (moins de couches).
local cacheFonds, aPreparer = {}, {}
local function texture(i)
    local m = cacheFonds[i]
    if m then return m ~= false and m or nil end
    aPreparer[i] = true
    return nil
end
hook.Add("PostRender", "LPTel.Fonds", function()
    if next(aPreparer) == nil then return end
    for i in pairs(aPreparer) do
        aPreparer[i] = nil
        local ok, err = pcall(function()
            local rt = GetRenderTargetEx("lptel_fond_v17_" .. i, 512, 1024, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 2, 0, IMAGE_FORMAT_RGB888)
            render.PushRenderTarget(rt)
            render.Clear(0, 0, 0, 255, true, true)
            cam.Start2D()
            dessinerFond(i, 0, 0, 512, 1024, 255, 90)
            cam.End2D()
            render.PopRenderTarget()
            cacheFonds[i] = CreateMaterial("lptel_fondmat_v17_" .. i, "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
        end)
        if not ok then
            cacheFonds[i] = false
            ErrorNoHalt("[LP:telephone] fond d'écran non mis en cache : " .. tostring(err) .. "\n")
        end
    end
end)

-- fond « i » dans le rectangle (x, y, w, h)
function UI.FondDessin(i, x, y, w, h, a)
    i = i or 0
    local m = texture(i)
    if m then
        surface.SetDrawColor(255, 255, 255, a or 255)
        surface.SetMaterial(m)
        surface.DrawTexturedRect(x, y, w, h)
        return
    end
    dessinerFond(i, x, y, w, h, a, 24)
end
-- miniature (réglages) : dessin coupé au rectangle du panneau
function UI.FondMiniature(pnl, i, x, y, w, h)
    local sx, sy = pnl:LocalToScreen(x, y)
    render.SetScissorRect(sx, sy, sx + w, sy + h, true)
    UI.FondDessin(i, x, y, w, h)
    render.SetScissorRect(0, 0, 0, 0, false)
end

-- fond d'écran avec léger parallaxe (souris) et zoom
function UI.Fond(pnl, w, h, i, zoom, parallaxe)
    i = i or 0
    zoom = zoom or 1
    local dx, dy = 0, 0
    if parallaxe and IsValid(pnl) then
        local mx, my = pnl:CursorPos()
        dx = math.Clamp((mx / w - 0.5), -1, 1) * U(8)
        dy = math.Clamp((my / h - 0.5), -1, 1) * U(8)
    end
    local ww, hh = w * 1.06 * zoom, h * 1.06 * zoom
    local x, y = (w - ww) / 2 - dx, (h - hh) / 2 - dy
    UI.FondDessin(i, x, y, ww, hh)
end

local JOURS = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }
local JOURS_C = { "dim.", "lun.", "mar.", "mer.", "jeu.", "ven.", "sam." }
local MOIS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }
function UI.DateLongue(t)
    local d = os.date("*t", t or os.time())
    return JOURS[d.wday] .. " " .. d.day .. " " .. MOIS[d.month]
end
function UI.Quand(t)
    if not t or t <= 0 then return "" end
    local n = os.date("*t")
    local d = os.date("*t", t)
    local debut = os.time({ year = n.year, month = n.month, day = n.day, hour = 0 })
    if t >= debut then return os.date("%H:%M", t) end
    if t >= debut - 86400 then return "Hier" end
    if t >= debut - 6 * 86400 then return JOURS_C[d.wday] end
    return string.format("%02d/%02d", d.day, d.month)
end
function UI.Argent(n) return LPCore.Argent(n) end

---------------------------------------------------------------- sons (pour soi)
local cvSons = CreateClientConVar("lp_tel_sons", "1", true, false, "Sons de l'interface du téléphone (1/0)")
function UI.Son(nom)
    if nom == "Toucher" and not cvSons:GetBool() then return end
    LPTel.Son(nom)
end
function UI.SonsActifs() return cvSons:GetBool() end
function UI.ActiverSons(v) RunConsoleCommand("lp_tel_sons", v and "1" or "0") end

---------------------------------------------------------------- racine et cadre du téléphone
local racine, ecran, barre, zoneIle
local courant
local pile = {}
local fermeture
local saisie = false
UI.rectApp = nil

function UI.Ouvert() return IsValid(racine) and not fermeture end
function UI.EstRacine(p)
    while IsValid(p) do
        if p == racine then return true end
        p = p:GetParent()
    end
    return false
end
function UI.Ecran() return ecran end
function UI.Courant() return courant end
function UI.Saisie() return saisie end
function UI.Clavier(oui)
    if not IsValid(racine) then return end
    saisie = oui and true or false
    racine:SetKeyboardInputEnabled(saisie)
end
function UI.Vibrer(duree) if IsValid(racine) then racine.vib = RealTime() + (duree or 0.45) end end

local function premierEcran(sansAppel)
    if not sansAppel and LPTel.Appel then return "appel" end
    local tel = LPTel.Actuel()
    if tel and tel.verrouille then return "verrouillage" end
    return "accueil"
end
UI.PremierEcran = premierEcran

local MARGE, LARGEUR = 26, 414
local function centreTelephoneX()
    return ScrW() - (H and H.S(10) or 10) - U(MARGE) - U(LARGEUR) / 2
end
function UI.DessinerCoque(m, cw, ch)
    local t = LPTel.Actuel()
    local coque = (t and cfg.Coques[(t.skin or 0) + 1] or cfg.Coques[1]).couleur
    local bx, by = m, m
    UI.Ombre(bx + U(4), by + U(10), cw - U(8), ch - U(10), U(64), 1.4, U(14))
    -- boutons latéraux
    local cb = Melange(coque, C.Noir, 0.15)
    UI.Boite(bx - U(3), by + U(150), U(6), U(36), U(2), cb)
    UI.Boite(bx - U(3), by + U(200), U(6), U(60), U(2), cb)
    UI.Boite(bx - U(3), by + U(270), U(6), U(60), U(2), cb)
    UI.Boite(bx + cw - U(3), by + U(220), U(6), U(96), U(2), cb)
    -- cadre métallique : couleur de coque, reflet en haut, ombre en bas
    UI.Boite(bx, by, cw, ch, U(66), Melange(coque, C.Noir, 0.25))
    UI.Boite(bx + U(1), by + U(1), cw - U(2), ch - U(2), U(65), coque)
    UI.Boite(bx + U(2), by + U(2), cw - U(4), ch * 0.5, U(64), Melange(coque, C.Blanc, 0.25), 70)
    UI.Boite(bx + U(4), by + U(4), cw - U(8), ch - U(8), U(62), C.Corps)
end

function UI.DessinerStatut(w, d)
    -- barre d'état
    if not (d and d.SansStatut) then
        local c = (d and d.StatutSombre) and { 20, 22, 28 } or C.Texte
        UI.TexteV(os.date("%H:%M"), UI.F.Statut, U(56), U(29), c, 255, 1)
        local xr = w - U(30)
        -- batterie (iOS : contour fin, niveau plein, petit téton)
        UI.Boite(xr - U(26), U(22), U(26), U(13), U(4), c, 80)
        UI.Boite(xr - U(24), U(24), U(19), U(9), U(2), c)
        UI.Boite(xr + U(1), U(26), U(2), U(5), U(1), c, 95)
        -- 5G et réseau
        UI.TexteV("5G", UI.F.PetitG, xr - U(32), U(29), c, 255, 2)
        for i = 1, 4 do
            local hb = U(3 + i * 2)
            UI.Boite(xr - U(76) + (i - 1) * U(5), U(35) - hb, U(3), hb, U(1), c, i <= 3 and 255 or 90)
        end
    end
end

local notifications = {}

function UI.Ouvrir()
    if IsValid(racine) then return end
    local tel = LPTel.Actuel()
    if not tel then return LPTel.Info("Tu n'as pas de téléphone sur toi.") end
    if not LPTel.PeutUtiliser(LocalPlayer()) then return end
    fermeture = nil
    notifications = {}
    polices()
    local cw, ch = U(LARGEUR), U(868)
    local m = U(MARGE)
    racine = vgui.Create("EditablePanel")
    racine:SetSize(cw + m * 2, ch + m * 2)
    local x = centreTelephoneX() - racine:GetWide() / 2
    local yFin = ScrH() - racine:GetTall() + m * 0.4
    racine:SetPos(x, ScrH())
    racine:MakePopup()
    racine:SetKeyboardInputEnabled(false)
    saisie = false
    racine.t0 = RealTime()
    racine.Think = function(self)
        local t, y = RealTime()
        if fermeture then
            local e = Sortie((t - fermeture) / 0.26)
            y = yFin + (ScrH() - yFin + m) * e
            self:SetAlpha(255 * (1 - e * 0.6))
            if e >= 1 then self:Remove() return end
        else
            y = yFin + (ScrH() - yFin) * (1 - Ressort((t - self.t0) / 0.5))
        end
        local dx = 0
        if self.vib and t < self.vib then dx = sin(t * 95) * U(3) * (self.vib - t) / 0.45 end
        self:SetPos(x + dx, y)
        if not fermeture and not saisie and input.IsKeyDown(KEY_ESCAPE) then
            if gui.IsGameUIVisible() then gui.HideGameUI() end
            if not LPTel.EchapReserve() then UI.Fermer() end
        end
    end
    racine.Paint = function(self, w, h)
        UI.DessinerCoque(m, cw, ch)
    end
    racine.OnRemove = function(self)
        if racine ~= self then return end -- ne pas effacer un téléphone rouvert entre-temps
        racine, ecran, courant, barre, zoneIle = nil, nil, nil, nil, nil pile = {} saisie = false end

    ecran = vgui.Create("EditablePanel", racine)
    ecran:SetPos(m + U(12), m + U(12))
    ecran:SetSize(U(390), U(844))
    ecran.t0 = RealTime()
    ecran.Paint = function(self, w, h)
        H.Masque(0, 0, w, h, U(54))
        UI.Boite(0, 0, w, h, 0, C.Ecran)
    end
    ecran.PaintOver = function(self, w, h)
        local d = courant and courant.def
        UI.DessinerStatut(w, d)
        UI.DessinerIle(self, w, h)
        -- barre d'accueil
        local survol = IsValid(barre) and barre:IsHovered()
        local bw = U(134) + (survol and U(16) or 0)
        local cb = (d and d.StatutSombre) and { 20, 22, 28 } or C.Blanc
        if IsValid(barre) and not (d and d.SansBarre) then
            barre.l = H.Lisser(barre.l or bw, bw, 14)
            UI.Boite(w / 2 - barre.l / 2, h - U(13), barre.l, U(5), U(3), cb, survol and 255 or 220)
        end
        -- allumage de l'écran
        local e = Sortie((RealTime() - self.t0 - 0.18) / 0.35)
        if e < 1 then UI.Boite(0, 0, w, h, 0, C.Noir, 255 * (1 - e)) end
        H.FinMasque()
    end

    -- barre d'accueil cliquable (toujours au premier plan)
    barre = vgui.Create("DButton", ecran)
    barre:SetText("")
    barre:SetSize(U(230), U(30))
    barre:SetPos(ecran:GetWide() / 2 - U(115), ecran:GetTall() - U(30))
    barre.Paint = function() end
    barre.DoClick = function()
        local d = courant and courant.def
        if d and d.Barre then return d.Barre(courant) end
        if courant and courant.nom ~= "accueil" then UI.Accueil() end
    end
    -- îlot dynamique cliquable (notification)
    zoneIle = vgui.Create("DButton", ecran)
    zoneIle:SetText("")
    zoneIle:SetSize(ecran:GetWide() - U(24), U(84))
    zoneIle:SetPos(U(12), U(8))
    zoneIle.Paint = function() end
    zoneIle:SetMouseInputEnabled(false)
    zoneIle.DoClick = function()
        if not UI.ile and LPTel.Appel then return UI.MontrerAppel() end
        local n = UI.ile
        if n and n.clic then n.clic() end
        if n then n.fin = math.min(n.fin, RealTime() + 0.05) end
    end

    LPTel.Action(OP.SORTIR, nil, function(bon, message)
        if not bon then
            UI.Fermer(true)
            if message ~= "" then LPTel.Info(message, 1) end
        end
    end)
    UI.Son("Ouvrir")
    UI.Remplacer(premierEcran())
end

function UI.Fermer(sansServeur)
    if not IsValid(racine) or fermeture then return end
    fermeture = RealTime()
    UI.Clavier(false)
    racine:SetMouseInputEnabled(false)
    UI.Son("Fermer")
    if not sansServeur then LPTel.Action(OP.RANGER) end
end

local function auPremierPlan()
    if IsValid(barre) then barre:MoveToFront() end
    if IsValid(zoneIle) then zoneIle:MoveToFront() end
end

---------------------------------------------------------------- îlot dynamique (notifications)
UI.fileIle = {}
-- UI.Ile({ titre, texte, icone, couleur, clic, duree })
function UI.Ile(n)
    if not IsValid(ecran) then return end
    n.duree = n.duree or 3.6
    if UI.ile and UI.ile.fin > RealTime() + 0.4 then
        UI.fileIle[#UI.fileIle + 1] = n
        return
    end
    n.t0 = RealTime()
    n.fin = n.t0 + n.duree
    UI.ile = n
end
-- pastille verte d'appel en cours (quand l'écran d'appel n'est pas affiché) : cliquable pour y revenir
local function pastilleAppel()
    local a = LPTel.Appel
    return a and not UI.ile and not (IsValid(courant) and courant.nom == "appel")
end

function UI.DessinerIle(pnl, w, h)
    local n = UI.ile
    local t = RealTime()
    local e = 0
    UI.pastille = H.Lisser(UI.pastille or 0, pastilleAppel() and 1 or 0, 10)
    if not n and UI.pastille > 0.01 then
        local a = LPTel.Appel or UI.derniereVue or {}
        UI.derniereVue = LPTel.Appel or UI.derniereVue
        local p = UI.pastille
        local iw, ih = UI.Lerp(Sortie(p), U(120), U(196)), U(34)
        local x, y = w / 2 - iw / 2, U(11)
        UI.Boite(x, y, iw, ih, ih / 2, C.Noir)
        local al = 255 * math.Clamp((p - 0.4) / 0.6, 0, 1)
        local actif = a.etat == LPTel.APPEL.ACTIF
        local vert = actif and C.Vert or C.Ambre
        UI.Ico("appel", x + U(22), y + ih / 2, 15, vert, al)
        UI.TexteV(actif and LPTel.FormatDuree(LPTel.DureeAppel()) or (a.etat == LPTel.APPEL.ENTRANT and "Appel entrant" or "Appel…"),
            UI.F.Ile, x + U(38), y + ih / 2, vert, al)
        for i = 1, 3 do -- petites barres de voix
            local hb = actif and (U(5) + U(8) * math.abs(sin(t * 6 + i * 1.3))) or U(4)
            UI.Boite(x + iw - U(40) + (i - 1) * U(6), y + ih / 2 - hb / 2, U(3), hb, U(1), vert, al)
        end
        if IsValid(zoneIle) then zoneIle:SetMouseInputEnabled(p > 0.5) end
        return
    end
    if n then
        if t < n.fin then e = Ressort((t - n.t0) / 0.42)
        else
            e = 1 - Sortie((t - n.fin) / 0.3)
            if e <= 0 then
                UI.ile = nil
                n = table.remove(UI.fileIle, 1)
                if n then UI.Ile(n) end
                e = 0
            end
        end
    end
    if IsValid(zoneIle) then zoneIle:SetMouseInputEnabled(UI.ile ~= nil and e > 0.5 and UI.ile.clic ~= nil) end
    local iw = UI.Lerp(e, U(120), w - U(24))
    local ih = UI.Lerp(e, U(34), U(80))
    local x, y = w / 2 - iw / 2, U(11)
    UI.Boite(x, y, iw, ih, min(ih / 2, U(40)), C.Noir)
    -- capteurs de l'îlot
    UI.Boite(x + iw - U(26), y + ih / 2 - U(6), U(12), U(12), U(6), { 16, 16, 18 }, 255 * (1 - e))
    if not UI.ile or e < 0.55 then return end
    n = UI.ile
    local a = 255 * math.Clamp((e - 0.55) / 0.35, 0, 1)
    local c = n.couleur or C.Bleu
    local ix = x + U(30)
    UI.Brillant(ix - U(19), y + ih / 2 - U(19), U(38), U(38), U(11), c, a)
    UI.Ico(n.icone or "bell", ix, y + ih / 2, 19, C.Texte, a)
    local tx = ix + U(32)
    local lw = iw - (tx - x) - U(22)
    UI.TexteV(UI.Couper(n.titre or "", UI.F.Ile, lw), UI.F.Ile, tx, y + ih / 2 - U(10), C.Texte, a)
    UI.TexteV(UI.Couper(n.texte or "", UI.F.IleFin, lw), UI.F.IleFin, tx, y + ih / 2 + U(10), { 200, 206, 220 }, a)
end

-- compatibilité : bandeau = îlot
function UI.Bandeau(texte, typ, numero)
    if typ == "message" then
        local nom, apercu = string.match(texte, "^(.-) : (.*)$")
        UI.Ile({ titre = nom or "Message", texte = apercu or texte, icone = "message", couleur = C.Bleu,
            clic = numero and function()
                local tel = LPTel.Actuel()
                if tel and not tel.verrouille then UI.Aller("conversation", { numero = numero }) end
            end })
    else
        UI.Ile({ titre = typ == "erreur" and "Attention" or "Téléphone", texte = texte, icone = typ == "erreur" and "x" or "bell",
            couleur = typ == "erreur" and C.Rouge or { 155, 164, 185 }, duree = 3 })
    end
    UI.Son("Toucher")
end

---------------------------------------------------------------- navigation et transitions
-- mode : "fondu", "pousser", "retour", "app" (depuis rect), "fermerApp" (vers rect)
local function creerVue(nom, params)
    local def = UI.Ecrans[nom]
    local w, h = ecran:GetWide(), ecran:GetTall()
    local cadre = vgui.Create("Panel", ecran)
    cadre:SetSize(w, h)
    local p = vgui.Create("EditablePanel", cadre)
    p:SetSize(w, h)
    p.nom, p.params, p.def, p.telId, p.cadre = nom, params or {}, def, LPTel.Etat.actif, cadre
    p.t0 = RealTime()
    p.Paint = function(self, pw, ph)
        if def.Fond then def.Fond(self, pw, ph) else UI.Boite(0, 0, pw, ph, 0, C.Ecran) end
    end
    cadre.Paint = function() end
    def.Construire(p, p.params)
    return cadre, p
end

local function montrer(nom, params, mode, rect)
    local def = UI.Ecrans[nom]
    if not def or not IsValid(ecran) then return end
    UI.Clavier(false)
    local w, h = ecran:GetWide(), ecran:GetTall()
    local ancien = courant
    local cadre, p = creerVue(nom, params)
    local vieux = IsValid(ancien) and ancien.cadre or nil
    local t0, duree = RealTime(), (mode == "app" or mode == "fermerApp") and 0.42 or 0.34
    -- une transition encore en cours est terminée net (enchaînement rapide d'écrans)
    if IsValid(vieux) and vieux.Think then
        vieux.Think = nil
        if IsValid(vieux.precedent) then vieux.precedent:Remove() end
        vieux:SetPos(0, 0)
        vieux:SetSize(w, h)
        vieux:SetAlpha(255)
        local enfant = vieux:GetChildren()[1]
        if IsValid(enfant) then enfant:SetPos(0, 0) enfant:SetAlpha(255) end
    end
    cadre.precedent = vieux
    if mode == "fermerApp" and IsValid(vieux) then vieux:MoveToFront() end
    if mode == "retour" and IsValid(vieux) then vieux:MoveToFront() end
    local tr = { mode = mode, e = 0 }
    UI.transition = tr
    local function etape(e)
        tr.e = e
        if mode == "fondu" then
            cadre:SetAlpha(255 * e)
            if IsValid(vieux) then vieux:SetAlpha(255 * (1 - e)) end
        elseif mode == "pousser" then
            cadre:SetPos(floor(w * (1 - e)), 0)
            if IsValid(vieux) then vieux:SetPos(floor(-w * 0.28 * e), 0) vieux:SetAlpha(255 * (1 - e * 0.6)) end
        elseif mode == "retour" then
            cadre:SetPos(floor(-w * 0.28 * (1 - e)), 0)
            cadre:SetAlpha(255 * (0.4 + 0.6 * e))
            if IsValid(vieux) then vieux:SetPos(floor(w * e), 0) end
        elseif mode == "app" then
            local r = rect or { w / 2 - U(30), h / 2 - U(30), U(60), U(60) }
            local x, y = UI.Lerp(e, r[1], 0), UI.Lerp(e, r[2], 0)
            cadre:SetPos(floor(x), floor(y))
            cadre:SetSize(max(1, floor(UI.Lerp(e, r[3], w))), max(1, floor(UI.Lerp(e, r[4], h))))
            p:SetPos(-floor(x), -floor(y))
            p:SetAlpha(255 * math.Clamp(e * 1.8 - 0.2, 0, 1))
        elseif mode == "fermerApp" then
            if IsValid(vieux) then
                local r = rect or { w / 2 - U(30), h / 2 - U(30), U(60), U(60) }
                local x, y = UI.Lerp(e, 0, r[1]), UI.Lerp(e, 0, r[2])
                vieux:SetPos(floor(x), floor(y))
                vieux:SetSize(max(1, floor(UI.Lerp(e, w, r[3]))), max(1, floor(UI.Lerp(e, h, r[4]))))
                local enfant = vieux:GetChildren()[1]
                if IsValid(enfant) then enfant:SetPos(-floor(x), -floor(y)) end
                vieux:SetAlpha(255 * (1 - e))
            end
        end
    end
    etape(0)
    cadre.Think = function(self)
        local e = Sortie((RealTime() - t0) / duree)
        etape(e)
        if e >= 1 then
            if IsValid(vieux) then vieux:Remove() end
            if UI.transition == tr then UI.transition = nil end
            self.Think = nil
            self.precedent = nil
            cadre:SetPos(0, 0)
            cadre:SetSize(w, h)
            p:SetPos(0, 0)
            p:SetAlpha(255)
            if def.Pret then def.Pret(p) end
        end
    end
    p.Think = function(self) if def.Think then def.Think(self) end end
    courant = p
    auPremierPlan()
end

function UI.OuvrirApp(nom, rect, params)
    pile = {}
    UI.rectApp = rect
    UI.Son("Toucher")
    montrer(nom, params, "app", rect)
end
function UI.Accueil()
    pile = {}
    UI.Son("Toucher")
    montrer("accueil", {}, "fermerApp", UI.rectApp)
end
function UI.Aller(nom, params)
    if IsValid(courant) then pile[#pile + 1] = { nom = courant.nom, params = courant.params } end
    UI.Son("Toucher")
    montrer(nom, params, "pousser")
end
function UI.Retour()
    local prec = table.remove(pile)
    if not prec then return UI.Accueil() end
    UI.Son("Toucher")
    montrer(prec.nom, prec.params, "retour")
end
function UI.Remplacer(nom, params)
    pile = {}
    montrer(nom, params, "fondu")
end
function UI.Rafraichir()
    if IsValid(courant) and courant.def.MiseAJour then courant.def.MiseAJour(courant) end
end

-- Écran d'appel : remplace l'écran courant (on y revient après l'appel)
function UI.MontrerAppel()
    if not IsValid(ecran) then return end
    if IsValid(courant) and courant.nom == "appel" then return UI.Rafraichir() end
    if IsValid(courant) then UI.avantAppel = { nom = courant.nom, params = courant.params } end
    pile = {}
    montrer("appel", {}, "fondu")
end
-- Fin de l'écran d'appel : retour à l'écran d'avant (ou au verrouillage / à l'accueil)
function UI.FinAppel()
    if not IsValid(ecran) then return end
    if LPTel.Appel then return end
    local tel = LPTel.Actuel()
    local avant = UI.avantAppel
    UI.avantAppel = nil
    if avant and avant.nom ~= "appel" and not (tel and tel.verrouille) and UI.Ecrans[avant.nom] then
        pile = {}
        return montrer(avant.nom, avant.params, "fondu")
    end
    UI.Remplacer(premierEcran(true))
end

hook.Add("LPTel_Appel", "LPTel.UI", function(etat, ancien)
    if not UI.Ouvert() then return end
    if etat ~= LPTel.APPEL.FIN and (not ancien or not IsValid(courant) or courant.nom ~= "appel") and (etat ~= LPTel.APPEL.ACTIF or not ancien) then
        return UI.MontrerAppel()
    end
    UI.Rafraichir()
end)

hook.Add("LPTel_Etat", "LPTel.UI", function()
    if not UI.Ouvert() then return end
    local tel = LPTel.Actuel()
    if not tel then return UI.Fermer(true) end
    local libre = courant and (courant.nom == "verrouillage" or courant.nom == "appel")
    if IsValid(courant) and not (courant.nom == "appel") and (courant.telId ~= tel.id or (tel.verrouille and not libre)) then
        return UI.Remplacer(premierEcran())
    end
    UI.Rafraichir()
end)

hook.Add("LPTel_Message", "LPTel.UI", function(telId, de, nom, texte, id, d)
    if not UI.Ouvert() then
        table.insert(notifications, 1, { telId = telId, nom = nom, texte = texte, debut = RealTime() })
        if #notifications > 3 then table.remove(notifications) end
        return true
    end
    if not IsValid(courant) then return end
    if courant.def.Message and courant.def.Message(courant, telId, de, nom, texte, id, d) then return true end
end)

---------------------------------------------------------------- composants
-- Effet de pression : renvoie l'échelle à appliquer (0.96 quand on appuie)
local function pression(self)
    local cible = (self:IsDown() and 0.95) or 1
    self.ech = H.Lisser(self.ech or 1, cible, 22)
    return self.ech
end
UI.Pression = pression

-- onde au clic (à appeler depuis OnMousePressed puis dessiner avec UI.DessinerOnde)
local function demarrerOnde(self)
    local x, y = self:CursorPos()
    self.onde = { x = x, y = y, t = RealTime() }
end
function UI.DessinerOnde(self, w, h, c)
    local o = self.onde
    if not o then return end
    local e = (RealTime() - o.t) / 0.5
    if e >= 1 then self.onde = nil return end
    local r = max(w, h) * 1.2 * Sortie(e)
    UI.Boite(o.x - r, o.y - r, r * 2, r * 2, r, c or C.Blanc, 34 * (1 - e))
end

-- En-tête (style iOS) : « ‹ Retour » en bleu, boutons ronds discrets à droite, grand titre
function UI.Entete(p, retour, titre, boutons)
    local y = U(54)
    if retour then
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(U(6), y)
        b:SetSize(U(10) + UI.Larg(retour, UI.F.Lien) + U(40), U(36))
        b.Paint = function(self, w, h)
            local a = self:IsDown() and 110 or (self:IsHovered() and 200 or 255)
            UI.IcoGras("left", U(16), h / 2, 24, C.Or, a)
            UI.TexteV(retour, UI.F.Lien, U(30), h / 2, C.Or, a)
        end
        b.DoClick = function() UI.Son("Toucher") UI.Retour() end
    end
    local x = p:GetWide() - U(16)
    for i = #(boutons or {}), 1, -1 do
        local d = boutons[i]
        local r = UI.Rond(p, d.icone, d.fond or C.Bleu, d.fn, d.nom, 34, nil, "teinte")
        r:SetPos(x - U(34), y + U(1))
        x = x - U(44)
    end
    if titre then
        local t = vgui.Create("DPanel", p)
        t:SetPos(U(20), y + U(36))
        t:SetSize(p:GetWide() - U(40), U(48))
        t:SetMouseInputEnabled(false)
        t.t0 = RealTime()
        t.Paint = function(self, w, h)
            local e = Sortie((RealTime() - self.t0) / 0.4)
            UI.TexteV(isfunction(titre) and titre() or titre, UI.F.Titre, U(8) * (1 - e), h / 2, C.Texte, 255 * e)
        end
    end
    return y + (titre and U(90) or U(42))
end

-- Bouton rond. style : nil = automatique (fond sombre → pastille grise et symbole coloré ; sinon fond plein),
-- "teinte" = fond teinté de la couleur, symbole de la couleur (boutons d'en-tête, comme iOS)
local function sombre(c) return (c[1] * 0.3 + c[2] * 0.59 + c[3] * 0.11) < 80 end
function UI.Rond(parent, icone, fond, fn, nom, taille, couleurIcone, style)
    taille = taille or 36
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetSize(U(taille), U(taille))
    if nom then b:SetTooltip(nom) end
    b.survol = 0
    b.actif = true
    b.Paint = function(self, w, h)
        self.survol = H.Lisser(self.survol, self:IsHovered() and 1 or 0, 14)
        local c = isfunction(fond) and fond() or fond
        local a = self.actif and 255 or 90
        local s = pression(self)
        UI.Echelle(self, w / 2, h / 2, s, function()
            local ic = isfunction(icone) and icone() or icone
            if style == "teinte" then
                UI.Boite(0, 0, w, h, h / 2, Melange(C.Carte, c, 0.18 + self.survol * 0.08), a)
                UI.IcoGras(ic, w / 2, h / 2, taille * 0.5, couleurIcone or Melange(c, C.Blanc, 0.15), a)
            elseif sombre(c) then
                UI.Boite(0, 0, w, h, h / 2, Melange(C.CarteClaire, C.Blanc, self.survol * 0.06), a)
                UI.IcoGras(ic, w / 2, h / 2, taille * 0.48, couleurIcone or C.Texte, a)
            else
                UI.Boite(0, 0, w, h, h / 2, Melange(c, C.Blanc, self.survol * 0.1), a)
                UI.IcoGras(ic, w / 2, h / 2, taille * 0.48, couleurIcone or C.Blanc, a)
            end
        end)
    end
    b.DoClick = function(self) if self.actif and fn then UI.Son("Toucher") fn(self) end end
    return b
end

-- Boutons (style iOS) : plein (primaire, succes, clair) ou teinté (neutre, danger, teinte)
local STYLES = {
    primaire = { C.Or, C.Ecran }, succes = { C.Vert, C.Ecran }, clair = { C.Texte, C.Ecran },
    neutre = { C.CarteClaire, C.Texte }, danger = { Melange(C.Noir, C.Rouge, 0.2), { 255, 105, 97 } },
    teinte = { Melange(C.Noir, C.Bleu, 0.22), C.BleuC }, alerte = { Melange(C.Noir, C.Ambre, 0.2), C.Ambre },
}
UI.STYLES = STYLES
function UI.Bouton(parent, texte, style, fn, icone)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.survol, b.actif = 0, true
    b.Paint = function(self, w, h)
        local st = STYLES[style] or STYLES.neutre
        self.survol = H.Lisser(self.survol, (self:IsHovered() and self.actif) and 1 or 0, 14)
        local a = self.actif and 255 or 110
        local s = pression(self)
        UI.Echelle(self, w / 2, h / 2, s, function()
            UI.Boite(0, 0, w, h, min(h / 2, U(14)), Melange(st[1], C.Blanc, self.survol * 0.07 + (self:IsDown() and 0.06 or 0)), a)
            local tx = isfunction(texte) and texte() or texte
            tx = UI.Couper(tx, UI.F.Bouton, math.max(0, w - U(16) - (icone and U(26) or 0)))
            local tw = UI.Larg(tx, UI.F.Bouton) + (icone and U(26) or 0)
            local x = w / 2 - tw / 2
            if icone then UI.IcoGras(icone, x + U(9), h / 2, 17, st[2], a) x = x + U(26) end
            UI.TexteV(tx, UI.F.Bouton, x, h / 2, st[2], a)
        end)
    end
    b.DoClick = function(self) if self.actif and fn then UI.Son("Toucher") fn(self) end end
    return b
end

-- Liste défilante (défilement doux, barre fine). Retient l'ordre des éléments (listes groupées).
function UI.Defiler(parent, x, y, w, h)
    local s = vgui.Create("DScrollPanel", parent)
    s:SetPos(x, y)
    s:SetSize(w, h)
    s.Paint = function() end
    if s.GetCanvas and IsValid(s:GetCanvas()) then s:GetCanvas().Paint = function() end end
    local vb = s:GetVBar()
    vb:SetWide(U(5))
    vb:SetHideButtons(true)
    vb.Paint = function() end
    vb.btnGrip.Paint = function(self, gw, gh) UI.Boite(0, 0, gw, gh, gw / 2, self:IsHovered() and C.Or or C.Gris, 210) end
    s.n = 0
    s.elems = {}
    local ajouter, vider = s.AddItem, s.Clear
    s.AddItem = function(self, pnl)
        self.elems[#self.elems + 1] = pnl
        pnl.rangListe, pnl.listeMere = #self.elems, self
        return ajouter(self, pnl)
    end
    s.Clear = function(self, ...)
        self.elems = {}
        return vider(self, ...)
    end
    return s
end

-- Ligne cliquable d'une liste simple (messages, contacts…) : peindre(self, w, h). Appui : surbrillance grise.
function UI.Ligne(liste, hauteur, peindre, clic)
    local b = vgui.Create("DButton")
    b:SetText("")
    b:SetTall(hauteur)
    b:Dock(TOP)
    b.survol = 0
    liste.n = (liste.n or 0) + 1
    b.t0 = RealTime() + math.min(liste.n, 12) * 0.03
    b.Paint = function(self, w, h)
        local e = Sortie((RealTime() - self.t0) / 0.35)
        if e <= 0 then return end
        local cible = (clic and self:IsDown()) and 1 or ((clic and self:IsHovered()) and 0.45 or 0)
        self.survol = H.Lisser(self.survol, cible, 16)
        surface.SetAlphaMultiplier(e)
        if self.survol > 0.01 then UI.Boite(0, 0, w, h, U(12), C.Survol, 255 * self.survol) end
        local m = Matrix()
        m:Translate(Vector(U(8) * (1 - e), 0, 0))
        cam.PushModelMatrix(m, true)
        peindre(self, w, h)
        cam.PopModelMatrix()
        surface.SetAlphaMultiplier(1)
    end
    b.DoClick = function(self) if clic then UI.Son("Toucher") clic(self) end end
    liste:AddItem(b)
    return b
end

-- 1.7.0 : listes groupées (style Réglages iOS). Les lignes consécutives forment un bloc arrondi ;
-- une section (UI.Section) ou tout autre élément coupe le bloc.
--   UI.LigneG(liste, hauteur, peindre, clic, sepX)  sepX = début du séparateur (défaut U(16) ; U(58) avec une pastille)
local function voisinGroupe(liste, rang)
    local e = liste.elems and liste.elems[rang]
    return IsValid(e) and e.groupe == true
end
function UI.LigneG(liste, hauteur, peindre, clic, sepX)
    local b = vgui.Create("DButton")
    b:SetText("")
    b:SetTall(hauteur)
    b:Dock(TOP)
    b.groupe = true
    b.survol = 0
    liste.n = (liste.n or 0) + 1
    b.t0 = RealTime() + math.min(liste.n, 12) * 0.02
    b.Paint = function(self, w, h)
        local e = Sortie((RealTime() - self.t0) / 0.3)
        if e <= 0 then return end
        local l = self.listeMere
        local avant = l and voisinGroupe(l, (self.rangListe or 0) - 1)
        local apres = l and voisinGroupe(l, (self.rangListe or 0) + 1)
        local r = U(12)
        surface.SetAlphaMultiplier(e)
        UI.BoiteEx(0, 0, w, h, r, C.Carte, 255, not avant, not avant, not apres, not apres)
        local cible = (clic and self:IsDown()) and 1 or ((clic and self:IsHovered()) and 0.4 or 0)
        self.survol = H.Lisser(self.survol, cible, 16)
        if self.survol > 0.01 then UI.BoiteEx(0, 0, w, h, r, C.Survol, 255 * self.survol, not avant, not avant, not apres, not apres) end
        peindre(self, w, h)
        if apres then UI.Boite(sepX or U(16), h - 1, w - (sepX or U(16)), 1, 0, C.Ligne) end
        surface.SetAlphaMultiplier(1)
    end
    b.DoClick = function(self) if clic then UI.Son("Toucher") clic(self) end end
    liste:AddItem(b)
    return b
end

-- titre de section (majuscules grises) ; premier = moins d'espace au-dessus
function UI.Section(liste, texte, premier)
    local en = vgui.Create("DPanel")
    en:SetTall(premier and U(30) or U(42))
    en:Dock(TOP)
    en:SetMouseInputEnabled(false)
    en.Paint = function(self, ew, eh) UI.TexteV(string.upper(texte), UI.F.Section, U(16), eh - U(12), C.Gris) end
    liste:AddItem(en)
    return en
end

-- note sous un bloc (petit texte gris, plusieurs lignes)
function UI.Pied(liste, texte)
    local lignes = UI.Lignes(texte, UI.F.Petit, liste:GetWide() - U(36), 4)
    local en = vgui.Create("DPanel")
    en:SetTall(U(12) + #lignes * UI.Haut(UI.F.Petit))
    en:Dock(TOP)
    en:SetMouseInputEnabled(false)
    en.Paint = function(self)
        local y = U(7)
        for _, l in ipairs(lignes) do UI.Texte(l, UI.F.Petit, U(16), y, C.Gris) y = y + UI.Haut(UI.F.Petit) end
    end
    liste:AddItem(en)
    return en
end

function UI.Espace(liste, h)
    local en = vgui.Create("DPanel")
    en:SetTall(h or U(16))
    en:Dock(TOP)
    en:SetMouseInputEnabled(false)
    en.Paint = function() end
    liste:AddItem(en)
    return en
end

-- chevron de fin de ligne (iOS)
function UI.Chevron(x, cy) UI.IcoGras("right", x, cy, 14, { 92, 92, 97 }) end

function UI.CopieNumero(ligne, numero)
    if not numero or numero == "" then return end
    ligne:SetTooltip("Clic droit pour copier le numéro")
    ligne.DoRightClick = function()
        SetClipboardText(numero)
        UI.Bandeau("Numéro copié")
    end
end

-- Champ de saisie : prend le clavier au clic, le rend en sortant
function UI.Champ(parent, indication, maxi, surEntree)
    local e = vgui.Create("DTextEntry", parent)
    e:SetFont(UI.F.Texte)
    e:SetDrawLanguageID(false)
    e:SetTextInset(U(14), 0)
    e:SetUpdateOnType(true)
    e.focus = 0
    e.Paint = function(self, w, h)
        self.focus = H.Lisser(self.focus, self:HasFocus() and 1 or 0, 14)
        local r = min(h / 2, U(12))
        UI.Boite(0, 0, w, h, r, Melange(C.Ligne, C.Or, self.focus))
        UI.Boite(1, 1, w - 2, h - 2, math.max(0, r - 1), C.Champ)
        self:DrawTextEntryText(Color(C.Texte[1], C.Texte[2], C.Texte[3]), Color(49, 67, 97), Color(C.Or[1], C.Or[2], C.Or[3]))
        if self:GetText() == "" then UI.TexteV(indication or "", UI.F.Texte, U(14), h / 2, { 110, 110, 116 }) end
    end
    e.OnMousePressed = function(self)
        UI.Clavier(true)
        self:RequestFocus()
    end
    e.OnGetFocus = function() UI.Clavier(true) end
    e.OnLoseFocus = function() UI.Clavier(false) end
    e.OnKeyCodeTyped = function(self, code)
        if code == KEY_ESCAPE then self:KillFocus() UI.Clavier(false) return true end
        if code == KEY_ENTER or code == KEY_PAD_ENTER then
            if surEntree then surEntree(self:GetText()) end
            return true
        end
    end
    e.AllowInput = function(self, car)
        if maxi and #self:GetText() + #car > maxi then return true end
    end
    return e
end

-- Interrupteur (iOS : vert quand activé)
function UI.Interrupteur(parent, etat, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetSize(U(51), U(31))
    b.etat, b.x0 = etat and true or false, etat and 1 or 0
    b.Paint = function(self, w, h)
        self.x0 = H.Lisser(self.x0, self.etat and 1 or 0, 13)
        UI.Boite(0, 0, w, h, h / 2, Melange({ 57, 57, 61 }, C.Vert, self.x0))
        local d = h - U(4)
        local etire = self:IsDown() and U(6) or 0
        local x = U(2) + (w - d - U(4) - etire) * self.x0
        UI.Boite(x, U(3), d + etire, d, d / 2, C.Noir, 40)
        UI.Boite(x, U(2), d + etire, d, d / 2, C.Blanc)
    end
    b.DoClick = function(self)
        self.etat = not self.etat
        UI.Son("Toucher")
        if fn then fn(self.etat) end
    end
    return b
end

-- Pavé du code PIN ou clavier téléphonique avec * et # et effacement séparé.
function UI.Pave(parent, cx, y, surChiffre, surEffacer, telephone)
    local touches = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "<" }
    local lettres = { ["2"] = "ABC", ["3"] = "DEF", ["4"] = "GHI", ["5"] = "JKL", ["6"] = "MNO", ["7"] = "PQRS", ["8"] = "TUV", ["9"] = "WXYZ" }
    if telephone then
        touches[10], touches[12], lettres["0"] = "*", "#", "+"
    end
    local d, ecart = U(76), U(22)
    local boutons = {}
    for i, t in ipairs(touches) do
        if t ~= "" then
            local col, lig = (i - 1) % 3, floor((i - 1) / 3)
            local b = vgui.Create("DButton", parent)
            b:SetText("")
            b:SetSize(d, d)
            b:SetPos(cx - (d * 1.5 + ecart) + col * (d + ecart), y + lig * (d + U(14)))
            b.survol = 0
            b.t0 = RealTime() + (lig * 3 + col) * 0.025
            b.Paint = function(self, w, h)
                local e = Ressort((RealTime() - self.t0) / 0.45)
                self.survol = H.Lisser(self.survol, self:IsDown() and 1 or (self:IsHovered() and 0.4 or 0), 18)
                UI.Echelle(self, w / 2, h / 2, 0.6 + 0.4 * e, function()
                    if t == "<" then
                        UI.Ico("delete", w / 2, h / 2, 28, Melange(C.Gris, C.Texte, self.survol))
                        return
                    end
                    UI.Boite(0, 0, w, h, h / 2, { 255, 255, 255 }, 30 + 60 * self.survol)
                    UI.TexteV(t, UI.F.Chiffre, w / 2, h / 2 - (lettres[t] and U(7) or 0), C.Texte, 255, 1)
                    if lettres[t] then UI.TexteV(lettres[t], UI.F.Lettres, w / 2, h / 2 + U(18), C.Texte, 210, 1) end
                end)
            end
            if telephone and t == "0" then
                b.OnDepressed = function(self) self.appui = RealTime() end
            end
            b.DoClick = function(self)
                UI.Son("Toucher")
                if t == "<" then surEffacer()
                elseif self.appui and RealTime() - self.appui >= 0.5 then surChiffre("+")
                else surChiffre(t) end
            end
            boutons[#boutons + 1] = b
        end
    end
    return boutons
end

-- Points du code (4), avec secousse en cas d'erreur
function UI.Points(cx, cy, n, saisis, secousse, c)
    local dx = sin(RealTime() * 60) * U(12) * (secousse or 0)
    for i = 1, n do
        local x = cx + dx + (i - (n + 1) / 2) * U(28)
        local plein = i <= saisis
        local r = plein and U(7) or U(6)
        UI.Boite(x - r, cy - r, r * 2, r * 2, r, c or C.Texte, plein and 255 or 60)
    end
end

-- Compteur animé (chiffres qui défilent vers la valeur)
function UI.Compteur(self, cle, valeur, vitesse)
    self[cle] = self[cle] or valeur
    self[cle] = Lerp(min(1, FrameTime() * (vitesse or 7)), self[cle], valeur)
    if abs(self[cle] - valeur) < 0.5 then self[cle] = valeur end
    return self[cle]
end

---------------------------------------------------------------- messages, téléphone rangé
hook.Add("HUDPaint", "LPTel.Notifications", function()
    if #notifications == 0 then return end
    local maintenant = RealTime()
    local w, h = U(360), U(72)
    local bas = ScrH() - U(18)
    if LPTel.Appel or (UI.hud or 0) >= 0.01 then bas = bas - U(90) end
    for i = #notifications, 1, -1 do
        local n = notifications[i]
        local age = maintenant - n.debut
        local tel
        for _, t in ipairs(LPTel.Etat.tels) do
            if t.id == n.telId then tel = t break end
        end
        if age >= 5 or not tel then
            table.remove(notifications, i)
        else
            local e = min(Sortie(age / 0.2), Sortie((5 - age) / 0.35))
            local x = centreTelephoneX() - w / 2
            if tel.v == 1 and age < 0.4 then
                x = x + U(4) * sin(age * 85) * (1 - age / 0.4)
            end
            x = floor(x)
            local y = floor(bas - h - (i - 1) * (h + U(8)) + U(16) * (1 - e))
            local a = 255 * e
            UI.Ombre(x, y, w, h, U(20), 0.6 * e, U(4))
            UI.Boite(x, y, w, h, U(20), { 11, 20, 40 }, 240 * e)
            UI.Boite(x + U(14), y + U(16), U(40), U(40), U(13), C.Vert, a)
            UI.Ico("message", x + U(34), y + h / 2, 22, C.Texte, a)
            local titre = tel.verrouille and "Messages" or n.nom
            local texte = tel.verrouille and "Nouveau message" or n.texte
            UI.TexteV(UI.Couper(titre, UI.F.Nom, w - U(82)), UI.F.Nom, x + U(66), y + U(24), C.Texte, a)
            UI.TexteV(UI.Couper(texte, UI.F.Texte, w - U(82)), UI.F.Texte, x + U(66), y + U(48), C.Texte, 215 * e)
        end
    end
end)

---------------------------------------------------------------- appel, téléphone rangé : pastille centrée sur le téléphone
hook.Add("HUDPaint", "LPTel.Appel", function()
    local a = LPTel.Appel
    UI.hud = H.Lisser(UI.hud or 0, (a and not UI.Ouvert()) and 1 or 0, 9)
    if UI.hud < 0.01 then return end
    a = a or UI.hudVue
    UI.hudVue = a
    if not a then return end
    local e = Ressort(UI.hud)
    local w, h = U(330), U(60)
    local x = floor(centreTelephoneX() - w / 2)
    local y = ScrH() - h - U(18) - U(18) + U(30) * (1 - e)
    local al = 255 * math.Clamp(UI.hud, 0, 1)
    local AP = LPTel.APPEL
    local entrant, actif = a.etat == AP.ENTRANT, a.etat == AP.ACTIF
    local c = actif and C.Vert or (entrant and C.Vert or C.Ambre)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("appel", x, y, w, h+U(18), 1, 1) end
    UI.Ombre(x, y, w, h, h / 2, 0.6 * UI.hud, U(4))
    UI.Boite(x, y, w, h, h / 2, { 11, 20, 40 }, 235 * UI.hud)
    -- avatar avec onde quand ça sonne
    local ax = x + h / 2
    if entrant then
        local o = (RealTime() * 0.9) % 1
        UI.Boite(ax - U(20) - U(14) * o, y + h / 2 - U(20) - U(14) * o, U(40) + U(28) * o, U(40) + U(28) * o, U(34), c, 120 * (1 - o) * UI.hud)
    end
    UI.Avatar(ax, y + h / 2, U(40), a.connu and a.nom or "", a.numero, al)
    local tx = ax + U(30)
    UI.TexteV(UI.Couper(a.nom or "", UI.F.Nom, w - (tx - x) - U(70)), UI.F.Nom, tx, y + h / 2 - U(10), C.Texte, al)
    local sous = actif and LPTel.FormatDuree(LPTel.DureeAppel()) or (entrant and "Appel entrant" or "Appel…")
    UI.TexteV(sous, UI.F.Petit, tx, y + h / 2 + U(11), c, al)
    -- touche
    local touche = LPTel.NomTouche()
    local tw = UI.Larg(touche, UI.F.PetitG) + U(16)
    local bx = x + w - tw - U(16)
    UI.Boite(bx, y + h / 2 - U(13), tw, U(26), U(13), entrant and C.Vert or { 50, 50, 54 }, al * (entrant and (0.75 + 0.25 * sin(RealTime() * 6)) or 1))
    UI.TexteV(touche, UI.F.PetitG, bx + tw / 2, y + h / 2, entrant and { 8, 30, 18 } or C.Texte, al, 1)
    UI.TexteV(entrant and "répondre" or "téléphone", UI.F.Micro, bx + tw / 2, y + h + U(9), C.Texte, al * 0.8, 1)
    if disposition then disposition.Fin() end
end)

