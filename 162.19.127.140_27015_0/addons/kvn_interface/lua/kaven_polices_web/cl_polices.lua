-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_polices_web/cl_polices.lua







KAVEN = KAVEN or {}
KAVEN.PolicesWeb = KAVEN.PolicesWeb or {}
local P = KAVEN.PolicesWeb
P.Donnees = P.Donnees or {}

P.Images = P.Images or {}

local function police(id)
	return P.Donnees[id]
end




local function image(id)
	return P.Images[id]
end


function P.Page(morceaux)
	local html = istable(morceaux) and table.concat(morceaux) or tostring(morceaux or "")
	if string.find(html, "@@KVN_POLICE_", 1, true) then html = string.gsub(html, "@@KVN_POLICE_([%w_]+)@@", police) end
	if string.find(html, "@@KVN_IMAGE_", 1, true) then html = string.gsub(html, "@@KVN_IMAGE_([%w_]+)@@", image) end
	return html
end

