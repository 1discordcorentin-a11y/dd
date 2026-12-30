-- oink.industries
-- lua source: addons/ark_core/lua/autorun/!!_sv_ark_carte.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- PASSAGE A rp_arkaia_v2 (14/11/2026) : LES DONNEES RANGEES PAR NOM DE MAP SUIVENT.
--
-- Beaucoup de systèmes rangent ce qui a été posé en jeu sous le nom de la map :
-- PermaProps (PNJ, décors), vendeurs, routes du convoi, repères de missions,
-- zones paisibles, météo, gisements, nœuds, labos, textes 3D, notes papier,
-- portails, dupes. Sous un nouveau nom, tout aurait disparu au reboot.
--
-- Au premier démarrage sur rp_arkaia_v2, chaque donnée de arkaia_v1_1 est
-- RECOPIÉE sous le nouveau nom, une seule fois :
--   · jamais d'écrasement : une donnée déjà présente pour rp_arkaia_v2 est gardée ;
--   · jamais d'effacement : tout ce qui est rangé sous arkaia_v1_1 reste en place
--     (retour arrière possible, comparaison) ;
--   · synchrone, avant tout chargement (lua/autorun, préfixe « !! », jamais envoyé
--     aux clients) : les systèmes qui lisent
--     ces données au démarrage trouvent déjà la copie.
-- Ce qui est à Kiri est recopié tel quel : sa géométrie a changé, le staff le
-- replace en jeu (les autres villages ne bougent pas).
--
-- Les données de la base MySQL (drapeaux) ne sont pas copiées : elles gardent leur
-- clé d'origine (ARK_CarteDonnees, autorun/!!_sh_ark_carte.lua).

if not SERVER then return end
if game.GetMap() ~= (ARK_CARTE_NOUVELLE or "rp_arkaia_v2") then return end

local ANCIENNE = ARK_CARTE_ANCIENNE or "arkaia_v1_1"
local NOUVELLE = ARK_CARTE_NOUVELLE or "rp_arkaia_v2"
local bilan = {}

-- L'heure du premier démarrage sur la nouvelle map, gardée d'un reboot à l'autre :
-- tout ce qui a été enregistré AVANT (positions de reconnexion…) date de l'ancienne.
do
    local f = "ark_carte_" .. NOUVELLE .. "_bascule.txt"
    ARK_CARTE_BASCULE = tonumber(file.Read(f, "DATA") or "")
    if not ARK_CARTE_BASCULE then
        ARK_CARTE_BASCULE = os.time()
        file.Write(f, tostring(ARK_CARTE_BASCULE))
    end
end

local function note(fmt, ...)
    bilan[#bilan + 1] = string.format(fmt, ...)
end

-- ── 1. Fichiers data dont le nom porte la map ────────────────────────────────
-- Parcours de data/ sur trois niveaux (tous les fichiers connus sont à un ou
-- deux niveaux, advdupe2/maps/<map>/ à trois).
local copies = 0
local function CopierFichier(src)
    local dst = string.gsub(src, ANCIENNE, NOUVELLE)
    if dst == src or file.Exists(dst, "DATA") then return end
    local contenu = file.Read(src, "DATA")
    if not contenu then return end
    local dossier = string.GetPathFromFilename(dst)
    if dossier and dossier ~= "" then file.CreateDir(dossier) end
    file.Write(dst, contenu)
    if file.Exists(dst, "DATA") then
        copies = copies + 1
    else
        note("fichier NON copié (extension refusée ?) : %s", src)
    end
end

local function Parcourir(dossier, profondeur)
    local fichiers, dossiers = file.Find((dossier == "" and "" or dossier .. "/") .. "*", "DATA")
    for _, f in ipairs(fichiers or {}) do
        local chemin = (dossier == "" and "" or dossier .. "/") .. f
        if string.find(chemin, ANCIENNE, 1, true) then CopierFichier(chemin) end
    end
    if profondeur <= 0 then return end
    for _, d in ipairs(dossiers or {}) do
        Parcourir((dossier == "" and "" or dossier .. "/") .. d, profondeur - 1)
    end
end

-- Le parcours ne tourne qu'au premier démarrage réussi (marqueur), pas à chaque reboot.
local MARQUEUR = "ark_carte_" .. NOUVELLE .. "_fichiers.txt"
if not file.Exists(MARQUEUR, "DATA") then
    local avant = #bilan
    local ok, err = pcall(Parcourir, "", 3)
    if not ok then note("parcours de data/ interrompu : %s", tostring(err)) end
    note("fichiers data recopiés : %d", copies)
    if ok and #bilan == avant + 1 then
        file.Write(MARQUEUR, os.date("!%Y-%m-%d %H:%M:%S") .. " UTC : " .. copies .. " fichier(s) recopié(s)")
    end
end

-- ── 2. Tables SQLite (sv.db) rangées par map ──────────────────────────────────
-- { table, colonne de map, colonnes recopiées (hors identifiant), INSERT OR IGNORE }
local TABLES = {
    { "permaprops",       "map",  "content" },
    { "ark_lab_stations", "map",  "class, pos, ang, state" },
    { "ark_lab_access",   "map",  "door, level", true },
    { "ark_fake_doors",   "sMap", "iTypeA, iTypeB, ax, ay, az, ap, aya, ar, bx, by, bz, bp, bya, br, sTextA, sTextB" },
}
for _, t in ipairs(TABLES) do
    local nom, colMap, cols, ignorer = t[1], t[2], t[3], t[4]
    if sql.TableExists(nom) then
        local deja = tonumber(sql.QueryValue(string.format("SELECT COUNT(*) FROM %s WHERE %s = %s",
            nom, colMap, sql.SQLStr(NOUVELLE))) or 0) or 0
        if deja == 0 then
            local n = tonumber(sql.QueryValue(string.format("SELECT COUNT(*) FROM %s WHERE %s = %s",
                nom, colMap, sql.SQLStr(ANCIENNE))) or 0) or 0
            if n > 0 then
                local r = sql.Query(string.format(
                    "INSERT %sINTO %s (%s, %s) SELECT %s, %s FROM %s WHERE %s = %s ORDER BY rowid",
                    ignorer and "OR IGNORE " or "", nom, colMap, cols, sql.SQLStr(NOUVELLE), cols,
                    nom, colMap, sql.SQLStr(ANCIENNE)))
                if r == false then
                    note("%s : copie ÉCHOUÉE (%s)", nom, tostring(sql.LastError()))
                else
                    note("%s : %d ligne(s) recopiée(s)", nom, n)
                end
            end
        else
            note("%s : déjà %d ligne(s) pour %s, rien copié", nom, deja, NOUVELLE)
        end
    end
end

-- ── 3. Fichiers qui rangent plusieurs maps à l'intérieur ──────────────────────
-- Notes papier : { [map] = { notes } }.
do
    local f = "ark_paper_notes.json"
    local t = file.Exists(f, "DATA") and util.JSONToTable(file.Read(f, "DATA") or "") or nil
    if istable(t) and t[ANCIENNE] ~= nil and t[NOUVELLE] == nil then
        t[NOUVELLE] = table.Copy(t[ANCIENNE])
        file.Write(f, util.TableToJSON(t, true))
        note("notes papier recopiées : %d", istable(t[NOUVELLE]) and #t[NOUVELLE] or 0)
    end
end

-- Textes 3D : liste d'entrées portant chacune MapName.
do
    local f = "sammyservers_textscreens.txt"
    local t = file.Exists(f, "DATA") and util.JSONToTable(file.Read(f, "DATA") or "") or nil
    if istable(t) then
        local aNouvelle, aCopier = false, {}
        for _, e in pairs(t) do
            if istable(e) then
                if e.MapName == NOUVELLE then aNouvelle = true end
                if e.MapName == ANCIENNE then aCopier[#aCopier + 1] = e end
            end
        end
        if not aNouvelle and #aCopier > 0 then
            for _, e in ipairs(aCopier) do
                local c = table.Copy(e)
                c.MapName = NOUVELLE
                -- uniqueName sert d'identifiant : la copie a le sien
                if isstring(c.uniqueName) then c.uniqueName = c.uniqueName .. "_v2" end
                t[#t + 1] = c
            end
            file.Write(f, util.TableToJSON(t))
            note("textes 3D recopiés : %d", #aCopier)
        end
    end
end

for _, l in ipairs(bilan) do print("[ARK CARTE] " .. l) end
print("[ARK CARTE] passage " .. ANCIENNE .. " -> " .. NOUVELLE .. " : données rangées par map vérifiées")

