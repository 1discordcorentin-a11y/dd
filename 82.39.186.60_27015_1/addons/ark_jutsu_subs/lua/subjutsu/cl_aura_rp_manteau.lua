-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_aura_rp_manteau.lua
-- Pression de chakra (sub_aura_rp) : l'enveloppe de chakra sur le corps. Repris du prototype de Toshi (Auras RP v35), 19/12/2026.
-- Aura RP v26. Le champ net suit le joueur. Le champ doux donne de la densité près du corps.
-- Le flux proche du visage reçoit la poussée après celui des pieds.
local A = ARK_AURA_RP
local M = {}
A.MANTEAU = M
local cos, sin, min, max, sqrt, pi, floor, abs, exp = math.cos, math.sin, math.min, math.max, math.sqrt, math.pi, math.floor, math.abs, math.exp
local Z = Vector(0, 0, 1)
local V1 = Vector()
local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local function H(i, k) local x = sin(i * 12.9898 + (k or 0) * 78.233) * 43758.5453 return x - floor(x) end

local M_CH, M_CORPS, M_COPIE, RT_DOUX, RT_SCENE, RT_CHAMP
local function Materiaux()
    if M_CH ~= nil then return M_CH end
    if not file.Exists("shaders/fxc/ark_aurarp_manteau_ps30.vcs", "GAME") then
        print("[Aura RP] shader ark_aurarp_manteau_ps30 absent : enveloppe non dessinée")
        M_CH = false
        return false
    end
    M_CH = CreateMaterial("ArkAuraRP_Manteau1", "screenspace_general", {
        ["$pixshader"] = "ark_aurarp_manteau_ps30", ["$vertexshader"] = "ark_aurarp_vs30",
        ["$basetexture"] = "_rt_FullFrameFB", ["$texture1"] = "_rt_FullFrameFB1",
        ["$texture2"] = "ark_aura_rp/bruit_aura", ["$texture3"] = "_rt_FullFrameFB1",
        ["$linearread_basetexture"] = "1", ["$linearread_texture1"] = "1", ["$linearread_texture2"] = "1", ["$linearread_texture3"] = "1",
        ["$linearwrite"] = "1", ["$ignorez"] = "1", ["$cull"] = "0", ["$depthtest"] = "0",
        ["$c0_x"] = "0", ["$c0_y"] = "0", ["$c0_z"] = "0", ["$c0_w"] = "0", ["$c1_x"] = "0", ["$c1_y"] = "0", ["$c1_z"] = "0", ["$c1_w"] = "0",
        ["$c2_x"] = "0", ["$c2_y"] = "0", ["$c2_z"] = "0", ["$c2_w"] = "0", ["$c3_x"] = "0", ["$c3_y"] = "0", ["$c3_z"] = "0", ["$c3_w"] = "0" })
    if not M_CH or M_CH:IsError() then M_CH = false print("[Aura RP] matériau de l'enveloppe en erreur") return false end
    M_CH:SetTexture("$basetexture", render.GetScreenEffectTexture(0))
    M_CH:SetTexture("$texture1", render.GetScreenEffectTexture(1))
    -- v19 : champ doux = champ net réduit au 1/4 puis flouté. Le flou (render.BlurRenderTarget) se sert des copies d'écran partagées :
    -- l'image du jeu et le champ net vont donc dans des cibles À NOUS (sinon l'image du jeu était écrasée = écran noir, banc v19a).
    local sw, sh = ScrW(), ScrH()
    RT_SCENE = GetRenderTargetEx("ArkAuraRP_Scene1", sw, sh, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 256 + 512, 0, IMAGE_FORMAT_RGBA8888)
    RT_CHAMP = GetRenderTargetEx("ArkAuraRP_Champ1", sw, sh, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 256 + 512, 0, IMAGE_FORMAT_RGBA8888)
    RT_DOUX = GetRenderTargetEx("ArkAuraRP_Doux2", math.max(math.floor(sw / 2), 16), math.max(math.floor(sh / 2), 16),   -- v24 : demi-résolution (plus de marches)
        RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 256 + 512, 0, IMAGE_FORMAT_RGBA8888)
    M_CH:SetTexture("$basetexture", RT_SCENE)
    M_CH:SetTexture("$texture1", RT_CHAMP)
    M_CH:SetTexture("$texture3", RT_DOUX)
    M.RT_DOUX = RT_DOUX                                      -- v20 : la passe de teinte s'en sert pour épargner l'enveloppe
    M_COPIE = CreateMaterial("ArkAuraRP_Copie2", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$ignorez"] = "1", ["$nofog"] = "1" })
    M_COPIE:SetTexture("$basetexture", RT_CHAMP)
    M_CORPS = CreateMaterial("ArkAuraRP_ChampCorps2", "VertexLitGeneric", { ["$basetexture"] = "vgui/white", ["$color"] = "[1 1 1]" })
    print("[Aura RP] enveloppe prête (ark_aurarp_manteau_ps30)")
    return M_CH
end

-- le corps réel (tenue longue comprise) dans le champ : rouge = vie (ambiance), vert = air (ambiance), bleu = facteur de face
-- (lumière directionnelle BLEUE venant de la caméra : 1 de face, 0 de biais)
local LUMC = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(0, 0, 1), dir = Vector(1, 0, 0) } }
local function CorpsDansChamp(ply, vie)
    LUMC[1].dir = (ply:WorldSpaceCenter() - EyePos()):GetNormalized()
    render.MaterialOverride(M_CORPS)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    render.SuppressEngineLighting(true)
    for i = 0, 5 do render.SetModelLighting(i, vie, 60 / 255, 0) end
    render.SetLocalModelLights(LUMC)
    render.DepthRange(0, 0.99995)
    A.EnMasque = true
    ply:DrawModel()
    local fait = { [ply] = true }
    local t = ply.ARKHead
    if IsValid(t) and not fait[t] then fait[t] = true t:DrawModel() end
    for _, c in ipairs(ply:GetChildren()) do
        if IsValid(c) and not fait[c] and not c:GetNoDraw() and c:GetModel() and c:GetModel() ~= "" then fait[c] = true c:DrawModel() end
    end
    A.EnMasque = false
    render.DepthRange(0, 1)
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
    render.MaterialOverride()
end

-- VOILE : champ puis shader (comme le manteau validé)
local function Voile(fn, o)
    local mt = M_CH
    local sw, sh = ScrW(), ScrH()
    local a = o.a
    local cam = EyePos()
    local ea = EyeAngles()
    local av, up = ea:Forward(), ea:Up()
    local pf = (a - cam):Dot(av)
    if pf < 40 then a = a + av * (40 - pf) end
    local s0, s1, s2 = a:ToScreen(), (a + up * 40):ToScreen(), (a + o.d * 40):ToScreen()
    local ppu = sqrt((s1.x - s0.x) ^ 2 + (s1.y - s0.y) ^ 2) / 40
    if ppu <= 1e-4 then return end
    local dx, dy = (s2.x - s0.x) / (40 * ppu), (s2.y - s0.y) / (40 * ppu)
    local l = sqrt(dx * dx + dy * dy)
    if l < 0.35 then dy = dy - (0.35 - l) l = sqrt(dx * dx + dy * dy) end
    dx, dy = dx / l, dy / l
    render.CopyRenderTargetToTexture(RT_SCENE)               -- fond (cible à nous)
    render.Clear(0, 0, 0, 255, false, false)
    render.OverrideBlend(true, BLEND_ONE, BLEND_ONE, BLENDFUNC_MAX)
    local ok, err = pcall(fn)
    render.OverrideBlend(false)
    if not ok then
        A.EnMasque = false
        render.DepthRange(0, 1)
        render.SetLocalModelLights()
        render.SuppressEngineLighting(false)
        render.MaterialOverride()
        if not M.ErrVoile then M.ErrVoile = true print("[Aura RP] enveloppe : " .. tostring(err)) end
    end
    render.CopyRenderTargetToTexture(RT_CHAMP)               -- champ net (cible à nous)
    -- v19 : champ doux (1/4, flouté) ; flou en pixels du 1/4 = largeur voulue (u) x pixels par unité / 4
    -- (banc v19b : appelé hors Push/Pop, le flou laissait la cible de rendu sur une autre texture = l'image finale n'arrivait pas à l'écran)
    local fl = math.Clamp((o.rd or 4) * ppu / 4, 0.5, 30)                          -- v24b : le flou du moteur se règle en proportion de la cible : même valeur qu'au 1/4
    render.PushRenderTarget(RT_DOUX)
    render.Clear(0, 0, 0, 255, false, false)
    render.SetMaterial(M_COPIE)
    render.DrawScreenQuad()
    render.BlurRenderTarget(RT_DOUX, fl, fl, 2)
    render.PopRenderTarget()
    -- v25 : repère centré sur la tête réelle, indépendant du rayon du flou.
    local tete = o.joueur:EyePos()
    local id = o.joueur:LookupBone("ValveBiped.Bip01_Head1")
    local mat = id and o.joueur:GetBoneMatrix(id)
    if mat and mat:GetTranslation():DistToSqr(tete) < 144 then
        tete = mat:GetTranslation() + Z * 2
    end
    local centre = tete:ToScreen()
    local palette = A.Palette(o.joueur)
    local c = palette.ton
    mt:SetFloat("$c0_x", centre.x / sw) mt:SetFloat("$c0_y", centre.y / sh) mt:SetFloat("$c0_z", sh / (ppu * o.u)) mt:SetFloat("$c0_w", sw / sh)
    mt:SetFloat("$c1_x", dx) mt:SetFloat("$c1_y", dy) mt:SetFloat("$c1_z", o.age % 1000) mt:SetFloat("$c1_w", o.retard)
    mt:SetFloat("$c2_x", o.seuil or 0.16) mt:SetFloat("$c2_y", o.ecl or 0) mt:SetFloat("$c2_z", (o.dis or 2) * ppu / sh) mt:SetFloat("$c2_w", palette.style or 0)
    mt:SetFloat("$c3_x", c.r / 255) mt:SetFloat("$c3_y", c.g / 255) mt:SetFloat("$c3_z", c.b / 255) mt:SetFloat("$c3_w", o.vie or 1)
    render.SetMaterial(mt)
    -- 4 pixels de débord : sinon les échantillons MSAA du bord restent noirs
    local ex, ey, u0, v0, u1, v1 = 1 + 8 / sw, 1 + 8 / sh, -3.5 / sw, -3.5 / sh, 1 + 4.5 / sw, 1 + 4.5 / sh
    mesh.Begin(MATERIAL_QUADS, 1)
    V1:SetUnpacked(-ex, -ey, 0) PO(V1) TC(0, u0, v1) CO(255, 255, 255, 255) AV()
    V1:SetUnpacked(ex, -ey, 0) PO(V1) TC(0, u1, v1) CO(255, 255, 255, 255) AV()
    V1:SetUnpacked(ex, ey, 0) PO(V1) TC(0, u1, v0) CO(255, 255, 255, 255) AV()
    V1:SetUnpacked(-ex, ey, 0) PO(V1) TC(0, u0, v0) CO(255, 255, 255, 255) AV()
    mesh.End()
end

-- L = { p = joueur, e = enveloppe 0..1, t = âge (s) } ; pul = pulsation (0 au creux, ~1 au battement, ~1,8 aux bouffées)
-- v17b : le champ = le CORPS RÉEL seul (tenue longue et tête comprises) ; la coque du manteau (faite pour un autre corps) tombait à côté
-- du perso = double. Le shader tire de ce champ le bord brillant et le gonflement du battement.
function M.Dessiner(L, pul)
    if not Materiaux() then return end
    local ply = L.p
    local vie = L.e
    if vie <= 0.02 then return end
    local age = L.t
    local p = math.min(pul, 1.85)
    local retard = A.Pulsation(math.max(0, age - 0.135), ply:EntIndex() * 3.7)
    M.Seuil = 0.12 - 0.035 * math.min(p, 1)
    Voile(function() CorpsDansChamp(ply, 1) end,
        { joueur = ply, a = ply:GetPos() + Z * 40, d = Z, u = 42, age = age, retard = retard,
          ecl = p, rd = 2.45 + 1.47 * p, seuil = M.Seuil, vie = math.min(vie, 1) })
    return true
end

