-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/sh_cuisine_reglages.lua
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

-- CUISINE : CE QUE DONNE UN REPAS, RÉGLÉ AU PANEL D'ÉQUILIBRAGE (Toshi, 21/11/2026).
--
-- Onglet « Cuisine » du panel. Deux familles de réglages :
--   · les effets COMMUNS à tous les plats (durée du repas, faim par étoile, PV par étoile, plat toxique) ;
--     leurs valeurs par défaut sont celles d'avant le panel : rien ne change tant qu'on n'y touche pas ;
--   · les réglages PAR RECETTE, une clé par stat et par recette, tous à 0 par défaut (= comme avant) :
--     faim en plus, PV en plus, puis le boost temporaire (vitesse, dégâts physiques, dégâts de jutsu,
--     résistance, anti-brûlure) et sa durée.
--
-- Fichier partagé : le serveur applique (sv_arkaia.lua, sv_cuisine_boost.lua), le client affiche les
-- mêmes chiffres dans le garde-manger (cl_cuisine.lua). Le client ne choisit jamais rien : il lit.

local P = ARK_PECHE

local CAT = "cuisine"

-- cle -> {défaut, min, max, pas, libellé}. Rempli une fois, ci-dessous ; sert aussi de valeur de
-- repli si le panel n'est pas là (banc, chargement partiel).
local DEF = {}
local ORDRE = {}
local function Def(cle, defaut, mini, maxi, pas, libelle)
  DEF[cle] = {defaut, mini, maxi, pas, libelle}
  ORDRE[#ORDRE + 1] = cle
end

-- ---------------------------------------------------------------------------- effets communs
-- valeurs d'avant le panel : REPAS_DUREE 7, FAIM_PAR_ETOILE {40, 60, 80, 100}, PV_PAR_ETOILE 0.05,
-- toxique : un tiers des PV max retiré, plancher 10 % + 1, 20 de faim
Def("cuisine_repas_duree", 7, 1, 60, 0.5, "Repas : durée pour manger un plat (s)")
Def("cuisine_faim_0", 40, 0, 200, 5, "Faim rendue : plat à 0 étoile")
Def("cuisine_faim_1", 60, 0, 200, 5, "Faim rendue : plat à 1 étoile")
Def("cuisine_faim_2", 80, 0, 200, 5, "Faim rendue : plat à 2 étoiles")
Def("cuisine_faim_3", 100, 0, 200, 5, "Faim rendue : plat à 3 étoiles")
Def("cuisine_pv_par_etoile", 5, 0, 50, 0.5, "PV rendus par étoile (% des PV max)")
Def("cuisine_toxique_pv", 100 / 3, 0, 90, 0.5, "Plat toxique : PV retirés (% des PV max)")
Def("cuisine_toxique_plancher", 10, 0, 90, 1, "Plat toxique : plancher de PV (% des PV max, +1 PV)")
Def("cuisine_toxique_faim", 20, 0, 200, 5, "Plat toxique : faim rendue")
Def("cuisine_boost_etoiles", 0, 0, 1, 1, "Boost × étoiles (1 = boost × étoiles / 3, 0 = boost plein dès 1 étoile)")

-- ---------------------------------------------------------------------------- par recette
-- Une clé par stat et par recette, jamais une clé qui en pilote deux.
P.CHAMPS_RECETTE = {
  {"faim_bonus", 0, 0, 200, 5, "faim en plus"},
  {"pv_bonus", 0, 0, 100, 1, "PV en plus (% des PV max)"},
  {"vitesse", 0, 0, 100, 1, "boost : vitesse de déplacement (%)"},
  {"degats_physiques", 0, 0, 100, 1, "boost : dégâts physiques (%)"},
  {"degats_jutsu", 0, 0, 100, 1, "boost : dégâts de jutsu (%)"},
  {"resistance", 0, 0, 90, 1, "boost : résistance physique et jutsu (%)"},
  {"anti_brulure_annule", 0, 0, 1, 1, "anti-brûlure : le repas éteint la brûlure en cours (1 = oui)"},
  {"anti_brulure_immunite", 0, 0, 1, 1, "anti-brûlure : pas de nouvelle brûlure pendant le boost (1 = oui)"},
  {"boost_duree", 0, 0, 3600, 5, "boost : durée (s, 0 = pas de boost)"},
}
for _, r in ipairs(P.Recettes) do
  for _, c in ipairs(P.CHAMPS_RECETTE) do
    Def("cuisine_" .. r.id .. "_" .. c[1], c[2], c[3], c[4], c[5], r.nom .. " : " .. c[6])
  end
end

P.REGLAGES_CUISINE = DEF

-- ---------------------------------------------------------------------------- l'onglet du panel
local function Declarer()
  if not ARK_EQ or not ARK_EQ.Definitions or not ARK_EQ.Categories then return end
  local trouve = false
  for _, c in ipairs(ARK_EQ.Categories) do
    if c.id == CAT then trouve = true break end
  end
  if not trouve then
    table.insert(ARK_EQ.Categories, {id = CAT, name = "Cuisine", icon = "icon16/cake.png", color = Color(245, 196, 81)})
  end
  -- idempotent : clé par clé, une clé déjà là n'est jamais réécrite
  for _, cle in ipairs(ORDRE) do
    if not ARK_EQ.Definitions[cle] then
      local d = DEF[cle]
      ARK_EQ.Definitions[cle] = {d[1], CAT, d[5], d[2], d[3], d[4]}
    end
  end
end
P.DeclarerReglagesCuisine = Declarer

Declarer()
hook.Add("Initialize", "ArkCuisine_Reglages", Declarer)
hook.Add("InitPostEntity", "ArkCuisine_Reglages", Declarer)

-- ---------------------------------------------------------------------------- lecture
--- Valeur effective d'un réglage : celle du panel si elle existe, sinon le défaut ; toujours bornée
--- (un fichier de surcharges rechargé à la main n'est pas borné par le panel).
function P.Reglage(cle)
  local d = DEF[cle]
  if not d then return 0 end
  local v = ARK_E and tonumber(ARK_E(cle))
  if v == nil then v = d[1] end
  if v < d[2] then return d[2] end
  if v > d[3] then return d[3] end
  return v
end

--- Ce que donne un plat. `etoiles` 0..3, `toxique` (fugu mal coupé, plat pourri).
--- Rend une table neuve (appelée au repas, ou quand le garde-manger reconstruit son texte) :
---   faim, pvEtoile (fraction des PV max par étoile), pvBonus (fraction), etoiles,
---   toxique = {pv, plancher (fractions)} si toxique,
---   boost = {vitesse, physique, jutsu, resistance (fractions), duree, annule, immunite, actif} ou nil.
function P.EffetsRepas(rid, etoiles, toxique)
  local R = {}
  if toxique then
    R.etoiles = 0
    R.faim = P.Reglage("cuisine_toxique_faim")
    R.toxique = {pv = P.Reglage("cuisine_toxique_pv") / 100, plancher = P.Reglage("cuisine_toxique_plancher") / 100}
    return R
  end
  local e = math.floor(math.Clamp(tonumber(etoiles) or 0, 0, 3))
  R.etoiles = e
  local recette = P.RecetteParId and P.RecetteParId[rid]
  local pre = recette and ("cuisine_" .. rid .. "_") or nil
  R.faim = P.Reglage("cuisine_faim_" .. e) + (pre and P.Reglage(pre .. "faim_bonus") or 0)
  R.pvEtoile = P.Reglage("cuisine_pv_par_etoile") / 100
  R.pvBonus = pre and P.Reglage(pre .. "pv_bonus") / 100 or 0
  -- un plat à 0 étoile (ou d'une recette inconnue) ne donne jamais de boost
  if not pre or e < 1 then return R end
  local f = P.Reglage("cuisine_boost_etoiles") >= 1 and (e / 3) or 1
  local B = {
    vitesse = P.Reglage(pre .. "vitesse") / 100 * f,
    physique = P.Reglage(pre .. "degats_physiques") / 100 * f,
    jutsu = P.Reglage(pre .. "degats_jutsu") / 100 * f,
    resistance = P.Reglage(pre .. "resistance") / 100 * f,
    duree = P.Reglage(pre .. "boost_duree"),
    annule = P.Reglage(pre .. "anti_brulure_annule") >= 1,
    immunite = P.Reglage(pre .. "anti_brulure_immunite") >= 1,
  }
  -- un boost « actif » dure, et change quelque chose pendant qu'il dure
  B.actif = B.duree > 0 and (B.vitesse > 0 or B.physique > 0 or B.jutsu > 0 or B.resistance > 0 or B.immunite)
  R.boost = B
  return R
end

