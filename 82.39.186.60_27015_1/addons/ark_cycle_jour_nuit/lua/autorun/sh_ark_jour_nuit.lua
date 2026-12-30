-- oink.industries
-- lua source: addons/ark_cycle_jour_nuit/lua/autorun/sh_ark_jour_nuit.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

--
--  ARK_JOUR_NUIT — L'HORLOGE DU MONDE
--
--  UN CYCLE DE 1 H 30, EN BOUCLE : 60 MIN DE JOUR, 30 MIN DE NUIT. Le cycle de la
--  carte (ark_cycle_map, généré depuis la VMF) lit l'heure ici : côté serveur il
--  éteint le soleil nommé et allume les lumières de nuit ; côté client il pose le
--  ciel, les fenêtres, les halos. La limite jour / nuit est le milieu des
--  transitions (crépuscule 18 h 12 -> 21 h, aube 5 h -> 7 h 12) :
--    0 - 50 min    plein jour      7 h 12 -> 18 h 12
--    50 - 60 min   crépuscule      18 h 12 -> 21 h
--    60 - 80 min   pleine nuit     21 h -> 5 h
--    80 - 90 min   aube            5 h -> 7 h 12
--  => jour (nuit < 50 %) 60 min, nuit 30 min, fondus de 10 min.
--
--  RIEN N'EST ENVOYÉ PAR SECONDE. Deux valeurs réseau seulement : l'origine du
--  cycle (GetGlobalFloat) et le mode (GetGlobalInt : 0 auto, 1 jour bloqué,
--  2 nuit bloquée). Chaque client en déduit l'heure avec CurTime, déjà
--  synchronisé par le moteur.
--
--  LE STAFF PILOTE PAR LES COMMANDES SAM (menu F11, catégorie « Ambiance ») :
--  jour_nuit_jour, jour_nuit_nuit, jour_nuit_auto, jour_nuit_passer_jour,
--  jour_nuit_passer_nuit.

ARK_JOUR_NUIT = ARK_JOUR_NUIT or {}
local J = ARK_JOUR_NUIT

J.CYCLE = 5400
-- jalons : (seconde du cycle, heure)
J.JALONS = { { 0, 7.2 }, { 3000, 18.2 }, { 3600, 21.0 }, { 4800, 29.0 }, { 5400, 31.2 } }
J.DEBUT_NUIT = 3600      -- début de la pleine nuit (« faire tomber la nuit » : effet immédiat)
J.DEBUT_JOUR = 0         -- début du plein jour (« faire lever le jour » : effet immédiat)

local function HeureDuCycle(t)
    local JL = J.JALONS
    for i = 1, #JL - 1 do
        local a, b = JL[i], JL[i + 1]
        if t <= b[1] then
            return (a[2] + (b[2] - a[2]) * (t - a[1]) / (b[1] - a[1])) % 24
        end
    end
    return JL[1][2]
end

--- Seconde courante dans le cycle (0 .. 5400).
function J.Seconde()
    return (CurTime() - GetGlobalFloat("ark_jn_t0", 0)) % J.CYCLE
end

--- Heure du monde, 0 .. 24 (lue par ark_cycle_map, serveur et client).
function J.Heure()
    local mode = GetGlobalInt("ark_jn_mode", 0)
    if mode == 1 then return 12 end
    if mode == 2 then return 0 end
    return HeureDuCycle(J.Seconde())
end

function J.EstNuit()
    local h = J.Heure()
    return h >= 19.6 or h < 6.1
end

if not SERVER then return end

--- Mode : 0 automatique, 1 jour bloqué, 2 nuit bloquée.
function J.Mode(mode)
    SetGlobalInt("ark_jn_mode", math.Clamp(math.floor(tonumber(mode) or 0), 0, 2))
end

--- Reprend le cycle automatique à la seconde voulue (0 = début du plein jour).
function J.Caler(seconde)
    SetGlobalFloat("ark_jn_t0", CurTime() - (tonumber(seconde) or 0))
    J.Mode(0)
end

hook.Add("InitPostEntity", "ark_jour_nuit", function()
    if GetGlobalFloat("ark_jn_t0", 0) == 0 then SetGlobalFloat("ark_jn_t0", CurTime()) end
    -- garde de contenu : le cycle client ne s'active que sur une compilation de la carte qui a son soleil nommé
    SetGlobalBool("ark_cycle_ok", #ents.FindByName("soleil") > 0)
end)
hook.Add("PostCleanupMap", "ark_jour_nuit", function()
    SetGlobalBool("ark_cycle_ok", #ents.FindByName("soleil") > 0)
end)

