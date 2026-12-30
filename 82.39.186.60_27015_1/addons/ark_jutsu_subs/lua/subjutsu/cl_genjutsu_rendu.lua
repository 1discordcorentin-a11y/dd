-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_genjutsu_rendu.lua
-- GENJUTSU (sub_genjutsu), RENDU DE LA VISION chez la cible et chez le lanceur. Appele par cl_sub_genjutsu.lua, qui tient l'etat et les
-- crochets. Etat `s` : source (l'autre joueur de l'illusion), cible (le joueur local), nom (la vision), debut, duree (infinie tant que
-- l'illusion tient), levee (instant ou elle commence a se lever), avant / droite / origine (repere fixe du monde
-- illusoire), sol (hauteur de son sol), leger (petit PC).
--
-- Une image : l'ecran est copie, les deux corps sont redessines en rouge et vert (le masque), puis le shader de la vision
-- peint tout sauf eux. Le front qui avance sur les murs se lit dans la profondeur de la scene ; une fois la vision
-- installee, le monde reel n'apparait plus.

if not CLIENT then return end

local G = ARK_GENJUTSU
G.Rendu = G.Rendu or {}
local R = G.Rendu

local IsValid, CurTime, FrameNumber, ScrW, ScrH = IsValid, CurTime, FrameNumber, ScrW, ScrH
local EyePos, EyeAngles = EyePos, EyeAngles
local sin, cos, abs, sqrt, rad, min, max = math.sin, math.cos, math.abs, math.sqrt, math.rad, math.min, math.max
local Clamp = math.Clamp

local INSTALLEE = 6.85      -- secondes : plus rien du monde reel a l'ecran
R.INSTALLEE = INSTALLEE

local DOSSIER = "slayn/arkaia/arkaia_genjutsu/"
-- shader, texture, couleur de la lumiere qui court sur les murs a l'arrivee
local VISIONS = {
    firmament = {shader = "astral", texture = "champs", 115, 54, 255},
    uchiha = {shader = "oeilb", texture = "ciel_uchiha", 255, 16, 24},
    mugen = {shader = "mugen", texture = "limbes", 155, 46, 255},
    yamanaka = {shader = "yamanaka", texture = "champs", 255, 118, 184},
    hozuki = {shader = "hozuki", texture = "champs", 18, 204, 254},
    chinoike = {shader = "chinoike", texture = "champs", 255, 8, 36},
    aburame = {shader = "aburame", texture = "champs", 255, 157, 48},
}

local function Doux(x)
    x = x < 0 and 0 or x > 1 and 1 or x
    return x * x * (3 - 2 * x)
end

--- 1 tant que l'illusion tient, puis 1 -> 0 pendant qu'elle se leve.
local function Reste(s, t) return min(1, (s.duree - t) / G.RETRAIT) end
R.Reste = Reste

-- ── Materiaux, faits a la premiere vision de chaque clan ────────────────────────────────────────────────────────────

local scenes, masque, nettete = {}, nil, nil

local function Scene(nom)
    local m = scenes[nom]
    if m ~= nil then return m end
    local v = VISIONS[nom]
    local ps = "ark_gen" .. v.shader .. "_ps30"
    scenes[nom] = false
    if not file.Exists("shaders/fxc/" .. ps .. ".vcs", "GAME") or not file.Exists("shaders/fxc/ark_genreve_vs30.vcs", "GAME") then
        return false
    end
    local params = {
        ["$pixshader"] = ps, ["$vertexshader"] = "ark_genreve_vs30",
        ["$basetexture"] = "_rt_FullFrameFB", ["$texture1"] = "_rt_FullFrameFB1",
        ["$texture2"] = DOSSIER .. v.texture, ["$texture3"] = "_rt_ResolvedFullFrameDepth",
        ["$linearread_basetexture"] = "1", ["$linearread_texture1"] = "1",
        ["$linearread_texture2"] = "1", ["$linearread_texture3"] = "1",
        ["$linearwrite"] = "1", ["$ignorez"] = "1", ["$cull"] = "0", ["$depthtest"] = "0",
    }
    for i = 0, 3 do
        for _, k in ipairs({"x", "y", "z", "w"}) do params["$c" .. i .. "_" .. k] = "0" end
    end
    m = CreateMaterial("ark_genjutsu_" .. v.shader, "screenspace_general", params)
    masque = masque or CreateMaterial("ark_genjutsu_masque", "VertexLitGeneric", {["$basetexture"] = "vgui/white"})
    if not m or m:IsError() or masque:IsError() then return false end
    m:SetTexture("$basetexture", render.GetScreenEffectTexture(0))
    m:SetTexture("$texture1", render.GetScreenEffectTexture(1))
    scenes[nom] = m
    return m
end

local CLES = {}
for i = 0, 3 do CLES[i] = {"$c" .. i .. "_x", "$c" .. i .. "_y", "$c" .. i .. "_z", "$c" .. i .. "_w"} end
local function Registre(m, i, x, y, z, w)
    local c = CLES[i]
    m:SetFloat(c[1], x) m:SetFloat(c[2], y) m:SetFloat(c[3], z) m:SetFloat(c[4], w)
end

local COIN = Vector()
local function Coin(x, y, u, v)
    COIN:SetUnpacked(x, y, 0)
    mesh.Position(COIN) mesh.TexCoord(0, u, v) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
end
local function PleinEcran(m, w, h)
    local x, y, a, b = 1 + 8 / w, 1 + 8 / h, -4 / w, -4 / h
    render.SetMaterial(m)
    mesh.Begin(MATERIAL_QUADS, 1)
    Coin(-x, -y, a, 1 - b) Coin(x, -y, 1 - a, 1 - b) Coin(x, y, 1 - a, b) Coin(-x, y, a, b)
    mesh.End()
end

-- ── Le masque : le joueur local en vert, l'autre en rouge ───────────────────────────────────────────────────────────────

-- Corps d'animation joues a la place du joueur (signes, kits) : c'est eux que l'on voit.
local CORPS = {"ARK_MUDRAS_NV2", "ARK_ERMITE", "ARK_KUCHI", "ARK_MINATO", "ARK_SAIKEN", "ARK_BUKIJUTSU", "ARK_TRAME"}
local function CorpsJoue(p)
    for i = 1, #CORPS do
        local K = _G[CORPS[i]]
        local f = K and K.CorpsVisible
        local c = f and f(p)
        if IsValid(c) then return c end
    end
end

local function Teinter(r, g)
    render.MaterialOverride(masque)
    render.SuppressEngineLighting(true)
    render.SetBlend(1)
    render.SetColorModulation(1, 1, 1)
    for i = 0, 5 do render.SetModelLighting(i, r, g, 0) end
end

local function Arme(w)
    if w.DrawWorldModel then w:DrawWorldModel() else w:DrawModel() end
end

local function Corps(p, r, g)
    if not IsValid(p) or p:IsDormant() or p:GetNoDraw() then return end
    -- Invisible par une technique : rien ne le trahit, meme ici.
    if ARK_IsPlayerInvisible and p ~= LocalPlayer() and ARK_IsPlayerInvisible(p) then return end
    local tete, arme = p.ARKHead, p:GetActiveWeapon()
    -- Les pieces d'abord, le corps a la fin : les effets dessines avec lui peuvent changer la matiere en cours.
    if IsValid(tete) and not tete:GetNoDraw() and not p:GetNWBool("Ark_HideHead", false) then
        Teinter(r, g)
        tete:DrawModel()
        if ARK_DessinerCheveux then ARK_DessinerCheveux(tete) end
    end
    if IsValid(arme) and not arme:GetNoDraw() then
        Teinter(r, g)
        pcall(Arme, arme)
    end
    local enfants = p:GetChildren()
    for i = 1, #enfants do
        local e = enfants[i]
        if e ~= tete and e ~= arme and IsValid(e) and not e:GetNoDraw() and (e:GetModel() or "") ~= "" then
            Teinter(r, g)
            e:DrawModel()
        end
    end
    local joue = CorpsJoue(p)
    if joue then
        Teinter(r, g)
        joue:DrawModel()
    end
    Teinter(r, g)
    p:DrawModel()
end

local function Masque(s)
    -- 21/12 (Toshi : « en genjutsu, accessoires et épées sont invisibles, on voit à travers les persos ») : les cosmetiques
    -- (accessoires, armes de dos, tenues) ne se dessinent qu'une fois par vue (ARK_UneFoisParVue), et la vue principale les
    -- avait deja poses. Redessines ici sans vue neuve, ils manquaient au masque : la vision les peignait par-dessus. Comme la
    -- radiographie du Byakugan, ce passage ouvre une vue neuve.
    if ARK_DESSIN and ARK_DESSIN.NouvelleVue then ARK_DESSIN.NouvelleVue() end
    render.DepthRange(0, 0.99995)
    if s.cible:ShouldDrawLocalPlayer() then Corps(s.cible, 0, 1) end
    Corps(s.source, 1, 0)
end

local function PoserStencil(ecrire, reference, compare)
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(ecrire and 64 or 0)
    render.SetStencilTestMask(64)
    render.SetStencilReferenceValue(reference)
    render.SetStencilCompareFunction(compare)
    render.SetStencilPassOperation(ecrire and STENCIL_REPLACE or STENCIL_KEEP)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
end
local function RendreStencil()
    render.SetStencilEnable(false)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(0)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_KEEP)
end

-- ── Petit PC : la vision en demi-resolution, les deux corps d'origine reposes nets par-dessus ───────────────────────

local function Cible2D(nom, w, h)
    return GetRenderTargetEx("ark_genjutsu_" .. nom .. "_" .. w .. "x" .. h, w, h, RT_SIZE_NO_CHANGE,
        MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_BGRA8888)
end

local function DemiEcran(m, w, h)
    local lw, lh = math.floor(w / 2), math.floor(h / 2)
    local rt = Cible2D("demi", lw, lh)
    render.PushRenderTarget(rt)
    PleinEcran(m, lw, lh)
    render.PopRenderTarget()
    render.DrawTextureToScreen(rt)
    nettete = nettete or CreateMaterial("ark_genjutsu_net", "UnlitGeneric", {["$basetexture"] = "_rt_FullFrameFB",
        ["$translucent"] = "1", ["$vertexalpha"] = "1", ["$vertexcolor"] = "1", ["$ignorez"] = "1"})
    nettete:SetTexture("$basetexture", render.GetScreenEffectTexture(0))
    PoserStencil(false, 64, STENCIL_EQUAL)
    cam.Start2D()
    surface.SetMaterial(nettete)
    surface.SetDrawColor(255, 255, 255, 150)
    surface.DrawTexturedRect(0, 0, w, h)
    cam.End2D()
    RendreStencil()
end

-- ── La vision propre, gardee avant les reflets du soleil et ce que d'autres dessinent apres elle ────────────────────

local propre, image, qui, large, haut

local function Garder(s, t, ang)
    if t < 0.24 or s.duree - t < 0.48 then return end
    if t < INSTALLEE or s.levee then
        -- Monde reel encore visible : seulement si l'on regarde le ciel ou le soleil.
        local av = ang:Forward()
        local soleil = util.GetSunInfo()
        if av.z < 0.40 and not (soleil and soleil.direction and av:Dot(soleil.direction) > 0.23) then return end
    end
    local w, h = ScrW(), ScrH()
    if not propre or large ~= w or haut ~= h then
        large, haut = w, h
        propre = Cible2D("propre", w, h)
    end
    if not propre then return end
    render.CopyRenderTargetToTexture(propre)
    image, qui = FrameNumber(), s
end

--- Repose l'image gardee, avant les mains et l'interface.
function R.Reposer(s)
    if not image or image ~= FrameNumber() or s ~= qui or large ~= ScrW() or haut ~= ScrH() then return end
    local rt = render.GetRenderTarget()
    if rt and (rt:Width() ~= large or rt:Height() ~= haut) then return end
    image, qui = nil, nil
    cam.Start2D()
    render.DrawTextureToScreen(propre)
    cam.End2D()
end

-- ── Une image de la vision ──────────────────────────────────────────────────────────────────────────────────────────

--- Le sol du monde illusoire suit les pieds de la cible : une marche, une pente, et l'eau reste sous elle. Pas pendant
--- l'arrivee (le front court sur les vrais murs), ni en plein saut.
local function SuivreLeSol(s, t)
    if t < INSTALLEE or s.levee or not s.cible:IsOnGround() then return end
    local z = s.cible:GetPos().z
    s.origine.z = z + (s.origine.z - z) * math.exp(-10 * min(RealFrameTime(), 0.1))
    s.sol.z = s.origine.z + 0.8
end

local function Composer(s, t)
    local m = Scene(s.nom)
    local w, h = ScrW(), ScrH()
    if not m then
        -- Contenu du Workshop pas a jour chez ce joueur : un voile sombre, plutot que rien.
        cam.Start2D()
        surface.SetDrawColor(14, 6, 26, 238 * Doux(t / 2) * Doux(Reste(s, t)))
        surface.DrawRect(0, 0, w, h)
        cam.End2D()
        return
    end
    SuivreLeSol(s, t)
    local oeil, ang = EyePos(), EyeAngles()
    local avant = ang:Forward()
    local sol = s.sol
    local cible, source = s.cible:GetPos() - sol, s.source:GetPos() - sol
    local p = oeil - sol
    m:SetTexture("$texture3", render.GetResolvedFullFrameDepth())
    -- Tangente de la demi-ouverture verticale, lue sur l'ecran : elle suit tous les zooms.
    local focale = (oeil + avant * 200 + ang:Up() * 50):ToScreen()
    local demi = Clamp(0.125 * h / max(0.01, abs(h * 0.5 - focale.y)), 0.08, 4)
    s.ouverture = demi
    Registre(m, 0, t, Reste(s, t), w / h, demi)
    -- La hauteur du dessin et le dosage (1) partagent un nombre.
    Registre(m, 1, rad(ang.p), math.atan2(avant:Dot(s.droite), avant:Dot(s.avant)), rad(ang.r),
        (s.leger and math.floor(h / 2) or h) + 0.5)
    Registre(m, 2, p:Dot(s.avant), p:Dot(s.droite), p.z, max(1, cible:Distance(source)))
    -- Les rides et les reflets suivent les deux corps.
    Registre(m, 3, cible:Dot(s.avant), cible:Dot(s.droite), source:Dot(s.avant), source:Dot(s.droite))

    render.UpdateScreenEffectTexture(0)
    render.Clear(0, 0, 0, 255, false, true)
    PoserStencil(true, 64, STENCIL_ALWAYS)
    local ok, err = pcall(Masque, s)
    RendreStencil()
    render.DepthRange(0, 1)
    render.SuppressEngineLighting(false)
    render.MaterialOverride()
    render.SetBlend(1)
    if not ok then
        render.DrawTextureToScreen(render.GetScreenEffectTexture(0))
        error(err, 0)
    end
    render.UpdateScreenEffectTexture(1)
    if s.leger then DemiEcran(m, w, h) else PleinEcran(m, w, h) end

    if G.Faune.Existe(s.nom) then
        -- Derriere les deux corps, devant tout le reste.
        PoserStencil(false, 0, STENCIL_EQUAL)
        render.OverrideDepthEnable(true, false)
        render.DepthRange(0, 0.01)
        local okF, errF = pcall(G.Faune.Dessiner, s, t)
        render.DepthRange(0, 1)
        render.OverrideDepthEnable(false, false)
        RendreStencil()
        if not okF then error(errF, 0) end
    end
    Garder(s, t, ang)
end

-- ── Lumieres posees sur les vrais murs pendant l'arrivee et le depart ───────────────────────────────────────────────

local Z = Vector(0, 0, 1)

local function Tracer(s, a, b)
    return util.TraceLine({start = a, endpos = b, mask = MASK_SOLID, filter = {s.source, s.cible}})
end

local function Secteurs(s)
    local o = s.origine + Z * 18
    s.secteurs = {}
    for i = 0, 11 do
        local a = (i + 0.28) * math.pi / 6
        local n = Vector(cos(a), sin(a), 0)
        local tr = Tracer(s, o, o + n * 945)
        s.secteurs[i] = {dir = n, limite = max(1, o:Distance(tr.HitPos) - 1),
            mur = tr.Hit and not tr.StartSolid and not tr.HitSky and abs(tr.HitNormal.z) < 0.65}
    end
end

-- Forme du front, propre a chaque vision : rayon et force du secteur `i`.
local FRONTS = {
    uchiha = function(base, x, i, face) return (184 * x + 22 * x * x) * (1 + 0.11 * face + 0.065 * cos(i * 5)), 0.82 + 0.17 * cos(i * 11) end,
    chinoike = function(base, x, i) return base * (1.05 + 0.43 * sin(i * 7.7)), 0.6 + 0.4 * sin(i * 23 + x * 3) end,
    mugen = function(base, x, i, face) return base * (0.53 + 1.12 * abs(face)), 0.38 + 0.62 * abs(face) end,
    hozuki = function(base, x, i, face, cote, limite) return limite + 4, 0.6 end,
    aburame = function(base, x, i) return base * (0.97 + 0.54 * cos(i * 27.5)), 0.55 + 0.45 * sin(i * 7 + x * 4) end,
    yamanaka = function(base, x, i, face, cote) return base * (0.86 + 0.44 * cos(5 * math.atan2(cote, face) + 1.85)), 1 end,
}

local function Lumieres(s, t)
    if s.leger then return end
    local uchiha = s.nom == "uchiha"
    local fin = uchiha and 4.88 or 3
    local x, force = t, 1
    if s.levee then
        local u = Clamp((t - s.levee) / G.RETRAIT, 0, 1)
        x = fin * (1 - u)
        force = 0.64 * Doux(u / 0.2) * Doux((1 - u) / 0.14) * Doux(s.levee / 1.2)
    elseif t >= fin then
        return
    end
    local poids
    if uchiha then poids = 0.68 * force * Doux(x / 0.62) * (1 - Doux((x - 3.52) / 1.30)) * Doux((s.duree - x) / G.RETRAIT)
    else poids = force * Doux(x / 0.32) * (1 - Doux((x - 2.22) / 0.78)) end
    if poids < 0.01 then return end
    if not s.secteurs then Secteurs(s) end
    local base, front, v = 318 * x + 14 * x * x, FRONTS[s.nom], VISIONS[s.nom]
    for i = 0, 11 do
        local q = s.secteurs[i]
        local n, d = q.dir, q.limite
        local r, part = base, 1
        if front then r, part = front(base, x, i, n:Dot(s.avant), n:Dot(s.droite), d) end
        local p = s.sol + n * min(d, r)
        local tr
        if r > d and q.mur then
            -- Hauteur atteinte sur le mur : inverse de la distance du shader, sqrt(d^2 + (1.76 z)^2) + 0.68 z.
            local k = 1.76 ^ 2 - 0.68 ^ 2
            local z = s.nom == "hozuki" and 56 * x + 14 * x * x or (sqrt((1.76 * r) ^ 2 - k * d * d) - 0.68 * r) / k
            local ici = p + Z * z
            tr = Tracer(s, ici - n * 18, ici + n * 26)
        elseif r <= d then
            tr = Tracer(s, p + Z * 24, p - Z * 62)
        end
        local eclat = poids * part * (r > d and 0.54 or 0.24)
        if tr and tr.Hit and not tr.StartSolid and not tr.HitSky and eclat >= 0.008 then
            local l = DynamicLight(25623 + i)
            if l then
                l.nomodel = uchiha
                l.pos = tr.HitPos + tr.HitNormal * 16
                l.r, l.g, l.b = v[1], v[2], v[3]
                l.brightness = eclat * 2.15
                l.size = 137
                l.decay = 548
                l.dietime = CurTime() + 0.12
            end
        end
    end
end

-- ── Entrees ─────────────────────────────────────────────────────────────────────────────────────────────────────────

local occupe = false
--- Rend false et l'erreur quand l'image n'a pas pu se faire.
function R.Dessiner(s, t)
    if occupe then return true end
    local rt = render.GetRenderTarget()
    -- Miroirs, portraits, passe de profondeur : pas l'ecran du joueur.
    if rt and (rt == render.GetResolvedFullFrameDepth() or rt:Width() ~= ScrW() or rt:Height() ~= ScrH()) then return true end
    occupe = true
    local ok, err = pcall(Lumieres, s, t)
    if ok then ok, err = pcall(Composer, s, t) end
    occupe = false
    return ok, err
end

--- Le monde reel est-il encore (ou de nouveau) a l'ecran ? Le shader lit alors sa profondeur.
function R.LitLaProfondeur(s, t)
    return t < INSTALLEE or s.duree - t < G.RETRAIT + 0.1
end

--- Le front a-t-il recouvert ce point ? Un autre joueur disparait quand le front l'atteint, et revient avec le mur
--- derriere lui (du plus loin au plus proche).
function R.Recouvert(s, t, pos)
    local d = s.origine:Distance(pos)
    if s.levee and Reste(s, t) <= 0.26 + 0.64 * min(1, d / 1090) then return false end
    if d > 720 then d = 720 + 320 * (1 - math.exp(-(d - 720) * 0.00312)) end
    if s.nom == "uchiha" then return 184 * t + 22 * t * t > d end
    return 230 * t + 14 * t * t > d
end

