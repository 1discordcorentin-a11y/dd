-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/cl_combat_menu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

    if not CLIENT then return end
net.Receive("Ark_SendChakraData", function()
    local len = net.ReadUInt(32)
    local chakraData = {}
    if len and len > 0 and len < 1048576 then
        local ok, result = pcall(function()
            local compressed = net.ReadData(len)
            local json = compressed and util.Decompress(compressed)
            return json and util.JSONToTable(json)
        end)
        if ok and result then chakraData = result end
    end
    LocalPlayer().Ark_Jutsus = chakraData.jutsus or {}
    LocalPlayer().Ark_ClanJutsus = chakraData.clan_jutsus or {}
    LocalPlayer().Ark_Natures = chakraData.natures or {}
    LocalPlayer().Ark_SubJutsus = chakraData.sub_jutsus or {}
    LocalPlayer().Ark_TaiJutsus = chakraData.taijutsus or {}
    LocalPlayer().Ark_KenJutsus = chakraData.kenjutsus or {}
    LocalPlayer().Ark_KG_Jutsus = chakraData.kg_jutsus or {}
    LocalPlayer().Ark_ClassJutsus = chakraData.class_jutsus or {}

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = {}

    for k,v in pairs(LocalPlayer().Ark_Jutsus or {}) do
        ARK_COMBAT.LearnedJutsus[k] = v
    end
    for k,v in pairs(LocalPlayer().Ark_ClanJutsus or {}) do
        ARK_COMBAT.LearnedJutsus[k] = v
    end

    for k, v in pairs(LocalPlayer().Ark_SubJutsus or {}) do
        ARK_COMBAT.LearnedJutsus[k] = v
    end

    for k, v in pairs(LocalPlayer().Ark_TaiJutsus or {}) do
        ARK_COMBAT.LearnedJutsus[k] = v
    end
    for k, v in pairs(LocalPlayer().Ark_KenJutsus or {}) do
        ARK_COMBAT.LearnedJutsus[k] = v
    end

    for k, v in pairs(LocalPlayer().Ark_KG_Jutsus or {}) do
        ARK_COMBAT.LearnedJutsus[k] = v
    end

    for k, v in pairs(LocalPlayer().Ark_ClassJutsus or {}) do
        ARK_COMBAT.LearnedJutsus[k] = v
    end

    hook.Run("Ark_JutsusUpdated")
end)

local syncRequested = false
local function RequestFullSync()
    if syncRequested then return end
    syncRequested = true
    net.Start("Ark_RequestFullChakraSync")
    net.SendToServer()

    timer.Simple(5, function() syncRequested = false end)
end

hook.Add("InitPostEntity", "ArkCombat_RequestChakraSync", function()
    timer.Simple(1, RequestFullSync)
end)

hook.Add("HUDPaint", "ArkCombat_EnsureSyncHUD", function()
    if not ARK_COMBAT.LearnedJutsus then RequestFullSync() end
end)

local FLAT_JUTSU_DATA = {}
local _jutsuCacheDirty = true
local _cachedLearnedJutsus = nil
local BuildJutsuCache


ARK_COMBAT = ARK_COMBAT or {}
ARK_COMBAT.EquippedJutsus = ARK_COMBAT.EquippedJutsus or {}
ARK_COMBAT.Cooldowns = ARK_COMBAT.Cooldowns or {}
    local favoriteJutsus = {}
    local favoriteLines  = {}
    local MAX_FAV_LINES    = 12
    local MAX_FAV_PER_LINE = 60
    -- Nom de ligne : 24 caracteres au plus, sans caractere de controle ni espace en bord
    -- (07/12/2026 : les lignes se renomment maintenant sur place, dans le menu).
    local NOM_LIGNE_MAX    = 24
    local function BornerNomLigne(name)
        local s = tostring(name or ""):gsub("%c", " ")
        s = s:gsub("^%s+", ""):gsub("%s+$", "")
        local out, n = {}, 0
        for ch in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
            n = n + 1
            if n > NOM_LIGNE_MAX then break end
            out[n] = ch
        end
        return table.concat(out)
    end

    local LEGACY_FAVORITES_FILE = "ark_combat_favorites.txt"
    local function GetFavoritesFile()
        local cid = LocalPlayer():GetNWInt("CharacterId", 0)
        if cid <= 0 then return nil end
        return string.format("ark_combat_favorites_%d.txt", cid)
    end

    -- Reconstruit le lookup plat depuis les lignes (appele apres toute modif).
    local function RebuildFavLookup()
        favoriteJutsus = {}
        for _, line in ipairs(favoriteLines) do
            for _, k in ipairs(line.keys or {}) do
                if k and k ~= "" then favoriteJutsus[k] = true end
            end
        end
    end

    local function EnsureDefaultLine()
        if #favoriteLines == 0 then
            favoriteLines[1] = { name = "Mes Favoris", keys = {} }
        end
    end

    -- Save DEBOUNCEE : evite de reecrire le fichier a chaque clic/deplacement.
    local favoritesPath
    local function SaveFavorites()
        local path = favoritesPath or GetFavoritesFile()
        if not path then return end
        local data = util.TableToJSON({version=2, lines=favoriteLines}, true)
        timer.Create("ArkCombat_Favoris_" .. path, 0.3, 1, function() file.Write(path, data) end)
    end

    local function LoadFavorites()
        local path = GetFavoritesFile()
        if path and favoritesPath == path then return end
        favoritesPath = path
        favoriteLines = {}
        if not path then EnsureDefaultLine() RebuildFavLookup() return end

        -- Migration de l'ancien fichier global -> par perso.
        if not file.Exists(path, "DATA") and file.Exists(LEGACY_FAVORITES_FILE, "DATA") then
            file.Write(path, file.Read(LEGACY_FAVORITES_FILE, "DATA") or "[]")
            file.Delete(LEGACY_FAVORITES_FILE)
        end

        local json = file.Exists(path, "DATA") and file.Read(path, "DATA") or "[]"
        local data = util.JSONToTable(json)

        if istable(data) and data.version == 2 and istable(data.lines) then
            for _, line in ipairs(data.lines) do
                if istable(line) and istable(line.keys) then
                    local keys = {}
                    for _, k in ipairs(line.keys) do if isstring(k) then keys[#keys + 1] = k end end
                    local nom = BornerNomLigne(line.name)
                    favoriteLines[#favoriteLines + 1] = { name = nom ~= "" and nom or "Favoris", keys = keys }
                end
            end
        elseif istable(data) then
            -- Ancien format v1 : liste plate de cles -> une seule ligne.
            local keys = {}
            for _, k in ipairs(data) do if isstring(k) then keys[#keys + 1] = k end end
            favoriteLines[1] = { name = "Mes Favoris", keys = keys }
        end

        EnsureDefaultLine()
        RebuildFavLookup()
    end

    -- ── Mutations (toutes -> RebuildFavLookup + SaveFavorites) ──────────────────
    local function FavRemove(key)
        for _, line in ipairs(favoriteLines) do
            for i = #line.keys, 1, -1 do
                if line.keys[i] == key then table.remove(line.keys, i) end
            end
        end
        RebuildFavLookup()
        SaveFavorites()
    end

    local function FavAddToLine(key, lineIdx)
        EnsureDefaultLine()
        local line = favoriteLines[lineIdx]
        if not line then return end
        FavRemove(key)                                  -- un jutsu vit dans UNE seule ligne
        if #line.keys >= MAX_FAV_PER_LINE then return end
        line.keys[#line.keys + 1] = key
        RebuildFavLookup()
        SaveFavorites()
    end

    local function FavLineIndexOf(key)
        for i, line in ipairs(favoriteLines) do
            for _, k in ipairs(line.keys) do if k == key then return i end end
        end
        return nil
    end

    local function FavToggleQuick(key)               -- ⭐ : ligne 1 par defaut
        if favoriteJutsus[key] then FavRemove(key) else FavAddToLine(key, 1) end
    end

    local function FavNewLine(name)
        if #favoriteLines >= MAX_FAV_LINES then return nil end
        local idx = #favoriteLines + 1
        local nom = BornerNomLigne(name)
        favoriteLines[idx] = { name = nom ~= "" and nom or ("Ligne " .. idx), keys = {} }
        SaveFavorites()
        return idx
    end

    local function FavDeleteLine(idx)
        if not favoriteLines[idx] then return end
        table.remove(favoriteLines, idx)
        EnsureDefaultLine()
        RebuildFavLookup()
        SaveFavorites()
    end

    local function FavRenameLine(idx, name)
        local nom = isstring(name) and BornerNomLigne(name) or ""
        if favoriteLines[idx] and nom ~= "" then
            favoriteLines[idx].name = nom
            SaveFavorites()
        end
    end

    local function FavMoveLine(idx, dir)             -- dir = -1 haut / +1 bas
        local j = idx + dir
        if favoriteLines[idx] and favoriteLines[j] then
            favoriteLines[idx], favoriteLines[j] = favoriteLines[j], favoriteLines[idx]
            SaveFavorites()
        end
    end

    local function FavMoveKey(key, dir)             -- reordonne dans sa ligne
        local li = FavLineIndexOf(key)
        if not li then return end
        local keys = favoriteLines[li].keys
        for i, k in ipairs(keys) do
            if k == key then
                local j = i + dir
                if keys[j] then keys[i], keys[j] = keys[j], keys[i] SaveFavorites() end
                return
            end
        end
    end

    -- Insere une cle dans lineIdx a la position pos (drag & drop). Retire d'abord la cle
    -- de toutes les lignes ; si elle etait AVANT pos dans la ligne cible, on decale pos de
    -- -1 pour compenser le retrait (reorder intra-ligne correct).
    local function FavInsertAt(key, lineIdx, pos)
        EnsureDefaultLine()
        local line = favoriteLines[lineIdx]
        if not line then return end
        for i, ln in ipairs(favoriteLines) do
            for k = #ln.keys, 1, -1 do
                if ln.keys[k] == key then
                    if i == lineIdx and pos and k < pos then pos = pos - 1 end
                    table.remove(ln.keys, k)
                end
            end
        end
        if #line.keys >= MAX_FAV_PER_LINE then RebuildFavLookup() SaveFavorites() return end
        pos = math.Clamp(pos or (#line.keys + 1), 1, #line.keys + 1)
        table.insert(line.keys, pos, key)
        RebuildFavLookup()
        SaveFavorites()
    end

    -- Repopule la grille (apres toute modif de favoris).
    function BuildJutsuCache()
        if not JUTSU_SKILL_TREES then return end
        if not _jutsuCacheDirty then return end
        table.Empty(FLAT_JUTSU_DATA)

        for natureName, tree in pairs(JUTSU_SKILL_TREES) do
            if type(tree) ~= "table" then continue end
            for key, data in pairs(tree) do
                if type(data) ~= "table" then continue end
                -- 08/12 (Toshi : « on voit encore les anciens spells de nature » sur les persos d'equilibrage et d'animation) :
                -- meme drapeau que les autres arbres. Natures V2 en mode 2 : la V1 est retiree (hide_from_inventory) ; le
                -- perso d'equilibrage listait tout le catalogue, et un perso d'animation gardait ses lignes V1 apprises.
                if data.hide_from_inventory then continue end
                data.nature = natureName
                FLAT_JUTSU_DATA[key] = data
            end
        end

        if ARK_CLANS then
            for clanName, clanData in pairs(ARK_CLANS) do
                if clanData.jutsu_tree then
                    for key, data in pairs(clanData.jutsu_tree) do
                        if type(data) ~= "table" then continue end
                        data.isClanJutsu = true
                        data.clanName = clanName
                        FLAT_JUTSU_DATA[key] = data
                    end
                end
            end
        end

        if SUB_JUTSU_TREE then
            for key, data in pairs(SUB_JUTSU_TREE) do
                if type(data) ~= "table" then continue end
                -- RETIREE DU JEU : le menu de combat ingerait tout l'arbre sans
                -- filtre, donc une technique masquee ailleurs restait equipable
                -- ici (ancienne Voie du Fer, 28 septembre). Meme drapeau que
                -- partout : `hide_from_inventory`.
                if data.hide_from_inventory then continue end
                data.isSubJutsu = true
                FLAT_JUTSU_DATA[key] = data
            end
        end

        if TAIJUTSU_TREE then
            for key, data in pairs(TAIJUTSU_TREE) do
                if type(data) ~= "table" then continue end
                if data.hide_from_inventory then continue end
                data.isTaijutsu = true
                FLAT_JUTSU_DATA[key] = data
            end
        end

        if KENJUTSU_TREE then
            for key, data in pairs(KENJUTSU_TREE) do
                if type(data) ~= "table" then continue end
                if data.hide_from_inventory then continue end
                data.isKenjutsu = true
                data.category = data.category or "Kenjutsu"
                FLAT_JUTSU_DATA[key] = data
            end
        end

        if KENJUTSU_EXPERT_TREE then
            for key, data in pairs(KENJUTSU_EXPERT_TREE) do
                if type(data) ~= "table" then continue end
                -- Les trois premieres techniques expertes sont retirees du jeu
                -- (28 septembre). Sans ce test elles restaient equipables ici :
                -- l'arbre du personnage les cachait, le menu de combat non.
                if data.hide_from_inventory then continue end
                data.isKenjutsu = true
                data.category = data.category or "Kenjutsu Expert"
                FLAT_JUTSU_DATA[key] = data
            end
        end

        -- BUKIJUTSU (12/12/2026) : troisieme art de combat, range dans son propre groupe de l'onglet Art.
        if BUKIJUTSU_TREE then
            for key, data in pairs(BUKIJUTSU_TREE) do
                if type(data) ~= "table" then continue end
                if data.hide_from_inventory then continue end
                data.isBukijutsu = true
                FLAT_JUTSU_DATA[key] = data
            end
        end

        -- TECHNIQUES D'ARMES (Rita, 23/11/2026) : chaque module d'arme ajoute son arbre ici.
        local arbresArmes = {}
        hook.Run("ARK_TechniquesArmes", arbresArmes)
        for nomArme, arbre in pairs(arbresArmes) do
            for key, data in pairs(arbre) do
                if type(data) == "table" and not data.hide_from_inventory then
                    data.isArme = true
                    data.armeNom = nomArme
                    data.category = data.category or "Arme"
                    FLAT_JUTSU_DATA[key] = data
                end
            end
        end

        if ARK_KEKKEI_GENKAI_TREES then
            for kgName, tree in pairs(ARK_KEKKEI_GENKAI_TREES) do
                for key, data in pairs(tree) do
                    data.isKG = true
                    data.kgName = kgName
                    FLAT_JUTSU_DATA[key] = data
                end
            end
        end

        if CLASS_SKILL_TREES then
            for className, classData in pairs(CLASS_SKILL_TREES) do
                if classData.jutsus then
                    for key, data in pairs(classData.jutsus) do
                        data.isClassJutsu = true
                        data.className = className
                        FLAT_JUTSU_DATA[key] = data
                    end
                end
            end
        end

        ARK_COMBAT.JutsuNameIndex = {}
        for key, data in pairs(FLAT_JUTSU_DATA) do
            ARK_COMBAT.JutsuNameIndex[string.lower(data.name or key)] = key
        end

        ARK_COMBAT.JutsuDataCache = FLAT_JUTSU_DATA
        _jutsuCacheDirty = false
        -- Les icones sont chargees progressivement par le nouveau menu.
    end

    local function GetLearnedJutsus()
        -- techniques d'une arme (Rita) : elles suivent l'arme equipee, relues a chaque appel
        if _cachedLearnedJutsus then
            hook.Run("ARK_TechniquesConnues", LocalPlayer(), _cachedLearnedJutsus)
            return _cachedLearnedJutsus
        end
        local ply = LocalPlayer()
        if not IsValid(ply) then return {} end
        local merged = {}
        -- PERSONNAGE D'EQUILIBRAGE (ark_equilibreur) : toute technique, au niveau choisi (sinon
        -- le max). Le serveur rejuge tout ; ceci n'est que l'affichage.
        if ply:GetNWBool("Ark_PersoEquilibrage", false) then
            BuildJutsuCache()
            local choisis = ARK_EQUILIBRAGE_CL and ARK_EQUILIBRAGE_CL.Niveaux or {}
            for k, d in pairs(FLAT_JUTSU_DATA or {}) do
                if istable(d) and d.category ~= "Staff" and not d.admin_only then
                    local max = tonumber(d.max_level) or #(d.levels or {})
                    merged[k] = choisis[k] or math.max(1, max)
                end
            end
            _cachedLearnedJutsus = merged
            return merged
        end
        for k, v in pairs(ply.Ark_Jutsus or {}) do merged[k] = v end
        for k, v in pairs(ply.Ark_ClanJutsus or {}) do merged[k] = v end
        for k, v in pairs(ply.Ark_SubJutsus or {}) do merged[k] = v end
        for k, v in pairs(ply.Ark_TaiJutsus or {}) do merged[k] = v end
        for k, v in pairs(ply.Ark_KenJutsus or {}) do merged[k] = v end
        for k, v in pairs(ply.Ark_KG_Jutsus or {}) do merged[k] = v end
        for k, v in pairs(ply.Ark_ClassJutsus or {}) do merged[k] = v end
        hook.Run("ARK_TechniquesConnues", ply, merged)
        _cachedLearnedJutsus = merged
        return merged
    end

local STAT_LABELS = {
    chakra_cost          = "Coût Chakra",
    cooldown             = "Cooldown",
    duration             = "Durée",
    damage               = "Dégâts",
    heal                 = "Soin",
    self_damage          = "Dégâts subis",

    speed_bonus          = "Vitesse",
    vitesse_pourcent     = "Vitesse",   -- report-bug #17 (Kanban absent), 22/12 : Instinct sauvage, rendu « +13% »
    run_speed_add        = "Vitesse de course",
    slow                 = "Ralentissement",
    dodge                = "Esquive",

    resistance           = "Résistance",
    damage_resistance    = "Résistance (phys. + jutsu)",
    damage_bonus         = "Bonus dégâts",
    damage_bonus_pct     = "Bonus dégâts",
    damage_bonus_physical = "Bonus dégâts physiques",
    damage_bonus_jutsu   = "Bonus dégâts jutsu",
    resistance_pct       = "Résistance",
    move_speed_bonus     = "Vitesse (déplacement)",
    hp_bonus_percent       = "PV max",
    health               = "PV de l'invocation",
    chakra_drain         = "Drain chakra",
    dmg                  = "Bonus dégâts",
    dmg_physical         = "Dégâts physiques",
    dmg_jutsu            = "Dégâts jutsu",

    chakra_regen         = "Régénération chakra",
    chakra_regen_bonus   = "Régénération chakra",

    hit_count            = "Coups",
    count                = "Projectiles",
    projectile_speed     = "Vitesse projectile",
    spread               = "Dispersion",
    hitbox               = "Hitbox",

    tenketsu_close_left  = "Tenketsu fermés (gauche)",
    tenketsu_close_right = "Tenketsu fermés (droite)",
    close_tenketsu       = "Tenketsu fermés",
    bonus_damage_per_tenketsu = "Bonus par tenketsu",

    bleed                = "Saignement",
    poison               = "Poison",
    burnDamage           = "Brûlure",
    burnDuration         = "Durée brûlure",

    root_duration        = "Immobilisation",
    silence_duration     = "Silence",
    fear_duration        = "Effroi",

    range                = "Portée",
    aoe                  = "Zone",

    -- sceau a charger (Hokai no In)
    palier1_degats       = "Dégâts sans charge",
    palier5_degats       = "Dégâts à pleine charge",
    charge_max           = "Charge max",
    chakra_par_seconde   = "Chakra pendant la charge",
    duree_sceau          = "Vie du sceau",

    -- Sceau de la Centaine
    soin_pv_activation            = "PV rendus à l'activation",
    soin_chakra_activation        = "Chakra rendu à l'activation",
    regen_pv_par_seconde          = "Régénération des PV",
    epuisement_duree              = "Épuisement",
    epuisement_chakra_par_seconde = "Chakra perdu (épuisement)",

    -- Taiyōgan (soleil éternel)
    soleils_nombre   = "Soleils",
    soleils_duree    = "Vie des soleils",
    soleils_cooldown = "Recharge des soleils",
    soleil_degats    = "Dégâts d'un soleil",
    soleil_rayon     = "Rayon de l'éclat",
    soleil_vitesse   = "Vitesse d'un soleil",
    brulure_duree    = "Brûlure",
    brulure_degats   = "Brûlure par tick",

    -- Katon : Dragon de Feu
    attraction_force = "Attraction du tourbillon",
}

local PERCENT_01_KEYS = {
    damage_bonus = true,
    damage_bonus_pct = true,
    resistance_pct = true,

    resistance = true,
    dmg = true,
    bonus_damage_per_tenketsu = true,
    move_speed_bonus = true,
    damage_bonus_physical = true,
    damage_bonus_jutsu = true,
    soin_pv_activation = true,
    soin_chakra_activation = true,
}

local PERCENT_DIRECT_KEYS = {
    speed_bonus = true,
    slow = true,
    dodge = true,
    bonus_melee = true,
    dmg_physical = true,
    dmg_jutsu = true,
    perception = true,
    genjutsu_power = true,
    -- report-bug #17 (Kanban absent), 22/12 : l'Instinct sauvage (Hoshigaki) multiplie la vitesse par
    -- 1 + vitesse_pourcent / 100 depuis le 07/11 (hoshigaki_instinct_sauvage.lua) ; la cle s'affichait « 13 » tout nu.
    vitesse_pourcent = true,
}

-- report-bug #4 (Kanban absent), 22/12 : la vitesse des Huit Portes n'est PAS un pourcentage. sv_tai_gates.lua
-- la pose telle quelle en couche de vitesse « gate », et ARK_RecalculateFinalSpeed (ark_core/speed/sv_speed.lua)
-- AJOUTE en u/s une couche de 5 ou plus (en dessous, elle multiplie). Le panel la regle en u/s (libelle
-- « buffs: speed_bonus », pas de 10, jusqu'a 2000). L'ecran disait « +55 % » pour +55 u/s.
-- speed_bonus n'a pas le meme sens partout (vrai pourcentage pour les Mangekyou) : seules les Portes changent.
local SPEED_BONUS_EN_UNITES = {}
for i = 1, 8 do SPEED_BONUS_EN_UNITES["tai_gate_" .. i] = true end

local function VitesseCouche(value)
    -- Meme regle que ARK_RecalculateFinalSpeed : |v| >= 5 s'ajoute en u/s, en dessous v multiplie (v < 0 : 1 + v).
    if value ~= 0 and math.abs(value) < 5 then
        local mult = value < 0 and (1 + value) or value
        local pct = math.Round((mult - 1) * 100)
        return (pct >= 0 and "+" or "") .. pct .. "%"
    end
    return (value >= 0 and "+" or "") .. math.Round(value) .. " u/s"
end

local FACTOR_100_KEYS = {
    chakra_regen_bonus = true,
    chakra_regen = true,
}

local UNIT_SUFFIX = {
    -- Ajout brut en unites/s, surtout PAS un pourcentage : la cle speed_bonus,
    -- elle, est rendue en "+X%" alors qu'elle vaut tantot 0.08, tantot 880.
    run_speed_add = "u/s",
    duration = "s",
    cooldown = "s",
    range = "u",
    aoe = "u",
    auraRadius = "u",
    detection_radius = "u",
    charge_max = " s",
    duree_sceau = " s",
    chakra_par_seconde = " / s",
    epuisement_duree = " s",
    soleils_duree = " s",
    soleils_cooldown = " s",
    soleil_rayon = " u",
    soleil_vitesse = " u/s",
    brulure_duree = " s",
    attraction_force = " u/s",
}

-- jutsuKey (facultatif) : la technique affichee, pour les cles dont le sens change d'une technique a l'autre.
local function FormatStat(key, value, jutsuKey)
    if type(value) ~= "number" then return tostring(value) end

    if key == "speed_bonus" and jutsuKey and SPEED_BONUS_EN_UNITES[jutsuKey] then
        return VitesseCouche(value)
    end

    if key == "damage_resistance" or key == "resistance" then
        local pct = (value > 0 and value <= 1) and (value * 100) or value
        return "+" .. math.Round(pct) .. "%"
    end
    if key == "hp_bonus_percent" then
        return "+" .. math.Round(value) .. "%"
    end
    if key == "chakra_drain" then
        return tostring(math.Round(value)) .. "/s"
    end
    -- parts du maximum par seconde (sceau de la centaine)
    if key == "regen_pv_par_seconde" then return "+" .. math.Round(value * 100, 1) .. "% / s" end
    if key == "epuisement_chakra_par_seconde" then return "-" .. math.Round(value * 100, 1) .. "% / s" end

    if PERCENT_01_KEYS[key] then return "+" .. math.Round(value * 100) .. "%" end
    if PERCENT_DIRECT_KEYS[key] then return "+" .. math.Round(value) .. "%" end
    if FACTOR_100_KEYS[key] then return "+" .. math.Round(value * 100) .. "%" end
    if UNIT_SUFFIX[key] then return value .. UNIT_SUFFIX[key] end

    return tostring(value)
end

    local function GetDisplayLevelData(jutsuKey, viewLevel, baseLevel)
        if not baseLevel or not jutsuKey or not viewLevel then return baseLevel end
        if ARK_EQ and ARK_EQ.ApplyToConfig then
            return ARK_EQ.ApplyToConfig(baseLevel, jutsuKey, viewLevel) or baseLevel
        end
        return baseLevel
    end

-- Pont de donnees : conserve les arbres, favoris et regles du combat existant.
ARK_COMBAT.MenuData = {
    Catalogue = function() BuildJutsuCache() return FLAT_JUTSU_DATA end,
    Learned = GetLearnedJutsus,
    Favorites = function() return favoriteJutsus, favoriteLines end,
    LoadFavorites = LoadFavorites,
    ToggleFavorite = FavToggleQuick,
    NewLine = FavNewLine, DeleteLine = FavDeleteLine, RenameLine = FavRenameLine,
    MoveLine = FavMoveLine, MoveFavorite = FavMoveKey, AddFavorite = FavAddToLine,
    RemoveFavorite = FavRemove, InsertFavorite = FavInsertAt, FavoriteLine = FavLineIndexOf,
    FavLimits = { lignes = MAX_FAV_LINES, parLigne = MAX_FAV_PER_LINE, nom = NOM_LIGNE_MAX },
    Level = GetDisplayLevelData,
    StatLabels = STAT_LABELS, FormatStat = FormatStat,
    RequestSync = RequestFullSync,
}

hook.Add("Ark_JutsusUpdated", "ArkCombat_RepopulateOnSync", function()
    _jutsuCacheDirty = true
    _cachedLearnedJutsus = nil
    BuildJutsuCache()
end)
hook.Remove("Ark_JutsusUpdated", "ArkCombat_SilentPreBuild")
net.Receive("ArkCombat_SendSlots", function()
    local count, slots = net.ReadUInt(4), {}
    for _ = 1, count do
        local slot, key = net.ReadUInt(4), net.ReadString()
        if slot >= 1 and slot <= ARK_SLOTS_MEDICAUX.MAX and key ~= "" then slots[slot] = key end
    end
    if ARK_COMBAT.Interface then ARK_COMBAT.Interface.ReceiveSlots(slots)
    else ARK_COMBAT.EquippedJutsus = slots end
end)
-- Debut de chaque recharge, pour le balayage du slot. Une reduction en cours
-- (fin avancee) garde le debut : le cadran saute en avant, il ne repart pas plein.
ARK_COMBAT.CooldownStart = ARK_COMBAT.CooldownStart or {}
net.Receive("ArkCombat_UpdateCooldowns", function()
    local count, now = net.ReadUInt(8), CurTime()
    local starts = ARK_COMBAT.CooldownStart
    for _ = 1, count do
        local key, duration = net.ReadString(), net.ReadFloat()
        local prevEnd, newEnd = ARK_COMBAT.Cooldowns[key], now + duration
        if not (prevEnd and prevEnd > now and newEnd <= prevEnd and starts[key]) then
            starts[key] = now
        end
        ARK_COMBAT.Cooldowns[key] = newEnd
    end
end)
function ARK_COMBAT.OpenMenu()
    if ARK_COMBAT.Interface then ARK_COMBAT.Interface.Open() end
end
-- OUVERTURE DIRECTE (06/12/2026, Slayn : « je veux que ce soit direct, vraiment direct »). La touche du menu
-- passait par le serveur (Ark_ToggleCombatMenu -> ARK_COMBAT_Open) : un aller-retour avant chaque ouverture.
-- Le menu s'ouvre maintenant tout de suite ; l'ouverture previent le serveur (ArkCombat_OpenMenu, dans
-- cl_combat_interface.lua), qui note l'etat et referme s'il refuse (possession, araignee, bulle).
-- Ce que le client sait deja refuser ne s'ouvre pas du tout.
function ARK_COMBAT.ToggleMenu()
    local U = ARK_COMBAT.Interface
    if U and U.IsOpen and U.IsOpen() then U.Close() return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:GetNWBool("Ark_Bakuton_ControllingSpider", false) or lp:GetNWBool("Ark_BububleActive", false) then return end
    if ARK_POSSESSION and ARK_POSSESSION.IsInvolved and ARK_POSSESSION.IsInvolved(lp) then return end
    ARK_COMBAT.OpenMenu()
end
net.Receive("ARK_COMBAT_Open", ARK_COMBAT.OpenMenu)
local function CloseMenu()
    if ARK_COMBAT.Interface then ARK_COMBAT.Interface.Close() end
end
net.Receive("ARK_COMBAT_Close", CloseMenu)
net.Receive("ArkCombat_ForceCloseMenu", CloseMenu)

