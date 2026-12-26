-- oink.industries
-- lua source: addons/limule/lua/limule/ui/cl_sound.lua
--[[ Sons de l'interface (maquettes/limule_sons1.html et limule_sons2.html) : sons Material Design de Google
     (CC BY 4.0, voir licenses/), dans sound/limule/ui/, envoyés par le Workshop comme les polices.
       Limule.UI.Sound("success")                 joue un son par son nom
       Limule.UI.Sound("slider", 1.3)             ... plus aigu (hauteur : 1 = normale)
       local h = Limule.UI.Sound("refresh")  h:Stop()   arrête un son long (l'attente d'une réponse)
       Limule.UI.RegisterSound("monaddon.ding", { "monaddon/ding.ogg" })   son d'un addon (plusieurs = au hasard)
       Limule.UI.SoundList()                      catalogue : nom, groupe, libellé et « quand l'utiliser »
     Les noms, groupés (actions, navigation, réglages, retours, notifications), sont dans CATALOG plus bas, avec
     leur texte dans i18n (limule.ui.snd.*) ; la liste s'écoute dans Préférences > Tous les sons.
     Les widgets de la lib les jouent tout seuls. Préférences du joueur (Limule.Prefs) : ui.sounds (oui),
     ui.sounds_hover (non : le survol fatigue vite), ui.sounds_volume (0.6). ]]--

local UI = Limule.UI

local Prefs = Limule.Prefs
Prefs.Migrate("ui.sounds", "limule_ui_sounds", "bool")
Prefs.Migrate("ui.sounds_hover", "limule_ui_sounds_hover", "bool")
Prefs.Migrate("ui.sounds_volume", "limule_ui_sounds_volume", "number")

UI.Sounds = UI.Sounds or {}     -- nom -> { fichiers (un au hasard), rate, twice }
UI.SoundInfo = UI.SoundInfo or {} -- nom -> { group, label, desc, addon } pour le catalogue
UI.SoundOrder = UI.SoundOrder or {}
local DIR = "limule/ui/"

--[[ Catalogue de la lib, dans l'ordre des Préférences et de Limule.UI.SoundList().
     { nom, fichiers, hauteur, joué deux fois de suite } ; libellé et phrase dans limule.ui.snd.<nom>(_desc). ]]--
local CATALOG = {
    { "actions", {
        { "click", { "click.ogg" } }, { "copy", { "click.ogg" } }, { "enter", { "confirm.ogg" } },
        { "add", { "confirm.ogg" } }, { "remove", { "cancel.ogg" } }, { "discard", { "cancel.ogg" } },
        { "refused", { "hover.ogg" }, 0.7, true },
    } },
    { "navigation", {
        { "open", { "open.ogg" } }, { "close", { "close.ogg" } }, { "page", { "open.ogg" } }, { "tab", { "open.ogg" } },
        { "hover", { "hover.ogg" } }, { "dropdown_open", { "open.ogg" } }, { "dropdown_close", { "close.ogg" } },
        { "pick", { "open.ogg" } }, { "expand", { "open.ogg" } }, { "collapse", { "close.ogg" } },
        { "hero", { "click.ogg" } }, { "hero_hide", { "close.ogg" }, 0.9 },
    } },
    { "controls", {
        { "toggle_on", { "toggle_on.ogg" } }, { "toggle_off", { "toggle_off.ogg" } }, { "slider", { "slider.ogg" } },
        { "step_up", { "hover.ogg" }, 1.2 }, { "step_down", { "hover.ogg" }, 0.85 },
    } },
    { "feedback", {
        { "success", { "success.ogg" } }, { "warn", { "warn.ogg" } }, { "error", { "error_1.ogg", "error_2.ogg" } },
        { "refresh", { "refresh.ogg" } }, { "lang", { "lang.ogg" } }, { "hint", { "hint.ogg" } },
    } },
    { "notify", { { "notif_info", { "notif_info.ogg" } } } },
}

local function add(name, list, info)
    if not UI.Sounds[name] then UI.SoundOrder[#UI.SoundOrder + 1] = name end
    UI.Sounds[name] = list
    UI.SoundInfo[name] = info
end

for _, group in ipairs(CATALOG) do
    for _, def in ipairs(group[2]) do
        local list = {}
        for i, f in ipairs(def[2]) do list[i] = DIR .. f end
        list.rate, list.twice = def[3], def[4]
        add(def[1], list, { group = group[1], label = "limule.ui.snd." .. def[1], desc = "limule.ui.snd." .. def[1] .. "_desc" })
    end
end

--[[ Son d'un addon : Limule.UI.RegisterSound("monaddon.ding", { "monaddon/ding.ogg" }, rate,
       { label = "monaddon.snd.ding", desc = "monaddon.snd.ding_desc" })   -- texte ou clé, pour le catalogue ]]--
function UI.RegisterSound(name, paths, rate, info)
    if not isstring(name) or not istable(paths) or #paths == 0 then error("Limule.UI.RegisterSound: name and paths expected", 2) end
    local list = { unpack(paths) }
    list.rate = rate
    info = istable(info) and info or {}
    add(name, list, { group = "addons", label = info.label or name, desc = info.desc, addon = string.match(name, "^([%w_]+)%.") })
end

--[[ Catalogue lisible : { { name, group, groupLabel, label, desc }, ... } dans l'ordre, textes dans la langue
     du joueur. Pour trouver le nom à passer à Limule.UI.Sound. ]]--
function UI.SoundList()
    local out = {}
    for _, name in ipairs(UI.SoundOrder) do
        local info = UI.SoundInfo[name] or {}
        out[#out + 1] = {
            name = name, group = info.group or "addons",
            groupLabel = Limule.L("limule.ui.snd_group." .. (info.group or "addons")),
            label = Limule.Text(info.label) or name, desc = Limule.Text(info.desc),
        }
    end
    return out
end

-- Poignée d'un son en cours : Stop() l'arrête, même s'il n'a pas encore démarré (fichier en chargement).
local HANDLE = {}
HANDLE.__index = HANDLE
function HANDLE:Stop()
    self.stopped = true
    if IsValid(self.channel) then self.channel:Stop() end
end

local last = {}  -- nom -> RealTime() du dernier son : pas deux fois le même en 50 ms (clics en rafale)

-- Canaux en cours : sans référence, le ramasse-miettes peut libérer un canal et couper le son net. Les 8 derniers
-- sont gardés ici (tableau tournant), que l'appelant garde la poignée renvoyée ou non.
local KEEP = 8
local playing, slot = {}, 0
local function keep(ch)
    slot = slot % KEEP + 1
    playing[slot] = ch
end
UI._SoundChannels = playing -- tests

-- force : joué même si le joueur a coupé les sons (écoute dans Préférences > Tous les sons).
function UI.Sound(name, rate, force)
    if not force and Prefs.Get("ui.sounds", true) == false then return end
    if not force and name == "hover" and Prefs.Get("ui.sounds_hover", false) ~= true then return end
    local list = UI.Sounds[name]
    if not list then return end
    local now = RealTime()
    if last[name] and now - last[name] < 0.05 then return end
    last[name] = now

    local handle = setmetatable({}, HANDLE)
    local volume = math.Clamp(tonumber(Prefs.Get("ui.sounds_volume", 0.6)) or 0.6, 0, 1)
    local path = "sound/" .. list[math.random(#list)]
    rate = rate or list.rate
    -- noplay : volume et hauteur réglés avant de démarrer (sinon on entend le début trop fort).
    local function start()
        sound.PlayFile(path, "noplay", function(ch)
            if not IsValid(ch) then return end
            handle.channel = ch
            keep(ch)
            if handle.stopped then ch:Stop() return end
            ch:SetVolume(volume)
            if rate and rate ~= 1 then ch:SetPlaybackRate(rate) end
            ch:Play()
        end)
    end
    start()
    -- « Non » : deux petits coups rapprochés.
    if list.twice then timer.Simple(0.095, function() if not handle.stopped then start() end end) end
    return handle
end

