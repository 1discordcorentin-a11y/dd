-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_tom_cw_elcan_dfov_156.lua
if not ATTACHMENT then ATTACHMENT={} end
ATTACHMENT.Base="ins2_scope_base"
ATTACHMENT.Name="ELCAN DFOV 156 (Tom CW)"
ATTACHMENT.ShortName="ELCAN DFOV 156"
ATTACHMENT.Icon="entities/tom_tfa_icons/tom_cw_elcan_dfov_156.png"
ATTACHMENT.Description={TFA.AttachmentColors["="],"Optique originale Tom adaptee a TFA"}
ATTACHMENT.WeaponTable={
 VElements={["tom_cw_elcan_dfov_156"]={active=true}}, WElements={["tom_cw_elcan_dfov_156"]={active=true}},
 INS2_SightVElement="tom_cw_elcan_dfov_156",
 Secondary={ScopeZoom=6}, IronViewModelFOV=50, INS2_SightSuffix="tom_cw_elcan_dfov_156",
}
if not TFA_ATTACHMENT_ISUPDATING then TFAUpdateAttachments() end

