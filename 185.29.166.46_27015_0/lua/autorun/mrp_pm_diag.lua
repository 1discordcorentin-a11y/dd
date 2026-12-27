-- oink.industries
-- lua source: lua/autorun/mrp_pm_diag.lua
-- Diagnostic des PM russes (20/12/2026). Des joueurs voient un triangle étiré sur les soldats russes.
-- Côté client, 40 s après la connexion : contrôle de la taille et du CRC des fichiers ru_body chargés,
-- puis envoi au serveur, avec les réglages de rendu du joueur. Le serveur journalise une ligne par joueur
-- dans data/mrp_pm_diag/journal.txt. Si un fichier ne correspond pas à l'article Workshop 3854098868, le
-- joueur reçoit un message pour retélécharger. Lecture seule : rien n'est modifié chez le joueur.
-- Retirer ce fichier quand le diagnostic est terminé.
if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("MRP_PMDiag")
    local seen = {}
    net.Receive("MRP_PMDiag", function(_, ply)
        if not IsValid(ply) or seen[ply] then return end
        seen[ply] = true
        local data = net.ReadString()
        if #data > 3000 then data = data:sub(1, 3000) end
        data = data:gsub("[\r\n]", " ")
        file.CreateDir("mrp_pm_diag")
        file.Append("mrp_pm_diag/journal.txt", os.date("%Y-%m-%d %H:%M:%S") .. "\t" .. ply:SteamID() .. "\t" .. ply:Nick():gsub("[\t\r\n]", " ") .. "\t" .. data .. "\n")
    end)
    hook.Add("PlayerDisconnected", "MRP_PMDiag", function(ply) seen[ply] = nil end)
    return
end

local expected = {
    {"models/marnal/tenue_ru/ru_body_white_01.mdl", 369693, "338363140", 369693, "4148090042"},
    {"models/marnal/tenue_ru/ru_body_white_01.vvd", 12836160, "3198502115", 16411392, "4005056160"},
    {"models/marnal/tenue_ru/ru_body_white_01.dx90.vtx", 3800597, "301227947"},
    {"models/marnal/tenue_ru/ru_neige_white_01.mdl", 369694, "1669252914", 369694, "3398751212"},
    {"models/marnal/tenue_ru/ru_neige_white_01.vvd", 12836160, "1557294371", 16411392, "103313636"},
    {"models/marnal/tenue_ru/ru_neige_white_01.dx90.vtx", 3800597, "2641324459"},
    {"models/marnal/tenue_ru/ru/foret_female_1_brune.mdl", 504668, "2201122060", 504668, "1948420353"},
    {"models/marnal/tenue_ru/ru/foret_female_1_brune.vvd", 13095360, "3593236844", 16670592, "1419911649"},
    {"models/marnal/tenue_ru/ru/foret_female_1_brune.dx90.vtx", 3872599, "4218210759"},
}

-- Tailles attendues de tous les modèles RU (mdl, vvd, dx90.vtx) de l'article 3854098868 du 10/12/2026.
local sizes = {
    ["hands/ru_foret_male.dx90.vtx"] = 101073,
    ["hands/ru_foret_male.mdl"] = 22564,
    ["hands/ru_foret_male.vvd"] = 327552,
    ["hands/ru_foret_noire.dx90.vtx"] = 101073,
    ["hands/ru_foret_noire.mdl"] = 22624,
    ["hands/ru_foret_noire.vvd"] = 327552,
    ["hands/ru_neige_male.dx90.vtx"] = 101073,
    ["hands/ru_neige_male.mdl"] = 22564,
    ["hands/ru_neige_male.vvd"] = 327552,
    ["hands/ru_neige_noire.dx90.vtx"] = 101073,
    ["hands/ru_neige_noire.mdl"] = 22624,
    ["hands/ru_neige_noire.vvd"] = 327552,
    ["hands/ru_sable_male.dx90.vtx"] = 101073,
    ["hands/ru_sable_male.mdl"] = 22564,
    ["hands/ru_sable_male.vvd"] = 327552,
    ["hands/ru_sable_noire.dx90.vtx"] = 101073,
    ["hands/ru_sable_noire.mdl"] = 22624,
    ["hands/ru_sable_noire.vvd"] = 327552,
    ["ru/foret_arms_female.dx90.vtx"] = 101073,
    ["ru/foret_arms_female.mdl"] = 22394,
    ["ru/foret_arms_female.vvd"] = 327552,
    ["ru/foret_arms_male.dx90.vtx"] = 101073,
    ["ru/foret_arms_male.mdl"] = 22343,
    ["ru/foret_arms_male.vvd"] = 327552,
    ["ru/foret_arms_noire.dx90.vtx"] = 101073,
    ["ru/foret_arms_noire.mdl"] = 22392,
    ["ru/foret_arms_noire.vvd"] = 327552,
    ["ru/foret_female_1_blonde.dx90.vtx"] = 3872599,
    ["ru/foret_female_1_blonde.mdl"] = 504669,
    ["ru/foret_female_1_blonde.vvd"] = 13095360,
    ["ru/foret_female_1_brune.dx90.vtx"] = 3872599,
    ["ru/foret_female_1_brune.mdl"] = 504668,
    ["ru/foret_female_1_brune.vvd"] = 13095360,
    ["ru/foret_female_1_noire.dx90.vtx"] = 3872599,
    ["ru/foret_female_1_noire.mdl"] = 504657,
    ["ru/foret_female_1_noire.vvd"] = 13095360,
    ["ru/foret_female_3_original.dx90.vtx"] = 3827006,
    ["ru/foret_female_3_original.mdl"] = 480199,
    ["ru/foret_female_3_original.vvd"] = 12936896,
    ["ru/neige_arms_female.dx90.vtx"] = 101073,
    ["ru/neige_arms_female.mdl"] = 22394,
    ["ru/neige_arms_female.vvd"] = 327552,
    ["ru/neige_arms_male.dx90.vtx"] = 101073,
    ["ru/neige_arms_male.mdl"] = 22343,
    ["ru/neige_arms_male.vvd"] = 327552,
    ["ru/neige_arms_noire.dx90.vtx"] = 101073,
    ["ru/neige_arms_noire.mdl"] = 22392,
    ["ru/neige_arms_noire.vvd"] = 327552,
    ["ru/neige_female_1_blonde.dx90.vtx"] = 3872599,
    ["ru/neige_female_1_blonde.mdl"] = 504669,
    ["ru/neige_female_1_blonde.vvd"] = 13095360,
    ["ru/neige_female_1_brune.dx90.vtx"] = 3872599,
    ["ru/neige_female_1_brune.mdl"] = 504668,
    ["ru/neige_female_1_brune.vvd"] = 13095360,
    ["ru/neige_female_1_noire.dx90.vtx"] = 3872599,
    ["ru/neige_female_1_noire.mdl"] = 504657,
    ["ru/neige_female_1_noire.vvd"] = 13095360,
    ["ru/neige_female_3_original.dx90.vtx"] = 3827006,
    ["ru/neige_female_3_original.mdl"] = 480199,
    ["ru/neige_female_3_original.vvd"] = 12936896,
    ["ru/sable_arms_female.dx90.vtx"] = 101073,
    ["ru/sable_arms_female.mdl"] = 22394,
    ["ru/sable_arms_female.vvd"] = 327552,
    ["ru/sable_arms_male.dx90.vtx"] = 101073,
    ["ru/sable_arms_male.mdl"] = 22343,
    ["ru/sable_arms_male.vvd"] = 327552,
    ["ru/sable_arms_noire.dx90.vtx"] = 101073,
    ["ru/sable_arms_noire.mdl"] = 22392,
    ["ru/sable_arms_noire.vvd"] = 327552,
    ["ru/sable_female_1_blonde.dx90.vtx"] = 3872599,
    ["ru/sable_female_1_blonde.mdl"] = 504669,
    ["ru/sable_female_1_blonde.vvd"] = 13095360,
    ["ru/sable_female_1_brune.dx90.vtx"] = 3872599,
    ["ru/sable_female_1_brune.mdl"] = 504668,
    ["ru/sable_female_1_brune.vvd"] = 13095360,
    ["ru/sable_female_1_noire.dx90.vtx"] = 3872599,
    ["ru/sable_female_1_noire.mdl"] = 504657,
    ["ru/sable_female_1_noire.vvd"] = 13095360,
    ["ru/sable_female_3_original.dx90.vtx"] = 3827006,
    ["ru/sable_female_3_original.mdl"] = 480199,
    ["ru/sable_female_3_original.vvd"] = 12936896,
    ["ru_body_african.dx90.vtx"] = 3800597,
    ["ru_body_african.mdl"] = 352337,
    ["ru_body_african.vvd"] = 12836160,
    ["ru_body_asian.dx90.vtx"] = 3800597,
    ["ru_body_asian.mdl"] = 354953,
    ["ru_body_asian.vvd"] = 12836160,
    ["ru_body_greek.dx90.vtx"] = 3800597,
    ["ru_body_greek.mdl"] = 359068,
    ["ru_body_greek.vvd"] = 12836160,
    ["ru_body_persian.dx90.vtx"] = 3800597,
    ["ru_body_persian.mdl"] = 357400,
    ["ru_body_persian.vvd"] = 12836160,
    ["ru_body_white_01.dx90.vtx"] = 3800597,
    ["ru_body_white_01.mdl"] = 369693,
    ["ru_body_white_01.vvd"] = 12836160,
    ["ru_body_white_02.dx90.vtx"] = 3800597,
    ["ru_body_white_02.mdl"] = 370464,
    ["ru_body_white_02.vvd"] = 12836160,
    ["ru_neige_african.dx90.vtx"] = 3800597,
    ["ru_neige_african.mdl"] = 352342,
    ["ru_neige_african.vvd"] = 12836160,
    ["ru_neige_asian.dx90.vtx"] = 3800597,
    ["ru_neige_asian.mdl"] = 354954,
    ["ru_neige_asian.vvd"] = 12836160,
    ["ru_neige_greek.dx90.vtx"] = 3800597,
    ["ru_neige_greek.mdl"] = 359069,
    ["ru_neige_greek.vvd"] = 12836160,
    ["ru_neige_persian.dx90.vtx"] = 3800597,
    ["ru_neige_persian.mdl"] = 357405,
    ["ru_neige_persian.vvd"] = 12836160,
    ["ru_neige_white_01.dx90.vtx"] = 3800597,
    ["ru_neige_white_01.mdl"] = 369694,
    ["ru_neige_white_01.vvd"] = 12836160,
    ["ru_neige_white_02.dx90.vtx"] = 3800597,
    ["ru_neige_white_02.mdl"] = 370465,
    ["ru_neige_white_02.vvd"] = 12836160,
    ["ru_press/foret_female_1_blonde.dx90.vtx"] = 354111,
    ["ru_press/foret_female_1_blonde.mdl"] = 504675,
    ["ru_press/foret_female_1_blonde.vvd"] = 1243136,
    ["ru_press/foret_female_1_brune.dx90.vtx"] = 354111,
    ["ru_press/foret_female_1_brune.mdl"] = 504674,
    ["ru_press/foret_female_1_brune.vvd"] = 1243136,
    ["ru_press/foret_female_1_noire.dx90.vtx"] = 354111,
    ["ru_press/foret_female_1_noire.mdl"] = 504663,
    ["ru_press/foret_female_1_noire.vvd"] = 1243136,
    ["ru_press/foret_female_3_original.dx90.vtx"] = 354456,
    ["ru_press/foret_female_3_original.mdl"] = 480205,
    ["ru_press/foret_female_3_original.vvd"] = 1265920,
    ["ru_press/ru_body_african.dx90.vtx"] = 324015,
    ["ru_press/ru_body_african.mdl"] = 352346,
    ["ru_press/ru_body_african.vvd"] = 1152896,
    ["ru_press/ru_body_asian.dx90.vtx"] = 324015,
    ["ru_press/ru_body_asian.mdl"] = 354962,
    ["ru_press/ru_body_asian.vvd"] = 1152896,
    ["ru_press/ru_body_greek.dx90.vtx"] = 324015,
    ["ru_press/ru_body_greek.mdl"] = 359077,
    ["ru_press/ru_body_greek.vvd"] = 1152896,
    ["ru_press/ru_body_persian.dx90.vtx"] = 324015,
    ["ru_press/ru_body_persian.mdl"] = 357409,
    ["ru_press/ru_body_persian.vvd"] = 1152896,
    ["ru_press/ru_body_white_01.dx90.vtx"] = 324015,
    ["ru_press/ru_body_white_01.mdl"] = 369702,
    ["ru_press/ru_body_white_01.vvd"] = 1152896,
    ["ru_press/ru_body_white_02.dx90.vtx"] = 324015,
    ["ru_press/ru_body_white_02.mdl"] = 370473,
    ["ru_press/ru_body_white_02.vvd"] = 1152896,
    ["ru_sable_african.dx90.vtx"] = 3800597,
    ["ru_sable_african.mdl"] = 352342,
    ["ru_sable_african.vvd"] = 12836160,
    ["ru_sable_asian.dx90.vtx"] = 3800597,
    ["ru_sable_asian.mdl"] = 354954,
    ["ru_sable_asian.vvd"] = 12836160,
    ["ru_sable_greek.dx90.vtx"] = 3800597,
    ["ru_sable_greek.mdl"] = 359069,
    ["ru_sable_greek.vvd"] = 12836160,
    ["ru_sable_persian.dx90.vtx"] = 3800597,
    ["ru_sable_persian.mdl"] = 357405,
    ["ru_sable_persian.vvd"] = 12836160,
    ["ru_sable_white_01.dx90.vtx"] = 3800597,
    ["ru_sable_white_01.mdl"] = 369694,
    ["ru_sable_white_01.vvd"] = 12836160,
    ["ru_sable_white_02.dx90.vtx"] = 3800597,
    ["ru_sable_white_02.mdl"] = 370465,
    ["ru_sable_white_02.vvd"] = 12836160,
    ["ru_tfa_hands/foret_arms_female.dx90.vtx"] = 101073,
    ["ru_tfa_hands/foret_arms_female.mdl"] = 22418,
    ["ru_tfa_hands/foret_arms_female.vvd"] = 327552,
    ["ru_tfa_hands/foret_arms_male.dx90.vtx"] = 101073,
    ["ru_tfa_hands/foret_arms_male.mdl"] = 22367,
    ["ru_tfa_hands/foret_arms_male.vvd"] = 327552,
    ["ru_tfa_hands/foret_arms_noire.dx90.vtx"] = 101073,
    ["ru_tfa_hands/foret_arms_noire.mdl"] = 22416,
    ["ru_tfa_hands/foret_arms_noire.vvd"] = 327552,
    ["ru_tfa_hands/neige_arms_female.dx90.vtx"] = 101073,
    ["ru_tfa_hands/neige_arms_female.mdl"] = 22418,
    ["ru_tfa_hands/neige_arms_female.vvd"] = 327552,
    ["ru_tfa_hands/neige_arms_male.dx90.vtx"] = 101073,
    ["ru_tfa_hands/neige_arms_male.mdl"] = 22367,
    ["ru_tfa_hands/neige_arms_male.vvd"] = 327552,
    ["ru_tfa_hands/neige_arms_noire.dx90.vtx"] = 101073,
    ["ru_tfa_hands/neige_arms_noire.mdl"] = 22416,
    ["ru_tfa_hands/neige_arms_noire.vvd"] = 327552,
    ["ru_tfa_hands/sable_arms_female.dx90.vtx"] = 101073,
    ["ru_tfa_hands/sable_arms_female.mdl"] = 22418,
    ["ru_tfa_hands/sable_arms_female.vvd"] = 327552,
    ["ru_tfa_hands/sable_arms_male.dx90.vtx"] = 101073,
    ["ru_tfa_hands/sable_arms_male.mdl"] = 22367,
    ["ru_tfa_hands/sable_arms_male.vvd"] = 327552,
    ["ru_tfa_hands/sable_arms_noire.dx90.vtx"] = 101073,
    ["ru_tfa_hands/sable_arms_noire.mdl"] = 22416,
    ["ru_tfa_hands/sable_arms_noire.vvd"] = 327552,
}

-- Tailles de la version précédente : le joueur n'a pas encore la mise à jour. Noté au journal, sans message.
local oldSizes = {
    ["ru/foret_female_1_blonde.vvd"] = 16670592,
    ["ru/foret_female_1_brune.vvd"] = 16670592,
    ["ru/foret_female_1_noire.vvd"] = 16670592,
    ["ru/foret_female_3_original.vvd"] = 16512128,
    ["ru/neige_female_1_blonde.vvd"] = 16670592,
    ["ru/neige_female_1_brune.vvd"] = 16670592,
    ["ru/neige_female_1_noire.vvd"] = 16670592,
    ["ru/neige_female_3_original.vvd"] = 16512128,
    ["ru/sable_female_1_blonde.vvd"] = 16670592,
    ["ru/sable_female_1_brune.vvd"] = 16670592,
    ["ru/sable_female_1_noire.vvd"] = 16670592,
    ["ru/sable_female_3_original.vvd"] = 16512128,
    ["ru_body_african.vvd"] = 16411392,
    ["ru_body_asian.vvd"] = 16411392,
    ["ru_body_greek.vvd"] = 16411392,
    ["ru_body_persian.vvd"] = 16411392,
    ["ru_body_white_01.vvd"] = 16411392,
    ["ru_body_white_02.vvd"] = 16411392,
    ["ru_neige_african.vvd"] = 16411392,
    ["ru_neige_asian.vvd"] = 16411392,
    ["ru_neige_greek.vvd"] = 16411392,
    ["ru_neige_persian.vvd"] = 16411392,
    ["ru_neige_white_01.vvd"] = 16411392,
    ["ru_neige_white_02.vvd"] = 16411392,
    ["ru_sable_african.vvd"] = 16411392,
    ["ru_sable_asian.vvd"] = 16411392,
    ["ru_sable_greek.vvd"] = 16411392,
    ["ru_sable_persian.vvd"] = 16411392,
    ["ru_sable_white_01.vvd"] = 16411392,
    ["ru_sable_white_02.vvd"] = 16411392,
}

local function cv(name)
    local c = GetConVar(name)
    return c and c:GetString() or "?"
end

local function run()
    local results, bad = {}, 0
    local i = 0
    local function step()
        i = i + 1
        local e = expected[i]
        if not e then
            local addon = "absent"
            for _, a in ipairs(engine.GetAddons()) do
                if tostring(a.wsid) == "3854098868" then
                    addon = (a.mounted and "monte" or "non_monte") .. ",maj=" .. tostring(a.updated or "?") .. ",taille=" .. tostring(a.size or "?")
                end
            end
            local dl = file.Exists("download/models/marnal/tenue_ru/ru_body_white_01.mdl", "MOD") and "oui" or "non"
            -- Contrôle léger de taille sur les 192 fichiers RU (rien n'est lu en entier).
            local wrong, missing, old = {}, 0, 0
            for rel, size in pairs(sizes) do
                local got = file.Size("models/marnal/tenue_ru/" .. rel, "GAME")
                if not got or got < 0 then missing = missing + 1
                elseif got ~= size and got == oldSizes[rel] then old = old + 1
                elseif got ~= size then wrong[#wrong + 1] = rel .. "=" .. got end
            end
            bad = bad + missing + #wrong
            -- Qui fournit le fichier : les articles montés qui le contiennent, une copie libre, le dossier download.
            local providers = {}
            for _, a in ipairs(engine.GetAddons()) do
                if a.mounted and a.title and file.Exists("models/marnal/tenue_ru/ru_body_white_01.vvd", a.title) then
                    providers[#providers + 1] = tostring(a.wsid)
                end
            end
            local loose = file.Exists("models/marnal/tenue_ru/ru_body_white_01.vvd", "MOD") and "oui" or "non"
            local extra = string.format("tailles_ko=%d absents=%d anciens=%d %s | sources=%s libre=%s", #wrong, missing, old,
                table.concat(wrong, ",", 1, math.min(#wrong, 8)), table.concat(providers, ","), loose)
            local info = string.format("bad=%d | branch=%s arch=%s | mcore=%s queue=%s bones=%s dx=%s rootlod=%s lod=%s | ws=%s dl=%s | %s | %s",
                bad, tostring(BRANCH), tostring(jit and jit.arch), cv("gmod_mcore_test"), cv("mat_queue_mode"), cv("cl_threaded_bone_setup"),
                cv("mat_dxlevel"), cv("r_rootlod"), cv("r_lod"), addon, dl, extra, table.concat(results, " "))
            net.Start("MRP_PMDiag") net.WriteString(info) net.SendToServer()
            if bad > 0 then
                chat.AddText(Color(255, 170, 60), "[Military RP] ", color_white,
                    "Les modèles russes de ton jeu sont abîmés (article Workshop PM RU MOD). Quitte GMod, supprime le dossier steamapps/workshop/content/4000/3854098868 (et garrysmod/cache/workshop s'il existe), puis reconnecte-toi pour les retélécharger.")
            end
            return
        end
        local data = file.Read(e[1], "GAME")
        local tag
        if not data then
            tag = "absent"
            bad = bad + 1
        else
            local crc = util.CRC(data)
            if #data == e[2] and crc == e[3] then
                tag = "ok"
            elseif #data == e[4] and crc == e[5] then
                tag = "ancien"
            else
                tag = "KO(" .. #data .. "," .. crc .. ")"
                bad = bad + 1
            end
        end
        data = nil
        results[#results + 1] = e[1]:match("([^/]+)$") .. "=" .. tag
        timer.Simple(1, step)
    end
    step()
end

hook.Add("InitPostEntity", "MRP_PMDiag", function()
    timer.Simple(40, run)
end)

