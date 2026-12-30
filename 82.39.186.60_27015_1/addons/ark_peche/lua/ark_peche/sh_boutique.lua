-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/sh_boutique.lua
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

-- LES CANNES S'ACHÈTENT ET SE PORTENT (Slayn, 15/11/2026). Une canne n'est plus donnée par le carnet :
-- elle s'achète en ryos chez le pêcheur (PNJ ark_peche_pecheur), arrive dans le sac comme un objet,
-- et s'équipe dans la case de l'arme, À LA PLACE du katana. Seule la canne équipée se prend en main
-- et pêche. Le niveau de pêche (et le VIP pour les Natures) décide toujours lesquelles on peut acheter.
--
-- Une canne N'EST PAS une épée (isSword) : le kenjutsu dégainerait en combat tout ce qui l'est. Elle
-- porte son propre drapeau, `isCanne`, que la case de l'arme accepte (ark_inventory, ark_inventaire).
local P = ARK_PECHE

-- prix en ryos, un par canne ; une canne absente d'ici n'est pas en vente
P.PrixCanne = {
  -- la première canne à 200 ryos (Slayn, 15/11/2026)
  bambou = 200, tenkara = 8000, passeur = 15000, moderne = 25000,
  shinobi = 40000, gros = 55000, vermillon = 80000, brume = 150000,
  katon = 60000, suiton = 60000, futon = 60000, raiton = 60000, doton = 60000, sakura = 60000,
}

P.PECHEUR_CLASSE = "ark_peche_pecheur"
P.PECHEUR_PORTEE = 150   -- même distance d'achat que les vendeurs du jeu

function P.ObjetCanne(id) return "canne_" .. id end

--- L'identifiant de canne (« bambou »…) que porte cet objet d'inventaire, ou nil.
function P.CanneDeObjet(itemID)
  local cfg = itemID and ArkItemConfig and ArkItemConfig[itemID]
  return cfg and cfg.isCanne and cfg.canne or nil
end

local RARETE_OBJET = {"commun", "commun", "rare", "epique", "legendaire"}
local NOMS_STATS = {{"lancer", "lancer"}, {"controle", "contrôle"}, {"moulinet", "moulinet"}, {"chance", "chance"}, {"solidite", "solidité"}}

ArkItemConfig = ArkItemConfig or {}
for _, c in ipairs(P.Cannes) do
  local stats = {}
  for _, s in ipairs(NOMS_STATS) do stats[#stats + 1] = s[2] .. " " .. (c[s[1]] or 0) .. "/5" end
  local acces = c.vip and "Réservée aux VIP." or ("Niveau de pêche " .. (P.NiveauCanne[c.id] or 1) .. ".")
  ArkItemConfig[P.ObjetCanne(c.id)] = {
    name = c.nom,
    description = "Canne à pêche, à équiper à la place de l'arme. " .. table.concat(stats, ", ") .. ". " .. acces,
    model = c.modele,
    rarity = c.vip and "epique" or (RARETE_OBJET[c.rarete] or "commun"),
    isCanne = true,
    canne = c.id,
    stackable = false,
    weight = 2,
    canDrop = true,
    canSell = false,
  }
end

-- ---------------------------------------------------------------------------- poissons et plats en objets
-- (Slayn, 15/11/2026) Un poisson pêché arrive DANS LE SAC : un objet par espèce (« poisson_<espèce> », « …_dore »
-- pour un doré), qui se donne, se jette, se vend comme les autres ; le poste de cuisine les propose (sv_cuisine).
-- Un plat cuisiné arrive aussi dans le sac et se mange (« Utiliser » : faim et un peu de vie, sv_arkaia). Il
-- POURRIT au bout de 18 à 24 h : l'inventaire ne garde que (objet, quantité), la date est donc dans l'identifiant,
-- par tranches de 6 h (« plat_<recette>_<étoiles, ou t si mal découpé>_<tranche> », 12 tranches = 3 jours en
-- boucle), et un passage régulier change les plats trop vieux en « plat_pourri » (sv_arkaia).
P.PLAT_TRANCHE, P.PLAT_TRANCHES, P.PLAT_VIE = 6 * 3600, 12, 4
P.OBJET_PLAT_POURRI = "plat_pourri"
function P.TrancheActuelle() return math.floor(os.time() / P.PLAT_TRANCHE) % P.PLAT_TRANCHES end
function P.ObjetPlat(rid, etoiles, toxique, tranche)
  return "plat_" .. rid .. "_" .. (toxique and "t" or tostring(math.Clamp(tonumber(etoiles) or 0, 0, 3))) .. "_" .. tranche
end
-- LES POISSONS S'AVARIENT EN 3 JOURS (Slayn, 15/11/2026 au soir) : même principe, mais UNE DATE PAR JOUR (« les
-- poissons prennent trop de place » : seuls les poissons de même date s'empilent, donc 3 piles par espèce au plus).
-- « poisson_<espèce>[_dore]_j<jour> », jour = jours depuis 1970 modulo 5 ; avarié à 3 jours d'âge (48 à 72 h) →
-- « poisson_avarie ». Les poissons d'avant (sans date, ou datés par tranches de 6 h « _<n> ») reçoivent le jour
-- courant au premier passage (sv_arkaia).
P.POISSON_JOUR, P.POISSON_TRANCHES, P.POISSON_VIE = 86400, 5, 3
P.OBJET_POISSON_AVARIE = "poisson_avarie"
function P.TranchePoisson() return math.floor(os.time() / P.POISSON_JOUR) % P.POISSON_TRANCHES end
function P.ObjetPoisson(id, dore, jour)
  return "poisson_" .. id .. (dore and "_dore" or "") .. "_j" .. (jour or P.TranchePoisson())
end
--- Secondes avant qu'un poisson s'avarie / qu'un plat pourrisse (0 s'il est périmé), nil pour un autre objet.
function P.RestantObjet(item)
  if not isstring(item) then return nil end
  local n, vie, duree
  local t = tonumber(string.match(item, "^plat_.+_[0-3t]_(%d+)$"))
  if t then n, vie, duree = P.PLAT_TRANCHES, P.PLAT_VIE, P.PLAT_TRANCHE
  else
    t = tonumber(string.match(item, "^poisson_%a+_j(%d+)$") or string.match(item, "^poisson_%a+_dore_j(%d+)$"))
    if not t then return nil end
    n, vie, duree = P.POISSON_TRANCHES, P.POISSON_VIE, P.POISSON_JOUR
  end
  local maintenant = os.time()
  local cur = math.floor(maintenant / duree) % n
  local age = (cur - t) % n
  if age >= vie then return 0 end
  return (vie - age) * duree - maintenant % duree
end

local RARETE_POISSON = {"commun", "commun", "rare", "epique", "legendaire", "legendaire"}
local MODELE_PLAT = "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_assiette.mdl"

for _, e in ipairs(P.Especes) do
  for _, dore in ipairs({false, true}) do
    local cfg = {
      name = e.nom .. (dore and " doré" or ""),
      description = e.desc .. " Poisson " .. string.lower(P.Raretes[e.rarete].nom) .. (e.eau == "mer" and " de mer" or " de lac")
        .. ". Se cuisine, se donne ou se vend au mareyeur. Frais 3 jours au plus, puis il s'avarie.",
      model = e.modele,
      rarity = RARETE_POISSON[e.rarete] or "commun",
      stackable = true,
      weight = 0.5,
      isPoisson = true,
      cadrageAuto = true,
      espece = e.id,
      dore = dore or nil,
    }
    -- un objet par jour ; les anciennes formes (sans date, et tranches de 6 h du 15/11 au soir) restent déclarées le
    -- temps que le passage de sv_arkaia les convertisse
    local base = "poisson_" .. e.id .. (dore and "_dore" or "")
    ArkItemConfig[base] = cfg
    for t = 0, 15 do ArkItemConfig[base .. "_" .. t] = cfg end
    for jour = 0, P.POISSON_TRANCHES - 1 do ArkItemConfig[P.ObjetPoisson(e.id, dore, jour)] = cfg end
  end
end
ArkItemConfig[P.OBJET_POISSON_AVARIE] = {
  name = "Poisson avarié",
  cadrageAuto = true,
  description = "Il a passé trois jours hors de l'eau. Bon à jeter.",
  model = "models/slayn/arkaia/arkaia_peche/arkaia_peche_funa.mdl",
  rarity = "commun",
  stackable = true,
  weight = 0.5,
}

local function consommer(objet)
  return function(ply)
    if P.MangerObjet then return P.MangerObjet(ply, objet) end
    return false
  end
end
for _, r in ipairs(P.Recettes) do
  local variantes = {0, 1, 2, 3}
  if r.precision then variantes[#variantes + 1] = "t" end
  for _, v in ipairs(variantes) do
    local toxique = v == "t"
    local etoiles = toxique and 0 or v
    for tranche = 0, P.PLAT_TRANCHES - 1 do
      local objet = P.ObjetPlat(r.id, etoiles, toxique, tranche)
      ArkItemConfig[objet] = {
        name = r.nom .. (toxique and " (mal découpé)" or (" · " .. etoiles .. "/3")),
        description = r.desc .. " Se mange : faim et un peu de vie selon sa qualité. Frais 24 h au plus, puis il pourrit.",
        model = MODELE_PLAT,
        rarity = toxique and "commun" or ({"commun", "commun", "rare", "epique"})[etoiles + 1],
        stackable = true,
        weight = 0.4,
        consommable = true,
        isPlat = true,
        cadrageAuto = true,
        plat = {r = r.id, e = etoiles, toxique = toxique or nil},
        OnUse = consommer(objet),
      }
    end
  end
end
ArkItemConfig[P.OBJET_PLAT_POURRI] = {
  name = "Plat pourri",
  cadrageAuto = true,
  description = "Il a tourné. Le manger rend malade.",
  model = MODELE_PLAT,
  rarity = "commun",
  stackable = true,
  weight = 0.4,
  consommable = true,
  isPlat = true,
  plat = {pourri = true},
  OnUse = consommer(P.OBJET_PLAT_POURRI),
}

