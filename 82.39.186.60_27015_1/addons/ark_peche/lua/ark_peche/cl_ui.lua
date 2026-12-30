-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/cl_ui.lua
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

-- Pêche : interfaces (carte de prise, carnet façon Pokédex, cannes).
-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(159, 178, 193), Color(255, 255, 255, 0), Color(255, 215, 106) }

local P = ARK_PECHE
local C = P.Client
local MAT = P.MAT
local ombre = P.Ombre

P.Carnet = P.Carnet or {carnet = {}, bourriche = {}, total = 0}

net.Receive("ArkPeche_Carnet", function()
  local n = net.ReadUInt(32)
  local d = util.JSONToTable(util.Decompress(net.ReadData(n)) or "") or {}
  P.Carnet = {carnet = d.carnet or {}, bourriche = d.bourriche or {}, total = d.total or 0}
  if IsValid(P.PanneauCarnet) then P.PanneauCarnet:Rafraichir() end
end)

local ICONES = {}
local function icone(id)
  if not ICONES[id] then ICONES[id] = Material("ark_peche/icones/" .. id .. ".png", "smooth mips") end
  return ICONES[id]
end
P.Icone = icone
local KANJI = {}
local function kanji(nom)
  if not KANJI[nom] then KANJI[nom] = Material("ark_peche/ui/" .. nom .. ".png", "smooth mips") end
  return KANJI[nom]
end

local function flou(x0, y0, couches, qte)
  surface.SetDrawColor(255, 255, 255)
  surface.SetMaterial(MAT.flou)
  for i = 1, couches do
    MAT.flou:SetFloat("$blur", (i / couches) * qte)
    MAT.flou:Recompute()
    render.UpdateScreenEffectTexture()
    surface.DrawTexturedRect(-x0, -y0, ScrW(), ScrH())
  end
end
P.Flou = flou

local function blanc(a) return Color(255, 255, 255, a or 255) end
local function texteVirgule(x) return (tostring(x):gsub("%.", ",")) end

-- ---------------------------------------------------------------------------- éclairage commun des rendus 3D d'UI
local function eclairage(centre)
  render.SuppressEngineLighting(true)
  render.SetLightingOrigin(centre)
  render.ResetModelLighting(0.12, 0.13, 0.15)
  render.SetModelLighting(BOX_TOP, 0.6, 0.62, 0.66)
  render.SetModelLighting(BOX_FRONT, 0.14, 0.16, 0.2)
  render.SetModelLighting(BOX_BOTTOM, 0.06, 0.07, 0.09)
  render.SetLocalModelLights({
    {type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(1.7, 1.6, 1.5), dir = Vector(-0.35, -0.75, -0.55):GetNormalized()},
    {type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0.5, 0.8, 1.2), dir = Vector(0.6, 0.6, -0.2):GetNormalized()},
  })
end
P.Eclairage = eclairage

-- ---------------------------------------------------------------------------- carte de prise
local function modelePrise(e)
  if not IsValid(C.priseModele) or C.priseModele:GetModel() ~= e.modele then
    if IsValid(C.priseModele) then C.priseModele:Remove() end
    C.priseModele = ClientsideModel(e.modele, RENDERGROUP_OPAQUE)
    C.priseModele:SetNoDraw(true)
  end
  return C.priseModele
end

local DUREE_PRISE = 4.6

function P.DessinerPrise()
  local pr = C.prise
  local t = CurTime() - pr.t
  if t < 0 then return end
  if not P.ParId[pr.id] then C.prise = nil return end
  if not pr.sonne then
    pr.sonne = true
    local e = P.ParId[pr.id]
    surface.PlaySound("ark_peche/prise_" .. e.rarete .. ".wav")
    if pr.nouveau then timer.Simple(0.35, function() surface.PlaySound("ark_peche/nouvelle.wav") end) end
  end
  if t > DUREE_PRISE then
    if not pr.ferme then pr.ferme = CurTime() end
  end
  local a = math.Clamp(t / 0.35, 0, 1)
  if pr.ferme then
    a = a * math.Clamp(1 - (CurTime() - pr.ferme) / 0.35, 0, 1)
    if a <= 0 then C.prise = nil return end
  end
  local e = P.ParId[pr.id]
  local R = P.Raretes[e.rarete]
  local W, H = ScrW(), ScrH()
  local s = H / 1080
  -- voile + halo de rareté
  surface.SetDrawColor(6, 10, 16, 170 * a)
  surface.DrawRect(0, 0, W, H)
  surface.SetMaterial(MAT.halo)
  surface.SetDrawColor(0, 0, 0, 120 * a)
  surface.DrawTexturedRect(-W * 0.2, H * 0.55, W * 1.4, H * 0.9)
  surface.SetMaterial(MAT.halo)
  local hc = pr.dore and Color(255, 207, 90) or R.couleur
  surface.SetDrawColor(hc.r, hc.g, hc.b, (pr.dore and 170 or 120) * a)
  surface.DrawTexturedRect(W / 2 - 520 * s, H * 0.42 - 340 * s, 1040 * s, 680 * s)
  -- poisson 3D
  local m = modelePrise(e)
  m:SetSkin(pr.dore and 1 or 0)
  local seq = t < 1.6 and "debat" or "tenu"
  if m:GetSequence() ~= m:LookupSequence(seq) then m:ResetSequence(m:LookupSequence(seq)) end
  m:SetCycle((CurTime() * (t < 1.6 and 1.6 * (1.6 - t) / 1.6 + 0.4 or 0.3)) % 1)
  m:SetPos(vector_origin)
  local tourne = math.sin(CurTime() * 0.8) * 14
  local monte = (1 - math.Clamp(t / 0.5, 0, 1)) ^ 2
  m:SetAngles(Angle(-8 + math.sin(CurTime() * 1.3) * 3, tourne, 0))
  m:SetupBones()
  local mn, mx = m:GetRenderBounds()
  local long = math.max(mx.x - mn.x, (mx.z - mn.z) * 2.2)
  local fov = 26
  local dist = (long * 0.5) / math.tan(math.rad(fov * 0.5)) * 2.25
  local centre = (mn + mx) * 0.5
  local vx, vy, vw, vh = 0, H * 0.13 + monte * 200 * s, W, H * 0.52
  cam.Start3D(centre + Vector(0, dist, 0), Angle(0, -90, 0), fov, vx, vy, vw, vh, 1, dist * 3)
    cam.IgnoreZ(true)
    render.SetBlend(a)
    eclairage(centre)
    m:DrawModel()
    render.SuppressEngineLighting(false)
    render.SetBlend(1)
    cam.IgnoreZ(false)
  cam.End3D()
  -- textes
  local col = Color(R.couleur.r, R.couleur.g, R.couleur.b, 255 * a)
  if pr.dore then
    ombre("VARIANTE DORÉE", "ArkPeche_20", W / 2, 96 * s, Color(255, 215, 106, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
    ombre("1 chance sur 64", "ArkPeche_12", W / 2, 134 * s, Color(243, 226, 176, 230 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  elseif pr.nouveau then
    surface.SetMaterial(kanji("k_shin"))
    surface.SetDrawColor(col)
    surface.DrawTexturedRect(W / 2 - 34 * s, 70 * s, 68 * s, 68 * s)
    ombre("NOUVELLE ESPÈCE", "ArkPeche_14", W / 2, 146 * s, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  else
    ombre("PRISE", "ArkPeche_14", W / 2, 140 * s, blanc(220 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end
  local y = H * 0.665
  surface.SetFont("ArkPeche_12b")
  local cw = surface.GetTextSize(R.court) + 30 * s
  draw.RoundedBox(16 * s, W / 2 - cw / 2, y, cw, 32 * s, Color(R.couleur.r, R.couleur.g, R.couleur.b, 40 * a))
  draw.SimpleText(R.court, "ArkPeche_12b", W / 2, y + 16 * s, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  ombre(e.nom, "ArkPeche_80", W / 2, y + 38 * s, pr.dore and Color(255, 230, 160, 255 * a) or blanc(255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 4)
  local infos = texteVirgule(math.Round(pr.cm, 1)) .. " cm   ·   " .. P.FormatPoids(pr.kg)
  if pr.record then infos = infos .. "   ·   " end
  surface.SetFont("ArkPeche_20")
  local iw = surface.GetTextSize(infos)
  local rw = pr.record and surface.GetTextSize("Record personnel") or 0
  local ix = W / 2 - (iw + rw) / 2
  ombre(infos, "ArkPeche_20", ix, y + 150 * s, blanc(255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2)
  if pr.record then ombre("Record personnel", "ArkPeche_20", ix + iw, y + 150 * s, Color(245, 196, 81, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2) end
  local sous = pr.nouveau and ("Ajoutée au carnet · N° " .. string.format("%03d", e.num)) or ("× " .. pr.n .. " dans le carnet")
  ombre(sous, "ArkPeche_14", W / 2, y + 196 * s, blanc(225 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  if pr.xp then
    local kx = math.Clamp((t - 0.5) / 0.4, 0, 1)
    ombre("+" .. string.Comma(pr.xp):gsub(",", " ") .. " XP", "ArkPeche_30", W / 2, y + 236 * s + (1 - kx) * 12 * s, Color(127, 216, 166, 255 * a * kx), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
  end
  ombre("Rangé dans ton sac", "ArkPeche_14", W - 294 * s, H - 61 * s, blanc(230 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1)
end

-- ---------------------------------------------------------------------------- carnet (Pokédex)
local PANNEAU = {}

function PANNEAU:Init()
  self:SetSize(ScrW(), ScrH())
  self:SetPos(0, 0)
  self:MakePopup()
  self:SetKeyboardInputEnabled(false)
  self.ouvert = SysTime()
  self.onglet = "tout"
  self.sel = nil
  self.survol = nil
  surface.PlaySound("ark_peche/ui_ouvrir.wav")
  net.Start("ArkPeche_Demande") net.SendToServer()
  self:Rafraichir()
end

function PANNEAU:Rafraichir()
  self.liste = {}
  for _, e in ipairs(P.Especes) do
    if self.onglet == "tout" or e.eau == self.onglet then self.liste[#self.liste + 1] = e end
  end
end

-- Échap ferme le carnet sans ouvrir le menu Échap du serveur (même chemin qu'ARK_UI)
hook.Add("ARK_EscapeCapture", "ArkPeche_Carnet", function()
  local p = P.PanneauCarnet
  if IsValid(p) and not p.ferme then p:Fermer() return true end
end)
hook.Add("OnPauseMenuShow", "ArkPeche_Carnet", function()
  local p = P.PanneauCarnet
  if IsValid(p) and not p.ferme then p:Fermer() return false end
end)

function PANNEAU:Fermer()
  if self.ferme then return end
  self.ferme = SysTime()
  surface.PlaySound("ark_peche/ui_clic.wav")
  self:SetMouseInputEnabled(false)
  self:SetKeyboardInputEnabled(false)
  timer.Simple(0.18, function() if IsValid(self) then self:Remove() end end)
  if IsValid(self.vue3d) then self.vue3d:Remove() end
end

local function zone(mx, my, x, y, w, h) return mx >= x and mx <= x + w and my >= y and my <= y + h end

function PANNEAU:Paint(W, H)
  local s = H / 1080
  local a = math.Clamp((SysTime() - self.ouvert) / 0.2, 0, 1)
  if self.ferme then a = a * math.Clamp(1 - (SysTime() - self.ferme) / 0.18, 0, 1) end
  self:SetAlpha(255 * a)
  flou(0, 0, 4, 9)
  surface.SetDrawColor(8, 12, 17, 205)
  surface.DrawRect(0, 0, W, H)
  local mx, my = self:CursorPos()
  self.cliquables = {}
  local function bouton(x, y, w, h, fn) self.cliquables[#self.cliquables + 1] = {x, y, w, h, fn} return zone(mx, my, x, y, w, h) end

  -- en-tête
  local TETES = {cannes = {"k_sao", "Cannes", "En vente chez le pêcheur, débloquées en montant de niveau"},
    badges = {"k_ki", "Badges", "Gagne-les, porte-les : ils se voient sur ton personnage"},
    profil = {"k_tsuri", "Profil du pêcheur", "Niveau, défis du jour et records"},
    cuisine = {"k_ryo", "Cuisine", "Recettes, plats préparés et garde-manger"},
    taux = {"k_tsuri", "Taux de drop", "La chance de chaque poisson quand ça mord, selon l'eau et le moment"}}
  local tete = (self.boutique and self.onglet == "cannes" and P.TeteBoutique) or TETES[self.onglet]
    or {"k_tsuri", "Carnet de pêche", "Chaque prise révèle une ombre"}
  surface.SetMaterial(kanji(tete[1]))
  surface.SetDrawColor(255, 255, 255)
  surface.DrawTexturedRect(60 * s, 40 * s, 62 * s, 62 * s)
  draw.SimpleText(tete[2], "ArkPeche_30", 140 * s, 46 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  draw.SimpleText(tete[3], "ArkPeche_12", 140 * s, 86 * s, _CP[1], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local onglets = {{"tout", "Tout"}, {"lac", "Lac"}, {"mer", "Mer"}, {"cannes", "Cannes"}, {"badges", "Badges"}, {"profil", "Profil"}, {"cuisine", "Cuisine"}, {"taux", "Taux de drop"}}
  local ox = W - 64 * s - 230 * s
  surface.SetFont("ArkPeche_14")
  local largeurs, totalL = {}, 0
  for i, o in ipairs(onglets) do largeurs[i] = surface.GetTextSize(o[2]) + 40 * s totalL = totalL + largeurs[i] + 8 * s end
  local x = ox - totalL
  for i, o in ipairs(onglets) do
    local w = largeurs[i]
    local actif = self.onglet == o[1]
    local sur = bouton(x, 52 * s, w, 44 * s, function()
      if self.onglet ~= o[1] then self.onglet = o[1] self.sel = nil self:Rafraichir() surface.PlaySound("ark_peche/ui_clic.wav") end
    end)
    -- l'onglet des taux de drop en doré, pour qu'on le remarque (Slayn, 15/11/2026)
    local dore = o[1] == "taux"
    local fond = dore and Color(245, 196, 81, actif and 120 or (sur and 85 or 55))
      or (actif and Color(255, 255, 255, 36) or Color(255, 255, 255, sur and 16 or 7))
    draw.RoundedBox(22 * s, x, 52 * s, w, 44 * s, fond)
    if actif then
      surface.SetDrawColor(255, 255, 255, 120)
      draw.RoundedBoxEx(22 * s, x, 52 * s, w, 1, _CP[2])
    end
    local texte = dore and Color(255, 236, 190) or (actif and blanc() or Color(185, 200, 212))
    draw.SimpleText(o[2], "ArkPeche_14", x + w / 2, 74 * s, texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    x = x + w + 8 * s
  end
  -- progression
  local vus = table.Count(P.Carnet.carnet)
  local cx, cy = W - 64 * s - 196 * s, 74 * s
  P.Arc(cx + 28 * s, cy, 26 * s, 5 * s, -90, 270, Color(255, 255, 255, 30))
  P.Arc(cx + 28 * s, cy, 26 * s, 5 * s, -90, -90 + 360 * vus / #P.Especes, Color(127, 216, 166))
  draw.SimpleText(vus, "ArkPeche_30", cx + 70 * s, cy - 16 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
  surface.SetFont("ArkPeche_30")
  local vw = surface.GetTextSize(tostring(vus))
  draw.SimpleText(" / " .. #P.Especes, "ArkPeche_16", cx + 70 * s + vw, cy - 12 * s, _CP[1], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
  draw.SimpleText("ESPÈCES", "ArkPeche_10", cx + 70 * s, cy + 14 * s, _CP[1], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

  -- niveau (à gauche des onglets)
  if self.onglet == "cannes" then self:PaintCannes(W, H, s, mx, my, bouton) return end
  if self.onglet == "badges" then self:PaintBadges(W, H, s, mx, my, bouton) return end
  if self.onglet == "profil" then self:PaintProfil(W, H, s, mx, my, bouton) return end
  if self.onglet == "cuisine" then if P.PaintCuisine then P.PaintCuisine(self, W, H, s, mx, my, bouton) end return end
  if self.onglet == "taux" then self:PaintTaux(W, H, s) return end

  -- grille
  local fiche = self.sel ~= nil
  local gx, gy = 64 * s, 150 * s
  local gw = fiche and (W - 64 * s - 560 * s - 48 * s - 40 * s) or (W - 128 * s)
  local col = 6
  local esp = 14 * s
  local cw = (gw - esp * (col - 1)) / col
  local ch = 196 * s
  for i, e in ipairs(self.liste) do
    local cxp = gx + ((i - 1) % col) * (cw + esp)
    local cyp = gy + math.floor((i - 1) / col) * (ch + esp)
    local c = P.Carnet.carnet[e.id]
    local vu = c ~= nil
    local R = P.Raretes[e.rarete]
    local sur = bouton(cxp, cyp, cw, ch, function()
      self.sel = e.id
      surface.PlaySound("ark_peche/ui_clic.wav")
      self:OuvrirFiche(e)
    end)
    if sur and self.survol ~= e.id then self.survol = e.id surface.PlaySound("ark_peche/ui_survol.wav") end
    local lift = (sur and 3 or 0) * s
    local yy = cyp - lift
    if vu then
      draw.RoundedBox(16 * s, cxp, yy, cw, ch, Color(255, 255, 255, (self.sel == e.id) and 30 or (sur and 20 or 11)))
      if self.sel == e.id then
        surface.SetDrawColor(R.couleur.r, R.couleur.g, R.couleur.b, 200)
        surface.DrawOutlinedRect(cxp, yy, cw, ch, 1)
      end
    else
      draw.RoundedBox(16 * s, cxp, yy, cw, ch, Color(0, 0, 0, sur and 70 or 50))
      surface.SetDrawColor(255, 255, 255, 18)
      for k = 0, math.floor(cw / (10 * s)) do surface.DrawRect(cxp + k * 10 * s + 8 * s, yy, 5 * s, 1) surface.DrawRect(cxp + k * 10 * s + 8 * s, yy + ch - 1, 5 * s, 1) end
    end
    draw.SimpleText("N° " .. string.format("%03d", e.num), "ArkPeche_10", cxp + 16 * s, yy + 14 * s, vu and Color(142, 162, 178) or Color(95, 113, 128), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    if vu and P.Profil and P.Profil.dores and P.Profil.dores[e.id] then
      draw.SimpleText("DORÉ", "ArkPeche_10", cxp + cw - 36 * s, yy + 14 * s, _CP[3], TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end
    if vu then
      draw.NoTexture()
      surface.SetDrawColor(R.couleur)
      local gx2, gy2 = cxp + cw - 22 * s, yy + 21 * s
      surface.DrawPoly({{x = gx2, y = gy2 - 5 * s}, {x = gx2 + 5 * s, y = gy2}, {x = gx2, y = gy2 + 5 * s}, {x = gx2 - 5 * s, y = gy2}})
    end
    -- icône
    local iw, ih = cw - 32 * s, 92 * s
    local ix, iy = cxp + 16 * s, yy + 42 * s
    local ratio = 2
    local dw = math.min(iw, ih * ratio)
    local dh = dw / ratio
    surface.SetMaterial(icone(e.id))
    if vu then
      surface.SetDrawColor(255, 255, 255)
      surface.DrawTexturedRect(ix + (iw - dw) / 2, iy + (ih - dh) / 2, dw, dh)
    else
      surface.SetDrawColor(150, 190, 220, 40)
      surface.DrawTexturedRect(ix + (iw - dw) / 2 - 2 * s, iy + (ih - dh) / 2 - 2 * s, dw + 4 * s, dh + 4 * s)
      surface.SetDrawColor(0, 0, 0, 235)
      surface.DrawTexturedRect(ix + (iw - dw) / 2, iy + (ih - dh) / 2, dw, dh)
    end
    draw.SimpleText(vu and e.nom or "? ? ?", "ArkPeche_16", cxp + 16 * s, yy + ch - 50 * s, vu and blanc() or Color(95, 113, 128), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(e.eau == "lac" and "Lac" or "Mer", "ArkPeche_10", cxp + 16 * s, yy + ch - 26 * s, vu and Color(142, 162, 178) or Color(79, 96, 110), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    if vu then
      surface.SetDrawColor(R.couleur.r, R.couleur.g, R.couleur.b, 180)
      surface.DrawRect(cxp + 16 * s, yy + ch - 2 * s, cw - 32 * s, 2 * s)
    end
  end
  if fiche then self:PaintFiche(W, H, s, mx, my, bouton) end
end

function PANNEAU:OuvrirFiche(e)
  if IsValid(self.vue3d) then self.vue3d:Remove() end
  local s = ScrH() / 1080
  local vu = P.Carnet.carnet[e.id] ~= nil
  local v = vgui.Create("DModelPanel", self)
  v:SetPos(ScrW() - 48 * s - 560 * s, 150 * s)
  v:SetSize(560 * s, 320 * s)
  v:SetModel(e.modele)
  v:SetMouseInputEnabled(false)
  local ent = v:GetEntity()
  ent:ResetSequence(ent:LookupSequence("nage"))
  local mn, mx = ent:GetRenderBounds()
  local centre = (mn + mx) * 0.5
  local long = math.max(mx.x - mn.x, (mx.z - mn.z) * 1.8)
  v:SetFOV(28)
  v:SetLookAt(centre)
  v:SetCamPos(centre + Vector(0, (long * 0.5) / math.tan(math.rad(14)) * 1.15, 0))
  v:SetAmbientLight(Color(40, 46, 55))
  v:SetDirectionalLight(BOX_TOP, Color(230, 235, 245))
  v:SetDirectionalLight(BOX_LEFT, Color(120, 150, 190))
  v:SetDirectionalLight(BOX_FRONT, Color(160, 160, 170))
  v.LayoutEntity = function(pnl, en)
    en:SetAngles(Angle(0, math.sin(RealTime() * 0.6) * 20, 0))
    en:SetCycle((RealTime() * 0.55) % 1)
  end
  if not vu then v:SetColor(Color(0, 0, 0)) v.PreDrawModel = function() render.SetColorModulation(0, 0, 0) render.SuppressEngineLighting(true) return true end
    v.PostDrawModel = function() render.SuppressEngineLighting(false) render.SetColorModulation(1, 1, 1) end end
  self.vue3d = v
end

function PANNEAU:PaintFiche(W, H, s, mx, my, bouton)
  local e = P.ParId[self.sel]
  local c = P.Carnet.carnet[e.id]
  local R = P.Raretes[e.rarete]
  local x, y, w, h = W - 48 * s - 560 * s, 136 * s, 560 * s, H - 136 * s - 48 * s
  draw.RoundedBox(22 * s, x, y, w, h, Color(14, 21, 29, 240))
  surface.SetMaterial(MAT.halo)
  surface.SetDrawColor(R.couleur.r, R.couleur.g, R.couleur.b, c and 80 or 20)
  surface.DrawTexturedRect(x + 30 * s, y + 10 * s, w - 60 * s, 330 * s)
  draw.SimpleText("N° " .. string.format("%03d", e.num), "ArkPeche_12b", x + 24 * s, y + 22 * s, Color(142, 162, 178), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local fx, fy = x + w - 60 * s, y + 16 * s
  local sur = bouton(fx, fy, 44 * s, 44 * s, function() self.sel = nil if IsValid(self.vue3d) then self.vue3d:Remove() end surface.PlaySound("ark_peche/ui_clic.wav") end)
  draw.RoundedBox(22 * s, fx, fy, 44 * s, 44 * s, Color(255, 255, 255, sur and 28 or 12))
  surface.SetDrawColor(255, 255, 255)
  surface.DrawLine(fx + 16 * s, fy + 16 * s, fx + 28 * s, fy + 28 * s)
  surface.DrawLine(fx + 28 * s, fy + 16 * s, fx + 16 * s, fy + 28 * s)
  local ty = y + 350 * s
  local px = x + 32 * s
  if c then
    surface.SetFont("ArkPeche_12b")
    local cw = surface.GetTextSize(R.court) + 26 * s
    surface.SetDrawColor(R.couleur)
    draw.RoundedBox(13 * s, px, ty, cw, 26 * s, Color(R.couleur.r, R.couleur.g, R.couleur.b, 30))
    draw.SimpleText(R.court, "ArkPeche_12b", px + cw / 2, ty + 13 * s, R.couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(e.nom, "ArkPeche_40", px, ty + 34 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(e.desc, "ArkPeche_14", px, ty + 92 * s, Color(169, 188, 203), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  else
    draw.SimpleText("? ? ?", "ArkPeche_40", px, ty + 34 * s, Color(120, 138, 152), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("Espèce encore jamais pêchée.", "ArkPeche_14", px, ty + 92 * s, Color(140, 158, 172), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  end
  local moments = {jour = "Jour", nuit = "Nuit", aube = "Aube et crépuscule", toujours = "À toute heure"}
  local cases = {
    {"RECORD", c and (texteVirgule(c.cm) .. " cm · " .. P.FormatPoids(c.kg)) or "—"},
    {"PRISES", c and ("× " .. c.n) or "× 0"},
    {"EAU", e.eau == "lac" and "Lac" or "Mer"},
    {"MOMENT", moments[e.periode] or e.periode},
  }
  local gy = ty + 150 * s
  local cw2 = (w - 64 * s - 10 * s) / 2
  for i, cs in ipairs(cases) do
    local cx = px + ((i - 1) % 2) * (cw2 + 10 * s)
    local cy = gy + math.floor((i - 1) / 2) * (84 * s)
    draw.RoundedBox(14 * s, cx, cy, cw2, 74 * s, Color(255, 255, 255, 10))
    draw.SimpleText(cs[1], "ArkPeche_10", cx + 16 * s, cy + 14 * s, Color(142, 162, 178), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(cs[2], "ArkPeche_20", cx + 16 * s, cy + 34 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  end
end

local DESC_VIP = {
  katon = "Braises sur la tige, fil incandescent, gerbe de feu à la prise.",
  suiton = "Gouttes qui ruissellent, brume, fil d'eau vive.",
  futon = "Feuilles qui tourbillonnent autour de la tige.",
  raiton = "Arcs électriques et étincelles le long de la tige.",
  doton = "Gemme d'ambre, poussière et éclats de roche.",
  sakura = "Pétales qui volent autour du pêcheur.",
}
local STATS = {{"lancer", "Lancer"}, {"controle", "Contrôle"}, {"moulinet", "Moulinet"}, {"chance", "Chance"}, {"solidite", "Solidité"}}

local function iconeCanne(id, skin)
  return icone("canne_" .. id .. ((skin and skin > 0) and ("_s" .. skin) or ""))
end

local function infoCanne(id)
  local pc = P.Profil and P.Profil.cannes and P.Profil.cannes[id]
  return pc or {ok = false, skins = {}, choisi = 0}
end

local function dessinerStats(c, x, y, w, s, coul)
  local sw = (w - 4 * 12 * s) / 5
  for i, st in ipairs(STATS) do
    local bx = x + (i - 1) * (sw + 12 * s)
    draw.SimpleText(st[2], "ArkPeche_10", bx, y, Color(159, 178, 193), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    local segw = (sw - 4 * 3 * s) / 5
    for k = 1, 5 do
      draw.RoundedBox(2, bx + (k - 1) * (segw + 3 * s), y + 24 * s, segw, 6 * s, k <= (c[st[1]] or 0) and coul or Color(255, 255, 255, 30))
    end
  end
end

-- LES CANNES S'ACHÈTENT ET SE PORTENT (sh_boutique.lua, 15/11/2026). La possession se lit dans l'inventaire
-- du client (case de l'arme ou sac), au plus 4 fois par seconde : jamais une boucle sur le sac par image.
local possede, possedeA = {}, 0
local function Possession()
  local t = RealTime()
  if t < possedeA then return possede end
  possedeA = t + 0.25
  for k in pairs(possede) do possede[k] = nil end
  local cd = ArkInventory and ArkInventory.ClientData
  if not cd or not P.CanneDeObjet then return possede end
  local id = P.CanneDeObjet(cd.main)
  if id then possede[id] = "main" end
  for _, sl in pairs(cd.bag or {}) do
    id = istable(sl) and P.CanneDeObjet(sl.item)
    if id and not possede[id] then possede[id] = "sac" end
  end
  return possede
end

local function Ryos(n)
  local txt = string.reverse((string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1 ")))
  return (string.gsub(txt, "^ ", "")) .. " ryos"
end
local PRIX_TEXTE, PRIX_BOUTON = {}, {}
for id, prix in pairs(P.PrixCanne or {}) do
  PRIX_TEXTE[id] = Ryos(prix)
  PRIX_BOUTON[id] = "ACHETER · " .. string.upper(PRIX_TEXTE[id])
end
P.TeteBoutique = {"k_sao", "Le pêcheur", "Achète une canne, puis équipe-la à la place de ton arme"}

function PANNEAU:PaintCannes(W, H, s, mx, my, bouton)
  local ply = LocalPlayer()
  local possede = Possession()
  local _, actuelle = P.CanneActive(ply)
  if not self.selCanne then
    self.selCanne = IsValid(actuelle) and actuelle.ArkCanne or "bambou"
    self.selSkin = infoCanne(self.selCanne).choisi or 0
  end
  local gauche = W - 128 * s - 590 * s - 40 * s
  local x0, y0 = 64 * s, 140 * s
  draw.SimpleText("CANNES", "ArkPeche_10", x0, y0, Color(143, 179, 201), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local std, vip = {}, {}
  for _, c in ipairs(P.Cannes) do if c.vip then vip[#vip + 1] = c else std[#std + 1] = c end end
  table.sort(std, function(a, b) return (P.NiveauCanne[a.id] or 1) < (P.NiveauCanne[b.id] or 1) end)
  local function carte(c, cx, cy, cw, ch, estVip)
    local inf = infoCanne(c.id)
    local R = P.Raretes[c.rarete]
    local coul = estVip and P.CouleurVIP or R.couleur
    local sel = self.selCanne == c.id
    local equipee = IsValid(actuelle) and actuelle.ArkCanne == c.id
    local sur = bouton(cx, cy, cw, ch, function()
      self.selCanne = c.id
      self.selSkin = inf.choisi or 0
      surface.PlaySound("ark_peche/ui_clic.wav")
    end)
    draw.RoundedBox(14 * s, cx, cy, cw, ch, estVip and Color(10, 12, 18, sel and 220 or 160) or Color(255, 255, 255, sel and 24 or (sur and 14 or 8)))
    if sel or estVip then
      surface.SetDrawColor(coul.r, coul.g, coul.b, sel and 230 or 70)
      surface.DrawOutlinedRect(cx, cy, cw, ch, 1)
    end
    if estVip then
      surface.SetMaterial(MAT.halo)
      surface.SetDrawColor(c.fil.r, c.fil.g, c.fil.b, sel and 70 or 35)
      surface.DrawTexturedRect(cx, cy - ch * 0.3, cw, ch * 1.2)
    end
    surface.SetMaterial(iconeCanne(c.id, inf.choisi))
    surface.SetDrawColor(255, 255, 255, inf.ok and 255 or 110)
    local iw = cw - 24 * s
    surface.DrawTexturedRect(cx + 12 * s, cy + 8 * s, iw, iw * 192 / 1024)
    local bas = cy + ch - 14 * s
    draw.SimpleText(estVip and string.upper(c.nature or "VIP") or R.court, "ArkPeche_10", cx + 14 * s, bas - 22 * s, estVip and c.fil or R.couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(c.nom, "ArkPeche_14", cx + 14 * s, bas, inf.ok and blanc() or Color(150, 165, 178), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    local poss = possede[c.id]
    local etat = equipee and "En main" or (poss == "main" and "Équipée") or (poss == "sac" and "Dans le sac")
      or (inf.ok and (PRIX_TEXTE[c.id] or "") or (c.vip and "VIP" or ("Niveau " .. (P.NiveauCanne[c.id] or 1))))
    draw.SimpleText(etat, "ArkPeche_10", cx + cw - 14 * s, bas, (equipee or poss) and Color(127, 216, 166) or Color(142, 162, 178), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
  end
  local cw = (gauche - 3 * 12 * s) / 4
  local ch = 122 * s
  for i, c in ipairs(std) do
    carte(c, x0 + ((i - 1) % 4) * (cw + 12 * s), y0 + 26 * s + math.floor((i - 1) / 4) * (ch + 12 * s), cw, ch, false)
  end
  -- collection VIP
  local vy = y0 + 26 * s + 2 * (ch + 12 * s) + 16 * s
  local vh = H - 44 * s - vy
  draw.RoundedBox(18 * s, x0, vy, gauche, vh, Color(255, 207, 90, 14))
  surface.SetDrawColor(255, 207, 90, 140)
  surface.DrawOutlinedRect(x0, vy, gauche, vh, 1)
  draw.RoundedBox(13 * s, x0 + 18 * s, vy + 18 * s, 64 * s, 26 * s, P.CouleurVIP)
  draw.SimpleText("VIP", "ArkPeche_12b", x0 + 50 * s, vy + 31 * s, Color(26, 15, 5), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  draw.SimpleText("Collection des Natures", "ArkPeche_20", x0 + 96 * s, vy + 31 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
  draw.SimpleText(P.Profil and P.Profil.vip and "Débloquée" or "Effets sur la tige, fil coloré, gerbe spéciale à la prise", "ArkPeche_12", x0 + gauche - 18 * s, vy + 31 * s, Color(201, 185, 160), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
  local vcw = (gauche - 36 * s - 2 * 12 * s) / 3
  local vch = (vh - 62 * s - 18 * s - 12 * s) / 2
  for i, c in ipairs(vip) do
    carte(c, x0 + 18 * s + ((i - 1) % 3) * (vcw + 12 * s), vy + 62 * s + math.floor((i - 1) / 3) * (vch + 12 * s), vcw, vch, true)
  end
  -- fiche de la canne
  local c = P.CanneParId[self.selCanne]
  local inf = infoCanne(c.id)
  local mod = P.CannesModeles[c.id]
  local px, py, pw, ph = W - 48 * s - 590 * s, 128 * s, 590 * s, H - 128 * s - 44 * s
  local coul = c.vip and P.CouleurVIP or P.Raretes[c.rarete].couleur
  draw.RoundedBox(22 * s, px, py, pw, ph, Color(14, 21, 29, 242))
  surface.SetDrawColor(coul.r, coul.g, coul.b, c.vip and 150 or 40)
  surface.DrawOutlinedRect(px, py, pw, ph, 1)
  surface.SetMaterial(MAT.halo)
  local hc = c.fil or coul
  surface.SetDrawColor(hc.r, hc.g, hc.b, 70)
  surface.DrawTexturedRect(px + 20 * s, py, pw - 40 * s, 250 * s)
  surface.SetMaterial(iconeCanne(c.id, self.selSkin))
  surface.SetDrawColor(255, 255, 255)
  surface.DrawTexturedRect(px + 24 * s, py + 72 * s, pw - 48 * s, (pw - 48 * s) * 192 / 1024)
  local ty = py + 250 * s
  local tx = px + 30 * s
  local chip = c.vip and ("VIP · " .. (c.nature or "")) or P.Raretes[c.rarete].court
  surface.SetFont("ArkPeche_12b")
  local chw = surface.GetTextSize(chip) + 26 * s
  draw.RoundedBox(13 * s, tx, ty, chw, 26 * s, c.vip and P.CouleurVIP or Color(coul.r, coul.g, coul.b, 40))
  draw.SimpleText(chip, "ArkPeche_12b", tx + chw / 2, ty + 13 * s, c.vip and Color(26, 15, 5) or coul, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  draw.SimpleText(c.nom, "ArkPeche_40", tx, ty + 34 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local desc = c.vip and DESC_VIP[c.id] or (inf.ok and (c.bonus and ("Bonus en " .. c.bonus .. ".") or "Canne de la progression.") or ("Se débloque au niveau " .. (P.NiveauCanne[c.id] or 1) .. "."))
  draw.SimpleText(desc, "ArkPeche_12", tx, ty + 92 * s, Color(169, 188, 203), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  dessinerStats(c, tx, ty + 130 * s, pw - 60 * s, s, coul)
  -- skins
  local sy = ty + 186 * s
  draw.SimpleText("SKINS", "ArkPeche_10", tx, sy, Color(143, 179, 201), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local n = #mod.skins
  local kw = (pw - 60 * s - (n - 1) * 10 * s) / n
  for i = 0, n - 1 do
    local kx = tx + i * (kw + 10 * s)
    local ky = sy + 24 * s
    local ok = inf.skins and inf.skins[i + 1]
    local sel = self.selSkin == i
    local sur = bouton(kx, ky, kw, 96 * s, function()
      self.selSkin = i
      surface.PlaySound("ark_peche/ui_clic.wav")
      if ok then net.Start("ArkPeche_ChoixSkin") net.WriteString(c.id) net.WriteUInt(i, 4) net.SendToServer() end
    end)
    draw.RoundedBox(12 * s, kx, ky, kw, 96 * s, Color(255, 255, 255, sel and 22 or (sur and 12 or 6)))
    if sel then surface.SetDrawColor(coul.r, coul.g, coul.b, 220) surface.DrawOutlinedRect(kx, ky, kw, 96 * s, 1) end
    surface.SetMaterial(iconeCanne(c.id, i))
    surface.SetDrawColor(255, 255, 255, ok and 255 or 90)
    surface.DrawTexturedRect(kx + 6 * s, ky + 6 * s, kw - 12 * s, (kw - 12 * s) * 192 / 1024)
    draw.SimpleText(mod.skins[i + 1], "ArkPeche_12b", kx + 10 * s, ky + 56 * s, ok and blanc() or Color(150, 165, 178), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    local cond = ok and ((inf.choisi == i) and "Choisi" or "Débloqué") or (c.vip and "VIP" or P.TexteCondition(P.SkinsCondition[c.id] and P.SkinsCondition[c.id][i + 1]))
    draw.SimpleText(cond, "ArkPeche_10", kx + 10 * s, ky + 76 * s, ok and Color(127, 216, 166) or Color(142, 162, 178), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  end
  -- bouton : acheter chez le pêcheur, ou mettre en main la canne équipée dans l'inventaire
  local equipee = IsValid(actuelle) and actuelle.ArkCanne == c.id
  local poss = possede[c.id]
  local by = py + ph - 82 * s
  local txt, action
  if not inf.ok then
    txt = c.vip and "RÉSERVÉ VIP" or ("NIVEAU " .. (P.NiveauCanne[c.id] or 1))
  elseif self.boutique then
    if poss then txt = "DÉJÀ ACHETÉE"
    elseif PRIX_BOUTON[c.id] then txt, action = PRIX_BOUTON[c.id], "acheter"
    else txt = "PAS EN VENTE" end
  elseif equipee then txt = "EN MAIN"
  elseif poss == "main" then txt, action = "PRENDRE EN MAIN", "prendre"
  elseif poss == "sac" then txt = "À ÉQUIPER DANS L'INVENTAIRE"
  else txt = "EN VENTE CHEZ LE PÊCHEUR" end
  local sur = bouton(tx, by, pw - 60 * s, 52 * s, function()
    if action == "acheter" then
      net.Start("ArkPeche_AcheterCanne") net.WriteString(c.id) net.SendToServer()
      surface.PlaySound("ark_peche/ui_ouvrir.wav")
    elseif action == "prendre" then
      net.Start("ArkPeche_ChoixCanne") net.WriteString(c.id) net.SendToServer()
      surface.PlaySound("ark_peche/ui_ouvrir.wav")
    end
  end)
  local fond = action and (c.vip and P.CouleurVIP or Color(232, 241, 246)) or Color(255, 255, 255, 30)
  if sur and action then fond = Color(255, 255, 255) end
  draw.RoundedBox(26 * s, tx, by, pw - 60 * s, 52 * s, fond)
  draw.SimpleText(txt, "ArkPeche_14", tx + (pw - 60 * s) / 2, by + 26 * s, action and Color(16, 19, 26) or blanc(200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANNEAU:PaintBadges(W, H, s, mx, my, bouton)
  local pf = P.Profil or {}
  local possede = pf.badges or {}
  local porte = pf.porte or ""
  local n = 0
  for _ in pairs(possede) do n = n + 1 end
  draw.SimpleText(n .. " / " .. #P.Badges .. "  ·  clique un badge obtenu pour le porter", "ArkPeche_12", W - 64 * s, 128 * s, Color(159, 178, 193), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
  local col = 6
  local gx, gy = 64 * s, 160 * s
  local gw = W - 128 * s
  local cw = (gw - (col - 1) * 14 * s) / col
  local ch = (H - gy - 44 * s - 2 * 14 * s) / 3
  for i, b in ipairs(P.Badges) do
    local cx = gx + ((i - 1) % col) * (cw + 14 * s)
    local cy = gy + math.floor((i - 1) / col) * (ch + 14 * s)
    local ok = possede[b.id] ~= nil
    local estPorte = porte == b.id
    local sur = bouton(cx, cy, cw, ch, function()
      if not ok then return end
      net.Start("ArkPeche_ChoixBadge") net.WriteString(estPorte and "" or b.id) net.SendToServer()
      surface.PlaySound("ark_peche/ui_clic.wav")
    end)
    draw.RoundedBox(16 * s, cx, cy, cw, ch, estPorte and Color(107, 182, 255, 34) or Color(255, 255, 255, ok and (sur and 16 or 9) or 4))
    if estPorte then surface.SetDrawColor(107, 182, 255, 230) surface.DrawOutlinedRect(cx, cy, cw, ch, 1) end
    if b.id == "vip" then surface.SetDrawColor(255, 207, 90, 120) surface.DrawOutlinedRect(cx, cy, cw, ch, 1) end
    local ic = math.min(cw, ch) * 0.58
    if ok then
      surface.SetMaterial(MAT.halo)
      surface.SetDrawColor(255, 255, 255, 30)
      surface.DrawTexturedRect(cx + cw / 2 - ic, cy + 16 * s + ic / 2 - ic, ic * 2, ic * 2)
    end
    surface.SetMaterial(P.IconeBadge(b.id))
    if ok then surface.SetDrawColor(255, 255, 255) else surface.SetDrawColor(0, 0, 0, 200) end
    surface.DrawTexturedRect(cx + cw / 2 - ic / 2, cy + 16 * s, ic, ic)
    draw.SimpleText(b.nom, "ArkPeche_14", cx + cw / 2, cy + ch - 52 * s, ok and blanc() or Color(120, 136, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText(estPorte and "PORTÉ" or b.condition, "ArkPeche_10", cx + cw / 2, cy + ch - 26 * s, estPorte and Color(107, 182, 255) or Color(142, 162, 178), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
  end
end

-- TAUX DE DROP (Slayn, 15/11/2026) : la chance de chaque poisson quand ça mord, par eau et par moment, calculée
-- comme le serveur la tire (sv_peche, P.Tirer) avec la canne en main (le bambou sinon).
local MOMENTS = {{"jour", "Jour"}, {"aube", "Aube · soir"}, {"nuit", "Nuit"}}
local NOM_MOMENT = {jour = "le jour", aube = "l'aube ou le crépuscule", nuit = "la nuit"}
local function tauxEau(eau, moment, canne)
  local l, total = {}, 0
  for _, e in ipairs(P.Especes) do
    if e.eau == eau and (e.rarete < 6 or canne.mythique) then
      local w = P.Raretes[e.rarete].poids * (1 + (canne.chance or 0) * 0.12 * (e.rarete - 1))
      if e.periode ~= "toujours" and e.periode ~= moment then w = w * 0.2 end
      local n = 0
      for _, f in ipairs(P.Especes) do if f.eau == eau and f.rarete == e.rarete then n = n + 1 end end
      l[e.id] = w / n
      total = total + w / n
    end
  end
  for id, w in pairs(l) do l[id] = w / total * 100 end
  return l
end
local function pct(v)
  if not v then return "—" end
  return (string.gsub(string.format(v < 1 and "%.2f %%" or "%.1f %%", v), "%.", ","))
end

-- Les taux et leurs textes ne dependent que de la canne et de la config : calcules
-- une fois, pas a chaque image (six tauxEau et une soixantaine de format + gsub).
local cacheTaux = {}
local function TauxEau(eau, canne)
  local c = cacheTaux
  if c.canne ~= canne or c.chance ~= canne.chance or c.mythique ~= canne.mythique
     or c.especes ~= P.Especes or c.raretes ~= P.Raretes then
    c = { canne = canne, chance = canne.chance, mythique = canne.mythique, especes = P.Especes, raretes = P.Raretes }
    cacheTaux = c
  end
  local r = c[eau]
  if not r then
    r = { especes = {} }
    for _, e in ipairs(P.Especes) do if e.eau == eau then r.especes[#r.especes + 1] = e end end
    for i, m in ipairs(MOMENTS) do
      local t, txt = tauxEau(eau, m[1], canne), {}
      for _, e in ipairs(r.especes) do txt[e.id] = pct(t[e.id]) end
      r[i] = txt
    end
    c[eau] = r
  end
  return r
end

function PANNEAU:PaintTaux(W, H, s)
  local canne = (P.CanneActive and P.CanneActive(LocalPlayer())) or P.CanneParId.bambou
  local moment = P.Moment and P.Moment() or "jour"
  local x0, y0 = 64 * s, 140 * s
  draw.SimpleText(string.format("Avec ta canne : %s   ·   %d %% des lancers ne donnent rien   ·   en ce moment : %s",
    canne.nom, math.Round((P.ChanceRien or 0.6) * 100), NOM_MOMENT[moment] or moment),
    "ArkPeche_12", x0, y0, Color(159, 178, 193), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local colw = (W - 128 * s - 24 * s) / 2
  local LIGNE = 34 * s
  for k, eau in ipairs({"lac", "mer"}) do
    local px, py = x0 + (k - 1) * (colw + 24 * s), y0 + 34 * s
    local taux = TauxEau(eau, canne)
    local especes = taux.especes
    draw.RoundedBox(22 * s, px, py, colw, 70 * s + #especes * LIGNE, Color(255, 255, 255, 11))
    draw.SimpleText(eau == "lac" and "LAC" or "MER", "ArkPeche_14", px + 24 * s, py + 22 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    local cR = px + colw * 0.40
    local cM = {px + colw * 0.63, px + colw * 0.77, px + colw * 0.90}
    for i, m in ipairs(MOMENTS) do
      draw.SimpleText(string.upper(m[2]), "ArkPeche_10", cM[i], py + 26 * s, m[1] == moment and Color(127, 216, 166) or Color(142, 162, 178),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    for j, e in ipairs(especes) do
      local ry = py + 58 * s + (j - 1) * LIGNE
      if j % 2 == 0 then draw.RoundedBox(8 * s, px + 12 * s, ry - 5 * s, colw - 24 * s, LIGNE - 2 * s, Color(255, 255, 255, 6)) end
      local R = P.Raretes[e.rarete]
      draw.SimpleText(e.nom, "ArkPeche_12b", px + 24 * s, ry + 11 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
      draw.SimpleText(R.court, "ArkPeche_10", cR, ry + 11 * s, R.couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
      for i, m in ipairs(MOMENTS) do
        draw.SimpleText(taux[i][e.id], "ArkPeche_12", cM[i], ry + 11 * s, m[1] == moment and blanc() or Color(185, 200, 212),
          TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      end
    end
  end
end

function PANNEAU:PaintProfil(W, H, s, mx, my, bouton)
  local pf = P.Profil or {}
  local xp, niv = pf.xp or 0, pf.niveau or 1
  local titre = P.Titre(niv)
  local x0, y0 = 64 * s, 140 * s
  local colw = (W - 128 * s - 2 * 24 * s) / 3
  local hh = 440 * s
  -- niveau
  draw.RoundedBox(22 * s, x0, y0, colw, hh, Color(255, 255, 255, 11))
  local a0, a1 = P.XPPourNiveau(niv), P.XPPourNiveau(niv + 1)
  local k = niv >= P.NiveauMax and 1 or math.Clamp((xp - a0) / math.max(1, a1 - a0), 0, 1)
  local cx, cy = x0 + 120 * s, y0 + 130 * s
  P.Arc(cx, cy, 82 * s, 10 * s, -90, 270, Color(255, 255, 255, 30), 64)
  P.Arc(cx, cy, 82 * s, 10 * s, -90, -90 + 360 * k, Color(107, 182, 255), 64)
  draw.SimpleText("NIVEAU", "ArkPeche_10", cx, cy - 30 * s, Color(159, 178, 193), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  draw.SimpleText(niv, "ArkPeche_64", cx, cy + 8 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  draw.SimpleText(titre, "ArkPeche_30", x0 + 230 * s, y0 + 80 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  draw.SimpleText(string.Comma(xp - a0) .. " / " .. string.Comma(a1 - a0) .. " XP", "ArkPeche_14", x0 + 230 * s, y0 + 128 * s, Color(169, 188, 203), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local prochain
  for _, t in ipairs(P.Titres) do if t[1] > niv then prochain = t break end end
  if prochain then draw.SimpleText("Prochain titre : " .. prochain[2] .. " (niveau " .. prochain[1] .. ")", "ArkPeche_12", x0 + 230 * s, y0 + 160 * s, Color(142, 162, 178), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
  local st = pf.stats or {}
  local esp = 0
  for _ in pairs(P.Carnet.carnet or {}) do esp = esp + 1 end
  local nd = 0
  for _ in pairs(pf.dores or {}) do nd = nd + 1 end
  local pg = st.plusGros and st.plusGros.id and P.ParId[st.plusGros.id]
  local cases = {{"PRISES", tostring(pf.total or 0)}, {"ESPÈCES", esp .. " / " .. #P.Especes}, {"DORÉS", tostring(nd)},
    {"PLUS GROS", pg and (pg.nom .. " · " .. math.Round(st.plusGros.cm) .. " cm") or "—"}}
  local bw = (colw - 48 * s - 10 * s) / 2
  for i, c in ipairs(cases) do
    local bx = x0 + 24 * s + ((i - 1) % 2) * (bw + 10 * s)
    local by = y0 + 250 * s + math.floor((i - 1) / 2) * 86 * s
    draw.RoundedBox(14 * s, bx, by, bw, 76 * s, Color(255, 255, 255, 12))
    draw.SimpleText(c[1], "ArkPeche_10", bx + 16 * s, by + 14 * s, Color(142, 162, 178), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(c[2], i == 4 and "ArkPeche_14" or "ArkPeche_24", bx + 16 * s, by + 36 * s, i == 3 and Color(245, 196, 81) or blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  end
  -- défis du jour
  local dx = x0 + colw + 24 * s
  draw.RoundedBox(22 * s, dx, y0, colw, hh, Color(255, 255, 255, 11))
  draw.SimpleText("DÉFIS DU JOUR", "ArkPeche_10", dx + 28 * s, y0 + 28 * s, Color(143, 179, 201), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local h = tonumber(os.date("%H")) or 0
  draw.SimpleText("Nouveaux dans " .. (24 - h) .. " h", "ArkPeche_12", dx + colw - 28 * s, y0 + 26 * s, Color(142, 162, 178), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
  local liste = (pf.defis and pf.defis.liste) or {}
  for i, d in ipairs(liste) do
    local ry = y0 + 66 * s + (i - 1) * 120 * s
    local okd = d.ok
    draw.RoundedBox(14 * s, dx + 24 * s, ry, colw - 48 * s, 106 * s, okd and Color(127, 216, 166, 26) or Color(255, 255, 255, 12))
    draw.SimpleText(P.TexteDefi(d), "ArkPeche_16", dx + 42 * s, ry + 16 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("+" .. d.xp .. " XP", "ArkPeche_14", dx + colw - 42 * s, ry + 16 * s, okd and Color(127, 216, 166) or Color(107, 182, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    local bw2 = colw - 84 * s
    draw.RoundedBox(3, dx + 42 * s, ry + 56 * s, bw2, 6 * s, Color(255, 255, 255, 26))
    draw.RoundedBox(3, dx + 42 * s, ry + 56 * s, bw2 * math.Clamp(d.fait / d.n, 0, 1), 6 * s, okd and Color(127, 216, 166) or Color(107, 182, 255))
    draw.SimpleText(okd and "Réussi" or (d.fait .. " / " .. d.n), "ArkPeche_12", dx + 42 * s, ry + 72 * s, Color(159, 178, 193), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  end
  -- badge porté
  local bx = dx + colw + 24 * s
  draw.RoundedBox(22 * s, bx, y0, colw, hh, Color(255, 255, 255, 11))
  draw.SimpleText("BADGE PORTÉ", "ArkPeche_10", bx + colw / 2, y0 + 28 * s, Color(143, 179, 201), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
  local porte = pf.porte or ""
  if porte ~= "" and P.BadgeParId[porte] then
    surface.SetMaterial(MAT.halo)
    surface.SetDrawColor(107, 182, 255, 50)
    surface.DrawTexturedRect(bx + colw / 2 - 200 * s, y0 + 30 * s, 400 * s, 340 * s)
    surface.SetMaterial(P.IconeBadge(porte))
    surface.SetDrawColor(255, 255, 255)
    surface.DrawTexturedRect(bx + colw / 2 - 110 * s, y0 + 70 * s, 220 * s, 220 * s)
    draw.SimpleText(P.BadgeParId[porte].nom, "ArkPeche_24", bx + colw / 2, y0 + 310 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    draw.SimpleText("Visible sur ton personnage", "ArkPeche_12", bx + colw / 2, y0 + 350 * s, Color(159, 178, 193), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
  else
    draw.SimpleText("Aucun badge porté", "ArkPeche_16", bx + colw / 2, y0 + hh / 2, Color(142, 162, 178), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  end
  -- prochaines récompenses
  local ry = y0 + hh + 24 * s
  draw.RoundedBox(22 * s, x0, ry, W - 128 * s, H - ry - 44 * s, Color(255, 255, 255, 8))
  draw.SimpleText("PROCHAINES RÉCOMPENSES", "ArkPeche_10", x0 + 28 * s, ry + 26 * s, Color(143, 179, 201), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local a_venir = {}
  for _, c in ipairs(P.Cannes) do
    local lvl = P.NiveauCanne[c.id]
    if lvl and lvl > niv then a_venir[#a_venir + 1] = {lvl, c} end
  end
  table.sort(a_venir, function(p1, p2) return p1[1] < p2[1] end)
  local rw = (W - 128 * s - 56 * s - 3 * 16 * s) / 4
  for i = 1, math.min(4, #a_venir) do
    local it = a_venir[i]
    local rx = x0 + 28 * s + (i - 1) * (rw + 16 * s)
    local yy = ry + 60 * s
    draw.RoundedBox(14 * s, rx, yy, rw, math.min(H - yy - 72 * s, 140 * s), Color(255, 255, 255, 10))
    surface.SetMaterial(iconeCanne(it[2].id, 0))
    surface.SetDrawColor(255, 255, 255, 170)
    surface.DrawTexturedRect(rx + 12 * s, yy + 10 * s, rw - 24 * s, (rw - 24 * s) * 192 / 1024)
    draw.SimpleText(it[2].nom, "ArkPeche_14", rx + 16 * s, yy + 74 * s, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("Niveau " .. it[1], "ArkPeche_12", rx + 16 * s, yy + 102 * s, Color(107, 182, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  end
end


function PANNEAU:OnMousePressed(code)
  if code ~= MOUSE_LEFT then return end
  local mx, my = self:CursorPos()
  for i = #(self.cliquables or {}), 1, -1 do
    local b = self.cliquables[i]
    if zone(mx, my, b[1], b[2], b[3], b[4]) then b[5]() return end
  end
end

vgui.Register("ArkPecheCarnet", PANNEAU, "EditablePanel")

function P.OuvrirCarnet(onglet)
  if IsValid(P.PanneauCarnet) then P.PanneauCarnet:Remove() end
  if P.ServeurPret and not P.ServeurPret() then return end
  if IsValid(LocalPlayer()) and not LocalPlayer():Alive() then return end
  P.PanneauCarnet = vgui.Create("ArkPecheCarnet")
  if onglet then P.PanneauCarnet.onglet = onglet P.PanneauCarnet:Rafraichir() end
  return P.PanneauCarnet
end

-- la commande ouvre ou ferme (bind possible : menu des touches, « Carnet de pêche »)
concommand.Add("ark_peche_carnet", function()
  local p = P.PanneauCarnet
  if IsValid(p) and not p.ferme then p:Fermer() return end
  P.OuvrirCarnet()
end)
-- !peche, !cannes, !cuisine : interceptés par le serveur (sv_arkaia.lua), qui renvoie l'onglet à ouvrir
net.Receive("ArkPeche_OuvrirCarnet", function()
  local onglet = net.ReadString()
  P.OuvrirCarnet(onglet ~= "" and onglet or nil)
end)
-- le pêcheur (PNJ ark_peche_pecheur) : l'onglet Cannes en mode achat
net.Receive("ArkPeche_Boutique", function()
  local p = P.OuvrirCarnet("cannes")
  if IsValid(p) then p.boutique = true end
end)

-- LE CARNET SUR UNE TOUCHE (Slayn, 14/11/2026) : F10 par défaut, aucune action du jeu ne la prend ;
-- chacun la change dans le menu des touches. Le défaut ne se pose que si le joueur n'a pas déjà mis F10
-- sur une autre action (sinon un appui ferait les deux). Aussi : clic droit canne en main, !peche.
local DEFAUT = "f10"
local function DefautLibre()
  for _, b in ipairs(ARK_KEYBINDINGS.Binds) do
    local k = (Ark_PlayerKeybinds and Ark_PlayerKeybinds[b.id]) or b.default
    if b.id ~= "peche_carnet" and string.lower(k or "") == DEFAUT then return false end
  end
  return true
end
local function DeclarerTouche()
  if not (ARK_KEYBINDINGS and istable(ARK_KEYBINDINGS.Binds)) then return false end
  for _, b in ipairs(ARK_KEYBINDINGS.Binds) do if b.id == "peche_carnet" then return true end end
  table.insert(ARK_KEYBINDINGS.Binds, { id = "peche_carnet", name = "Carnet de pêche (catalogue)",
    default = DefautLibre() and DEFAUT or "", cmd = "ark_peche_carnet" })
  hook.Run("ARK_KeybindsChanged")
  return true
end
-- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
if not DeclarerTouche() then hook.Add("InitPostEntity", "ArkPeche_Touche", function() DeclarerTouche() end) end

-- ---------------------------------------------------------------------------- péremption sur les cases du sac
-- (Slayn, 15/11/2026) Le temps qui reste à un poisson ou à un plat avant qu'il s'avarie ou pourrisse : une pastille en
-- haut de sa case, lisible d'un coup d'œil (point d'accroche ArkInv_DessinerCase, ark_inventaire/cl_inv_menu.lua).
-- Vert tant qu'il reste plus de 6 h, orange ensuite, rouge (et qui bat) dans la dernière heure.
local C_PEREMPTION = {rouge = Color(255, 107, 91), or_ = Color(245, 196, 81), vert = Color(132, 220, 160), fond = Color(8, 12, 18, 230)}
hook.Add("ArkInv_DessinerCase", "ArkPeche_Peremption", function(item, x, y, w, h)
  local r = P.RestantObjet and P.RestantObjet(item)
  if not r then return end
  local txt, col
  if r <= 0 then txt, col = "PÉRIMÉ", C_PEREMPTION.rouge
  elseif r < 3600 then txt, col = math.max(1, math.floor(r / 60)) .. " min", C_PEREMPTION.rouge
  elseif r < 86400 then txt, col = math.floor(r / 3600) .. " h", r < 6 * 3600 and C_PEREMPTION.or_ or C_PEREMPTION.vert
  else txt, col = math.floor(r / 86400) .. " j " .. math.floor((r % 86400) / 3600) .. " h", C_PEREMPTION.vert end
  local police = h >= 100 and "ArkPeche_16" or "ArkPeche_14"
  surface.SetFont(police)
  local tw, th = surface.GetTextSize(txt)
  if tw + th > w * 0.94 then
    police = "ArkPeche_12b"
    surface.SetFont(police)
    tw, th = surface.GetTextSize(txt)
  end
  local pw, ph = math.min(w * 0.94, tw + th), th + 2
  local px, py = math.floor(x + (w - pw) / 2), math.floor(y + h * 0.05)
  local a = 255
  if r < 3600 then a = 150 + 105 * math.abs(math.sin(RealTime() * 3)) end
  draw.RoundedBox(math.floor(ph / 2), px, py, pw, ph, C_PEREMPTION.fond)
  draw.RoundedBox(math.floor(ph / 2), px, py, pw, ph, Color(col.r, col.g, col.b, 55))
  draw.SimpleText(txt, police, x + w / 2, py + ph / 2, Color(col.r, col.g, col.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

