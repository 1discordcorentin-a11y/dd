-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/sh_glace.lua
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

-- PÊCHE SOUS LA GLACE (22/12/2026). Slayn : « J'aimerais, si possible, sur l'Oasis, faire des petits trous, tu
-- sais, pour pouvoir pecher ».
--
-- La map d'hiver a remplacé l'eau de l'Oasis par un bloc de glace PLEIN (z -4835 à -4553) : plus aucune eau
-- dessous, le lancer s'arrête sur la glace. Des trous sont percés par le code (pas par la map : réversible, sans
-- BSP) : un bouchon qui tombe dans un trou pêche comme dans l'eau de l'Oasis (mêmes espèces, mêmes règles).
--   · la liste des trous est ici, dans le code : le serveur décide seul, un client ne déclare rien ;
--   · un trou n'existe que s'il y a vraiment de la glace à sa place (contrôle au premier usage) : quand la map
--     rendra l'eau, les trous disparaissent d'eux-mêmes et le lac se pêche comme avant ;
--   · dessin : cl_glace.lua.
-- Places relevées en jeu le 22/12 à 03:20 (glace libre, rien de posé à moins de 370 u, hors de la piste de luge,
-- de la patinoire et de la neige du marché) : trois coins de pêche de trois trous.

local P = ARK_PECHE

P.TROU_R = 28              -- rayon de l'eau du trou (dessin)
P.TROU_PRISE = 44          -- un bouchon qui tombe à moins de 44 u du centre va dans le trou
P.TROU_PIED = 60           -- debout au bord du trou (ou dessus), la ligne y descend tout droit
P.TROU_PROFONDEUR = 300    -- profondeur annoncée au tirage (l'Oasis a sa zone : c'est elle qui décide)
P.TROU_EAU = 0.5           -- hauteur de l'eau au-dessus de la glace
P.ModeleTrou = "models/slayn/arkaia/arkaia_fete_trou_peche/arkaia_fete_trou_peche.mdl"

P.TrousGlace = P.TrousGlace or {}
P.TrousGlace.rp_arkaia_v2 = {
  -- sud : devant le hameau des huttes et des braseros
  {pos = Vector(11050, 7000, -4553)}, {pos = Vector(11400, 6950, -4553)}, {pos = Vector(11750, 7150, -4553)},
  -- est : dans la boucle de la luge, face à l'arrivée
  {pos = Vector(13150, 10050, -4553)}, {pos = Vector(13450, 10300, -4553)}, {pos = Vector(13500, 9900, -4553)},
  -- nord-ouest : près des lanternes flottantes
  {pos = Vector(1150, 11900, -4553)}, {pos = Vector(1450, 12150, -4553)}, {pos = Vector(1400, 11750, -4553)},
}
P.TrousGlace.rp_arkaia_actuelle = P.TrousGlace.rp_arkaia_v2

local HAUT, BAS = Vector(0, 0, 48), Vector(0, 0, 32)

-- Vrai si le trou est percé dans de la glace : du solide juste à sa hauteur, et pas d'eau dessous.
-- Lu une fois par trou (la map ne change pas en cours de partie).
function P.TrouActif(t)
  if t.actif ~= nil then return t.actif end
  local tr = util.TraceLine({start = t.pos + HAUT, endpos = t.pos - BAS, mask = MASK_SOLID_BRUSHONLY})
  local ok = tr.Hit and tr.HitWorld and math.abs(tr.HitPos.z - t.pos.z) < 6
    and bit.band(util.PointContents(tr.HitPos - Vector(0, 0, 4)), CONTENTS_WATER) == 0
  t.actif = ok and true or false
  return t.actif
end

function P.Trous()
  return P.TrousGlace[game.GetMap()]
end

-- Le lac est-il gelé (au moins un trou percé) ? Sert aux repères des coins de pêche.
function P.LacGele()
  local liste = P.Trous()
  if not liste then return false end
  for _, t in ipairs(liste) do
    if P.TrouActif(t) then return true end
  end
  return false
end

local function plat(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end

-- Le trou où tombe un point de la glace, ou nil.
function P.TrouPres(pos)
  local liste = P.Trous()
  if not liste then return nil end
  for _, t in ipairs(liste) do
    if math.abs(pos.z - t.pos.z) < 24 and plat(pos, t.pos) <= P.TROU_PRISE and P.TrouActif(t) then return t end
  end
end

-- Point de l'eau du trou où se pose le bouchon : là où il est tombé, ramené dans l'eau.
function P.PointDansTrou(t, pos)
  local c = t.pos
  local dx, dy = 0, 0
  if pos then
    dx, dy = pos.x - c.x, pos.y - c.y
    local d = math.sqrt(dx * dx + dy * dy)
    local m = P.TROU_R * 0.5
    if d > m then dx, dy = dx / d * m, dy / d * m end
  end
  return Vector(c.x + dx, c.y + dy, c.z + P.TROU_EAU)
end

-- Debout au bord d'un trou et tourné vers lui (ou dessus) : la ligne y descend, quelle que soit la force du
-- lancer (on ne peut pas viser plus court que P.DistanceMin). `depart` = yeux du pêcheur, `dir` = direction à plat.
function P.TrouDevant(depart, dir)
  local liste = P.Trous()
  if not liste then return nil end
  local meilleur, dm
  for _, t in ipairs(liste) do
    local dz = depart.z - t.pos.z
    if dz > 0 and dz < 140 then
      local vx, vy = t.pos.x - depart.x, t.pos.y - depart.y
      local d = math.sqrt(vx * vx + vy * vy)
      local devant = vx * dir.x + vy * dir.y
      local cote = math.abs(vx * dir.y - vy * dir.x)
      local pres = d <= P.TROU_PIED
        or (devant > 0 and devant <= P.DistanceMin + P.TROU_PRISE and cote <= P.TROU_PRISE)
      if pres and (not dm or d < dm) and P.TrouActif(t) then meilleur, dm = t, d end
    end
  end
  if not meilleur then return nil end
  local vue = util.TraceLine({start = depart, endpos = meilleur.pos + HAUT, mask = MASK_SOLID_BRUSHONLY})
  if vue.Hit then return nil end
  return meilleur
end

-- Où tombe la ligne : l'eau trouvée par P.TrouverEau (un trou compris), sinon le trou devant soi.
-- Même calcul au serveur (le lancer) et chez le joueur (le repère de visée).
function P.ViserEau(depart, cible)
  local eau, sol, prof = P.TrouverEau(depart, cible)
  if eau then return eau, sol, prof end
  local dir = Vector(cible.x - depart.x, cible.y - depart.y, 0)
  if dir:LengthSqr() < 1 then return eau, sol, prof end
  dir:Normalize()
  local t = P.TrouDevant(depart, dir)
  if not t then return eau, sol, prof end
  local d = math.max(0, (t.pos.x - depart.x) * dir.x + (t.pos.y - depart.y) * dir.y)
  return P.PointDansTrou(t, Vector(depart.x + dir.x * d, depart.y + dir.y * d, t.pos.z)), nil, P.TROU_PROFONDEUR
end

