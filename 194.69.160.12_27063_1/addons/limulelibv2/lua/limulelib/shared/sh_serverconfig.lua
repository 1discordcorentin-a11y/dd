-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_serverconfig.lua
--[[ LimuleLib v2 — config serveur (LimuleLib.ServerConfig). PARTAGÉ.
     Config partagée, persistée serveur (fichier JSON), éditable par les admins,
     appliquée à chaud + synchronisée aux clients (diffusion net, late-join géré).

       LimuleLib.ServerConfig.Register({
           id = "kits", name = "Kits", perm = "limulelib.config.kits", -- perm optionnelle
           fields = {
               { key = "DefaultKitCost", name = "Coût", type = "int", default = 50, min = 0, max = 5000 },
               { key = "Weapons", name = "Armes", type = "list", default = {},
                 entry = { -- schéma d'une entrée de la liste
                     { key = "class",  name = "Classe", type = "string" },
                     { key = "weight", name = "Poids",  type = "int", default = 10, min = 0, max = 100 },
                 } },
           },
           onApply = function(cfg) ... end, -- MUTE tes tables, ne les remplace pas
       })

     Lecture (serveur ET client) : LimuleLib.ServerConfig.Get("kits")
     Types : "int" · "float" · "bool" · "string" · "choice" · "text" · "list"
     (entrées via `entry`) · "strlist" (liste de chaînes) · "map" (clé -> liste,
     via `keys()`/`options()`) · "levelmap" (clé -> { valeur = niveau }, via
     `keys()`/`options()` + `levelMin`/`levelMax`) · "pickmap" (clé -> nombre,
     table plate : sélecteur recherchable via `options()` + valeur numérique par
     entrée ; `min`/`max`, `addDefault`, `numLabel`, `itemLabel`,
     `help` = texte d'aide au-dessus de la liste ; `itemLabel` marche aussi sur strlist) ·
     "custom" (panneau dessine par `render(parent, store, field)` cote client,
     sans valeur sauvegardee ; `side = true` le pose a droite des champs). ]]

LimuleLib = LimuleLib or {}
LimuleLib.ServerConfig = LimuleLib.ServerConfig or {}
LimuleLib.ServerConfig.List = LimuleLib.ServerConfig.List or {}

local List = LimuleLib.ServerConfig.List

local function filePath(id) return "limulelib/config/" .. string.lower(id) .. ".json" end

local function buildDefaults(def)
    local d = {}
    for _, f in ipairs(def.fields or {}) do
        if f.type == "custom" then
            -- rien a sauvegarder, et pas de cle
        elseif f.type == "list" or f.type == "strlist" or f.type == "map" or f.type == "levelmap" or f.type == "pickmap" then
            d[f.key] = f.default or {}
        else
            d[f.key] = f.default
        end
    end
    return d
end

-- Coerce + clamp les valeurs entrantes selon le schéma (net-safe : ignore le reste).
local function sanitize(def, incoming)
    incoming = incoming or {}
    local out = {}
    for _, f in ipairs(def.fields or {}) do
        local v = incoming[f.key]
        -- Clé absente (ex. ancien fichier partiel, ou nouveau champ) -> on reprend
        -- le défaut. Un champ présent mais vide ({}) reste vide (effacement voulu).
        if v == nil then v = f.default end
        if f.type == "custom" then
            -- panneau d'affichage seulement, aucune valeur
        elseif f.type == "bool" then
            out[f.key] = (v == true or v == 1 or v == "1")
        elseif f.type == "int" or f.type == "float" then
            v = tonumber(v)
            if v == nil then v = tonumber(f.default) or 0 end
            if f.min then v = math.max(v, f.min) end
            if f.max then v = math.min(v, f.max) end
            out[f.key] = (f.type == "int") and math.Round(v) or v
        elseif f.type == "choice" then
            --[[ Deux formes de choix : `choices` (liste figee) ou `options()`
                 (calculee — classes d'armes, jobs, maps...). Sans la seconde
                 branche, tout champ a options se faisait ecraser par son defaut a
                 chaque sauvegarde, silencieusement, puisque f.choices est nil.
                 options() est declare dans un fichier partage, donc appelable ici. ]]
            local allowed = f.choices

            if not allowed and f.options then
                local ok, opts = pcall(f.options)
                if ok and istable(opts) then
                    allowed = {}
                    for _, o in ipairs(opts) do
                        allowed[#allowed + 1] = istable(o) and o.value or o
                    end
                end
            end

            out[f.key] = (allowed and table.HasValue(allowed, v)) and v or f.default
        elseif f.type == "list" then
            local arr, sub = {}, { fields = f.entry or {} }
            if istable(v) then
                for _, entry in ipairs(v) do
                    if istable(entry) then arr[#arr + 1] = sanitize(sub, entry) end
                    if #arr >= (f.max or 500) then break end
                end
            end
            out[f.key] = arr
        elseif f.type == "strlist" then
            local arr = {}
            if istable(v) then
                for _, s in ipairs(v) do
                    if isstring(s) and s ~= "" then arr[#arr + 1] = s end
                    if #arr >= (f.max or 1000) then break end
                end
            end
            out[f.key] = arr
        elseif f.type == "map" then
            local m = {}
            if istable(v) then
                for k, list in pairs(v) do
                    if isstring(k) and istable(list) then
                        local arr = {}
                        for _, s in ipairs(list) do
                            if isstring(s) and s ~= "" then arr[#arr + 1] = s end
                        end
                        m[k] = arr
                    end
                end
            end
            out[f.key] = m
        elseif f.type == "levelmap" then
            -- clé -> { classe = niveau } (entier borné).
            local m = {}
            if istable(v) then
                for k, sub in pairs(v) do
                    if isstring(k) and istable(sub) then
                        local inner = {}
                        for class, lvl in pairs(sub) do
                            local cls, level
                            if isstring(class) and class ~= "" then
                                cls, level = class, tonumber(lvl) or 0       -- { classe = niveau }
                            elseif isnumber(class) and isstring(lvl) and lvl ~= "" then
                                cls, level = lvl, 0                          -- ancien format liste
                            end
                            if cls then
                                if f.levelMin then level = math.max(level, f.levelMin) end
                                if f.levelMax then level = math.min(level, f.levelMax) end
                                inner[cls] = math.Round(level)
                            end
                        end
                        m[k] = inner
                    end
                end
            end
            out[f.key] = m
        elseif f.type == "pickmap" then
            -- clé (string) -> valeur numérique (entier borné). Table plate.
            local m = {}
            if istable(v) then
                for k, num in pairs(v) do
                    if isstring(k) and k ~= "" then
                        local n = tonumber(num) or 0
                        if f.min then n = math.max(n, f.min) end
                        if f.max then n = math.min(n, f.max) end
                        m[k] = math.Round(n)
                    end
                end
            end
            out[f.key] = m
        else -- string
            v = tostring(v == nil and (f.default or "") or v)
            if f.max and #v > f.max then v = string.sub(v, 1, f.max) end
            out[f.key] = v
        end
    end
    return out
end

function LimuleLib.ServerConfig.Get(id) local d = List[id]; return d and d._values or nil end
function LimuleLib.ServerConfig.GetAll() return List end

local function apply(def)
    if def.onApply then LimuleLib.SafeCall("serverconfig:" .. def.id, def.onApply, def._values) end
end

if SERVER then
    -- Sync via ChrononLabs-StreamNet (gère > 64 KB) ; on envoie la table directement.
    local function syncToClients(def, target)
        if target then
            ChrononLabsStreamNet.Send("LimuleLib.ServerConfig.Sync", target, def.id, def._values)
        else
            ChrononLabsStreamNet.Broadcast("LimuleLib.ServerConfig.Sync", def.id, def._values)
        end
    end

    function LimuleLib.ServerConfig.Register(def)
        if not istable(def) or not def.id then return end
        def.fields = def.fields or {}
        List[def.id] = def

        def._defaults = buildDefaults(def)
        def._values = sanitize(def, LimuleLib.JSON.ReadFile(filePath(def.id), nil) or def._defaults)

        if LimuleLib.RegisterPermission then
            LimuleLib.RegisterPermission(def.perm or ("limulelib.config." .. def.id),
                "Éditer la config '" .. (def.name or def.id) .. "'", "superadmin")
        end

        apply(def)
        syncToClients(def) -- clients déjà connectés (les nouveaux reçoivent au spawn)
    end

    local function save(def, incoming)
        def._values = sanitize(def, incoming)
        LimuleLib.JSON.WriteFile(filePath(def.id), def._values)
        apply(def)
        syncToClients(def)
    end

    -- API serveur : enregistre une config exactement comme l'éditeur (validation,
    -- écriture du JSON, application, synchro). Pour un addon qui reçoit ses
    -- modifications par son propre canal. false si l'id n'est pas enregistré.
    function LimuleLib.ServerConfig.Set(id, incoming)
        local def = List[id]
        if not def then return false end
        save(def, istable(incoming) and incoming or {})
        return true
    end

    ChrononLabsStreamNet.Receive("LimuleLib.ServerConfig.Save", function(ply, id, incoming)
        if not IsValid(ply) then return end

        local def = List[id]
        if not def then
            -- Sans ce message, une config jamais enregistrée côté serveur rend
            -- toute sauvegarde muette : l'éditeur se ferme et rien ne change.
            if LimuleLib.Notify then
                LimuleLib.Notify(ply, "Config '" .. tostring(id) .. "' inconnue du serveur : rien n'a été enregistré.", LIMULE_NOTIFY_ERROR, 6)
            end
            return
        end

        if not ply:IsSuperAdmin() and not LimuleLib.HasPermission(ply, def.perm or ("limulelib.config." .. id)) then
            if LimuleLib.Notify then LimuleLib.Notify(ply, "Permission refusée.", LIMULE_NOTIFY_ERROR, 4) end
            return
        end

        save(def, istable(incoming) and incoming or {})
        if LimuleLib.Notify then
            LimuleLib.Notify(ply, "Config '" .. (def.name or id) .. "' enregistrée.", LIMULE_NOTIFY_SAVED, 4)
        end
    end)

    -- ------------------------------------------------------------------
    -- Late-join : on envoie les configs quand le LUA CLIENT du joueur est
    -- pret, pas a heure fixe apres PlayerInitialSpawn.
    --
    -- Avant : timer.Simple(1) sur PlayerInitialSpawn. PlayerInitialSpawn se
    -- declenche des l'arrivee du joueur, alors que son client est encore en
    -- train de monter ses addons et de charger son lua. Un joueur lent (grosse
    -- collection Workshop) n'avait donc AUCUN receveur enregistre a l'instant
    -- de l'envoi : le transfert partait dans le vide et sa config restait celle
    -- des defauts .lua pour toute la session.
    --
    -- Portee de ce correctif, sans broder : la perte de transfert est reelle et
    -- c'est elle qui est corrigee ici. Elle ne produit un symptome VISIBLE que
    -- si les defauts .lua different de la config persistee -- typiquement, cote
    -- kits, un kits.json garni face a un sh_config aux tables de jobs vides :
    -- le joueur synchronise a ses armes, l'autre n'en a aucune, quel que soit
    -- son grade. Si les deux sources sont vides, la perte existe toujours mais
    -- ne se voit pas. Ne pas en deduire un diagnostic sans avoir verifie l'etat
    -- reel de data/limulelib/config/*.json.
    --
    -- StreamNet sait exactement quand un client est joignable : il emet
    -- packetReady sur son InitPostEntity. On s'y branche (OnReady), et on
    -- active QueueUntilClientReady pour que TOUT envoi vers un client pas
    -- encore pret soit mis en file au lieu d'etre perdu (protege aussi les
    -- autres consommateurs de StreamNet : boutique, job_models...).
    -- ------------------------------------------------------------------
    ChrononLabsStreamNet.Config.QueueUntilClientReady = true

    -- OnReady ne dedoublonne que par identite de fonction et n'a pas de
    -- OffReady : sans ce garde, chaque rechargement du fichier empilerait une
    -- closure de plus et les joueurs recevraient les configs en double, puis en
    -- triple. L'ancien hook.Add nomme, lui, etait remplace.
    if not LimuleLib.ServerConfig._readyHooked then
        LimuleLib.ServerConfig._readyHooked = true

        ChrononLabsStreamNet.OnReady(function(ply)
            if not IsValid(ply) then return end
            for _, def in pairs(List) do syncToClients(def, ply) end
        end)
    end

    -- Filet : un client qui n'a toujours rien recu redemande sa config (voir
    -- cote CLIENT plus bas). Rate-limite pour ne pas servir de levier de spam.
    ChrononLabsStreamNet.Receive("LimuleLib.ServerConfig.Pull", function(ply)
        if not IsValid(ply) then return end

        if ply.LimuleLib_NextConfigPull and CurTime() < ply.LimuleLib_NextConfigPull then return end
        ply.LimuleLib_NextConfigPull = CurTime() + 5

        for _, def in pairs(List) do syncToClients(def, ply) end
    end)
else
    local pending = {}
    -- Reception suivie PAR CONFIG, jamais globalement : le serveur en envoie
    -- plusieurs d'un coup et la plus grosse (kits) est la derniere a arriver.
    -- Un drapeau global passerait a "recu" des la premiere petite config, ce
    -- qui desarmerait le filet et ferait mentir le diagnostic sur celle qui
    -- manque vraiment.
    local received = {}

    ChrononLabsStreamNet.Receive("LimuleLib.ServerConfig.Sync", function(id, values)
        if isstring(id) then received[id] = true end
        if not istable(values) then values = nil end
        local def = List[id]
        if def then
            def._values = values or def._defaults
            apply(def)
        else
            pending[id] = values -- arrivé avant Register : on stocke
        end
    end)

    -- Cette config precise est-elle arrivee du serveur, ou tourne-t-on sur les
    -- defauts du .lua ? Sert aux menus pour distinguer "rien de configure" de
    -- "rien recu". Sans argument : vrai seulement si TOUTES les configs
    -- connues du client sont arrivees.
    function LimuleLib.ServerConfig.HasReceived(id)
        if id ~= nil then return received[id] == true end

        local any = false
        for cid in pairs(List) do
            any = true
            if not received[cid] then return false end
        end
        return any
    end

    -- Une config enregistree ici mais jamais recue = il manque quelque chose.
    local function missingAny()
        for cid in pairs(List) do
            if not received[cid] then return true end
        end
        return false
    end

    -- Redemande explicite au serveur. Exposee pour qu'un menu puisse relancer
    -- la synchro au moment ou elle manque vraiment (ouverture de l'armurerie).
    function LimuleLib.ServerConfig.Pull()
        ChrononLabsStreamNet.Send("LimuleLib.ServerConfig.Pull")
    end

    -- Filet : si rien n'est arrive peu apres le chargement (paquet perdu, hook
    -- InitPostEntity manque...), on redemande au lieu de rester sur des tables
    -- vides jusqu'a la prochaine reconnexion.
    local function pullIfMissing(attempt)
        if not missingAny() then return end
        LimuleLib.ServerConfig.Pull()
        if attempt < 5 then
            timer.Simple(8, function() pullIfMissing(attempt + 1) end)
        end
    end

    hook.Add("InitPostEntity", "LimuleLib.ServerConfig.PullIfMissing", function()
        timer.Simple(8, function() pullIfMissing(1) end)
    end)

    function LimuleLib.ServerConfig.Register(def)
        if not istable(def) or not def.id then return end
        def.fields = def.fields or {}

        -- Une config deja recue du serveur ne doit JAMAIS etre reperdue si ce
        -- Register est rejoue (rechargement d'addon, hook de chargement emis
        -- deux fois...). `pending` ayant ete consomme au premier passage, on
        -- retomberait sinon sur les defauts du .lua : le joueur se retrouverait
        -- avec des tables vides sans qu'aucune erreur ne soit visible.
        local previous = List[def.id]
        List[def.id] = def
        def._defaults = buildDefaults(def)
        def._values = pending[def.id] or (previous and previous._values) or def._defaults
        pending[def.id] = nil
        apply(def)
    end
end

