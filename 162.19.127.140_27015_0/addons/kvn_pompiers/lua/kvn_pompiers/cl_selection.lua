-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_selection.lua











KAVEN = KAVEN or {}
KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
KAVEN.ColumnsWeapons.kvn_pompiers_lance = { name = "Lance à incendie", code = "LAN", cat = "util" }
KAVEN.ColumnsWeapons.kvn_pompiers_extincteur = { name = "Extincteur", code = "EXT", cat = "util" }
KAVEN.ColumnsWeapons.kvn_pompiers_hache = { name = "Hache", code = "HAC", cat = "util" }




local ICONES = {
	lance = { "ic_lance", 34, 37.5 },
	extincteur = { "ic_extincteur", 33, 32 },
	hache = { "ic_hache", 31.5, 31 },
}
ICONES.kvn_pompiers_lance = ICONES.lance
ICONES.kvn_pompiers_extincteur = ICONES.extincteur
ICONES.kvn_pompiers_hache = ICONES.hache


local TAILLE = 0.55

function KvnPompiers.DessinerSelection(outil, x, y, w, h, alpha)
	if not isstring(outil) and IsValid(outil) then outil = outil:GetClass() end
	local ic = ICONES[outil]
	local D = KvnPompiers.Dessin
	local m = ic and D and D.Mat[ic[1]]
	if not m then return end
	local t = math.floor(math.min(w, h) * TAILLE + 0.5)
	local k = t / 64

	local px = math.floor(x + w / 2 - ic[2] * k + 0.5)
	local py = math.floor(y + h / 2 - ic[3] * k + 0.5)
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, alpha or 255)
	surface.DrawTexturedRect(px, py, t, t)
end

