-- oink.industries
-- lua source: addons/marnal_armes/lua/autorun/marnal_gestures.lua
if SERVER then AddCSLuaFile() return end
-- Pause temporaire des gestes. Retirer aussi les anciens rappels si le client les a déjà chargés.
if MarnalResetGestures then MarnalResetGestures() end
for _,event in ipairs({"Think","UpdateAnimation","PostPlayerDraw","EntityRemoved","PreCleanupMap"}) do
    hook.Remove(event,"MarnalGestures")
end
hook.Remove("PostRender","MarnalShoulder")
hook.Remove("PostPlayerDraw","ParadoxMRP:RadioInHand")
hook.Remove("UpdateAnimation","ParadoxMRP:RadioPose")
hook.Remove("EntityRemoved","ParadoxMRP:RadioPose")
MarnalResetGestures, MarnalLeftBusy, MarnalWearsVest = nil, nil, nil
MarnalPDAView, MarnalRadioProgress, MarnalShoulderActive = nil, nil, nil

