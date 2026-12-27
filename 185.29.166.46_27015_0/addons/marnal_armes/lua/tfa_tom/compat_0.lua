-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa_tom/compat.lua
-- Server: this code runs for every weapon on every tick, and no two weapon tables look the same to LuaJIT. It compiled one
-- version after another until its code cache (shared with all the other addons) was full, dropped everything and started
-- again, several times a second: that alone cost more than the code itself. Interpreted, the cost is lower and never moves.
if SERVER then jit.off(true, true) end

if SERVER then AddCSLuaFile() end
if SERVER then AddCSLuaFile("tfa_tom/optics.lua") end
include("tfa_tom/optics.lua")
-- Weapon-local overrides: leave the installed TFA/INS2/Yanky's bases unchanged.
SWEP.AttachmentTableOverride = {}
local function sequence(name) return {type=TFA.Enum.ANIMATION_SEQ, value=name} end
local function fallback(wanted, fallbackName)
    return function(wep, val)
        return sequence(wep:CheckVMSequence(wanted) and wanted or fallbackName), true
    end
end
SWEP.AttachmentTableOverride.ins2_fg_grip = {Animations = {
    draw_empty=fallback("foregrip_draw_empty","foregrip_draw"),
    shoot1_last=fallback("foregrip_fire_last","foregrip_fire"),
    idle_empty=fallback("foregrip_empty_idle","foregrip_idle"),
    holster_empty=fallback("foregrip_holster_empty","foregrip_holster")
}}
for _,slot in pairs(SWEP.Attachments) do
    for _,id in ipairs(slot.atts) do
        local override = SWEP.AttachmentTableOverride[id] or {}
        SWEP.AttachmentTableOverride[id] = override
        local worldKey=({ins2_eft_aac="suppressor_aac",ins2_eft_osprey="suppressor_osprey",
            ins2_eft_lastac2="flashlight_lastac",ins2_laser_anpeq15_black="laser_anpeq15_black",
            ins2_laser_anpeq15_tan="laser_anpeq15_tan",ins2_laser_flashlight_x400="laser_x400"})[id]
        if worldKey and SWEP.WElements[worldKey] then
            local standard=worldKey:find("suppressor",1,true) and "suppressor" or worldKey:find("flashlight",1,true) and "flashlight" or "laser"
            override.WElements=override.WElements or {}
            override.WElements[standard]={active=false}
            override.WElements[worldKey]={active=true}
        end
        if id:find("ins2_si_",1,true) or id=="ins2_eft_rmr" or id:find("tfa_tom_cw_",1,true) then
            override.VElements = override.VElements or {}
            override.WElements = override.WElements or {}
            for name in pairs(SWEP.VElements) do
                if name:find("optic_iron",1,true) then
                    override.VElements[name]={active=false}
                end
            end
            for name in pairs(SWEP.WElements) do
                if name:find("optic_iron",1,true) then override.WElements[name]={active=false} end
            end
        end
        local laser = ({ins2_ub_laser="laser",ins2_laser_anpeq15_black="laser_anpeq15_black",ins2_laser_anpeq15_tan="laser_anpeq15_tan",ins2_laser_flashlight_x400="laser_x400"})[id]
        local light = ({ins2_ub_flashlight="flashlight",ins2_eft_lastac2="flashlight_lastac",ins2_laser_anpeq15_black="laser_anpeq15_black",ins2_laser_anpeq15_tan="laser_anpeq15_tan",ins2_laser_flashlight_x400="laser_x400"})[id]
        if laser then
            override.LaserSight_VElement=laser
            override.LaserSightAttachmentName="Laser"
        end
        if light then
            override.Flashlight_VElement=light
            override.FlashlightAttachmentName="Laser"
        end
    end
end

-- The RMR was mounted back to front (glass towards the shooter): its dot, only visible from behind, was never drawn.
for _, elements in ipairs({SWEP.VElements, SWEP.WElements}) do
    local rmr = elements.sight_rmr
    if rmr then
        local ang = Angle(-rmr.angle.p, rmr.angle.y, rmr.angle.r)
        ang:RotateAroundAxis(ang:Up(), 180)
        rmr.angle = Angle(-ang.p, ang.y, ang.r)
    end
end

-- Same dot as every other weapon with this sight. Drawn only when aiming: nothing to pay for the rest of the time.
local dot = SWEP.VElements.sight_rmr and TFA.EFTC and TFA.EFTC.GetHoloSightReticle and TFA.EFTC.GetHoloSightReticle("sight_rmr")
if dot then
    local draw = dot.draw_func_outer
    dot.draw_func_outer = function(wep, pos, ang, size)
        if (wep.IronSightsProgress or 0) >= 0.8 then draw(wep, pos, ang, size) end
    end
    SWEP.VElements.sight_rmr_lens = dot
end

-- The Tom models encode rails, covers and ammunition belts as bodygroups.
-- Apply them after the base's normal processing on the same entity.
-- TFA calls this from PreDrawViewModel and every DrawWorldModel; GetBodyGroups()
-- allocates a table per group, so keep the static per-model layout instead.
local BODYGROUP_KINDS={belt="belt",rail="rail",mount="rail",sight="sight",sights="sight",
    ["side covers"]="side",["lower covers"]="grip",foregrip="grip",grip="grip"}
local bodygroupLayouts={}
local GetTable=FindMetaTable("Entity").GetTable
local function bodygroupLayout(ent)
    local mdl=ent:GetModel()
    local layout=mdl and bodygroupLayouts[mdl]
    if layout and SERVER then return layout end -- models never change once loaded
    local count=ent:GetNumBodyGroups()
    if layout and layout.count==count then return layout end
    layout={count=count,ids={}}
    for _,bg in ipairs(ent:GetBodyGroups()) do
        local kind=BODYGROUP_KINDS[bg.name:lower()]
        if kind and bg.num>1 then
            layout[#layout+1]={id=bg.id,num=bg.num,kind=kind}
            layout.ids[bg.id]=true
        end
    end
    if mdl then bodygroupLayouts[mdl]=layout end
    return layout
end
-- Only write a bodygroup that changes: the entity is networked again after every write.
local GetBodygroup, EntityIsValid = FindMetaTable("Entity").GetBodygroup, FindMetaTable("Entity").IsValid
local function setBodygroup(ent,id,value)
    if GetBodygroup(ent, id) ~= value then ent:SetBodygroup(id, value) end
end
local function applyBodygroups(self,ent,sight,tactical,grip,hk417)
    if not ent or not EntityIsValid(ent) then return end
    local layout = bodygroupLayout(ent)
    for i = 1, #layout do
        local bg = layout[i]
        local kind=bg.kind
        if kind=="belt" then setBodygroup(ent,bg.id,math.Clamp(self:Clip1(),0,bg.num-1))
        elseif kind=="rail" then setBodygroup(ent,bg.id,sight and 1 or 0)
        elseif kind=="sight" then
            -- HK417's folded rear assembly still blocks a low RMR.
            -- Its third native variant is empty; the rail stays intact.
            local hidden=hk417 and bg.num>=3 and 2 or 1
            setBodygroup(ent,bg.id,sight and hidden or 0)
        elseif kind=="side" then setBodygroup(ent,bg.id,tactical and 1 or 0)
        else setBodygroup(ent,bg.id,grip and 1 or 0)
        end
    end
end
-- Server: the base leaves these to ProcessBodygroups below instead of resetting them first.
function SWEP:GetOverriddenBodygroups(ent)
    if GetTable(self).OwnerViewModel==nil then return end
    return bodygroupLayout(ent).ids
end
local base
function SWEP:ProcessBodygroups()
    if not base or CLIENT then base = weapons.GetStored("tfa_gun_base") end
    base.ProcessBodygroups(self)
    local self2=GetTable(self)
    local optics, lights = self2.Attachments[1], self2.Attachments[3]
    local sight = optics and (optics.sel or 0) > 0
    local tactical = lights and (lights.sel or 0) > 0
    local hk417 = self2.MarnalTomIsHK417
    if hk417 == nil then
        hk417 = self:GetClass() == "tfa_tom_hk417_dmr"
        self2.MarnalTomIsHK417 = hk417
    end
    local grip=not hk417 and self2.AttachmentCache and self2.AttachmentCache.ins2_fg_grip
    -- The former ipairs({self.OwnerViewModel,self}) stopped at a nil viewmodel and
    -- skipped the world model too; keep that exact behaviour.
    local vm=self2.OwnerViewModel
    if vm==nil then return end
    applyBodygroups(self,vm,sight,tactical,grip,hk417)
    applyBodygroups(self,self,sight,tactical,grip,hk417)
end

if SERVER then AddCSLuaFile("tfa_tom/safe.lua") end
include("tfa_tom/safe.lua")

if SERVER then AddCSLuaFile("tfa_tom/grips.lua") end
include("tfa_tom/grips.lua")

