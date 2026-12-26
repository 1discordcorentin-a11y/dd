-- oink.industries
-- lua source: addons/lbdh_staff_ranks/lua/autorun/lbdh_staff_noclip.lua
--[[---------------------------------------------------------------------------
    LBDH — « Fly » : la touche noclip suit la permission SAM `noclip`
    ---------------------------------------------------------------------------
    SAM accorde bien la permission `noclip`, mais elle ne gouverne que la
    commande !noclip. La TOUCHE passe par deux autres addons :

    1. FAdmin (DarkRP), qui a son propre jeu de privilèges : sans le privilège
       « Noclip », il refuse, et il le réserve par défaut aux admins. Or la
       branche animation et le spectateur héritent de `user` (signalé le
       08/10). On répond à FAdmin par SON point d'extension, `FAdmin_CanTarget`,
       et pour ce seul privilège. Son garde-fou suivant reste en place : il
       interroge ensuite les autres hooks PlayerNoClip et refuse si l'un d'eux
       dit non. Un hook PlayerNoClip qui rendrait `true` ici couperait la
       chaîne et ferait voler un blessé à terre ou un joueur en prison.

    2. Improved Admin System (ForceNoClip) : hors mode admin, il refuse le
       noclip à tout grade absent de sa liste blanche. Les animateurs n'ont
       pas de mode admin : la branche animation et le spectateur sont donc
       dans cette liste (ipr_admin_system_configuration/sv_config/
       sv_permissions.lua). C'est ce second verrou qui les gardait au sol
       après le correctif du 08/10.

    Fichier PARTAGÉ : PlayerNoClip est prédit, le client le rejoue pour le
    joueur local. Sans ce hook côté client, FAdmin y répond non et le client
    contredit le serveur.
-----------------------------------------------------------------------------]]

if SERVER then AddCSLuaFile() end

hook.Add("FAdmin_CanTarget", "LBDH.StaffRanks.Noclip", function(ply, priv)
    if priv ~= "Noclip" then return end
    if not IsValid(ply) or not isfunction(ply.HasPermission) then return end
    if ply:HasPermission("noclip") then return true end
end)

