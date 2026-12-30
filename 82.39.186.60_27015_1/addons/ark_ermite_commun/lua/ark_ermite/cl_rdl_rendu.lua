-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/ark_ermite/cl_rdl_rendu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

RDL = RDL or {}
local suivis = RDL.suivis or {}
RDL.suivis = suivis

local cv_qualite = CreateClientConVar("ark_ermite_lueur_qualite", "2", true, false, "Rendu des auras : 0 PCF seul, 1 coque, 2 coque + lueur", 0, 2)
local MAX_AURAS = 6
local DIST_COQUE = 1200 ^ 2
local DIST_LUEUR = 600 ^ 2
local MAX_LUEUR = 2
local MAT = "slayn/arkaia/arkaia_ermite_01/rdl/"

RDL.DEFAUT = {
    rim = { couleur = Vector(0.45, 1.0, 0.85), boost = 3.0, exposant = 2.0 },
    bruit = { couleur = Vector(0.25, 0.9, 0.7), alpha = 0.35, echelle = 2.0, vitesse = 0.6 },
    lueur = { intensite = 1.0, serre = 0.5, moyen = 0.5, large = 0.8, seuil = true, coque = 1.0 },
}

local pret, hs = nil, false
local matRim, matBruit, matCopie
local rtPlein, rt2, rtA, rtB, rtB2, rtC, rtC2
local m2, mA, mB, mB2, mC, mC2
local largeur, hauteur

local function Preparer()
    if pret ~= nil and largeur == ScrW() and hauteur == ScrH() then return pret end
    largeur, hauteur = ScrW(), ScrH()
    if render.GetDXLevel() < 90 then pret = false return false end
    local ok = pcall(function()
        matRim = CreateMaterial("rdl_coque_rim", "VertexLitGeneric", {
            ["$basetexture"] = "tools/toolsblack", ["$bumpmap"] = MAT .. "rdl_plat_n",
            ["$phong"] = 1, ["$phongboost"] = 0, ["$phongexponent"] = 1, ["$phongfresnelranges"] = "[0 0.5 1]",
            ["$rimlight"] = 1, ["$rimlightexponent"] = 2, ["$rimlightboost"] = 3,
            ["$additive"] = 1, ["$model"] = 1,
        })
        matBruit = CreateMaterial("rdl_coque_bruit", "UnlitGeneric", {
            ["$basetexture"] = MAT .. "rdl_bruit", ["$additive"] = 1, ["$model"] = 1,
        })
        local fl = bit.bor(4, 8, 32768)
        local suf = largeur .. "x" .. hauteur
        rtPlein = GetRenderTargetEx("rdl_lueur_plein", largeur, hauteur, RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_SEPARATE, fl, 0, IMAGE_FORMAT_RGBA8888)
        local function Rt(nom, div)
            return GetRenderTargetEx("rdl_lueur_" .. nom .. suf, math.ceil(largeur / div), math.ceil(hauteur / div),
                RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, fl, 0, IMAGE_FORMAT_RGBA8888)
        end
        rt2, rtA, rtB, rtB2, rtC, rtC2 = Rt("2", 2), Rt("a", 4), Rt("b", 8), Rt("b2", 8), Rt("c", 16), Rt("c2", 16)
        local function Mat(nom, rt, add)
            return CreateMaterial("rdl_lueur_m" .. nom .. suf, "UnlitGeneric", {
                ["$basetexture"] = rt:GetName(), ["$additive"] = add and 1 or 0, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
                ["$ignorez"] = 1, ["$nofog"] = 1,
            })
        end
        matCopie = Mat("p", rtPlein, false)
        m2, mA, mB, mB2, mC, mC2 = Mat("2", rt2, true), Mat("a", rtA, true), Mat("b", rtB, true), Mat("b2", rtB2, true), Mat("c", rtC, true), Mat("c2", rtC2, true)
    end)
    pret = ok and rtPlein ~= nil
    return pret
end

function RDL.Prechauffer()
    if cv_qualite:GetInt() >= 1 then Preparer() end
end

local mtx, vEch, vDec = Matrix(), Vector(1, 1, 1), Vector(0, 0, 0)
local function Coque(s, mult)
    local c, r = s.corps, s.r
    local rc = r.rim.couleur
    local rr, rg, rb = rc.x * mult, rc.y * mult, rc.z * mult

    local pu = r.rim.pulse
    matRim:SetFloat("$rimlightboost", pu and r.rim.boost * (pu[1] + (pu[2] - pu[1]) * (0.5 + 0.5 * math.cos(6.2832 * pu[3] * (CurTime() - 0.5)))) or r.rim.boost)
    matRim:SetFloat("$rimlightexponent", r.rim.exposant)
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(rr, rg, rb)
    for i = 0, 5 do render.SetModelLighting(i, rr, rg, rb) end
    render.MaterialOverride(matRim)
    c:DrawModel()
    render.SuppressEngineLighting(false)
    local b = r.bruit
    if b.alpha > 0 then
        mtx:Identity()
        vEch.x, vEch.y = b.echelle, b.echelle
        mtx:Scale(vEch)
        vDec.y = -(CurTime() * b.vitesse) % 1
        mtx:SetTranslation(vDec)
        matBruit:SetMatrix("$basetexturetransform", mtx)
        render.MaterialOverride(matBruit)
        render.SetColorModulation(b.couleur.x * mult, b.couleur.y * mult, b.couleur.z * mult)
        render.SetBlend(b.alpha)
        c:DrawModel()
        render.SetBlend(1)
        render.SetColorModulation(1, 1, 1)
    end
    render.MaterialOverride(nil)
end

local function Reduire(src, dst, seuil)
    render.PushRenderTarget(dst)
    cam.Start2D()
    render.Clear(0, 0, 0, 0)
    surface.SetMaterial(src) surface.SetDrawColor(255, 255, 255, 255)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
    surface.DrawTexturedRect(0, 0, dst:Width(), dst:Height())
    if seuil then
        render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
        surface.DrawTexturedRect(0, 0, dst:Width(), dst:Height())
    end
    render.OverrideBlend(false)
    cam.End2D()
    render.PopRenderTarget()
end
local function Flou(rt, mat, tmp, mtmp)
    render.PushRenderTarget(tmp)
    cam.Start2D()
    render.Clear(0, 0, 0, 0)
    surface.SetMaterial(mat) surface.SetDrawColor(136, 136, 136, 255)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
    local w, h = tmp:Width(), tmp:Height()
    for dx = -1, 1, 2 do for dy = -1, 1, 2 do surface.DrawTexturedRect(dx, dy, w, h) end end
    render.OverrideBlend(false)
    cam.End2D()
    render.PopRenderTarget()
    Reduire(mtmp, rt, false)
end
local function Passe(m, f)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
    while f > 0.004 do
        local v = 255 * math.min(f, 1) ^ (1 / 2.2)
        surface.SetMaterial(m) surface.SetDrawColor(v, v, v, 255)
        surface.DrawTexturedRect(0, 0, largeur, hauteur)
        f = f - 1
    end
    render.OverrideBlend(false)
end

local actifs, dist = {}, {}
local function ParDistance(a, b) return dist[a] < dist[b] end
local cout_total, cout_n = 0, 0

local function Visible(s)
    if s.pos then return true end
    local c = s.corps
    if not IsValid(c) or c:GetNoDraw() or c:IsDormant() then return false end
    if c == LocalPlayer() and not c:ShouldDrawLocalPlayer() then return false end
    return true
end

local function Dessiner(depth, sky, sky3d)
    if depth or sky or sky3d or hs then return end
    local q = cv_qualite:GetInt()
    if q <= 0 then return end
    local t0 = SysTime()
    if not Preparer() then return end
    local eye = EyePos()
    local n = 0
    for _, s in pairs(suivis) do
        if Visible(s) then
            local d = (s.pos or s.corps:GetPos()):DistToSqr(eye)
            if d < DIST_COQUE then n = n + 1 actifs[n] = s dist[s] = d end
        end
    end
    for i = n + 1, #actifs do actifs[i] = nil end
    if n == 0 then return end
    if n > MAX_AURAS then
        table.sort(actifs, ParDistance)
        for i = MAX_AURAS + 1, n do actifs[i] = nil end
        n = MAX_AURAS
    end
    for i = 1, n do if actifs[i].corps then Coque(actifs[i], 1) end end
    if n > 1 and n <= MAX_AURAS then table.sort(actifs, ParDistance) end
    local nl = 0
    for i = 1, math.min(n, MAX_LUEUR) do if dist[actifs[i]] < DIST_LUEUR then nl = i end end
    if q >= 2 and nl > 0 then
        render.PushRenderTarget(rtPlein)
        render.Clear(0, 0, 0, 0, true, true)

        render.OverrideColorWriteEnable(true, false)
        for i = 1, nl do if actifs[i].corps then actifs[i].corps:DrawModel() end end
        render.OverrideColorWriteEnable(false, false)
        if RDL.DEBUG then render.SetColorMaterial() render.DrawSphere(actifs[1].corps:GetPos() + Vector(0, 0, 90), 6, 8, 8, Color(255, 0, 0)) end
        for i = 1, nl do
            local s = actifs[i]
            if s.corps and s.r.lueur.coque > 0 then Coque(s, s.r.lueur.coque) end
            for _, p in ipairs(s.systemes) do
                if p:IsValid() then p:Render() end
            end
        end
        render.PopRenderTarget()
        local L = actifs[1].r.lueur
        render.PushFilterMin(TEXFILTER.LINEAR) render.PushFilterMag(TEXFILTER.LINEAR)
        Reduire(matCopie, rt2, false)
        Reduire(m2, rtA, L.seuil)
        Reduire(mA, rtB, false)
        Flou(rtB, mB, rtB2, mB2)
        Reduire(mB, rtC, false)
        Flou(rtC, mC, rtC2, mC2)
        cam.Start2D()
        local k = math.Clamp(L.intensite, 0, 4)
        Passe(mA, k * L.serre)
        Passe(mB, k * L.moyen)
        Passe(mC, k * L.large)
        if RDL.DEBUG then
            local w, h = largeur / 5, hauteur / 5
            surface.SetDrawColor(255, 255, 255, 255)
            render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
            surface.SetMaterial(matCopie) surface.DrawTexturedRect(0, hauteur - h, w, h)
            surface.SetMaterial(mA) surface.DrawTexturedRect(w + 8, hauteur - h, w, h)
            surface.SetMaterial(mB) surface.DrawTexturedRect(2 * (w + 8), hauteur - h, w, h)
            surface.SetMaterial(mC) surface.DrawTexturedRect(3 * (w + 8), hauteur - h, w, h)
            render.OverrideBlend(false)
        end
        cam.End2D()
        render.PopFilterMin() render.PopFilterMag()
    end
    cout_total = cout_total + (SysTime() - t0) cout_n = cout_n + 1
end

local function Proteger(...)
    local ok, err = pcall(Dessiner, ...)
    if not ok then
        hs = true
        render.MaterialOverride(nil) render.SuppressEngineLighting(false) render.SetBlend(1) render.SetColorModulation(1, 1, 1)
        ErrorNoHalt("[rdl] rendu desactive : " .. tostring(err) .. "\n")
    end
end

function RDL.Ajouter(cle, corps, systemes, reglages)
    suivis[cle] = { corps = corps, systemes = systemes or {}, r = reglages or RDL.DEFAUT }
    hook.Add("PostDrawTranslucentRenderables", "RDL_Rendu", Proteger)
end

function RDL.AjouterTouche(cle, pos, systemes, reglages, duree)
    suivis[cle] = { pos = pos, systemes = systemes or {}, r = reglages or RDL.DEFAUT }
    hook.Add("PostDrawTranslucentRenderables", "RDL_Rendu", Proteger)
    timer.Create("RDL_Touche_" .. tostring(cle), duree or 1, 1, function() if suivis[cle] and suivis[cle].pos == pos then RDL.Retirer(cle) end end)
end

function RDL.Suivre(cle, corps, p, reglages)
    local s = suivis[cle]
    if s and s.corps == corps and s.systemes[1] == p then return end
    RDL.Ajouter(cle, corps, { p }, reglages)
end
function RDL.Retirer(cle)
    if suivis[cle] then dist[suivis[cle]] = nil end
    suivis[cle] = nil
    if not next(suivis) then hook.Remove("PostDrawTranslucentRenderables", "RDL_Rendu") end
end
function RDL.Cout(remise)
    local m, n = cout_n > 0 and cout_total / cout_n * 1000 or 0, cout_n
    if remise then cout_total, cout_n = 0, 0 end
    return m, n
end

