-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/ark_fs/cl_ik.lua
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

-- Forces spéciales : poses de bras calculées (cinématique inverse numérique), côté client uniquement.
-- Sert à la pose du sceau : la recrue tend la paume, le gérant la soutient d'une main et trace le sceau de l'index.
-- Les angles sont des décalages ajoutés à l'animation (ManipulateBoneAngles), posés en local sur chaque client : rien
-- ne passe par le réseau. La recherche (descente coordonnée) ne tourne qu'au début de la scène, écran noir ; ensuite
-- le doigt suit sa cible par petites corrections (une par image, sans SetupBones supplémentaire).
local P = ARK_FS
local IK = {}
P.IK = IK

local OS = {}
local function os_(ent, nom)
  local mdl = ent:GetModel() or ""
  local t = OS[mdl]
  if not t then t = {} OS[mdl] = t end
  local b = t[nom]
  if b == nil then b = ent:LookupBone(nom) or false t[nom] = b end
  return b or nil
end
IK.Os = os_

-- points utiles ----------------------------------------------------------------------------------------------------
-- bout de l'index droit (phalange distale + sa longueur)
function IK.BoutIndex(ent)
  local b = os_(ent, "ValveBiped.Bip01_R_Finger12")
  if not b then return nil end
  local m = ent:GetBoneMatrix(b)
  if not m then return nil end
  return m:GetTranslation() + m:GetAngles():Forward() * 1.1, m:GetAngles():Forward()
end

-- repère de la paume gauche : centre, axe des doigts, axe du travers, normale (côté paume)
IK.Paume = {avance = 2.6, decale = 0.4, hauteur = 0.9}
function IK.RepereGauche(ent)
  local b = os_(ent, "ValveBiped.Bip01_L_Hand")
  if not b then return nil end
  local m = ent:GetBoneMatrix(b)
  if not m then return nil end
  local pos, ang = m:GetTranslation(), m:GetAngles()
  -- +Right = côté PAUME (vérifié au banc : du côté -Right on voit les ongles, c'est le dos de la main)
  local doigts, travers, normale = ang:Forward(), ang:Up(), ang:Right()
  local R = IK.Paume
  return pos + doigts * R.avance + travers * R.decale + normale * R.hauteur, doigts, travers, normale
end

-- centre de la paume droite (pour soutenir une main) et sa normale
function IK.PaumeDroite(ent)
  local b = os_(ent, "ValveBiped.Bip01_R_Hand")
  if not b then return nil end
  local m = ent:GetBoneMatrix(b)
  if not m then return nil end
  local pos, ang = m:GetTranslation(), m:GetAngles()
  return pos + ang:Forward() * 3 + ang:Right() * 0.9, ang:Right()
end

-- recherche ----------------------------------------------------------------------------------------------------------
-- dofs = {{nom = "ValveBiped.Bip01_L_UpperArm", c = "p", min = -90, max = 90}, ...} ; cout(ent) -> nombre
-- depart = valeurs initiales (facultatif). Rend les valeurs trouvées et le coût. Laisse la pose appliquée.
-- IK.Cede (facultatif) : appelé AVANT chaque essai ; la pose du sceau s'en sert pour rendre la main entre deux images
-- (coroutine) en remettant la pose affichée : les spectateurs ne voient jamais les poses d'essai.
local function poser(ent, dofs, x, fixes)
  if IK.Cede then IK.Cede() end
  local angs = {}
  if fixes then for nom, a in pairs(fixes) do angs[nom] = Angle(a.p, a.y, a.r) end end
  for i = 1, #dofs do
    local d = dofs[i]
    local a = angs[d.nom]
    if not a then a = Angle(0, 0, 0) angs[d.nom] = a end
    a[d.c] = a[d.c] + x[i]
  end
  for nom, a in pairs(angs) do
    local b = os_(ent, nom)
    if b then ent:ManipulateBoneAngles(b, a) end
  end
  ent:InvalidateBoneCache()
  ent:SetupBones()
end
IK.Poser = function(ent, dofs, x, fixes)
  local c = IK.Cede
  IK.Cede = nil
  poser(ent, dofs, x, fixes)
  IK.Cede = c
end

function IK.Resoudre(ent, dofs, cout, depart, iterations, fixes)
  local x = {}
  for i = 1, #dofs do x[i] = depart and depart[i] or 0 end
  poser(ent, dofs, x, fixes)
  local meilleur = cout(ent, x)
  local pas = 16
  for _ = 1, iterations or 60 do
    local mieux = false
    for i = 1, #dofs do
      local d, v = dofs[i], x[i]
      for s = 1, 2 do
        local essai = math.Clamp(v + (s == 1 and pas or -pas), d.min or -180, d.max or 180)
        if essai ~= v then
          x[i] = essai
          poser(ent, dofs, x, fixes)
          local c = cout(ent, x)
          if c < meilleur then meilleur = c mieux = true break end
          x[i] = v
        end
      end
    end
    if not mieux then
      pas = pas * 0.5
      if pas < 0.4 then break end
    end
  end
  poser(ent, dofs, x, fixes)
  return x, meilleur
end

-- rend une table nom d'os -> Angle à partir d'une solution (pour la reposer à chaque image)
function IK.Table(dofs, x, fixes)
  local t = {}
  if fixes then for nom, a in pairs(fixes) do t[nom] = Angle(a.p, a.y, a.r) end end
  for i = 1, #dofs do
    local d = dofs[i]
    t[d.nom] = t[d.nom] or Angle(0, 0, 0)
    t[d.nom][d.c] = t[d.nom][d.c] + x[i]
  end
  return t
end

-- remet à zéro les os listés
function IK.Rendre(ent, noms)
  if not IsValid(ent) then return end
  for nom in pairs(noms) do
    local b = os_(ent, nom)
    if b then ent:ManipulateBoneAngles(b, Angle(0, 0, 0)) end
  end
end

-- suivi d'une cible par le bout de l'index : jacobienne numérique sur quelques angles, mesurée une fois, puis une
-- correction par image à partir de la position réelle du doigt (le doigt converge sans repasser par la recherche)
function IK.Jacobienne(ent, dofs, x, effecteur, fixes)
  poser(ent, dofs, x, fixes)
  local p0 = effecteur(ent)
  local J = {}
  for i = 1, #dofs do
    local v = x[i]
    x[i] = v + 2
    poser(ent, dofs, x, fixes)
    local p = effecteur(ent)
    J[i] = (p - p0) / 2
    x[i] = v
  end
  poser(ent, dofs, x, fixes)
  return J
end

-- résout dx (n = 2 ou 3 colonnes) au sens des moindres carrés amortis : (JtJ + l I) dx = Jt e
function IK.Pas(J, e, amorti)
  local n = #J
  local A, b = {}, {}
  for i = 1, n do
    A[i] = {}
    for j = 1, n do A[i][j] = J[i]:Dot(J[j]) + (i == j and (amorti or 0.05) or 0) end
    b[i] = J[i]:Dot(e)
  end
  -- élimination de Gauss (n <= 4)
  for k = 1, n do
    local piv = A[k][k]
    if math.abs(piv) < 1e-6 then return nil end
    for i = k + 1, n do
      local f = A[i][k] / piv
      for j = k, n do A[i][j] = A[i][j] - f * A[k][j] end
      b[i] = b[i] - f * b[k]
    end
  end
  local x = {}
  for i = n, 1, -1 do
    local s = b[i]
    for j = i + 1, n do s = s - A[i][j] * x[j] end
    x[i] = s / A[i][i]
  end
  return x
end

