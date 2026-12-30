-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/sh_cuisine.lua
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

-- Cuisine : postes, étapes, recettes, compositions des plats (partagé).
local P = ARK_PECHE
local MDL = "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_"

local KIT = "models/slayn/arkaia/arkaia_kitchen_"
-- Postes : props de cuisine du serveur (pack fastfood, avant = +X) + postes rustiques générés (shichirin, kamado, marmite).
-- plan = point de travail local ; cam = {position, visée} locales ; zones = plan/cam propres à une étape (fourneau).
P.Postes = {
  evier = {nom = "Évier", classe = "ark_cuisine_evier", modele = KIT .. "sink/arkaia_kitchen_sink.mdl",
    plan = Vector(1, -2.5, 30.5), cam = {Vector(30, -2.5, 66), Vector(1, -2.5, 29)},
    eau = {Vector(-11, -16, 29.5), Vector(13, 11.5, 29.5)}, robinet = Vector(-9, -2.5, 47)},
  planche = {nom = "Plan de travail", classe = "ark_cuisine_planche", modele = KIT .. "counter03/arkaia_kitchen_counter03.mdl",
    plan = Vector(4, 0, 37.3), cam = {Vector(26, -3, 72), Vector(2, 0, 37)}, planche = Vector(4, 0, 35.05)},
  fourneau = {nom = "Fourneau", classe = "ark_cuisine_fourneau", modele = KIT .. "stove01/arkaia_kitchen_stove01.mdl",
    plan = Vector(0, -30, 36.1), cam = {Vector(28, -33, 70), Vector(0, -30, 36)},
    -- plancha (plaque lisse) du module gauche ; feu avant du module droit
    zones = {four = {plan = Vector(0, -30, 36.1), cam = {Vector(28, -33, 70), Vector(0, -30, 36)}},
             mijoter = {plan = Vector(7.2, 20.8, 37.9), cam = {Vector(31, 17, 72), Vector(6, 20.8, 42)}}}},
  friteuse = {nom = "Friteuse", classe = "ark_cuisine_friteuse", modele = KIT .. "fryer/arkaia_kitchen_fryer.mdl",
    plan = Vector(-2.5, -16, 31), cam = {Vector(26, -20, 66), Vector(-2.5, -16, 31)},
    huile = {Vector(-15, -30.5, 31), Vector(9.5, -1.5, 31)}},
  shichirin = {nom = "Shichirin", classe = "ark_cuisine_shichirin", modele = MDL .. "shichirin.mdl", plan = Vector(0, 0, 21.0), cam = {Vector(24, -8, 52), Vector(0, 0, 20)}},
  kamado = {nom = "Kamado", classe = "ark_cuisine_kamado", modele = MDL .. "kamado.mdl", plan = Vector(0, 0, 23.0), cam = {Vector(55, -20, 52), Vector(0, 0, 22)}},
  marmite = {nom = "Marmite", classe = "ark_cuisine_marmite", modele = MDL .. "marmite.mdl", plan = Vector(0, 0, 28.6), cam = {Vector(17, -30, 50), Vector(0, 0, 27)}},
}

-- zone de travail d'un poste pour une étape : plan (local), cam (locales)
function P.Zone(posteId, etape)
  local p = P.Postes[posteId]
  local z = p and p.zones and p.zones[etape]
  return (z and z.plan) or p.plan, (z and z.cam) or p.cam
end

-- une étape peut se faire sur plusieurs postes (props du serveur ou postes rustiques)
P.Etapes = {
  laver = {nom = "Laver", postes = {"evier"}, verbe = "Frotte le poisson sous l'eau"},
  couper = {nom = "Couper", postes = {"planche"}, verbe = "Suis les traits avec le couteau"},
  griller = {nom = "Griller", postes = {"shichirin"}, verbe = "Retourne au bon moment"},
  four = {nom = "Cuire", postes = {"fourneau", "kamado"}, verbe = "Garde le feu dans la zone"},
  mijoter = {nom = "Mijoter", postes = {"fourneau", "marmite"}, verbe = "Frémissement, remue, écume"},
  laquer = {nom = "Laquer", postes = {"shichirin"}, verbe = "Badigeonne en rythme"},
  frire = {nom = "Frire", postes = {"friteuse"}, verbe = "Huile à bonne température, sors-les dorés"},
  dresser = {nom = "Dresser", postes = {"planche"}, verbe = "Place les garnitures"},
}
for _, e in pairs(P.Etapes) do e.poste = e.postes[1] end

function P.EtapeAccepte(etape, posteId)
  local e = P.Etapes[etape]
  if not e then return false end
  for _, p in ipairs(e.postes) do if p == posteId then return true end end
  return false
end

function P.NomsPostes(etape)
  local t = {}
  for _, p in ipairs(P.Etapes[etape].postes) do t[#t + 1] = P.Postes[p].nom end
  return table.concat(t, " ou ")
end

-- couleur de chair par espèce (skin du modèle chair : 0 blanc, 1 rose, 2 rouge, 3 cuit, 4 grillé, 5 brûlé, 6 laqué, 7 frit)
P.Chair = {maguro = 2, buri = 1, saba = 1, iwashi = 1, aji = 1, iwana = 1, yamame = 1, ayu = 1, same = 0}
function P.SkinChair(id) return P.Chair[id] or 0 end

-- coupes : traits en coordonnées du poisson (x le long : -1 queue .. 1 tête, y en travers -1..1)
P.Coupes = {
  tranches = {{-0.55, -0.7, -0.45, 0.7}, {-0.2, -0.75, -0.1, 0.75}, {0.15, -0.75, 0.25, 0.75}, {0.48, -0.7, 0.58, 0.7}},
  fines = {{-0.6, -0.6, -0.52, 0.6}, {-0.32, -0.65, -0.24, 0.65}, {-0.04, -0.68, 0.04, 0.68}, {0.24, -0.65, 0.32, 0.65}, {0.52, -0.6, 0.6, 0.6}},
  entailles = {{-0.3, -0.5, -0.1, 0.5}, {0.15, -0.5, 0.35, 0.5}},
  filets = {{-0.85, 0.05, 0.75, 0.05}, {0.62, -0.7, 0.62, 0.7}},
  morceaux = {{-0.4, -0.75, -0.4, 0.75}, {0.0, -0.8, 0.0, 0.8}, {0.4, -0.75, 0.4, 0.75}},
  ouvrir = {{-0.9, 0.0, 0.85, 0.0}},
}

P.Recettes = {
  {id = "sashimi", nom = "Sashimi", kanji = "刺", desc = "Tranches crues, très fraîches.", etapes = {"laver", {"couper", "tranches"}, "dresser"},
    accepte = function(e) return e.eau == "mer" and e.id ~= "fugu" end},
  {id = "tessa", nom = "Tessa de fugu", kanji = "河", desc = "Une coupe parfaite, sinon c'est le poison.", etapes = {"laver", {"couper", "fines"}, "dresser"},
    accepte = function(e) return e.id == "fugu" end, precision = 0.5},
  {id = "shioyaki", nom = "Shioyaki", kanji = "塩", desc = "Poisson entier grillé au sel.", etapes = {"laver", {"couper", "entailles"}, "griller", "dresser"},
    accepte = function(e) return e.cm_ref <= 70 and e.id ~= "fugu" and e.id ~= "unagi" end},
  {id = "kamado_yaki", nom = "Filets cuits", kanji = "窯", desc = "Filets cuits au fourneau ou au kamado.", etapes = {"laver", {"couper", "filets"}, "four", "dresser"},
    accepte = function(e) return e.cm_ref >= 40 and e.id ~= "fugu" end},
  {id = "ushio", nom = "Ushio-jiru", kanji = "汁", desc = "Soupe claire de poisson.", etapes = {"laver", {"couper", "morceaux"}, "mijoter", "dresser"},
    accepte = function(e) return e.id ~= "fugu" end},
  {id = "tempura", nom = "Tempura", kanji = "天", desc = "Morceaux en pâte légère, frits.", etapes = {"laver", {"couper", "morceaux"}, "frire", "dresser"},
    accepte = function(e) return e.cm_ref <= 60 and e.id ~= "fugu" end},
  {id = "kabayaki", nom = "Unagi kabayaki", kanji = "鰻", desc = "Anguille ouverte, laquée, sur du riz.", etapes = {"laver", {"couper", "ouvrir"}, "laquer", "dresser"},
    accepte = function(e) return e.id == "unagi" end},
}
P.RecetteParId = {}
for _, r in ipairs(P.Recettes) do P.RecetteParId[r.id] = r end

function P.EtapeInfo(r, i)
  local e = r.etapes[i]
  if istable(e) then return e[1], e[2] end
  return e, nil
end

function P.Etoiles(score)
  if score >= 0.85 then return 3 end
  if score >= 0.65 then return 2 end
  if score >= 0.4 then return 1 end
  return 0
end

-- ---------------------------------------------------------------------------- composition des plats
-- renvoie une liste de pièces {m = modèle, p = Vector local, a = Angle, s = échelle, skin}
local function poissonEntier(pid, longueur)
  local e = P.ParId[pid]
  local lu = e.cm_ref / 1.905
  return {m = e.modele, p = Vector(0, 0, 1.4), a = Angle(0, 0, 90), s = math.Clamp(longueur / lu, 0.2, 3), skin = 2, poisson = true}
end

function P.CompositionPlat(rid, pid, etoiles)
  local c = P.SkinChair(pid)
  local L = {}
  local function add(nom, p, a, s, skin) L[#L + 1] = {m = MDL .. nom .. ".mdl", p = p, a = a or Angle(), s = s or 1, skin = skin or 0} end
  if rid == "sashimi" or rid == "tessa" then
    if rid == "sashimi" then
      add("plat_long", Vector(0, 0, 0), Angle(), 1, 0)
      for i = -2, 2 do add("tranche", Vector(i * 3.4, -0.6, 1.4 + (i % 2) * 0.15), Angle(0, 80, 8), 1, c) end
      add("daikon", Vector(-8.5, 2.2, 0.8)) add("shiso", Vector(-8.2, -1.6, 1.0), Angle(0, 30, 0), 0.9) add("wasabi", Vector(8.8, 2.4, 0.8))
    else
      add("assiette", Vector(0, 0, 0), Angle(), 1, 2)
      for k = 0, 9 do
        local a = k * 36
        add("tranche", Vector(math.cos(math.rad(a)) * 4.6, math.sin(math.rad(a)) * 4.6, 0.9 + (k % 2) * 0.12), Angle(0, a + 90, 4), 0.85, 0)
      end
      add("daikon", Vector(0, 0, 0.7), Angle(), 0.8) add("citron", Vector(1.6, 1.2, 1.6), Angle(), 0.7)
    end
  elseif rid == "shioyaki" then
    add("plat_long", Vector(0, 0, 0), Angle(), 1, 1)
    L[#L + 1] = poissonEntier(pid, 18)
    add("citron", Vector(9.5, 2.6, 0.9)) add("daikon", Vector(9.4, -2.2, 0.8), Angle(), 0.8) add("shiso", Vector(-9.5, 0, 1.0), Angle(0, 90, 0), 0.8)
  elseif rid == "kamado_yaki" then
    add("assiette", Vector(0, 0, 0), Angle(), 1, 3)
    add("filet", Vector(0, -1.4, 1.6), Angle(0, 12, 0), 0.8, 4) add("filet", Vector(0.6, 1.8, 2.1), Angle(0, 8, 6), 0.8, 4)
    add("shiso", Vector(-5, -3, 1.0), Angle(0, -30, 0), 0.8) add("citron", Vector(5.4, 3.0, 1.2), Angle(), 0.8)
  elseif rid == "ushio" then
    add("bol", Vector(0, 0, 0), Angle(), 1, 0)
    L[#L + 1] = {m = MDL .. "liquide.mdl", p = Vector(0, 0, 3.6), a = Angle(), s = 0.95, skin = 2}
    for k = 0, 2 do add("morceau", Vector(math.cos(k * 2.1) * 2, math.sin(k * 2.1) * 2, 3.7), Angle(0, k * 50, 0), 1, 3) end
    add("shiso", Vector(1.2, -1.4, 3.9), Angle(0, 40, 0), 0.5)
  elseif rid == "tempura" then
    add("assiette", Vector(0, 0, 0), Angle(), 1, 1)
    for k = 0, 4 do
      local a = k * 72 + 20
      add("morceau", Vector(math.cos(math.rad(a)) * 3.2, math.sin(math.rad(a)) * 3.2 - 0.6, 1.2 + (k % 2) * 0.5), Angle(0, a + 70, (k % 2) * 8), 1.35, 7)
    end
    add("daikon", Vector(4.6, 3.6, 0.8), Angle(), 0.7) add("citron", Vector(-4.4, 3.8, 1.0), Angle(), 0.8) add("shiso", Vector(0.5, -4.8, 0.9), Angle(0, 10, 0), 0.8)
  elseif rid == "kabayaki" then
    add("bol", Vector(0, 0, 0), Angle(), 1.25, 1)
    for k = -1, 1 do add("riz", Vector(k * 1.6, 0, 3.6), Angle(0, 90, 0), 1.1) end
    add("filet", Vector(0, -1.1, 5.4), Angle(0, 0, 0), 0.82, 6) add("filet", Vector(0, 1.3, 5.6), Angle(0, 4, 0), 0.82, 6)
    add("gari", Vector(4.6, 3.6, 5.2), Angle(), 0.8)
  end
  return L
end

P.ValeurPlat = {sashimi = 40, tessa = 300, shioyaki = 30, kamado_yaki = 55, ushio = 25, kabayaki = 120, tempura = 45}

