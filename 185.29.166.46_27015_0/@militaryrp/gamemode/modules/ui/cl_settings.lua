-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ui/cl_settings.lua


ParadoxMRP.Binds = ParadoxMRP.Binds or {}
ParadoxMRP.ClientSettings = ParadoxMRP.ClientSettings or {}

local Binds = ParadoxMRP.Binds
local Settings = ParadoxMRP.ClientSettings
local UI = Paradox.UI

local PREFS_DIR = "paradox_militaryrp"
local PREFS_FILE = "paradox_militaryrp/client_settings.json"


local BLOCKED_CONVARS = {
r_shadowrendertotexture = true,
mat_hdr_level = true,
mp_decals = true,
}

Binds.Actions = {
{ id = "f4", label = "Tableau de Commandement", desc = "Ouvrir ou fermer le menu", defaultKey = KEY_F4 or 95 },
{ id = "scoreboard", label = "Tableau des effectifs", desc = "Afficher le Scoreboard", defaultKey = KEY_TAB or 67 },
{ id = "identity", label = "Identité & Passeport", desc = "Présentation mutuelle et papiers détaillés", defaultKey = KEY_F2 or 93 },
{ id = "inspect", label = "Contrôle d'identité forcé", desc = "Maintenir 3,5 s · Police militaire / Staff", defaultKey = KEY_G or 17 },
{ id = "voice", label = "Portée vocale", desc = "Chuchoter / Parler / Crier", defaultKey = KEY_H or 18 },
{ id = "map", label = "Carte tactique", desc = "Secteurs et contrôle des zones CTF", defaultKey = KEY_M or 23 },
{
id = "thirdperson",
label = "Vue troisième personne",
desc = "Basculer entre 1re et 3e personne",
defaultKey = KEY_F1 or 92,
},
{ id = "surrender", label = "Reddition", desc = "Lever les mains", defaultKey = KEY_T or 30 },
{ id = "struggle", label = "Se libérer du serflex", desc = "Appuyer à répétition", defaultKey = KEY_SPACE or 65 },


{ id = "radioPtt", label = "Micro radio", desc = "Activer / couper (X pour parler)", defaultKey = KEY_B or 12 },
{ id = "radioChannel", label = "Canal radio", desc = "Régiment → Armée → Faction", defaultKey = KEY_N or 24 },
{ id = "radioSound", label = "Sourdine radio", desc = "Ne plus entendre la radio", defaultKey = KEY_I or 19 },

{ id = "suicide", label = "Mettre fin à ses jours", desc = "À terre · maintenir 2,5 s", defaultKey = KEY_K or 21 },
{ id = "bipod", label = "Bipied", desc = "Poser / replier : le corps s'adapte au rebord ou au sol", defaultKey = MOUSE_MIDDLE or 109 },

{ id = "prone", label = "S'allonger", desc = "S'allonger / se relever", defaultKey = input.LookupBinding("+forward") == "w" and (KEY_Z or 36) or KEY_W or 33 },
}

local actionById = {}
for _, action in ipairs(Binds.Actions) do
actionById[action.id] = action
end

local RESERVED_KEYS = {}
if KEY_ESCAPE then RESERVED_KEYS[KEY_ESCAPE] = true end
if KEY_LWIN then RESERVED_KEYS[KEY_LWIN] = true end
if KEY_RWIN then RESERVED_KEYS[KEY_RWIN] = true end

local KEY_LABEL_OVERRIDES = {}
if KEY_SPACE then KEY_LABEL_OVERRIDES[KEY_SPACE] = "Espace" end
if KEY_TAB then KEY_LABEL_OVERRIDES[KEY_TAB] = "TAB" end
if KEY_ESCAPE then KEY_LABEL_OVERRIDES[KEY_ESCAPE] = "Échap" end
if KEY_ENTER then KEY_LABEL_OVERRIDES[KEY_ENTER] = "Entrée" end
if KEY_BACKSPACE then KEY_LABEL_OVERRIDES[KEY_BACKSPACE] = "Retour" end
if KEY_LSHIFT then KEY_LABEL_OVERRIDES[KEY_LSHIFT] = "Maj G" end
if KEY_RSHIFT then KEY_LABEL_OVERRIDES[KEY_RSHIFT] = "Maj D" end
if KEY_LCONTROL then KEY_LABEL_OVERRIDES[KEY_LCONTROL] = "Ctrl G" end
if KEY_RCONTROL then KEY_LABEL_OVERRIDES[KEY_RCONTROL] = "Ctrl D" end
if KEY_LALT then KEY_LABEL_OVERRIDES[KEY_LALT] = "Alt" end

Settings.Defaults = {
binds = {},
appearance = {
reduceBlur = false,
reducedMotion = false,
noise = true,
scale = 1,
},
graphics = {
preset = "balanced",
shadows = true,
particles = true,
postprocess = false,
decals = true,
},
}

for _, action in ipairs(Binds.Actions) do
Settings.Defaults.binds[action.id] = action.defaultKey
end

Settings.State = Settings.State or {
binds = table.Copy(Settings.Defaults.binds),
appearance = table.Copy(Settings.Defaults.appearance),
graphics = table.Copy(Settings.Defaults.graphics),
}


Binds._capturing = false

function Binds.SetCapturing(active)
Binds._capturing = active == true
end

function Binds.IsCapturing()
return Binds._capturing == true
end

function Binds.CanTriggerShortcut()
if Binds._capturing then return false end
if gui and gui.IsGameUIVisible and gui.IsGameUIVisible() then return false end
if vgui and vgui.GetKeyboardFocus and IsValid(vgui.GetKeyboardFocus()) then return false end
return true
end

function Binds.GetKey(actionID)
local key = Settings.State.binds[actionID]
if isnumber(key) and key >= 0 then return key end
local def = actionById[actionID]
return def and def.defaultKey or 0
end

function Binds.GetKeyName(keyCode)
if not isnumber(keyCode) or keyCode <= 0 then return "—" end
if KEY_LABEL_OVERRIDES[keyCode] then return KEY_LABEL_OVERRIDES[keyCode] end
if input and input.GetKeyName then
local name = input.GetKeyName(keyCode)
if isstring(name) and name ~= "" then
return string.upper(name)
end
end
return "KEY " .. tostring(keyCode)
end

function Binds.GetKeyLabel(actionID)
return Binds.GetKeyName(Binds.GetKey(actionID))
end

function Binds.IsActionEnabled(actionID)
if actionID == "surrender" then
local det = ParadoxMRP.Detention

if det and det.Config and not det.Config.surrenderEnabled then return false end
end

return true
end

function Binds.FindConflict(actionID, keyCode)
if not isnumber(keyCode) or keyCode <= 0 then return nil end

for _, action in ipairs(Binds.Actions) do
if action.id ~= actionID and Binds.IsActionEnabled(action.id) and Binds.GetKey(action.id) == keyCode then
return action
end
end

return nil
end

function Binds.SetKey(actionID, keyCode, allowSwap)
if not actionById[actionID] then return false, "Action inconnue." end
if not isnumber(keyCode) or keyCode <= 0 or RESERVED_KEYS[keyCode] then
return false, "Cette touche est réservée au système."
end

local conflict = Binds.FindConflict(actionID, keyCode)
if conflict then
if not allowSwap then
return false, "Conflit avec « " .. conflict.label .. " ».", conflict
end
Settings.State.binds[conflict.id] = Binds.GetKey(actionID)
end

Settings.State.binds[actionID] = keyCode
Settings.Save()
hook.Run("ParadoxMRP:BindsChanged", actionID, keyCode)
return true
end

local function safeRunConVar(name, value)
if BLOCKED_CONVARS[name] then return false end
if ConVarExists and not ConVarExists(name) then return false end
if RunConsoleCommand then
RunConsoleCommand(name, tostring(value))
return true
end
return false
end

function Settings.IsConVarBlocked(name)
return BLOCKED_CONVARS[name] == true
end

function Settings.ApplyAppearance()
local app = Settings.State.appearance
if istable(UI) and istable(UI.Options) then
UI.Options.blur = not app.reduceBlur
UI.Options.reducedMotion = app.reducedMotion == true
UI.Options.noise = app.noise ~= false
end
if istable(UI) and isfunction(UI.SetScale) and isnumber(app.scale) then

local viewport = math.min(ScrW() / 1920, ScrH() / 1080)
UI.SetScale(viewport * app.scale)
ParadoxMRP.UI.ConfigureFonts(viewport * app.scale)
end
hook.Run("ParadoxMRP:AppearanceChanged", app)
end

function Settings.ApplyGraphics()
local g = Settings.State.graphics
safeRunConVar("r_shadows", g.shadows and 1 or 0)
safeRunConVar("r_drawflecks", g.particles and 1 or 0)
safeRunConVar("cl_phys_props_enable", g.particles and 1 or 0)
safeRunConVar("r_dynamic", g.particles and 1 or 0)
safeRunConVar("mat_disable_bloom", g.postprocess and 0 or 1)
safeRunConVar("r_decals", g.decals and 2048 or 0)
safeRunConVar("mp_decals", g.decals and 200 or 0)
hook.Run("ParadoxMRP:GraphicsChanged", g)
end

function Settings.ApplyGraphicsPreset(preset)
if preset == "performance" then
Settings.State.graphics.preset = "performance"
Settings.State.graphics.shadows = false
Settings.State.graphics.particles = false
Settings.State.graphics.postprocess = false
Settings.State.graphics.decals = false
else
Settings.State.graphics.preset = "balanced"
Settings.State.graphics.shadows = true
Settings.State.graphics.particles = true
Settings.State.graphics.postprocess = false
Settings.State.graphics.decals = true
end
Settings.ApplyGraphics()
Settings.Save()
end

function Settings.SetGraphicToggle(field, enabled)
if Settings.Defaults.graphics[field] == nil or field == "preset" then return false end
Settings.State.graphics[field] = enabled == true
local g = Settings.State.graphics
if not g.shadows and not g.particles and not g.postprocess and not g.decals then
g.preset = "performance"
elseif g.shadows and g.particles and not g.postprocess and g.decals then
g.preset = "balanced"
else
g.preset = "custom"
end
Settings.ApplyGraphics()
Settings.Save()
return true
end

function Settings.SetAppearanceOption(field, value)
if Settings.Defaults.appearance[field] == nil then return false end
Settings.State.appearance[field] = value
Settings.ApplyAppearance()
Settings.Save()
return true
end

function Settings.Save()
if not file or not file.Write or not util or not util.TableToJSON then return end
if file.CreateDir then file.CreateDir(PREFS_DIR) end
file.Write(PREFS_FILE, util.TableToJSON(Settings.State, true))
end

function Settings.Load()
Settings.State = {
binds = table.Copy(Settings.Defaults.binds),
appearance = table.Copy(Settings.Defaults.appearance),
graphics = table.Copy(Settings.Defaults.graphics),
}
if not file or not file.Read or not util or not util.JSONToTable then
Settings.ApplyAppearance()
return Settings.State
end
local raw = file.Read(PREFS_FILE, "DATA")
if not isstring(raw) or raw == "" then
Settings.ApplyAppearance()
return Settings.State
end
local decoded = util.JSONToTable(raw)
if not istable(decoded) then
Settings.ApplyAppearance()
return Settings.State
end

if istable(decoded.binds) then
local used = {}

for _, action in ipairs(Binds.Actions) do
local key = tonumber(decoded.binds[action.id])
local validKey = key and key > 0 and not RESERVED_KEYS[key]

if not Binds.IsActionEnabled(action.id) then
Settings.State.binds[action.id] = validKey and key or action.defaultKey
elseif validKey and not used[key] then
Settings.State.binds[action.id] = key
used[key] = true
else

local default = action.defaultKey

if used[default] then
Settings.State.binds[action.id] = 0
else
used[default] = true
end
end
end
end

if istable(decoded.appearance) then
if isbool(decoded.appearance.reduceBlur) then Settings.State.appearance.reduceBlur = decoded.appearance.reduceBlur end
if isbool(decoded.appearance.reducedMotion) then Settings.State.appearance.reducedMotion = decoded.appearance.reducedMotion end
if isbool(decoded.appearance.noise) then Settings.State.appearance.noise = decoded.appearance.noise end
if isnumber(decoded.appearance.scale) then
Settings.State.appearance.scale = math.Clamp(decoded.appearance.scale, 0.75, 1.5)
end
end

if istable(decoded.graphics) then
for field in pairs(Settings.Defaults.graphics) do
if field == "preset" and isstring(decoded.graphics.preset) then
Settings.State.graphics.preset = decoded.graphics.preset
elseif field ~= "preset" and isbool(decoded.graphics[field]) then
Settings.State.graphics[field] = decoded.graphics[field]
end
end
end

Settings.ApplyAppearance()
Settings.ApplyGraphics()
return Settings.State
end

function Settings.ResetAll()
Settings.State = {
binds = table.Copy(Settings.Defaults.binds),
appearance = table.Copy(Settings.Defaults.appearance),
graphics = table.Copy(Settings.Defaults.graphics),
}
Settings.ApplyAppearance()
Settings.ApplyGraphics()
if ParadoxMRP.Palettes and ParadoxMRP.Palettes.ResetDefaults then
ParadoxMRP.Palettes.ResetDefaults()
end
Settings.Save()
hook.Run("ParadoxMRP:BindsChanged", "all", 0)
end

hook.Add("OnScreenSizeChanged", "ParadoxMRP:Resolution", Settings.ApplyAppearance)
Settings.Load()

