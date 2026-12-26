-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/artillery_computer/client/cl_map_panel.lua
--[[ Calculateur d'Artillerie — carte tactique (ArtilleryMapPanel).

     Panneau autonome depuis le 10/11 : il n'hérite plus de LimuleMapPanel (ancienne lib v2). Le calibrage
     (SetMapMaterial, SetWorldBounds, SetUVBounds) et la projection (WorldToScreen, ScreenToWorld) sont ici,
     avec les mêmes formules. Couleurs et polices viennent de K.Sync() (LimuleLib v3, lues à chaque image).
     Les tracés, eux, n'ont pas changé :
       · affichage passif de la carte/grille : aucune désignation, aucun zoom
         ni déplacement directement à la souris dans la grille tactique
       · overlay de conduite de tir volontairement épuré (secteur rempli plutôt
         qu'une forêt de rayons ; densité réglable dans sh_config.lua)
       · repli « grille tactique » quand la map courante n'est pas calibrée

     Le zoom passe uniquement par GetMapRect() : toute la projection en dépend. ]]

local PANEL = {}

local ZOOM_MIN, ZOOM_MAX = 1, 10
local ZOOM_STEP = 1.25

-- Cycle de vie ---------------------------------------------------------------

function PANEL:Init()
    -- Valeurs neutres tant que la console n'a rien calibré : le panneau reste peignable.
    self.MapMaterial = nil
    self.WorldMin = Vector(-1, -1, 0)
    self.WorldMax = Vector(1, 1, 0)
    self.UVMinX, self.UVMinY = 0, 0
    self.UVMaxX, self.UVMaxY = 1, 1

    self.Zoom = 1
    self.PanX, self.PanY = 0, 0

    self.GunPos   = nil
    self.MaxRange = 0
    self.BaseYaw  = 0
    self.MinYaw   = -180
    self.MaxYaw   = 180
    self.Is360    = true

    self.Solution  = nil   -- { azimuth, distUnits, elevation, valid }
    self.HoverRing = nil   -- distance survolée dans l'abaque, en mètres
    self.GridMode  = false -- true = pas d'image de carte, grille locale

    -- La carte est volontairement en lecture seule : le réglage du tir se fait
    -- exclusivement avec les contrôles de la colonne gauche.
    self:SetMouseInputEnabled(false)
end

-- Calibrage (fourni par la console) -------------------------------------------

function PANEL:SetMapMaterial(matPath)
    self.MapMaterial = Material(matPath)
end

function PANEL:SetWorldBounds(min, max)
    self.WorldMin = min
    self.WorldMax = max
end

function PANEL:SetUVBounds(u1, v1, u2, v2)
    self.UVMinX, self.UVMinY = u1, v1
    self.UVMaxX, self.UVMaxY = u2, v2
end

-- Projection monde -> panneau (X et Y remappés séparément : le calibrage n'est pas isotrope).
function PANEL:WorldToScreen(pos)
    local mx, my, mw, mh = self:GetMapRect()
    local pctX = math.Remap(pos.x, self.WorldMin.x, self.WorldMax.x, 0, 1)
    local pctY = math.Remap(pos.y, self.WorldMax.y, self.WorldMin.y, 0, 1)
    local u = self.UVMinX + (pctX * (self.UVMaxX - self.UVMinX))
    local v = self.UVMinY + (pctY * (self.UVMaxY - self.UVMinY))
    return mx + (u * mw), my + (v * mh)
end

-- Projection inverse, ou nil hors de la zone jouable de la carte.
function PANEL:ScreenToWorld(sx, sy)
    local mx, my, mw, mh = self:GetMapRect()
    if sx < mx or sx > mx + mw or sy < my or sy > my + mh then return nil end

    local nx = (sx - mx) / mw
    local ny = (sy - my) / mh
    if nx < self.UVMinX or nx > self.UVMaxX or ny < self.UVMinY or ny > self.UVMaxY then return nil end

    local pctX = (nx - self.UVMinX) / (self.UVMaxX - self.UVMinX)
    local pctY = (ny - self.UVMinY) / (self.UVMaxY - self.UVMinY)

    return Vector(
        Lerp(pctX, self.WorldMin.x, self.WorldMax.x),
        Lerp(pctY, self.WorldMax.y, self.WorldMin.y),
        0
    )
end

-- Renseigné par la console à l'ouverture.
function PANEL:SetupGun(gunPos, maxRange, baseYaw, minYaw, maxYaw, is360)
    self.GunPos   = gunPos
    self.MaxRange = maxRange or 0
    self.BaseYaw  = baseYaw or 0
    self.MinYaw   = minYaw or -180
    self.MaxYaw   = maxYaw or 180
    self.Is360    = is360 and true or false
end

function PANEL:SetGridMode(enabled)
    self.GridMode = enabled and true or false
end

-- Vue aérienne de la map sous l'overlay (cl_aerial.lua) : zone = le repère de
-- la grille, trois portées autour de la pièce, rognée aux bornes du monde.
function PANEL:SetAerial(enabled)
    self.AerialOn = enabled and true or false
end

function PANEL:GetAerialImage()
    local Aerial = ArtilleryComputer.Aerial
    if not (self.AerialOn and Aerial and self.GunPos and self.MaxRange > 0) then return nil end
    return Aerial.Get(self.GunPos, self.MaxRange * 3, self.GunPos)
end

-- Zoom & déplacement ---------------------------------------------------------

-- Rect de la carte, décalé/agrandi par le zoom : toute la projection en dépend.
function PANEL:GetMapRect()
    local w, h = self:GetWide(), self:GetTall()
    local size = math.min(w, h) * self.Zoom
    return (w - size) * 0.5 + self.PanX, (h - size) * 0.5 + self.PanY, size, size
end

-- Garde le centre du panneau à l'intérieur de la carte.
function PANEL:ClampPan()
    local size = math.min(self:GetWide(), self:GetTall()) * self.Zoom
    self.PanX = math.Clamp(self.PanX, -size * 0.5, size * 0.5)
    self.PanY = math.Clamp(self.PanY, -size * 0.5, size * 0.5)
end

-- Centre la vue sur un point du monde (zoom optionnel).
function PANEL:FocusOn(worldPos, zoom)
    if not worldPos then return end
    if zoom then self.Zoom = math.Clamp(zoom, ZOOM_MIN, ZOOM_MAX) end

    local w, h = self:GetWide(), self:GetTall()
    local size = math.min(w, h) * self.Zoom

    local pctX = math.Remap(worldPos.x, self.WorldMin.x, self.WorldMax.x, 0, 1)
    local pctY = math.Remap(worldPos.y, self.WorldMax.y, self.WorldMin.y, 0, 1)
    local u = self.UVMinX + pctX * (self.UVMaxX - self.UVMinX)
    local v = self.UVMinY + pctY * (self.UVMaxY - self.UVMinY)

    self.PanX = size * (0.5 - u)
    self.PanY = size * (0.5 - v)
    self:ClampPan()
end

-- Boîte englobante de l'enveloppe de tir, en unités monde : sommet du secteur
-- (le canon) plus l'arc échantillonné. Pour un canon panoramique c'est le disque.
function PANEL:GetEnvelopeBounds()
    local gp = self.GunPos
    if not gp then return 0, 0, 0, 0 end

    local r = math.max(self.MaxRange, 0)

    local a0, a1 = self.MinYaw, self.MaxYaw
    if self.Is360 then a0, a1 = 0, 360 end
    if a1 < a0 then a0, a1 = a1, a0 end

    local minX, maxX = gp.x, gp.x
    local minY, maxY = gp.y, gp.y

    local steps = math.Clamp(math.ceil((a1 - a0) / 5), 4, 96)
    for i = 0, steps do
        local a = math.rad(a0 + (a1 - a0) * (i / steps))
        local x, y = gp.x + math.cos(a) * r, gp.y + math.sin(a) * r
        minX, maxX = math.min(minX, x), math.max(maxX, x)
        minY, maxY = math.min(minY, y), math.max(maxY, y)
    end

    return minX, minY, maxX, maxY
end

-- Recadrage automatique : le premier cadrage part avant que la fenêtre ait fini
-- sa mise en page (constaté en jeu le 18/09 : secteur coupé au bord). Tant que
-- le joueur n'a pas zoomé lui-même, chaque changement de taille recadre.
function PANEL:PerformLayout(w, h)
    if self.AutoFit ~= false and w > 0 and h > 0 and (w ~= self.FitW or h ~= self.FitH) then
        self:FitToGun()
    end
end

-- Cadre l'enveloppe de tir : sur une pièce à secteur limité on centre le SECTEUR,
-- pas la pièce, sinon les trois quarts de la carte restent vides.
function PANEL:FitToGun()
    self.AutoFit = true
    self.FitW, self.FitH = self:GetWide(), self:GetTall()
    if not self.GunPos or self.MaxRange <= 0 then return end

    local w, h = self:GetWide(), self:GetTall()
    local panelSize = math.min(w, h)
    if panelSize <= 0 then return end

    local playableW = self.UVMaxX - self.UVMinX
    local worldW = self.WorldMax.x - self.WorldMin.x
    if playableW <= 0 or worldW <= 0 then return end

    local minX, minY, maxX, maxY = self:GetEnvelopeBounds()
    local spanX, spanY = maxX - minX, maxY - minY
    if spanX <= 0 and spanY <= 0 then return end

    -- Échelles px/unité à zoom 1 : une par axe, le calibrage n'est pas isotrope.
    local spanUVY = self.UVMaxY - self.UVMinY
    local worldH = self.WorldMax.y - self.WorldMin.y
    if spanUVY <= 0 or worldH <= 0 then return end

    local scaleX1 = (panelSize * playableW) / worldW
    local scaleY1 = (panelSize * spanUVY) / worldH

    -- Chaque axe borne le zoom par SON côté du panneau : l'enveloppe remplit le
    -- cadre à 90 % en largeur ET en hauteur, au lieu de 80 % du petit côté.
    local wanted = ZOOM_MAX
    if spanX > 0 then wanted = math.min(wanted, (w * 0.90) / (spanX * scaleX1)) end
    if spanY > 0 then wanted = math.min(wanted, (h * 0.90) / (spanY * scaleY1)) end
    if wanted ~= wanted or wanted <= 0 then return end

    local focus = Vector((minX + maxX) * 0.5, (minY + maxY) * 0.5, self.GunPos.z)
    self:FocusOn(focus, math.Clamp(wanted, ZOOM_MIN, ZOOM_MAX))
end

-- Zoome en gardant fixe le point situé sous (ax, ay), en coordonnées panneau.
-- Sans ancre : le centre du panneau — c'est ce qu'attendent les boutons + / −,
-- dont le curseur se trouve dans la barre d'outils, hors de la carte.
function PANEL:ZoomBy(delta, ax, ay)
    local w, h = self:GetWide(), self:GetTall()
    if w <= 0 or h <= 0 then return end

    ax = ax or (w * 0.5)
    ay = ay or (h * 0.5)

    local rx, ry, rw, rh = self:GetMapRect()
    if rw <= 0 or rh <= 0 then return end

    local u, v = (ax - rx) / rw, (ay - ry) / rh
    local newZoom = math.Clamp(self.Zoom * (delta > 0 and ZOOM_STEP or 1 / ZOOM_STEP), ZOOM_MIN, ZOOM_MAX)
    if newZoom == self.Zoom then return end

    self.AutoFit = false -- le joueur a choisi son cadrage : on ne le reprend plus
    self.Zoom = newZoom

    local size = math.min(w, h) * self.Zoom
    self.PanX = ax - (u * size) - (w - size) * 0.5
    self.PanY = ay - (v * size) - (h - size) * 0.5
    self:ClampPan()
end

-- La grille tactique est un affichage uniquement (SetMouseInputEnabled(false) dans Init) : les valeurs de
-- cible sont pilotées par la traverse, l'élévation et la table de tir, dans la colonne gauche.

-- Rendu ----------------------------------------------------------------------

-- Échelles courantes en pixels par unité source, une par axe : le calibrage
-- d'une carte n'est pas isotrope, et WorldToScreen remappe X et Y séparément.
-- Toute la géométrie de l'overlay doit passer par ces deux facteurs, sinon elle
-- ne coïncide plus avec ce que le clic du joueur reprojette.
function PANEL:GetScaleXY()
    local _, _, mw, mh = self:GetMapRect()

    local spanX = self.UVMaxX - self.UVMinX
    local spanY = self.UVMaxY - self.UVMinY
    local worldW = self.WorldMax.x - self.WorldMin.x
    local worldH = self.WorldMax.y - self.WorldMin.y

    if worldW <= 0 or worldH <= 0 then return 0, 0 end
    return (mw * spanX) / worldW, (mh * spanY) / worldH
end

-- Échelle horizontale seule (échelle graphique, pas de la grille).
function PANEL:GetScale()
    local sx = self:GetScaleXY()
    return sx
end

-- Grille de repli (map non calibrée) : maillage régulier en mètres.
function PANEL:PaintGrid(w, h)
    local C = ArtilleryComputer.UI.Colors
    local cfg = ArtilleryComputer.Config.UI or {}
    if cfg.ShowGrid == false then return end

    local B = ArtilleryComputer.Ballistics
    local sx, sy = self:GetScaleXY()
    if sx <= 0 or sy <= 0 or not self.GunPos then return end

    -- Un carreau tous les « pas ronds » de mètres, ~10 carreaux à l'écran.
    local metersAcross = (math.min(w, h) / sx) * B.MetersPerUnit
    local stepM = ArtilleryComputer.UI.NiceCeil(metersAcross / 10)
    local stepU = B.ToUnits(stepM)

    -- La maille est carrée dans le monde, donc rectangulaire à l'écran.
    local stepPxX, stepPxY = stepU * sx, stepU * sy
    if stepPxX < 8 or stepPxY < 8 then return end

    local cx, cy = self:WorldToScreen(self.GunPos)

    surface.SetDrawColor(C.Grid.r, C.Grid.g, C.Grid.b, C.Grid.a)

    local first = cx - math.floor(cx / stepPxX) * stepPxX
    for x = first, w, stepPxX do surface.DrawLine(x, 0, x, h) end

    first = cy - math.floor(cy / stepPxY) * stepPxY
    for y = first, h, stepPxY do surface.DrawLine(0, y, w, y) end
end

-- Enveloppe de tir (secteur, ou disque d'un canon panoramique) en polygone
-- écran, chaque sommet avec ses u, v dans l'image aérienne. Sommet = la pièce.
function PANEL:EnvelopePoly(img)
    local gp, r = self.GunPos, self.MaxRange
    local a0, a1 = self.MinYaw, self.MaxYaw
    if self.Is360 then a0, a1 = 0, 360 end
    if a1 < a0 then a0, a1 = a1, a0 end
    local span = math.min(a1 - a0, 360)

    local sizeX, sizeY = img.max.x - img.min.x, img.max.y - img.min.y
    local function vertex(wx, wy)
        local x, y = self:WorldToScreen(Vector(wx, wy, 0))
        return { x = x, y = y, u = (wx - img.min.x) / sizeX, v = (img.max.y - wy) / sizeY }
    end

    local poly = { vertex(gp.x, gp.y) }
    local steps = math.max(math.ceil(span / 3), 2)
    for i = 0, steps do
        local a = math.rad(a0 + span * (i / steps))
        poly[#poly + 1] = vertex(gp.x + math.cos(a) * r, gp.y + math.sin(a) * r)
    end
    return poly
end

-- Vue aérienne : l'image couvre sa zone monde, placée par WorldToScreen comme
-- tout l'overlay. Un voile couleur de fond garde les traits lisibles ; en mode
-- « secteur éclairé », l'enveloppe de tir est redessinée par-dessus presque
-- sans voile : le terrain utile ressort, le reste s'efface.
function PANEL:PaintAerial(img, w, h)
    local UI = ArtilleryComputer.UI
    local C = UI.Colors
    local cfg = ArtilleryComputer.Config.UI or {}
    local mx, my, mw, mh = self:GetMapRect()
    local mat = ArtilleryComputer.Aerial.Material(self.AerialStyle or cfg.AerialStyle)

    surface.SetDrawColor(C.MapVoid.r, C.MapVoid.g, C.MapVoid.b, C.MapVoid.a)
    surface.DrawRect(mx, my, mw, mh)

    local x0, y0 = self:WorldToScreen(Vector(img.min.x, img.max.y, 0))
    local x1, y1 = self:WorldToScreen(Vector(img.max.x, img.min.y, 0))
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x0, y0, x1 - x0, y1 - y0)

    local function veil(amount)
        return Color(C.MapBg.r, C.MapBg.g, C.MapBg.b, math.Round(255 * math.Clamp(tonumber(amount) or 0, 0, 1)))
    end

    local veilOut = veil(self.AerialVeil or cfg.AerialVeil or 0.35)
    if veilOut.a > 0 then
        surface.SetDrawColor(veilOut.r, veilOut.g, veilOut.b, veilOut.a)
        surface.DrawRect(0, 0, w, h)
    end

    local spotlight = self.AerialSpotlight
    if spotlight == nil then spotlight = cfg.AerialSpotlight ~= false end
    if spotlight and self.GunPos and self.MaxRange > 0 then
        local poly = self:EnvelopePoly(img)
        UI.DrawPolyCW(poly, color_white, mat)
        local veilIn = veil(self.AerialSectorVeil or cfg.AerialSectorVeil or 0.1)
        if veilIn.a > 0 then UI.DrawPolyCW(poly, veilIn) end
        return true
    end
    return false
end

-- Réserve les cartouches au pixel près : cible prioritaire, puis graduations.
-- Une étiquette secondaire sans place est omise ; sa courbe reste visible.
function PANEL:PlaceMapLabel(text, font, x, y, w, h, clampToPanel)
    local UI = ArtilleryComputer.UI
    surface.SetFont(font)
    local tw, th = surface.GetTextSize(text)
    local pad, inset = UI.Px(5), UI.Px(10)
    local bw, bh = tw + pad * 2, th + pad * 2
    if bw > w - inset * 2 or bh > h - inset * 2 then return nil end
    local bx, by = x - bw / 2, y - bh
    if clampToPanel then
        bx = math.Clamp(bx, inset, w - bw - inset)
        by = math.Clamp(by, inset, h - bh - inset)
    elseif bx < inset or by < inset or bx + bw > w - inset or by + bh > h - inset then
        return nil
    end
    self.LabelRects = self.LabelRects or {}
    for _, r in ipairs(self.LabelRects) do
        if bx < r.x + r.w + pad and bx + bw + pad > r.x
            and by < r.y + r.h + pad and by + bh + pad > r.y then return nil end
    end
    local rect = { x = bx, y = by, w = bw, h = bh, text = text, font = font }
    self.LabelRects[#self.LabelRects + 1] = rect
    return rect
end

function PANEL:DrawMapLabel(rect, col)
    if not rect then return end
    local UI = ArtilleryComputer.UI
    local fond = UI.Colors.Shell
    surface.SetDrawColor(fond.r, fond.g, fond.b, fond.a or 255)
    surface.DrawRect(rect.x, rect.y, rect.w, rect.h)
    local V = UI.V3()
    if V then
        -- centré à l'œil dans son cartouche (Manrope pose le texte bas dans sa ligne)
        V.TextMid(rect.text, rect.font, rect.x + rect.w / 2, rect.y + rect.h / 2, col, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText(rect.text, rect.font, rect.x + rect.w / 2, rect.y + rect.h / 2,
            col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function PANEL:PrepareMapLabels(w, h, cx, cy, sx, sy)
    local UI = ArtilleryComputer.UI
    local B = ArtilleryComputer.Ballistics
    local cfg = ArtilleryComputer.Config.UI or {}
    self.LabelRects = {}
    self.SolutionLabel, self.RayLabel = nil, nil
    if cfg.ShowCompass ~= false then
        self.LabelRects[#self.LabelRects + 1] = { x = w - UI.Px(48), y = 0, w = UI.Px(48), h = UI.Px(58) }
    end
    if cfg.ShowScaleBar ~= false then
        self.LabelRects[#self.LabelRects + 1] = { x = 0, y = h - UI.Px(40), w = w * 0.3, h = UI.Px(40) }
    end
    self.LabelRects[#self.LabelRects + 1] = { x = w - UI.Px(60), y = h - UI.Px(28), w = UI.Px(60), h = UI.Px(28) }
    self.LabelRects[#self.LabelRects + 1] = { x = cx - UI.Px(14), y = cy - UI.Px(14), w = UI.Px(28), h = UI.Px(28) }

    local sol = self.Solution
    if not sol then return end

    local rad = math.rad(sol.azimuth)
    local cosA, sinA = math.cos(rad), math.sin(rad)
    local tx, ty = cx + cosA * sol.distUnits * sx, cy - sinA * sol.distUnits * sy
    local size = UI.Px(17)
    self.LabelRects[#self.LabelRects + 1] = { x = tx - size, y = ty - size, w = size * 2, h = size * 2 }

    -- Les valeurs de la solution se lisent dans les tuiles de la console : la
    -- carte ne les répète que si on le demande (Config.UI.ShowSolutionLabels).
    if cfg.ShowSolutionLabels ~= true then return end

    -- Étiquette d'azimut : au bout de la ligne de traverse, juste hors de
    -- l'anneau de portée maximale (comme les butées du secteur).
    local reach = math.max(self.MaxRange, sol.distUnits)
    local ex, ey = cx + cosA * reach * sx, cy - sinA * reach * sy
    local dx, dy = ex - cx, ey - cy
    local len = math.sqrt(dx * dx + dy * dy)
    if len > 0.5 then
        local margin = UI.Px(12)
        ex, ey = ex + dx / len * margin, ey + dy / len * margin
    end
    local aziText = self.Is360 and (UI.FormatAzimuth(sol.azimuth) .. "°")
        or UI.FormatRelative(math.NormalizeAngle(sol.azimuth - self.BaseYaw))
    if ex >= 0 and ex <= w and ey >= 0 and ey <= h then
        self.RayLabel = self:PlaceMapLabel(aziText, UI.Fonts.Small, ex, ey + UI.Px(9), w, h, true)
    end

    -- Étiquette d'élévation : posée SUR le cercle, décalée de l'axe de tir
    -- pour ne pas couvrir le point d'impact ; repli au-dessus de celui-ci.
    local text = string.format("%.1f°   ·   %d m", sol.elevation, math.Round(B.ToMeters(sol.distUnits)))
    for _, off in ipairs({ 24, -24, 42, -42 }) do
        local a = sol.azimuth + off
        if self.Is360 or (a >= self.MinYaw and a <= self.MaxYaw) then
            local r2 = math.rad(a)
            local lx, ly = cx + math.cos(r2) * sol.distUnits * sx, cy - math.sin(r2) * sol.distUnits * sy
            if lx >= 0 and lx <= w and ly >= 0 and ly <= h then
                self.SolutionLabel = self:PlaceMapLabel(text, UI.Fonts.Small, lx, ly + UI.Px(9), w, h, false)
                if self.SolutionLabel then break end
            end
        end
    end
    if not self.SolutionLabel and tx >= 0 and tx <= w and ty >= 0 and ty <= h then
        self.SolutionLabel = self:PlaceMapLabel(text, UI.Fonts.Small, tx, ty - UI.Px(22), w, h, true)
    end
end

-- Anneaux limités au secteur ; leurs étiquettes évitent les éléments prioritaires.
function PANEL:PaintRings(cx, cy, sx, sy, w, h)
    local UI = ArtilleryComputer.UI
    local C = UI.Colors
    local B = ArtilleryComputer.Ballistics
    local cfg = ArtilleryComputer.Config.UI or {}

    local maxMeters = B.ToMeters(self.MaxRange)
    local ringCount = math.max(tonumber(cfg.RangeRings) or 0, 0)
    local sectorMode = (not self.Is360) and (cfg.ShowSector ~= false)

    local function curve(distUnits, col, thickness)
        local rx, ry = distUnits * sx, distUnits * sy
        if sectorMode then
            UI.Arc(cx, cy, rx, ry, self.MinYaw, self.MaxYaw, col, thickness)
        else
            UI.Circle(cx, cy, rx, ry, col, thickness)
        end
    end

    -- Étiquettes échelonnées sur l'axe du châssis : une seule règle graduée,
    -- au lieu d'une étiquette qui flotte au sommet de chaque cercle.
    local labelRad = math.rad(self.BaseYaw)
    local labelCos, labelSin = math.cos(labelRad), math.sin(labelRad)

    local function label(distUnits, text, col)
        local lx = cx + labelCos * distUnits * sx
        local ly = cy - labelSin * distUnits * sy
        if lx < 0 or lx > w or ly < 0 or ly > h then return end

        local rect = self:PlaceMapLabel(text, UI.Fonts.Micro, lx, ly - UI.Px(6), w, h, false)
        self:DrawMapLabel(rect, col)
    end

    if ringCount > 0 and maxMeters > 0 then
        local stepM = UI.NiceCeil(maxMeters / ringCount)
        local distM = stepM

        while distM < maxMeters - 0.5 do
            local distU = B.ToUnits(distM)
            local rx, ry = distU * sx, distU * sy
            -- Hors champ : rien à dessiner.
            if math.max(rx, ry) > 2 and (cx - rx) < w and (cx + rx) > 0 and (cy - ry) < h and (cy + ry) > 0 then
                curve(distU, C.Ring, 1)
                if not self.HoverRing or math.abs(self.HoverRing - distM) > 0.5 then
                    label(distU, math.Round(distM) .. " m", C.TextDim)
                end
            end
            distM = distM + stepM
        end
    end

    -- Portée maximale : en mode secteur, l'arc est déjà tracé par PaintSector,
    -- on ne pose que l'étiquette pour ne pas superposer deux courbes identiques.
    if math.max(self.MaxRange * sx, self.MaxRange * sy) > 2 then
        if not sectorMode then UI.Circle(cx, cy, self.MaxRange * sx, self.MaxRange * sy, C.RingMax, 2) end
        label(self.MaxRange, "MAX. " .. math.Round(maxMeters) .. " m", C.Warn)
    end

    -- Anneau survolé dans l'abaque : le seul tracé « vif » de la carte.
    if self.HoverRing then
        local distU = B.ToUnits(self.HoverRing)
        if math.max(distU * sx, distU * sy) > 2 then
            curve(distU, C.RingHover, 2)
            label(distU, math.Round(self.HoverRing) .. " m", C.RingHover)
        end
    end
end

-- Secteur de tir : un aplat + son arc remplacent la douzaine de rayons d'avant.
function PANEL:PaintSector(cx, cy, sx, sy, w, h)
    local UI = ArtilleryComputer.UI
    local C = UI.Colors
    local cfg = ArtilleryComputer.Config.UI or {}

    local rx, ry = self.MaxRange * sx, self.MaxRange * sy
    if math.max(rx, ry) < 2 then return end

    -- Étiquette d'azimut, posée juste EN DEHORS de l'anneau de portée : les
    -- distances s'échelonnent à l'intérieur, les angles restent au pourtour.
    local margin = ArtilleryComputer.UI.Space(12)
    local function edgeLabel(angleDeg, label, col)
        if not label then return end

        local rad = math.rad(angleDeg)
        local ex, ey = cx + math.cos(rad) * rx, cy - math.sin(rad) * ry

        -- Décalage de `margin` pixels vers l'extérieur, dans l'espace écran.
        local dx, dy = ex - cx, ey - cy
        local len = math.sqrt(dx * dx + dy * dy)
        if len > 0.5 then
            ex, ey = ex + (dx / len) * margin, ey + (dy / len) * margin
        end

        if ex < margin or ex > w - margin or ey < margin or ey > h - margin then return end

        local rect = self:PlaceMapLabel(label, UI.Fonts.Micro, ex, ey, w, h, false)
        self:DrawMapLabel(rect, col or C.RingLabel)
    end

    local function ray(angleDeg, col, thickness, label, labelCol)
        local rad = math.rad(angleDeg)
        UI.Line(cx, cy, cx + math.cos(rad) * rx, cy - math.sin(rad) * ry, thickness, col)
        edgeLabel(angleDeg, label, labelCol or col)
    end

    if self.Is360 then
        -- Canon panoramique : quelques rayons cardinaux, pas plus.
        local rays = math.Clamp(math.floor(tonumber(cfg.AzimuthRays) or 0), 0, 12)
        if rays <= 0 then return end

        local stepDeg = 360 / rays
        for i = 0, rays - 1 do
            local a = self.BaseYaw + (i * stepDeg)
            local isFront = (i == 0)

            -- Le rayon avant ne porte pas d'étiquette : c'est l'axe, et il porte
            -- déjà la règle des distances (sinon les deux se chevauchent).
            ray(a,
                isFront and C.Axis or C.Sector,
                isFront and 2 or 1,
                (not isFront) and (UI.FormatAzimuth(a) .. "°") or nil,
                C.RingLabel)
        end
        return
    end

    -- L'aplat et son arc suffisent à lire la traverse : on ne trace AUCUN rayon
    -- de bornage. Seul l'axe du châssis reste, plus l'étiquette des deux butées.
    if cfg.ShowSector ~= false then
        -- Sur la vue aérienne éclairée, l'aplat teinterait le terrain qu'on
        -- veut justement voir : le liseré suffit.
        if not self.AerialLit then
            UI.Sector(cx, cy, rx, ry, self.MinYaw, self.MaxYaw, C.Sector)
        end
        UI.Arc(cx, cy, rx, ry, self.MinYaw, self.MaxYaw, C.SectorEdge, 2)
        -- Les deux bords droits de l'aplat (un polygone, forcément crénelé)
        -- reçoivent le même liseré adouci que l'arc.
        for _, edge in ipairs({ self.MinYaw, self.MaxYaw }) do
            local rad = math.rad(edge)
            UI.Line(cx, cy, cx + math.cos(rad) * rx, cy - math.sin(rad) * ry, 1, C.SectorEdge)
        end
        edgeLabel(self.MinYaw, UI.FormatRelative(self.MinYaw - self.BaseYaw))
        edgeLabel(self.MaxYaw, UI.FormatRelative(self.MaxYaw - self.BaseYaw))
    else
        -- Sans aplat, il faut bien matérialiser les butées.
        ray(self.MinYaw, C.SectorEdge, 1, UI.FormatRelative(self.MinYaw - self.BaseYaw), C.RingLabel)
        ray(self.MaxYaw, C.SectorEdge, 1, UI.FormatRelative(self.MaxYaw - self.BaseYaw), C.RingLabel)
    end

    ray(self.BaseYaw, C.Axis, 2)
end

-- La solution, lue comme un servant la règle : une LIGNE pour la traverse
-- (l'axe de tir, du canon à la portée maximale) et un CERCLE pour l'élévation
-- (l'anneau à la distance atteinte). Leur point de rencontre est l'impact,
-- avec sa gerbe de dispersion.
function PANEL:PaintSolution(cx, cy, sx, sy, w, h)
    local UI = ArtilleryComputer.UI
    local C = UI.Colors
    local cfg = ArtilleryComputer.Config.UI or {}

    local sol = self.Solution
    if not sol then return end

    local rad = math.rad(sol.azimuth)
    local cosA, sinA = math.cos(rad), math.sin(rad)
    local tx = cx + cosA * sol.distUnits * sx
    local ty = cy - sinA * sol.distUnits * sy

    local aimCol = sol.valid and C.Aim or C.Bad
    local lineCol = sol.valid and C.AimLine or C.BadLine
    local sectorMode = (not self.Is360) and (cfg.ShowSector ~= false)

    -- 1. Ligne de traverse.
    local reach = math.max(self.MaxRange, sol.distUnits)
    UI.Line(cx, cy, cx + cosA * reach * sx, cy - sinA * reach * sy, 1, lineCol)

    -- 2. Cercle d'élévation, limité au secteur d'une pièce à traverse bornée.
    local rx, ry = sol.distUnits * sx, sol.distUnits * sy
    if math.max(rx, ry) > 2 then
        if sectorMode then
            UI.Arc(cx, cy, rx, ry, self.MinYaw, self.MaxYaw, aimCol, 2)
        else
            UI.Circle(cx, cy, rx, ry, aimCol, 2)
        end
    end

    -- 3. Point de rencontre.
    if cfg.ShowDispersion ~= false and sol.spread and sol.spread > 0 then
        local rx, ry = sol.spread * sx, sol.spread * sy
        if math.max(rx, ry) > 1.5 then
            UI.Disc(tx, ty, rx, ry, C.Spread)
            UI.Circle(tx, ty, rx, ry, C.SpreadEdge, 1)
        end
    end

    local size = ArtilleryComputer.UI.Space(14)
    UI.Crosshair(tx, ty, size, sol.valid and C.Impact or C.Bad, 2)

    self:DrawMapLabel(self.SolutionLabel, sol.valid and C.Text or C.Bad)
    self:DrawMapLabel(self.RayLabel, sol.valid and C.Accent or C.Bad)
end

-- Marqueur du canon : pastille + ergot dans l'axe du châssis.
function PANEL:PaintGun(cx, cy)
    local UI = ArtilleryComputer.UI
    local C = UI.Colors

    local r = ArtilleryComputer.UI.Space(7)
    local rad = math.rad(self.BaseYaw)

    UI.Line(cx, cy, cx + math.cos(rad) * r * 2.6, cy - math.sin(rad) * r * 2.6, 3, C.Gun)
    UI.Disc(cx, cy, r, r, C.Gun)
    UI.Circle(cx, cy, r + 3, r + 3, C.Gun, 1)
end

-- Nord monde (+Y) : repère de carte, sans cadran ni réticule décoratif.
function PANEL:PaintCompass(w, h)
    local UI = ArtilleryComputer.UI
    local C = UI.Colors
    local cx, top = w - UI.Px(26), UI.Px(14)
    draw.SimpleText("N", UI.Fonts.Label, cx, top, C.TextDim,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    local tip = top + UI.Px(25)
    UI.Line(cx, tip + UI.Px(21), cx, tip, 1, C.TextDim)
    UI.Line(cx, tip, cx - UI.Px(5), tip + UI.Px(8), 1, C.TextDim)
    UI.Line(cx, tip, cx + UI.Px(5), tip + UI.Px(8), 1, C.TextDim)
end

-- Échelle graphique.
function PANEL:PaintScaleBar(w, h)
    local UI = ArtilleryComputer.UI
    local C = UI.Colors
    local B = ArtilleryComputer.Ballistics

    local scale = self:GetScale()
    if scale <= 0 then return end

    local pxPerMeter = scale * B.UnitsPerMeter
    if pxPerMeter <= 0 then return end

    local meters = UI.NiceFloor((w * 0.22) / pxPerMeter)
    local barPx = meters * pxPerMeter
    if barPx < 20 or barPx > w * 0.6 then return end

    local x = ArtilleryComputer.UI.Space(18)
    local y = h - ArtilleryComputer.UI.Space(22)

    UI.Line(x, y, x + barPx, y, 2, C.TextDim)
    UI.Line(x, y - 4, x, y + 4, 2, C.TextDim)
    UI.Line(x + barPx, y - 4, x + barPx, y + 4, 2, C.TextDim)

    draw.SimpleTextOutlined(math.Round(meters) .. " m", UI.Fonts.Micro, x + barPx / 2, y - ArtilleryComputer.UI.Space(7),
        C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, C.Shadow)
end

function PANEL:Paint(w, h)
    local UI = ArtilleryComputer.UI
    local C = UI.Colors
    local cfg = ArtilleryComputer.Config.UI or {}

    UI.Sync() -- couleurs et polices de la lib v3, lues à cette image
    UI.SoftLineMaterial(true) -- à fabriquer AVANT la découpe : elle dessine hors écran

    surface.SetDrawColor(C.MapBg.r, C.MapBg.g, C.MapBg.b, C.MapBg.a or 255)
    surface.DrawRect(0, 0, w, h)

    local ax, ay = self:LocalToScreen(0, 0)
    render.SetScissorRect(ax, ay, ax + w, ay + h, true)

    local mx, my, mw, mh = self:GetMapRect()
    local aerial = self:GetAerialImage() -- nil la première image : la prise part après

    self.AerialLit = false
    if aerial then
        self.AerialLit = self:PaintAerial(aerial, w, h)
        self:PaintGrid(w, h)
    elseif self.MapMaterial and not self.GridMode then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(self.MapMaterial)
        surface.DrawTexturedRect(mx, my, mw, mh)
    else
        surface.SetDrawColor(C.MapVoid.r, C.MapVoid.g, C.MapVoid.b, C.MapVoid.a)
        surface.DrawRect(mx, my, mw, mh)
        self:PaintGrid(w, h)
    end

    if self.GunPos and self.MaxRange > 0 then
        local sx, sy = self:GetScaleXY()
        local cx, cy = self:WorldToScreen(self.GunPos)

        if sx > 0 and sy > 0 then
            self:PrepareMapLabels(w, h, cx, cy, sx, sy)
            self:PaintSector(cx, cy, sx, sy, w, h)
            self:PaintRings(cx, cy, sx, sy, w, h)
            self:PaintSolution(cx, cy, sx, sy, w, h)
            self:PaintGun(cx, cy)
        end
    end

    -- Repères d'autres addons (cibles désignées par les radios : lbdh_radio_appui),
    -- dans la découpe de la carte, en coordonnées du panneau (self:WorldToScreen).
    hook.Run("ArtilleryComputer.PaintMap", self, w, h)

    render.SetScissorRect(0, 0, 0, 0, false)

    if cfg.ShowCompass ~= false then self:PaintCompass(w, h) end
    if cfg.ShowScaleBar ~= false then self:PaintScaleBar(w, h) end

    -- Facteur de zoom, discret, en bas à droite.
    draw.SimpleText(string.format("×%.1f", self.Zoom), UI.Fonts.Micro,
        w - ArtilleryComputer.UI.Space(14), h - ArtilleryComputer.UI.Space(14),
        C.TextFaint, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

    surface.SetDrawColor(C.Stroke.r, C.Stroke.g, C.Stroke.b, C.Stroke.a)
    surface.DrawOutlinedRect(0, 0, w, h, 1)
end

-- Enregistrement -------------------------------------------------------------
-- Panneau de base du jeu : plus rien à attendre d'une lib pour l'enregistrer.

hook.Remove("LimuleLib.Ready", "ArtilleryComputer.RegisterMapPanel") -- rechargement à chaud : ancien abonné
vgui.Register("ArtilleryMapPanel", PANEL, "Panel")

