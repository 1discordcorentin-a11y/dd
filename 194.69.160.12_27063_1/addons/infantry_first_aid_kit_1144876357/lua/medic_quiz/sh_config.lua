-- oink.industries
-- lua source: addons/infantry_first_aid_kit_1144876357/lua/medic_quiz/sh_config.lua
MedicQuiz = MedicQuiz or {}
MedicQuiz.Config = {}

-- [[ CONFIGURATION ]] --
MedicQuiz.Config.TimeLimit = 30 			-- Time to answer (Seconds)
MedicQuiz.Config.HealBandage = 30       -- PV Bandage (Primary)
MedicQuiz.Config.HealGaze = 40          -- PV Gaze/Sulfamide (Secondary)
MedicQuiz.Config.HealSuture = 75        -- PV Suture (Secondary 2)
MedicQuiz.Config.HealFail = 5			-- Health gained on fail
MedicQuiz.Config.Cooldown = 5				-- Cooldown between heals

-- Minigame Triggers (Chance %) and Action Duration
MedicQuiz.Config.BandageProps = {Chance = 0, Time = 3}
MedicQuiz.Config.GazeProps = {Chance = 30, Time = 5}
MedicQuiz.Config.SutureProps = {Chance = 100, Time = 7}
MedicQuiz.Config.DamageFail = math.random(1, 5)
-- Game Type Selection
-- 1 = Medical Quiz (Answer Questions)
-- 2 = Medical Procedure (Order Steps Logic Game)
MedicQuiz.Config.GameType = 1
