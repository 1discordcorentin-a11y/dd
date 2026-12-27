-- oink.industries
-- lua source: lua/autorun/mrp_armes_diag.lua
-- Relevé des armes (23/12/2026) : des joueurs ne voient plus les armes TFA. Observation seule.
-- Une fois par connexion, le joueur envoie la taille de quelques fichiers d'armes et l'état des deux packs.
-- Le serveur compare à ses propres fichiers et écrit une ligne, sans pseudo ni SteamID, dans data/mrp_armes_diag/.
-- util.IsValidModel n'est pas utilisé : il précharge le modèle. Coupure : mrp_armes_diag 0.
local actif = CreateConVar("mrp_armes_diag", "1", FCVAR_REPLICATED, "Relevé des modèles d'armes à la connexion")
local NET = "MRP_ArmesDiag"
local MAX_OCTETS = 1500
local MAX_FICHIER = 1024 * 1024

local MODELES = {
    "marnal/armes/famas/220168a1/v_ins2_squad_giat_famas_felin",
    "marnal/armes/famas/220168a1/w_ins2_squad_giat_famas_felin",
    "marnal/armes/tfa_416/e6e20a04/v_ins2_hk416d",
    "marnal/armes/tfa_416/e6e20a04/w_ins2_hk416d",
    "marnal/armes/weapons/c_mw_pkm",
    "marnal/armes/weapons/w_mw_pkm",
}
local MATIERES = {
    "materials/marnal/armes/pkm/b8db7da7/weapon_vm_lm_pkilo_stockadapter.vmt",
    "materials/marnal/armes/m14ebr/27bdc9a8/t_1p_m14ebr_d.vtf",
}

local fichiers = {}
for _, nom in ipairs(MODELES) do
    for _, fin in ipairs({".mdl", ".vvd", ".dx90.vtx"}) do
        fichiers[#fichiers + 1] = "models/" .. nom .. fin
    end
end
for _, nom in ipairs(MATIERES) do fichiers[#fichiers + 1] = nom end

local function taille(chemin)
    if not file.Exists(chemin, "GAME") then return -1 end
    return file.Size(chemin, "GAME") or -1
end

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(NET)
    local vus = {}

    net.Receive(NET, function(bits, ply)
        if not IsValid(ply) or vus[ply] then return end
        vus[ply] = true
        if not actif:GetBool() or bits > (MAX_OCTETS + 1) * 8 then return end

        local recu = util.JSONToTable(net.ReadString() or "")
        if not istable(recu) or not istable(recu.t) then return end

        local absents, differents, liste = 0, 0, {}
        for i, chemin in ipairs(fichiers) do
            local ici, la = taille(chemin), tonumber(recu.t[i]) or -1
            if la < 0 then
                absents = absents + 1
                liste[#liste + 1] = string.GetFileFromFilename(chemin) .. "=absent"
            elseif la ~= ici then
                differents = differents + 1
                liste[#liste + 1] = string.GetFileFromFilename(chemin) .. "=" .. math.floor(la)
            end
        end

        local function propre(v) return (string.gsub(string.sub(tostring(v or "?"), 1, 60), "[^%w_,=]", "")) end
        local jour = os.date("%Y-%m-%d")
        local nom = "mrp_armes_diag/" .. jour .. ".txt"
        file.CreateDir("mrp_armes_diag")
        if (file.Size(nom, "DATA") or 0) > MAX_FICHIER then return end
        file.Append(nom, string.format("%s n=%d absents=%d differents=%d sur=%d mod=%s mat=%s chemins=%s charges=%s | %s\n",
            os.date("%Y-%m-%d %H:%M:%S"), ply:UserID(), absents, differents, #fichiers,
            propre(recu.mod), propre(recu.mat), propre(recu.ch), propre(recu.c), table.concat(liste, ",")))
    end)

    hook.Add("PlayerDisconnected", NET, function(ply) vus[ply] = nil end)
    return
end

local fait = false
local function releve()
    if fait or not actif:GetBool() then return end
    fait = true

    local packs = {}
    for _, a in ipairs(engine.GetAddons()) do
        packs[tostring(a.wsid)] = (a.mounted and "monte" or "non_monte") .. ",telecharge=" .. (a.downloaded and "oui" or "non") .. ",maj=" .. tostring(a.updated)
    end

    local tailles = {}
    for i, chemin in ipairs(fichiers) do tailles[i] = taille(chemin) end

    local charges = ""
    for _, nom in ipairs(MODELES) do
        charges = charges .. (util.IsModelLoaded("models/" .. nom .. ".mdl") and "1" or "0")
    end

    -- La table des chemins doit exister et savoir convertir un ancien chemin.
    local chemins = "absent"
    if istable(MarnalPackChemins) and isfunction(MarnalPackChemins.Model) then
        chemins = MarnalPackChemins.Model("models/weapons/c_mw_pkm.mdl") == "models/marnal/armes/weapons/c_mw_pkm.mdl" and "bon" or "vide"
    end

    local texte = util.TableToJSON({t = tailles, mod = packs["3854068984"] or "absent", mat = packs["3854067544"] or "absent", ch = chemins, c = charges})
    if #texte > MAX_OCTETS then return end
    net.Start(NET)
    net.WriteString(texte)
    net.SendToServer()
end

hook.Add("InitPostEntity", NET, function() timer.Simple(60, releve) end)

