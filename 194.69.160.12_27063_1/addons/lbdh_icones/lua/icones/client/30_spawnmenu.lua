-- oink.industries
-- lua source: addons/lbdh_icones/lua/icones/client/30_spawnmenu.lua
--[[ Branchement sur le menu Q : chaque icône d'entité ou d'arme créée par spawnmenu.CreateContentIcon (onglets
     Entités et Armes, recherche, onglet ARC9) reçoit notre matériau si elle n'a pas d'image à elle.
     Le reste du menu Q n'est pas touché : les listes sauvegardées gardent leur chemin d'origine. ]]--

local A = Limule.GetAddon("icones")
local I = Icones

A.Settings.Define("actif", { type = "bool", default = true, name = "icones.set.actif", desc = "icones.set.actif_desc",
    onChange = function() RunConsoleCommand("spawnmenu_reload") end })

local KINDS = { entity = true, weapon = true }

-- Même recherche que ContentIcon:SetMaterial : le chemin donné, puis l'ancien format VGUI/entities/<classe>.
local function hasIcon(path)
    if not isstring(path) or path == "" or string.StartWith(path, "!lbdhico_") then return false end
    local mat = Material(path)
    if mat and not mat:IsError() then return true end
    mat = Material(string.Replace(string.Replace(path, "entities/", "VGUI/entities/"), ".png", ""))
    return mat ~= nil and not mat:IsError()
end

local function ignored(class)
    for _, c in ipairs(Limule.Config.Get("icones", "Ignorer") or {}) do
        if c == class then return true end
    end
    return false
end

-- Nom et matériau à mettre sur l'icône, ou rien si elle a déjà une image.
function I.ForIcon(kind, class, material)
    if not A.Settings.Get("actif") or ignored(class) then return end
    if hasIcon(material) or hasIcon("entities/" .. class .. ".png") then return end
    return I.Material(kind, class)
end

function I.Decorate(pnl, kind, data)
    if not KINDS[kind] or not IsValid(pnl) or not istable(data) or not isstring(data.spawnname) then return end
    local name, mat = I.ForIcon(kind, data.spawnname, data.material)
    if not name then return end
    if pnl.SetMaterial then
        pnl:SetMaterial(name)
        pnl.m_MaterialName = data.material  -- ce que ToTable écrit dans les listes sauvegardées
    end
    pnl.IconMaterial = mat  -- menu Q d'ARC9 (arc9_fancy_spawnmenu) : il dessine IconMaterial s'il est déjà posé
end

-- Une seule fois : I.Decorate est relu à chaque rechargement du fichier.
local function install()
    if I._installed or not spawnmenu or not isfunction(spawnmenu.CreateContentIcon) then return end
    I._installed = true
    local create = spawnmenu.CreateContentIcon
    spawnmenu.CreateContentIcon = function(kind, parent, data)
        local pnl = create(kind, parent, data)
        local ok, err = pcall(I.Decorate, pnl, kind, data)
        if not ok then A.log.error("%s", tostring(err)) end
        return pnl
    end
end
install()
hook.Add("OnGamemodeLoaded", "icones", install)
Limule.OnReady(install)

-- Config changée par un admin : icônes refaites (modèles imposés), menu Q reconstruit (classes ignorées).
hook.Add("Limule.ConfigApplied", "icones", function(id, changed)
    if id ~= "icones" or not next(I.Mats) then return end
    for _, key in ipairs(changed or {}) do
        if key == "Modeles" then
            for _, e in pairs(I.Mats) do I.Update(e) end
        elseif key == "Ignorer" then
            RunConsoleCommand("spawnmenu_reload")
        end
    end
end)

concommand.Add("icones_refaire", function()
    cookie.Set("lbdh_icones_sel", tostring(I.Salt() + 1))
    local n = 0
    for _, e in pairs(I.Mats) do
        I.Update(e)
        n = n + 1
    end
    print(A.L("refaire", { n = n }))
end, nil, "Redessine les icônes générées du menu Q (après un changement de modèle).")

