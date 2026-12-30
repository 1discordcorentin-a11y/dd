-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_inkuton_shomei.lua
--[[
    INKUTON : SHOMEI MASSATSU — rendu (client). Logique et config : autorun/sub_inkuton_shomei.lua.

    DA (v2, retours du joueur) : celle de son arme Enketsu, le Sang d'Encre : encre NOIRE et papier BLANC, traits
    francs a contour, plus de violet.
    - Marques : glyphes d'encre (atlas 2x2) poses sur les boites de touche des os de la cible, un lisere de papier
      blanc autour ; deux lots de quads par cible, a moins de 1 600 u. Elles s'ecrivent (jet d'encre, son) et
      s'effacent en fondu a l'expiration. Jamais en decalcomanies de modele : /fps PERFORMANCE coupe
      r_drawmodeldecals, la moitie des joueurs ne les aurait pas vues.
    - Compteur : le LANCEUR seul voit, en regardant une cible marquee, un sceau d'encre au-dessus de sa tete avec le
      nombre de marques (dessine dans le monde, pas sur l'ecran).
    - Effacement : tout est ancre sur la CIBLE (visible meme si le lanceur est hors champ) : sceau au sol, rubans
      d'encre, talismans ; le pinceau geant (poils blancs, pointe noire) prend son elan et raye la moitie du nom d'un
      SLASH rapide (le nom tel que CE joueur le voit, jamais modifie) ; les marques IMPLOSENT et jaillissent en piques
      d'encre qui transpercent la cible (degats) ; des mains d'encre sortent de la flaque et agrippent ses pieds
      pendant tout le ralentissement.
]]
local S = ARK_INKUTON_SHOMEI
if not S then return end
local DOS = "slayn/arkaia/arkaia_inkuton_shomei/"
local C = S.CL or {}
S.CL = C

-- ── materiaux ───────────────────────────────────────────────────────────────────────────────────────────
local function Sprite(nom, additif, alias)
    local p = { ["$basetexture"] = DOS .. nom, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 }
    if additif then p["$additive"] = 1 else p["$translucent"] = 1 end
    return CreateMaterial("ark_shomei_" .. (alias or nom), "UnlitGeneric", p)
end
local M = {
    trait = Sprite("encre_trait"),
    -- papier blanc sous l'encre (memes textures que les anciens halos violets, en translucide)
    papier_trait = Sprite("encre_trait_halo", false, "papier_trait"),
    papier_sceau = Sprite("sceau_sol_halo", false, "papier_sceau"),
    goutte = { Sprite("goutte_1"), Sprite("goutte_2"), Sprite("goutte_3") }, brume = Sprite("goutte_4"),
    tache = Sprite("tache"), sceau = Sprite("sceau_sol"),
    talisman = Sprite("talisman"), lueur = Sprite("lueur", true), embleme = Sprite("embleme"),
    marques = Sprite("marques"), contour = Sprite("marques_contour"), mains = Sprite("mains"),
    plein = CreateMaterial("ark_shomei_plein", "UnlitGeneric", { ["$basetexture"] = "color/white",
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$nocull"] = 1 }),
}
C.M = M

surface.CreateFont("ArkShomei_Nom", { font = "Chinese Rocks Rg", size = 128, weight = 500, antialias = true, extended = true })
surface.CreateFont("ArkShomei_NomHalo", { font = "Chinese Rocks Rg", size = 128, weight = 500, antialias = true,
    blursize = 16, extended = true })
surface.CreateFont("ArkShomei_Compte", { font = "Chakra Petch", size = 120, weight = 700, antialias = true })
surface.CreateFont("ArkShomei_CompteHalo", { font = "Chakra Petch", size = 120, weight = 700, antialias = true, blursize = 12 })

-- le noir et le papier d'Enketsu (kenjutsu/lames_ailees)
local NOIR = Color(12, 12, 16)
local PAPIER = Color(246, 244, 238)
local HAUT = Vector(0, 0, 1)
local BAS = Vector(0, 0, -1)
local cBlanc = Color(255, 255, 255, 255)
local cHalo = Color(12, 12, 16, 255)
local cEncre = Color(12, 12, 16, 255)
local cNom = Color(246, 244, 238, 255)
local cTmp = Color(255, 255, 255, 255)
local function Col(r, g, b, a) cTmp.r, cTmp.g, cTmp.b, cTmp.a = r, g, b, math.Clamp(a, 0, 255) return cTmp end

local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function Cfg(cle, defaut)
    local e = SUB_JUTSU_TREE and SUB_JUTSU_TREE[S.JID]
    local v = e and e.interne and e.interne[cle]
    return v ~= nil and v or defaut
end

local scratchTete = Vector()
local function Tete(e)
    if e:IsPlayer() and ARK_HautDeTete then
        local ok, p = pcall(ARK_HautDeTete, e, scratchTete)
        if ok and isvector(p) then return p end
    end
    local p = e:GetPos()
    return Vector(p.x, p.y, p.z + e:OBBMaxs().z * (e:GetModelScale() or 1))
end

local function NomVu(e)
    if e:IsPlayer() then
        if KL_DisplayName then
            local ok, n = pcall(KL_DisplayName, LocalPlayer(), e, true)
            if ok and isstring(n) and n ~= "" then return n end
        end
        return e:Nick()
    end
    return "Mannequin"
end

local function Son(cle, e, niveau, ton, vol)
    local s = Cfg(cle)
    if not s or not IsValid(e) then return end
    e:EmitSound(s, niveau or 75, ton or 100, vol or 1, CHAN_AUTO)
end

-- ── marques sur le corps ────────────────────────────────────────────────────────────────────────────────
-- Dessinees par la technique (un lot de quads par cible), posees sur le corps et suivies par leurs os :
-- jamais en decalcomanies de modele, que le mode PERFORMANCE de /fps coupe (r_drawmodeldecals 0).
local Corps = {}
C.Corps = Corps
local surfaces = {}
local OS_EXCLUS = { "head", "neck", "finger", "hand", "toe", "foot", "eye", "jaw", "attach", "anim_", "hair", "prop" }
local DUREE_NAIT, DUREE_FIN = 0.22, 0.35
local DIST_CORPS = 1600 * 1600

--- points de surface du modele (une fois par modele, cout nul) : sur les faces des boites de touche, rentres vers
--- l'os pour coller au corps ; os, position et normale dans le repere de l'os. (util.GetModelMeshes donnait la vraie
--- surface mais coutait 70 a 120 ms par tenue : une saccade chez tous les joueurs autour.)
local function Surface(e)
    local mdl = e:GetModel() or ""
    local s = surfaces[mdl]
    if s ~= nil then return s end
    s = false
    local set = e:GetHitboxSet() or 0
    local boites, total = {}, 0
    for i = 0, (e:GetHitBoxCount(set) or 0) - 1 do
        local b = e:GetHitBoxBone(i, set)
        local mi, ma = e:GetHitBoxBounds(i, set)
        if b and mi and ma then
            local nom = string.lower(e:GetBoneName(b) or "")
            local refuse = nom == ""
            for _, x in ipairs(OS_EXCLUS) do if string.find(nom, x, 1, true) then refuse = true break end end
            if not refuse then
                local d = ma - mi
                -- l'axe le plus long est celui de l'os : ses deux faces (les jointures) ne recoivent rien
                local long = (d.x >= d.y and d.x >= d.z) and 1 or (d.y >= d.z and 2 or 3)
                local faces = {}
                for axe = 1, 3 do
                    if axe ~= long then
                        local aire = (axe == 1 and d.y * d.z) or (axe == 2 and d.x * d.z) or d.x * d.y
                        faces[#faces + 1] = { axe = axe, aire = aire }
                        total = total + 2 * aire
                    end
                end
                boites[#boites + 1] = { os = b, mi = mi, ma = ma, d = d, faces = faces,
                    tronc = (string.find(nom, "spine", 1, true) or string.find(nom, "pelvis", 1, true)) and true or false }
            end
        end
    end
    if total > 0 then
        local pts = {}
        for _ = 1, 240 do
            local r = math.Rand(0, total)
            local bx, fa
            for _, x in ipairs(boites) do
                for _, f in ipairs(x.faces) do
                    r = r - 2 * f.aire
                    if r <= 0 then bx, fa = x, f break end
                end
                if bx then break end
            end
            bx, fa = bx or boites[1], fa or boites[1].faces[1]
            local signe = math.random(0, 1) == 0 and -1 or 1
            local c = (bx.mi + bx.ma) * 0.5
            local lp = Vector(Lerp(math.Rand(0.15, 0.85), bx.mi.x, bx.ma.x), Lerp(math.Rand(0.15, 0.85), bx.mi.y, bx.ma.y),
                Lerp(math.Rand(0.15, 0.85), bx.mi.z, bx.ma.z))
            local ln = Vector(0, 0, 0)
            -- sur la face, rentre de 18 % vers le centre de la boite (les boites debordent un peu du corps)
            if fa.axe == 1 then lp.x = c.x + signe * bx.d.x * 0.5 * 0.82 ln.x = signe
            elseif fa.axe == 2 then lp.y = c.y + signe * bx.d.y * 0.5 * 0.82 ln.y = signe
            else lp.z = c.z + signe * bx.d.z * 0.5 * 0.82 ln.z = signe end
            pts[#pts + 1] = { os = bx.os, lp = lp, ln = ln, tronc = bx.tronc }
        end
        s = pts
    end
    surfaces[mdl] = s
    return s
end

--- position et normale (monde) d'une marque, ou nil si l'os n'est pas pret ; `p` et `n` (facultatifs) sont
--- remplis sur place (rendu par image : aucun vecteur cree). n = m * (lp + ln) - m * lp = partie lineaire de m * ln.
local function PlaceMarque(e, mq, p, n)
    local m = e:GetBoneMatrix(mq.os)
    if not m then return end
    local a, b, c, tx, d, f, g, ty, h, i, j, tz = m:Unpack()
    local x, y, z = mq.lp:Unpack()
    p = p or Vector()
    p:SetUnpacked(a * x + b * y + c * z + tx, d * x + f * y + g * z + ty, h * x + i * y + j * z + tz)
    x, y, z = mq.ln:Unpack()
    n = n or Vector()
    n:SetUnpacked(a * x + b * y + c * z, d * x + f * y + g * z, h * x + i * y + j * z)
    return p, n
end

-- duree de vie d'une marque (panel), relue au plus une fois par seconde : chaque marque s'eteint seule a son
-- echeance, meme si ce client a manque le message du serveur (cible hors de vue a cet instant)
local dureeCache, dureeT = 30, 0
local function DureeMarque()
    local now = CurTime()
    if now >= dureeT then
        dureeT = now + 1
        local cfg = S.Config and S.Config(1)
        dureeCache = math.max(1, tonumber(cfg and cfg.marque_duree) or 30)
    end
    return dureeCache
end

local function NouvelleMarque(e)
    local s = Surface(e)
    if not s then return end
    local pt = s[math.random(1, #s)]
    local a = math.Rand(0, 6.283)
    local now = CurTime()
    return { os = pt.os, lp = pt.lp, ln = pt.ln, mat = math.random(1, 4), t = (pt.tronc and math.Rand(9, 12) or math.Rand(6.5, 8.5)),
             c = math.cos(a), s = math.sin(a), ne = now, exp = now + DureeMarque() + 0.5 }
end

local function Jet(pos, n, nombre)
    local em = ParticleEmitter(pos, false)
    if not em then return end
    for _ = 1, nombre do
        local p = em:Add(M.goutte[math.random(1, 3)], pos)
        if p then
            local v = (n + VectorRand() * 0.7) * math.Rand(40, 120)
            v.z = v.z + 40
            p:SetVelocity(v)
            p:SetGravity(Vector(0, 0, -520))
            p:SetDieTime(math.Rand(0.35, 0.7))
            p:SetStartAlpha(240) p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(0.8, 1.8)) p:SetEndSize(0.4)
            p:SetRoll(math.Rand(0, 6.28))
            p:SetColor(255, 255, 255)
            p:SetCollide(true) p:SetBounce(0.05)
        end
    end
    local g = em:Add(M.lueur, pos + n * 1.5)
    if g then
        g:SetDieTime(0.2) g:SetStartAlpha(120) g:SetEndAlpha(0)
        g:SetStartSize(6) g:SetEndSize(1.5) g:SetColor(PAPIER.r, PAPIER.g, PAPIER.b)
    end
    em:Finish()
end

local function Actives(c)
    local n = 0
    for _, mq in ipairs(c.liste) do if not mq.fin then n = n + 1 end end
    return n
end

--- les marques effacees eclatent (appele au coup de pinceau) ; reste = marques des autres lanceurs
local function Eclater(e, reste)
    local c = Corps[e]
    if not c then return end
    local n = Actives(c) - (reste or 0)
    local now = CurTime()
    for i = #c.liste, 1, -1 do
        if n <= 0 then break end
        local mq = c.liste[i]
        if not mq.fin then
            n = n - 1
            mq.fin = now - DUREE_FIN * 0.6
            if IsValid(e) then
                local p, nn = PlaceMarque(e, mq)
                if p then Jet(p, nn, 3) end
            end
        end
    end
    c.efface = nil
end

net.Receive("ArkShomei_Corps", function()
    local e = net.ReadEntity()
    local total = net.ReadUInt(7)
    local mode = net.ReadUInt(2)
    if not IsValid(e) then return end
    local c = Corps[e]
    if not c then
        if total == 0 then return end
        c = { liste = {} }
        Corps[e] = c
    end
    if mode == 0 then
        -- plus de marques affichees que le serveur n'en compte (un retrait manque) : les plus anciennes s'effacent
        local trop, now = Actives(c) - total, CurTime()
        for _, mq in ipairs(c.liste) do
            if trop <= 0 then break end
            if not mq.fin then mq.fin = now trop = trop - 1 end
        end
        local essais = 0
        while Actives(c) < total and essais < 64 do
            essais = essais + 1
            local mq = NouvelleMarque(e)
            if not mq then break end
            c.liste[#c.liste + 1] = mq
            local p, n = PlaceMarque(e, mq)
            if p then Jet(p, n, 6) end
        end
        Son("son_marque_" .. math.random(1, 3), e, 64, math.random(96, 108), 0.7)
    elseif mode == 2 then
        -- effacees : elles eclatent au coup de pinceau (Eclater), le reste appartient a d'autres lanceurs
        c.efface = total
        if not c.attente then Eclater(e, total) end
    else
        -- expirees (ou retirees) : les plus anciennes s'effacent en fondu
        local now = CurTime()
        local trop = Actives(c) - total
        for _, mq in ipairs(c.liste) do
            if trop <= 0 then break end
            if not mq.fin then mq.fin = now trop = trop - 1 end
        end
    end
end)

local cMarque = Color(255, 255, 255, 255)
local geo = {}                 -- geometrie des marques de la cible en cours (tables et vecteurs reutilises)
-- vecteurs de travail du rendu des marques, modifies sur place : rien n'est cree a chaque image (OPTIMISATION §2)
local AXE_X = Vector(1, 0, 0)
local vT, vB, vS = Vector(), Vector(), Vector()
--- produit vectoriel a x b ecrit dans o (Vector:Cross cree un vecteur)
local function Croix(o, a, b)
    local ax, ay, az = a:Unpack()
    local bx, by, bz = b:Unpack()
    o:SetUnpacked(ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx)
    return o
end
local function DessinerCorps()
    local now = CurTime()
    local oeil = EyePos()
    local ox, oy, oz = oeil:Unpack()
    local lp = LocalPlayer()
    for e, c in pairs(Corps) do
        -- menage : marques arrivees a echeance eteintes (filet de securite), marques eteintes retirees ; jamais
        -- pendant un effacement en cours (les marques attendent le pinceau pour eclater)
        for i = #c.liste, 1, -1 do
            local mq = c.liste[i]
            if not mq.fin and not c.attente and mq.exp and now >= mq.exp then mq.fin = now end
            if mq.fin and now - mq.fin > DUREE_FIN then table.remove(c.liste, i) end
        end
        if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then
            Corps[e] = nil
        elseif not c.liste[1] then
            if not c.attente then Corps[e] = nil end
        elseif not e:IsDormant() and e:GetPos():DistToSqr(oeil) < DIST_CORPS
            and not (e == lp and not lp:ShouldDrawLocalPlayer()) and not e:GetNoDraw() then
            -- geometrie une fois par marque, puis deux lots : lisere de papier blanc (lisible sur un vetement noir)
            -- et encre par-dessus
            local nb, naissances = 0, false
            for _, mq in ipairs(c.liste) do
                nb = nb + 1
                local g = geo[nb]
                if not g then
                    g = { p = Vector(), n = Vector(), q = Vector(), tx = Vector(), bx = Vector() }
                    geo[nb] = g
                end
                local p, n = PlaceMarque(e, mq, g.p, g.n)
                g.ok = p ~= nil
                if p then
                    local k = Lisse((now - mq.ne) / DUREE_NAIT)
                    local a = 255
                    if mq.fin then a = 255 * (1 - Lisse((now - mq.fin) / DUREE_FIN)) end
                    if k < 1 then naissances = true end
                    local h = mq.t * 0.5 * (0.4 + 0.6 * k)
                    -- implosion (juste avant les piques) : la marque se resserre sur son point
                    if mq.imp then h = h * (1 - 0.7 * Lisse((now - mq.imp) / 0.14)) end
                    local t = Croix(vT, n, math.abs(n.z) < 0.9 and HAUT or AXE_X)
                    t:Normalize()
                    local b = Croix(vB, n, t)
                    -- tx = t * c + b * s, bx = b * c - t * s (c, s : rotation de la marque, a sa demi-taille h)
                    local ch, sh = mq.c * h, mq.s * h
                    g.tx:SetUnpacked(t.x * ch + b.x * sh, t.y * ch + b.y * sh, t.z * ch + b.z * sh)
                    g.bx:SetUnpacked(b.x * ch - t.x * sh, b.y * ch - t.y * sh, b.z * ch - t.z * sh)
                    g.q:SetUnpacked(p.x + n.x * 0.35, p.y + n.y * 0.35, p.z + n.z * 0.35)
                    g.a = a
                    g.u, g.v = ((mq.mat - 1) % 2) * 0.5, math.floor((mq.mat - 1) / 2) * 0.5
                end
            end
            for passe = 1, 2 do
                render.SetMaterial(passe == 1 and M.contour or M.marques)
                mesh.Begin(MATERIAL_QUADS, nb)
                for i = 1, nb do
                    local g = geo[i]
                    if g.ok then
                        local qx, qy, qz = g.q:Unpack()
                        local tx, ty, tz = g.tx:Unpack()
                        local bx, by, bz = g.bx:Unpack()
                        local u0, v0 = g.u, g.v
                        local r, gg, bb, a = 255, 255, 255, g.a
                        if passe == 1 then
                            -- lisere : 0,15 u vers l'oeil, 12 % plus grand
                            local dx, dy, dz = qx - ox, qy - oy, qz - oz
                            local l = math.sqrt(dx * dx + dy * dy + dz * dz)
                            if l > 0 then l = -0.15 / l qx, qy, qz = qx + dx * l, qy + dy * l, qz + dz * l end
                            tx, ty, tz, bx, by, bz = tx * 1.12, ty * 1.12, tz * 1.12, bx * 1.12, by * 1.12, bz * 1.12
                            r, gg, bb, a = PAPIER.r, PAPIER.g, PAPIER.b, g.a * 0.92
                        end
                        vS:SetUnpacked(qx - tx - bx, qy - ty - by, qz - tz - bz)
                        mesh.Position(vS) mesh.TexCoord(0, u0, v0 + 0.5) mesh.Color(r, gg, bb, a) mesh.AdvanceVertex()
                        vS:SetUnpacked(qx + tx - bx, qy + ty - by, qz + tz - bz)
                        mesh.Position(vS) mesh.TexCoord(0, u0 + 0.5, v0 + 0.5) mesh.Color(r, gg, bb, a) mesh.AdvanceVertex()
                        vS:SetUnpacked(qx + tx + bx, qy + ty + by, qz + tz + bz)
                        mesh.Position(vS) mesh.TexCoord(0, u0 + 0.5, v0) mesh.Color(r, gg, bb, a) mesh.AdvanceVertex()
                        vS:SetUnpacked(qx - tx + bx, qy - ty + by, qz - tz + bz)
                        mesh.Position(vS) mesh.TexCoord(0, u0, v0) mesh.Color(r, gg, bb, a) mesh.AdvanceVertex()
                    else
                        -- l'os n'est pas pret : quad nul (le lot garde son compte)
                        for _ = 1, 4 do mesh.Position(oeil) mesh.Color(0, 0, 0, 0) mesh.AdvanceVertex() end
                    end
                end
                mesh.End()
            end
            -- naissance : un eclat de papier sous l'encre qui s'ecrit
            if naissances then
                render.SetMaterial(M.lueur)
                for i, mq in ipairs(c.liste) do
                    local k = (now - mq.ne) / DUREE_NAIT
                    -- geo[i] : position et normale de cette marque, calculees plus haut dans la meme image
                    local g = geo[i]
                    if k < 1.2 and g.ok then
                        local p, n = g.p, g.n
                        cMarque.r, cMarque.g, cMarque.b, cMarque.a = PAPIER.r, PAPIER.g, PAPIER.b, 110 * math.max(0, 1 - k / 1.2)
                        vS:SetUnpacked(p.x + n.x * 1.5, p.y + n.y * 1.5, p.z + n.z * 1.5)
                        render.DrawSprite(vS, mq.t * 1.6, mq.t * 1.6, cMarque)
                    end
                end
            end
        end
    end
end

-- ── compteur (lanceur seul) ─────────────────────────────────────────────────────────────────────────────
local Comptes = {}
C.Comptes = Comptes
local vues = {}
net.Receive("ArkShomei_Compte", function()
    local e = net.ReadEntity()
    local n = net.ReadUInt(7)
    if not IsValid(e) then return end
    Comptes[e] = n > 0 and n or nil
    if n > 0 then
        local v = vues[e] or { a = 0, n = n, pouls = 0 }
        if n > (v.n or 0) then v.pouls = 1 end
        v.n = n
        vues[e] = v
    end
end)

local COS_VUE = math.cos(math.rad(11))
local COS_PRES = math.cos(math.rad(24))
local pCompte = Vector()
local cCompteHalo = Color(12, 12, 16, 255)
local function DessinerComptes()
    local oeil = EyePos()
    local av = EyeAngles():Forward()
    local dt = FrameTime()
    local yaw = EyeAngles().y
    local max, portee = 50, 2600
    local e0 = SUB_JUTSU_TREE and SUB_JUTSU_TREE[S.JID]
    if e0 and e0.levels and e0.levels[1] then
        max = tonumber(e0.levels[1].marques_max) or 50
        -- le compteur suit la portee de la technique (panel) : au-dela, il n'y a rien a effacer
        portee = (tonumber(e0.levels[1].range) or 2500) + 100
    end
    for e, n in pairs(Comptes) do
        local v = vues[e]
        if not IsValid(e) or e:IsDormant() or (e:IsPlayer() and not e:Alive()) then
            Comptes[e] = nil
            vues[e] = nil
        elseif v then
            local t = Tete(e)
            pCompte.x, pCompte.y, pCompte.z = t.x, t.y, t.z + 26 * (e:GetModelScale() or 1)
            -- « il la regarde » : le centre du corps dans le cone de visee (de pres, la tete sort du cone)
            local ce = e:WorldSpaceCenter()
            local vx, vy, vz = ce.x - oeil.x, ce.y - oeil.y, ce.z - oeil.z
            local dc = math.sqrt(vx * vx + vy * vy + vz * vz)
            local cosv = dc < 260 and COS_PRES or COS_VUE
            local regarde = dc > 1 and dc < portee and (vx * av.x + vy * av.y + vz * av.z) / dc >= cosv
            local d = pCompte:Distance(oeil)
            v.a = math.Approach(v.a, regarde and 1 or 0, dt * (regarde and 6 or 3))
            v.pouls = math.max(0, (v.pouls or 0) - dt * 3)
            if v.a > 0.01 then
                -- ~20 u de large de pres, grossit avec la distance pour rester lisible ; pose juste au-dessus de la tete
                local ech = math.Clamp(d / 700, 1, 4) * 0.066
                pCompte.z = t.z + (8 + 150 * ech) * (e:GetModelScale() or 1)
                local plein = math.Clamp(n / max, 0, 1)
                local a = v.a
                cam.Start3D2D(pCompte, Angle(0, yaw - 90, 90), ech)
                    -- papier blanc (lisible sur la nuit), tache d'encre (lisible sur le sable), anneau de sceau
                    -- blanc qui tourne, chiffre clair
                    local tour = CurTime() * 40
                    surface.SetMaterial(M.papier_sceau)
                    surface.SetDrawColor(PAPIER.r, PAPIER.g, PAPIER.b, (120 + 60 * plein + 60 * v.pouls) * a)
                    surface.DrawTexturedRectRotated(0, 0, 360 + 30 * v.pouls, 360 + 30 * v.pouls, 0)
                    surface.SetMaterial(M.tache)
                    surface.SetDrawColor(255, 255, 255, 245 * a)
                    surface.DrawTexturedRectRotated(0, 0, 300 + 30 * v.pouls, 300 + 30 * v.pouls, tour * 0.25)
                    surface.SetMaterial(M.embleme)
                    surface.SetDrawColor(PAPIER.r, PAPIER.g, PAPIER.b, (170 + 85 * plein) * a)
                    surface.DrawTexturedRectRotated(0, 0, 300, 300, -tour * 0.6)
                    local txt = tostring(n)
                    cNom.a = 255 * a
                    cCompteHalo.r, cCompteHalo.g, cCompteHalo.b, cCompteHalo.a = 8, 4, 14, 255 * a
                    draw.SimpleText(txt, "ArkShomei_CompteHalo", 0, 2, cCompteHalo, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    draw.SimpleText(txt, "ArkShomei_Compte", 0, 0, cNom, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                cam.End3D2D()
            end
        end
    end
end

-- ── effacement ──────────────────────────────────────────────────────────────────────────────────────────
local Effets = {}
C.Effets = Effets
-- sens des os du pinceau (repere des os apres studiomdl) : poils (pf, pr) et gland (gp, gr), verifies au banc
C.Signes = C.Signes or { pf = 1, pr = 1, gp = -1, gr = 1 }
local MODELE_OK
local function ModeleOK()
    if MODELE_OK == nil then MODELE_OK = file.Exists(S.MODELE, "GAME") end
    return MODELE_OK
end

-- choregraphie (s apres le declenchement) ; l'implosion et les piques suivent interne.impact (I = 1,55 s)
local T_PINCEAU = 0.25      -- le pinceau apparait au-dessus du nom
local T_ELAN = 0.95         -- il prend son elan (recule, monte, le manche se couche en arriere)
local T_SLASH = 1.2         -- il fond sur le nom
local T_TRAIT = 1.25        -- la pointe touche le nom : le trait commence
local T_FIN = 1.37          -- fin du slash (0,12 s pour rayer la moitie du nom)
local IMPLOSION = 0.14      -- s : les marques se resserrent avant de jaillir en piques
local MAX_PIQUES = 40
local NB_MAINS = 6

net.Receive("ArkShomei_Effacement", function()
    local cible = net.ReadEntity()
    local lanceur = net.ReadEntity()
    local n = net.ReadUInt(7)
    local t0 = net.ReadFloat()
    local I = net.ReadFloat()
    local R = net.ReadFloat()
    local auto = net.ReadBool()
    if not IsValid(cible) then return end
    local fx = { cible = cible, lanceur = lanceur, n = n, t0 = math.min(t0, CurTime()), I = I, R = R, auto = auto,
                 nom = NomVu(cible), fait = {}, taches = {}, talismans = {}, rubans = {}, mains = {} }
    surface.SetFont("ArkShomei_Nom")
    fx.lw, fx.lh = surface.GetTextSize(fx.nom)
    fx.lw = math.max(fx.lw, 60)
    fx.ech = 24 / math.max(fx.lh, 1)          -- lettres de ~24 u de haut
    fx.em = ParticleEmitter(cible:GetPos(), false)
    for k = 1, 6 do
        fx.talismans[k] = { ang = (k - 1) * 60 + math.Rand(-12, 12), h = 18 + (k % 3) * 26 + math.Rand(-6, 6),
                            t = 0.12 + k * 0.045, vol = math.Rand(0, 6.28), r = math.Rand(62, 78) }
    end
    for k = 1, 3 do fx.rubans[k] = { ph = (k - 1) * 2.094 + math.Rand(-0.3, 0.3), h = math.Rand(95, 130) } end
    -- les mains d'encre : autour des pieds, chacune sort a son rythme, la moitie en miroir
    for k = 1, NB_MAINS do
        fx.mains[k] = { ang = (k - 1) / NB_MAINS * 6.283 + math.Rand(-0.25, 0.25), r = math.Rand(14, 19),
                        t = math.Rand(0, 0.16), h = math.Rand(36, 46), ph = math.Rand(0, 6.28),
                        miroir = (k % 2 == 0) }
    end
    if ModeleOK() then
        local m = ClientsideModel(S.MODELE, RENDERGROUP_TRANSLUCENT)
        if IsValid(m) then
            m:SetNoDraw(true)
            fx.pinceau = m
            fx.os = { m:LookupBone("poils_1"), m:LookupBone("poils_2"), m:LookupBone("poils_3") }
            fx.gland = m:LookupBone("gland")
        end
    end
    local c = Corps[cible]
    if c then c.attente = true end
    Son("son_sceau", cible, 82, 100, 1)
    Effets[#Effets + 1] = fx
end)

local function Sol(e)
    local p = e:GetPos()
    local tr = util.TraceLine({ start = p + Vector(0, 0, 12), endpos = p - Vector(0, 0, 160), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then return tr.HitPos, tr.HitNormal end
    return p, HAUT
end

-- ── au sol : tout epouse le relief ───────────────────────────────────────────────────────────────────────
-- Un quad plat a la hauteur des pieds s'enfoncait dans un sol en relief (le sable de Konoha est un deplacement ;
-- vu par Slayn sur Meiyun & Meiyin, meme dessin ici). Le sceau, son disque de papier, l'onde de l'impact et la
-- flaque sont dessines sur une grille dont chaque sommet est pose sur le sol ; la grille suit la cible et n'est
-- refaite que si elle s'est deplacee de plus de 24 u. Les taches sont posees sur le sol sous elles, dans leur pente.
local GRILLE = 13
local RAYON_SOL = 370          -- le plus grand dessin au sol : l'onde de papier de l'impact (~340 u)
local function Relief(fx, c)
    local r = fx.relief
    if r and (r.c.x - c.x) ^ 2 + (r.c.y - c.y) ^ 2 < 24 * 24 and math.abs(r.c.z - c.z) < 24 then return r end
    r = { c = Vector(c), p = {} }
    for i = 0, GRILLE - 1 do
        for j = 0, GRILLE - 1 do
            local x, y = (i / (GRILLE - 1) * 2 - 1) * RAYON_SOL, (j / (GRILLE - 1) * 2 - 1) * RAYON_SOL
            local q = Vector(c.x + x, c.y + y, c.z)
            local tr = util.TraceLine({ start = q + Vector(0, 0, 140), endpos = q - Vector(0, 0, 240), mask = MASK_SOLID_BRUSHONLY })
            r.p[i * GRILLE + j + 1] = Vector(q.x, q.y, (tr.Hit and tr.HitPos.z or c.z) + 1.2)
        end
    end
    fx.relief = r
    return r
end

--- le sol sous `p` (position et normale) ; ref = une hauteur proche
local function SolSous(p, ref)
    local tr = util.TraceLine({ start = Vector(p.x, p.y, ref + 140), endpos = Vector(p.x, p.y, ref - 240), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then return tr.HitPos, tr.HitNormal end
    return Vector(p.x, p.y, ref), HAUT
end

--- une texture ronde de rayon `rt` (u) centree en `c`, tournee de `rotDeg` degres, plaquee sur la grille `r`
local function SurSol(r, c, mat, rt, rotDeg, col, dz)
    if not r or rt < 1 or col.a < 1 then return end
    local rot = math.rad(rotDeg)
    local co, si = math.cos(rot), math.sin(rot)
    local k = 1 / (2 * rt)
    local cr, cg, cb, ca = col.r, col.g, col.b, col.a
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, (GRILLE - 1) * (GRILLE - 1))
    for i = 0, GRILLE - 2 do
        for j = 0, GRILLE - 2 do
            for q = 1, 4 do
                local ii = i + ((q == 2 or q == 3) and 1 or 0)
                local jj = j + ((q >= 3) and 1 or 0)
                local p = r.p[ii * GRILLE + jj + 1]
                local x, y = p.x - c.x, p.y - c.y
                mesh.Position(Vector(p.x, p.y, p.z + dz))
                mesh.TexCoord(0, (x * co - y * si) * k + 0.5, (x * si + y * co) * k + 0.5)
                mesh.Color(cr, cg, cb, ca)
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

-- repere du nom (face a CE joueur) : centre, droite, largeur et hauteur en unites
local function RepereNom(fx)
    local t = Tete(fx.cible)
    local c = Vector(t.x, t.y, t.z + 36 * (fx.cible:GetModelScale() or 1))
    local d = EyeAngles():Right()
    d.z = 0
    if d:LengthSqr() < 1e-4 then d = Vector(1, 0, 0) end
    d:Normalize()
    local vers = EyePos() - c
    vers.z = 0
    if vers:LengthSqr() < 1 then vers = Vector(0, 1, 0) end
    vers:Normalize()
    return c, d, fx.lw * fx.ech, fx.lh * fx.ech, vers
end

-- extremites du trait : du milieu du nom a sa fin (la moitie droite est rayee)
local function Trait(fx, c, d, lw, lh, vers)
    local A = c + d * (-0.03 * lw) + HAUT * (0.2 * lh) + vers * 2
    local B = c + d * (0.6 * lw) + HAUT * (-0.16 * lh) + vers * 2
    return A, B
end

-- avancement du slash (0 -> 1) : vif au depart, il s'arrache a la fin
local function Avance(t)
    if t < T_TRAIT then return 0 end
    if t >= T_FIN then return 1 end
    local k = (t - T_TRAIT) / (T_FIN - T_TRAIT)
    return 1 - (1 - k) * (1 - k)
end

-- point du trait a l'avancement s : un arc qui creuse un peu sous la ligne du nom
local function SurTrait(A, B, s, lh)
    local p = LerpVector(s, A, B)
    p.z = p.z - math.sin(math.pi * s) * lh * 0.22
    return p
end

--- pointe du pinceau et axe (pointe -> manche) au temps t : attente, elan, slash, puis l'elan l'emporte
local function Pinceau(fx, t, c, d, lw, lh, vers)
    local A, B = Trait(fx, c, d, lw, lh, vers)
    local attente = A + HAUT * 48 + d * (-26) + vers * 6
    local elan = A + HAUT * 64 + d * (-60) + vers * 10
    local pos, inc
    if t < T_ELAN then
        local k = Lisse((t - T_PINCEAU) / 0.6)
        pos = attente + HAUT * (40 * (1 - k)) + HAUT * math.sin(t * 5) * 2
        inc = 0.42
    elseif t < T_SLASH then
        local k = Lisse((t - T_ELAN) / (T_SLASH - T_ELAN))
        pos = LerpVector(k, attente, elan)
        inc = 0.42 - 0.75 * k
    elseif t < T_TRAIT then
        local k = (t - T_SLASH) / (T_TRAIT - T_SLASH)
        k = k * k
        pos = LerpVector(k, elan, A)
        inc = -0.33 + 1.1 * k
    elseif t < T_FIN then
        pos = SurTrait(A, B, Avance(t), lh)
        inc = 0.77
    else
        local k = 1 - math.exp(-(t - T_FIN) / 0.12)
        pos = B + (d * 70 + HAUT * 62) * k
        inc = 0.77 - 0.3 * k
    end
    -- le manche penche vers l'avant du trait (+d), loin du joueur qui regarde
    local axe = HAUT * 0.74 + d * inc - vers * 0.3
    axe:Normalize()
    return pos, axe, A, B
end

local function Particule(em, mat, pos, vie, t0, t1, a0)
    local p = em:Add(mat, pos)
    if p then
        p:SetDieTime(vie) p:SetStartSize(t0) p:SetEndSize(t1)
        p:SetStartAlpha(a0 or 235) p:SetEndAlpha(0) p:SetRoll(math.Rand(0, 6.28)) p:SetColor(255, 255, 255)
    end
    return p
end

-- ── piques d'encre ──────────────────────────────────────────────────────────────────────────────────────
-- A l'implosion, chaque marque consommee devient une pique qui traverse la cible de part en part (jusqu'a
-- MAX_PIQUES) : ancree sur l'os de la marque (elle suit le corps), elle jaillit en 0,06 s, tient, puis se retire.
local function NouvellePique(src)
    return { os = src.os, lp = src.lp, ln = src.ln, az = math.Rand(0, 6.283), el = math.rad(math.Rand(8, 45)),
             lo = math.Rand(60, 125), li = math.Rand(26, 42), w = math.Rand(2.6, 4.2), dl = math.Rand(0, 0.05) }
end

local function PreparerPiques(fx)
    local e = fx.cible
    local c = Corps[e]
    local n = math.min(fx.n, MAX_PIQUES)
    local now = CurTime()
    fx.piques = {}
    if c then
        -- les dernieres marques actives : celles qu'Eclater effacera (le reste appartient a d'autres lanceurs)
        for i = #c.liste, 1, -1 do
            if #fx.piques >= n then break end
            local mq = c.liste[i]
            if not mq.fin and not mq.imp then
                mq.imp = now
                fx.piques[#fx.piques + 1] = NouvellePique(mq)
            end
        end
    end
    -- marques pas encore arrivees chez ce client (il vient d'entrer dans la zone) : des piques quand meme
    local s = Surface(e)
    while s and #fx.piques < n do
        fx.piques[#fx.piques + 1] = NouvellePique(s[math.random(1, #s)])
    end
end

local function Hasard(n)
    local x = math.sin(n * 12.9898 + 78.233) * 43758.5453
    return x - math.floor(x)
end

-- position, direction, longueurs et largeur d'une pique au temps k (s depuis son jaillissement)
local pqP, pqD = Vector(), Vector()
local function PlacePique(e, pk, k)
    local m = e:GetBoneMatrix(pk.os)
    if not m then return end
    local p = m * pk.lp
    local n = (m * (pk.lp + pk.ln)) - p
    n:Normalize()
    local t1 = n:Cross(math.abs(n.z) < 0.9 and HAUT or Vector(1, 0, 0))
    t1:Normalize()
    local t2 = n:Cross(t1)
    local se, ce = math.sin(pk.el), math.cos(pk.el)
    local d = n * ce + (t1 * math.cos(pk.az) + t2 * math.sin(pk.az)) * se
    -- jaillit (avec un petit depassement), tient, puis se retire dans la plaie
    local g
    if k < 0.06 then g = Lisse(k / 0.06) * 1.12
    elseif k < 0.12 then g = Lerp((k - 0.06) / 0.06, 1.12, 1)
    else g = 1 end
    local ret = Lisse((k - 0.5) / 0.3)
    return p, d, n, pk.lo * g * (1 - ret), pk.li * g * (1 - ret), pk.w * (1 - 0.5 * ret)
end

local function QuadNul(oeil)
    for _ = 1, 4 do mesh.Position(oeil) mesh.Color(0, 0, 0, 0) mesh.AdvanceVertex() end
end

local function DessinerPiques(fx, t)
    local e = fx.cible
    local dt0 = t - fx.I
    if not fx.piques or not fx.piques[1] or dt0 < 0 or dt0 > 0.9 then return end
    local oeil = EyePos()
    local b = math.floor(CurTime() * 12)       -- le trait « bouillonne » 12 fois par seconde (comme Enketsu)
    render.SetMaterial(M.plein)
    -- deux passes : l'encre noire, puis un coeur de papier blanc plus court (le trait d'Enketsu)
    for passe = 1, 2 do
        mesh.Begin(MATERIAL_QUADS, #fx.piques * 2)
        for i, pk in ipairs(fx.piques) do
            local k = dt0 - pk.dl
            local p, d, _, Lo, Li, w
            if k > 0 then p, d, _, Lo, Li, w = PlacePique(e, pk, k) end
            if p and Lo > 0.5 then
                local cote = d:Cross(oeil - p)
                cote:Normalize()
                local j = (Hasard(b + i * 7.1) - 0.5) * 1.6
                local r, g, bl, a = NOIR.r, NOIR.g, NOIR.b, 255
                if passe == 2 then
                    p = p + (oeil - p):GetNormalized() * 0.4
                    Lo, Li, w = Lo * 0.82, Li * 0.7, w * 0.32
                    r, g, bl, a = PAPIER.r, PAPIER.g, PAPIER.b, 245
                end
                local bout = p + d * Lo + cote * j
                local queue = p - d * Li - cote * j * 0.5
                -- queue -> plaie (s'elargit), plaie -> pointe (s'effile)
                mesh.Position(queue) mesh.Color(r, g, bl, a) mesh.AdvanceVertex()
                mesh.Position(queue) mesh.Color(r, g, bl, a) mesh.AdvanceVertex()
                mesh.Position(p + cote * w) mesh.Color(r, g, bl, a) mesh.AdvanceVertex()
                mesh.Position(p - cote * w) mesh.Color(r, g, bl, a) mesh.AdvanceVertex()
                mesh.Position(p - cote * w) mesh.Color(r, g, bl, a) mesh.AdvanceVertex()
                mesh.Position(p + cote * w) mesh.Color(r, g, bl, a) mesh.AdvanceVertex()
                mesh.Position(bout) mesh.Color(r, g, bl, a) mesh.AdvanceVertex()
                mesh.Position(bout) mesh.Color(r, g, bl, a) mesh.AdvanceVertex()
            else
                QuadNul(oeil) QuadNul(oeil)
            end
        end
        mesh.End()
    end
    -- les plaies : une tache d'encre la ou chaque pique sort du corps
    render.SetMaterial(M.tache)
    for _, pk in ipairs(fx.piques) do
        local k = dt0 - pk.dl
        if k > 0 then
            local p, _, n, Lo = PlacePique(e, pk, k)
            if p then
                local s = 4 + 5 * math.min(1, k / 0.08)
                render.DrawQuadEasy(p + n * 0.6, n, s, s, Col(255, 255, 255, 235 * (1 - Lisse((k - 0.7) / 0.2))), pk.az * 57)
            end
        end
    end
end

-- ── mains d'encre aux pieds (pendant le ralentissement) ─────────────────────────────────────────────────
local function DessinerMains(fx, t)
    local R = fx.R
    if R <= 0 or not fx.mains[1] then return end
    local dt0 = t - fx.I - 0.05
    if dt0 < 0 or dt0 > R + 0.6 then return end
    local e = fx.cible
    local base = e:GetPos()
    local sol = fx.sol or base
    local oeil = EyePos()
    render.SetMaterial(M.mains)
    mesh.Begin(MATERIAL_QUADS, #fx.mains)
    for _, mn in ipairs(fx.mains) do
        local k = dt0 - mn.t
        local monte = Lisse(k / 0.26) * (1 - Lisse((k - (R - 0.2)) / 0.45))
        if k <= 0 or monte <= 0.01 then
            QuadNul(oeil)
        else
            -- la main s'ouvre en sortant, se referme sur la cheville, serre (petits tressaillements), se rouvre
            local case
            if k < 0.12 then case = 0
            elseif k < 0.2 then case = 1
            elseif k < R - 0.25 then case = (math.sin(k * 6 + mn.ph) > 0.9) and 3 or 2
            else case = 1 end
            local a = mn.ang + math.sin(t * 0.9 + mn.ph) * 0.06
            -- (mn.z : le sol sous cette main, pose dans Penser ; sinon celui sous les pieds)
            local pied = Vector(base.x + math.cos(a) * mn.r, base.y + math.sin(a) * mn.r, mn.z or sol.z)
            local vc = Vector(base.x - pied.x, base.y - pied.y, 0)
            vc:Normalize()
            local haut = HAUT + vc * (0.42 + 0.1 * math.sin(t * 3 + mn.ph))
            haut:Normalize()
            local versOeil = oeil - pied
            local droite = haut:Cross(versOeil)
            if droite:LengthSqr() < 1e-4 then droite = Vector(1, 0, 0) end
            droite:Normalize()
            local h = mn.h
            local w = h * 0.25
            local b0 = pied - haut * ((1 - monte) * h + 3)     -- la partie encore dans la flaque (cachee par le sol)
            local b1 = b0 + haut * h
            local u0, v0 = (case % 2) * 0.5, math.floor(case / 2) * 0.5
            local ug, ud = u0, u0 + 0.5
            if mn.miroir then ug, ud = ud, ug end
            local al = 255 * math.min(1, monte * 3)
            mesh.Position(b0 - droite * w) mesh.TexCoord(0, ug, v0 + 0.5) mesh.Color(255, 255, 255, al) mesh.AdvanceVertex()
            mesh.Position(b0 + droite * w) mesh.TexCoord(0, ud, v0 + 0.5) mesh.Color(255, 255, 255, al) mesh.AdvanceVertex()
            mesh.Position(b1 + droite * w) mesh.TexCoord(0, ud, v0) mesh.Color(255, 255, 255, al) mesh.AdvanceVertex()
            mesh.Position(b1 - droite * w) mesh.TexCoord(0, ug, v0) mesh.Color(255, 255, 255, al) mesh.AdvanceVertex()
        end
    end
    mesh.End()
end

local function Impact(fx)
    local e = fx.cible
    local centre = e:WorldSpaceCenter()
    local sol = fx.sol or e:GetPos()
    local em = fx.em
    Son("son_effacement", e, 92, 100, 0.8)
    if em then
        for _ = 1, 40 do
            local p = Particule(em, M.goutte[math.random(1, 3)], centre + VectorRand() * 8, math.Rand(0.7, 1.4),
                math.Rand(1.2, 3.6), 0.6)
            if p then
                local v = VectorRand()
                v.z = math.abs(v.z) * 0.9 + 0.3
                p:SetVelocity(v * math.Rand(160, 420))
                p:SetGravity(Vector(0, 0, -600))
                p:SetCollide(true) p:SetBounce(0.02)
            end
        end
        for _ = 1, 8 do
            local p = Particule(em, M.brume, centre + VectorRand() * 14, math.Rand(1.0, 1.8), math.Rand(14, 22),
                math.Rand(38, 60), 160)
            if p then p:SetVelocity(VectorRand() * 60 + Vector(0, 0, 30)) p:SetAirResistance(80) end
        end
    end
    -- chaque pique eclabousse en sortant du corps
    for i, pk in ipairs(fx.piques or {}) do
        if i > 24 then break end
        local p, d = PlacePique(e, pk, 0.06)
        if p then Jet(p + d * 4, d, 3) end
    end
    for k = 1, 8 do
        local a = math.Rand(0, 6.28)
        local r = math.Rand(25, 150)
        local sp, sn = SolSous(sol + Vector(math.cos(a) * r, math.sin(a) * r, 0), sol.z)
        fx.taches[k] = { p = sp, n = sn, s = math.Rand(18, 52) * (1 - r / 260), rot = math.Rand(0, 360) }
    end
    local c = Corps[e]
    if c then c.attente = nil Eclater(e, c.efface or 0) end
    if e == LocalPlayer() then util.ScreenShake(e:GetPos(), 6, 16, 0.6, 300) end
end

-- ruban face camera le long de pts (table de Vector), largeur largeur(s), u de la texture du trait
local function Ruban(mat, pts, n, largeur, r, g, b, a, u0, u1)
    if n < 2 then return end
    local oeil = EyePos()
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for i = 1, n - 1 do
        local p0, p1 = pts[i], pts[i + 1]
        local t = p1 - p0
        local c0 = t:Cross(oeil - p0)
        c0:Normalize()
        local s0, s1 = (i - 1) / (n - 1), i / (n - 1)
        local w0, w1 = largeur(s0) * 0.5, largeur(s1) * 0.5
        local ua, ub = Lerp(s0, u0, u1), Lerp(s1, u0, u1)
        mesh.Position(p0 - c0 * w0) mesh.TexCoord(0, ua, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p0 + c0 * w0) mesh.TexCoord(0, ua, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p1 + c0 * w1) mesh.TexCoord(0, ub, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p1 - c0 * w1) mesh.TexCoord(0, ub, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    end
    mesh.End()
end

local pts = {}
for i = 1, 40 do pts[i] = Vector() end

--- la rayure (ruban d'encre de A jusqu'a la pointe du pinceau) et la trainee blanche du slash ; dessinees dans
--- PostDrawEffects, apres le texte du nom ; apres l'impact la rayure tombe et s'efface avec la moitie rayee
local rayPts = {}
for i = 1, 16 do rayPts[i] = Vector() end
local trPts = {}
for i = 1, 14 do trPts[i] = Vector() end
local function Rayure(fx)
    local r = fx.ray
    if not r or not r.A then return end
    local W = r.lh * 0.9
    if (r.prog or 0) > 0.01 and (r.a or 0) > 0.01 then
        local n = 16
        for i = 1, n do
            local p = rayPts[i]
            p:Set(SurTrait(r.A, r.B, (i - 1) / (n - 1) * r.prog, r.lh))
            p.z = p.z - (r.chute or 0)
        end
        -- balafre epaisse sur du papier blanc : la partie dense du trait (u 0 -> 0,62)
        Ruban(M.papier_trait, rayPts, n, function() return W * 1.6 end, PAPIER.r, PAPIER.g, PAPIER.b, 170 * r.a, 0, 0.62 * r.prog)
        Ruban(M.trait, rayPts, n, function(s) return W * (1 - 0.2 * s) end, 255, 255, 255, 255 * r.a, 0, 0.62 * r.prog)
    end
    -- la trainee du slash : un croissant blanc cerne de noir qui suit la pointe (les coups d'Enketsu)
    -- seulement le long du trait : elle suit la pointe 0,1 s en arriere et se resorbe dans la fin du trait
    local t = r.t or 0
    local d0, d1 = math.max(T_TRAIT, t - 0.1), math.min(t, T_FIN)
    local aT = (d1 - d0 > 0.008) and 1 or 0
    if aT > 0 and r.rep then
        local rp = r.rep
        local n = 14
        for i = 1, n do
            local tt = Lerp((i - 1) / (n - 1), d0, d1)
            local p = Pinceau(fx, tt, rp[1], rp[2], rp[3], rp[4], rp[5])
            trPts[i]:Set(p)
        end
        if trPts[1]:DistToSqr(trPts[n]) > 4 then
            local L = W * 1.35
            Ruban(M.plein, trPts, n, function(s) return L * s ^ 0.75 end, NOIR.r, NOIR.g, NOIR.b, 255 * aT, 0, 1)
            Ruban(M.plein, trPts, n, function(s) return L * 0.6 * s ^ 1.1 end, PAPIER.r, PAPIER.g, PAPIER.b, 250 * aT, 0, 1)
        end
    end
end

local function DessinerEffet(fx, t)
    local e = fx.cible
    local I = fx.I
    local base = e:GetPos()
    local sol, nsol = fx.sol or base, fx.nsol or HAUT
    local centre = e:WorldSpaceCenter()

    -- 1. sceau au sol, sur un disque de papier (plaques sur le relief)
    local aS = Lisse(t / 0.35) * (1 - Lisse((t - (I + 1.6)) / 0.9))
    local rel = (aS > 0 or (t > I and t < I + fx.R + 0.7)) and Relief(fx, sol) or nil
    if aS > 0 then
        local Rr = 95 + 30 * Lisse(t / 0.55)
        local pouls = 0.75 + 0.25 * math.sin(t * 9)
        local flash = math.max(0, 1 - math.abs(t - I) / 0.25)
        SurSol(rel, sol, M.papier_sceau, Rr * 1.075, t * 14, Col(PAPIER.r, PAPIER.g, PAPIER.b, (90 * pouls + 110 * flash) * aS), 0)
        SurSol(rel, sol, M.sceau, Rr, t * 14, Col(255, 255, 255, 245 * aS), 0.3)
        if t > I then
            local k = (t - I) / 0.45
            if k < 1 then
                SurSol(rel, sol, M.papier_sceau, Rr * (1 + 1.6 * k), -t * 30, Col(PAPIER.r, PAPIER.g, PAPIER.b, 170 * (1 - k)), 0.5)
                SurSol(rel, sol, M.goutte[3], 30 + 150 * Lisse(k), 0, Col(255, 255, 255, 230 * (1 - k)), 0.7)
            end
        end
    end

    -- 2. taches d'encre au sol (apres l'impact, chacune dans sa pente), flaque sous les pieds et mains d'encre
    if t > I then
        local aT = 1 - Lisse((t - (I + 3.5)) / 1.5)
        if aT > 0 then
            render.SetMaterial(M.tache)
            for _, tc in ipairs(fx.taches) do
                local s = tc.s * Lisse((t - I) / 0.12)
                render.DrawQuadEasy(tc.p + tc.n * 0.8, tc.n, s, s, Col(255, 255, 255, 235 * aT), tc.rot)
            end
        end
        local R = fx.R
        if R > 0 and t < I + R + 0.7 then
            local aF = Lisse((t - I) / 0.25) * (1 - Lisse((t - (I + R + 0.1)) / 0.6))
            SurSol(rel, sol, M.tache, 39, t * 8, Col(255, 255, 255, 240 * aF), 0.9)
            DessinerMains(fx, t)
        end
    end

    -- 3. rubans d'encre en spirale (encre noire sur papier)
    local aR = Lisse((t - 0.05) / 0.3) * (1 - Lisse((t - (I + 0.05)) / 0.4))
    if aR > 0 then
        for _, rb in ipairs(fx.rubans) do
            local tete = math.min(1, t / (I * 0.75))
            -- a l'impact les rubans s'ouvrent un peu et se defont (jamais jusqu'a la camera)
            local ecl = Lisse((t - I) / 0.45) * 90
            for i = 1, 24 do
                local s = (i - 1) / 23
                local z = (Lisse(tete) * rb.h) - (1 - s) * 95
                local a = rb.ph + t * 3.4 + s * 6.9
                local r = 52 + 10 * math.sin(s * 9 + t * 3) - 14 * s + ecl
                pts[i].x = base.x + math.cos(a) * r
                pts[i].y = base.y + math.sin(a) * r
                pts[i].z = base.z + math.max(2, z + 8)
            end
            Ruban(M.papier_trait, pts, 24, function(s) return 21 * math.sin(math.pi * s) + 3 end, PAPIER.r, PAPIER.g,
                PAPIER.b, 120 * aR, 0.5, 0)
            Ruban(M.trait, pts, 24, function(s) return 13 * math.sin(math.pi * math.min(1, s * 1.1)) + 1.5 end, 255, 255, 255,
                245 * aR, 0.42, 0.02)
        end
    end

    -- 4. talismans en orbite, qui brulent a l'impact
    for _, tl in ipairs(fx.talismans) do
        local k = Lisse((t - tl.t) / 0.35)
        local brule = Lisse((t - I) / 0.5)
        local a = k * (1 - brule)
        if a > 0.01 then
            local serre = Lisse((t - (I - 0.25)) / 0.25) * (1 - brule)
            local r = tl.r * k * (1 - 0.55 * serre) + 10
            local ang = math.rad(tl.ang + t * 70)
            local p = Vector(base.x + math.cos(ang) * r, base.y + math.sin(ang) * r, base.z + tl.h + math.sin(t * 3 + tl.vol) * 4)
            local n = Vector(math.cos(ang), math.sin(ang), math.sin(t * 7 + tl.vol) * 0.35)
            n:Normalize()
            local tw = 12 * (1 - 0.4 * brule)
            render.SetMaterial(M.talisman)
            render.DrawQuadEasy(p, n, tw, tw * 2, Col(255, 255, 255, 255 * a), math.sin(t * 6 + tl.vol) * 12 + 90)
            if brule > 0 then
                render.SetMaterial(M.lueur)
                render.DrawSprite(p, 20 + 30 * brule, 20 + 30 * brule, Col(PAPIER.r, PAPIER.g, PAPIER.b, 150 * brule * a))
            end
            if t > I and fx.em and not tl.cendre then
                tl.cendre = true
                for _ = 1, 6 do
                    local q = Particule(fx.em, M.brume, p, math.Rand(0.6, 1.2), 3, 9, 200)
                    if q then q:SetVelocity(VectorRand() * 30 + Vector(0, 0, 50)) end
                end
            end
        end
    end

    -- 5. les marques palpitent (eclats de papier) jusqu'a leur implosion
    local c = Corps[e]
    if c and t < I - IMPLOSION then
        local aM = Lisse(t / 0.4)
        render.SetMaterial(M.lueur)
        for i, mq in ipairs(c.liste) do
            local p = not mq.fin and PlaceMarque(e, mq)
            if p then
                local s = 5 + 3 * math.sin(t * 10 + i)
                render.DrawSprite(p, s, s, Col(PAPIER.r, PAPIER.g, PAPIER.b, 120 * aM))
            end
        end
    end

    -- 6. les piques
    DessinerPiques(fx, t)

    -- 7. le nom, raye par le pinceau
    local cN, d, lw, lh, vers = RepereNom(fx)
    local aN = Lisse((t - 0.35) / 0.3) * (1 - Lisse((t - (I + 1.4)) / 0.6))
    local pos, axe, A, B = Pinceau(fx, t, cN, d, lw, lh, vers)
    fx.pointe = pos
    if aN > 0 then
        local ang = Angle(0, EyeAngles().y - 90, 90)
        local origine = cN - d * (lw / 2) + HAUT * (lh / 2)
        local coupe = cN + d * (-0.02 * lw)
        -- la moitie rayee s'affaisse et se dissout juste apres le slash
        local raye = Lisse((t - (T_FIN + 0.1)) / 0.75)
        local aRay = 1 - Lisse((t - (I + 1.0)) / 0.7)
        -- la rayure et la trainee sont dessinees plus tard (PostDrawEffects) : le texte 3D2D passe apres tout ce
        -- que dessine ce crochet
        fx.ray = fx.ray or { rep = {} }
        local rp = fx.ray.rep
        rp[1], rp[2], rp[3], rp[4], rp[5] = cN, d, lw, lh, vers
        fx.ray.A, fx.ray.B, fx.ray.lh, fx.ray.prog, fx.ray.t = A, B, lh, Avance(t), t
        fx.ray.a, fx.ray.chute = aN * aRay * (1 - 0.85 * raye), raye * raye * 26
        local ancienClip = render.EnableClipping(true)
        for moitie = 1, 2 do
            local nrm = moitie == 1 and -d or d
            render.PushCustomClipPlane(nrm, nrm:Dot(coupe))
            local a = aN * (moitie == 2 and (1 - raye) or 1)
            local chute = moitie == 2 and (raye * raye * 26) or 0
            if a > 0.01 then
                cam.Start3D2D(origine - HAUT * chute, ang, fx.ech)
                    -- bavure d'encre noire, contour noir, lettres de papier
                    cHalo.a = 200 * a
                    draw.SimpleText(fx.nom, "ArkShomei_NomHalo", 0, 0, cHalo)
                    cEncre.a = 255 * a
                    for ox = -4, 4, 4 do for oy = -4, 4, 4 do
                        if ox ~= 0 or oy ~= 0 then draw.SimpleText(fx.nom, "ArkShomei_Nom", ox, oy, cEncre) end
                    end end
                    cNom.a = 255 * a
                    draw.SimpleText(fx.nom, "ArkShomei_Nom", 0, 0, cNom)
                cam.End3D2D()
            end
            render.PopCustomClipPlane()
        end
        render.EnableClipping(ancienClip)
        -- des lettres rayees, l'encre coule
        if t > T_FIN and t < I + 0.8 and fx.em and (fx.goutteNom or 0) < CurTime() then
            fx.goutteNom = CurTime() + 0.03
            local x = math.Rand(0.02, 0.5)
            local p = Particule(fx.em, M.goutte[math.random(1, 2)], cN + d * (x * lw) - HAUT * math.Rand(0, lh * 0.5),
                math.Rand(0.5, 0.9), math.Rand(0.6, 1.4), 0.3, 230)
            if p then p:SetGravity(Vector(0, 0, -420)) p:SetVelocity(VectorRand() * 10) end
        end
    end

    -- 8. le pinceau (poils blancs, pointe noire)
    local m = fx.pinceau
    local aP = Lisse((t - T_PINCEAU) / 0.35) * (1 - Lisse((t - (T_FIN + 0.3)) / 0.35))
    if IsValid(m) and aP > 0.01 then
        -- le haut du modele (+Z) = l'axe du manche, exactement ; l'avant = loin du joueur, rendu perpendiculaire
        local avant = -vers - axe * (-vers):Dot(axe)
        if avant:LengthSqr() < 1e-4 then avant = d:Cross(axe) end
        avant:Normalize()
        local ang = avant:AngleEx(axe)
        m:SetPos(pos)
        m:SetAngles(ang)
        -- poils : ils trainent derriere le mouvement de la pointe
        local dt = math.max(FrameTime(), 0.001)
        local vit = fx.dernier and (pos - fx.dernier) / dt or Vector()
        fx.dernier = Vector(pos)
        local SG = C.Signes
        local vf, vr = vit:Dot(ang:Forward()), vit:Dot(ang:Right())
        fx.pliF = Lerp(math.min(1, dt * 14), fx.pliF or 0, math.Clamp(-vf / 25, -30, 30))
        fx.pliR = Lerp(math.min(1, dt * 14), fx.pliR or 0, math.Clamp(-vr / 25, -30, 30))
        for i, os in ipairs(fx.os or {}) do
            if os then
                local k = 0.6 + 0.3 * i
                m:ManipulateBoneAngles(os, Angle(SG.pf * fx.pliF * k, 0, SG.pr * fx.pliR * k))
            end
        end
        -- le gland pend vers le sol (direction du sol dans le repere du modele ; dans la pose de liaison il pend vers -Z)
        if fx.gland then
            local bas = WorldToLocal(pos + BAS * 10, angle_zero, pos, ang)
            bas:Normalize()
            local p = math.deg(math.asin(math.Clamp(bas.x, -1, 1)))
            local r = math.deg(math.asin(math.Clamp(bas.y, -1, 1)))
            m:ManipulateBoneAngles(fx.gland, Angle(SG.gp * p, 0, SG.gr * r))
        end
        render.SetBlend(aP)
        m:DrawModel()
        render.SetBlend(1)
    end
end

local function Penser(fx, t)
    local e = fx.cible
    local f = fx.fait
    -- (le test portait sur f.sol, jamais pose : la trace partait a chaque image au lieu de toutes les 0,1 s)
    if not fx.sol or t - (fx.solT or 0) > 0.1 then
        fx.sol, fx.nsol = Sol(e)
        fx.solT = t
        -- le sol sous chaque main d'encre (sinon elles flottaient ou s'enfoncaient dans une pente)
        if fx.R > 0 and t > fx.I and fx.mains[1] then
            local b = e:GetPos()
            for _, mn in ipairs(fx.mains) do
                local q = SolSous(Vector(b.x + math.cos(mn.ang) * mn.r, b.y + math.sin(mn.ang) * mn.r, 0), fx.sol.z)
                mn.z = q.z
            end
        end
    end
    if fx.em then fx.em:SetPos(e:GetPos()) end
    if t >= T_ELAN and not f.pinceau then
        f.pinceau = true
        local s = Cfg("son_pinceau")
        if s and fx.pointe then sound.Play(s, fx.pointe, 85, 100, 1) else Son("son_pinceau", e, 85) end
    end
    if t >= fx.I - IMPLOSION and not f.implosion then
        f.implosion = true
        PreparerPiques(fx)
        Son("son_piques", e, 88, 100, 1)
    end
    if t >= fx.I and not f.impact then
        f.impact = true
        Impact(fx)
    end
    if fx.R > 0 and t >= fx.I + 0.05 and not f.mains then
        f.mains = true
        Son("son_mains", e, 78, 100, 0.9)
        Son("son_encre", e, 70, 100, 0.7)
    end
    -- encre qui goutte du pinceau en attente, et pendant le ralentissement
    if fx.em and fx.pointe and t > 0.3 and t < T_FIN + 0.4 and (fx.prochaineGoutte or 0) < t then
        fx.prochaineGoutte = t + 0.07
        local p = Particule(fx.em, M.goutte[1], fx.pointe + VectorRand() * 2, 0.9, math.Rand(0.7, 1.5), 0.5, 240)
        if p then p:SetGravity(Vector(0, 0, -500)) p:SetCollide(true) end
    end
    if fx.em and t > fx.I and t < fx.I + fx.R and (fx.prochaineColle or 0) < t then
        fx.prochaineColle = t + 0.14
        local b = e:GetPos()
        local p = Particule(fx.em, M.goutte[math.random(1, 2)],
            b + Vector(math.Rand(-14, 14), math.Rand(-14, 14), math.Rand(10, 36)), 0.7, math.Rand(0.8, 1.6), 0.4, 230)
        if p then p:SetGravity(Vector(0, 0, -420)) p:SetCollide(true) end
    end
    -- un eclair blanc quand les piques jaillissent (rien d'autre : l'encre n'eclaire pas)
    local flash = math.max(0, 1 - math.abs(t - fx.I) / 0.22)
    if flash > 0 then
        local l = DynamicLight(53000 + e:EntIndex())
        if l then
            l.pos = e:WorldSpaceCenter() + Vector(0, 0, 20)
            l.r, l.g, l.b = 246, 244, 238
            l.brightness = 2.2 * flash
            l.size = 300
            l.decay = 2000
            l.dietime = CurTime() + 0.1
        end
    end
end

local function Fin(fx)
    if IsValid(fx.pinceau) then fx.pinceau:Remove() end
    if fx.em then fx.em:Finish() fx.em = nil end
    local c = Corps[fx.cible]
    if c and c.attente then c.attente = nil Eclater(fx.cible, c.efface or Actives(c)) end
end

hook.Add("Think", "ArkShomei_Effets", function()
    if not Effets[1] then return end
    local now = CurTime()
    for i = #Effets, 1, -1 do
        local fx = Effets[i]
        local t = now - fx.t0
        if not IsValid(fx.cible) or t > fx.I + math.max(fx.R, 5) + 0.9 then
            Fin(fx)
            table.remove(Effets, i)
        else
            Penser(fx, t)
        end
    end
end)

-- 3e argument : seule la passe de la skybox 3D est sautee. Le 2e (« dessine la skybox ») est VRAI dans la vue
-- principale la ou le ciel 2D se voit (Kiri) : le tester n'y dessinait rien (banc 28/11, Meiyun & Meiyin)
-- ARK_KIRI_RENDU : la passe qui rend la salle du ciel de Kiri (ark_cycle_map.lua, « ark_kiri_ciel ») ; rien a y dessiner.
hook.Add("PostDrawTranslucentRenderables", "ArkShomei_Dessin", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU then return end
    if Effets[1] then
        local now = CurTime()
        for _, fx in ipairs(Effets) do
            if IsValid(fx.cible) then DessinerEffet(fx, now - fx.t0) end
        end
    end
    if next(Corps) then DessinerCorps() end
    if next(Comptes) then DessinerComptes() end
end)

hook.Add("PostDrawEffects", "ArkShomei_Rayure", function()
    if not Effets[1] then return end
    for _, fx in ipairs(Effets) do
        if IsValid(fx.cible) then Rayure(fx) end
    end
end)

hook.Add("EntityRemoved", "ArkShomei_Oubli", function(e)
    Corps[e] = nil
    Comptes[e] = nil
    vues[e] = nil
end)

-- ── prechauffe a l'arrivee ──────────────────────────────────────────────────────────────────────────────
-- 05/12 (banc des natures V2) : le 1er Effacement de la session coutait 134 a 643 ms dans le receveur (police de 128 px
-- floutee, modele du pinceau, son charges a leur premier usage), puis 46 a 78 ms sur les images suivantes (textures des
-- sprites liees pour la premiere fois). Les Effacements suivants : 0 a 1 ms. util.PrecacheModel ne charge pas le
-- maillage. On fait ces premiers usages une fois, quelques secondes apres l'arrivee, une etape par image (budget 3 ms ;
-- une etape lourde passe seule), invisibles : dessins derriere un plan de coupe qui ne laisse rien passer.
do
    local ETAPES = {}
    local BUDGET = 0.003
    local pinceau
    C.PrechauffeMs = {}
    local function Note(nom, t0) C.PrechauffeMs[#C.PrechauffeMs + 1] = string.format("%s %.1f", nom, (SysTime() - t0) * 1000) end
    local function Invisible(f)
        local av = render.EnableClipping(true)
        render.PushCustomClipPlane(HAUT, 1e7)
        local ok, err = pcall(f)
        render.PopCustomClipPlane()
        render.EnableClipping(av)
        if not ok then ErrorNoHalt("[Shomei] prechauffe : " .. tostring(err) .. "\n") end
    end
    ETAPES[#ETAPES + 1] = { "polices", function()
        for _, p in ipairs({ "ArkShomei_Nom", "ArkShomei_NomHalo", "ArkShomei_Compte", "ArkShomei_CompteHalo" }) do
            surface.SetFont(p)
            surface.GetTextSize("Mannequin 0123456789")
        end
    end }
    ETAPES[#ETAPES + 1] = { "emetteur", function()
        local e = ParticleEmitter(EyePos(), false)
        if e then e:Finish() end
    end }
    ETAPES[#ETAPES + 1] = { "pinceau", function()
        if not ModeleOK() then return end
        pinceau = ClientsideModel(S.MODELE, RENDERGROUP_TRANSLUCENT)
        if IsValid(pinceau) then pinceau:SetNoDraw(true) end
    end }
    ETAPES[#ETAPES + 1] = { "pinceau dessin", function()
        if not IsValid(pinceau) then return end
        Invisible(function() pinceau:SetPos(EyePos()) pinceau:DrawModel() end)
        pinceau:Remove()
        pinceau = nil
    end }
    local mats = {}
    for _, m in pairs(M) do
        if istable(m) then for _, x in ipairs(m) do mats[#mats + 1] = x end else mats[#mats + 1] = m end
    end
    for _, m in ipairs(mats) do
        ETAPES[#ETAPES + 1] = { "sprite " .. tostring(m:GetName()), function()
            Invisible(function()
                render.SetMaterial(m)
                render.DrawQuadEasy(EyePos() + EyeAngles():Forward() * 64, -EyeAngles():Forward(), 8, 8, cBlanc, 0)
            end)
        end }
    end
    -- glyphes du nom (noms joueurs : lettres courantes), quelques-uns par etape : la police floutee est la plus chere
    local JEU = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 -_'.éèêëàâäîïôöùûüç"
    local lettres = {}
    for _, c in utf8.codes(JEU) do lettres[#lettres + 1] = utf8.char(c) end
    for i = 1, #lettres, 6 do
        local bout = table.concat(lettres, "", i, math.min(i + 5, #lettres))
        ETAPES[#ETAPES + 1] = { "glyphes " .. bout, function()
            Invisible(function()
                cam.Start3D2D(EyePos() + EyeAngles():Forward() * 64, Angle(0, 0, 90), 0.01)
                    draw.SimpleText(bout, "ArkShomei_NomHalo", 0, 0, cHalo)
                    draw.SimpleText(bout, "ArkShomei_Nom", 0, 0, cNom)
                    draw.SimpleText(bout, "ArkShomei_CompteHalo", 0, 0, cHalo)
                    draw.SimpleText(bout, "ArkShomei_Compte", 0, 0, cNom)
                cam.End3D2D()
            end)
        end }
    end
    -- seul le son du sceau (joue dans le receveur, 7,6 ms au 1er EmitSound) : tous les sons d'un coup coutaient 70 ms au banc
    ETAPES[#ETAPES + 1] = { "son du sceau", function()
        local s = Cfg("son_sceau")
        if isstring(s) then util.PrecacheSound(s) end
    end }

    local i = 0
    local function Pas(profondeur, ciel, ciel3d)
        if profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
        local t0 = SysTime()
        repeat
            i = i + 1
            local e = ETAPES[i]
            if not e then
                hook.Remove("PostDrawOpaqueRenderables", "ArkShomei_Prechauffe")
                return
            end
            local t = SysTime()
            local ok, err = pcall(e[2])
            if not ok then ErrorNoHalt("[Shomei] prechauffe " .. e[1] .. " : " .. tostring(err) .. "\n") end
            Note(e[1], t)
        until SysTime() - t0 > BUDGET
    end
    hook.Add("InitPostEntity", "ArkShomei_Prechauffe", function()
        timer.Simple(8, function()
            hook.Add("PostDrawOpaqueRenderables", "ArkShomei_Prechauffe", Pas)
        end)
    end)
end

