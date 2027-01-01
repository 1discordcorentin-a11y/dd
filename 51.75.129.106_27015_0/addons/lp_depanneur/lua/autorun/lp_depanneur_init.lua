-- oink.industries
-- lua source: addons/lp_depanneur/lua/autorun/lp_depanneur_init.lua
--[[---------------------------------------------------------------------------
lp_depanneur 1.1.0 (26/12/2026) — Liberty Paris
Branche l'addon « Feu Vert » du développeur (dossier feu_vert_complet) sur le métier Dépanneur,
SANS modifier un seul de ses fichiers :
  - réserve ses outils, ses camions et son atelier au métier (ses deux réglages « Metiers ») ;
  - vend quatre équipements d'atelier au F4 du Dépanneur ;
  - pose l'équipement à plat devant le joueur et permet de le reprendre (/rangeratelier) ;
  - refuse l'apparition de son matériel par le menu Q aux non-admins ;
  - 1.1.0 : le dépanneur déplace son équipement, gravity gun en main (sv_deplacer.lua).
Remplace lp_depannage (retiré le 21/12/2026).
---------------------------------------------------------------------------]]
LPDepanneur = LPDepanneur or {}
LPDepanneur.Version = "1.1.0"

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("lp_depanneur/sh_config.lua")
    AddCSLuaFile("lp_depanneur/sh_depanneur.lua")
end

include("lp_depanneur/sh_config.lua")
include("lp_depanneur/sh_depanneur.lua")
if SERVER then
    include("lp_depanneur/sv_depanneur.lua")
    include("lp_depanneur/sv_deplacer.lua")
end

