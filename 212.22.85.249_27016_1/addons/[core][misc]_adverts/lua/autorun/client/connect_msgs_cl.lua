-- oink.industries
-- lua source: addons/[core][misc]_adverts/lua/autorun/client/connect_msgs_cl.lua
hook.Add("ChatText", "ConnectMsgs", function(_, _, _, type)
	if type == "joinleave" then
		return true
	end
end, PRE_HOOK_RETURN)

