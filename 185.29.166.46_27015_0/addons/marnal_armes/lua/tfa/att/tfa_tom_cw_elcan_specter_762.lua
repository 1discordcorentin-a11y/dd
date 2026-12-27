-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/tfa_tom_cw_elcan_specter_762.lua
if not ATTACHMENT then ATTACHMENT={} end
ATTACHMENT.Base="ins2_scope_base"
ATTACHMENT.Name="ELCAN Specter (Tom CW)"
ATTACHMENT.ShortName="ELCAN Specter"
ATTACHMENT.Icon="entities/tom_tfa_icons/tom_cw_elcan_specter_762.png"
ATTACHMENT.Description={TFA.AttachmentColors["="],"Optique originale Tom adaptee a TFA"}
ATTACHMENT.WeaponTable={
 VElements={["tom_cw_elcan_specter_762"]={active=true}}, WElements={["tom_cw_elcan_specter_762"]={active=true}},
 INS2_SightVElement="tom_cw_elcan_specter_762",
 Secondary={ScopeZoom=4}, IronViewModelFOV=50, INS2_SightSuffix="tom_cw_elcan_specter_762",
}
if not TFA_ATTACHMENT_ISUPDATING then TFAUpdateAttachments() end

