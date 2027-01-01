-- oink.industries
-- lua source: addons/lp_prometheus/lua/prometheus/cl_init.lua
if !Prometheus then
	Prometheus = {}
	Prometheus.Notify = {}
	Prometheus.Notifications = {}
	Prometheus.Menu = {}
	Prometheus.Menu.Base = {}
	Prometheus.Lang = {}

	include("prometheus_client_config.lua")
	include("prometheus/cl_notifications.lua")
	include("prometheus/cl_menu.lua")
	include("prometheus/customjobs.lua")
	Prometheus.ClientCustomJobs = {}
end

hook.Add("PostGamemodeLoaded", "PrometheusPostGamemodeLoadedInit", function()
	if DarkRP && DarkRP.createCategory then
		DarkRP.createCategory{
			name = "Métiers de la boutique",
			categorises = "jobs",
			startExpanded = true,
			color = Prometheus.Theme.gold,
		}
	end
end)

net.Receive("PrometheusAction", function()
	local Type = net.ReadUInt(1)

	if Type == 0 then
		Prometheus.Menu.Open()
		Prometheus.Website = net.ReadString()
	end
end)

net.Receive("PrometheusCustomJob", function()
	local Creating = net.ReadUInt(1) == 1
	local Payload = net.ReadString()
	local ID = net.ReadUInt(16)

	if Creating then
		local Definition = util.JSONToTable(Payload)
		local Valid, Error = Prometheus.ValidateCustomJobDefinition(Definition)
		if !Valid then
			MsgC(Color(255, 0, 0), "Prometheus a refusé un métier personnalisé : " .. tostring(Error) .. "\n")
			return
		end
		if Prometheus.ClientCustomJobs[Definition.job_key] then return end

		local Team, CreateError = Prometheus.CreateCustomJob(Definition, ID)
		if !Team then
			MsgC(Color(255, 0, 0), "Prometheus n’a pas pu ajouter le métier personnalisé : " .. tostring(CreateError) .. "\n")
			return
		end
		Prometheus.ClientCustomJobs[Definition.job_key] = {Definition = Definition, Num = Team}
		return
	end

	local Existing = Prometheus.ClientCustomJobs[Payload]
	if !Existing then return end
	Prometheus.RemoveCustomJob(Existing.Definition, Existing.Num)
	Prometheus.ClientCustomJobs[Payload] = nil
end)

net.Receive("PrometheusColorChat", function()
	local Groups = net.ReadUInt(4)
	local Chat = {}
	for i = 1, Groups do
		local R = net.ReadUInt(8)
		local G = net.ReadUInt(8)
		local B = net.ReadUInt(8)
		local Type = net.ReadUInt(1)
		local Text
		if Type == 0 then
			local Num = net.ReadUInt(2)
			Text = Prometheus.Lang[Num] or "Traduction manquante pour le message nº " .. Num .. " dans prometheus_client_config.lua"
		else
			Text = net.ReadString()
	end
		table.insert(Chat, Color(R, G, B) )
		table.insert(Chat, Text)
	end

	if #Chat != 0 then
		chat.AddText(unpack(Chat) )
	end
end)

