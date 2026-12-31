-- oink.industries
-- lua source: addons/lp_garage/lua/lp_garage/cl_ui.lua
--[[-------------------------------------------------------------------------
    lp_garage : éléments d'interface communs (client) — couleurs, polices, bouton, cadre de fenêtre,
    réception des fenêtres, points du staff
---------------------------------------------------------------------------]]
local G = LPGarage
local H = LPHud
if not H then
    ErrorNoHalt("[lp_garage] lp_hud est introuvable : l'interface ne sera pas affichée.\n")
    return
end
local S = H.S
local cfg = G.Config
local HC = H.Config and H.Config.Couleurs or {}
local C = {
    Marine = HC.Marine or { 11, 20, 40 }, Carte = HC.MarineCarte or { 19, 30, 54 }, Bord = HC.MarineBord or { 34, 48, 77 },
    Ivoire = HC.Ivoire or { 243, 239, 227 }, Or = HC.Or or { 198, 163, 94 }, Gris = HC.TexteMarine or { 155, 164, 185 },
    Doux = HC.DouxMarine or { 138, 147, 168 }, Rouge = { 217, 71, 77 }, Vert = { 92, 184, 120 }, Bleu = { 0, 51, 153 },
}
local P, L = {}, {}
local function polices()
    P.Titre = H.Police("GATitre", 800, 20)
    P.Sous = H.Police("GASous", 600, 13)
    P.Texte = H.Police("GATexte", 500, 13)
    P.Gras = H.Police("GAGras", 700, 15)
    P.Petit = H.Police("GAPetit", 600, 12)
    P.Bouton = H.Police("GABouton", 700, 14)
    P.Chiffre = H.Police("GAChiffre", 800, 22)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPGarage", polices)

local U = { C = C, P = P, L = L }
G.UI = U

function U.Argent(n) return H.Argent and H.Argent(n) or (tostring(n) .. " €") end
function U.Sortie(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end

-- bouton maison (principal = or, sinon carte bordée). b.Texte peut changer après coup.
function U.Bouton(parent, texte, principal, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte = texte
    b.survol = 0
    function b:Paint(w, h)
        self.survol = H.Lisser(self.survol, self:IsHovered() and self:IsEnabled() and 1 or 0, 14)
        local a = self:IsEnabled() and 255 or 110
        local base = self.Couleur or (principal and C.Or or C.Carte)
        local fond = principal and H.Melange(base, C.Ivoire, self.survol * 0.35) or H.Melange(base, C.Bord, self.survol)
        H.Boite(0, 0, w, h, S(10), fond, a)
        if not principal then H.BoiteBord(0, 0, w, h, S(10), fond, C.Bord, a) end
        H.Texte(H.Couper(self.Texte, P.Bouton, w - S(16)), P.Bouton, w / 2, (h - L.Bouton) / 2, principal and C.Marine or C.Ivoire, a, 1)
        return true
    end
    b.DoClick = function(self) surface.PlaySound("ui/buttonclick.wav") fn(self) end
    return b
end

---------------------------------------------------------------- cadre de fenêtre commun
local fenetre
function U.Fermer(prevenir)
    if IsValid(fenetre) then fenetre:Remove() end
    fenetre = nil
    if prevenir then net.Start("LPGarage.Fermer") net.SendToServer() end
end

-- crée la fenêtre (ou renvoie l'existante du même type pour une mise à jour sur place)
function U.Cadre(typ, w, h, titre, sous, icone, pnjIndex)
    if IsValid(fenetre) and fenetre.LPType == typ then
        fenetre.LPTitre, fenetre.LPSousTitre, fenetre.LPPnj = titre, sous, pnjIndex
        return fenetre, false
    end
    U.Fermer(false)
    local p = vgui.Create("EditablePanel")
    fenetre = p
    p.LPType, p.LPTitre, p.LPSousTitre, p.LPPnj = typ, titre, sous, pnjIndex
    p:SetSize(w, h)
    p:Center()
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.t0 = RealTime()
    function p:Think()
        if input.IsKeyDown(KEY_ESCAPE) then U.Fermer(true) gui.HideGameUI() return end
        local moi = LocalPlayer()
        local pnj = Entity(self.LPPnj or 0)
        if not IsValid(moi) or not moi:Alive() or not IsValid(pnj) or moi:GetPos():DistToSqr(pnj:GetPos()) > (cfg.PNJDistance + 40) ^ 2 then
            U.Fermer(true)
        end
    end
    function p:Paint(pw, ph)
        local k = U.Sortie((RealTime() - self.t0) / 0.2)
        local a = 255 * k
        H.BoiteBord(0, 0, pw, ph, S(18), C.Marine, C.Bord, 245 * k)
        H.Rond(S(38), S(38), S(17), C.Carte, a)
        H.Icone(icone, S(38), S(38), S(17), C.Or, a)
        H.Texte(self.LPTitre or "", P.Titre, S(66), S(17), C.Ivoire, a)
        H.Texte(self.LPSousTitre or "", P.Sous, S(66), S(17) + L.Titre + S(2), C.Gris, a)
        H.Rect(S(24), S(72), pw - S(48), 1, C.Bord, a)
        if self.PaintPlus then self:PaintPlus(pw, ph, a) end
    end
    local x = vgui.Create("DButton", p)
    x:SetText("")
    x:SetSize(S(30), S(30))
    x:SetPos(w - S(24) - S(30), S(22))
    function x:Paint(bw, bh)
        H.Boite(0, 0, bw, bh, S(8), self:IsHovered() and C.Bord or C.Carte, 255)
        H.Icone("cross", bw / 2, bh / 2, S(14), C.Ivoire, 255)
        return true
    end
    x.DoClick = function() surface.PlaySound("ui/buttonclick.wav") U.Fermer(true) end
    return p, true
end

net.Receive("LPGarage.Fenetre", function()
    local n = net.ReadUInt(16)
    local s = util.Decompress(net.ReadData(n) or "")
    local d = s and util.JSONToTable(s)
    if not d then return end
    if d.t == "concession" and G.OuvrirConcession then G.OuvrirConcession(d)
    elseif d.t == "garage" and G.OuvrirGarage then G.OuvrirGarage(d)
    elseif d.t == "service" and G.OuvrirService then G.OuvrirService(d) end
end)
net.Receive("LPGarage.Fermer", function() U.Fermer(false) end)

---------------------------------------------------------------- staff : points posés (60 s)
local points, pointsFin = {}, 0
local COUL = { concession = C.Or, garage = C.Vert, place = { 91, 141, 239 } }
net.Receive("LPGarage.Points", function()
    points = net.ReadTable() or {}
    pointsFin = CurTime() + 60
end)
hook.Add("HUDPaint", "LPGarage.Points", function()
    if CurTime() > pointsFin then return end
    for _, p in ipairs(points) do
        local base = Vector(p.x, p.y, p.z)
        local sc = (base + Vector(0, 0, 30)):ToScreen()
        if sc.visible then
            local c = COUL[p.t] or C.Ivoire
            H.Rond(sc.x, sc.y, S(6), c, 255)
            H.Texte(p.t .. (p.n ~= "" and (" · " .. p.n) or ""), P.Petit, sc.x, sc.y + S(8), c, 255, 1)
            if p.t == "place" then
                -- axe du véhicule à la sortie
                local fin = (base + Angle(0, p.a or 0, 0):Forward() * 120 + Vector(0, 0, 30)):ToScreen()
                surface.SetDrawColor(c[1], c[2], c[3], 255)
                surface.DrawLine(sc.x, sc.y, fin.x, fin.y)
            end
        end
    end
end)

