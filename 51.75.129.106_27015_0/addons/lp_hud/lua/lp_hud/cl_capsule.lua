-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_capsule.lua
--[[-------------------------------------------------------------------------
    LP HUD : la capsule (bas-centre) et la pastille d'alerte au-dessus.

      [● Métier] | [♥ vie] [🛡 armure] [🍴 faim] | [argent] | [munitions]

    - armure : seulement si le joueur en a ; faim : seulement si DarkRP la gère ;
      munitions : seulement avec une arme à chargeur. La capsule s'élargit en douceur.
    - vie / faim basses : chiffre rouge ; chargeur sous 25 % : chiffre qui pulse en rouge.
    - variation d'argent : « +45 € » qui monte au-dessus du montant et s'efface.
    - alerte : recherché (motif), arrêté, couvre-feu, micro ouvert, événements
      d'autres addons : LPHud.Alerte("Braquage en cours", "Banque centrale", couleur, durée).
    Aucune transparence : toutes les surfaces sont opaques.
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local C   = cfg.Couleurs
local S   = H.S
local floor, max, min, abs = math.floor, math.max, math.min, math.abs

---------------------------------------------------------------- polices
local P = {}
local L = {}
local function polices()
    P.Valeur = H.Police("CapValeur", 700, 14)
    P.Gris   = H.Police("CapGris", 600, 14)
    P.Micro = H.Police("CapMicro", 700, 13)
    -- Conserver au moins 14 pixels pour les alertes, même en 720p.
    local taille = max(16, math.ceil(1400 / S(100)))
    P.Alerte = H.Police("CapAlerte", 700, taille)
    P.TitreAlerte = H.Police("CapTitreAlerte", 800, taille + 1)
    P.Delta  = H.Police("CapDelta", 700, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.Capsule", polices)

---------------------------------------------------------------- éléments natifs masqués
hook.Add("HUDShouldDraw", "LPHud.Masquer", function(nom)
    if cfg.Masquer[nom] then return false end
end)

---------------------------------------------------------------- infos au-dessus de la tête (DarkRP)
-- DarkRP appelle ply:drawPlayerInfo() / ply:drawWantedInfo() ; on les vide.
local function masquerInfosTete()
    if not cfg.MasquerInfosTete then return end
    local meta = FindMetaTable("Player")
    if not meta then return end
    meta.drawPlayerInfo = function() end
    meta.drawWantedInfo = function() end
end
masquerInfosTete()
hook.Add("InitPostEntity", "LPHud.InfosTete", masquerInfosTete)
hook.Add("DarkRPFinishedLoading", "LPHud.InfosTete", masquerInfosTete)

---------------------------------------------------------------- état
local st = {
    init = false, visible = 0,
    argent = 0, argentAff = 0, deltas = {},
    vie = 100, armure = 0, faim = nil, soif = nil,
    clip = 0, maxClip = 0, reserve = 0,
    largeur = 0, xArgent = nil,
    al = 0, alEtat = nil, alCle = nil,
}

-- segments : id, groupe (séparateur entre deux groupes visibles), visibilité animée
local SEGS = {
    { id = "metier", groupe = 1, a = 1 },
    { id = "vie",    groupe = 2, a = 1 },
    { id = "armure", groupe = 2, a = 0 },
    { id = "faim",   groupe = 2, a = 0 },
    { id = "soif",   groupe = 2, a = 0 },   -- 2.3.17 : soif de lp_bar (seulement quand un barman est en poste)
    { id = "argent", groupe = 3, a = 1 },
    { id = "armes",  groupe = 4, a = 0 },
}

---------------------------------------------------------------- alertes : API
function H.Alerte(titre, texte, couleur, duree)
    st.evenement = { titre = tostring(titre or ""), texte = tostring(texte or ""), couleur = couleur or C.Texte, fin = RealTime() + (duree or 5) }
end

-- État commun à la capsule et aux barres de portée de lp_voix.
local function radioEmet(service)
    return service and service.RadioUI and service.RadioUI.tx == true
end

local function verifierMicro()
    if not st.touchesMicro then return end
    if system.HasFocus() then
        if radioEmet(LPPolice) or radioEmet(LPPompiers) then return end
        for _, code in ipairs(st.touchesMicro) do
            if input.IsButtonDown(code) then return end
        end
    end
    st.touchesMicro = nil
end

hook.Add("PlayerStartVoice", "LPHud.Micro", function(ply)
    if not IsValid(ply) or ply ~= LocalPlayer() then return end
    local touches = {}
    -- LookupBinding ne renvoie qu'une touche, même si plusieurs sont assignées.
    for code = BUTTON_CODE_NONE + 1, BUTTON_CODE_LAST do
        if input.LookupKeyBinding(code) == "+voicerecord" then
            touches[#touches + 1] = code
        end
    end
    st.touchesMicro = touches
    verifierMicro()
end)

hook.Add("PlayerEndVoice", "LPHud.Micro", function(ply)
    if ply == LocalPlayer() then st.touchesMicro = nil end
end)

-- Le relâchement ferme aussi l'indicateur si PlayerEndVoice manque.
hook.Add("Think", "LPHud.Micro", verifierMicro)

function H.MicroOuvert()
    return st.touchesMicro ~= nil
end

---------------------------------------------------------------- mise à jour
local function maj(ply)
    local vivant = ply:Alive()
    st.visible = H.Lisser(st.visible, vivant and 1 or 0, vivant and 6 or 10)

    local argent = tonumber(H.DV(ply, "money", 0)) or 0
    if not st.init then st.argent, st.argentAff, st.init = argent, argent, true end
    if argent ~= st.argent then
        local d = argent - st.argent
        st.argent = argent
        st.deltas[#st.deltas + 1] = { texte = H.Argent(d, true), positif = d > 0, t = RealTime() }
        if #st.deltas > 3 then table.remove(st.deltas, 1) end
    end
    st.argentAff = abs(st.argent - st.argentAff) < 1 and st.argent or H.Lisser(st.argentAff, st.argent, 6)

    st.vie = vivant and max(0, ply:Health()) or 0
    st.armure = vivant and max(0, ply:Armor()) or 0
    local faim = tonumber(H.DV(ply, "Energy", nil))
    st.faim = faim and math.Clamp(math.ceil(faim), 0, 100) or nil
    local soif = GetGlobal2Bool("LPBar.SoifActive", false) and ply:GetNW2Int("LPSoif", -1) or -1
    st.soif = soif >= 0 and math.Clamp(soif, 0, 100) or nil

    local armes = false
    local wep = ply:GetActiveWeapon()
    if vivant and IsValid(wep) then
        local c1, mc = wep:Clip1(), wep:GetMaxClip1()
        if c1 and c1 >= 0 and mc and mc > 0 then
            armes = true
            st.clip, st.maxClip = c1, mc
            local at = wep:GetPrimaryAmmoType()
            st.reserve = (at and at >= 0) and ply:GetAmmoCount(at) or 0
        end
    end
    for _, s in ipairs(SEGS) do
        if s.id == "armure" then s.cible = st.armure > 0 and 1 or 0
        elseif s.id == "faim" then s.cible = st.faim and 1 or 0
        elseif s.id == "soif" then s.cible = st.soif and 1 or 0
        elseif s.id == "armes" then s.cible = armes and 1 or 0 end
    end
    for _, s in ipairs(SEGS) do
        if s.cible then s.a = H.Lisser(s.a, s.cible, 10) end
    end

end

---------------------------------------------------------------- contenu des segments
local blanc = C.Texte
local function texteSeg(s, ply)
    local id = s.id
    if id == "metier" then
        s.t1 = tostring(H.DV(ply, "job", team.GetName(ply:Team())) or "")
        s.w = S(7) + S(8) + H.Largeur(s.t1, P.Gris)
    elseif id == "soif" then
        s.t1 = tostring(st.soif or 0)
        s.w = S(14) + S(8) + H.Largeur(s.t1, P.Valeur)
    elseif id == "vie" or id == "armure" or id == "faim" then
        local v = id == "vie" and st.vie or (id == "armure" and st.armure or (st.faim or 0))
        s.t1 = tostring(v)
        s.w = S(14) + S(8) + H.Largeur(s.t1, P.Valeur)
    elseif id == "argent" then
        s.t1 = H.Argent(st.argentAff)
        s.w = H.Largeur(s.t1, P.Valeur)
    elseif id == "armes" then
        s.t1, s.t2 = tostring(st.clip), "/ " .. tostring(st.reserve)
        s.w = H.Largeur(s.t1, P.Valeur) + S(5) + H.Largeur(s.t2, P.Gris)
    end
end

-- 2.3.17 : goutte d'eau dessinée (pas de glyphe « goutte » sûr dans la police d'icônes)
local gouttePts = {}
local function goutte(cx, cy, taille, c, a)
    local r = taille * 0.34
    local by = cy + taille * 0.16          -- centre du rond du bas
    local pts = gouttePts
    for i = #pts, 1, -1 do pts[i] = nil end
    pts[1] = { x = cx, y = cy - taille * 0.5 }
    local n = 14
    for i = 0, n do
        local ang = math.rad(-30 + 240 * i / n)   -- de la droite à la gauche en passant par le bas
        pts[#pts + 1] = { x = cx + math.cos(ang) * r, y = by + math.sin(ang) * r }
    end
    draw.NoTexture()
    surface.SetDrawColor(c[1], c[2], c[3], a or 255)
    surface.DrawPoly(pts)
end

local function dessinerSeg(s, x, cy, a, ply)
    local id = s.id
    if id == "metier" then
        local tc = team.GetColor(ply:Team()) or Color(255, 255, 255)
        H.Rond(x + S(3.5), cy, S(3.5), { tc.r, tc.g, tc.b }, a)
        H.Texte(s.t1, P.Gris, x + S(15), cy - L.Gris / 2, C.TexteGris, a)
    elseif id == "soif" then
        local c = C.Soif or { 96, 170, 232 }
        goutte(x + S(7), cy, S(14), c, a)
        local tcol = (st.soif and st.soif <= (cfg.Capsule.SoifBasse or 20)) and C.Rouge or blanc
        H.Texte(s.t1, P.Valeur, x + S(14) + S(8), cy - L.Valeur / 2, tcol, a)
    elseif id == "vie" or id == "armure" or id == "faim" then
        local ic = id == "vie" and "heart" or (id == "armure" and "armor" or "hunger")
        local c = id == "vie" and C.Vie or (id == "armure" and C.Armure or C.Faim)
        H.Icone(ic, x + S(7), cy, S(14), c, a)
        local tcol = blanc
        if id == "vie" and st.vie > 0 and st.vie < cfg.Capsule.VieBasse then tcol = C.Rouge end
        if id == "faim" and st.faim and st.faim <= cfg.Capsule.FaimBasse then tcol = C.Rouge end
        H.Texte(s.t1, P.Valeur, x + S(14) + S(8), cy - L.Valeur / 2, tcol, a)
    elseif id == "argent" then
        local w = H.Texte(s.t1, P.Valeur, x, cy - L.Valeur / 2, blanc, a)
        st.xArgent = x + w
    elseif id == "armes" then
        local tcol = blanc
        if st.maxClip > 0 and st.clip / st.maxClip < 0.25 then
            local p = st.clip == 0 and 1 or (0.5 + 0.5 * math.sin(RealTime() * 5))
            tcol = H.Melange(C.Texte, C.Rouge, p)
        end
        local w = H.Texte(s.t1, P.Valeur, x, cy - L.Valeur / 2, tcol, a)
        H.Texte(s.t2, P.Gris, x + w + S(5), cy - L.Gris / 2, C.TexteGris, a)
    end
end

---------------------------------------------------------------- capsule
local function Capsule(ply, vis)
    local pad = S(14)
    local prec
    local total = S(8) * 2
    for _, s in ipairs(SEGS) do
        texteSeg(s, ply)
        s.sep = 0
        if s.a > 0.01 then
            if prec and prec ~= s.groupe then s.sep = s.a end
            prec = s.groupe
        end
        total = total + (s.w + pad * 2) * s.a + s.sep
    end
    if st.largeur == 0 then st.largeur = total end
    st.largeur = H.Lisser(st.largeur, total, 12)

    local h = S(44)
    local w = floor(st.largeur + 0.5)
    local x = floor(ScrW() / 2 - w / 2)
    local y = ScrH() - S(cfg.Capsule.Marge) - h
    local a = 255 * vis
    H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Bord, a)
    -- 2.3.15 : position de la capsule pour les addons qui s'y accrochent (indicateur de lp_voix)
    local R = H.CapsuleRect or {}
    H.CapsuleRect = R
    R.x, R.y, R.w, R.h, R.a, R.f = x, y, w, h, a, FrameNumber()

    local cy = y + h / 2
    local cx = x + S(8)
    for _, s in ipairs(SEGS) do
        if s.sep > 0 then
            H.Rect(cx, cy - S(9), 1, S(18), C.Separateur, a * s.sep)
            cx = cx + s.sep
        end
        if LPTuto and LPTuto.etape == 7 and s.a > 0.4 then
            hook.Run("LPHud_Indicateur", s.id, cx, y, (s.w + pad * 2) * s.a, h)
        end
        if s.a > 0.4 then dessinerSeg(s, cx + pad, cy, a * math.Clamp((s.a - 0.4) / 0.6, 0, 1), ply) end
        cx = cx + (s.w + pad * 2) * s.a
    end

    -- variations d'argent
    local maintenant = RealTime()
    local ax = st.xArgent or (x + w / 2)
    for i = #st.deltas, 1, -1 do
        local d = st.deltas[i]
        local p = (maintenant - d.t) / 1.8
        if p >= 1 then table.remove(st.deltas, i)
        else
            local da = a * (1 - p * p)
            local ty = y - S(8) - L.Delta - p * S(16)
            local tw = H.Largeur(d.texte, P.Delta)
            local bw, bh = tw + S(12), L.Delta + S(4)
            H.Boite(ax - bw, ty - S(2), bw, bh, bh / 2, C.Fond, da)
            H.Texte(d.texte, P.Delta, ax - S(6), ty, d.positif and C.Vert or C.Rouge, da, 2)
        end
    end
    return y
end

---------------------------------------------------------------- alerte
local function etatAlerte(ply)
    if H.DV(ply, "wanted", false) then
        return { titre = "Recherché", texte = tostring(H.DV(ply, "wantedReason", "") or ""), couleur = C.Rouge, cle = "wanted" }
    end
    if H.DV(ply, "Arrested", false) then
        return { titre = "Arrêté", texte = "En attente de libération", couleur = C.Rouge, cle = "arrest" }
    end
    if GetGlobalBool("DarkRP_LockDown") then
        return { titre = "Couvre-feu", texte = "Déclaré par le maire", couleur = C.Faim, cle = "lockdown" }
    end
    local ev = st.evenement
    if ev and RealTime() < ev.fin then ev.cle = "ev" .. ev.fin return ev end
    if H.MicroOuvert() then
        -- 2.3.15 : portée de la voix (lp_voix) à côté : « Micro ouvert · Chuchotement »
        local portee = LPVoix and LPVoix.NomLocal and LPVoix.Config and LPVoix.Config.Actif and LPVoix.NomLocal() or nil
        return { titre = "Micro ouvert", texte = portee, couleur = C.Vert, cle = "micro", micro = true }
    end
end

local grisAlerte = { 204, 213, 230 }
local disposition
local function mesurerAlerte(e)
    local limite = min(S(840), ScrW() - S(48))
    local d = disposition
    if d and d.titre == e.titre and d.texte == e.texte and d.micro == e.micro and d.limite == limite then return d end

    local pt = e.micro and P.Micro or P.TitreAlerte
    local pm = e.micro and P.Micro or P.Alerte
    local gauche = S(e.micro and 29 or 30)
    local place = limite - gauche - S(e.micro and 46 or 15)
    local titre = H.Couper(e.titre, pt, place)
    local tw = H.Largeur(titre, pt)
    local texte = e.texte or ""
    local suite = texte ~= "" and "· " .. texte or ""
    local largeur = tw + (suite ~= "" and S(6) + H.Largeur(suite, pm) or 0)
    local lignes, pas = {}, L.Alerte + S(4)
    local h = e.micro and S(32) or max(S(34), L.TitreAlerte + S(12))
    if largeur > place then
        lignes = H.Lignes(texte, pm, place, 3)
        largeur, suite = tw, ""
        for _, ligne in ipairs(lignes) do largeur = max(largeur, H.Largeur(ligne, pm)) end
        h = h + #lignes * pas
    end
    disposition = {
        titre = e.titre, texte = e.texte, micro = e.micro, limite = limite,
        libelle = titre, suite = suite, lignes = lignes, pas = pas, gauche = gauche,
        pt = pt, pm = pm, tw = tw, w = limite - place + largeur, h = h,
    }
    return disposition
end
hook.Add("LPHud_Echelle", "LPHud.MesureAlerte", function() disposition = nil end)

local function Alerte(ply, yCapsule)
    local e = etatAlerte(ply)
    if e then
        if e.cle ~= st.alCle then st.alCle, st.al = e.cle, 0 end
        st.alEtat = e
    end
    st.al = H.Lisser(st.al, e and 1 or 0, e and 9 or 12)
    if not e and st.al < 0.01 then st.alEtat, st.alCle = nil, nil end
    e = st.alEtat
    local a = 255 * st.al
    if not e or st.al < 0.01 then
        if not H.Disposition.Edition() then return end
        e, a = { titre = "Alerte" }, 255
    end

    local d = mesurerAlerte(e)
    local w, h = d.w, d.h
    local x = floor(ScrW() / 2 - w / 2)
    -- au-dessus de ce que d'autres addons posent sur la capsule (barre d'objets lp_inventaire : LPHud.DecalageAlerte)
    local y = (H.BasY and H.BasY("alerte", h, 10) or (yCapsule - S(12) - h - (LPHud.DecalageAlerte or 0))) + (1 - st.al) * S(6)
    H.Disposition.Debut("alerte", x, y, w, h, 0.5)
    H.BoiteBord(x, y, w, h, #d.lignes > 0 and S(16) or h / 2, C.Fond, C.Bord, a)

    local c = e.couleur or C.Texte
    local cy = y + (h - #d.lignes * d.pas) / 2
    H.Rond(x + S(e.micro and 17.5 or 16), cy, S(e.micro and 3.5 or 4), c, a)
    local tx = x + d.gauche
    local ht = e.micro and L.Micro or L.TitreAlerte
    local hm = e.micro and L.Micro or L.Alerte
    H.Texte(d.libelle, d.pt, tx, cy - ht / 2, C.Texte, a)
    if d.suite ~= "" then
        H.Texte(d.suite, d.pm, tx + d.tw + S(6), cy - hm / 2, e.micro and C.TexteGris or grisAlerte, a)
    end
    for i, ligne in ipairs(d.lignes) do
        H.Texte(ligne, d.pm, tx, cy + i * d.pas - hm / 2, grisAlerte, a)
    end
    if e.micro then
        for i = 1, 4 do
            local bh = S(3) + S(9) * math.Clamp(0.5 + 0.5 * math.sin(RealTime() * 9 + i * 1.3), 0, 1)
            H.Boite(x + w - S(16) - S(24) + (i - 1) * S(6), cy - bh / 2, S(2), bh, S(1), c, a)
        end
    end
    H.Disposition.Fin()
end

---------------------------------------------------------------- dessin
hook.Add("HUDPaint", "LPHud.Capsule", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    maj(ply)
    local y = ScrH() - S(cfg.Capsule.Marge) - S(44)
    if st.visible > 0.01 and cfg.Capsule.Style ~= "minimap" then y = Capsule(ply, st.visible) end
    Alerte(ply, y)
end)

hook.Add("InitPostEntity", "LPHud.Capsule", function() st.init = false st.largeur = 0 end)

-- kill feed (morts en haut à droite) : masqué si CHudDeathNotice est dans Masquer.
-- Le gamemode le dessine via le hook DrawDeathNotice : renvoyer une valeur l'en empêche.
hook.Add("DrawDeathNotice", "LPHud.Masquer", function()
    if LPHud.Config.Masquer.CHudDeathNotice then return 0, 0 end
end)

