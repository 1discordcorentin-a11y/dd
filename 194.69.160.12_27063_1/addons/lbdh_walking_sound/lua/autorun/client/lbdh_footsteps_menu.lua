-- oink.industries
-- lua source: addons/lbdh_walking_sound/lua/autorun/client/lbdh_footsteps_menu.lua

-- LBDH Walking Sound - menu de configuration (Q > Utilities)

local SV_CVARS = {
	{'sv_eft_footsteps_enable', 'Activer les bruits de pas'},
	{'sv_eft_footsteps_landing', "Sons d'atterrissage"},
	{'sv_eft_footsteps_jumping', 'Sons de saut'},
	{'sv_eft_footsteps_turning', 'Sons de rotation'},
	{'sv_eft_footsteps_stopping', "Sons d'arrêt"},
	{'sv_eft_footsteps_gear', "Sons d'équipement"},
}

local function PopulateToolMenu()
	spawnmenu.AddToolMenuOption('Utilities', 'User', 'LBDHFootsteps', 'Bruits de pas', '', '', function(panel)
		panel:Help('Bruits de pas immersifs (style Escape From Tarkov).\nCes options ne concernent que toi.')

		panel:CheckBox('Activer mes bruits de pas', 'cl_eft_footsteps_enable')
		panel:CheckBox("Sons d'atterrissage", 'cl_eft_footsteps_landing')
		panel:CheckBox('Sons de saut', 'cl_eft_footsteps_jumping')
		panel:CheckBox('Sons de rotation', 'cl_eft_footsteps_turning')
		panel:CheckBox("Sons d'arrêt", 'cl_eft_footsteps_stopping')
		panel:CheckBox("Sons d'équipement", 'cl_eft_footsteps_gear')
		panel:CheckBox('Entendre les pas des autres joueurs', 'cl_eft_footsteps_others')
	end)

	spawnmenu.AddToolMenuOption('Utilities', 'Admin', 'LBDHFootstepsSV', 'Bruits de pas (Serveur)', '', '', function(panel)
		panel:Help('Options serveur, réservées aux superadmins.\nAffecte tous les joueurs.')

		for _, data in ipairs(SV_CVARS) do
			local cvarname, label = data[1], data[2]
			local convar = GetConVar(cvarname)
			local box = panel:CheckBox(label)

			box:SetChecked(convar and convar:GetBool() or false)

			-- envoie toujours la commande (le serveur est idempotent) ; seule la
			-- valeur répliquée fait foi pour l'affichage, via le Think ci-dessous
			function box:OnChange(checked)
				self.suppressPoll = SysTime() + 1
				RunConsoleCommand('lbdh_footsteps_set', cvarname, checked and '1' or '0')
			end

			-- garde la case synchronisée avec la vraie valeur serveur (changement
			-- console, autre admin, clic refusé pour un non-superadmin...) ;
			-- SetChecked ne déclenche pas OnChange, donc pas de boucle
			function box:Think()
				if not convar then return end
				if SysTime() < (self.suppressPoll or 0) then return end

				local value = convar:GetBool()

				if value ~= self:GetChecked() then
					self:SetChecked(value)
				end
			end
		end
	end)
end

hook.Add('PopulateToolMenu', 'LBDH.EFTFootsteps', PopulateToolMenu)

