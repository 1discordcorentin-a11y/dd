-- oink.industries
-- lua source: addons/lp_armes/lua/lp_armes/cl_hitmarker.lua
--[[-------------------------------------------------------------------------
    lp_armes 1.1.2 : hitmarker discret (client)
    Petite croix fine autour du centre de l'écran à chaque touche (blanche, rouge pâle si la cible tombe), qui
    s'efface en 0,15 s, + clic très léger. 8 lignes de 1 px, rien n'est dessiné hors d'une touche.
    Réglages du joueur (console) : lp_hitmarker 0/1 (affichage), lp_hitmarker_son 0/1 (son).
---------------------------------------------------------------------------]]
local cfg = LPArmes.Hitmarker
local cvAff = CreateClientConVar("lp_hitmarker", "1", true, false, "Afficher le hitmarker (0 / 1)")
local cvSon = CreateClientConVar("lp_hitmarker_son", "1", true, false, "Son du hitmarker (0 / 1)")

local debut, mort = 0, false
local SON = "lp_armes/hitmarker.wav"
local sonPresent

net.Receive("LPArmes.Touche", function()
    local d = net.ReadUInt(2)
    debut, mort = RealTime(), bit.band(d, 2) ~= 0
    if not cvSon:GetBool() then return end
    if sonPresent == nil then sonPresent = file.Exists("sound/" .. SON, "GAME") end
    local moi = LocalPlayer()
    if sonPresent and IsValid(moi) then
        moi:EmitSound(SON, 75, 100, cfg.Volume, CHAN_STATIC)
    else
        surface.PlaySound(cfg.SonSecours)
    end
end)

local SetDrawColor, DrawLine = surface.SetDrawColor, surface.DrawLine

hook.Add("HUDPaint", "LPArmes.Hitmarker", function()
    if debut == 0 then return end
    local t = RealTime() - debut
    if t > cfg.Duree then debut = 0 return end
    if not cvAff:GetBool() then return end
    local k = ScrH() / 1080
    local a = cfg.Alpha * (1 - t / cfg.Duree)
    local e, l = cfg.Ecart * k, (cfg.Ecart + cfg.Longueur) * k
    local cx, cy = math.floor(ScrW() / 2), math.floor(ScrH() / 2)
    local c = mort and cfg.CouleurMort or cfg.Couleur
    for passe = 1, 2 do
        local o = passe == 1 and 1 or 0
        if passe == 1 then SetDrawColor(0, 0, 0, a * 0.5) else SetDrawColor(c.r, c.g, c.b, a) end
        DrawLine(cx - e + o, cy - e + o, cx - l + o, cy - l + o)
        DrawLine(cx + e + o, cy - e + o, cx + l + o, cy - l + o)
        DrawLine(cx - e + o, cy + e + o, cx - l + o, cy + l + o)
        DrawLine(cx + e + o, cy + e + o, cx + l + o, cy + l + o)
    end
end)

