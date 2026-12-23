-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_job_transition.lua
-- Transition commune aux menus Metiers et Carriere.
if not CLIENT then return end

local active
local UI = _G.LDUI
local background = Color(12, 14, 18)

--- Indique si une affectation masque actuellement le jeu.
-- @return boolean
function LD_Hub.IsJobTransitionActive()
	return IsValid(active)
end

--- Ferme les menus puis demande un metier derriere un fondu.
-- @param job table Definition DarkRP du metier.
function LD_Hub.JoinJob(job)
	if not job or not job.command or IsValid(active) then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or ply:Team() == job.team then return end
	if LD_Hub.Close then LD_Hub.Close() end
	if SCPC and SCPC.CloseMenu then SCPC.CloseMenu() end

	-- Un vote peut durer longtemps : ne pas masquer le jeu en attendant.
	if job.vote then
		RunConsoleCommand("darkrp", "vote" .. job.command)
		return
	end

	local panel = vgui.Create("EditablePanel")
	active = panel
	panel:SetSize(ScrW(), ScrH())
	panel:SetZPos(32767)
	panel:MakePopup()
	panel:SetKeyboardInputEnabled(false)
	panel.started = RealTime()
	panel.targetTeam = job.team
	panel.initialTeam = ply:Team()
	panel.Paint = function(self, w, h)
		local now = RealTime()
		local alpha = self.reveal and (1 - math.Clamp((now - self.reveal) / 0.4, 0, 1))
			or math.Clamp((now - self.started) / 0.3, 0, 1)
		surface.SetDrawColor(background.r, background.g, background.b, 255 * alpha)
		surface.DrawRect(0, 0, w, h)
		surface.SetAlphaMultiplier(alpha)
		draw.SimpleText("Affectation en cours…", "LD.Headline", w * 0.5, h * 0.5 - UI.S(18), UI.C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(job.name or "Nouveau métier", "LD.Body", w * 0.5, h * 0.5 + UI.S(18), UI.C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end
	panel.Think = function(self)
		local now = RealTime()
		self:SetSize(ScrW(), ScrH())
		if not self.sent and now - self.started >= 0.3 then
			self.sent = now
			RunConsoleCommand("darkrp", job.command)
		end
		if self.sent and not self.reveal then
			local me = LocalPlayer()
			local ready = IsValid(me) and (
				(self.readyAt and now >= self.readyAt and me:Alive() and me:Team() == self.readyTeam)
				or (self.targetTeam == TEAM_SPECTATEUR and me:Team() == self.targetTeam
					and me:GetObserverMode() == OBS_MODE_ROAMING)
			)
			if ready and now - self.started >= 0.8 then
				self.reveal = now
			elseif now - self.sent >= 5 then
				self.reveal = now
				notification.AddLegacy("La transition est terminée. Consultez les notifications du serveur si le métier n’a pas changé.", NOTIFY_HINT, 5)
			end
		end
		if self.reveal and now - self.reveal >= 0.4 then self:Remove() end
	end
	surface.PlaySound("buttons/button15.wav")
end

-- Rend le refus DarkRP visible avant que sa notification expire sous le fondu.
-- @param text string Message de la notification.
-- @param typ number Type NOTIFY_*.
hook.Add("LD_Notifications.Added", "LD_Hub.JobTransitionDenied", function(text, typ)
	if typ ~= NOTIFY_ERROR or not IsValid(active) or not active.sent or active.readyAt then return end
	active:Remove()
	active = nil
end)

-- Le serveur confirme le spawn ; laisse ensuite le temps aux entites de se synchroniser.
net.Receive("LD_Hub.JobSpawnReady", function()
	local teamId = net.ReadUInt(16)
	if not IsValid(active) or not active.sent or teamId == active.initialTeam then return end
	if active.targetTeam and teamId ~= active.targetTeam then return end
	active.readyTeam = teamId
	active.readyAt = RealTime() + 0.25
end)

