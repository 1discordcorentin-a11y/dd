-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_decor.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LES REPÈRES : des jalons rayés au bord de la piste, une lanterne allumée sur trois. Les arches et les portes sont
-- dans la map. Posés par l'écran, pendant une course seulement, et seulement près de qui regarde.

if SERVER then return end

local L = ARK_LUGE
local max, min, abs, floor = math.max, math.min, math.abs, math.floor

local JALON = "models/slayn/arkaia/arkaia_festival_jalon/arkaia_festival_jalon.mdl"
local DEVANT, DERRIERE, PAS = 3200, 700, 340

local poses = {}                     -- [numéro du jalon] = le modèle posé en ce moment
local libres = {}                    -- modèles rendus, réutilisés
local calc = nil                     -- les places, calculées une fois par piste

local td = { start = Vector(), endpos = Vector(), output = {} }
local function Sol(T, x, y, z)
    td.start:SetUnpacked(x, y, z + 140)
    td.endpos:SetUnpacked(x, y, z - 260)
    td.filter = L.TraceDeLaPiste(T)
    td.mask = T.props and MASK_SOLID or MASK_SOLID_BRUSHONLY
    util.TraceLine(td)
    local r = td.output
    return (r.Hit and not r.StartSolid) and r.HitPos.z or z
end

local function Prendre(modele, pos, ang)
    local l = libres[modele]
    local m = l and table.remove(l)
    if not IsValid(m) then m = ClientsideModel(modele, RENDERGROUP_OPAQUE) end
    if not IsValid(m) then return nil end
    m:SetPos(pos)
    m:SetAngles(ang)
    m:SetNoDraw(false)
    return m
end
local function Rendre(m, modele)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    libres[modele] = libres[modele] or {}
    table.insert(libres[modele], m)
end

--- Ce point est-il au milieu de cette piste ? Un jalon n'y barre pas le passage.
local function Dedans(Q, x, y, z)
    local _, _, e, la, _, loin = L.Projeter(Q, x, y, z)
    return abs(e) < la / 2 and loin < la / 2 + 200
end

--- Les jalons des deux bords d'une ligne. `autres` : les lignes qu'ils ne doivent pas barrer. `S` : sa distance ramenée à
--- celle de la piste.
local function Border(c, T, Q, fin, autres, S)
    local n = 0
    for s = PAS, fin, PAS do
        n = n + 1
        local x, y, z, dx, dy, _, i = L.PointA(Q, s)
        local yaw = math.deg(math.atan2(dy, dx))
        for _, sg in ipairs({ -1, 1 }) do
            local d = Q.la[i] / 2 + 16
            local px, py = x + Q.rx[i] * d * sg, y + Q.ry[i] * d * sg
            local libre = true
            for _, A in ipairs(autres) do if Dedans(A, px, py, z) then libre = false break end end
            if libre then
                local b = { s = S and S(s) or s, pos = Vector(px, py, Sol(T, px, py, z) - 1), ang = Angle(0, yaw + (sg < 0 and 180 or 0), 0), modele = JALON }
                if (n + (sg > 0 and 1 or 0)) % 3 == 0 then       -- la lanterne pend du côté de la piste
                    b.modele = L.LAMPADAIRE
                    b.lampe = b.pos + b.ang:Right() * -15.5 + Vector(0, 0, 82)
                end
                c[#c + 1] = b
            end
        end
    end
end

local function Calculer(T)
    local c = { T = T }
    Border(c, T, T, T.fin + 400, T.raccourcis)
    for _, R in ipairs(T.raccourcis) do
        Border(c, T, R, R.lon, { T }, function(s) return R.s0 + (R.s1 - R.s0) * s / R.lon end)
    end
    return c
end

-- ── Les rampes de neige ─────────────────────────────────────────────────────

local rampes = {}                    -- { maille, centre, normale }
local matRampe
local teinte = Vector(1, 1, 1)

--- La surface d'une rampe à `d` de son pied et `q` de son milieu ; passé le haut, elle replonge sous la neige.
local function Surface(T, r, d, q)
    local x = r.x * (r.pied + d) + r.y * (r.milieu + q)
    local y = r.y * (r.pied + d) - r.x * (r.milieu + q)
    local h = min(max(0, d), r.long) * r.pente - max(0, d - r.long) * 0.35
    return Vector(x, y, r.z + min(h, (r.demi - abs(q)) * r.cote) - L.RAMPE_CREUX)
end

local function Mailler(T)
    for _, e in ipairs(rampes) do e.maille:Destroy() end
    rampes = {}
    for _, r in ipairs(T.rampes or {}) do
        local m = Surface(T, r, r.long / 2, 0)
        -- la map a déjà sa rampe : rien à montrer
        if Sol(T, m.x, m.y, m.z) < m.z - 8 then
            matRampe = matRampe or CreateMaterial("ark_luge_rampe_1", "UnlitGeneric",
                { ["$basetexture"] = "slayn/arkaia/arkaia_noel/sol_neige", ["$vertexcolor"] = 1, ["$nocull"] = 1 })
            local D, Q, t = 10, 28, {}
            local function Coin(i, j)
                local p = Surface(T, r, (r.long + 70) * i / D, r.demi * (j / Q * 2 - 1))
                t[#t + 1] = { pos = p, u = p.x / 256, v = p.y / 256, color = Color(255, 255, 255) }
            end
            for i = 0, D - 1 do
                for j = 0, Q - 1 do
                    Coin(i, j) Coin(i + 1, j) Coin(i + 1, j + 1)
                    Coin(i, j) Coin(i + 1, j + 1) Coin(i, j + 1)
                end
            end
            local maille = Mesh(matRampe)
            maille:BuildFromTriangles(t)
            rampes[#rampes + 1] = { maille = maille, centre = m, normale = Vector(-r.x * r.pente, -r.y * r.pente, 1):GetNormalized() }
        end
    end
end

--- Appelé juste avant les traces des luges (cl_luge.lua), qui se posent dessus.
function L.DessinerRampes()
    local e, t = EyePos(), RealTime()
    for _, r in ipairs(rampes) do
        if e:DistToSqr(r.centre) < 6000 * 6000 then
            if t > (r.teinte or 0) then                      -- la neige suit la lumière du jour et de la nuit
                r.teinte = t + 2
                local l, k = render.ComputeLighting(r.centre + Vector(0, 0, 40), r.normale), 1 / 2.2     -- soleil compris
                teinte:SetUnpacked(min(2, l.x ^ k), min(2, l.y ^ k), min(2, l.z ^ k))
                matRampe:SetVector("$color2", teinte)
            end
            render.SetMaterial(matRampe)
            r.maille:Draw()
        end
    end
end

local prochain = 0
local function Penser()
    if RealTime() < prochain then return end
    prochain = RealTime() + 0.25
    local T = L.TracePiste
    if not T then return end
    if not calc or calc.T ~= T then
        for i, m in pairs(poses) do Rendre(m, calc[i].modele) end      -- on regarde maintenant une autre piste
        poses = {}
        calc = Calculer(T)
        Mailler(T)
    end
    local e = EyePos()
    local _, s, _, _, _, loin = L.Projeter(T, e.x, e.y, e.z)
    local ici = loin < 2500
    for i, b in ipairs(calc) do
        local voulu = ici and b.s > s - DERRIERE and b.s < s + DEVANT
        if voulu and not poses[i] then
            poses[i] = Prendre(b.modele, b.pos, b.ang)
        elseif not voulu and poses[i] then
            Rendre(poses[i], b.modele)
            poses[i] = nil
        end
    end
end

local LUEUR = Material("sprites/light_glow02_add")
local LAMPE = Color(255, 186, 104)

local function Dessiner(prof, ciel)
    if prof or ciel or not calc then return end
    local t = RealTime()
    render.SetMaterial(LUEUR)
    for i in pairs(poses) do
        local p = calc[i].lampe
        if p then
            local v = 62 + 6 * math.sin(t * 3 + i * 1.7)
            render.DrawSprite(p, v, v, LAMPE)
        end
    end
end

function L.AllumerDecor(il)
    if il then
        prochain = 0
        hook.Add("Think", "ARK_Luge_Decor", Penser)
        hook.Add("PostDrawTranslucentRenderables", "ARK_Luge_Decor", Dessiner)
    else
        hook.Remove("Think", "ARK_Luge_Decor")
        hook.Remove("PostDrawTranslucentRenderables", "ARK_Luge_Decor")
        for _, e in ipairs(rampes) do e.maille:Destroy() end
        for _, m in pairs(poses) do if IsValid(m) then m:Remove() end end
        for _, l in pairs(libres) do for _, m in ipairs(l) do if IsValid(m) then m:Remove() end end end
        poses, libres, calc, rampes = {}, {}, nil, {}
    end
end

-- ── Le tableau du comptoir ──────────────────────────────────────────────────

local OR = Color(232, 168, 72)
local S3 = { VERRE = Color(13, 17, 25, 244), FILET = Color(255, 255, 255, 30) }
local TEXTE, MUET, GLACE = Color(232, 238, 246), Color(146, 160, 181), Color(191, 229, 255)
local PH = L.PHASE
local GA, DR, CE, HA = TEXT_ALIGN_LEFT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP

--- Le contenu du tableau, sur 1 100 × 760 : l'annonce avant la course, les places en direct pendant, le podium après.
function L.DessinerTableau()
    local e = L.Etat
    local w, h = 1100, 760
    surface.SetDrawColor(S3.VERRE)
    surface.DrawRect(-w / 2, 0, w, h)
    surface.SetDrawColor(OR)
    surface.DrawRect(-w / 2, 0, w, 6)
    local x, d = -w / 2 + 60, w / 2 - 60
    draw.SimpleText("Course de luge", "ARK_Luge_Map_Titre", x, 34, TEXTE, GA, HA)
    if e.phase == PH.INSCRIPTION or e.phase == PH.DEPART then
        local r = max(0, math.ceil(e.heure - CurTime()))
        draw.SimpleText("Mise", "ARK_Luge_Map_Corps", x, 190, MUET, GA, HA)
        draw.SimpleText(e.mise > 0 and L.Ryos(e.mise) .. " ryos" or "gratuit", "ARK_Luge_Map_Gros", d, 176, TEXTE, DR, HA)
        draw.SimpleText("Pot", "ARK_Luge_Map_Corps", x, 300, MUET, GA, HA)
        draw.SimpleText(L.Ryos(e.pot) .. " ryos", "ARK_Luge_Map_Gros", d, 286, OR, DR, HA)
        draw.SimpleText("Inscrits", "ARK_Luge_Map_Corps", x, 410, MUET, GA, HA)
        draw.SimpleText(#e.inscrits .. " / " .. e.places, "ARK_Luge_Map_Gros", d, 396, TEXTE, DR, HA)
        draw.SimpleText("Départ", "ARK_Luge_Map_Corps", x, 520, MUET, GA, HA)
        draw.SimpleText(string.format("%d:%02d", floor(r / 60), r % 60), "ARK_Luge_Map_Gros", d, 506, GLACE, DR, HA)
        draw.SimpleText("E pour voir et s'inscrire", "ARK_Luge_Map_Corps", 0, 650, TEXTE, CE, HA)
    elseif e.phase >= PH.COURSE and #L.Rangs > 0 then
        for i = 1, min(6, #L.Rangs) do
            local r = L.Rangs[i]
            local y = 176 + (i - 1) * 80
            draw.SimpleText(tostring(i), "ARK_Luge_Map_Corps", x + 40, y, i == 1 and OR or MUET, DR, HA)
            draw.SimpleText(L.Court(L.NomDe(L.EntDe[r.cle] or 0), "ARK_Luge_Map_CorpsB", 620), "ARK_Luge_Map_CorpsB", x + 76, y, TEXTE, GA, HA)
            draw.SimpleText(r.fini and "arrivé" or (i == 1 and floor(r.av * 100) .. " %" or "+" .. string.format("%.1f", r.re)), "ARK_Luge_Map_Corps", d, y, GLACE, DR, HA)
        end
        draw.SimpleText(e.phase == PH.COURSE and "E pour suivre la course" or "Course terminée", "ARK_Luge_Map_Corps", 0, 662, TEXTE, CE, HA)
    else
        draw.SimpleText("Prochaine course bientôt", "ARK_Luge_Map_Corps", x, 200, TEXTE, GA, HA)
        draw.SimpleText("Un animateur ouvre les inscriptions ici.", "ARK_Luge_Map_Corps", x, 280, MUET, GA, HA)
    end
end

