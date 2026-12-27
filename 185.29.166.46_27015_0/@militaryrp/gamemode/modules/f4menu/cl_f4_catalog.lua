-- oink.industries
-- lua source: @militaryrp/gamemode/modules/f4menu/cl_f4_catalog.lua

local units, posts = {}, {}
local function unit(id, order, fileName, x, y, width, height)
units[id] = {
order = order, material = Material("paradox_mrp/f4/units_v1/" .. fileName, "smooth mips"),
x = x, y = y, width = width, height = height,
}
end


unit("fr_24ri", 1, "24-ri.png", -33.625, -20.766, 243.702, 243.702)
unit("fr_501rcc", 2, "501-rcc.png", -23.879, -15.879, 240.525, 240.525)
unit("fr_4rhfs", 3, "4-rhfs.png", -32.798, -16.846, 243.243, 243.243)
unit("fr_2rep", 4, "2-rep.png", -6.392, 9.393, 204.942, 189.843)
unit("fr_7bca", 5, "7-bca.png", -14.734, -12.582, 236.56, 236.56)
unit("fr_gcm", 6, "gcm.png", -36.764, -12.439, 246.646, 246.646)
unit("fr_1rpima", 7, "1-rpima.png", -9.678, -4.712, 223.851, 223.851)
unit("fr_rcm", 8, "rcm.png", 0, 0, 192, 208)
unit("fr_gendarmerie", 9, "gendarmerie.png", -35.233, -19.25, 244.163, 244.163)
unit("fr_gign", 10, "gign.png", -7.525, -0.399, 219.29, 219.29)
unit("fr_prevotale", 11, "prevotale.png", -13.954, -16.292, 235.697, 235.697)
unit("ru_348rfm", 12, "348-rfm.png", -24.308, -11.586, 236.839, 236.839)
unit("ru_12rch", 13, "12-rch.png", -19.323, -11.139, 230.646, 230.646)
unit("ru_137aero", 14, "137-aeroporte.png", -16.887, -9.426, 225.414, 225.414)
unit("ru_34montagne", 15, "34-montagne.png", -16.527, -9.426, 225.414, 225.414)
unit("ru_55rhel", 16, "55-rhel.png", -31.569, -13.363, 236.994, 236.994)
unit("ru_spetnaz", 17, "spetnaz.png", -10.594, -6.709, 234.508, 234.508)
unit("ru_pm", 18, "police-militaire.png", -20.872, 0.306, 217.444, 217.444)

local function post(name, icon, title, description)
return {
name = name, icon = Material("paradox_mrp/f4/posts_v1/" .. icon .. ".png", "smooth mips"),
title = title, description = description,
}
end

local reserve = post("Réserviste", "reserve", "f4Title60", "Renforcez les rangs de l’infanterie en\ntant que réserviste.")
local infantry = post("Fantassin", "infantry", "f4Title60", "Assurez la protection du régiment au\nsein de l’infanterie.")
local support = post("Mitrailleur", "support", "f4Title60", "Assurez l’appui et la couverture de\nvotre unité à la mitrailleuse.")
local marksman = post("Tireur de précision", "marksman", "f4Title46", "Assurez l’observation et l’appui de\nprécision pour votre unité.")
local artillery = post("Artilleur", "artillery", "f4Title60", "Apportez le soutien de l’artillerie à\nvotre régiment.")
local medic = post("Médecin", "medic", "f4Title60", "Prenez en charge les blessés de votre\nunité.")
local medicalStaff = post(
"Personnel Médical",
"medic",
"f4Title46",
"Service de santé des armées\nStabilisez et réanimez les blessés du front."
)
local logistics = post("Logisticien", "logistics", "f4Title60", "Assurez le ravitaillement de votre\nunité.")
local staff = post("État-major", "staff", "f4Title60", "Coordonnez les opérations au sein de\nl’état-major.")
local tank = post("Tankiste", "tank", "f4Title60", "Rejoignez l’équipage d’un char de\ncombat.")
local pilot = post("Pilote", "pilot", "f4Title60", "Pilotez les hélicoptères de votre\nunité.")
local crew = post("Équipier", "pilot", "f4Title60", "Appuyez les opérations héliportées\nau sein du 4e RHFS.")
local airborne = post("Parachutiste", "airborne", "f4Title60", "Rejoignez l’infanterie parachutiste de\nla Légion étrangère.")
local specialist = post("Spécialiste", "specialist", "f4Title60", "Apportez un appui spécialisé aux\nopérations de votre unité.")
local alpine = post("Chasseur", "alpine", "f4Title60", "Rejoignez l’infanterie de montagne.")
local operator = post("Opérateur", "operator", "f4Title60", "Participez aux opérations des commandos\nde montagne.")
local gign = post("GIGN", "gign", "f4Title60", "Participez aux missions d’intervention\net de protection du GIGN.")
local provost = post("Gendarme prévôtal", "provost", "f4Title46", "Assurez les missions de police de la\ngendarmerie prévôtale.")
local volunteer = post("Volontaire", "volunteer", "f4Title60", "Rejoignez les rangs des fusiliers\nmotorisés.")
local mountain = post("Chasseur de montagne", "mountain", "f4Title40", "Rejoignez l’infanterie de montagne.")
local intervention = post("Opérateur d’intervention", "intervention", "f4Title40", "Assurez les missions d’intervention et\nde protection de la Police militaire.")
local police = post("Policier militaire", "police", "f4Title46", "Patrouillez au sein des forces armées\net assurez les missions de police.")

local function bind(command, order, role, description)
posts[command] = {order = order, role = role, description = description or role.description}
end

bind("fantassin24ri", 1, reserve)
bind("infanterie24ri", 2, infantry)
bind("mitrailleur24ri", 3, support)
bind("tireurprecision24ri", 4, marksman)
bind("artilleur24ri", 5, artillery)
bind("logisticien24ri", 6, logistics)
bind("etatmajorfr", 7, staff)

bind("tankiste501rcc", 1, tank)

bind("pilote4rhfs", 1, pilot)
bind("equipier4rhfs", 2, crew)

bind("parachutiste2rep", 1, airborne)
bind("tireurprecision2rep", 2, marksman)
bind("mitrailleur2rep", 3, support)
bind("specialiste2rep", 4, specialist)

bind("chasseur7bca", 1, alpine)
bind("tireurprecision7bca", 2, marksman)
bind("mitrailleur7bca", 3, support)
bind("specialiste7bca", 4, specialist)

bind("operateurgcm", 1, operator)

bind("operateur1rpima", 1, operator, "Participez aux opérations spéciales du\n1er RPIMa.")

bind("medecinrcm", 1, medicalStaff)

bind("marnaletatmajorgd", 1, staff)

bind("marnalgign", 1, gign)

bind("gendarmeprevotal", 1, provost)

bind("fantassin348rfm", 1, volunteer)
bind("infanterie348rfm", 2, infantry)
bind("mitrailleur348rfm", 3, support)
bind("tireurprecision348rfm", 4, marksman)
bind("artilleur348rfm", 5, artillery)
bind("medecin348rfm", 6, medic)
bind("logisticien348rfm", 7, logistics)
bind("etatmajorru", 8, staff)

bind("tankiste12rch", 1, tank)

bind("parachutiste137aero", 1, airborne, "Rejoignez l’infanterie aéroportée.")
bind("tireurprecision137aero", 2, marksman)
bind("mitrailleur137aero", 3, support)
bind("specialiste137aero", 4, specialist)

bind("chasseur34montagne", 1, mountain)
bind("tireurprecision34montagne", 2, marksman)
bind("mitrailleur34montagne", 3, support)
bind("specialiste34montagne", 4, specialist)

bind("pilote55rhel", 1, pilot)

bind("operateurspetnaz", 1, operator, "Participez aux opérations spéciales de\nvotre unité.")

bind("policierpmru", 2, police)


local catalog = {units = units, posts = posts}

function catalog.UnitKey(job)
return job.regiment or job.corps or job:GetCategory()
end

function catalog.DrawCrest(crest, x, y, scale)
if not crest or crest.material:IsError() then
Paradox.UI.Icon("regiment", x, y, 192 * scale, Paradox.UI.Theme.colors.text)
return
end
surface.SetDrawColor(255, 255, 255)
surface.SetMaterial(crest.material)
surface.DrawTexturedRect(x + crest.x * scale, y + crest.y * scale, crest.width * scale, crest.height * scale)
end

return catalog

