-- oink.industries
-- lua source: addons/kvn_noel/lua/effects/kvn_noel_cadeau_eclat.lua




function EFFECT:Init(data)
	local N = KVN_NOEL
	if N and N.OuvertureServeur then
		N.OuvertureServeur(data:GetOrigin(), data:GetAngles(), data:GetFlags(), data:GetEntity())
	end
end

function EFFECT:Think() return false end
function EFFECT:Render() end

