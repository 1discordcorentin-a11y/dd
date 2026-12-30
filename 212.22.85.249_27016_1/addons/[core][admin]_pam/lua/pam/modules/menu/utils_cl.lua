-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/modules/menu/utils_cl.lua
---@generic T
---@param elementToRepFactory fun(): CLibLego.Element<Panel>, (fun(): T), (fun(value: T))
---@return CLibLego.Element.Lego
---@return fun(): T[]
function PAM.menu.repeater(elementToRepFactory)
	---@type CLibLego
	local elementList

	local mainElementToRep, mainGetter = elementToRepFactory()

	---@type { [string]: (fun(): T) }
	local repElements = {}

	---@type CLibLego.Element.Lego
	local adder = {
		"column",
		Rules = { InheritLength = { SizeToContents = { Y = true } } },
		Spacing = 8,
		Elements = {
			{
				"DButton",
				Rules = { InheritLength = { CrossAxisProportion = 1 } },
				---@param addBtn DButton
				---@param root CLibLego
				OnSetup = function(addBtn)
					addBtn:SetText("")
					addBtn:SetIcon("icon16/add.png")

					---@diagnostic disable-next-line: undefined-field
					function addBtn.DoClick()
						local elementToRep, getter, setter = elementToRepFactory()

						local key = tostring(SysTime())

						repElements[key] = getter

						elementList:AddElements({
							{
								"column",
								Rules = { InheritLength = { SizeToContents = { Y = true } } },
								Key = key,
								Spacing = 8,
								Elements = {
									{
										"DButton",
										Rules = {
											InheritLength = { CrossAxisProportion = 1 },
										},
										---@param rmBtn DButton
										OnSetup = function(rmBtn)
											rmBtn:SetText("")
											rmBtn:SetIcon("icon16/delete.png")

											---@diagnostic disable-next-line: undefined-field
											function rmBtn.DoClick()
												elementList:RemoveElement(key)

												repElements[key] = nil
											end
										end,
									},
									elementToRep,
								},
							},
						})

						setter(mainGetter())

						if false then
							elementList:InvalidateLayout()

							local parent = elementList

							while true do
								parent = parent:GetParent() --[[@as CLibLego]]

								if not IsValid(parent) or not parent.IsCLibLego then
									break
								end

								parent:InvalidateLayout()
							end
						end
					end
				end,
			},
			mainElementToRep,
		},
	}

	---@type CLibLego.Element.Lego
	local element = {
		"row",
		Rules = { InheritLength = { SizeToContents = { Y = true } } },
		Elements = { adder },
		OnSetup = function(pnl)
			elementList = pnl
		end,
	}

	---@return T[]
	local function getter()
		---@type T[]
		local ret = { mainGetter() }

		for _, rep in SortedPairs(repElements) do
			table.insert(ret, rep())
		end

		return ret
	end

	return element, getter
end

---@generic T
---@param element CLibLego.Element<Panel>
---@param getter fun(): T
---@return CLibLego.Element.Lego
---@return fun(): T?
function PAM.menu.optional(element, getter)
	local oGetter = getter

	---@type DCheckBox
	local checkBox_

	function getter()
		if not checkBox_:GetChecked() then
			return nil
		end

		return oGetter()
	end

	if element.Rules then
		if element.Rules.InheritLength == true then
			element.Rules.InheritLength = nil
		end
	end

	do
		local oSetup = element.OnSetup

		---@param panel PANEL
		function element.OnSetup(panel, root)
			local oThink = panel.Think
			local oPaintOver = panel.PaintOver

			function panel:Think()
				self:SetEnabled(checkBox_:GetChecked())
				self:SetMouseInputEnabled(checkBox_:GetChecked())
				self:SetKeyboardInputEnabled(checkBox_:GetChecked())

				---@diagnostic disable-next-line: unnecessary-if
				if oThink then
					oThink(self)
				end
			end

			function panel:PaintOver(w, h)
				---@diagnostic disable-next-line: unnecessary-if
				if oPaintOver then
					oPaintOver(self, w, h)
				end

				if not checkBox_:GetChecked() then
					surface.SetDrawColor(100, 100, 100, 150)
					surface.DrawRect(0, 0, w, h)
				end
			end

			if oSetup then
				oSetup(panel, root)
			end
		end
	end

	---@type CLibLego.Element.Lego
	local lego = {
		"column",
		Spacing = 8,
		Rules = { InheritLength = { SizeToContents = { Y = true } } },
		Elements = {
			{
				"DCheckBox",
				Rules = { InheritLength = true, Pos = { X = 0.5, Y = 0.5, W = 15, H = 15 } },
				---@param checkBox DCheckBox
				OnSetup = function(checkBox)
					checkBox_ = checkBox
				end,
			},
			element,
		},
	}

	return lego, getter
end

