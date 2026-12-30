-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/sh_arkaia.lua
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

-- PÊCHE : CE QUI DÉPEND D'ARKAÏA, CÔTÉ PARTAGÉ (14/11/2026).
--
--   · les eaux des maps (lac / mer) : arkaia_v1_1 (ancienne map) et rp_arkaia_v2 (map de prod depuis le
--     14/11/2026, toutes ses eaux relevées le 15/11). Une eau hors zone garde la règle de profondeur
--     (> 380 u = mer) ;
--   · le moment de la journée : Arkaïa n'a pas de cycle jour-nuit, on suit l'heure de PARIS (le serveur
--     tourne en UTC). Le serveur la publie, les clients la lisent : tout le monde voit le même moment.

local P = ARK_PECHE

-- ---------------------------------------------------------------------------- eaux d'arkaia_v1_1
P.Zones = P.Zones or {}
P.Zones.arkaia_v1_1 = {
  {type = "mer", min = Vector(-1100, 4800, -4900), max = Vector(15850, 15750, -4450)},     -- oasis (= mer)
  {type = "mer", min = Vector(-15650, -15750, -14900), max = Vector(15200, 15100, -14050)}, -- grande mer
  {type = "mer", min = Vector(-16000, -3950, -3450), max = Vector(11150, 9350, -3100)},     -- mer haute
}
-- ---------------------------------------------------------------------------- eaux de rp_arkaia_v2
-- Relevées le 15/11/2026 dans le .bsp (tous les volumes d'eau) puis sondées en jeu (eau à ciel ouvert,
-- profondeur, rives d'où le lancer touche l'eau). Chaque eau est à une hauteur qui lui est propre :
-- une zone = son étendue au sol + une tranche de hauteur autour de sa surface (Z indiqué).
-- La mer de Kiri remplace la zone relevée au getpos (elle n'en couvrait que le nord) ; l'eau à Z -3164
-- est une rivière du pays neutre (ruisseaux et cascades), pas la mer. Eaux de la skybox 3D (Z 2315,
-- 3585) : hors d'atteinte, sans zone.
P.Zones.rp_arkaia_v2 = {
  -- Kiri : toute l'eau au niveau de la mer (Z -9834), large, chenaux et bassins du port compris
  {type = "mer", min = Vector(-16000, -16000, -9894), max = Vector(16000, 16000, -9814)},
  -- Kiri : étangs au-dessus et au-dessous de la mer
  {type = "lac", min = Vector(-7830, -10200, -9696), max = Vector(-5770, -9000, -9616)},   -- étang du pavillon de thé (Z -9636)
  {type = "lac", min = Vector(7680, -3750, -9678), max = Vector(8010, -3270, -9595)},      -- bassins (Z -9618)
  {type = "lac", min = Vector(-10660, -8110, -10079), max = Vector(-8640, -5070, -9999)},  -- étang (Z -10019)
  {type = "lac", min = Vector(5390, -10600, -10047), max = Vector(7150, -9520, -9967)},    -- étang (Z -9987)
  {type = "lac", min = Vector(-1950, -9740, -8564), max = Vector(780, -7010, -8484)},      -- bassin (eau mobile, Z -8504)
  -- Konoha : la rivière qui fait le tour du village (Z 11147) et l'étang (Z 10707)
  {type = "lac", min = Vector(-15690, -14640, 11087), max = Vector(15460, 9560, 11167)},
  {type = "lac", min = Vector(-4020, 770, 10647), max = Vector(-1530, 2520, 10727)},
  -- pays neutre : l'oasis (Z -4553) compte comme la MER (Slayn, 15/11/2026), rivières (Z -3164 et Z -1315)
  {type = "mer", min = Vector(-1030, 4860, -4613), max = Vector(15810, 15720, -4533)},
  {type = "lac", min = Vector(-15980, -3910, -3224), max = Vector(11110, 9300, -3144)},
  {type = "lac", min = Vector(540, -16010, -1375), max = Vector(15810, -8140, -1295)},
}
-- la compile locale de la même map (banc) porte un autre nom
P.Zones.rp_arkaia_actuelle = P.Zones.rp_arkaia_v2

-- ---------------------------------------------------------------------------- moment de la journée
-- aube 5 h-7 h et 19 h-21 h, jour 7 h-19 h, nuit sinon (heure de Paris)
local function MomentDe(h)
  if h >= 5 and h < 7 or h >= 19 and h < 21 then return "aube" end
  if h >= 7 and h < 19 then return "jour" end
  return "nuit"
end

if SERVER then
  local function HeureParis()
    local t = os.time()
    local dec = (ArkaiaVIP and ArkaiaVIP.DecalageParis) and ArkaiaVIP.DecalageParis(t) or 3600
    return tonumber(os.date("!%H", t + dec)) or 12
  end
  local function Publier() SetGlobalString("ArkPecheMoment", MomentDe(HeureParis())) end
  Publier()
  timer.Create("ArkPeche_Moment", 60, 0, Publier)
  hook.Add("ArkPeche_Moment", "ArkPeche_Paris", function() return MomentDe(HeureParis()) end)
else
  hook.Add("ArkPeche_Moment", "ArkPeche_Paris", function()
    local m = GetGlobalString("ArkPecheMoment", "")
    if m ~= "" then return m end
  end)
end

-- ---------------------------------------------------------------------------- coins de pêche signalés
-- (Slayn, 15/11/2026) Chaque village voit SON coin de pêche : « Venez pêcher ici » et la distance, petit et
-- discret, à travers la map. Il s'efface à moins de 3 m (on y est) et pendant un QTE de cuisine. Points relevés
-- au getpos de Slayn (caméra), posés au sol là où elle visait, au bord de l'eau. Kiri et Konoha ont aussi leur
-- cuisine, « Ramenez votre poisson ici » (canne en main ou 15 min après une prise), et tout le monde voit où est la
-- mer quand il a une canne en main.
P.Reperes = P.Reperes or {}
-- `faction` : seuls les ninjas de ce village le voient (absent : tout le monde).
-- `canne` : montré quand on a une canne en main ; `apresPrise` (s) : montré ce temps après un poisson pêché ;
-- les deux ensemble : l'un OU l'autre suffit. Sans aucun des deux : toujours montré.
P.Reperes.rp_arkaia_v2 = {
  -- les coins de pêche aussi, canne en main seulement (Slayn, 15/11/2026 : « pas de petits points sans canne »)
  {faction = "konoha", pos = Vector(-7170, -6777, 11227), canne = true},
  {faction = "kiri", pos = Vector(-8139, -3346, -9654), canne = true},
  -- les cuisines où ramener le poisson : canne en main, ou 15 min après une prise
  {faction = "kiri", pos = Vector(2700, -9300, -9490), texte = "Ramenez votre poisson ici", apresPrise = 900, canne = true},
  {faction = "konoha", pos = Vector(790, 4230, 10860), texte = "Ramenez votre poisson ici", apresPrise = 900, canne = true},
  -- LA MER (Slayn, 15/11/2026) : poissons de mer, pour tous, canne en main. L'oasis compte comme la mer ; devant
  -- Kiri, toute l'eau au niveau de la mer l'est aussi (sondé : 239 points sur 5 000 u, aucun lac).
  -- `glace` : vrai = montré quand l'Oasis est gelée (trous de pêche, sh_glace.lua), faux = quand elle ne l'est pas
  {pos = Vector(7000, 10100, -4490), texte = "La mer se trouve ici", canne = true, glace = false},
  {pos = Vector(11400, 7030, -4490), texte = "Pêche sous la glace", canne = true, glace = true},
  {pos = Vector(13370, 10080, -4490), texte = "Pêche sous la glace", canne = true, glace = true},
  {pos = Vector(1330, 11930, -4490), texte = "Pêche sous la glace", canne = true, glace = true},
  {pos = Vector(-8139, -3096, -9770), texte = "La mer se trouve ici", canne = true},
}
P.Reperes.rp_arkaia_actuelle = P.Reperes.rp_arkaia_v2

if CLIENT then
  local PRES, FONDU = 150, 250   -- unités : effacé sous 3 m, apparaît sur les 5 m suivants
  local derniere, tPrise = nil, nil
  hook.Add("HUDPaint", "ArkPeche_Reperes", function()
    local liste = P.Reperes[game.GetMap()]
    local lp = LocalPlayer()
    if not liste or not IsValid(lp) or not lp:Alive() or not P.Ombre or not P.IconePoisson then return end
    -- un poisson vient d'être pêché : P.Client.prise est une table neuve à chaque prise (cl_peche)
    local pr = P.Client and P.Client.prise
    if pr and pr ~= derniere then derniere, tPrise = pr, CurTime() end
    if P.QTECourant and P.QTECourant() then return end
    local fac = string.lower(lp:GetNWString("CharacterFaction", lp:GetNWString("Ark_Faction", "")))
    local canne = P.CanneActive and P.CanneActive(lp) ~= nil
    local recente = tPrise and CurTime() - tPrise
    local gele = P.LacGele and P.LacGele() or false
    for _, r in ipairs(liste) do
      local montre = (not r.apresPrise and not r.canne)
        or (r.canne and canne) or (r.apresPrise and recente and recente < r.apresPrise)
      if r.glace ~= nil and r.glace ~= gele then montre = false end
      if (not r.faction or r.faction == fac) and montre then
        local d = lp:GetPos():Distance(r.pos)
        local sc = d > PRES and r.pos:ToScreen()
        if sc and sc.visible then
          local s = ScrH() / 1080
          -- discret : jamais plus de 190 d'opacité, 110 au loin
          local a = math.Clamp((d - PRES) / FONDU, 0, 1) * Lerp(math.Clamp(d / 8000, 0, 1), 190, 110)
          local x, y = math.floor(sc.x), math.floor(sc.y)
          P.IconePoisson(x, y - 12 * s, 14 * s, Color(150, 225, 255, a))
          P.Ombre(r.texte or "Venez pêcher ici", "ArkPeche_10", x, y, Color(235, 245, 250, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
          P.Ombre(math.Round(d * 0.01905) .. " m", "ArkPeche_10", x, y + 14 * s, Color(200, 215, 225, a * 0.8),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
        end
      end
    end
  end)
end

