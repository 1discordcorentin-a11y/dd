-- oink.industries
-- lua source: addons/lp_organisations/lua/lp_organisations/cl_org.lua
--[[-------------------------------------------------------------------------
    lp_organisations : monde (CLIENT)
    - événements du serveur (mise à jour de l'appli, alertes, invitation, prise en cours) ;
    - repères au-dessus des membres de son organisation (vus des seuls membres, pas à travers les murs) ;
    - nom des points de deal et de l'organisation qui les tient, à proximité ;
    - 1.2.0 : drapeau planté sur chaque point, aux couleurs de l'organisation qui le tient ;
    - barre de prise pour les membres des deux organisations concernées.
---------------------------------------------------------------------------]]
local cfg = LPOrg.Config
local EVT = LPOrg.EVT
local H = LPHud

LPOrg.Membres = LPOrg.Membres or {}      -- entités des membres actifs de mon organisation
LPOrg.CouleurMembres = LPOrg.CouleurMembres or { 255, 255, 255 }
LPOrg.PointsC = LPOrg.PointsC or {}      -- points de deal (publics)
LPOrg.PrisesC = LPOrg.PrisesC or {}

local function notifier(texte, typ)
    if LPTel and LPTel.UI and LPTel.UI.Ouvert() then return LPTel.UI.Bandeau(texte, typ == 1 and "erreur" or nil) end
    if H and H.Notifier then H.Notifier(texte, typ or 0, 7) else notification.AddLegacy(texte, typ or 0, 7) end
end
LPOrg.Notifier = notifier

net.Receive("LPOrg.Evt", function()
    local typ = net.ReadUInt(4)
    if typ == EVT.MAJ then
        hook.Run("LPOrg_Maj")
    elseif typ == EVT.ALERTE then
        local texte, t = net.ReadString(), net.ReadUInt(2)
        notifier(texte, t)
        surface.PlaySound(t == 1 and "buttons/button10.wav" or "buttons/button14.wav")
        hook.Run("LPOrg_Maj")
    elseif typ == EVT.INVITATION then
        local nom, sigle = net.ReadString(), net.ReadString()
        LPOrg.Badge = (LPOrg.Badge or 0) + 1
        notifier("Invitation : [" .. sigle .. "] " .. nom .. " · appli Organisation")
        surface.PlaySound("buttons/button14.wav")
        hook.Run("LPOrg_Maj")
    elseif typ == EVT.MEMBRES then
        LPOrg.CouleurMembres = { net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8) }
        local n = net.ReadUInt(5)
        local l = {}
        for i = 1, n do l[i] = net.ReadEntity() end
        LPOrg.Membres = l
    elseif typ == EVT.PRISE then
        local role = net.ReadUInt(2)
        local p = { role = role, point = net.ReadUInt(16), nom = net.ReadString(), pos = net.ReadVector(), progres = net.ReadUInt(12),
            duree = net.ReadUInt(12), a = net.ReadUInt(5), d = net.ReadUInt(5), sigle = net.ReadString(), t = RealTime() }
        local premiereMaj = role ~= 0 and not LPOrg.PrisesC[p.point]
        if role == 0 then LPOrg.PrisesC[p.point] = nil else LPOrg.PrisesC[p.point] = p end
        if premiereMaj then hook.Run("LPOrg_Maj") end
    end
end)

net.Receive("LPOrg.Points", function()
    local afficher = net.ReadBool()
    local n = net.ReadUInt(6)
    local l = {}
    for i = 1, n do
        local p = { id = net.ReadUInt(16), nom = net.ReadString(), pos = net.ReadVector(), rayon = net.ReadUInt(12), org = net.ReadUInt(16) }
        if p.org > 0 then p.orgNom, p.sigle, p.couleur = net.ReadString(), net.ReadString(), net.ReadUInt(5) end
        p.protege = RealTime() + net.ReadUInt(16)
        l[#l + 1] = p
    end
    LPOrg.PointsC = l
    LPOrg.AfficherPoints = afficher
    hook.Run("LPOrg_Points")
end)

---------------------------------------------------------------- polices
local FT, FP, FPetit
local function polices()
    if not H or not H.Police then return end
    FT = H.Police("LPOrg.Titre", 800, 15)
    FP = H.Police("LPOrg.Texte", 600, 13)
    FPetit = H.Police("LPOrg.Petit", 500, 12)
end
polices()
hook.Add("LPHud_Echelle", "LPOrg.Polices", polices)

surface.CreateFont("LPOrg.3D.Titre", { font = "LP Manrope ExtraBold", size = 42, weight = 800, extended = true })
surface.CreateFont("LPOrg.3D.Texte", { font = "LP Manrope SemiBold", size = 30, weight = 600, extended = true })

---------------------------------------------------------------- repères des membres (5 vérifications de visibilité par seconde)
local visibles, prochain = {}, 0
hook.Add("HUDPaint", "LPOrg.Reperes", function()
    if not cfg.Reperes.Actif or not H or not FP then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or #LPOrg.Membres == 0 then return end
    local t = RealTime()
    local max2 = cfg.Reperes.Distance ^ 2
    if t >= prochain then
        prochain = t + 0.2
        visibles = {}
        local oeil = lp:EyePos()
        for _, m in ipairs(LPOrg.Membres) do
            if IsValid(m) and m ~= lp and m:Alive() and m:GetPos():DistToSqr(lp:GetPos()) <= max2 then
                local tete = m:EyePos() + Vector(0, 0, 14)
                local tr = util.TraceLine({ start = oeil, endpos = tete, filter = { lp, m }, mask = MASK_VISIBLE })
                if not tr.Hit then visibles[#visibles + 1] = m end
            end
        end
    end
    local c = LPOrg.CouleurMembres
    for _, m in ipairs(visibles) do
        if IsValid(m) and m:Alive() then
            local sc = (m:EyePos() + Vector(0, 0, 18)):ToScreen()
            if sc.visible then
                local d = lp:GetPos():Distance(m:GetPos())
                local a = math.Clamp(255 - (d / cfg.Reperes.Distance) * 160, 90, 255)
                local r = H.S(5)
                H.Boite(sc.x - r - H.S(2), sc.y - r - H.S(2), (r + H.S(2)) * 2, (r + H.S(2)) * 2, r + H.S(2), { 11, 20, 40 }, a * 0.6)
                H.Boite(sc.x - r, sc.y - r, r * 2, r * 2, r, c, a)
            end
        end
    end
end)

-- 1.2.1 : le drapeau est l'entité lp_org_drapeau (lua/entities), dessinée par le moteur.

---------------------------------------------------------------- points de deal : nom au-dessus du lieu
hook.Add("PostDrawTranslucentRenderables", "LPOrg.Points", function(profondeur, ciel)
    if ciel or not LPOrg.AfficherPoints or #LPOrg.PointsC == 0 then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local max2 = cfg.Points.AfficherDistance ^ 2
    local pos = lp:GetPos()
    for _, p in ipairs(LPOrg.PointsC) do
        if pos:DistToSqr(p.pos) <= max2 then
            local ang = Angle(0, lp:EyeAngles().y - 90, 90)
            local D = cfg.Points.Drapeau
            local z = (D and D.Actif) and (D.Hauteur + 30) or 110      -- au-dessus du drapeau
            cam.Start3D2D(p.pos + Vector(0, 0, z), ang, 0.1)
                local titre = "POINT DE DEAL · " .. string.upper(p.nom)
                local sous = p.org > 0 and ("Tenu par [" .. p.sigle .. "] " .. p.orgNom) or "Libre"
                surface.SetFont("LPOrg.3D.Titre")
                local w1 = surface.GetTextSize(titre)
                surface.SetFont("LPOrg.3D.Texte")
                local w2 = surface.GetTextSize(sous)
                local w = math.max(w1, w2) + 60
                draw.RoundedBox(10, -w / 2, -48, w, 96, Color(11, 20, 40, 200))
                local c = p.org > 0 and LPOrg.Couleur(p.couleur) or { 155, 164, 185 }
                draw.RoundedBox(4, -w / 2, -48, 8, 96, Color(c[1], c[2], c[3], 255))
                draw.SimpleText(titre, "LPOrg.3D.Titre", 0, -16, Color(243, 239, 227), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(sous, "LPOrg.3D.Texte", 0, 22, Color(c[1], c[2], c[3]), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                -- 1.3.0 : comment prendre le point
                draw.SimpleText("E au pied du mât, arme en main, à " .. cfg.Points.AttaquantsMin .. " minimum : prendre le point",
                    "LPOrg.3D.Texte", 0, 76, Color(200, 205, 215, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    end
end)

---------------------------------------------------------------- barre de prise
hook.Add("HUDPaint", "LPOrg.Prise", function()
    if not H or not FT or next(LPOrg.PrisesC) == nil then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local pos, maintenant = ply:GetPos(), RealTime()
    local p, distance, total = nil, math.huge, 0
    for id, pr in pairs(LPOrg.PrisesC) do
        if maintenant - pr.t > 5 then
            LPOrg.PrisesC[id] = nil
        else
            total = total + 1
            local d = pos:DistToSqr(pr.pos)
            if d < distance then p, distance = pr, d end
        end
    end
    if not p then return end
    local w, h = H.S(360), H.S(74)
    local x, y = ScrW() / 2 - w / 2, H.S(90)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("territoire", x, y, w, h, 0.5, 0) end
    local attaque = p.role == 1
    local c = attaque and { 229, 72, 77 } or { 62, 130, 255 }
    H.Boite(x, y, w, h, H.S(12), { 11, 20, 40 }, 235)
    H.Boite(x, y, H.S(5), h, H.S(3), c)
    H.Texte((attaque and "PRISE DU POINT · " or "VOTRE POINT EST ATTAQUÉ · ") .. string.upper(p.nom), FT, x + H.S(18), y + H.S(10), { 243, 239, 227 })
    local frac = math.Clamp(p.progres / math.max(1, p.duree), 0, 1)
    H.Boite(x + H.S(18), y + H.S(36), w - H.S(36), H.S(8), H.S(4), { 34, 48, 77 })
    H.Boite(x + H.S(18), y + H.S(36), (w - H.S(36)) * frac, H.S(8), H.S(4), c)
    local info = string.format("Attaquants %d · Défenseurs %d · %s", p.a, p.d, LPOrg.Duree(p.duree - p.progres))
    if total > 1 then
        info = info .. " · +" .. (total - 1) .. " autre(s)"
    elseif p.d > p.a then
        info = info .. " · la barre recule"
    elseif p.d == p.a then
        info = info .. " · prise contestée"
    elseif attaque and p.a < cfg.Points.AttaquantsMin then
        info = info .. " · trop peu sur place"
    end
    H.Texte(info, FPetit, x + H.S(18), y + H.S(50), { 155, 164, 185 })
    if disposition then disposition.Fin() end
end)

