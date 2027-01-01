-- oink.industries
-- lua source: lua/photon-v2/meta/element_dynamiclight_state.lua
if (exmeta.ReloadFile()) then return end

NAME = "PhotonElementDynamicLightState"
BASE = "PhotonElementState"

---@class PhotonElementDynamicLightState : PhotonElementState, PhotonElementDynamicLightStateProperties
local State = exmeta.New()

function State.New( self, name, data, collection )
	return PhotonElementState.New( PhotonElementState, name, data, collection )
end
