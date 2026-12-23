-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/register_scene.lua

SlownLS.ATM.Scenes = {}

function SlownLS.ATM:RegisterScene(tbl, strName)
    self.Scenes[strName] = tbl 
end
