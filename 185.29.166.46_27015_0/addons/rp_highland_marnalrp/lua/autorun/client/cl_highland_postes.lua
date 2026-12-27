-- oink.industries
-- lua source: addons/rp_highland_marnalrp/lua/autorun/client/cl_highland_postes.lua
-- Postes de contrôle de la carte Highland : une main et le nom de la commande visée, pour savoir sur quoi on appuie.
-- Positions, rayons et portée identiques à ceux du serveur (sv_highland_postes.lua) : ce qui s'affiche est ce qui répond.
-- Positions sorties de la carte par outils/postes_hud4.py ; ne rien changer à la main.
local CARTE = game.GetMap()
if not string.find(CARTE, "^rp_highland_marnalrp_v[3-9]") and not string.find(CARTE, "^rp_highland_marnalrp_ecl") then return end

-- position, nom, rayon, demi-hauteur
local CMD = CARTE == "rp_highland_marnalrp_v3" and {
    { Vector(7091.5, 13108.9, 119.4), "Portail extérieur", 4.5, 0 },
    { Vector(7112.1, 13108.9, 119.4), "Portail intérieur", 4.5, 0 },
    { Vector(7132.7, 13108.9, 119.4), "Barrières", 4.5, 0 },
    { Vector(7063.1, 13088.2, 119.4), "Herse", 4.5, 0 },
    { Vector(7063.1, 13070.0, 119.4), "Portillon extérieur", 4.5, 0 },
    { Vector(7063.1, 13051.8, 119.4), "Portillon intérieur", 4.5, 0 },
    { Vector(7279.0, 13115.6, 119.1), "Porte du sas", 5, 0 },
    { Vector(6965.0, 13115.6, 119.1), "Porte du sas", 5, 0 },
    { Vector(7058.0, 13118.4, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(7115.6, 13118.4, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(7053.6, 13111.0, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(7053.6, 13066.4, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(-10447.1, -9641.5, 119.4), "Portail extérieur", 4.5, 0 },
    { Vector(-10447.1, -9662.1, 119.4), "Portail intérieur", 4.5, 0 },
    { Vector(-10447.1, -9682.7, 119.4), "Barrières", 4.5, 0 },
    { Vector(-10467.8, -9613.1, 119.4), "Herse", 4.5, 0 },
    { Vector(-10486.0, -9613.1, 119.4), "Portillon extérieur", 4.5, 0 },
    { Vector(-10504.2, -9613.1, 119.4), "Portillon intérieur", 4.5, 0 },
    { Vector(-10439.8, -9810.0, 119.1), "Porte du sas", 5, 0 },
    { Vector(-10439.5, -9493.0, 119.1), "Porte du sas", 5, 0 },
    { Vector(-10437.6, -9608.0, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(-10437.6, -9665.6, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(-10445.0, -9603.6, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(-10489.6, -9603.6, 146.9), "Vitre blindée", 3.5, 6 },
} or {
    { Vector(7279.0, 13115.6, 119.1), "Porte du sas", 5, 0 },
    { Vector(6965.0, 13115.6, 119.1), "Porte du sas", 5, 0 },
    { Vector(7058.0, 13118.4, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(7115.6, 13118.4, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(7053.6, 13111.0, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(7053.6, 13066.4, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(-10439.8, -9810.0, 119.1), "Porte du sas", 5, 0 },
    { Vector(-10439.5, -9493.0, 119.1), "Porte du sas", 5, 0 },
    { Vector(-10437.6, -9608.0, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(-10437.6, -9665.6, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(-10445.0, -9603.6, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(-10489.6, -9603.6, 146.9), "Vitre blindée", 3.5, 6 },
    { Vector(7078.5, 13100.0, 115.8), "Portail extérieur", 4.5, 0 },
    { Vector(7091.6, 13100.0, 115.8), "Barrières", 4.5, 0 },
    { Vector(7104.8, 13100.0, 115.8), "Herse", 4.5, 0 },
    { Vector(7118.1, 13100.0, 115.8), "Portail intérieur", 4.5, 0 },
    { Vector(7132.9, 13100.0, 115.8), "Portillon extérieur", 4.5, 0 },
    { Vector(7146.0, 13100.0, 115.8), "Portillon intérieur", 4.5, 0 },
    { Vector(7064.7, 13110.4, 121.3), "Caméras : marche ou arrêt", 2.2, 0 },
    { Vector(7070.1, 13110.4, 121.3), "Caméras : changer de vue", 2.2, 0 },
    { Vector(-10456.0, -9628.5, 115.8), "Portail extérieur", 4.5, 0 },
    { Vector(-10456.0, -9641.6, 115.8), "Barrières", 4.5, 0 },
    { Vector(-10456.0, -9654.8, 115.8), "Herse", 4.5, 0 },
    { Vector(-10456.0, -9668.1, 115.8), "Portail intérieur", 4.5, 0 },
    { Vector(-10456.0, -9682.9, 115.8), "Portillon extérieur", 4.5, 0 },
    { Vector(-10456.0, -9696.0, 115.8), "Portillon intérieur", 4.5, 0 },
    { Vector(-10445.6, -9614.7, 121.3), "Caméras : marche ou arrêt", 2.2, 0 },
    { Vector(-10445.6, -9620.1, 121.3), "Caméras : changer de vue", 2.2, 0 },
}
local PORTEE, ALLONGE = 82, 90
local MAIN = Material("icon32/hand_point_090.png", "smooth")
surface.CreateFont("HighlandPoste", { font = "Roboto", size = math.max(18, math.floor(ScrH() / 48)), weight = 600, extended = true })

-- Portes grillagées : celles du camp du joueur s'ouvrent à la main.
local PORTILLON = "models/marnal/checkpoint/cp3_portillon.mdl"
local ZONES = { { Vector(7134, 13312, 64), "france" }, { Vector(-10244, -9736, 64), "russie" } }
local BAS, HAUT = Vector(.6, -1.6, 1), Vector(43, 1.6, 87)
local portillons, releve = {}, 0
local function coalition(id) local f = ParadoxMRP and ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(id) return f and f.coalition or nil end
local function monCamp(ply, zone)
    local c = ply.GetChar and ply:GetChar()
    local a, b = coalition(c and c.GetFaction and c:GetFaction() or nil), coalition(zone[2])
    return a ~= nil and a == b
end
local function portillon(ply, oeil, dir)
    local zone
    for i = 1, 2 do if oeil:DistToSqr(ZONES[i][1]) < 422500 then zone = ZONES[i] end end
    if not zone or not monCamp(ply, zone) then return nil end
    if RealTime() > releve then
        releve, portillons = RealTime() + 3, {}
        for _, e in ipairs(ents.FindByModel(PORTILLON)) do portillons[#portillons + 1] = e end
    end
    for _, e in ipairs(portillons) do
        if IsValid(e) and e:GetPos():DistToSqr(oeil) < 32400 then
            local os_ = e:LookupBone("vantail")
            local m = os_ and e:GetBoneMatrix(os_)
            if m and util.IntersectRayWithOBB(oeil, dir * ALLONGE, m:GetTranslation(), m:GetAngles(), BAS, HAUT) then return { e:WorldSpaceCenter(), "Portillon" } end
        end
    end
end

-- Levier « PORTES AUTO » des deux cabines : dit son état, et qui peut le bouger.
local LEVIER, SALLE, BRAS, leviers, relu = "models/marnal/checkpoint/cp4_levier.mdl", "models/marnal/checkpoint/cp8_levier_salle.mdl", 13, {}, 0
local GARDIENS = { fr_prevotale = "gendarmerie prévôtale", ru_pm = "police militaire" }
local function levier(ply, oeil, dir)
    if RealTime() > relu then relu = RealTime() + 3; leviers = ents.FindByModel(LEVIER); table.Add(leviers, ents.FindByModel(SALLE)) end
    for _, e in ipairs(leviers) do
        if IsValid(e) then
            local c = e:GetPos(); local v = c - oeil; local d = v:Dot(dir)
            if d > 0 and d < PORTEE and (v - dir * d):Length() < BRAS then
                if e:GetModel() == SALLE then      -- salle de jeu : horaires ou ouverte, super admins seulement
                    local f = e:GetNW2Bool("MarnalSalleForcee", false)
                    return { c, "Salle de jeu : " .. (f and "ouverte" or "horaires") .. (ply:IsSuperAdmin() and (f and " (remettre les horaires)" or " (ouvrir malgré les horaires)") or " (réservé : super admin)") }
                end
                local ch = ply.GetChar and ply:GetChar(); local j = ch and ch.GetJob and Paradox and Paradox.Jobs and Paradox.Jobs[ch:GetJob() or ""]
                local reg, on = e:GetNW2String("MarnalPosteRegiment", ""), e:GetNW2Bool("MarnalPosteAuto", true)
                local droit = ply:IsSuperAdmin() or (j and j.regiment == reg)
                return { c, "Portes auto : " .. (on and "ON" or "OFF") .. (droit and (on and " (couper)" or " (remettre)") or " (réservé : " .. (GARDIENS[reg] or "gardiens") .. ")") }
            end
        end
    end
end

-- Porte blindée coulissante de la cabine : rien à afficher de spécial, E marche en la visant.
local vise, pret = nil, 0
local function cherche()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return nil end
    local oeil, dir = ply:EyePos(), ply:GetAimVector()
    local meilleur, ecart
    for i = 1, #CMD do
        local q = CMD[i]
        if q[1]:DistToSqr(oeil) < 12000 then
            for h = -q[4], q[4], math.max(q[4], 1) do
                local cible = q[1] + Vector(0, 0, h)
                local v = cible - oeil
                local d = v:Dot(dir)
                if d > 0 and d < PORTEE then
                    local a = (v - dir * d):Length() / q[3]
                    if a < 1 and (not ecart or a < ecart) then
                        local tr = util.TraceLine({ start = oeil, endpos = cible, filter = ply, mask = MASK_OPAQUE })
                        if not tr.Hit or tr.HitPos:DistToSqr(cible) <= 64 then meilleur, ecart = q, a end
                    end
                end
            end
        end
    end
    return meilleur or levier(ply, oeil, dir) or portillon(ply, oeil, dir)
end

hook.Add("HUDPaint", "HighlandPostesMain", function()
    local t = RealTime()
    if t >= pret then pret = t + 0.05 vise = cherche() end
    if not vise then return end
    local x, y = ScrW() * 0.5, ScrH() * 0.5
    local touche = string.upper(input.LookupBinding("+use") or "E")
    local texte = "[" .. touche .. "]  " .. vise[2]
    surface.SetFont("HighlandPoste")
    local l, h = surface.GetTextSize(texte)
    local c = h * 1.5
    draw.RoundedBox(6, x - l * 0.5 - 12, y + c + 10, l + 24, h + 10, Color(12, 14, 16, 200))
    draw.SimpleText(texte, "HighlandPoste", x, y + c + 15 + h * 0.5, Color(240, 240, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if not MAIN:IsError() then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(MAIN)
        surface.DrawTexturedRect(x - c * 0.5, y + 4, c, c)
    end
end)

