-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/echelle/cl_echelle.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : échelle pivotante + nacelle — CLIENT
    - anime les os du modèle affiché (interpolation douce de l'état serveur) ;
    - affiche l'aide et les jauges au pilote (poste de commande) et en nacelle.
    Coût : une matrice par os de l'échelle et par image, pour chaque EPAN visible
    dont l'échelle est sortie (rien quand elle est rangée) ; HUD seulement
    pour le joueur assis dans une place de l'échelle.
---------------------------------------------------------------------------]]
local E = LPEchelle
local ZERO_A, ZERO_V = Angle(0, 0, 0), Vector(0, 0, 0)

-- Groupes d'os (calculés une fois par modèle affiché) : chaque os est rangé dans le
-- groupe de son ancêtre le plus proche parmi : nacelle, partie haute, bras, tourelle, pieds.
local function Groupes(csm, geo)
    local c = csm.lpeGroupes
    if c then return c end
    local cles = { [geo.os.nacelle] = "nacelle", [geo.os.haut] = "haut", [geo.os.bras] = "bras", [geo.os.base] = "base" }
    for _, n in ipairs(geo.os.pieds) do cles[n] = "pieds" end
    local ids = {}
    for n, g in pairs(cles) do
        local id = csm:LookupBone(n)
        if id then ids[id] = g end
    end
    c = {}
    for i = 0, csm:GetBoneCount() - 1 do
        local b = i
        while b and b >= 0 do
            if ids[b] then c[i] = ids[b] break end
            b = csm:GetBoneParent(b)
        end
    end
    csm.lpeGroupes = c
    csm.lpeNacelleId = csm:LookupBone(geo.os.nacelle)
    return c
end

local function MatT(v) local m = Matrix() m:SetTranslation(v) return m end
local function MatRz(deg) -- rotation autour de Z (+ : X vers Y)
    local a = math.rad(deg) local c, s = math.cos(a), math.sin(a)
    return Matrix({ { c, -s, 0, 0 }, { s, c, 0, 0 }, { 0, 0, 1, 0 }, { 0, 0, 0, 1 } })
end
local function MatRx(deg) -- rotation autour de X (+ : Y vers Z, l'avant monte)
    local a = math.rad(deg) local c, s = math.cos(a), math.sin(a)
    return Matrix({ { 1, 0, 0, 0 }, { 0, c, -s, 0 }, { 0, s, c, 0 }, { 0, 0, 0, 1 } })
end

-- Appelé par la base à chaque image, avant le dessin du modèle : interpolation de l'état
function E.Animer(ent, csm)
    local r, e, x, p = E.Etat(ent)
    local n = ent:GetNW2Float("lpe_pli", 0)
    local a = ent.lpeAff
    if not a then
        a = { r = r, e = e, x = x, p = p, n = n }
        ent.lpeAff = a
    end
    a.n = a.n + (n - a.n) * math.min(1, FrameTime() * 12)
    if E.Sons then E.Sons(ent) end
    local f = math.min(1, FrameTime() * 12) -- les valeurs réseau arrivent au plus 20 fois par seconde
    a.r = a.r + (r - a.r) * f
    a.e = a.e + (e - a.e) * f
    a.x = a.x + (x - a.x) * f
    a.p = a.p + (p - a.p) * f
end

-- Appelé pendant le calcul des os du modèle affiché (callback BuildBonePositions)
function E.Os(ent, csm)
    local geo = E.Geo(ent)
    local a = ent.lpeAff
    if not geo or not a then return end
    if a.r == 0 and a.e == 0 and a.x == 0 and a.p == 0 and a.n == 0 then return end -- rangée : pose d'origine

    -- transformations rigides dans le repère du modèle (mêmes calculs que le serveur)
    local tA = MatT(geo.base) * MatRz(-a.r) * MatT(-geo.base)
    local tB = tA * MatT(geo.pivot) * MatRx(a.e) * MatT(-geo.pivot)
    local dir = (geo.nacelle - geo.pivot):GetNormalized()
    local tC = tB * MatT(dir * a.x)
    local v = geo.nacelle + dir * a.x - geo.pivot
    local c, s = math.cos(math.rad(a.e)), math.sin(math.rad(a.e))
    local nac = geo.pivot + Vector(v.x, v.y * c - v.z * s, v.y * s + v.z * c)
    local tN = tA * MatT(nac - geo.nacelle) -- nacelle déplacée mais gardée horizontale
    local tP = MatT(geo.pieds_pos * a.p)
    local T = { base = tA, bras = tB, haut = tC, nacelle = tN, pieds = tP }

    local W = csm:GetWorldTransformMatrix()
    local Winv = W:GetInverseTR()
    local groupes = Groupes(csm, geo)
    for id, g in pairs(groupes) do
        local m = csm:GetBoneMatrix(id)
        if m then csm:SetBoneMatrix(id, W * T[g] * Winv * m) end
    end

    -- dépliage de la nacelle : rotation autour de l'os Nacelle, dans SON repère
    -- (comme « lp_glide_os Nacelle 90 0 0 », mesuré en jeu), appliquée à tout le groupe nacelle
    local nid = csm.lpeNacelleId
    local mn = nid and csm:GetBoneMatrix(nid)
    if mn and a.n > 0.001 then
        local R = Matrix()
        R:Rotate(Angle(geo.pli_angle * a.n, 0, 0))
        -- recalage contre le bout de l'échelle (repère du modèle, tourné avec la tourelle)
        local d = E.DecalageNacelle(ent, geo) * a.n
        local dm = E.PointTourelle(geo, geo.base + d, a.r) - geo.base
        local P = W * MatT(dm) * Winv * mn * R * mn:GetInverseTR()
        for id, g in pairs(groupes) do
            if g == "nacelle" then
                local m = csm:GetBoneMatrix(id)
                if m then csm:SetBoneMatrix(id, P * m) end
            end
        end
    end
end

-- ---------------------------------------------------------------- HUD
surface.CreateFont("LPEchelle_Titre", { font = "Roboto", size = 20, weight = 700, extended = true })
surface.CreateFont("LPEchelle_Texte", { font = "Roboto", size = 16, weight = 500, extended = true })

local function Touche(bind, defaut)
    local t = input.LookupBinding(bind)
    return t and string.upper(t) or defaut
end

local FOND, ACCENT, TEXTE, GRIS = Color(15, 17, 22, 215), Color(220, 60, 50), Color(235, 235, 240), Color(150, 155, 165)

local function Jauge(x, y, w, nom, v, max, unite)
    draw.SimpleText(nom, "LPEchelle_Texte", x, y, GRIS)
    draw.SimpleText(string.format("%d %s", math.Round(v), unite), "LPEchelle_Texte", x + w, y, TEXTE, TEXT_ALIGN_RIGHT)
    draw.RoundedBox(2, x, y + 20, w, 4, Color(255, 255, 255, 25))
    draw.RoundedBox(2, x, y + 20, w * math.Clamp(math.abs(v) / max, 0, 1), 4, ACCENT)
end

hook.Add("HUDPaint", "LP_Echelle", function()
    local ply = LocalPlayer()
    if IsValid(ply:GetNW2Entity("lpe_grimpe")) then
        local texte = string.format("%s / %s : monter / descendre   ·   %s : lâcher l'échelle",
            Touche("+forward", "Z"), Touche("+back", "S"), Touche("+jump", "ESPACE"))
        surface.SetFont("LPEchelle_Texte")
        local tw = surface.GetTextSize(texte)
        draw.RoundedBox(6, ScrW() * 0.5 - tw * 0.5 - 14, ScrH() - 140, tw + 28, 30, FOND)
        draw.SimpleText(texte, "LPEchelle_Texte", ScrW() * 0.5, ScrH() - 125, TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    local siege = ply:GetVehicle()
    if not IsValid(siege) then
        -- à pied : aide « E : monter sur l'échelle » quand on peut l'attraper
        local t = CurTime()
        if t > (ply.lpeProchainScan or 0) then
            ply.lpeProchainScan = t + 0.3
            ply.lpePrise = nil
            for _, e in ipairs(ents.FindInSphere(ply:GetPos(), E.PORTEE_CAMION or 700)) do
                local mode = e.LPEchelle and E.PeutAttraper(e, ply:GetPos())
                if mode then ply.lpePrise, ply.lpePriseMode = e, mode break end
            end
        end
        if IsValid(ply.lpePrise) then
            local texte = Touche("+use", "E") .. (ply.lpePriseMode == "haut" and " : redescendre par l'échelle" or " : monter sur l'échelle")
            surface.SetFont("LPEchelle_Texte")
            local tw = surface.GetTextSize(texte)
            draw.RoundedBox(6, ScrW() * 0.5 - tw * 0.5 - 14, ScrH() - 140, tw + 28, 30, FOND)
            draw.SimpleText(texte, "LPEchelle_Texte", ScrW() * 0.5, ScrH() - 125, TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end
    local poste = siege:GetNWBool("lpe_poste", false)
    local place = siege:GetNWInt("lpe_nacelle", 0)
    if not poste and place == 0 then return end
    local ent = siege:GetParent()
    local geo = IsValid(ent) and E.Geo(ent)
    if not geo then return end

    local r, e, x, p = E.Etat(ent)
    local urgence = ent:GetNW2Bool("lpe_urgence", false)
    local w, h = 340, poste and 250 or 120
    local px, py = ScrW() - w - 30, ScrH() * 0.5 - h * 0.5
    draw.RoundedBox(8, px, py, w, h, FOND)
    draw.RoundedBox(0, px, py, 4, h, ACCENT)
    draw.SimpleText(poste and "ÉCHELLE — POSTE DE COMMANDE" or "NACELLE", "LPEchelle_Titre", px + 18, py + 12, TEXTE)

    local y = py + 44
    if urgence then
        draw.SimpleText("Repli d'urgence en cours…", "LPEchelle_Texte", px + 18, y, ACCENT)
        y = y + 26
    end
    if poste then
        local etatPieds = p >= 1 and "sortis" or (p <= 0 and "rentrés" or "en mouvement")
        local n = ent:GetNW2Float("lpe_pli", 0)
        local etatNac = n >= 1 and "dépliée" or (n <= 0 and "repliée" or "en mouvement")
        draw.SimpleText("Stabilisateurs : " .. etatPieds .. "   ·   Nacelle : " .. etatNac, "LPEchelle_Texte", px + 18, y, p >= 1 and TEXTE or GRIS)
        y = y + 26
        Jauge(px + 18, y, w - 36, "Rotation", r, E.ROT_MAX, "°") y = y + 32
        Jauge(px + 18, y, w - 36, "Élévation", e, E.ELEV_MAX, "°") y = y + 32
        Jauge(px + 18, y, w - 36, "Déploiement", x, geo.ext_max, "u") y = y + 34
        local aide = p >= 1 and "← → orienter   ↑ ↓ lever   Maj + ↑ ↓ déployer"
            or (Touche("+reload", "R") .. " : sortir les stabilisateurs (camion à l'arrêt)")
        draw.SimpleText(aide, "LPEchelle_Texte", px + 18, y, GRIS)
        draw.SimpleText(Touche("+reload", "R") .. " stabilisateurs · " .. Touche("+jump", "ESPACE") .. " repli d'urgence",
            "LPEchelle_Texte", px + 18, y + 20, GRIS)
    else
        draw.SimpleText(string.format("Hauteur : élévation %d°, déploiement %d u", math.Round(e), math.Round(x)),
            "LPEchelle_Texte", px + 18, y, TEXTE)
        draw.SimpleText(ent:GetNW2Float("lpe_pli", 0) >= 1 and (Touche("+use", "E") .. " : te lever sur la plateforme de la nacelle") or "La nacelle se déplie quand l'échelle se lève", "LPEchelle_Texte", px + 18, y + 22, GRIS)
    end
end)

-- ---------------------------------------------------------------- sons
-- Calculés par chaque client à partir de l'état réseau déjà reçu : aucun message en plus.
--   Manipulation : moteur hydraulique en boucle + bip d'avertissement pendant les mouvements,
--                  bruit d'arrêt à la fin du mouvement.
--   Montée à pied : pas sur les barreaux, pour soi et pour les autres joueurs.
local SON_MOTEUR = "plats/elevator_move_loop1.wav"
local SON_ARRET  = "plats/elevator_stop1.wav"
local SON_BIP    = "buttons/blip1.wav"
local PAS        = { "player/footsteps/ladder1.wav", "player/footsteps/ladder2.wav",
                     "player/footsteps/ladder3.wav", "player/footsteps/ladder4.wav" }

local function EtatSon(ent)
    return ent:GetNW2Float("lpe_rot", 0) + ent:GetNW2Float("lpe_elev", 0) * 3
        + ent:GetNW2Float("lpe_ext", 0) * 7 + ent:GetNW2Float("lpe_pieds", 0) * 11
        + ent:GetNW2Float("lpe_pli", 0) * 13
end

-- Appelé par E.Animer (donc seulement pour un EPAN affiché à l'écran)
function E.Sons(ent)
    local t = CurTime()
    local etat = EtatSon(ent)
    if ent.lpeSonEtat ~= nil and etat ~= ent.lpeSonEtat then ent.lpeSonVu = t end
    ent.lpeSonEtat = etat
    -- les valeurs réseau arrivent par à-coups (20 Hz) : on considère le mouvement
    -- terminé 0,25 s après le dernier changement
    local bouge = ent.lpeSonVu and t - ent.lpeSonVu < 0.25

    if bouge then
        if not ent.lpeMoteur then
            ent.lpeMoteur = CreateSound(ent, SON_MOTEUR)
            ent.lpeMoteur:SetSoundLevel(70)
            ent.lpeMoteur:PlayEx(0.45, 90)
        end
        if t > (ent.lpeProchainBip or 0) then
            ent.lpeProchainBip = t + 0.8
            ent:EmitSound(SON_BIP, 68, 120, 0.5)
        end
    elseif ent.lpeMoteur then
        ent.lpeMoteur:Stop()
        ent.lpeMoteur = nil
        ent:EmitSound(SON_ARRET, 70, 100, 0.5)
    end
end

hook.Add("EntityRemoved", "LP_Echelle_Sons", function(ent)
    if ent.lpeMoteur then
        ent.lpeMoteur:Stop()
        ent.lpeMoteur = nil
    end
end)

-- Pas sur les barreaux : un pas tous les 28 unités parcourues le long de l'échelle
hook.Add("Think", "LP_Echelle_Pas", function()
    for _, ply in ipairs(player.GetAll()) do
        local ent = ply:GetNW2Entity("lpe_grimpe")
        local tient = IsValid(ent)
        if tient then
            local pos = ply:GetPos()
            if not ply.lpePasPos then
                ply.lpePasPos = pos
                ply:EmitSound(PAS[math.random(#PAS)], 65, 100, 0.6) -- on attrape l'échelle
            elseif pos:DistToSqr(ply.lpePasPos) > 28 * 28 then
                ply.lpePasPos = pos
                ply:EmitSound(PAS[math.random(#PAS)], 65, math.random(95, 105), 0.6)
            end
        elseif ply.lpePasPos then
            ply.lpePasPos = nil
            ply:EmitSound(PAS[math.random(#PAS)], 65, 90, 0.5) -- on lâche
        end
    end
end)

