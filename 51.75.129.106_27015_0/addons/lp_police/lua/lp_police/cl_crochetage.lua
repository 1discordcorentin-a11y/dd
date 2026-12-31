-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_crochetage.lua
--[[-------------------------------------------------------------------------
    lp_police : crochetage des menottes / portière forcée — écran (client, 1.17.0)
    Cadran au centre de l'écran : une aiguille tourne, il faut appuyer sur la touche saut (ESPACE) quand elle
    passe dans la zone ambre. Le client dessine seulement ; le serveur juge chaque appui (sv_crochetage.lua).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C, S = U.C, U.S

local etat          -- manche en cours (reçue du serveur)
local fin           -- { succes, texte, t } : message de fin affiché 2,5 s
local flash = { t = 0, c = C.Vert }
local apparition = 0

net.Receive("LPPolice.Crochetage", function()
    local op = net.ReadUInt(2)
    if op == 1 then
        local nouveau = etat == nil
        etat = {
            menottes = net.ReadBool(),
            reussites = net.ReadUInt(3), total = net.ReadUInt(3),
            erreurs = net.ReadUInt(3), erreursMax = net.ReadUInt(3),
            depart = net.ReadFloat(), vitesse = net.ReadFloat(),
            zoneA = net.ReadFloat(), zoneL = net.ReadFloat(),
        }
        local dernier = net.ReadInt(3)
        if dernier ~= 0 then flash.t, flash.c = CurTime(), dernier > 0 and C.Vert or C.Rouge end
        if nouveau then apparition = CurTime() fin = nil end
    elseif op == 2 then
        local succes, texte = net.ReadBool(), net.ReadString()
        fin = { succes = succes, texte = texte, t = CurTime(), menottes = etat and etat.menottes }
        flash.t, flash.c = CurTime(), succes and C.Vert or C.Rouge
        etat = nil
        surface.PlaySound(succes and "buttons/button14.wav" or "buttons/button10.wav")
    end
end)

-- la touche saut sert au mini-jeu (et ne fait pas sauter)
hook.Add("PlayerBindPress", "LPPolice.Crochetage", function(_, bind, presse)
    if not etat or not presse or not string.find(bind, "+jump", 1, true) then return end
    if CurTime() >= etat.depart - 0.05 then
        net.Start("LPPolice.CrochetageAppui")
        net.SendToServer()
    end
    return true
end)

---------------------------------------------------------------- dessin
-- arc de a1 à a2 degrés (0 = en haut, sens des aiguilles d'une montre)
local pts = { {}, {}, {}, {} }
local function arc(cx, cy, r, ep, a1, a2, c, a)
    if a2 <= a1 then return end
    local seg = math.max(2, math.ceil((a2 - a1) / 4))
    draw.NoTexture()
    surface.SetDrawColor(c[1], c[2], c[3], a)
    for i = 0, seg - 1 do
        local d1 = math.rad(a1 + (a2 - a1) * i / seg - 90)
        local d2 = math.rad(a1 + (a2 - a1) * (i + 1) / seg - 90)
        local c1, s1, c2, s2 = math.cos(d1), math.sin(d1), math.cos(d2), math.sin(d2)
        pts[1].x, pts[1].y = cx + c1 * r, cy + s1 * r
        pts[2].x, pts[2].y = cx + c2 * r, cy + s2 * r
        pts[3].x, pts[3].y = cx + c2 * (r - ep), cy + s2 * (r - ep)
        pts[4].x, pts[4].y = cx + c1 * (r - ep), cy + s1 * (r - ep)
        surface.DrawPoly(pts)
    end
end

local aiguille = { {}, {}, {} }
local function dessinerAiguille(cx, cy, r, angle, c, a)
    local d = math.rad(angle - 90)
    local dx, dy = math.cos(d), math.sin(d)
    local px, py = -dy, dx
    local l = S(3)
    aiguille[1].x, aiguille[1].y = cx + dx * r, cy + dy * r
    aiguille[2].x, aiguille[2].y = cx + px * l, cy + py * l
    aiguille[3].x, aiguille[3].y = cx - px * l, cy - py * l
    draw.NoTexture()
    surface.SetDrawColor(c[1], c[2], c[3], a)
    surface.DrawPoly(aiguille)
end

local function pastilles(n, total, x, y, couleur, vide, a)
    local d, ecart = S(10), S(6)
    local w = total * d + (total - 1) * ecart
    for i = 1, total do
        local px = x - w / 2 + (i - 1) * (d + ecart)
        H.Boite(px, y, d, d, S(3), i <= n and couleur or vide, a)
    end
end

hook.Add("HUDPaint", "LPPolice.Crochetage", function()
    local t = CurTime()
    local e = etat
    if not e and not (fin and t - fin.t < 2.5) then return end
    local P = U.P
    local cx, cy = ScrW() / 2, ScrH() / 2 + S(40)
    local montee = U.Sortie((t - apparition) / 0.25)
    local a = 255
    if not e then a = 255 * math.Clamp((2.5 - (t - fin.t)) / 0.5, 0, 1) end
    local w, h = S(300), S(330)
    local x, y = cx - w / 2, cy - S(190) + (1 - montee) * S(16)
    H.BoiteBord(x, y, w, h, S(18), C.Fond, C.Bord, a * 0.96)
    H.Boite(x + S(18), y - S(1), S(30), S(3), S(1), C.Ambre, a)        -- onglet

    local menottes = e and e.menottes or (fin and fin.menottes)
    H.Texte(menottes and "CROCHETER LES MENOTTES" or "FORCER LA PORTIÈRE", P.Label, cx, y + S(16), C.Gris, a, 1)

    local rcx, rcy, r = cx, y + S(150), S(86)
    local fl = math.Clamp(1 - (t - flash.t) / 0.35, 0, 1)
    arc(rcx, rcy, r, S(10), 0, 360, C.Champ, a)
    if e then
        arc(rcx, rcy, r, S(10), e.zoneA, e.zoneA + e.zoneL, C.Ambre, a)
        local angle = math.max(0, (t - e.depart) * e.vitesse)
        if t < e.depart then
            -- compte à rebours : l'aiguille attend en haut, pulsation
            local p = 1 - (e.depart - t) / 0.7
            arc(rcx, rcy, r + S(6), S(2), 0, 360 * math.Clamp(p, 0, 1), C.Gris, a * 0.6)
        end
        dessinerAiguille(rcx, rcy, r - S(2), math.min(angle, 360), C.Texte, a)
        H.Rond(rcx, rcy, S(7), C.Texte, a)
        H.Rond(rcx, rcy, S(3), C.Fond, a)
    else
        H.Icone(fin.succes and "unlock" or "lock", rcx, rcy, S(34), fin.succes and C.Vert or C.Rouge, a)
    end
    if fl > 0 then arc(rcx, rcy, r + S(2), S(14), 0, 360, flash.c, a * fl * 0.55) end

    if e then
        pastilles(e.reussites, e.total, cx, y + S(256), C.Vert, C.Champ, a)
        local restantes = e.erreursMax + 1 - e.erreurs
        H.Texte(restantes > 1 and (restantes .. " essais avant que ça coince") or "Dernier essai", P.Petit, cx, y + S(272), restantes > 1 and C.Gris or C.RougeC, a, 1)
        local touche = string.upper(input.LookupBinding("+jump") or "ESPACE")
        local use = string.upper(input.LookupBinding("+use") or "E")
        H.Texte(touche .. " dans la zone  ·  " .. use .. " pour abandonner", P.Petit, cx, y + S(298), C.Doux, a, 1)
    else
        H.Texte(fin.texte, P.Gras, cx, y + S(262), fin.succes and C.VertC or C.RougeC, a, 1)
    end
end)

-- la personne dont on crochète les menottes : petit bandeau
hook.Add("HUDPaint", "LPPolice.CrochetageVictime", function()
    local moi = LocalPlayer()
    if not IsValid(moi) or not IsValid(moi:GetNW2Entity("LPPol_CrochetePar")) then return end
    local P = U.P
    local texte = "On crochète tes menottes… ne bouge pas."
    local w = H.Largeur(texte, P.Gras) + S(50)
    local x, y = (ScrW() - w) / 2, ScrH() - S(230)
    H.BoiteBord(x, y, w, S(40), S(20), C.Fond, C.Bord, 235)
    H.Rond(x + S(22), y + S(20), S(5), C.Ambre, 255)
    H.Texte(texte, P.Gras, x + S(36), y + S(11), C.Texte, 255)
end)

