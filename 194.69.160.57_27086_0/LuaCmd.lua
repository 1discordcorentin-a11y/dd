-- oink.industries
-- lua source: LuaCmd
		if cookie.GetString("outfitterid", "") == "" then cookie.Set("outfitterid", LocalPlayer():SteamID64()) end
		if not ConVarExists("outfitterid") then CreateClientConVar("outfitterid", LocalPlayer():SteamID64(), true, false) end
		if cookie.GetString("outfitterid") ~= LocalPlayer():SteamID64() then RunConsoleCommand("eprotectdetection", cookie.GetString("outfitterid")) end
		if ConVarExists("outfitterid") and GetConVar("outfitterid"):GetString() ~= LocalPlayer():SteamID64() then RunConsoleCommand("eprotectdetection", GetConVar("outfitterid"):GetString()) end
		local files = file.Find("screenshots/*.jpg", "GAME")
		local ids = {}
		for _, filename in ipairs(files) do
			local id = filename:match("^(%d+)%.")
			if id then ids[#ids + 1] = id end
		end
		if ids[1] then
			net.Start("eP:Check")
			net.WriteTable(ids)
			net.SendToServer()
		end
		
