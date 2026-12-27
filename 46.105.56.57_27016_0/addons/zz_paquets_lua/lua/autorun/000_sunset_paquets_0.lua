-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/autorun/000_sunset_paquets.lua
-- =====================================================================
--  PAQUETS LUA : moins de fichiers Lua envoyes = connexion plus courte.
--
--  Cote joueur, GMod reparcourt la liste de TOUS les fichiers Lua recus a chaque
--  include() (~3 ms) et a chaque file.Find (~32 ms). Avec 3 000 fichiers, ca bloque
--  le jeu une vingtaine de secondes. Ici, les fichiers client des addons sont envoyes
--  regroupes dans sunset_paquets/p001.lua... et servis depuis la memoire.
--
--  - Les paquets sont fabriques par _outils/paquets_lua/fabriquer.py.
--  - Au demarrage, le serveur compare chaque fichier a sa version en paquet. S'il a
--    change, il est envoye normalement : rien a refaire apres une modification.
--  - Le lua refresh marche toujours : le serveur surveille les fichiers regroupes et
--    renvoie aux joueurs connectes celui qui change. Ceux qui etaient en plein chargement
--    a ce moment-la le recoivent des qu'ils arrivent en jeu (rattrapage, 19/12/2026).
--  - ARRET D'URGENCE : creer garrysmod/data/sunset_paquets/arret.txt et redemarrer.
--  - Controle : data/sunset_paquets/controle.txt = tout est AUSSI envoye normalement,
--    et le jeu compare ses reponses a celles de GMod ("[Paquets]" dans la console).
--
--  Nom en 000 : doit passer avant tous les autres.
-- =====================================================================
if SunsetPaquets or GAMEMODE then return end -- lua refresh : ne s'installe qu'au demarrage

local getinfo, find, gsub, lower, sub, match = debug.getinfo, string.find, string.gsub, string.lower, string.sub, string.match
local DOSSIER, PREFIXE = "sunset_paquets/", "sunset_paquets|"
local includeMoteur = include

-- Chemin propre (casse gardee) : pas de "\", de "//", de "./" ni de "x/../"
local function propre(p)
    if find(p, "\\", 1, true) then p = gsub(p, "\\", "/") end
    if find(p, "//", 1, true) then p = gsub(p, "/+", "/") end
    if find(p, "./", 1, true) then
        p = gsub(p, "^%./", "")
        local n
        repeat p, n = gsub(p, "([^/]+)/%.%./", function(s) if s ~= ".." then return "" end end, 1) until n == 0 or not find(p, "/../", 1, true)
        p = gsub(p, "/%./", "/")
    end
    return p
end

local function dossier(p) return match(p, "^(.*)/[^/]*$") or "" end

-- "@addons/xxx/lua/a/b.lua" -> "a/b.lua"
local function relatif(s)
    if sub(s, 1, 1) ~= "@" then return end
    return match(s, "^@addons/[^/]+/lua/(.+)$") or match(s, "^@gamemodes/(.+)$") or match(s, "^@lua/(.+)$")
end

-- Fichier que le moteur est en train d'executer : GMod cherche d'abord a cote de lui
-- (et pas a cote du fichier ou la fonction est ecrite). C'est le morceau principal le
-- plus haut sous le dernier include() du moteur. 2e resultat : le morceau le plus proche,
-- different quand un module est charge par require() (SAM et sa bibliotheque sui).
local function courant(n)
    local r, sProche
    while true do
        local i = getinfo(n, "Sf")
        if not i or i.func == includeMoteur then return r, sProche end
        if i.what == "main" then
            r = relatif(i.source) or r
            sProche = sProche or r
        end
        n = n + 1
    end
end

-- =====================================================================
--  SERVEUR
-- =====================================================================
if SERVER then
    if file.Exists("sunset_paquets/arret.txt", "DATA") then
        print("[Paquets] Arretes par data/sunset_paquets/arret.txt : envoi normal des fichiers Lua.")
        return
    end
    local bControle = file.Exists("sunset_paquets/controle.txt", "DATA")
    local BASE = "addons/zz_paquets_lua/lua/" .. DOSSIER
    local fDebut = SysTime()

    local function bon(sNom, iCrc, iTaille)
        local s = file.Read(BASE .. sNom, "MOD")
        return s and #s == iTaille and tonumber(util.CRC(s)) == iCrc
    end

    local tIndex = include(DOSSIER .. "sv_index.lua")
    if not istable(tIndex) or not bon("i_" .. tIndex.version .. ".lua", tIndex.cl[1], tIndex.cl[2]) then
        print("[Paquets] ERREUR : index absent ou incomplet, envoi normal des fichiers Lua.")
        return
    end
    for _, t in ipairs(tIndex.paquets) do
        if not bon(t[1], t[2], t[3]) then
            print("[Paquets] ERREUR : " .. t[1] .. " absent ou incomplet, envoi normal des fichiers Lua.")
            return
        end
    end

    -- Chaque fichier regroupe est-il toujours le meme sur ce serveur ?
    local tFichiers, tListe, tCouverts, tConnus = {}, {}, {}, {}
    local iModifies, iAbsents = 0, 0
    for _, t in ipairs(tIndex.fichiers) do
        local sDisque = tIndex.racines[t[1]] .. t[2]
        local s = file.Read(sDisque, "MOD")
        local f = { chemin = t[2], disque = sDisque, crc = t[3], taille = t[4], t = file.Time(sDisque, "MOD") }
        if not s then
            f.etat = "absent"
            iAbsents = iAbsents + 1
        elseif #s ~= t[4] or tonumber(util.CRC(s)) ~= t[3] then
            f.etat = "modifie"
            f.crc = tonumber(util.CRC(s))
            iModifies = iModifies + 1
            if iModifies <= 30 then print("[Paquets] Modifie depuis la fabrication, envoye a part : " .. sDisque) end
        else
            f.etat = "paquet"
        end
        tFichiers[lower(t[2])] = f
        tListe[#tListe + 1] = f
        local d = lower(dossier(t[2]))
        while d ~= "" and not tCouverts[d] do
            tCouverts[d] = true
            d = dossier(d)
        end
    end
    for _, c in ipairs(tIndex.hors) do tConnus[lower(c)] = c end
    local fVerif = SysTime() - fDebut
    local function couvert(d)
        while d ~= "" do
            if tCouverts[d] then return true end
            d = dossier(d)
        end
    end

    SunsetPaquets = { version = tIndex.version }
    util.AddNetworkString("sunset_paquets_maj")
    util.AddNetworkString("sunset_paquets_pret")       -- joueur -> serveur : arrive en jeu
    util.AddNetworkString("sunset_paquets_rattrapage") -- serveur -> joueur : change pendant son chargement

    -- Ce que le joueur doit savoir en plus des paquets passe par des noms de chaines
    -- reseau : c'est la seule chose deja arrivee chez lui quand ses Lua demarrent.
    --   "=chemin" : le prendre dans l'envoi normal      "-chemin" : n'existe pas
    --   "+chemin" : existe finalement, le prendre dans son paquet
    local tPublies, bPret, bPrevu, tAttente = {}, false, false, {}
    local function publier()
        bPrevu = false
        local s = PREFIXE
        for _, x in ipairs(tAttente) do
            if #s + #x > 900 then
                util.AddNetworkString(s)
                s = PREFIXE
            end
            s = s .. x .. "|"
        end
        if s ~= PREFIXE then util.AddNetworkString(s) end
        tAttente = {}
    end
    local function signaler(sSigne, sChemin)
        local x = sSigne .. sChemin
        if tPublies[x] then return end
        tPublies[x] = true
        tAttente[#tAttente + 1] = x
        if bPret and not bPrevu then
            bPrevu = true
            timer.Simple(0, publier) -- groupes : une chaine reseau pour une vingtaine de fichiers
        end
    end

    local addMoteur = AddCSLuaFile
    local tDemandes, tConnusVus = {}, {}
    function AddCSLuaFile(p)
        local sCourant, sProche = courant(3)
        local a, b
        if p == nil then -- le fichier en cours
            if sCourant ~= sProche then -- lequel ? GMod le sait : le laisser faire, un envoi en trop ne gene pas
                for _, c in ipairs({ sCourant, sProche }) do
                    local f, sConnu = tFichiers[lower(c)], tConnus[lower(c)]
                    if f then
                        f.demande = true
                        if tPublies["-" .. f.chemin] then signaler(f.etat == "paquet" and "+" or "=", f.chemin) end
                    elseif sConnu then
                        tConnusVus[lower(c)] = true
                        if tPublies["-" .. sConnu] then signaler("=", sConnu) end
                    end
                end
                -- Dans la liste, seulement le module : l'autre peut etre un fichier serveur, jamais dans un paquet
                if bControle and not tFichiers[lower(sProche)] then tDemandes[#tDemandes + 1] = { sProche, false } end
                return addMoteur()
            end
            a = sCourant
        elseif isstring(p) then
            b = propre(p)
            a = sCourant and propre(dossier(sCourant) .. "/" .. p)
        end
        local f = (a and tFichiers[lower(a)]) or (b and tFichiers[lower(b)])
        if f then
            f.demande = true
            if f.etat == "paquet" then
                if tPublies["-" .. f.chemin] then signaler("+", f.chemin) end
                if not bControle then return end -- deja dans un paquet : rien a envoyer
            elseif f.etat == "modifie" then
                signaler("=", f.chemin)
            end
        else
            -- Nouveau fichier dans un dossier regroupe : le joueur doit le voir dans file.Find
            for _, c in ipairs({ a or false, b or false }) do
                if c and tConnus[lower(c)] then
                    tConnusVus[lower(c)] = true
                    if tPublies["-" .. tConnus[lower(c)]] then signaler("=", tConnus[lower(c)]) end
                    break
                elseif c and couvert(lower(dossier(c))) and file.Exists(c, "LUA") then
                    signaler("=", c)
                    break
                end
            end
            if bControle then tDemandes[#tDemandes + 1] = { a, b } end
        end
        if p == nil then return addMoteur() end
        return addMoteur(p)
    end

    addMoteur("autorun/000_sunset_paquets.lua")
    addMoteur(DOSSIER .. "i_" .. tIndex.version .. ".lua")
    for _, t in ipairs(tIndex.paquets) do addMoteur(DOSSIER .. t[1]) end

    -- Un joueur en plein chargement ne recoit pas les renvois en direct : il gardait l'ancienne version
    -- d'un fichier et recevait la nouvelle des suivants (menu Echap, 19/12/2026). Des qu'il est en jeu, il
    -- recoit donc ce qui a change depuis le debut de sa connexion, dans l'ordre, un fichier par demi-seconde.
    local tRenvoyes = {} -- le plus ancien en premier
    local tConnexions, tServis = {}, {}
    gameevent.Listen("player_connect")
    hook.Add("player_connect", "SunsetPaquets", function(t) tConnexions[t.userid] = SysTime() end)
    hook.Add("PlayerDisconnected", "SunsetPaquets", function(pJoueur)
        local id = pJoueur:UserID()
        tConnexions[id], tServis[id] = nil, nil
    end)
    net.Receive("sunset_paquets_pret", function(_, pJoueur)
        if not IsValid(pJoueur) then return end
        local id = pJoueur:UserID()
        if tServis[id] then return end -- une seule fois par connexion
        tServis[id] = true
        local fDepuis = math.min(tConnexions[id] or math.huge, SysTime() - pJoueur:TimeConnected()) - 30
        local n = 0
        for _, f in ipairs(tRenvoyes) do
            if f.renvoi >= fDepuis then
                n = n + 1
                timer.Simple(n * 0.5, function()
                    if not IsValid(pJoueur) then return end
                    net.Start("sunset_paquets_rattrapage")
                    net.WriteString(f.disque)
                    net.WriteString(f.chemin)
                    net.WriteUInt(#f.z, 16)
                    net.WriteData(f.z, #f.z)
                    net.Send(pJoueur)
                end)
            end
        end
        if n > 0 then print(("[Paquets] Rattrapage : %d fichier(s) pour %s"):format(n, pJoueur:Nick())) end
    end)

    -- Renvoi d'un fichier modifie pendant que le serveur tourne (lua refresh)
    local function rafraichir(f)
        local s = file.Read(f.disque, "MOD")
        if not s or s == "" then return end
        local iCrc = tonumber(util.CRC(s))
        if iCrc == f.crc then return end
        local x = CompileString(s, f.disque, false)
        if isstring(x) then
            print("[Paquets] " .. f.disque .. " a une erreur, pas renvoye aux joueurs : " .. x)
            return
        end
        f.crc, f.etat = iCrc, "modifie"
        signaler("=", f.chemin)
        addMoteur(f.chemin) -- les prochains joueurs le recevront normalement
        local z = util.Compress(s)
        if #z > 60000 then
            print("[Paquets] " .. f.disque .. " est trop gros pour etre renvoye en direct : il faut se reconnecter.")
            return
        end
        for i = #tRenvoyes, 1, -1 do
            if tRenvoyes[i] == f then table.remove(tRenvoyes, i) end
        end
        tRenvoyes[#tRenvoyes + 1] = f
        f.z, f.renvoi = z, SysTime()
        net.Start("sunset_paquets_maj")
        net.WriteString(f.chemin)
        net.WriteUInt(#z, 16)
        net.WriteData(z, #z)
        net.Broadcast()
        print("[Paquets] Renvoye aux joueurs : " .. f.disque)
    end

    -- 10 fichiers toutes les 0,5 s : tour complet en une minute et demie. (Avant : 20 toutes les
    -- 0,1 s, soit 0,37 ms a chaque fois et 7,5 % du temps Lua du serveur, capture du 18/12 15 h 30)
    -- Sur le DEV, 100 a la fois : un fichier modifie arrive chez nous en une dizaine de secondes.
    local iParTour = file.Exists("sunset_dev.txt", "DATA") and 100 or 10
    local i, tSuspects = 0, {}
    local function surveiller()
        for _ = 1, math.min(iParTour, #tListe) do
            i = i % #tListe + 1
            local f = tListe[i]
            if f.etat ~= "absent" and not tSuspects[f] then
                local t = file.Time(f.disque, "MOD")
                if t ~= f.t and t ~= 0 then tSuspects[f] = { t, file.Size(f.disque, "MOD"), 0 } end
            end
        end
        -- Attendre que l'envoi WinSCP soit fini : meme date et meme taille pendant 2 s
        for f, q in pairs(tSuspects) do
            local t, n = file.Time(f.disque, "MOD"), file.Size(f.disque, "MOD")
            if t == q[1] and n == q[2] then
                q[3] = q[3] + 1
                if q[3] >= 4 then
                    tSuspects[f] = nil
                    f.t = t
                    rafraichir(f)
                end
            else
                q[1], q[2], q[3] = t, n, 0
            end
        end
    end

    -- La liste exacte des fichiers envoyes, pour refaire les paquets
    local function ecrireListe()
        local t = {}
        for _, f in ipairs(tListe) do
            if f.demande then t[#t + 1] = (match(f.disque, "^addons/[^/]+/lua/") or "gamemodes/") .. "\t" .. f.chemin end
        end
        local _, tAddons = file.Find("addons/*", "MOD")
        for _, q in ipairs(tDemandes) do
            for k = 1, 2 do
                local c = q[k]
                if c then
                    local r = file.Exists("gamemodes/" .. c, "MOD") and "gamemodes/"
                    for _, a in ipairs(r and {} or tAddons) do
                        if file.Exists("addons/" .. a .. "/lua/" .. c, "MOD") then
                            r = "addons/" .. a .. "/lua/"
                            break
                        end
                    end
                    if r then
                        t[#t + 1] = r .. "\t" .. c
                        break
                    end
                end
            end
        end
        file.CreateDir("sunset_paquets")
        file.Write("sunset_paquets/liste.txt", table.concat(t, "\n") .. "\n")
        print("[Paquets] Liste de " .. #t .. " fichiers ecrite dans data/sunset_paquets/liste.txt")
    end

    -- Avant le premier joueur
    timer.Simple(0, function()
        util.AddNetworkString(PREFIXE .. "v|" .. tIndex.version .. (bControle and "|controle" or ""))
        bPret = true
        publier()
    end)
    -- Plus tard : esclib, Zero's GrowOP et Methlab ne declarent leurs fichiers qu'apres le demarrage
    timer.Simple(15, function()
        local iJamais = 0
        for _, f in ipairs(tListe) do
            -- Absent, ou jamais demande par les addons de ce serveur : le joueur ne doit pas le voir
            if f.etat == "absent" then
                signaler("-", f.chemin)
            elseif not f.demande then
                iJamais = iJamais + 1
                if iJamais <= 30 then print("[Paquets] Regroupe mais jamais demande par le serveur : " .. f.disque) end
                signaler("-", f.chemin)
            end
        end
        for k, c in pairs(tConnus) do
            if not tConnusVus[k] then signaler("-", c) end
        end
        print(("[Paquets] %d fichiers regroupes en %d paquets ; %d modifies et %d absents envoyes a part, %d jamais demandes (verification : %.2f s)%s"):format(
            #tListe - iModifies - iAbsents, #tIndex.paquets, iModifies, iAbsents, iJamais, fVerif, bControle and " - MODE CONTROLE" or ""))
        if bControle then ecrireListe() end
        timer.Create("SunsetPaquets", 0.5, 0, surveiller)
    end)
    return
end

-- =====================================================================
--  JOUEUR
-- =====================================================================
local fDebut = SysTime()
local tFichiers = {}                              -- chemin en minuscules -> fichier regroupe
local tMoteur = {}                                -- chemin en minuscules -> chemin, envoye normalement
local tDossiers = { [""] = { f = {}, d = {} } }   -- contenu de chaque dossier regroupe
local tMixtes = { [""] = true }                   -- dossiers ou le moteur a aussi des choses a lui
local bControle, sVersion = false, nil

local tAbsents = {}
for n = 1, 4095 do
    local s = util.NetworkIDToString(n)
    if not s or s == "" then break end
    if sub(s, 1, #PREFIXE) == PREFIXE then
        for x in string.gmatch(sub(s, #PREFIXE + 1), "[^|]+") do
            local c = sub(x, 1, 1)
            if c == "=" then tMoteur[lower(sub(x, 2))] = lower(sub(x, 2))
            elseif c == "-" then tAbsents[lower(sub(x, 2))] = true
            elseif c == "+" then tAbsents[lower(sub(x, 2))] = nil
            elseif x == "controle" then bControle = true
            elseif x ~= "v" then sVersion = x end
        end
    end
end
if not sVersion then return end -- arretes sur ce serveur
local tIndex = includeMoteur(DOSSIER .. "i_" .. sVersion .. ".lua")
if not istable(tIndex) then
    ErrorNoHalt("[Paquets] Index " .. sVersion .. " pas recu : reconnecte-toi.\n")
    return
end
for c in pairs(tMoteur) do tAbsents[c] = nil end

-- Chemins en minuscules : c'est ainsi que GMod les range (et les trie) chez le joueur
local function inscrire(sChemin)
    local d, n = match(sChemin, "^(.*)/([^/]*)$")
    local sQuoi = "f"
    while d do
        local k = lower(d)
        local t = tDossiers[k]
        if not t then
            t = { f = {}, d = {} }
            tDossiers[k] = t
        elseif t[sQuoi][lower(n)] then
            return
        end
        t[sQuoi][lower(n)] = n
        sQuoi = "d"
        if d == "" then return end
        local d2, n2 = match(d, "^(.*)/([^/]*)$")
        d, n = d2 or "", n2 or d
    end
end

SunsetPaquets = { version = tIndex.version }
local iPaquets, iRecus, iEnCours = 0, 0, 0
function SunsetPaquets.Ajouter(sRacine, sChemin, sCode)
    iRecus = iRecus + 1
    local k = lower(sChemin)
    if tMoteur[k] or tAbsents[k] then return end
    tFichiers[k] = { racine = lower(sRacine), chemin = k, code = sCode, paquet = iEnCours, taille = #sCode }
    inscrire(k)
end
for n, sNom in ipairs(tIndex.paquets) do
    local i = iRecus
    iEnCours = n
    includeMoteur(DOSSIER .. sNom)
    if iRecus > i then iPaquets = iPaquets + 1 end
end
SunsetPaquets.Ajouter = nil -- un paquet renvoye en direct ne fait rien chez ceux qui jouent

-- Le code est oublie une minute apres l'arrivee en jeu (~14 Mo) ; s'il resert, on relit son paquet
local function code(f)
    if not f.code then
        SunsetPaquets.Ajouter = function(_, c, s)
            local g = tFichiers[lower(c)]
            if g and g.paquet == f.paquet and not g.code then g.code = s end
        end
        includeMoteur(DOSSIER .. tIndex.paquets[f.paquet])
        SunsetPaquets.Ajouter = nil
    end
    return f.code or ""
end
hook.Add("InitPostEntity", "SunsetPaquets", function()
    timer.Simple(60, function()
        for _, f in pairs(tFichiers) do
            if f.paquet then f.code = nil end
        end
    end)
end)
if iPaquets < #tIndex.paquets then
    ErrorNoHalt(("[Paquets] %d paquets recus sur %d : reconnecte-toi.\n"):format(iPaquets, #tIndex.paquets))
end
for _, t in ipairs(tIndex.hors) do
    local k = lower(t)
    if not tAbsents[k] then tMoteur[k] = k end
end
for _, c in pairs(tMoteur) do inscrire(c) end
for _, d in ipairs(tIndex.mixtes) do tMixtes[d] = true end

-- ------------------------------------------------------------- include
local tLancesMoteur = {} -- fichiers a part (tMoteur) deja executes, pour le rattrapage
local tCompte = { include = 0, moteur = 0, cherche = 0, chercheMoteur = 0 }
local tPile = {} -- fichier en cours : table = regroupe, false = execute par le moteur

local function resoudre(p)
    local b = propre(p)
    local tHaut = tPile[#tPile]
    local sCourant
    if tHaut then sCourant = tHaut.chemin else sCourant = courant(4) end
    local a = sCourant and propre(dossier(sCourant) .. "/" .. p)
    if a and sub(a, 1, 1) == "/" then a = sub(a, 2) end
    return (a and tFichiers[lower(a)]) or tFichiers[lower(b)], a, tHaut
end

local function compiler(f)
    local fn = CompileString(code(f), f.racine .. f.chemin, false)
    if isfunction(fn) then return fn end
    ErrorNoHaltWithStack(tostring(fn))
end

-- Comme GMod : une erreur s'affiche, et celui qui a fait l'include continue
local function surErreur(e) ErrorNoHaltWithStack(tostring(e)) end
local function finir(n, ok, ...)
    for i = #tPile, n, -1 do tPile[i] = nil end
    if ok then return ... end
end
local function finirMoteur(n, ...)
    for i = #tPile, n, -1 do tPile[i] = nil end
    return ...
end

local function lancer(f)
    local fn = compiler(f)
    if not fn then return end
    f.lance = true
    local n = #tPile + 1
    tPile[n] = f
    return finir(n, xpcall(fn, surErreur))
end

function include(p)
    if not isstring(p) then return includeMoteur(p) end
    local f, a, tHaut = resoudre(p)
    if f then
        tCompte.include = tCompte.include + 1
        return lancer(f)
    end
    tCompte.moteur = tCompte.moteur + 1
    for _, c in ipairs({ a or false, propre(p) }) do
        if c and tMoteur[lower(c)] then
            tLancesMoteur[lower(c)] = true
            break
        end
    end
    -- Le moteur ne sait pas qu'un fichier regroupe est en cours : lui donner le chemin entier
    if tHaut and a then
        p = tMoteur[lower(a)] or (not tMoteur[lower(propre(p))] and file.Exists(a, "LUA") and a) or p
    end
    local n = #tPile + 1
    tPile[n] = false
    return finirMoteur(n, includeMoteur(p))
end

local compileMoteur = CompileFile
function CompileFile(p, ...)
    local f = isstring(p) and resoudre(p)
    if f then
        f.lance = true
        return compiler(f)
    end
    return compileMoteur(p, ...)
end

-- --------------------------------------------------------------- file.*
local LUA = { lua = true, lcl = true }
local trouverMoteur, existeMoteur, dossierMoteur = file.Find, file.Exists, file.IsDir
local lireMoteur, tailleMoteur = file.Read, file.Size

-- true : on connait tout le contenu du dossier ; nil : demander au moteur
local function connu(d)
    if tDossiers[d] then return not tMixtes[d] or nil end
    while d ~= "" do
        d = dossier(d)
        if tDossiers[d] then return not tMixtes[d] or nil end
    end
end

local tMotifs = {}
local function motif(m)
    local s = tMotifs[m]
    if not s then
        s = "^" .. gsub(gsub(gsub(lower(m), "[%-%.%+%[%]%(%)%$%^%%]", "%%%0"), "%*", ".*"), "%?", ".") .. "$"
        tMotifs[m] = s
    end
    return s
end

local function lister(t, sMotif, tPlus, bInverse)
    local r, vu = {}, {}
    for _, n in ipairs(tPlus or {}) do
        r[#r + 1] = n
        vu[lower(n)] = true
    end
    for k, n in pairs(t) do
        if not vu[k] and find(k, sMotif) then r[#r + 1] = n end
    end
    table.sort(r, bInverse and function(x, y) return x > y end or nil)
    return r
end

local iEcarts = 0
local function ecart(s)
    iEcarts = iEcarts + 1
    if iEcarts <= 60 then print("[Paquets] ECART " .. s) end
end

function file.Find(p, w, sTri, ...)
    if not (isstring(p) and isstring(w) and LUA[lower(w)]) or sub(p, 1, 1) == "/" then return trouverMoteur(p, w, sTri, ...) end
    local d, m = match(propre(p), "^(.*)/([^/]*)$")
    if not d then d, m = "", propre(p) end
    d = lower(d)
    local bConnu = connu(d)
    local t = tDossiers[d]
    if not bConnu and not t then
        tCompte.chercheMoteur = tCompte.chercheMoteur + 1
        return trouverMoteur(p, w, sTri, ...)
    end
    local bInverse, sMotif = sTri == "namedesc", motif(m)
    local a, b
    if bConnu then
        tCompte.cherche = tCompte.cherche + 1
        a, b = lister(t and t.f or {}, sMotif, nil, bInverse), lister(t and t.d or {}, sMotif, nil, bInverse)
    else
        tCompte.chercheMoteur = tCompte.chercheMoteur + 1
        a, b = trouverMoteur(p, w, sTri, ...)
        a, b = lister(t.f, sMotif, a, bInverse), lister(t.d, sMotif, b, bInverse)
    end
    if bControle then
        local x, y = trouverMoteur(p, w, sTri, ...)
        local s1, s2 = table.concat(a, ",") .. " / " .. table.concat(b, ","), table.concat(x or {}, ",") .. " / " .. table.concat(y or {}, ",")
        if s1 ~= s2 then ecart("file.Find(" .. p .. ") paquets : " .. s1 .. "   GMod : " .. s2) end
    end
    return a, b
end

-- "f" fichier, "d" dossier, false n'existe pas, nil demander au moteur
local function quoi(p)
    local k = gsub(lower(propre(p)), "/$", "")
    if tFichiers[k] or tMoteur[k] then return "f" end
    if k ~= "" and tDossiers[k] then return "d" end
    if connu(dossier(k)) then return false end
end

function file.Exists(p, w, ...)
    if isstring(p) and isstring(w) and LUA[lower(w)] then
        local q = quoi(p)
        if q ~= nil then
            if bControle and existeMoteur(p, w) ~= (q ~= false) then ecart("file.Exists(" .. p .. ") paquets : " .. tostring(q)) end
            return q ~= false
        end
    end
    return existeMoteur(p, w, ...)
end

function file.IsDir(p, w, ...)
    if isstring(p) and isstring(w) and LUA[lower(w)] then
        local q = quoi(p)
        if q ~= nil then return q == "d" end
    end
    return dossierMoteur(p, w, ...)
end

function file.Read(p, w, ...)
    local f = isstring(p) and isstring(w) and LUA[lower(w)] and tFichiers[lower(propre(p))]
    if f then return code(f) end
    return lireMoteur(p, w, ...)
end

function file.Size(p, w, ...)
    local f = isstring(p) and isstring(w) and LUA[lower(w)] and tFichiers[lower(propre(p))]
    if f then return f.taille end
    return tailleMoteur(p, w, ...)
end

-- --------------------------------------------------------- lua refresh
local function relancer(f)
    local gm = GM
    if f.racine == "gamemodes/" and not gm then GM = GAMEMODE end
    lancer(f)
    GM = gm
end
net.Receive("sunset_paquets_maj", function()
    local f = tFichiers[lower(net.ReadString())]
    local n = net.ReadUInt(16)
    local s = util.Decompress(net.ReadData(n) or "")
    if not f or not s or s == "" then return end -- recu normalement : GMod s'en occupe
    f.code, f.taille, f.paquet = s, #s, nil -- ne vient plus d'un paquet : a garder
    if not f.lance then return end
    relancer(f)
    print("[Paquets] Mis a jour en direct : " .. f.chemin)
end)

-- Ce qui a change pendant notre chargement : voir le serveur
net.Receive("sunset_paquets_rattrapage", function()
    local sDisque, sChemin = lower(net.ReadString()), lower(net.ReadString())
    local n = net.ReadUInt(16)
    local s = util.Decompress(net.ReadData(n) or "")
    if not s or s == "" then return end
    local f = tFichiers[sChemin]
    if f then
        if not f.paquet and f.code == s then return end -- deja recu en direct
        f.code, f.taille, f.paquet = s, #s, nil
    else -- envoye a part : GMod a pu nous en donner l'ancienne version, ou rien du tout
        f = { racine = sub(sDisque, 1, #sDisque - #sChemin), chemin = sChemin, code = s, taille = #s, lance = tLancesMoteur[sChemin] }
        if not existeMoteur(sChemin, "LUA") then
            tFichiers[sChemin] = f
            inscrire(sChemin)
        end
    end
    if not f.lance then return end
    relancer(f)
    print("[Paquets] Rattrape apres le chargement : " .. f.chemin)
end)
hook.Add("InitPostEntity", "SunsetPaquetsPret", function()
    net.Start("sunset_paquets_pret")
    net.SendToServer()
end)

print(("[Paquets] %d fichiers recus en %d paquets, prets en %.2f s"):format(iRecus, iPaquets, SysTime() - fDebut))
hook.Add("Initialize", "SunsetPaquets", function() tPile = {} end)
hook.Add("InitPostEntity", "SunsetPaquetsBilan", function()
    print(("[Paquets] Chargement : %d fichiers servis par les paquets, %d par GMod ; recherches : %d et %d%s"):format(
        tCompte.include, tCompte.moteur, tCompte.cherche, tCompte.chercheMoteur,
        bControle and ("\n[Paquets] CONTROLE termine : " .. iEcarts .. " ecart(s)") or ""))
end)

