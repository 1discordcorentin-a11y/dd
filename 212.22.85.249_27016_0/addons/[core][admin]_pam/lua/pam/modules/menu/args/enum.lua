-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/modules/menu/args/enum.lua
---@param wrap PAM.WrappedArgument<integer|string|integer[]|string[], PAM.EnumArgumentOpts>
local function enumElement(wrap)
	---@cast wrap.opts -?

	---@type DComboBox
	local combo_

	local function getter()
		return select(2, combo_:GetSelected())
	end

	local function setter(toSet)
		if wrap.opts.asIndex then
			combo_:ChooseOption(combo_.Choices[toSet], toSet)
		else
			for i, v in ipairs(combo_.Data) do
				if v == toSet then
					combo_:ChooseOption(combo_.Choices[i], i)

					break
				end
			end
		end
	end

	---@type CLibLego.Element.Panel<DComboBox>
	local element = {
		"DComboBox",
		Rules = { InheritLength = true },
		OnSetup = function(combo)
			combo_ = combo

			for i, choice in ipairs(wrap.opts.choices) do
				combo:AddChoice(choice, wrap.opts.asIndex and i or choice)
			end
		end,
	}

	return element, getter, setter
end

---@param wrap PAM.WrappedArgument<integer|string|integer[]|string[], PAM.EnumArgumentOpts>
PAM.menu.argUiFactory.enum = function(wrap)
	if wrap.opts.multiple then
		return PAM.menu.repeater(function()
			return enumElement(wrap)
		end)
	else
		return enumElement(wrap)
	end
end

