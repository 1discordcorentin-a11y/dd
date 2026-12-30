-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/sh_progression.lua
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

-- Progression : niveaux, titres, XP, défis du jour, déblocage des cannes / skins, nouvelles cannes et VIP.
local P = ARK_PECHE

P.CouleurVIP = Color(255, 207, 90)
P.CouleurVIP2 = Color(196, 120, 255)

-- déblocage des cannes : niveau (les VIP demandent le statut VIP)
P.NiveauCanne = {bambou = 1, tenkara = 3, passeur = 5, moderne = 8, shinobi = 12, gros = 16, vermillon = 20, brume = 30}

-- déblocage des skins : {niveau = n} | {badge = id} | {prises = n} | {vip = true}
P.SkinsCondition = {
  bambou = {nil, {niveau = 4}, {prises = 50}},
  passeur = {nil, {badge = "pecheur_nuit"}, {niveau = 14}},
  shinobi = {nil, {niveau = 15}, {badge = "record"}},
  vermillon = {nil, {badge = "prise_doree"}, {niveau = 25}},
  brume = {nil, {badge = "rang_maitre"}},
  tenkara = {nil, {niveau = 6}, {defis = 10}},
  moderne = {nil, {niveau = 9}, {defis = 20}},
  gros = {nil, {niveau = 18}, {badge = "dompteur_requin"}},
}

function P.TexteCondition(c)
  if not c then return "" end
  if c.niveau then return "Niveau " .. c.niveau end
  if c.badge then return "Badge « " .. ((P.BadgeParId and P.BadgeParId[c.badge] and P.BadgeParId[c.badge].nom) or c.badge) .. " »" end
  if c.prises then return c.prises .. " prises" end
  if c.defis then return c.defis .. " défis réussis" end
  if c.vip then return "VIP" end
  return ""
end

-- ---------------------------------------------------------------------------- niveaux / XP
P.XPRarete = {10, 25, 60, 150, 400, 1200}
P.NiveauMax = 50
function P.XPPourNiveau(n) -- XP totale nécessaire pour atteindre le niveau n
  if n <= 1 then return 0 end
  return math.floor(60 * (n - 1) ^ 1.65)
end
function P.NiveauDepuisXP(xp)
  local n = 1
  while n < P.NiveauMax and xp >= P.XPPourNiveau(n + 1) do n = n + 1 end
  return n
end
P.Titres = {{1, "Novice", "rang_novice"}, {5, "Pêcheur", "rang_pecheur"}, {12, "Confirmé", "rang_confirme"},
  {20, "Expert", "rang_expert"}, {30, "Maître pêcheur", "rang_maitre"}, {50, "Légende du lac", "rang_legende"}}
function P.Titre(niveau)
  local t = P.Titres[1]
  for _, x in ipairs(P.Titres) do if niveau >= x[1] then t = x end end
  return t[2], t[3]
end

P.ChanceDore = 1 / 64

-- ---------------------------------------------------------------------------- défis du jour
P.DefisModeles = {
  {id = "total", txt = "Pêcher %d poissons", n = {5, 8}, xp = 150},
  {id = "mer", txt = "Pêcher %d poissons de mer", n = {2, 4}, xp = 200},
  {id = "lac", txt = "Pêcher %d poissons du lac", n = {3, 5}, xp = 160},
  {id = "rare", txt = "Pêcher %d poisson Rare ou mieux", n = {1, 2}, xp = 300},
  {id = "grand", txt = "Pêcher %d poisson de plus de 60 cm", n = {1, 2}, xp = 250},
  {id = "especes", txt = "Pêcher %d espèces différentes", n = {3, 4}, xp = 220},
  {id = "nuit", txt = "Pêcher %d poissons la nuit", n = {2, 3}, xp = 260},
}

function P.DefisDuJour(sid, jour)
  -- tirage déterministe par joueur et par jour
  local graine = tonumber(util.CRC(sid .. ":" .. jour)) or 1
  local rnd = function(a, b) graine = (graine * 1103515245 + 12345) % 2147483648 return a + graine % (b - a + 1) end
  local pris, out = {}, {}
  while #out < 3 do
    local m = P.DefisModeles[rnd(1, #P.DefisModeles)]
    if not pris[m.id] then
      pris[m.id] = true
      out[#out + 1] = {id = m.id, n = rnd(m.n[1], m.n[2]), fait = 0, xp = m.xp, ok = false}
    end
  end
  return out
end

function P.TexteDefi(d)
  for _, m in ipairs(P.DefisModeles) do if m.id == d.id then return string.format(m.txt, d.n) end end
  return d.id
end

