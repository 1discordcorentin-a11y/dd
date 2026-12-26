-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/shared/20_access.lua
--[[---------------------------------------------------------------------------
    LBDH — Menu F4 · droits d'accès aux entités
    ---------------------------------------------------------------------------
    Une seule règle, utilisée aux deux bouts :
      - le client s'en sert pour afficher ou griser une entité dans le menu ;
      - le serveur s'en sert pour accepter ou refuser le /buy correspondant
        (sv_entities.lua), sinon il suffirait de taper la commande au chat.

    Clés reconnues sur une entrée d'entité, du plus large au plus précis. Le
    joueur passe s'il valide AU MOINS UNE condition :
      universal            = true                -> tout le monde
      allowedSides         = { "US", "ALL" }     -> un camp entier
      allowedRegiments     = { "..." }           -> tous les grades d'un régiment
      allowedRankTiers     = { "Officiers" }     -> un tier, tous régiments
      allowedRegimentTiers = { { regiment, tiers } }
      allowedJobs          = { "..." }           -> des jobs nommés
      allowedRankKeywords  = { "Colonel" }       -> nom de grade contenant le mot

    Sans aucune clé, personne n'y a accès : une entité mal configurée se voit
    tout de suite au lieu d'être ouverte à tous par accident.
-----------------------------------------------------------------------------]]

local F4 = LBDH.F4

--[[---------------------------------------------------------------------------
    ACCÈS STAFF
    ---------------------------------------------------------------------------
    Une seule règle aux deux bouts : le client s'en sert pour montrer l'onglet
    Staff, le serveur pour accepter un poste staff (server/20_jobs.lua).

    D'abord la permission lbdh.f4.staff (CAMI / SAM), pour qu'ajouter un rang staff
    ne demande plus de modifier du Lua. La liste de groupes reste en second
    recours : sur ce serveur, les grades staff ne sont pas tous branchés sous
    « Helpeur » dans SAM, et les animateurs ne sont jamais staff.
-----------------------------------------------------------------------------]]

local STAFF_GROUPS = {
    ["helpeur"] = true,
    ["moderateur"] = true,
    ["administrateur"] = true,
    ["super_admin"]    = true,
    ["admin"] = true,
    ["superadmin"] = true,
    ["developpeur"] = true,
}

-- Côté client, sans joueur : soi-même. Les permissions des autres joueurs ne sont connues que du serveur.
function F4.IsStaff(ply)
    if CLIENT then ply = ply or LocalPlayer() end
    if not IsValid(ply) then return false end

    local group = string.lower(ply:GetUserGroup() or "")
    if string.find(group, "anim", 1, true) then return false end

    if (SERVER or ply == LocalPlayer()) and Limule.Perm.Has(ply, F4.Config.StaffPermission) then return true end

    if STAFF_GROUPS[group] then return true end

    if ply:IsAdmin() or ply:IsSuperAdmin() then return true end

    return false
end

--[[---------------------------------------------------------------------------
    GRADE POUR L'ACHAT
    ---------------------------------------------------------------------------
    Une spécialité (médecin, génie, artillerie, reconnaissance, lance-flammes,
    anti-air) n'a volontairement pas de grade : le classement par rang ne doit
    pas s'appliquer à elle (sh_ranks.lua). Résultat, un médecin ne pouvait
    acheter AUCUNE entité, pas même un poste radio pourtant ouvert « aux
    militaires ». Pour l'ACHAT seulement, une spécialité rattachée à un camp ou
    à un régiment compte donc comme homme du rang (choix du 22/09).
-----------------------------------------------------------------------------]]

function F4.EntityTierOf(jobData)
    local tier = F4.GetTierOf(jobData)
    if tier then return tier end
    if not istable(jobData) then return nil end

    if (jobData.specialityGroup or jobData.squadSpeciality)
        and (jobData.regiment or jobData.side) then
        return F4.Tiers.ENLISTED
    end

    return nil
end

function F4.PlayerCanUseEntity(ply, cfg)
    if not istable(cfg) then return false end
    if not IsValid(ply) then return false end

    if cfg.universal then return true end

    local jobData = F4.GetJobOf(ply)
    if not jobData then return false end

    -- Les métiers civils n'ont ni camp, ni régiment, ni grade : aucune des
    -- conditions militaires ne peut les atteindre, d'où cette clé dédiée.
    if cfg.allowedCivil and F4.IsCivilJob(jobData) then
        return true
    end

    if istable(cfg.allowedSides) and table.HasValue(cfg.allowedSides, jobData.side) then
        return true
    end

    if istable(cfg.allowedRegiments) and table.HasValue(cfg.allowedRegiments, jobData.regiment) then
        return true
    end

    -- Grade pour l'achat : une spécialité compte comme homme du rang.
    local playerTier = F4.EntityTierOf(jobData)

    if playerTier and istable(cfg.allowedRankTiers) then
        for _, tier in ipairs(cfg.allowedRankTiers) do
            if F4.NormalizeTier(tier) == playerTier then return true end
        end
    end

    if playerTier and istable(cfg.allowedRegimentTiers) then
        for _, entry in ipairs(cfg.allowedRegimentTiers) do
            if istable(entry) and entry.regiment == jobData.regiment and istable(entry.tiers) then
                for _, tier in ipairs(entry.tiers) do
                    if F4.NormalizeTier(tier) == playerTier then return true end
                end
            end
        end
    end

    -- Comparaison tolérante : plusieurs jobs portent un espace final ou un
    -- insigne (✪ / ✠) que personne ne recopie correctement dans une config.
    if istable(cfg.allowedJobs) then
        local mine = F4.Fold(F4.CleanJobName(jobData.name))
        for _, jobName in ipairs(cfg.allowedJobs) do
            if F4.Fold(F4.CleanJobName(jobName)) == mine then return true end
        end
    end

    if istable(cfg.allowedRankKeywords) then
        local folded = F4.Fold(jobData.name)
        for _, keyword in ipairs(cfg.allowedRankKeywords) do
            if keyword ~= "" and string.find(folded, F4.Fold(keyword), 1, true) then
                return true
            end
        end
    end

    return false
end

-- La recherche d'une règle par commande vit dans sh_config.lua (F4.GetRule) :
-- les règles y sont compilées une fois à chaque changement de config, plutôt
-- que reparcourues à chaque achat.

--[[---------------------------------------------------------------------------
    DESCRIPTION LISIBLE
    ---------------------------------------------------------------------------
    Le menu affiche sous chaque entité qui a le droit de l'acheter. La phrase est
    dérivée de la règle elle-même : elle ne peut donc pas mentir sur ce que le
    serveur applique réellement.
-----------------------------------------------------------------------------]]

local SIDE_LABELS = {
    US = "Alliés",
    ALL = "Axe",
}

function F4.DescribeAccess(cfg)
    if not istable(cfg) then return "" end
    if cfg.universal then return "Tout le monde" end

    local parts = {}

    if istable(cfg.allowedRankTiers) and #cfg.allowedRankTiers > 0 then
        local normalized = {}
        for _, tier in ipairs(cfg.allowedRankTiers) do
            local norm = F4.NormalizeTier(tier)
            if norm then table.insert(normalized, norm) end
        end

        local described = F4.DescribeTiers(normalized)
        if described ~= "" then
            table.insert(parts, described .. " · tous régiments")
        end

        -- Ouvert aux hommes du rang = ouvert aussi aux spécialités, qui n'ont
        -- pas de grade (F4.EntityTierOf) : autant le dire.
        if table.HasValue(normalized, F4.Tiers.ENLISTED) then
            table.insert(parts, "Spécialités")
        end
    end

    if istable(cfg.allowedRegiments) and #cfg.allowedRegiments > 0 then
        local names = {}
        for _, regiment in ipairs(cfg.allowedRegiments) do
            table.insert(names, F4.RegimentDisplayName(regiment))
        end
        table.insert(parts, table.concat(names, ", ") .. " · tous grades")
    end

    if istable(cfg.allowedRegimentTiers) then
        for _, entry in ipairs(cfg.allowedRegimentTiers) do
            if istable(entry) and entry.regiment then
                local normalized = {}
                for _, tier in ipairs(entry.tiers or {}) do
                    local norm = F4.NormalizeTier(tier)
                    if norm then table.insert(normalized, norm) end
                end

                local described = F4.DescribeTiers(normalized)
                if described ~= "" then
                    table.insert(parts, described .. " du " .. F4.RegimentDisplayName(entry.regiment))
                end
            end
        end
    end

    if istable(cfg.allowedSides) and #cfg.allowedSides > 0 then
        local names = {}
        for _, side in ipairs(cfg.allowedSides) do
            table.insert(names, SIDE_LABELS[side] or side)
        end
        table.insert(parts, table.concat(names, ", "))
    end

    if istable(cfg.allowedRankKeywords) and #cfg.allowedRankKeywords > 0 then
        table.insert(parts, "Grades : " .. table.concat(cfg.allowedRankKeywords, ", "))
    end

    if istable(cfg.allowedJobs) and #cfg.allowedJobs > 0 then
        local names = {}
        for _, jobName in ipairs(cfg.allowedJobs) do
            table.insert(names, F4.CleanJobName(jobName))
        end
        table.insert(parts, table.concat(names, ", "))
    end

    if cfg.allowedCivil then
        table.insert(parts, "Civils")
    end

    if #parts == 0 then return "Aucun accès configuré" end
    return table.concat(parts, " · ")
end

--[[---------------------------------------------------------------------------
    POSTES D'ESCOUADE (onglet Escouade)
    ---------------------------------------------------------------------------
    Demande du 05/12 : un poste d'escouade (squadSpeciality, hors rôles « en
    ligne » f4InlineRole comme Anti-Air / Flakartillerist) ne se prend plus au
    F4. Le chef d'escouade le donne dans le menu d'escouade (ww2_squads, F2),
    qui fait lui-même le changeTeam (forcé, il ne passe pas par ici).

    Seulement si ww2_squads offre bien un chemin vers ce job : un rôle d'un type
    d'escouade (WW2Squads.SquadTypes) qui change le job (WW2Squads.RoleJobs), et
    le changement de job par les rôles actif (Config.EnableJobSwap). Sans ce
    chemin (addon absent, rôle retiré, réglage coupé), le poste reste prenable
    au F4 : il ne doit jamais devenir impossible à obtenir.
    Lu à l'appel : l'ordre de chargement des deux addons ne compte pas.
-----------------------------------------------------------------------------]]

F4.SQUAD_ONLY_LABEL = "Se prend depuis le menu d'escouade (F2)"
F4.SQUAD_ONLY_MSG = "Ce poste se prend depuis le menu d'escouade (F2) : c'est le chef d'escouade qui le donne."

-- Vrai si ww2_squads donne ce job par un rôle d'escouade.
function F4.SquadGivesTeam(teamID)
    local W = WW2Squads
    if not istable(W) or not istable(W.RoleJobs) or not istable(W.SquadTypes) then return false end
    if istable(W.Config) and W.Config.EnableJobSwap == false then return false end
    for regKey, map in pairs(W.RoleJobs) do
        if istable(map) then
            for roleId, teamName in pairs(map) do
                if isstring(teamName) and _G[teamName] ~= nil and _G[teamName] == teamID then
                    -- Le rôle doit exister dans un type d'escouade de ce régiment.
                    for _, st in ipairs(W.SquadTypes[regKey] or {}) do
                        for _, role in ipairs(istable(st) and st.roles or {}) do
                            if role.id == roleId then return true end
                        end
                    end
                end
            end
        end
    end
    return false
end

-- Poste de l'onglet Escouade qui ne se prend pas au F4. teamID : numéro du poste (jobData.team sinon).
function F4.IsSquadOnlyJob(jobData, teamID)
    if not istable(jobData) or not jobData.squadSpeciality or jobData.f4InlineRole then return false end
    teamID = teamID or jobData.team
    if not isnumber(teamID) then return false end
    return F4.SquadGivesTeam(teamID)
end

