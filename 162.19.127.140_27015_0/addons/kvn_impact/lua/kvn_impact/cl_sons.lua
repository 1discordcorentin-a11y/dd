-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/cl_sons.lua







local I = KvnImpact
local C = I.Config
local R = I.R

local choix = {}
local dernier = {}

local function resoudre(cle)
	local def = C.Sons[cle]
	if not def then return nil end
	local liste = {}
	for _, f in ipairs(def.fichiers or {}) do
		if file.Exists("sound/" .. f, "GAME") then liste[#liste + 1] = f end
	end
	local r
	if #liste > 0 then
		r = { liste = liste, ton = 100, kaven = true }
	elseif def.repli and file.Exists("sound/" .. def.repli, "GAME") then
		r = { liste = { def.repli }, ton = def.tonRepli or 100, kaven = false }
	else
		r = { liste = {}, ton = 100, kaven = false }
	end
	for _, f in ipairs(r.liste) do util.PrecacheSound(f) end
	choix[cle] = r
	return r
end


local AUTRE_TETE = { tete = "teteB" }


function I.Son(cle, gain, ton)
	if not (R.actif and (R.sons or cle == "menu")) then return end
	if R.son_tete == 2 and AUTRE_TETE[cle] then cle = AUTRE_TETE[cle] end
	local def = C.Sons[cle]
	if not def then return end
	local maintenant = RealTime()
	if def.ecart and maintenant - (dernier[cle] or -1) < def.ecart then return end
	dernier[cle] = maintenant
	local r = choix[cle] or resoudre(cle)
	if not r or #r.liste == 0 then return end
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local f = r.liste[#r.liste == 1 and 1 or math.random(#r.liste)]
	local volume = math.Clamp((def.volume or 0.6) * (C.VolumeTotal or 1) * (R.volume or 1) * (gain or 1), 0, 1)
	if volume <= 0.01 then return end


	local hauteur = math.Clamp(r.ton * (ton or 100) / 100, 30, 250)
	for _ = 1, def.couches or 1 do moi:EmitSound(f, 0, hauteur, volume, CHAN_STATIC) end
end


function I.SonsKaven()
	local r = choix.corps or resoudre("corps")
	return r and r.kaven or false
end


hook.Add("InitPostEntity", "kvn_impact_sons", function()
	timer.Simple(5, function() choix = {} end)
end)

