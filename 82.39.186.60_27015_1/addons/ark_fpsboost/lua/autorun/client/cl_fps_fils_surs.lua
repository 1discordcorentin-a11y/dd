-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_fps_fils_surs.lua
-- Deux reglages du moteur toujours a 0, chez tout le monde et dans tous les modes : sinon le jeu plante.
--
-- Le Lua du client ne supporte qu'un fil a la fois. Ces deux reglages font calculer les corps par plusieurs fils, et
-- chaque corps appelle nos rappels BuildBonePositions, sans aucun controle du moteur. Pendant ce temps, le fil
-- principal est lui aussi dans le Lua (TestCollision du dome Doton, touche par une particule). Memoire ecrasee,
-- erreurs absurdes (« attempt to call a userdata value »), puis plantage. Le jeu previent dans la console du joueur :
-- « Entity Lua table accessed in a thread! Probably will crash soon! ».
--
-- Lu dans un fichier de plantage du 13/12/2026 : le fil principal et un fil de travail y sont dans lua_shared.dll au
-- meme instant, tous les deux venus de la mise a jour des particules. A 0, le moteur fait le meme travail, dans
-- l'ordre, sur le fil principal.
--
--  r_threaded_particles   : vaut 1 d'origine dans le moteur, donc a eteindre meme chez qui n'a rien choisi.
--  cl_threaded_bone_setup : vaut 0 d'origine ; un autoexec peut l'avoir allume.
--
-- Rien a voir avec gmod_mcore_test ni mat_queue_mode (le vrai gain de FPS), qui ne sont pas touches.
-- Ne jamais remettre ces deux-la a 1, ni les rendre reglables.

if SERVER then return end

local A_ZERO = { "r_threaded_particles", "cl_threaded_bone_setup" }

local function Poser()
    for _, nom in ipairs(A_ZERO) do
        local cv = GetConVar(nom)
        if cv and cv:GetInt() ~= 0 then RunConsoleCommand(nom, "0") end
    end
end

Poser()
-- un autoexec ou la console peut les rallumer en cours de partie
timer.Create("ARK_FPS_FilsSurs", 10, 0, Poser)

