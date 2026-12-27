-- oink.industries
-- lua source: @marnal_camouflages/cl_rendu.lua






local C = MarnalCamouflages
local DONNEES = include("marnal_camouflages/cl_modeles.lua")
local NOMS, BAS, FORMES = DONNEES.noms, DONNEES.bas, DONNEES.formes
C.Modeles, C.Formes = NOMS, FORMES


C.Loin = 1500
C.Pres = 500
C.Completes = 3
C.Garde = 0.75
C.Oubli = 20
C.Relecture = 0.15
C.Absence = 10

local IsValid, ClientsideModel, CurTime, EyePos, FrameNumber, LocalPlayer = IsValid, ClientsideModel, CurTime, EyePos, FrameNumber, LocalPlayer
local band, tan, rad, lower, sort = bit.band, math.tan, math.rad, string.lower, table.sort
local PASSES_IGNOREES = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0, STUDIO_SSAODEPTHTEXTURE or 0)
local CHAMP_NORMAL = tan(rad(90) / 2) ^ 2



local ARMES = CreateClientConVar("marnal_camouflages_armes", "8", true, false, "Armes des autres joueurs habillées en même temps", 0, 32)

local habillees = setmetatable({}, {__mode = "k"})
C.Habillees = habillees


local function nom_habillage(modele)
local monte = MarnalPackChemins and MarnalPackChemins.Model and MarnalPackChemins.Model(modele) or modele
return monte and NOMS[lower(monte)]
end

local function chemin(style, nom)
return "models/marnal/camouflages/" .. style .. "/" .. nom .. ".mdl"
end



local function nom_forme(nom, support, corps)
local forme = FORMES[nom]
if not forme then return nom end
local groupes, cle, rang = forme.groupes, 0, 1
for i = 1, #groupes do
local g = groupes[i]
cle = cle + (corps and (tonumber(corps[g]) or 0) or support and support:GetBodygroup(g) or 0) * rang
rang = rang * 8
end
return forme.noms[cle] or nom
end




local MATIERE = "materials/models/marnal/camouflages/fr_bme.vmt"
local presents, absents = {}, {}
local function present(fichier)
if presents[fichier] then return true end
local t = CurTime()
local retour = absents[fichier]
if retour and t < retour then return false end
if file.Exists(fichier, "GAME") and file.Exists(MATIERE, "GAME") then
presents[fichier] = true
return true
end
absents[fichier] = t + C.Absence
return false
end


function C.Chemin(modele, style, corps)
local nom = isstring(modele) and nom_habillage(modele)
local fichier = nom and chemin(style, nom_forme(nom, nil, corps))
return fichier and present(fichier) and fichier or nil
end

local function attache(m, support)
m:SetParent(support)
m:SetLocalPos(vector_origin)
m:SetLocalAngles(angle_zero)
end



local lus, derniere_lecture = {}, -1
local function lecture(fichier)
if lus[fichier] then return true end
local retour = absents[fichier]
if retour and CurTime() < retour then return end
local image = FrameNumber()
if image == derniere_lecture then return false end
derniere_lecture = image
if not present(fichier) then return end
lus[fichier] = true
return true
end

local function cree(support, modele, base, nom, fichier, couleur)
local m = ClientsideModel(fichier, RENDERGROUP_OPAQUE)
if not IsValid(m) then return end
m:SetNoDraw(true)
m:AddEffects(EF_BONEMERGE)
m:AddEffects(EF_BONEMERGE_FASTCULL)
m:SetMoveType(MOVETYPE_NONE)
attache(m, support)
m:SetSkin(couleur)
m.MarnalSupport = modele
m.MarnalBase = base
m.MarnalNom = nom
return m
end

local function vide(jeu)
for cle, m in pairs(jeu) do
if IsValid(m) then m:Remove() end
jeu[cle] = nil
end
end



local function ancien_feuillage(arme, champ, cache)
local pieces = arme:GetStatRaw(champ, TFA.LatestDataVersion)
local e = pieces and pieces.mrp_foliage_3d
if e then e.hide = cache end
end

local function enleve(arme)
local camo = arme.MarnalCamo
habillees[arme] = nil
if not camo then return end
ancien_feuillage(arme, "WorldModelElements", nil)
ancien_feuillage(arme, "ViewModelElements", nil)
vide(camo.monde)
vide(camo.main)
camo.n, camo.suite, camo.n_main, camo.suite_main = 0, 0, 0, 0
end
C.Enleve = enleve


function C.Pose(arme, style, couleur)
enleve(arme)
arme.MarnalCamo = style and {
style = style, couleur = couleur or 0,
monde = {}, liste = {}, n = 0, suite = 0, vu = 0, d = 0, rang = 0, visible = true, complete = true, attente = false,
main = {}, liste_main = {}, n_main = 0, suite_main = 0,
} or nil
end


local function ajoute(jeu, cle, support, camo, liste, n)
local modele = support:GetModel()
if not modele then return n end
local m = jeu[cle]
if m == modele then return n end
local garde = IsValid(m) and m.MarnalSupport == modele
local base
if garde then base = m.MarnalBase else base = NOMS[lower(modele)] end
local nom = base and nom_forme(base, support)
if not garde or m.MarnalNom ~= nom then
if IsValid(m) then m:Remove() end
local fichier = nom and chemin(camo.style, nom)
local prete = fichier and lecture(fichier)
if fichier and not prete then
jeu[cle] = nil
if prete == false then camo.attente = true end
return n
end
m = fichier and cree(support, modele, base, nom, fichier, camo.couleur)
jeu[cle] = m or modele
if not m then return n end
end
if m:GetParent() ~= support then attache(m, support) end
liste[n + 1] = m
return n + 1
end


local listes = {}
local function accessoires(self, champ)
local cle = self:GetClass() .. champ
local l = listes[cle]
if l then return l end
l = {}
for nom, e in pairs(self:GetStatRaw(champ, TFA.LatestDataVersion) or {}) do
if istable(e) and e.type == "Model" and e.model and nom_habillage(e.model) then
l[#l + 1] = {nom, champ .. "." .. nom .. ".active"}
end
end
listes[cle] = l
return l
end

local function ajoute_accessoires(self, champ, jeu, camo, liste, n)
local l = accessoires(self, champ)
if #l == 0 then return n end
local pieces = self:GetStatRaw(champ, TFA.LatestDataVersion)
for i = 1, #l do
local nom = l[i][1]
local e = pieces[nom]
if e and not e.hide and IsValid(e.curmodel) and self:GetStatL(l[i][2]) ~= false then n = ajoute(jeu, nom, e.curmodel, camo, liste, n) end
end
return n
end



local classees, prochain_classement = {}, 0
local function plus_proche(a, b) return a.rang < b.rang end
local function classe(t)
prochain_classement = t + C.Relecture
local p = LocalPlayer()
local zoom = IsValid(p) and tan(rad(p:GetFOV()) / 2) ^ 2 / CHAMP_NORMAL or 1
local oeil, n = EyePos(), 0
for arme in pairs(habillees) do
local camo = IsValid(arme) and arme.MarnalCamo
if camo and t - camo.vu < 0.5 then
n = n + 1
classees[n] = camo
camo.d = arme:GetPos():DistToSqr(oeil) * zoom
camo.rang = camo.visible and camo.d * C.Garde or camo.d
end
end
for i = n + 1, #classees do classees[i] = nil end
sort(classees, plus_proche)
local loin, pres, armes = C.Loin * C.Loin, C.Pres * C.Pres, ARMES:GetInt()
for i = 1, n do
local camo = classees[i]
camo.visible = i <= armes and camo.d < loin * (camo.visible and 1.1 or 1)
camo.complete = i <= C.Completes and camo.d < pres * (camo.complete and 1.2 or 1)
end
end

local function relit_monde(self, camo, t)
camo.suite, camo.vu = t + C.Relecture, t
habillees[self] = t
ancien_feuillage(self, "WorldModelElements", true)
if t >= prochain_classement then classe(t) end
local n = 0
if camo.visible then
n = ajoute(camo.monde, 1, self, camo, camo.liste, 0)
if camo.complete then n = ajoute_accessoires(self, "WorldModelElements", camo.monde, camo, camo.liste, n) end
end
camo.n = n
if camo.attente then camo.attente, camo.suite = false, 0 end
end

local function relit_main(self, vm, camo, t)
camo.suite_main = t + C.Relecture
habillees[self] = t
ancien_feuillage(self, "ViewModelElements", true)
local n = ajoute(camo.main, 1, vm, camo, camo.liste_main, 0)

local m = camo.main[1]
local bas = n == 1 and BAS[m.MarnalNom]
if bas then
local rase = 0
for i = 1, #bas do
if self:GetStatL("ViewModelElements." .. bas[i] .. ".active") then rase = 1 end
end
if m:GetBodygroup(1) ~= rase then m:SetBodygroup(1, rase) end
end
camo.n_main = ajoute_accessoires(self, "ViewModelElements", camo.main, camo, camo.liste_main, n)
if camo.attente then camo.attente, camo.suite_main = false, 0 end
end

function C.DessineMonde(self, passe)
local camo = self.MarnalCamo
if not camo or C.Coupe or passe and band(passe, PASSES_IGNOREES) ~= 0 then return end
local t = CurTime()
if t >= camo.suite then relit_monde(self, camo, t) end
local liste = camo.liste
for i = 1, camo.n do
local m = liste[i]
if m:IsValid() then m:DrawModel() end
end
end

function C.DessineMain(self, vm, passe)
local camo = self.MarnalCamo
if not camo or C.Coupe or not IsValid(vm) or passe and band(passe, PASSES_IGNOREES) ~= 0 then return end
local t = CurTime()
if t >= camo.suite_main then relit_main(self, vm, camo, t) end
if self.ViewModelFlip then render.CullMode(MATERIAL_CULLMODE_CW) end
local liste = camo.liste_main
for i = 1, camo.n_main do
local m = liste[i]
if m:IsValid() then

m:InvalidateBoneCache()
m:SetupBones()
m:DrawModel()
end
end
if self.ViewModelFlip then render.CullMode(MATERIAL_CULLMODE_CCW) end
end


local function branche_table(base)
if not base or not base.DrawWorldModel or not base.ViewModelDrawn or rawget(base, "MarnalCamoBranche") then return end
base.MarnalCamoBranche = true
local monde, main = base.DrawWorldModel, base.ViewModelDrawn
function base:DrawWorldModel(passe, ...)
monde(self, passe, ...)
if self.MarnalCamo then C.DessineMonde(self, passe) end
end
function base:ViewModelDrawn(vm, passe, ...)
main(self, vm, passe, ...)
if self.MarnalCamo then C.DessineMain(self, vm, passe) end
end
end
local function branche()
branche_table(weapons.GetStored("tfa_gun_base"))
branche_table(baseclass.Get("tfa_gun_base"))
end
hook.Add("Initialize", "MarnalCamouflages", branche)
hook.Add("InitPostEntity", "MarnalCamouflages", branche)

hook.Add("EntityRemoved", "MarnalCamouflages", function(e)
if e.MarnalCamo then enleve(e) end
end)

timer.Simple(0, branche)
timer.Create("MarnalCamouflages", 5, 0, function()

branche()
local t = CurTime() - C.Oubli
for arme, vu in pairs(habillees) do
if not IsValid(arme) then habillees[arme] = nil elseif vu < t then enleve(arme) end
end
end)

