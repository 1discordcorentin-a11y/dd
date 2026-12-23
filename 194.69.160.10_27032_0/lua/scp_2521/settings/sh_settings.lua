-- oink.industries
-- lua source: lua/scp_2521/settings/sh_settings.lua
-- Réglages : définitions partagées (messages réseau, clés d'erreur, convars éditables depuis le menu, validation).
-- Seuls les noms des convars sont partagés : leurs valeurs et leurs bornes restent sur le serveur, qui les envoie au menu.
SCP_2521 = SCP_2521 or {}
SCP_2521.Settings = SCP_2521.Settings or {}

SCP_2521.Settings.NET_REQUEST = "scp_2521_settings_request" -- client → serveur : demande d'ouverture du menu
SCP_2521.Settings.NET_STATE = "scp_2521_settings_state"     -- serveur → client : valeurs actuelles des convars
SCP_2521.Settings.NET_SET = "scp_2521_settings_set"         -- client → serveur : nouvelle valeur d'une convar
SCP_2521.Settings.NET_ERROR = "scp_2521_settings_error"     -- serveur → client : clé de traduction d'un refus

SCP_2521.Settings.ERROR_NO_PERMISSION = "scp_2521.settings.error.no_permission"
SCP_2521.Settings.ERROR_INVALID = "scp_2521.settings.error.invalid"
SCP_2521.Settings.ERROR_TOO_FAST = "scp_2521.settings.error.too_fast"

SCP_2521.Settings.TYPE_BOOL = "bool"         -- 0 ou 1
SCP_2521.Settings.TYPE_INT = "int"           -- entier compris entre les bornes de la convar
SCP_2521.Settings.TYPE_LANGUAGE = "language" -- « auto » ou code de langue à deux lettres

SCP_2521.Settings.MAX_VALUE_LENGTH = 16 -- caractères maximum d'une valeur envoyée par le client

-- Convars éditables depuis le menu, dans l'ordre d'affichage. Key : segment des clés de traduction du libellé et de l'aide.
SCP_2521.Settings.List = {
    { ConVar = "scp_2521_voice", Type = SCP_2521.Settings.TYPE_BOOL, Key = "voice" },
    { ConVar = "scp_2521_voice_language", Type = SCP_2521.Settings.TYPE_LANGUAGE, Key = "voice_language" },
    { ConVar = "scp_2521_voice_threads", Type = SCP_2521.Settings.TYPE_INT, Key = "voice_threads" },
    { ConVar = "scp_2521_weak_groups", Type = SCP_2521.Settings.TYPE_BOOL, Key = "weak_groups" },
    { ConVar = "scp_2521_weak_groups_window", Type = SCP_2521.Settings.TYPE_INT, Key = "weak_groups_window" },
    { ConVar = "scp_2521_fuzzy_min_length", Type = SCP_2521.Settings.TYPE_INT, Key = "fuzzy_min_length" },
    { ConVar = "scp_2521_witness_radius", Type = SCP_2521.Settings.TYPE_INT, Key = "witness_radius" },
}

local validators = {}

--- Valide un booléen sous forme de chaîne.
-- @param value string : valeur reçue
-- @return string|nil : "0" ou "1", nil si invalide
validators[SCP_2521.Settings.TYPE_BOOL] = function(value)
    if value == "0" or value == "1" then return value end
end

--- Valide un entier compris entre deux bornes.
-- @param value string : valeur reçue
-- @param min number|nil : borne basse (nil = aucune)
-- @param max number|nil : borne haute (nil = aucune)
-- @return string|nil : entier normalisé, nil si invalide ou hors bornes
validators[SCP_2521.Settings.TYPE_INT] = function(value, min, max)
    if not value:match("^%-?%d+$") then return nil end

    local number = tonumber(value)
    if not number or (min and number < min) or (max and number > max) then return nil end

    return tostring(number)
end

--- Valide un code de langue de transcription.
-- @param value string : valeur reçue
-- @return string|nil : « auto » ou code à deux lettres minuscules, nil si invalide
validators[SCP_2521.Settings.TYPE_LANGUAGE] = function(value)
    value = string.lower(value)
    if value == "auto" or value:match("^%l%l$") then return value end
end

--- Valide et normalise une valeur pour un réglage. Fonction pure : les bornes sont passées en paramètre.
-- @param setting table : entrée de SCP_2521.Settings.List
-- @param value any : valeur reçue
-- @param min number|nil : borne basse de la convar
-- @param max number|nil : borne haute de la convar
-- @return string|nil : valeur normalisée, nil si invalide
function SCP_2521.Settings.ValidateValue(setting, value, min, max)
    if not isstring(value) or #value > SCP_2521.Settings.MAX_VALUE_LENGTH then return nil end

    local validator = validators[setting.Type]
    if not validator then return nil end

    return validator(string.Trim(value), min, max)
end

