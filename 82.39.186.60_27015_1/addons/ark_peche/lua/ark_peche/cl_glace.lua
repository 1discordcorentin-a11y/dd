-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/cl_glace.lua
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

-- PÊCHE SOUS LA GLACE : le dessin des trous (22/12/2026, voir sh_glace.lua).
-- Le modèle du trou (P.ModeleTrou) est posé s'il est installé ; sinon le trou est dessiné ici, une fois pour toutes :
-- eau sombre au bord déchiqueté, tranche de glace cassée qui se relève, neige fondue autour. Rien n'est sous la glace
-- (le bloc de la map est opaque : ce qui est dessous ne se voit pas), tout est posé à fleur, avec le décalage des
-- décalques ($decal) contre le scintillement.
-- Coût : trois maillages construits une fois (tous les trous ensemble), trois appels de dessin quand un trou est à
-- moins de PORTEE ; le crochet n'est même pas posé quand on est loin (relevé toutes les 0,5 s). Aucune allocation
-- par image. La lumière suit le cycle jour/nuit : relue toutes les 2 s, posée dans $color (pas par image).

local P = ARK_PECHE
if not P or not P.Trous then return end

local PORTEE = 6000          -- au-delà, un trou fait moins de 7 pixels : on ne le dessine plus (coupure nette)
local PORTEE2 = PORTEE * PORTEE
local HOOK = "ArkPeche_TrousGlace"

local function mat(nom, base, extra)
  local t = {["$basetexture"] = base, ["$vertexcolor"] = "1", ["$decal"] = "1", ["$nocull"] = "1"}
  for k, v in pairs(extra or {}) do t[k] = v end
  return CreateMaterial(nom, "UnlitGeneric", t)
end

local M_EAU = mat("ark_peche_trou_eau_v2", "vgui/white", {
  ["$envmap"] = "slayn/arkaia/arkaia_noel/glace_reflet", ["$envmaptint"] = "[0.16 0.2 0.24]",
})
local M_GLACE = mat("ark_peche_trou_glace_v2", "slayn/arkaia/arkaia_festival/festival_glace_lisse")
local M_NEIGE = mat("ark_peche_trou_neige_v2", "slayn/arkaia/arkaia_noel/sol_neige",
  {["$vertexalpha"] = "1", ["$translucent"] = "1"})
local MATS = {M_EAU, M_GLACE, M_NEIGE}

-- ---------------------------------------------------------------------------- forme
local N = 28                 -- points sur le tour

-- bruit fixe par trou (même forme pour tous les joueurs, à chaque connexion)
local function bruit(i, k, graine)
  local v = math.sin(k * 12.9898 + i * 78.233 + graine * 37.719) * 43758.5453
  return v - math.floor(v)
end

-- rayons du bord de l'eau : un cercle cabossé, quelques échancrures franches (glace cassée)
local function contour(i, graine)
  local r = {}
  for k = 1, N do
    local doux = 0.9 + 0.08 * math.sin(k / N * math.pi * 2 * 3 + graine) + 0.1 * bruit(i, k, graine)
    if bruit(i, k + 50, graine) > 0.82 then doux = doux + 0.14 end
    r[k] = P.TROU_R * doux
  end
  return r
end

-- ---------------------------------------------------------------------------- construction
local maillages        -- {eau, glace, neige} : IMesh
local modeles          -- ClientsideModel par trou, si le modèle est installé
local lumiere = Vector(1, 1, 1)

local function V(m, x, y, z, u, v, c, a)
  m.Position(Vector(x, y, z))
  m.TexCoord(0, u, v)
  m.Color(c[1], c[2], c[3], a or 255)
  m.AdvanceVertex()
end

local function tri(m, A, B, C)
  V(m, A[1], A[2], A[3], A[4], A[5], A[6], A[7])
  V(m, B[1], B[2], B[3], B[4], B[5], B[6], B[7])
  V(m, C[1], C[2], C[3], C[4], C[5], C[6], C[7])
end

-- point : x, y, z, u, v, couleur, alpha ; les UV de la glace et de la neige suivent le monde (raccord sans couture)
local function pt(c, ang, r, z, col, a, echelle)
  local x, y = c.x + math.cos(ang) * r, c.y + math.sin(ang) * r
  return {x, y, c.z + z, x / echelle, y / echelle, col, a}
end

local C_EAU_BORD, C_EAU_FOND = {22, 36, 46}, {6, 12, 18}
local C_COUPE_BAS, C_COUPE_HAUT = {70, 104, 122}, {200, 226, 238}
local C_BORD = {236, 246, 252}
local C_NEIGE = {226, 234, 240}

local function construire()
  local liste = P.Trous() or {}
  local trous = {}
  for i, t in ipairs(liste) do
    if P.TrouActif(t) then trous[#trous + 1] = {t = t, i = i} end
  end
  if #trous == 0 then return false end

  local eau, glace, neige = Mesh(), Mesh(), Mesh()
  -- triangles par secteur : eau 2 (bord, fond), glace 4 (tranche, arête), neige 4 (deux bandes)
  mesh.Begin(eau, MATERIAL_TRIANGLES, #trous * N * 2)
  for _, h in ipairs(trous) do
    local c, r = h.t.pos, contour(h.i, h.i * 1.7)
    local centre = {c.x, c.y, c.z + 0.35, 0, 0, C_EAU_FOND}
    for k = 1, N do
      local k2 = k % N + 1
      local a1, a2 = (k - 1) / N * math.pi * 2, (k2 - 1) / N * math.pi * 2
      local p1, p2 = pt(c, a1, r[k], 0.35, C_EAU_BORD, 255, 64), pt(c, a2, r[k2], 0.35, C_EAU_BORD, 255, 64)
      local m1, m2 = pt(c, a1, r[k] * 0.55, 0.35, C_EAU_FOND, 255, 64), pt(c, a2, r[k2] * 0.55, 0.35, C_EAU_FOND, 255, 64)
      tri(mesh, m1, p1, p2) tri(mesh, centre, m1, m2)
    end
  end
  mesh.End()

  -- tranche de glace : du bord de l'eau (à fleur) jusqu'à l'arête relevée (+2,4), puis l'arête qui retombe
  mesh.Begin(glace, MATERIAL_TRIANGLES, #trous * N * 4)
  for _, h in ipairs(trous) do
    local c, r = h.t.pos, contour(h.i, h.i * 1.7)
    for k = 1, N do
      local k2 = k % N + 1
      local a1, a2 = (k - 1) / N * math.pi * 2, (k2 - 1) / N * math.pi * 2
      local h1, h2 = 1.8 + 1.2 * bruit(h.i, k, 3), 1.8 + 1.2 * bruit(h.i, k2, 3)
      local b1, b2 = pt(c, a1, r[k], 0.35, C_COUPE_BAS, 255, 128), pt(c, a2, r[k2], 0.35, C_COUPE_BAS, 255, 128)
      local m1 = pt(c, a1, r[k] + 4, h1, C_COUPE_HAUT, 255, 128)
      local m2 = pt(c, a2, r[k2] + 4, h2, C_COUPE_HAUT, 255, 128)
      local o1 = pt(c, a1, r[k] + 12 + 3 * bruit(h.i, k, 5), 0.4, C_BORD, 255, 128)
      local o2 = pt(c, a2, r[k2] + 12 + 3 * bruit(h.i, k2, 5), 0.4, C_BORD, 255, 128)
      tri(mesh, b1, m1, m2) tri(mesh, b1, m2, b2)
      tri(mesh, m1, o1, o2) tri(mesh, m1, o2, m2)
    end
  end
  mesh.End()

  -- neige fondue : un anneau qui s'efface vers l'extérieur
  mesh.Begin(neige, MATERIAL_TRIANGLES, #trous * N * 4)
  for _, h in ipairs(trous) do
    local c, r = h.t.pos, contour(h.i, h.i * 1.7)
    for k = 1, N do
      local k2 = k % N + 1
      local a1, a2 = (k - 1) / N * math.pi * 2, (k2 - 1) / N * math.pi * 2
      local i1, i2 = pt(c, a1, r[k] + 11, 0.45, C_NEIGE, 235, 128), pt(c, a2, r[k2] + 11, 0.45, C_NEIGE, 235, 128)
      local w1 = r[k] + 22 + 8 * bruit(h.i, k, 7)
      local w2 = r[k2] + 22 + 8 * bruit(h.i, k2, 7)
      local m1, m2 = pt(c, a1, w1, 0.4, C_NEIGE, 150, 128), pt(c, a2, w2, 0.4, C_NEIGE, 150, 128)
      local o1 = pt(c, a1, w1 + 14 + 10 * bruit(h.i, k, 9), 0.35, C_NEIGE, 0, 128)
      local o2 = pt(c, a2, w2 + 14 + 10 * bruit(h.i, k2, 9), 0.35, C_NEIGE, 0, 128)
      tri(mesh, i1, m1, m2) tri(mesh, i1, m2, i2)
      tri(mesh, m1, o1, o2) tri(mesh, m1, o2, m2)
    end
  end
  mesh.End()

  maillages = {eau, glace, neige}
  return true
end

local function poserModeles()
  modeles = {}
  for i, t in ipairs(P.Trous() or {}) do
    if P.TrouActif(t) then
      local e = ClientsideModel(P.ModeleTrou, RENDERGROUP_OPAQUE)
      if IsValid(e) then
        e:SetPos(t.pos)
        e:SetAngles(Angle(0, (i * 137) % 360, 0))
        modeles[#modeles + 1] = e
      end
    end
  end
end

local function retirer()
  hook.Remove("PostDrawOpaqueRenderables", HOOK)
  for _, e in ipairs(modeles or {}) do if IsValid(e) then e:Remove() end end
  modeles = nil
  for _, m in ipairs(maillages or {}) do m:Destroy() end
  maillages = nil
end
retirer()
if P._RetirerTrous then P._RetirerTrous() end
P._RetirerTrous = retirer

-- ---------------------------------------------------------------------------- dessin
-- ULTRA sans ciel 3D : « ciel » est vrai dans la vue normale, on ne s'arrete que sur le vrai ciel 3D
-- ou une vue de ciel rendue dans une texture (verif_dessin_ciel.py, f7099d671)
local function dessiner(prof, ciel, ciel3d)
  if prof or ciel3d or (ciel and render.GetRenderTarget()) or not maillages then return end
  render.SetMaterial(M_EAU) maillages[1]:Draw()
  render.SetMaterial(M_GLACE) maillages[2]:Draw()
  render.SetMaterial(M_NEIGE) maillages[3]:Draw()
end

-- lumière : celle de la glace sous le trou le plus proche (jour, nuit, lanternes), adoucie comme l'œil la voit
local function relireLumiere(t)
  local l = render.GetLightColor(t.pos + Vector(0, 0, 4))
  local f = math.Clamp(((l.x + l.y + l.z) / 3) ^ 0.45, 0.06, 1)
  lumiere.x, lumiere.y, lumiere.z = f, f, f * 1.02
  for _, m in ipairs(MATS) do m:SetVector("$color", lumiere) end
end

local pose, prochaineLumiere, essais = false, 0, 0
timer.Create(HOOK, 0.5, 0, function()
  local lp = LocalPlayer()
  local liste = P.Trous()
  if not IsValid(lp) or not liste then return end
  local oeil = lp:EyePos()
  local proche, dmin
  for _, t in ipairs(liste) do
    local d = oeil:DistToSqr(t.pos)
    if d < PORTEE2 and (not dmin or d < dmin) then proche, dmin = t, d end
  end
  if proche and not P.TrouActif(proche) then proche = nil end
  if not proche then
    if pose then hook.Remove("PostDrawOpaqueRenderables", HOOK) pose = false end
    return
  end
  -- le modèle quand il est installé ; sinon le dessin d'ici (construit une fois)
  if file.Exists(P.ModeleTrou, "GAME") then
    if not modeles or not IsValid(modeles[1]) then
      for _, e in ipairs(modeles or {}) do if IsValid(e) then e:Remove() end end
      poserModeles()
    end
    return
  end
  if not maillages then
    if essais > 3 then return end
    essais = essais + 1
    if not construire() then return end
  end
  if CurTime() >= prochaineLumiere then
    prochaineLumiere = CurTime() + 2
    relireLumiere(proche)
  end
  if not pose then hook.Add("PostDrawOpaqueRenderables", HOOK, dessiner) pose = true end
end)

