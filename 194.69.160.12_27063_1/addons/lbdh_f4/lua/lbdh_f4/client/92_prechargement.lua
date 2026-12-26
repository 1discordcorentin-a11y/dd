-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/92_prechargement.lua
--[[ Préchargement des images du premier écran, pendant l'écran de chargement du joueur.
     Ce fichier est lu pendant le chargement (la lib charge les addons au démarrage du Lua client) : décoder une image
     ici ne fige rien, le joueur ne joue pas encore. Plus tard, au premier F4, ces mêmes images coûtaient 45 à 75 ms
     chacune, jeu figé (journaux lbdh_freeze de la prod).

     Chargé ici : la première photo et le logo de chaque camp (ce que montre le F4 à l'ouverture) et les insignes de
     grade (materials/f4/grades, petites images vues sur chaque ligne de poste). Les autres photos du diaporama et
     celles des régiments restent chargées au moment où elles s'affichent : les garder toutes en mémoire vidéo dès
     l'arrivée coûterait ~8 Mo par photo 1080p pour des écrans que beaucoup n'ouvrent pas.

     Rechargé à chaud (déploiement SFTP), le fichier ne refait rien : le joueur est déjà en jeu et le gel se verrait.
     lbdh_f4_prechargement 0 coupe le préchargement (au prochain chargement). ]]--

local F4 = LBDH.F4

local enabled = CreateClientConVar("lbdh_f4_prechargement", "1", true, false,
    "Menu F4 : précharger ses premières images pendant l'écran de chargement (0 = au premier affichage)")

local function collect()
    local paths, seen = {}, {}
    local function add(path, icon)
        if isstring(path) and path ~= "" and not seen[path] then
            seen[path] = true
            paths[#paths + 1] = { path = path, icon = icon }
        end
    end

    for _, sideID in ipairs(F4.Config.SideOrder or {}) do
        local info = F4.GetSideInfo(sideID) or {}
        local first
        for _, path in ipairs(info.slides or {}) do
            if F4.HasImage(path) then first = path break end
        end
        add(first or info.background)
        add(info.logo)
    end

    for _, name in ipairs((file.Find("materials/f4/grades/*.png", "GAME"))) do
        add("materials/f4/grades/" .. name, true)
    end

    return paths
end

local function preload()
    if not enabled:GetBool() then return end
    -- Joueur déjà en jeu : rechargement à chaud, on ne fige personne.
    if IsValid(LocalPlayer()) then return end

    local t0 = SysTime()
    local paths = collect()
    local loaded = 0
    for _, p in ipairs(paths) do
        local mat
        if p.icon then mat = F4.IconMaterial(p.path) else mat = F4.Material(p.path) end
        if mat then loaded = loaded + 1 end
    end

    F4.Log("Préchargement : %d image(s) sur %d en %d ms.", loaded, #paths, math.Round((SysTime() - t0) * 1000))
end

local ok, err = pcall(preload)
if not ok then F4.Warn("Préchargement des images impossible : %s", tostring(err)) end

