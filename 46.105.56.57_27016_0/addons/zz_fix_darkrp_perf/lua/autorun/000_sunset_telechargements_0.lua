-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/000_sunset_telechargements.lua
-- =====================================================================
--  Sunset EasyRP — Ne plus annoncer les fichiers deja livres par les packs Workshop
--
--  SUNSET PERF 17/12/2026 : mesure des connexions au DEV (_outils/mesure_connexion). Juste
--  avant d'ouvrir la carte, le jeu du joueur restait bloque ~10 s : il verifiait un par un
--  tous les fichiers que le serveur annonce avec resource.AddFile / resource.AddSingleFile
--  (iPhone ~500, saisons 489, pompiers 91, plus tous les autres addons), a CHAQUE connexion.
--  Preuve : en se connectant avec "cl_downloadfilter none" (pas de verification), on passe
--  de 15,0 s a 4,9 s entre la reception des listes et l'ouverture de la carte.
--  Or presque tous ces fichiers sont deja dans les packs que le joueur recoit.
--
--  Ici : quand un addon annonce un fichier, on regarde s'il est dans un pack Workshop
--  - monte sur le serveur ET
--  - envoye aux joueurs (resource.AddWorkshop).
--  Si oui, il n'est plus annonce (le pack le donne deja). Sinon rien ne change : il est
--  annonce comme avant (contenu de test, fichier pas encore publie, icone du gamemode...).
--  resource.AddWorkshop n'est pas modifie : les packs sont envoyes comme avant.
--
--  Les annonces faites pendant le chargement du Lua attendent l'evenement Initialize : a ce
--  moment-la tous les packs envoyes sont connus (lua/autorun/server/workshop.lua passe apres
--  ce fichier).
--
--  Le nom commence par 000 : il doit passer avant les addons qui annoncent leurs fichiers.
--  Coupure : sunset_telechargements_filtre 0 (console serveur), puis redemarrage.
--  Bilan au demarrage dans la console, detail dans data/sunset_telechargements.txt.
--  Fichier NOUVEAU : sans effet avant un redemarrage (la liste se fait au demarrage).
-- =====================================================================

if not SERVER then return end
if SunsetTelechargements or GAMEMODE then return end -- arrive en pleine partie : la liste est deja faite, ne rien toucher

local cvFiltre = CreateConVar("sunset_telechargements_filtre", "1", FCVAR_ARCHIVE,
    "1 = n'annonce plus aux joueurs les fichiers deja livres par les packs Workshop")

local fAddFile, fAddSingleFile, fAddWorkshop = resource.AddFile, resource.AddSingleFile, resource.AddWorkshop

local S = {
    tEnvoyes = {},  -- [wsid] = true : packs envoyes aux joueurs
    tAttente = {},  -- annonces faites avant Initialize : { fonction, chemin }
    tVus = {},      -- [chemin] = true : deja traite
    tGardes = {},   -- chemins toujours annonces
    nAnnonces = 0, nRetires = 0, nOctets = 0, nPacks = 0,
    bPret = false,
}
SunsetTelechargements = S

-- Noms de packs qu'on ne peut pas utiliser : ce sont aussi des noms de dossiers du jeu
local tReserves = {}
for _, s in ipairs({ "GAME", "LUA", "lcl", "lsv", "LuaMenu", "DATA", "MOD", "DOWNLOAD", "BASE_PATH",
    "EXECUTABLE_PATH", "MOD_WRITE", "GAME_WRITE", "DEFAULT_WRITE_PATH", "workshop", "thirdparty",
    "garrysmod", "hl2", "cstrike", "PLATFORM", "CONFIG", "LOGDIR", "GAMEBIN" }) do
    tReserves[string.lower(s)] = true
end

local tPacks -- titres des packs montes ici et envoyes aux joueurs
local function listerPacks()
    local tTitres, tExclus = {}, {}
    for _, a in ipairs(engine.GetAddons()) do
        local sTitre = a.mounted and a.title
        if isstring(sTitre) and sTitre ~= "" then
            -- deux packs du meme nom, dont un pas envoye : impossible de les distinguer, on s'abstient
            if not S.tEnvoyes[tostring(a.wsid)] or tReserves[string.lower(sTitre)] then
                tExclus[sTitre] = true
            else
                tTitres[sTitre] = true
            end
        end
    end
    tPacks = {}
    for sTitre in pairs(tTitres) do
        if not tExclus[sTitre] then tPacks[#tPacks + 1] = sTitre end
    end
    S.nPacks = #tPacks
end

-- Fichiers d'un dossier presents dans ces packs : [nom en minuscules] = true (un seul passage par dossier)
local tDossiers = {}
local function dansUnPack(sChemin)
    local sDossier, sNom = string.match(sChemin, "^(.*)/([^/]+)$")
    if not sDossier then return false end
    local t = tDossiers[sDossier]
    if not t then
        t = {}
        for _, sTitre in ipairs(tPacks) do
            for _, f in ipairs(file.Find(sDossier .. "/*", sTitre) or {}) do t[string.lower(f)] = true end
        end
        tDossiers[sDossier] = t
    end
    return t[sNom] == true
end

local function annoncer(fOrigine, sFichier)
    if not cvFiltre:GetBool() then return fOrigine(sFichier) end
    local s = string.lower(string.gsub(sFichier, "\\", "/"))
    s = string.gsub(string.gsub(s, "/+", "/"), "^/", "")
    if not S.tVus[s] then
        S.tVus[s] = true
        S.nAnnonces = S.nAnnonces + 1
        if dansUnPack(s) then
            S.nRetires = S.nRetires + 1
            S.nOctets = S.nOctets + (file.Size(s, "GAME") or 0)
            S.tVus[s] = "pack"
        else
            S.tGardes[#S.tGardes + 1] = s
        end
    end
    if S.tVus[s] == "pack" then return end
    return fOrigine(sFichier)
end

local function enveloppe(fOrigine)
    return function(sFichier, ...)
        -- appel inhabituel : on laisse GMod repondre comme avant
        if not isstring(sFichier) then return fOrigine(sFichier, ...) end
        if not S.bPret then
            S.tAttente[#S.tAttente + 1] = { fOrigine, sFichier }
            return
        end
        return annoncer(fOrigine, sFichier)
    end
end

resource.AddFile = enveloppe(fAddFile)
resource.AddSingleFile = enveloppe(fAddSingleFile)
resource.AddWorkshop = function(xId, ...)
    S.tEnvoyes[tostring(xId)] = true
    return fAddWorkshop(xId, ...)
end

hook.Add("Initialize", "SunsetTelechargements", function()
    local t0 = SysTime()
    listerPacks()
    S.bPret = true
    local tAttente = S.tAttente
    S.tAttente = {}
    for _, t in ipairs(tAttente) do annoncer(t[1], t[2]) end

    -- le bilan attend les addons qui annoncent leurs fichiers pendant Initialize
    local fDuree = SysTime() - t0
    timer.Simple(5, function()
        print(("[Sunset] Telechargements : %d fichiers annonces par les addons, %d deja dans les %d packs envoyes (retires, %.0f Mo), %d gardes (%.0f ms)")
            :format(S.nAnnonces, S.nRetires, S.nPacks, S.nOctets / 1e6, #S.tGardes, fDuree * 1000))
        table.sort(S.tGardes)
        file.Write("sunset_telechargements.txt", ("Fichiers toujours annonces aux joueurs (%d)\n"):format(#S.tGardes)
            .. table.concat(S.tGardes, "\n") .. "\n")
        tDossiers = {}
    end)
end)

