-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/cl_interface_settings.lua
--[[ LimuleLib v2 — réglages client "Interface" (menu → onglet Interface) :
     police de l'UI + remplacement des notifications par défaut. Persistés via
     LimuleLib.Settings. ]]

if not CLIENT then return end
LimuleLib = LimuleLib or {}

local function register()
    if not (LimuleLib.Settings and LimuleLib.Settings.Register) then return end

    LimuleLib.Settings.Register({
        id = "interface",
        name = "Interface",
        desc = "Police de l'interface et notifications.",
        core = true, -- réglage du cœur de la lib (regroupé avec LimuleLib, pas les addons)
        options = {
            { key = "font", name = "Police de l'interface", type = "choice",
              choices = LimuleLib.UI.FontChoices, default = LimuleLib.UI.FontFamily },
            { key = "notif_override", name = "Remplacer les notifications par défaut", type = "bool", default = true },
        },
        onChange = function(key, val)
            if key == "font" then
                LimuleLib.UI.SetFontFamily(val)
            elseif key == "notif_override" and LimuleLib.SetNotifyOverride then
                LimuleLib.NotifyOverrideApplied = true
                LimuleLib.SetNotifyOverride(val)
            end
        end,
    })

    -- Applique les valeurs sauvegardées au chargement.
    local font = LimuleLib.Settings.Get("interface", "font")
    if font and font ~= LimuleLib.UI.FontFamily then LimuleLib.UI.SetFontFamily(font) end

    local notif = LimuleLib.Settings.Get("interface", "notif_override")
    if LimuleLib.SetNotifyOverride and notif ~= nil then
        LimuleLib.NotifyOverrideApplied = true
        LimuleLib.SetNotifyOverride(notif)
    end
end

hook.Add("InitPostEntity", "LimuleLib.InterfaceSettings", register)
if LimuleLib.Settings then register() end

