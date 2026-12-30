-- oink.industries
-- lua source: addons/ark_dupes_shared/lua/autorun/client/cl_dupes_shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ───────────────────────────────────────────────────────────────

--() Hébergé par arkaia-community.com
-- Tous droits réservés. Toute reproduction, distribution ou
-- modification de ce code est strictement interdite sans une
-- autorisation par Slayn écrite préalable.
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

local SCAN_ROOT = "advdupe2"
local UPLOAD_DELAY_PER_FILE = 0.3

local function ScanFolder(path, results, prefix)
    prefix = prefix or ""
    local files, dirs = file.Find(path .. "/*", "DATA")
    files = files or {}
    dirs  = dirs  or {}

    for _, f in ipairs(files) do
        if string.lower(f):sub(-4) == ".txt" then
            results[#results + 1] = {
                relpath  = prefix .. f,
                fullpath = path .. "/" .. f,
            }
        end
    end

    for _, d in ipairs(dirs) do

        if d ~= "_arkaia_shared" and not d:StartWith(".") then
            ScanFolder(path .. "/" .. d, results, prefix .. d .. "/")
        end
    end
end

local function UploadOne(entry)
    local data = file.Read(entry.fullpath, "DATA")
    if not data or data == "" then return false end

    net.Start("ARKDupesShared_UploadFile")
    net.WriteString(entry.relpath)
    net.WriteStream(data)
    net.SendToServer()

    chat.AddText(Color(180, 220, 255),
        string.format("[ARK Dupes] Upload : %s (%d KB)",
            entry.relpath, math.Round(#data / 1024)))
    return true
end

net.Receive("ARKDupesShared_RequestUpload", function()
    local results = {}
    ScanFolder(SCAN_ROOT, results)

    if #results == 0 then
        chat.AddText(Color(255, 180, 180),
            "[ARK Dupes] Aucun save AdvDupe2 trouve dans data/advdupe2/")
        net.Start("ARKDupesShared_Done")
        net.SendToServer()
        return
    end

    chat.AddText(Color(0, 255, 100),
        string.format("[ARK Dupes] %d saves detectes, upload en cours...", #results))

    local i = 0
    local function Next()
        i = i + 1
        if i > #results then
            net.Start("ARKDupesShared_Done")
            net.SendToServer()
            chat.AddText(Color(0, 255, 100),
                string.format("[ARK Dupes] %d saves uploades.", #results))
            return
        end
        UploadOne(results[i])
        timer.Simple(UPLOAD_DELAY_PER_FILE, Next)
    end
    Next()
end)

