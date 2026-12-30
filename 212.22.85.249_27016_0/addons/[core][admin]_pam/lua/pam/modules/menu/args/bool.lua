-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/modules/menu/args/bool.lua
PAM.menu.argUiFactory.bool = function(wrap)
	---@type DCheckBoxLabel
	local checkBox_

	local function getter()
		return checkBox_:GetChecked()
	end

	---@type CLibLego.Element.Panel<DCheckBoxLabel>
	local element = {
		"DCheckBoxLabel",
		Rules = { InheritLength = true },
		OnSetup = function(checkBox)
			checkBox_ = checkBox

			checkBox:SetText(wrap.opts and wrap.opts.desc or wrap.arg.name)
		end,
	}

	return element, getter
end

