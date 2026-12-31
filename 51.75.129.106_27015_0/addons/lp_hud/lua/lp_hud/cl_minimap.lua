-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_minimap.lua
--[[-------------------------------------------------------------------------
    LP HUD 3.2 : minimap (bas gauche), barres vie / gilet / faim, identité et argent,
    munitions (bas droite). Maquette « Minimap rectangle style GTA 6 » validée le 18/12/2026.
    Remplace la capsule quand Config.Capsule.Style = "minimap" (l'alerte de cl_capsule reste).

    Plan : tuiles PNG générées à partir de la BSP de la map (8 × 8 tuiles de 1024 px).
      1. materials/lp_hud/carte/<map>/<x>_<y>.png si présent (pack Workshop ou FastDL) ;
      2. sinon copie écrite dans data/lp_hud/carte/ depuis cl_carte_donnees*.lua (base64).
    Coût : quelques rectangles texturés par image, une trace vers le haut toutes les 0,3 s,
    aucun message réseau sauf la demande de solde bancaire (lecture seule, LPHud.Banque).
    3.1 : barre de vie rouge ; tracé et destination du GPS (cl_gps.lua) ; icônes des lieux ;
    tuiles et repère exposés à la grande carte (cl_carte.lua).
    3.2 : barre de soif verticale à droite de la carte quand un barman est en ville ; marqueurs illustrés
    (cl_lieux.lua) ; repères personnels ; minimap masquable (lp_hud_minimap 0 : barres, identité et GPS restent) ;
    plus aucune table ni fonction créée à chaque image.
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local C   = cfg.Couleurs
local M   = cfg.Minimap or {}
local S   = H.S
local D = H.Disposition
local floor, max, min, abs, sin, cos, rad = math.floor, math.max, math.min, math.abs, math.sin, math.cos, math.rad

if (cfg.Capsule.Style or "capsule") ~= "minimap" then return end

---------------------------------------------------------------- couleurs de la maquette (charte Cadran)
local K = {
    Encre  = { 11, 20, 40 },
    Ivoire = { 243, 239, 227 },
    Gris   = { 155, 164, 185 },
    Bleu   = { 111, 168, 255 },
    Ambre  = { 242, 169, 59 },
    Rouge  = { 229, 72, 77 },
    Vert   = { 91, 208, 138 },
    Piste  = { 60, 64, 72 },
    Fond   = { 26, 28, 32 },     -- hors plan (même teinte que le plan)
    Or     = { 198, 163, 94 },  -- destination du GPS
    Soif   = { 64, 196, 235 },   -- barre de soif (bleu clair, distinct du gilet)
}

---------------------------------------------------------------- polices (pack « Liberty Paris - Polices »)
local P, L = {}, {}
local function polices()
    P.Etiquette = H.Police("MmEtiquette", 600, 12)
    P.Argent    = H.Police("MmArgent", 700, 32)
    P.Banque    = H.Police("MmBanque", 500, 15)
    P.Nord      = H.Police("MmNord", 700, 13)
    P.Chargeur  = H.Police("MmChargeur", 700, 44)
    P.Reserve   = H.Police("MmReserve", 600, 18)
    P.Delta     = H.Police("MmDelta", 700, 13)
    P.Info      = H.Police("MmInfo", 600, 13)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.Minimap", polices)

---------------------------------------------------------------- texte lisible sur fond clair (ombre 1 px) et majuscules accentuées
local OMBRE = { 0, 0, 0 }
local function texte(t, police, x, y, c, a, aligne)
    H.Texte(t, police, x + 1, y + 1, OMBRE, (a or 255) * 0.55, aligne)
    return H.Texte(t, police, x, y, c, a, aligne)
end
local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["î"] = "Î", ["ï"] = "Ï",
    ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ç"] = "Ç", ["œ"] = "Œ", ["æ"] = "Æ" }
local function majuscules(t)
    t = string.upper(t)
    return (string.gsub(t, "[\195\197][\128-\191]", ACCENTS))
end

---------------------------------------------------------------- tuiles du plan
local carteNom = game.GetMap()
local carte = (M.Cartes or {})[carteNom]
local tuiles = {}          -- "x_y" → IMaterial | false (absente)
H.MinimapSource = H.MinimapSource or {}

local function matTuile(cle)
    local m = tuiles[cle]
    if m ~= nil then return m end
    -- 1. matériel livré (Workshop / FastDL)
    m = Material("lp_hud/carte/" .. carteNom .. "/" .. cle .. ".png", "smooth mips")
    if m and not m:IsError() then tuiles[cle] = m H.MinimapSource[cle] = "materials" return m end
    -- 2. copie depuis les données Lua (base64)
    local donnees = H.CarteDonnees and H.CarteDonnees[carteNom]
    local b64 = donnees and donnees[cle]
    if not b64 then tuiles[cle] = false H.MinimapSource[cle] = "absente" return false end
    local brut = util.Base64Decode(b64)
    if not brut or #brut == 0 then tuiles[cle] = false H.MinimapSource[cle] = "décodage impossible" return false end
    local dossier = "lp_hud/carte/" .. carteNom
    local chemin = dossier .. "/" .. cle .. ".png"
    if not file.Exists(chemin, "DATA") or file.Size(chemin, "DATA") ~= #brut then
        file.CreateDir(dossier)
        file.Write(chemin, brut)
    end
    m = Material("../data/" .. chemin, "smooth mips")
    if m:IsError() then m = Material("data/" .. chemin, "smooth mips") end
    if m:IsError() then tuiles[cle] = false H.MinimapSource[cle] = "erreur de chargement" return false end
    H.MinimapSource[cle] = "data"
    tuiles[cle] = m
    return m
end

-- partagé avec la grande carte (cl_carte.lua)
H.MinimapTuile, H.MinimapCarte, H.MinimapNom = matTuile, carte, carteNom

---------------------------------------------------------------- état
local st = {
    upp = M.UnitesParPixel or 9,
    interieur = false, prochainTrace = 0,
    zone = nil, prochaineZone = 0,
    vie = 100, gilet = 0, faim = nil,
    vieA = 1, giletA = 0, faimA = 0,
    soif = nil, soifA = 1, soifActive = false, prochaineSoif = 0,
    collegues = {}, prochainsCollegues = 0, couleurEquipe = { 255, 255, 255 },
    etiquette = "", etiquetteCle = nil, zoneMaj = nil,
    argent = nil, deltas = {},
    dernierChangement = 0, opacite = 1,
    banqueDemande = -math.huge, banqueProchaine = 0,
    vis = 0,
}

local function marquerChangement() st.dernierChangement = RealTime() end

---------------------------------------------------------------- solde bancaire (réponse reçue par cl_f4 → H.F4.banque)
local function demanderBanque(force)
    local t = RealTime()
    if not force and t < st.banqueProchaine then return end
    if t - st.banqueDemande < 4 then return end
    st.banqueDemande = t
    st.banqueProchaine = t + (M.BanqueRafraichir or 60)
    net.Start("LPHud.Banque")
    net.SendToServer()
end

---------------------------------------------------------------- mise à jour (valeurs, zoom, intérieur, zone)
local function vitesse(ply)
    if not ply:InVehicle() then return 0 end
    local v = ply:GetVehicle()
    if not IsValid(v) then return 0 end
    local p = v:GetParent()           -- siège Glide / simfphys : la vitesse est celle du véhicule parent
    if IsValid(p) then v = p end
    return v:GetVelocity():Length()
end

local function maj(ply)
    local vivant = ply:Alive()
    st.vis = H.Lisser(st.vis, vivant and 1 or 0, vivant and 6 or 10)

    local vie = vivant and max(0, ply:Health()) or 0
    local gilet = vivant and max(0, ply:Armor()) or 0
    local faim = tonumber(H.DV(ply, "Energy", nil))
    faim = faim and math.Clamp(math.ceil(faim), 0, 100) or nil
    if not faim and D.Edition("faim") then faim = 75 end
    if vie ~= st.vie or gilet ~= st.gilet or faim ~= st.faim then marquerChangement() end
    st.vie, st.gilet, st.faim = vie, gilet, faim
    st.vieA = H.Lisser(st.vieA, math.Clamp(vie / max(1, ply:GetMaxHealth()), 0, 1), 8)
    st.giletA = H.Lisser(st.giletA, math.Clamp(gilet / 100, 0, 1), 8)
    st.faimA = H.Lisser(st.faimA, faim and faim / 100 or 0, 8)

    -- soif (lp_bar) : visible seulement quand un barman est en ville. Contrôle une fois par seconde.
    local t0 = RealTime()
    if t0 >= st.prochaineSoif then
        st.prochaineSoif = t0 + 1
        local actif = false
        local SO = M.Soif
        if SO ~= false then
            actif = GetGlobal2Bool("LPBar.SoifActive", false)
            if not actif then                       -- lp_bar ancien ou absent : on cherche un barman parmi les joueurs
                local metier = (istable(SO) and SO.Metier) or "Barman"
                for _, o in ipairs(player.GetAll()) do
                    if team.GetName(o:Team()) == metier then actif = true break end
                end
            end
        end
        st.soifActive = actif
    end
    local soif = st.soifActive and vivant and ply:GetNW2Int("LPSoif", -1) or -1
    soif = soif >= 0 and math.Clamp(soif, 0, 100) or nil
    if not soif and D.Edition("soif") then soif = 75 end
    if soif ~= st.soif then marquerChangement() end
    st.soif = soif
    st.soifA = H.Lisser(st.soifA, soif and soif / 100 or 0, 8)

    -- collègues affichés sur le plan : liste refaite deux fois par seconde
    if t0 >= st.prochainsCollegues then
        st.prochainsCollegues = t0 + 0.5
        local liste, n = st.collegues, 0
        if M.Collegues ~= false then
            local equipe = ply:Team()
            for _, o in ipairs(player.GetAll()) do
                if o ~= ply and LPHud.JoueurVisible(o) and o:Team() == equipe then n = n + 1 liste[n] = o end
            end
            local tc = team.GetColor(equipe)
            if tc then st.couleurEquipe[1], st.couleurEquipe[2], st.couleurEquipe[3] = tc.r, tc.g, tc.b end
        end
        for i = n + 1, #liste do liste[i] = nil end
    end

    local argent = tonumber(H.DV(ply, "money", 0)) or 0
    if st.argent == nil then st.argent = argent end
    if argent ~= st.argent then
        local d = argent - st.argent
        st.argent = argent
        st.deltas[#st.deltas + 1] = { texte = H.Argent(d, true), positif = d > 0, t = RealTime() }
        if #st.deltas > 3 then table.remove(st.deltas, 1) end
        marquerChangement()
        st.banqueProchaine = math.min(st.banqueProchaine, RealTime() + 3)   -- dépôt / retrait probable
    end
    demanderBanque(false)

    -- zoom : s'éloigne avec la vitesse en véhicule
    local v = vitesse(ply)
    local cible = Lerp(math.Clamp(v / (M.VitesseZoom or 1400), 0, 1), M.UnitesParPixel or 9, M.UnitesParPixelVehicule or 17)
    st.upp = H.Lisser(st.upp, cible, 2)

    local t = RealTime()
    if M.AssombrirInterieur ~= false and t >= st.prochainTrace then
        st.prochainTrace = t + 0.3
        local o = ply:EyePos()
        local tr = util.TraceLine({ start = o, endpos = o + Vector(0, 0, 3000), filter = ply, mask = MASK_SOLID_BRUSHONLY })
        st.interieur = tr.Hit and not tr.HitSky
    end
    if t >= st.prochaineZone then
        st.prochaineZone = t + 0.5
        st.zone = nil
        local p = ply:GetPos()
        for _, z in ipairs(M.Zones or {}) do
            local a, b = z.min, z.max
            if a and b and p.x >= min(a.x, b.x) and p.x <= max(a.x, b.x) and p.y >= min(a.y, b.y) and p.y <= max(a.y, b.y) then
                st.zone = z.nom break
            end
        end
        st.zoneMaj = st.zone and majuscules(st.zone) or nil
    end

    -- HUD « calme » : 55 % après 8 s sans changement (sauf blessé, en véhicule)
    local actif = (t - st.dernierChangement) < 8 or vie < (cfg.Capsule.VieBasse or 25) or ply:InVehicle()
    st.opacite = H.Lisser(st.opacite, actif and 1 or 0.55, 3)
end

---------------------------------------------------------------- géométrie du plan
-- monde → écran. a = cap en radians (vue tournée) ; la carte est centrée sur (px, py).
local function versEcran(wx, wy, px, py, a, upp, cx, cy)
    local dx, dy = wx - px, wy - py
    return cx + (dx * sin(a) - dy * cos(a)) / upp, cy - (dx * cos(a) + dy * sin(a)) / upp
end

-- vue de l'image en cours (remplie par dessinerPlan), pour le tracé du GPS
local vu = { px = 0, py = 0, a = 0, upp = 1, cx = 0, cy = 0 }
local function versEcranVue(wx, wy)
    return versEcran(wx, wy, vu.px, vu.py, vu.a, vu.upp, vu.cx, vu.cy)
end

-- ramène un point au bord du plan (marge b) ; renvoie x, y et s'il était dedans
local function auBord(sx, sy, x, y, w, h, cx, cy, b)
    if sx > x + b and sx < x + w - b and sy > y + b and sy < y + h - b then return sx, sy, true end
    local dx, dy = sx - cx, sy - cy
    local k = min((w / 2 - b) / max(abs(dx), 0.001), (h / 2 - b) / max(abs(dy), 0.001))
    return cx + dx * k, cy + dy * k, false
end

local fleche, flecheOmbre = {}, {}
local FORME = { { 0, -11 }, { 8, 9 }, { 0, 4 }, { -8, 9 } }    -- sens horaire (DrawPoly)
local function poly(dest, cx, cy, ang, ech)
    local c, s = cos(ang), sin(ang)
    for i, v in ipairs(FORME) do
        local x, y = v[1] * ech, v[2] * ech
        local p = dest[i] or {}
        p.x, p.y = cx + x * c - y * s, cy + x * s + y * c
        dest[i] = p
    end
    return dest
end

-- Une seule nouvelle texture par image pour la minicarte. La grande carte
-- et la commande de diagnostic conservent leur chargement direct.
local imageTuile
local function tuileVisible(cle)
    if tuiles[cle] ~= nil then return tuiles[cle] end
    local image = FrameNumber()
    if imageTuile == image then return end
    imageTuile = image
    return matTuile(cle)
end

local function dessinerPlan(ply, x, y, w, h, a255)
    local pos = ply:GetPos()
    local yaw = EyeAngles().y
    local tourne = M.Rotation ~= false
    local a = rad(tourne and yaw or 90)
    local upp = st.upp * (1080 / ScrH())       -- même étendue de monde quelle que soit la résolution
    local cx, cy = x + w / 2, y + h / 2

    H.Masque(x, y, w, h, S(M.Rayon or 17))
    H.Rect(x, y, w, h, K.Fond, a255)

    if carte then
        local ts = carte.taille / carte.grille
        local px = ts / upp + 1                    -- +1 px : pas de jointure visible entre tuiles tournées
        local portee = math.sqrt(w * w + h * h) / 2 * upp + ts * 0.75
        local rot = tourne and (90 - yaw) or 0
        surface.SetDrawColor(255, 255, 255, a255)
        for ty = 0, carte.grille - 1 do
            local wy = carte.y0 + carte.taille - (ty + 0.5) * ts
            if abs(wy - pos.y) < portee then
                for tx = 0, carte.grille - 1 do
                    local wx = carte.x0 + (tx + 0.5) * ts
                    if abs(wx - pos.x) < portee then
                        local m = tuileVisible(tx .. "_" .. ty)
                        if m then
                            local sx, sy = versEcran(wx, wy, pos.x, pos.y, a, upp, cx, cy)
                            surface.SetMaterial(m)
                            surface.DrawTexturedRectRotated(sx, sy, px, px, rot)
                        end
                    end
                end
            end
        end
        draw.NoTexture()
    else
        H.Texte("Plan indisponible pour " .. carteNom, P.Info, cx, cy - L.Info / 2, K.Gris, a255, 1)
    end

    -- collègues (joueurs du même métier déjà connus du client ; aucun envoi réseau)
    local collegues = st.collegues
    for i = 1, #collegues do
        local o = collegues[i]
        if IsValid(o) and o:Alive() and not o:IsDormant() then
            local op = o:GetPos()
            local sx, sy = versEcran(op.x, op.y, pos.x, pos.y, a, upp, cx, cy)
            if sx > x and sx < x + w and sy > y and sy < y + h then
                H.Rond(sx, sy, S(5), K.Encre, a255)
                H.Rond(sx, sy, S(3.5), st.couleurEquipe, a255)
            end
        end
    end

    -- lieux : marqueur illustré dans la vue ; au bord, en petit, seulement s'ils sont proches
    local bord = S(12)
    local porteeBord = M.PorteeBord or 5000
    local lieux = M.Lieux
    if lieux then
        for i = 1, #lieux do
            local l = lieux[i]
            local lp = l.pos
            if lp then
                local dxm, dym = lp.x - pos.x, lp.y - pos.y
                local sx, sy, dedans = auBord(cx + (dxm * sin(a) - dym * cos(a)) / upp, cy - (dxm * cos(a) + dym * sin(a)) / upp, x, y, w, h, cx, cy, bord)
                if dedans then
                    H.DessinerMarqueur(l, sx, sy, S(26), a255)
                elseif dxm * dxm + dym * dym < porteeBord * porteeBord then
                    H.DessinerMarqueur(l, sx, sy, S(17), a255 * 0.9)
                end
            end
        end
    end

    -- repères personnels : seulement dans la vue
    local reperes = H.Reperes
    if reperes then
        for i = 1, #reperes do
            local r = reperes[i]
            local sx, sy = versEcran(r.x, r.y, pos.x, pos.y, a, upp, cx, cy)
            if sx > x and sx < x + w and sy > y and sy < y + h then H.DessinerMarqueur(r, sx, sy, S(22), a255) end
        end
    end

    -- GPS : tracé qui suit les routes, puis la destination (ramenée au bord hors de la vue)
    local gps = H.GPS
    if gps and gps.Dest then
        vu.px, vu.py, vu.a, vu.upp, vu.cx, vu.cy = pos.x, pos.y, a, upp, cx, cy
        gps.Tracer(versEcranVue, S(5), a255, x, y, w, h)
        local dsx, dsy = versEcran(gps.Dest.x, gps.Dest.y, pos.x, pos.y, a, upp, cx, cy)
        local sx, sy = auBord(dsx, dsy, x, y, w, h, cx, cy, bord)
        H.Rond(sx, sy, S(9), K.Encre, a255)
        H.Rond(sx, sy, S(7), K.Or, a255)
        H.Rond(sx, sy, S(3), K.Encre, a255)
    end

    if st.interieur then H.Rect(x, y, w, h, K.Encre, a255 * 0.5) end
    H.FinMasque()

    -- joueur : flèche au centre (vers le haut si la carte tourne)
    local ang = tourne and 0 or rad(90 - yaw)
    local e = S(100) / 100
    draw.NoTexture()
    surface.SetDrawColor(K.Encre[1], K.Encre[2], K.Encre[3], a255)
    surface.DrawPoly(poly(flecheOmbre, cx, cy, ang, e * 1.35))
    surface.SetDrawColor(K.Ivoire[1], K.Ivoire[2], K.Ivoire[3], a255)
    surface.DrawPoly(poly(fleche, cx, cy, ang, e))

    -- N : posé sur le bord, dans la direction du nord
    local nx, ny = -cos(a), -sin(a)
    if not tourne then nx, ny = 0, -1 end
    local k = min((w / 2 - S(16)) / max(abs(nx), 0.001), (h / 2 - S(13)) / max(abs(ny), 0.001))
    local bx, by = cx + nx * k, cy + ny * k
    H.Boite(bx - S(15), by - S(11), S(30), S(22), S(11), K.Encre, a255 * 0.9)
    H.Texte("N", P.Nord, bx, by - L.Nord / 2, K.Ivoire, a255, 1)
end

---------------------------------------------------------------- barres sous la carte
local function barre(x, y, w, h, frac, c, a255)
    H.Boite(x, y, w, h, h / 2, K.Piste, a255)
    if frac > 0.005 then H.Boite(x, y, max(h, w * frac), h, h / 2, c, a255) end
end

-- lignes réutilisées d'une image à l'autre : { fraction, couleur, clignote }
local idsBarres = { "vie", "gilet", "faim" }
local lignesBarres = { { 0, K.Rouge, false }, { 0, K.Bleu, false }, { 0, K.Ambre, false }, { 0, K.Soif, false } }
local function dessinerBarres(x, y, w, a255, avecSoif)
    -- vie toujours rouge (elle clignote quand elle est basse) ; la faim et la soif basses clignotent
    local n = 2
    local b = lignesBarres[1]
    b[1], b[2], b[3] = st.vieA, M.CouleurVie or K.Rouge, st.vie > 0 and st.vie < (cfg.Capsule.VieBasse or 25)
    lignesBarres[2][1] = st.giletA
    if st.faim then
        n = n + 1
        b = lignesBarres[n]
        b[1], b[2], b[3] = st.faimA, K.Ambre, st.faim <= (cfg.Capsule.FaimBasse or 20)
    end
    if avecSoif and st.soif then      -- minimap masquée : la soif rejoint les autres barres
        n = n + 1
        b = lignesBarres[n]
        b[1], b[2], b[3] = st.soifA, K.Soif, st.soif <= ((istable(M.Soif) and M.Soif.Basse) or 20)
    end
    local ecart = S(8)
    local bw = (w - ecart * (n - 1)) / n
    local clignote = a255 * (0.55 + 0.45 * abs(sin(RealTime() * 4)))
    for i = 1, n do
        b = lignesBarres[i]
        local bx = x + (i - 1) * (bw + ecart)
        local id = i == n and avecSoif and st.soif and "soif" or idsBarres[i]
        D.Debut(id, bx, y, bw, S(6), 0.5)
        barre(bx, y, bw, S(6), b[1], b[2], b[3] and clignote or a255)
        D.Fin()
    end
end

-- soif : barre verticale à droite de la carte, remplie de bas en haut
local function dessinerSoif(x, y, h, a255)
    local w = S((istable(M.Soif) and M.Soif.Largeur) or 7)
    local bas = st.soif <= ((istable(M.Soif) and M.Soif.Basse) or 20)
    if bas then a255 = a255 * (0.55 + 0.45 * abs(sin(RealTime() * 4))) end
    D.Debut("soif", x, y, w, h)
    H.Boite(x, y, w, h, w / 2, K.Piste, a255)
    local hp = max(w, h * st.soifA)
    if st.soifA > 0.005 then H.Boite(x, y + h - hp, w, hp, w / 2, K.Soif, a255) end
    D.Fin()
end

---------------------------------------------------------------- identité et argent (à droite de la carte)
local function preparerIdentite(ply)
    local job = tostring(H.DV(ply, "job", team.GetName(ply:Team())) or "")
    local nom = tostring(H.DV(ply, "rpname", ply:Nick()) or "")
    local cle = job .. "\1" .. nom
    if cle ~= st.etiquetteCle then st.etiquetteCle, st.etiquette = cle, majuscules(job) .. "  ·  " .. nom end
    local tc = team.GetColor(ply:Team())
    local ce = st.couleurMoi or {}
    st.couleurMoi = ce
    if tc then ce[1], ce[2], ce[3] = tc.r, tc.g, tc.b else ce[1], ce[2], ce[3] = 255, 255, 255 end

    local banque = H.F4 and H.F4.banque
    st.solde = (type(banque) == "number" or D.Edition()) and ("Banque  " .. H.Argent(tonumber(banque) or 0))
    st.montant = H.Argent(st.argent or 0)
    st.wEtiquette = S(14) + H.Largeur(st.etiquette, P.Etiquette)
    st.wMontant = H.Largeur(st.montant, P.Argent)
    st.wSolde = st.solde and H.Largeur(st.solde, P.Banque) or 0
    return max(S(160), st.wEtiquette, st.wMontant, st.wSolde)
end

local function dessinerIdentite(x, yBas, a255)
    local yBanque = yBas - L.Banque
    local solde, ce = st.solde, st.couleurMoi
    if solde then
        D.Debut("banque", x, yBanque, st.wSolde, L.Banque)
        texte(solde, P.Banque, x, yBanque, K.Gris, a255)
        D.Fin()
    end
    local yArgent = yBanque - S(2) - L.Argent
    local yEtiq = yArgent - S(2) - L.Etiquette
    D.Debut("identite", x, yEtiq, st.wEtiquette, L.Etiquette)
    H.Rond(x + S(4), yEtiq + L.Etiquette / 2, S(4), ce, a255)
    texte(st.etiquette, P.Etiquette, x + S(14), yEtiq, K.Gris, a255)

    D.Fin()
    local montant = st.montant
    local ax, ay, k = D.Debut("argent", x, yArgent, st.wMontant, L.Argent)
    local wArgent = texte(montant, P.Argent, x, yArgent, K.Ivoire, a255)
    -- variations d'argent : pastille qui monte à droite du montant
    local t = RealTime()
    for i = #st.deltas, 1, -1 do
        local d = st.deltas[i]
        local p = (t - d.t) / 1.8
        if p >= 1 then table.remove(st.deltas, i)
        else
            local da = a255 * (1 - p * p)
            local tw = H.Largeur(d.texte, P.Delta)
            local bx, by = x + wArgent + S(12), yArgent + S(6) - p * S(14)
            H.Boite(bx, by, tw + S(16), L.Delta + S(6), (L.Delta + S(6)) / 2, d.positif and { 33, 64, 46 } or { 70, 30, 32 }, da)
            H.Texte(d.texte, P.Delta, bx + S(8), by + S(3), d.positif and K.Vert or K.Rouge, da)
        end
    end

    D.Fin()
    -- emplacement exposé aux addons qui s'accrochaient à la capsule (pastille de lp_voix : à droite)
    local R = H.CapsuleRect or {}
    H.CapsuleRect = R
    R.x, R.y, R.w, R.h, R.a, R.f = ax - S(10)*k, ay, (wArgent + S(20))*k, L.Argent*k, a255, FrameNumber()
    return yEtiq
end

---------------------------------------------------------------- ligne du GPS : pastille or (ou flèche de direction), nom, distance
local flecheGps, flecheGpsOmbre = {}, {}
local function ligneGps(ply, x, yLigne, a255, avecFleche)
    local gps = H.GPS
    if not (gps and gps.Dest) then
        if not D.Edition() then return yLigne end
        gps = { Dest = { nom = "Destination GPS" } }
        avecFleche = false
    end
    local dest = gps.Dest
    if dest ~= st.gpsDest then st.gpsDest, st.gpsNom = dest, majuscules(dest.nom or "Repère") end
    local distance = "·  " .. (gps.Reste and gps.TexteDistance(gps.Reste) or "calcul…")
    D.Debut("gps", x, yLigne, S(26) + H.Largeur(st.gpsNom .. distance, P.Etiquette), L.Etiquette)
    local cyl = yLigne + L.Etiquette / 2
    if avecFleche then
        -- sans minimap : flèche vers le prochain point du tracé, par rapport au regard
        local pos = ply:GetPos()
        local c = gps.Chemin
        local cible = (c and c[2]) or dest
        local rel = math.deg(math.atan2(cible.y - pos.y, cible.x - pos.x)) - EyeAngles().y
        draw.NoTexture()
        surface.SetDrawColor(K.Encre[1], K.Encre[2], K.Encre[3], a255)
        surface.DrawPoly(poly(flecheGpsOmbre, x + S(6), cyl, -rad(rel), S(100) / 100 * 0.85))
        surface.SetDrawColor(K.Or[1], K.Or[2], K.Or[3], a255)
        surface.DrawPoly(poly(flecheGps, x + S(6), cyl, -rad(rel), S(100) / 100 * 0.6))
    else
        H.Rond(x + S(5), cyl, S(5), K.Or, a255)
        H.Rond(x + S(5), cyl, S(2), K.Encre, a255)
    end
    local wn = texte(st.gpsNom, P.Etiquette, x + S(18), yLigne, K.Ivoire, a255)
    texte(distance, P.Etiquette, x + S(18) + wn + S(8), yLigne, K.Gris, a255)
    D.Fin()
    return yLigne - L.Etiquette - S(4)
end

---------------------------------------------------------------- munitions (bas droite)
local function dessinerMunitions(ply, a255)
    local wep = ply:GetActiveWeapon()
    local clip, mc, reserve, nomArme
    if IsValid(wep) then clip, mc = wep:Clip1(), wep:GetMaxClip1() end
    if not clip or clip < 0 or not mc or mc <= 0 then
        if not D.Edition() then return end
        clip, mc, reserve, nomArme = 12, 16, 48, "Munitions"
    else
        local at = wep:GetPrimaryAmmoType()
        reserve = (at and at >= 0) and ply:GetAmmoCount(at) or 0
        nomArme = tostring(wep.GetPrintName and wep:GetPrintName() or wep:GetClass())
    end

    local xr = ScrW() - S(40)
    local yBas = ScrH() - S(M.Marge or 40)
    local bas = clip / mc <= 0.25
    local avecBarrettes = mc <= 40
    local yTexte = avecBarrettes and (yBas - S(16) - S(12)) or yBas
    if string.sub(nomArme, 1, 1) == "#" then nomArme = language.GetPhrase(string.sub(nomArme, 2)) end
    nomArme = majuscules(nomArme)
    local largeur = max(H.Largeur(nomArme, P.Etiquette), H.Largeur(tostring(clip), P.Chargeur) + S(8) + H.Largeur("/ " .. reserve, P.Reserve),
        avecBarrettes and (mc*S(5) + (mc-1)*S(4)) or 0)
    local haut = yTexte - L.Chargeur - S(4) - L.Etiquette
    D.Debut("arme", xr-largeur, haut, largeur, yBas-haut, 1)
    local wr = texte("/ " .. reserve, P.Reserve, xr, yTexte - L.Reserve - S(6), K.Gris, a255, 2)
    texte(tostring(clip), P.Chargeur, xr - wr - S(8), yTexte - L.Chargeur, bas and K.Ambre or K.Ivoire, a255, 2)
    texte(nomArme, P.Etiquette, xr, yTexte - L.Chargeur - S(4) - L.Etiquette, K.Gris, a255, 2)

    if avecBarrettes then
        local bw, ecart = S(5), S(4)
        local x0 = xr - (mc * bw + (mc - 1) * ecart)
        for i = 1, mc do
            H.Boite(x0 + (i - 1) * (bw + ecart), yBas - S(16), bw, S(16), S(2), K.Ivoire, i <= clip and a255 * 0.95 or a255 * 0.14)
        end
    end
    D.Fin()
end

---------------------------------------------------------------- dessin
hook.Add("HUDPaint", "LPHud.Minimap", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    maj(ply)
    if st.vis < 0.01 then return end
    local a255 = 255 * st.vis
    local w, h = S(M.Largeur or 330), S(M.Hauteur or 200)
    local x = S(M.Marge or 40)
    local yBarres = ScrH() - S(M.Marge or 40) - S(6)
    local largeurInfos = preparerIdentite(ply)
    local ac = D.Edition() and a255 or a255 * st.opacite

    if not H.MinimapAffichee or H.MinimapAffichee() then
        -- cadre, plan, barres ; soif à la verticale, à droite du plan
        local y = yBarres - S(12) - h
        local hautBloc = y - S(10) - 2*L.Etiquette - S(4)
        local droite = st.soif and (S(12) + S((istable(M.Soif) and M.Soif.Largeur) or 7)) or S(3)
        local xIdentite = x + w + S(36) + (st.soif and S(12) or 0)
        local gauche = x - S(3)
        D.BlocMinicarte(gauche, hautBloc, xIdentite - gauche + largeurInfos, yBarres + S(6) - hautBloc, w + S(3) + droite)
        D.Debut("carte", x - S(3), y - S(3), w + S(6), h + S(6))
        H.Boite(x - S(3), y - S(3), w + S(6), h + S(6), S((M.Rayon or 17) + 3), K.Encre, a255 * 0.85)
        dessinerPlan(ply, x, y, w, h, a255)
        D.Fin()
        dessinerBarres(x, yBarres, w, ac, false)
        if st.soif then
            dessinerSoif(x + w + S(12), y + S(8), h - S(16), ac)
        end
        local yLigne = ligneGps(ply, x, y - S(10) - L.Etiquette, a255, false)
        local zone = st.zoneMaj or (D.Edition() and "QUARTIER")
        if zone then
            D.Debut("zone", x, yLigne, H.Largeur(zone, P.Etiquette), L.Etiquette)
            texte(zone, P.Etiquette, x, yLigne, K.Gris, ac)
            D.Fin()
        end
        dessinerIdentite(xIdentite, y + h, ac)
        D.FinBlocMinicarte()
    else
        -- minimap masquée (lp_hud_minimap 0) : barres (avec la soif), identité au-dessus, GPS avec flèche de direction
        dessinerBarres(x, yBarres, w, ac, true)
        local yHaut = dessinerIdentite(x, yBarres - S(14), ac)
        ligneGps(ply, x, yHaut - S(8) - L.Etiquette, a255, true)
    end
    dessinerMunitions(ply, a255)
end)

hook.Add("InitPostEntity", "LPHud.Minimap", function() st.argent = nil st.banqueProchaine = RealTime() + 5 end)

---------------------------------------------------------------- outils de relevé (client seulement, aucun envoi au serveur)
local function vecTexte(v) return string.format("Vector(%d, %d, %d)", math.Round(v.x), math.Round(v.y), math.Round(v.z)) end

concommand.Add("lp_minimap_ici", function(ply, _, args)
    if not IsValid(ply) then return end
    local nom = table.concat(args, " ")
    if nom == "" then nom = "Lieu" end
    local ligne = string.format('{ nom = "%s", pos = %s, couleur = { 243, 239, 227 } },', nom, vecTexte(ply:GetPos()))
    SetClipboardText(ligne)
    print("[LP HUD] À coller dans Minimap.Lieux (sh_config.lua), copié dans le presse-papier :\n  " .. ligne)
end)

local coin1
concommand.Add("lp_minimap_zone", function(ply, _, args)
    if not IsValid(ply) then return end
    if args[1] == "1" then
        coin1 = ply:GetPos()
        print("[LP HUD] Premier coin noté : " .. vecTexte(coin1) .. ". Va au coin opposé : lp_minimap_zone 2 <nom>")
        return
    end
    if args[1] == "2" then
        if not coin1 then print("[LP HUD] Fais d'abord lp_minimap_zone 1") return end
        local nom = table.concat(args, " ", 2)
        if nom == "" then nom = "Zone" end
        local ligne = string.format('{ nom = "%s", min = %s, max = %s },', nom, vecTexte(coin1), vecTexte(ply:GetPos()))
        SetClipboardText(ligne)
        print("[LP HUD] À coller dans Minimap.Zones (sh_config.lua), copié dans le presse-papier :\n  " .. ligne)
        return
    end
    print("[LP HUD] Usage : lp_minimap_zone 1   puis   lp_minimap_zone 2 <nom>")
end)

concommand.Add("lp_minimap_diag", function()
    print("[LP HUD] minimap : map " .. carteNom .. ", plan " .. (carte and "configuré" or "ABSENT"))
    if not carte then return end
    local n, ok = 0, 0
    for ty = 0, carte.grille - 1 do
        for tx = 0, carte.grille - 1 do
            local cle = tx .. "_" .. ty
            local m = matTuile(cle)
            if H.MinimapSource[cle] ~= "absente" then n = n + 1 if m then ok = ok + 1 end end
        end
    end
    local src = {}
    for _, v in pairs(H.MinimapSource) do src[v] = (src[v] or 0) + 1 end
    print(string.format("  tuiles : %d chargées sur %d", ok, n))
    for k, v in pairs(src) do print("  " .. k .. " : " .. v) end
    print("  zoom actuel : " .. math.Round(st.upp, 2) .. " u/px, intérieur : " .. tostring(st.interieur))
end)

