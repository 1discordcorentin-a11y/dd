-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_mirage_solaire.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- GENJUTSU : LE MIRAGE DU DIEU SOLAIRE (rendu). Logique : autorun/sub_mirage_solaire.lua.
-- LA CIBLE SEULE voit l'illusion :
--   A. l'illusion (etourdie) : la lumiere avale le monde (voile dore), un soleil colossal en or (la surface du soleil
--      de la hache Rita) monte devant elle, au-dessus du lanceur ; Mangetsu n'est plus qu'une silhouette lumineuse,
--      repetee autour d'elle (copies qui refont ses gestes) ; elle-meme reste visible dans la lumiere ;
--   B. la desorientation : le voile se retire peu a peu, le soleil s'eleve et s'eteint, les mirages restent (le vrai
--      parmi eux), le champ de vision respire, l'image ondule, la visee derive.
-- TOUT LE MONDE (PVS) : les yeux dores du lanceur, un trait de lumiere vers la cible, un eclat de soleil sur sa tete.
-- Textures : celles du soleil de Rita (article 5, slayn/arkaia/arkaia_rita/fx_*), aucune neuve.
if SERVER then return end

ARK_MIRAGE_SOLAIRE = ARK_MIRAGE_SOLAIRE or {}
local M = ARK_MIRAGE_SOLAIRE
local sin, cos, Clamp, rad, max, min = math.sin, math.cos, math.Clamp, math.rad, math.max, math.min

local function Lisse(k) k = Clamp(k, 0, 1) return k * k * (3 - 2 * k) end
local function Num(v, d) return tonumber(v) or d end
-- niveau du lanceur, envoye par le serveur (08/12 : les niveaux 2 a 5 du panel sont lus)
local function Cfg(niveau) return M.Config and (M.Config(niveau or 1) or M.Config(1)) or {} end

-- ── materiaux (textures du soleil de Rita) ───────────────────────────────────────────────────────────────────
local TEX = "slayn/arkaia/arkaia_rita/"
local function Additif(nom, tex, extra)
    local t = { ["$basetexture"] = TEX .. tex, ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
        ["$nocull"] = 1 }
    for k, v in pairs(extra or {}) do t[k] = v end
    return CreateMaterial("ArkMirage_" .. nom, "UnlitGeneric", t)
end
local MAT_SURFACE = CreateMaterial("ArkMirage_Surface", "UnlitGeneric", { ["$basetexture"] = TEX .. "fx_surface",
    ["$nocull"] = 1, ["$model"] = 1, ["$translucent"] = 1 })
local MAT_PLASMA = Additif("Plasma", "fx_plasma", { ["$model"] = 1 })
local MAT_COURONNE = Additif("Couronne", "fx_couronne")
local MAT_RAYONS = Additif("Rayons", "fx_rayons")
local MAT_RUBAN = Additif("Ruban", "fx_ruban")
local MAT_BLANC = Material("models/debug/debugwhite")
local MAT_DEGRADE = Material("vgui/gradient-u") -- opaque en haut, transparent en bas : l'or tombe du ciel
local MAT_ONDULE = Material("effects/water_warp01")

-- ── la sphere du soleil (construite une fois) ────────────────────────────────────────────────────────────────
local sphere
local function Sphere()
    if sphere then return sphere end
    local LAT, LON = 24, 48
    local pts = {}
    for i = 0, LAT do
        local th = math.pi * i / LAT
        for j = 0, LON do
            local ph = 2 * math.pi * j / LON
            local n = Vector(sin(th) * cos(ph), sin(th) * sin(ph), cos(th))
            pts[i * (LON + 1) + j] = { pos = n, normal = n, u = j / LON, v = i / LAT }
        end
    end
    local tris = {}
    for i = 0, LAT - 1 do
        for j = 0, LON - 1 do
            local a, b = pts[i * (LON + 1) + j], pts[(i + 1) * (LON + 1) + j]
            local c, d = pts[(i + 1) * (LON + 1) + j + 1], pts[i * (LON + 1) + j + 1]
            tris[#tris + 1] = a tris[#tris + 1] = b tris[#tris + 1] = c
            tris[#tris + 1] = a tris[#tris + 1] = c tris[#tris + 1] = d
        end
    end
    sphere = Mesh()
    sphere:BuildFromTriangles(tris)
    return sphere
end

local mat, echV, angS, defil, vdef = Matrix(), Vector(), Angle(), Matrix(), Vector()
local function DessinerSphere(m, pos, R, rot)
    mat:Identity()
    mat:SetTranslation(pos)
    angS:SetUnpacked(0, rot, 0)
    mat:SetAngles(angS)
    echV:SetUnpacked(R, R, R)
    mat:Scale(echV)
    render.SetMaterial(m)
    cam.PushModelMatrix(mat, true)
    Sphere():Draw()
    cam.PopModelMatrix()
end

local CB = Color(255, 255, 255, 255)
local function Col(r, g, b, a) CB.r, CB.g, CB.b, CB.a = r, g, b, Clamp(a, 0, 255) return CB end
local dirO = Vector()

--- Le soleil du dieu : la surface du soleil de Rita, passee a l'or, couronne blanche et rayons qui tournent.
--- `a` : 0..1 (apparition / extinction).
local function Soleil(pos, R, t, a)
    if a <= 0.01 or R < 1 then return end
    dirO:Set(EyePos()) dirO:Sub(pos)
    local d = dirO:Length()
    if d < 1 then return end
    dirO:Mul(1 / d)
    local pul = 0.9 + 0.1 * sin(t * 2.1) * sin(t * 0.6 + 1)
    -- la couronne et les rayons derriere le corps
    render.SetMaterial(MAT_COURONNE)
    render.DrawSprite(pos, R * 5.6 * pul, R * 5.6 * pul, Col(255, 190, 90, 150 * a))
    render.DrawSprite(pos, R * 3.4, R * 3.4, Col(255, 236, 180, 235 * a))
    render.SetMaterial(MAT_RAYONS)
    render.DrawQuadEasy(pos, dirO, R * 8.5, R * 8.5, Col(255, 226, 150, 190 * a * pul), t * 3)
    render.DrawQuadEasy(pos, dirO, R * 6.8, R * 6.8, Col(255, 200, 100, 150 * a), -t * 5)
    -- le corps : la surface de Rita, doree, qui bout lentement
    vdef:SetUnpacked(t * 0.01, t * 0.004, 0)
    defil:Identity()
    defil:SetTranslation(vdef)
    MAT_SURFACE:SetMatrix("$basetexturetransform", defil)
    MAT_SURFACE:SetVector("$color", Vector(1.35, 1.12, 0.62))
    MAT_SURFACE:SetFloat("$alpha", a)
    DessinerSphere(MAT_SURFACE, pos, R, t * 3)
    MAT_PLASMA:SetVector("$color", Vector(0.55 * a, 0.42 * a, 0.16 * a))
    DessinerSphere(MAT_PLASMA, pos, R * 1.02, -t * 5)
    -- l'eclat de la face visible : le centre « crame » au blanc
    render.SetMaterial(MAT_COURONNE)
    render.DrawSprite(pos + dirO * R * 1.02, R * 2.3, R * 2.3, Col(255, 248, 220, 150 * a * pul))
    -- pas de sprites/heatwave ici : ce Refract lit une copie de l'image prise AVANT le voile, et perçait le soleil
    -- d'un trou sur le vrai ciel (vu au banc le 26/11, meme avec render.UpdateRefractTexture)
end

-- ── les personnages ──────────────────────────────────────────────────────────────────────────────────────────
-- copie fidele (comme le Calvaire) : modele, peau, groupes, sous-materiaux d'Arkaia, expressions
local function CopieModele(src, mdl)
    local e = ClientsideModel(mdl or src:GetModel(), RENDERGROUP_OPAQUE)
    if not IsValid(e) then return end
    e:SetNoDraw(true)
    if IsValid(src) then
        e:SetSkin(src:GetSkin() or 0)
        for _, bg in ipairs(src:GetBodyGroups() or {}) do e:SetBodygroup(bg.id, src:GetBodygroup(bg.id)) end
        for i = 0, #(src:GetMaterials() or {}) - 1 do
            local s = src:GetSubMaterial(i)
            if s and s ~= "" then e:SetSubMaterial(i, s) end
        end
        for i = 0, (src:GetFlexNum() or 0) - 1 do e:SetFlexWeight(i, src:GetFlexWeight(i)) end
        e:SetFlexScale(src:GetFlexScale())
        -- la pilosite du visage se lit la (ARK_DessinerCheveux)
        e.ARK_Flexes, e._ArkSourcilsTeinte = src.ARK_Flexes, src._ArkSourcilsTeinte
        e:SetColor(src:GetColor())
    end
    return e
end

--- Un mirage : le corps du lanceur et sa tete Arkaia (accrochee par les os).
local function Mirage(ply)
    local corps = CopieModele(ply)
    if not corps then return end
    local p = { corps = corps }
    if IsValid(ply.ARKHead) then
        local tete = CopieModele(ply.ARKHead, ply.ARKHead:GetModel())
        if tete then
            tete:SetParent(corps)
            tete:AddEffects(EF_BONEMERGE)
            p.tete = tete
        end
    end
    return p
end

local function Retirer(p)
    if not p then return end
    if IsValid(p.tete) then p.tete:Remove() end
    if IsValid(p.corps) then p.corps:Remove() end
end

--- Le mirage refait la pose du lanceur (sequence, cycle, parametres de pose), a sa place autour de la cible.
local function Synchro(p, ply, pos, ang)
    local e = p.corps
    if not IsValid(e) then return end
    e:SetPos(pos)
    e:SetAngles(ang)
    local seq = ply:GetSequence()
    if e:GetSequence() ~= seq then e:ResetSequence(seq) end
    e:SetCycle(ply:GetCycle())
    e:SetPlaybackRate(0)
    for i = 0, ply:GetNumPoseParameters() - 1 do
        local mn, mx = ply:GetPoseParameterRange(i)
        if mn and mx then e:SetPoseParameter(ply:GetPoseParameterName(i), mn + (mx - mn) * ply:GetPoseParameter(i)) end
    end
    e:InvalidateBoneCache()
end

local function DessinerCopie(p)
    if not p or not IsValid(p.corps) then return end
    p.corps:DrawModel()
    if IsValid(p.tete) then
        p.tete:DrawModel()
        if ARK_DessinerCheveux then pcall(ARK_DessinerCheveux, p.tete) end
    end
end

local function DessinerJoueur(ply)
    ply:DrawModel()
    local h = ply.ARKHead
    if IsValid(h) then
        h:DrawModel()
        if ARK_DessinerCheveux then pcall(ARK_DessinerCheveux, h) end
    end
end

--- Passe lumineuse : le personnage devient une silhouette d'or (sans eclairage), `blend` 0..1.
local function Lumineux(dessin, arg, force, blend)
    if blend <= 0.01 then return end
    render.SuppressEngineLighting(true)
    render.MaterialOverride(MAT_BLANC)
    -- or sature (pas un blanc creme) : il doit se detacher du voile blanc-or de l'illusion
    render.SetColorModulation(1 * force, 0.7 * force, 0.22 * force)
    render.SetBlend(blend)
    dessin(arg)
    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)
    render.MaterialOverride()
    render.SuppressEngineLighting(false)
end

--- L'aureole du dieu derriere une silhouette (couronne et rayons a la tete, eclat au torse).
local function Aureole(centre, tete, t, a, graine)
    if a <= 0.01 then return end
    render.SetMaterial(MAT_COURONNE)
    render.DrawSprite(centre, 150, 190, Col(255, 205, 110, 120 * a))
    render.DrawSprite(tete, 70, 70, Col(255, 240, 200, 200 * a))
    render.SetMaterial(MAT_RAYONS)
    dirO:Set(EyePos()) dirO:Sub(tete) dirO:Normalize()
    render.DrawQuadEasy(tete - dirO * 6, dirO, 230, 230, Col(255, 200, 90, 190 * a), t * 25 + graine * 60)
end

local function TeteDe(e)
    local b = e:LookupBone("ValveBiped.Bip01_Head1")
    local m = b and e:GetBoneMatrix(b)
    return m and m:GetTranslation() or (e:GetPos() + Vector(0, 0, 64))
end

-- ── l'illusion (la cible seule) ──────────────────────────────────────────────────────────────────────────────
local V                    -- l'illusion en cours sur le joueur local

local function Son(chemin, vol, ton)
    if isstring(chemin) then LocalPlayer():EmitSound(chemin, 75, ton or 100, vol or 1, CHAN_AUTO) end
end

local function Finir()
    if not V then return end
    for _, p in ipairs(V.mirages or {}) do Retirer(p) end
    if V.boucle then V.boucle:Stop() end
    V = nil
end
M.Finir = Finir

local function Commencer(lanceur, t0, d1, niveau)
    Finir()
    local cfg = Cfg(niveau)
    V = { lanceur = lanceur, t0 = t0, d1 = d1, cfg = cfg, mirages = {}, angles = {} }
    local n = math.Clamp(math.floor(Num(cfg.mirages, 3)), 0, 6)
    local signe = math.random() < 0.5 and 1 or -1
    for i = 1, n do
        -- de part et d'autre, de plus en plus loin du vrai : 30°, -30°, 100°, -100°, 170°... (les deux premiers
        -- encadrent le vrai, dans le champ de la cible qui le regarde)
        local rang = math.floor((i + 1) / 2)
        local p = IsValid(lanceur) and Mirage(lanceur)
        -- liste sans trou : une copie ratee (ClientsideModel refuse) ne doit pas cacher les suivantes a ipairs
        if p then
            V.mirages[#V.mirages + 1] = p
            V.angles[#V.mirages] = signe * (i % 2 == 1 and 1 or -1) * (30 + 70 * (rang - 1)) + math.Rand(-8, 8)
        end
    end
    Son(cfg.son_lumiere, 0.9)
    timer.Simple(0.6, function()
        if not V or V.t0 ~= t0 or not isstring(cfg.son_soleil) then return end
        V.boucle = CreateSound(LocalPlayer(), cfg.son_soleil)
        if V.boucle then V.boucle:PlayEx(0.75, 100) end
    end)
end

--- Ou en est l'illusion : t (depuis le debut), phase A (illusion) ou B (desorientation), et les forces.
local function Etat(now)
    if not V then return end
    local t = now - V.t0
    -- pas de desorientation annoncee (refusee : immunite) : l'illusion s'eteint en 1 s apres l'etourdissement
    if not V.v0 and t > V.d1 + 0.4 then V.v0, V.d2 = V.t0 + V.d1, 1.0 end
    local E = { t = t }
    if not V.v0 or now < V.v0 then
        E.phase = "A"
        E.voile = Lisse((t - 0.12) / 1.0) * 0.93
        E.soleil = Lisse(t / 1.3)
        E.mirage = Lisse((t - 0.35) / 0.6)
        E.force = Lisse(t / 0.8)
    else
        local u = now - V.v0
        local k = u / math.max(V.d2, 0.1)
        E.phase = "B"
        E.u, E.k = u, k
        E.voile = 0.62 * (1 - Lisse(k / 0.6))
        E.soleil = 1 - Lisse(u / 1.6)
        E.mirage = 1 - Lisse((k - 0.75) / 0.25)
        E.force = 0.85 * (1 - Lisse(k))
    end
    return E
end

local function PosSoleil(E)
    local lp = LocalPlayer()
    local c = lp:GetPos()
    local L = V.lanceur
    local dir = IsValid(L) and (L:GetPos() - c) or lp:GetAimVector()
    dir.z = 0
    if dir:LengthSqr() < 1 then dir = lp:GetAimVector() dir.z = 0 end
    dir:Normalize()
    local montee = E.phase == "B" and (E.u or 0) * 420 or 0
    return c + dir * 1900 + Vector(0, 0, 560 + montee - (1 - E.soleil) * 120)
end

local function MettreMirages(E)
    local L = V.lanceur
    if not IsValid(L) then return end
    local c = LocalPlayer():GetPos()
    local o = L:GetPos() - c
    local oz = o.z
    o.z = 0
    local dist = math.max(o:Length(), 160)
    if o:LengthSqr() < 1 then o = Vector(1, 0, 0) end
    o:Normalize()
    local base = o:Angle().y
    local yawL = (L:GetRenderAngles() or L:GetAngles()).y
    for i, p in ipairs(V.mirages) do
        local a = V.angles[i] + 14 * sin(E.t * 0.7 + i * 1.9)
        local y = rad(base + a)
        local pos = Vector(c.x + cos(y) * dist, c.y + sin(y) * dist, c.z + oz)
        Synchro(p, L, pos, Angle(0, yawL + a, 0))
    end
end

local function DessinerIllusion(now)
    local E = Etat(now)
    if not E then return end
    if V.v0 and now >= V.v0 + V.d2 then Finir() return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then Finir() return end
    local L = V.lanceur
    MettreMirages(E)
    -- la lumiere avale le monde : un voile blanc-or sur tout ce qui est deja dessine, le ciel dore en haut
    if E.voile > 0.01 then
        cam.Start2D()
        local w, h = ScrW(), ScrH()
        surface.SetDrawColor(255, 246, 222, 255 * E.voile)
        surface.DrawRect(0, 0, w, h)
        if MAT_DEGRADE and not MAT_DEGRADE:IsError() then
            surface.SetMaterial(MAT_DEGRADE)
            surface.SetDrawColor(255, 186, 70, 235 * E.voile)
            surface.DrawTexturedRect(0, 0, w, h * 0.62)
        end
        cam.End2D()
    end
    -- l'illusion passe devant le monde efface : profondeur remise a zero (phase A seulement)
    if E.phase == "A" then render.ClearDepth() end
    Soleil(PosSoleil(E), 640 * (0.45 + 0.55 * E.soleil), E.t, E.soleil)
    -- la cible elle-meme, dans la lumiere (vue a la troisieme personne)
    if E.phase == "A" and lp:ShouldDrawLocalPlayer() then
        render.SetColorModulation(1.25, 1.12, 0.9)
        DessinerJoueur(lp)
        render.SetColorModulation(1, 1, 1)
    end
    -- Mangetsu et ses mirages : en A, de pures silhouettes d'or ; en B, des corps qui luisent (le vrai parmi eux)
    local tous = {}
    if IsValid(L) then tous[#tous + 1] = { vrai = true } end
    for _, p in ipairs(V.mirages) do tous[#tous + 1] = { p = p } end
    for i, f in ipairs(tous) do
        local ent = f.vrai and L or (f.p and f.p.corps)
        if IsValid(ent) then
            local tete = TeteDe(ent)
            local centre = ent:WorldSpaceCenter()
            Aureole(centre, tete, E.t, E.mirage * (E.phase == "A" and 1 or 0.55), i)
            if E.phase == "A" then
                if f.vrai then Lumineux(DessinerJoueur, L, 1.15, E.mirage) else Lumineux(DessinerCopie, f.p, 1.15, E.mirage) end
            else
                if not f.vrai then
                    render.SetBlend(E.mirage)
                    DessinerCopie(f.p)
                    render.SetBlend(1)
                end
                if f.vrai then Lumineux(DessinerJoueur, L, 1.5, 0.42 * E.mirage) else Lumineux(DessinerCopie, f.p, 1.5, 0.42 * E.mirage) end
            end
        end
    end
end

-- ── ce que voient les autres (et le lanceur) ─────────────────────────────────────────────────────────────────
local exterieurs = {}       -- [cible] = { lanceur, t0, d1, v0, d2 }

local function Yeux(ply)
    local h = ply.ARKHead
    if IsValid(h) then
        local id = h:LookupAttachment("eyes")
        if id and id > 0 then
            local a = h:GetAttachment(id)
            if a then return a.Pos, a.Ang:Right() end
        end
    end
    local b = ply:LookupBone("ValveBiped.Bip01_Head1")
    local m = b and ply:GetBoneMatrix(b)
    if not m then return ply:EyePos(), ply:GetRight() end
    local ang = ply:EyeAngles()
    return m:GetTranslation() + ang:Forward() * 4 + Vector(0, 0, 2.5), ang:Right()
end

local function DessinerExterieurs(now)
    local lp = LocalPlayer()
    for cible, X in pairs(exterieurs) do
        local fin = X.v0 and (X.v0 + X.d2) or (X.t0 + X.d1 + 0.5)
        if not IsValid(cible) or now > fin + 0.3 then exterieurs[cible] = nil
        else
            local t = now - X.t0
            local enA = t < X.d1
            local a = enA and Lisse(t / 0.4) or (1 - Lisse((now - (X.v0 or now)) / math.max(X.d2 or 1, 0.1)))
            local L = X.lanceur
            -- les yeux dores du lanceur et le trait de lumiere du regard
            if IsValid(L) and (L ~= lp or L:ShouldDrawLocalPlayer()) then
                local oeil, droite = Yeux(L)
                render.SetMaterial(MAT_COURONNE)
                local fl = 0.85 + 0.15 * sin(now * 30)
                for s = -1, 1, 2 do
                    render.DrawSprite(oeil + droite * (1.3 * s), 9 * fl, 9 * fl, Col(255, 214, 120, 255 * a))
                end
                render.DrawSprite(oeil, 34, 22, Col(255, 180, 70, 110 * a))
                if t < 0.9 and cible ~= lp then
                    local k = 1 - Lisse((t - 0.5) / 0.4)
                    render.SetMaterial(MAT_RUBAN)
                    render.DrawBeam(oeil, cible:EyePos(), 7, t * 3, t * 3 + 1, Col(255, 216, 140, 210 * k))
                end
            end
            -- un eclat de soleil sur la tete de la cible (pas chez la cible : elle est dans l'illusion)
            if cible ~= lp then
                local p = cible:EyePos() + Vector(0, 0, 14)
                render.SetMaterial(MAT_COURONNE)
                render.DrawSprite(p, 60 * a, 60 * a, Col(255, 200, 100, 170 * a))
                if enA then
                    MAT_SURFACE:SetVector("$color", Vector(1.35, 1.12, 0.62))
                    MAT_SURFACE:SetFloat("$alpha", a)
                    DessinerSphere(MAT_SURFACE, p + Vector(0, 0, 14), 7 * a, now * 40)
                    render.SetMaterial(MAT_RAYONS)
                    dirO:Set(EyePos()) dirO:Sub(p) dirO:Normalize()
                    render.DrawQuadEasy(p + Vector(0, 0, 14), dirO, 60 * a, 60 * a, Col(255, 220, 140, 200 * a), now * 30)
                end
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ArkMirage_Dessin", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU then return end
    local now = CurTime()
    if next(exterieurs) then DessinerExterieurs(now) end
    if V then DessinerIllusion(now) end
end)

-- la lumiere dans l'image : dore, surexpose, sans ombres ; en B l'image ondule et se dore de moins en moins
local PP = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0 }
hook.Add("RenderScreenspaceEffects", "ArkMirage_Ecran", function()
    if not V then return end
    local E = Etat(CurTime())
    if not E then return end
    local g = E.force
    if g <= 0.01 then return end
    PP["$pp_colour_addr"] = 0.09 * g
    PP["$pp_colour_addg"] = 0.05 * g
    PP["$pp_colour_brightness"] = 0.06 * g
    PP["$pp_colour_contrast"] = 1 - 0.22 * g
    PP["$pp_colour_colour"] = 1 - 0.3 * g
    DrawColorModify(PP)
    DrawBloom(0.62, 1.8 * g, 9, 9, 2, 1.2, 1, 0.85, 0.55)
    if E.phase == "B" and MAT_ONDULE and not MAT_ONDULE:IsError() then
        DrawMaterialOverlay("effects/water_warp01", 0.06 * g)
    end
end)

--- La vue : le champ de vision respire, l'horizon tangue ; en A elle se leve un peu vers le soleil.
--- Exportee pour les cameras qui tiennent deja la vue (banc de tournage) ; sinon le crochet CalcView l'applique
--- sur la vue de jeu d'Arkaia (ARK_GetArkCameraTPSView), comme la Chute de l'Esprit des Yamanaka.
function M.Distordre(vue)
    if not V then return vue end
    local E = Etat(CurTime())
    if not E then return vue end
    local g = E.force
    if g <= 0.01 then return vue end
    vue.fov = (vue.fov or 75) + 13 * g * sin(E.t * 1.25)
    vue.angles = vue.angles or Angle()
    vue.angles.r = vue.angles.r + 5 * g * sin(E.t * 0.8)
    if E.phase == "A" then vue.angles.p = vue.angles.p - 7 * Lisse(E.t / 1.2) end
    return vue
end

local vueJeu = { origin = Vector(), angles = Angle(), fov = 75 }
hook.Add("CalcView", "ArkMirage_Vue", function(ply, origin, angles, fov)
    if not V or ply ~= LocalPlayer() or not IsValid(ply) or not ply:Alive() then return end
    local base = ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(ply, angles, fov)
    vueJeu.origin:Set(base and base.origin or origin)
    vueJeu.angles:Set(base and base.angles or angles)
    vueJeu.fov = base and base.fov or fov
    vueJeu.drawviewer = base and true or nil
    return M.Distordre(vueJeu)
end)

-- la visee derive pendant la desorientation (chemin predit, comme un recul d'arme)
hook.Add("CreateMove", "ArkMirage_Visee", function(cmd)
    if not V then return end
    local E = Etat(CurTime())
    if not E or E.phase ~= "B" then return end
    local derive = Num(V.cfg and V.cfg.vertige_derive_visee, 22)
    if derive <= 0 then return end
    local ang = cmd:GetViewAngles()
    ang.y = ang.y + derive * E.force * sin(E.t * 1.1) * FrameTime()
    ang.p = math.Clamp(ang.p + derive * 0.35 * E.force * sin(E.t * 1.7 + 1) * FrameTime(), -89, 89)
    cmd:SetViewAngles(ang)
end)

-- ── reseau ───────────────────────────────────────────────────────────────────────────────────────────────────
net.Receive("ArkMirage", function()
    local cible, lanceur = net.ReadEntity(), net.ReadEntity()
    local t0, d1 = net.ReadFloat(), net.ReadFloat()
    local niveau = Clamp(net.ReadUInt(3), 1, 5)
    if not IsValid(cible) then return end
    exterieurs[cible] = { lanceur = lanceur, t0 = t0, d1 = d1 }
    if cible == LocalPlayer() then Commencer(lanceur, t0, d1, niveau) end
end)

net.Receive("ArkMirageVertige", function()
    local cible, lanceur = net.ReadEntity(), net.ReadEntity()
    local t0, d2 = net.ReadFloat(), net.ReadFloat()
    local niveau = Clamp(net.ReadUInt(3), 1, 5)
    if not IsValid(cible) then return end
    local X = exterieurs[cible]
    if X then X.v0, X.d2 = t0, d2 end
    if cible == LocalPlayer() then
        if not V then Commencer(lanceur, t0 - 0.01, 0.01, niveau) end
        V.v0, V.d2 = t0, d2
        if V.boucle then V.boucle:FadeOut(1.2) end
        Son(V.cfg and V.cfg.son_eveil, 0.85)
    end
end)

net.Receive("ArkMirageFin", function()
    local cible = net.ReadEntity()
    exterieurs[cible] = nil
    if cible == LocalPlayer() then Finir() end
end)

-- filets : mort du joueur local, rechargement a chaud
hook.Add("Think", "ArkMirage_Filet", function()
    if not V then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then Finir() return end
    if V.v0 and CurTime() > V.v0 + V.d2 + 0.5 then Finir() end
end)
if V then Finir() end
hook.Add("ShutDown", "ArkMirage_Arret", Finir)

