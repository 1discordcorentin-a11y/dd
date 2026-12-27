-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_tom_cw_aimpoint_comp_m4.lua
if not ATTACHMENT then ATTACHMENT={} end
ATTACHMENT.Base="ins2_si_base"
ATTACHMENT.Name="Aimpoint Comp M4 (Tom CW)"
ATTACHMENT.ShortName="Aimpoint Comp M4"
ATTACHMENT.Icon="entities/tom_tfa_icons/tom_cw_aimpoint_comp_m4.png"
ATTACHMENT.Description={TFA.AttachmentColors["="],"Optique originale Tom adaptee a TFA"}
ATTACHMENT.WeaponTable={
 VElements={["tom_cw_aimpoint_comp_m4"]={active=true}}, WElements={["tom_cw_aimpoint_comp_m4"]={active=true}},
 INS2_SightVElement="tom_cw_aimpoint_comp_m4",
 IronSightsPos=function(w,v) return w.IronSightsPos_tom_cw_aimpoint_comp_m4 or v end,
IronSightsAng=function(w,v) return w.IronSightsAng_tom_cw_aimpoint_comp_m4 or v end,
StencilSight=true, StencilSight_MinPercent=0, StencilSight_VElement="tom_cw_aimpoint_comp_m4",
StencilSight_UseMask=true, StencilSight_ReticleType=TFA.Enum.RETICLE_FLAT,
StencilSight_ReticleMaterial="marnal/armes/optics/0868cbf9/aimpoint_reticule_holo", StencilSight_ReticleSize=40,
StencilSight_ScaleReticleByProgress=false, StencilSight_PositionType=TFA.Enum.SIGHTSPOS_BONE,
StencilSight_ReticleBone="A_RenderReticle", StencilSight_ReticleOffsetPos=Vector(0,0,0),
StencilSight_ReticleOffsetAng=Angle(0,0,-90), Secondary={IronFOV=65}, IronViewModelFOV=50,
}
if SERVER then AddCSLuaFile("tfa_tom/reticles.lua") else include("tfa_tom/reticles.lua") end
function ATTACHMENT:PreDrawStencilSight(wep,vm,ply,element,flags)
 return TFA_TOM_DrawCWReticle(wep,element,6.0,"marnal/armes/tom_tfa/reticles/aimpoint_dot")
end
if not TFA_ATTACHMENT_ISUPDATING then TFAUpdateAttachments() end

