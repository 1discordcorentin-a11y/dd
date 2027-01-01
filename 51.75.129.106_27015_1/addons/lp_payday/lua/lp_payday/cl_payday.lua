-- oink.industries
-- lua source: addons/lp_payday/lua/lp_payday/cl_payday.lua
--[[-------------------------------------------------------------------------
    lp_payday : client — touches PAYDAY (B : poser le sac, N : poser l'explosif)
    L'addon lit ces touches à chaque image même quand le joueur écrit dans le chat ou une fenêtre (« b » dans
    un message = sac lâché). Le hook « PDDrop_Keys » de PAYDAY est remplacé par le même, qui ignore les touches
    tant qu'un champ de texte, le chat ou le menu du jeu est ouvert.
---------------------------------------------------------------------------]]
local P = LPPD
local chatOuvert = false
hook.Add("StartChat", "LPPD.Chat", function() chatOuvert = true end)
hook.Add("FinishChat", "LPPD.Chat", function() chatOuvert = false end)

local derSac, derExplosif = 0, 0
local function touches()
    if LPPD.Cercle and render.SetScissorCirclePercent ~= LPPD.Cercle then render.SetScissorCirclePercent = LPPD.Cercle end   -- 1.0.4
    local moi = LocalPlayer()
    if not IsValid(moi) or not PDRobberyConfig or not moi.getPDEquipment then return end
    if chatOuvert or vgui.GetKeyboardFocus() or gui.IsGameUIVisible() then return end
    local t = CurTime()
    if moi.GotBag and input.IsKeyDown(PDRobberyConfig.DropBagKey) then
        if derSac < t then
            net.Start("PBankRB_DropBag") net.SendToServer()
            derSac = t + 1
        end
    elseif PDEquipment and moi:getPDEquipment(PDEquipment.EXPLOSIVE) > 0 and input.IsKeyDown(PDRobberyConfig.SetExplosivesKey) then
        if derExplosif < t then
            net.Start("PBankRB_SetExplosives") net.SendToServer()
            derExplosif = t + 1
        end
    end
end
local function remplacer() hook.Add("Think", "PDDrop_Keys", touches) end
hook.Add("Initialize", "LPPD.Touches", function() timer.Simple(0, remplacer) end)
hook.Add("InitPostEntity", "LPPD.Touches", remplacer)

---------------------------------------------------------------- musique au lancement du braquage
-- Détecte le début d'un braquage (Global2 LPPD_Fin qui passe dans le futur) et joue la musique chez les joueurs
-- proches de la banque ; coupée quand la fenêtre se termine (ou remise à zéro par le staff).
local cfg = P.Config
local volume = GetConVar("lp_braquage_musique") or CreateClientConVar("lp_braquage_musique", "0.6", true, false, "Volume de la musique du braquage de banque (0 = coupée, 1 = fort)")
local musique, actifAvant = nil, false
local function couper() if IsValid(musique) then musique:Stop() end musique = nil end
local function jouer()
    if not cfg.Musique or volume:GetFloat() <= 0 then return end
    couper()
    sound.PlayFile("sound/" .. cfg.Musique, "noplay", function(canal)
        if not IsValid(canal) then return end
        if not P.EnFenetre() then canal:Stop() return end
        musique = canal
        canal:SetVolume(math.Clamp(volume:GetFloat(), 0, 1))
        canal:Play()
    end)
end
timer.Create("LPPD.Musique", 0.5, 0, function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local actif = P.EnFenetre()
    if actif and not actifAvant then
        local pos = GetGlobal2Vector("LPPD_Pos", vector_origin)
        if pos ~= vector_origin and moi:GetPos():DistToSqr(pos) < (cfg.MusiqueRayon or 2000) ^ 2 then jouer() end
    elseif not actif and actifAvant then
        couper()
    end
    actifAvant = actif
    if IsValid(musique) then musique:SetVolume(math.Clamp(volume:GetFloat(), 0, 1)) end
end)

---------------------------------------------------------------- outil de placement (Setup SWEP) : catégorie PAYDAY
-- tbfy_shared construit les catégories de son outil 2 s après SON chargement (hook tbfy_InitSetup, une seule fois).
-- Si PAYDAY s'est chargé après ce moment, « PAYDAY Robbery » manque dans le menu (R) : on la rajoute.
local function verifierOutil()
    if not (TBFY_SH and TBFY_SH.SetupTbl) then return end
    if not PDRobberyConfig then
        MsgC(Color(229, 72, 77), "[lp_payday] PAYDAY Bank Robbery n'est pas chargé chez le client (dossier mal placé ou erreur Lua).\n")
        return
    end
    if TBFY_SH.SetupTbl["PAYDAY Robbery"] then return end
    local h = hook.GetTable().tbfy_InitSetup
    local f = h and h["PDR_InitSetup"]
    if f then
        local ok, err = pcall(f)
        MsgC(Color(198, 163, 94), "[lp_payday] catégorie « PAYDAY Robbery » ajoutée à l'outil de placement" .. (ok and "" or (" (erreur : " .. tostring(err) .. ")")) .. "\n")
    end
end
hook.Add("InitPostEntity", "LPPD.Outil", function() timer.Simple(5, verifierOutil) end)
timer.Simple(8, verifierOutil)
concommand.Add("lp_payday_outil", verifierOutil)

---------------------------------------------------------------- 1.0.3 : cercle de progression de PAYDAY (erreur DrawPoly)
-- render.SetScissorCirclePercent (cl_pdrobbery.lua:60) dessine un polygone de 1 + 500 × pourcentage sommets : au tout
-- début d'une action (pourcentage 0), il n'en a que 2 → « DrawPoly : table must contain at least three vertices »,
-- erreur Lua à chaque image et pochoir (stencil) laissé actif. Même fonction, sans dessiner un polygone de moins
-- de 3 sommets (le cercle apparaît dès 0,2 %). Remplacée après le chargement de PAYDAY (fonction globale).
local function cercle(x, y, rayon, pourcent)
    if not x then render.SetStencilEnable(false) return end
    render.ClearStencil()
    render.SetStencilTestMask(255)
    render.SetStencilWriteMask(255)
    render.SetStencilEnable(true)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_NEVER)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilFailOperation(STENCIL_REPLACE)
    render.SetStencilZFailOperation(STENCIL_REPLACE)
    draw.NoTexture()
    surface.SetDrawColor(color_white)
    local poly, v = { { x = x, y = y } }, 500
    for i = 0, v * math.Clamp(pourcent or 0, 0, 1) do
        poly[#poly + 1] = { x = math.sin(-math.rad(i / v * 360)) * -rayon + x, y = math.cos(-math.rad(i / v * 360)) * -rayon + y }
    end
    if #poly >= 3 then surface.DrawPoly(poly) end
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
end
LPPD.Cercle = cercle
-- 1.0.4 : remplacée aussi à chaque image (hook « PDDrop_Keys » ci-dessus) : si PAYDAY se charge ou se recharge
-- après nous, sa version d'origine ne reste jamais en place
local function remplacerCercle() if render.SetScissorCirclePercent ~= cercle then render.SetScissorCirclePercent = cercle end end
hook.Add("Initialize", "LPPD.Cercle", function() timer.Simple(0, remplacerCercle) end)
hook.Add("InitPostEntity", "LPPD.Cercle", remplacerCercle)
timer.Simple(1, remplacerCercle)

---------------------------------------------------------------- 1.0.5 : sac (ou caisse d'arme) dessiné sur le dos du porteur
-- Le serveur masque l'entité portée et publie ce que porte chaque joueur (NW2 « LPPD_Sac » = "sac|modèle" / "arme|modèle").
-- Un modèle client par porteur, dessiné après le joueur sur l'os de la colonne (mêmes décalages que PAYDAY).
-- Le porteur voit le sien en 3e personne ; en 1re personne, le corps du joueur local n'est pas dessiné.
local modeles = {}
local function modele(p, chemin)
    local m = modeles[p]
    if IsValid(m) and m.LPPDChemin == chemin then return m end
    if IsValid(m) then m:Remove() end
    m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
    if not IsValid(m) then modeles[p] = nil return end
    m:SetNoDraw(true)
    m.LPPDChemin = chemin
    modeles[p] = m
    return m
end
hook.Add("PostPlayerDraw", "LPPD.Sac", function(p)
    local v = p:GetNW2String("LPPD_Sac", "")
    if v == "" or not p:Alive() then return end
    local typ, chemin = string.match(v, "^(%a+)|(.+)$")
    if not chemin then return end
    local b = p:LookupBone("ValveBiped.Bip01_Spine")
    if not b then return end
    local pos, ang = p:GetBonePosition(b)
    if not pos then return end
    local m = modele(p, chemin)
    if not m then return end
    if typ == "arme" then
        ang:RotateAroundAxis(ang:Right(), -45)
        ang:RotateAroundAxis(ang:Forward(), 90)
        pos = pos + ang:Right() * -5 + ang:Up() * 2.5 + ang:Forward() * 5
        m:SetModelScale(1, 0)
    else
        ang:RotateAroundAxis(ang:Right(), 45)
        ang:RotateAroundAxis(ang:Forward(), 90)
        pos = pos + ang:Right() * 6 + ang:Up() * 7 + ang:Forward() * 5
        m:SetModelScale(0.85, 0)
    end
    m:SetRenderOrigin(pos)
    m:SetRenderAngles(ang)
    m:SetupBones()
    m:DrawModel()
    m:SetRenderOrigin()
    m:SetRenderAngles()
end)
timer.Create("LPPD.SacsNettoyage", 2, 0, function()
    for p, m in pairs(modeles) do
        if not IsValid(p) or p:GetNW2String("LPPD_Sac", "") == "" then
            if IsValid(m) then m:Remove() end
            modeles[p] = nil
        end
    end
end)

-- 1.0.4 : diagnostic (console) : version de lp_payday reçue par le client et fonction de cercle utilisée
concommand.Add("lp_payday_version", function()
    print("[lp_payday] version client " .. tostring(LPPD.Version) .. " · cercle corrigé : " .. tostring(render.SetScissorCirclePercent == LPPD.Cercle)
        .. " · PAYDAY chargé : " .. tostring(PDRobberyConfig ~= nil))
end)

