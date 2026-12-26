-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/05_materials.lua
--[[ Images sûres : Material() sur un fichier absent rend le damier rose. On teste une fois, on retient le résultat, et
     un chemin cassé rend nil : l'appelant dessine alors un fond neutre. lbdh_f4_missing_materials liste les chemins
     manquants rencontrés depuis le lancement. ]]--

local F4 = LBDH.F4

local materialCache, iconCache = {}, {}
local missing = {}

local function remember(path)
    if missing[path] then return end
    missing[path] = true
    F4.Warn("Image introuvable : %s", path)
end

--[[ Version VTF d'une image PNG/JPG (audit perf du 29/11) : quand le pack fournit f4/x.vtf + f4/x.vmt à côté de
     f4/x.jpg, c'est elle qu'on charge (quelques ms au lieu de 40 à 75, 4 à 8 fois moins de mémoire vidéo). Sans le pack
     à jour, l'image d'origine reste utilisée : rien ne change pour le joueur. ]]--
local vmtCache = {}

local function vmtFor(path)
    local cached = vmtCache[path]
    if cached ~= nil then return cached or nil end

    local found = false
    local ext = string.lower(string.GetExtensionFromFilename(path) or "")
    if ext == "png" or ext == "jpg" or ext == "jpeg" then
        local base = string.StripExtension(path)
        if string.sub(base, 1, 10) == "materials/" then base = string.sub(base, 11) end
        if file.Exists("materials/" .. base .. ".vmt", "GAME") then found = base end
    end

    vmtCache[path] = found
    return found or nil
end
F4.VmtFor = vmtFor

function F4.Material(path)
    if not isstring(path) or path == "" then return nil end

    local cached = materialCache[path]
    if cached ~= nil then return cached or nil end

    local vmt = vmtFor(path)
    local mat = vmt and Material(vmt) or Material(path, "smooth")
    if not mat or mat:IsError() then
        materialCache[path] = false
        remember(path)
        return nil
    end

    materialCache[path] = mat
    return mat
end

--[[ L'image existe-t-elle, SANS la charger ? Material() sur un JPG ou un PNG de 1920 px décode le fichier : 45 à 75 ms
     où le jeu est figé (journaux lbdh_freeze de la prod, 07/11 et 22/11). Le premier F4 de la session chargeait ainsi
     les onze photos du diaporama pour savoir lesquelles existaient : 330 à 480 ms de gel à l'ouverture. Un fichier .png
     ou .jpg se teste sur le disque ; un autre chemin (matériau .vmt) passe par F4.Material, qui ne coûte presque rien. ]]--
local existsCache = {}

function F4.HasImage(path)
    if not isstring(path) or path == "" then return false end

    local cached = existsCache[path]
    if cached ~= nil then return cached end

    local found
    local ext = string.lower(string.GetExtensionFromFilename(path) or "")
    if ext == "png" or ext == "jpg" or ext == "jpeg" then
        found = vmtFor(path) ~= nil or file.Exists(path, "GAME") or file.Exists("materials/" .. path, "GAME")
        if not found then remember(path) end
    else
        found = F4.Material(path) ~= nil
    end

    existsCache[path] = found
    return found
end

--[[ Icône de poste ou insigne : chargée avec des mipmaps (une icône de 256 px affichée en 34 px sortirait en pointillés
     sans eux). Mais « mips » arrondit la texture en puissance de deux : quand la vraie taille ($realwidth) diffère,
     l'image garde le chargement d'origine pour ne pas être déformée. ]]--
function F4.IconMaterial(path)
    if not isstring(path) or path == "" then return nil end

    local cached = iconCache[path]
    if cached ~= nil then return cached or nil end

    local mat = Material(path, "smooth mips")

    if not mat or mat:IsError() then
        mat = F4.Material(path)
    else
        local realW, realH = mat:GetInt("$realwidth"), mat:GetInt("$realheight")
        if not realW or not realH or realW ~= mat:Width() or realH ~= mat:Height() then
            mat = F4.Material(path)
        end
    end

    iconCache[path] = mat or false
    return mat
end

-- Remplit la zone en gardant les proportions (recadre les bords), zoom optionnel (diaporama, survol).
function F4.DrawCover(mat, x, y, w, h, zoom)
    if not mat then return end

    local iw, ih = mat:Width(), mat:Height()
    surface.SetMaterial(mat)

    if not iw or not ih or iw <= 0 or ih <= 0 or w <= 0 or h <= 0 then
        surface.DrawTexturedRect(x, y, w, h)
        return
    end

    local imageRatio, boxRatio = iw / ih, w / h
    local u0, v0, u1, v1 = 0, 0, 1, 1

    if imageRatio > boxRatio then
        local visible = boxRatio / imageRatio
        u0 = (1 - visible) / 2
        u1 = 1 - u0
    elseif imageRatio < boxRatio then
        local visible = imageRatio / boxRatio
        v0 = (1 - visible) / 2
        v1 = 1 - v0
    end

    zoom = zoom or 1
    if zoom > 1 then
        local cu, cv = (u0 + u1) / 2, (v0 + v1) / 2
        local hu, hv = ((u1 - u0) / zoom) / 2, ((v1 - v0) / zoom) / 2
        u0, u1 = cu - hu, cu + hu
        v0, v1 = cv - hv, cv + hv
    end

    surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
end

-- L'image entière dans la zone, centrée, sans la déformer.
function F4.DrawContain(mat, x, y, w, h)
    if not mat then return end

    local iw, ih = mat:Width(), mat:Height()
    surface.SetMaterial(mat)

    if not iw or not ih or iw <= 0 or ih <= 0 then
        surface.DrawTexturedRect(x, y, w, h)
        return
    end

    local scale = math.min(w / iw, h / ih)
    local nw, nh = iw * scale, ih * scale
    surface.DrawTexturedRect(math.Round(x + (w - nw) / 2), math.Round(y + (h - nh) / 2), math.Round(nw), math.Round(nh))
end

-- Une photo à une opacité donnée (fondu entre deux images). Rien n'est dessiné si elle manque.
function F4.DrawPhoto(path, x, y, w, h, zoom, alpha)
    local mat = F4.Material(path)
    if not mat then return false end

    surface.SetDrawColor(255, 255, 255, math.Clamp(alpha or 255, 0, 255))
    F4.DrawCover(mat, x, y, w, h, zoom)
    return true
end

-- Chemins réglés en jeu : on ne garde pas une image cassée en cache après qu'un admin a corrigé le chemin.
hook.Add("LBDH.F4.ConfigChanged", "LBDH.F4.Materials", function()
    for path, mat in pairs(materialCache) do
        if mat == false then materialCache[path] = nil end
    end
    for path, found in pairs(existsCache) do
        if found == false then existsCache[path] = nil end
    end
    for path, mat in pairs(iconCache) do
        if mat == false then iconCache[path] = nil end
    end
end)

concommand.Add("lbdh_f4_missing_materials", function()
    local list = table.GetKeys(missing)
    table.sort(list)
    for _, path in ipairs(list) do F4.Log("manquant : %s", path) end
    if #list == 0 then F4.Log("Aucune image manquante.") end
end)

