-- oink.industries
-- lua source: addons/ark_postfx/lua/ark_postfx/cl_postfx.lua
-- Cote client : moteur du post-process. Aucun crochet permanent : Think, RenderScreenspaceEffects et
-- PostDrawTranslucentRenderables sont poses au premier effet et retires quand le dernier se termine.
--
-- La secousse et le coup de zoom sont faits EN ECRAN (image redessinee decalee, tournee, agrandie) : aucune vue n'est
-- renvoyee par CalcView, donc aucune camera n'est cassee (camera de jeu, cinematiques ARK_CINE, cameras de pilotage),
-- et l'effet suit toujours la camera reellement affichee.
-- Garde-fous : chaque effet a une duree bornee (duree_max) ; tout est vide a la mort, a la deconnexion (ShutDown), au
-- changement d'arme (effets de plus de 0,75 s), quand le plafond serveur ou l'intensite client passe a 0.

local P = ARK_POSTFX

local cvIntensite = CreateClientConVar("ark_postfx_intensite", "1", true, false, "Post-process des grandes invocations : intensite globale (0 = coupe)", 0, 1)
local cvSecousse = CreateClientConVar("ark_postfx_secousse", "1", true, false, "Post-process : secousse et coups de zoom (0 = aucun)", 0, 1)
local cvFlash = CreateClientConVar("ark_postfx_flash", "1", true, false, "Post-process : flashs et lignes de vitesse (0 = aucun, confort photosensible)", 0, 1)
local cvFlou = CreateClientConVar("ark_postfx_flou", "1", true, false, "Post-process : flous radial et de mouvement (0 = aucun)", 0, 1)
local cvSon = CreateClientConVar("ark_postfx_son", "1", true, false, "Post-process : volume du grave (0 = muet)", 0, 1)

local HOOK = "ArkPostFX"
local MAX_EFFETS, MAX_ONDES, MAX_PARTICULES, N_LIGNES, N_RADIAL = 8, 4, 48, 32, 10

local effets = {}            -- effets en cours
local ondes = {}             -- ondes de choc en cours
local anneaux = {}           -- anneaux de poussiere au sol en cours
local actif = false
local derniers = {}          -- anti-doublon client
local arme                   -- arme active du joueur local (detection du changement)
local sonsJoues = {}         -- [chemin] = true : sons a couper au nettoyage
P.Stats = P.Stats or { n = 0, ms = 0, max = 0 }

-- ── materiaux ────────────────────────────────────────────────────────────────
local MAT_COPIE = CreateMaterial("arkaia_postfx_copie", "UnlitGeneric", {
    ["$basetexture"] = "_rt_FullFrameFB", ["$ignorez"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})
local MAT_VIGNETTE = Material("arkaia_postfx/vignette")
for _, ch in ipairs(P.SONS) do util.PrecacheSound(ch) end
local MAT_POUSSIERE = Material("arkaia_postfx/poussiere")
local MAT_ECLAT = Material("arkaia_postfx/eclat")
local MAT_ANNEAU = Material("arkaia_postfx/anneau_sol")
local MAT_ONDES = {}
for i = 1, MAX_ONDES do
    MAT_ONDES[i] = CreateMaterial("arkaia_postfx_onde_" .. i, "Refract", {
        ["$normalmap"] = "arkaia_postfx/onde_normale", ["$refractamount"] = "0", ["$refracttint"] = "[1 1 1]",
        ["$bluramount"] = "0", ["$nocull"] = "1", ["$model"] = "0",
    })
end

-- ── etat agrege d'une image (reutilise, aucune allocation par image) ─────────
local S = { dx = 0, dy = 0, roll = 0, zoom = 0, marge = 0, mulR = 1, mulG = 1, mulB = 1, flashA = 0, flashR = 255, flashG = 255, flashB = 255,
            sat = 0, contraste = 0, lum = 0, r = 0, g = 0, b = 0, vignette = 0, bloom = 0, radial = 0, lignes = 0,
            mvt = 0, nettete = 0, cadre = 0, focus = nil, focusK = 0, chaudR = 0, chaudG = 0, chaudB = 0 }
-- lecture seule (tests hors jeu, diagnostic) : etat agrege de l'image courante
function P.Etat() return S end
local CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
             ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0,
             ["$pp_colour_mulb"] = 0 }

-- ── particules d'ecran (poussiere et eclats), pool fixe ──────────────────────
local parts = {}
for i = 1, MAX_PARTICULES do parts[i] = { vie = 0 } end

-- ── lignes de vitesse : triangles pre-alloues ────────────────────────────────
local lignes = {}
for i = 1, N_LIGNES do lignes[i] = { tri = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }, ang = 0, rin = 0, larg = 0 } end
local lignesTirage = 0

local function Lisse(x) return x * x * (3 - 2 * x) end

local function Enveloppe(pi, tl, quad)
    if tl < 0 then return 0 end
    local m = pi.monte_e
    if tl < m then return Lisse(tl / m) end
    tl = tl - m
    if tl < pi.tenue then return 1 end
    tl = tl - pi.tenue
    local d = pi.descente
    if tl >= d then return 0 end
    local x = 1 - tl / d
    return quad and x * x or Lisse(x)
end

-- Le joueur local pilote-t-il l'entite ? lui-meme, proprietaire, conducteur d'un vehicule, cavalier (parente a la
-- creature, ou dans un siege parente a elle), NW2 « ArkPilote » de la creature ou « ArkMonture » du joueur, camera.
local function EstPilote(ent, ply)
    if not IsValid(ent) then return false end
    if ent == ply or ent:GetOwner() == ply then return true end
    if ent:IsVehicle() and ent:GetDriver() == ply then return true end
    if ent:GetNW2Entity("ArkPilote") == ply or ply:GetNW2Entity("ArkMonture") == ent then return true end
    if ply:GetParent() == ent then return true end
    local v = ply:GetVehicle()
    if IsValid(v) and (v == ent or v:GetParent() == ent) then return true end
    return ply:GetViewEntity() == ent
end

-- ── nettoyage ────────────────────────────────────────────────────────────────
local Retirer

local function Vider()
    for i = #effets, 1, -1 do effets[i] = nil end
    for i = #ondes, 1, -1 do ondes[i] = nil end
    for i = #anneaux, 1, -1 do anneaux[i] = nil end
    for i = 1, MAX_PARTICULES do parts[i].vie = 0 end
    local lp = LocalPlayer()
    if IsValid(lp) then for ch in pairs(sonsJoues) do lp:StopSound(ch) end end
    sonsJoues = {}
    Retirer()
end
P.Vider = Vider

function P.Arreter(ent)
    if ent == nil then Vider() return end
    for i = #effets, 1, -1 do if effets[i].ent == ent then table.remove(effets, i) end end
end

-- ── evenements ponctuels d'une piste (son, poussiere, onde) ──────────────────
local function JouerSon(e, pi, k)
    local v = (pi.vol or 1) * math.min(1, k ^ 0.6) * cvSon:GetFloat()
    if v < 0.03 then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    lp:EmitSound(pi.fichier, 0, 100, math.min(1, v), CHAN_STATIC)
    sonsJoues[pi.fichier] = true
    hook.Run("ArkPostFX_Son", pi.fichier, v)
end

local Recolorer
local function Melange(r, g, b, c, w)
    return r + (c[1] - r) * w, g + (c[2] - g) * w, b + (c[3] - b) * w
end

local function Poussieres(e, pi, k)
    local n = math.floor((pi.n or 20) * math.min(1, k))
    if n < 3 then return end
    local W, H = ScrW(), ScrH()
    local fx, fy = W * 0.5, H * 0.62
    local sc = e.pos:ToScreen()
    if sc.visible then fx, fy = math.Clamp(sc.x, W * 0.2, W * 0.8), math.Clamp(sc.y, H * 0.3, H * 0.85) end
    local duree = pi.duree or 1.2
    local libres = 0
    for i = 1, MAX_PARTICULES do
        if libres >= n then break end
        local p = parts[i]
        if p.vie <= 0 then
            libres = libres + 1
            local eclat = math.random() < (pi.eclats or 0.33)
            local a = math.Rand(0, math.pi * 2)
            p.eclat = eclat
            p.age = 0
            p.vie = duree * math.Rand(0.6, 1.0)
            if eclat then
                -- eclats : partent du bas / du centre de l'evenement, vers les bords, retombent
                p.x, p.y = fx + math.cos(a) * W * 0.08, fy + math.sin(a) * H * 0.06
                -- trajectoire basse (pas de cailloux qui flottent dans le ciel), eclats sombres et anguleux
                local v = math.Rand(0.5, 1.2) * W
                p.vx, p.vy = math.cos(a) * v, math.abs(math.sin(a)) * v * 0.3 - H * math.Rand(0.15, 0.45)
                p.taille = math.Rand(0.008, 0.022) * W
                p.rot, p.vrot = math.Rand(0, 360), math.Rand(-720, 720)
                p.alpha = 245
                p.r, p.g, p.b = 78, 66, 54
                if pi.teinte then p.r, p.g, p.b = Melange(p.r, p.g, p.b, pi.teinte, 0.15) end
            else
                -- poussiere : nappes qui montent du bas de l'ecran et s'etalent
                local cote = (libres % 2 == 0) and -1 or 1
                p.x = W * 0.5 + cote * math.Rand(0.05, 0.55) * W
                p.y = H * math.Rand(0.75, 1.1)
                p.vx, p.vy = cote * math.Rand(0.05, 0.25) * W, -math.Rand(0.04, 0.16) * H
                p.taille = math.Rand(0.22, 0.42) * H
                p.rot, p.vrot = math.Rand(0, 360), math.Rand(-25, 25)
                p.alpha = math.Rand(70, 120)
                p.r, p.g, p.b = 168, 150, 128
                if pi.teinte then p.r, p.g, p.b = Melange(p.r, p.g, p.b, pi.teinte, 0.3) end
            end
            p.k = math.min(1, k)
        end
    end
end

local function Onde(e, pi)
    if #ondes >= MAX_ONDES then table.remove(ondes, 1) end
    local f = (pi.force or 0.15) * math.min(2, e.force) * cvIntensite:GetFloat() * P.cvServeur:GetFloat()
    if f <= 0.005 then return end
    ondes[#ondes + 1] = { pos = e.pos + Vector(0, 0, (pi.hauteur or 0) + 3), debut = CurTime(), duree = pi.duree or 0.8,
                          rayon = pi.rayon or 1000, force = f, vertical = pi.vertical }
end

local function Anneau(e, pi)
    if #anneaux >= MAX_ONDES then table.remove(anneaux, 1) end
    local a = (pi.alpha or 0.7) * math.min(1, e.force) * cvIntensite:GetFloat() * P.cvServeur:GetFloat()
    if a <= 0.02 then return end
    -- pose au sol sous l'evenement (une seule trace, au declenchement)
    local tr = util.TraceLine({ start = e.pos + Vector(0, 0, 60), endpos = e.pos - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
    local c = pi.couleur or { 225, 205, 175 }
    anneaux[#anneaux + 1] = { pos = (tr.Hit and tr.HitPos or e.pos) + Vector(0, 0, 4), debut = CurTime(), duree = pi.duree or 1.2,
                              rayon = pi.rayon or 1500, alpha = a, r = c[1], g = c[2], b = c[3] }
end

-- ── evaluation de tous les effets (une fois par image, dans Think) ───────────
local function Evaluer(t)
    S.dx, S.dy, S.roll, S.zoom = 0, 0, 0, 0
    S.flashA, S.flashR, S.flashG, S.flashB = 0, 0, 0, 0
    S.sat, S.contraste, S.lum, S.r, S.g, S.b = 0, 0, 0, 0, 0, 0
    S.vignette, S.bloom, S.radial, S.lignes, S.mvt, S.nettete, S.cadre = 0, 0, 0, 0, 0, 0, 0
    S.mulR, S.mulG, S.mulB = 1, 1, 1
    S.chaudR, S.chaudG, S.chaudB = 0, 0, 0
    S.focus, S.focusK = nil, 0
    local ampEnv, rollEnv = 0, 0
    local flashPoids = 0
    local oeil = EyePos()
    local base = cvIntensite:GetFloat() * P.cvServeur:GetFloat()
    local cSec, cFla, cFlo = cvSecousse:GetFloat(), cvFlash:GetFloat(), cvFlou:GetFloat()

    for ie = #effets, 1, -1 do
        local e = effets[ie]
        if t > e.fin then
            table.remove(effets, ie)
        else
            local pos = e.pos
            local d = oeil:Distance(pos)
            local R = e.rayon
            -- pleine a 30 % du rayon, 0,2 au rayon, 0 a 1,5 x le rayon (un spectateur lointain sent encore le geant) ;
            -- le pilote est la source : pas d'attenuation par la distance (sa camera de pilotage est loin derriere)
            local kd
            if e.pilote or d <= R * 0.3 then kd = 1
            elseif d <= R then kd = 1 - 0.8 * (d - R * 0.3) / (R * 0.7)
            elseif d < R * 1.5 then kd = 0.2 * (1 - (d - R) / (R * 0.5))
            else kd = 0 end
            local k = kd * e.force * base
            local pil = e.pilote and e.def.pilote or nil
            for _, pi in ipairs(e.pistes) do
                local tl = t - pi.debut
                local c = pi.canal
                local m = pil and pil[c] or 1
                if not pi.fait and tl >= 0 and (c == "son" or c == "poussiere" or c == "onde" or c == "anneau") then
                    pi.fait = true
                    if c == "son" then JouerSon(e, pi, kd * e.force * base * m)
                    elseif c == "poussiere" then Poussieres(e, pi, k * m)
                    elseif c == "anneau" then Anneau(e, pi)
                    else Onde(e, pi) end
                elseif tl >= 0 and tl < pi.total then
                    local kk = k * m
                    if kk > 0.001 then
                        if c == "secousse" then
                            local env = Enveloppe(pi, tl, true) * kk * cSec
                            if env > 0 then
                                local a, w = pi.amp or 0.01, 2 * math.pi * (pi.freq or 7)
                                S.dx = S.dx + a * env * (0.62 * math.sin(w * tl + pi.ph1) + 0.38 * math.sin(w * 1.71 * tl + pi.ph2))
                                S.dy = S.dy + a * env * (0.6 * math.sin(w * 0.93 * tl + pi.ph3) + 0.4 * math.sin(w * 1.37 * tl + pi.ph1))
                                S.roll = S.roll + (pi.roulis or 0) * env * math.sin(w * 0.77 * tl + pi.ph2)
                                ampEnv = ampEnv + a * env
                                rollEnv = rollEnv + (pi.roulis or 0) * env
                            end
                            if pi.coup and tl < 0.3 then
                                local cp = pi.coup * kk * cSec * math.exp(-tl / 0.06)
                                S.dy = S.dy + cp
                                ampEnv = ampEnv + cp
                            end
                        elseif c == "zoom" then
                            S.zoom = S.zoom + (pi.force or 0.05) * Enveloppe(pi, tl, true) * kk * cSec
                        elseif c == "flash" then
                            local a = (pi.alpha or 0.4) * Enveloppe(pi, tl, true) * kk * cFla
                            if a > 0 then
                                local col = pi.couleur or e.couleur
                                S.flashR = S.flashR + col[1] * a
                                S.flashG = S.flashG + col[2] * a
                                S.flashB = S.flashB + col[3] * a
                                flashPoids = flashPoids + a
                                S.flashA = 1 - (1 - S.flashA) * (1 - math.min(a, 1))
                            end
                        elseif c == "etal" then
                            local env = Enveloppe(pi, tl, false) * kk
                            if env > 0 then
                                S.sat = S.sat + (pi.sat or 0) * env
                                S.contraste = S.contraste + (pi.contraste or 0) * env
                                S.lum = S.lum + (pi.lum or 0) * env
                                local te = (pi.teinte or 0) * env
                                S.r = S.r + (pi.r or 0) * env + e.couleur[1] / 255 * te
                                S.g = S.g + (pi.g or 0) * env + e.couleur[2] / 255 * te
                                S.b = S.b + (pi.b or 0) * env + e.couleur[3] / 255 * te
                                -- teinte MULTIPLICATIVE (mul = {r, g, b} <= 1) : vraie bascule chaude, le ciel compris
                                local mu = pi.mul
                                if mu then
                                    local w = math.min(1, env)
                                    S.mulR = S.mulR * (1 - w * (1 - mu[1]))
                                    S.mulG = S.mulG * (1 - w * (1 - mu[2]))
                                    S.mulB = S.mulB * (1 - w * (1 - mu[3]))
                                end
                            end
                        elseif c == "chaud" then
                            local env = (pi.force or 0.3) * Enveloppe(pi, tl, false) * kk
                            local co = pi.couleur or { 1, 0.55, 0.15 }
                            S.chaudR = S.chaudR + co[1] * env
                            S.chaudG = S.chaudG + co[2] * env
                            S.chaudB = S.chaudB + co[3] * env
                        elseif c == "vignette" then
                            S.vignette = math.max(S.vignette, (pi.force or 0.4) * Enveloppe(pi, tl, false) * kk)
                        elseif c == "bloom" then
                            S.bloom = S.bloom + (pi.force or 0.8) * Enveloppe(pi, tl, false) * kk
                        elseif c == "radial" then
                            local v = (pi.force or 0.08) * Enveloppe(pi, tl, true) * kk * cFlo
                            if v > S.radial then S.radial = v end
                            if kk > S.focusK then S.focus, S.focusK = pos, kk end
                        elseif c == "lignes" then
                            local v = (pi.force or 1) * Enveloppe(pi, tl, true) * kk * cFla
                            if v > S.lignes then S.lignes = v end
                            if kk > S.focusK then S.focus, S.focusK = pos, kk end
                        elseif c == "mvt" then
                            S.mvt = math.max(S.mvt, (pi.force or 0.5) * Enveloppe(pi, tl, false) * kk * cFlo)
                        elseif c == "nettete" then
                            S.contraste = S.contraste + 0.08 * (pi.force or 1) * Enveloppe(pi, tl, true) * kk
                        elseif c == "cadre" then
                            S.cadre = math.max(S.cadre, (pi.force or 0.07) * Enveloppe(pi, tl, false) * math.min(1, e.force * base * m))
                        end
                    end
                end
            end
        end
    end

    -- bornes : jamais d'image illisible, meme avec 3 invocations cumulees
    S.dx = math.Clamp(S.dx, -0.05, 0.05)
    S.dy = math.Clamp(S.dy, -0.06, 0.06)
    S.roll = math.Clamp(S.roll, -2.5, 2.5)
    S.zoom = math.Clamp(S.zoom, 0, 0.14)
    if flashPoids > 0 then
        S.flashR, S.flashG, S.flashB = S.flashR / flashPoids, S.flashG / flashPoids, S.flashB / flashPoids
    end
    S.flashA = math.min(S.flashA, 0.75)
    S.sat = math.Clamp(S.sat, -0.6, 0.8)
    S.contraste = math.Clamp(S.contraste, -0.3, 0.4)
    S.lum = math.Clamp(S.lum, -0.15, 0.15)
    S.vignette = math.min(S.vignette, 1)
    S.bloom = math.min(S.bloom, 2)
    S.radial = math.min(S.radial, 0.045)
    S.lignes = math.min(S.lignes, 1)
    S.mvt = math.min(S.mvt, 0.8)
    S.cadre = math.min(S.cadre, 0.1)

    -- agrandissement qui cache les bords de l'image decalee : attaque immediate, relache lente (pas de « respiration »)
    local W, H = ScrW(), ScrH()
    local besoin = 2.1 * math.min(ampEnv, 0.07) * math.max(1, W / H) + math.rad(math.min(rollEnv, 2.5)) * (W / H + 0.2)
    if besoin > S.marge then S.marge = besoin else S.marge = math.max(besoin, S.marge - FrameTime() * 0.08) end
end

-- ── rendu ────────────────────────────────────────────────────────────────────
local mvtActif = false

local function Lignes(W, H, fx, fy, force)
    lignesTirage = lignesTirage + 1
    local retirer = (lignesTirage % 2) == 1
    local rout = math.sqrt(W * W + H * H)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, math.floor(math.min(1, force) * 185))
    for i = 1, N_LIGNES do
        local l = lignes[i]
        if retirer then
            l.ang = (i + math.Rand(-0.45, 0.45)) * (2 * math.pi / N_LIGNES)
            l.rin = H * math.Rand(0.26, 0.5)
            l.larg = W * math.Rand(0.002, 0.008)
        end
        local cx, cy = math.cos(l.ang), math.sin(l.ang)
        local px, py = -cy, cx
        local t = l.tri
        t[1].x, t[1].y = fx + cx * l.rin, fy + cy * l.rin
        local bx, by = fx + cx * rout, fy + cy * rout
        t[2].x, t[2].y = bx + px * l.larg * 4, by + py * l.larg * 4
        t[3].x, t[3].y = bx - px * l.larg * 4, by - py * l.larg * 4
        -- sens horaire a l'ecran (sinon le polygone est elimine)
        if (t[2].x - t[1].x) * (t[3].y - t[1].y) - (t[2].y - t[1].y) * (t[3].x - t[1].x) < 0 then
            t[2].x, t[3].x = t[3].x, t[2].x
            t[2].y, t[3].y = t[3].y, t[2].y
        end
        surface.DrawPoly(t)
    end
end

local function Particules(W, H)
    local dt = FrameTime()
    local matCourant
    for i = 1, MAX_PARTICULES do
        local p = parts[i]
        if p.vie > 0 then
            p.age = p.age + dt
            if p.age >= p.vie then
                p.vie = 0
            else
                p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
                p.rot = p.rot + p.vrot * dt
                local u = p.age / p.vie
                local a
                if p.eclat then
                    p.vy = p.vy + H * 2.2 * dt
                    a = p.alpha * (1 - u * u)
                    if matCourant ~= MAT_ECLAT then surface.SetMaterial(MAT_ECLAT) matCourant = MAT_ECLAT end
                else
                    p.vx, p.vy = p.vx * (1 - dt * 0.8), p.vy * (1 - dt * 0.8)
                    a = p.alpha * math.min(1, u * 6) * (1 - u) * (1 - u)
                    if matCourant ~= MAT_POUSSIERE then surface.SetMaterial(MAT_POUSSIERE) matCourant = MAT_POUSSIERE end
                end
                local tl = p.taille * (p.eclat and 1 or (1 + u * 0.6))
                surface.SetDrawColor(p.r, p.g, p.b, a * p.k)
                surface.DrawTexturedRectRotated(p.x, p.y, tl, tl, p.rot)
            end
        end
    end
end

local function RenduEcran()
    local t0 = SysTime()
    local W, H = ScrW(), ScrH()

    -- 1. etalonnage d'abord : la passe suivante le reprend dans sa copie (une seule copie d'ecran en plus)
    if S.sat ~= 0 or S.contraste ~= 0 or S.lum ~= 0 or S.r ~= 0 or S.g ~= 0 or S.b ~= 0 then
        CM["$pp_colour_addr"], CM["$pp_colour_addg"], CM["$pp_colour_addb"] = math.max(S.r, 0), math.max(S.g, 0), math.max(S.b, 0)
        CM["$pp_colour_brightness"] = S.lum + math.min(S.r, S.g, S.b, 0)
        CM["$pp_colour_contrast"] = 1 + S.contraste
        CM["$pp_colour_colour"] = 1 + S.sat
        DrawColorModify(CM)
    end

    -- 2. UNE passe sur une seule copie de l'ecran : secousse + coup de zoom (image redessinee decalee, tournee,
    --    agrandie), flou radial (copies agrandies autour de l'evenement, moyenne progressive), voile lumineux (copie
    --    additive legerement agrandie)
    local fx, fy = W * 0.5, H * 0.5
    if S.focus then
        local sc = S.focus:ToScreen()
        if sc.visible then fx, fy = math.Clamp(sc.x, W * 0.15, W * 0.85), math.Clamp(sc.y, H * 0.15, H * 0.85) end
    end
    local ech = 1 + S.zoom + S.marge
    local bouge = ech > 1.0005 or math.abs(S.dx) > 0.0003 or math.abs(S.dy) > 0.0003
    local voile = math.min(0.22, S.bloom * 0.22)
    local aR = math.min(0.45, voile + S.chaudR)
    local aG = math.min(0.45, voile + S.chaudG)
    local aB = math.min(0.45, voile + S.chaudB)
    local ajout = math.max(aR, aG, aB) > 0.01
    if bouge or S.radial > 0.002 or ajout then
        render.UpdateScreenEffectTexture()
        cam.Start2D()
        surface.SetMaterial(MAT_COPIE)
        local cx, cy, w, h, rot = W * 0.5 + S.dx * W, H * 0.5 + S.dy * W, W * ech, H * ech, S.roll
        if bouge then
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRectRotated(cx, cy, w, h, rot)
        end
        if S.radial > 0.002 then
            for i = 1, N_RADIAL do
                local s = 1 + S.radial * i / N_RADIAL
                surface.SetDrawColor(255, 255, 255, 255 / (i + 1))
                surface.DrawTexturedRectRotated(fx + (cx - fx) * s, fy + (cy - fy) * s, w * s, h * s, rot)
            end
        end
        if ajout then
            -- voile (blanc) + lueur chaude (teintee) : UNE copie additive, l'image s'ajoute a elle-meme x couleur
            render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
            surface.SetDrawColor(255 * aR, 255 * aG, 255 * aB, 255)
            surface.DrawTexturedRectRotated(cx, cy, w * 1.025, h * 1.025, rot)
            render.OverrideBlend(false)
        end
        cam.End2D()
    end

    -- 3. flou de mouvement (premiere image : remplace l'accumulation, pas d'image fantome d'avant)
    if S.mvt > 0.01 then
        DrawMotionBlur(mvtActif and 0.35 or 1, S.mvt, 0.01)
        mvtActif = true
    else
        mvtActif = false
    end

    -- 5. calques 2D : lignes, poussiere, vignette, bandes, flash
    cam.Start2D()
    if S.lignes > 0.01 then Lignes(W, H, fx, fy, S.lignes) end
    Particules(W, H)
    if S.mulR < 0.995 or S.mulG < 0.995 or S.mulB < 0.995 then
        -- multiplication de l'image par la teinte (destination x source) : un seul rectangle
        draw.NoTexture()
        render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
        surface.SetDrawColor(255 * math.max(S.mulR, 0.4), 255 * math.max(S.mulG, 0.4), 255 * math.max(S.mulB, 0.4), 255)
        surface.DrawRect(0, 0, W, H)
        render.OverrideBlend(false)
    end
    if S.vignette > 0.01 then
        -- au-dela de 0,5 : deuxieme passe de la meme vignette (bords plus sombres, sans couture)
        local v = math.min(S.vignette, 1)
        surface.SetMaterial(MAT_VIGNETTE)
        surface.SetDrawColor(0, 0, 0, 255 * math.min(1, v * 1.4))
        surface.DrawTexturedRect(-W * 0.02, -H * 0.02, W * 1.04, H * 1.04)
        if v > 0.5 then
            -- passes supplementaires de la meme vignette (bords vers le noir, centre intact, aucune couture)
            local a2 = 255 * math.min(1, (v - 0.5) * 2)
            surface.SetDrawColor(0, 0, 0, a2)
            for _ = 1, (v > 0.85 and 3 or 2) do surface.DrawTexturedRect(-W * 0.02, -H * 0.02, W * 1.04, H * 1.04) end
        end
    end
    if S.cadre > 0.002 then
        local hb = math.ceil(H * S.cadre)
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, W, hb)
        surface.DrawRect(0, H - hb, W, hb)
    end
    if S.flashA > 0.004 then
        surface.SetDrawColor(S.flashR, S.flashG, S.flashB, 255 * S.flashA)
        surface.DrawRect(0, 0, W, H)
    end
    cam.End2D()

    local dt = (SysTime() - t0) * 1000
    P.Stats.ms = P.Stats.ms + dt
    P.Stats.rendu = (P.Stats.rendu or 0) + dt
    if dt > P.Stats.max then P.Stats.max = dt end
end

-- Onde de choc et anneau de poussiere : ANNEAU (24 segments) sur la bande utile des textures (rayon 0,4 a 0,99 ;
-- normales deja plates aux deux bords : pas de couture), jamais un carre plein (un quad Refract remplace tous les pixels
-- qu'il couvre : disque plat visible). Maillage construit UNE fois (IMesh, anneau unite dans le plan XY) puis dessine
-- avec une matrice (position, orientation, rayon) : coût CPU quasi nul par anneau.
local SEG, R_IN, R_OUT = 24, 0.4, 0.99
local MAILLAGE
local function Maillage()
    if MAILLAGE then return MAILLAGE end
    local tris = {}
    local function S(ca, sa, fr)
        tris[#tris + 1] = { pos = Vector(ca * fr, sa * fr, 0), normal = Vector(0, 0, 1), u = 0.5 + 0.5 * ca * fr,
                            v = 0.5 + 0.5 * sa * fr, color = Color(255, 255, 255, 255), userdata = { 1, 0, 0, 1 } }
    end
    for i = 0, SEG - 1 do
        local a0, a1 = i / SEG * 2 * math.pi, (i + 1) / SEG * 2 * math.pi
        local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
        S(c0, s0, R_IN) S(c0, s0, R_OUT) S(c1, s1, R_OUT)
        S(c0, s0, R_IN) S(c1, s1, R_OUT) S(c1, s1, R_IN)
    end
    MAILLAGE = Mesh()
    MAILLAGE:BuildFromTriangles(tris)
    return MAILLAGE
end
local _m = Matrix()
local _ech = Vector(1, 1, 1)
local _ang = Angle()
local _coul = Vector(1, 1, 1)
local function Dessiner(pos, normale, r)
    _m:Identity()
    _m:SetTranslation(pos)
    if normale then
        local a = normale:Angle()
        _ang.p, _ang.y, _ang.r = a.p + 90, a.y, 0
        _m:SetAngles(_ang)
    end
    _ech.x, _ech.y = r, r
    _m:Scale(_ech)
    cam.PushModelMatrix(_m)
    Maillage():Draw()
    cam.PopModelMatrix()
end

local function RenduOndes(profondeur, ciel)
    if profondeur or ciel or (#ondes == 0 and #anneaux == 0) then return end
    local t0 = SysTime()
    local t = CurTime()
    -- anneaux de poussiere au sol (avant la refraction, qui les deforme un peu)
    for i = #anneaux, 1, -1 do
        local o = anneaux[i]
        local u = (t - o.debut) / o.duree
        if u >= 1 then
            table.remove(anneaux, i)
        elseif u >= 0 then
            _coul.x, _coul.y, _coul.z = o.r / 255, o.g / 255, o.b / 255
            MAT_ANNEAU:SetVector("$color", _coul)
            MAT_ANNEAU:SetFloat("$alpha", o.alpha * (1 - u) ^ 1.2 * math.min(1, u / 0.06))
            render.SetMaterial(MAT_ANNEAU)
            Dessiner(o.pos, nil, o.rayon * (0.08 + 0.92 * (1 - (1 - u) ^ 2.5)))
        end
    end
    if #ondes > 0 then
        local oeil = EyePos()
        render.UpdateRefractTexture()
        for i = #ondes, 1, -1 do
            local o = ondes[i]
            local u = (t - o.debut) / o.duree
            if u >= 1 then
                table.remove(ondes, i)
            elseif u >= 0 then
                local mat = MAT_ONDES[i]
                mat:SetFloat("$refractamount", o.force * (1 - u) ^ 1.4)
                render.SetMaterial(mat)
                local r = o.rayon * (0.15 + 0.85 * (1 - (1 - u) ^ 2.2))
                if o.vertical then
                    local n = oeil - o.pos
                    n:Normalize()
                    Dessiner(o.pos, n, r)
                else
                    Dessiner(o.pos, nil, r)
                end
            end
        end
    end
    local dt = (SysTime() - t0) * 1000
    P.Stats.ms = P.Stats.ms + dt
    P.Stats.ondes = (P.Stats.ondes or 0) + dt
end

local function Tic()
    local t0 = SysTime()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or cvIntensite:GetFloat() <= 0 or P.cvServeur:GetFloat() <= 0 then
        Vider()
        return
    end
    local w = lp:GetActiveWeapon()
    if w ~= arme then
        arme = w
        local t = CurTime()
        for i = #effets, 1, -1 do if t - effets[i].t0 > 0.75 then table.remove(effets, i) end end
    end
    Evaluer(CurTime())
    local reste = #effets > 0 or #ondes > 0 or #anneaux > 0
    if not reste then
        for i = 1, MAX_PARTICULES do if parts[i].vie > 0 then reste = true break end end
    end
    P.Stats.n = P.Stats.n + 1
    local dt = (SysTime() - t0) * 1000
    P.Stats.ms = P.Stats.ms + dt
    P.Stats.think = (P.Stats.think or 0) + dt
    if dt > (P.Stats.maxThink or 0) then P.Stats.maxThink = dt end
    if not reste then Retirer() end
end

local function Poser()
    if actif then return end
    actif = true
    local lp = LocalPlayer()
    arme = IsValid(lp) and lp:GetActiveWeapon() or nil
    S.marge = 0
    mvtActif = false
    hook.Add("Think", HOOK, function() Tic() end)
    hook.Add("RenderScreenspaceEffects", HOOK, function() RenduEcran() end)
    hook.Add("PostDrawTranslucentRenderables", HOOK, function(profondeur, ciel) RenduOndes(profondeur, ciel) end)
end

Retirer = function()
    if not actif then return end
    actif = false
    hook.Remove("Think", HOOK)
    hook.Remove("RenderScreenspaceEffects", HOOK)
    hook.Remove("PostDrawTranslucentRenderables", HOOK)
end

-- ── petit plan de recul pour le pilote (part de la camera de jeu et y revient : ARK_CINE.Play) ──
local function Cine(e)
    local c = e.def.cine
    if not c or not (ARK_CINE and isfunction(ARK_CINE.Play)) then return end
    -- plan « heros » : la camera de jeu glisse vers le geant (avance), de cote (cote), descend (dz) et le regarde a
    -- hauteur « vise »,
    -- puis ARK_CINE la ramene en fondu a la camera de jeu
    local cible = e.pos + Vector(0, 0, c.vise or 200)
    ARK_CINE.Play({
        duration = c.duree, blendIn = 0.5, blendOut = 0.8,
        shot = function(_, t, base)
            local k = math.sin(math.min(t * 1.6, 1) * math.pi * 0.5)
            local vers = cible - base.origin
            vers.z = 0
            vers:Normalize()
            local o = base.origin + vers * ((c.avance or 0) * k) + vers:Angle():Right() * ((c.cote or 0) * k)
                + Vector(0, 0, (c.dz or 0) * k)
            return o, (cible - o):Angle(), base.fov + (c.fov or 0) * k
        end,
    })
end

-- Plan de recul seul (sans effet d'ecran) pour le joueur local : ARK_POSTFX.Cine(profil, pos)
function P.Cine(profil, pos)
    local def = P.PROFILS[P.Resoudre(profil)]
    if def and isvector(pos) then Cine({ def = def, pos = pos }) end
end

-- ── API ──────────────────────────────────────────────────────────────────────
local BLANC_CHAUD = { 255, 214, 160 }
local GRIS_POUSSIERE = { 215, 210, 205 }

-- Recolore une piste (champs poses sur l'instance q, la definition du profil reste intacte).
--   chaud    : couleur = couleur normalisee de l'appel (canal max = 1)
--   etal     : mul garde la meme FORCE de teinte (mul_force, 0,72 = celle de la recette orange) vers la couleur ;
--              ajouts r/g/b : meme amplitude max, repartie selon la couleur
--   flash    : couleur claire de la teinte (le flash garde sa luminosite)
--   anneau   : poussiere grise teintee a 35 % ; poussiere a l'ecran : teinte a 30 % (eclats 15 %)
Recolorer = function(q, pi, C, Cn)
    local c = pi.canal
    if c == "chaud" then
        q.couleur = { Cn[1], Cn[2], Cn[3] }
    elseif c == "etal" then
        if pi.mul then
            local f = pi.mul_force or 0.72
            q.mul = { 1 - f * (1 - Cn[1]), 1 - f * (1 - Cn[2]), 1 - f * (1 - Cn[3]) }
        end
        local a = math.max(pi.r or 0, pi.g or 0, pi.b or 0)
        if a > 0 then q.r, q.g, q.b = a * Cn[1], a * Cn[2], a * Cn[3] end
    elseif c == "flash" and pi.couleur then
        q.couleur = { 255 - 0.4 * (255 - C[1]), 255 - 0.4 * (255 - C[2]), 255 - 0.4 * (255 - C[3]) }
    elseif c == "anneau" then
        local g = GRIS_POUSSIERE
        q.couleur = { g[1] + (C[1] - g[1]) * 0.35, g[2] + (C[2] - g[2]) * 0.35, g[3] + (C[3] - g[3]) * 0.35 }
    elseif c == "poussiere" then
        q.teinte = C
    end
end

function P.Declencher(profil, pos, rayon, ent, opts)
    profil = P.Resoudre(profil)
    local def = P.PROFILS[profil]
    if not def or not isvector(pos) then return false end
    if cvIntensite:GetFloat() <= 0 or P.cvServeur:GetFloat() <= 0 then return false end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return false end
    opts = opts or {}
    local t = CurTime()
    local cle = profil .. "|" .. (IsValid(ent) and ent:EntIndex() or string.format("%d_%d", math.floor(pos.x / 64), math.floor(pos.y / 64)))
    if derniers[cle] and t - derniers[cle] < def.anti_doublon then return false end
    derniers[cle] = t
    -- cumul borne : au plus max_actifs effets de CE profil (le plus ancien part) ; au plus MAX_EFFETS en tout, en
    -- retirant d'abord un effet leger (un pas ne chasse jamais une grande invocation)
    if def.max_actifs then
        local n, vieux = 0, nil
        for i, x in ipairs(effets) do if x.def == def then n = n + 1 vieux = vieux or i end end
        if n >= def.max_actifs then table.remove(effets, vieux) end
    end
    if #effets >= MAX_EFFETS then
        local idx = 1
        for i, x in ipairs(effets) do if x.def.leger then idx = i break end end
        if def.leger and not effets[idx].def.leger then return false end
        table.remove(effets, idx)
    end

    local charge = math.max(0, tonumber(opts.charge) or def.charge_defaut or 0)
    local col = opts.couleur
    local e = {
        def = def, nom = profil, pos = Vector(pos), rayon = math.max(1, tonumber(rayon) or def.rayon), ent = ent,
        force = math.Clamp(tonumber(opts.force) or 1, 0, 2), t0 = t,
        couleur = col and { col.r or col[1] or 255, col.g or col[2] or 255, col.b or col[3] or 255 } or def.couleur_defaut or BLANC_CHAUD,
        pilote = EstPilote(ent, lp), pistes = {},
    }
    local fin = t
    local masque = opts.masque or P.MasqueSans(opts.sans)
    local exclus = {}
    if masque ~= 0 then
        for i, c in ipairs(P.CANAUX) do if bit.band(masque, bit.lshift(1, i - 1)) ~= 0 then exclus[c] = true end end
    end
    -- MEME RECETTE, SEULE LA COULEUR CHANGE : avec opts.couleur, chaque piste coloree (lueur chaude, teinte du monde,
    -- flash, anneau, poussieres) prend la couleur de l'invocation avec les memes intensites, durees et courbes. Sans
    -- opts.couleur, les valeurs de la recette sont gardees telles quelles.
    local libre = col ~= nil
    local C = e.couleur
    local mx = math.max(C[1], C[2], C[3], 1)
    local Cn = { C[1] / mx, C[2] / mx, C[3] / mx }
    local function Ajouter(pi, debut, monte)
        if exclus[pi.canal] then return end
        local q = { canal = pi.canal, debut = debut + pi.t, monte_e = monte, tenue = pi.tenue, descente = pi.descente,
                    ph1 = math.Rand(0, 6.283), ph2 = math.Rand(0, 6.283), ph3 = math.Rand(0, 6.283) }
        setmetatable(q, { __index = pi })
        if libre then Recolorer(q, pi, C, Cn) end
        q.total = monte + pi.tenue + pi.descente
        if pi.canal == "onde" then q.total = pi.duree or 0.8 end
        e.pistes[#e.pistes + 1] = q
        fin = math.max(fin, q.debut + q.total)
    end
    if charge > 0 then
        for _, pi in ipairs(def.charge) do Ajouter(pi, t, pi.monte == "charge" and charge or pi.monte) end
    end
    for _, pi in ipairs(def.pistes) do Ajouter(pi, t + charge, pi.monte) end
    e.fin = math.min(fin, t + charge + (def.duree_max or 6))
    effets[#effets + 1] = e
    Poser()
    if opts.cine and e.pilote then Cine(e) end
    hook.Run("ArkPostFX_Declenche", profil, e.pos, e.rayon, ent, e.pilote)
    return true
end

net.Receive(P.NET, function()
    local profil = net.ReadString()
    if profil == "" then
        local en = net.ReadEntity()
        P.Arreter(IsValid(en) and en or nil)
        return
    end
    local pos = net.ReadVector()
    local rayon = net.ReadUInt(16)
    local ent = net.ReadEntity()
    local force = net.ReadUInt(8) / 100
    local charge = net.ReadUInt(8) / 50
    local couleur
    if net.ReadBool() then couleur = { net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8) } end
    local cine = net.ReadBool()
    local masque = net.ReadUInt(16)
    P.Declencher(profil, pos, rayon, ent, { force = force, charge = charge, couleur = couleur, cine = cine, masque = masque })
end)

hook.Add("ShutDown", HOOK, function() Vider() end)

-- Apercu local : ark_postfx_test <profil> [distance devant soi] [charge s]
concommand.Add("ark_postfx_test", function(ply, _, args)
    if not IsValid(ply) then return end
    local nom = args[1] or "grande_invocation"
    local d = tonumber(args[2]) or 600
    local ang = Angle(0, ply:EyeAngles().y, 0)
    P.Declencher(nom, ply:GetPos() + ang:Forward() * d, nil, NULL, { charge = tonumber(args[3]) })
end)
concommand.Add("ark_postfx_arreter", function() Vider() end)

