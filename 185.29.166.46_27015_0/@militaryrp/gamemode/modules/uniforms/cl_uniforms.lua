-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/cl_uniforms.lua


local UI, MRPUI = Paradox.UI, ParadoxMRP.UI
local R, C = UI.Renderer, UI.Theme.colors
local Uniforms = ParadoxMRP.Uniforms
local A, G = Uniforms.Accessories, Uniforms.Gear
local NET_DEBOUNCE = 0.40
local NET_TIMEOUT = 6
local window

local promptBg = MRPUI.ThemeSwatch("input", 247)


local P = {
tile = MRPUI.ThemeSwatch("surface", 236),
raised = MRPUI.ThemeSwatch("raised", 240),
tileHover = MRPUI.ThemeSwatch("hover"),
thumb = MRPUI.ThemeSwatch("raised"),
ink = MRPUI.ThemeSwatch("canvas"),
clear = MRPUI.ThemeSwatch("canvas", 0),
selected = MRPUI.ThemeSwatch("selected", 140),
nav = MRPUI.ThemeSwatch("selected", 118),
veil = MRPUI.ThemeSwatch("canvas", 156),
empty = MRPUI.ThemeSwatch("input", 184),
}


local THUMB_SIZE, THUMB_POOL, THUMB_FRAMES, THUMB_PER_FRAME = 256, 96, 8, 2
local thumbRT, thumbMat, thumbReady = {}, {}, {}

local function thumbMaterial(slot)
if not thumbMat[slot] then
local name = "paradoxmrp_wardrobe_thumb_" .. slot
thumbRT[slot] = GetRenderTargetEx(name, THUMB_SIZE, THUMB_SIZE, RT_SIZE_NO_CHANGE,
MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)
thumbMat[slot] = CreateMaterial(name, "UnlitGeneric", {
["$basetexture"] = thumbRT[slot]:GetName(),
["$vertexcolor"] = 1,
})
end

return thumbMat[slot]
end


local FRAMES = {
head = {z = 2, span = 23},
portrait = {z = -10, span = 46},
eyes = {z = 1, span = 15},
helmet = {z = 5, span = 22},
chest = {z = -12, span = 29},
glove = {z = -30, span = 22},
boots = {z = -55, span = 27},
gloves = {z = -33, span = 37},
pair = {z = -63, span = 27},
belt = {z = -28, span = 32},
pouch = {z = -17, span = 40},
jacket = {z = -13, span = 37},
collar = {z = -5.5, span = 17},
rightPatch = {z = -11.5, span = 15},
leftPatch = {z = -11.5, span = 15},
badge = {z = -10.6, span = 15, y = 3},
knife = {z = -29, span = 38, y = 5},
canteen = {z = -24, span = 17, y = 5},
holster = {z = -24, span = 19, y = -7},
bust = {z = -14, span = 40},
legs = {z = -44, span = 48},
body = {z = -30, span = 84},
}
local CAMERA_FOR = {head = "head", bust = "bust", legs = "body", body = "body"}
local FOCUS_WORDS = {
head = {
"head", "casque", "helmet", "hat", "beret", "béret", "kepi", "képi", "calot", "balaclava",
"cagoule", "mask", "masque", "glass", "lunette", "goggle", "headset", "nvg", "pvs", "visage",
"visor", "visière", "couvre", "bob", "tete", "tour de cou",
},
legs = {
"pant", "lowr", "lowerbody", "belt", "ceint", "holster", "étui", "knife", "flaga", "gourde",
"boot", "botte", "foot", "shoe", "chauss", "pistol", "fanny", "sacoche", "trouser", "lanyard",
"tazer", "taser", "genou",
},
back = {"sac", "bag", "back", "dos"},
}

local function focusFor(name)
name = string.lower(name or "")

for _, word in ipairs(FOCUS_WORDS.head) do
if name:find(word, 1, true) then return "head", -16 end
end

for _, word in ipairs(FOCUS_WORDS.back) do
if name:find(word, 1, true) then return "bust", 160 end
end

for _, word in ipairs(FOCUS_WORDS.legs) do
if name:find(word, 1, true) then return "legs", -16 end
end

return "bust", -16
end



local labels = {
["uniformes"] = {"UNIFORME", "Tenue de combat"},
["kepi, calot et casques"] = {
"COUVRE-CHEF",
{"Sans", "Képi", "Calot", "Casque FÉLIN CE", "Casque FÉLIN sable"},
},
["brassard prevotal"] = {"BRASSARD", {"Avec brassard", "Sans brassard"}},


["bérets & casques"] = {
"COUVRE-CHEF",
{
"Sans", "Béret RIMa", "Béret Génie", "Béret 501e RCC", "Béret Légion", "Béret 2e REP",
"Képi blanc Légion", "Béret RPIMa", "Béret Fusiliers marins", "Béret Commandos marine",
"Tarte chasseurs alpins", "Béret ALAT", "Béret 1er RPIMa", "Chapeau de brousse",
"Casque FÉLIN · housse camouflage", "Casque FÉLIN · housse sable", "Béret 24e RI",
"Béret Train", "Béret Artillerie", "Béret Cavalerie (or)", "Béret Cavalerie (argent)",
"Béret Matériel", "Béret Service de santé", "Casque Bastion", "Casque de chantier",
"Casque Presse", "Casque FÉLIN AMF complet", "Casque ELNO DH-586 AMF",
},
},
["sacs à dos"] = {"SAC À DOS", {"Sans", "FÉLIN 45 L", "Crusader"}},
["lunette ess"] = {"LUNETTES ESS", {"Sans", "Lunettes ESS"}},
["groupes sanguins"] = {
"GROUPE SANGUIN",
{"Sans", "A+", "A−", "B+", "B−", "AB+", "AB−", "O+", "O−"},
},
["gilet"] = {"GILET", {"Sans", "Gilet FÉLIN", "Gilet AMF"}},
["gilet gpb"] = {"NOUVEAU GILET", {"Sans", "Gilet pare-balles", "Gilet « Gendarmerie prévôtale »"}},
ceinture = {"CEINTURON", {"Sans", "Ceinturon"}},
holster = {"HOLSTER", {"Sans", "Holster de cuisse"}},
genouilleres = {"GENOUILLÈRES", {"Sans", "Genouillères"}},
["porte chargeurs"] = {"POCHE DÉLEST.", {"Sans", "Avec poche"}},
["equipements gilet"] = {
"ÉQUIP. GILET",
{
"Sans", "Fusilier", "Grenadier", "Mitrailleur", "Médecin",
"Tireur · léger", "Tireur · complet", "Chef de groupe",
},
},
["sacs a dos"] = {"SAC À DOS", {"Sans", "FÉLIN 45 L", "Crusader"}},
radio = {"RADIO", {"Sans", "Radio FÉLIN"}},
french_army_head01 = {"VISAGE", "Visage"},
["head balaclava"] = {
"CAGOULE INTÉGRÉE",
{
"Sans", "Cagoule 1", "Cagoule 2", "Sous casquette 1", "Sous casquette 2",
"Sous bonnet 1", "Sous bonnet 2", "Sous képi 1", "Sous képi 2",
},
},
hat = {
"COUVRE-CHEF",
{
"Sans", "Casquette de patrouille", "Bonnet", "Casque", "Képi de gendarmerie",
"Képi de lieutenant", "Képi de colonel", "Képi de commandant",
},
},
["hat extras 1"] = {
"CASQUE RADIO",
{
"Sans", "Casque 1", "Casque 1 avec micro", "Casque 2", "Casque 2 avec micro",
"Casque 3", "Casque 3 avec micro",
},
},
["hat extras 2"] = {"ACC. CASQUE", {"Sans", "Montage 1", "Montage 2"}},
glasses = {"LUNETTES", {"Sans", "Lunettes"}},
visors = {
"VISIÈRE",
{
"Sans", "Masque sous housse", "Masque relevé", "Masque baissé",
"Visière relevée", "Visière baissée",
},
},
["upperbody 1"] = {"HAUT", "Chemise"},
hands = {"GANTS", {"Mains nues", "Gants 1", "Gants 2", "Gants 3", "Gants 4"}},
vest = {"GILET", {"Sans", "Gilet 1", "Gilet 2"}},
["vest extras 1"] = {"ÉQUIP. GILET", {"Sans", "Kit 1", "Kit 2"}},
["vest extras 2"] = {"SAC À DOS", {"Sans", "Sac 1", "Sac 2"}},
belt = {"CEINTURON", {"Sans", "Ceinturon"}},
tazer_slot = {"ÉTUI CEINTURE", {"Sans", "Avec étui"}},
lowerbody = {"PANTALON", "Pantalon"},
["lowerbody extras"] = {"GENOUILLÈRES", {"Sans", "Paire 1", "Paire 2"}},
shoes = {"CHAUSSURES", "Paire"},
specials = {"ÉCUSSON", {"Sans", "Écusson"}},
shirt = {"SOUS-COUCHE", "Col"},
chevron = {"ÉCUSSON DROIT", "Écusson"},
chevron2 = {"ÉCUSSON GAUCHE", "Écusson"},
pet = {"INSIGNES COL", "Insigne"},
body = {
"VESTE / GILET",
{
"Veste d’origine", "GPB d’origine", "Strandhogg", "Strandhogg · TV-109",
"Strandhogg · BD-2", "GPB · Poches AK", "GPB AK · TV-109", "GPB AK · BD-2",
},
},
lowr = {"PANTALON", "Pantalon"},
foot = {"CHAUSSURES", "Paire"},
bage = {"BADGE POITRINE", {"Sans", "Badge 1", "Badge 2"}},
knife = {"ACC. CEINTURE", {"Sans", "Avec accessoire"}},
flaga = {"GOURDE", {"Sans", "Avec gourde"}},
pistol = {"ÉTUI CEINTURE", {"Sans", "Étui 1", "Étui 2", "Ceinturon, holster et genouillères"}},
helmet = {"CASQUE", {"Casque d’équipage", "Sans", "Casque FÉLIN AMF", "ELNO DH-586 AMF"}},
["vest gear"] = {
"POCHES GILET",
{
"Poches 1", "Poches 2", "Poches 3", "Sans", "DCS · Infanterie",
"DCS · Chef d’équipe", "DCS · Tireur de précision", "DCS · Opérateur",
},
},
["belt gear"] = {"POCHES CEINT.", {"Avec poches", "Sans"}},
fannypack = {"SACOCHE", {"Avec sacoche", "Sans"}},
headset = {"CASQUE RADIO", {"Avec casque radio", "Sans"}},
goggles = {"LUNETTES TACTIQUES", {"Sans", "Lunettes de protection"}},
watch = {"MONTRE", {"Avec montre", "Sans"}},
gps = {"GPS POIGNET", {"Avec GPS", "Sans"}},
gloves = {"GANTS", {"Mechanix", "Oakley"}},
patch = {"PATCH", {"Patch 1er RPIMa", "Sans"}},
["helmet - patch"] = {"PATCH CASQUE", {"Patch 1", "Patch 2", "Sans"}},
["helmet - battery"] = {"BATTERIE NVG", {"Avec batterie", "Sans"}},
["helmet - light"] = {"LAMPE CASQUE", {"Avec lampe", "Sans"}},
["helmet - cover/tape"] = {"COUVRE-CASQUE", {"Couvre-casque", "Bande adhésive", "Sans"}},
["helmet - pvs31"] = {"JVN PVS-31", {"PVS-31 relevées", "PVS-31 baissées", "Sans"}},
["helmet - headset"] = {"CASQUE AUDIO", {"Avec casque audio", "Sans"}},
["back gears"] = {"ÉQUIP. DOS", {"Configuration 1", "Configuration 2", "Sans"}},
["vest gears"] = {"POCHES GILET", {"Poches 1", "Poches 2", "Poches 3", "Sans"}},
["vest - tak devices"] = {"ÉQUIP. POITRINE", {"Étui Juggernaut", "Drapeau", "Sans"}},
["vest - sling"] = {"SANGLE", {"Sangle 1", "Sangle 2", "Sans"}},
["belt - gear"] = {"POCHES CEINT.", {"Avec poches", "Sans"}},
["belt - lanyard"] = {"LONGE", {"Avec longe", "Sans"}},
["belt - holster"] = {"HOLSTER", {"Avec holster", "Sans"}},

tete = {
"COUVRE-CHEF",
{
"Sans", "Casque noir · visière relevée", "Casque noir · visière pare-balles",
"Casque noir · visière baissée", "Casque camouflé · visière relevée",
"Casque camouflé · visière et housse", "Casque camouflé · visière baissée", "Casque camouflé",
},
},
["tour de cou"] = {"TOUR DE COU", {"Sans", "Tour de cou"}},
["masque a gas"] = {"MASQUE À GAZ", {"Sans", "Masque à gaz"}},
gilets = {"GILET", {"Sans", "Gilet"}},
["accessoires gilets"] = {"ÉQUIP. GILET", {"Sans", "Kit 1", "Kit 2", "Kit 3", "Kit 4", "Kit 5"}},
ceinturon = {"CEINTURON", {"Sans", "Ceinturon"}},
holsters = {"ÉTUI", {"Sans", "Étui 1", "Étui 2", "Étui 3", "Étui 4"}},
taser = {"TASER", {"Sans", "Avec taser"}},
}

local alternatives = {
hat = {
[16] = {
"Couvre-chef 1", "Couvre-chef 2", "Couvre-chef 3", "Couvre-chef 4",
"Couvre-chef 5", "Sans couvre-chef", "Altyn · visière baissée",
"Altyn · visière relevée", "Titan Champion", "Bastion", "Chantier orange",
"Kiver-M · visière baissée", "Kiver-M · visière relevée",
"Maska-1Sh · visière baissée", "Maska-1Sh · visière relevée", "TSh-4M2",
},
},
hands = {[2] = {"Mechanix", "Oakley"}},
glasses = {[3] = {"Lunettes de soleil 2", "Lunettes de soleil 1", "Sans"}},
vest = {[2] = {"Gilet d’équipage", "Gilet DCS AMF"}},
helmet = {
[3] = {"Casque Maritime", "Béret 1er RPIMa", "Sans"},
[6] = {
"Visière baissée", "Visière relevée", "Casque de pilote", "Sans",
"Casque FÉLIN AMF", "ELNO DH-586 AMF",
},
},
["vest gear"] = {
[7] = {
"Poches 1", "Poches 2", "Sans", "DCS · Infanterie", "DCS · Chef d’équipe",
"DCS · Tireur de précision", "DCS · Opérateur",
},
},
}


alternatives.hat[18] = table.Add(table.Copy(alternatives.hat[16]), {"Ouchanka", "Casque avec filet"})
alternatives.helmet[7] = table.Add(table.Copy(alternatives.helmet[3]), {
"Bob à feuilles · sable", "Bob à feuilles · forêt", "Bob à feuilles · alpin", "Bob à feuilles · BME",
})

local camouflages = {foret = "Forêt EMR", sable = "Sable", neige = "Neige"}

local accessoryTitles = {hood = "CAGOULE", face = "MASQUE", eyes = "LUNETTES BALISTIQUES", head = "CHAPEAU"}
local accessorySkinTitles = {hood = "TEINTE / CAMO CAGOULE", face = "TEINTE MASQUE", eyes = "TEINTE LUNETTES BALIST."}

local function frenchSkins(path)
if path:find("/infanterie/female_ce_", 1, true) then
return {"Forêt (CE)", "Sable", "Chasseur alpin", "Multi-environnement (BME)"}
elseif path:find("/fr_alpin/female_", 1, true) then
return {"Chasseur alpin", "Forêt (CE)", "Sable", "Multi-environnement (BME)"}
end
end

local function skinLabel(path, count, value)
local names = frenchSkins(path)
if names and names[value + 1] then return names[value + 1] end
if count == 3 and path:find("/tenue_ru/ru/", 1, true) then
return camouflages[Uniforms.RussianTerrain(path, value)]
end


local face, offset = Uniforms.ModelFace(path, value)
value = offset or value

if face == "african" or path:find("/african.mdl", 1, true) or path:find("_african.mdl", 1, true) then
return "Visage " .. (value + 1)
end

return "Visage " .. (math.floor(value / 2) + 1) .. (value % 2 == 1 and " · yeux bleus" or "")
end


local gromskoNames = {casque = {"Casque lourd", "Sans", "Casque avec filet"}, holster = {"Holster vert", "Sans", "Holster beige"},
lunettes = {"Sans", "Avec"}, genouilleres = {"Sans", "Avec"}, ceinture = {"Sans", "Avec"}}
local gromskoTitles = {["poche a eau"] = "POCHE À EAU", ["sac a dos"] = "SAC À DOS", genouilleres = "GENOUILLÈRES",
epaulieres = "ÉPAULIÈRES", ["boitier et cable"] = "BOÎTIER ET CÂBLE", ["radio et telephone"] = "RADIO ET TÉLÉPHONE",
["etiquettes casque"] = "ÉTIQUETTES CASQUE", ["etiquettes gilet"] = "ÉTIQUETTES GILET", visiere = "VISIÈRE", ["protege-bouche"] = "PROTÈGE-BOUCHE"}



local gromskoViews = {
["/ru_strzyga_"] = {
["casque"] = {"head", -16, {z = -3.3, span = 48.8, y = -0.7}, {z = 0.5, span = 73, y = -0.7}},
["protege-bouche"] = {"head", -16, {z = -0.8, span = 17.3, y = -0.9}, {z = 0.5, span = 25, y = -1}},
["visiere"] = {"head", -28, {z = 1.4, span = 11, y = -2.2}, {z = 2.2, span = 20, y = -2.3}},
["optique casque"] = {"head", -16, {z = 4.8, span = 15.1, y = -1.5}, {z = 6.1, span = 21.6, y = -1.6}},
["casque audio"] = {"head", -60, {z = 1.4, span = 11.6, y = 0.1}, {z = 2.2, span = 21.8, y = -0.1}},
["gilet"] = {"bust", -16, {z = -14.5, span = 45.9, y = -0.1}, {z = -10.9, span = 69, y = -0.1}},
["epaulieres"] = {"bust", -16, {z = -12.3, span = 29.6, y = 0.5}, {z = -10, span = 59.5, y = 0.3}, arms = true},
["protection jambes"] = {"legs", -16, {z = -33.9, span = 48.8, y = 0}, {z = -30.2, span = 73.9, y = 0}},
["chargeurs"] = {"bust", -16, {z = -17.1, span = 23.6, y = -1.7}, {z = -15.3, span = 39.5, y = -1.8}},
["holster"] = {"legs", -16, {z = -31.2, span = 42.3, y = -5.1}, {z = -27.9, span = 64.8, y = -5.1}},
["sacoche cuisse"] = {"legs", 60, {z = -23.3, span = 8.6, y = 2.9}, {z = -22.7, span = 20, y = 2.9}},
["sac a dos"] = {"bust", 160, {z = -14.7, span = 48.5, y = -0.9}, {z = -10.9, span = 72.3, y = -0.7}},
["radio"] = {"bust", 160, {z = -12.5, span = 56.8, y = -9.2}, {z = -8.1, span = 85.3, y = -9.2}},
["boitier et cable"] = {"bust", -16, {z = -6.5, span = 42.1, y = 1.9}, {z = -3.3, span = 62.5, y = 2.1}},
["accessoires gilet"] = {"bust", 60, {z = -17.8, span = 20.1, y = 1.2}, {z = -16.3, span = 28.5, y = 1.5}},
["etiquettes casque"] = {"head", -60, {z = 5.8, span = 6.9, y = -2.4}, {z = 6.5, span = 20, y = -2.8}},
["etiquettes gilet"] = {"bust", -16, {z = -8.5, span = 9.2, y = -1.7}, {z = -7.8, span = 20, y = -1.8}},
["lunettes"] = {"head", -28, {z = 1.6, span = 10, y = -1.4}, {z = 2.4, span = 20, y = -1.3}},
["genouilleres"] = {"legs", -16, {z = -46.7, span = 22.6, y = 0.4}, {z = -45.1, span = 41.8, y = 0.3}},
["ceinture"] = {"legs", -16, {z = -24.3, span = 21.2, y = -0.6}, {z = -22.5, span = 41.9, y = -0.6}},
},
}

local function gromskoView(path, name)
for stem, views in pairs(gromskoViews) do
if path:find(stem, 1, true) then return views[string.lower(string.Trim(name))] end
end
end

local function groupLabels(group, path)
local key = string.lower(string.Trim(group.name))
if path:find("/tenue_ru/gromsko/", 1, true) then
return gromskoTitles[key] or MRPUI.Upper(key), gromskoNames[key] or {"Avec", "Sans"}
end
if key == "berets et casques" then
local source = labels["bérets & casques"][2]
local names = {}
for i = 1, 16 do names[i] = source[i] end
for i = 17, 21 do names[i] = source[i + 7] end
for i = 22, 28 do names[i] = source[i - 5] end
return "COUVRE-CHEF", names
end
if key == "equipements du gilet" then key = "equipements gilet" end
local def = labels[key]
if key == "glasses" and group.num == 3 then return "LUNETTES DE SOLEIL", alternatives.glasses[3] end

if not def then return MRPUI.Upper(key), "Option" end

if key == "vest" and group.submodels and group.submodels[1] == "empty" then
return def[1], {"Gilet tactique", "Sans"}
end

if key == "belt" and group.submodels and (group.submodels[1] == "" or group.submodels[1] == "empty") then
return def[1], {"Ceinturon", "Sans"}
end

return def[1], alternatives[key] and alternatives[key][group.num] or def[2]
end


local insignia = {}

local function rankIDs(ent)
local path = ent:GetModel()

if not insignia[path] then
local ids = {}

for _, group in ipairs(ent:GetBodyGroups()) do
if Uniforms.IsLockedBodygroup(group.name) then ids[#ids + 1] = group.id end
end

insignia[path] = ids
end

return insignia[path]
end

hook.Add("PrePlayerDraw", "ParadoxMRP:Insignia", function(ply)
local char = ply:GetChar()

if not char or not char:GetHideInsignia() then return end

local ids = rankIDs(ply)

if #ids == 0 then return end

ply.mrpInsignia = ply.mrpInsignia or {}

for _, id in ipairs(ids) do
ply.mrpInsignia[id] = ply:GetBodygroup(id)
ply:SetBodygroup(id, 0)
end
end)

hook.Add("PostPlayerDraw", "ParadoxMRP:Insignia", function(ply)
if not ply.mrpInsignia then return end

for id, value in pairs(ply.mrpInsignia) do
ply:SetBodygroup(id, value)
ply.mrpInsignia[id] = nil
end
end)


if Paradox.RegisterInteraction then
Paradox.RegisterInteraction("paradoxmrp_wardrobe", {
label = "Vestiaire militaire",
canShow = function(ply, target)
if IsValid(window) or not IsValid(target) or target:GetClass() ~= Uniforms.Class then
return false
end

local pos = ply:GetPos()

return pos:DistToSqr(target:NearestPoint(pos)) <= Uniforms.UseDistance * Uniforms.UseDistance
end,
onClient = function()
RunConsoleCommand("paradoxmrp_uniforms")
end,
})
end

local PROMPT_LABEL = "Vestiaire militaire"
local promptCache = {key = "E", scale = 0, pad = 12, keyW = 28, labelW = 140, totalW = 200, nextCheck = 0}

local function refreshPromptCache()
local now = CurTime()
local pad = UI.Scale(12)
local needKey = now >= promptCache.nextCheck

if not needKey and promptCache.scale == pad then return end

if needKey then
promptCache.key = string.upper(input.LookupBinding("+use") or "E")
promptCache.nextCheck = now + 1
end

promptCache.scale = pad
promptCache.pad = pad
promptCache.keyW = math.max(UI.Scale(28), MRPUI.TextWidth(promptCache.key, "meta") + pad)
promptCache.labelW = MRPUI.TextWidth(PROMPT_LABEL, "body")
promptCache.totalW = pad * 3 + promptCache.keyW + promptCache.labelW
end

local function canShowClosetPrompt(ply)
local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return false end

if ParadoxMRP.Binds and not ParadoxMRP.Binds.CanTriggerShortcut() then return false end

if (ParadoxMRP.F4 and ParadoxMRP.F4.IsOpen())
or (ParadoxMRP.Characters and ParadoxMRP.Characters._cl and IsValid(ParadoxMRP.Characters._cl.overlay))
or (ParadoxMRP.Scoreboard and ParadoxMRP.Scoreboard._cl
and IsValid(ParadoxMRP.Scoreboard._cl.rootOverlay)) then
return false
end

return true
end

hook.Add("HUDPaint", "ParadoxMRP:ClosetPrompt", function()
local ply = LocalPlayer()

if IsValid(window) or vgui.CursorVisible() or not IsValid(ply) or not ply:Alive() or not ply:InChar() then
return
end

local tr = MRPUI.GetEyeTrace(ply)
local ent = tr and tr.Entity

if not IsValid(ent) or ent:GetClass() ~= Uniforms.Class or not canShowClosetPrompt(ply) then return end

local pos = ply:GetPos()

if pos:DistToSqr(ent:NearestPoint(pos)) > Uniforms.UseDistance * Uniforms.UseDistance then return end

refreshPromptCache()

local pad = promptCache.pad
local totalW = promptCache.totalW
local keyW = promptCache.keyW
local x = math.floor((ScrW() - totalW) * 0.5)
local y = math.floor(ScrH() * 0.57) + UI.Scale(58)

R.Rect(x, y - pad * 2, totalW, pad * 4, 0, promptBg)
R.Rect(x + pad, y - pad, keyW, pad * 2, 0, C.line)
MRPUI.DrawText(promptCache.key, "meta", x + pad + keyW * 0.5, y, C.text, 1, 1)
MRPUI.DrawText(PROMPT_LABEL, "body", x + pad * 2 + keyW, y, C.text, 0, 1)
end)


local function nativeEmpty(group, value)
local names = group.submodels
local label = names and (names[value] or names[tostring(value)]) or ""

return label == "" or string.lower(label) == "empty"
end

local function nativeChange(data, group, value)
local name = string.lower(group.name)
local worn = not nativeEmpty(group, value)

if A.IsNativeHatGroup(name) and worn then data.head = "" end


if name == "head balaclava" then
data.hood, data.hoodSkin = "", 0

if (value or 0) > 0 then data.face, data.faceSkin = "", 0 end
end

if name == "head mask" and worn then data.face, data.faceSkin = "", 0 end

if A.IsNativeEyeGroup(name) and worn then
data.eyes, data.eyesSkin = "", 0

if A.Items[data.face] and A.Items[data.face].coversEyes then
data.face, data.faceSkin = "", 0
end
end
end

local function button(parent, x, y, w, h, label, variant, click)
local btn = MRPUI.LayoutButton(parent)
UI.Place(btn, x, y, w, h)
btn:SetText(label)
btn.paradoxVariant = variant
if variant == "primary" then
btn:SetContentAlignment(4)
btn:SetTextInset(UI.Scale(16), 0)
end
btn.DoClick = click
return btn
end

local function mark(x, y, size)
R.Rect(x, y, size, size, 0, C.gold)
local pad = math.floor(size / 6)
UI.Icon("check", x + pad, y + pad, size - 2 * pad, C.onGold)
end

local function shade(w, h)
local band = math.floor(h * 0.47)
R.Gradient(0, h - band, w, band, 0, P.clear, P.ink, true)
end

local function tilePaint(w, h, active, hot, locked)
if locked then
R.Rect(0, 0, w, h, 0, P.veil)
elseif active then
R.Gradient(0, 0, w, h, 0, C.transparent, P.selected, true)
elseif hot then
R.Rect(0, 0, w, h, 0, C.goldLight)
end
R.Outline(0, 0, w, h, 0, (active or hot) and C.gold or C.border, active and UI.Scale(2) or 1)
end


local categoryOrder = {
["CAMOUFLAGE"] = 1, ["CASQUE"] = 2, ["COUVRE-CHEF"] = 2, ["CHAPEAU"] = 2, ["VISAGE"] = 3,
["LUNETTES BALISTIQUES"] = 4, ["TEINTE LUNETTES BALIST."] = 4, ["CAGOULE"] = 4, ["TEINTE / CAMO CAGOULE"] = 4,
["MASQUE"] = 4, ["TEINTE MASQUE"] = 4, ["MASQUE À GAZ"] = 4, ["TOUR DE COU"] = 4,
["APPARENCE"] = 3, ["JVN PVS-31"] = 4, ["SAC À DOS"] = 4, ["LUNETTES"] = 4,
["LUNETTES ESS"] = 4, ["LUNETTES TACTIQUES"] = 4, ["LUNETTES DE SOLEIL"] = 4,
["VESTE / GILET"] = 5, ["POCHES GILET"] = 5, ["ÉQUIP. GILET"] = 5, ["GILET"] = 5,
["ÉQUIP. DOS"] = 6, ["PANTALON"] = 6, ["GANTS"] = 7, ["CHAUSSURES"] = 7,
["GALON"] = 8,
}
local shortTitles = {
["LUNETTES ESS"] = "Lunettes ESS", ["MASQUE À GAZ"] = "Masque à gaz",
["JVN PVS-31"] = "JVN PVS-31", ["BATTERIE NVG"] = "Batterie NVG", ["GPS POIGNET"] = "GPS poignet",
["ÉQUIP. DOS"] = "Équip. dos", ["ÉQUIP. GILET"] = "Équip. gilet",
["ÉQUIP. POITRINE"] = "Équip. poitrine", ["ÉCUSSON"] = "Écusson", ["ÉCUSSON DROIT"] = "Écusson droit",
["ÉCUSSON GAUCHE"] = "Écusson gauche", ["ÉTUI CEINTURE"] = "Étui ceinture", ["SAC À DOS"] = "Sac à dos",
["GILET COMPLÉMENTAIRE"] = "Gilet complémentaire", ["TÊTE"] = "Tête",
["POCHE À EAU"] = "Poche à eau", ["GENOUILLÈRES"] = "Genouillères", ["ÉPAULIÈRES"] = "Épaulières",
["BOÎTIER ET CÂBLE"] = "Boîtier et câble", ["RADIO ET TÉLÉPHONE"] = "Radio et téléphone",
["ÉTIQUETTES CASQUE"] = "Étiquettes casque", ["ÉTIQUETTES GILET"] = "Étiquettes gilet", ["VISIÈRE"] = "Visière",
["PROTÈGE-BOUCHE"] = "Protège-bouche",
}
local function tileLabel(title)
return shortTitles[title] or title:sub(1, 1) .. string.lower(title:sub(2))
end


local function squareUV(w, h)
local aspect = w / math.max(1, h)

if aspect < 1 then return 0.5 - aspect * 0.5, 0, 0.5 + aspect * 0.5, 1 end

local span = 1 / aspect

return 0, 0.5 - span * 0.5, 1, 0.5 + span * 0.5
end




local function readParts(mdl, groups)
local bytes = mdl:Size()
if bytes < 240 or mdl:Read(4) ~= "IDST" then return end
local version = mdl:ReadLong()
if version < 44 or version > 49 then return end
mdl:Seek(220)
local refs, skins, skinOffset = mdl:ReadLong(), mdl:ReadLong(), mdl:ReadLong()
local count, offset = mdl:ReadLong(), mdl:ReadLong()
if refs < 1 or refs > 512 or skins < 1 or skinOffset < 0 or skinOffset + refs * 2 > bytes
or count ~= #groups or count > 128 or offset < 0 or offset + count * 16 > bytes then return end

local skin, parts = {}, {}
mdl:Seek(skinOffset)
for i = 0, refs - 1 do skin[i] = mdl:ReadUShort() end
for _, group in ipairs(groups) do
local pos = offset + group.id * 16
if group.id < 0 or group.id >= count then return end
mdl:Seek(pos + 4)
local variants = mdl:ReadLong()
if variants ~= group.num or variants < 1 or variants > 256 then return end
mdl:Seek(pos + 12)
local start = pos + mdl:ReadLong()
if start < 0 or start + variants * 148 > bytes then return end
local part = {}
parts[group.id] = part
for i = 0, variants - 1 do
local model = start + i * 148
mdl:Seek(model + 72)
local meshes, address = mdl:ReadLong(), model + mdl:ReadLong()
if meshes < 0 or meshes > 128 or address < 0 or address + meshes * 116 > bytes then return end
local slots = {}
part[i] = slots
for j = 0, meshes - 1 do
mdl:Seek(address + j * 116)
local slot = skin[mdl:ReadLong()]
if not slot then return end
slots[#slots + 1] = slot
end
if meshes > 0 then part.first = part.first or i else part.empty = i end
end
end
return parts
end

local function neutralPart(part, count, keep)
if part.empty then return part.empty end
for i = 0, count - 1 do
local shared = false
for _, slot in ipairs(part[i]) do
if keep[slot] then shared = true break end
end
if not shared then return i end
end
return 0
end



local function isolatePart(ent, groups, parts, id, value)
local part = parts and parts[id]
if not part or not part.first then return false end
if not part[value] or #part[value] == 0 then value = part.first end
local keep, hide = {}, {}
for _, slot in ipairs(part[value]) do keep[slot] = true end
ent:SetSubMaterial()
ent:SetBodygroup(id, value)
for _, group in ipairs(groups) do
if group.id ~= id then
local other = parts[group.id]
local choice = neutralPart(other, group.num, keep)
ent:SetBodygroup(group.id, choice)
for _, slot in ipairs(other[choice]) do
keep[slot], hide[slot] = nil, true
end
end
end
if not next(keep) then return false end
for slot in pairs(hide) do
if slot < 32 then ent:SetSubMaterial(slot, "engine/occlusionproxy") end
end
return true
end

local function drawThumb(slot, x, y, w, h, uv, dim)
R.Rect(x, y, w, h, 0, P.thumb)

if not slot or not thumbReady[slot] then return end
if thumbReady[slot] ~= true then
local size = math.floor(h * 0.39)
UI.Icon(thumbReady[slot], x + (w - size) / 2, y + math.floor(h * 0.17), size, C.muted)
return
end

surface.SetMaterial(thumbMat[slot])
surface.SetDrawColor(255, 255, 255, dim and 110 or 255)
surface.DrawTexturedRectUV(x, y, w, h, uv[1], uv[2], uv[3], uv[4])
end

local function buildBodygroupOptions(group, allowedList, names)
local options = {}

for i = 0, group.num - 1 do
local text

if isfunction(names) then
text = names(i)
elseif isstring(names) then
text = names .. " " .. (i + 1)
else
text = names[i + 1] or ("Option " .. (i + 1))
end

local allowed = Uniforms.Allowed(allowedList, i)
options[#options + 1] = {
value = i,
label = text,
locked = not allowed,
reason = not allowed and "Réservé" or nil,
}
end

return options
end

local function buildSkinOptions(path, skinCount, allowedList, first, count)
local options = {}
first, count = first or 0, count or skinCount

for i = first, first + count - 1 do
local allowed = Uniforms.Allowed(allowedList, i)
options[#options + 1] = {
value = i,
label = skinLabel(path, skinCount, i),
locked = not allowed,
reason = not allowed and "Réservé" or nil,
}
end

return options
end

local function buildCamoOptions(path, allowedList)
local options = {}

for value = 0, 2 do
local allowed = Uniforms.Allowed(allowedList, value)
local available = Uniforms.CamoAvailable(path, value)
local locked = not allowed or not available

options[#options + 1] = {
value = value,
label = camouflages[Uniforms.RussianTerrain(path, value)],
locked = locked,
reason = not allowed and "Réservé" or (not available and "Indisponible" or nil),
}
end

return options
end

local function buildChoiceOptions(choices)
local options = {}

for _, choice in ipairs(choices) do
options[#options + 1] = {value = choice.id, label = choice.name}
end

return options
end

local function validOutfitName(raw)
local name = string.Trim(raw or "")
local length = utf8.len(name)

if not length or length > 32 or #name > 128 or name:find("%c") then return end

return name
end

local function open(token, characterID, worn, target, drafts, expiry)
local ply = LocalPlayer()

if not IsValid(ply) or not ply:Alive() or ply:GetCharID() ~= characterID or ply:GetModel() ~= worn then
return
end

local char, job = ply:GetChar(), Paradox.JobsByTeam[ply:Team()]

if not char or not job then return end

local path = target or worn
local dual = ParadoxMRP.InfantryOption(job)
local infantry = dual and path == ParadoxMRP.ModelForJob(job, char:GetModel(), true)
local cap = Uniforms.CrewBeret(path)
drafts = drafts or {}
local book = Uniforms.ReadLibrary(char:GetUniformPresets())

if not book or not util.IsValidModel(path) then
MRPUI.Toast("warning", "Vestiaire", "Cette tenue est indisponible.", 4)

return
end

if IsValid(window) then
if target then window.sent = true end
window:Remove()
end

local NC = Uniforms.NativeCamo
local sw, sh = ScrW(), ScrH()
local scale = math.min(sw / 1920, sh / 1080)

local function u(n)
return math.floor(n * scale + 0.5)
end

local ox = math.floor((sw - u(1920)) * 0.5)
local oy = math.floor((sh - u(1080)) * 0.5)

local leftX, leftW = ox + u(72), u(456)
local stageX, stageY, stageW, stageH = ox + u(576), oy + u(126), u(660), u(720)
local rightX, rightW = ox + u(1296), u(552)
local gridY, gridH = oy + u(210), u(636)
local f4 = ParadoxMRP.F4._cl
MRPUI.ConfigureFonts(scale)
local root = MRPUI.CreateOverlay("ParadoxMRPWardrobe")
window = root
root.token = token
root.sent = false
root.sentUntil = nil
root.presetBusy = false
root.presetBusyUntil = nil
local nextPresetNetAt = 0
local nextApplyNetAt = 0

local regimentID = char:GetRegimentID()
local regiment = ParadoxMRP.JobRegiments[regimentID]
local crest = MRPUI.UnitCatalog.units[regimentID]
local playerName = MRPUI.FitText(MRPUI.Upper(char:GetName()), MRPUI.Font("action"), u(256))
local shownRank, rankGroup, rankCaption

root.Paint = function()
MRPUI.DrawBrand(ox + u(112), oy + u(55), u(52))
MRPUI.DrawText("VESTIAIRE", "headline", ox + u(168), oy + u(55), C.text, 0, 1)
R.Rect(ox + u(378), oy + u(37), 1, u(36), 0, C.line)
R.Rect(leftX, oy + u(110), u(1776), 1, 0, C.line)
R.Rect(leftX, oy + u(951), u(1776), 1, 0, C.line)
MRPUI.UnitCatalog.DrawCrest(crest, ox + u(1446), oy + u(28), u(54) / 208)
MRPUI.DrawText(playerName, "action", ox + u(1514), oy + u(41), C.text, 0, 1)
MRPUI.DrawText(rankCaption or "", "meta", ox + u(1514), oy + u(71), C.muted, 0, 1)
MRPUI.DrawText("ÉQUIPEMENT", "heading", leftX, oy + u(166), C.text, 0, 1)
end

local expires = expiry or CurTime() + Uniforms.SessionSeconds
local thumbs

root.OnRemove = function(self)
if window == self then window = nil end

if thumbs then thumbs.remove() end

if self.sent then return end

net.Start("ParadoxMRP:UniformSet")
net.WriteUInt(token, 32)
net.WriteBool(false)
net.SendToServer()
end


local preview = MRPUI.ModelPreview(root, path, stageX, stageY, stageW, stageH, {
interactive = true,
cameraMode = "body",
angle = -16,
skin = ply:GetSkin(),
headroom = 0.04,
noWheelZoom = true,
grounded = true,
})
preview:SetCursor("sizewe")
local model = preview:GetEntity()

if not IsValid(model) then
root:Remove()

return
end

local groups = model:GetBodyGroups()
local skinCount = model:SkinCount()
local separateCamo = Uniforms.CanChooseCamo(path, skinCount)
local supported = A.Profile(path) ~= nil
local combined = supported and A.Profile(path).combined
local hasGear = G.Profile(path) ~= nil
local ids = rankIDs(model)
local function previewGrade(id)
if path == worn then return ply:GetBodygroup(id) end
local rank = ParadoxMRP.Ranks.GetPlayerRank(ply)
return rank and Uniforms.FrenchGrades[string.upper(string.Trim(rank.short or ""))] or 0
end
local balaclava

for _, group in ipairs(groups) do
if string.lower(string.Trim(group.name)) == "head balaclava" then balaclava = group end
end


local live = {
skin = ply:GetSkin(),
groups = {},
camo = separateCamo and ply:GetNW2Int("MarnalCamouflage", 0) or nil,
hidden = char:GetHideInsignia() == true,
acc = book.accessories,
equip = G.Effective(path, book.equipment),
}

local saved = path ~= worn and Uniforms.SpareOutfit(book, job, path)
if path ~= worn then
live.skin = saved and saved.skin or (infantry and frenchSkins(path) and 3 or 0)
end
live.beret = cap and (path == worn and ply:GetNW2Bool("MRPCrewBeret", false) or saved and saved.beret) or false
for _, group in ipairs(groups) do
local id = group.id
local v = saved and (saved.groups[id] or saved.groups[tostring(id)])
if path == worn then v = ply:GetBodygroup(id) end
live.groups[id] = v or Uniforms.DefaultGroup(job, path, group) or 0
end

local function nativeHood(state)
return balaclava ~= nil and (state.groups[balaclava.id] or 0) > 0
end

local function hoodWorn(state)
return (state.acc and state.acc.hood or "") ~= "" or nativeHood(state)
or (hasGear and state.equip and (state.equip.hood or "") ~= "")
end


local function stage(ent, state, cat, value)
ent:SetSkin(state.skin)

for id, v in pairs(state.groups) do
if ent:GetBodygroup(id) ~= v then ent:SetBodygroup(id, v) end
end

if cat then
local refused = cat.mutate(ent, state, value)

if refused then return refused end
end
Uniforms.SealParts(ent)

for _, group in ipairs(groups) do
state.groups[group.id] = ent:GetBodygroup(group.id)
end

if A.FitNativeHead(groups, state.groups) then
for id, v in pairs(state.groups) do
if ent:GetBodygroup(id) ~= v then ent:SetBodygroup(id, v) end
end
end

ent:SetSkin(state.skin)

if separateCamo and not (state.camo ~= nil and Uniforms.Allowed(job.skins, state.camo)
and Uniforms.ApplyCamo(ent, state.camo)) then
state.camo = nil
Uniforms.ApplyCamo(ent, 0)
end

Uniforms.WardrobeInsignia(ent, ply, state.hidden)

for _, id in ipairs(ids) do
local v = state.hidden and 0 or previewGrade(id)

if ent:GetBodygroup(id) ~= v then ent:SetBodygroup(id, v) end
end

ent.mrpCrewBeret = state.beret == true
state.acc = A.Effective(path, job.faction, state.acc, state.groups, job.regiment, hasGear and state.equip or nil)


if state.beret and A.HarnessClash(state.acc.face, state.acc.head, "beret") then
state.acc.face, state.acc.faceSkin = "", 0
end
end

stage(model, live)

if supported or hasGear then
A.BindPreview(preview, function() return live.acc end, ply, function() return live.equip end)
end

local initial = table.Copy(live)
if drafts[path] then
live = drafts[path].state
stage(model, live)
end
local editable = {}

for _, group in ipairs(groups) do
if group.num > 1 and not Uniforms.IsLockedBodygroup(group.name) then
editable[#editable + 1] = group.id
end
end

local function isDirty()
if path ~= worn or live.beret ~= initial.beret then return true end
if live.skin ~= initial.skin or live.hidden ~= initial.hidden then return true end

if separateCamo and live.camo ~= initial.camo then return true end

for _, id in ipairs(editable) do
if live.groups[id] ~= initial.groups[id] then return true end
end

if A.Encode(live.acc) ~= A.Encode(initial.acc) then return true end

if hasGear and G.Encode(live.equip) ~= G.Encode(initial.equip) then return true end

return false
end


local cats, catIndex = {}, {}
local selected
local fullBody = false


local function dropCombined(ent, id)
if ent:GetBodygroup(id) == 0 then return end

for _, group in ipairs(groups) do
if group.id == id and not Uniforms.Allowed(job.bodygroups and job.bodygroups[group.name], 0) then
return "Ce métier impose une pièce qui ne se porte pas avec ce choix."
end
end

ent:SetBodygroup(id, 0)
end

local function combinedChange(ent, id, value)
if not combined or value == 0 then return end

if id == combined.gas then
return dropCombined(ent, combined.scarf)
elseif id == combined.scarf then
return dropCombined(ent, combined.gas)
end
end


local function groupCat(group, camo)
local allowedList = job.bodygroups and job.bodygroups[group.name]
local title, names, frame, angle

if camo then
title, frame, angle = "CAMOUFLAGE", "body", -16
names = function(i) return NC.Label(path, i) or ("Camouflage " .. (i + 1)) end
else
title, names = groupLabels(group, path)
frame, angle = focusFor(group.name)
end


local view = not camo and gromskoView(path, group.name) or nil
if view then frame, angle = view[1], view[2] end

local crew = cap and group.id == cap.group
local options = buildBodygroupOptions(group, allowedList, names)
for i = #options, 1, -1 do
if Uniforms.SizeValue(path, group.id, options[i].value) ~= options[i].value then table.remove(options, i) end
end
local gas = combined and group.id == combined.gas

if crew then
title = "COUVRE-CHEF"
options[#options + 1] = {value = group.num, label = cap.label, locked = false}
end


if gas then options[3] = nil end

return {
id = "group_" .. group.id, groupID = group.id, title = title, frame = frame, angle = angle, view = view,
native = string.lower(group.name), options = options,
getValue = function()
if crew and live.beret then return group.num end

local worn = live.groups[group.id]
return gas and math.min(worn, 1) or Uniforms.SizeValue(path, group.id, worn)
end,
mutate = function(ent, state, v)
if crew then
state.beret = v == group.num
if state.beret then v = cap.bare end
end

local refused = Uniforms.RefuseVestRadio(ent, group.id, v) or combinedChange(ent, group.id, v)

if refused then return refused end

ent:SetBodygroup(group.id, v)
Uniforms.EnforceDependencies(ent, group.name, v, state.groups[group.id])

if not camo then nativeChange(state.acc, group, v) end
end,
}
end

local function gearMutate(slot)
return function(_, state, v)
state.equip[slot] = v

if slot == "hood" and v ~= "" then state.acc.face, state.acc.faceSkin = "", 0 end
end
end

local function gearCat(slot, choices)
local frame, angle = focusFor(slot == "hood" and "cagoule" or slot == "bag" and "sac" or "gilet")

return {
id = "gear_" .. slot, title = G.Labels[slot], frame = frame, angle = angle, gear = slot,
options = buildChoiceOptions(choices),
getValue = function() return live.equip[slot] end,
mutate = gearMutate(slot),
}
end


local function dropNativeHood(ent, state)
if not nativeHood(state) then return end

if not Uniforms.Allowed(job.bodygroups and job.bodygroups[balaclava.name], 0) then
return "La cagoule de cette tenue est imposée : aucun masque possible."
end

ent:SetBodygroup(balaclava.id, 0)
end

local profile = A.Profile(path)
local hatGroup = profile and profile.hatGroup


local function hatLabel(state)
if state.beret then return "beret" end

local value = hatGroup and state.groups[hatGroup]
local label = value and profile.hatLabels[value + 1] or ""

return label ~= "empty" and label or ""
end



local function dropSoftHat(ent, state, id)
if not A.Items[id] or not A.Items[id].harness then return end

local own = state.acc.head or ""
local softOwn = A.HarnessClash(id, own)


if own ~= "" and not softOwn then return end



if A.HarnessClash(id, "", hatLabel(state)) then
local bare

for i, label in ipairs(profile.hatLabels) do
if label == "" or label == "empty" then bare = i - 1 break end
end

local group

for _, g in ipairs(groups) do
if g.id == hatGroup then group = g break end
end

if not bare or not group
or not Uniforms.Allowed(job.bodygroups and job.bodygroups[group.name], bare) then
return "Ce métier impose ce couvre-chef : le masque à gaz ne se porte pas avec (son harnais le traverse)."
end

ent:SetBodygroup(hatGroup, bare)
state.beret = false
end

if softOwn then state.acc.head = "" end
end

local function accessoryMutate(slot)
return function(ent, state, id)
local mask = slot == "face" and id ~= ""
local refused = mask and (dropNativeHood(ent, state) or dropSoftHat(ent, state, id))
or combined and slot == "hood" and id ~= "" and dropCombined(ent, combined.gas)

if refused then return refused end

state.acc[slot] = id

if slot ~= "head" then state.acc[slot .. "Skin"] = 0 end

local item, face = A.Items[id], A.Items[state.acc.face]

if slot == "face" and item and item.coversEyes then
state.acc.eyes, state.acc.eyesSkin = "", 0
elseif slot == "eyes" and id ~= "" and face and face.coversEyes then
state.acc.face, state.acc.faceSkin = "", 0
end

A.ApplyExclusive(state.acc, slot)

if mask and hasGear and state.equip then state.equip.hood = "" end
end
end

local function accessoryCat(slot, choices)
return {
id = "acc_" .. slot, title = accessoryTitles[slot] or MRPUI.Upper(slot),
frame = "head", accessory = slot,
options = buildChoiceOptions(choices),
getValue = function() return live.acc[slot] end,
mutate = accessoryMutate(slot),
}
end

local function accessorySkinCat(slot, skins, item)
local options = {}

for _, i in ipairs(skins) do
local camo = A.SkinCamo(item, i)
options[#options + 1] = {value = i, label = camo and camo.name or "Variante " .. (i + 1)}
end

return {
id = "accskin_" .. slot, title = accessorySkinTitles[slot] or "TEINTE", frame = "head",
accessorySkin = slot,
options = options,
getValue = function() return live.acc[slot .. "Skin"] or 0 end,
mutate = function(_, state, v) state.acc[slot .. "Skin"] = v end,
}
end

local function buildCats()
local list = {}

local function add(cat)
cat.frame = cat.frame or "bust"
cat.angle = cat.angle or -16
list[#list + 1] = cat
end

local camoGroup = NC and NC.Group(path)

if separateCamo then
add({
id = "camo", title = "CAMOUFLAGE", frame = "body",
options = buildCamoOptions(path, job.skins),
getValue = function() return live.camo end,
mutate = function(_, state, v) state.camo = v end,
})
end

for _, group in ipairs(groups) do
if group.id == camoGroup and group.num > 1 and not Uniforms.IsLockedBodygroup(group.name) then
add(groupCat(group, true))
end
end

if separateCamo or skinCount > 1 then
local camoSkin = frenchSkins(path) or skinCount == 3 and path:find("/tenue_ru/ru/", 1, true)
add({
id = "skin", title = separateCamo and "VISAGE" or (camoSkin and "CAMOUFLAGE" or "APPARENCE"),
frame = (separateCamo or not camoSkin) and "head" or "body",
options = buildSkinOptions(path, skinCount, not separateCamo and job.skins or nil,
Uniforms.FaceRange(job, path, char:GetModel())),
getValue = function() return live.skin end,
mutate = function(_, state, v) state.skin = v end,
})
end

for _, slot in ipairs(hasGear and G.Slots or {}) do
local choices = G.Options(path, slot)

if #choices > 1 then add(gearCat(slot, choices)) end
end

for _, group in ipairs(groups) do
local automatic = combined and group.id == combined.head

if group.id ~= camoGroup and group.num > 1 and not automatic
and not Uniforms.IsLockedBodygroup(group.name) and not Uniforms.FixedGroup(path, group.id) then
add(groupCat(group, false))
end
end

for _, slot in ipairs(supported and A.Slots or {}) do
local choices = A.Options(path, job.faction, slot, job.regiment)
local equipped = #choices > 1 and A.Items[live.acc[slot]]
local skins = slot ~= "head" and equipped and A.SkinChoices(equipped.id, job.faction) or {}

if #choices > 1 then add(accessoryCat(slot, choices)) end

if #skins > 1 then add(accessorySkinCat(slot, skins, equipped)) end
end

if #ids > 0 then
add({
id = "galon", title = "GALON", frame = "bust",
options = {{value = false, label = "Visible"}, {value = true, label = "Masqué"}},
getValue = function() return live.hidden end,
mutate = function(_, state, v) state.hidden = v == true end,
})
end


for i, cat in ipairs(list) do cat.order = (categoryOrder[cat.title] or 9) * 256 + i end
table.sort(list, function(a, b) return a.order < b.order end)
add({id = "presets", title = "MES TENUES", frame = "body"})

return list
end


thumbs = (function()
local ent = ClientsideModel(path, RENDERGROUP_OPAQUE)

if not IsValid(ent) then return {remove = function() end, queue = function() end, step = function() end} end

ent:SetNoDraw(true)
ent:SetPos(vector_origin)
local _, yaw = MRPUI.SetPreviewIdle(ent)
yaw = yaw or 0
ent:SetupBones()
local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
local headPos = bone and ent:GetBonePosition(bone)
local headZ = (headPos and headPos.z > 30) and headPos.z or 64
local current = {}
local fake = {GetEntity = function() return ent end}

if supported or hasGear then
A.BindPreview(fake, function() return current.acc end, ply, function() return current.equip end)
end



local mdl = file.Open(path, "rb", "GAME")
local parts = mdl and readParts(mdl, groups)
if mdl then mdl:Close() end
local piece = parts and ClientsideModel(path, RENDERGROUP_OPAQUE)
local forearms = {}
local away = Vector(0, 0, -256)
if IsValid(piece) then
piece:SetNoDraw(true)
piece:SetPos(vector_origin)
piece:SetSkin(0)
MRPUI.SetPreviewIdle(piece)
for _, side in ipairs({"L", "R"}) do
local boneID = piece:LookupBone("ValveBiped.Bip01_" .. side .. "_Forearm")
if boneID then forearms[#forearms + 1] = boneID end
end
end

local function prepareTask(task)
local state, cat = task.state, task.equipment
if cat and cat.groupID and not (cap and cat.groupID == cap.group and state.beret) then
if IsValid(piece) and isolatePart(piece, groups, parts, cat.groupID, state.groups[cat.groupID]) then


local lower = cat.frame == "legs" or task.frame == "pouch" or cat.title == "GILET"
if cat.view then lower = not cat.view.arms end
for _, index in ipairs(forearms) do
piece:ManipulateBonePosition(index, lower and away or vector_origin, false)
end
return piece
end
return
end
if stage(ent, state, task.cat, task.value) then return end
if not cat then
current.acc, current.equip = state.acc, hasGear and state.equip or nil
return ent
end



current.acc, current.equip = A.Empty(), G.Effective(path)
ent.mrpCrewBeret = cat.groupID ~= nil and state.beret == true
local slot = cat.gear or cat.accessory or cat.accessorySkin
if slot then
local source = cat.gear and state.equip or state.acc
local dest = cat.gear and current.equip or current.acc
dest[slot] = source[slot]
if dest[slot] == "" and not cat.accessorySkin and cat.options[2] then
dest[slot] = cat.options[2].value
end
if not cat.gear then dest[slot .. "Skin"] = source[slot .. "Skin"] or 0 end
end
return ent, true
end

local jobs, head = {}, 1
local camPos, camAng, entAng = Vector(), Angle(0, 180, 0), Angle()
local tanHalf = math.tan(math.rad(14))
local clear = P.thumb

local api = {}

function api.queue(list)
jobs, head = list, 1
end

function api.step()
for _ = 1, THUMB_PER_FRAME do
local task = jobs[head]

if not task then return end

jobs[head] = nil
head = head + 1
local subject, childOnly = prepareTask(task)
if subject then
entAng.y = yaw + task.angle
subject:SetAngles(entAng)
subject:InvalidateBoneCache()
subject:SetupBones()
local frame = istable(task.frame) and task.frame or FRAMES[task.frame] or FRAMES.bust
camPos:SetUnpacked(frame.span * 0.5 / tanHalf, frame.y or 0, headZ + frame.z)
thumbMaterial(task.slot)
render.PushRenderTarget(thumbRT[task.slot])
render.Clear(clear.r, clear.g, clear.b, 255, true, true)
cam.Start3D(camPos, camAng, 28, 0, 0, THUMB_SIZE, THUMB_SIZE, 4, 2048)
render.SuppressEngineLighting(true)
render.SetLightingOrigin(vector_origin)
render.ResetModelLighting(0.34, 0.37, 0.42)
render.SetModelLighting(BOX_FRONT, 0.88, 0.86, 0.80)
render.SetModelLighting(BOX_TOP, 0.62, 0.70, 0.52)
render.SetModelLighting(BOX_RIGHT, 0.42, 0.48, 0.56)
render.SetColorModulation(1, 1, 1)
render.SetBlend(1)

if subject == ent and fake.PreDrawModel then fake:PreDrawModel(ent) end
if not childOnly then subject:DrawModel() end
if subject == ent and fake.PostDrawModel then fake:PostDrawModel(ent) end

render.SuppressEngineLighting(false)
cam.End3D()
render.PopRenderTarget()
thumbReady[task.slot] = true
elseif task.equipment then
local title = task.equipment.title
thumbReady[task.slot] = title == "INSIGNES COL" and "rank"
or title:find("ÉCUSSON", 1, true) and "regiment" or "bag"
end
end
end

function api.remove()
jobs, head = {}, 1

if fake.OnRemove then fake:OnRemove() end

if IsValid(piece) then piece:Remove() end
if IsValid(ent) then ent:Remove() end
end

return api
end)()

root.thumbStep = thumbs.step

for slot = 1, THUMB_POOL do
thumbReady[slot] = false
end

local visibleEquipment = {}


local function thumbView(cat, category)
local title = cat.title
if cat.view then return cat.view[category and 3 or 4], cat.view[2] end
if category then
if title == "GANTS" then return "gloves", -4 end
if title == "CHAUSSURES" then return "pair", -16 end
if title == "SOUS-COUCHE" then return "collar", -16 end
if title == "ÉCUSSON DROIT" then return "rightPatch", 90 end
if title == "ÉCUSSON GAUCHE" then return "leftPatch", -90 end
if title == "BADGE POITRINE" then return "badge", -16 end
if title == "ACC. CEINTURE" then return "knife", -16 end
if title == "GOURDE" then return "canteen", -16 end
if title == "ÉTUI CEINTURE" then return "holster", -16 end
if title == "VESTE / GILET" then return "jacket", -16 end
if title == "POCHES GILET" then return "pouch", -16 end
if title == "SACOCHE" then return "belt", 160 end
if cat.frame == "legs" and title ~= "PANTALON" and title ~= "GENOUILLÈRES" then return "belt", -16 end
end
if title == "CAMOUFLAGE" then return category and "chest" or "bust", -16 end
if title == "GANTS" or title == "MONTRE" or title == "GPS POIGNET" then return "glove", 84 end
if title == "CHAUSSURES" then return "boots", -16 end
if title == "CASQUE" or title == "COUVRE-CHEF" or title == "CHAPEAU" then return "helmet", -16 end
if title == "JVN PVS-31" then return "helmet", 28 end
if title == "LUNETTES TACTIQUES" or title == "LUNETTES ESS" then return "eyes", 14 end
if title:find("LUNETTES", 1, true) then return "eyes", -28 end
if title == "TOUR DE COU" then return "collar", -16 end
if title == "SAC À DOS" then return "bust", 160 end
return cat.frame, cat.angle
end

local function queueThumbs()
local list = {}

for slot, id in ipairs(visibleEquipment) do
local cat = cats[catIndex[id]]
local frame, angle = thumbView(cat, true)
local context = cat.title == "CAMOUFLAGE" or cat.title == "VISAGE" or cat.title == "APPARENCE"
or cat.title == "TÊTE" or cat.id == "galon"
list[#list + 1] = {
slot = slot, frame = frame, angle = angle, state = table.Copy(live),
equipment = not context and cat or nil,
}
end

if selected and selected.options then
local frame, angle = thumbView(selected)
for i, opt in ipairs(selected.options) do
local slot = THUMB_FRAMES + i

if slot > THUMB_POOL then break end
thumbReady[slot] = false

list[#list + 1] = {
slot = slot, cat = selected, value = opt.value,
frame = selected.title == "CAMOUFLAGE" and (#selected.options ~= 3 or i > 1)
and "portrait" or frame,
angle = angle, state = table.Copy(live),
}
end
end

thumbs.queue(list)
end


local layout = preview.LayoutEntity
local yawOffset, manualYaw = 0, 0
local bodyAngle = Angle()
preview.LayoutEntity = function(self, ent)
layout(self, ent)
bodyAngle.y = ent:GetAngles().y + yawOffset + manualYaw
ent:SetAngles(bodyAngle)
end

local function autoMode()
return CAMERA_FOR[selected and selected.frame or "body"] or "body"
end

local function updateCamera()
local mode = fullBody and "body" or autoMode()
if preview:GetCameraMode() ~= mode then preview:SetCameraMode(mode) end
yawOffset = (selected and selected.angle or -16) + 16
end

local function drawRank(x, y, size)
if ParadoxMRP.Ranks.DrawInsignia(rankGroup, shownRank, regimentID, x, y, size) then return end

local cx = x + size / 2
UI.Icon("rank", cx - u(18), y + u(4), u(36), C.gold)
MRPUI.DrawText(shownRank.short or "—", "action", cx, y + size - u(20), C.text, 1, 1)
end

local optionScroll = vgui.Create("DScrollPanel", root)
UI.Place(optionScroll, rightX, gridY, rightW, u(700))

optionScroll.Paint = function(self, w, h)
local x, y = self:LocalToScreen(0, 0)
render.SetScissorRect(x, y, x + w, y + h, true)
end
optionScroll.PaintOver = function()
render.SetScissorRect(0, 0, 0, 0, false)
end
local bar = optionScroll:GetVBar()
bar:SetWide(math.max(3, u(5)))
bar:SetHideButtons(true)
bar.Paint = function() end
bar.btnGrip.Paint = function(_, w, h) R.Rect(0, 0, w, h, 0, C.line) end

local optionTitle = vgui.Create("DPanel", root)
optionTitle:SetPos(rightX, oy + u(148))
optionTitle:SetSize(rightW, u(36))
optionTitle:SetMouseInputEnabled(false)
optionTitle.Paint = function(self, w, h)
MRPUI.DrawText(self.label, "heading", 0, h * 0.5, C.text, 0, 1)
if selected.id == "presets" then
MRPUI.DrawText(self.count, "data", w, h * 0.5, C.muted, 2, 1)
end
end

local presetsPanel
local rebuildOptions, choose, entryWrap, step
local catPanel = vgui.Create("EditablePanel", root)
UI.Place(catPanel, leftX, gridY, leftW, gridH)
local lastEquipment, page, pages = nil, 1, 1
local renderPage

local function selectCategory(cat)
if not cat or selected == cat then return end
if cat.id ~= "presets" then
lastEquipment = cat.id
local wanted = math.ceil(catIndex[cat.id] / 8)
if page ~= wanted then renderPage(wanted) end
end
selected = cat
fullBody, manualYaw = false, 0
rebuildOptions()
updateCamera()
queueThumbs()
end

local function moveCategory(dir)
selectCategory(cats[((catIndex[selected.id] - 1 + dir) % #cats) + 1])
end

local function cyclePage(dir)
if pages < 2 then return end
selectCategory(cats[((page - 1 + dir) % pages) * 8 + 1])
end
catPanel.OnMouseWheeled = function(_, delta)
cyclePage(delta > 0 and -1 or 1)
return true
end
local pageButton = button(root, ox + u(313), oy + u(148), u(106), u(38), "", "ghost",
function() cyclePage(1) end)
pageButton.DoRightClick = function() cyclePage(-1) end
pageButton.Paint = function(self, w, h)
R.Rect(0, 0, w, h, 0, self:IsHovered() and C.hover or C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)
MRPUI.DrawText(self.count, "data", u(8), h / 2, C.muted, 0, 1)
UI.Icon("chevron_right", w - u(25), (h - u(20)) / 2, u(20), C.text)
end

local function keyButton(x, direction, click)
local b = button(root, ox + u(x), oy + u(152), u(36), u(30), "", "ghost", click)
b.Paint = function(self, w, h)
local hot = self:IsHovered()
if hot then R.Rect(0, 0, w, h, 0, C.hover) end
R.Outline(0, 0, w, h, 0, hot and C.gold or C.muted, 1)
UI.Icon(direction, (w - u(18)) / 2, (h - u(18)) / 2, u(18), C.text)
end
return b
end
keyButton(448, "chevron_up", function() moveCategory(-1) end)
keyButton(492, "chevron_down", function() moveCategory(1) end)
local prev = keyButton(1768, "chevron_left", function() step(-1) end)
local nextOpt = keyButton(1812, "chevron_right", function() step(1) end)

local function tab(x, w, title, presets)
local t = button(root, ox + u(x), oy, u(w), u(110), "", "ghost", function()
selectCategory(presets and cats[#cats] or cats[catIndex[lastEquipment] or 1])
end)
t.Paint = function(self, width, height)
local active = presets == (selected.id == "presets")
local hot = active or self:IsHovered() or self:HasFocus()
if hot then R.Gradient(0, 0, width, height, 0, P.clear, active and P.nav or C.goldLight, true) end
if active then R.Rect(0, height - u(4), width, u(4), 0, C.gold) end
MRPUI.DrawText(title, "action", width / 2, height / 2, hot and C.text or C.muted, 1, 1)
end
end
tab(406, 184, "TENUE", false)
tab(590, 210, "MES TENUES", true)

local catW, catH = u(222), u(150)
local catUV = {squareUV(catW, catH)}

renderPage = function(index)
page = index
pageButton.count = page .. " / " .. pages
pageButton:SetVisible(pages > 1)
catPanel:Clear()
visibleEquipment = {}
for cell = 0, 7 do
local cat = cats[(page - 1) * 8 + cell + 1]
if not cat or cat.id == "presets" then break end

local id = cat.id
local slot = cell + 1
visibleEquipment[slot] = id
thumbReady[slot] = false
local label = MRPUI.FitText(tileLabel(cat.title), MRPUI.Font("action"), catW - u(12))
local tile = button(catPanel, u((cell % 2) * 234), u(math.floor(cell / 2) * 162), catW,
catH, "", "ghost", function() selectCategory(cats[catIndex[id]]) end)
tile:SetTooltip(cat.title)
tile.Paint = function(self, w, h)
local active = selected.id == id
if id == "galon" and shownRank then
R.Gradient(0, 0, w, h, 0, P.tileHover, P.tile, true)
drawRank((w - u(80)) / 2, u(16), u(80))
else
drawThumb(slot, 0, 0, w, h, catUV)
end
shade(w, h)
tilePaint(w, h, active, self:IsHovered())
MRPUI.DrawText(label, "action", w / 2, h - u(25), C.text, 1, 1)
if active then mark(w - u(41), u(10), u(30)) end
end
end
end

local function rebuildCats()
local list = buildCats()
local signature = {}
for i, cat in ipairs(list) do signature[i] = cat.id .. "#" .. (cat.options and #cat.options or 0) end
signature = table.concat(signature, ",")
local previous = selected and selected.id
cats, catIndex = list, {}
for i, cat in ipairs(cats) do catIndex[cat.id] = i end
selected = cats[catIndex[previous] or 1]
if selected.id ~= "presets" then lastEquipment = selected.id end

if root.catSignature == signature then return false end
root.catSignature = signature
pages = math.max(1, math.ceil((#cats - 1) / 8))
renderPage(math.ceil((catIndex[lastEquipment] or 1) / 8))
return true
end

local function confirmDelete(name)
if root.sent or root.presetBusy then return end

MRPUI.Confirm("Supprimer la tenue", "Supprimer « " .. name .. " » de vos tenues ?", function()
if IsValid(root) and root.sendPresetDelete then root.sendPresetDelete(name) end
end)
end

local function presetExists(name)
for _, item in ipairs(book.items or {}) do
if item.name == name then return true end
end

return false
end

local function saveFromEntry()
if root.sent or root.presetBusy then return end

local name = validOutfitName(entryWrap.Entry:GetValue())

if not name or name == "" then
MRPUI.Toast("warning", "Vestiaire", "Saisissez d’abord un nom de tenue (1 à 32 caractères).", 4)

return
end

if presetExists(name) then
MRPUI.Confirm("Remplacer la tenue", "Remplacer « " .. name .. " » par la tenue actuelle ?", function()
if IsValid(root) and root.sendPresetSave then root.sendPresetSave(name) end
end)

return
end

if #(book.items or {}) >= Uniforms.MaxPresets then
MRPUI.Toast("warning", "Vestiaire", "8 tenues enregistrées. Supprimez-en une ou réutilisez un nom.", 4)

return
end

root.sendPresetSave(name)
end

local function buildPresetsPanel(canvas)
local items = book.items or {}
optionTitle.count = #items .. " / " .. Uniforms.MaxPresets
for i = 1, Uniforms.MaxPresets do
local item = items[i]
local row = canvas:Add("EditablePanel")
UI.Place(row, 0, u((i - 1) * 78), rightW, u(70))
local number = string.format("%02d", i)
local compatible = item and item.model == path
local title = item and MRPUI.FitText(item.name, MRPUI.Font("action"), u(193)) or "Emplacement libre"
row.Paint = function(_, w, h)
if item then
R.Gradient(0, 0, w, h, 0, P.raised, P.tile, true)
else
R.Rect(0, 0, w, h, 0, P.empty)
end
R.Outline(0, 0, w, h, 0, C.border, 1)
MRPUI.DrawText(number, "meta", u(16), h / 2, item and C.muted or C.disabled, 0, 1)
MRPUI.DrawText(title, item and "action" or "text18", u(58), h / 2, item and C.text or C.disabled, 0, 1)
if item and not compatible then
MRPUI.DrawText("Autre modèle", "body", u(393), h / 2, C.disabled, 2, 1)
end
end
if item then
row:SetTooltip(item.name)
if compatible then
button(row, u(265), u(11), u(119), u(48), "CHARGER", "ghost", function()
root.applyPreset(item)
end)
end
local del = button(row, u(402), u(11), u(138), u(48), "SUPPRIMER", "ghost",
function() confirmDelete(item.name) end)
del:SetTooltip("Supprimer « " .. item.name .. " »")
end
end
presetsPanel = button(canvas, 0, u(642), rightW, u(48), "ENREGISTRER SANS APPLIQUER", "secondary",
saveFromEntry)
presetsPanel:SetEnabled(not root.presetBusy)
end

local optionTiles = {}
local function revealSelection()
local value = selected.getValue and selected.getValue()
local tile = optionTiles[value]
if not IsValid(tile) then return end
local y = tile:GetY()
local current = bar:GetScroll()
if y < current then
bar:SetScroll(y)
elseif y + tile:GetTall() > current + optionScroll:GetTall() then
bar:SetScroll(y + tile:GetTall() - optionScroll:GetTall())
end
end

local function addVariant(i, x, y, w, h, gallery, label)
local cat = selected
local opt = cat.options[i]
local slot = i + THUMB_FRAMES
if slot > THUMB_POOL then slot = nil end
local value = opt.value
local reason = opt.locked and (opt.reason or "Verrouillé")
local thumbW = gallery and w or u(172)
local uv = {squareUV(thumbW, h)}
local text = MRPUI.FitText(label or opt.label, MRPUI.Font("action"), w - u(gallery and 30 or 254))
local tile = optionScroll:Add("DButton")
UI.Place(tile, x, y, w, h)
tile:SetText("")
tile:SetCursor(opt.locked and "no" or "hand")
tile:SetTooltip(reason and (opt.label .. " · " .. reason) or opt.label)
tile.DoClick = function()
if not opt.locked then choose(cat, value) end
end
optionTiles[value] = tile
tile.Paint = function(self, tw, th)
local active = not opt.locked and cat.getValue() == value
R.Gradient(0, 0, tw, th, 0, P.raised, P.tile, true)
if cat.id == "galon" and shownRank then
R.Gradient(0, 0, thumbW, th, 0, P.tileHover, P.tile, true)
if value then
MRPUI.DrawText("—", "heading", thumbW / 2, th / 2, C.muted, 1, 1)
else
drawRank((thumbW - u(92)) / 2, (th - u(92)) / 2, u(92))
end
else
drawThumb(slot, 0, 0, thumbW, th, uv, opt.locked)
end
if gallery then shade(tw, th) end
tilePaint(tw, th, active, not opt.locked and self:IsHovered(), opt.locked)

local sub = reason or (cat.id == "galon" and shownRank and shownRank.name)
local tx = gallery and u(16) or u(194)
local ty = (gallery and th - u(34) or th / 2) - (sub and u(14) or 0)
MRPUI.DrawText(text, "action", tx, ty, opt.locked and C.muted or C.text, 0, 1)
if sub then MRPUI.DrawText(sub, "body", tx, ty + u(28), C.muted, 0, 1) end
if active then
mark(tw - u(42), gallery and u(12) or (th - u(30)) / 2, u(30))
elseif opt.locked then
UI.Icon("lock", tw - u(38), gallery and u(16) or (th - u(22)) / 2, u(22), C.muted)
end
end
return tile
end


local function buildBags()
local byBase, bases = {}, {}
local current = selected.getValue()
local equipped = G.Items[current]
for i, opt in ipairs(selected.options) do
local item = G.Items[opt.value]
local base = item and item.base or ""
if not byBase[base] then
byBase[base] = {active = i, values = {}, name = opt.label:match("^(.-) · ") or opt.label}
bases[#bases + 1] = byBase[base]
end
local bag = byBase[base]
bag.values[#bag.values + 1] = opt
if opt.value == current then bag.active = i end
end
for i, bag in ipairs(bases) do
addVariant(bag.active, 0, u((i - 1) * 130), rightW, u(118), false, bag.name)
end
if not equipped then return end
local finishes = byBase[equipped.base].values
local y = u(#bases * 130 + 18)
f4.label(optionScroll, "FINITION", "action", 0, y, rightW, u(28))
local stepW = (rightW + u(8)) / #finishes
for i, opt in ipairs(finishes) do
local chosen = opt.value == current
local caption = opt.label:match(" · (.+)$") or opt.label
local b = button(optionScroll, math.floor((i - 1) * stepW), y + u(48),
math.floor(stepW) - u(8), u(50), "", "ghost", function() choose(selected, opt.value) end)
b.Paint = function(self, w, h)
R.Rect(0, 0, w, h, 0, chosen and C.selected or self:IsHovered() and C.hover or C.raised)
R.Outline(0, 0, w, h, 0, chosen and C.gold or C.line, 1)
MRPUI.DrawText(caption, "body", w / 2, h / 2, C.text, 1, 1)
end
end
f4.label(optionScroll, "Auto suit le camouflage de la tenue.", "body", 0, y + u(122), rightW, u(24), C.muted)
end

rebuildOptions = function()
optionScroll:Clear()
bar:SetScroll(0)
presetsPanel, optionTiles = nil, {}
local presets = selected.id == "presets"
optionTitle.label = MRPUI.FitText(selected.title, MRPUI.Font("heading"), rightW - u(100))
prev:SetVisible(not presets)
nextOpt:SetVisible(not presets)
optionScroll:SetTall(presets and u(700) or gridH)
if presets then
buildPresetsPanel(optionScroll)
elseif selected.gear == "bag" then
buildBags()
else
local count = #selected.options
local gallery = selected.title == "CAMOUFLAGE" and count <= 4
local width = count > 4 and rightW - u(12) or rightW
for i = 1, count do
if gallery then
local firstWide = count == 3 and i == 1
local pos = count == 3 and i or i - 1
addVariant(i, firstWide and 0 or u((pos % 2) * 286), u(math.floor(pos / 2) * 326),
firstWide and rightW or u(266), u(306), true)
else
addVariant(i, 0, u((i - 1) * 152), width, u(140), false)
end
end
end
optionScroll:InvalidateLayout(true)
revealSelection()
end

local function afterChange()
if rebuildCats() or selected.gear == "bag" then rebuildOptions() else revealSelection() end

updateCamera()
queueThumbs()
end


local function removalNotice(before, after, cat, hadFace, hadHood)
local lines = {}
local slot, native = cat.accessory, cat.native or ""
local face = A.Items[before.acc.face or ""]
local lostFace = hadFace and (after.acc.face or "") == "" and slot ~= "face"
local lostEyes = (before.acc.eyes or "") ~= "" and (after.acc.eyes or "") == "" and slot ~= "eyes"
local lostHat = (before.acc.head or "") ~= "" and (after.acc.head or "") == "" and slot ~= "head"
local gas = face and face.harness

if lostFace then
if hoodWorn(after) and not hadHood then
lines[#lines + 1] = "Masque retiré : il ne se porte pas avec une cagoule."
elseif slot == "eyes" then
lines[#lines + 1] = "Masque à gaz retiré : il ne se porte pas avec des lunettes."
elseif gas and A.HarnessClash(before.acc.face, after.acc.head, hatLabel(after)) then
lines[#lines + 1] = "Masque à gaz retiré : son harnais traverse ce couvre-chef."
elseif native == "head mask" then
lines[#lines + 1] = "Masque retiré : remplacé par le masque de la tenue."
elseif A.IsNativeEyeGroup(native) then
lines[#lines + 1] = "Masque à gaz retiré : il ne se porte pas avec les lunettes de la tenue."
else
lines[#lines + 1] = "Masque retiré : il ne se porte pas avec ce couvre-chef."
end
end

if hadHood and not hoodWorn(after) and (slot == "face" or combined and cat.groupID == combined.gas) then
lines[#lines + 1] = "Cagoule retirée : elle ne se porte pas avec un masque."
end

local function lostPiece(id)
return combined and cat.groupID ~= id and before.groups[id] > 0 and after.groups[id] == 0
end

if combined and lostPiece(combined.gas) then
lines[#lines + 1] = slot == "hood" and "Masque à gaz retiré : il ne se porte pas avec une cagoule."
or "Masque à gaz retiré : il ne se porte pas avec le tour de cou."
end

if combined and lostPiece(combined.scarf) then
lines[#lines + 1] = "Tour de cou retiré : il ne se porte pas avec le masque à gaz."
end

if lostEyes then
if slot == "face" then
lines[#lines + 1] = "Lunettes retirées : le masque à gaz les remplace."
elseif A.IsNativeEyeGroup(native) then
lines[#lines + 1] = "Lunettes retirées : remplacées par celles de la tenue."
else
lines[#lines + 1] = "Lunettes retirées : elles ne se portent pas avec ce couvre-chef."
end
end

local lostNative = slot == "face" and hatLabel(before) ~= "" and hatLabel(after) == ""

if lostHat and lostNative then
lines[#lines + 1] = "Chapeau et couvre-chef retirés : le harnais du masque à gaz les traverse."
elseif lostHat then
lines[#lines + 1] = slot == "face" and "Chapeau retiré : le harnais du masque à gaz le traverse."
or "Chapeau retiré : remplacé par le couvre-chef de la tenue."
elseif lostNative then
lines[#lines + 1] = "Couvre-chef retiré : le harnais du masque à gaz le traverse."
end

if #lines > 0 then return table.concat(lines, " ") end
end

choose = function(cat, value)
if root.sent or cat.getValue() == value then return end

local hadFace = (live.acc.face or "") ~= ""
local hadHood = hoodWorn(live)
local backup = table.Copy(live)
local refused = stage(model, live, cat, value)

if refused then
live = backup
stage(model, live)
MRPUI.Toast("warning", "Vestiaire", refused, 4)

return
end

local notice = removalNotice(backup, live, cat, hadFace, hadHood)

if notice then MRPUI.Toast("info", "Vestiaire", notice, 4) end

afterChange()
end

root.applyPreset = function(item)
if root.sent or root.presetBusy or item.model ~= path then return end

live.beret = cap and item.beret == true or false
live.skin = item.skin
live.camo = separateCamo and (item.camouflage or 0) or nil
live.equip = G.Effective(path, item.equipment)
live.hidden = item.hidden == true
live.acc = table.Copy(item.accessories or {})

for _, id in ipairs(editable) do
live.groups[id] = item.groups[id] or item.groups[tostring(id)] or 0
end

stage(model, live)

if IsValid(entryWrap) then
entryWrap.Entry:SetValue(item.name)
entryWrap.Entry:OnValueChange(item.name)
end

afterChange()


local notes = {"Tenue « " .. item.name .. " » chargée en aperçu."}

for _, slot in ipairs(A.Slots) do
local id = item.accessories and item.accessories[slot]
local entry = isstring(id) and A.Items[id]

if entry and live.acc[slot] ~= id then
if not A.Enabled or A.IsDisabled(id) then
notes[#notes + 1] = entry.name .. " : retiré du vestiaire pour le moment."
elseif entry.harness and A.HarnessClash(id, live.acc.head, hatLabel(live)) then
notes[#notes + 1] = entry.name .. " : retiré, son harnais traverse le couvre-chef de cette tenue."
else
notes[#notes + 1] = entry.name .. " : retiré, il ne va pas avec cette tenue."
end
end
end

MRPUI.Toast("info", "Vestiaire", table.concat(notes, " "), #notes > 1 and 5 or 3)
end

local function validateOutfitForNetwork()
if separateCamo and live.camo == nil then
MRPUI.Toast("warning", "Vestiaire", "Choisissez un camouflage disponible.", 4)

return
end

local choice, reason = A.Clean(path, job.faction, live.acc, live.groups, job.regiment,
hasGear and live.equip or nil)

if not choice then
MRPUI.Toast("warning", "Accessoires", reason, 4)

return
end

return choice
end

local function writeSelection()
if dual then
net.WriteBool(infantry)
net.WriteBool(live.beret == true)
end
end

local function writeOutfit()
net.WriteBool(live.hidden)
net.WriteUInt(model:GetSkin(), 16)
net.WriteUInt(#editable, 8)

for _, id in ipairs(editable) do
net.WriteUInt(id, 8)
net.WriteUInt(model:GetBodygroup(id), 16)
end
end

local function setPresetBusy(busy)
root.presetBusy = busy
root.presetBusyUntil = busy and CurTime() + NET_TIMEOUT or nil

if IsValid(presetsPanel) then presetsPanel:SetEnabled(not busy) end
end

root.sendPresetDelete = function(presetName)
local now = CurTime()

if root.sent or root.presetBusy or now < nextPresetNetAt then return end

nextPresetNetAt = now + NET_DEBOUNCE
setPresetBusy(true)
net.Start("ParadoxMRP:UniformPresetAction")
net.WriteUInt(token, 32)
net.WriteUInt(Uniforms.PresetAction.DELETE, Uniforms.PresetActionBits)
net.WriteString(presetName)
net.SendToServer()
end

root.sendPresetSave = function(presetName)
local now = CurTime()

if root.sent or root.presetBusy or now < nextPresetNetAt then return end

local choice = validateOutfitForNetwork()

if not choice then return end

nextPresetNetAt = now + NET_DEBOUNCE
setPresetBusy(true)
net.Start("ParadoxMRP:UniformPresetAction")
net.WriteUInt(token, 32)
net.WriteUInt(Uniforms.PresetAction.SAVE, Uniforms.PresetActionBits)
writeSelection()
net.WriteString(presetName)
writeOutfit()
net.WriteUInt(A.Encode(choice), A.Bits)
net.WriteBool(separateCamo)

if separateCamo then net.WriteUInt(live.camo, 2) end

net.WriteBool(hasGear)

if hasGear then net.WriteUInt(G.Encode(live.equip), G.Bits) end

net.SendToServer()
end

root.onPresetResult = function(_, ok, message)
setPresetBusy(false)

if ok then
local updated = Uniforms.ReadLibrary(char:GetUniformPresets())

if updated then book = updated end
end

if selected and selected.id == "presets" then rebuildOptions() end

MRPUI.Toast(ok and "success" or "warning", "Vestiaire", message, 4)
end

local viewBtn = button(root, ox + u(1042), oy + u(143), u(222), u(48), "", "ghost", function()
if autoMode() == "body" then
fullBody = false
preview:SetCameraMode(preview:GetCameraMode() == "body" and "bust" or "body")
else
fullBody = not fullBody
updateCamera()
end
end)
viewBtn.Paint = function(self, _, h)
local wide = preview:GetCameraMode() == "body"
local text = wide and "Vue rapprochée" or "Vue entière"
local ink = self:IsHovered() and C.goldHover or C.text
UI.Icon(wide and "zoom" or "crosshair", 0, (h - u(24)) / 2, u(24), ink)
MRPUI.DrawText(text, "text18", u(38), h / 2, ink, 0, 1)
end
local hint = vgui.Create("DPanel", root)
UI.Place(hint, ox + u(786), oy + u(864), u(242), u(52))
hint:SetMouseInputEnabled(false)
hint.Paint = function(_, _, h)
UI.Icon("rotate", u(6), (h - u(24)) / 2, u(24), C.text)
MRPUI.DrawText("Glisser pour pivoter", "text18", u(44), h / 2, C.text, 0, 1)
end
for _, dir in ipairs({-1, 1}) do
local x = dir < 0 and 728 or 1029
local spin = button(root, ox + u(x), oy + u(866), u(48), u(48), "", "icon", function()
manualYaw = (manualYaw + dir * 45) % 360
end)
spin.paradoxIcon = dir < 0 and "chevron_left" or "chevron_right"
end

local footY = oy + u(992)
local nameLabel = vgui.Create("DPanel", root)
UI.Place(nameLabel, leftX, oy + u(964), leftW, u(22))
nameLabel:SetMouseInputEnabled(false)
nameLabel.Paint = function(self, w, h)
MRPUI.DrawText("Nom de tenue", "body", 0, h / 2, C.text, 0, 1)
MRPUI.DrawText("(facultatif)", "body", u(120), h / 2, C.muted, 0, 1)
MRPUI.DrawText(self.count, "meta", w, h / 2, self.invalid and C.danger or C.muted, 2, 1)
end

entryWrap = UI.TextEntry(root)
UI.Place(entryWrap, leftX, oy + u(996), leftW, u(54))
entryWrap.Entry:SetUpdateOnType(true)
entryWrap.Entry:SetPlaceholderText("Nom de la tenue")
entryWrap.Entry:SetFont(MRPUI.Font("text18"))

if dual then
if drafts[path] then entryWrap.Entry:SetValue(drafts[path].name) end
button(root, leftX, oy + u(871), u(440), u(48),
infantry and "PASSER EN TENUE DE SPÉCIALITÉ" or "PASSER EN TENUE D’INFANTERIE", "secondary", function()
if root.sent or root.presetBusy or root.mrpClosing then return end
local other = ParadoxMRP.ModelForJob(job, char:GetModel(), not infantry)
drafts[path] = {state = table.Copy(live), name = entryWrap.Entry:GetValue()}
open(token, characterID, worn, other, drafts, expires)
end)
end

local applyBtn
local function refreshName()
local value = entryWrap.Entry:GetValue()
local len = utf8.len(value) or 0
local named = string.Trim(value) ~= ""
nameLabel.invalid = not validOutfitName(value)
nameLabel.count = len .. " / 32"
if root.sent then return end
local width = u(named and 336 or 272)
applyBtn:SetText(named and "VALIDER ET ENREGISTRER" or "VALIDER LA TENUE")
applyBtn:SetWide(width)
applyBtn:SetX(rightX + rightW - width)
applyBtn:SetTooltip(named and presetExists(string.Trim(value)) and "Remplacera la tenue du même nom." or nil)
end

local function resetApplyState()
root.sent = false
root.sentUntil = nil
if IsValid(applyBtn) then
applyBtn:SetEnabled(true)
refreshName()
end
end

root.resetApplyState = resetApplyState

local function requestClose()
if root.mrpClosing then return end

if root.sent then
if not root.sentUntil or CurTime() < root.sentUntil then return end

resetApplyState()
end

if isDirty() then
MRPUI.Confirm(
"Modifications non validées",
"Des changements de tenue sont en attente. Quitter le vestiaire sans valider ?",
function()
if IsValid(root) then MRPUI.CloseOverlay(root) end
end
)

return
end

MRPUI.CloseOverlay(root)
end

button(root, ox + u(1800), oy + u(31), u(48), u(48), "", "icon", requestClose).paradoxIcon = "close"
local cancel = button(root, ox + u(789), footY, u(184), u(48), "", "ghost", requestClose)
cancel.Paint = function(self, w, h)
if self:IsHovered() then R.Rect(0, 0, w, h, 0, C.goldLight) end
f4.drawKey(u(12), h / 2, "ÉCHAP", "Annuler", u(68), u)
end
button(root, ox + u(1024), footY, u(208), u(48), "RÉINITIALISER", "ghost", function()
if root.sent then return end
live = table.Copy(initial)
stage(model, live)
afterChange()
end)
applyBtn = button(root, ox + u(1576), footY, u(272), u(48), "VALIDER LA TENUE", "primary",
function(self)
local now = CurTime()

if root.sent or root.presetBusy or now < nextApplyNetAt then return end

local name = validOutfitName(entryWrap.Entry:GetValue())

if not name then
MRPUI.Toast("warning", "Vestiaire", "Le nom de tenue doit faire 32 caractères au plus.", 4)

return
end

local choice = validateOutfitForNetwork()

if not choice then return end

nextApplyNetAt = now + NET_DEBOUNCE
root.sent = true
root.sentUntil = now + NET_TIMEOUT
self:SetEnabled(false)
self:SetText("VALIDATION…")
net.Start("ParadoxMRP:UniformSet")
net.WriteUInt(token, 32)
net.WriteBool(true)
writeSelection()
writeOutfit()
net.WriteString(name)
net.WriteUInt(A.Encode(choice), A.Bits)

if separateCamo then net.WriteUInt(live.camo, 2) end

if hasGear then net.WriteUInt(G.Encode(live.equip), G.Bits) end

net.SendToServer()
end)
root.applyBtn = applyBtn
entryWrap.Entry.OnValueChange = refreshName
refreshName()

root.Think = function(self)
local now = CurTime()

if not IsValid(ply) or not ply:Alive() or ply:GetChar() ~= char or ply:GetModel() ~= worn
or not IsValid(model) or Paradox.JobsByTeam[ply:Team()] ~= job or now > expires then
return self:Remove()
end

if self.sent and self.sentUntil and now >= self.sentUntil then
resetApplyState()
MRPUI.Toast("warning", "Vestiaire", "Aucune réponse du serveur. Vous pouvez réessayer.", 4)
end

if self.presetBusy and self.presetBusyUntil and now >= self.presetBusyUntil then
setPresetBusy(false)
MRPUI.Toast("warning", "Vestiaire", "Aucune réponse du serveur. Vous pouvez réessayer.", 4)
end


local rank, group = ParadoxMRP.Ranks.GetPlayerRank(ply)
if rank ~= shownRank or group ~= rankGroup or rankCaption == nil then
shownRank, rankGroup = rank, group
local grade = rank and (rank.short or rank.name) or ""
local unit = regiment and regiment.short or ""
local separator = grade ~= "" and unit ~= "" and "   /   " or ""
rankCaption = MRPUI.FitText(grade .. separator .. unit, MRPUI.Font("meta"), u(256))
if not live.hidden and #ids > 0 then Uniforms.WardrobeInsignia(model, ply, false) end
end
if not live.hidden and #ids > 0 then
for _, id in ipairs(ids) do
local v = previewGrade(id)

if model:GetBodygroup(id) ~= v then model:SetBodygroup(id, v) end
end
end
end

step = function(dir)
if not selected or not selected.options then return end

local options, total = selected.options, #selected.options
local index = 0

for i, opt in ipairs(options) do
if opt.value == selected.getValue() then index = i break end
end

for offset = 1, total do
local opt = options[((index - 1 + dir * offset) % total) + 1]

if opt and not opt.locked then
choose(selected, opt.value)

return
end
end
end

root.OnKeyCodePressed = function(_, key)
if key == KEY_ESCAPE then
gui.HideGameUI()
requestClose()

return
end

if entryWrap.Entry:HasFocus() then return end

if key == KEY_LEFT then
step(-1)
elseif key == KEY_RIGHT then
step(1)
elseif (key == KEY_UP or key == KEY_DOWN) and selected then
moveCategory(key == KEY_UP and -1 or 1)
end
end

rebuildCats()
rebuildOptions()
updateCamera()
queueThumbs()
end


hook.Add("PostRender", "ParadoxMRP:WardrobeThumbs", function()
if IsValid(window) and window.thumbStep then window.thumbStep() end
end)

net.Receive("ParadoxMRP:UniformOpen", function()
open(net.ReadUInt(32), net.ReadUInt(32), net.ReadString())
end)

net.Receive("ParadoxMRP:UniformSet", function()
local token, ok, reason = net.ReadUInt(32), net.ReadBool(), net.ReadString()

if not IsValid(window) or token ~= window.token then return end

if ok then
window.sent = true
window.sentUntil = nil
MRPUI.CloseOverlay(window)
MRPUI.Toast("success", "Vestiaire", reason, 4)

return
end

if window.resetApplyState then
window.resetApplyState()
else
window.sent = false
window.sentUntil = nil
end

MRPUI.Toast("warning", "Vestiaire", reason, 4)
end)

net.Receive("ParadoxMRP:UniformPresetResult", function()
local token = net.ReadUInt(32)
local action = net.ReadUInt(Uniforms.PresetActionBits)
local ok = net.ReadBool()
local message = net.ReadString()

if not IsValid(window) or token ~= window.token or not window.onPresetResult then return end

window.onPresetResult(action, ok, message)
end)

