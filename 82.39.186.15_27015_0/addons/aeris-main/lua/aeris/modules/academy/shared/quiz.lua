-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/shared/quiz.lua
Aeris.Academy.QUIZ_NONE = 0
Aeris.Academy.QUIZ_QUESTION = 1
Aeris.Academy.QUIZ_REVEAL = 2
Aeris.Academy.QUIZ_RESULTS = 3

function Aeris.Academy:IsInClass(pPlayer, eBoard)
	return pPlayer:Alive()
		and not self:IsTeacher(pPlayer)
		and pPlayer:GetPos():Distance(eBoard:GetPos()) < self.Config.ClassDistance
end

