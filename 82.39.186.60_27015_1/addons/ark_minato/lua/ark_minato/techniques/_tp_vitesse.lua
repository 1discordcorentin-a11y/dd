-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/_tp_vitesse.lua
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

local E = ARK_MINATO
local SYS, PCF = "arkaia_minato_tp_vitesse", "particles/arkaia_minato_tp_vitesse.pcf"
local DISPO = file.Exists(PCF, "GAME")
if DISPO then
    game.AddParticles(PCF)
    ARK_AA.PrecacheSysteme(SYS)
end
if SERVER then return end

local departs = {}
local MAX_ACTIFS = 12
local actifs = {}
local derniere
local HAUT = Vector(0, 0, 12)
local RECUL, LONG_MIN = 24, 170
local journal = {}
E._TPVJournal = journal

function E.TPVitesse(systeme, pos)
    if not DISPO or not pos then return end
    local t = CurTime()
    if systeme == "arkaia_minato_senko_depart" then
        departs[#departs + 1] = { pos = Vector(pos), t = t }
        if #departs > 8 then table.remove(departs, 1) end
        return
    end
    if systeme ~= "arkaia_minato_senko_arrivee" then return end

    local meilleur, k
    for i = #departs, 1, -1 do
        local d = departs[i]
        local dist = d.pos:Distance(pos)
        if t - d.t <= 0.3 and dist >= 30 and dist <= 2000 then meilleur, k = d, i break end
    end

    if not meilleur and derniere and t - derniere.t <= 0.6 then
        local dist = derniere.pos:Distance(pos)
        if dist >= 30 and dist <= 600 then meilleur = derniere end
    end
    derniere = { pos = Vector(pos), t = t }
    if not meilleur then return end
    if k then table.remove(departs, k) end
    for i = #actifs, 1, -1 do if not actifs[i]:IsValid() then table.remove(actifs, i) end end
    if #actifs >= MAX_ACTIFS then return end

    local a, b = meilleur.pos + HAUT, pos + HAUT
    local dir = b - a
    local long = dir:Length()
    dir:Mul(1 / long)
    local recul = math.max(RECUL, LONG_MIN - long)
    a = a - dir * recul
    local av = E._TPVAvant
    if av then a, b, recul = meilleur.pos, pos, 0 end
    local ok, fx = pcall(CreateParticleSystemNoEntity, av and av.sys or SYS, a)
    if not ok or not IsValid(fx) then return end
    fx:SetControlPoint(0, a)
    fx:SetControlPoint(1, b)
    actifs[#actifs + 1] = fx
    journal[#journal + 1] = string.format("%.3f TRAINEE %d u (TP %d u)", t, math.floor(long + recul + 0.5), math.floor(long + 0.5))
    if #journal > 24 then table.remove(journal, 1) end
end

