-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/modules/menu/args/string.lua
---@param wrap PAM.WrappedArgument<string, PAM.StringArgumentOpts>
PAM.menu.argUiFactory.string = function(wrap)
	---@type DTextEntry
	local entry_

	local function getter()
		return entry_:GetValue()
	end

	---@type CLibLego.Element.Panel<DTextEntry>
	local element = {
		"DTextEntry",
		Rules = { InheritLength = true },
		OnSetup = function(entry)
			entry_ = entry

			entry:SetPlaceholderText(wrap.opts and wrap.opts.desc or wrap.arg.name)
		end,
	}

	return element, getter
end

PAM.menu.argUiFactory.steamId = PAM.menu.argUiFactory.string

