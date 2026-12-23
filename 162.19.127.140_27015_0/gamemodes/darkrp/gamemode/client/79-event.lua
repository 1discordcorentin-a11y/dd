-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/79-event.lua












local E = KAVEN.Event



local saut = { pantin = nil, fin = 0 }

net.Receive("PILLSJUMPCAM", function()
	local pantin = net.ReadEntity()
	local actif = net.ReadBool()
	if actif and IsValid(pantin) then
		saut.pantin, saut.fin = pantin, CurTime() + 4
	else
		saut.pantin, saut.fin = nil, 0
	end
end)




local OS = { "Head", "Mangle_Head", "head", "ValveBiped.Bip01_Head1", "Neck" }

local function tete(pantin)
	for _, nom in ipairs(OS) do
		local b = pantin:LookupBone(nom)
		if b then
			local pos = pantin:GetBonePosition(b)
			if pos and pos ~= pantin:GetPos() then return pos end
		end
	end
	local mini, maxi = pantin:GetRenderBounds()
	return pantin:LocalToWorld(Vector((mini.x + maxi.x) / 2, (mini.y + maxi.y) / 2, maxi.z * 0.85))
end

hook.Add("CalcView", "kaven_event_saut", function(ply, origine, angles, fov)
	if not saut.pantin then return end
	if not IsValid(saut.pantin) or CurTime() > saut.fin then
		saut.pantin = nil
		return
	end
	local dir = tete(saut.pantin) - origine
	if dir:LengthSqr() < 4 then return end
	return { origin = origine, angles = dir:Angle(), fov = fov, drawviewer = false }
end)







local function ongletPilules()
	local onglets = spawnmenu.GetCreationTabs and spawnmenu.GetCreationTabs()
	local o = onglets and onglets["Pills"]
	if not o or o.KavenEvent or not isfunction(o.Function) then return end
	o.KavenEvent = true
	local vrai = o.Function
	o.Function = function(...)
		local args = { ... }
		local conteneur = vgui.Create("DPanel")
		conteneur:SetPaintBackground(false)
		local fait = false
		function conteneur:Think()
			if fait or not IsValid(LocalPlayer()) then return end
			fait = true
			if E.Peut(LocalPlayer()) then
				local p = vrai(unpack(args))
				if IsValid(p) then
					p:SetParent(self)
					p:Dock(FILL)
				end
			else
				local l = vgui.Create("DLabel", self)
				l:Dock(FILL)
				l:SetContentAlignment(5)
				l:SetFont("DermaLarge")
				l:SetTextColor(Color(255, 255, 255))
				l:SetText("Les animatroniques sortent pendant les events du staff. Reste connecte !")
			end
		end
		return conteneur
	end
end
ongletPilules()

