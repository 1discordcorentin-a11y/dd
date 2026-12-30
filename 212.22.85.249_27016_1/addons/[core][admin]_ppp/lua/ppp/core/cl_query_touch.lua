-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/core/cl_query_touch.lua
---@type { [Entity]?: { [PPP.TouchType]: { Result: boolean|"wait", LastQuery: number } } }
PPP.queryTouchCache = {}

---@param ent Entity
---@param touch PPP.TouchType
---@return boolean?
function PPP:QueryTouch(ent, touch)
	local query = self.queryTouchCache[ent]

	if
		not query
		or query[touch] == nil
		or (
			query[touch].Result ~= "wait"
			and query[touch].LastQuery ~= 0
			and (query[touch].LastQuery + self.ppp_cache_live_time:GetFloat()) < CurTime()
		)
	then
		if not query then
			query = { [touch] = { Result = "wait", LastQuery = 0 } }

			self.queryTouchCache[ent] = query
		else
			local touchQuery = query[touch]

			if not touchQuery then
				touchQuery = { Result = "wait", LastQuery = 0 }

				query[touch] = touchQuery
			else
				touchQuery.LastQuery = 0
			end
		end

		net.Start("ppp_query_touch")
		net.WriteEntity(ent)
		net.WriteUInt(self.queryTouchToInt[touch], self.queryTouchBits)
		net.SendToServer()
	end

	local res = query and query[touch] and query[touch].Result

	if res ~= "wait" then
		return res
	else
		return nil
	end
end

net.Receive("ppp_query_touch", function()
	local ent = net.ReadEntity()

	if not IsValid(ent) then
		return
	end

	local touch = PPP.intToQueryTouch[
		net.ReadUInt(PPP.queryTouchBits) --[[@as integer]]
	]
	local can = net.ReadBool()

	local cache = PPP.queryTouchCache[ent]
	local res = { Result = can, LastQuery = CurTime() }

	if cache then
		cache[touch] = res
	else
		cache = { [touch] = res }

		PPP.queryTouchCache[ent] = cache
	end
end)

