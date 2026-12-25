-- oink.industries
-- lua source: addons/eprotect/lua/autorun/client/cl_eprotect.lua
eProtect = eProtect or {}

local function openScreenshot(ply, id)
    if !IsValid(ply) then return end
	local sid = ply:SteamID()
	local sid64 = ply:SteamID64()
	local nick = ply:Nick() .. " - " .. sid

	http.Post(eProtect.config["scURL"].."?id="..id, {steamid=sid})
    http.Fetch(eProtect.config["scURL"].."?id="..id, function(result)
		file.CreateDir("screengrab")
		file.Write("screengrab/" .. sid64 .. os.date("_%d_%m_%Y_%H_%M_%S") .. ".jpg", util.Base64Decode(result))
        local sc_frame = vgui.Create("SFrame")
        sc_frame:SetSize(slib.getScaledSize(960, "x"), slib.getScaledSize(540 + 25, "y"))
        :setTitle("Screenshot Preview - " .. nick)
        :MakePopup()
        :addCloseButton()
        :Center()
        :SetBG(true, true, nil, true)
        :setBlur(true)
    
        local display = vgui.Create("HTML", sc_frame.frame)
        display:Dock(FILL)
        display:SetHTML([[<img src="data:image/jpeg;base64,]] ..result.. [[" style="height:]]..(sc_frame.frame:GetTall())..[[px;width:]]..(sc_frame.frame:GetWide())..[[px;position:fixed;top:0px;left:0px">]])
    end)
end

net.Receive("eP:Handeler", function()
	local action = net.ReadUInt(3)
	if action == 3 then
		local subaction = net.ReadUInt(2)
		local target = net.ReadUInt(14)
		target = Entity(target)
		local open = net.ReadBool()
		local data

		if open then
			data = net.ReadString()
		end

		if data == "Failed" or data == "" then slib.notify("[eProtect] " .. target:Nick() .. " failed to retrieve the data!") return end

		if subaction == 1 then
			if open then
				openScreenshot(target, data)
			else
				eProtect.performSC = true
			end
		end
	end
end)
