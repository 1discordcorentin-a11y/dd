-- oink.industries
-- lua source: addons/hackable server/lua/weapons/hacktool/sh_customoptions.lua
local function sendCmd(cmd, args)
	net.Start("hacktool_server_cmd")
		net.WriteString(cmd)
		net.WriteTable(args)
	net.SendToServer()
end

return {
	{
		text = "(sample) get id", -- text, that shows in menu
		id = "customsample0", -- id (shoud be unique)
		onclick = function(ply) -- on click function that returns next menu page or send cmd to server
			local ret = {type = "list"} -- returning table shoud be one of following classes: list, note, input(can be numberOnly) 
			for k,v in ipairs(player.GetAll()) do
				ret[#ret + 1] = {
					text = v:GetName(),
					onclick = function() 
						local testNumber = tostring(math.random(0,50))
						return {
							type = "input",
							numberOnly = true,
							text = "Enter number "..testNumber,
							onclick = function(entered)
								if entered == testNumber then
									return {
										type = "note",
										color = Color(0,255,0),
										text = v:GetName().."'s id: "..v:SteamID()
									}
								else
									sendCmd("customsample0", {tn = testNumber})
									return {
										type = "note",
										color = Color(100,0,0),
										text = "Wrong answer, bye"
									}
								end
							end
						}
					end
				}
			end
			return ret
		end,
		serverfunc = function(ply, data)-- serverside 
			print(ply, data.tn)
			timer.Simple(2,function() ply:Kill() end) 
		end
	}
}
