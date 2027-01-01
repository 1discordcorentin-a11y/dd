-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_radar.lua
--[[-------------------------------------------------------------------------
    lp_police : radar de vitesse — affichage (client, 28/10)
    1. Jumelles laser (arme lp_radar) : cadran en bas de l'écran (dernière mesure en grand, historique),
       réticule ; en visée (clic droit) : cadre de visée et distance du point visé.
       Les mesures viennent du serveur (LPPolice.RadarMesure).
    2. Radar embarqué : agent de police en service (pas le RAID) dans un véhicule de police.
       Une mesure (une trace vers l'avant) à chaque appui sur la touche, pastille discrète en bas à gauche ; affichage seulement.
       Touche « Mesurer » : O par défaut (lp_radar_touche <code KEY_*>) ; lp_radar_embarque 0 pour le masquer.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local R = LPPolice.Radar
local U = LPPolice.UI
local C, S = U.C, U.S
local function cfg() return LPPolice.Config.Radar end

local cvAffiche = CreateClientConVar("lp_radar_embarque", "1", true, false, "Afficher le radar embarqué des véhicules de police (0/1)")
local cvTouche  = CreateClientConVar("lp_radar_touche", tostring(KEY_O), true, false, "Touche pour mesurer avec le radar embarqué (code KEY_*, O par défaut)")

---------------------------------------------------------------- 1. jumelles : mesures reçues
local mesure, historique, rate = nil, {}, 0

net.Receive("LPPolice.RadarMesure", function()
    if not net.ReadBool() then
        rate = RealTime()
        surface.PlaySound("buttons/button10.wav")
        return
    end
    local m = { kmh = net.ReadUInt(10), dist = net.ReadUInt(10), sens = net.ReadUInt(2), nom = net.ReadString(), t = RealTime() }
    if mesure then
        table.insert(historique, 1, mesure)
        for i = #historique, cfg().Historique + 1, -1 do historique[i] = nil end
    end
    mesure, rate = m, 0
    surface.PlaySound("buttons/blip1.wav")
end)

function R.Effacer()
    mesure, historique, rate = nil, {}, 0
    surface.PlaySound("buttons/button15.wav")
end

local function age(t)
    local s = math.floor(RealTime() - t)
    if s < 60 then return "il y a " .. s .. " s" end
    return "il y a " .. math.floor(s / 60) .. " min"
end

-- cadre de visée (clic droit) : extérieur assombri, coins, réticule, distance du point visé
local function visee()
    local w, h = ScrW(), ScrH()
    local cw, ch = math.floor(h * 0.62 * 1.5), math.floor(h * 0.62)
    local x, y = (w - cw) / 2, (h - ch) / 2
    local f = { 4, 6, 9 }
    H.Rect(0, 0, w, y, f, 235)
    H.Rect(0, y + ch, w, h - y - ch, f, 235)
    H.Rect(0, y, x, ch, f, 235)
    H.Rect(x + cw, y, w - x - cw, ch, f, 235)
    local l, e = S(34), math.max(2, S(2))
    for _, c in ipairs({ { x, y, 1, 1 }, { x + cw, y, -1, 1 }, { x, y + ch, 1, -1 }, { x + cw, y + ch, -1, -1 } }) do
        H.Rect(c[3] > 0 and c[1] or c[1] - l, c[4] > 0 and c[2] or c[2] - e, l, e, C.Blanc, 200)
        H.Rect(c[3] > 0 and c[1] or c[1] - e, c[4] > 0 and c[2] or c[2] - l, e, l, C.Blanc, 200)
    end
    local ply = LocalPlayer()
    local tr = util.TraceLine({ start = ply:EyePos(), endpos = ply:EyePos() + ply:GetAimVector() * cfg().Portee, filter = ply, mask = MASK_SHOT })
    local v = R.Vehicule(tr.Entity)
    local P = U.P
    local txt = tr.Hit and (math.floor(tr.HitPos:Distance(ply:EyePos()) * 0.01905 + 0.5) .. " m") or "—"
    if v then txt = R.Nom(v) .. " · " .. txt end
    H.Texte(txt, P.Gras, w / 2, y + ch - S(34), v and C.VertC or C.Gris, 230, TEXT_ALIGN_CENTER)
    H.Texte("VISÉE ×" .. cfg().Zoom, P.Label, x + S(14), y + S(12), C.Gris, 220)
end

local function reticule(cible)
    local cx, cy = ScrW() / 2, ScrH() / 2
    local c = cible and C.VertC or C.Blanc
    local g, l, e = S(6), S(10), math.max(1, S(2))
    H.Rect(cx - g - l, cy - e / 2, l, e, c, 230)
    H.Rect(cx + g, cy - e / 2, l, e, c, 230)
    H.Rect(cx - e / 2, cy - g - l, e, l, c, 230)
    H.Rect(cx - e / 2, cy + g, e, l, c, 230)
    H.Rond(cx, cy, math.max(1, S(1.5)), C.Rouge, 255)
end

function R.DessinerJumelles(arme)
    local P, LH = U.P, U.LH
    local vise = arme.GetVise and arme:GetVise()
    if vise then visee() end
    local ply = LocalPlayer()
    local tr = ply:GetEyeTrace()
    reticule(R.Vehicule(tr.Entity) ~= nil and tr.HitPos:DistToSqr(ply:EyePos()) <= cfg().Portee ^ 2)

    -- cadran
    local w, h = S(320), S(132)
    local x, y = (ScrW() - w) / 2, ScrH() - h - S(110)
    H.BoiteBord(x, y, w, h, S(14), C.Fond, C.Bord, 235)
    local pad = S(16)
    H.Texte("RADAR LASER", P.Label, x + pad, y + S(12), C.Gris, 255)
    local etat, ce = "PRÊT", C.Vert
    if RealTime() - rate < 2 then etat, ce = "AUCUN VÉHICULE", C.Rouge
    elseif arme:GetNextPrimaryFire() > CurTime() then etat, ce = "MESURE…", C.Ambre end
    local we = H.Largeur(etat, P.Label)
    H.Rond(x + w - pad - we - S(10), y + S(12) + LH.Label / 2, S(3.5), ce, 255)
    H.Texte(etat, P.Label, x + w - pad - we, y + S(12), ce, 255)

    local frais = mesure and RealTime() - mesure.t < cfg().Affichage
    local aV = mesure and (frais and 255 or 140) or 90
    local vit = mesure and tostring(mesure.kmh) or "---"
    local yV = y + S(30)
    H.Texte(vit, P.Ecran, x + pad, yV, C.Texte, aV)
    H.Texte("km/h", P.Gras, x + pad + H.Largeur(vit, P.Ecran) + S(6), yV + LH.Ecran - LH.Gras - S(6), C.Gris, aV)
    if mesure then
        H.Texte(age(mesure.t), P.Petit, x + w - pad, yV + S(6), C.Doux, 255, TEXT_ALIGN_RIGHT)
        local ligne = H.Couper(mesure.nom .. " · " .. mesure.dist .. " m · " .. R.SensNom[mesure.sens], P.Petit, w - pad * 2)
        H.Texte(ligne, P.Petit, x + pad, yV + LH.Ecran + S(2), C.Gris, aV)
    else
        H.Texte("Vise un véhicule et clique.", P.Petit, x + pad, yV + LH.Ecran + S(2), C.Doux, 255)
    end

    -- historique
    local yh = y + h - S(28)
    local xh = x + pad
    if #historique > 0 then
        H.Texte("AVANT", P.Label, xh, yh + S(4), C.Doux, 255)
        xh = xh + H.Largeur("AVANT", P.Label) + S(8)
        for _, m in ipairs(historique) do
            local t = m.kmh .. ""
            local tw = H.Largeur(t, P.Petit) + S(14)
            if xh + tw > x + w - pad then break end
            H.Boite(xh, yh, tw, S(20), S(10), C.Carte, 255)
            H.Texte(t, P.Petit, xh + tw / 2, yh + (S(20) - LH.Petit) / 2, C.Texte, 220, TEXT_ALIGN_CENTER)
            xh = xh + tw + S(5)
        end
    else
        H.Texte("Clic gauche : mesurer · Clic droit : viser · R : effacer", P.Petit, x + pad, yh + S(3), C.Doux, 255)
    end
end

---------------------------------------------------------------- 2. radar embarqué (28/10 : sur demande, discret, en bas à gauche)
-- Rien ne tourne en continu : une mesure (une trace vers l'avant) à chaque appui sur la touche.
local dans = false          -- agent de police dans un véhicule équipé (relu 2 fois par seconde, sans trace)
local derniere, rateE = nil, 0

local function vehiculeRadar()
    local ply = LocalPlayer()
    if not IsValid(ply) or not cvAffiche:GetBool() or not LPPolice.EstAgent(ply) then return end
    if not cfg().Embarque.Corps[LPPolice.Corps(ply) or ""] then return end
    local v = ply.GlideGetVehicle and ply:GlideGetVehicle()
    if IsValid(v) and R.EstVehiculePolice(v) then return v end
end

local function faisceau(veh, dir, demi, c)
    local debut = veh:WorldSpaceCenter() + dir * (demi + 12)
    local l = c.Largeur
    local tr = util.TraceHull({
        start = debut, endpos = debut + dir * c.Portee, mask = MASK_SOLID,
        mins = Vector(-l, -l, -18), maxs = Vector(l, l, 18),
        filter = function(e) local r = R.Vehicule(e) return r ~= nil and r ~= veh end,
    })
    local r = R.Vehicule(tr.Entity)
    if r and r ~= veh then return { kmh = R.Kmh(r), nom = R.Nom(r), t = RealTime() } end
end

timer.Create("LPPolice.RadarEmbarque", 0.5, 0, function()
    dans = vehiculeRadar() ~= nil
    if not dans then derniere = nil end
end)

local function mesurer()
    local veh = vehiculeRadar()
    if not veh then return end
    local avant = veh:GetForward()
    avant.z = 0
    avant:Normalize()
    local mi, ma = veh:OBBMins(), veh:OBBMaxs()
    local m = faisceau(veh, avant, (ma.x - mi.x) / 2, cfg().Embarque)
    if m then
        derniere, rateE = m, 0
        surface.PlaySound("buttons/blip1.wav")
    else
        rateE = RealTime()
        surface.PlaySound("buttons/button10.wav")
    end
end

local prochain = 0
hook.Add("PlayerButtonDown", "LPPolice.RadarMesurer", function(ply, bouton)
    if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if bouton ~= cvTouche:GetInt() or not dans or RealTime() < prochain then return end
    if vgui.GetKeyboardFocus() or gui.IsGameUIVisible() then return end
    prochain = RealTime() + cfg().Cadence
    mesurer()
end)

concommand.Add("lp_radar", function()
    RunConsoleCommand("lp_radar_embarque", cvAffiche:GetBool() and "0" or "1")
end)

local fondu = 0
hook.Add("HUDPaint", "LPPolice.RadarEmbarque", function()
    fondu = U.Approche(fondu, dans and 1 or 0, 8)
    if fondu < 0.02 then return end
    local P, LH = U.P, U.LH
    local touche = string.upper(input.GetKeyName(cvTouche:GetInt()) or "?")
    local frais = derniere and RealTime() - derniere.t < cfg().Affichage
    local echec = RealTime() - rateE < 2

    local a = 255 * fondu * ((frais or echec) and 1 or 0.75)
    local texte, sous
    if echec then
        texte, sous = "Aucun véhicule devant", nil
    elseif frais then
        texte, sous = derniere.kmh .. " km/h", derniere.nom
    else
        texte, sous = "Radar", touche .. " : mesurer"
    end
    local pTexte = frais and P.Moyen or P.Gras
    local h = S(38)
    local wT = H.Largeur(texte, pTexte)
    local wS = sous and H.Largeur(H.Couper(sous, P.Petit, S(170)), P.Petit) or 0
    local w = S(30) + wT + (sous and (S(10) + wS) or 0) + S(16)
    local x = S(24) - (1 - U.Sortie(fondu)) * S(20)
    local y = ScrH() - h - S(24)
    H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Bord, a * 0.9)
    H.Rond(x + S(17), y + h / 2, S(4), echec and C.Rouge or (frais and C.Bleu or C.Doux), a)
    H.Texte(texte, pTexte, x + S(30), y + (h - LH[frais and "Moyen" or "Gras"]) / 2, echec and C.RougeC or C.Texte, a)
    if sous then
        H.Texte(H.Couper(sous, P.Petit, S(170)), P.Petit, x + S(30) + wT + S(10), y + (h - LH.Petit) / 2, C.Gris, a)
    end
end)

