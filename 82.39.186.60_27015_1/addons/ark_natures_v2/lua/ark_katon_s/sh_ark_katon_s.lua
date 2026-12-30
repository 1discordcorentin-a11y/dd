-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_s/sh_ark_katon_s.lua
-- ark_katon_s : Katon rang S « Destruction suprême » (kit de Toshi du 10/12/2026). Mis en ligne le 13/12 a la demande de
-- Slayn, avant que Toshi l'ait fini : rendu allege (cl_destruction.lua), geometrie et deroule du kit gardes.
-- Il ne remplace aucun fichier ni aucun nom du kit Katon du 03/12 (ark_katon_kt).
--
-- Arkaia (natures V2, 12/12/2026) : rang S du Katon, `nv2_katon_destruction`. Il n'est plus dans autorun/ : le socle
-- (autorun/!sh_ark_natures_v2.lua, N.KITS.Katon) le charge en modes 1 et 2, puis ark_nv2/raccords/sv_katon_destruction.lua
-- le branche sur la barre de combat (niveau, valeurs de l'arbre et du panel, chakra, recharge, cibles, degats).
--   · INTERRUPTEUR `ark_katon_s_actif` : 1 par defaut (coupe-circuit : 0 = lancer refuse, sorts en cours arretes) ;
--   · `ark_katon_s_mal` retiree : les degats sont ceux de l'arbre (le kit n'en faisait aucun par defaut) ;
--   · commande d'essai `ark_katon_s_lancer` retiree : la barre est la seule porte d'entree.
--   code : ARK_KATON_S.Lancer(joueur, niveau, gratuit) -> true, ou false + motif

AddCSLuaFile("ark_katon_s/sh_destruction.lua")
AddCSLuaFile("ark_katon_s/cl_ecran.lua")
AddCSLuaFile("ark_katon_s/cl_destruction.lua")
ARK_KATON_S = ARK_KATON_S or {}
-- jamais archivee : une valeur d'essai ne reste pas dans la configuration d'un serveur
CreateConVar("ark_katon_s_actif", "1", { FCVAR_REPLICATED }, "Katon S Destruction suprême : 1 = lançable (défaut), 0 = coupé. Remis à 0, les sorts en cours s'arrêtent.")
include("ark_katon_s/sh_destruction.lua")
if CLIENT then
    include("ark_katon_s/cl_ecran.lua")
    include("ark_katon_s/cl_destruction.lua")
end

