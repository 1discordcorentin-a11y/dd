-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/trainer_customs.lua
local function answerCustomModel(bUseCustom)
	net.Start("Aeris:CharacterCreator:AnswerCustomModel")
	net.WriteBool(bUseCustom)
	net.SendToServer()
end

net.Receive("Aeris:CharacterCreator:AskCustomModel", function()
	Aeris.Modals:CreateModal({
		title = "Modèle personnalisé",
		content = "Utiliser votre modèle personnalisé sur ce personnage ?",
		type = "two-choices",
		confirm = "Oui",
		second_choice_text = "Non",
		callback = function()
			answerCustomModel(true)
		end,
		second_choice_callback = function()
			answerCustomModel(false)
		end
	})
end)

