-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/25_kit_icons.lua
--[[ Menu F4 · vignettes du kit (fiche d'un poste, client/70_jobs.lua). Demande du 29/11 : « dans les spécialités,
     mettre les icônes des objets, pour différencier les kits en fonction des niveaux ».

     F4.KitGrid(parent, items, opts) pose une grille de vignettes (Dock TOP) pour une liste d'items de F4.GetKit
     (client/20_kits.lua). Une vignette :
       - l'image de l'objet : silhouette blanche refaite pour le F4 (f4/kits/<classe>.png, table F4.KitIcons de
         client/20_kits.lua), sinon silhouette de l'arme ou icône de l'objet (entities/<classe>.png, celle du menu
         des armes), dessin de la pièce (lbdh/emplacements/<classe>.png), sinon une icône Phosphor selon le genre ;
       - son nom dessous (deux lignes au plus, le nom entier en info-bulle s'il est coupé) ;
       - « Spé N » en pastille quand l'objet vient d'un palier de spécialité (item.spec) ;
       - grisée, avec un cadenas et « Niveau requis : N » en info-bulle, si son niveau général (item.general)
         dépasse celui du joueur.
     opts = { general = niveau du joueur, small = true (paliers suivants : plus petites), dim = true (atténuées) }.

     Les images ne sont chargées (F4.IconMaterial : cache, mipmaps) qu'au premier dessin de la vignette, donc quand
     la fiche s'affiche : rien n'est préchargé. Ce fichier ne fait que déclarer des fonctions : il est lu avant
     client/50_ui.lua (F4.Font, F4.PaintGlass), qu'il n'appelle qu'au dessin. ]]--

local F4 = LBDH.F4
local UI = Limule.UI
local S = function(v) return UI.S(v) end

-- Tailles en px 1080p. cols : vignettes par ligne (fiche de 600 px, sept par ligne : un groupe du kit tient le plus
-- souvent sur une ligne, et les paliers suivants restent en vue) ; top : marge du haut, place de la pastille et du
-- cadenas au-dessus de l'image ; img : hauteur de la zone d'image.
local SIZES = {
    normal = { cols = 7, gap = 8, pad = 7, top = 15, img = 38, font = 12, weight = 600, lines = 2, radius = 10, icon = 24 },
    small = { cols = 9, gap = 6, pad = 5, top = 6, img = 26, font = 11, weight = 600, lines = 2, radius = 8, icon = 17 },
}
-- Paliers suivants : vignettes atténuées (fond, image et texte).
local DIM = 0.62

-- Icône Phosphor d'un objet sans image, d'après sa classe et son nom.
local EQUIP_ICONS = {
    { "nebel", "cloud" }, { "smoke", "cloud" }, { "fumi", "cloud" },
    { "grenade", "bomb" }, { "granate", "bomb" }, { "nade", "bomb" }, { "frag", "bomb" }, { "satchel", "bomb" },
    { "tnt", "bomb" }, { "dynamit", "bomb" }, { "explos", "bomb" }, { "mine", "bomb" },
    { "ifak", "first-aid-kit" }, { "medic", "first-aid-kit" }, { "secours", "first-aid-kit" }, { "bandage", "bandaids" },
    { "syringe", "syringe" }, { "morphin", "syringe" }, { "seringue", "syringe" },
    { "shovel", "shovel" }, { "spaten", "shovel" }, { "pelle", "shovel" },
    { "binoc", "binoculars" }, { "jumelle", "binoculars" }, { "fernglas", "binoculars" },
    { "radio", "radio" }, { "funk", "radio" },
    { "knife", "knife" }, { "couteau", "knife" }, { "messer", "knife" }, { "bayonet", "knife" }, { "baionnette", "knife" },
    { "flam", "fire" }, { "flame", "fire" },
    { "emp_tool", "wrench" }, { "repair", "wrench" }, { "outil", "wrench" }, { "tool", "wrench" }, { "wrench", "wrench" },
    { "hammer", "hammer" }, { "marteau", "hammer" },
    { "flare", "flashlight" }, { "fusee", "flashlight" }, { "lamp", "flashlight" },
    { "map", "map-trifold" }, { "carte", "map-trifold" },
}
local KIND_ICONS = { piece = "cube", arme = "crosshair", equip = "package" }

local iconByKey = {}
local function fallbackIcon(item)
    local key = tostring(item.class or "") .. "\1" .. tostring(item.name or "")
    local cached = iconByKey[key]
    if cached then return cached end
    local text = string.lower(F4.Fold and F4.Fold(key) or key)
    local icon = KIND_ICONS[item.kind] or "package"
    for _, e in ipairs(EQUIP_ICONS) do
        if string.find(text, e[1], 1, true) then icon = e[2] break end
    end
    iconByKey[key] = icon
    return icon
end

-- Image de l'item (chargée au premier appel), et ses proportions ; nil s'il n'y en a pas.
local function tileImage(tile)
    if tile.mat == nil then
        local path = tile.item.icon
        tile.mat = (isstring(path) and path ~= "" and F4.IconMaterial(path)) or false
        if tile.mat then
            local w, h = tile.mat:Width(), tile.mat:Height()
            -- Pièce : le PNG est étiré en carré pour les mips, item.ratio garde la vraie forme du dessin.
            tile.ratio = (tile.item.kind == "piece" and tonumber(tile.item.ratio))
                or ((w and h and h > 0) and (w / h)) or 1
        end
    end
    return tile.mat or nil, tile.ratio or 1
end

local function drawImage(tile, x, y, w, h, alpha)
    local mat, ratio = tileImage(tile)
    local C = UI.Colors
    if not mat then
        local col = tile.locked and C.Text3 or C.Text2
        UI.DrawIcon(fallbackIcon(tile.item), x + w / 2, y + h / 2, tile.size.icon, UI.Alpha(col, col.a * alpha))
        return
    end
    -- Arme : la silhouette occupe toute la largeur d'une image carrée ; elle est posée à la largeur de la vignette et
    -- recadrée en haut et en bas. Pièce, objet : l'image entière, à ses proportions.
    local iw, ih
    if tile.item.kind == "arme" and ratio <= 1.05 then
        iw = w
        ih = w / ratio
    elseif w / h > ratio then
        ih = h
        iw = h * ratio
    else
        iw = w
        ih = w / ratio
    end
    iw, ih = math.Round(iw), math.Round(ih)
    local ix, iy = math.Round(x + (w - iw) / 2), math.Round(y + (h - ih) / 2)
    local clip = ih > h
    if clip then UI.MaskBegin(x, y, w, h, 0) end
    if tile.locked then
        surface.SetDrawColor(150, 150, 150, 90 * alpha)
    else
        surface.SetDrawColor(255, 255, 255, 255 * alpha)
    end
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(ix, iy, iw, ih)
    draw.NoTexture()
    if clip then UI.MaskEnd() end
end

local function paintTile(tile, w, h)
    local C = UI.Colors
    local sz = tile.size
    local dim = tile.dim and DIM or 1
    local hov = UI.Anim(tile, "h", tile:IsHovered() and 1 or 0, 18)
    local r = S(sz.radius)

    F4.PaintGlass(0, 0, w, h, r, (F4.GLASS_ALPHA + 0.12 * hov) * (tile.dim and 0.8 or 1))

    local pad = S(sz.pad)
    drawImage(tile, pad, S(sz.top), w - pad * 2, S(sz.img), dim)

    -- Nom, centré sous l'image.
    local font = F4.Font(sz.font, sz.weight)
    local lh = UI.LineH(font)
    local col = tile.locked and C.Text3 or (tile.dim and C.Text2 or C.Text)
    col = UI.Alpha(col, col.a * (tile.dim and 0.9 or 1))
    local y = S(sz.top) + S(sz.img) + S(5)
    for i, line in ipairs(tile.lines or {}) do
        draw.SimpleText(line, font, w / 2, y + (i - 1) * lh, col, TEXT_ALIGN_CENTER)
    end

    -- Pastille « Spé N » (objet apporté par un palier de spécialité), en haut à gauche.
    if tile.item.spec then
        local pf = F4.Font(10, 800)
        local label = "Spé " .. tile.item.spec
        local pw, ph = UI.TextW(label, pf) + S(10), S(15)
        local px, py = S(4), S(4)
        UI.Box(px, py, pw, ph, UI.Alpha(C.Accent, 235 * dim), nil, math.floor(ph / 2))
        UI.TextMid(label, pf, px + pw / 2, py + ph / 2, C.OnAccent or C.Bg, TEXT_ALIGN_CENTER)
    end

    -- Cadenas : niveau général trop bas pour l'armurerie.
    if tile.locked then
        local cs = S(17)
        local cx, cy = w - S(4) - cs / 2, S(4) + cs / 2
        UI.Box(cx - cs / 2, cy - cs / 2, cs, cs, UI.Alpha(C.Bg, 200), nil, cs / 2)
        UI.DrawIcon("lock-simple", cx, cy, 11, C.Warn or C.Text2, "bold")
    end
end

local function tileHeight(sz)
    local lh = UI.LineH(F4.Font(sz.font, sz.weight))
    return S(sz.top) + S(sz.img) + S(5) + lh * sz.lines + S(sz.pad)
end

-- Nom replié en au plus sz.lines lignes ; le nom entier en info-bulle s'il a été coupé.
local function layoutName(tile, w)
    local sz = tile.size
    local font = F4.Font(sz.font, sz.weight)
    local maxW = w - S(sz.pad) * 2 + S(4)
    if tile.wrapW == maxW and tile.wrapFont == font then return end
    tile.wrapW, tile.wrapFont = maxW, font
    local lines = UI.Wrap(tile.item.name or "", font, maxW)
    local cut = #lines > sz.lines
    local out = {}
    for i = 1, math.min(#lines, sz.lines) do out[i] = lines[i] end
    if cut then
        local rest = {}
        for i = sz.lines, #lines do rest[#rest + 1] = lines[i] end
        out[sz.lines] = table.concat(rest, " ")
    end
    -- Un mot trop long pour la vignette (« Nebelhandgranate ») n'est pas coupé par UI.Wrap : « … ».
    for i, line in ipairs(out) do
        if UI.TextW(line, font) > maxW then
            out[i] = UI.Ellipsis(line, font, maxW)
            cut = true
        end
    end
    tile.lines = out
    local tip = {}
    if tile.locked then tip[#tip + 1] = "Niveau requis : " .. tostring(tile.need) end
    if cut then table.insert(tip, 1, tile.item.name) end
    tile.LimuleTip = #tip > 0 and table.concat(tip, "\n") or nil
end

function F4.KitGrid(parent, items, opts)
    opts = opts or {}
    local sz = opts.small and SIZES.small or SIZES.normal
    local general = tonumber(opts.general) or 0

    local grid = vgui.Create("Panel", parent)
    grid:Dock(TOP)
    grid.tiles = {}
    for _, item in ipairs(items or {}) do
        local tile = vgui.Create("Panel", grid)
        tile.item, tile.size, tile.dim = item, sz, opts.dim == true
        tile.need = tonumber(item.general) or 0
        tile.locked = tile.need > general
        -- Pas de clic : la vignette ne sert qu'à l'info-bulle (nom entier, niveau requis).
        tile.Paint = paintTile
        if tile.locked then tile.LimuleTip = "Niveau requis : " .. tile.need end
        grid.tiles[#grid.tiles + 1] = tile
    end

    grid.PerformLayout = function(s, w)
        local cols = sz.cols
        local gap = S(sz.gap)
        local tw = math.floor((w - gap * (cols - 1)) / cols)
        local th = tileHeight(sz)
        for i, tile in ipairs(s.tiles) do
            local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
            tile:SetPos(c * (tw + gap), r * (th + gap))
            if tile:GetWide() ~= tw or tile:GetTall() ~= th then tile:SetSize(tw, th) end
            if tw > 0 then layoutName(tile, tw) end
        end
        local rows = math.ceil(#s.tiles / cols)
        local h = rows > 0 and (rows * th + (rows - 1) * gap) or 0
        if s:GetTall() ~= h then
            s:SetTall(h)
            UI.Bubble(s)
        end
    end

    return grid
end

