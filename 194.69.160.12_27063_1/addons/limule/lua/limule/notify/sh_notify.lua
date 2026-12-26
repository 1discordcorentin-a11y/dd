-- oink.industries
-- lua source: addons/limule/lua/limule/notify/sh_notify.lua
--[[ Notifications.
       Limule.Notify(ply, "Texte", Limule.NOTIFY.SUCCESS)
       Limule.Notify(ply, { "monaddon.lie", { name = ply:Nick() } })   -- traduit chez le joueur
       Limule.Notify(Limule.Notify.All, "Redémarrage dans 5 min", Limule.NOTIFY.WARN, 0, { id = "restart" })
     Cible : un joueur, une table de joueurs, un CRecipientFilter ou Limule.Notify.All (côté client : ignorée).
     Durée en secondes : nil = selon le type (info et succès 5 s, avertissement 7 s, erreur 8 s, « en cours »
     jusqu'à Clear), 0 = reste affichée. opts.id remplace une notification déjà là.
     Actions (au plus 4, montrées au survol) : opts.actions = {
         { label = "Voir", menu = "health" },                         -- page du menu LimuleLib
         { label = "Voir", menu = { "addon", "limdiscord" } },        -- page d'un addon
         { label = "Réessayer", cmd = "limule discord link" },        -- commande limule (ses perms s'appliquent)
         { label = "Ouvrir", url = "https://..." },                   -- lien (http ou https)
         { label = "Accepter", reply = "yes" },                       -- réponse au serveur
     }
     Libellés : texte ou clé de traduction. Réponses : opts.onReply = function(ply, reply) end (serveur), et le hook
     Limule.NotifyReply(ply, id, reply). Côté client, une action peut aussi être { label, run = function() end }. ]]--

Limule.NOTIFY = Limule.NOTIFY or { INFO = 1, SUCCESS = 2, WARN = 3, ERROR = 4, LOADING = 5 }

Limule.Notify = Limule.Notify or {}
local Notify = Limule.Notify
Notify.All = Notify.All or {}

local N = Limule.Net
local ACT = { menu = 1, cmd = 2, url = 3, reply = 4 }
local SCHEMA = {
    text = "str(1024)",
    key = "str(128)",
    vars = { "list", { k = "str(32)", v = "str(256)" }, 16 },
    kind = "u8",
    dur = "f32",
    id = "str(64)",
    actions = { "list", { l = "str(128)", t = "u8", v = "str(256)", a = "str(64)" }, 4 },
    token = "str(16)",
}

-- Une action déclarée -> { l, t, v, a } pour le réseau, ou nil si elle n'est pas valable.
local function packAction(a)
    if not istable(a) then return nil end
    local label = string.sub(tostring(istable(a.label) and a.label[1] or a.label or "?"), 1, 128)
    if a.menu then
        local page, arg = a.menu, ""
        if istable(page) then page, arg = page[1], page[2] or "" end
        return { l = label, t = ACT.menu, v = string.sub(tostring(page), 1, 256), a = string.sub(tostring(arg), 1, 64) }
    elseif a.cmd then
        return { l = label, t = ACT.cmd, v = string.sub(tostring(a.cmd), 1, 256), a = string.sub(tostring(a.args or ""), 1, 64) }
    elseif a.url then
        return { l = label, t = ACT.url, v = string.sub(tostring(a.url), 1, 256), a = "" }
    elseif a.reply then
        return { l = label, t = ACT.reply, v = string.sub(tostring(a.reply), 1, 256), a = "" }
    end
end

-- Texte ou { clé, vars } -> champs du message. Durée absente = -1 (celle du type, choisie par le client).
local function pack(text, kind, duration, opts)
    local data = { text = "", key = "", vars = {}, kind = kind or Limule.NOTIFY.INFO, dur = tonumber(duration) or -1,
        id = opts and opts.id or "", actions = {}, token = "" }
    if istable(text) then
        data.key = tostring(text[1])
        for k, v in pairs(text[2] or {}) do
            data.vars[#data.vars + 1] = { k = string.sub(tostring(k), 1, 32), v = string.sub(tostring(v), 1, 256) }
        end
    else
        data.text = string.sub(tostring(text), 1, 1024)
    end
    for _, a in ipairs(opts and opts.actions or {}) do
        local p = packAction(a)
        if p and #data.actions < 4 then data.actions[#data.actions + 1] = p end
    end
    return data
end

if SERVER then
    N.Message("limule.notify", { dir = "toClient", schema = SCHEMA })
    N.Message("limule.notify.reply", { dir = "toServer", rate = 4, public = true, schema = { token = "str(16)", reply = "str(256)" } })

    -- Au plus 10 notifications par seconde et par joueur (Notify.All compte comme un joueur).
    local RATE = 10
    local counts = setmetatable({}, { __mode = "k" })

    local function allow(key)
        local now = SysTime()
        local c = counts[key]
        if not c or now >= c.reset then
            c = { n = 0, reset = now + 1 }
            counts[key] = c
        end
        c.n = c.n + 1
        return c.n <= RATE
    end

    --[[ Notifications qui attendent une réponse : jeton -> { joueurs (nil = tous), réponses permises, onReply, id,
         expire, déjà répondu }. Le jeton ne sert qu'à retrouver la notification, les vérifications sont ici. ]]--
    local pending, counter = {}, 0

    local function remember(data, target, opts)
        local replies = {}
        for _, a in ipairs(data.actions) do if a.t == ACT.reply then replies[a.v] = true end end
        if next(replies) == nil then return end
        counter = counter + 1
        local token = string.format("%x%x", counter, math.random(0, 0xFFFFFF))
        local plys
        if target ~= Notify.All then
            plys = {}
            local list
            if isentity(target) then list = { target }
            elseif istable(target) then list = target
            elseif target.GetPlayers then list = target:GetPlayers()  -- CRecipientFilter
            else list = {} end
            for _, p in ipairs(list) do if IsValid(p) then plys[p] = true end end
        end
        local life = (data.dur > 0 and data.dur or 600) + 60
        pending[token] = { plys = plys, replies = replies, onReply = opts.onReply, id = data.id, expires = CurTime() + life, done = {} }
        data.token = token
    end

    N.Receive("limule.notify.reply", function(data, ply)
        local p = pending[data.token]
        if not p then return end
        if CurTime() > p.expires then pending[data.token] = nil return end
        if (p.plys and not p.plys[ply]) or not p.replies[data.reply] or p.done[ply] then return end
        p.done[ply] = true
        if p.onReply then Limule.Try("notify onReply", p.onReply, ply, data.reply) end
        Limule.Hooks.Run("Limule.NotifyReply", ply, p.id, data.reply)
    end)

    timer.Create("Limule.Notify.Pending", 30, 0, Limule.Perf.Wrap("timer", "Limule.Notify.Pending", function()
        local now = CurTime()
        for token, p in pairs(pending) do if now > p.expires then pending[token] = nil end end
    end))

    setmetatable(Notify, { __call = function(_, target, text, kind, duration, opts)
        if target == nil then
            ErrorNoHalt(debug.traceback("[LimuleLib] Notify needs a target (a player, a table, or Limule.Notify.All)", 2) .. "\n")
            return false
        end
        local data = pack(text, kind, duration, opts)
        if target == Notify.All then
            if not allow(Notify.All) then return false end
            remember(data, target, opts or {})
            return N.Broadcast("limule.notify", data)
        end
        if isentity(target) and not allow(target) then return false end
        remember(data, target, opts or {})
        -- Mise de côté (joueur dans un sit d'admin : adapters/sv_sits), envoyée plus tard telle quelle.
        if isentity(target) and Limule.Hooks.Ask("Limule.HoldNotify", target, data) == true then return true end
        return N.Send("limule.notify", target, data)
    end })
else
    N.Message("limule.notify.reply", { dir = "toServer", rate = 4, public = true, schema = { token = "str(16)", reply = "str(256)" } })

    -- Action reçue -> fonction à lancer au clic. Rien de ce que le serveur envoie n'est lancé tel quel :
    -- page du menu, commande limule <...>, lien http(s), ou réponse au serveur.
    local function runnable(a, token)
        if a.t == ACT.menu and string.match(a.v, "^[%w_]+$") then
            return function()
                if a.v == "addon" and a.a ~= "" then Limule.UI.OpenAddon(a.a) else Limule.UI.OpenMenu(a.v) end
            end
        elseif a.t == ACT.cmd and (a.v == "limule" or string.match(a.v, "^limule [%w_ ]+$")) then
            local words = {}
            for w in string.gmatch(string.sub(a.v, 8), "[%w_]+") do words[#words + 1] = w end
            if a.a ~= "" then words[#words + 1] = a.a end
            return function() RunConsoleCommand("limule", unpack(words)) end
        elseif a.t == ACT.url and string.match(a.v, "^https?://") then
            return function() gui.OpenURL(a.v) end
        elseif a.t == ACT.reply and token ~= "" then
            return function() N.SendToServer("limule.notify.reply", { token = token, reply = a.v }) end
        end
    end

    local function clientActions(list, token)
        local out = {}
        for _, a in ipairs(list or {}) do
            local run = runnable(a, token)
            if run then out[#out + 1] = { label = a.l, run = run } end
        end
        return out
    end
    Notify._clientActions = clientActions

    N.Message("limule.notify", {
        dir = "toClient",
        schema = SCHEMA,
        receive = function(data)
            local text = data.text
            if data.key ~= "" then
                local vars = {}
                for _, kv in ipairs(data.vars) do vars[kv.k] = kv.v end
                text = Limule.L(data.key, vars)
            end
            Notify.Show(text, data.kind, data.dur, data.id ~= "" and data.id or nil, { actions = clientActions(data.actions, data.token) })
        end,
    })

    setmetatable(Notify, { __call = function(_, _, text, kind, duration, opts)
        local data = pack(text, kind, duration, opts)
        local shown = data.text
        if data.key ~= "" then shown = Limule.L(data.key, istable(text) and text[2] or nil) end
        -- Actions locales : { label, run } directement, ou déclarées comme côté serveur (menu, cmd, url).
        local actions = {}
        for _, a in ipairs(opts and opts.actions or {}) do
            if isfunction(a.run) then actions[#actions + 1] = a end
        end
        for _, a in ipairs(clientActions(data.actions, "")) do actions[#actions + 1] = a end
        Notify.Show(shown, data.kind, duration, opts and opts.id, { actions = actions })
        return true
    end })
end

