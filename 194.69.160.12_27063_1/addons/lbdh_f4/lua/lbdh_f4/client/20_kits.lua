-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/20_kits.lua
--[[---------------------------------------------------------------------------
    LBDH — Menu F4 · kit des postes (reprise de cl_kits.lua)
    ---------------------------------------------------------------------------
    Ce qu'un poste de spécialité emporte, lu dans limule_kits (la config
    synchronisée par le serveur, donc kits.json de la prod et pas seulement
    les défauts du .lua), et ce que l'outil d'emplacement lui fait construire
    (gred.EmplacementTool.TeamWhiteList, fortifications comprises).

    Deux parties :
      - le KIT du palier affiché : pièces à construire (canons, MG, DCA…),
        armes au choix, équipement ;
      - les PALIERS SUIVANTS de la spécialité (« · Niveau 15 »…), chacun avec
        ce qu'il AJOUTE : c'est là que le joueur voit ce qu'il gagne en montant.

    Rien ici n'autorise quoi que ce soit : l'armurerie et l'outil revérifient
    côté serveur. C'est un affichage.
-----------------------------------------------------------------------------]]

local F4 = LBDH.F4

local EMPLACEMENT_TOOL = "gred_emp_tool"

local function limkitsConfig()
    return LimKits and istable(LimKits.Config) and LimKits.Config or nil
end

F4.KitConfig = limkitsConfig

local function hidden(class)
    local list = F4.Config.KitHidden
    return istable(list) and list[class] == true
end

--[[ Noms --------------------------------------------------------------------]]

local function weaponName(C, class)
    local data = C.WeaponDatabase and C.WeaponDatabase[class]
    if data and isstring(data.name) and data.name ~= "" then return data.name end

    local names = F4.Config.KitNames
    if istable(names) and isstring(names[class]) then return names[class] end

    local stored = weapons.GetStored(class)
    if stored and isstring(stored.PrintName) and stored.PrintName ~= "" then return stored.PrintName end

    return class
end

local function weaponCategory(C, class)
    local data = C.WeaponDatabase and C.WeaponDatabase[class]
    local category = data and data.category

    if category == "primary" or category == "secondary" then return category end
    return "equipment"
end

F4.KitWeaponName = weaponName
F4.KitWeaponCategory = weaponCategory

--[[ Icônes refaites pour le F4 (29/11) : silhouettes blanches sur fond transparent, rendues depuis le vrai modèle 3D de
     l'objet, dans le style des icônes ARC9, à la place d'une photo en couleur (mines, pelle, échelle, lance-flammes…),
     d'une icône de remplacement (lbdh_icones : radio, clé, menottes) ou d'une image absente (jumelles, trousse,
     pistolets de signalisation, outil d'emplacement, matraque). materials/f4/kits/<classe>.png, envoyés par le
     serveur (server/00_resources.lua). Préférées à entities/<classe>.png, qui reste le repli.
     Pièce (outil d'emplacement) : dessin au trait comme materials/lbdh/emplacements, avec son vrai rapport largeur /
     hauteur (le PNG est étiré en puissance de 2). ]]--
local KIT_ICONS = {
    ["weapon-s-mine"] = "weapon-s-mine", ["weapon-tel35-mine"] = "weapon-tel35-mine",
    ["weapon-m2a1-mine"] = "weapon-m2a1-mine", ["weapon-m1a1-mine"] = "weapon-m1a1-mine",
    tfa_codww2_shovel = "tfa_codww2_shovel", weapon_ladder_yl = "weapon_ladder_yl",
    tfa_codww2_flamethrower = "tfa_codww2_flamethrower", tfa_codww2_flammenwerfer35 = "tfa_codww2_flammenwerfer35",
    arc9_waw_m1919 = "arc9_waw_m1919", arc9_waw_bazooka = "arc9_waw_bazooka", arc9_waw_bazooka_gred = "arc9_waw_bazooka",
    wep_radio_usa_ww2 = "wep_radio_usa_ww2", weapon_mechanic_wrench = "weapon_mechanic_wrench",
    weapon_cuff_police = "weapon_cuff_police", nightstick = "nightstick",
    weapon_rpw_binoculars_vintage = "weapon_rpw_binoculars_vintage", gred_emp_binoculars = "gred_emp_binoculars",
    gred_emp_tool = "gred_emp_tool", fas2_ifak = "fas2_ifak",
    lbdh_pistolet_m8 = "lbdh_pistolet_m8", lbdh_leuchtpistole = "lbdh_leuchtpistole",
}
local KIT_PIECES = {
    lvs_trailer_flak                   = { "lvs_trailer_flak", 2.654 },
    gred_emp_panpito_flakvierling38_20 = { "gred_emp_panpito_flakvierling38_20", 1.892 },
    gred_emp_panpito_flak37_37         = { "gred_emp_panpito_flak37_37", 3.342 },
    gred_emp_panpito_m45_quad50        = { "gred_emp_panpito_m45_quad50", 2.004 },
    gred_emp_panpito_m1a1_90           = { "gred_emp_panpito_m1a1_90", 4.805 },
}
F4.KitIcons, F4.KitPieceIcons = KIT_ICONS, KIT_PIECES

local function kitIcon(name)
    local path = "f4/kits/" .. name .. ".png"
    return file.Exists("materials/" .. path, "GAME") and path or nil
end

-- Silhouette de l'arme (icône du menu des armes, blanche sur fond transparent
-- pour le pack ARC9), ou nil.
local iconPaths = {}

local function weaponIcon(class)
    local cached = iconPaths[class]
    if cached ~= nil then return cached or nil end

    local path = KIT_ICONS[class] and kitIcon(KIT_ICONS[class])
    if not path then
        path = "entities/" .. class .. ".png"
        if not file.Exists("materials/" .. path, "GAME") then path = false end
    end
    iconPaths[class] = path
    return path or nil
end

-- Dessin au trait d'une pièce (cases du menu de l'outil d'emplacement, pack
-- Military Stuff 1) et son rapport largeur / hauteur réel : le PNG est étiré
-- en carré pour les mips.
local function pieceImage(class)
    local own = KIT_PIECES[class]
    local ownPath = own and kitIcon(own[1])
    if ownPath then return ownPath, own[2] end

    local path = "lbdh/emplacements/" .. class .. ".png"
    if not file.Exists("materials/" .. path, "GAME") then return nil, nil end

    local ratios = gred and gred.EmplacementTool and gred.EmplacementTool.MenuImages
    return path, (istable(ratios) and tonumber(ratios[class])) or 1
end

local function upperFirst(text)
    return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end

-- Nom d'une pièce de l'outil d'emplacement, et sa clé de regroupement. Les
-- fortifications (24 modèles) se résument à leur taille : « Mur (petit) »,
-- « Bunker (grand) »… c'est ce que le palier change, pas le modèle.
local function emplacementItem(tool, class)
    local fortif = LBDH_Fortif and LBDH_Fortif.ByClass and LBDH_Fortif.ByClass[class]
    local fortifCfg = LBDH_Fortif and LBDH_Fortif.Config

    if fortif and fortifCfg and fortifCfg.Tailles then
        local size = fortifCfg.Tailles[fortif.taille]

        if size then
            local family = fortifCfg.Familles and fortifCfg.Familles[size.Famille]
            local noun = (family and family.Singulier) or "fortification"

            return "fortif:" .. tostring(fortif.taille),
                upperFirst(noun) .. " (" .. string.lower(tostring(size.Nom or fortif.taille)) .. ")",
                100 + (tonumber(size.PV) or 0) / 1000
        end
    end

    local name = (isfunction(tool.GetMenuName) and tool.GetMenuName(class))
        or (tool.AdditionalEntities and tool.AdditionalEntities[class])

    if not name then
        local stored = scripted_ents.GetStored(class)
        local ent = stored and stored.t

        if ent then
            name = ent.NameToPrint
                or (isstring(ent.PrintName) and string.Trim(string.Replace(ent.PrintName, "[EMP]", "")))
        end
    end

    return class, name or class, 0
end

--[[ Lecture d'un job ---------------------------------------------------------]]

-- Armes d'un job : base = { classe = true }, allowed = { classe = niveau }.
local function jobWeapons(C, jobName)
    local base, allowed = {}, {}

    for _, class in ipairs((C.JobBaseWeapons and C.JobBaseWeapons[jobName]) or {}) do
        if isstring(class) and class ~= "" then base[class] = true end
    end

    -- { classe = niveau }, ou l'ancien format liste (niveau 0).
    local entry = C.JobAllowedWeapons and C.JobAllowedWeapons[jobName]

    if istable(entry) then
        for k, v in pairs(entry) do
            if isstring(k) then
                allowed[k] = tonumber(v) or 0
            elseif isstring(v) then
                allowed[v] = 0
            end
        end
    end

    for _, class in ipairs(C.CommonAllowedWeapons or {}) do
        if isstring(class) and allowed[class] == nil then allowed[class] = 0 end
    end

    for class, banned in pairs(C.Blacklist or {}) do
        if banned then allowed[class] = nil end
    end

    -- Fournie d'office, une arme n'est plus « au choix ».
    for class in pairs(base) do allowed[class] = nil end

    return base, allowed
end

F4.KitJobWeapons = jobWeapons

-- Pièces constructibles par un job, ou nil si l'outil n'a pas de liste
-- blanche (il autoriserait alors tout : rien d'utile à afficher).
local function jobBuildables(tool, teamID)
    if not tool or not tool.TeamWhiteList or not isfunction(tool.GetTeamConfig) then return nil end

    local whitelist = tool.GetTeamConfig(teamID, tool.TeamWhiteList)
    if not istable(whitelist) then return {} end

    local blacklist = tool.TeamBlackList and tool.GetTeamConfig(teamID, tool.TeamBlackList)
    local out = {}

    for class, allowed in pairs(whitelist) do
        if allowed and not (istable(blacklist) and blacklist[class]) then out[class] = true end
    end

    return out
end

-- Tout ce qu'un job apporte : { [clé] = item }. Un item :
--   kind    : "piece" (outil d'emplacement), "arme" (principale ou secondaire),
--             "equip" (le reste) ;
--   class   : classe de l'arme ou de la pièce (première classe de la taille pour une fortification) ;
--   general : niveau GÉNÉRAL demandé par l'armurerie (0 = aucun) ;
--   icon / ratio : image (silhouette d'arme ou icône d'objet, dessin de pièce) et sa forme, ou nil. Seul le chemin
--             est cherché ici : l'image n'est chargée que par la vignette qui la dessine (client/25_kit_icons.lua).
local function jobKit(C, teamID, job)
    local base, allowed = jobWeapons(C, job.name)
    local kit = {}
    local any = false

    local function addWeapon(class, level)
        if hidden(class) then return end

        local category = weaponCategory(C, class)
        local isWeapon = category ~= "equipment"

        -- L'équipement aussi : beaucoup d'objets (grenades, trousses, outils) ont leur icône du menu des armes.
        kit[class] = {
            kind = isWeapon and "arme" or "equip",
            class = class,
            name = weaponName(C, class),
            general = level,
            secondary = category == "secondary",
            order = (category == "secondary") and 1 or 0,
            icon = weaponIcon(class),
            ratio = 1,
        }
        any = true
    end

    for class in pairs(base) do addWeapon(class, 0) end
    for class, level in pairs(allowed) do addWeapon(class, level) end

    if base[EMPLACEMENT_TOOL] or allowed[EMPLACEMENT_TOOL] then
        local tool = gred and gred.EmplacementTool
        local classes = {}

        for class in pairs(jobBuildables(tool, teamID) or {}) do table.insert(classes, class) end
        table.sort(classes)

        -- Une fortification par taille : la première classe (ordre alphabétique)
        -- prête son dessin à toute la taille.
        for _, class in ipairs(classes) do
            local key, name, order = emplacementItem(tool, class)

            if not kit[key] then
                local icon, ratio = pieceImage(class)
                kit[key] = { kind = "piece", class = class, name = name, general = 0, order = order, icon = icon, ratio = ratio or 1 }
                any = true
            end
        end
    end

    return kit, any
end

--[[ Kit d'un poste, paliers supérieurs compris ------------------------------]]

-- Tous les paliers de la spécialité de ce job (même régiment), du plus bas au
-- plus haut, ce job compris.
local function groupTiers(job)
    local list = {}

    for otherID, other in pairs(F4.GetJobs()) do
        if istable(other) and not other.f4Hidden
            and other.specialityGroup == job.specialityGroup
            and other.regiment == job.regiment then
            table.insert(list, { teamID = otherID, job = other, level = tonumber(other.level) or 0 })
        end
    end

    table.sort(list, function(a, b) return a.level < b.level end)
    return list
end

local KIND_ORDER = { piece = 1, arme = 2, equip = 3 }

local function sortItems(list)
    table.sort(list, function(a, b)
        local ka, kb = KIND_ORDER[a.kind] or 9, KIND_ORDER[b.kind] or 9
        if ka ~= kb then return ka < kb end
        if a.order ~= b.order then return a.order < b.order end
        if a.general ~= b.general then return a.general < b.general end
        return a.name < b.name
    end)
end

local function byKind(items, kind)
    local list = {}
    for _, item in ipairs(items) do
        if item.kind == kind then table.insert(list, item) end
    end
    return list
end

-- Renvoie nil si le poste n'a aucun kit, sinon :
--   {
--     level, stage, tiered,                 -- palier affiché ; la spécialité a-t-elle des paliers ?
--     pieces = { item… }, armes = { item… }, equipement = { item… },
--     paliers = { { level, stage, items = { item… } }… },  -- ce que chaque palier AJOUTE
--   }
-- Dans le kit affiché, item.spec = niveau de spécialité du palier qui a
-- apporté la pièce (nil si elle vient du palier de base). Un poste qui n'est
-- pas une spécialité (grade, régiment) a son kit sans paliers : level = 0.
function F4.GetKit(teamID, job)
    if not istable(job) then return nil end

    local C = limkitsConfig()
    if not C then return nil end

    local current, any = jobKit(C, teamID, job)
    if not any then return nil end

    if not job.specialityGroup then
        local mine = {}
        for _, item in pairs(current) do table.insert(mine, item) end
        sortItems(mine)
        return {
            level = 0, stage = "", tiered = false,
            pieces = byKind(mine, "piece"), armes = byKind(mine, "arme"), equipement = byKind(mine, "equip"),
            paliers = {},
        }
    end

    local level = tonumber(job.level) or 0
    local tiers = groupTiers(job)
    local tiered = false

    for _, tier in ipairs(tiers) do
        if tier.level > 0 then tiered = true end
    end

    -- D'où vient chaque pièce du kit affiché : du palier de base, ou d'un
    -- palier de spécialité (le plus bas qui la donne).
    local origin = {}

    for _, tier in ipairs(tiers) do
        if tier.level <= level then
            local kit = (tier.teamID == teamID) and current or jobKit(C, tier.teamID, tier.job)
            for key in pairs(kit) do
                if origin[key] == nil then origin[key] = tier.level end
            end
        end
    end

    local owned, mine = {}, {}

    for key, item in pairs(current) do
        owned[key] = true
        if (origin[key] or 0) > 0 then item.spec = origin[key] end
        table.insert(mine, item)
    end

    sortItems(mine)

    local result = {
        level = level,
        stage = job.specialityStage or "",
        tiered = tiered,
        pieces = byKind(mine, "piece"),
        armes = byKind(mine, "arme"),
        equipement = byKind(mine, "equip"),
        paliers = {},
    }

    -- Chaque palier supérieur n'apporte que ce qu'aucun palier plus bas
    -- n'avait : une arme déjà acquise n'est pas une nouveauté.
    for _, tier in ipairs(tiers) do
        if tier.level > level then
            local kit = jobKit(C, tier.teamID, tier.job)
            local news = {}

            for key, item in pairs(kit) do
                if not owned[key] then
                    owned[key] = true
                    table.insert(news, item)
                end
            end

            if #news > 0 then
                sortItems(news)
                table.insert(result.paliers, {
                    level = tier.level,
                    stage = tier.job.specialityStage or "",
                    items = news,
                })
            end
        end
    end

    return result
end

-- Niveau GÉNÉRAL du joueur, celui que l'armurerie vérifie (sv_core de
-- limule_kits : variable DarkRP « level »).
function F4.GetGeneralLevel()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply.getDarkRPVar then return 0 end
    return tonumber(ply:getDarkRPVar("level")) or 0
end

--[[ Actualisation -------------------------------------------------------------
     La fiche garde sa mise en page en cache. Elle la refait dès que ce qui la
     nourrit change, même F4 ouvert :
       - les kits d'armes, de base comme de palier (config « kits » de
         limule_kits, réglée en jeu) : à chaque enregistrement, le serveur
         renvoie la config à tous les joueurs dans une table NEUVE, dont on
         compare la référence ;
       - les pièces de l'outil d'emplacement (rechargement de sa config,
         fortifications comprises) ;
       - les jobs et la config du F4 (paliers, niveaux requis).
-----------------------------------------------------------------------------]]

F4.KitVersion = F4.KitVersion or 0

function F4.InvalidateKits()
    F4.KitVersion = F4.KitVersion + 1
end

-- Enveloppes : une valeur rendue par un abonné couperait hook.Call.
hook.Add("GredEmplacementTool_ConfigLoaded", "LBDH.F4.Kits", function() F4.InvalidateKits() end)
hook.Add("LBDH.F4.ConfigChanged", "LBDH.F4.Kits", function() F4.InvalidateKits() end)

-- Empreinte de tout ce dont dépend le kit affiché. limule_kits tourne encore sur LimuleLib v2 : sa config se lit là,
-- si la v2 est toujours installée (le menu, lui, n'en dépend pas).
function F4.KitStamp()
    local SC = LimuleLib and LimuleLib.ServerConfig
    local values = SC and isfunction(SC.Get) and SC.Get("kits") or nil
    return F4.KitVersion .. ":" .. tostring(values) .. ":" .. tostring(limkitsConfig())
end

