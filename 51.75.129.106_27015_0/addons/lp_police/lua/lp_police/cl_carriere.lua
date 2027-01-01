-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_carriere.lua
--[[-------------------------------------------------------------------------
    lp_police : annonces de carrière (client)
    Promotion, rétrogradation, mise à pied, réintégration : grande annonce animée
    en haut de l'écran du joueur concerné (médaillon de l'insigne, onde, rayons,
    étincelles pour une promotion), puis éclat sur la pastille du HUD.

    Réseau : « LPPolice.Carriere » (serveur → client uniquement, voir sv_base.lua).
    Rien n'est dessiné hors annonce (retour immédiat dans HUDPaint).
    Aperçu local : lp_police_test_carriere 1|2|3|4 (purement visuel, rien n'est envoyé au serveur).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C = U.C
local S = U.S

local OR      = { 198, 163, 94 }
local ORANGE  = { 234, 128, 84 }

-- 1 promotion, 2 rétrogradation, 3 mise à pied, 4 réintégration
local TYPES = {
    [1] = { titre = "PROMOTION",      couleur = OR,      son = "promotion",      fete = true },
    [2] = { titre = "RÉTROGRADATION", couleur = ORANGE,  son = "retrogradation", choc = true },
    [3] = { titre = "MISE À PIED",    couleur = C.Rouge, son = "miseapied",      choc = true, icone = "lock" },
    [4] = { titre = "RÉINTÉGRATION",  couleur = C.Vert,  son = "reintegration",  fete = true, icone = "unlock" },
}

local file, cur = {}, nil

local function gradeNom(corps, n)
    if not LPPolice.GradeDef(corps, n) then return "" end
    return LPPolice.NomGrade(corps, n)          -- 1.14.21 : « Lieutenant · RAID »
end

local function sousTitre(a)
    local par = a.par ~= "" and a.par or nil
    if a.typ == 1 then
        return par and ("Par décision de " .. par) or "Pour ton temps de service. Félicitations."
    elseif a.typ == 2 then
        return par and ("Décision de " .. par) or "Décision de la hiérarchie"
    elseif a.typ == 3 then
        local fin = a.jusqu > 0 and ("Jusqu'au " .. os.date("%d/%m à %H:%M", a.jusqu)) or "Durée indéterminée"
        return fin .. (par and (" · décision de " .. par) or "")
    else
        return "Tu peux reprendre le service" .. (par and (" · décision de " .. par) or "")
    end
end

local function demarrer(a)
    local def = TYPES[a.typ]
    a.def = def
    a.t0 = RealTime()
    a.duree = (LPPolice.Config.Carriere or {}).Duree or 6.5
    a.grand = a.typ == 3 and "Suspendu du service" or gradeNom(a.corps, a.grade)
    if a.grand == "" then a.grand = a.corps == "raid" and "RAID" or "Police nationale" end
    a.sous = sousTitre(a)
    -- étincelles : trajectoires fixées à l'avance (aucune allocation pendant le dessin)
    a.etincelles = {}
    if def.fete then
        for i = 1, 22 do
            a.etincelles[i] = { ang = (i / 22) * math.pi * 2 + math.Rand(-0.12, 0.12), dist = math.Rand(0.9, 1.9),
                                taille = math.Rand(1.6, 3.4), retard = math.Rand(0, 0.25) }
        end
    end
    -- sons
    local sons = (LPPolice.Config.Carriere or {}).Sons or {}
    for i, son in ipairs(sons[def.son] or {}) do
        if son ~= "" then
            if i == 1 then surface.PlaySound(son)
            else timer.Simple(0.35 * (i - 1), function() surface.PlaySound(son) end) end
        end
    end
    -- éclat de la pastille du HUD à la fin de l'annonce (promotion, réintégration)
    if def.fete then U.EclatGrade = a.t0 + a.duree - 0.5 end
    cur = a
end

local function ajouter(a)
    if not TYPES[a.typ] then return end
    if cur then
        if #file < 4 then file[#file + 1] = a end
    else
        demarrer(a)
    end
end

net.Receive("LPPolice.Carriere", function()
    ajouter({
        typ = net.ReadUInt(3), corps = net.ReadString(), grade = net.ReadUInt(8),
        par = net.ReadString(), jusqu = net.ReadUInt(32),
    })
end)

---------------------------------------------------------------- dessin
-- rayons de lumière tournants (triangles)
local tri = { {}, {}, {} }
local function rayons(cx, cy, r0, long, n, rot, c, a)
    draw.NoTexture()
    surface.SetDrawColor(c[1], c[2], c[3], a)
    for i = 0, n - 1 do
        local ang = rot + i / n * math.pi * 2
        local l = long * (i % 2 == 0 and 1 or 0.68)
        local larg = 0.055
        tri[1].x, tri[1].y = cx + math.cos(ang) * r0, cy + math.sin(ang) * r0
        tri[2].x, tri[2].y = cx + math.cos(ang + larg) * l, cy + math.sin(ang + larg) * l
        tri[3].x, tri[3].y = cx + math.cos(ang - larg) * l, cy + math.sin(ang - larg) * l
        surface.DrawPoly(tri)
    end
end

-- texte espacé (lettres une à une, UTF-8), centré sur cx ; renvoie la largeur
local lettres = {}
local function espace(texte, police, cx, y, esp, c, a)
    local n = 0
    for ch in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 lettres[n] = ch end
    surface.SetFont(police)
    local total = 0
    for i = 1, n do total = total + surface.GetTextSize(lettres[i]) + (i < n and esp or 0) end
    local x = cx - total / 2
    surface.SetTextColor(c[1], c[2], c[3], a)
    for i = 1, n do
        surface.SetTextPos(math.floor(x + 0.5), math.floor(y + 0.5))
        surface.DrawText(lettres[i])
        x = x + surface.GetTextSize(lettres[i]) + esp
    end
    return total
end

local reflet = { {}, {}, {}, {} }
local SOMBRE = { 11, 20, 40 }

local function phase(t, debut, duree) return math.Clamp((t - debut) / duree, 0, 1) end

hook.Add("HUDPaint", "LPPolice.Carriere", function()
    local a = cur
    if not a then return end
    local t = RealTime() - a.t0
    if t > a.duree then
        cur = nil
        local suivant = table.remove(file, 1)
        if suivant then demarrer(suivant) end
        return
    end
    local def = a.def
    local col = def.couleur
    local P, LH = U.P, U.LH

    local entree = U.Sortie(t / 0.45)
    local sortie = 1 - U.Sortie(phase(t, a.duree - 0.6, 0.6))
    local vis = math.min(entree, sortie)
    local monte = (1 - sortie) * S(24)          -- l'ensemble s'élève en disparaissant

    local cx = ScrW() / 2
    local R = S(50)
    local cy = ScrH() * 0.2 + R - monte

    -- secousse à l'impact (rétrogradation, mise à pied)
    if def.choc then
        local k = phase(t, 0.42, 0.45)
        if k > 0 and k < 1 then cx = cx + math.sin(k * math.pi * 7) * S(6) * (1 - k) end
    end

    -- fond : bande sombre aux bords fondus
    local hautBande = cy - R - S(34)
    local basBande = cy + R + S(30) + LH.Sur + S(8) + LH.Ecran + S(18) + LH.Texte + S(30)
    -- voile sombre aux bords fondus (texture materials/lp_police/ui/voile.png ; repli : boîte arrondie)
    local demi = S(640) * (0.6 + 0.4 * entree)
    local hb = basBande - hautBande
    local voile = U.Mat("lp_police/ui/voile.png")
    if voile then
        surface.SetDrawColor(C.Voile[1], C.Voile[2], C.Voile[3], 235 * vis)
        surface.SetMaterial(voile)
        surface.DrawTexturedRect(math.floor(cx - demi), math.floor(hautBande - hb * 0.35), math.floor(demi * 2), math.floor(hb * 1.7))
    else
        H.Boite(cx - S(340), hautBande, S(680), hb, S(28), C.Voile, 160 * vis)
    end

    -- rayons et halo (promotion, réintégration)
    local echelle = def.choc and U.Sortie(t / 0.42) or U.Rebond(t / 0.6)
    if def.choc then
        -- le médaillon tombe d'en haut puis rebondit à peine
        cy = cy - (1 - echelle) * S(60)
    end
    if def.fete then
        local ar = phase(t, 0.15, 0.7)
        rayons(cx, cy, R * 0.9, R * (1.5 + 1.3 * U.Sortie(ar)), 16, t * 0.35, col, 28 * vis * ar)
        rayons(cx, cy, R * 0.9, R * (1.2 + 0.8 * U.Sortie(ar)), 16, -t * 0.22 + 0.2, col, 18 * vis * ar)
    end
    H.Rond(cx, cy, R * 1.32 * echelle, col, 18 * vis)
    H.Rond(cx, cy, R * 1.16 * echelle, col, 30 * vis)

    -- ondes de choc
    for i, retard in ipairs(def.fete and { 0.18, 0.42 } or { 0.42 }) do
        local k = phase(t, retard, 1.0)
        if k > 0 and k < 1 then
            local e = U.Sortie(k)
            U.Anneau(cx, cy, R * (1 + 1.5 * e), math.max(1, S(4) * (1 - e)), 1, col, 210 * (1 - k) * vis)
        end
    end

    -- étincelles
    for _, p in ipairs(a.etincelles) do
        local k = phase(t, 0.3 + p.retard, 1.3)
        if k > 0 and k < 1 then
            local d = R * (1.05 + p.dist * U.Sortie(k))
            local px, py = cx + math.cos(p.ang) * d, cy + math.sin(p.ang) * d + k * k * S(18)
            H.Rond(px, py, S(p.taille) * (1 - k * 0.7), k < 0.5 and C.Blanc or col, 255 * (1 - k) * vis)
        end
    end

    -- médaillon
    local r = R * echelle
    if r > 1 then
        H.Rond(cx, cy, r, SOMBRE, 250 * vis)
        H.Rond(cx, cy, r - S(6), { col[1] * 0.16 + 10, col[2] * 0.16 + 12, col[3] * 0.16 + 18 }, 255 * vis)
        U.Anneau(cx, cy, r, S(3), 1, C.Bord, 255 * vis)
        U.Anneau(cx, cy, r, S(3), U.Sortie(phase(t, 0.1, 0.9)), col, 255 * vis)

        local glyphe, logo = U.Glyphe(a.corps, a.grade, false)
        local pop = def.choc and U.Sortie(phase(t, 0.3, 0.35)) or U.Rebond(phase(t, 0.28, 0.5))
        local ga = 255 * vis * math.min(1, pop * 1.5) * (a.typ == 3 and 0.45 or 1)
        if glyphe then
            local tg = R * 1.3 * pop
            U.Image(glyphe, cx - tg / 2, cy - tg / 2, tg, tg, ga)
        else
            H.Icone("police", cx, cy, math.floor(R * 0.9), C.Texte, ga)   -- taille fixe : une seule police d'icônes
        end
        -- reflet qui balaie le médaillon (promotion)
        if def.fete then
            local k = phase(t, 0.75, 0.7)
            if k > 0 and k < 1 then
                local bx = cx - r + 2 * r * U.Sortie(k)
                H.Masque(cx - r + S(6), cy - r + S(6), 2 * (r - S(6)), 2 * (r - S(6)), r)
                surface.SetDrawColor(255, 255, 255, 60 * math.sin(k * math.pi) * vis)
                draw.NoTexture()
                reflet[1].x, reflet[1].y = bx - S(10), cy - r
                reflet[2].x, reflet[2].y = bx + S(14), cy - r
                reflet[3].x, reflet[3].y = bx - S(2), cy + r
                reflet[4].x, reflet[4].y = bx - S(26), cy + r
                surface.DrawPoly(reflet)
                H.FinMasque()
            end
        end
        -- pastille d'état (cadenas)
        if def.icone then
            local k = U.Rebond(phase(t, 0.6, 0.45))
            if k > 0 then
                local px, py, pr = cx + r * 0.7, cy + r * 0.7, S(15) * k
                H.Rond(px, py, pr + S(3), SOMBRE, 255 * vis)
                H.Rond(px, py, pr, col, 255 * vis)
                H.Icone(def.icone, px, py, math.floor(S(16)), SOMBRE, 255 * vis * math.Clamp(k, 0, 1))
            end
        end
    end

    -- textes
    local ty = ScrH() * 0.2 + 2 * R + S(30) - monte
    local k1 = U.Sortie(phase(t, 0.38, 0.5))
    if k1 > 0 then
        espace(def.titre, P.Sur, cx, ty + (1 - k1) * S(8), S(4) + (1 - k1) * S(10), col, 255 * k1 * vis)
    end
    ty = ty + LH.Sur + S(8)
    local k2 = U.Sortie(phase(t, 0.5, 0.55))
    if k2 > 0 then
        H.Texte(a.grand, P.Ecran, cx, ty + (1 - k2) * S(14), C.Texte, 255 * k2 * vis, 1)
    end
    ty = ty + LH.Ecran + S(8)
    local k3 = U.Sortie(phase(t, 0.62, 0.6))
    if k3 > 0 then
        local lw = S(160) * k3
        surface.SetDrawColor(col[1], col[2], col[3], 200 * vis)
        surface.DrawRect(math.floor(cx - lw / 2), math.floor(ty), math.floor(lw), math.max(1, math.floor(S(2))))
    end
    ty = ty + S(10)
    local k4 = U.Sortie(phase(t, 0.75, 0.55))
    if k4 > 0 then
        H.Texte(a.sous, P.Texte, cx, ty + (1 - k4) * S(8), C.Gris, 255 * k4 * vis, 1)
    end
end)

---------------------------------------------------------------- aperçu (local, purement visuel)
concommand.Add("lp_police_test_carriere", function(_, _, args)
    local typ = math.Clamp(tonumber(args[1]) or 1, 1, 4)
    local moi = LocalPlayer()
    local corps = LPPolice.Corps(moi) or "police"
    local grade = moi:GetNW2Int("LPPol_GradeNum", 0)
    if grade == 0 then grade = 5 end
    ajouter({ typ = typ, corps = corps, grade = grade, par = typ == 1 and "" or "Commandant Exemple",
              jusqu = typ == 3 and os.time() + 6 * 3600 or 0 })
end)

