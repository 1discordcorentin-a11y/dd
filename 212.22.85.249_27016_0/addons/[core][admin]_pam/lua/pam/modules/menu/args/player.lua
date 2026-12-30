-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/modules/menu/args/player.lua
---@param wrap PAM.WrappedArgument<Player|Player[], PAM.PlayerArgumentOpts>
local function playerElement(wrap)
	---@type DComboBox
	local combo_

	local function getter()
		return select(2, combo_:GetSelected())
	end

	local function setter(toSet)
		for i, v in ipairs(combo_.Data) do
			if v == toSet then
				combo_:ChooseOption(combo_.Choices[i], i)

				break
			end
		end
	end

	---@type CLibLego.Element.Panel<DComboBox>
	local element = {
		"DComboBox",
		Rules = { InheritLength = true },
		OnSetup = function(combo)
			combo_ = combo

			for _, ply in player.Iterator() do
				---@cast ply Player

				local add = true

				if wrap.opts and wrap.opts.avoidCaller and ply == LocalPlayer() then
					add = false
				end

				if add then
					combo:AddChoice(ply:Nick(), ply, nil, ply == LocalPlayer() and "icon16/asterisk_orange.png" or nil)
				end
			end
		end,
	}

	return element, getter, setter
end

---@param wrap PAM.WrappedArgument<Player|Player[], PAM.PlayerArgumentOpts>
PAM.menu.argUiFactory.player = function(wrap)
	if wrap.opts and (wrap.opts.canEveryone or wrap.opts.multiple) then
		return PAM.menu.repeater(function()
			local element, getter, setter = playerElement(wrap)

			element.Rules = element.Rules or {}
			element.Rules.InheritLength = { SizeToContents = { Y = true } }

			return element, getter, setter
		end)
	else
		return playerElement(wrap)
	end
end

