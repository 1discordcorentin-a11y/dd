-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_web.lua




KvnTueur = KvnTueur or {}
KvnTueur.Web = KvnTueur.Web or {}
KvnTueur.Web.version = "e2962129e0"
KvnTueur.Web.morceaux = 6


function KvnTueur.PageHTML()
	local W = KvnTueur.Web
	local n = tonumber(W.morceaux) or 0
	if n < 1 then return nil end
	for i = 1, n do
		if not isstring(W[i]) then return nil end
	end
	return table.concat(W, "", 1, n), W.version
end

