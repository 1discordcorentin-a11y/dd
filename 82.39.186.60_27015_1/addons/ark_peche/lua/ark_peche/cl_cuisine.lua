-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/cl_cuisine.lua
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

-- Cuisine côté client : choix de recette, QTE (laver, couper, griller, laquer, four, mijoter, dresser), plats.
-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(12, 18, 25, 236), Color(159, 178, 193), Color(127, 216, 166), Color(143, 179, 201),
    Color(255, 255, 255, 40) }

local P = ARK_PECHE
local C = P.Client
local MAT = P.MAT
local ombre = P.Ombre

P.Cuisine = P.Cuisine or {gardemanger = {}, recettes = {}, bourriche = {}}
local Q -- QTE en cours

local function blanc(a) return Color(255, 255, 255, a or 255) end
local function souris() return gui.MousePos() end
local function appuye(b) return input.IsMouseDown(b) end
local function son(s, v, t) surface.PlaySound(s) end

-- ---------------------------------------------------------------------------- ce que donne un plat (garde-manger)
-- Une ligne courte à droite des étoiles du plat : faim, PV, et le boost de la recette avec sa durée, lus au panel
-- d'équilibrage (sh_cuisine_reglages.lua, les mêmes chiffres que le serveur applique). Le texte est construit une
-- fois par (recette, étoiles), refait quand le panel change ; le dessin ne fait que le relire (aucune allocation).
local POLICE_EFFETS = "ArkUI_Tiny"
local COL_EFFETS = Color(159, 178, 193)
local COL_EFFETS_TOXIQUE = Color(170, 230, 110)
local textesEffets = {}
hook.Add("ARK_EQ_ValuesSynced", "ArkCuisine_TextesEffets", function() textesEffets = {} end)

local function nombre(x)
  x = math.Round(x * 10) / 10
  if x == math.floor(x) then return tostring(math.floor(x)) end
  return (string.gsub(string.format("%.1f", x), "%.", ","))
end

local function construireTexte(rid, e, toxique)
  local R = P.EffetsRepas(rid, e, toxique)
  if toxique then
    return "-" .. nombre(R.toxique.pv * 100) .. " % PV · +" .. nombre(R.faim) .. " faim"
  end
  local t = {"+" .. nombre(R.faim) .. " faim"}
  local pv = R.pvEtoile * R.etoiles + R.pvBonus
  if pv > 0 then t[#t + 1] = "+" .. nombre(pv * 100) .. " % PV" end
  local B = R.boost
  if B and B.actif then
    local b = {}
    if B.vitesse > 0 then b[#b + 1] = "vitesse +" .. nombre(B.vitesse * 100) .. " %" end
    if B.physique > 0 then b[#b + 1] = "dégâts +" .. nombre(B.physique * 100) .. " %" end
    if B.jutsu > 0 then b[#b + 1] = "jutsu +" .. nombre(B.jutsu * 100) .. " %" end
    if B.resistance > 0 then b[#b + 1] = "résistance +" .. nombre(B.resistance * 100) .. " %" end
    if B.immunite then b[#b + 1] = "anti-brûlure" end
    t[#t + 1] = table.concat(b, ", ") .. " pendant " .. nombre(B.duree) .. " s"
  end
  if B and B.annule then t[#t + 1] = "éteint les brûlures" end
  return table.concat(t, " · ")
end

--- Entrée {texte, w, coupe} du plat ; `coupe` est le texte tenu dans la largeur `w` (refait si elle change).
local function texteEffets(rid, e, toxique)
  rid = rid or ""
  local cle = toxique and "t" or (tonumber(e) or 0)
  local parRecette = textesEffets[rid]
  if not parRecette then parRecette = {} textesEffets[rid] = parRecette end
  local entree = parRecette[cle]
  if not entree then
    entree = {texte = construireTexte(rid, e, toxique), w = -1}
    parRecette[cle] = entree
  end
  return entree
end

-- largeur de ce qui précède la ligne (« ★★★ » ou « Toxique »), mesurée une fois par résolution
local largeurEtoiles, largeurToxique, largeursH = 0, 0, -1
local function dessinerEffets(pl, x, y, maxW, s)
  if ScrH() ~= largeursH then
    surface.SetFont("ArkPeche_14")
    largeurEtoiles = surface.GetTextSize("★★★")
    largeurToxique = surface.GetTextSize("Toxique")
    largeursH = ScrH()
  end
  local entree = texteEffets(pl.r, pl.e, pl.toxique)
  local decalage = (pl.toxique and largeurToxique or largeurEtoiles) + 14 * s
  x = x + decalage
  maxW = maxW - decalage
  if entree.w ~= maxW then
    entree.w = maxW
    local coupe = entree.texte
    surface.SetFont(POLICE_EFFETS)
    if surface.GetTextSize(coupe) > maxW then
      while #coupe > 1 do
        coupe = string.gsub(coupe, "[%z\1-\127\192-\255][\128-\191]*$", "") -- un caractère UTF-8 entier
        if surface.GetTextSize(coupe .. "…") <= maxW then break end
      end
      coupe = coupe .. "…"
    end
    entree.coupe = coupe
  end
  draw.SimpleText(entree.coupe, POLICE_EFFETS, x, y, pl.toxique and COL_EFFETS_TOXIQUE or (ARK_UI and ARK_UI.MUTED or COL_EFFETS), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

net.Receive("ArkCuisine_Donnees", function()
  local n = net.ReadUInt(32)
  P.Cuisine = util.JSONToTable(util.Decompress(net.ReadData(n)) or "") or {}
  P.Cuisine.gardemanger = P.Cuisine.gardemanger or {}
  P.Cuisine.recettes = P.Cuisine.recettes or {}
  P.Cuisine.bourriche = P.Cuisine.bourriche or {}
  if IsValid(P.PanneauChoix) then P.PanneauChoix:Rafraichir() end
end)

-- ---------------------------------------------------------------------------- composition 3D des plats
local pool = {}
local function piece(pl, i, m)
  local e = pl[i]
  if not IsValid(e) then e = ClientsideModel(m, RENDERGROUP_OPAQUE) e:SetNoDraw(true) pl[i] = e end
  if e:GetModel() ~= m then e:SetModel(m) e.ArkEch = nil e.ArkSeq = nil end
  return e
end
P.PoolPieces = pool

--- `debut` : décalage dans la réserve commune, ou une table = réserve propre (plat posé).
function P.DessinerComposition(L, pos, ang, ech, masque, debut)
  local pl = pool
  if istable(debut) then pl, debut = debut, 0 end
  debut = debut or 0
  for i, it in ipairs(L) do
    if not (masque and masque[i]) then
      local e = piece(pl, debut + i, it.m)
      local wp, wa = LocalToWorld(it.p * ech, it.a, pos, ang)
      e:SetPos(wp)
      e:SetAngles(wa)
      local sc = it.s * ech
      if e.ArkEch ~= sc then e:SetModelScale(sc, 0) e.ArkEch = sc end
      e:SetSkin(it.skin or 0)
      if it.poisson and not e.ArkSeq then e:ResetSequence(e:LookupSequence("tenu")) e.ArkSeq = true end
      e:SetupBones()
      e:DrawModel()
    end
  end
end

--- Libère la réserve propre d'un plat posé (appelé à sa suppression côté client).
function P.LibererPieces(pl)
  for _, e in pairs(pl or {}) do if IsValid(e) then e:Remove() end end
end

local GARNITURES = {daikon = true, shiso = true, wasabi = true, citron = true, gari = true}
local function estGarniture(it)
  for g in pairs(GARNITURES) do if string.find(it.m, "cuisine_" .. g, 1, true) then return g end end
end

function P.NomPlat(rid, pid)
  local r = P.RecetteParId[rid]
  local e = P.ParId[pid]
  if rid == "tessa" or rid == "kabayaki" then return r.nom end
  return r.nom .. " · " .. (e and e.nom or "")
end

-- plat posé (entité)
local DIST_PLAT2 = 1500 * 1500
function P.DessinerPlatEnt(ent)
  if ARK_PasseRefraction then return end
  if ent:GetPos():DistToSqr(EyePos()) > DIST_PLAT2 then ent:DrawModel() return end
  local r, p, e = ent:GetNW2String("Recette"), ent:GetNW2String("Poisson"), ent:GetNW2Int("Etoiles")
  local cle = r .. "|" .. p .. "|" .. e
  if ent.ArkCompoCle ~= cle then ent.ArkCompo = P.CompositionPlat(r, p, e) ent.ArkCompoCle = cle end
  ent.ArkPieces = ent.ArkPieces or {}
  P.DessinerComposition(ent.ArkCompo, ent:GetPos(), ent:GetAngles(), 1, nil, ent.ArkPieces)
  local ply = LocalPlayer()
  if ply:GetEyeTrace().Entity == ent and ply:GetPos():DistToSqr(ent:GetPos()) < 160 * 160 then
    local a = Angle(0, ply:EyeAngles().y - 90, 90)
    cam.Start3D2D(ent:GetPos() + Vector(0, 0, 14), a, 0.06)
      draw.SimpleText(P.NomPlat(ent:GetNW2String("Recette"), ent:GetNW2String("Poisson")), "ArkPeche_30", 0, 0, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      -- un fugu mal découpé se voit avant d'être mangé
      if ent:GetNW2Bool("Toxique", false) then
        draw.SimpleText("Toxique   ·   E : manger", "ArkPeche_20", 0, 46, Color(170, 230, 110), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      else
        draw.SimpleText(string.rep("★", ent:GetNW2Int("Etoiles")) .. string.rep("☆", 3 - ent:GetNW2Int("Etoiles")) .. "   ·   E : manger", "ArkPeche_20", 0, 46, Color(245, 196, 81), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      end
    cam.End3D2D()
  end
end

-- ---------------------------------------------------------------------------- postes : ambiance + repère « étape suivante »
local feux = {kamado = Color(255, 120, 40), shichirin = Color(255, 110, 40), marmite = Color(255, 120, 50)}
local MAT_EAU = CreateMaterial("ark_cuisine_eau_q", "UnlitGeneric", {["$basetexture"] = "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_eau",
  ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1"})
local MAT_HUILE = CreateMaterial("ark_cuisine_huile_q", "UnlitGeneric", {["$basetexture"] = "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_huile",
  ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1"})
-- nappe de liquide (eau, huile) posée dans un bac du prop : rect = {coin min, coin max} locaux, même z
local function surfaceLiquide(ent, rect, mat, col)
  local a, b = rect[1], rect[2]
  local z = a.z + math.sin(CurTime() * 2) * 0.05
  render.SetMaterial(mat)
  render.DrawQuad(ent:LocalToWorld(Vector(a.x, a.y, z)), ent:LocalToWorld(Vector(a.x, b.y, z)), ent:LocalToWorld(Vector(b.x, b.y, z)), ent:LocalToWorld(Vector(b.x, a.y, z)), col)
  render.DrawQuad(ent:LocalToWorld(Vector(b.x, a.y, z)), ent:LocalToWorld(Vector(b.x, b.y, z)), ent:LocalToWorld(Vector(a.x, b.y, z)), ent:LocalToWorld(Vector(a.x, a.y, z)), col)
end
P.SurfaceLiquide = surfaceLiquide
local emetteur
local function em(p)
  if not emetteur or not emetteur:IsValid() then emetteur = ParticleEmitter(p, false) end
  emetteur:SetPos(p)
  return emetteur
end

function P.EtapeCourante()
  local st = P.Cuisine.etat
  if not st then return nil end
  local r = P.RecetteParId[st.r]
  if not r then return nil end
  local et = P.EtapeInfo(r, st.etape)
  return et, P.Etapes[et], r, st
end

function P.DessinerPoste(ent)
  local id = ent.ArkPoste
  local fc = feux[id]
  if fc and ent.ArkImgFeu ~= FrameNumber() and not ARK_PasseRefraction and EyePos():DistToSqr(ent:GetPos()) < 1500 * 1500 then
    ent.ArkImgFeu = FrameNumber()
    local intens = (Q and Q.ent == ent and Q.chaleur) or 0.5
    local dl = DynamicLight(ent:EntIndex())
    if dl then
      dl.pos = ent:LocalToWorld(Vector(id == "kamado" and 10 or 0, 0, id == "kamado" and 20 or (id == "marmite" and 6 or 30)))
      dl.r, dl.g, dl.b = fc.r, fc.g, fc.b
      dl.brightness = 0.5 + intens * 1.3
      dl.decay = 1000
      dl.size = 90 + intens * 90
      dl.dietime = CurTime() + 0.1
    end
    ent.ArkBraise = (ent.ArkBraise or 0) + FrameTime() * (4 + intens * 18)
    while ent.ArkBraise >= 1 do
      ent.ArkBraise = ent.ArkBraise - 1
      local p = ent:LocalToWorld(Vector(math.Rand(-6, 6), math.Rand(-6, 6), id == "kamado" and 14 or (id == "marmite" and 3 or 16)))
      local x = em(p):Add(MAT.lueur, p)
      if x then x:SetVelocity(VectorRand() * 6 + Vector(0, 0, math.Rand(15, 35))) x:SetDieTime(math.Rand(0.6, 1.4)) x:SetStartAlpha(255) x:SetEndAlpha(0)
        x:SetStartSize(math.Rand(0.6, 1.4)) x:SetEndSize(0) x:SetColor(255, math.random(120, 180), 50) end
    end
    if id == "kamado" and math.random() < FrameTime() * 4 then
      local p = ent:LocalToWorld(Vector(-14, 0, 62))
      local x = em(p):Add(MAT.brume, p)
      if x then x:SetVelocity(Vector(0, 0, 18) + VectorRand() * 4) x:SetDieTime(3) x:SetStartAlpha(70) x:SetEndAlpha(0) x:SetStartSize(4) x:SetEndSize(22) x:SetColor(160, 160, 165) end
    end
  end
  local PO = P.Postes[id]
  if PO and EyePos():DistToSqr(ent:GetPos()) < 1200 * 1200 then
    if PO.eau then
      surfaceLiquide(ent, PO.eau, MAT_EAU, Color(170, 210, 235, 150))
      if math.random() < FrameTime() * (Q and Q.ent == ent and 40 or 10) then
        local pr = ent:LocalToWorld(PO.robinet)
        local x = em(pr):Add(MAT.goutte, pr)
        if x then x:SetVelocity(Vector(0, 0, -30)) x:SetGravity(Vector(0, 0, -400)) x:SetDieTime(0.35) x:SetStartAlpha(220) x:SetEndAlpha(80) x:SetStartSize(0.6) x:SetEndSize(0.5) x:SetColor(200, 230, 255) end
      end
    end
    if PO.huile then
      local chaud = (Q and Q.ent == ent and Q.temp) or 0.25
      -- huile dorée et translucide : on devine le fond de la cuve ; plus sombre quand elle chauffe
      surfaceLiquide(ent, PO.huile, MAT_HUILE, Color(150 - chaud * 30, 112 - chaud * 30, 40, 175))
      render.SetMaterial(MAT.lueur)
      for k = 1, 3 do
        local t = CurTime() * 0.4 + k * 2.1
        local a, b = PO.huile[1], PO.huile[2]
        local lp = Vector(Lerp(0.5 + math.sin(t) * 0.35, a.x, b.x), Lerp(0.5 + math.cos(t * 1.3) * 0.35, a.y, b.y), a.z + 0.05)
        render.DrawSprite(ent:LocalToWorld(lp), 6, 6, Color(255, 220, 140, 40))
      end
    end
    if PO.planche then
      local b = piece(pool, 1990 + ent:EntIndex() % 9, "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_planche_seule.mdl")
      b:SetPos(ent:LocalToWorld(PO.planche))
      b:SetAngles(ent:LocalToWorldAngles(Angle(0, 90, 0)))
      b:SetModelScale(1, 0)
      b:SetSkin(0)
      b:DrawModel()
    end
  end
  -- repère de l'étape suivante
  local et, info = P.EtapeCourante()
  local ply = LocalPlayer()
  local dist = ply:GetPos():DistToSqr(ent:GetPos())
  if dist < 700 * 700 and not Q then
    local suivant = info and info.poste == id
    local regarde = ply:GetEyeTrace().Entity == ent and dist < 180 * 180
    if suivant or regarde then
      local a = Angle(0, EyeAngles().y - 90, 90)
      local pl = (P.Postes[id] and P.Postes[id].plan) or Vector(0, 0, 30)
      local rustique = id == "kamado" or id == "marmite" or id == "shichirin"
      local lp = rustique and Vector(0, 0, (id == "kamado" and 72 or (id == "marmite" and 58 or 50))) or Vector(26, pl.y, pl.z + 20)
      cam.Start3D2D(ent:LocalToWorld(lp + Vector(0, 0, math.sin(CurTime() * 3) * 1.2)), a, 0.07)
        if suivant then
          draw.RoundedBox(26, -170, -30, 340, 60, Color(14, 20, 28, 210))
          draw.SimpleText(info.nom, "ArkPeche_30", 0, -2, Color(127, 216, 166), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
          if regarde then draw.SimpleText("E", "ArkPeche_20", 0, 46, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
        else
          draw.SimpleText(P.Postes[id].nom, "ArkPeche_24", 0, 0, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
          draw.SimpleText("E : cuisiner", "ArkPeche_16", 0, 34, Color(200, 215, 225), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
      cam.End3D2D()
    end
  end
end

-- ---------------------------------------------------------------------------- ouverture d'un poste
net.Receive("ArkCuisine_Ouvrir", function()
  local poste, ent = net.ReadString(), net.ReadEntity()
  timer.Simple(0.05, function()
    if not IsValid(ent) then return end
    local et, info, r = P.EtapeCourante()
    if not et then
      P.OuvrirChoix(ent)
    elseif P.EtapeAccepte(et, poste) then
      P.DemarrerQTE(et, ent)
    else
      P.MsgCuisine = {txt = "D'abord : " .. info.nom .. " (" .. P.NomsPostes(et) .. ")", t = CurTime()}
      son("ark_peche/cuisine_qte_ko.wav")
    end
  end)
end)

-- ---------------------------------------------------------------------------- choix de la recette
local CHOIX = {}
function CHOIX:Init()
  local W, H = math.min(1180, ScrW() - 80), math.min(720, ScrH() - 80)
  self:SetSize(W, H)
  self:Center()
  self:MakePopup()
  self:SetKeyboardInputEnabled(false)
  self.sel = nil
  self.poisson = nil
  self.ouvert = SysTime()
  surface.PlaySound("ark_peche/ui_ouvrir.wav")
end
function CHOIX:Rafraichir() end

function CHOIX:Paint(W, H)
  local s = 1
  local x0, y0 = self:LocalToScreen(0, 0)
  P.Flou(x0, y0, 3, 6)
  draw.RoundedBox(22, 0, 0, W, H, _CP[1])
  surface.SetDrawColor(255, 255, 255, 18)
  surface.DrawOutlinedRect(0, 0, W, H, 1)
  local mx, my = self:CursorPos()
  self.cl = {}
  local function bouton(x, y, w, h, fn) self.cl[#self.cl + 1] = {x, y, w, h, fn} return mx >= x and mx <= x + w and my >= y and my <= y + h end
  draw.SimpleText("Que cuisiner ?", "ArkPeche_30", 32, 26, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  draw.SimpleText(#P.Cuisine.bourriche .. " poisson(s) dans la bourriche", "ArkPeche_12", 32, 66, _CP[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  -- recettes
  local cw, ch = (W - 64 - 3 * 12) / 4, 150
  for i, r in ipairs(P.Recettes) do
    local cx, cy = 32 + ((i - 1) % 4) * (cw + 12), 100 + math.floor((i - 1) / 4) * (ch + 12)
    local dispo = 0
    for _, f in ipairs(P.Cuisine.bourriche) do local e = P.ParId[f.id] if e and r.accepte(e) then dispo = dispo + 1 end end
    local sel = self.sel == r.id
    local sur = bouton(cx, cy, cw, ch, function() self.sel = r.id self.poisson = nil surface.PlaySound("ark_peche/ui_clic.wav") end)
    draw.RoundedBox(16, cx, cy, cw, ch, Color(255, 255, 255, sel and 26 or (sur and 14 or 7)))
    if sel then surface.SetDrawColor(127, 216, 166, 220) surface.DrawOutlinedRect(cx, cy, cw, ch, 1) end
    draw.SimpleText(r.nom, "ArkPeche_20", cx + 18, cy + 16, dispo > 0 and blanc() or Color(140, 155, 168), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(r.desc, "ArkPeche_12", cx + 18, cy + 48, _CP[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    local chaine = {}
    for k = 1, #r.etapes do local et = P.EtapeInfo(r, k) chaine[#chaine + 1] = P.Etapes[et].nom end
    draw.SimpleText(table.concat(chaine, "  ›  "), "ArkPeche_10", cx + 18, cy + 84, _CP[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    local best = P.Cuisine.recettes[r.id] and P.Cuisine.recettes[r.id].best or 0
    draw.SimpleText(string.rep("★", best) .. string.rep("☆", 3 - best), "ArkPeche_16", cx + 18, cy + ch - 34, Color(245, 196, 81, best > 0 and 255 or 90), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(dispo > 0 and (dispo .. " poisson(s)") or "Aucun poisson adapté", "ArkPeche_12", cx + cw - 18, cy + ch - 30, dispo > 0 and Color(200, 215, 225) or Color(140, 155, 168), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
  end
  -- poissons compatibles
  local py = 100 + 2 * (ch + 12) + 8
  draw.SimpleText("POISSON", "ArkPeche_10", 32, py, _CP[4], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
  local r = self.sel and P.RecetteParId[self.sel]
  local fx = 32
  local n = 0
  for idx, f in ipairs(P.Cuisine.bourriche) do
    local e = P.ParId[f.id]
    if r and e and r.accepte(e) and n < 7 then
      n = n + 1
      local w = 140
      local sel = self.poisson == idx
      local sur = bouton(fx, py + 22, w, 110, function() self.poisson = idx surface.PlaySound("ark_peche/ui_clic.wav") end)
      draw.RoundedBox(14, fx, py + 22, w, 110, Color(255, 255, 255, sel and 28 or (sur and 14 or 7)))
      if sel then surface.SetDrawColor(127, 216, 166, 220) surface.DrawOutlinedRect(fx, py + 22, w, 110, 1) end
      surface.SetMaterial(P.Icone(e.id))
      surface.SetDrawColor(f.dore and Color(255, 215, 110) or blanc())
      surface.DrawTexturedRect(fx + 10, py + 30, w - 20, (w - 20) / 2)
      draw.SimpleText(e.nom, "ArkPeche_12b", fx + 12, py + 92, blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      draw.SimpleText(math.Round(f.cm) .. " cm" .. (f.dore and "  · DORÉ" or ""), "ArkPeche_10", fx + 12, py + 112, f.dore and Color(255, 215, 110) or Color(159, 178, 193), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      fx = fx + w + 10
    end
  end
  if r and n == 0 then draw.SimpleText("Pêche d'abord un poisson adapté à cette recette.", "ArkPeche_14", 32, py + 40, _CP[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
  if not r then draw.SimpleText("Choisis une recette.", "ArkPeche_14", 32, py + 40, _CP[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
  -- commencer
  local ok = r and self.poisson
  local bw = 260
  local sur = bouton(W - 32 - bw, H - 32 - 54, bw, 54, function()
    if not ok then return end
    net.Start("ArkCuisine_Commencer") net.WriteString(self.sel) net.WriteUInt(self.poisson, 8) net.SendToServer()
    surface.PlaySound("ark_peche/ui_ouvrir.wav")
    self:Remove()
  end)
  draw.RoundedBox(27, W - 32 - bw, H - 32 - 54, bw, 54, ok and (sur and blanc() or Color(232, 241, 246)) or Color(255, 255, 255, 25))
  draw.SimpleText("COMMENCER", "ArkPeche_14", W - 32 - bw / 2, H - 32 - 27, ok and Color(16, 19, 26) or blanc(140), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
function CHOIX:OnMousePressed(code)
  if code ~= MOUSE_LEFT then return end
  local mx, my = self:CursorPos()
  for i = #(self.cl or {}), 1, -1 do
    local b = self.cl[i]
    if mx >= b[1] and mx <= b[1] + b[3] and my >= b[2] and my <= b[2] + b[4] then b[5]() return end
  end
end
vgui.Register("ArkCuisineChoix", CHOIX, "EditablePanel")

function P.OuvrirChoix(ent)
  if IsValid(P.PanneauChoix) then P.PanneauChoix:Remove() end
  P.PanneauChoix = vgui.Create("ArkCuisineChoix")
  P.PanneauChoix.ent = ent
end

-- ---------------------------------------------------------------------------- moteur des QTE
local function aimCurseur()
  local x, y = souris()
  return x, y
end

-- PROJECTION A LA MAIN (15/11/2026). Vector:ToScreen et gui.ScreenToVector ne sont justes que dans HUDPaint : dans
-- Think (Q.maj, ou se testent frottements, coupes, clics) et dans le Paint du panneau, ils rendaient des positions
-- hors ecran (mesure chez Slayn : -1929,-1451 au lieu de 960,540). Laver ne lavait pas, les taches ne se voyaient
-- pas. La vue est relevee en HUDPaint (render.GetViewSetup, fov 4:3 « unscaled ») ; repli : camera du QTE, fov 60.
local VUE = {}
hook.Add("HUDPaint", "ArkCuisine_Vue", function()
  if not Q then return end
  local v = render.GetViewSetup()
  VUE.o, VUE.a, VUE.f, VUE.t = v.origin, v.angles, v.fov_unscaled or v.fov, RealTime()
end)
local function vueQTE()
  if VUE.t and RealTime() - VUE.t < 0.25 then return VUE.o, VUE.a, VUE.f end
  if Q and Q.camPos and Q.camAng then return Q.camPos, Q.camAng, 60 end
end
local function echelleVue(f) return ScrH() * 0.5 / (math.tan(math.rad(f) * 0.5) * 0.75) end

local function planMonde(ent, z)
  -- intersection du rayon souris avec le plan horizontal z (monde)
  local x, y = souris()
  local dir
  local o, a, f = vueQTE()
  if o then
    local k = echelleVue(f)
    dir = a:Forward() + a:Right() * ((x - ScrW() * 0.5) / k) - a:Up() * ((y - ScrH() * 0.5) / k)
    dir:Normalize()
  else
    dir = gui.ScreenToVector(x, y)
    o = Q and Q.camPos or EyePos()
  end
  if math.abs(dir.z) < 1e-4 then return nil end
  local t = (z - o.z) / dir.z
  if t < 0 then return nil end
  return o + dir * t
end

local function surEcran(p)
  local o, a, f = vueQTE()
  if not o then
    local s = p:ToScreen()
    return s.x, s.y, s.visible
  end
  local d = p - o
  local df = d:Dot(a:Forward())
  if df < 0.01 then return -9999, -9999, false end
  local k = echelleVue(f)
  local W, H = ScrW(), ScrH()
  local x, y = W * 0.5 + k * d:Dot(a:Right()) / df, H * 0.5 - k * d:Dot(a:Up()) / df
  return x, y, x >= 0 and x <= W and y >= 0 and y <= H
end

local function modeleQ(nom, m)
  Q.modeles = Q.modeles or {}
  local e = Q.modeles[nom]
  if not IsValid(e) then e = ClientsideModel(m, RENDERGROUP_OPAQUE) e:SetNoDraw(true) Q.modeles[nom] = e end
  if e:GetModel() ~= m then e:SetModel(m) end
  return e
end

local function finir(score)
  if not Q or Q.fini then return end
  Q.fini = true
  Q.score = math.Clamp(score, 0, 1)
  Q.tFin = CurTime()
  net.Start("ArkCuisine_Etape") net.WriteFloat(Q.score) net.WriteFloat(CurTime() - Q.t0) net.WriteEntity(Q.ent) net.SendToServer()
  surface.PlaySound(Q.score >= 0.6 and "ark_peche/cuisine_qte_ok.wav" or "ark_peche/cuisine_qte_ko.wav")
  if Q.boucle then Q.boucle:Stop() end
  if Q.boucle2 then Q.boucle2:Stop() end
  local q = Q
  timer.Simple(1.6, function()
    if Q == q and Q.fini then P.AnnulerQTE() end
  end)
end
P.FinirQTE = finir
function P.QTECourant() return Q end

-- poisson posé à plat, en travers du poste (tête à droite de l'écran), centré sur ses vraies bornes
local function posePoisson(roll)
  local f = Q.poisson
  local ang = f.ent:LocalToWorldAngles(Angle(0, 90, roll))
  local pos = f.surf + Vector(0, 0, f.W * 0.5) - LocalToWorld(f.c * f.ech, Angle(), Vector(), ang)
  return pos, ang
end

local function placerPoisson(ent, lp, maxLong, skin)
  local st = P.Cuisine.etat
  local esp = P.ParId[st.p]
  local m = modeleQ("poisson", esp.modele)
  m:SetSkin(skin or (st.dore and 1 or 0))
  m:ResetSequence(m:LookupSequence("tenu"))
  local mn, mx = m:GetModelBounds()
  local ech = math.Clamp(maxLong / math.max(1, mx.x - mn.x), 0.2, 3)
  m:SetModelScale(ech, 0)
  Q.poisson = {m = m, ent = ent, ech = ech, mn = mn, mx = mx, c = (mn + mx) / 2,
    L = (mx.x - mn.x) * ech, H = (mx.z - mn.z) * ech, W = (mx.y - mn.y) * ech, surf = ent:LocalToWorld(lp)}
  local pos, ang = posePoisson(90)
  Q.poisson.pos, Q.poisson.ang = pos, ang
  Q.poisson.top = Q.poisson.surf.z + Q.poisson.W
  m:SetPos(pos)
  m:SetAngles(ang)
  return m
end

-- point du poisson (x : -1 queue .. 1 tête, y : -1 ventre .. 1 dos) sur sa face visible, dans le monde
local function pointPoisson(ent, x, y)
  local f = Q.poisson
  local lp = Vector(f.c.x + x * (f.mx.x - f.mn.x) * 0.46, f.c.y, f.c.z + y * (f.mx.z - f.mn.z) * 0.4) * f.ech
  local w = LocalToWorld(lp, Angle(), f.pos, f.ang)
  w.z = f.top + 0.1
  return w
end

P.SurEcran = surEcran
-- segment épais à l'écran
function P.Trait(x1, y1, x2, y2, ep, col)
  local dx, dy = x2 - x1, y2 - y1
  local L = math.sqrt(dx * dx + dy * dy)
  if L < 0.01 then return end
  local nx, ny = -dy / L * ep * 0.5, dx / L * ep * 0.5
  surface.SetDrawColor(col)
  draw.NoTexture()
  local q = {{x = x1 + nx, y = y1 + ny}, {x = x2 + nx, y = y2 + ny}, {x = x2 - nx, y = y2 - ny}, {x = x1 - nx, y = y1 - ny}}
  local aire = 0
  for i = 1, 4 do local u, v = q[i], q[i % 4 + 1] aire = aire + u.x * v.y - v.x * u.y end
  if aire < 0 then q = {q[4], q[3], q[2], q[1]} end
  surface.DrawPoly(q)
end
function P.PointEcran(x, y) return surEcran(pointPoisson(Q.ent, x, y)) end

-- panneau d'entrée (souris libre) + HUD des QTE
local PQ = {}
function PQ:Init() self:SetSize(ScrW(), ScrH()) self:SetPos(0, 0) self:MakePopup() self:SetKeyboardInputEnabled(false) self:SetCursor("blank") end
function PQ:OnMousePressed(c) if Q and Q.clic then Q.clic(c, true) end end
function PQ:OnMouseReleased(c) if Q and Q.clic then Q.clic(c, false) end end
--- Arrête le QTE en cours (Échap, poste disparu, mort) : sons, modèles, panneau. La recette reste
--- en cours côté serveur : on la reprend au poste.
function P.AnnulerQTE()
  local q = Q
  Q = nil
  if not q then return end
  if q.boucle then q.boucle:Stop() end
  if q.boucle2 then q.boucle2:Stop() end
  for _, e in pairs(q.modeles or {}) do if IsValid(e) then e:Remove() end end
  if IsValid(q.panneau) then q.panneau:Remove() end
end

-- Échap : ferme le QTE ou le choix de recette, sans ouvrir le menu Échap du serveur
local function Echap()
  if Q then P.AnnulerQTE() return true end
  if IsValid(P.PanneauChoix) then P.PanneauChoix:Remove() return true end
end
hook.Add("ARK_EscapeCapture", "ArkCuisine_Echap", function() if Echap() then return true end end)
hook.Add("OnPauseMenuShow", "ArkCuisine_Echap", function() if Echap() then return false end end)

-- pendant un QTE : la vue de jeu d'Arkaïa cède la place au gros plan, ses touches sont en pause et on
-- ne marche pas (le clavier n'est plus capturé : chat et voix restent possibles)
ARK_CAM_CEDE = ARK_CAM_CEDE or {}
ARK_CAM_CEDE.ArkCuisine = function(ply) return ply == LocalPlayer() and Q ~= nil and IsValid(Q.ent) end
ARK_KEYBINDINGS_SUSPENSION = ARK_KEYBINDINGS_SUSPENSION or {}
ARK_KEYBINDINGS_SUSPENSION.ArkCuisine = function() return Q ~= nil end
hook.Add("CreateMove", "ArkCuisine_Immobile", function(cmd)
  if not Q then return end
  cmd:ClearMovement()
  cmd:RemoveKey(IN_JUMP)
  cmd:RemoveKey(IN_DUCK)
end)
function PQ:Paint(W, H)
  if not Q then return end
  local s = H / 1080
  local et = P.Etapes[Q.type]
  local st = P.Cuisine.etat
  local r = st and P.RecetteParId[st.r]
  if r then
    ombre(r.nom:upper() .. "  ·  ÉTAPE " .. (Q.etapeNum or st.etape) .. " / " .. #r.etapes, "ArkPeche_12b", W / 2, 44 * s, Color(200, 215, 225), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end
  ombre(et.nom, "ArkPeche_40", W / 2, 66 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3)
  ombre(Q.aide or et.verbe, "ArkPeche_14", W / 2, 128 * s, Color(220, 230, 238), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  if Q.duree then
    local k = math.Clamp(1 - (CurTime() - Q.t0) / Q.duree, 0, 1)
    draw.RoundedBox(2, W / 2 - 200 * s, 162 * s, 400 * s, 4 * s, _CP[5])
    draw.RoundedBox(2, W / 2 - 200 * s, 162 * s, 400 * s * k, 4 * s, k > 0.25 and Color(127, 216, 166) or Color(255, 107, 91))
  end
  if Q.hud and not Q.fini then Q.hud(W, H, s) end
  if Q.fini then
    local a = math.Clamp((CurTime() - Q.tFin) / 0.25, 0, 1)
    local txt = Q.score >= 0.95 and "PARFAIT" or (Q.score >= 0.75 and "TRÈS BIEN" or (Q.score >= 0.5 and "BIEN" or "RATÉ"))
    local col = Q.score >= 0.75 and Color(245, 196, 81) or (Q.score >= 0.5 and Color(127, 216, 166) or Color(255, 107, 91))
    ombre(txt, "ArkPeche_64", W / 2, H * 0.42, Color(col.r, col.g, col.b, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 4)
    ombre(math.Round(Q.score * 100) .. " %", "ArkPeche_24", W / 2, H * 0.42 + 60 * s, blanc(230 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
  end
  -- curseur
  local mx, my = souris()
  if Q.curseur ~= false then
    P.Arc(mx, my, 10 * s, 2 * s, 0, 360, blanc(220), 24)
    draw.RoundedBox(3, mx - 2, my - 2, 4, 4, blanc())
  end
end
vgui.Register("ArkCuisineQTE", PQ, "EditablePanel")

hook.Add("CalcView", "ArkCuisine_Cam", function(ply, pos, ang, fov)
  if not Q or not IsValid(Q.ent) then return end
  local p = P.Postes[Q.ent.ArkPoste]
  local cp = Q.ent:LocalToWorld(Q.cam and Q.cam[1] or p.cam[1])
  local cv = Q.ent:LocalToWorld(Q.cam and Q.cam[2] or p.cam[2])
  Q.camPos = Q.camPos and LerpVector(FrameTime() * 6, Q.camPos, cp) or LerpVector(0.2, pos, cp)
  local a = (cv - Q.camPos):Angle()
  Q.camAng = Q.camAng and LerpAngle(FrameTime() * 6, Q.camAng, a) or a
  return {origin = Q.camPos, angles = Q.camAng, fov = 60, drawviewer = true}
end)
hook.Add("ShouldDrawLocalPlayer", "ArkCuisine_Cam", function() if Q then return true end end)
hook.Add("HUDShouldDraw", "ArkCuisine_HUD", function(n) if Q and (n == "CHudHealth" or n == "CHudBattery" or n == "CHudCrosshair" or n == "CHudWeaponSelection") then return false end end)

hook.Add("PostDrawOpaqueRenderables", "ArkCuisine_Scene", function(prof, _, ciel3D)
  if prof or ciel3D or not Q or not IsValid(Q.ent) then return end
  if Q.dessiner3d then Q.dessiner3d() end
end)

hook.Add("Think", "ArkCuisine_Think", function()
  if not Q then return end
  if not IsValid(Q.ent) or not LocalPlayer():Alive() then P.AnnulerQTE() return end
  if Q.fini then return end
  if Q.maj then Q.maj(FrameTime()) end
  if Q.duree and CurTime() - Q.t0 > Q.duree and Q.tempsEcoule then Q.tempsEcoule() end
end)

-- ---------------------------------------------------------------------------- les QTE
local QTE = {}

-- LAVER : frotter les salissures
QTE.laver = function(ent)
  placerPoisson(ent, Q.planLocal - Vector(0, 0, 2.2), 22)
  Q.duree = 10
  Q.taches = {}
  local rng = math.random
  for i = 1, 7 do Q.taches[i] = {x = rng() * 1.3 - 0.7, y = rng() * 0.7 - 0.38, sale = 1, r = math.Rand(0.8, 1.2)} end
  Q.boucle = CreateSound(LocalPlayer(), "ark_peche/cuisine_eau.wav")
  Q.boucle:PlayEx(0, 100)
  local px, py = souris()
  Q.maj = function(dt)
    local mx, my = souris()
    local d = math.sqrt((mx - px) ^ 2 + (my - py) ^ 2)
    px, py = mx, my
    local frotte = appuye(MOUSE_LEFT) and d > 1
    Q.boucle:ChangeVolume(frotte and math.min(1, d / 30) or 0, 0.1)
    local reste = 0
    for _, t in ipairs(Q.taches) do
      local sx, sy = surEcran(pointPoisson(ent, t.x, t.y))
      if frotte and (mx - sx) ^ 2 + (my - sy) ^ 2 < (60 * t.r) ^ 2 then
        t.sale = math.max(0, t.sale - d * 0.0016)
        if math.random() < 0.3 then P.Gouttes(pointPoisson(ent, t.x, t.y), 2, 30, 0.6) end
      end
      reste = reste + t.sale
    end
    Q.reste = reste / #Q.taches
    if Q.reste <= 0.02 then finir(0.7 + 0.3 * math.Clamp(1 - (CurTime() - Q.t0 - 2) / 8, 0, 1)) end
  end
  Q.tempsEcoule = function() finir((1 - (Q.reste or 1)) * 0.7) end
  Q.dessiner3d = function() Q.poisson.m:DrawModel() end
  Q.hud = function(W, H, s)
    for _, t in ipairs(Q.taches) do
      if t.sale > 0.02 then
        local sx, sy = surEcran(pointPoisson(ent, t.x, t.y))
        local r = 62 * t.r * s
        surface.SetMaterial(MAT.halo)
        surface.SetDrawColor(92, 74, 40, 255 * t.sale)
        surface.DrawTexturedRect(sx - r, sy - r * 0.8, r * 2, r * 1.6)
        surface.SetDrawColor(58, 70, 32, 240 * t.sale)
        surface.DrawTexturedRect(sx - r * 0.55, sy - r * 0.45, r * 1.1, r * 0.9)
        surface.SetMaterial(MAT.disque)
        for k = 1, 5 do
          local a = k * 1.3 + t.r * 7
          surface.SetDrawColor(40, 34, 22, 220 * t.sale)
          surface.DrawTexturedRect(sx + math.cos(a) * r * 0.45 - 3 * s, sy + math.sin(a) * r * 0.35 - 3 * s, 6 * s, 6 * s)
        end
      end
    end
    if appuye(MOUSE_LEFT) then
      local mx, my = souris()
      surface.SetMaterial(MAT.halo)
      for k = 1, 6 do
        local a = CurTime() * 9 + k
        surface.SetDrawColor(235, 245, 255, 120)
        surface.DrawTexturedRect(mx + math.cos(a) * 26 * s - 10 * s, my + math.sin(a * 1.3) * 18 * s - 10 * s, 20 * s, 20 * s)
      end
    end
    ombre("Propre : " .. math.Round((1 - (Q.reste or 1)) * 100) .. " %", "ArkPeche_16", W / 2, H - 120 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
    ombre("Clic gauche maintenu + bouge la souris pour frotter", "ArkPeche_12", W / 2, H - 86 * s, Color(210, 222, 232), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end
end

-- COUPER : suivre les traits au couteau
QTE.couper = function(ent, type_)
  placerPoisson(ent, Q.planLocal, 26)
  local r = P.RecetteParId[P.Cuisine.etat.r]
  local lignes = P.Coupes[type_] or P.Coupes.tranches
  Q.lignes = {}
  for i, l in ipairs(lignes) do Q.lignes[i] = {a = {l[1], l[2]}, b = {l[3], l[4]}, score = nil, trace = {}} end
  Q.i = 1
  Q.tol = (r and r.precision) and 9 or 16
  Q.duree = 6 + #lignes * 3
  local couteau = modeleQ("couteau", "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_couteau.mdl")
  Q.boucle = CreateSound(LocalPlayer(), "ark_peche/cuisine_glisse.wav")
  Q.boucle:PlayEx(0, 100)
  local function ecran(l, k) return surEcran(pointPoisson(ent, l[k][1], l[k][2])) end
  local function distSeg(px, py, ax, ay, bx, by)
    local vx, vy = bx - ax, by - ay
    local L2 = vx * vx + vy * vy
    local t = math.Clamp(((px - ax) * vx + (py - ay) * vy) / math.max(L2, 1), 0, 1)
    local qx, qy = ax + vx * t, ay + vy * t
    return math.sqrt((px - qx) ^ 2 + (py - qy) ^ 2), t
  end
  local function evaluer(l)
    local ax, ay = ecran(l, "a")
    local bx, by = ecran(l, "b")
    local somme, tmax = 0, 0
    for _, p in ipairs(l.pts) do
      local d, t = distSeg(p[1], p[2], ax, ay, bx, by)
      somme = somme + d
      tmax = math.max(tmax, t)
    end
    local moy = somme / math.max(1, #l.pts)
    local couverture = math.Clamp(tmax / 0.9, 0, 1)
    l.score = math.Clamp(1 - moy / (Q.tol * 2.2), 0, 1) * couverture
    l.moy, l.couv, l.npts = moy, couverture, #l.pts
    surface.PlaySound("ark_peche/cuisine_coupe.wav")
    Q.i = Q.i + 1
    if Q.i > #Q.lignes then
      local s = 0
      for _, x in ipairs(Q.lignes) do s = s + x.score end
      finir(s / #Q.lignes)
    end
  end
  Q.clic = function(c, bas)
    if c ~= MOUSE_LEFT or Q.fini then return end
    local l = Q.lignes[Q.i]
    if not l then return end
    local mx, my = souris()
    if bas then
      local ax, ay = ecran(l, "a")
      if (mx - ax) ^ 2 + (my - ay) ^ 2 < 45 ^ 2 then l.pts = {} Q.coupe = true end
    elseif Q.coupe then
      Q.coupe = false
      evaluer(l)
    end
  end
  Q.maj = function(dt)
    local l = Q.lignes[Q.i]
    local mx, my = souris()
    if Q.coupe and l then
      l.pts[#l.pts + 1] = {mx, my}
      local w = planMonde(ent, Q.poisson.top)
      if w then l.trace[#l.trace + 1] = w end
      Q.boucle:ChangeVolume(0.8, 0.05)
      local bx, by = ecran(l, "b")
      if (mx - bx) ^ 2 + (my - by) ^ 2 < 22 ^ 2 and #l.pts > 4 then Q.coupe = false evaluer(l) end
    else
      Q.boucle:ChangeVolume(0, 0.1)
    end
  end
  Q.tempsEcoule = function()
    local s = 0
    for _, x in ipairs(Q.lignes) do s = s + (x.score or 0) end
    finir(s / #Q.lignes)
  end
  Q.dessiner3d = function()
    Q.poisson.m:DrawModel()
    -- traits laissés par la lame
    render.SetColorMaterial()
    for _, l in ipairs(Q.lignes) do
      for k = 2, #l.trace do render.DrawLine(l.trace[k - 1] + Vector(0, 0, 0.2), l.trace[k] + Vector(0, 0, 0.2), Color(120, 30, 30), true) end
    end
    local w = planMonde(ent, Q.poisson.top)
    if w then
      local l = Q.lignes[Q.i] or Q.lignes[#Q.lignes]
      local a = pointPoisson(ent, l.a[1], l.a[2])
      local b = pointPoisson(ent, l.b[1], l.b[2])
      local dir = (b - a):Angle()
      local ka = Angle(Q.coupe and 26 or 10, (Q.camAng and Q.camAng.y or dir.y) + 38, Q.coupe and -8 or -20)
      couteau:SetModelScale(0.7, 0)
      couteau:SetAngles(ka)
      couteau:SetPos(w - ka:Forward() * 4.2 + Vector(0, 0, Q.coupe and 2.2 or 5))
      couteau:DrawModel()
    end
  end
  Q.curseur = false
  Q.hud = function(W, H, s)
    for i, l in ipairs(Q.lignes) do
      local ax, ay = ecran(l, "a")
      local bx, by = ecran(l, "b")
      local actif = i == Q.i
      local col = l.score and Color(127, 216, 166, 140) or (actif and blanc(240) or blanc(70))
      local n = 14
      for k = 0, n - 1 do
        if k % 2 == 0 or l.score then
          local x1, y1, x2, y2 = Lerp(k / n, ax, bx), Lerp(k / n, ay, by), Lerp((k + 1) / n, ax, bx), Lerp((k + 1) / n, ay, by)
          P.Trait(x1, y1, x2, y2, 6 * s, Color(0, 0, 0, col.a * 0.45))
          P.Trait(x1, y1, x2, y2, 3 * s, col)
        end
      end
      if actif and not l.score then
        local r = (14 + math.sin(CurTime() * 6) * 3) * s
        P.Arc(ax, ay, r, 3 * s, 0, 360, Color(127, 216, 166), 28)
        P.Arc(bx, by, 8 * s, 2 * s, 0, 360, blanc(200), 20)
      end
    end
    local l = Q.lignes[Q.i]
    if l and l.pts and Q.coupe then
      for k = 2, #l.pts do P.Trait(l.pts[k - 1][1], l.pts[k - 1][2], l.pts[k][1], l.pts[k][2], 3 * s, Color(255, 230, 160, 230)) end
    end
    ombre("Trait " .. math.min(Q.i, #Q.lignes) .. " / " .. #Q.lignes, "ArkPeche_16", W / 2, H - 120 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
    ombre("Clique sur le rond vert et glisse jusqu'au bout du trait", "ArkPeche_12", W / 2, H - 86 * s, Color(210, 222, 232), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
    local mx, my = souris()
    P.Arc(mx, my, 6 * s, 2 * s, 0, 360, blanc(220), 20)
  end
end

-- jauge verticale avec fenêtre idéale
local function jauge(x, y, w, h, v, a, b, titre, s, col)
  draw.RoundedBox(12 * s, x - 10 * s, y - 10 * s, w + 20 * s, h + 48 * s, Color(10, 15, 22, 170))
  draw.RoundedBox(6, x, y, w, h, Color(255, 255, 255, 30))
  draw.RoundedBox(0, x, y + h * (1 - b), w, h * (b - a), Color(127, 216, 166, 90))
  local vv = math.Clamp(v, 0, 1.15)
  draw.RoundedBox(6, x, y + h * (1 - math.min(vv, 1)), w, h * math.min(vv, 1), col or Color(245, 196, 81, 220))
  draw.SimpleText(titre, "ArkPeche_10", x + w / 2, y + h + 10 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- GRILLER : retourner au bon moment
QTE.griller = function(ent)
  placerPoisson(ent, Q.planLocal, 17, 0)
  Q.cote, Q.cuisson, Q.chaleur = 1, {0, 0}, 0.5
  Q.duree = 26
  Q.roll = 90
  Q.boucle = CreateSound(LocalPlayer(), "ark_peche/cuisine_grille.wav")
  Q.boucle:PlayEx(0.5, 100)
  local A, B = 0.62, 0.82
  local function noter(v) return math.Clamp(1 - math.abs(v - 0.72) / 0.32, 0, 1) end
  Q.clic = function(c, bas)
    if c ~= MOUSE_LEFT or not bas or Q.fini then return end
    if Q.cote == 1 then
      Q.cote = 2
      Q.tFlip = CurTime()
      surface.PlaySound("ark_peche/cuisine_retourne.wav")
    else
      finir((noter(Q.cuisson[1]) + noter(Q.cuisson[2])) / 2)
    end
  end
  Q.maj = function(dt)
    local evente = appuye(MOUSE_RIGHT)
    Q.chaleur = Lerp(dt * 2, Q.chaleur, evente and 1 or 0.45)
    Q.cuisson[Q.cote] = Q.cuisson[Q.cote] + dt * 0.075 * (0.55 + Q.chaleur)
    Q.cuisson[3 - Q.cote] = Q.cuisson[3 - Q.cote] + dt * 0.006
    Q.boucle:ChangeVolume(0.3 + Q.chaleur * 0.6, 0.1)
    local moy = (Q.cuisson[1] + Q.cuisson[2]) / 2
    if math.random() < dt * (3 + moy * 14) then
      local p = Q.poisson.pos + VectorRand() * 3 + Vector(0, 0, 2)
      local x = em(p):Add(MAT.brume, p)
      if x then x:SetVelocity(Vector(0, 0, 14) + VectorRand() * 4) x:SetDieTime(1.8) x:SetStartAlpha(60 + moy * 60) x:SetEndAlpha(0)
        x:SetStartSize(2) x:SetEndSize(10) local g = math.Clamp(200 - moy * 120, 60, 200) x:SetColor(g, g, g) end
    end
    if evente and math.random() < dt * 20 then
      local p = ent:LocalToWorld(Vector(math.Rand(-5, 5), math.Rand(-5, 5), 17))
      local x = em(p):Add(MAT.lueur, p)
      if x then x:SetVelocity(Vector(0, 0, 30)) x:SetDieTime(0.4) x:SetStartAlpha(220) x:SetEndAlpha(0) x:SetStartSize(3) x:SetEndSize(0.5) x:SetColor(255, 130, 40) end
    end
    if Q.cuisson[Q.cote] > 1.25 then finir((noter(Q.cuisson[1]) + noter(Q.cuisson[2])) / 2 * 0.6) end
  end
  Q.tempsEcoule = function() finir((noter(Q.cuisson[1]) + noter(Q.cuisson[2])) / 2 * 0.8) end
  Q.dessiner3d = function()
    local m = Q.poisson.m
    local k = Q.tFlip and math.Clamp((CurTime() - Q.tFlip) / 0.35, 0, 1) or 0
    local roll = Q.cote == 2 and Lerp(k, 90, 270) or 90
    local saut = math.sin(k * math.pi) * 6
    local pos, ang = posePoisson(roll)
    m:SetAngles(ang)
    m:SetPos(pos + Vector(0, 0, saut))
    local v = Q.cuisson[Q.cote == 1 and 2 or 1]
    local vis = math.max(Q.cuisson[1], Q.cuisson[2]) > 0.3
    m:SetSkin(vis and 2 or 0)
    local brul = math.Clamp((math.max(Q.cuisson[1], Q.cuisson[2]) - 0.9) / 0.35, 0, 1)
    render.SetColorModulation(1 - brul * 0.6, 1 - brul * 0.65, 1 - brul * 0.7)
    m:DrawModel()
    render.SetColorModulation(1, 1, 1)
  end
  Q.hud = function(W, H, s)
    local x0 = W - 260 * s
    jauge(x0, H * 0.3, 40 * s, 300 * s, Q.cuisson[1], A, B, "Face 1", s)
    jauge(x0 + 70 * s, H * 0.3, 40 * s, 300 * s, Q.cuisson[2], A, B, "Face 2", s)
    jauge(x0 + 140 * s, H * 0.3, 40 * s, 300 * s, Q.chaleur, 0, 0, "Braises", s, Color(255, 130, 40, 220))
    ombre(Q.cote == 1 and "Clic gauche : retourner" or "Clic gauche : retirer du feu", "ArkPeche_16", W / 2, H - 120 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
    ombre("Clic droit maintenu : éventer les braises · vise la zone verte", "ArkPeche_12", W / 2, H - 86 * s, Color(210, 222, 232), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end
end

-- LAQUER (kabayaki) : badigeonner en rythme
function P.PointNote(n) return Q.poisson.pos - Q.ent:GetRight() * n.x * 10 + Q.ent:GetForward() * n.y * 4 end
QTE.laquer = function(ent)
  local f1 = modeleQ("f1", "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_filet.mdl")
  local f2 = modeleQ("f2", "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_filet.mdl")
  Q.poisson = {pos = ent:LocalToWorld(Q.planLocal + Vector(0, 0, 0.8)), L = 14, H = 6, W = 1, m = f1}
  Q.notes = {}
  for i = 1, 6 do Q.notes[i] = {t = 1.2 + i * 0.85, x = (i % 3) / 2 - 0.5, y = (i % 2 == 0) and 0.35 or -0.35} end
  Q.duree = 8.5
  Q.boucle = CreateSound(LocalPlayer(), "ark_peche/cuisine_grille.wav")
  Q.boucle:PlayEx(0.55, 100)
  local function note(n)
    local d = math.abs((CurTime() - Q.t0) - n.t)
    if d < 0.12 then return 1 elseif d < 0.26 then return 0.6 end
    return 0
  end
  Q.clic = function(c, bas)
    if c ~= MOUSE_LEFT or not bas or Q.fini then return end
    local mx, my = souris()
    for _, n in ipairs(Q.notes) do
      if not n.ok then
        local sx, sy = surEcran(P.PointNote(n))
        if (mx - sx) ^ 2 + (my - sy) ^ 2 < 50 ^ 2 and math.abs((CurTime() - Q.t0) - n.t) < 0.45 then
          n.ok = true n.score = note(n)
          surface.PlaySound(n.score > 0 and "ark_peche/cuisine_qte_ok.wav" or "ark_peche/cuisine_qte_ko.wav")
          return
        end
      end
    end
  end
  Q.maj = function()
    local tt = CurTime() - Q.t0
    local fait = 0
    for _, n in ipairs(Q.notes) do if n.ok or tt > n.t + 0.45 then fait = fait + 1 end end
    if fait == #Q.notes then
      local s = 0
      for _, n in ipairs(Q.notes) do s = s + (n.score or 0) end
      finir(s / #Q.notes)
    end
  end
  Q.tempsEcoule = Q.maj
  Q.dessiner3d = function()
    local tt = CurTime() - Q.t0
    local k = math.Clamp(tt / 7, 0, 1)
    for i, f in ipairs({f1, f2}) do
      f:SetPos(Q.poisson.pos + Q.ent:GetForward() * (i == 1 and 2 or -2))
      f:SetAngles(Q.ent:LocalToWorldAngles(Angle(0, 90, 0)))
      f:SetModelScale(1.25, 0)
      f:SetSkin(k > 0.5 and 6 or 4)
      f:DrawModel()
    end
  end
  Q.hud = function(W, H, s)
    local tt = CurTime() - Q.t0
    for _, n in ipairs(Q.notes) do
      local d = n.t - tt
      if not n.ok and d > -0.45 and d < 1.2 then
        local sx, sy = surEcran(P.PointNote(n))
        P.Arc(sx, sy, 26 * s, 3 * s, 0, 360, Color(255, 200, 120, 220), 28)
        local r = 26 * s * (1 + math.max(0, d) * 2.2)
        P.Arc(sx, sy, r, 2 * s, 0, 360, blanc(160), 28)
      elseif n.ok then
        local sx, sy = surEcran(P.PointNote(n))
        draw.SimpleText(n.score >= 1 and "Parfait" or (n.score > 0 and "Bien" or "Raté"), "ArkPeche_14", sx, sy, n.score > 0 and Color(245, 196, 81) or Color(255, 107, 91), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      end
    end
    ombre("Clique dans le cercle quand l'anneau se referme", "ArkPeche_12", W / 2, H - 86 * s, Color(210, 222, 232), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end
end

-- FOUR (kamado) : garder la température dans la zone, sortir à point
QTE.four = function(ent)
  local f1 = modeleQ("f1", "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_filet.mdl")
  local f2 = modeleQ("f2", "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_filet.mdl")
  local fourneau = ent.ArkPoste == "fourneau"
  local plaque = fourneau and modeleQ("plaque", "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_plaque.mdl")
  Q.poisson = {pos = ent:LocalToWorld(Q.planLocal + Vector(0, 0, fourneau and 0.5 or 0)), L = 12, H = 6, W = 1, m = f1}
  local function flammes(n, force)
    for i = 1, n do
      local p
      if fourneau then
        local a = math.Rand(0, 6.283)
        p = ent:LocalToWorld(Q.planLocal + Vector(math.cos(a) * 9.5, math.sin(a) * 12.5, -0.2))
      else
        p = ent:LocalToWorld(Vector(math.Rand(-10, 10), math.Rand(-10, 10), 12))
      end
      local x = em(p):Add(MAT.lueur, p)
      if x then x:SetVelocity(VectorRand() * 8 * force + Vector(0, 0, 25 + 20 * force)) x:SetDieTime(0.5) x:SetStartAlpha(255) x:SetEndAlpha(0)
        x:SetStartSize(1.4 + force) x:SetEndSize(0)
        if fourneau and math.random() < 0.6 then x:SetColor(90, 150, 255) else x:SetColor(255, 150, 50) end end
    end
  end
  Q.temp, Q.prog, Q.brule, Q.dans, Q.total, Q.chaleur = 0.35, 0, 0, 0, 0, 0.4
  Q.duree = 24
  Q.boucle = CreateSound(LocalPlayer(), "ark_peche/cuisine_feu.wav")
  Q.boucle:PlayEx(0.5, 100)
  local souffle = 0
  Q.clic = function(c, bas)
    if c ~= MOUSE_LEFT or not bas or Q.fini then return end
    if Q.sortie then
      local k = math.Clamp((CurTime() - Q.sortie) / 1.6, 0, 1)
      local note = math.Clamp(1 - math.abs(k - 0.75) / 0.25, 0, 1)
      finir(math.Clamp(0.55 * (Q.dans / math.max(Q.total, 0.1)) + 0.3 * note + 0.15 * (1 - Q.brule), 0, 1))
    end
  end
  Q.maj = function(dt)
    if Q.sortie then
      if CurTime() - Q.sortie > 1.9 then finir(0.55 * (Q.dans / math.max(Q.total, 0.1)) + 0.15 * (1 - Q.brule)) end
      return
    end
    if appuye(MOUSE_LEFT) then
      souffle = souffle + dt
      if souffle > 0.45 then
        souffle = 0
        Q.temp = math.min(1.1, Q.temp + 0.09)
        surface.PlaySound("ark_peche/cuisine_soufflet.wav")
        flammes(10, 1)
      end
    end
    Q.temp = math.max(0, Q.temp - dt * (0.055 + math.max(0, math.sin(CurTime() * 0.7)) * 0.03))
    if fourneau and math.random() < dt * (6 + Q.temp * 30) then flammes(1, Q.temp * 0.6) end
    Q.chaleur = Q.temp
    Q.total = Q.total + dt
    if Q.temp >= 0.55 and Q.temp <= 0.75 then Q.dans = Q.dans + dt Q.prog = Q.prog + dt * 0.1
    elseif Q.temp > 0.75 then Q.brule = math.min(1, Q.brule + dt * (Q.temp - 0.75) * 1.2) Q.prog = Q.prog + dt * 0.12
    else Q.prog = Q.prog + dt * 0.02 end
    Q.boucle:ChangeVolume(0.3 + Q.temp * 0.6, 0.1)
    if Q.prog >= 1 then Q.sortie = CurTime() surface.PlaySound("ark_peche/cuisine_qte_ok.wav") end
  end
  Q.tempsEcoule = function() finir(0.4 * (Q.dans / math.max(Q.total, 0.1))) end
  Q.dessiner3d = function()
    if plaque then
      plaque:SetPos(ent:LocalToWorld(Q.planLocal))
      plaque:SetAngles(ent:GetAngles())
      plaque:DrawModel()
    end
    for i, f in ipairs({f1, f2}) do
      f:SetModelScale(1.5, 0)
      f:SetPos(Q.poisson.pos + Q.ent:GetForward() * (i == 1 and 3.6 or -3.6))
      f:SetAngles(Q.ent:LocalToWorldAngles(Angle(0, 90, 0)))
      f:SetSkin(Q.brule > 0.5 and 5 or (Q.prog > 0.45 and 3 or P.SkinChair(P.Cuisine.etat.p)))
      f:DrawModel()
    end
  end
  Q.hud = function(W, H, s)
    local cx, cy, R = W - 220 * s, H * 0.45, 110 * s
    surface.SetMaterial(MAT.disque)
    surface.SetDrawColor(10, 15, 22, 175)
    surface.DrawTexturedRect(cx - R - 18 * s, cy - R - 18 * s, (R + 18 * s) * 2, (R + 18 * s) * 2)
    P.Arc(cx, cy, R, 14 * s, 135, 405, Color(255, 255, 255, 35), 60)
    P.Arc(cx, cy, R, 14 * s, 135 + 270 * 0.55, 135 + 270 * 0.75, Color(127, 216, 166, 160), 30)
    local a = math.rad(135 + 270 * math.Clamp(Q.temp, 0, 1))
    surface.SetDrawColor(255, 160, 60)
    draw.NoTexture()
    surface.DrawPoly({{x = cx + math.cos(a) * (R - 4 * s), y = cy + math.sin(a) * (R - 4 * s)}, {x = cx + math.cos(a + 1.57) * 6 * s, y = cy + math.sin(a + 1.57) * 6 * s}, {x = cx + math.cos(a - 1.57) * 6 * s, y = cy + math.sin(a - 1.57) * 6 * s}})
    draw.SimpleText("FEU", "ArkPeche_12b", cx, cy + 40 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.RoundedBox(3, W / 2 - 220 * s, H - 160 * s, 440 * s, 8 * s, Color(255, 255, 255, 40))
    draw.RoundedBox(3, W / 2 - 220 * s, H - 160 * s, 440 * s * math.Clamp(Q.prog, 0, 1), 8 * s, Color(245, 196, 81))
    if Q.brule > 0.05 then ombre("Ça brûle !", "ArkPeche_16", W / 2, H - 196 * s, Color(255, 107, 91), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2) end
    if Q.sortie then
      local k = math.Clamp((CurTime() - Q.sortie) / 1.6, 0, 1)
      P.Arc(W / 2, H * 0.5, 70 * s, 6 * s, -90, -90 + 360 * k, Color(245, 196, 81), 48)
      P.Arc(W / 2, H * 0.5, 70 * s, 6 * s, -90 + 360 * 0.6, -90 + 360 * 0.9, Color(127, 216, 166, 120), 24)
      ombre("SORS LE PLAT !", "ArkPeche_30", W / 2, H * 0.5, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3)
    end
    ombre(Q.sortie and "Clic gauche dans la zone verte" or ((fourneau and "Clic gauche maintenu : monter le feu" or "Clic gauche maintenu : soufflet") .. " · garde l'aiguille dans le vert"), "ArkPeche_12", W / 2, H - 86 * s, Color(210, 222, 232), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end
end

-- MIJOTER : frémissement, remuer, écumer
QTE.mijoter = function(ent)
  local liq = modeleQ("liq", "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_liquide.mdl")
  local morceaux = {}
  for i = 1, 4 do morceaux[i] = modeleQ("m" .. i, "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_morceau.mdl") end
  local fourneau = ent.ArkPoste == "fourneau"
  local pot = fourneau and modeleQ("pot", "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_casserole.mdl")
  local R0 = fourneau and 6.2 or 8
  Q.poisson = {pos = ent:LocalToWorld(Q.planLocal + Vector(0, 0, fourneau and 7.4 or 0)), L = 16, H = 16, W = 0}
  Q.feu, Q.dans, Q.total = 0.3, 0, 0
  Q.duree = 16
  Q.remuer, Q.ecume = {t = 4.0, fait = 0, ok = nil}, {t = 9.0, bulles = nil, ok = 0}
  Q.boucle = CreateSound(LocalPlayer(), "ark_peche/cuisine_bouillon.wav")
  Q.boucle:PlayEx(0.3, 100)
  local angPrec
  Q.clic = function(c, bas)
    if c ~= MOUSE_LEFT or not bas or Q.fini or not Q.ecume.bulles then return end
    local mx, my = souris()
    for _, b in ipairs(Q.ecume.bulles) do
      if not b.ok then
        local sx, sy = surEcran(b.p)
        if (mx - sx) ^ 2 + (my - sy) ^ 2 < 40 ^ 2 then b.ok = true Q.ecume.ok = Q.ecume.ok + 1 surface.PlaySound("ark_peche/cuisine_qte_ok.wav") return end
      end
    end
  end
  Q.maj = function(dt)
    local tt = CurTime() - Q.t0
    Q.feu = Lerp(dt * 1.5, Q.feu, appuye(MOUSE_RIGHT) and 1 or 0.15)
    Q.chaleur = Q.feu
    Q.total = Q.total + dt
    if Q.feu >= 0.45 and Q.feu <= 0.7 then Q.dans = Q.dans + dt end
    Q.boucle:ChangeVolume(0.15 + Q.feu * 0.8, 0.1)
    if math.random() < dt * (2 + Q.feu * 30) then
      local p = Q.poisson.pos + Vector(math.Rand(-R0, R0), math.Rand(-R0, R0), 0.4)
      local x = em(p):Add(MAT.goutte, p)
      if x then x:SetVelocity(Vector(0, 0, 6)) x:SetDieTime(0.4) x:SetStartAlpha(220) x:SetEndAlpha(0) x:SetStartSize(0.6 + Q.feu) x:SetEndSize(0) x:SetColor(255, 240, 220) end
      if math.random() < 0.3 then
        local v = em(p):Add(MAT.brume, p + Vector(0, 0, 3))
        if v then v:SetVelocity(Vector(0, 0, 12)) v:SetDieTime(2) v:SetStartAlpha(40) v:SetEndAlpha(0) v:SetStartSize(4) v:SetEndSize(16) v:SetColor(240, 240, 240) end
      end
    end
    -- remuer : tours de souris autour du centre de la marmite
    local R = Q.remuer
    if tt > R.t and R.ok == nil then
      local cx, cy = surEcran(Q.poisson.pos)
      local mx, my = souris()
      local a = math.atan2(my - cy, mx - cx)
      if angPrec then
        local d = math.abs(math.AngleDifference(math.deg(a), math.deg(angPrec)))
        if d < 60 then R.fait = R.fait + d end
      end
      angPrec = a
      if R.fait >= 720 then R.ok = math.Clamp(1 - (tt - R.t - 1.2) / 3, 0.3, 1) surface.PlaySound("ark_peche/cuisine_qte_ok.wav")
      elseif tt > R.t + 4 then R.ok = R.fait / 720 * 0.6 end
    end
    local E2 = Q.ecume
    if tt > E2.t and not E2.bulles then
      E2.bulles = {}
      for i = 1, 3 do E2.bulles[i] = {p = Q.poisson.pos + Vector(math.Rand(-R0, R0) * 0.75, math.Rand(-R0, R0) * 0.75, 0.6)} end
    end
    if tt > 14.5 then
      local score = 0.4 * (Q.dans / math.max(Q.total, 0.1)) + 0.3 * (R.ok or 0) + 0.3 * (E2.ok / 3)
      finir(score)
    end
  end
  Q.tempsEcoule = Q.maj
  Q.dessiner3d = function()
    if pot then
      pot:SetPos(ent:LocalToWorld(Q.planLocal))
      pot:SetAngles(ent:GetAngles())
      pot:DrawModel()
      -- couronne de flammes bleues sous le faitout
      render.SetMaterial(MAT.lueur)
      for k = 0, 11 do
        local a = k / 12 * 6.283 + CurTime() * 0.5
        local h = 1.2 + Q.feu * 2.2 + math.sin(CurTime() * 20 + k) * 0.4
        render.DrawSprite(ent:LocalToWorld(Q.planLocal + Vector(math.cos(a) * 6.5, math.sin(a) * 6.5, 0.2)), h, h * 1.6, Color(80, 140, 255, 200))
      end
    end
    liq:SetPos(Q.poisson.pos + Vector(0, 0, math.sin(CurTime() * 8) * 0.08 * Q.feu))
    liq:SetAngles(Q.ent:GetAngles())
    liq:SetModelScale(fourneau and 1.6 or 1.9, 0)
    liq:SetSkin(2)
    liq:DrawModel()
    for i, m in ipairs(morceaux) do
      local a = CurTime() * (0.4 + (Q.remuer.fait or 0) * 0.0005) + i * 1.57
      m:SetModelScale(fourneau and 1.25 or 1.5, 0)
      m:SetPos(Q.poisson.pos + Vector(math.cos(a) * R0 * 0.68, math.sin(a) * R0 * 0.68, 0.3 + math.sin(CurTime() * 3 + i) * 0.2))
      m:SetAngles(Angle(0, a * 57, 0))
      m:SetSkin((CurTime() - Q.t0) > 6 and 3 or P.SkinChair(P.Cuisine.etat.p))
      m:DrawModel()
    end
    if Q.ecume.bulles then
      render.SetMaterial(MAT.brume)
      for _, b in ipairs(Q.ecume.bulles) do if not b.ok then render.DrawSprite(b.p + Vector(0, 0, 0.6), 7, 7, Color(250, 245, 230, 230)) end end
    end
  end
  Q.hud = function(W, H, s)
    local tt = CurTime() - Q.t0
    jauge(W - 160 * s, H * 0.3, 44 * s, 320 * s, Q.feu, 0.45, 0.7, "Feu", s, Color(255, 130, 40, 220))
    if tt > Q.remuer.t and Q.remuer.ok == nil then
      local cx, cy = surEcran(Q.poisson.pos)
      P.Arc(cx, cy, 120 * s, 4 * s, 0, 360, blanc(60), 48)
      P.Arc(cx, cy, 120 * s, 4 * s, -90, -90 + 360 * math.Clamp(Q.remuer.fait / 720, 0, 1), Color(127, 216, 166), 48)
      ombre("REMUE !", "ArkPeche_30", cx, cy - 150 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3)
    end
    if Q.ecume.bulles and Q.ecume.ok < 3 and tt < Q.ecume.t + 4 then
      ombre("ÉCUME : clique sur la mousse", "ArkPeche_20", W / 2, H * 0.22, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
      for _, b in ipairs(Q.ecume.bulles) do
        if not b.ok then local sx, sy = surEcran(b.p) P.Arc(sx, sy, 22 * s, 2 * s, 0, 360, Color(245, 196, 81), 24) end
      end
    end
    ombre("Clic droit maintenu : attiser · garde le feu dans le vert (frémissement)", "ArkPeche_12", W / 2, H - 86 * s, Color(210, 222, 232), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end
end

-- DRESSER : glisser les garnitures sur l'assiette
QTE.dresser = function(ent)
  local st = P.Cuisine.etat
  local L = P.CompositionPlat(st.r, st.p, 3)
  local base = ent:LocalToWorld(Q.planLocal)
  Q.poisson = {pos = base, L = 20, H = 10, W = 0}
  Q.plat = L
  Q.masque = {}
  Q.garn = {}
  for i, it in ipairs(L) do
    local g = estGarniture(it)
    if g then Q.masque[i] = true Q.garn[#Q.garn + 1] = {i = i, nom = g, place = false} end
  end
  Q.duree = 14
  local NOMS = {daikon = "Daikon", shiso = "Shiso", wasabi = "Wasabi", citron = "Sudachi", gari = "Gingembre"}
  local COUL = {daikon = Color(242, 242, 236), shiso = Color(60, 140, 70), wasabi = Color(140, 184, 74), citron = Color(138, 196, 58), gari = Color(242, 176, 180)}
  local function cible(g)
    local it = Q.plat[g.i]
    return surEcran(LocalToWorld(it.p, it.a, base, Q.ent:GetAngles()))
  end
  local function jeton(k, W, H, s)
    return W - 230 * s, H * 0.28 + (k - 1) * 110 * s
  end
  Q.clic = function(c, bas)
    if c ~= MOUSE_LEFT or Q.fini then return end
    local mx, my = souris()
    local W, H = ScrW(), ScrH()
    local s = H / 1080
    if bas then
      for k, g in ipairs(Q.garn) do
        if not g.place then
          local jx, jy = jeton(k, W, H, s)
          if (mx - jx) ^ 2 + (my - jy) ^ 2 < (46 * s) ^ 2 then Q.tient = g return end
        end
      end
    elseif Q.tient then
      local g = Q.tient
      Q.tient = nil
      local cx, cy = cible(g)
      local d = math.sqrt((mx - cx) ^ 2 + (my - cy) ^ 2)
      if d < 70 * s then
        g.place = true
        g.score = math.Clamp(1 - d / (70 * s), 0, 1) * 0.5 + 0.5
        Q.masque[g.i] = nil
        surface.PlaySound("ark_peche/cuisine_pose.wav")
        local fini = true
        local somme = 0
        for _, x in ipairs(Q.garn) do if not x.place then fini = false else somme = somme + x.score end end
        if fini then finir(somme / math.max(1, #Q.garn) * math.Clamp(1.15 - (CurTime() - Q.t0) / Q.duree * 0.3, 0, 1)) end
      else
        surface.PlaySound("ark_peche/cuisine_qte_ko.wav")
      end
    end
  end
  if #Q.garn == 0 then timer.Simple(0.6, function() finir(1) end) end
  Q.tempsEcoule = function()
    local s = 0
    for _, x in ipairs(Q.garn) do s = s + (x.score or 0) end
    finir(s / math.max(1, #Q.garn) * 0.7)
  end
  Q.dessiner3d = function()
    P.DessinerComposition(Q.plat, base, Q.ent:GetAngles(), 1, Q.masque, 600)
  end
  Q.hud = function(W, H, s)
    for k, g in ipairs(Q.garn) do
      if not g.place then
        local cx, cy = cible(g)
        P.Arc(cx, cy, (18 + math.sin(CurTime() * 5 + k) * 3) * s, 2 * s, 0, 360, Color(COUL[g.nom].r, COUL[g.nom].g, COUL[g.nom].b, 230), 28)
        local jx, jy = jeton(k, W, H, s)
        if Q.tient == g then jx, jy = souris() end
        surface.SetMaterial(MAT.disque)
        surface.SetDrawColor(14, 20, 28, 220)
        surface.DrawTexturedRect(jx - 44 * s, jy - 44 * s, 88 * s, 88 * s)
        surface.SetDrawColor(COUL[g.nom])
        surface.DrawTexturedRect(jx - 26 * s, jy - 26 * s, 52 * s, 52 * s)
        draw.SimpleText(NOMS[g.nom], "ArkPeche_12b", jx, jy + 54 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
      end
    end
    ombre("Glisse chaque garniture sur son cercle", "ArkPeche_12", W / 2, H - 86 * s, Color(210, 222, 232), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end
end

-- FRIRE (friteuse) : huile à bonne température, plonger les morceaux, les sortir dorés
local CHAIR_MDL = "models/slayn/arkaia/arkaia_peche/arkaia_cuisine_morceau.mdl"
function P.PieceFrire(k) -- position monde d'un morceau dans l'huile (créneaux le long de la cuve)
  local off = ({Vector(-3, -6, 0), Vector(2.5, 0, 0), Vector(-2, 6, 0)})[k]
  return Q.ent:LocalToWorld(Q.planLocal + off)
end
QTE.frire = function(ent)
  Q.poisson = {pos = ent:LocalToWorld(Q.planLocal), L = 20, H = 20, W = 0}
  Q.temp, Q.chaleur = 0.42, 0.42
  Q.duree = 26
  Q.pieces = {}
  for k = 1, 3 do Q.pieces[k] = {etat = "attente", c = 0, bon = 0, tot = 0, m = modeleQ("fr" .. k, CHAIR_MDL)} end
  Q.boucle = CreateSound(LocalPlayer(), "ark_peche/cuisine_grille.wav")
  Q.boucle:PlayEx(0.15, 118)
  local function jeton(k, W, H, s) return W - 230 * s, H * 0.3 + (k - 1) * 110 * s end
  local function noter(pc)
    local timing = math.Clamp(1 - math.abs(pc.c - 0.8) / 0.32, 0, 1)
    return timing * (0.45 + 0.55 * pc.bon / math.max(pc.tot, 0.1))
  end
  local function bilan()
    local t = 0
    for _, pc in ipairs(Q.pieces) do t = t + (pc.score or 0) end
    return t / #Q.pieces
  end
  local function toutFini()
    for _, pc in ipairs(Q.pieces) do if pc.etat == "attente" or pc.etat == "huile" then return false end end
    return true
  end
  Q.clic = function(c, bas)
    if c ~= MOUSE_LEFT or not bas or Q.fini then return end
    local mx, my = souris()
    local W, H = ScrW(), ScrH()
    local s = H / 1080
    -- sortir un morceau qui frit
    for k, pc in ipairs(Q.pieces) do
      if pc.etat == "huile" then
        local sx, sy = surEcran(P.PieceFrire(k))
        if (mx - sx) ^ 2 + (my - sy) ^ 2 < (60 * s) ^ 2 then
          pc.etat = "sorti"
          pc.score = noter(pc)
          pc.tSortie = CurTime()
          surface.PlaySound(pc.score >= 0.6 and "ark_peche/cuisine_qte_ok.wav" or "ark_peche/cuisine_qte_ko.wav")
          if toutFini() then finir(bilan()) end
          return
        end
      end
    end
    -- plonger le morceau suivant
    for k, pc in ipairs(Q.pieces) do
      if pc.etat == "attente" then
        local jx, jy = jeton(k, W, H, s)
        if (mx - jx) ^ 2 + (my - jy) ^ 2 < (46 * s) ^ 2 then
          pc.etat = "huile"
          pc.tPlonge = CurTime()
          Q.temp = math.max(0, Q.temp - 0.07) -- un morceau froid fait chuter l'huile
          surface.PlaySound("ark_peche/cuisine_retourne.wav")
          P.Gouttes(P.PieceFrire(k) + Vector(0, 0, 1), 8, 40, 0.5)
          return
        end
      end
    end
  end
  Q.maj = function(dt)
    Q.temp = Lerp(dt * 0.7, Q.temp, appuye(MOUSE_RIGHT) and 1.05 or 0.18)
    Q.chaleur = Q.temp
    local dedans = Q.temp >= 0.55 and Q.temp <= 0.75
    local n = 0
    for k, pc in ipairs(Q.pieces) do
      if pc.etat == "huile" then
        n = n + 1
        pc.c = pc.c + dt * 0.085 * (0.2 + Q.temp * 1.35)
        pc.tot = pc.tot + dt
        if dedans then pc.bon = pc.bon + dt end
        if pc.c > 1.25 then pc.etat = "brule" pc.score = 0 surface.PlaySound("ark_peche/cuisine_qte_ko.wav") if toutFini() then finir(bilan()) end end
        -- bulles de friture
        if math.random() < dt * (10 + Q.temp * 50) then
          local p = P.PieceFrire(k) + Vector(math.Rand(-3, 3), math.Rand(-3, 3), 0.6)
          local x = em(p):Add(MAT.goutte, p)
          if x then x:SetVelocity(Vector(0, 0, 8 + Q.temp * 10) + VectorRand() * 3) x:SetDieTime(0.3) x:SetStartAlpha(230) x:SetEndAlpha(0) x:SetStartSize(0.5 + Q.temp * 0.6) x:SetEndSize(0) x:SetColor(255, 245, 210) end
        end
      end
    end
    Q.boucle:ChangeVolume(0.12 + n * 0.25 + Q.temp * 0.2, 0.1)
    if math.random() < dt * (1 + n * 2) then
      local p = Q.poisson.pos + Vector(math.Rand(-6, 6), math.Rand(-8, 8), 2)
      local v = em(p):Add(MAT.brume, p)
      if v then v:SetVelocity(Vector(0, 0, 14)) v:SetDieTime(1.8) v:SetStartAlpha(35 + n * 10) v:SetEndAlpha(0) v:SetStartSize(3) v:SetEndSize(14) v:SetColor(235, 230, 220) end
    end
  end
  Q.tempsEcoule = function()
    for _, pc in ipairs(Q.pieces) do if pc.etat == "huile" then pc.score = noter(pc) * 0.7 end end
    finir(bilan())
  end
  Q.dessiner3d = function()
    for k, pc in ipairs(Q.pieces) do
      if pc.etat == "huile" or (pc.etat == "sorti" and CurTime() - pc.tSortie < 0.6) or pc.etat == "brule" then
        local m = pc.m
        local p = P.PieceFrire(k)
        local up = 0
        if pc.etat == "sorti" then up = (CurTime() - pc.tSortie) * 24 end
        if pc.etat == "huile" then up = math.Clamp(1 - (CurTime() - pc.tPlonge) / 0.25, 0, 1) * 6 end
        m:SetPos(p + Vector(0, 0, 0.2 + up + math.sin(CurTime() * 6 + k) * 0.15))
        m:SetAngles(Q.ent:LocalToWorldAngles(Angle(0, 90 + k * 25, math.sin(CurTime() * 3 + k) * 4)))
        m:SetModelScale(1.8, 0)
        -- pâte crue (pâle) -> dorée -> brûlée
        if pc.c < 0.2 then m:SetSkin(0) render.SetColorModulation(1.1, 1.08, 1.0)
        elseif pc.c < 1.0 then m:SetSkin(7) local t = 1.25 - (pc.c - 0.2) * 0.35 render.SetColorModulation(t, t, t)
        else m:SetSkin(5) render.SetColorModulation(1, 1, 1) end
        if pc.etat == "brule" then m:SetSkin(5) end
        m:DrawModel()
        render.SetColorModulation(1, 1, 1)
      end
    end
  end
  Q.hud = function(W, H, s)
    jauge(W - 110 * s, H * 0.3, 40 * s, 300 * s, Q.temp, 0.55, 0.75, "Huile", s, Color(255, 190, 70, 220))
    draw.SimpleText(math.Round(120 + Q.temp * 90) .. " °C", "ArkPeche_14", W - 90 * s, H * 0.3 - 30 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    for k, pc in ipairs(Q.pieces) do
      if pc.etat == "attente" then
        local jx, jy = jeton(k, W, H, s)
        surface.SetMaterial(MAT.disque)
        surface.SetDrawColor(14, 20, 28, 220)
        surface.DrawTexturedRect(jx - 44 * s, jy - 44 * s, 88 * s, 88 * s)
        surface.SetDrawColor(240, 220, 170)
        surface.DrawTexturedRect(jx - 24 * s, jy - 18 * s, 48 * s, 36 * s)
        draw.SimpleText("Morceau", "ArkPeche_12b", jx, jy + 54 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
      elseif pc.etat == "huile" then
        local sx, sy = surEcran(P.PieceFrire(k))
        local k2 = math.Clamp(pc.c / 1.1, 0, 1)
        P.Arc(sx, sy, 46 * s, 5 * s, 0, 360, Color(0, 0, 0, 120), 40)
        P.Arc(sx, sy, 46 * s, 5 * s, -90 + 360 * (0.62 / 1.1), -90 + 360 * (0.98 / 1.1), Color(127, 216, 166, 150), 24)
        P.Arc(sx, sy, 46 * s, 5 * s, -90, -90 + 360 * k2, pc.c > 0.98 and Color(255, 107, 91) or Color(245, 196, 81), 40)
        if pc.c >= 0.62 and pc.c <= 0.98 then ombre("SORS-LE !", "ArkPeche_16", sx, sy - 64 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2) end
      elseif pc.etat == "sorti" or pc.etat == "brule" then
        local sx, sy = surEcran(P.PieceFrire(k))
        local txt = pc.etat == "brule" and "Brûlé" or (pc.score >= 0.85 and "Doré" or (pc.score >= 0.5 and "Bien" or "Pâle"))
        draw.SimpleText(txt, "ArkPeche_16", sx, sy - 30 * s, pc.etat == "brule" and Color(255, 107, 91) or Color(245, 196, 81), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      end
    end
    ombre("Clic droit maintenu : chauffer l'huile · clic sur un morceau à droite : le plonger · clic dessus quand il est doré : le sortir", "ArkPeche_12", W / 2, H - 86 * s, Color(210, 222, 232), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  end
end

function P.DemarrerQTE(type_, ent)
  if Q or not QTE[type_] or not IsValid(ent) then return end
  local _, arg
  local st = P.Cuisine.etat
  local r = P.RecetteParId[st.r]
  _, arg = P.EtapeInfo(r, st.etape)
  Q = {type = type_, ent = ent, t0 = CurTime(), modeles = {}, etapeNum = st.etape}
  Q.planLocal, Q.cam = P.Zone(ent.ArkPoste, type_)
  surface.PlaySound("ark_peche/ui_ouvrir.wav")
  Q.panneau = vgui.Create("ArkCuisineQTE")
  QTE[type_](ent, arg)
  Q.t0 = CurTime()
end

-- ---------------------------------------------------------------------------- résultat : le plat
local RES
net.Receive("ArkCuisine_Resultat", function()
  RES = {r = net.ReadString(), p = net.ReadString(), e = net.ReadUInt(2), q = net.ReadFloat(), dore = net.ReadBool(), toxique = net.ReadBool(), nouveau = net.ReadBool(), t = CurTime() + 1.7}
  hook.Run("ArkCuisine_ResultatClient", RES)
  timer.Simple(1.7, function()
    if not RES then return end
    surface.PlaySound(RES.toxique and "ark_peche/cuisine_toxique.wav" or (RES.e == 3 and "ark_peche/cuisine_parfait.wav" or (RES.e >= 1 and "ark_peche/cuisine_reussi.wav" or "ark_peche/cuisine_rate.wav")))
  end)
end)

hook.Add("HUDPaint", "ArkCuisine_Resultat", function()
  if not RES then return end
  local t = CurTime() - RES.t
  if t < 0 then return end
  if t > 5.5 then RES.ferme = RES.ferme or CurTime() end
  local a = math.Clamp(t / 0.35, 0, 1)
  if RES.ferme then a = a * math.Clamp(1 - (CurTime() - RES.ferme) / 0.35, 0, 1) if a <= 0 then RES = nil return end end
  local W, H = ScrW(), ScrH()
  local s = H / 1080
  P.Flou(0, 0, 3, 6 * a)
  surface.SetDrawColor(6, 10, 16, 165 * a)
  surface.DrawRect(0, 0, W, H)
  local col = RES.toxique and Color(150, 220, 90) or (RES.e == 3 and Color(245, 196, 81) or Color(127, 216, 166))
  surface.SetMaterial(MAT.halo)
  surface.SetDrawColor(col.r, col.g, col.b, 110 * a)
  surface.DrawTexturedRect(W / 2 - 480 * s, H * 0.42 - 300 * s, 960 * s, 600 * s)
  -- plat en 3D
  local L = P.CompositionPlat(RES.r, RES.p, RES.e)
  local yaw = CurTime() * 20
  local cp = Vector(-34, 0, 25)
  local vh = H * 0.56
  local vw = vh * 1.7
  cam.Start3D(cp, (Vector(0, 0, 1.5) - cp):Angle(), 50, (W - vw) / 2, H * 0.1, vw, vh, 1, 400)
    cam.IgnoreZ(true)
    render.SetBlend(a)
    P.Eclairage(Vector(0, 0, 2))
    P.DessinerComposition(L, Vector(0, 0, 0), Angle(0, yaw, 0), 1, nil, 800)
    render.SuppressEngineLighting(false)
    render.SetBlend(1)
    cam.IgnoreZ(false)
  cam.End3D()
  local titre = RES.toxique and "PLAT TOXIQUE" or (RES.e == 3 and (RES.q >= 0.95 and "PARFAIT" or "EXCELLENT") or (RES.e == 2 and "RÉUSSI" or (RES.e == 1 and "CORRECT" or "RATÉ")))
  ombre(RES.nouveau and "NOUVELLE RECETTE" or "PLAT", "ArkPeche_14", W / 2, 96 * s, Color(col.r, col.g, col.b, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  local y = H * 0.68
  ombre(titre, "ArkPeche_20", W / 2, y, Color(col.r, col.g, col.b, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
  ombre(P.NomPlat(RES.r, RES.p), "ArkPeche_64", W / 2, y + 34 * s, Color(255, 255, 255, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 4)
  local etoiles = ""
  for i = 1, 3 do etoiles = etoiles .. (i <= RES.e and "★" or "☆") end
  ombre(etoiles, "ArkPeche_40", W / 2, y + 116 * s, Color(245, 196, 81, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
  ombre(math.Round(RES.q * 100) .. " %  ·  ajouté au garde-manger", "ArkPeche_14", W / 2, y + 178 * s, Color(220, 230, 238, 230 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
end)

-- ---------------------------------------------------------------------------- onglet Cuisine du carnet
do
  function P.PaintCuisine(self, W, H, s, mx, my, bouton)
    local x0, y0 = 64 * s, 140 * s
    local lw = W * 0.58
    draw.SimpleText("RECETTES", "ArkPeche_10", x0, y0, Color(143, 179, 201), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    local cw = (lw - x0 - 3 * 14 * s) / 4
    local ch = (H - y0 - 30 * s - 44 * s - 14 * s) / 2
    for i, r in ipairs(P.Recettes) do
      local cx, cy = x0 + ((i - 1) % 4) * (cw + 14 * s), y0 + 26 * s + math.floor((i - 1) / 4) * (ch + 14 * s)
      local rec = P.Cuisine.recettes[r.id]
      draw.RoundedBox(16 * s, cx, cy, cw, ch, Color(255, 255, 255, rec and 12 or 6))
      local vx, vy, vw, vh = cx, cy + 6 * s, cw, ch * 0.55
      local cp = Vector(-26, 0, 20)
      cam.Start3D(cp, (Vector(0, 0, 1) - cp):Angle(), 58, vx, vy, vw, vh, 1, 300)
        cam.IgnoreZ(true)
        P.Eclairage(Vector(0, 0, 2))
        if not rec then render.SetColorModulation(0, 0, 0) end
        local pid = (r.id == "tessa" and "fugu") or (r.id == "kabayaki" and "unagi") or (r.id == "shioyaki" and "ayu") or (r.id == "tempura" and "aji") or "maguro"
        P.DessinerComposition(P.CompositionPlat(r.id, pid, 3), Vector(0, 0, 0), Angle(0, 25 + math.sin(RealTime() * 0.5 + i) * 10, 0), 1, nil, 2000 + i * 30)
        render.SetColorModulation(1, 1, 1)
        render.SuppressEngineLighting(false)
        cam.IgnoreZ(false)
      cam.End3D()
      draw.SimpleText(rec and r.nom or "? ? ?", "ArkPeche_20", cx + 18 * s, cy + ch * 0.6, rec and blanc() or Color(120, 136, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      draw.SimpleText(r.desc, "ArkPeche_10", cx + 18 * s, cy + ch * 0.6 + 34 * s, Color(159, 178, 193), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      local chaine = {}
      for k = 1, #r.etapes do local et = P.EtapeInfo(r, k) chaine[#chaine + 1] = P.Etapes[et].nom end
      draw.SimpleText(table.concat(chaine, " › "), "ArkPeche_10", cx + 18 * s, cy + ch * 0.6 + 58 * s, Color(127, 216, 166), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      local best = rec and rec.best or 0
      draw.SimpleText(string.rep("★", best) .. string.rep("☆", 3 - best), "ArkPeche_16", cx + 18 * s, cy + ch - 34 * s, Color(245, 196, 81, best > 0 and 255 or 80), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      draw.SimpleText(rec and ("× " .. rec.n) or "", "ArkPeche_12", cx + cw - 18 * s, cy + ch - 30 * s, Color(159, 178, 193), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end
    -- garde-manger
    local gx = lw + 24 * s
    local gw = W - 64 * s - gx
    draw.RoundedBox(20 * s, gx, y0, gw, H - y0 - 44 * s, Color(255, 255, 255, 10))
    draw.SimpleText("GARDE-MANGER", "ArkPeche_10", gx + 24 * s, y0 + 22 * s, Color(143, 179, 201), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(#P.Cuisine.bourriche .. " poisson(s) en bourriche", "ArkPeche_10", gx + gw - 24 * s, y0 + 22 * s, Color(159, 178, 193), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    local ry = y0 + 56 * s
    local st = P.Cuisine.etat
    local rc = st and P.RecetteParId[st.r]
    if rc then
      -- recette en cours : rappel + abandon (le poisson retourne dans la bourriche)
      draw.RoundedBox(12 * s, gx + 16 * s, ry, gw - 32 * s, 74 * s, Color(127, 216, 166, 26))
      draw.SimpleText("EN COURS · " .. P.NomPlat(st.r, st.p), "ArkPeche_14", gx + 34 * s, ry + 12 * s, Color(127, 216, 166), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      local et = P.EtapeInfo(rc, st.etape)
      draw.SimpleText("Étape " .. st.etape .. " / " .. #rc.etapes .. " : " .. P.Etapes[et].nom .. " → " .. P.NomsPostes(et), "ArkPeche_12", gx + 34 * s, ry + 42 * s, Color(200, 215, 225), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      local bw = 130 * s
      local bx = gx + gw - 32 * s - bw
      local sur = bouton(bx, ry + 18 * s, bw, 38 * s, function()
        net.Start("ArkCuisine_Annuler") net.SendToServer()
        surface.PlaySound("ark_peche/ui_clic.wav")
      end)
      draw.RoundedBox(19 * s, bx, ry + 18 * s, bw, 38 * s, sur and Color(255, 107, 91, 90) or Color(255, 255, 255, 22))
      draw.SimpleText("Abandonner", "ArkPeche_12b", bx + bw / 2, ry + 37 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      ry = ry + 90 * s
    end
    if #P.Cuisine.gardemanger == 0 then
      draw.SimpleText("Cuisine un plat à un poste de cuisine.", "ArkPeche_14", gx + gw / 2, y0 + 200 * s, Color(159, 178, 193), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    for idx, pl in ipairs(P.Cuisine.gardemanger) do
      if ry > H - 120 * s then break end
      draw.RoundedBox(12 * s, gx + 16 * s, ry, gw - 32 * s, 74 * s, Color(255, 255, 255, 10))
      draw.SimpleText(P.NomPlat(pl.r, pl.p) .. (pl.dore and "  · doré" or ""), "ArkPeche_14", gx + 34 * s, ry + 12 * s, pl.toxique and Color(170, 230, 110) or blanc(), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      draw.SimpleText(pl.toxique and "Toxique" or (string.rep("★", pl.e or 0) .. string.rep("☆", 3 - (pl.e or 0))), "ArkPeche_14", gx + 34 * s, ry + 40 * s, pl.toxique and Color(170, 230, 110) or Color(245, 196, 81), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      local bw = 96 * s
      -- ce que donne le plat, à droite des étoiles, jusqu'aux boutons
      dessinerEffets(pl, gx + 34 * s, ry + 44 * s, (gx + gw - 32 * s - 2 * (bw + 8 * s) + 8 * s) - (gx + 34 * s) - 10 * s, s)
      for k, b in ipairs({{"Manger", "ArkCuisine_Manger"}, {"Servir", "ArkCuisine_Servir"}}) do
        local bx = gx + gw - 32 * s - (3 - k) * (bw + 8 * s) + 8 * s
        local sur = bouton(bx, ry + 18 * s, bw, 38 * s, function()
          net.Start(b[2]) net.WriteUInt(idx, 8) net.SendToServer()
          surface.PlaySound("ark_peche/cuisine_pose.wav")
          if b[2] == "ArkCuisine_Servir" then self:Fermer() end
        end)
        draw.RoundedBox(19 * s, bx, ry + 18 * s, bw, 38 * s, sur and Color(255, 255, 255, 60) or Color(255, 255, 255, 22))
        draw.SimpleText(b[1], "ArkPeche_12b", bx + bw / 2, ry + 37 * s, blanc(), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      end
      ry = ry + 84 * s
    end
  end
end

-- message d'étape suivante quand une recette est en cours (bas de l'écran)
hook.Add("HUDPaint", "ArkCuisine_Suivi", function()
  local M = P.MsgCuisine
  if M then
    local d = CurTime() - M.t
    if d > 2.4 then P.MsgCuisine = nil
    else
      local a = 255 * math.min(1, d / 0.15, (2.4 - d) / 0.5)
      ombre(M.txt, "ArkPeche_30", ScrW() / 2, ScrH() * 0.62, Color(255, 225, 160, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3)
    end
  end
  if Q or RES then return end
  local et, info, r, st = P.EtapeCourante()
  if not et then return end
  local W, H = ScrW(), ScrH()
  local s = H / 1080
  ombre(r.nom:upper() .. "  ·  ÉTAPE " .. st.etape .. " / " .. #r.etapes, "ArkPeche_10", W / 2, H - 150 * s, Color(200, 215, 225), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1)
  ombre(info.nom .. "  →  " .. P.NomsPostes(et), "ArkPeche_20", W / 2, H - 128 * s, Color(127, 216, 166), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2)
end)

