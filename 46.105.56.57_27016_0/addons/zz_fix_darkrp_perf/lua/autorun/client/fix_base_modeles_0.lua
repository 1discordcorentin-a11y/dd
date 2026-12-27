-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/client/fix_base_modeles.lua
-- =====================================================================
--  Sunset EasyRP — Modeles vus pour la premiere fois : plus d'ecriture sur le disque en jeu
--
--  SUNSET PERF 21/12/2026 : rapport client du 21/12 a 21 h 37 (114 joueurs), section SQL : 16 modeles
--  charges en jeu = 16 DELETE (15 ms en moyenne, 116 ms au pire) + 16 INSERT (8 ms), 384 ms en tout.
--  Cause : a la premiere apparition de chaque modele, le moteur appelle OnModelLoaded
--  (lua/includes/util/model_database.lua), qui note ses infos dans la table modelinfo de cl.db.
--  Chaque requete est une transaction a part : SQLite attend le disque deux fois par modele, au milieu
--  d'une image. Ca correspond aux « ~13 ms par modele, quel que soit le modele » mesures le 17/12
--  (voir sunset_prechauffe_modeles.lua) et aux 3 a 5 s de travail de la prechauffe (~170 modeles).
--
--  Ici : les infos restent en memoire pendant la partie et sont ecrites en une seule fois, dans une
--  seule transaction, quand le joueur quitte le serveur. La seule lecture de cette table, NumModelSkins
--  (menu du concessionnaire), regarde d'abord la memoire : meme reponse qu'avant. Si le jeu plante, on
--  perd seulement ce cache, que le jeu refait tout seul.
--
--  Coupure, sur le PC du joueur : sunset_base_modeles 0 (effet immediat). Etat : sunset_base_modeles_etat
--  Nouveau fichier client : arrive chez les joueurs au prochain redemarrage.
-- =====================================================================

local cvActif = CreateClientConVar("sunset_base_modeles", "1", true, false,
    "1 = infos des modeles ecrites sur le disque en quittant le serveur, 0 = a chaque modele (GMod d'origine)")

SunsetBaseModeles = SunsetBaseModeles or { attente = {}, n = 0, ecrits = 0 }
local B = SunsetBaseModeles

-- fonctions d'origine, gardees une seule fois (lua refresh)
B.OnModelLoaded = B.OnModelLoaded or OnModelLoaded
B.NumModelSkins = B.NumModelSkins or NumModelSkins
if not (B.OnModelLoaded and B.NumModelSkins) then return end

local function propre(s)
    return string.lower((string.gsub(s, "\\", "/")))
end

function OnModelLoaded(sModele, nPoses, nSeq, nAttaches, nBones, nSkins, nTaille)
    if not cvActif:GetBool() then
        return B.OnModelLoaded(sModele, nPoses, nSeq, nAttaches, nBones, nSkins, nTaille)
    end
    local s = "models/" .. propre(sModele)
    if B.attente[s] then return end
    B.attente[s] = { nPoses or 0, nSeq or 0, nAttaches or 0, nBones or 0, nSkins or 0, nTaille or 0 }
    B.n = B.n + 1
end

function NumModelSkins(sModele)
    local t = B.attente[string.lower(sModele)]
    if t then return t[5] end
    return B.NumModelSkins(sModele)
end

local function ecrire()
    if not next(B.attente) or not sql.TableExists("modelinfo") then return end
    sql.Begin()
    for s, t in pairs(B.attente) do
        sql.Query(string.format("REPLACE INTO modelinfo ( name, poseparams, numsequences, numattachments, "
            .. "numbonecontrollers, numskins, size ) VALUES ( %s, %i, %i, %i, %i, %i, %i )",
            sql.SQLStr(s), t[1], t[2], t[3], t[4], t[5], t[6]))
        B.ecrits = B.ecrits + 1
    end
    sql.Commit()
    B.attente, B.n = {}, 0
end
hook.Add("ShutDown", "SunsetBaseModeles", ecrire)

concommand.Add("sunset_base_modeles_etat", function()
    print(("[Sunset] Infos des modeles : %s, %d modeles notes en memoire = %d ecritures disque evitees en jeu%s")
        :format(cvActif:GetBool() and "ACTIF" or "COUPE", B.n, B.n * 2,
            B.n == 0 and " (0 apres plusieurs minutes de jeu = le moteur ne passe pas par ce fichier)" or ""))
end)

