-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/sh_genjutsu_visions.lua
-- ============================================================================
--  GENJUTSU (sub_genjutsu) : UNE TECHNIQUE, UNE VISION PAR CLAN. 17/12/2026.
-- ----------------------------------------------------------------------------
--  Le sort est le meme pour tous ; seul le monde que voient la cible et le lanceur change, d'apres le clan du LANCEUR. C'est le serveur
--  qui choisit et l'annonce a la cible ; un client ne demande jamais une vision.
--
--  Un clan de plus : une ligne dans G.PAR_CLAN (et dans G.VISIONS si la vision est nouvelle, TOUJOURS A LA FIN : le
--  rang dans la liste est le numero qui voyage sur le reseau).
--
--  Logique : autorun/server/sub_genjutsu.lua. Rendu : autorun/client/cl_sub_genjutsu.lua et subjutsu/cl_genjutsu_*.lua.
-- ============================================================================

ARK_GENJUTSU = ARK_GENJUTSU or {}
local G = ARK_GENJUTSU

G.JUTSU = "sub_genjutsu"
G.NET = "Ark_Genjutsu_Net"

--- Secondes que met le monde reel a revenir quand l'illusion se leve en douceur (duree lue par les shaders et les sons).
G.RETRAIT = 3.70

G.VISIONS = {"firmament", "uchiha", "mugen", "yamanaka", "hozuki", "chinoike", "aburame"}
G.NUMERO = {}
for i, nom in ipairs(G.VISIONS) do G.NUMERO[nom] = i end

--- La vision de ceux qui n'ont pas de vision de clan (autres clans, sans-clan) : aucun signe de clan.
G.NEUTRE = "firmament"

-- Cles en minuscules : le clan tel qu'il est ecrit en base, passe par string.lower.
G.PAR_CLAN = {
    uchiha = "uchiha",
    mugen = "mugen",
    yamanaka = "yamanaka",
    hozuki = "hozuki",
    chinoike = "chinoike",
    aburame = "aburame",
}

function G.VisionDe(clan)
    return isstring(clan) and G.PAR_CLAN[string.lower(string.Trim(clan))] or G.NEUTRE
end

