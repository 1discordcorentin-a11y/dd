-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa_tom/safe.lua
-- Tom FPS safety uses TFA's interpolated low-ready transform. The donor
-- base_down/foregrip_down sequences are static poses, not transitions.
-- Switching to them instantly popped the whole skeleton on/off safety.
if SERVER then AddCSLuaFile() end
if not SWEP then return end
local originals=rawget(SWEP,"MarnalTomSafeOriginals")
if not originals then
 originals={ChooseIdleAnim=rawget(SWEP,"ChooseIdleAnim"),CycleSafety=rawget(SWEP,"CycleSafety"),CycleFireMode=rawget(SWEP,"CycleFireMode")}
 SWEP.MarnalTomSafeOriginals=originals
end
local function predecessor(name) return originals[name] or weapons.GetStored("tfa_gun_base")[name] end
function SWEP:ChooseIdleAnim(...) return predecessor("ChooseIdleAnim")(self,...) end
function SWEP:CycleSafety(...)
 local result=predecessor("CycleSafety")(self,...)
 -- Preserve the authored selector animation. TFA eases into low-ready after
 -- selection, and raises the weapon while leaving Safe. No delayed callbacks.
 self:SetNextIdleAnim(-1)
 return result
end
function SWEP:CycleFireMode(...)
 local leaving=self:IsSafety()
 local result=predecessor("CycleFireMode")(self,...)
 if leaving then self:SetNextIdleAnim(-1) end
 return result
end
SWEP.SafetyPos=Vector(0,0,-.5)
SWEP.SafetyAng=Vector(-9,0,0)

