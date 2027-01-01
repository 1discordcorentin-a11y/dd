-- oink.industries
-- lua source: addons/lp_bus/lua/lp_bus/cl_bus.lua
--[[-------------------------------------------------------------------------
    lp_bus : affichage (CLIENT)
    - Panneau « Arrêt de bus » au-dessus de chaque arrêt (tous les joueurs, de près).
    - Chauffeur en tournée, au volant : carte en haut de l'écran (prochain arrêt, distance, arrêts faits, gains),
      repère du prochain arrêt (au bord de l'écran quand il est hors champ), barre d'arrêt quand le bus s'immobilise.
---------------------------------------------------------------------------]]
local cfg = LPBus.Config
local H = LPHud

LPBus.ArretsC = LPBus.ArretsC or {}
LPBus.LigneC = LPBus.LigneC or cfg.Ligne
LPBus.TourneeC = LPBus.TourneeC or nil

net.Receive("LPBus.Arrets", function()
    LPBus.LigneC = net.ReadString()
    local l = {}
    for i = 1, net.ReadUInt(8) do l[i] = { id = net.ReadUInt(16), nom = net.ReadString(), pos = net.ReadVector() } end
    LPBus.ArretsC = l
end)

net.Receive("LPBus.Tournee", function()
    local prochain, fait, gain, depuis = net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(32), net.ReadFloat()
    if prochain == 0 and fait == 0 and gain == 0 then LPBus.TourneeC = nil return end
    local avant = LPBus.TourneeC
    LPBus.TourneeC = { prochain = prochain, fait = fait, gain = gain, arretDepuis = depuis > 0 and depuis or nil }
    if avant and avant.fait ~= fait then surface.PlaySound("buttons/bell1.wav") end
end)

local function auVolant()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:InVehicle() then return false end
    local s = ply:GetVehicle()
    local v = IsValid(s) and (s.IsGlideVehicle and s or s:GetParent())
    return IsValid(v) and v.IsGlideVehicle and cfg.Bus[v:GetClass()] == true
end

---------------------------------------------------------------- panneaux des arrêts (3D)
surface.CreateFont("LPBus.3D.Titre", { font = "LP Manrope ExtraBold", size = 40, weight = 800, extended = true })
surface.CreateFont("LPBus.3D.Texte", { font = "LP Manrope SemiBold", size = 28, weight = 600, extended = true })
local BLEU = Color(30, 110, 220)
hook.Add("PostDrawTranslucentRenderables", "LPBus.Arrets", function(profondeur, ciel)
    if ciel or #LPBus.ArretsC == 0 then return end
    local ep = EyePos()
    local t = LPBus.TourneeC
    local prochain = t and auVolant() and LPBus.ArretsC[t.prochain]
    if not prochain and not cfg.PanneauxPublics then return end
    local max2 = cfg.AfficherDistance ^ 2
    for _, a in ipairs(LPBus.ArretsC) do
        local suivant = a == prochain
        if suivant or (cfg.PanneauxPublics and ep:DistToSqr(a.pos) <= max2) then
            local ang = Angle(0, EyeAngles().y - 90, 90)
            local echelle = suivant and math.Clamp(ep:Distance(a.pos) / 3000, 0.1, 0.6) or 0.1
            cam.IgnoreZ(suivant)
            cam.Start3D2D(a.pos + Vector(0, 0, 120), ang, echelle)
                local titre = "ARRÊT · " .. string.upper(a.nom)
                local sous = suivant and "Prochain arrêt · arrête le bus ici" or LPBus.LigneC
                surface.SetFont("LPBus.3D.Titre")
                local w1 = surface.GetTextSize(titre)
                surface.SetFont("LPBus.3D.Texte")
                local w2 = surface.GetTextSize(sous)
                local w = math.max(w1, w2) + 100
                draw.RoundedBox(12, -w / 2, -46, w, 92, Color(11, 20, 40, 215))
                draw.RoundedBox(10, -w / 2 + 12, -34, 56, 68, suivant and Color(255, 170, 40) or BLEU)
                draw.SimpleText("BUS", "LPBus.3D.Texte", -w / 2 + 40, 0, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(titre, "LPBus.3D.Titre", 30, -14, Color(243, 239, 227), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(sous, "LPBus.3D.Texte", 30, 20, suivant and Color(255, 190, 90) or Color(155, 164, 185), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
            cam.IgnoreZ(false)
        end
    end
end)

---------------------------------------------------------------- carte du chauffeur (HUD)
local FT, FP, FC
local function polices()
    if not H or not H.Police then return end
    FT = H.Police("LPBus.Titre", 800, 15)
    FP = H.Police("LPBus.Texte", 600, 12)
    FC = H.Police("LPBus.Chiffre", 800, 13)
end
polices()
hook.Add("LPHud_Echelle", "LPBus.Polices", polices)

hook.Add("HUDPaint", "LPBus.Chauffeur", function()
    local t = LPBus.TourneeC
    if not t or not H or not FT or not auVolant() then return end
    local a = LPBus.ArretsC[t.prochain]
    local S = H.S
    local w, h = S(380), S(78)
    local x, y = ScrW() / 2 - w / 2, (H.HautY and H.HautY("bus", h, 50)) or S(24)   -- file commune (lp_hud 2.3.11)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("bus", x, y, w, h, 0.5, 0) end
    H.Boite(x, y, w, h, S(14), { 11, 20, 40 }, 235)
    H.Boite(x + S(14), y + S(14), S(50), S(50), S(12), { 30, 110, 220 })
    H.Texte("BUS", FC, x + S(39), y + S(39) - H.Hauteur(FC) / 2, { 255, 255, 255 }, 255, 1)
    if not a then
        H.Texte(LPBus.LigneC, FT, x + S(78), y + S(16), { 243, 239, 227 })
        H.Texte("Aucun arrêt posé sur cette carte (staff : lp_bus_arret_ajouter).", FP, x + S(78), y + S(40), { 155, 164, 185 })
        if disposition then disposition.Fin() end
        return
    end
    local d = math.floor(LocalPlayer():GetPos():Distance(a.pos) * 0.01905)
    H.Texte(H.Couper("Prochain arrêt : " .. a.nom, FT, w - S(170)), FT, x + S(78), y + S(14), { 243, 239, 227 })
    H.Texte(d .. " m", FT, x + w - S(16), y + S(14), { 255, 190, 90 }, 255, 2)
    H.Texte(LPBus.LigneC .. " · " .. t.fait .. " arrêt" .. (t.fait > 1 and "s" or "") .. " · " .. (H.Argent and H.Argent(t.gain) or (t.gain .. " €")), FP, x + S(78), y + S(38), { 155, 164, 185 })
    -- barre d'arrêt (le bus est immobile dans la zone)
    local frac = t.arretDepuis and math.Clamp((CurTime() - t.arretDepuis) / cfg.TempsArret, 0, 1) or 0
    H.Boite(x + S(78), y + S(58), w - S(94), S(6), S(3), { 34, 48, 77 })
    if frac > 0 then H.Boite(x + S(78), y + S(58), (w - S(94)) * frac, S(6), S(3), { 60, 200, 110 }) end
    if disposition then disposition.Fin() end
    -- repère du prochain arrêt, au bord de l'écran s'il est hors champ
    local sc = (a.pos + Vector(0, 0, 60)):ToScreen()
    local mx, my = sc.x, sc.y
    local marge = S(40)
    local hors = not sc.visible or mx < marge or mx > ScrW() - marge or my < marge or my > ScrH() - marge
    if hors then
        local cx, cy = ScrW() / 2, ScrH() / 2
        local dx, dy = mx - cx, my - cy
        if not sc.visible then dx, dy = -dx, -dy end
        local k = math.min((ScrW() / 2 - marge) / math.max(math.abs(dx), 1), (ScrH() / 2 - marge) / math.max(math.abs(dy), 1))
        mx, my = cx + dx * k, cy + dy * k
    end
    H.Rond(mx, my, S(13), { 255, 170, 40 }, 235)
    H.Texte("B", FC, mx, my - H.Hauteur(FC) / 2, { 11, 20, 40 }, 255, 1)
end)

