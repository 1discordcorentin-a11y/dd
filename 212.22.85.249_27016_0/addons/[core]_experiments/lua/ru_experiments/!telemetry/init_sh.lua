-- oink.industries
-- lua source: addons/[core]_experiments/lua/ru_experiments/!telemetry/init_sh.lua
---@class RuTelemetry
RuTelemetry = {}

---@type string
RuTelemetry.NET = "RuTelemetry"

---@type string
RuTelemetry.HOOK_ASK = "RuTelemetry_Ask"

if SERVER then
	util.AddNetworkString(RuTelemetry.NET)
end

---@alias RuTelemetry.Answer { [1]: string, [2]: string } # { label shown to the player, value sent back }

---@alias RuTelemetry.Change { [1]: "+"|"-"|"="|"#"|"//", [2]: string } # { sign, description of the change }

---@class RuTelemetry.Question
---@field topic string # What is being asked
---@field answers RuTelemetry.Answer[] # Answers the player may pick from
---@field changes RuTelemetry.Change[] # Changes the experiment introduced, shown before answering

---@type { [integer]: RuTelemetry.Question }
RuTelemetry.questions = {}

do
	CLib.Require("vgui/lego")

	CLib.IncludeWildcard("vgui/*", { defaultIncluder = CLib.IncludeClient })
end

