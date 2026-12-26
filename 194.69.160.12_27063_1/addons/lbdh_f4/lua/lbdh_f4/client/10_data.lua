-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/10_data.lua
--[[---------------------------------------------------------------------------
    LBDH — Menu F4 · construction des listes (reprise de cl_data.lua)
    ---------------------------------------------------------------------------
    Transforme RPExtraTeams en ce que le menu affiche : camps, régiments,
    groupes de spécialité, métiers civils, postes staff. Dans l'écran des
    postes, regiment.jobs + regiment.roles + regiment.others remplissent
    l'onglet Grades, regiment.groupOrder l'onglet Spécialités et
    regiment.squad l'onglet Escouade.

    Point clé : la liste des RÉGIMENTS est DÉDUITE des jobs. L'ancienne version
    la lisait dans une table écrite à la main, qui contenait encore le 506th PIR
    et le 8. Fallschirmjäger après la suppression de leurs jobs : deux cartes
    ouvrant sur une liste vide, sans message. Un régiment n'existe désormais que
    s'il a au moins un poste.

    Tout est mis en cache : reconstruire ces listes à chaque frame de Paint
    (comme le faisaient les compteurs de joueurs) coûte cher pour rien.
-----------------------------------------------------------------------------]]

local F4 = LBDH.F4

F4.Data = F4.Data or {}

local cache = nil
local playerCountsAt = 0

local PLAYER_COUNT_INTERVAL = 1

-- Les animateurs ne sont pas staff (F4.IsStaff, shared/20_access.lua), mais ce sont eux qui
-- montent les événements.
function F4.IsAnimator(ply)
    ply = ply or LocalPlayer()
    if not IsValid(ply) then return false end

    return string.find(string.lower(ply:GetUserGroup() or ""), "anim", 1, true) ~= nil
end

--[[---------------------------------------------------------------------------
    NIVEAUX ET SPÉCIALITÉS
-----------------------------------------------------------------------------]]

-- Niveau général du joueur, tel que le comparent les jobs à champ `level`.
function F4.GetPlayerLevel()
    local ply = LocalPlayer()
    if not IsValid(ply) then return 0 end

    local value = ply:GetNWInt("WW2SpecXP", -1)
    if value >= 0 then return value end

    value = ply:GetNWInt("SpecLevel", -1)
    if value >= 0 then return value end

    if ply.getDarkRPVar then
        local level = ply:getDarkRPVar("level")
        if tonumber(level) then return tonumber(level) end
    end

    value = ply:GetNWInt("level", -1)
    if value >= 0 then return value end

    return 0
end

function F4.GetRequiredLevel(jobData)
    if not istable(jobData) then return 0 end
    return tonumber(jobData.level) or 0
end

-- Progression du joueur dans une spécialité, fournie par lbdh_specialites.
-- Repli sur la variable réseau LBDH_SpecialityXP_<groupe>, qui porte le niveau,
-- si l'addon n'a pas encore transmis ses données.
function F4.GetSpecialityInfo(jobData)
    local group = istable(jobData) and jobData.specialityGroup
    if not group then return nil end

    if LBDH_SPEC and isfunction(LBDH_SPEC.GetClientData) and isfunction(LBDH_SPEC.XPToNext) then
        local data = LBDH_SPEC.GetClientData(group)

        return {
            level = data.level or 0,
            xp = data.xp or 0,
            needed = LBDH_SPEC.XPToNext(data.level or 0) or 0,
            playtime = data.playtime or 0,
        }
    end

    local ply = LocalPlayer()
    local level = IsValid(ply) and ply:GetNWInt("LBDH_SpecialityXP_" .. tostring(group), 0) or 0

    return { level = level, xp = 0, needed = 0, playtime = 0 }
end

--[[---------------------------------------------------------------------------
    DISPONIBILITÉ D'UN POSTE
    ---------------------------------------------------------------------------
    Le serveur reste seul juge (lbdh_specialites, whitelist, customCheck). Le
    menu se contente d'indiquer ce qu'il sait, et n'empêche jamais un clic pour
    un motif qu'il ne maîtrise pas : c'est ce qui rendait autrefois le bouton
    « Changer de profession » silencieusement inopérant quand le cache local de
    spécialité n'était pas encore arrivé.
-----------------------------------------------------------------------------]]

-- Renvoie : disponible (bool), motif (string ou nil), sous la forme des info-bulles du menu.
function F4.GetJobAvailability(jobData)
    local required = F4.GetRequiredLevel(jobData)
    if required <= 0 then return true, nil end

    if jobData.specialityGroup and jobData.specialityGroup ~= "" then
        local info = F4.GetSpecialityInfo(jobData)
        local level = info and info.level or 0

        if level >= required then return true, nil end
        return false, "Spé requise : " .. required
    end

    local level = F4.GetPlayerLevel()
    if level >= required then return true, nil end

    return false, "Niveau requis : " .. required
end

--[[---------------------------------------------------------------------------
    CONSTRUCTION
-----------------------------------------------------------------------------]]

local function newRegiment(name, side)
    local info = F4.GetRegimentInfo(name)

    return {
        name = name,
        side = side,
        display = F4.RegimentDisplayName(name),
        corps = info and info.corps,
        background = info and info.background,
        logo = info and info.logo,
        order = (info and info.order) or 99,
        jobs = {},
        groups = {},
        groupOrder = {},
        squad = {},
        roles = {}, -- rôles affichés en ligne avec les grades (f4InlineRole)
        others = {},
        playerCount = 0,
    }
end

local function jobEntry(teamID, jobData)
    return {
        teamID = teamID,
        job = jobData,
        -- Ce que le menu affiche : sans le suffixe de régiment, redondant avec
        -- le fil d'Ariane et la fiche du poste.
        name = F4.ShortJobName(jobData.name),
        tier = F4.GetTierOf(jobData),
        order = tonumber(jobData.sortOrder) or 0,
        level = F4.GetRequiredLevel(jobData),
    }
end

-- Grades d'abord par tier (hommes du rang, sous-officiers, officiers), puis par
-- sortOrder : l'ordre de la hiérarchie, pas celui de la table Lua.
local function sortJobs(list)
    table.sort(list, function(a, b)
        local rankA, rankB = F4.TierRank(a.tier), F4.TierRank(b.tier)
        if rankA ~= rankB then return rankA < rankB end
        if a.order ~= b.order then return a.order < b.order end
        return a.name < b.name
    end)
end

local function build()
    local data = {
        sides = {},
        sideOrder = {},
        civil = {},
        civilGroups = {},
        civilGroupOrder = {},
        event = {},
        staff = {},
        byTeam = {},
        jobCount = 0,
    }

    for _, sideID in ipairs(F4.Config.SideOrder) do
        local info = F4.GetSideInfo(sideID)

        data.sides[sideID] = {
            id = sideID,
            info = info,
            regiments = {},
            regimentOrder = {},
            jobCount = 0,
            playerCount = 0,
        }

        table.insert(data.sideOrder, sideID)
    end

    for teamID, jobData in pairs(F4.GetJobs()) do
        if istable(jobData) and jobData.name then
            local entry = jobEntry(teamID, jobData)
            data.byTeam[teamID] = entry
            data.jobCount = data.jobCount + 1

            local side = data.sides[jobData.side or ""]

            -- Testé en premier : un job d'événement peut porter un camp (pour le
            -- tir ami, les kits…) sans quitter l'onglet Événement. Un
            -- emplacement vide n'apparaît nulle part (jobs.lua, LBDH_EventJob).
            -- Poste retiré (f4Hidden) : gardé dans byTeam pour qui l'occupe
            -- encore, mais rangé dans aucune liste du menu.
            if jobData.f4Hidden then
                entry.hidden = true
            elseif jobData.isEvent then
                if jobData.eventActive then table.insert(data.event, entry) end
            elseif F4.IsStaffJob(jobData) then
                table.insert(data.staff, entry)
            elseif side and jobData.regiment then
                local regiment = side.regiments[jobData.regiment]

                if not regiment then
                    regiment = newRegiment(jobData.regiment, jobData.side)
                    side.regiments[jobData.regiment] = regiment
                    table.insert(side.regimentOrder, regiment)
                end

                side.jobCount = side.jobCount + 1

                -- Quatre familles cohabitent dans un régiment depuis que les
                -- spécialités ont rejoint les régiments principaux : les grades
                -- (rankTier), les rôles d'escouade, les spécialités à paliers
                -- (regroupées par specialityGroup) et les postes libres comme
                -- le Formateur, relégués en fin de liste.
                if jobData.f4InlineRole then
                    -- Rôle affiché en ligne avec les grades (ex. Anti-Air /
                    -- Flakartillerist). Prioritaire sur squadSpeciality : le job
                    -- garde ce flag pour son règlement, mais n'est pas relégué
                    -- dans la section repliable "Spécialités d'escouade".
                    table.insert(regiment.roles, entry)
                elseif jobData.squadSpeciality then
                    table.insert(regiment.squad, entry)
                elseif jobData.specialityGroup then
                    local groupID = tostring(jobData.specialityGroup)
                    local group = regiment.groups[groupID]

                    if not group then
                        group = {
                            id = groupID,
                            title = F4.SpecialityTitle(groupID, jobData.specialityTitle or entry.name),
                            icon = jobData.icon,
                            jobs = {},
                            order = entry.order,
                        }
                        regiment.groups[groupID] = group
                        table.insert(regiment.groupOrder, group)
                    end

                    group.order = math.min(group.order, entry.order)
                    table.insert(group.jobs, entry)
                elseif jobData.rankTier then
                    table.insert(regiment.jobs, entry)
                else
                    table.insert(regiment.others, entry)
                end
            elseif F4.IsCivilJob(jobData) then
                -- Groupe dépliant d'après la catégorie DarkRP (le Clergé),
                -- sinon à plat (F4.Config.CivilGroups).
                local groupInfo = F4.GetCivilGroupInfo(jobData.category)

                if groupInfo then
                    local groupID = tostring(jobData.category)
                    local group = data.civilGroups[groupID]

                    if not group then
                        group = {
                            id = groupID,
                            title = groupInfo.title or groupID,
                            icon = groupInfo.icon,
                            order = tonumber(groupInfo.order) or 99,
                            jobs = {},
                        }
                        data.civilGroups[groupID] = group
                        table.insert(data.civilGroupOrder, group)
                    end

                    table.insert(group.jobs, entry)
                else
                    table.insert(data.civil, entry)
                end
            end
        end
    end

    -- Tris finaux.
    for _, side in pairs(data.sides) do
        table.sort(side.regimentOrder, function(a, b)
            if a.order ~= b.order then return a.order < b.order end
            return a.display < b.display
        end)

        for _, regiment in ipairs(side.regimentOrder) do
            sortJobs(regiment.jobs)
            sortJobs(regiment.roles)
            sortJobs(regiment.squad)
            sortJobs(regiment.others)

            table.sort(regiment.groupOrder, function(a, b)
                if a.order ~= b.order then return a.order < b.order end
                return a.title < b.title
            end)

            -- Paliers d'une spécialité : du plus accessible au plus élevé.
            for _, group in ipairs(regiment.groupOrder) do
                table.sort(group.jobs, function(a, b)
                    if a.level ~= b.level then return a.level < b.level end
                    return a.order < b.order
                end)
            end
        end
    end

    sortJobs(data.civil)
    sortJobs(data.event)
    sortJobs(data.staff)

    table.sort(data.civilGroupOrder, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.title < b.title
    end)

    for _, group in ipairs(data.civilGroupOrder) do
        sortJobs(group.jobs)
    end

    return data
end

-- Onglet Événement : pour tout le monde dès qu'un emplacement est rempli, et en
-- permanence pour le staff et les animateurs, qui préparent les événements et
-- doivent pouvoir vérifier l'onglet même vide.
function F4.ShowEventTab()
    if #F4.GetData().event > 0 then return true end
    return F4.IsStaff() or F4.IsAnimator()
end

function F4.InvalidateData()
    cache = nil
end

function F4.GetData()
    if not cache then
        cache = build()
        playerCountsAt = 0
    end

    F4.RefreshPlayerCounts()
    return cache
end

--[[---------------------------------------------------------------------------
    COMPTEURS DE JOUEURS
    ---------------------------------------------------------------------------
    Comptés une fois par seconde pour tout le menu. L'ancienne version appelait
    team.GetPlayers() dans le Paint de CHAQUE ligne de poste, à chaque frame.
-----------------------------------------------------------------------------]]

function F4.RefreshPlayerCounts(force)
    if not cache then return end
    if not force and (CurTime() - playerCountsAt) < PLAYER_COUNT_INTERVAL then return end

    playerCountsAt = CurTime()

    for _, entry in pairs(cache.byTeam) do
        entry.playerCount = 0
    end

    for _, side in pairs(cache.sides) do
        side.playerCount = 0
        for _, regiment in ipairs(side.regimentOrder) do
            regiment.playerCount = 0
        end
    end

    for _, ply in ipairs(player.GetAll()) do
        local entry = cache.byTeam[ply:Team()]

        if entry then
            entry.playerCount = entry.playerCount + 1

            local jobData = entry.job
            local side = cache.sides[jobData.side or ""]

            if side then
                side.playerCount = side.playerCount + 1

                local regiment = side.regiments[jobData.regiment or ""]
                if regiment then regiment.playerCount = regiment.playerCount + 1 end
            end
        end
    end
end

function F4.GetSideData(sideID)
    return F4.GetData().sides[sideID or ""]
end

function F4.GetRegimentData(sideID, regimentName)
    local side = F4.GetSideData(sideID)
    if not side then return nil end
    return side.regiments[regimentName or ""]
end

function F4.GetEntryFor(teamID)
    return F4.GetData().byTeam[teamID or -1]
end

function F4.GetCurrentEntry()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil end
    return F4.GetEntryFor(ply:Team())
end

--[[---------------------------------------------------------------------------
    ARMEMENT
    ---------------------------------------------------------------------------
    Nom lisible des armes d'un poste, pour la fiche : « Garand » vaut mieux que
    « tfa_gmod_m1garand ».
-----------------------------------------------------------------------------]]

local weaponNames = nil

local function buildWeaponNames()
    weaponNames = {}

    for _, wep in ipairs(weapons.GetList()) do
        if wep.ClassName then
            weaponNames[wep.ClassName] = wep.PrintName or wep.ClassName
        end
    end
end

function F4.GetWeaponNames(jobData)
    if not istable(jobData) or not istable(jobData.weapons) then return {} end
    if not weaponNames then buildWeaponNames() end

    local names = {}

    for _, class in ipairs(jobData.weapons) do
        if isstring(class) and class ~= "" then
            table.insert(names, weaponNames[class] or class)
        end
    end

    return names
end

-- Les jobs peuvent changer après coup (resync, rechargement) : le cache doit
-- suivre au lieu de figer une photo obsolète.
hook.Add("LBDH.F4.ConfigChanged", "LBDH.F4.InvalidateData", function() F4.InvalidateData() end)

