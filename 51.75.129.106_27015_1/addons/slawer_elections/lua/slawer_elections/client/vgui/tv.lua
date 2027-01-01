-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/client/vgui/tv.lua
local PANEL = {}

local iW, iH = 560, 329

function PANEL:Init()
    self:SetSize(iW, iH)
	self:ParentToHUD()
	self:SetPaintedManually(true)
	function self:Paint(iW, iH)
		surface.SetDrawColor(Slawer.Elections.CFG.Colors.Primary)
		surface.DrawRect(0, 0, iW, iH)

		if GetGlobalInt("Slawer.Elections:CurrentState") == 2 then
			draw.SimpleText(Slawer.Elections:L("elections"), "Slawer.Elections:A:B45", iW * 0.5, 5, color_white, 1)
		end
	end
	function self:PaintOver(iW, iH)
		if GetGlobalInt("Slawer.Elections:CurrentState") ~= 2 then
			surface.SetDrawColor(Slawer.Elections.CFG.Colors.Primary)
			surface.DrawRect(0, 0, iW, iH)

			draw.SimpleText(GetGlobalInt("Slawer.Elections:CurrentState") == 0 and Slawer.Elections:L("no_elections_currently") or Slawer.Elections:L("time_to_register"), "Slawer.Elections:A:B45", iW * 0.5, iH * 0.5, color_white, 1, 1)
		end
	end	

	local i = 0

	for k, v in SortedPairsByMemberValue(Slawer.Elections.Candidates, "iVotes", true) do
		if i >= 3 then continue end

		if not IsValid(k) then
			Slawer.Elections.Candidates[k] = nil
			continue
		end

		local pnlCandidate = vgui.Create("DPanel", self)
		pnlCandidate:SetSize(iW - 40, 55)
		pnlCandidate:SetPos(20, 60 + i * 65)
		pnlCandidate.iBar = 0
		function pnlCandidate:Paint(iW, iH)
			if not IsValid(k) then
				Slawer.Elections.Candidates[k] = nil
				self:Remove()
				hook.Run("Slawer.Elections:CandidatesUpdated", Slawer.Elections.Candidates)
				return
			end
			
			local iVotes = Slawer.Elections.Candidates[k].iVotes

			self.iBar = Lerp(RealFrameTime() * 5, self.iBar, (iW - 65) / player.GetCount() * iVotes)

			DisableClipping(false)

			-- Icon
			surface.SetDrawColor(Slawer.Elections.CFG.Colors.Secondary)
			surface.DrawRect(0, 0, iH, iH)

			surface.SetDrawColor(Slawer.Elections.CFG.Colors.Tertiary)
			surface.DrawOutlinedRect(0, 0, iH, iH)

			-- Bar
			surface.SetDrawColor(Slawer.Elections.CFG.Colors.Secondary)
			surface.DrawRect(65, iH - 30, iW - 65, 30)

			surface.SetDrawColor(Slawer.Elections.CFG.PoliticalGroups[v.iPoliticalGroup].color)
			surface.DrawRect(65, iH - 30, self.iBar, 30)

			surface.SetDrawColor(Slawer.Elections.CFG.Colors.Tertiary)
			surface.DrawOutlinedRect(65, iH - 30, iW - 65, 30)
			
			draw.SimpleText(iVotes, "Slawer.Elections:A:B30", 75, iH - 15, color_white, 0, 1)
		
			-- Texts over
			local iTextW = draw.SimpleText(k:Nick(), "Slawer.Elections:A:B30", 65, -5, color_white)
			draw.SimpleText(Slawer.Elections.CFG.PoliticalGroups[v.iPoliticalGroup].name, "Slawer.Elections:A:M20", 65 + iTextW + 5, 1, Slawer.Elections.CFG.PoliticalGroups[v.iPoliticalGroup].color)
		end

		local pnlIcon = vgui.Create("SpawnIcon", pnlCandidate)
		pnlIcon:SetSize(pnlCandidate:GetTall() - 2, pnlCandidate:GetTall() - 2)
		pnlIcon:SetPos(1, 1)
		pnlIcon:SetModel(k:GetModel())
	
		i = i + 1
	end
end

vgui.Register("Slawer.Elections:TV", PANEL, "DPanel")
