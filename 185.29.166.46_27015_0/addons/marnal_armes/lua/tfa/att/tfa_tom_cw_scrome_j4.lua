-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_tom_cw_scrome_j4.lua
if not ATTACHMENT then ATTACHMENT={} end
ATTACHMENT.Base="ins2_scope_base"
ATTACHMENT.Name="SCROME J4 (Tom CW)"
ATTACHMENT.ShortName="SCROME J4"
ATTACHMENT.Icon="entities/tom_tfa_icons/tom_cw_scrome_j4.png"
ATTACHMENT.Description={TFA.AttachmentColors["="],"Optique originale Tom adaptee a TFA"}
ATTACHMENT.WeaponTable={
 VElements={["tom_cw_scrome_j4"]={active=true}}, WElements={["tom_cw_scrome_j4"]={active=true}},
 INS2_SightVElement="tom_cw_scrome_j4",
 Secondary={ScopeZoom=6}, IronViewModelFOV=50, INS2_SightSuffix="tom_cw_scrome_j4",
}
if not TFA_ATTACHMENT_ISUPDATING then TFAUpdateAttachments() end

