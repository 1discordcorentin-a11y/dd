-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/cl_carte.lua

KvnTel = KvnTel or {}
include("kvn_tel/cl_carte_1.lua")
include("kvn_tel/cl_carte_2.lua")
include("kvn_tel/cl_carte_3.lua")
include("kvn_tel/cl_carte_4.lua")
include("kvn_tel/cl_carte_5.lua")
KvnTel.CarteLimites = { minx = -15424, miny = -14976, maxx = 14336, maxy = 14784 }
function KvnTel.CarteDataURL()
    return "data:image/webp;base64," .. table.concat(KvnTel.CarteParts or {})
end

