-- oink.industries
-- lua source: addons/ark_core/lua/autorun/!!!_sh_lag_earlywrap.lua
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

-- Interception PRECOCE de timer.Create / timer.Simple / net.Receive pour le
-- Monitoring V2 (04/08/2026, trouvaille de la conv dev).
--
-- POURQUOI CE FICHIER EST EN PHASE PARTAGEE ET TRIE EN TETE (!!!_sh) :
-- GMod charge lua/autorun/*.lua (phase partagee) AVANT lua/autorun/server/.
-- Or sh_ark_core.lua inclut tout le core en phase partagee : ses net.Receive
-- et timer.Create s'enregistrent donc AVANT que sv_lag_postmortem.lua (phase
-- server) n'ait remplace ces fonctions. Consequence mesuree : receiveStats
-- etait STRUCTURELLEMENT VIDE pour la quasi-totalite du projet, meme profiler
-- arme — et "aucune mesure" se lisait comme "aucun cout".
--
-- Ce fichier capture les originaux des le tout debut et enveloppe CHAQUE
-- callback enregistre dans une indirection qui consulte, A L'EXECUTION,
-- un "meter" pose plus tard par sv_lag_postmortem. Tant que le meter n'existe
-- pas (ou profiler desarme), le cout est un lookup table + test nil.
-- Ordre alphabetique : "!!!" passe avant "!_ark_bignet.lua" et "sh_ark_core.lua".

if not SERVER then return end

ARK_LagPostmortem = ARK_LagPostmortem or {}
local LP = ARK_LagPostmortem

if LP._EarlyWrapped then return end
LP._EarlyWrapped = true

LP._OrigTimerCreate = LP._OrigTimerCreate or timer.Create
LP._OrigTimerSimple = LP._OrigTimerSimple or timer.Simple
LP._OrigNetReceive  = LP._OrigNetReceive  or net.Receive

local origCreate  = LP._OrigTimerCreate
local origSimple  = LP._OrigTimerSimple
local origReceive = LP._OrigNetReceive

function timer.Create(name, delay, reps, fn, ...)
    if not isfunction(fn) then return origCreate(name, delay, reps, fn, ...) end
    local wrapped = function(...)
        local m = LP._MeterTimerCreate
        if m then return m(name, fn, ...) end
        return fn(...)
    end
    return origCreate(name, delay, reps, wrapped, ...)
end

function timer.Simple(delay, fn, ...)
    if not isfunction(fn) then return origSimple(delay, fn, ...) end
    local wrapped = function(...)
        local m = LP._MeterTimerSimple
        if m then return m(fn, ...) end
        return fn(...)
    end
    return origSimple(delay, wrapped, ...)
end

function net.Receive(messageName, fn, ...)
    if not isfunction(fn) then return origReceive(messageName, fn, ...) end
    local wrapped = function(len, ply, ...)
        -- Filet commun (!!!!_sv_net_antispam.lua) : le seul endroit par ou passe
        -- aussi un receveur inscrit sans antispam. Lu a l'execution, il n'existe
        -- pas encore quand les premiers receveurs s'inscrivent.
        local A = ARK_NET_ANTISPAM
        local F = A and A.Filet
        if F and not F(ply, messageName) then return end

        local m = LP._MeterNetReceive
        if m then return m(messageName, fn, len, ply, ...) end
        return fn(len, ply, ...)
    end
    return origReceive(messageName, wrapped, ...)
end

