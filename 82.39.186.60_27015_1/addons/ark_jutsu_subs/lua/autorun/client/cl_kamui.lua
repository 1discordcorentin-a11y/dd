-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_kamui.lua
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

if not CLIENT then return end

hook.Add("SetupWorldFog", "Ark_Kamui_Fog", function()
    if not LocalPlayer():GetNWBool("Ark_KamuiActive", false) then return end

    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(100)
    render.FogEnd(2000)
    render.FogMaxDensity(1)

    render.FogColor(10, 5, 15)

    return true
end)

hook.Add("PostDraw2DSkyBox", "Ark_Kamui_Sky", function()
    if not LocalPlayer():GetNWBool("Ark_KamuiActive", false) then return end

    render.Clear(10, 5, 15, 255)
    return true
end)

local colKamuiGrid = Color(140, 80, 255, 40)

hook.Add("PostDrawOpaqueRenderables", "Ark_Kamui_Grid", function()
    if not LocalPlayer():GetNWBool("Ark_KamuiActive", false) then return end

    local ply = LocalPlayer()
    local center = ply:GetPos()
    local height = center.z

    render.SetColorMaterial()

    local gridSize = 200
    local range = 1200

    cam.Start3D()
        for x = -range, range, gridSize do
            local startPos = Vector(center.x + x - (center.x%gridSize), center.y - range, height + 1)
            local endPos   = Vector(center.x + x - (center.x%gridSize), center.y + range, height + 1)
            render.DrawLine(startPos, endPos, colKamuiGrid, true)
        end
        for y = -range, range, gridSize do
            local startPos = Vector(center.x - range, center.y + y - (center.y%gridSize), height + 1)
            local endPos   = Vector(center.x + range, center.y + y - (center.y%gridSize), height + 1)
            render.DrawLine(startPos, endPos, colKamuiGrid, true)
        end
    cam.End3D()
end)

local colKamuiHalo = Color(180, 50, 255)

hook.Add("PreDrawHalos", "Ark_Kamui_Halo", function()
    if not LocalPlayer():GetNWBool("Ark_KamuiActive", false) then return end

    local targets = {}
    for _, v in ipairs(player.GetAll()) do
        if v ~= LocalPlayer() and v:Alive() then
            targets[#targets + 1] = v
        end
    end

    if #targets > 0 then
        ARK.HaloAdd(targets, colKamuiHalo, 2, 2, 2, true, true)
    end
end)

hook.Add("PrePlayerDraw", "Ark_Kamui_BodyHide", function(ply)
    if ply:GetNWBool("Ark_KamuiActive", false) then
        return true
    end
end)

-- PAS DE PostPlayerDraw ICI : il y en avait un, il ne tournait jamais.
--
-- Le return true ci-dessus coupe le rendu du joueur, et avec lui tout
-- PostPlayerDraw (le carry et la liquefaction le disent deja mot pour mot).
-- Le jumeau "Ark_Kamui_HeadHide" qui vivait la ne faisait donc rien : la tete
-- et les enfants sont masques par la boucle Think sur l'ensemble actif, plus
-- bas. Mais un hook mort se paie quand meme, par joueur DESSINE et par image
-- (preambule hook.Call + GetNWBool), y compris dans les passes de silhouette
-- des halos qui rejouent tout le bloc Pre/PostPlayerDraw. On ne le remet pas.

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

local kamuiActive = {}
-- LE RETOUR EST IMMEDIAT, PAS AU PROCHAIN TIC DE DEUX SECONDES.
--
-- Pendant l'invisibilite, le joueur n'est pas dessine : le hook par image qui
-- fait autorite sur la visibilite de la tete ne tourne donc PAS, et en sortant
-- il ne reprend la main qu'une fois le joueur redessine. Le seul filet restant
-- etait le timer de deux secondes — d'ou la tete qui tarde a revenir.
--
-- Le scan appelle ceci au tic ou le drapeau retombe, apres avoir vide son
-- ensemble : la boucle de masquage est deja arretee, les deux ne se battent pas.
local function KamuiRendreLaTete(ply)
    if not IsValid(ply) then return end
    -- On ne rallume que si rien d'autre ne demande le noir. Les etats qui ne
    -- laissent pas de trace lisible ici (mode staff, forme dragon, capture,
    -- palourde) sont recaches par le timer de deux secondes, comme aujourd'hui.
    if ply:GetNoDraw() or not ply:Alive() or ply:GetNWBool("Ark_HideHead", false) then return end
    local h = ply.ARKHead
    if not IsValid(h) then return end
    h:SetNoDraw(false)
    local poil = h.ArkCheveux
    if IsValid(poil) then poil:SetNoDraw(false) end
end

ARK_FxScan.RegisterBool("Ark_KamuiActive", kamuiActive, function() end, KamuiRendreLaTete)

hook.Add("Think", "Ark_Kamui_ForcedNoDraw", function()
    if not next(kamuiActive) then return end

    for ply in pairs(kamuiActive) do
        if not IsValid(ply) then continue end
        if IsValid(ply.ARKHead) then
            ply.ARKHead:SetNoDraw(true)
        end
        for _, child in ipairs(ply:GetChildren()) do
            if IsValid(child) then
                child:SetNoDraw(true)
            end
        end
    end
end)

