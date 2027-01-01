-- oink.industries
-- lua source: addons/lp_vip/lua/lp_vip/cl_boutique.lua
--[[-------------------------------------------------------------------------
    lp_vip : client — annonce d'un nouveau VIP / VIP+ et ouverture de la boutique
    - tous : message de chat doré « [Boutique] Nom rejoint les VIP+ ! » + bandeau en haut de l'écran (7 s) + petit son ;
    - l'acheteur : carte de remerciement au centre (12 s) avec le rappel de ses avantages ;
    - !boutique (ou F4 > Boutique) : ouvre l'adresse lp_hud Config.F4.BoutiqueURL.
---------------------------------------------------------------------------]]
local B = LPBoutique
local cfg = B.Config
local H = LPHud

local function S(v) return H and H.S and H.S(v) or math.floor(v * math.max(0.6, ScrH() / 1080) + 0.5) end
local function police(nom, poids, taille)
    if H and H.Police then return H.Police("Boutique" .. nom, poids, taille) end
    local id = "LPBoutique." .. nom
    surface.CreateFont(id, { font = "Manrope", size = S(taille), weight = poids, extended = true })
    return id
end

-- H.Police crée la police et la redimensionne ensuite via LPHud.Echelle.
local titrePolice = police("Titre", 700, 18)
local textePolice = police("Sous", 500, 14)
if not (H and H.Police) then
    hook.Add("OnScreenSizeChanged", "LPBoutique.Polices", function()
        titrePolice = police("Titre", 700, 18)
        textePolice = police("Sous", 500, 14)
    end)
end

local FOND, TEXTE, GRIS = Color(11, 20, 40), Color(243, 239, 227), Color(155, 164, 185)

-- icône (police d'icônes de lp_hud : « star », « check ») ; sans lp_hud : un rond
local function icone(nom, cx, cy, taille, c, a)
    if H and H.Icone then return H.Icone(nom, cx, cy, taille, { c.r, c.g, c.b }, a) end
    draw.RoundedBox(taille / 2, cx - taille / 2, cy - taille / 2, taille, taille, ColorAlpha(c, a))
end

function B.Ouvrir()
    local u = H and H.Config and H.Config.F4 and H.Config.F4.BoutiqueURL
    if isstring(u) and u ~= "" then gui.OpenURL(u) else chat.AddText(GRIS, "La boutique n'est pas encore ouverte.") end
end
net.Receive("LPBoutique.Ouvrir", B.Ouvrir)

local annonce          -- { niveau, nom, fin, moi }
net.Receive("LPBoutique.Annonce", function()
    local niveau = net.ReadUInt(2)
    local nom = net.ReadString()
    local ply = net.ReadEntity()
    local n = cfg.Niveaux[niveau]
    if not n then return end
    local or_ = Color(n.couleur[1], n.couleur[2], n.couleur[3])
    local moi = IsValid(ply) and ply == LocalPlayer()
    annonce = { niveau = niveau, nom = nom, debut = RealTime(), fin = RealTime() + (moi and 12 or 7), moi = moi, c = or_ }
    chat.AddText(or_, "[Boutique] ", TEXTE, nom, or_, " rejoint les " .. n.nom .. " ! ", TEXTE, "Merci pour ton soutien à Liberty Paris.")
    surface.PlaySound(moi and "garrysmod/save_load1.wav" or "garrysmod/content_downloaded.wav")
end)

hook.Add("HUDPaint", "LPBoutique", function()
    local a = annonce
    if not a then return end
    local t = RealTime()
    if t > a.fin then annonce = nil return end
    local alpha = math.Clamp(math.min(t - a.debut, a.fin - t) / 0.35, 0, 1)
    local n = cfg.Niveaux[a.niveau]
    local W, Ht = ScrW(), ScrH()
    local c = a.c

    if not a.moi then
        -- bandeau pour tout le monde (sous les bandeaux de redémarrage / Vigipirate s'ils sont là)
        local haut = S(22)
        if LPReboot and LPReboot.BandeauBas then haut = LPReboot.BandeauBas + S(10) end
        if GetGlobal2Float("LPVigi_Fin", 0) > CurTime() then haut = haut + S(44) end
        local titre = a.nom .. " rejoint les " .. n.nom
        surface.SetFont(titrePolice)
        local tw = surface.GetTextSize(titre)
        local w, h = math.max(S(380), tw + S(80)), S(62)
        local x, y = (W - w) / 2, haut
        draw.RoundedBox(h / 2, x - 1, y - 1, w + 2, h + 2, ColorAlpha(c, 200 * alpha))
        draw.RoundedBox(h / 2, x, y, w, h, ColorAlpha(FOND, 245 * alpha))
        icone("star", x + S(30), y + h / 2, S(20), c, 255 * alpha)
        draw.SimpleText(titre, titrePolice, x + S(52), y + S(11), ColorAlpha(TEXTE, 255 * alpha))
        draw.SimpleText("Merci pour ton soutien à Liberty Paris !", textePolice, x + S(52), y + S(35), ColorAlpha(GRIS, 255 * alpha))
        return
    end

    -- carte de remerciement pour l'acheteur
    local av = cfg.Avantages[a.niveau] or {}
    local w, h = S(460), S(150) + #av * S(24)
    local x, y = (W - w) / 2, Ht * 0.22
    local monte = (1 - alpha) * S(16)
    y = y + monte
    draw.RoundedBox(S(20), x - 1, y - 1, w + 2, h + 2, ColorAlpha(c, 220 * alpha))
    draw.RoundedBox(S(20), x, y, w, h, ColorAlpha(FOND, 250 * alpha))
    local pulse = 0.75 + 0.25 * math.sin(t * 3)
    icone("star", W / 2, y + S(38), S(36), c, 255 * alpha * pulse)
    draw.SimpleText("Merci, " .. a.nom .. " !", titrePolice, W / 2, y + S(74), ColorAlpha(TEXTE, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("Tu es maintenant " .. n.nom .. ". Tes avantages sont actifs :", textePolice, W / 2, y + S(100), ColorAlpha(GRIS, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    for i, l in ipairs(av) do
        local yy = y + S(122) + (i - 1) * S(24)
        icone("check", x + S(62), yy + S(9), S(13), c, 255 * alpha)
        draw.SimpleText(l, textePolice, x + S(78), yy, ColorAlpha(TEXTE, 255 * alpha))
    end
end)

-- 1.1.0 : argent acheté versé (message privé)
net.Receive("LPBoutique.Argent", function()
    local m = net.ReadUInt(32)
    local s = tostring(m):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
    local or_ = Color(cfg.Niveaux[1].couleur[1], cfg.Niveaux[1].couleur[2], cfg.Niveaux[1].couleur[3])
    chat.AddText(or_, "[Boutique] ", TEXTE, "Merci pour ton soutien ! ", or_, s .. " €", TEXTE, " ont été ajoutés à ton portefeuille.")
    if H and H.Notifier then H.Notifier("Boutique : " .. s .. " € ajoutés à ton portefeuille. Merci !", 0, 8) end
    surface.PlaySound("garrysmod/save_load1.wav")
end)

