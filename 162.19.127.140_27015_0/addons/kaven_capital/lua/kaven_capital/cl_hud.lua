-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/cl_hud.lua








local KC = KavenCapital

local C = {
    encre = Color(7, 17, 21),
    fond = Color(15, 42, 51, 245),
    fond2 = Color(22, 60, 72, 245),
    lagon = Color(34, 201, 190),
    lagonClair = Color(127, 232, 220),
    or_ = Color(255, 209, 102),
    brique = Color(240, 106, 90),
    violet = Color(183, 140, 242),
    azur = Color(78, 168, 240),
    craie = Color(244, 247, 243),
    craieDouce = Color(207, 224, 220),
    craieFaible = Color(159, 185, 181),
}
KC.Couleurs = C

local GENRES = {
    dossier = C.violet, offre = C.violet, mauvais = C.brique, faillite = C.brique, attention = C.or_,
    bon = C.lagon, livraison = C.lagon, argent = C.or_, achat = C.or_, rang = C.or_, info = C.azur,
}

local function s(px) return math.floor(px * ScrH() / 1080 + 0.5) end

local OMBRE = Color(7, 17, 21, 230)


local function pourTitre(txt)
    return (tostring(txt or ""):gsub("\194\160", " "):gsub("\226\128\175", " "))
end


local function carte(x, y, w, h, fond, r)
    r = r or s(16)
    local o = s(3)
    draw.RoundedBox(r, x, y + s(5), w, h, OMBRE)
    draw.RoundedBox(r, x, y, w, h, C.encre)
    draw.RoundedBox(r - o, x + o, y + o, w - o * 2, h - o * 2, fond or C.fond)
end
KC.DessinerCarte = carte

local function pastille(txt, x, y, couleur, police)
    police = police or "KC_Titre14"
    surface.SetFont(police)
    local tw, th = surface.GetTextSize(txt)
    local w, h = tw + s(22), th + s(8)
    local o = s(2)
    draw.RoundedBox(h / 2, x, y + s(3), w, h, C.encre)
    draw.RoundedBox(h / 2, x, y, w, h, C.encre)
    draw.RoundedBox(h / 2 - o, x + o, y + o, w - o * 2, h - o * 2, couleur)
    draw.SimpleText(txt, police, x + w / 2, y + h / 2, C.encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return w, h
end


local function lignes(txt, police, largeur, max)
    surface.SetFont(police)
    local res, cur = {}, ""
    for mot in tostring(txt):gmatch("%S+") do
        local essai = cur == "" and mot or (cur .. " " .. mot)
        if surface.GetTextSize(essai) > largeur and cur ~= "" then
            res[#res + 1] = cur
            cur = mot
            if #res >= (max or 3) then break end
        else
            cur = essai
        end
    end
    if cur ~= "" and #res < (max or 3) then res[#res + 1] = cur end
    return res
end


KC.Toasts = KC.Toasts or {}



local VERS_KVN = {
    dossier = "attention", offre = "attention", mauvais = "erreur", faillite = "erreur", attention = "attention",
    bon = "succes", livraison = "succes", argent = "argent", achat = "succes", rang = "xp", info = "info",
}

local function versKvnNotif(n)
    local cv = GetConVar("kvn_notifs")
    if not (KvnNotif and KvnNotif.Ajouter and KvnNotif.Config and cv and cv:GetBool()) then return false end
    local titre, texte = n.titre or "Kaven Capital", n.texte ~= "" and n.texte or nil
    local spec = { genre = VERS_KVN[n.genre] or "info", duree = n.duree }

    surface.SetFont("KvnNotif.Label")
    local place = (KvnNotif.Config.Largeur - 90) * ScrH() / 1080 * (KvnNotif.Config.Echelle or 1)
    if n.genre == "dossier" then
        spec.label, spec.texte = "Nouveau dossier", titre .. (texte and ("\n" .. texte) or "")
    elseif surface.GetTextSize(string.upper(titre)) <= place then
        spec.label, spec.texte = titre, texte
    else
        spec.label, spec.texte = "Kaven Capital", titre .. (texte and ("\n" .. texte) or "")
    end
    KvnNotif.Ajouter(spec)
    return true
end

function KC.Toast(n)
    if versKvnNotif(n) then return end
    n.debut = SysTime()
    n.duree = n.duree or 6
    table.insert(KC.Toasts, 1, n)
    while #KC.Toasts > 4 do table.remove(KC.Toasts) end
    if n.son then KC.Son(n.son) end
    if KC.ReveillerHUD then KC.ReveillerHUD() end
end

local function dessinerToasts()
    local w = s(400)
    local x0 = ScrW() - w - s(24)
    local y = s(120)
    for i = #KC.Toasts, 1, -1 do
        if SysTime() - KC.Toasts[i].debut > KC.Toasts[i].duree then table.remove(KC.Toasts, i) end
    end
    for _, n in ipairs(KC.Toasts) do
        local t = SysTime() - n.debut
        local entree = math.Clamp(t / 0.35, 0, 1)
        entree = 1 - (1 - entree) ^ 3
        local sortie = math.Clamp((n.duree - t) / 0.4, 0, 1)
        local x = x0 + (1 - entree) * (w + s(40))
        if n._w ~= w then n._w, n._tl, n._titre = w, lignes(n.texte or "", "KC_Texte14", w - s(92), 2), pourTitre(n.titre) end
        local tl = n._tl
        local h = s(52) + #tl * s(19)
        surface.SetAlphaMultiplier(sortie)
        carte(x, y, w, h)
        local col = GENRES[n.genre] or C.azur
        draw.RoundedBox(s(12), x + s(14), y + s(14), s(44), s(44), C.encre)
        draw.RoundedBox(s(10), x + s(16), y + s(16), s(40), s(40), col)
        draw.SimpleText(n.genre == "dossier" and "!" or (n.genre == "mauvais" or n.genre == "faillite") and "!" or (n.genre == "argent" or n.genre == "achat") and "$" or "i",
            "KC_Titre22", x + s(36), y + s(36), C.encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(n._titre, "KC_Titre17", x + s(72), y + s(14), C.craie)
        for k, l in ipairs(tl) do
            draw.SimpleText(l, "KC_Texte14", x + s(72), y + s(22) + k * s(19), C.craieDouce)
        end
        surface.SetAlphaMultiplier(1)
        y = y + (h + s(16)) * sortie
    end
end


KC.Annonces = KC.Annonces or {}

local LIBELLES_ANNONCE = {
    convoi = { "CONVOI", C.brique }, achat = { "RACHAT", C.or_ }, faillite = { "SAISIE", C.brique },
    actu = { "EN VILLE", C.lagon }, rang = { "FORTUNE", C.violet }, info = { "KAVEN", C.azur },
}


net.Receive("kcap_annonce", function()
    local txt = net.ReadString()
    local genre = net.ReadString()
    if not KC.EstEntrepreneur(LocalPlayer()) then return end
    table.insert(KC.Annonces, { texte = txt, genre = genre, debut = SysTime(), duree = genre == "convoi" and 10 or 8 })
    if genre == "convoi" then surface.PlaySound("ambient/alarms/klaxon1.wav") elseif genre == "faillite" then surface.PlaySound("buttons/button8.wav") else surface.PlaySound("friends/friend_join.wav") end
    MsgC(Color(34, 201, 190), "[Kaven] ", Color(230, 240, 238), txt .. "\n")
    if KC.ReveillerHUD then KC.ReveillerHUD() end
end)

local function dessinerAnnonce()
    local a = KC.Annonces[1]
    if not a then return end

    if not KC.EstEntrepreneur(LocalPlayer()) then table.Empty(KC.Annonces) return end
    local t = SysTime() - a.debut
    if t > a.duree then table.remove(KC.Annonces, 1) return end
    local alpha = math.min(math.Clamp(t / 0.3, 0, 1), math.Clamp((a.duree - t) / 0.5, 0, 1))
    local lib = LIBELLES_ANNONCE[a.genre] or LIBELLES_ANNONCE.info
    local w = math.min(s(900), ScrW() - s(80))
    if a._w ~= w then a._w, a._tl = w, lignes(a.texte, "KC_Texte16", w - s(190), 2) end
    local tl = a._tl
    local h = s(28) + #tl * s(22)
    local x = ScrW() / 2 - w / 2
    local y = s(24) - (1 - math.Clamp(t / 0.3, 0, 1)) * s(40)
    surface.SetAlphaMultiplier(alpha)
    carte(x, y, w, h, C.fond, s(18))
    local pw = pastille(lib[1], x + s(16), y + h / 2 - s(15), lib[2])
    for k, l in ipairs(tl) do
        draw.SimpleText(l, "KC_Texte16", x + s(30) + pw, y + s(14) + (k - 1) * s(22), C.craie)
    end
    surface.SetAlphaMultiplier(1)
end


KC.MissionClient = KC.MissionClient or nil

net.Receive("kcap_mission", function()
    local m
    if net.ReadBool() then
        m = {
            etape = net.ReadString(), type = net.ReadString(), cibleNom = net.ReadString(), produit = net.ReadString(),
            lots = net.ReadUInt(4), cible = net.ReadVector(), progression = net.ReadFloat(), restant = net.ReadFloat(),
            vehicule = net.ReadBool(), averti = net.ReadBool(), convoi = net.ReadBool(),
        }
        m.recu = CurTime()
    end
    local charge = net.ReadUInt(4)
    local volee = net.ReadBool()
    local ancien = KC.MissionClient
    KC.MissionClient = m
    KC.ChargeClient = { n = charge, volee = volee }
    if KC.ReveillerHUD then KC.ReveillerHUD() end
    if ancien and not m then KC.Son("livraison") end
end)

local function fleche(cx, cy, r, angle, col)
    local pts = {}
    local base = { { 0, -1 }, { 0.62, 0.72 }, { 0, 0.34 }, { -0.62, 0.72 } }
    local ca, sa = math.cos(math.rad(angle)), math.sin(math.rad(angle))
    for i, p in ipairs(base) do
        local x, y = p[1] * r, p[2] * r
        pts[i] = { x = cx + x * ca - y * sa, y = cy + x * sa + y * ca }
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(pts)
end

local function dessinerMission()
    local m = KC.MissionClient
    local ch = KC.ChargeClient
    if not m and not (ch and ch.n > 0) then return end
    local ply = LocalPlayer()
    local w, h = s(380), s(150)
    local x, y = ScrW() - w - s(24), ScrH() * 0.42
    if not m then

        local cle = (ch.volee and "v" or "n") .. w
        if ch._cle ~= cle then
            ch._cle = cle
            ch._tl = lignes(ch.volee and "Marchandise d'un autre : un entrepreneur la garde dans son stock le plus bas. /lacher pour la poser." or "Ramène-la à ton établissement. /lacher pour la poser.", "KC_Texte14", w - s(36), 2)
        end
        local tl = ch._tl
        h = s(56) + #tl * s(19)
        carte(x, y, w, h)
        pastille(ch.volee and "MARCHANDISE VOLÉE" or "MARCHANDISE", x + s(16), y + s(14), ch.volee and C.brique or C.or_)
        for k, l in ipairs(tl) do draw.SimpleText(l, "KC_Texte14", x + s(18), y + s(28) + k * s(19), C.craieDouce) end
        return
    end
    local collecte = m.etape == "collecte"
    local restant = math.max(0, m.restant - (CurTime() - m.recu))
    local dist = ply:GetPos():Distance(m.cible) * 0.01905
    carte(x, y, w, h)
    pastille(m.convoi and "CONVOI" or "MISSION", x + s(16), y + s(14), m.convoi and C.brique or C.lagon)
    draw.SimpleText(string.format("%d:%02d", math.floor(restant / 60), math.floor(restant % 60)), "KC_Titre17", x + w - s(18), y + s(18), restant < 120 and C.brique or C.craieDouce, TEXT_ALIGN_RIGHT)

    local service = m.etape == "service"
    m._titre = m._titre or pourTitre(service and m.cibleNom or ((collecte and "1/2  Chargement : " or "2/2  Livraison : ") .. m.cibleNom))
    draw.SimpleText(m._titre, "KC_Titre17", x + s(18), y + s(52), C.craie)
    draw.SimpleText(service and m.produit or (m.lots .. " lot" .. (m.lots > 1 and "s" or "") .. " · " .. m.produit), "KC_Texte14", x + s(18), y + s(78), C.craieDouce)

    local dir = (m.cible - ply:GetPos()):Angle().y
    local ecart = math.NormalizeAngle(ply:EyeAngles().y - dir)
    draw.RoundedBox(s(14), x + w - s(70), y + s(62), s(52), s(52), C.encre)
    draw.RoundedBox(s(12), x + w - s(68), y + s(64), s(48), s(48), C.fond2)
    fleche(x + w - s(44), y + s(88), s(16), ecart, dist < 12 and C.lagon or C.or_)
    draw.SimpleText(dist < 1000 and (math.floor(dist) .. " m") or string.format("%.1f km", dist / 1000), "KC_Titre17", x + s(18), y + s(104), C.or_)

    local by = y + h - s(22)
    if m.progression > 0 then
        draw.RoundedBox(s(6), x + s(18), by, w - s(36), s(12), C.encre)
        draw.RoundedBox(s(6), x + s(18), by, (w - s(36)) * math.Clamp(m.progression, 0, 1), s(12), C.lagon)
        draw.SimpleText(service and "Sur place…" or (collecte and "Chargement…" or "Déchargement…"), "KC_Texte14", x + w / 2, by - s(4), C.lagonClair, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    elseif m.averti then
        draw.SimpleText("Il faut être au volant d'un véhicule.", "KC_Gras16", x + s(18), by - s(4), C.brique)
    elseif not collecte and not service and ch and ch.n == 0 then
        draw.SimpleText("Tes caisses sont tombées : récupère-les (E).", "KC_Gras16", x + s(18), by - s(4), C.brique)
    elseif m.convoi and not collecte then
        draw.SimpleText("Convoi annoncé aux entrepreneurs : ouvre l'œil.", "KC_Texte14", x + s(18), by - s(4), C.or_)
    end
end




local accroche = false
local function besoin()
    return #KC.Toasts > 0 or #KC.Annonces > 0 or KC.MissionClient ~= nil or (KC.ChargeClient ~= nil and KC.ChargeClient.n > 0)
end

local function peindre()
    if not besoin() then
        hook.Remove("HUDPaint", "KavenCapital_HUD")
        accroche = false
        return
    end
    if not KC.PolicesPretes() then return end
    if KC.TabletteOuverte and KC.TabletteOuverte() then return end
    dessinerAnnonce()
    dessinerMission()
    dessinerToasts()
end

function KC.ReveillerHUD()
    if accroche or not besoin() then return end
    hook.Add("HUDPaint", "KavenCapital_HUD", peindre)
    accroche = true
end

