-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/cl_peche.lua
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

-- Pêche : client (entrées, flotteur, ligne, flexion de la canne, combat, saut du poisson, HUD en jeu).
local P = ARK_PECHE
local E = P.ETAT
local C = P.Client or {}
P.Client = C

C.etat = C.etat or E.repos
C.ondes = C.ondes or {}
C.grignotes = C.grignotes or {}


-- ---------------------------------------------------------------------------- polices / matières
local function polices()
  local s = ScrH() / 1080
  local function f(nom, police, taille, poids)
    surface.CreateFont(nom, {font = police, size = math.max(10, math.Round(taille * s * 1.35)), weight = poids or 500, extended = true, antialias = true})
  end
  f("ArkPeche_10", "Poppins SemiBold", 12, 600)
  f("ArkPeche_12", "Poppins Medium", 14, 500)
  f("ArkPeche_12b", "Poppins SemiBold", 14, 600)
  f("ArkPeche_14", "Poppins SemiBold", 16, 600)
  f("ArkPeche_16", "Poppins SemiBold", 18, 600)
  f("ArkPeche_20", "Poppins SemiBold", 22, 600)
  f("ArkPeche_24", "Poppins Black", 26, 800)
  f("ArkPeche_30", "Poppins Black", 32, 800)
  f("ArkPeche_40", "Poppins Black", 44, 900)
  f("ArkPeche_64", "Poppins Black", 66, 900)
  f("ArkPeche_80", "Poppins Black", 80, 900)
  f("ArkPeche_Ex", "Poppins Black", 104, 900)
end
polices()
hook.Add("OnScreenSizeChanged", "ArkPeche_Polices", polices)

local MAT = {
  onde = Material("ark_peche/fx/onde"),
  goutte = Material("ark_peche/fx/goutte"),
  lueur = Material("ark_peche/fx/lueur"),
  brume = Material("ark_peche/fx/brume"),
  ecume = Material("ark_peche/fx/ecume"),
  gerbe = Material("ark_peche/fx/gerbe"),
  halo = Material("ark_peche/ui/halo.png", "smooth"),
  disque = Material("ark_peche/ui/disque.png", "smooth"),
  flou = Material("pp/blurscreen"),
}
P.MAT = MAT
local FIL = CreateMaterial("ark_peche_fil_v2", "UnlitGeneric", {
  ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1",
})

-- ---------------------------------------------------------------------------- utilitaires
local function canneActive(ply)
  ply = ply or LocalPlayer()
  if not IsValid(ply) then return nil end
  local w = ply:GetActiveWeapon()
  if not IsValid(w) or not w.ArkCanne then return nil end
  return P.CanneParId[w.ArkCanne], w
end
P.CanneActive = canneActive

local function son(chemin, pos, niveau, ton, vol)
  sound.Play(chemin, pos or LocalPlayer():GetPos(), niveau or 70, ton or 100, vol or 1)
end
P.Son = son

local OMBRE = Color(0, 0, 0)
function P.Ombre(txt, police, x, y, col, ax, ay, o)
  o = o or 2
  OMBRE.a = col.a * 0.55
  draw.SimpleText(txt, police, x + 1, y + o, OMBRE, ax, ay)
  draw.SimpleText(txt, police, x, y, col, ax, ay)
end
local ombre = P.Ombre

local QUAD = {{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}}
local function arc(cx, cy, r, ep, a0, a1, col, seg)
  seg = seg or 48
  surface.SetDrawColor(col)
  draw.NoTexture()
  for i = 0, seg - 1 do
    local t0 = math.rad(a0 + (a1 - a0) * i / seg)
    local t1 = math.rad(a0 + (a1 - a0) * (i + 1) / seg)
    local c0, s0, c1, s1 = math.cos(t0), math.sin(t0), math.cos(t1), math.sin(t1)
    QUAD[1].x, QUAD[1].y = cx + c0 * r, cy + s0 * r
    QUAD[2].x, QUAD[2].y = cx + c1 * r, cy + s1 * r
    QUAD[3].x, QUAD[3].y = cx + c1 * (r - ep), cy + s1 * (r - ep)
    QUAD[4].x, QUAD[4].y = cx + c0 * (r - ep), cy + s0 * (r - ep)
    surface.DrawPoly(QUAD)
  end
end
P.Arc = arc

local function rondRect(x, y, w, h, col)
  draw.RoundedBox(math.floor(h / 2), x, y, w, h, col)
end

-- ---------------------------------------------------------------------------- canne dans la main
P.MainPos = P.MainPos or Vector(3.6, -1.3, 0.2)

local function modeleCanne(w, canne)
  if not IsValid(w.ArkModele) or w.ArkModele:GetModel() ~= canne.modele then
    if IsValid(w.ArkModele) then w.ArkModele:Remove() end
    w.ArkModele = ClientsideModel(canne.modele, RENDERGROUP_OPAQUE)
    w.ArkModele:SetNoDraw(true)
  end
  return w.ArkModele
end

local OS_TIGE = {"canne_1", "canne_2", "canne_3", "canne_4", "canne_5", "canne_6"}

-- inclinaison de la canne (négatif = vers le haut) selon l'état, avec le geste du lancer
function P.TangageCanne(ply, w)
  local etat = (ply == LocalPlayer()) and C.etat or ply:GetNW2Int("ArkPecheEtat")
  local base = -34
  if etat == E.attente or etat == E.vol then base = -28 end
  if etat == E.touche then base = -48 end
  if etat == E.combat then base = -40 + ((ply == LocalPlayer() and C.jeu) and (C.jeu.tension - 0.5) * 14 or 0) end
  if ply == LocalPlayer() and C.charge then base = -34 - C.charge * 44 end
  local tl = (ply == LocalPlayer()) and C.tLancer
  if tl then
    local d = CurTime() - tl
    if d < 0.12 then base = Lerp(d / 0.12, base, -84)
    elseif d < 0.34 then base = Lerp((d - 0.12) / 0.22, -84, -6)
    elseif d < 0.8 then base = Lerp((d - 0.34) / 0.46, -6, base)
    else C.tLancer = nil end
  end
  return base
end

-- Dessin de la canne en main : appelé à CHAQUE passe de rendu (vue, reflets, ombres…).
--   · numéros d'os et attache cherchés une fois (gardés sur le joueur / le modèle, false = absent) ;
--   · lissage, flexion, moulinet et effets avancent UNE fois par image (FrameNumber), sinon ils
--     tournaient 4 à 8 fois trop vite en foule ou près de l'eau ;
--   · au-delà de 2000 u : canne immobile, ni flexion ni effets ; rien dans la passe de réfraction.
local DIST_ANIM2 = 2000 * 2000
local AXE_FLEX = Angle(0, 0, 1)
local angTravail, angMoulinet = Angle(), Angle()

local function osDe(ent, cle, nom)
  local t = ent[cle]
  if t == nil then
    t = ent:LookupBone(nom) or false
    ent[cle] = t
  end
  return t or nil
end

function P.DessinerCanne(w)
  if ARK_PasseRefraction then return end
  local ply = w:GetOwner()
  local canne = P.CanneParId[w.ArkCanne]
  if not canne then return end
  local m = modeleCanne(w, canne)
  local pos, ang
  local nouvelleImage = w.ArkImg ~= FrameNumber()
  local proche = IsValid(ply) and ply:GetPos():DistToSqr(EyePos()) < DIST_ANIM2
  if IsValid(ply) then
    local mdl = ply:GetModel()
    if ply.ArkPecheOsMainMdl ~= mdl then ply.ArkPecheOsMainMdl = mdl ply.ArkPecheOsMain = nil end
    local b = osDe(ply, "ArkPecheOsMain", "ValveBiped.Bip01_R_Hand")
    local mat = b and ply:GetBoneMatrix(b)
    if mat then
      pos = LocalToWorld(P.MainPos, angle_zero, mat:GetTranslation(), mat:GetAngles())
      if nouvelleImage or not w.ArkAng then
        angTravail:SetUnpacked(P.TangageCanne(ply, w), ply:EyeAngles().y + 6, 0)
        if w.ArkAng then
          w.ArkAng = LerpAngle(math.min(1, FrameTime() * 14), w.ArkAng, angTravail)
        else
          w.ArkAng = Angle(angTravail)
        end
      end
      ang = w.ArkAng
    end
  end
  if not pos then pos, ang = w:GetPos(), w:GetAngles() end
  m:SetPos(pos)
  m:SetAngles(ang)
  if nouvelleImage then
    w.ArkImg = FrameNumber()
    m:SetSkin(w:GetNW2Int("ArkSkin", 0))
    if proche then
      -- flexion : tension (0..1) courbe la tige vers le flotteur
      local tension = (ply == LocalPlayer()) and (C.flexion or 0) or (IsValid(ply) and ply:GetNW2Int("ArkPecheEtat") == E.combat and 0.6 or 0.1)
      w.ArkFlex = Lerp(FrameTime() * 6, w.ArkFlex or 0, tension)
      if not m.ArkOsTige then
        m.ArkOsTige = {}
        for i, nom in ipairs(OS_TIGE) do m.ArkOsTige[i] = m:LookupBone(nom) or false end
      end
      for i, id in ipairs(m.ArkOsTige) do
        if id then m:ManipulateBoneAngles(id, AXE_FLEX * (w.ArkFlex * (2 + i * 1.6))) end
      end
      local mo = osDe(m, "ArkOsMoulinet", "canne_moulinet")
      if mo then
        w.ArkMoulinet = (w.ArkMoulinet or 0) + FrameTime() * ((ply == LocalPlayer() and C.mouline) and 900 or 0)
        local mod = P.CannesModeles and P.CannesModeles[canne.id]
        if mod and mod.axe == "x" then angMoulinet:SetUnpacked(w.ArkMoulinet % 360, 0, 0)
        else angMoulinet:SetUnpacked(0, 0, w.ArkMoulinet % 360) end
        m:ManipulateBoneAngles(mo, angMoulinet)
      end
    end
  end
  m:SetupBones()
  m:DrawModel()
  if m.ArkAttBout == nil then m.ArkAttBout = m:LookupAttachment("bout") or 0 end
  local att = m.ArkAttBout > 0 and m:GetAttachment(m.ArkAttBout)
  w.ArkBout = att and att.Pos or (pos + ang:Forward() * 70)
  if nouvelleImage and proche and P.EffetsCanne then P.EffetsCanne(w, m, canne, ply) end
end

-- ---------------------------------------------------------------------------- réseau
net.Receive("ArkPeche_Etat", function()
  local e = net.ReadUInt(4)
  local avant = C.etat
  C.etat = e
  C.tEtat = CurTime()
  local ply = LocalPlayer()
  if e == E.vol then
    C.cible = net.ReadVector()
    C.dureeVol = net.ReadFloat()
    C.eau = net.ReadString()
    C.depart = C.boutDepart or ply:EyePos()
    C.grignotes = {}
  elseif e == E.rate then
    C.cible = net.ReadVector()
    C.dureeVol = net.ReadFloat()
    C.depart = C.boutDepart or ply:EyePos()
  elseif e == E.attente then
    P.Plouf(C.cible, 0.7)
  elseif e == E.touche then
    C.fenetre = net.ReadFloat()
    son("ark_peche/touche.wav", C.cible, 75, 100, 1)
    son("ambient/water/water_splash" .. math.random(1, 3) .. ".wav", C.cible, 70, 120, 0.6)
    P.Gerbe(C.cible, 0.6)
    C.ferre = false
  elseif e == E.combat then
    local R = net.ReadUInt(3)
    local prm = {diff = net.ReadFloat(), zone = net.ReadFloat(), gain = net.ReadFloat(), perte = net.ReadFloat(),
      vitesse = net.ReadFloat(), depart = net.ReadFloat(), graine = net.ReadUInt(21)}
    P.DebutCombat(R, prm)
  elseif e == E.echappe then
    P.FinCombat()
    son("ark_peche/echappe.wav", ply:GetPos(), 60, 100, 0.8)
    C.message = {txt = "Il s'est échappé…", t = CurTime()}
  elseif e == E.repos then
    P.FinCombat()
    C.cible = nil
  end
  if e == E.rate then C.message = {txt = "Pas d'eau ici", t = CurTime() + 0.6} end
end)

net.Receive("ArkPeche_Grignote", function()
  if C.etat ~= E.attente then return end
  C.grignotes[#C.grignotes + 1] = CurTime()
  son("ark_peche/grignote.wav", C.cible, 65, math.random(95, 110), 0.7)
  P.Onde(C.cible, 10, 0.9)
end)

-- ---------------------------------------------------------------------------- effets d'eau
function P.Onde(pos, taille, duree, alpha)
  if not pos then return end
  C.ondes[#C.ondes + 1] = {pos = Vector(pos.x, pos.y, pos.z + 0.4), t0 = CurTime(), taille = taille, duree = duree or 1.2, a = alpha or 200}
end

local emetteur
local function em(pos)
  if not emetteur or not emetteur:IsValid() then emetteur = ParticleEmitter(pos, false) end
  emetteur:SetPos(pos)
  return emetteur
end

function P.Gouttes(pos, n, force, taille)
  local e = em(pos)
  for i = 1, n do
    local p = e:Add(MAT.goutte, pos + VectorRand() * 2)
    if p then
      local v = VectorRand() * force * 0.45
      v.z = math.Rand(0.55, 1.15) * force
      p:SetVelocity(v)
      p:SetGravity(Vector(0, 0, -520))
      p:SetDieTime(math.Rand(0.55, 1.05))
      p:SetStartAlpha(235) p:SetEndAlpha(0)
      local s = math.Rand(0.35, 0.9) * (taille or 1)
      p:SetStartSize(s) p:SetEndSize(s * 0.6)
      p:SetColor(235, 245, 255)
      p:SetAirResistance(12)
    end
  end
end

function P.Gerbe(pos, force)
  if not pos then return end
  force = force or 1
  local e = em(pos)
  for i = 1, math.Round(3 + force * 4) do
    local p = e:Add(MAT.gerbe, pos + Vector(math.Rand(-3, 3), math.Rand(-3, 3), 4 + force * 6))
    if p then
      p:SetVelocity(Vector(0, 0, math.Rand(30, 70) * force))
      p:SetGravity(Vector(0, 0, -260))
      p:SetDieTime(math.Rand(0.35, 0.6) + force * 0.2)
      p:SetStartAlpha(220) p:SetEndAlpha(0)
      p:SetStartSize(6 + force * 9) p:SetEndSize(10 + force * 15)
      p:SetRoll(math.Rand(-0.3, 0.3))
      p:SetColor(240, 248, 255)
    end
  end
  for i = 1, math.Round(2 + force * 3) do
    local p = e:Add(MAT.brume, pos + VectorRand() * 4 + Vector(0, 0, 3))
    if p then
      p:SetVelocity(VectorRand() * 20 * force + Vector(0, 0, 12))
      p:SetDieTime(math.Rand(0.8, 1.4))
      p:SetStartAlpha(110) p:SetEndAlpha(0)
      p:SetStartSize(8 + force * 10) p:SetEndSize(20 + force * 26)
      p:SetColor(235, 242, 248)
      p:SetAirResistance(40)
    end
  end
  P.Gouttes(pos + Vector(0, 0, 2), math.Round(14 + force * 26), 70 + force * 120, 0.8 + force * 0.6)
  P.Onde(pos, 14 + force * 20, 1.4)
  P.Onde(pos, 8 + force * 12, 1.0)
  local ed = EffectData()
  ed:SetOrigin(pos)
  ed:SetScale(2 + force * 4)
  ed:SetFlags(0)
  util.Effect("watersplash", ed)
end

function P.Plouf(pos, force)
  if not pos then return end
  son("ark_peche/plouf.wav", pos, 70, math.random(95, 108), 0.9)
  P.Gouttes(pos, 10, 55, 0.7)
  P.Onde(pos, 12, 1.3)
  P.Onde(pos, 6, 0.9)
end

-- ---------------------------------------------------------------------------- flotteur
local function flotteur()
  if not IsValid(C.flotteur) then
    C.flotteur = ClientsideModel(P.Flotteur, RENDERGROUP_OPAQUE)
    C.flotteur:SetNoDraw(true)
  end
  return C.flotteur
end

local function hauteurEau(pos)
  return pos.z
end

-- position du flotteur selon l'état ; renvoie pos, enfoncement
function P.PosFlotteur()
  local t = CurTime()
  if not C.cible then return nil end
  local e = C.etat
  if e == E.vol or e == E.rate then
    local k = math.Clamp((t - C.tEtat) / C.dureeVol, 0, 1)
    local a, b = C.depart, C.cible
    local h = a:Distance(b) * 0.22 + 30
    local p = LerpVector(k, a, b)
    p.z = p.z + math.sin(k * math.pi) * h
    if e == E.rate and k >= 1 then return b + Vector(0, 0, 1.3), 0 end
    return p, 0
  end
  local base = C.cible
  local bob = math.sin(t * 2.2) * 0.25 + math.sin(t * 3.7) * 0.1
  local enf = 0
  if e == E.attente then
    for _, g in ipairs(C.grignotes) do
      local d = t - g
      if d > 0 and d < 0.5 then enf = enf + math.sin(d / 0.5 * math.pi) * 1.4 end
    end
  elseif e == E.touche then
    local d = t - C.tEtat
    enf = 3.2 + math.sin(t * 30) * 0.4
    base = base + Vector(math.sin(t * 13) * 0.8, math.cos(t * 11) * 0.8, 0)
  elseif e == E.combat and C.jeu then
    local G = C.jeu
    local ply = LocalPlayer()
    local vers = (ply:GetPos() - C.cible):GetNormalized()
    vers.z = 0
    local cote = vers:Cross(Vector(0, 0, 1))
    local rapproche = math.Clamp(G.p, 0, 1) * 0.55
    base = C.cible + vers * C.cible:Distance(ply:GetPos()) * rapproche * 0.6 + cote * (G.f - 0.5) * 70
    base.z = C.cible.z
    enf = 2 + math.sin(t * 16) * 0.8
  elseif e == E.echappe or e == E.prise then
    local k = math.Clamp((t - C.tEtat) / 0.45, 0, 1)
    local bout = C.bout or LocalPlayer():EyePos()
    local p = LerpVector(k * k, C.posFinale or base, bout)
    p.z = p.z + math.sin(k * math.pi) * 20
    return p, 0
  end
  C.posFinale = base
  return base + Vector(0, 0, 1.25 + bob - enf), enf
end

-- ---------------------------------------------------------------------------- combat (mini-jeu)
local function lcg(g)
  local s = g
  return function(a, b)
    s = (s * 1103515245 + 12345) % 2147483648
    local r = s / 2147483648
    if a then return a + (b - a) * r end
    return r
  end
end

function P.DebutCombat(rarete, prm)
  C.jeu = {rarete = rarete, prm = prm, z = 0.5, v = 0, f = 0.5, ft = 0.5, fv = 0, p = prm.depart, tension = 0.3,
    t = 0, prochain = 0.6, rnd = lcg(prm.graine), fin = false, dedans = false}
  C.sonMoulinet = C.sonMoulinet or CreateSound(LocalPlayer(), "ark_peche/moulinet.wav")
  C.sonTension = C.sonTension or CreateSound(LocalPlayer(), "ark_peche/tension.wav")
  C.sonTension:PlayEx(0.2, 100)
end

function P.FinCombat()
  C.jeu = nil
  C.mouline = false
  if C.sonMoulinet then C.sonMoulinet:Stop() end
  if C.sonTension then C.sonTension:Stop() end
end

-- MODE CLIC RAPIDE (Slayn, 15/11/2026 : « le QTE est un peu compliqué », puis « il faut trop cliquer ») : chaque
-- clic gauche mouline (la jauge monte de P.GainClic), le poisson tire sans arrêt (elle redescend de P.Reprise par
-- seconde, plus vite pour un poisson rare) ; 6 à 10 clics suffisent. Plus rien à viser : la zone suit le poisson.
-- P.CLICS_MAX clics par seconde au plus : même un auto-clic ne finit pas avant la durée minimale du serveur
-- (sh_config, P.DureeMiniCombat).
local CLIC_MIN = 1 / (P.CLICS_MAX or 6)
local function simulerCombat(dt, clics)
  local G = C.jeu
  if not G or G.fin then return end
  local prm = G.prm
  G.t = G.t + dt
  if clics > 0 then G.dernierClic = G.t end
  -- poisson
  G.prochain = G.prochain - dt
  if G.prochain <= 0 then
    local saut = G.rnd() < prm.diff * 0.45
    if saut then G.ft = G.rnd() < 0.5 and G.rnd(0.03, 0.25) or G.rnd(0.75, 0.97)
    else G.ft = math.Clamp(G.f + G.rnd(-0.35, 0.35), 0.04, 0.96) end
    G.prochain = G.rnd(0.35, 1.5 - prm.diff * 0.8)
    G.vmax = prm.vitesse * (saut and 1.6 or G.rnd(0.5, 1.1))
  end
  local d = G.ft - G.f
  G.fv = Lerp(dt * 5, G.fv, math.Clamp(d * 6, -1, 1) * (G.vmax or prm.vitesse))
  G.f = math.Clamp(G.f + G.fv * dt + math.sin(G.t * 9) * 0.0015 * prm.diff, 0.02, 0.98)
  -- la zone suit le poisson ; elle s'allume tant qu'on mouline
  G.z = math.Clamp(G.f, prm.zone / 2, 1 - prm.zone / 2)
  G.dedans = G.t - (G.dernierClic or -9) < 0.35
  -- progression : chaque clic monte la jauge, le poisson la fait redescendre (sh_config)
  G.p = G.p + clics * P.GainClic(prm) - P.Reprise(prm) * dt
  G.tension = Lerp(dt * 3, G.tension, G.dedans and 0.35 or 0.9)
  if G.p >= 1 then
    G.fin = true
    net.Start("ArkPeche_Fin") net.WriteBool(true) net.SendToServer()
  elseif G.p <= 0 then
    G.fin = true
    net.Start("ArkPeche_Fin") net.WriteBool(false) net.SendToServer()
  end
end

-- ---------------------------------------------------------------------------- entrées
function P.Lancer(puissance)
  local ply = LocalPlayer()
  C.boutDepart = C.bout
  C.tLancer = CurTime()
  net.Start("ArkPeche_Lancer") net.WriteFloat(puissance) net.SendToServer()
  ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, true)
  son("ark_peche/lancer.wav", ply:GetPos(), 70, math.random(96, 104), 0.9)
  son("weapons/iceaxe/iceaxe_swing1.wav", ply:GetPos(), 65, 80, 0.5)
  C.charge = nil
end

--- Vrai si le serveur écoute la pêche (il peut être en veille alors que ce client a le contenu).
function P.ServeurPret()
  return util.NetworkStringToID("ArkPeche_Lancer") ~= 0
end

local avantG, avantD = false, false
local PAS = 1 / 60   -- combat simulé à pas fixe : même difficulté à 30 ou 300 i/s
hook.Add("Think", "ArkPeche_Entrees", function()
  local ply = LocalPlayer()
  if not IsValid(ply) then return end
  local canne, w = canneActive(ply)
  if canne and not P.ServeurPret() then canne = nil end
  if not canne then
    -- sans canne : rien à lire ; on oublie les boutons pour ne pas lancer au retour de la canne
    if C.charge then C.charge = nil end
    avantG, avantD = true, true
    if C.sonMoulinet and C.sonMoulinet:IsPlaying() then C.sonMoulinet:Stop() end
    return
  end
  local libre = not vgui.CursorVisible() and not gui.IsGameUIVisible() and not ply:IsTyping()
  local g = libre and input.IsMouseDown(MOUSE_LEFT)
  local d = libre and input.IsMouseDown(MOUSE_RIGHT)
  local dt = FrameTime()
  if IsValid(w) and w.ArkBout then C.bout = w.ArkBout end
  local e = C.etat
  -- lancer : charge en aller-retour
  if e == E.repos and not C.prise then
    if g and not avantG then C.charge = 0 C.tCharge = CurTime() end
    if g and C.charge then
      local k = (CurTime() - C.tCharge) * 0.85
      C.charge = 1 - math.abs((k % 2) - 1)
    end
    if not g and avantG and C.charge then
      P.Lancer(C.charge)
    end
    -- clic droit au repos, canne en main : le carnet (R reste à la charge du chakra)
    if d and not avantD and not C.charge and (C.tCarnet or 0) < CurTime() then
      C.tCarnet = CurTime() + 0.8
      if P.OuvrirCarnet then P.OuvrirCarnet() end
    end
  else
    C.charge = nil
  end
  if e == E.touche and g and not avantG and not C.ferre then
    C.ferre = true
    net.Start("ArkPeche_Ferrer") net.SendToServer()
    ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE, true)
  end
  if d and not avantD and (e == E.attente or e == E.vol or e == E.combat or e == E.touche) then
    net.Start("ArkPeche_Remonter") net.SendToServer()
  end
  -- combat : un clic (front d'appui) mouline, 8 par seconde au plus ; gardé jusqu'au prochain pas simulé
  if e == E.combat and C.jeu then
    if g and not avantG and CurTime() - (C.tClic or 0) >= CLIC_MIN then
      C.tClic = CurTime()
      C.clics = (C.clics or 0) + 1
    end
    C.accu = math.min((C.accu or 0) + dt, 0.25)
    while C.accu >= PAS do
      simulerCombat(PAS, C.clics or 0)
      C.clics = 0
      C.accu = C.accu - PAS
    end
    local tient = C.jeu.dedans
    C.mouline = tient
    if C.sonMoulinet then
      if tient then
        if not C.sonMoulinet:IsPlaying() then C.sonMoulinet:PlayEx(0.18, 100) end   -- 0,55 : trop fort (Slayn)
        C.sonMoulinet:ChangePitch(100, 0.1)
      else
        C.sonMoulinet:Stop()
      end
    end
    if C.sonTension then C.sonTension:ChangeVolume(0.08 + C.jeu.tension * 0.4, 0.1) C.sonTension:ChangePitch(90 + C.jeu.tension * 25, 0.1) end
    C.flexion = 0.35 + C.jeu.tension * 0.65
    -- éclaboussures du poisson qui se débat
    C.tEclab = (C.tEclab or 0) - dt
    if C.tEclab <= 0 then
      local pos = P.PosFlotteur()
      if pos then
        P.Gouttes(pos, 4 + math.Round(C.jeu.tension * 6), 40 + C.jeu.tension * 60, 0.7)
        P.Onde(pos, 6 + C.jeu.tension * 8, 0.8, 150)
        if math.random() < 0.25 then son("ambient/water/rain_drip" .. math.random(1, 4) .. ".wav", pos, 60, math.random(90, 130), 0.5) end
      end
      C.tEclab = math.Rand(0.12, 0.28)
    end
  else
    C.accu = 0
    C.clics = 0
    local cible = (e == E.attente and 0.05) or (e == E.touche and 0.55) or 0
    C.flexion = Lerp(dt * 5, C.flexion or 0, cible)
  end
  avantG, avantD = g, d
end)

-- La caméra d'épaule de la pêche est retirée : un second CalcView se bat avec celui d'Arkaïa
-- (le gagnant change d'un client à l'autre) et forçait la 3e personne même en vue à la 1re personne.
function P.VueActive()
  return canneActive() ~= nil and LocalPlayer():Alive()
end

-- ---------------------------------------------------------------------------- dessin 3D : ligne, flotteur, ondes, repère de visée
local ptLigne = Vector()
local function dessinerLigne(a, b, mou, col, vibration)
  local n = 24
  local dist = a:Distance(b)
  local sag = dist * mou
  local oeil = EyePos()
  local tc = CurTime() * 55
  render.SetMaterial(FIL)
  render.StartBeam(n + 1)
  for i = 0, n do
    local k = i / n
    local cloche = math.sin(k * math.pi)
    ptLigne:SetUnpacked(a.x + (b.x - a.x) * k, a.y + (b.y - a.y) * k, a.z + (b.z - a.z) * k - cloche * sag)
    if vibration and vibration > 0 then ptLigne.z = ptLigne.z + cloche * math.sin(tc + k * 9) * vibration end
    local larg = math.max(0.12, oeil:Distance(ptLigne) * 0.0011)
    render.AddBeam(ptLigne, larg, k, col)
  end
  render.EndBeam()
end
P.DessinerLigne = dessinerLigne

-- les autres joueurs qui pêchent (ligne + flotteur à dessiner), tenus à jour par leur état réseau
local PECHEURS = P.Pecheurs or {}   -- gardé dans P : un rechargement du fichier ne perd pas qui pêche
P.Pecheurs = PECHEURS
hook.Add("EntityNetworkedVarChanged", "ArkPeche_Pecheurs", function(ent, nom, _, val)
  if nom ~= "ArkPecheEtat" or not IsValid(ent) or not ent:IsPlayer() then return end
  PECHEURS[ent] = (val >= E.attente and val <= E.combat) or nil
end)
hook.Add("EntityRemoved", "ArkPeche_Pecheurs", function(ent) PECHEURS[ent] = nil end)

local COL_VISEE_EAU, COL_VISEE_SOL = Color(200, 240, 255, 220), Color(255, 110, 90, 200)
local COL_FIL, COL_FIL_AUTRE, COL_LUEUR_BRUME = Color(235, 240, 245, 210), Color(235, 240, 245, 190), Color(120, 200, 255, 160)
local COL_ONDE = Color(255, 255, 255)
local HAUT = Vector(0, 0, 1)
local angFlotteur, posTmp = Angle(), Vector()
local viseeT, viseeEau, viseeSol = 0

hook.Add("PostDrawTranslucentRenderables", "ArkPeche_3D", function(prof, ciel)
  if prof or ciel or ARK_KIRI_RENDU then return end   -- ARK_KIRI_RENDU : salle du ciel de Kiri (fps)
  local ply = LocalPlayer()
  local canne, w = canneActive(ply)
  -- rien à dessiner : on sort avant tout appel de rendu
  if #C.ondes == 0 and #C.sauts == 0 and not (canne and (C.charge or C.cible)) and next(PECHEURS) == nil then return end
  local t = CurTime()
  -- ondes
  render.SetMaterial(MAT.onde)
  for i = #C.ondes, 1, -1 do
    local o = C.ondes[i]
    local k = (t - o.t0) / o.duree
    if k >= 1 then table.remove(C.ondes, i)
    else
      local s = o.taille * (0.3 + k * 1.7)
      COL_ONDE.a = o.a * (1 - k) ^ 1.5
      render.DrawQuadEasy(o.pos, HAUT, s, s, COL_ONDE, 0)
    end
  end
  -- repère de visée pendant la charge (eau cherchée 10 fois par seconde, pas à chaque image)
  if canne and C.charge then
    if t >= viseeT then
      viseeT = t + 0.1
      local dist = Lerp(C.charge, P.DistanceMin, P.DistanceMax(canne))
      local cible = ply:EyePos() + Angle(0, ply:EyeAngles().y, 0):Forward() * dist
      viseeEau, viseeSol = (P.ViserEau or P.TrouverEau)(ply:EyePos(), cible)
    end
    local pos = viseeEau or viseeSol
    if pos then
      local col = viseeEau and COL_VISEE_EAU or COL_VISEE_SOL
      local s = 18 + math.sin(t * 6) * 2
      posTmp:SetUnpacked(pos.x, pos.y, pos.z + 0.6)
      render.SetMaterial(MAT.onde)
      render.DrawQuadEasy(posTmp, HAUT, s, s, col, 0)
      render.DrawQuadEasy(posTmp, HAUT, s * 0.45, s * 0.45, col, 0)
    end
  end
  -- ligne + flotteur du joueur local
  if canne and C.cible and C.etat ~= E.repos then
    local fp = P.PosFlotteur()
    local bout = C.bout
    if fp and bout then
      local mou = (C.etat == E.attente and 0.05) or (C.etat == E.vol and 0.0) or (C.etat == E.combat and 0.004) or 0.02
      if canne.fil and not canne.filCol then canne.filCol = Color(canne.fil.r, canne.fil.g, canne.fil.b, 235) end
      posTmp:SetUnpacked(fp.x, fp.y, fp.z + 3)
      dessinerLigne(bout, posTmp, mou, canne.filCol or COL_FIL, C.etat == E.combat and 0.25 or 0)
      if canne.fil and C.etat == E.vol then
        local e2 = em(fp)
        local x = e2:Add(MAT.lueur, fp)
        if x then x:SetDieTime(0.5) x:SetStartAlpha(220) x:SetEndAlpha(0) x:SetStartSize(1.6) x:SetEndSize(0.2) x:SetColor(canne.fil.r, canne.fil.g, canne.fil.b) end
      end
      local f = flotteur()
      f:SetSkin(canne.flotteur or 0)
      f:SetPos(fp)
      if C.etat == E.combat or C.etat == E.touche then angFlotteur:SetUnpacked(math.sin(t * 9) * 18, 0, math.cos(t * 7) * 14)
      else angFlotteur:SetUnpacked(math.sin(t * 1.3) * 4, 0, math.cos(t * 1.1) * 4) end
      f:SetAngles(angFlotteur)
      f:DrawModel()
      if canne.id == "brume" then
        render.SetMaterial(MAT.lueur)
        posTmp:SetUnpacked(fp.x, fp.y, fp.z + 3)
        render.DrawSprite(posTmp, 9, 9, COL_LUEUR_BRUME)
      end
    end
  end
  -- autres joueurs qui pêchent
  for autre in pairs(PECHEURS) do
    if IsValid(autre) and autre ~= ply then
      local aw = autre:GetActiveWeapon()
      local fpos = autre:GetNW2Vector("ArkPecheFlotteur")
      if IsValid(aw) and aw.ArkBout and fpos and fpos ~= vector_origin and autre:GetPos():DistToSqr(ply:GetPos()) < 4000 * 4000 then
        local z = fpos.z + 1.2 + math.sin(t * 2.2 + autre:EntIndex()) * 0.25
        posTmp:SetUnpacked(fpos.x, fpos.y, z + 3)
        dessinerLigne(aw.ArkBout, posTmp, 0.04, COL_FIL_AUTRE)
        posTmp:SetUnpacked(fpos.x, fpos.y, z)
        local f = flotteur()
        f:SetPos(posTmp)
        f:SetAngles(angle_zero)
        f:DrawModel()
      end
    end
  end
  -- poissons qui jaillissent
  if P.DessinerSauts then P.DessinerSauts() end
end)

-- ---------------------------------------------------------------------------- saut du poisson à la prise
C.sauts = C.sauts or {}

function P.Saut(espece, cm, depart, arrivee, duree, local_, dore)
  local e = P.ParId[espece]
  if not e then return end
  local m = ClientsideModel(e.modele, RENDERGROUP_OPAQUE)
  m:SetNoDraw(true)
  m:SetSkin(dore and 1 or 0)
  local ech = math.Clamp(cm / e.cm_ref, 0.5, 2.2)
  m:SetModelScale(ech, 0)
  m:ResetSequence(m:LookupSequence("debat"))
  local s = {m = m, e = e, a = depart - Vector(0, 0, 6), b = arrivee, t0 = CurTime(), d = duree or 1.25, h = 46 + ech * 18,
    local_ = local_, trace = 0, dore = dore}
  C.sauts[#C.sauts + 1] = s
  son("ark_peche/saut.wav", depart, 72, 100, 0.8)
  son("ambient/water/water_splash" .. math.random(1, 3) .. ".wav", depart, 78, 95, 1)
  timer.Simple(0.05, function() P.Gerbe(depart, 1.3) end)
  return s
end

function P.DessinerSauts()
  local t = CurTime()
  for i = #C.sauts, 1, -1 do
    local s = C.sauts[i]
    local k = (t - s.t0) / s.d
    if k >= 1 or not IsValid(s.m) then
      if IsValid(s.m) then s.m:Remove() end
      if s.fin then s.fin() end
      table.remove(C.sauts, i)
    else
      local kk = 1 - (1 - k) ^ 1.6
      local p = LerpVector(kk, s.a, s.b)
      p.z = p.z + math.sin(k * math.pi) * s.h
      local p2 = LerpVector(math.min(1, kk + 0.02), s.a, s.b)
      p2.z = p2.z + math.sin(math.min(1, k + 0.02) * math.pi) * s.h
      local dir = (p2 - p):GetNormalized()
      local ang = dir:Angle()
      ang.r = math.sin(t * 22) * 25
      s.m:SetPos(p)
      s.m:SetAngles(ang)
      s.m:SetCycle((t * 2.2) % 1)
      s.m:SetupBones()
      s.m:DrawModel()
      s.trace = s.trace - FrameTime()
      if s.trace <= 0 then
        P.Gouttes(p, 3, 25, 0.8)
        if s.dore then
          local x = em(p):Add(MAT.lueur, p + VectorRand() * 4)
          if x then x:SetDieTime(0.8) x:SetStartAlpha(255) x:SetEndAlpha(0) x:SetStartSize(2.2) x:SetEndSize(0) x:SetColor(255, 215, 110) x:SetVelocity(VectorRand() * 10) end
        end
        s.trace = 0.03
      end
    end
  end
end

net.Receive("ArkPeche_Prise", function()
  local id = net.ReadString()
  local cm, kg = net.ReadFloat(), net.ReadFloat()
  local nouveau, record = net.ReadBool(), net.ReadBool()
  local n = net.ReadUInt(16)
  local dore = net.ReadBool()
  local ply = LocalPlayer()
  local depart = C.posFinale or C.cible or ply:GetPos()
  local arrivee = (C.bout or ply:EyePos()) + Vector(0, 0, -8) - Angle(0, ply:EyeAngles().y, 0):Forward() * 10
  P.FinCombat()
  C.etat = E.prise
  C.tEtat = CurTime()
  C.prise = {id = id, cm = cm, kg = kg, nouveau = nouveau, record = record, n = n, t = CurTime() + 1.15, dore = dore}
  P.Saut(id, cm, depart, arrivee, 1.25, true, dore)
  local canne = canneActive()
  if canne and canne.fil then
    local e2 = em(depart)
    for i = 1, 40 do
      local x = e2:Add(MAT.lueur, depart + VectorRand() * 6)
      if x then x:SetVelocity(VectorRand() * 60 + Vector(0, 0, 90)) x:SetGravity(Vector(0, 0, -200)) x:SetDieTime(math.Rand(0.6, 1.2))
        x:SetStartAlpha(255) x:SetEndAlpha(0) x:SetStartSize(1.8) x:SetEndSize(0) x:SetColor(canne.fil.r, canne.fil.g, canne.fil.b) end
    end
  end
  hook.Run("ArkPeche_PriseClient", id, cm, kg, nouveau, record)
end)

net.Receive("ArkPeche_Saut", function()
  local ply = net.ReadEntity()
  local id = net.ReadString()
  local pos = net.ReadVector()
  local cm = net.ReadFloat()
  local dore = net.ReadBool()
  if not IsValid(ply) then return end
  P.Saut(id, cm, pos, ply:EyePos() - Vector(0, 0, 10), 1.25, false, dore)
end)

-- ---------------------------------------------------------------------------- HUD en jeu
local function blanc(a) return Color(255, 255, 255, a or 255) end

hook.Add("HUDPaint", "ArkPeche_HUD", function()
  local ply = LocalPlayer()
  local canne = canneActive(ply)
  if not canne and not C.prise then return end
  if C.cacherHud then return end
  local W, H = ScrW(), ScrH()
  local s = H / 1080
  local t = CurTime()
  local e = C.etat
  -- écran vide (F6) : seulement ce qui se joue (la touche, le combat) et la prise
  if _G.ARK_ECRAN_VIDE and e ~= E.touche and e ~= E.combat and not C.prise then return end

  -- repère de canne : en haut à droite, sous le logo du serveur (en bas à gauche, le HUD du joueur le cachait)
  if canne and not C.prise and e ~= E.combat and not C.cacherAide then
    local xd = W - 40 * s
    ombre("CANNE", "ArkPeche_10", xd, 112 * s, blanc(185), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1)
    ombre(canne.nom, "ArkPeche_20", xd, 128 * s, blanc(), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    local aide = (e == E.repos) and "Clic gauche maintenu : lancer   ·   Clic droit : carnet" or "Clic droit : remonter"
    ombre(aide, "ArkPeche_12", xd, 158 * s, blanc(215), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1)
  end

  -- charge du lancer : arc autour du viseur
  if C.charge then
    local cx, cy = W / 2, H / 2
    arc(cx, cy, 34 * s, 4 * s, -90, 270, Color(255, 255, 255, 40))
    arc(cx, cy, 34 * s, 4 * s, -90, -90 + 360 * C.charge, Color(255, 255, 255, 235))
    ombre(math.Round(Lerp(C.charge, P.DistanceMin, P.DistanceMax(canne)) * 0.01905) .. " m", "ArkPeche_14", cx, cy + 48 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  elseif canne and e == E.repos and not C.prise then
    surface.SetDrawColor(255, 255, 255, 200)
    surface.SetMaterial(MAT.disque)
    surface.DrawTexturedRect(W / 2 - 3 * s, H / 2 - 3 * s, 6 * s, 6 * s)
  end

  local fp = C.cible and P.PosFlotteur()
  local ecran = fp and fp:ToScreen()

  -- attente : distance au flotteur
  if e == E.attente and ecran and ecran.visible then
    ombre(math.Round(fp:Distance(ply:GetPos()) * 0.01905) .. " m", "ArkPeche_14", ecran.x, ecran.y - 34 * s, blanc(230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
  end

  -- touche
  if e == E.touche and ecran then
    local k = math.Clamp((t - C.tEtat) / (C.fenetre or 0.8), 0, 1)
    local ox, oy = ecran.x, ecran.y - 210 * s
    local or_ = Color(245, 196, 81)
    for i = 1, 3 do
      local r = (60 + i * 32) * s * (1 + ((t * 2) % 1) * 0.15)
      surface.SetDrawColor(245, 196, 81, 90 / i)
      surface.SetMaterial(MAT.onde)
      surface.DrawTexturedRect(ecran.x - r, ecran.y - r * 0.4, r * 2, r * 0.8)
    end
    arc(ox, oy, 52 * s, 5 * s, -90, 270, Color(255, 255, 255, 45))
    arc(ox, oy, 52 * s, 5 * s, -90, -90 + 360 * (1 - k), or_)
    ombre("!", "ArkPeche_Ex", ox, oy - 4 * s, or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3)
    ombre("FERRE !", "ArkPeche_64", W / 2, H * 0.71, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 4)
    local txt = "Clic gauche"
    surface.SetFont("ArkPeche_14")
    local tw = surface.GetTextSize(txt)
    local bx, by = W / 2 - (tw + 140 * s) / 2, H * 0.71 + 46 * s
    rondRect(bx, by, tw + 28 * s, 34 * s, Color(10, 16, 22, 150))
    surface.SetDrawColor(255, 255, 255, 60)
    draw.SimpleText(txt, "ArkPeche_14", bx + 14 * s, by + 17 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    ombre((string.format("%.1f s", math.max(0, (C.fenetre or 0.8) * (1 - k))):gsub("%.", ",")), "ArkPeche_14", bx + tw + 40 * s, by + 17 * s, blanc(220), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1)
  end

  -- combat : jauge horizontale
  if e == E.combat and C.jeu then
    local G = C.jeu
    local R = P.Raretes[G.rarete]
    local gw = 720 * s
    local gx, gy = W / 2 - gw / 2, H - 234 * s
    -- voile bas
    surface.SetMaterial(MAT.halo)
    surface.SetDrawColor(0, 6, 12, 120)
    surface.DrawTexturedRect(W / 2 - gw, gy - 120 * s, gw * 2, 400 * s)
    ombre("ÇA MORD", "ArkPeche_10", gx, gy - 6 * s, blanc(195), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1)
    ombre("Poisson inconnu", "ArkPeche_24", gx, gy + 24 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    ombre(math.Round(math.Clamp(G.p, 0, 1) * 100) .. " %", "ArkPeche_30", gx + gw, gy + 26 * s, blanc(), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    -- progression
    local py = gy + 40 * s
    draw.RoundedBox(2, gx, py, gw, 3 * s, Color(255, 255, 255, 45))
    draw.RoundedBox(2, gx, py, gw * math.Clamp(G.p, 0, 1), 3 * s, Color(127, 216, 166))
    -- piste
    local ty = py + 26 * s
    for i = 0, 59 do
      local k0, k1 = i / 60, (i + 1) / 60
      local x0, x1 = math.floor(gx + gw * k0), math.floor(gx + gw * k1)
      local a = 52 * math.min(1, (k0 + k1) / 2 / 0.1, (1 - (k0 + k1) / 2) / 0.1)
      surface.SetDrawColor(255, 255, 255, a)
      surface.DrawRect(x0, math.floor(ty - 5 * s), x1 - x0, math.floor(10 * s))
    end
    -- zone du joueur
    local zx = gx + gw * (G.z - G.prm.zone / 2)
    local zw = gw * G.prm.zone
    local zc = G.dedans and Color(170, 232, 255, 95) or Color(170, 232, 255, 55)
    draw.RoundedBox(11 * s, zx, ty - 11 * s, zw, 22 * s, zc)
    surface.SetDrawColor(210, 245, 255, G.dedans and 255 or 150)
    surface.DrawOutlinedRect(zx, ty - 11 * s, zw, 22 * s, 1)
    -- poisson
    local fx = gx + gw * G.f
    surface.SetMaterial(MAT.halo)
    surface.SetDrawColor(R.couleur.r, R.couleur.g, R.couleur.b, 120)
    surface.DrawTexturedRect(fx - 34 * s, ty - 34 * s, 68 * s, 68 * s)
    surface.SetMaterial(MAT.disque)
    surface.SetDrawColor(8, 14, 20, 220)
    surface.DrawTexturedRect(fx - 17 * s, ty - 17 * s, 34 * s, 34 * s)
    arc(fx, ty, 17 * s, 2 * s, 0, 360, R.couleur, 32)
    P.IconePoisson(fx, ty, 18 * s, blanc())
    -- tension
    local ax, ay = gx + gw + 96 * s, ty - 10 * s
    arc(ax, ay, 46 * s, 6 * s, 135, 405, Color(255, 255, 255, 45))
    local tc = G.tension > 0.8 and Color(255, 107, 91) or Color(245, 196, 81)
    arc(ax, ay, 46 * s, 6 * s, 135, 135 + 270 * G.tension, tc)
    ombre("TENSION", "ArkPeche_10", ax, ay, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
    -- aides
    ombre("Clique vite (clic gauche) : mouliner     Clic droit : lâcher", "ArkPeche_12", W / 2, ty + 42 * s, blanc(220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end

  -- message court
  if C.message then
    local d = t - C.message.t
    if d > 2.2 then C.message = nil
    elseif d > 0 then
      local a = 255 * math.min(1, d / 0.15, (2.2 - d) / 0.5)
      ombre(C.message.txt, "ArkPeche_30", W / 2, H * 0.62, blanc(a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3)
    end
  end

  if C.prise and P.DessinerPrise then P.DessinerPrise() end
end)

-- petite icône de poisson (silhouette)
function P.IconePoisson(x, y, taille, col)
  surface.SetDrawColor(col)
  draw.NoTexture()
  local w, h = taille, taille * 0.55
  local corps = {}
  for i = 0, 16 do
    local a = math.pi * 2 * i / 16
    corps[#corps + 1] = {x = x - w * 0.12 + math.cos(a) * w * 0.38, y = y + math.sin(a) * h * 0.42}
  end
  surface.DrawPoly(corps)
  surface.DrawPoly({{x = x + w * 0.2, y = y}, {x = x + w * 0.5, y = y - h * 0.38}, {x = x + w * 0.5, y = y + h * 0.38}})
end

hook.Add("HUDShouldDraw", "ArkPeche_Viseur", function(n)
  if n == "CHudCrosshair" and P.VueActive() then return false end
end)

