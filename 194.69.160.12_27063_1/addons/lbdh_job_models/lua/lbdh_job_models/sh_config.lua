-- oink.industries
-- lua source: addons/lbdh_job_models/lua/lbdh_job_models/sh_config.lua
--[[---------------------------------------------------------------------------
    LBDH — Playermodels des jobs · config serveur
    ---------------------------------------------------------------------------
    Config LimuleLib « jobmodels » : job -> liste de chemins de playermodels.
    Persistée serveur, synchronisée aux clients, appliquée à chaud sur les deux
    réalms (le serveur pour le spawn, le client pour le F4 et le vestiaire).

    Les défauts sont un INSTANTANÉ de jobs.lua pris au démarrage, avant toute
    application. jobs.lua reste donc la source de vérité de repli : le bouton
    DÉFAUTS de l'éditeur y ramène, et supprimer
    data/limulelib/config/jobmodels.json remet tout d'aplomb.

    Enregistrement différé : RPExtraTeams n'existe qu'une fois les jobs DarkRP
    chargés, et les défauts en dépendent.
-----------------------------------------------------------------------------]]

if not LimuleLib or not LimuleLib.ServerConfig then return end

local JM = LBDH.JobModels
local registered = false

-- Instantané de jobs.lua, capturé une seule fois avant le premier onApply.
local function snapshot()
    local out = {}
    for _, entry in ipairs(JM.JobList()) do
        local models = JM.JobModelsOf(entry.job)
        if #models > 0 then out[entry.name] = models end
    end
    return out
end

-- Jobs déjà présents dans la config (colonne de gauche de l'éditeur).
local function configuredJobs()
    local cfg = LimuleLib.ServerConfig.Get("jobmodels")
    local out = {}
    for name in pairs((cfg and cfg.Models) or JM._Baseline or {}) do
        out[#out + 1] = name
    end
    table.sort(out)
    return out
end

-- Tous les jobs du serveur, pour le bouton « + JOB » de l'éditeur.
local function allJobs()
    local out = {}
    for _, entry in ipairs(JM.JobList()) do
        out[#out + 1] = { value = entry.name, label = entry.category .. "  ·  " .. entry.name }
    end
    return out
end

-- Applique une liste de chemins sur un job DarkRP. Retourne true si posée.
-- Une tenue dont le fichier n'existe pas (chemin faux, tenue retirée d'un pack)
-- serait tirée au hasard par DarkRP et le joueur apparaîtrait en ERROR : on
-- l'écarte et on la note dans `absents` (21/09 : trois jobs Armored portaient
-- une m43hbtcamo présente dans aucun pack, le sélecteur ne l'affichait même pas).
-- 18/12 : file.Exists(…, "GAME") parcourt tous les packs montés ; sur des centaines
-- de tenues, chaque sauvegarde du sélecteur gelait le serveur (919 ms le 18/12) et
-- chaque client à la synchro. Les packs ne changent pas en cours de carte : on garde
-- la réponse pour chaque chemin, un chemin nouveau n'est vérifié qu'une fois.
local existeCache = {}
local function tenueExiste(path)
    local r = existeCache[path]
    if r == nil then
        r = file.Exists(path, "GAME") and true or false
        existeCache[path] = r
    end
    return r
end

local function setJobModels(job, models, absents)
    if not istable(job) or not istable(models) then return false end

    local clean = {}
    for _, path in ipairs(models) do
        if isstring(path) and path ~= "" then
            path = string.lower(path)

            if tenueExiste(path) then
                clean[#clean + 1] = path
            elseif absents then
                absents[#absents + 1] = tostring(job.name) .. " : " .. path
            end
        end
    end

    -- Une liste vide viderait le job et ferait spawn les joueurs en erreur :
    -- on préfère laisser la valeur précédente en place.
    if #clean == 0 then return false end

    job.model = clean
    return true
end

local function apply(cfg)
    local byName = JM.JobsByName()
    if table.Count(byName) == 0 then return end

    local wanted = (cfg and cfg.Models) or {}
    local absents = {}

    -- Jobs pilotés par la config.
    for name, models in pairs(wanted) do
        setJobModels(byName[name], models, absents)
    end

    -- Jobs retirés de la config : retour à jobs.lua. Sans ça, supprimer un job
    -- de l'éditeur laisserait sa dernière valeur figée en mémoire jusqu'au
    -- prochain redémarrage.
    for name, models in pairs(JM._Baseline or {}) do
        if wanted[name] == nil then
            setJobModels(byName[name], table.Copy(models), absents)
        end
    end

    if SERVER and #absents > 0 then
        table.sort(absents)
        local texte = #absents .. " tenue(s) introuvable(s) écartée(s) des postes : " .. table.concat(absents, " | ")
        MsgC(Color(210, 160, 50), "[LBDH] " .. texte .. "\n")

        -- Aussi dans le journal de l'enregistreur (data/lbdh_freeze/), lisible hors console.
        if LBDHFreeze and LBDHFreeze.Log then LBDHFreeze.Log(os.date("[%H:%M:%S] ") .. texte) end
    end

    -- Le menu F4 reçoit une copie filtrée des jobs : sans invalidation, il
    -- continuerait d'afficher les anciennes tenues jusqu'à la reconnexion.
    -- 18/12 : envoi étalé, un joueur toutes les 0,1 s, au lieu de 26 catalogues de
    -- ~80 Ko dans le même tick. Une nouvelle application relance la file à zéro.
    if SERVER and LBDH.F4 and LBDH.F4.InvalidateJobCatalog then
        LBDH.F4.InvalidateJobCatalog()

        if LBDH.F4.SendJobCatalog then
            local joueurs = player.GetAll()
            local i = 0
            timer.Create("LBDH.JobModels.F4Sync", 0.1, #joueurs + 1, function()
                i = i + 1
                local ply = joueurs[i]
                if IsValid(ply) then
                    ply.LBDH_F4NextSync = 0
                    LBDH.F4.SendJobCatalog(ply)
                end
            end)
        end
    end
end

local ROOTS_HELP = table.concat({
    "Un dossier par ligne, chemin depuis la racine du jeu (doit commencer par models/).",
    "Tout .mdl trouvé dedans devient sélectionnable comme tenue ; les c_*.mdl",
    "(modèles de vue) sont ignorés. Un dossier absent est sauté sans erreur.",
    "",
    "Le balayage lit le disque et pas les fichiers AddValidModel des addons PM :",
    "une tenue ajoutée ou retirée est vue même si le lua de l'addon n'a pas suivi.",
}, "\n")

local function register()
    if registered then return true end
    if not RPExtraTeams or table.Count(RPExtraTeams) == 0 then return false end

    JM._Baseline = JM._Baseline or snapshot()

    LimuleLib.ServerConfig.Register({
        id = "jobmodels",
        name = "Playermodels des jobs",
        group = "jobmodels",
        groupName = "Playermodels",
        order = 1,
        perm = "lbdh.jobmodels",

        fields = {
            {
                key = "Models",
                name = "Tenues par job",
                type = "map",
                keys = configuredJobs,
                allKeys = allJobs,
                options = function() return JM.Options() end,
                default = JM._Baseline,
                -- Fenêtre « + AJOUTER » : cases à cocher, dossiers, aperçu 3D.
                itemLabel = "tenue",
                preview = "model",
                searchHint = "Rechercher une tenue : nom ou dossier, plusieurs mots possibles (ex. m43 camo)",
            },
            {
                key = "Roots",
                name = "Dossiers de tenues balayés",
                type = "text",
                default = table.concat(JM.DefaultRoots, "\n"),
                help = ROOTS_HELP,
                reboot = "Le catalogue est rebalayé à la réouverture de l'éditeur, " ..
                         "ou tout de suite avec la commande console lbdh_jobmodels_rescan.",
            },
        },

        -- L'éditeur générique enregistre par le même canal direct que le
        -- sélecteur (sv_open.lua) : message de retour garanti, config
        -- enregistrée à la demande côté serveur si elle manquait.
        onSave = CLIENT and function(values)
            return JM.SendSave(values.Models, values.Roots)
        end or nil,

        onApply = function(cfg)
            -- Les racines ont pu changer : rebalayage du disque seulement dans ce cas
            -- (18/12 : avant, chaque sauvegarde de tenues jetait tout le catalogue).
            local racines = cfg and cfg.Roots
            if racines ~= JM._RacinesAppliquees then
                JM._RacinesAppliquees = racines
                JM.Invalidate()
            end
            apply(cfg)

            -- Trace serveur à CHAQUE application (donc à chaque sauvegarde, car
            -- ServerConfig.save() écrit le JSON puis appelle onApply). Confirme
            -- d'un coup d'œil que la sauvegarde a atteint le serveur ET persisté.
            if SERVER then
                local path = "limulelib/config/jobmodels.json"
                local exists = file.Exists(path, "DATA")
                MsgC(Color(210, 160, 50), string.format(
                    "[LBDH] jobmodels onApply : %d job(s) en config ; fichier %s (%d o)\n",
                    table.Count((cfg and cfg.Models) or {}),
                    exists and "OK" or "ABSENT",
                    exists and file.Size(path, "DATA") or 0))
            end
        end,
    })

    registered = true

    -- Trace de démarrage : sans elle, un échec d'enregistrement (LimuleLib
    -- absente, jobs pas encore chargés) est totalement silencieux.
    if SERVER then
        MsgC(Color(210, 160, 50), "[LBDH] Playermodels des jobs : config enregistree ("
            .. table.Count(JM._Baseline) .. " jobs). Menu : limule_menu_v2 (ou limule_menu > Reglages v2) > Configuration serveur > Playermodels.\n")
    end

    return true
end

JM.Register = register

hook.Add("InitPostEntity", "LBDH.JobModels.Register", function()
    timer.Simple(2, register)
end)

-- Signal FIABLE : DarkRP émet ce hook une fois tous les jobs chargés, donc
-- RPExtraTeams est garanti peuplé ici. C'est le déclencheur le plus sûr de
-- l'enregistrement — plus que le pari temporel de la boucle ci-dessous.
--
-- Enveloppé exprès : register() retourne un booléen, et un abonné qui
-- retourne une valeur ARRÊTE hook.Call. Branché tel quel, il privait les
-- abonnés suivants de loadCustomDarkRPItems (catégories DarkRP, privilèges
-- CAMI, animations, jobs de construction...) selon l'ordre de parcours.
hook.Add("loadCustomDarkRPItems", "LBDH.JobModels.Register", function() register() end)

-- Filet : selon l'ordre de chargement des addons, les jobs DarkRP peuvent
-- arriver après InitPostEntity. On réessaie longuement (2 min) au cas où un
-- serveur chargé peuplerait RPExtraTeams tardivement.
timer.Create("LBDH.JobModels.RegisterRetry", 3, 40, function()
    if register() then timer.Remove("LBDH.JobModels.RegisterRetry") end
end)

hook.Add("OnReloaded", "LBDH.JobModels.Reapply", function()
    timer.Simple(1, function()
        if registered then apply(LimuleLib.ServerConfig.Get("jobmodels")) end
    end)
end)

concommand.Add("lbdh_jobmodels_status", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end

    local cfg = LimuleLib.ServerConfig.Get("jobmodels") or {}
    local overridden, differing = 0, {}

    for name, models in pairs(cfg.Models or {}) do
        overridden = overridden + 1
        local base = (JM._Baseline or {})[name]
        if not base or #base ~= #models then
            differing[#differing + 1] = name
        end
    end

    local lines = {
        "[LBDH] Playermodels des jobs",
        "  catalogue      : " .. table.Count(JM.All()) .. " tenue(s)",
        "  jobs en config : " .. overridden,
        "  jobs modifiés  : " .. #differing,
    }
    table.sort(differing)
    for _, name in ipairs(differing) do lines[#lines + 1] = "    - " .. name end

    for _, line in ipairs(lines) do
        if CLIENT and IsValid(ply) then chat.AddText(line) else print(line) end
    end
end)

-- Diagnostic complet : dit, réalm par réalm, si la config est enregistrée, si
-- le client a reçu la synchro du serveur, et — côté serveur — si le JSON est
-- bien écrit et le dossier DATA inscriptible. À lancer en jeu (superadmin) et,
-- si possible, aussi en console serveur. Une seule repro suffit à situer la panne.
concommand.Add("lbdh_jobmodels_diag", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end

    local sc  = LimuleLib and LimuleLib.ServerConfig
    local def = sc and sc.GetAll and sc.GetAll()["jobmodels"]
    local cfg = sc and sc.Get and sc.Get("jobmodels")

    local lines = {
        "[LBDH] DIAG jobmodels — realm " .. (SERVER and "SERVEUR" or "CLIENT"),
        "  config enregistree : " .. (def and "OUI" or "NON  <-- rien ne se sauvegardera"),
        "  RPExtraTeams       : " .. table.Count(RPExtraTeams or {}) .. " job(s)",
        "  baseline           : " .. table.Count(JM._Baseline or {}) .. " job(s)",
        "  cfg.Models         : " .. table.Count((cfg and cfg.Models) or {}) .. " job(s)",
    }

    if SERVER then
        local path = "limulelib/config/jobmodels.json"
        local exists = file.Exists(path, "DATA")
        lines[#lines + 1] = "  fichier JSON       : " ..
            (exists and ("existe (" .. file.Size(path, "DATA") .. " o)") or "ABSENT")
        file.Write("limulelib/config/_diag_test.txt", "ok")
        local writable = file.Exists("limulelib/config/_diag_test.txt", "DATA")
        lines[#lines + 1] = "  ecriture DATA      : " .. (writable and "OK" or "ECHEC  <-- disque non inscriptible")
        if writable then file.Delete("limulelib/config/_diag_test.txt") end
    else
        local recu = sc and sc.HasReceived and sc.HasReceived("jobmodels")
        lines[#lines + 1] = "  synchro recue      : " ..
            (recu and "OUI" or "NON  <-- le serveur n'a jamais envoye cette config")
    end

    for _, line in ipairs(lines) do
        if CLIENT and IsValid(ply) then chat.AddText(line) else print(line) end
    end
end)

