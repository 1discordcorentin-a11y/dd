-- oink.industries
-- lua source: addons/limule/lua/limule/perm/sh_perm.lua
--[[ Permissions, par CAMI (SAM, ULX, sAdmin... : tout admin mod compatible CAMI).
       Limule.Perm.Register("monaddon.config", { min = "superadmin", desc = "Modifier la config" })
       Limule.Perm.Has(ply, "monaddon.config")   -- serveur ; côté client, seulement pour LocalPlayer()
     Sans admin mod : superadmin seulement, sauf les perms déclarées pour tous (min = "user").
     Le client reçoit la liste de ses perms, renvoyée dès que son rang change ou que l'admin mod change les droits
     d'un rang (hook Limule.PermsChanged) : tout de suite pour ULX et SAM, sinon au plus tard 30 s après.
     OpenPermissions (GmodAdminSuite) : une case cochée ou barrée dans son menu passe avant l'admin mod (sv_openperms). ]]--

Limule.Perm = Limule.Perm or {}
local P = Limule.Perm
local N = Limule.Net
P.List = P.List or {}

local RANKS = { user = true, admin = true, superadmin = true }
local log = Limule.Log("perm")
local warned = {}

local function registerCAMI(p)
    if not CAMI or not CAMI.RegisterPrivilege then return end
    CAMI.RegisterPrivilege({ Name = p.name, MinAccess = p.min, Description = Limule.Text(p.desc, "en") })
end

function P.Register(name, def)
    def = def or {}
    local min = def.min or "superadmin"
    if not RANKS[min] then error("Limule.Perm.Register(" .. tostring(name) .. "): min must be user, admin or superadmin", 2) end

    local p = { name = name, min = min, desc = def.desc or name }
    P.List[name] = p
    registerCAMI(p)
    if SERVER then Limule.Hooks.Run("Limule.PermRegistered", p) end
    if SERVER and P._ResendAll and Limule.Phase.gameReady then P._ResendAll() end
end

-- Admin mod chargé après la lib : on réenregistre tout une fois le jeu prêt.
Limule.OnGameReady(function()
    for _, p in pairs(P.List) do registerCAMI(p) end
end)

local function lookup(name)
    local p = P.List[name]
    if p then return p end
    if not warned[name] then
        warned[name] = true
        log.warn("permission %s is not registered (Limule.Perm.Register): superadmin only", tostring(name))
    end
    return { name = name, min = "superadmin" }
end

-- Éditeur sans admin mod (sv_perm_edit) : changer un rang, et la réponse du serveur.
N.Message("limule.perm.set", { dir = "toServer", rate = 4, maxBytes = 256, public = true,
    schema = { name = "str(96)", min = "str(16)" } })
N.Message("limule.perm.result", { dir = "toClient", schema = { ok = "bool", name = "str(96)", msg = "str(64)" } })

if SERVER then
    -- Réponses de CAMI arrivées après coup : [ply][perm] = { ok, at }.
    local LATE_TTL = 30
    local late = setmetatable({}, { __mode = "k" })
    local function lateAnswer(ply, name, ok)
        late[ply] = late[ply] or {}
        local before = late[ply][name]
        late[ply][name] = { ok = ok, at = RealTime() }
        if (not before or before.ok ~= ok) and P.RefreshAll then P.RefreshAll() end
    end

    function P.Has(ply, name)
        if not IsValid(ply) or not ply:IsPlayer() then return false end
        local p = lookup(name)

        -- Sans admin mod, le rang réglé dans l'éditeur passe avant tout le reste.
        local over = P.OverrideOf and P.OverrideOf(name)
        if over then
            if over == "user" then return true end
            if over == "admin" then return ply:IsAdmin() end
            return ply:IsSuperAdmin()
        end

        -- Outil de perms à part (OpenPermissions) : réponse franche, ou nil pour laisser l'admin mod décider.
        if P._External then
            local ext = P._External(ply, name)
            if ext ~= nil then return ext end
        end

        if CAMI and CAMI.PlayerHasAccess then
            local waiting, answered, result = true, false, false
            CAMI.PlayerHasAccess(ply, name, function(ok)
                if waiting then
                    answered, result = true, ok == true
                else
                    lateAnswer(ply, name, ok == true)
                end
            end)
            waiting = false
            if answered then return result end
            -- Admin mod qui répond plus tard : sa dernière réponse, gardée 30 s.
            local c = late[ply] and late[ply][name]
            if c and RealTime() - c.at < LATE_TTL then return c.ok end
        end

        if p.min == "user" then return true end
        return ply:IsSuperAdmin()
    end

    N.Message("limule.perms", { dir = "toClient", schema = { list = { "list", "str(96)", 2048 } } })

    local sent = setmetatable({}, { __mode = "k" })  -- [ply] = liste envoyée, en une chaîne

    local function mine(ply)
        local list = {}
        for name in pairs(P.List) do
            if P.Has(ply, name) then list[#list + 1] = name end
        end
        table.sort(list)
        return list
    end

    function P.Send(ply)
        local list = mine(ply)
        sent[ply] = table.concat(list, ",")
        N.Send("limule.perms", ply, { list = list })
        Limule.Hooks.Run("Limule.PermsChanged", ply)
    end

    -- Renvoie la liste seulement si elle a changé depuis le dernier envoi.
    function P.Refresh(ply)
        if not IsValid(ply) or not N.IsReady(ply) then return false end
        local list = mine(ply)
        if sent[ply] == table.concat(list, ",") then return false end
        sent[ply] = table.concat(list, ",")
        N.Send("limule.perms", ply, { list = list })
        Limule.Hooks.Run("Limule.PermsChanged", ply)
        return true
    end

    -- Les droits d'un rang ont changé quelque part : tout le monde, une seconde après le dernier changement.
    P.RefreshAll = Limule.Async.Debounce(1, function()
        for _, ply in ipairs(N.ReadyList()) do P.Refresh(ply) end
    end)

    -- Admin mods qui préviennent : ULX (groupes, droits, membres), SAM (rangs et leurs permissions), CAMI.
    for _, name in ipairs({ "UCLChanged", "ULibGroupAccessChanged", "ULibUserAccessChange", "ULibUserGroupChange",
        "SAM.RankPermissionGiven", "SAM.RankPermissionTaken", "SAM.ChangedPlayerRank", "SAM.ChangedSteamIDRank",
        "SAM.OnRankRemove", "CAMI.OnUsergroupRegistered", "CAMI.OnUsergroupUnregistered", "CAMI.SteamIDUsergroupChanged" }) do
        hook.Add(name, "Limule.Perm", function() P.RefreshAll() end)
    end

    -- Les autres (sAdmin, ServerGuard, OpenPermissions...) : une vérification toutes les 30 s, envoyée seulement si ça change.
    timer.Create("Limule.Perm.Refresh", 30, 0, Limule.Perf.Wrap("timer", "Limule.Perm.Refresh", function()
        for _, ply in ipairs(N.ReadyList()) do P.Refresh(ply) end
    end))

    -- Pour les tests : recalcule count joueurs (tous par défaut), renvoie combien ont reçu une nouvelle liste.
    function P._Refresh(count)
        local ready, n = N.ReadyList(), 0
        for k = 1, math.min(count or #ready, #ready) do
            if P.Refresh(ready[k]) then n = n + 1 end
        end
        return n
    end

    --[[ Rang d'un joueur changé, quel que soit l'outil (admin mod sans CAMI, ply:SetUserGroup, console) : le rang de
         chaque joueur prêt est comparé à chaque seconde (une simple lecture), et sa liste renvoyée tout de suite. ]]--
    local lastGroup = setmetatable({}, { __mode = "k" })
    function P._CheckGroups()
        local n = 0
        for _, ply in ipairs(N.ReadyList()) do
            local g = ply:GetUserGroup()
            if lastGroup[ply] ~= nil and lastGroup[ply] ~= g and P.Refresh(ply) then n = n + 1 end
            lastGroup[ply] = g
        end
        return n
    end
    timer.Create("Limule.Perm.Groups", 1, 0, function() Limule.Try("perm groups", P._CheckGroups) end)

    -- Une perm déclarée en cours de partie : tout le monde reçoit sa liste à jour (au prochain tick).
    local resend = Limule.Async.Debounce(0, function()
        for _, ply in ipairs(N.ReadyList()) do P.Send(ply) end
    end)
    P._ResendAll = resend

    hook.Add("Limule.PlayerReady", "Limule.Perm", P.Send)

    -- Rang changé par l'admin mod : le hook part avant que le changement soit appliqué partout.
    hook.Add("CAMI.PlayerUsergroupChanged", "Limule.Perm", function(ply)
        timer.Simple(0, function()
            if IsValid(ply) and N.IsReady(ply) then P.Send(ply) end
        end)
    end)
else
    local granted = {}

    function P.Has(ply, name)
        if ply ~= LocalPlayer() then return false end
        return granted[name] == true
    end

    -- Perms du joueur local (copie triée).
    function P.Mine()
        local out = table.GetKeys(granted)
        table.sort(out)
        return out
    end

    N.Message("limule.perms", {
        dir = "toClient",
        schema = { list = { "list", "str(96)", 2048 } },
        receive = function(data)
            granted = {}
            for _, name in ipairs(data.list) do granted[name] = true end
            Limule.Hooks.Run("Limule.PermsChanged", LocalPlayer())
        end,
    })
end

