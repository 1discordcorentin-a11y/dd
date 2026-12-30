-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/sh_config.lua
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

-- Réglages partagés du système de pêche.
ARK_PECHE = ARK_PECHE or {}
local P = ARK_PECHE

P.Raretes = {
  [1] = {nom = "Commun", court = "COMMUN", couleur = Color(184, 196, 206), poids = 52, difficulte = 0.22, fenetre = 0.95},
  [2] = {nom = "Peu commun", court = "PEU COMMUN", couleur = Color(127, 216, 166), poids = 26, difficulte = 0.38, fenetre = 0.85},
  -- 15/11/2026 (Slayn : « il faut qu'ils soient beaucoup plus rares », puis « plus dur, notamment les
  -- légendaires ») : rare 13 -> 3, épique 6 -> 0,8, légendaire 2,5 -> 0,15, mythique 0,5 -> 0,03 ; une prise rare ou
  -- mieux rapporte des ryos (sv_arkaia).
  -- puis encore (« plus compliqué d'avoir des poissons ») : rare 2, épique 0,5, légendaire 0,08, mythique 0,015
  [3] = {nom = "Rare", court = "RARE", couleur = Color(107, 182, 255), poids = 2, difficulte = 0.55, fenetre = 0.78},
  [4] = {nom = "Épique", court = "ÉPIQUE", couleur = Color(194, 155, 255), poids = 0.5, difficulte = 0.70, fenetre = 0.70},
  [5] = {nom = "Légendaire", court = "LÉGENDAIRE", couleur = Color(245, 196, 81), poids = 0.08, difficulte = 0.84, fenetre = 0.62},
  [6] = {nom = "Mythique", court = "MYTHIQUE", couleur = Color(255, 107, 91), poids = 0.015, difficulte = 0.95, fenetre = 0.58},
}

-- part des lancers où rien ne mord (sv_peche, P.Attendre) : 30 %, 60 % puis 75 % (Slayn, 15/11/2026 : « on doit
-- pouvoir plus louper », « plus compliqué d'avoir des poissons »)
P.ChanceRien = 0.75

-- stats sur 5 : lancer, controle (taille de la zone), moulinet (vitesse de prise), chance, solidite (pertes)
P.Cannes = {
  {id = "bambou", nom = "Canne de bambou", rarete = 1, lancer = 2, controle = 2, moulinet = 2, chance = 1, solidite = 2, flotteur = 0},
  {id = "passeur", nom = "Passeur laqué", rarete = 2, lancer = 3, controle = 3, moulinet = 3, chance = 2, solidite = 3, flotteur = 1},
  {id = "shinobi", nom = "Acier shinobi", rarete = 3, lancer = 4, controle = 3, moulinet = 4, chance = 3, solidite = 4, flotteur = 2},
  {id = "vermillon", nom = "Vermillon", rarete = 4, lancer = 4, controle = 4, moulinet = 4, chance = 4, solidite = 4, flotteur = 3},
  {id = "brume", nom = "Canne de la Brume", rarete = 5, lancer = 5, controle = 5, moulinet = 5, chance = 5, solidite = 5, flotteur = 4, mythique = true},
  {id = "tenkara", nom = "Tenkara du ruisseau", rarete = 2, lancer = 2, controle = 5, moulinet = 2, chance = 2, solidite = 2, flotteur = 0, bonus = "lac"},
  {id = "moderne", nom = "Moderne", rarete = 2, lancer = 3, controle = 3, moulinet = 4, chance = 2, solidite = 3, flotteur = 11},
  {id = "gros", nom = "Gros calibre", rarete = 3, lancer = 4, controle = 2, moulinet = 3, chance = 3, solidite = 5, flotteur = 12, bonus = "mer"},
  {id = "katon", nom = "Souffle du Phénix", vip = true, rarete = 4, nature = "Katon", lancer = 4, controle = 4, moulinet = 4, chance = 4, solidite = 4, flotteur = 5, fil = Color(255, 150, 60)},
  {id = "suiton", nom = "Lame des Brumes", vip = true, rarete = 4, nature = "Suiton", lancer = 4, controle = 4, moulinet = 4, chance = 4, solidite = 4, flotteur = 6, fil = Color(110, 220, 255)},
  {id = "futon", nom = "Plume du Vent", vip = true, rarete = 4, nature = "Fûton", lancer = 4, controle = 4, moulinet = 4, chance = 4, solidite = 4, flotteur = 7, fil = Color(130, 240, 180)},
  {id = "raiton", nom = "Croc de Foudre", vip = true, rarete = 4, nature = "Raiton", lancer = 4, controle = 4, moulinet = 4, chance = 4, solidite = 4, flotteur = 8, fil = Color(255, 230, 90)},
  {id = "doton", nom = "Cœur de Roche", vip = true, rarete = 4, nature = "Doton", lancer = 4, controle = 4, moulinet = 4, chance = 4, solidite = 4, flotteur = 9, fil = Color(255, 180, 70)},
  {id = "sakura", nom = "Sakura Éternel", vip = true, rarete = 4, nature = "Sakura", lancer = 4, controle = 4, moulinet = 4, chance = 4, solidite = 4, flotteur = 10, fil = Color(255, 160, 200)},
}
P.CanneParId = {}
for _, c in ipairs(P.Cannes) do
  c.modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_canne_" .. c.id .. ".mdl"
  c.icone = "ark_peche/icones/canne_" .. c.id .. ".png"
  c.classe = "ark_canne_" .. c.id
  P.CanneParId[c.id] = c
end

P.Flotteur = "models/slayn/arkaia/arkaia_peche/arkaia_peche_flotteur.mdl"
P.DistanceMin = 140
function P.DistanceMax(canne) return 330 + canne.lancer * 150 end   -- bambou 630, brume 1080

-- Une eau profonde (> 380 u sous la surface) compte comme « mer » quand la map n'a pas de zones définies.
P.ProfondeurMer = 380
P.Zones = {
  -- [map] = { {type = "mer", min = Vector(...), max = Vector(...)}, ... }
  -- map de test : la moitié est du lac compte comme la mer
  gm_construct = { {type = "mer", min = Vector(-2000, 1800, -1200), max = Vector(1200, 6600, 200)} },
}

function P.Moment()
  local h = tonumber(os.date("%H")) or 12
  if P.MomentForce then return P.MomentForce end
  local r = hook.Run("ArkPeche_Moment")
  if r then return r end
  if h >= 5 and h < 7 or h >= 19 and h < 21 then return "aube" end
  if h >= 7 and h < 19 then return "jour" end
  return "nuit"
end

-- Combat : réglages dérivés de la canne et du poisson
function P.ParamsCombat(canne, rarete, taille01)
  local R = P.Raretes[rarete]
  local diff = math.Clamp(R.difficulte + taille01 * 0.08, 0, 1)
  if P.Film and P.Film.facile then diff = diff * 0.45 end -- tournage / tests uniquement
  return {
    diff = diff,
    zone = math.Clamp(0.15 + canne.controle * 0.028 - diff * 0.05, 0.11, 0.32),
    gain = 0.26 + canne.moulinet * 0.045,
    perte = math.max(0.12, 0.2 + diff * 0.2 - canne.solidite * 0.025),
    vitesse = 0.22 + diff * 0.95,
    depart = 0.3,
  }
end

-- COMBAT AU CLIC (Slayn, 15/11/2026 : « il faut trop cliquer ») : un clic monte la jauge de P.GainClic(prm), le
-- poisson la fait redescendre de P.Reprise(prm) par seconde ; 6 à 10 clics par poisson selon la canne et la rareté.
-- P.CLICS_MAX clics comptés par seconde au plus : le serveur en tire la durée minimale d'une prise
-- (P.DureeMiniCombat, sans la reprise du poisson, × 0,8) ; même un auto-clic ne va pas plus vite.
P.CLICS_MAX = 6
function P.GainClic(prm) return prm.gain * 0.38 * (1 - 0.4 * prm.diff) end
function P.Reprise(prm) return 0.03 + prm.diff * 0.10 end
function P.DureeMiniCombat(prm) return (1 - prm.depart) / (P.CLICS_MAX * P.GainClic(prm)) * 0.8 end

function P.Poids(e, cm)
  return math.Round(e.coef * cm ^ 3 / 100000, 2)
end

function P.FormatPoids(kg)
  if kg < 1 then return string.format("%d g", math.Round(kg * 1000)) end
  return (string.format("%.1f", kg):gsub("%.", ",")) .. " kg"
end

P.ETAT = {repos = 0, vol = 1, attente = 2, touche = 3, combat = 4, rate = 5, echappe = 6, prise = 7}

-- ---------------------------------------------------------------------------- eau
local MASQUE_EAU = bit.bor(MASK_SOLID_BRUSHONLY, CONTENTS_WATER, CONTENTS_SLIME)

function P.TrouverEau(depart, cible)
  -- ligne de vue jusqu'au-dessus du point visé
  local haut = Vector(cible.x, cible.y, math.max(depart.z, cible.z) + 40)
  local vue = util.TraceLine({start = depart, endpos = haut, mask = MASK_SOLID_BRUSHONLY})
  if vue.Hit then return nil, vue.HitPos end
  local tr = util.TraceLine({start = haut, endpos = haut - Vector(0, 0, 2000), mask = MASQUE_EAU})
  if not tr.Hit then return nil, haut end
  if bit.band(util.PointContents(tr.HitPos - Vector(0, 0, 2)), CONTENTS_WATER) == 0 then
    -- tombé sur la glace : dans un trou de pêche, c'est l'eau du trou (sh_glace.lua, 22/12/2026)
    local trou = P.TrouPres and P.TrouPres(tr.HitPos)
    if trou then return P.PointDansTrou(trou, tr.HitPos), nil, P.TROU_PROFONDEUR end
    return nil, tr.HitPos
  end
  local fond = util.TraceLine({start = tr.HitPos - Vector(0, 0, 2), endpos = tr.HitPos - Vector(0, 0, 4000), mask = MASK_SOLID_BRUSHONLY})
  return tr.HitPos, nil, tr.HitPos.z - fond.HitPos.z
end

function P.TypeEau(pos, profondeur)
  local zones = P.Zones[game.GetMap()]
  if zones then
    for _, z in ipairs(zones) do
      if pos:WithinAABox(z.min, z.max) then return z.type end
    end
  end
  return (profondeur or 0) > P.ProfondeurMer and "mer" or "lac"
end


