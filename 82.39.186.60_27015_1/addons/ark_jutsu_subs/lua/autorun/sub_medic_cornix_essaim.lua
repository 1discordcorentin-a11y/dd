-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_medic_cornix_essaim.lua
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

--[[ CORNIX, L'ESSAIM GUERISSEUR (sub_medic_cornix_essaim, technique personnalisee, 18/12/2026)
  1. SIGNES : Oiseau, Serpent, Tigre (ARK_MUDRAS_NV2.Faire ; le prefixe sub_medic_ n'en recoit pas d'office).
  2. MONTEE (`t_montee` s) : l'essaim jaillit dans le dos du lanceur et monte en couronne (rendu client).
  3. TENUE (`duration` s) : toutes les `scan` s, le serveur relit les porteurs :
     - le lanceur porte toujours son corbeau ;
     - les places libres (`cx_porteurs`) vont aux allies (meme faction, vivants, debout) les plus blesses a moins de
       `cx_rayon` du lanceur, en part de PV max ; un joueur ne porte qu'un corbeau Cornix a la fois ;
     - un porteur gueri (PV pleins), parti a plus de `cx_laisse`, mort, a terre ou devenu ennemi perd son corbeau ;
     - un coup recu d'au moins `cx_seuil_envol` x ses PV max (entre deux lectures) fait s'envoler son corbeau
       `cx_envol_duree` s, sans soin pendant ce temps.
     Toutes les `cx_tic` s, chaque corbeau pose rend `cx_soin` x `cx_tic` PV a son porteur par ARK_AddHP (plafond des PV
     max, bonus de soin du lanceur). `cx_purge` = 1 : en se posant, le corbeau defait les ralentissements.
  4. FIN : duree ecoulee, lanceur etourdi, a terre ou mort : l'essaim se disperse en plumes.
Jamais d'ennemi soigne. Nombres : SUB_JUTSU_TREE (panel, cles cx_*). Rendu : subjutsu/cl_medic_cornix_essaim.lua.
]]
ARK_CORNIX = ARK_CORNIX or {}
local C = ARK_CORNIX
local JID = "sub_medic_cornix_essaim"
C.JID = JID
C.NET = "ArkCornix"
C.DEBUT, C.POSE, C.ENVOL, C.SOIN, C.FIN, C.DEPART = 1, 2, 3, 4, 5, 6
C.BITS = 3
C.MAX_SOIN = 15                -- porteurs ecrits dans un message de soin (lanceur + 5 au niveau 5 : marge)

local function Num(v, d)
    v = tonumber(v)
    if v == nil then return d end
    return v
end
C.Num = Num

--- Config du niveau (panel d'equilibrage applique) + les valeurs internes (choregraphie, rendu, sons).
function C.Config(level)
    level = math.max(1, math.floor(Num(level, 1)))
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID]
    if not entry or not entry.levels then return end
    local base = entry.levels[level] or entry.levels[#entry.levels]
    if not base then return end
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(JID, level) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[JID]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, JID, level)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

if CLIENT then
    include("subjutsu/cl_medic_cornix_essaim.lua")
    return
end
AddCSLuaFile()
AddCSLuaFile("subjutsu/cl_medic_cornix_essaim.lua")
-- la logique de jeu reste au serveur : jamais envoyee aux joueurs (ark_sv_blocs, comme les fichiers sortis le 08/12)
include("ark_sv_blocs/autorun/sub_medic_cornix_essaim.lua")(C, JID, Num)

