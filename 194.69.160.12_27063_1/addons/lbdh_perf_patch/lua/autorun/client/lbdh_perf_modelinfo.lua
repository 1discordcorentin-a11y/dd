-- oink.industries
-- lua source: addons/lbdh_perf_patch/lua/autorun/client/lbdh_perf_modelinfo.lua
--[[ ============================================================================
    LBDH perf — cache « modelinfo » de GMod sans écriture disque en jeu [CLIENT]

    POURQUOI : GMod (lua/includes/util/model_database.lua, chargé seulement
    côté client) définit la globale OnModelLoaded, que le moteur appelle au
    premier chargement de chaque modèle de la session : tenue d'un joueur qui
    entre dans le champ, arme rangée, accessoire ARC9, prop, char... Elle lance
    alors deux sql.Query hors transaction dans cl.db (DELETE puis INSERT) : deux
    écritures synchrones sur le disque du joueur, dans l'image même où le modèle
    se charge. Et elle le refait à chaque session, même quand la ligne en base
    est déjà identique.
    Mesure lbdh_freeze sur 10 jours : ~2 000 gels clients contiennent ces
    requêtes ; médiane 23 ms, p90 91 ms, jusqu'à 2,8 s pour une seule ; ~170 s
    de gel au total.

    CORRECTIF : même table, mêmes requêtes, mêmes valeurs, mais :
    - au chargement du modèle, rien ne touche le disque : les valeurs sont
      notées en mémoire (même nom normalisé, même garde « déjà vu cette
      session » que l'original) ;
    - plus tard, quand l'à-coup ne gêne personne (joueur mort, menu Échap
      ouvert, ou en quittant le serveur), un lot est trié dans UNE transaction :
      les lignes déjà identiques en base sont sautées (presque tous les modèles
      d'un joueur qui revient), les autres réécrites par le même DELETE + INSERT
      que l'original. Les SELECT de tri passent eux aussi dans la transaction :
      hors transaction, chacun reprend son verrou et vérifie le journal sur le
      disque (~35 ms pour 400 contre ~4 ms, mesuré sous Windows).
    NumModelSkins (seul lecteur : concession Realistic Car Dealer) lit d'abord
    ce qui attend d'être écrit : sa réponse ne change pas.

    Un plantage du jeu perd au plus la file en attente : ce n'est qu'un cache,
    réécrit à la session suivante. Les modèles chargés avant ce fichier (écran
    de chargement) passent encore par l'original.
============================================================================ ]]

if SERVER then return end

local PERIODE = 5     -- s entre deux regards sur la file
local CALME   = 3     -- s sans nouveau modèle avant d'écrire
local LOT_MAX = 400   -- modèles examinés au plus par passage (tout, en quittant)

-- État global : un rechargement à chaud reprend la file en cours (le timer
-- remplacé ne la viderait plus jamais) et ne chaîne pas NumModelSkins sur sa
-- propre surcharge.
local M = LBDH_ModelInfo or {}
LBDH_ModelInfo = M

M.vus     = M.vus or {}      -- [nom] = true : déjà noté cette session
M.attente = M.attente or {}  -- [nom] = { poses, séquences, attaches, contrôleurs, skins, taille }
M.ordre   = M.ordre or {}    -- noms en attente, dans l'ordre d'arrivée
M.dernier = M.dernier or 0   -- SysTime() du dernier modèle noté
M.NumModelSkinsBase = M.NumModelSkinsBase or NumModelSkins

-- Même signature et même nom de modèle que l'original (appelée par le moteur).
function OnModelLoaded(ModelName, NumPoseParams, NumSeq, NumAttachments, NumBoneControllers, NumSkins, Size)
    if not isstring(ModelName) then return end

    local nom = "models/" .. string.lower((string.gsub(ModelName, "\\", "/")))
    if M.vus[nom] then return end
    M.vus[nom] = true

    M.attente[nom] = {
        tonumber(NumPoseParams) or 0, tonumber(NumSeq) or 0, tonumber(NumAttachments) or 0,
        tonumber(NumBoneControllers) or 0, tonumber(NumSkins) or 0, tonumber(Size) or 0,
    }
    M.ordre[#M.ordre + 1] = nom
    M.dernier = SysTime()
end

-- Même contrat que l'original (0 si inconnu), en regardant d'abord la file.
function NumModelSkins(ModelName)
    if isstring(ModelName) then
        local v = M.attente[string.lower(ModelName)]
        if v then return v[5] end
    end

    local base = M.NumModelSkinsBase
    if base then return base(ModelName) end
    return 0
end

local COLONNES = "poseparams, numsequences, numattachments, numbonecontrollers, numskins, size"

local function identique(row, v)
    return istable(row)
        and tonumber(row.poseparams) == v[1]
        and tonumber(row.numsequences) == v[2]
        and tonumber(row.numattachments) == v[3]
        and tonumber(row.numbonecontrollers) == v[4]
        and tonumber(row.numskins) == v[5]
        and tonumber(row.size) == v[6]
end

local function vider(tout)
    local ordre = M.ordre
    local n = #ordre
    if n == 0 then return end

    -- Comme l'original : sans table, rien à écrire.
    if not sql.TableExists("modelinfo") then
        M.attente, M.ordre = {}, {}
        return
    end

    local dernier = tout and n or math.min(n, LOT_MAX)

    -- Reste de la file : recopié une fois, pas de table.remove en boucle.
    local reste = {}
    for i = dernier + 1, n do reste[#reste + 1] = ordre[i] end
    M.ordre = reste

    local attente = M.attente

    -- Une seule transaction pour les lectures ET les écritures : un seul
    -- verrou, un seul journal et une seule synchro disque s'il y a quelque
    -- chose à écrire (aucune sinon). Si une transaction est déjà ouverte par
    -- un autre addon, BEGIN échoue : on travaille dans la sienne sans la
    -- fermer à sa place.
    local ouverte = sql.Query("BEGIN;") ~= false
    local ok, err = pcall(function()
        for i = 1, dernier do
            local nom = ordre[i]
            local v = attente[nom]

            if v then
                local safe = SQLStr(nom)
                local row = sql.QueryRow("SELECT " .. COLONNES .. " FROM modelinfo WHERE name = " .. safe)

                if not identique(row, v) then
                    sql.Query("DELETE FROM modelinfo WHERE name = " .. safe)
                    sql.Query(string.format("INSERT INTO modelinfo ( name, " .. COLONNES .. " ) VALUES ( %s, %i, %i, %i, %i, %i, %i )",
                        safe, v[1], v[2], v[3], v[4], v[5], v[6]))
                end

                attente[nom] = nil
            end
        end
    end)

    -- Jamais de transaction laissée ouverte, même sur erreur.
    if ouverte then sql.Query("COMMIT;") end
    if not ok then error(err, 0) end
end

-- Le moment où un à-coup disque ne se voit pas.
local function momentCalme()
    local lp = LocalPlayer()
    if not IsValid(lp) then return false end
    return not lp:Alive() or gui.IsGameUIVisible()
end

timer.Create("lbdh_perf_modelinfo", PERIODE, 0, function()
    if not M.ordre[1] then return end
    if SysTime() - M.dernier < CALME then return end
    if not momentCalme() then return end

    local ok, err = pcall(vider, false)
    if not ok then ErrorNoHalt("[lbdh_perf_modelinfo] " .. tostring(err) .. "\n") end
end)

-- Et au plus tard en quittant le serveur (ou au changement de carte).
hook.Add("ShutDown", "lbdh_perf_modelinfo", function()
    pcall(vider, true)
end)

