-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_tom_cw_sb_scope.lua
if not ATTACHMENT then ATTACHMENT={} end
ATTACHMENT.Base="ins2_scope_base"
ATTACHMENT.Name="SB Scope (Tom CW)"
ATTACHMENT.ShortName="SB Scope"
ATTACHMENT.Icon="entities/tom_tfa_icons/tom_cw_sb_scope.png"
ATTACHMENT.Description={TFA.AttachmentColors["="],"Optique originale Tom adaptee a TFA"}
ATTACHMENT.WeaponTable={
 VElements={["tom_cw_sb_scope"]={active=true}}, WElements={["tom_cw_sb_scope"]={active=true}},
 INS2_SightVElement="tom_cw_sb_scope",
 Secondary={ScopeZoom=8}, IronViewModelFOV=50, INS2_SightSuffix="tom_cw_sb_scope",
}
if not TFA_ATTACHMENT_ISUPDATING then TFAUpdateAttachments() end

