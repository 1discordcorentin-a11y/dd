-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/pvscull/sh_module.lua
--[[ Manifeste — module PVS Cull (anti-wallhack par occultation réseau).

     Empêche le serveur d'envoyer la position d'un joueur à un joueur qui n'est
     pas censé le voir. Un ESP/wallhack ne peut pas afficher ce qu'il n'a pas reçu.

     SERVEUR UNIQUEMENT, et dépendant de HolyLib (module `pvs`), lui-même
     supporté seulement en Linux 32-bit. Sans HolyLib le module se désactive
     proprement au chargement (voir sv_pvscull.lua).

     Réglages en jeu : menu -> onglet "PVS Cull" (ServerConfig "pvscull").
     Tuner à chaud est indispensable : les bonnes valeurs dépendent de la carte. ]]

MODULE.Name = "PVS Cull"
MODULE.Author = "Limule"
MODULE.Version = "1.0.0"
MODULE.Description = "Anti-wallhack : la position d'un joueur n'est pas envoyee aux clients qui ne peuvent pas le voir (occultation reseau via HolyLib)."

--[[ DESACTIVE pour cette version.

     Le code reste en place, rien n'est supprime — il suffit de repasser cette
     ligne a true pour le reactiver.

     Deux choses a savoir avant de le rallumer :

       - `holylib_networking_transmit_all_weapons 0` doit etre pose cote serveur,
         sinon l'arme reste transmise et trahit la position du porteur. C'est note
         dans l'en-tete de sv_pvscull.lua et ca n'a jamais ete applique.

       - SetPreventTransmitBulk pose un etat PERSISTANT. Couper le module en jeu
         ne retablit donc rien tout seul : il faut passer par `limulelib_pvscull 0`,
         qui restaure explicitement la transmission pour tout le monde. Desactive
         au chargement, comme ici, aucun drapeau n'est jamais pose et le probleme
         ne se presente pas. ]]--
MODULE.Enabled = false

