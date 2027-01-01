-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_logo.lua
--[[-------------------------------------------------------------------------
    LP HUD : images du logo intégrées (client)
    Les PNG de materials/lp_hud/ n'arrivent chez les joueurs que si le serveur les envoie (FastDL /
    sv_downloadurl) ou si elles sont dans un pack Workshop. Sinon, ce fichier (envoyé comme tout le Lua)
    les écrit une fois dans data/lp_hud/ et le jeu les charge de là. Généré à partir des PNG, ne pas éditer.
---------------------------------------------------------------------------]]
-- Les images sont dans cl_logo_donnees1.lua et cl_logo_donnees2.lua : un fichier Lua envoyé aux joueurs
-- ne doit pas dépasser 64 Ko, sinon le jeu ne le charge pas (« File not found or is empty »).
local DONNEES = LPHud.LogoDonnees or {}

-- Material du logo : d'abord materials/lp_hud/<nom>.png, sinon la copie écrite dans data/
local cache = {}
LPHud.LogoSource = LPHud.LogoSource or {}     -- d'où vient chaque image (pour lp_hud_diag)
function LPHud.MatLogo(nom)
    if cache[nom] then return cache[nom] end
    local m = Material("lp_hud/" .. nom .. ".png", "smooth mips")
    if m and not m:IsError() then cache[nom] = m LPHud.LogoSource[nom] = "materials/lp_hud" return m end
    local b64 = DONNEES[nom]
    if not b64 then LPHud.LogoSource[nom] = "introuvable" return m end
    local brut = util.Base64Decode(b64)
    if not brut or #brut == 0 then LPHud.LogoSource[nom] = "décodage impossible" return m end
    local chemin = "lp_hud/logo_" .. nom .. ".png"
    if not file.Exists(chemin, "DATA") or file.Size(chemin, "DATA") ~= #brut then
        file.CreateDir("lp_hud")
        file.Write(chemin, brut)
    end
    m = Material("../data/" .. chemin, "smooth mips")
    LPHud.LogoSource[nom] = "data (../data/)"
    if m:IsError() then
        m = Material("data/" .. chemin, "smooth mips")
        LPHud.LogoSource[nom] = m:IsError() and ("ERREUR (fichier data : " .. file.Size(chemin, "DATA") .. " octets)") or "data (data/)"
    end
    cache[nom] = m
    return m
end

-- diagnostic : version, origine de chaque image du logo, état de l'intro
concommand.Add("lp_hud_diag", function()
    print("[LP HUD] version " .. tostring(LPHud.Version))
    for _, nom in ipairs({ "embleme", "embleme_eclat", "embleme_halo", "embleme_or", "embleme_or_halo", "texte", "texte_eclat" }) do
        LPHud.MatLogo(nom)
        print(string.format("  %-16s %s", nom, tostring(LPHud.LogoSource[nom])))
    end
    local F4 = LPHud.F4 or {}
    print("  intro : mode " .. tostring(LPHud.Config.F4.Intro) .. ", déjà vue cette session : " .. tostring(F4.introVue == true))
end)

