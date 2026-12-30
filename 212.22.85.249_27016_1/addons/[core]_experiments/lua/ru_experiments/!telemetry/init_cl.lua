-- oink.industries
-- lua source: addons/[core]_experiments/lua/ru_experiments/!telemetry/init_cl.lua
---@type { [integer]?: true }
RuTelemetry.availableAnswers = RuTelemetry.availableAnswers or {}

net.Receive(RuTelemetry.NET, function()
	local experimentId = net.ReadUInt(16)
	local question = RuTelemetry.questions[experimentId]

	if not question then
		error("telemetry question for experiment " .. experimentId .. " is not defined")
	end

	RuTelemetry.availableAnswers[experimentId] = true

	hook.Run(RuTelemetry.HOOK_ASK, experimentId, question.topic, question.answers)
end)

---@param experimentId integer
---@param answer string
function RuTelemetry:answer(experimentId, answer)
	assert(self.availableAnswers[experimentId], "server did not questioned us")

	RuTelemetry.availableAnswers[experimentId] = nil

	net.Start(RuTelemetry.NET)

	net.WriteUInt(experimentId, 16)
	net.WriteString(answer)

	net.SendToServer()
end

