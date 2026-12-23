-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/60-decouverte.lua








local D = KAVEN.Decouverte
local N = KAVEN.Net

local fond, page
local SONS = {
	survol = { "garrysmod/ui_hover.wav", 0.35 },
	choix = { "garrysmod/ui_click.wav", 0.6 },
	merci = { "buttons/bell1.wav", 0.4, 110 },
}

local function fermer()
	if IsValid(page) then page:Remove() end
	if IsValid(fond) then fond:Remove() end
	fond, page = nil, nil
	timer.Remove("kaven_decouverte_secours")
end
D.Fermer = fermer

local function son(nom)
	local s = SONS[nom]
	local ply = LocalPlayer()
	if s and IsValid(ply) then ply:EmitSound(s[1], 75, s[3] or 100, s[2], CHAN_STATIC) end
end

local function ouvrir(prime, apercu)
	if IsValid(page) or not KAVEN.DecouverteWeb then return end
	local debut = SysTime()

	local f = vgui.Create("DPanel")
	f:SetPos(0, 0)
	f:SetSize(ScrW(), ScrH())
	f:SetMouseInputEnabled(false)
	f:SetKeyboardInputEnabled(false)
	function f:Paint() Derma_DrawBackgroundBlur(self, debut) end




	local h = vgui.Create("DHTML")
	h:SetPos(0, 0)
	h:SetSize(ScrW(), ScrH())
	h:SetAllowLua(false)
	h:AddFunction("kaven", "repondre", function(choix, detail)
		if apercu then
			if IsValid(page) then page:QueueJavascript("KavenDecouverte.merci(" .. (tonumber(prime) or 0) .. ")") end
			return
		end
		N.Envoyer("kvn.decouverte.reponse", { choix = tostring(choix or ""), detail = tostring(detail or "") })
	end)
	h:AddFunction("kaven", "passer", function()
		if not apercu then N.Envoyer("kvn.decouverte.passer", {}) end
	end)
	h:AddFunction("kaven", "fermer", fermer)
	h:AddFunction("kaven", "son", function(nom) son(tostring(nom)) end)
	function h:OnDocumentReady()
		self:QueueJavascript("KavenDecouverte.ouvrir(" .. util.TableToJSON({ prime = prime, choix = D.Choix }) .. ")")
	end
	h:SetHTML(table.concat(KAVEN.DecouverteWeb))

	h:MakePopup()
	fond, page = f, h

	timer.Create("kaven_decouverte_secours", 300, 1, fermer)
end
D.Ouvrir = ouvrir


local function libre()
	local ply = LocalPlayer()
	if KvnWildfire and KvnWildfire.Combat and KvnWildfire.Combat() then return false end
	return IsValid(ply) and ply:Alive() and not vgui.CursorVisible() and not gui.IsGameUIVisible()
end

N.Recevoir("kvn.decouverte.ouvrir", function(d)
	local essais = 0
	timer.Create("kaven_decouverte_attente", 1.5, 0, function()
		if not (KvnWildfire and KvnWildfire.Combat and KvnWildfire.Combat()) then essais = essais + 1 end
		if libre() then
			timer.Remove("kaven_decouverte_attente")
			ouvrir(d.prime, false)
		elseif essais > 80 then

			timer.Remove("kaven_decouverte_attente")
		end
	end)
end)

N.Recevoir("kvn.decouverte.merci", function(d)
	if IsValid(page) then page:QueueJavascript("KavenDecouverte.merci(" .. (tonumber(d.prime) or 0) .. ")") end
end)

concommand.Add("kaven_decouverte_apercu", function()
	local ply = LocalPlayer()
	if not (IsValid(ply) and ply:IsSuperAdmin()) then return end
	ouvrir(D.Prime, true)
end)

