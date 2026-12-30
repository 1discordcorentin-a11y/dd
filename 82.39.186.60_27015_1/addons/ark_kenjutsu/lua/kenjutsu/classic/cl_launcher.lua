-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_launcher.lua
-- L'ESPACE DE LA FRAPPE ASCENDANTE, DIT AU SERVEUR.
--
--  La poursuite se demande en appuyant sur saut pendant la frappe. Mais la
--  touche ne survit pas toujours au trajet : le blocage global d'actions, les
--  controles et le saut double retirent IN_JUMP de la commande avant qu'elle
--  ne parte, et le serveur ne voyait rien — « des fois on ne peut pas le
--  rejoindre en l'air », 18 septembre 2026.
--
--  Ici on lit la touche a la source, chez le joueur, et on le dit UNE FOIS par
--  frappe. Le serveur lit toujours la commande de son cote : les deux chemins
--  se doublent, le premier arrive gagne.
if not CLIENT then return end
local K=ARK_KEN_CLASSIC
local demande=false
hook.Add("Think","ArkaiaKenClassicLauncherChase",function()
    local p=LocalPlayer()
    if not IsValid(p) or not p:GetNWBool("ArkClassicLauncher",false) then demande=false;return end
    if demande or not input.IsKeyDown(KEY_SPACE) then return end
    demande=true
    net.Start("arkaia_ken_classic_poursuite");net.SendToServer()
end)

