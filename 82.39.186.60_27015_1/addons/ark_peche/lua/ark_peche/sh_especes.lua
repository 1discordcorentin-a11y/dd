-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/sh_especes.lua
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

-- Généré par outils/gen_lua_especes.py : ne pas modifier à la main.
ARK_PECHE = ARK_PECHE or {}
ARK_PECHE.Especes = {
  {id = "ayu", num = 1, nom = "Ayu", rarete = 1, eau = "lac", periode = "jour", cm_ref = 20, cm_min = 14, cm_max = 28, coef = 1.0, prix = 12, desc = "Le poisson-doux, tache dorée derrière l’ouïe.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_ayu.mdl"},
  {id = "funa", num = 2, nom = "Carassin", rarete = 1, eau = "lac", periode = "toujours", cm_ref = 24, cm_min = 15, cm_max = 35, coef = 1.6, prix = 12, desc = "Trapu, bronze, partout dans les eaux calmes.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_funa.mdl"},
  {id = "ugui", num = 3, nom = "Vandoise rouge", rarete = 1, eau = "lac", periode = "jour", cm_ref = 22, cm_min = 14, cm_max = 30, coef = 1.0, prix = 12, desc = "Une ligne rouge sur le ventre au printemps.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_ugui.mdl"},
  {id = "iwana", num = 4, nom = "Omble iwana", rarete = 2, eau = "lac", periode = "aube", cm_ref = 34, cm_min = 22, cm_max = 55, coef = 1.0, prix = 35, desc = "Taches claires sur fond sombre, ventre orangé.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_iwana.mdl"},
  {id = "yamame", num = 5, nom = "Yamame", rarete = 2, eau = "lac", periode = "jour", cm_ref = 26, cm_min = 18, cm_max = 38, coef = 1.0, prix = 35, desc = "Taches violettes de jeunesse sur argent.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_yamame.mdl"},
  {id = "magoi", num = 6, nom = "Carpe sauvage", rarete = 2, eau = "lac", periode = "toujours", cm_ref = 60, cm_min = 40, cm_max = 95, coef = 1.5, prix = 35, desc = "Ancienne, méfiante, quatre barbillons.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_magoi.mdl"},
  {id = "namazu", num = 7, nom = "Silure namazu", rarete = 3, eau = "lac", periode = "nuit", cm_ref = 70, cm_min = 40, cm_max = 120, coef = 0.9, prix = 90, desc = "On dit qu’il fait trembler la terre.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_namazu.mdl"},
  {id = "unagi", num = 8, nom = "Anguille du Japon", rarete = 3, eau = "lac", periode = "nuit", cm_ref = 70, cm_min = 45, cm_max = 100, coef = 0.22, prix = 90, desc = "Glisse entre les doigts, sort la nuit.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_unagi.mdl"},
  {id = "ogon", num = 9, nom = "Koï Ōgon", rarete = 3, eau = "lac", periode = "jour", cm_ref = 55, cm_min = 35, cm_max = 75, coef = 1.45, prix = 90, desc = "Un koï d’or métallique, sans une tache.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_ogon.mdl"},
  {id = "kohaku", num = 10, nom = "Koï Kohaku", rarete = 4, eau = "lac", periode = "jour", cm_ref = 60, cm_min = 40, cm_max = 85, coef = 1.45, prix = 240, desc = "Blanc pur, taches vermillon. Le koï des jardins.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_kohaku.mdl"},
  {id = "tancho", num = 11, nom = "Koï Tanchō", rarete = 5, eau = "lac", periode = "aube", cm_ref = 65, cm_min = 45, cm_max = 90, coef = 1.45, prix = 700, desc = "Un seul cercle rouge sur la tête : le soleil levant.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_tancho.mdl"},
  {id = "iwashi", num = 12, nom = "Sardine", rarete = 1, eau = "mer", periode = "toujours", cm_ref = 18, cm_min = 12, cm_max = 24, coef = 0.9, prix = 12, desc = "Bancs serrés, flanc ponctué de noir.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_iwashi.mdl"},
  {id = "saba", num = 13, nom = "Maquereau", rarete = 1, eau = "mer", periode = "jour", cm_ref = 34, cm_min = 24, cm_max = 48, coef = 0.95, prix = 12, desc = "Rayures tigrées sur un dos vert d’eau.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_saba.mdl"},
  {id = "aji", num = 14, nom = "Chinchard", rarete = 1, eau = "mer", periode = "toujours", cm_ref = 25, cm_min = 15, cm_max = 38, coef = 1.0, prix = 12, desc = "Une rangée d’écailles dures le long du flanc.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_aji.mdl"},
  {id = "madai", num = 15, nom = "Daurade royale", rarete = 2, eau = "mer", periode = "jour", cm_ref = 45, cm_min = 28, cm_max = 70, coef = 1.5, prix = 35, desc = "Rose, piquée de points bleus. Poisson des fêtes.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_madai.mdl"},
  {id = "suzuki", num = 16, nom = "Bar japonais", rarete = 2, eau = "mer", periode = "nuit", cm_ref = 60, cm_min = 35, cm_max = 95, coef = 1.0, prix = 35, desc = "Chasseur des nuits, argent et nerveux.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_suzuki.mdl"},
  {id = "buri", num = 17, nom = "Sériole", rarete = 3, eau = "mer", periode = "jour", cm_ref = 80, cm_min = 50, cm_max = 110, coef = 1.2, prix = 90, desc = "Une ligne jaune, une course qui ne s’arrête pas.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_buri.mdl"},
  {id = "fugu", num = 18, nom = "Fugu tigre", rarete = 3, eau = "mer", periode = "toujours", cm_ref = 40, cm_min = 25, cm_max = 60, coef = 2.0, prix = 90, desc = "Délicieux, mortel. Gonfle quand on le sort.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_fugu.mdl"},
  {id = "tachiuo", num = 19, nom = "Poisson-sabre", rarete = 3, eau = "mer", periode = "nuit", cm_ref = 110, cm_min = 70, cm_max = 150, coef = 0.12, prix = 90, desc = "Une lame d’argent vivante.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_tachiuo.mdl"},
  {id = "maguro", num = 20, nom = "Thon rouge", rarete = 4, eau = "mer", periode = "jour", cm_ref = 180, cm_min = 120, cm_max = 300, coef = 1.6, prix = 240, desc = "Le roi des courants. Il tire, il tire encore.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_maguro.mdl"},
  {id = "manbo", num = 21, nom = "Poisson-lune", rarete = 4, eau = "mer", periode = "jour", cm_ref = 150, cm_min = 90, cm_max = 260, coef = 3.0, prix = 240, desc = "Un disque géant qui flotte au soleil.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_manbo.mdl"},
  {id = "same", num = 22, nom = "Requin de la Brume", rarete = 5, eau = "mer", periode = "nuit", cm_ref = 220, cm_min = 160, cm_max = 320, coef = 1.1, prix = 700, desc = "Une ombre sous la brume. Les pêcheurs se taisent.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_same.mdl"},
  {id = "ryugyo", num = 23, nom = "Ryūgyo de la Brume", rarete = 6, eau = "lac", periode = "nuit", cm_ref = 140, cm_min = 110, cm_max = 190, coef = 0.9, prix = 2500, desc = "Écailles de lumière. Ne sort que dans la brume.", modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_ryugyo.mdl"},
}
ARK_PECHE.ParId = {}
for _, e in ipairs(ARK_PECHE.Especes) do ARK_PECHE.ParId[e.id] = e end

