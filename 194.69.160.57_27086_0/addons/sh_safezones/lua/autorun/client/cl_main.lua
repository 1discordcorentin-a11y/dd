-- oink.industries
-- lua source: addons/sh_safezones/lua/autorun/client/cl_main.lua
local SafeZoneMaps = {
	["awm_bigcity"] = true,
	["gm_abstraction_ex-sunset"] = true,
	["gm_aknevo"] = true,
	["gm_atomic"] = true,
	["gm_bigcity_gd"] = true,
	["gm_bliss"] = true,
	["gm_bluehills_test3"] = true,
	["gm_bunker_construct_day"] = true,
	["gm_c17map"] = true,
	["gm_castaway"] = true,
	["gm_chonstruct"] = true,
	["gm_cloudbuild"] = true, 
	["gm_cluster_01"] = true, 
	["gm_construct"] = true, 
	["gm_construct_extended"] = true,
	["gm_construct_halloween"] = true,
	["gm_construct_in_flatgrass"] = true,
	["gm_cyanisland"] = true,
	["gm_dddustbowl2"] = true,
	["gm_echocity_circuit_v1"] = true,
	["gm_excess_construct_13"] = true,
	["gm_excess_island"] = true,
	["gm_excess_island_night"] = true, 
	["gm_flatgrass"] = true,
	["gm_flatgrass_abs_v3c"] = true,
	["gm_flatgrass_halloween"] = true,
	["gm_flatgrass_tall"] = true,
	["gm_flattywood"] = true,
	["gm_freespace_13"] = true,
	["gm_freespace_islands"] = true,
	["gm_functional_flatgrass"] = true,
	["gm_genesis"] = true,
	["gm_halloween"] = true,
	["gm_heyday_r"] = true,
	["gm_highway14800"] = true,
	["gm_hillscape_d"] = true,
	["gm_infinity_pools"] = true,
	["gm_iterator"] = true,
	["gm_lily_cityblock_spooky"] = true,
	["gm_mobenix_summer"] = true,
	["gm_mobenix_winter"] = true,
	["gm_mobenix_winter_night"] = true,
	["gm_novenka"] = true,
	["gm_novenka_night"] = true,
	["gm_novenka_winter"] = true,
	["gm_redrock"] = true,
	["gm_shambles"] = true,
	["gm_shambles_day"] = true,
	["gm_thebox_17"] = true,
	["gm_ultrabox"] = true,
	["gm_ultrabox_optimized"] = true,
	["gm_underground_iv"] = true,
	["gm_vyten"] = true,
	["gm_warmap_v5"] = true,
	["gm_windswept"] = true,
	["gm_7eleven_night"] = true,
	["gm_7eleven_v5"] = true,
	["gm_7eleven_v6"] = true,
	["rp_jurassicpark_v3_d_f"] = true,
	["rp_downtown_tits_v2"] = true,
	["rp_downtown_tits_v2_halloween"] = true,
	["rp_florida_v2"] = true,
    ["zbox_multibuild_07"] = true,
	["gm_christmas_construct"] = true
}

if not SafeZoneMaps[game.GetMap()] then return end

surface.CreateFont("SH_SZ.Largest", {
	font = "Roboto",
	size = 32,
	weight = 700,
	antialias = true,
	extended = true,
})

surface.CreateFont("SH_SZ.Larger", {
	font = "Roboto",
	size = 24,
	weight = 700,
	antialias = true,
	extended = true,
})

local header = Color(52, 152, 219, 255)
local background = Color(44, 62, 80, 255)
local color = Color(255, 255, 255, 255)

hook.Add("HUDPaint", "SH_SZ.HUDPaint", function()
	local sz = LocalPlayer():GetNW2Float("safezone_time", false)
	if not sz then return end

	local _w, _h = draw.SimpleTextOutlined("Safe Zone", "SH_SZ.Largest", ScrW() * 0.5, ScrH() * 0.05, header, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, background)
	local text = sz <= CurTime() and "You are protected from any damage." or "You will be protected in " .. math.ceil(sz - CurTime()) .. " seconds."
	draw.SimpleTextOutlined(text, "SH_SZ.Larger", ScrW() * 0.5, ScrH() * 0.05 + _h, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, background)
end)
