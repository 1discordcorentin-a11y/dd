-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa_tom/grips.lua
if SERVER then AddCSLuaFile() end
-- Native Tom sequence names differ from the stock INS2 grip attachment.
local cls=SWEP.ClassName or ""
local model=SWEP.ViewModel or ""
local hk=model:find("/hk416/",1,true)~=nil
local felin=model:find("famas_felin",1,true)~=nil
if felin then
    -- This variant already has its authored fixed-grip pose and geometry.
    -- The CW donor's optional grip definition was commented out.
    for slot,data in pairs(SWEP.Attachments) do
        for i=#(data.atts or {}),1,-1 do if data.atts[i]=="ins2_fg_grip" then table.remove(data.atts,i) end end
        if #(data.atts or {})==0 then SWEP.Attachments[slot]=nil end
    end
    return
end
-- HK416's M203/grip slot is appended after compat.lua by the conversion.
local offered=hk
for _,data in pairs(SWEP.Attachments) do for _,id in ipairs(data.atts or {}) do if id=="ins2_fg_grip" then offered=true end end end
if not offered then return end
local previous=rawget(SWEP,"MarnalTomGripOriginals")
if not previous then
    previous={ChooseIdleAnim=rawget(SWEP,"ChooseIdleAnim"),ChooseFlatAnim=rawget(SWEP,"ChooseFlatAnim"),SetTFAAttachment=rawget(SWEP,"SetTFAAttachment")}
    SWEP.MarnalTomGripOriginals=previous
end
local function predecessor(name) return previous[name] or weapons.GetStored("tfa_gun_base")[name] end
local function choose(...)
    local names={...}
    return function(wep,old)
        for _,name in ipairs(names) do
            if wep:CheckVMSequence(name) then return {type=TFA.Enum.ANIMATION_SEQ,value=name,enabled=true},true end
        end
        return old,true
    end
end
local idle=hk and "foregrip_holster" or "foregrip_idle"
local override=SWEP.AttachmentTableOverride.ins2_fg_grip
override.Animations={
    draw=choose("foregrip_draw"),draw_first=choose("foregrip_ready","foregrip_draw"),
    draw_empty=choose("foregrip_draw_empty","foregrip_draw"),
    idle=choose(idle),idle_empty=choose("foregrip_empty_idle",idle),
    shoot1=choose("foregrip_fire"),shoot1_last=choose("foregrip_fire_last","foregrip_fire"),
    shoot1_is=choose("foregrip_iron_fire","foregrip_fire"),
    shoot1_empty=choose("foregrip_dryfire"),
    reload=choose("foregrip_reload"),reload_empty=choose("foregrip_reloadempty","foregrip_reload_empty","foregrip_reload"),
    holster=choose("foregrip_holster"),holster_empty=choose("foregrip_holster_empty","foregrip_holster"),
    rof=choose("foregrip_fireselect"),rof_is=choose("foregrip_iron_fireselect","foregrip_fireselect")
}
override.SprintAnimation={loop=choose("foregrip_sprint",idle)}
override.IronAnimation={shoot=choose("foregrip_iron_fire","foregrip_fire")}
local function frozenGripIdle(self)
    if not hk or not self:IsAttached("ins2_fg_grip") then return end
    -- CW keeps the first frame of this holster sequence as its grip idle.
    -- Slow it only for idle; actual weapon holstering keeps its native rate.
    local ok,id,kind=self:PlayAnimation({type=TFA.Enum.ANIMATION_SEQ,value=idle},nil,0.000001,false)
    return true,ok,id,kind
end
function SWEP:ChooseIdleAnim()
    if not self:GetSprinting() and not self:GetWalking() and not self:GetCustomizing() then
        local handled,ok,id,kind=frozenGripIdle(self)
        if handled then return ok,id,kind end
    end
    return predecessor("ChooseIdleAnim")(self)
end
function SWEP:ChooseFlatAnim()
    local handled,ok,id,kind=frozenGripIdle(self)
    if handled then return ok,id,kind end
    return predecessor("ChooseFlatAnim")(self)
end
function SWEP:SetTFAAttachment(cat,id,nw,force)
    local result=predecessor("SetTFAAttachment")(self,cat,id,nw,force)
    -- Stock Attach/Detach runs before BuildAttachmentCache and sees the old pose.
    -- Refresh once after the selected attachment and animation cache are ready.
    local slot=self.Attachments[cat]
    local gripSlot=slot and table.HasValue(slot.atts or {},"ins2_fg_grip")
    if result and gripSlot then
        if not self.MarnalTomGripIronSaved then
            self.MarnalTomGripIronSaved=true
            self.MarnalTomGripIronOriginal=self.IronSightHoldTypeOverride
        end
        -- The stock ADS RPG crouch pose opens the left hand and puts the
        -- vertical grip out of reach. Keep the authored SMG grasp with a grip.
        self.IronSightHoldTypeOverride=self:IsAttached("ins2_fg_grip") and "smg" or self.MarnalTomGripIronOriginal
        self.IronHoldType=nil
        self:ProcessHoldType()
    end
    if result and gripSlot and TFA.Enum.ReadyStatus[self:GetStatus()] then self:ChooseIdleAnim() end
    return result
end

