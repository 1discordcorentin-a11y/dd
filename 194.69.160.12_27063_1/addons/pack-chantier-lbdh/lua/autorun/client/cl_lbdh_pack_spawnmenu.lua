-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/autorun/client/cl_lbdh_pack_spawnmenu.lua
-- Pack Chantier LBDH — onglet du menu Q (client).
--
-- L'en-tête « Généré, ne pas éditer à la main » n'a plus lieu d'être : son
-- générateur (tools/gen_spawnmenu_lua.py) est perdu et son remplaçant
-- tools/pack_chantier.py ne touche que lbdh_pack/data_0X.lua et
-- sv_pack_resources.lua. Ce fichier s'édite donc à la main.
if not CLIENT then return end

-- Une icone inexistante s'affiche en damier rose sans le moindre message.
-- C'est ce qui est arrive a icon16/tree.png, absent du jeu d'icones Silk livre
-- avec GMod : on verifie donc avant d'afficher, et on retombe sur une icone sure.
local ICONE_SECOURS = "icon16/bricks.png"
local icones_verifiees = {}

local function IconeValide(chemin)
    if not chemin or chemin == "" then return ICONE_SECOURS end

    local connue = icones_verifiees[chemin]
    if connue ~= nil then return connue end

    local mat = Material(chemin)
    local ok = mat ~= nil and not mat:IsError()
    if not ok then
        MsgN("[pack-chantier-lbdh] icone introuvable : " .. chemin .. " -> " .. ICONE_SECOURS)
    end

    icones_verifiees[chemin] = ok and chemin or ICONE_SECOURS
    return icones_verifiees[chemin]
end

local function BuildNode(pnlContent, parent, cat)
    local node = parent:AddNode(cat.name, IconeValide(cat.icon))
    node.DoPopulate = function(self)
        if self.PropPanel then return end
        self.PropPanel = vgui.Create("ContentContainer", pnlContent)
        self.PropPanel:SetVisible(false)
        self.PropPanel:SetTriggerSpawnlistChange(false)
        -- Liste calculée au premier clic (dossier « Addons ») : voir AddAddonCategory.
        if cat.charger then cat.models = cat.charger() cat.charger = nil end
        for _, mdl in ipairs(cat.models or {}) do
            spawnmenu.CreateContentIcon("model", self.PropPanel, {model = mdl})
        end
    end
    node.DoClick = function(self)
        self:DoPopulate()
        -- memorise pour pouvoir y revenir quand la recherche est effacee
        pnlContent.LBDHDernierPanel = self.PropPanel
        pnlContent:SwitchPanel(self.PropPanel)
    end
    return node
end

local function GetAddonModels(folder, path, models)
    local files, folders = file.Find(folder .. "*", path)
    if not files then return end

    table.sort(files, function(a, b) return a:lower() < b:lower() end)
    for _, fileName in ipairs(files) do
        if string.EndsWith(fileName, ".mdl") then
            models[#models + 1] = folder .. fileName
        end
    end

    table.sort(folders, function(a, b) return a:lower() < b:lower() end)
    for _, folderName in ipairs(folders) do
        GetAddonModels(folder .. folderName .. "/", path, models)
    end
end

local function AddAddonCategory(pnlContent, parent)
    local addonsNode = parent:AddNode("Addons", IconeValide("icon16/folder_database.png"))

    -- Le parcours récursif des dossiers models/ de chaque addon (un file.Find
    -- par dossier, 900 dossiers et plus) se faisait ici, pour TOUS les addons,
    -- à chaque construction du menu Q (arrivée en jeu). Il ne se fait plus
    -- qu'au premier clic sur l'addon, comme dans le menu de base de GMod
    -- (addonprops.lua) : addon.models, le nombre de modèles de l'addon donné
    -- par le moteur, suffit à savoir s'il faut afficher le dossier.
    for _, addon in SortedPairsByMemberValue(engine.GetAddons(), "title") do
        if not addon.downloaded or not addon.mounted or (addon.models or 0) <= 0 then continue end

        local title = addon.title
        BuildNode(pnlContent, addonsNode, {
            name = title,
            icon = "icon16/bricks.png",
            charger = function()
                local models = {}
                GetAddonModels("models/", title, models)
                return models
            end
        })
    end
end

hook.Add("LBDHPackContent", "lbdh_pack_content", function(pnlContent, tree, node)
    local cats = LBDH_PACK and LBDH_PACK.Cats
    if not cats or #cats == 0 then return end

    -- index par id, puis construction récursive en respectant la hiérarchie d'origine
    local byid, root = {}, nil
    for _, c in ipairs(cats) do byid[c.id] = c end
    local built = {}

    local function Build(cat, parentNode)
        if built[cat.id] then return built[cat.id] end
        local n = BuildNode(pnlContent, parentNode, cat)
        built[cat.id] = n
        return n
    end

    -- la racine est la première catégorie dont le parent n'est pas dans la liste
    for _, c in ipairs(cats) do
        if not byid[c.pid] then root = root or c end
    end

    -- La racine n'est PAS affichée : l'onglet porte déjà son nom, un dossier
    -- unique de plus n'apporterait rien. On la fait pointer sur l'arbre lui-même
    -- pour que ses enfants (Bois, Béton...) se posent directement à la racine.
    -- Elle ne contient aucun modèle, donc rien n'est perdu.
    if root then built[root.id] = tree end

    for _, c in ipairs(cats) do
        if c ~= root then
            local parent = (byid[c.pid] and built[c.pid]) or tree
            Build(c, parent)
        end
    end

    AddAddonCategory(pnlContent, tree)
end)

-- ------------------------------------------------------------------ recherche

-- 3400 modeles : on plafonne l'affichage, sinon chaque frappe reconstruit
-- autant de SpawnIcon (chacune rend le modele en 3D) et le menu se fige.
local MAX_RESULTATS = 300
local MIN_CARACTERES = 2
local DELAI_FRAPPE = 0.25

-- string.lower ne descend que l'ASCII : « É » (2 octets en UTF-8) resterait
-- intact. On aplatit donc les accents avant, dans les deux casses.
local ACCENTS = {
    ["à"] = "a", ["â"] = "a", ["ä"] = "a", ["À"] = "a", ["Â"] = "a", ["Ä"] = "a",
    ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
    ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Ë"] = "e",
    ["î"] = "i", ["ï"] = "i", ["Î"] = "i", ["Ï"] = "i",
    ["ô"] = "o", ["ö"] = "o", ["Ô"] = "o", ["Ö"] = "o",
    ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["Ù"] = "u", ["Û"] = "u", ["Ü"] = "u",
    ["ç"] = "c", ["Ç"] = "c",
}

local function Normaliser(texte)
    texte = texte or ""
    -- Texte ASCII (tous les chemins de modèles) : aucun accent à aplatir, on
    -- s'épargne les ~40 gsub (3 400 modèles à la première recherche).
    if not string.find(texte, "[\128-\255]") then return string.lower(texte) end
    for accent, plat in pairs(ACCENTS) do
        texte = string.gsub(texte, accent, plat)
    end
    return string.lower(texte)
end

-- Index plat modele -> texte cherchable, construit une seule fois. Un meme
-- modele peut apparaitre dans plusieurs categories : on concatene leurs noms
-- pour que « drapeau » ramene aussi le contenu de la categorie du meme nom.
local index

local function Index()
    if index then return index end

    index = {}
    local par_modele = {}

    for _, cat in ipairs((LBDH_PACK and LBDH_PACK.Cats) or {}) do
        local nom = Normaliser(cat.name)
        for _, mdl in ipairs(cat.models or {}) do
            local cle = string.lower(mdl)
            local entree = par_modele[cle]
            if entree then
                entree.texte = entree.texte .. " " .. nom
            else
                entree = { mdl = mdl, texte = Normaliser(mdl) .. " " .. nom }
                par_modele[cle] = entree
                index[#index + 1] = entree
            end
        end
    end

    return index
end

local function Chercher(requete)
    local q = Normaliser(requete)
    local trouves, total = {}, 0

    for _, entree in ipairs(Index()) do
        if string.find(entree.texte, q, 1, true) then
            total = total + 1
            if #trouves < MAX_RESULTATS then
                trouves[#trouves + 1] = entree.mdl
            end
        end
    end

    return trouves, total
end

-- Limule.UI et ses champs (l'or de lbdh_limule3 arrive après le chargement : couleurs lues au dessin).
local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.S and UI.Font and UI.DrawIcon and UI.RoundRect and UI.Sound) then
        return nil
    end
    if not (vgui.GetControlTable("LimuleUIEntry") and vgui.GetControlTable("LimuleUIIconButton")) then return nil end
    return UI
end

-- Le texte d'attente d'un champ est dessiné par le moteur : la version anglaise (lbdh_langue) ne le voit pas
-- passer, on le traduit ici.
local function Tr(texte)
    local Lg = LBDH_Langue
    if Lg and Lg.T then return Lg.T(texte) end
    return texte
end

-- La barre se docke DANS la colonne de gauche (ContentSidebar), au-dessus de
-- l'arbre — exactement ou ContentSidebar:EnableSearch pose celle du menu de
-- base. La poser au-dessus du SpawnmenuContentPanel entier la ferait mordre sur
-- la zone des props, de l'autre cote du DHorizontalDivider.
--
-- Le nombre de resultats est annonce par un ContentHeader dans la grille, et
-- non par un libelle a cote du champ : la colonne fait 192 px par defaut, un
-- compteur y mangerait la moitie de la barre.
--
-- 10/11 : le champ et sa loupe sont ceux de LimuleLib v3 (LimuleUIEntry,
-- LimuleUIIconButton) ; avant : DTextEntry et DImageButton (icon16/magnifier).
-- L'arbre, les icones de modeles et l'en-tete des resultats restent ceux du jeu.
-- Sans la lib v3 : un DTextEntry nu (la recherche part a la frappe et a Entree).
local function InstallerRecherche(ctrl)
    local sidebar = ctrl.ContentNavBar
    if not IsValid(sidebar) then return end

    local ATTENTE = "Rechercher un prop"
    local BULLE = "Cherche dans le nom du modele et dans celui des categories"
    local Afficher -- definie plus bas

    local function Lancer(valeur)
        timer.Remove("lbdh_pack_recherche")
        Afficher(valeur)
    end

    -- timer.Create avec le meme identifiant repousse le precedent : la recherche
    -- ne part qu'une fois la frappe finie, pas a chaque touche.
    local function Frappe(pnl, lire)
        timer.Create("lbdh_pack_recherche", DELAI_FRAPPE, 1, function()
            if not IsValid(pnl) then return end
            Afficher(lire())
        end)
    end

    -- Sans ca, F1 et Echap ne referment plus le menu tant que le champ a le
    -- focus. La recherche de base fait la meme chose.
    local function Touches(_, code)
        if code == KEY_F1 or code == KEY_ESCAPE then hook.Run("OnSpawnMenuClose") end
    end

    local UI = UIv3()
    if UI then
        local S = UI.S
        local champ = vgui.Create("LimuleUIEntry", sidebar)
        champ:Dock(TOP)
        champ:SetTall(S(30))
        champ:DockMargin(0, 0, 0, S(4))
        champ:SetPlaceholder(Tr(ATTENTE))
        champ.LimuleTip = BULLE
        champ.noEnterSound = true
        champ.entry:DockMargin(S(8), 0, S(30), 0) -- la loupe est posee a droite, dans le champ
        champ.entry.OnKeyCode = Touches
        champ.OnChange = function(s) Frappe(s, function() return s:GetValue() end) end
        champ.OnEnter = function(s) Lancer(s:GetValue()) end

        local loupe = vgui.Create("LimuleUIIconButton", champ)
        loupe:SetIcon("magnifying-glass", 16)
        loupe.DoClick = function() Lancer(champ:GetValue()) end
        champ.PerformLayout = function(_, w, h)
            local c = math.min(S(24), h - 4)
            loupe:SetSize(c, c)
            loupe:SetPos(w - c - S(3), math.floor((h - c) / 2))
        end
    else
        local barre = vgui.Create("DTextEntry", sidebar)
        barre:Dock(TOP)
        barre:SetTall(20)
        barre:DockMargin(0, 0, 0, 3)
        barre:SetUpdateOnType(true)
        barre:SetPlaceholderText(ATTENTE)
        barre:SetTooltip(BULLE)
        barre.OnKeyCode = Touches
        barre.OnValueChange = function(s) Frappe(s, function() return s:GetValue() end) end
        barre.OnEnter = function(s) Lancer(s:GetValue()) end
    end

    local resultats = vgui.Create("ContentContainer", ctrl)
    resultats:SetVisible(false)
    resultats:SetTriggerSpawnlistChange(false)

    Afficher = function(requete)
        requete = string.Trim(requete or "")

        -- Requete vide ou trop courte : on rend la main a la categorie ouverte.
        if #requete < MIN_CARACTERES then
            hook.Remove("Think", "lbdh_pack_recherche_paquets")
            if IsValid(ctrl.LBDHDernierPanel) then
                ctrl:SwitchPanel(ctrl.LBDHDernierPanel)
            end
            return
        end

        resultats:Clear()

        local trouves, total = Chercher(requete)

        local titre
        if total == 0 then
            titre = "Aucun resultat pour \"" .. requete .. "\""
        elseif total > #trouves then
            titre = total .. " resultats pour \"" .. requete .. "\" (" .. #trouves .. " affiches)"
        else
            titre = total .. (total > 1 and " resultats" or " resultat") .. " pour \"" .. requete .. "\""
        end

        local entete = vgui.Create("ContentHeader")
        entete:SetText(titre)
        resultats:Add(entete)

        -- Icônes posées par paquets de 40 par image : 300 SpawnIcon créées dans
        -- la même image figeaient le menu (médiane 48 ms, jusqu'à 260 ms). Hook
        -- Think et pas timer.Simple(0) : un timer.Simple(0) relancé depuis un
        -- autre tourne dans la même image. Une nouvelle recherche remplace le
        -- remplissage en cours (même identifiant).
        local i = 1
        hook.Add("Think", "lbdh_pack_recherche_paquets", function()
            if not IsValid(resultats) then
                hook.Remove("Think", "lbdh_pack_recherche_paquets")
                return
            end

            for _ = 1, 40 do
                local mdl = trouves[i]
                if not mdl then
                    hook.Remove("Think", "lbdh_pack_recherche_paquets")
                    return
                end
                spawnmenu.CreateContentIcon("model", resultats, {model = mdl})
                i = i + 1
            end
        end)

        ctrl:SwitchPanel(resultats)
    end
end

-- Ordre 1 : les onglets sont tries par Order croissant, les onglets de base
-- commencent a 10. On passe donc devant tout le monde.
spawnmenu.AddCreationTab("La Bataille Des Haies", function()
    local ctrl = vgui.Create("SpawnmenuContentPanel")
    ctrl:CallPopulateHook("LBDHPackContent")
    InstallerRecherche(ctrl)
    return ctrl
end, "icon16/bricks.png", 1)

