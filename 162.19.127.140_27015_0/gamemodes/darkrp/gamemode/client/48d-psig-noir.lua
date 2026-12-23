-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/48d-psig-noir.lua










KAVEN = KAVEN or {}
local PN = KAVEN.PsigNoir or {}
KAVEN.PsigNoir = PN

PN.Matieres = {
	"models/kaven/psig/top_usec_velocity",
	"models/kaven/psig/pants_usec_velocity",
	"models/kaven/psig/psig_casquette",
}
PN.Couleur = 0.08
PN.Lumiere = 0.85
PN.Refaire = 120

local filtre = CreateMaterial("kvn_psig_noir_filtre", "g_colourmodify", {
	["$fbtexture"] = "models/kaven/psig/vtf/top_usec_velocity_d",
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = PN.Lumiere, ["$pp_colour_colour"] = PN.Couleur,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	["$ignorez"] = 1,
})

PN.Etat = PN.Etat or {}


local function preparer()
	local pret = true
	for i, chemin in ipairs(PN.Matieres) do
		if not PN.Etat[chemin] then
			local m = Material(chemin)
			local base = m and not m:IsError() and m:GetTexture("$basetexture")
			if base and not base:IsError() then
				local rt = GetRenderTargetEx("kvn_psig_noir_" .. i, base:Width(), base:Height(), RT_SIZE_LITERAL,
					MATERIAL_RT_DEPTH_NONE, 16, 0, IMAGE_FORMAT_RGB888)
				PN.Etat[chemin] = { mat = m, origine = base, rt = rt }
			else
				pret = false
			end
		end
	end
	return pret
end

local function copier(e)
	filtre:SetTexture("$fbtexture", e.origine)
	render.PushRenderTarget(e.rt)
	render.Clear(0, 0, 0, 255)
	cam.Start2D()
	render.SetMaterial(filtre)
	render.DrawScreenQuad()
	cam.End2D()
	render.PopRenderTarget()
	e.mat:SetTexture("$basetexture", e.rt)
end


function PN.Retirer()
	for _, e in pairs(PN.Etat) do e.mat:SetTexture("$basetexture", e.origine) end
	PN.Fait = nil
end

function PN.Appliquer()
	PN.Demande = true
end

local prochain = 0
hook.Add("PreRender", "kaven_psig_noir", function()
	if not PN.Demande and RealTime() < prochain then return end
	PN.Demande = nil
	prochain = RealTime() + (preparer() and PN.Refaire or 5)
	if not filtre or filtre:IsError() then return end
	for _, e in pairs(PN.Etat) do
		local ok, err = pcall(copier, e)
		if not ok then ErrorNoHalt("[KAVEN] PSIG noir : " .. tostring(err) .. "\n") end
	end
	PN.Fait = true
end)

hook.Add("OnScreenSizeChanged", "kaven_psig_noir", function() PN.Demande = true end)
PN.Appliquer()

