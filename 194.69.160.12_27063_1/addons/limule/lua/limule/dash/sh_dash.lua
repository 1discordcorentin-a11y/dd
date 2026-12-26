-- oink.industries
-- lua source: addons/limule/lua/limule/dash/sh_dash.lua
--[[ Tableau de bord du menu : ce que le serveur sait (addons, santé, activité), envoyé à la demande.
       Limule.Dash.Request()                 -- client : redemande un instantané (limité à un toutes les 2 s)
       Limule.Dash.Data                      -- client : le dernier instantané reçu, traduit dans la langue du joueur
       Limule.Dash.Raw                       -- client : le même, tel que le serveur l'a envoyé (textes à traduire)
       hook Limule.DashData(data)            -- client : un instantané vient d'arriver
     Le serveur n'envoie les parties admin (santé, activité, infos serveur) qu'avec la perm limule.admin. ]]--

Limule.Dash = Limule.Dash or {}
local D = Limule.Dash
local N = Limule.Net

Limule.Perm.Register("limule.admin", { min = "superadmin", desc = "See the LimuleLib dashboard (health, activity, updates)" })

-- what : "home" (instantané), "doctor" (relance le diagnostic), "history" (historique d'une config), "clear" (efface les erreurs)
N.Message("limule.dash.req", { dir = "toServer", rate = 3, public = true, schema = { what = "str(16)", id = "str(64)?" } })
N.Message("limule.dash.data", { dir = "toClient" })
N.Message("limule.dash.history", { dir = "toClient" })
-- Erreur attrapée par Limule.Try côté client (les vraies erreurs Lua arrivent par OnClientLuaError).
N.Message("limule.dash.clerr", { dir = "toServer", rate = 2, public = true, schema = { msg = "str(2048)" } })
-- Mode dev du serveur, depuis les Préférences d'un admin (effet au prochain changement de map).
N.Message("limule.dev.set", { dir = "toServer", rate = 1, perm = "limule.admin", schema = { on = "bool" } })

--[[ Ligne de Santé traduite (copie) : title, detail (précédé de note), fix ; target comme pour Limule.Text.
     Sert au menu, à la commande limule_doctor et aux tests. ]]--
function D.LocalizeCheck(c, target)
    local T, Trunc = Limule.Text, Limule.String.Truncate
    local out = table.Copy(c)
    local detail, note = T(c.detail, target), T(c.note, target)
    if note then detail = detail and (note .. " " .. detail) or note end
    out.title = Trunc(T(c.title, target) or "?", 160)
    out.detail = detail and Trunc(detail, 600) or nil
    out.fix = c.fix ~= nil and Trunc(T(c.fix, target), 300) or nil
    out.note = nil
    return out
end

if SERVER then return end

D.Data = D.Data or nil
local lastAsk = -10

function D.Request(force)
    if not force and RealTime() - lastAsk < 2 then return end
    lastAsk = RealTime()
    N.SendToServer("limule.dash.req", { what = "home" })
end

function D.Ask(what, id)
    N.SendToServer("limule.dash.req", { what = what, id = id })
end

local STATE_ORDER = { loaded = 1, loading = 2, incompatible = 3, failed = 4 }

-- Liste de lignes (notes, points) : déjà une liste, ou une table par langue.
local function pickList(v)
    if not istable(v) then return nil end
    if v[1] ~= nil then return v end
    local picked = Limule.I18n.Pick(v)
    return istable(picked) and picked or nil
end

--[[ Copie traduite d'un instantané : le serveur envoie des clés, des { clé, vars } et des tables par langue,
     traduits ici dans la langue du joueur (Limule.Text). Les textes longs sont coupés après traduction. ]]--
function D.Localize(raw)
    local T = Limule.Text
    local data = table.Copy(raw)

    local addons = data.addons or {}
    for _, e in ipairs(addons) do
        e.name = T(e.name) or e.id
        e.desc = T(e.desc)
        for _, p in ipairs(e.perms or {}) do p.desc = T(p.desc) end
    end
    table.sort(addons, function(x, y)
        local sx, sy = STATE_ORDER[x.state] or 9, STATE_ORDER[y.state] or 9
        if sx ~= sy then return sx < sy end
        return Limule.String.Lower(x.name) < Limule.String.Lower(y.name)
    end)

    local health = data.health
    if health then
        for i, c in ipairs(health.checks or {}) do health.checks[i] = D.LocalizeCheck(c) end
        for _, tip in ipairs(health.tips or {}) do
            tip.name, tip.desc = T(tip.name) or tip.id, T(tip.desc)
            for i, a in ipairs(tip.addons or {}) do tip.addons[i] = T(a) end
        end
    end

    for _, e in ipairs(data.activity or {}) do
        e.text, e.config, e.field = T(e.text), T(e.config), T(e.field)
    end

    for _, u in ipairs(data.updates and data.updates.list or {}) do
        u.name, u.notes = T(u.name) or u.id, pickList(u.notes)
    end
    for _, n in ipairs(data.news or {}) do
        n.tag, n.src, n.title, n.text, n.action = T(n.tag), T(n.src), T(n.title), T(n.text), T(n.action)
        n.points = pickList(n.points)
    end
    for _, c in ipairs(data.catalog or {}) do
        c.name, c.desc = T(c.name) or c.id, T(c.desc)
    end
    return data
end

-- Retraduit l'instantané si la langue a changé depuis ; renvoie Limule.Dash.Data.
function D.Relocalize()
    local lang = Limule.I18n.Current()
    if D.Raw and D.DataLang ~= lang then
        D.Data, D.DataLang = D.Localize(D.Raw), lang
    end
    return D.Data
end

hook.Add("Limule.LanguageChanged", "Limule.Dash", function() D.Relocalize() end)

N.Receive("limule.dash.data", function()
    local raw = Limule.Config._readBlob()
    if not istable(raw) then return end
    D.Raw, D.DataLang = raw, nil
    local data = D.Relocalize()
    D.ReceivedAt = RealTime()
    Limule.Hooks.Run("Limule.DashData", data)
end)

local historyCb = {}
function D.History(id, cb)
    historyCb[id] = cb
    D.Ask("history", id)
end

N.Receive("limule.dash.history", function()
    local id = net.ReadString()
    local rows = Limule.Config._readBlob() or {}
    local cb = historyCb[id]
    historyCb[id] = nil
    if cb then Limule.Try("dash history " .. id, cb, rows) end
end)

-- Erreurs attrapées par Limule.Try : envoyées au serveur, 20 au plus par carte.
Limule.ErrorLog = Limule.ErrorLog or {}
local sent = 0
function Limule.ErrorLog.FromTry(msg)
    -- Avant GameReady le serveur ne nous écoute pas encore (poignée de main pas faite).
    if sent >= 20 or not Limule.Phase or not Limule.Phase.gameReady then return end
    sent = sent + 1
    N.SendToServer("limule.dash.clerr", { msg = string.sub(tostring(msg), 1, 2048) })
end

