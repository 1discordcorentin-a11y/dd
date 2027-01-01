-- oink.industries
-- lua source: addons/lp_presse/lua/autorun/lp_presse_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_presse 1.0.4 (05/12/2026) — métier Journaliste et média « Liberty Info »

    - Caméra d'épaule : direct regardé dans l'appli Liberty Info du téléphone (ou !presse), en petit ou en plein écran
      (image + voix du journaliste et des personnes proches de la caméra ou du micro). Pas de télé (1.0.1).
    - Micro : la voix de celui qui le tient et des personnes à côté passe dans le direct.
    - Carte de presse (comme la carte d'identité).
    - Articles (publiés directement, retirables par le staff), flash info (bandeau pour tous), publication sur Discord.
    - Sujets à couvrir : signalements 17 / 18 et activités illégales, 2 min après la police ; prime si on les filme.
    - Paie : salaire DarkRP + primes de sujets, d'audience et de lecture, plafonnées à l'heure.

    Dépendances : DarkRP, lp_core (base). Facultatives : lp_telephone (appli), lp_hud (bandeaux), ULX (droit
    « lp_presse_gerer »), lp_personnages (auteur = personnage). Pack de contenu « Liberty Paris - Presse » (modèles).
---------------------------------------------------------------------------]]
LPPresse = LPPresse or {}
LPPresse.Version = "1.0.4"

local base = "lp_presse/"
local partages = { "sh_config.lua", "sh_presse.lua" }
local clients = { "cl_base.lua", "cl_direct.lua", "cl_redaction.lua", "cl_appli.lua" }
for _, f in ipairs(partages) do AddCSLuaFile(base .. f) end
for _, f in ipairs(clients) do AddCSLuaFile(base .. f) end
for _, f in ipairs(partages) do include(base .. f) end

if SERVER then
    if file.Exists(base .. "sv_config.lua", "LUA") then include(base .. "sv_config.lua") end   -- webhook Discord (jamais envoyé aux joueurs)
    for _, f in ipairs({ "sv_donnees.lua", "sv_redaction.lua", "sv_direct.lua", "sv_sujets.lua", "sv_staff.lua" }) do
        include(base .. f)
    end
else
    for _, f in ipairs(clients) do include(base .. f) end
end

