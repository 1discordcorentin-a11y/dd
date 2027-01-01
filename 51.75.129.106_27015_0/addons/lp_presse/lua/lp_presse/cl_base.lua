-- oink.industries
-- lua source: addons/lp_presse/lua/lp_presse/cl_base.lua
--[[-------------------------------------------------------------------------
    lp_presse : client — polices, couleurs, état reçu, flash info, annonces, carte de presse, sujets à l'écran,
    réglage des objets en main (lp_presse_reglage)
---------------------------------------------------------------------------]]
local P = LPPresse
local cfg = P.Config
local floor, min, max, sin, Clamp = math.floor, math.min, math.max, math.sin, math.Clamp

---------------------------------------------------------------- style
P.C = {
    Fond = Color(11, 20, 40, 246), Carte = Color(19, 30, 54), Carte2 = Color(27, 41, 66), Ligne = Color(34, 48, 77),
    Texte = Color(243, 239, 227), Gris = Color(155, 164, 185), Doux = Color(155, 164, 185),
    Rouge = Color(229, 40, 58), RougeF = Color(170, 22, 38), Blanc = Color(255, 255, 255), Vert = Color(52, 199, 120),
    Ambre = Color(255, 176, 32), Or = Color(198, 163, 94),
}
local C = P.C

local echelle = 1
function P.S(v) return floor(v * echelle + 0.5) end
local S = P.S
local POL = { [500] = "LP Manrope Medium", [600] = "LP Manrope SemiBold", [700] = "LP Manrope Bold", [800] = "LP Manrope ExtraBold" }
local DEFS = { Titre = { 800, 26 }, Grand = { 800, 20 }, Moyen = { 700, 17 }, Texte = { 500, 16 }, TexteG = { 600, 16 },
    Petit = { 600, 13 }, Badge = { 800, 12 }, Flash = { 800, 22 }, FlashT = { 600, 19 }, Lecture = { 500, 18 }, Mono = { 700, 15 } }
P.F = {}
local function polices()
    echelle = math.max(0.7, ScrH() / 1080)
    for nom, d in pairs(DEFS) do
        surface.CreateFont("LPPresse." .. nom, { font = POL[d[1]] or "Roboto", size = S(d[2]), weight = d[1], extended = true, antialias = true })
        P.F[nom] = "LPPresse." .. nom
    end
end
polices()
hook.Add("OnScreenSizeChanged", "LPPresse.Polices", polices)

function P.Texte(t, f, x, y, c, ax, ay) return draw.SimpleText(t, f, x, y, c, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP) end
function P.Boite(r, x, y, w, h, c) draw.RoundedBox(r, x, y, w, h, c) end

-- découpe un texte en lignes de largeur w
function P.Lignes(texte, police, w, maxLignes)
    surface.SetFont(police)
    local lignes = {}
    for para in (texte .. "\n"):gmatch("(.-)\n") do
        local ligne = ""
        for mot in para:gmatch("%S+") do
            local essai = ligne == "" and mot or (ligne .. " " .. mot)
            if surface.GetTextSize(essai) > w and ligne ~= "" then
                lignes[#lignes + 1] = ligne
                ligne = mot
            else
                ligne = essai
            end
        end
        lignes[#lignes + 1] = ligne
        if maxLignes and #lignes >= maxLignes then break end
    end
    return lignes
end

-- logo du média (pastille rouge « LI » + nom)
function P.Logo(x, y, h, alpha)
    alpha = alpha or 255
    local r = Color(C.Rouge.r, C.Rouge.g, C.Rouge.b, alpha)
    draw.RoundedBox(floor(h * 0.22), x, y, h, h, r)
    draw.SimpleText("LI", P.F.Badge, x + h / 2, y + h / 2, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    surface.SetFont(P.F.Moyen)
    draw.SimpleText(cfg.Media:upper(), P.F.Moyen, x + h + S(8), y + h / 2, Color(255, 255, 255, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return h + S(8) + surface.GetTextSize(cfg.Media:upper())
end

function P.Son(nom)
    local chemins = { flash = "lp_presse/flash.wav", info = "lp_presse/info.wav" }
    local s = chemins[nom]
    if s and file.Exists("sound/" .. s, "GAME") then surface.PlaySound(s) else surface.PlaySound("buttons/blip1.wav") end
end

---------------------------------------------------------------- état reçu du serveur
P.Liste = P.Liste or {}
P.Droits = P.Droits or { journaliste = false, staff = false }
P.Corps = P.Corps or {}
net.Receive("LPPresse.Liste", function()
    local l = {}
    for i = 1, net.ReadUInt(6) do
        l[i] = { id = net.ReadUInt(32), titre = net.ReadString(), chapo = net.ReadString(), auteur = net.ReadString(),
            cat = net.ReadUInt(3), publie = net.ReadUInt(32), vues = net.ReadUInt(32), moi = net.ReadBool() }
    end
    P.Liste = l
    P.Droits = { journaliste = net.ReadBool(), staff = net.ReadBool() }
    hook.Run("LPPresse_Liste")
end)
net.Receive("LPPresse.Article", function()
    local id, ok, texte, retirer = net.ReadUInt(32), net.ReadBool(), net.ReadString(), net.ReadBool()
    P.Corps[id] = { ok = ok, texte = texte, retirer = retirer }
    hook.Run("LPPresse_Article", id)
end)
net.Receive("LPPresse.Redaction", function()
    local ok, msg = net.ReadBool(), net.ReadString()
    hook.Run("LPPresse_Redaction", ok, msg)
    if msg ~= "" then notification.AddLegacy(msg, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 5) end
end)

function P.Action(op, ecrire)
    net.Start("LPPresse.Action")
    net.WriteUInt(op, P.BITS)
    if ecrire then ecrire() end
    net.SendToServer()
end
function P.DemanderListe() P.Action(P.OP.LISTE) end
function P.Lire(id) P.Action(P.OP.LIRE, function() net.WriteUInt(id, 32) end) end

function P.Quand(t)
    local d = os.time() - (t or 0)
    if d < 60 then return "à l'instant" end
    if d < 3600 then return "il y a " .. floor(d / 60) .. " min" end
    if d < 86400 then return "il y a " .. floor(d / 3600) .. " h" end
    return os.date("%d/%m à %H:%M", t)
end

-- directs en cours (NW2 des joueurs)
function P.DirectsEnCours()
    local l = {}
    for _, p in ipairs(player.GetAll()) do if p:GetNW2Bool("lpp_direct", false) then l[#l + 1] = p end end
    return l
end

---------------------------------------------------------------- nouvel article / direct : ligne de chat
net.Receive("LPPresse.Nouveau", function()
    local id, titre, cat = net.ReadUInt(32), net.ReadString(), net.ReadUInt(3)
    if cat == 7 then
        chat.AddText(C.Rouge, "● EN DIRECT ", C.Blanc, cfg.Media .. " : ", C.Texte, titre, C.Gris, "  (appli " .. cfg.Media .. " ou !presse)")
    else
        local c = cfg.Categories[cat] or cfg.Categories[1]
        chat.AddText(C.Rouge, "[" .. cfg.Media .. "] ", Color(c.couleur[1], c.couleur[2], c.couleur[3]), c.nom .. " · ", C.Texte, titre,
            C.Gris, "  (appli " .. cfg.Media .. " ou !presse)")
        P.Son("info")
    end
    hook.Run("LPPresse_Nouveau", id, titre, cat)
end)

---------------------------------------------------------------- flash info (bandeau en haut au centre)
local flash
net.Receive("LPPresse.Flash", function()
    flash = { texte = net.ReadString(), auteur = net.ReadString(), t0 = RealTime() }
    P.Son("flash")
    chat.AddText(C.Rouge, "FLASH INFO ", C.Blanc, cfg.Media .. " : ", C.Texte, flash.texte)
end)

local function sortie(t) t = Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
hook.Add("HUDPaint", "LPPresse.Flash", function()
    if not flash then return end
    local t = RealTime() - flash.t0
    local duree = cfg.Flash.Duree
    if t > duree then flash = nil if LPHud and LPHud.HautY then LPHud.HautY("lp_presse_flash", 0, 15) end return end
    local e = sortie(t / 0.45) * (1 - sortie((t - duree + 0.5) / 0.5))
    local w = min(ScrW() - S(80), S(860))
    local h = S(64)
    local x = ScrW() / 2 - w / 2
    local y = (LPHud and LPHud.HautY) and LPHud.HautY("lp_presse_flash", h, 15) or S(14)
    y = y - S(20) * (1 - e)
    local disposition = LPHud and LPHud.Disposition
    local px, py, zoom = x, y, 1
    if disposition then px, py, zoom = disposition.Debut("lp_presse_flash", x, y, w, h, 0.5, 0) end
    local a = 255 * e
    local bw = S(150)
    draw.RoundedBoxEx(S(10), x, y, bw, h, Color(C.Rouge.r, C.Rouge.g, C.Rouge.b, a), true, false, true, false)
    local pulse = 0.55 + 0.45 * sin(RealTime() * 6)
    draw.RoundedBox(S(5), x + S(16), y + h / 2 - S(5), S(10), S(10), Color(255, 255, 255, a * pulse))
    draw.SimpleText("FLASH", P.F.Flash, x + S(34), y + S(10), Color(255, 255, 255, a))
    draw.SimpleText("INFO", P.F.Badge, x + S(36), y + S(38), Color(255, 220, 224, a))
    draw.RoundedBoxEx(S(10), x + bw, y, w - bw, h, Color(C.Fond.r, C.Fond.g, C.Fond.b, 240 * e), false, true, false, true)
    -- texte défilant s'il est trop long
    local tx, tw = x + bw + S(18), w - bw - S(36)
    surface.SetFont(P.F.FlashT)
    local lw = surface.GetTextSize(flash.texte)
    local decal = 0
    if lw > tw then decal = Clamp((t - 1.5) * S(60), 0, lw - tw) end
    render.SetScissorRect(px + (tx-x)*zoom, py, px + (tx-x+tw)*zoom, py + h*zoom, true)
    draw.SimpleText(flash.texte, P.F.FlashT, tx - decal, y + S(12), Color(255, 255, 255, a))
    render.SetScissorRect(0, 0, 0, 0, false)
    draw.SimpleText(cfg.Media .. " · " .. flash.auteur, P.F.Petit, tx, y + S(40), Color(C.Gris.r, C.Gris.g, C.Gris.b, a))
    -- barre de temps
    draw.RoundedBox(0, x + bw, y + h - S(3), (w - bw - S(10)) * (1 - t / duree), S(3), Color(C.Rouge.r, C.Rouge.g, C.Rouge.b, a))
    if disposition then disposition.Fin() end
end)

---------------------------------------------------------------- carte de presse
local carte
net.Receive("LPPresse.Carte", function()
    local nom, numero, modele, montree = net.ReadString(), net.ReadString(), net.ReadString(), net.ReadBool()
    if IsValid(carte) then carte:Remove() end
    local w, h = S(430), S(250)
    carte = vgui.Create("DPanel")
    carte:SetSize(w, h)
    carte:SetPos(ScrW() / 2 - w / 2, ScrH() - h - S(190))
    carte.t0 = RealTime()
    carte:SetMouseInputEnabled(false)
    local mp = vgui.Create("DModelPanel", carte)
    mp:SetPos(S(18), S(66))
    mp:SetSize(S(120), S(150))
    mp:SetModel(util.IsValidModel(modele) and modele or "models/player/group01/male_01.mdl")
    mp:SetMouseInputEnabled(false)
    local ent = mp.Entity
    if IsValid(ent) then
        local os_ = ent:LookupBone("ValveBiped.Bip01_Head1")
        local tete = os_ and ent:GetBonePosition(os_) or Vector(0, 0, 64)
        mp:SetLookAt(tete)
        mp:SetCamPos(tete + Vector(26, 0, 0))
        mp:SetFOV(38)
        ent:SetEyeTarget(tete + Vector(30, 0, 0))
        mp.LayoutEntity = function() end
    end
    carte.Paint = function(self, pw, ph)
        local t = RealTime() - self.t0
        if t > 7 then self:Remove() return end
        local a = 255 * sortie(t / 0.3) * (1 - sortie((t - 6.6) / 0.4))
        self:SetAlpha(a)
        draw.RoundedBox(S(14), 0, 0, pw, ph, Color(244, 242, 238))
        draw.RoundedBoxEx(S(14), 0, 0, pw, S(52), C.Rouge, true, true, false, false)
        draw.SimpleText("CARTE DE PRESSE", P.F.Grand, S(18), S(26), C.Blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(cfg.Media:upper(), P.F.Badge, pw - S(18), S(26), Color(255, 225, 228), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.RoundedBox(S(8), S(16), S(64), S(124), S(154), Color(220, 216, 208))
        local x = S(156)
        draw.SimpleText("NOM", P.F.Badge, x, S(70), Color(120, 116, 110))
        draw.SimpleText(nom, P.F.Moyen, x, S(86), Color(20, 22, 28))
        draw.SimpleText("FONCTION", P.F.Badge, x, S(118), Color(120, 116, 110))
        draw.SimpleText("Journaliste reporter", P.F.Texte, x, S(134), Color(20, 22, 28))
        draw.SimpleText("N° DE CARTE", P.F.Badge, x, S(166), Color(120, 116, 110))
        draw.SimpleText(numero, P.F.Mono, x, S(182), Color(20, 22, 28))
        draw.SimpleText(montree and "Carte présentée" or "Ta carte", P.F.Petit, pw - S(18), ph - S(22), Color(150, 146, 140), TEXT_ALIGN_RIGHT)
    end
end)

---------------------------------------------------------------- sujets (journalistes) : repères et progression
P.SujetsCl = P.SujetsCl or {}
net.Receive("LPPresse.Sujets", function()
    local l, t = {}, CurTime()
    for i = 1, net.ReadUInt(4) do
        l[i] = { id = net.ReadUInt(16), titre = net.ReadString(), pos = net.ReadVector(), age = net.ReadUInt(16), prime = net.ReadUInt(16),
            couvert = net.ReadUInt(8), paye = net.ReadBool(), recu = t }
    end
    P.SujetsCl = l
    hook.Run("LPPresse_Sujets")
end)

local function journaliste() return P.EstJournaliste(LocalPlayer()) end
hook.Add("HUDPaint", "LPPresse.Sujets", function()
    if #P.SujetsCl == 0 or not journaliste() then return end
    local lp = LocalPlayer()
    local enDirect = lp:GetNW2Bool("lpp_direct", false)
    local pos = lp:GetPos()
    local proche
    for _, s in ipairs(P.SujetsCl) do
        if not s.paye then
            local d = pos:Distance(s.pos)
            local ec = (s.pos + Vector(0, 0, 70)):ToScreen()
            if ec.visible then
                local a = Clamp(255 - (d - 6000) / 20, 90, 255)
                draw.RoundedBox(S(9), ec.x - S(9), ec.y - S(9), S(18), S(18), Color(C.Rouge.r, C.Rouge.g, C.Rouge.b, a))
                draw.SimpleText("LI", P.F.Badge, ec.x, ec.y, Color(255, 255, 255, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleTextOutlined(s.titre, P.F.Petit, ec.x, ec.y + S(14), Color(255, 255, 255, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, a * 0.6))
                draw.SimpleTextOutlined(math.Round(d * 0.0254) .. " m", P.F.Badge, ec.x, ec.y + S(30), Color(C.Gris.r, C.Gris.g, C.Gris.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, a * 0.6))
            end
            if d <= cfg.Sujets.Rayon then proche = s end
        end
    end
    if not proche then return end
    -- progression sur place (estimée entre deux mises à jour du serveur)
    local fait = proche.couvert + (enDirect and floor(CurTime() - proche.recu) or 0)
    fait = min(fait, cfg.Sujets.Temps)
    local w, h = S(360), S(46)
    local x = ScrW() / 2 - w / 2
    local y = (LPHud and LPHud.BasY) and LPHud.BasY("lp_presse_sujet", h, 40) or (ScrH() * 0.74)
    draw.RoundedBox(S(10), x, y, w, h, C.Fond)
    draw.SimpleText(enDirect and "Sujet en cours de tournage" or "Lance le direct pour couvrir le sujet", P.F.Petit, x + S(14), y + S(8), enDirect and C.Texte or C.Ambre)
    draw.RoundedBox(S(3), x + S(14), y + S(30), w - S(28), S(6), C.Ligne)
    draw.RoundedBox(S(3), x + S(14), y + S(30), (w - S(28)) * fait / cfg.Sujets.Temps, S(6), C.Rouge)
    draw.SimpleText(fait .. " / " .. cfg.Sujets.Temps .. " s", P.F.Badge, x + w - S(14), y + S(8), C.Gris, TEXT_ALIGN_RIGHT)
end)

---------------------------------------------------------------- réglage des objets en main
-- Repère (05/12, 1.0.4) : l'orientation des os de la main change selon l'animation ; on prend donc la direction du
-- regard du joueur (lacet + tangage limité) et seulement la POSITION d'un os : tête pour la caméra (sur l'épaule
-- droite), main droite pour le micro. pos / ang : décalage dans ce repère (x devant, y gauche, z haut).
P.Reglages = P.Reglages or {
    [cfg.Armes.Camera] = { os = "ValveBiped.Bip01_Head1", pos = Vector(1, -8.5, -2.5), ang = Angle(0, 0, 0), echelle = 1, tangage = 0.6 },
    [cfg.Armes.Micro] = { os = "ValveBiped.Bip01_R_Hand", pos = Vector(-1.5, 0, 0.5), ang = Angle(-40, 0, 0), echelle = 1, tangage = 0.3 },
}
function P.PlacerEnMain(ply, classe)
    local r = P.Reglages[classe]
    if not r then return end
    local os_ = ply:LookupBone(r.os)
    local base = os_ and ply:GetBonePosition(os_)
    if not base or base == ply:GetPos() then base = ply:EyePos() end
    local a = ply:EyeAngles()
    a = Angle(math.Clamp(a.p, -60, 60) * (r.tangage or 1), a.y, 0)
    return LocalToWorld(r.pos, r.ang, base, a)
end
concommand.Add("lp_presse_reglage", function(_, _, a)
    local nom = ({ camera = cfg.Armes.Camera, micro = cfg.Armes.Micro })[a[1] or ""]
    if not nom or #a < 7 then
        return print("lp_presse_reglage <camera|micro> x y z pitch yaw roll [échelle]  (x devant, y gauche, z haut ; repère du regard)")
    end
    local n = function(i) return tonumber(a[i]) or 0 end
    local r = P.Reglages[nom]
    r.pos, r.ang, r.echelle = Vector(n(2), n(3), n(4)), Angle(n(5), n(6), n(7)), tonumber(a[8]) or 1
    print(string.format("À m'envoyer : %s pos = Vector(%s, %s, %s), ang = Angle(%s, %s, %s), echelle = %s", a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8] or "1"))
end)

-- commande de chat !presse / !journal (même sans téléphone)
hook.Add("OnPlayerChat", "LPPresse.Commande", function(ply, texte)
    if ply ~= LocalPlayer() then return end
    local t = string.lower(string.Trim(texte or ""))
    if t == "!presse" or t == "/presse" or t == "!journal" or t == "!redaction" then
        if P.OuvrirRedaction then P.OuvrirRedaction() end
        return true
    end
end)
concommand.Add("lp_presse", function() if P.OuvrirRedaction then P.OuvrirRedaction() end end)

-- diagnostic du pack de contenu (console du joueur) : lp_presse_diag
concommand.Add("lp_presse_diag", function()
    print("lp_presse " .. tostring(P.Version) .. " (client)")
    for _, m in ipairs({ cfg.Modeles.Camera, cfg.Modeles.Micro }) do
        print(string.format("  %s : fichier %s, modèle valide %s", m, tostring(file.Exists(m, "GAME")), tostring(util.IsValidModel(m))))
    end
    print("  sons : flash " .. tostring(file.Exists("sound/lp_presse/flash.wav", "GAME")) .. ", info " .. tostring(file.Exists("sound/lp_presse/info.wav", "GAME")))
    print("  → « fichier false » : le pack « Liberty Paris - Presse » n'est pas chez toi (Workshop / collection).")
end)

