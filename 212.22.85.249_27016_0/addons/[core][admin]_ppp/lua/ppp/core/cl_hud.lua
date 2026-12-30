-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/core/cl_hud.lua
---@type { [string]?: string|false }
local ownerNameCache = {}

---@param sid64 string
---@return string?
local function getCachedOwnerName(sid64)
	if ownerNameCache[sid64] == false then
		return nil
	elseif ownerNameCache[sid64] then
		return ownerNameCache[sid64]
	end

	ownerNameCache[sid64] = false

	if RequestPlayerReplacement and PlayerReplacements[sid64] == nil then
		RequestPlayerReplacement(sid64, function(replacement)
			if replacement then
				ownerNameCache[sid64] = replacement.Nick
			else
				ownerNameCache[sid64] = nil

				getCachedOwnerName(sid64)
			end
		end)
	else
		steamworks.RequestPlayerInfo(sid64, function(name)
			ownerNameCache[sid64] = name
		end)
	end

	return nil
end

hook.Add("HUDPaint", "PPP_Hud", function()
	local lp = LocalPlayer()

	if not IsValid(lp) then
		return
	end

	local lookingAt = lp:GetEyeTrace().Entity

	if not IsValid(lookingAt) then
		return
	end
	---@cast lookingAt Entity

	local query = PPP:QueryOwner(lookingAt)

	local textToDraw
	local textClr

	if query == CPPI.CPPI_DEFER then
		textToDraw = string.rep(".", 1 + (CurTime() * 100 % 3))
		textClr = color_black
	elseif not query.SteamId64 then
		return
	else
		if IsValid(query.Player) then
			---@cast query.Player Player

			textToDraw = query.Player:Nick()

			ownerNameCache[query.SteamId64] = textToDraw
		else
			textToDraw = getCachedOwnerName(query.SteamId64) or query
		end
	end

	do
		---@type PPP.TouchType
		local touch

		local wep = lp:GetActiveWeapon()

		if IsValid(g_ContextMenu) and g_ContextMenu:IsVisible() then
			touch = "modify"
		elseif not IsValid(wep) then
			touch = "interact"
		elseif wep:GetClass() == "gmod_tool" then
			local tool = lp:GetTool() --[[@as TOOL]]

			if tool and tool.Mode == "remover" then
				touch = "alter"
			else
				touch = "tool"
			end
		else
			touch = "interact"
		end

		local touchable = PPP:QueryTouch(lookingAt, touch)

		if touchable == nil then
			textClr = color_black
		elseif touchable == true then
			textClr = Color(20, 180, 20)
		else
			textClr = Color(180, 20, 20)
		end
	end

	draw.SimpleText(
		textToDraw,
		surface.QuickFont("Roboto Bold", 16),
		10,
		ScrH() / 2,
		textClr,
		TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER
	)
end)

