-- oink.industries
-- lua source: addons/lbdh_fpsbooster_patch/lua/autorun/client/lbdh_fpsbooster_skybox.lua
--[[----------------------------------------------------------------------------
    LBDH — FPS Booster (GmodAdminSuite) : plus d'option « Desactiver Skybox »
    ----------------------------------------------------------------------------
    Le module fpsbooster de GAS (Workshop 1595332211) ouvre une fenetre a chaque
    connexion et y REAPPLIQUE les options cochees un jour, gardees dans les
    cookies du client (communs a tous les serveurs GAS). « Desactiver Skybox »
    tape r_3dsky 0 : un joueur qui l'a cochee une fois perd la 3D skybox de la
    map a chaque connexion (Coutances : champs, haies et fermes a l'horizon).
    r_3dsky n'est pas archivee, d'ou « ca marche en solo, pas sur le serveur ».

    Cote client, avant que la fenetre ne s'ouvre :
      - l'option est decochee et r_3dsky remis a 1 chez ceux qui l'avaient ;
      - l'option est retiree du menu des que le module est charge.
    Le reste du FPS Booster ne change pas. Un r_3dsky 0 tape a la main en
    console n'est pas touche.
------------------------------------------------------------------------------]]

local COOKIE = "gmodadminsuite:FPSBooster:disable_skybox"

-- GAS ne lit ses cookies qu'a l'ouverture de la fenetre, bien apres l'autorun.
if cookie.GetNumber(COOKIE, 0) == 1 then
    cookie.Set(COOKIE, 0)
    RunConsoleCommand("r_3dsky", "1")
end

local function RetirerOption()
    local fps = GAS and GAS.FPSBooster
    if not fps or not istable(fps.Optimizations) then return end

    local retiree = false
    for i = #fps.Optimizations, 1, -1 do
        if fps.Optimizations[i].name == "disable_skybox" then
            table.remove(fps.Optimizations, i)
            retiree = true
        end
    end

    -- Le module ouvre sa fenetre de connexion en se chargeant : on la
    -- reconstruit sans l'option (OpenMenu ferme l'ancienne).
    if retiree and IsValid(fps.Menu) and isfunction(fps.OpenMenu) then
        fps:OpenMenu(true)
    end
end

-- Le module se charge apres InitPostEntity, sur reponse du serveur. Ce hook peut
-- passer avant celui de GAS, qui cree GAS.FPSBooster : on attend une frame.
hook.Add("gmodadminsuite:LoadModule:fpsbooster", "lbdh_fpsbooster_skybox", function()
    timer.Simple(0, RetirerOption)
end)

-- Rechargement a chaud : le module est peut-etre deja charge.
RetirerOption()

