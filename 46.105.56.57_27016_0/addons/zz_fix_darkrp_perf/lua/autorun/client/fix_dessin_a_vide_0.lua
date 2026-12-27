-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/client/fix_dessin_a_vide.lua
--[[
    SUNSET PERF 22/12/2026 : les redessins a vide des joueurs ne lancent plus les hooks de dessin.

    Un objet qui suit les os d'un joueur (arme en main, viseur, silencieux, laser, chapeau...) demande au moteur, a CHAQUE
    fois qu'il est dessine, de recalculer les os de ce joueur. Le moteur appelle pour ca ply:DrawModel(0) : rien n'est affiche,
    mais PrePlayerDraw et PostPlayerDraw partent quand meme. Une arme avec 5 accessoires relancait donc 6 fois de suite les 25
    hooks de dessin des joueurs (villa, casino, hotel, gang, boutique, bonnet, sac, purge, zone GF...), et les accessoires de la
    boutique etaient redessines a chaque fois. Mesure sur la prod le 21/12 : 18 appels par image, 70 us l'appel, 1,3 ms par image.

    Ici, pendant un redessin a vide (flags = 0), les autres hooks ne sont plus appeles. Exception : un joueur qui n'a pas ete
    affiche pour de vrai a l'image d'avant ou a celle-ci (hors champ, ou cache par un hook qui rend true). Pour lui rien ne
    change, tous les hooks tournent : une arme reste donc cachee avec son porteur.
    Verifie en jeu (arx160 et 6 pieces) : image identique au pixel pres.

    Pour couper : sunset_dessin_a_vide 0
]]
local FrameNumber = FrameNumber
local cv = CreateClientConVar("sunset_dessin_a_vide", "1", false, false, "1 = les redessins a vide des joueurs ne lancent plus les hooks de dessin")
local actif = cv:GetBool()
cvars.AddChangeCallback("sunset_dessin_a_vide", function(_, _, v) actif = tobool(v) end, "sunset_dessin_a_vide")

local tVu = setmetatable({}, { __mode = "k" }) -- joueur -> derniere image ou il a ete affiche pour de vrai
local bSaute = false

hook.Add("PrePlayerDraw", "SunsetPerf.DessinAVide", function(ply, flags)
    if flags ~= 0 or not actif then return end
    local n = tVu[ply]
    if n and FrameNumber() - n < 2 then
        bSaute = true
        return false -- false : le moteur continue normalement, seuls les autres hooks sont sautes
    end
end, HOOK_HIGH or -1)

hook.Add("PostPlayerDraw", "SunsetPerf.DessinAVide", function(ply, flags)
    if flags ~= 0 then
        tVu[ply] = FrameNumber() -- jamais appele pour un joueur cache par PrePlayerDraw
    elseif bSaute then
        bSaute = false
        return false
    end
end, HOOK_HIGH or -1)

