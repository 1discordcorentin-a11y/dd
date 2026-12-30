-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/cl_ark_nt_prechargement.lua
-- ───────────────────────────────────────────────────────────────
-- Préchargement (client) des ressources des jutsus ÉQUIPÉS : sans lui, le
-- 1er affichage de chaque système PCF charge ses VTF / MDL et fige le jeu
-- (2 à 6 images de 80 à 430 ms, 0,5 à 1,7 s après le 1er lancer).
-- Chargement seulement, aucun effet : systèmes précachés, modèles précachés
-- puis dessinés une fois, matériaux liés une fois, le tout dans une cible de
-- rendu 16 x 16 jamais affichée. Étalé sur plusieurs images (budget en Kio
-- de fichiers par image, table cl_ark_nt_prechargement_tbl.lua).
-- Déclencheurs :
--   * kit du joueur : ARK_NTC.DefinirKit(ply, {ids}) côté serveur (à appeler
--     quand il équipe ses jutsus) -> NW2 « ArkNT_Kit » -> préchargement ici,
--     à l'équipement comme à l'apparition (la valeur NW2 reste posée) ;
--   * ARK_NTC.Precharger({ids}) côté client (même chose, sans réseau) ;
--   * repli : 1er jutsu lancé d'une nature encore non chargée -> le reste
--     de la nature (son 1er lancer reste à froid).
-- Arkaia (12/12/2026) : arme de test et commande ark_nt_precharger retirees ; le crochet PostRender n'existe que
-- pendant qu'une file est en cours (avant : a chaque image chez tous les joueurs).
-- ───────────────────────────────────────────────────────────────

local P = ARK_NTC.PrechargementTable
if not P then return end
local Pas                                   -- crochet PostRender, pose par ARK_NTC.Precharger

local cvBudget = CreateClientConVar("ark_nt_precharge_kio", "4096", false, false,
    "préchargement des jutsus : Kio de fichiers chargés au plus par image (0 = arrêt)", 0, 1048576)
local cvMs = CreateClientConVar("ark_nt_precharge_ms", "3", false, false,
    "préchargement des jutsus : millisecondes de chargement au plus par image", 0, 100)
-- ressources lentes à charger (diagnostic : nom, ms), 64 au plus
ARK_NTC.PrechargementLents = ARK_NTC.PrechargementLents or {}

local fait = {s = {}, m = {}, d = {}}       -- indices déjà chargés (ou en file)
local jutsusVus = {}
local file_ = {}                            -- {genre, indice}
local tete = 1
local stats = {n = 0, ko = 0, debut = nil}

local RT, csModele
local function Cible()
    if not RT then
        RT = GetRenderTargetEx("ark_nt_prechargement", 16, 16, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
            bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_RGBA8888)
    end
    return RT
end

local function Ajouter(genre, i)
    if not i or fait[genre][i] then return end
    fait[genre][i] = true
    file_[#file_ + 1] = {genre, i}
end

local function Restant() return #file_ - tete + 1 end
function ARK_NTC.PrechargementRestant() return Restant() end

-- ids : jutsus (« Futon_01 ») ou natures (« Futon ») ; renvoie le nombre de ressources mises en file
function ARK_NTC.Precharger(ids)
    local avant = Restant()
    local function Jutsu(id)
        if jutsusVus[id] or not P.JUTSUS[id] then return end
        -- (03/12, extrait) seuls les jutsus de la liste blanche (et le commun) sont préchargés
        if id ~= "__commun" and ARK_NTC.JutsuAutorise and not ARK_NTC.JutsuAutorise(id) then return end
        jutsusVus[id] = true
        local j = P.JUTSUS[id]
        for _, i in ipairs(j.s) do Ajouter("s", i) end
        for _, i in ipairs(j.d) do Ajouter("d", i) end
        for _, i in ipairs(j.m) do Ajouter("m", i) end
    end
    for _, id in ipairs(ids or {}) do
        if isstring(id) then
            if P.JUTSUS[id] then
                Jutsu(id)
            else
                local l = {}
                for k in pairs(P.JUTSUS) do
                    if k:sub(1, #id + 1) == id .. "_" then l[#l + 1] = k end
                end
                table.sort(l)
                for _, k in ipairs(l) do Jutsu(k) end
            end
        end
    end
    if Restant() > avant then
        Jutsu("__commun")
        stats.debut = stats.debut or SysTime()
        hook.Add("PostRender", "ArkNT_Prechargement", Pas)
    end
    return Restant() - avant
end

-- une ressource ; renvoie son poids (Kio)
local function Charger(genre, i)
    if genre == "s" then
        PrecacheParticleSystem(P.SYS[i])
        return 1
    elseif genre == "d" then
        local mdl = P.MDL[i]
        util.PrecacheModel(mdl)
        -- dessin unique hors écran : données de rendu (VVD / VTX) et textures du skin 0
        if not IsValid(csModele) then
            csModele = ClientsideModel(mdl, RENDERGROUP_OTHER)
            if IsValid(csModele) then csModele:SetNoDraw(true) end
        elseif csModele:GetModel() ~= mdl then
            csModele:SetModel(mdl)
        end
        if IsValid(csModele) then
            render.PushRenderTarget(Cible())
            cam.Start3D(Vector(0, 0, 0), Angle(0, 0, 0), 90, 0, 0, 16, 16, 1, 100000)
            render.SuppressEngineLighting(true)
            csModele:SetPos(Vector(200, 0, 0))
            csModele:SetupBones()
            csModele:DrawModel()
            render.SuppressEngineLighting(false)
            cam.End3D()
            render.PopRenderTarget()
        end
        return P.MDL_KO[i] or 1
    else
        local mat = Material(P.MAT[i])
        if mat and not mat:IsError() then
            local t = mat:GetTexture("$basetexture")
            if t and not t:IsError() then t:GetMappingWidth() end
            -- liaison unique : charge et envoie en mémoire vidéo toutes les textures du matériau
            render.PushRenderTarget(Cible())
            cam.Start2D()
            render.SetMaterial(mat)
            render.DrawScreenQuadEx(0, 0, 1, 1)
            cam.End2D()
            render.PopRenderTarget()
        end
        return P.MAT_KO[i] or 1
    end
end

Pas = function()
    if tete > #file_ then hook.Remove("PostRender", "ArkNT_Prechargement") return end
    local budget = cvBudget:GetInt()
    if budget <= 0 then return end
    local ko = 0
    local t0 = SysTime()
    local ms = cvMs:GetFloat() / 1000
    while tete <= #file_ do
        local e = file_[tete]
        local poids = (e[1] == "m" and P.MAT_KO[e[2]]) or (e[1] == "d" and P.MDL_KO[e[2]]) or 1
        -- au moins une ressource par image, puis tant que les budgets (Kio, temps) le permettent
        if ko > 0 and (ko + poids > budget or SysTime() - t0 > ms) then break end
        tete = tete + 1
        local t1 = SysTime()
        local ok, err = pcall(Charger, e[1], e[2])
        if not ok then ARK_NTC.LogUnique("prech" .. e[1] .. e[2], "préchargement : " .. tostring(err)) end
        local dt = (SysTime() - t1) * 1000
        local L = ARK_NTC.PrechargementLents
        if dt > 15 and #L < 64 then
            L[#L + 1] = string.format("%s %s %.1f ms %d Kio", e[1], (e[1] == "s" and P.SYS or e[1] == "d" and P.MDL or P.MAT)[e[2]], dt, poids)
        end
        ko = ko + poids
        stats.n = stats.n + 1
        stats.ko = stats.ko + poids
    end
    if tete > #file_ then
        ARK_NTC.Log(string.format("préchargement : %d ressources, %.0f Mio, %.1f s", stats.n, stats.ko / 1024,
            SysTime() - (stats.debut or SysTime())))
        file_, tete, stats.n, stats.ko, stats.debut = {}, 1, 0, 0, nil
        if IsValid(csModele) then csModele:Remove() end
        csModele = nil
        hook.Remove("PostRender", "ArkNT_Prechargement")
    end
end

-- kit posé par le serveur (ARK_NTC.DefinirKit) : à l'apparition comme à chaque changement
local kitVu = nil
timer.Create("ArkNT_PrechargementKit", 1, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local k = lp:GetNW2String("ArkNT_Kit", "")
    if k == kitVu then return end
    kitVu = k
    local l = {}
    for id in k:gmatch("[^,]+") do l[#l + 1] = id end
    if #l > 0 then ARK_NTC.Precharger(l) end
end)

-- repli : jutsu lancé hors kit (jamais préchargé) -> lui d'abord, puis le reste de sa nature
local naturesVues = {}
function ARK_NTC.PrechargerNatureDe(sSkill)
    if not isstring(sSkill) or jutsusVus[sSkill] then return end
    local nature = sSkill:match("^(%a+)_%d+$")
    local l = {sSkill}
    if nature and not naturesVues[nature] then
        naturesVues[nature] = true
        l[2] = nature
    end
    ARK_NTC.Precharger(l)
end

-- Arkaia : commande d'essai ark_nt_precharger retiree.

