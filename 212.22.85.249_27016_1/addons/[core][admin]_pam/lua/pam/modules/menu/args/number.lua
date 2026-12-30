-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/modules/menu/args/number.lua
---@param wrap PAM.WrappedArgument<number, PAM.NumberArgumentOpts>
PAM.menu.argUiFactory.number = function(wrap)
	---@type DTextEntry
	local wang_

	local function getter()
		return wang_:GetValue()
	end

	---@type CLibLego.Element.Panel<DNumberWang>
	local element = {
		"DNumberWang",
		Rules = { InheritLength = true },
		OnSetup = function(wang)
			wang_ = wang

			if wrap.opts then
				if wrap.opts.min then
					wang:SetMin(wrap.opts.min)
				end

				if wrap.opts.max then
					wang:SetMax(wrap.opts.max)
				end

				if wrap.opts.decimals then
					wang:SetDecimals(wrap.opts.decimals)
				end
			end
		end,
	}

	---@type CLibLego.Element.Panel<DLabel>
	local label = {
		"DLabel",
		Rules = { InheritLength = { SizeToContents = true } },
		OnSetup = function(lbl)
			lbl:SetText(wrap.opts and wrap.opts.desc or wrap.arg.name)
		end,
	}

	---@type CLibLego.Element.Lego
	local canvas = {
		"column",
		Rules = { InheritLength = { SizeToContents = { Y = true } } },
		Spacing = 8,
		Elements = { label, element },
	}

	return canvas, getter
end

