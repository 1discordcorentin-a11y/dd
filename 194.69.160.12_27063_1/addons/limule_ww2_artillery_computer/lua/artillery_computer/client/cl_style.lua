-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/artillery_computer/client/cl_style.lua
--[[ Calculateur d'Artillerie — socle de l'interface : LimuleLib v3, palette, notifications, primitives de la carte.

     Refait le 10/11 : plus aucun appel à l'ancienne lib (v2). Toute l'interface passe par Limule.UI (v3) :
       · K.V3() dit si la lib et ses composants sont là (réponse gardée une fois trouvée) ;
       · K.Sync() remplit K.Colors et K.Fonts depuis UI.Colors et UI.Font, une fois par image : les couleurs
         sont donc lues au moment de dessiner (l'or de lbdh_limule3 arrive après le chargement), et les polices
         suivent l'échelle de la lib ;
       · K.Px = UI.S : une seule échelle, celle de la lib ;
       · ArtilleryComputer.Notify passe par Limule.Notify.Show, avec repli dans le chat sans la lib.
     Retirés avec l'ancienne lib : les polices Tahoma / Bahnschrift créées à la main, les capitales espacées
     lettre par lettre, le cartouche et le cadre à liseré dessinés à la main.

     K (ArtilleryComputer.UI) garde les primitives de la carte : traits adoucis, cercles, arcs, secteurs. La lib
     n'a pas d'ellipse ni d'arc : la carte de tir et ses tracés restent dessinés par elles, tels quels. D'autres
     addons s'en servent dans le hook ArtilleryComputer.PaintMap (K.Px, K.Circle, K.Disc : lbdh_radio_appui). ]]

ArtilleryComputer = ArtilleryComputer or {}
ArtilleryComputer.UI = ArtilleryComputer.UI or {}

local UI = ArtilleryComputer.UI -- le kit de l'addon (K ailleurs) ; la lib v3 est lue par UI.V3()

-- LimuleLib v3 ----------------------------------------------------------------

local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIEntry", "LimuleUIScroll",
    "LimuleUIToggle", "LimuleUISlider" }
local v3Trouvee

-- Limule.UI complète, composants compris, ou nil. Appelée à chaque image par le rappel à l'écran.
function UI.V3()
    if v3Trouvee then return v3Trouvee end
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local V = L.UI
    if not (V and V.Colors and V.Colors.Accent and V.Colors.Veil and V.RoundRect and V.RoundRectEx and V.Font
        and V.DrawIcon and V.S and V.Text and V.TextMid and V.TextMidFit and V.TextW and V.TextSize and V.Mix
        and V.Alpha and V.Anim and V.Dot and V.Sound) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    v3Trouvee = V
    return V
end

-- Version anglaise (lbdh_langue) : traduit un texte qu'on assemble soi-même (morceaux d'une ligne, notification).
function ArtilleryComputer.Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end
local Tr = ArtilleryComputer.Tr

-- Notifications ---------------------------------------------------------------

local GENRES = { info = "INFO", success = "SUCCESS", warn = "WARN", error = "ERROR" }
local COL_PREFIXE, COL_TEXTE = Color(210, 160, 50), Color(230, 230, 230)

--[[ genre : "info" (défaut), "success", "warn" ou "error". La pilule de la lib joue le son de son genre.
     Traduit ici : la pilule coupe un texte trop long, qui ne serait plus reconnu par la version anglaise.
     Sans la lib v3 : une ligne dans le chat (chat.AddText lu à l'appel : echat le remplace au chargement). ]]
function ArtilleryComputer.Notify(texte, genre, duree, id)
    texte = Tr(tostring(texte or ""))
    local L = Limule
    if UI.V3() and L.NOTIFY and istable(L.Notify) and isfunction(L.Notify.Show) then
        L.Notify.Show(texte, L.NOTIFY[GENRES[genre] or "INFO"], duree, id)
        return
    end
    chat.AddText(COL_PREFIXE, "[Artillerie] ", COL_TEXTE, texte)
end

-- Palette et polices ----------------------------------------------------------

UI.Colors = UI.Colors or {}
UI.Fonts = UI.Fonts or {}

-- Sans la lib v3 (marqueur au sol, repli) : teintes fixes, polices du jeu.
local REPLI = {
    Bg = Color(15, 17, 19), Surface = Color(29, 33, 37), Line = Color(58, 66, 74),
    Text = Color(232, 236, 239), Text2 = Color(155, 164, 172), Text3 = Color(123, 132, 140),
    Accent = Color(210, 160, 50), Ok = Color(61, 220, 151), Warn = Color(230, 180, 80), Bad = Color(239, 95, 103),
}
local alphaRepli = {}
local function alphaSansLib(col, a)
    local t = alphaRepli[col]
    if not t then t = {} alphaRepli[col] = t end
    local c = t[a]
    if not c then c = Color(col.r, col.g, col.b, a) t[a] = c end
    return c
end

local syncImage = -1
local theme = {} -- teintes de la lib relues à chaque image (table réutilisée)

--[[ Remplit UI.Colors (noms lus par la carte, les instruments et le marqueur) et UI.Fonts. Une fois par image :
     UI.Alpha et UI.Font de la lib gardent leurs résultats en cache, rien n'est alloué d'une image à l'autre.
     Renvoie la lib v3, ou nil si elle n'est pas prête (palette de repli). ]]
function UI.Sync()
    local V = UI.V3()
    local image = FrameNumber and FrameNumber() or 0
    if image == syncImage and UI.Colors.Text then return V end
    syncImage = image

    local T, A = REPLI, alphaSansLib
    if V then
        local t = V.Colors
        T, A = theme, V.Alpha
        T.Bg, T.Surface, T.Line = t.Bg, t.Surface2, t.Line2
        T.Text, T.Text2, T.Text3 = t.Text, t.Text2, t.Text3
        T.Accent, T.Ok, T.Warn, T.Bad = t.Accent, t.Ok, t.Warn, t.Bad
    end

    local C = UI.Colors
    C.MapBg, C.MapVoid, C.Shell, C.Stroke = T.Bg, T.Bg, T.Surface, T.Line
    C.Text, C.TextDim, C.TextFaint = T.Text, T.Text2, T.Text3
    C.Accent, C.Ok, C.Warn, C.Bad = T.Accent, T.Ok, T.Warn, T.Bad
    C.Gun, C.Aim, C.Impact = T.Ok, T.Accent, T.Bad
    C.AimLine, C.BadLine = A(T.Accent, 200), A(T.Bad, 200)
    C.Grid = A(T.Text2, 16)
    C.Ring, C.RingLabel = A(T.Text2, 55), T.Text2
    C.RingMax, C.RingHover = A(T.Accent, 160), T.Accent
    C.Sector, C.SectorEdge = A(T.Accent, 10), A(T.Accent, 95)
    C.Axis = A(T.Ok, 95)
    C.Spread, C.SpreadEdge = A(T.Bad, 24), A(T.Bad, 95)
    C.Shadow = A(T.Bg, 200)

    -- Étiquettes de la carte : une seule taille sûre (13), en deux graisses.
    local F = UI.Fonts
    if V then
        F.Micro, F.Small, F.Label = V.Font(13, 500), V.Font(13, 500), V.Font(13, 700)
    else
        F.Micro, F.Small, F.Label = "DermaDefault", "DermaDefault", "DermaDefaultBold"
    end
    return V
end

-- Échelle ---------------------------------------------------------------------

-- Celle de la lib (hauteur d'écran rapportée à 1080 px, réglage du joueur compris).
function UI.Px(value)
    local V = UI.V3()
    if V then return V.S(value) end
    return math.floor(value * math.Clamp(ScrH() / 1080, 0.75, 2.5) + 0.5)
end

-- Ancien nom conservé (carte).
function UI.Space(value)
    return UI.Px(value)
end

-- Primitives -----------------------------------------------------------------
--
-- Les courbes prennent DEUX rayons (rx, ry). Ce n'est pas de la coquetterie :
-- le calibrage d'une carte n'a aucune raison d'avoir la même échelle en X et en
-- Y (sur rp_coutances l'écart atteint 7 %), et un cercle tracé avec un seul
-- rayon ne coïncide alors plus avec la projection de la carte — l'anneau de
-- portée mentirait sur ce que le joueur peut réellement viser.

local TAU = math.pi * 2

local function setColor(col)
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
end

-- Nombre de segments d'une courbe : un tous les ~5 px d'arc, borné. Le plancher
-- évite qu'un petit disque (la gerbe de dispersion) ne rende un octogone ; le
-- plafond borne le coût au zoom maximal.
local function segmentsFor(radius, spanDeg)
    local arc = (radius or 0) * math.rad(spanDeg or 360)
    return math.Clamp(math.ceil(arc / 5), 12, 192)
end

-- Trait adouci ----------------------------------------------------------------
--
-- Les primitives 2D de GMod ne sont pas anticrénelées : un quad tourné a des
-- bords en escalier, un DrawLine aussi. On fabrique donc une fois, hors écran,
-- une petite texture dont l'alpha est plein sur la moitié centrale et fond vers
-- les bords ; un trait devient un rectangle tourné habillé de cette texture, et
-- le filtrage bilinéaire lisse ses bords à tout angle. Si la fabrication est
-- impossible (bouchons de test, contexte de rendu inadapté), on retombe sur
-- surface.DrawLine. Config.UI.SoftLines = false force ce repli.
--
-- La texture est fabriquée dans un PostRender unique, jamais depuis un Paint :
-- dessiné depuis un panneau VGUI, le rendu n'atteint pas la cible (constaté en
-- jeu le 18/09 : texture restée noire, traits noirs). Une relecture du pixel
-- central vérifie le résultat ; s'il n'est pas blanc, on garde le repli.

local softLine = nil -- IMaterial, ou false si indisponible
local softLineError = nil
local buildQueued = false
local SOFT_SIZE = 64

-- Profil en tente : plein sur le tiers central, fondu linéaire jusqu'à zéro
-- aux bords. Avec une hauteur de trait = épaisseur + 2 px, chaque pixel de bord
-- échantillonne le fondu (un plateau plus large ne laissait rien à lisser).
local function profileAlpha(v)
    local d = math.abs(v - 0.5) * 2 -- 0 au centre, 1 au bord
    return math.Clamp((1 - d) * 1.5, 0, 1)
end

local function buildSoftLine()
    if not (GetRenderTargetEx and CreateMaterial and render and render.PushRenderTarget
        and cam and cam.Start2D) then
        softLineError = "moteur de rendu absent"
        return false
    end

    local ok, mat = pcall(function()
        -- Les TEXTUREFLAGS_* n'existent PAS en global dans GMod (vérifié en jeu
        -- le 18/09) : valeurs du SDK, CLAMPS = 0x4, CLAMPT = 0x8.
        local rt = GetRenderTargetEx("artillery_softline_rt", SOFT_SIZE, SOFT_SIZE, RT_SIZE_NO_CHANGE,
            MATERIAL_RT_DEPTH_NONE, 0x4 + 0x8, 0, IMAGE_FORMAT_BGRA8888)

        -- render.Clear n'écrit pas l'alpha d'une cible de rendu : chaque ligne est
        -- écrite telle quelle (couleur ET alpha) sous OverrideBlend(ONE, ZERO).
        render.PushRenderTarget(rt)
            render.OverrideAlphaWriteEnable(true, true)
            render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
            cam.Start2D()
                draw.NoTexture()
                for y = 0, SOFT_SIZE - 1 do
                    local a = profileAlpha((y + 0.5) / SOFT_SIZE)
                    surface.SetDrawColor(255, 255, 255, math.floor(a * 255 + 0.5))
                    surface.DrawRect(0, y, SOFT_SIZE, 1)
                end
            cam.End2D()
            render.OverrideBlend(false)
            render.OverrideAlphaWriteEnable(false)
        render.PopRenderTarget()

        -- Auto-vérification : le centre de la bande doit être blanc et opaque.
        if render.CapturePixels and render.ReadPixel then
            render.PushRenderTarget(rt)
                render.CapturePixels()
                local r, g, b = render.ReadPixel(SOFT_SIZE / 2, SOFT_SIZE / 2)
            render.PopRenderTarget()
            if not r or r < 200 or g < 200 or b < 200 then
                error(("texture non écrite (centre %s,%s,%s)"):format(tostring(r), tostring(g), tostring(b)), 0)
            end
        end

        return CreateMaterial("artillery_softline", "UnlitGeneric", {
            ["$basetexture"] = rt:GetName(),
            ["$translucent"] = "1",
            ["$vertexcolor"] = "1",
            ["$vertexalpha"] = "1",
        })
    end)

    if not ok then
        softLineError = tostring(mat)
        return false
    end
    if not mat or mat:IsError() then
        softLineError = "matériau en erreur"
        return false
    end
    return mat
end

-- Pour le diagnostic en jeu (artillery_computer_diag).
function UI.SoftLineStatus()
    if softLine then return "texture adoucie active" end
    if softLine == false then return "repli DrawLine : " .. (softLineError or "non fabriquée") end
    if buildQueued then return "fabrication au prochain rendu" end
    return "pas encore fabriquée (ouvrir la console d'abord)"
end

-- `build` : demander la fabrication si elle n'a pas eu lieu. Elle se fait au
-- prochain PostRender (contexte de rendu sûr) ; d'ici là, repli DrawLine.
function UI.SoftLineMaterial(build)
    local cfg = ArtilleryComputer.Config and ArtilleryComputer.Config.UI
    if cfg and cfg.SoftLines == false then return false end
    if softLine == nil and build and not buildQueued then
        buildQueued = true
        if hook and hook.Add then
            -- Abonné sans valeur de retour : PostRender est partagé.
            hook.Add("PostRender", "ArtilleryComputer.BuildSoftLine", function()
                hook.Remove("PostRender", "ArtilleryComputer.BuildSoftLine")
                softLine = buildSoftLine()
                buildQueued = false
            end)
        else
            softLine = buildSoftLine()
            buildQueued = false
        end
    end
    return softLine or false
end

-- Ligne orientée. Texture adoucie si disponible ; sinon des traits d'un pixel
-- contigus pour l'épaisseur, plus un trait de chaque côté au tiers de l'alpha.
function UI.Line(x1, y1, x2, y2, thickness, col)
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 0.5 then return end

    thickness = math.max(thickness or 1, 1)
    local alpha = col.a or 255

    local mat = UI.SoftLineMaterial(false)
    if mat then
        -- Hauteur = épaisseur + 2 px : ~1 px de fondu de chaque côté, échantillonné
        -- par les pixels de bord. Le trait déborde d'une demi-épaisseur à chaque
        -- bout pour que les segments d'un arc se recouvrent sans trou.
        surface.SetDrawColor(col.r, col.g, col.b, alpha)
        surface.SetMaterial(mat)
        surface.DrawTexturedRectRotated((x1 + x2) * 0.5, (y1 + y2) * 0.5,
            len + thickness, thickness + 2, math.deg(math.atan2(-dy, dx)))
        return
    end

    thickness = math.floor(thickness + 0.5)
    local nx, ny = -dy / len, dx / len -- normale unitaire

    local first = -math.floor((thickness - 1) / 2)
    surface.SetDrawColor(col.r, col.g, col.b, alpha)
    for i = first, first + thickness - 1 do
        surface.DrawLine(x1 + nx * i, y1 + ny * i, x2 + nx * i, y2 + ny * i)
    end

    surface.SetDrawColor(col.r, col.g, col.b, alpha * 0.33)
    local lo, hi = first - 1, first + thickness
    surface.DrawLine(x1 + nx * lo, y1 + ny * lo, x2 + nx * lo, y2 + ny * lo)
    surface.DrawLine(x1 + nx * hi, y1 + ny * hi, x2 + nx * hi, y2 + ny * hi)
end

-- Suit une courbe paramétrée par l'angle et trace segment par segment.
local function stroke(cx, cy, rx, ry, a0, a1, steps, col, thickness)
    -- Sans texture adoucie, un trait fin reste un DrawLine brut (le plus net).
    local thin = (thickness or 1) <= 1 and not UI.SoftLineMaterial(false)
    if thin then setColor(col) end

    local px, py
    for i = 0, steps do
        local a = a0 + (a1 - a0) * (i / steps)
        local x, y = cx + math.cos(a) * rx, cy - math.sin(a) * ry
        if px then
            if thin then surface.DrawLine(px, py, x, y)
            else UI.Line(px, py, x, y, thickness, col) end
        end
        px, py = x, y
    end
end

-- Ellipse complète en fil de fer (rx == ry donne un cercle).
function UI.Circle(cx, cy, rx, ry, col, thickness)
    ry = ry or rx
    local rmax = math.max(rx, ry)
    if rmax < 1 then return end

    -- On boucle sur un tour complet : le dernier point retombe exactement sur le
    -- premier, donc pas de fente résiduelle à la fermeture.
    stroke(cx, cy, rx, ry, 0, TAU, segmentsFor(rmax), col, thickness)
end

-- Arc en fil de fer. Angles en degrés « monde » (0 = +X, sens trigonométrique).
function UI.Arc(cx, cy, rx, ry, startDeg, endDeg, col, thickness)
    ry = ry or rx
    local rmax = math.max(rx, ry)
    if rmax < 1 then return end
    if endDeg < startDeg then startDeg, endDeg = endDeg, startDeg end

    local span = endDeg - startDeg
    if span <= 0 then return end

    stroke(cx, cy, rx, ry, math.rad(startDeg), math.rad(endDeg),
        math.max(segmentsFor(rmax, span), 2), col, thickness)
end

-- surface.DrawPoly exige un enroulement horaire à l'écran. On corrige au besoin
-- SANS déplacer le premier sommet : DrawPoly est un éventail de triangles ancré
-- dessus, et un secteur de plus de 180° déborderait si l'apex changeait de place.
function UI.DrawPolyCW(poly, col, material)
    local n = #poly
    if n < 3 then return end

    local area = 0
    for i = 1, n do
        local a, b = poly[i], poly[(i % n) + 1]
        area = area + (a.x * b.y - b.x * a.y)
    end

    if area < 0 then
        local i, j = 2, n
        while i < j do
            poly[i], poly[j] = poly[j], poly[i]
            i, j = i + 1, j - 1
        end
    end

    setColor(col)
    -- Avec un matériau, chaque sommet porte ses u, v (vue aérienne découpée).
    if material then surface.SetMaterial(material) else draw.NoTexture() end
    surface.DrawPoly(poly)
end

-- Secteur plein (camembert) entre deux azimuts monde. Sommet en premier : c'est
-- l'ancre de l'éventail de triangles, et elle doit le rester.
function UI.Sector(cx, cy, rx, ry, startDeg, endDeg, col)
    ry = ry or rx
    local rmax = math.max(rx, ry)
    if rmax < 1 then return end
    if endDeg < startDeg then startDeg, endDeg = endDeg, startDeg end

    local span = math.min(endDeg - startDeg, 360)
    if span <= 0 then return end

    local steps = math.max(segmentsFor(rmax, span), 2)
    local poly = { { x = cx, y = cy } }

    for i = 0, steps do
        local a = math.rad(startDeg + (span * (i / steps)))
        poly[#poly + 1] = { x = cx + math.cos(a) * rx, y = cy - math.sin(a) * ry }
    end

    UI.DrawPolyCW(poly, col)
end

-- Disque plein (marqueurs).
function UI.Disc(cx, cy, rx, ry, col)
    ry = ry or rx
    local rmax = math.max(rx, ry)
    if rmax < 1 then return end

    local steps = segmentsFor(rmax)
    local poly = {}
    for i = 0, steps - 1 do
        local a = (i / steps) * TAU
        poly[#poly + 1] = { x = cx + math.cos(a) * rx, y = cy - math.sin(a) * ry }
    end

    UI.DrawPolyCW(poly, col)
end

-- Réticule d'impact (purement écran : toujours rond).
function UI.Crosshair(cx, cy, size, col, thickness)
    local gap = size * 0.35
    UI.Line(cx - size, cy, cx - gap, cy, thickness, col)
    UI.Line(cx + gap, cy, cx + size, cy, thickness, col)
    UI.Line(cx, cy - size, cx, cy - gap, thickness, col)
    UI.Line(cx, cy + gap, cx, cy + size, thickness, col)
    UI.Circle(cx, cy, gap, gap, col, thickness)
end

-- Format ---------------------------------------------------------------------

-- Palier « rond » immédiatement supérieur ou égal à v (1/2/2.5/5 x 10^n).
function UI.NiceCeil(v)
    if not v or v <= 0 then return 1 end

    local exp = math.floor(math.log10(v))
    local pow = 10 ^ exp
    local mant = v / pow

    local nice
    if mant <= 1 then nice = 1
    elseif mant <= 2 then nice = 2
    elseif mant <= 2.5 then nice = 2.5
    elseif mant <= 5 then nice = 5
    else nice = 10 end

    return nice * pow
end

-- Palier « rond » immédiatement inférieur ou égal à v.
function UI.NiceFloor(v)
    if not v or v <= 0 then return 1 end

    local exp = math.floor(math.log10(v))
    local pow = 10 ^ exp
    local mant = v / pow

    local nice
    if mant >= 5 then nice = 5
    elseif mant >= 2.5 then nice = 2.5
    elseif mant >= 2 then nice = 2
    else nice = 1 end

    return nice * pow
end

-- Azimut affiché : toujours 0..359 avec 3 chiffres, à la mode militaire.
function UI.FormatAzimuth(deg)
    return string.format("%03d", math.floor((deg % 360) + 0.5) % 360)
end

-- Azimut relatif signé (« +25° » / « -12° »).
function UI.FormatRelative(deg)
    local v = math.Round(deg)
    return (v > 0 and "+" or "") .. v .. "°"
end

