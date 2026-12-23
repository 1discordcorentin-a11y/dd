-- oink.industries
-- lua source: addons/kvn_grappin/lua/autorun/kvn_grappin.lua




















KvnGrappin = KvnGrappin or {}
local G = KvnGrappin

G.PorteeMax = 2500
G.VitesseTreuil = 4
G.Force = 150000
G.Traction = 0.12
G.Amorti = 1000
G.VolMax = 3

sound.Add({ name = "kvn_grappin.tir", channel = CHAN_WEAPON, volume = 1.0, level = 70, pitch = { 90, 105 },
	sound = "ambient/materials/clang1.wav" })
sound.Add({ name = "kvn_grappin.plante", channel = CHAN_STATIC, volume = 1.0, level = 70, pitch = { 95, 105 },
	sound = "physics/metal/metal_solid_impact_hard1.wav" })
sound.Add({ name = "kvn_grappin.lache", channel = CHAN_ITEM, volume = 0.8, level = 60, pitch = { 90, 100 },
	sound = "ambient/tones/elev2.wav" })


if SERVER then
	hook.Add("EntityTakeDamage", "kvn_grappin", function(cible, dmg)
		local i = dmg:GetInflictor()
		if IsValid(i) and i:GetClass() == "kvn_grappin_crochet" then return true end
	end)
end

