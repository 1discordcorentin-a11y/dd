-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/sh_skins.lua


local P = ParadoxMRP.Parachute

local FRANCE, RUSSIA = "france", "russie"
local REP = {parachutiste2rep = true, tireurprecision2rep = true, mitrailleur2rep = true, specialiste2rep = true}
local VDV = {
parachutiste137aero = true, tireurprecision137aero = true, mitrailleur137aero = true, specialiste137aero = true,
}


P.Skins = {
{id = "chute_vert", index = 0, name = "Voile verte", price = 0},
{id = "chute_noir", index = 1, name = "Voile noire", price = 1500},
{id = "chute_blanc", index = 2, name = "Voile blanche", price = 1500},
{id = "chute_fr_bme", index = 3, name = "BME", price = 2500, faction = FRANCE},
{id = "chute_fr_foret", index = 4, name = "Centre-Europe forêt", price = 2500, faction = FRANCE},
{id = "chute_fr_desert", index = 5, name = "Désert français", price = 2500, faction = FRANCE},
{id = "chute_fr_neige", index = 6, name = "Neige français", price = 2500, faction = FRANCE},
{id = "chute_ru_emr", index = 7, name = "EMR forêt", price = 2500, faction = RUSSIA},
{id = "chute_ru_flora", index = 8, name = "Flora", price = 2500, faction = RUSSIA},
{id = "chute_ru_desert", index = 9, name = "EMR désert", price = 2500, faction = RUSSIA},
{id = "chute_ru_neige", index = 10, name = "Neige russe", price = 2500, faction = RUSSIA},
{id = "chute_fr_drapeau", index = 11, name = "Drapeau français", price = 4000, faction = FRANCE},
{id = "chute_ru_drapeau", index = 12, name = "Drapeau russe", price = 4000, faction = RUSSIA},
{id = "chute_gign", index = 13, name = "GIGN", price = 4000, faction = FRANCE, jobs = {marnalgign = true}},
{id = "chute_1rpima", index = 14, name = "1er RPIMa", price = 4000, faction = FRANCE,
jobs = {operateur1rpima = true}},
{id = "chute_2rep", index = 15, name = "2e REP", price = 4000, faction = FRANCE, jobs = REP},
{id = "chute_vdv", index = 16, name = "137e aéroporté", price = 4000, faction = RUSSIA, jobs = VDV},
{id = "chute_spetsnaz", index = 17, name = "Spetsnaz", price = 4000, faction = RUSSIA,
jobs = {operateurspetnaz = true}},
{id = "chute_anomalie", index = 18, name = "L'Anomalie", price = 4000},
{id = "chute_nuit", index = 19, name = "Nuit, basse visibilité", price = 2500},
{id = "chute_chevrons", index = 20, name = "Chevrons tricolores", price = 4000, faction = FRANCE},
}

P.SkinGroup = 1
P.SkinByID = {}

for _, skin in ipairs(P.Skins) do
P.SkinByID[skin.id] = skin
skin.icon = string.format("paradox_mrp/parachute/%02d.png", skin.index)

if P.Config.freeSkins then skin.price = 0 end
end


function P.SkinIndex(selected)
local skin = istable(selected) and P.SkinByID[selected[tostring(P.SkinGroup)]]

return skin and skin.index or 0
end


function P.EvaluateSkin(id, job, faction)
local skin = P.SkinByID[id]

if not skin then return end
if P.Config.testMode then return "owned", "Gratuit pendant le test." end
if skin.faction and skin.faction ~= faction then return "faction_locked", "Réservé à une autre faction." end
if skin.jobs and not skin.jobs[job] then return "job_locked", "Réservé à l'unité." end
if skin.price == 0 then return "owned", "Gratuit." end
end

