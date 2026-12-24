-- oink.industries
-- lua source: addons/ld_intranet/lua/sam/modules/sh_ld_intranet_alert.lua
-- SAM · alertes intranet A.R.O.S. (ld_intranet) + arg color picker
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

--------------------------------------------------------------------
-- Argument "ld_color" : chat = r,g,b | #RRGGBB | preset ; menu = color picker
-- Toujours re-enregistrer (End ecrase) pour corriger un ancien Menu DButton
--------------------------------------------------------------------
command.new_argument("ld_color")
	:OnExecute(function(argument, input, ply, _, result, i)
		if input == nil or input == "" then
			if argument.optional then
				result[i] = argument.default or "warn"
				return
			end
			ply:sam_send_message("invalid", { S = argument.hint or "color", S_2 = tostring(input) })
			return false
		end
		input = tostring(input):sub(1, 32)
		if LD_Intranet and LD_Intranet.ResolveAlertColor then
			local col = LD_Intranet.ResolveAlertColor(input, 1)
			result[i] = string.format("%d,%d,%d", col.r, col.g, col.b)
		else
			result[i] = input
		end
	end)
	:Menu(function(set_result, body, buttons, argument)
		-- SAM commands.lua appelle p:AnimatedSetVisible — panel SUI requis
		local default = argument.default or "220,170,50"
		local cur = Color(220, 170, 50)
		if LD_Intranet and LD_Intranet.ResolveAlertColor then
			cur = LD_Intranet.ResolveAlertColor(default, 1)
		end

		local btn = buttons:Add("SAM.Button")
		btn:SetTall(28)
		btn:SetText("Couleur")
		btn:SetTooltip("Choisir une couleur")
		if not btn.AnimatedSetVisible then
			if btn.SUI_TDLib then
				btn:SUI_TDLib()
			elseif sui and sui.TDLib and sui.TDLib.LibClasses then
				btn.AnimatedSetVisible = sui.TDLib.LibClasses.AnimatedSetVisible
			else
				btn.AnimatedSetVisible = function(self, visible)
					self:SetVisible(visible ~= false)
					self:SetAlpha(visible and 255 or 0)
				end
			end
		end

		local function apply(col)
			cur = Color(col.r, col.g, col.b)
			set_result(string.format("%d,%d,%d", cur.r, cur.g, cur.b))
			if IsValid(btn) then
				btn:SetText(string.format("Couleur  %d,%d,%d", cur.r, cur.g, cur.b))
			end
		end
		apply(cur)

		btn.PaintOver = function(_, w, h)
			surface.SetDrawColor(cur.r, cur.g, cur.b, 255)
			surface.DrawRect(4, 4, 14, h - 8)
			surface.SetDrawColor(0, 0, 0, 140)
			surface.DrawOutlinedRect(4, 4, 14, h - 8, 1)
		end

		btn.DoClick = function()
			if IsValid(btn._picker) then
				btn._picker:Close()
				btn._picker = nil
				return
			end

			local fr = vgui.Create("DFrame")
			fr:SetTitle("Couleur alerte")
			fr:SetSize(280, 320)
			fr:Center()
			fr:MakePopup()
			fr:SetDeleteOnClose(true)
			btn._picker = fr

			local mixer = vgui.Create("DColorMixer", fr)
			mixer:Dock(FILL)
			mixer:DockMargin(8, 8, 8, 40)
			mixer:SetPalette(true)
			mixer:SetAlphaBar(false)
			mixer:SetWangs(true)
			mixer:SetColor(cur)
			mixer.ValueChanged = function(_, col)
				apply(col)
			end

			local ok = vgui.Create("DButton", fr)
			ok:Dock(BOTTOM)
			ok:SetTall(28)
			ok:DockMargin(8, 0, 8, 8)
			ok:SetText("OK")
			ok.DoClick = function()
				apply(mixer:GetColor())
				fr:Close()
			end

			fr.OnClose = function()
				btn._picker = nil
			end
		end

		return btn
	end)
:End()

--------------------------------------------------------------------
-- Permission + commandes
--------------------------------------------------------------------
command.set_category("LockDown")

command.new("ld_intranet_alert")
	:Aliases("aros_alert", "ld_alert")
	:Help("Intranet : active une alerte (gravite 0-3, couleur, message)")
	:AddArg("number", { hint = "gravite 0-3", min = 0, max = 3, round = true, default = 1 })
	:AddArg("ld_color", { hint = "couleur", default = "220,170,50" })
	:AddArg("text", { hint = "message" })
	:GetRestArgs()
	:OnExecute(function(ply, severity, colorKey, message)
		if not SERVER then return end
		if not LD_Intranet or not LD_Intranet.SetAlert or not LD_Intranet.CanManageAlerts then
			if IsValid(ply) then ply:ChatPrint("[ld_intranet] module alerte indisponible") end
			return
		end
		if not LD_Intranet.CanManageAlerts(ply) then
			if IsValid(ply) then ply:ChatPrint("[A.R.O.S.] Votre métier ne permet pas de gérer les alarmes du site.") end
			return
		end
		local ok, err = LD_Intranet.SetAlert(message, colorKey, severity, ply)
		if not ok then
			if IsValid(ply) then ply:ChatPrint("[ld_intranet] alerte refusee: " .. tostring(err)) end
			return
		end
		if IsValid(ply) then
			ply:sam_send_message("{A} a pose une alerte intranet (sev {V}).", {
				A = ply, V = tostring(severity),
			})
		end
	end)
:End()

command.new("ld_intranet_alert_clear")
	:Aliases("aros_alert_clear", "ld_alert_clear")
	:Help("Intranet : retire l'alerte active (retour nominal)")
	:OnExecute(function(ply)
		if not SERVER then return end
		if not LD_Intranet or not LD_Intranet.ClearAlert or not LD_Intranet.CanManageAlerts then return end
		if not LD_Intranet.CanManageAlerts(ply) then
			if IsValid(ply) then ply:ChatPrint("[A.R.O.S.] Votre métier ne permet pas de gérer les alarmes du site.") end
			return
		end
		LD_Intranet.ClearAlert()
		if IsValid(ply) then
			ply:sam_send_message("{A} a leve l'alerte intranet.", { A = ply })
		end
	end)
:End()

