-- oink.industries
-- lua source: lua/autorun/client/cl_ark_perf_echantillon.lua
-- cl_ark_perf_echantillon.lua
-- Emplacement : garrysmod/lua/autorun/client/ (hors depot, envoye par AddCSLuaFile depuis ark_integrite.lua).
-- 25/12/2026, Slayn : « à chaque fois que quelqu'un vient sur le serveur, on check juste dans ses LUA est-ce qu'il a
-- des scripts qui peuvent être des cheats […] on bannit automatiquement » ; « il faudrait pas que ça fasse lag le
-- serveur ou le client […] juste au début, quand il arrive, un petit check ».
-- UNE seule fois par connexion, une minute apres l'arrivee :
--   1. releve des fonctions des crochets, commandes et recepteurs (references seulement, d'un coup, sans calcul),
--      puis lecture de leur fichier source par paquets de 150 sur plusieurs images : aucun a-coup ;
--   2. envoi au serveur de la liste des fichiers sources (texte compresse), sans aucun test de disque ;
--   3. le serveur renvoie les quelques noms qu'il ne connait pas ; on teste seulement ceux-la sur le disque (MOD).
--   4. s'il y a un fichier ajoute par le joueur, le serveur demande sa copie (preuve) avant de bannir.
if SERVER then return end

local NOM = "ark_perf_ech"
local fait = false

local function Envoyer1(liste)
    local d = util.Compress(table.concat(liste, "\n"))
    if not d or #d == 0 or #d > 60000 then return end
    net.Start(NOM)
    net.WriteUInt(1, 2)
    net.WriteUInt(#d, 16)
    net.WriteData(d, #d)
    net.SendToServer()
end

local exemples = {}

local function Lancer()
    if fait then return end
    fait = true
    -- Releve des references d'un coup : l'iteration ne doit pas enjamber une image (une table qui change pendant
    -- un pairs suspendu casse le parcours).
    local fonctions, etiquettes = {}, {}
    for ev, t in pairs(hook.GetTable()) do
        for k, f in pairs(t) do
            if isfunction(f) then fonctions[#fonctions + 1] = f etiquettes[#fonctions] = ev .. "=" .. tostring(k) end
        end
    end
    for k, f in pairs(concommand.GetTable() or {}) do
        if isfunction(f) then fonctions[#fonctions + 1] = f etiquettes[#fonctions] = "cmd=" .. tostring(k) end
    end
    for k, f in pairs(net.Receivers or {}) do
        if isfunction(f) then fonctions[#fonctions + 1] = f etiquettes[#fonctions] = "net=" .. tostring(k) end
    end

    local i, liste = 1, {}
    timer.Create("ark_perf_ech", 0, 0, function()
        local fin = math.min(i + 149, #fonctions)
        for j = i, fin do
            local info = debug.getinfo(fonctions[j], "S")
            local s = info and info.short_src
            -- seuls les vrais chemins de fichier : les bouts de code envoyes par le serveur n'ont pas de chemin
            if s and not exemples[s] and #s <= 200 and string.find(s, "%.lua$") and string.find(s, "/", 1, true) then
                exemples[s] = etiquettes[j]
                liste[#liste + 1] = s
            end
        end
        i = fin + 1
        if i > #fonctions then
            timer.Remove("ark_perf_ech")
            fonctions, etiquettes = nil, nil
            Envoyer1(liste)
        end
    end)
end

-- Le serveur renvoie les fichiers qu'il ne connait pas : on dit lesquels sont sur le disque du joueur.
-- Un test de disque par image (mesure du 25/12 : jusqu'a 2 ms par test sur un PC lent), puis une seule reponse.
local repondu, copie = false, false

-- Demande 2 du serveur : copier les fichiers trouves (preuve), un morceau de 30 Ko par image.
local function Copier()
    if copie then return end
    copie = true
    local n = net.ReadUInt(2)
    local envois = {}
    for k = 1, n do
        local s = net.ReadString()
        local d = util.Compress(string.sub(file.Read(s, "MOD") or "", 1, 300000)) or ""
        local morceaux = math.max(1, math.ceil(#d / 30000))
        if morceaux > 12 then d, morceaux = "", 1 end
        for m = 1, morceaux do envois[#envois + 1] = { k, m, morceaux, string.sub(d, (m - 1) * 30000 + 1, m * 30000) } end
    end
    local i = 1
    timer.Create("ark_perf_ech3", 0, 0, function()
        local e = envois[i]
        if not e then timer.Remove("ark_perf_ech3") return end
        i = i + 1
        net.Start(NOM)
        net.WriteUInt(3, 2)
        net.WriteUInt(e[1], 2)
        net.WriteUInt(e[2], 8)
        net.WriteUInt(e[3], 8)
        net.WriteUInt(#e[4], 16)
        if #e[4] > 0 then net.WriteData(e[4], #e[4]) end
        net.SendToServer()
    end)
end

net.Receive(NOM, function()
    if net.ReadUInt(2) == 2 then return Copier() end
    if repondu then return end
    repondu = true
    local n = net.ReadUInt(7)
    local noms = {}
    for _ = 1, n do noms[#noms + 1] = net.ReadString() end
    local rep, k = {}, 1
    timer.Create("ark_perf_ech2", 0, 0, function()
        local s = noms[k]
        if s then
            rep[#rep + 1] = { s, file.Exists(s, "MOD") == true, string.sub(exemples[s] or "", 1, 120) }
            k = k + 1
            return
        end
        timer.Remove("ark_perf_ech2")
        net.Start(NOM)
        net.WriteUInt(2, 2)
        net.WriteUInt(#rep, 7)
        for _, r in ipairs(rep) do
            net.WriteString(r[1])
            net.WriteBool(r[2])
            net.WriteString(r[3])
        end
        net.SendToServer()
    end)
end)

hook.Add("InitPostEntity", "ark_perf_ech", function()
    timer.Simple(60, Lancer)
end)

