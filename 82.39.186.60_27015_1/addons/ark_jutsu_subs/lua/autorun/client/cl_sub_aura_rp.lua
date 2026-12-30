-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_sub_aura_rp.lua
-- ============================================================================
--  PRESSION DE CHAKRA (sub_aura_rp), CLIENT. 19/12/2026.
-- ----------------------------------------------------------------------------
--  Le rendu suit l'etat pose par le serveur sur chaque joueur (NW2 ArkAuraRP_T0, _Fin, _Couleur) : aucun message a
--  recevoir, aucun a envoyer. Tant que le compteur global ArkAuraRP_N vaut 0, les crochets sortent a la premiere ligne.
--  Reglages du joueur (console) : ark_aura_rp_ecran, ark_aura_rp_camera, ark_aura_rp_pression (0 a 1).
-- ============================================================================

if not CLIENT then return end

include("subjutsu/sh_aura_rp.lua")
include("subjutsu/cl_aura_rp_manteau.lua")
include("subjutsu/cl_aura_rp.lua")
include("subjutsu/cl_aura_rp_styles.lua")

