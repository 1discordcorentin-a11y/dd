-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_json.lua
--[[ LimuleLib v2 — JSON & fichiers (helpers centralisés). PARTAGÉ.
     Évite d'appeler util.TableToJSON / util.JSONToTable en brut partout.

       Encode(tbl, pretty?)        table  -> string JSON
       Decode(str, default?)       string -> table (ou default si vide/corrompu)
       EncodeValue(v) / DecodeValue(s)   N'IMPORTE quelle valeur (scalaire incluse,
                                         via un wrap interne) — pour le net / clé-valeur
       ReadFile(path, default?)    fichier data/ -> table (ou default)
       WriteFile(path, tbl)        table -> fichier data/ (joli, crée le dossier) ]]

LimuleLib = LimuleLib or {}
LimuleLib.JSON = LimuleLib.JSON or {}

function LimuleLib.JSON.Encode(tbl, pretty)
    return util.TableToJSON(tbl, pretty)
end

function LimuleLib.JSON.Decode(str, default)
    if not str or str == "" then return default end
    local t = util.JSONToTable(str)
    if t == nil then return default end
    return t
end

-- Sérialise une valeur quelconque (table OU scalaire) en l'enveloppant.
function LimuleLib.JSON.EncodeValue(value)
    return util.TableToJSON({ v = value })
end

function LimuleLib.JSON.DecodeValue(str)
    if not str or str == "" then return nil end
    local t = util.JSONToTable(str)
    return t and t.v
end

-- Fichiers dans data/. ReadFile retourne `default` si absent ou corrompu.
function LimuleLib.JSON.ReadFile(path, default)
    if not file.Exists(path, "DATA") then return default end
    return LimuleLib.JSON.Decode(file.Read(path, "DATA"), default)
end

function LimuleLib.JSON.WriteFile(path, tbl)
    local dir = string.GetPathFromFilename(path)
    if dir and dir ~= "" then file.CreateDir(dir) end
    file.Write(path, LimuleLib.JSON.Encode(tbl, true))
end

