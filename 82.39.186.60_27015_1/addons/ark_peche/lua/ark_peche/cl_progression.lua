-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/cl_progression.lua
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

-- Progression côté client : profil, notifications de récompense, badge porté sur la poitrine, effets des cannes VIP.
local P = ARK_PECHE
local C = P.Client
local MAT = P.MAT
local ombre = P.Ombre

P.Profil = P.Profil or {xp = 0, niveau = 1, badges = {}, porte = "", dores = {}, stats = {}, total = 0, defis = {liste = {}}, cannes = {}, vip = false}
C.toasts = C.toasts or {}

net.Receive("ArkPeche_Profil", function()
  local n = net.ReadUInt(32)
  local d = util.JSONToTable(util.Decompress(net.ReadData(n)) or "") or {}
  P.Profil = d
  if IsValid(P.PanneauCarnet) then P.PanneauCarnet:Rafraichir() end
end)

local BADGEMAT = {}
function P.IconeBadge(id)
  if not BADGEMAT[id] then BADGEMAT[id] = Material("ark_peche/badges/" .. id .. ".png", "smooth mips") end
  return BADGEMAT[id]
end

local function toast(t)
  t.t0 = nil
  C.toasts[#C.toasts + 1] = t
end

net.Receive("ArkPeche_Progres", function()
  local n = net.ReadUInt(32)
  local g = util.JSONToTable(util.Decompress(net.ReadData(n)) or "") or {}
  C.gains = g
  if C.prise then C.prise.xp = g.xp end
  local delai = 1.6
  if g.niveau and g.niveauAvant and g.niveau > g.niveauAvant then
    local titre = P.Titre(g.niveau)
    toast({type = "niveau", titre = "NIVEAU " .. g.niveau, texte = titre, couleur = Color(107, 182, 255), niveau = g.niveau, attente = delai, son = "ark_peche/prise_3.wav"})
  end
  for _, b in ipairs(g.badges or {}) do
    local B = P.BadgeParId[b]
    toast({type = "badge", titre = "BADGE DÉBLOQUÉ", texte = B and B.nom or b, couleur = Color(255, 215, 106), badge = b, attente = delai, son = "ark_peche/nouvelle.wav"})
  end
  for _, d in ipairs(g.defis or {}) do
    toast({type = "defi", titre = "DÉFI RÉUSSI · +" .. d.xp .. " XP", texte = d.txt, couleur = Color(127, 216, 166), attente = delai, son = "ark_peche/ui_ouvrir.wav"})
  end
  for _, s in ipairs(g.skins or {}) do
    toast({type = "skin", titre = "DÉBLOQUÉ", texte = s, couleur = Color(194, 155, 255), attente = delai, son = "ark_peche/ui_ouvrir.wav"})
  end
end)

-- ---------------------------------------------------------------------------- notifications (haut droite)
hook.Add("HUDPaint", "ArkPeche_Toasts", function()
  if #C.toasts == 0 or C.cacherHud then return end
  local W, H = ScrW(), ScrH()
  local s = H / 1080
  local y = 48 * s
  local t = CurTime()
  local actifs = 0
  for i, x in ipairs(C.toasts) do
    if actifs >= 4 then break end
    if not x.t0 then
      x.t0 = t + (x.attente or 0) + actifs * 0.35
    end
    local d = t - x.t0
    if d >= 0 then
      if not x.joue then x.joue = true if x.son then surface.PlaySound(x.son) end end
      local a = math.Clamp(math.min(d / 0.25, (5.2 - d) / 0.4), 0, 1)
      local glisse = (1 - math.Clamp(d / 0.3, 0, 1)) ^ 2 * 60 * s
      local w, h = 460 * s, 92 * s
      local xx = W - 48 * s - w + glisse
      draw.RoundedBox(16 * s, xx, y, w, h, Color(14, 20, 28, 210 * a))
      surface.SetDrawColor(x.couleur.r, x.couleur.g, x.couleur.b, 150 * a)
      surface.DrawOutlinedRect(xx + 10 * s, y, w - 20 * s, 1, 1)
      local ix = xx + 16 * s
      if x.type == "badge" then
        surface.SetMaterial(P.IconeBadge(x.badge))
        surface.SetDrawColor(255, 255, 255, 255 * a)
        surface.DrawTexturedRect(ix, y + 12 * s, 68 * s, 68 * s)
      elseif x.type == "niveau" then
        P.Arc(ix + 34 * s, y + 46 * s, 32 * s, 5 * s, 0, 360, Color(107, 182, 255, 255 * a), 40)
        draw.SimpleText(x.niveau, "ArkPeche_24", ix + 34 * s, y + 46 * s, Color(255, 255, 255, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      else
        draw.RoundedBox(14 * s, ix, y + 12 * s, 68 * s, 68 * s, Color(x.couleur.r, x.couleur.g, x.couleur.b, 45 * a))
        surface.SetDrawColor(x.couleur.r, x.couleur.g, x.couleur.b, 255 * a)
        draw.NoTexture()
        local cx, cy = ix + 34 * s, y + 46 * s
        surface.DrawLine(cx - 12 * s, cy, cx - 3 * s, cy + 9 * s)
        surface.DrawLine(cx - 3 * s, cy + 9 * s, cx + 13 * s, cy - 9 * s)
      end
      draw.SimpleText(x.titre, "ArkPeche_10", ix + 86 * s, y + 24 * s, Color(x.couleur.r, x.couleur.g, x.couleur.b, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      draw.SimpleText(x.texte, "ArkPeche_16", ix + 86 * s, y + 46 * s, Color(255, 255, 255, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      y = y + h + 12 * s
      actifs = actifs + 1
      if d > 5.2 then x.fini = true end
    else
      actifs = actifs + 1
    end
  end
  for i = #C.toasts, 1, -1 do if C.toasts[i].fini then table.remove(C.toasts, i) end end
end)

-- ---------------------------------------------------------------------------- badge porté sur la poitrine
P.BadgePos = {avant = 7.2, cote = -4.2, haut = 3.0, echelle = 1.25}
local badgesJoueurs = {}

-- Dessiné pour chaque joueur à chaque passe : il suit les règles des cosmétiques d'Arkaïa (distance,
-- mode ULTRA, forme géante), une seule fois par vue, rien dans la passe de réfraction.
local vuBadge = setmetatable({}, {__mode = "k"})
local posBadge, angBadge = Vector(), Angle()
hook.Add("PostPlayerDraw", "ArkPeche_Badge", function(ply, flags)
  if ARK_PasseRefraction then return end
  if ARK_UneFoisParVue and ARK_UneFoisParVue(vuBadge, ply, flags) then return end   -- avant la lecture moteur (fps)
  local id = ply:GetNW2String("ArkPecheBadge", "")
  if id == "" or not ply:Alive() then return end
  local B = P.BadgeParId[id]
  if not B then return end
  if ARK_CosmeticCulled and ARK_CosmeticCulled(ply) then return end
  if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
  local m = badgesJoueurs[ply]
  local modele = "models/slayn/arkaia/arkaia_peche/arkaia_peche_badge_" .. B.forme .. ".mdl"
  if not IsValid(m) or m:GetModel() ~= modele then
    if IsValid(m) then m:Remove() end
    m = ClientsideModel(modele, RENDERGROUP_OPAQUE)
    m:SetNoDraw(true)
    badgesJoueurs[ply] = m
  end
  -- os cherché une fois par modèle de joueur (false = absent)
  local mdl = ply:GetModel()
  if ply.ArkPecheOsBusteMdl ~= mdl then
    ply.ArkPecheOsBusteMdl = mdl
    ply.ArkPecheOsBuste = ply:LookupBone("ValveBiped.Bip01_Spine2") or false
  end
  local os_ = ply.ArkPecheOsBuste
  local mat = os_ and ply:GetBoneMatrix(os_)
  if not mat then return end
  local ra = ply:GetRenderAngles()
  angBadge:SetUnpacked(0, ra.y, 0)
  local f, r = angBadge:Forward(), angBadge:Right()
  local bp = P.BadgePos
  local t = mat:GetTranslation()
  posBadge:SetUnpacked(t.x + f.x * bp.avant + r.x * bp.cote, t.y + f.y * bp.avant + r.y * bp.cote, t.z + f.z * bp.avant + r.z * bp.cote + bp.haut)
  m:SetPos(posBadge)
  angBadge:SetUnpacked(-8, ra.y, 0)
  m:SetAngles(angBadge)
  if m.ArkEch ~= bp.echelle then m:SetModelScale(bp.echelle, 0) m.ArkEch = bp.echelle end
  m:SetSkin(B.skin)
  m:DrawModel()
end)

hook.Add("EntityRemoved", "ArkPeche_BadgeNettoyage", function(e)
  if badgesJoueurs[e] then
    if IsValid(badgesJoueurs[e]) then badgesJoueurs[e]:Remove() end
    badgesJoueurs[e] = nil
  end
end)

-- ---------------------------------------------------------------------------- effets des cannes VIP (natures)
local emetteur
local function em(pos)
  if not emetteur or not emetteur:IsValid() then emetteur = ParticleEmitter(pos, false) end
  emetteur:SetPos(pos)
  return emetteur
end

local OS = {"canne_1", "canne_2", "canne_3", "canne_4", "canne_5", "canne_6"}
local function pointTige(m)
  local k = math.random(1, #OS - 1)
  local a = m:GetBonePosition(m:LookupBone(OS[k]) or 0)
  local b = m:GetBonePosition(m:LookupBone(OS[k + 1]) or 0)
  return LerpVector(math.Rand(0, 1), a, b)
end

C.arcs = C.arcs or {}
local EFFETS = {
  katon = function(e, p)
    if math.random() < 0.25 then
      local f = e:Add(MAT.lueur, p)
      if f then f:SetVelocity(Vector(0, 0, math.Rand(8, 16))) f:SetDieTime(math.Rand(0.25, 0.45)) f:SetStartAlpha(200) f:SetEndAlpha(0)
        f:SetStartSize(math.Rand(3, 5)) f:SetEndSize(1) f:SetColor(255, 110, 30) end
    end
    local x = e:Add(MAT.lueur, p)
    if x then
      x:SetVelocity(VectorRand() * 6 + Vector(0, 0, math.Rand(12, 28)))
      x:SetDieTime(math.Rand(0.5, 1.1)) x:SetStartAlpha(255) x:SetEndAlpha(0)
      x:SetStartSize(math.Rand(1.32, 2.86)) x:SetEndSize(0.2)
      x:SetColor(255, math.random(110, 170), 40) x:SetGravity(Vector(0, 0, 18))
    end
  end,
  suiton = function(e, p)
    local x = e:Add(MAT.goutte, p)
    if x then
      x:SetVelocity(VectorRand() * 3) x:SetGravity(Vector(0, 0, -260))
      x:SetDieTime(math.Rand(0.4, 0.8)) x:SetStartAlpha(230) x:SetEndAlpha(0)
      x:SetStartSize(math.Rand(0.88, 1.54)) x:SetEndSize(0.3) x:SetColor(150, 220, 255)
    end
    if math.random() < 0.15 then
      local b = e:Add(MAT.brume, p)
      if b then b:SetVelocity(VectorRand() * 6) b:SetDieTime(1.6) b:SetStartAlpha(40) b:SetEndAlpha(0) b:SetStartSize(3) b:SetEndSize(10) b:SetColor(190, 230, 255) end
    end
  end,
  futon = function(e, p)
    local x = e:Add(MAT.goutte, p)
    if x then
      local v = VectorRand() * 10
      x:SetVelocity(v + Vector(0, 0, 6)) x:SetAirResistance(20)
      x:SetDieTime(math.Rand(0.8, 1.5)) x:SetStartAlpha(220) x:SetEndAlpha(0)
      x:SetStartSize(math.Rand(1.10, 1.98)) x:SetEndSize(0.4) x:SetColor(130, 240, 170)
      x:SetRoll(math.Rand(0, 6)) x:SetRollDelta(math.Rand(-4, 4))
    end
  end,
  raiton = function(e, p, m)
    local x = e:Add(MAT.lueur, p)
    if x then
      x:SetVelocity(VectorRand() * 30) x:SetDieTime(math.Rand(0.15, 0.35)) x:SetStartAlpha(255) x:SetEndAlpha(0)
      x:SetStartSize(math.Rand(0.88, 1.98)) x:SetEndSize(0.2) x:SetColor(255, 235, 120) x:SetGravity(Vector(0, 0, -100))
    end
    if math.random() < 0.6 then
      local a, b = pointTige(m), pointTige(m)
      C.arcs[#C.arcs + 1] = {a = a, b = b, t = CurTime() + 0.09, col = m.ArkCouleurArc or Color(255, 235, 120)}
    end
  end,
  doton = function(e, p)
    local x = e:Add(MAT.goutte, p)
    if x then
      x:SetVelocity(VectorRand() * 4) x:SetGravity(Vector(0, 0, -200))
      x:SetDieTime(math.Rand(0.5, 0.9)) x:SetStartAlpha(255) x:SetEndAlpha(0)
      x:SetStartSize(math.Rand(0.66, 1.32)) x:SetEndSize(0.3) x:SetColor(255, 180, 70)
    end
    if math.random() < 0.2 then
      local b = e:Add(MAT.brume, p)
      if b then b:SetVelocity(VectorRand() * 4 - Vector(0, 0, 4)) b:SetDieTime(1.2) b:SetStartAlpha(50) b:SetEndAlpha(0) b:SetStartSize(2) b:SetEndSize(7) b:SetColor(150, 120, 90) end
    end
  end,
  sakura = function(e, p, m, ply)
    local base = (math.random() < 0.5 and IsValid(ply)) and (ply:GetPos() + Vector(math.Rand(-40, 40), math.Rand(-40, 40), math.Rand(50, 90))) or p
    local x = e:Add(MAT.goutte, base)
    if x then
      x:SetVelocity(Vector(math.Rand(-8, 8), math.Rand(-8, 8), math.Rand(-6, -2))) x:SetAirResistance(10)
      x:SetDieTime(math.Rand(1.6, 2.6)) x:SetStartAlpha(240) x:SetEndAlpha(0)
      x:SetStartSize(math.Rand(1.32, 2.20)) x:SetEndSize(0.6) x:SetColor(255, 170, 205)
      x:SetRoll(math.Rand(0, 6)) x:SetRollDelta(math.Rand(-3, 3))
    end
  end,
}
local CADENCE = {katon = 40, suiton = 26, futon = 22, raiton = 34, doton = 20, sakura = 18}

function P.EffetsCanne(w, m, canne, ply)
  if not canne.vip or not EFFETS[canne.id] then return end
  -- decor : coupe en ULTRA et au loin comme les accessoires, sauf sa propre canne (16/12/2026)
  if IsValid(ply) and ARK_CosmeticCulled and ARK_CosmeticCulled(ply) then return end
  if EyePos():DistToSqr(m:GetPos()) > 1600 * 1600 then return end
  w.ArkAccu = (w.ArkAccu or 0) + FrameTime() * CADENCE[canne.id]
  local skin = w:GetNW2Int("ArkSkin", 0)
  if canne.id == "raiton" then m.ArkCouleurArc = skin == 1 and Color(140, 215, 255) or Color(255, 235, 120) end
  while w.ArkAccu >= 1 do
    w.ArkAccu = w.ArkAccu - 1
    local p = pointTige(m)
    EFFETS[canne.id](em(p), p, m, ply)
  end
end

-- arcs électriques (dessinés avec les effets translucides)
local FIL = CreateMaterial("ark_peche_arc", "UnlitGeneric", {["$basetexture"] = "ark_peche/fx/lueur", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1"})
hook.Add("PostDrawTranslucentRenderables", "ArkPeche_Arcs", function(_, ciel)
  if ciel or #C.arcs == 0 then return end
  render.SetMaterial(FIL)
  local t = CurTime()
  for i = #C.arcs, 1, -1 do
    local a = C.arcs[i]
    if a.t < t then table.remove(C.arcs, i)
    else
      render.StartBeam(7)
      for k = 0, 6 do
        local p = LerpVector(k / 6, a.a, a.b)
        if k > 0 and k < 6 then p = p + VectorRand() * 1.4 end
        render.AddBeam(p, 1.5, k / 6, a.col)
      end
      render.EndBeam()
    end
  end
end)

-- traînée colorée du flotteur au lancer + gerbe de la nature à la prise
function P.CouleurNature(canne)
  return canne and canne.fil
end

