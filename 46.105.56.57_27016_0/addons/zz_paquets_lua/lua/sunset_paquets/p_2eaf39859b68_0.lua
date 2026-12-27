-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_2eaf39859b68.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/sh_feu.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Partage : trajectoire du jet d'eau, taille des foyers, utilitaires

    La trajectoire est calculee de la meme facon des deux cotes : le serveur
    s'en sert pour eteindre, le client pour dessiner le jet. Les vecteurs du
    tableau de sortie sont reutilises d'un appel a l'autre (aucune allocation
    une fois le tableau rempli).
]]--

local C = SunsetPompier.Config

SunsetPompier.Lances = SunsetPompier.Lances or {}   -- client : lances existantes (registre du SWEP)
SunsetPompier.LANCE_CLASS = "weapon_sunseteasy_lance"
SunsetPompier.LANCE_MODEL = "models/sunseteasy_pompier/lance_incendie.mdl"

function SunsetPompier:Log(sFormat, ...)
    MsgC(Color(255, 110, 40), "[Pompiers] ", color_white, string.format(sFormat, ...) .. "\n")
end

-- Munition du cocktail Molotov (a declarer des deux cotes pendant l'initialisation)
hook.Add("Initialize", "SunsetPompier:Munitions", function()
    game.AddAmmoType({ name = "sunseteasy_molotov", dmgtype = DMG_BURN, maxcarry = 5 })
    if CLIENT then language.Add("sunseteasy_molotov_ammo", "Cocktails Molotov") end
end)

-- ---------------------------------------------------------------------------
-- Taille d'un foyer selon son intensite (0-100)
-- ---------------------------------------------------------------------------
local fRMin, fRSpan = C.RadiusMin, C.RadiusMax - C.RadiusMin
local fHMin, fHSpan = C.HeightMin, C.HeightMax - C.HeightMin

function SunsetPompier.FireRadius(fIntensity)
    return fRMin + fRSpan * fIntensity * 0.01
end

function SunsetPompier.FireHeight(fIntensity)
    return fHMin + fHSpan * fIntensity * 0.01
end

-- ---------------------------------------------------------------------------
-- Staff (allume-feu de test, commandes)
-- ---------------------------------------------------------------------------
function SunsetPompier:IsStaff(pPlayer)
    if not IsValid(pPlayer) then return true end   -- console serveur
    if pPlayer:IsSuperAdmin() then return true end
    return C.FireStarterRanks[pPlayer:GetUserGroup()] == true
end

-- Pose des points de la carte (outil) : rangs plus restreints que l'allume-feu
function SunsetPompier:CanEdit(pPlayer)
    if not IsValid(pPlayer) then return true end
    if pPlayer:IsSuperAdmin() then return true end
    return C.EditRanks[pPlayer:GetUserGroup()] == true
end

-- Hauteur visee pour une zone de mega-feu (3e clic de l'outil) : altitude du point de
-- la verticale passant par le centre de la zone le plus proche du rayon de visee.
-- Ne depend donc pas de ce que le viseur touche derriere (immeuble du fond, ciel...).
-- Renvoie nil si l'on vise a la verticale exacte ou vers l'arriere.
function SunsetPompier.ZoneAimZ(vEye, vDir, vA, vB)
    local cx, cy = (vA.x + vB.x) * 0.5, (vA.y + vB.y) * 0.5
    local wx, wy, wz = vEye.x - cx, vEye.y - cy, vEye.z
    local b = vDir.z
    local fDen = 1 - b * b
    if fDen < 0.0004 then return nil end
    local d = vDir.x * wx + vDir.y * wy + vDir.z * wz
    local s = (b * wz - d) / fDen          -- position sur le rayon
    if s <= 0 then return nil end
    return (wz - b * d) / fDen              -- altitude sur la verticale
end

-- Bornes verticales d'une zone : entre les coins et l'altitude visee (vers le haut OU le bas)
function SunsetPompier.ZoneBornes(vA, vB, fZ)
    local fBas, fHaut = math.min(vA.z, vB.z), math.max(vA.z, vB.z)
    if fZ then fBas, fHaut = math.min(fBas, fZ), math.max(fHaut, fZ) end
    return fBas - 16, fHaut
end

local function FindType(tList, sId)
    for _, t in ipairs(tList) do if t.id == sId then return t end end
    return nil
end
function SunsetPompier:DepartType(sId) return FindType(C.DepartTypes, sId) or C.DepartTypes[1] end
function SunsetPompier:RondeType(sId) return FindType(C.RondeTypes, sId) or C.RondeTypes[1] end

-- Metier de pompier (globales DarkRP resolues a l'appel : les metiers sont crees apres cet addon)
function SunsetPompier:IsFirefighter(pPlayer, iTeam)
    iTeam = iTeam or pPlayer:Team()
    for _, sTeam in ipairs(C.FirefighterTeams) do
        if _G[sTeam] == iTeam then return true end
    end
    return false
end

-- Un foyer a moins de fDist de vPos ? (serveur : foyers reels ; client : foyers recus)
function SunsetPompier:HasFireNear(vPos, fDist)
    local tFires
    if SERVER then tFires = self.GetFires and self:GetFires() else tFires = self.ClientFires end
    if not tFires then return false end
    local x, y, z = vPos.x, vPos.y, vPos.z
    local fDist2 = fDist * fDist
    for _, f in pairs(tFires) do
        local p = f.pos
        local dx, dy, dz = p.x - x, p.y - y, p.z - z
        if dx * dx + dy * dy + dz * dz < fDist2 then return true end
    end
    return false
end

-- ---------------------------------------------------------------------------
-- Depart du jet : devant les yeux, un peu a droite et en dessous (la lance est
-- tenue a la hanche). Le client relie ensuite visuellement ce point au bout
-- de la lance.
-- ---------------------------------------------------------------------------
function SunsetPompier:StreamStart(pPlayer)
    local aEye = pPlayer:EyeAngles()
    local vDir = aEye:Forward()
    return pPlayer:GetShootPos() + vDir * 18 + aEye:Right() * 4.5 - aEye:Up() * 6, vDir
end

-- ---------------------------------------------------------------------------
-- Trajectoire du jet (diffuse : Config.Jet)
--   tOut : tableau de Vector reutilises (rempli de 1 a n)
--   Retour : n, bTouche, vNormale, eTouchee
-- ---------------------------------------------------------------------------
local tResult = {}
local tTrace = { mask = bit.bor(MASK_SHOT, CONTENTS_WATER), output = tResult }

function SunsetPompier:WaterPath(vOrigin, vDir, pFilter, tOut)
    local P = C.Jet
    local fDt, fKeep, fGravity = P.dt, 1 - P.drag * P.dt, P.gravity
    local fSpeed = P.speed
    local vx, vy, vz = vDir.x * fSpeed, vDir.y * fSpeed, vDir.z * fSpeed
    local x, y, z = vOrigin.x, vOrigin.y, vOrigin.z

    local vFirst = tOut[1]
    if not vFirst then vFirst = Vector() tOut[1] = vFirst end
    vFirst:SetUnpacked(x, y, z)

    tTrace.filter = pFilter
    local n = 1
    for _ = 1, P.steps do
        vx, vy = vx * fKeep, vy * fKeep
        vz = vz * fKeep - fGravity * fDt
        local nx, ny, nz = x + vx * fDt, y + vy * fDt, z + vz * fDt

        local vNext = tOut[n + 1]
        if not vNext then vNext = Vector() tOut[n + 1] = vNext end
        vNext:SetUnpacked(nx, ny, nz)

        tTrace.start = tOut[n]
        tTrace.endpos = vNext
        util.TraceLine(tTrace)
        n = n + 1

        if tResult.Hit then
            vNext:Set(tResult.HitPos)
            return n, true, Vector(tResult.HitNormal), tResult.Entity
        end
        x, y, z = nx, ny, nz
    end

    return n, false
end
]=])
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/sh_pyromane.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Partage : delai du cocktail Molotov du pyromane

    Le metier Pyromane (darkrpmodification/jobs.lua) recoit weapon_sunseteasy_pyromane :
    un cocktail qui ne s'epuise pas mais ne se relance que toutes les
    Config.Pyromane.Delai secondes.

    Le delai est garde par le serveur par SteamID64, ni sur l'arme ni sur le metier :
    mourir, changer de metier (puis revenir) ou se reconnecter ne le remet pas a zero.
    Il est recopie sur le joueur (NW2Float, en CurTime) pour l'affichage et la
    prediction cote client.

    Commande staff (pour tester) :
      pompier_pyro_reset [nom]   remet le delai a zero (le sien, ou celui des joueurs dont le nom contient [nom])
]]--

local C = SunsetPompier.Config
local NW = "SunsetPompier.PyroProchain"

SunsetPompier.PYRO_CLASS = "weapon_sunseteasy_pyromane"

-- Secondes avant le prochain cocktail (0 = pret)
function SunsetPompier:PyroRemaining(pPlayer)
    if not IsValid(pPlayer) then return 0 end
    return math.max(0, pPlayer:GetNW2Float(NW, 0) - CurTime())
end

function SunsetPompier:PyroReady(pPlayer)
    return IsValid(pPlayer) and self:PyroRemaining(pPlayer) <= 0
end

if SERVER then

    local tProchain = {}   -- [SteamID64] = CurTime du prochain lancer possible

    local function Cle(pPlayer)
        return pPlayer:SteamID64() or "solo"   -- solo : pas de SteamID64 en partie locale
    end

    local function Notify(pPlayer, iType, sText)
        if DarkRP and DarkRP.notify then DarkRP.notify(pPlayer, iType, 6, sText) else pPlayer:ChatPrint(sText) end
    end

    function SunsetPompier:PyroStartCooldown(pPlayer)
        local sCle = Cle(pPlayer)
        local fFin = CurTime() + C.Pyromane.Delai
        tProchain[sCle] = fFin
        pPlayer:SetNW2Float(NW, fFin)

        -- le joueur peut avoir change de metier ou s'etre reconnecte entre-temps
        timer.Create("SunsetPompier:Pyro:" .. sCle, C.Pyromane.Delai, 1, function()
            tProchain[sCle] = nil
            local p = player.GetBySteamID64(sCle)
            if IsValid(p) and p:HasWeapon(SunsetPompier.PYRO_CLASS) then
                Notify(p, 0, "Votre cocktail Molotov est prêt.")
            end
        end)
    end

    function SunsetPompier:PyroResetCooldown(pPlayer)
        local sCle = Cle(pPlayer)
        tProchain[sCle] = nil
        timer.Remove("SunsetPompier:Pyro:" .. sCle)
        pPlayer:SetNW2Float(NW, 0)
    end

    -- reconnexion : le delai en cours est remis sur le nouveau joueur
    hook.Add("PlayerInitialSpawn", "SunsetPompier:Pyromane", function(pPlayer)
        local fFin = tProchain[Cle(pPlayer)]
        if fFin and fFin > CurTime() then pPlayer:SetNW2Float(NW, fFin) end
    end)

    concommand.Add("pompier_pyro_reset", function(pPlayer, _, tArgs)
        if not SunsetPompier:IsStaff(pPlayer) then return end
        local sNom = string.lower(string.Trim(table.concat(tArgs, " ")))
        local n = 0
        for _, p in ipairs(player.GetAll()) do
            if (sNom == "" and p == pPlayer) or (sNom ~= "" and string.find(string.lower(p:Nick()), sNom, 1, true)) then
                SunsetPompier:PyroResetCooldown(p)
                n = n + 1
            end
        end
        local sText = "[Pompiers] Délai du cocktail remis à zéro pour " .. n .. " joueur(s)."
        if IsValid(pPlayer) then pPlayer:ChatPrint(sText) else print(sText) end
    end)

end
]=])
A("addons/sunseteasy_pompier/lua/","sunseteasy_pompier/sh_tenue.lua",[=[
--[[
    SunsetEasyRP - Pompiers
    Partage : modele de joueur "Sapeur-pompier" et ses mains

    Un modele distinct (models/sunseteasy_pompier/sapeur_pompier.mdl), fait a partir
    du citoyen male_07 : tenue de feu, casque F1 et ARI integres au modele. Le casque
    et l'ARI sont des groupes de corps : 0 = porte (par defaut), 1 = retire.

    Commandes :
      pompier_casque / pompier_ari   (tout joueur portant la tenue) : retirer / remettre
      pompier_tenue [nom]            (staff) : enfiler / quitter la tenue, pour tester
                                     sans metier DarkRP
]]--

SunsetPompier.MODEL = "models/sunseteasy_pompier/sapeur_pompier.mdl"
SunsetPompier.HANDS = "models/sunseteasy_pompier/c_arms_pompier.mdl"
SunsetPompier.MODEL_NAME = "Sapeur-pompier"

player_manager.AddValidModel(SunsetPompier.MODEL_NAME, SunsetPompier.MODEL)
player_manager.AddValidHands(SunsetPompier.MODEL_NAME, SunsetPompier.HANDS, 0, "00")

function SunsetPompier:WearsOutfit(pPlayer)
    return IsValid(pPlayer) and string.lower(pPlayer:GetModel() or "") == self.MODEL
end

if CLIENT then return end

util.PrecacheModel(SunsetPompier.MODEL)
util.PrecacheModel(SunsetPompier.HANDS)

local function Notify(pPlayer, sText)
    if DarkRP and DarkRP.notify then DarkRP.notify(pPlayer, 0, 4, sText) else pPlayer:ChatPrint(sText) end
end

-- sBodygroup : "casque" ou "ari" ; bPorte : vrai pour porter, faux pour retirer, nil pour basculer
function SunsetPompier:SetEquipement(pPlayer, sBodygroup, bPorte)
    if not self:WearsOutfit(pPlayer) then return false end
    local iGroup = pPlayer:FindBodygroupByName(sBodygroup)
    if not iGroup or iGroup < 0 then return false end
    if bPorte == nil then bPorte = pPlayer:GetBodygroup(iGroup) ~= 0 end
    pPlayer:SetBodygroup(iGroup, bPorte and 0 or 1)
    return true, bPorte
end

local tLabels = { casque = "Casque", ari = "ARI" }
for sPart, sLabel in pairs(tLabels) do
    concommand.Add("pompier_" .. sPart, function(pPlayer)
        if not IsValid(pPlayer) then return end
        if (pPlayer.fSunsetPompierEquip or 0) > CurTime() then return end
        pPlayer.fSunsetPompierEquip = CurTime() + 1
        local bOk, bPorte = SunsetPompier:SetEquipement(pPlayer, sPart, nil)
        if not bOk then
            Notify(pPlayer, "Il faut porter la tenue de sapeur-pompier.")
            return
        end
        pPlayer:EmitSound("npc/combine_soldier/gear" .. math.random(1, 6) .. ".wav", 60, 100, 0.5)
        Notify(pPlayer, sLabel .. (bPorte and " mis." or " retiré."))
    end)
end

-- Test sans metier : le staff enfile ou quitte la tenue (l'ancien modele est rendu ensuite)
concommand.Add("pompier_tenue", function(pPlayer, _, tArgs)
    if not SunsetPompier:IsStaff(pPlayer) then return end
    local pTarget = pPlayer
    if tArgs[1] and tArgs[1] ~= "" then
        local sSearch = string.lower(table.concat(tArgs, " "))
        for _, p in ipairs(player.GetAll()) do
            if string.find(string.lower(p:Nick()), sSearch, 1, true) then pTarget = p break end
        end
    end
    if not IsValid(pTarget) then return end

    if SunsetPompier:WearsOutfit(pTarget) then
        pTarget:SetModel(pTarget.sSunsetPompierOldModel or "models/player/group01/male_07.mdl")
        pTarget.sSunsetPompierOldModel = nil
    else
        pTarget.sSunsetPompierOldModel = pTarget:GetModel()
        pTarget:SetModel(SunsetPompier.MODEL)
        pTarget:SetBodygroup(pTarget:FindBodygroupByName("casque"), 0)
        pTarget:SetBodygroup(pTarget:FindBodygroupByName("ari"), 0)
    end
    pTarget:SetupHands()
    if IsValid(pPlayer) then
        pPlayer:ChatPrint("[Pompiers] " .. pTarget:Nick() .. (SunsetPompier:WearsOutfit(pTarget) and " porte la tenue." or " a quitte la tenue."))
    end
end)
]=])
A("addons/sunseteasy_ppa/lua/","sunseteasy_ppa/cl_carte.lua",[=[
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Client : la carte du permis (arme "weapon_sunseteasy_ppa_carte")

      - SunsetPPA:DessinerCarte(p, bDos) : dessine la carte en 2D (600 x 378),
        a utiliser dans un cam.Start3D2D. Theme Sunset : fond bleu nuit, guilloche,
        sceau holographique, photo de profil Steam ronde, nom RP, puces LEGER / LOURD ;
      - en main pour les AUTRES joueurs : carte tendue devant la main droite,
        toujours verticale, recto vers ceux qui sont devant, verso derriere ;
        dessinee apres toute la scene (sinon les accessoires passent devant) ;
      - en vue subjective : dessinee a la place de la trousse du viewmodel du
        medkit de GMod (la main du joueur la tient), cf. l'arme.
    Un cam.Start3D2D se voit des DEUX cotes et n'ecrit pas la profondeur : on ne
    dessine qu'une face, celle qui est tournee vers la camera.
]]--

SunsetPPA = SunsetPPA or {}
local C = SunsetPPA.Config

SunsetPPA.CarteW, SunsetPPA.CarteH = 600, 378
local W, H = SunsetPPA.CarteW, SunsetPPA.CarteH

-- ---------------------------------------------------------------------------
-- Icones (fichiers livres par l'addon : materials/sunseteasy_ppa/)
-- ---------------------------------------------------------------------------
local tIcones = {}
local function Icone(sPermis)
    if tIcones[sPermis] == nil then
        local m = Material("sunseteasy_ppa/nom_" .. sPermis .. ".png", "smooth mips")
        tIcones[sPermis] = (m and not m:IsError()) and m or false
    end
    return tIcones[sPermis] or nil
end

-- ---------------------------------------------------------------------------
-- Photo de profil Steam (AvatarImage peint a la main, detoure en rond au stencil)
-- ---------------------------------------------------------------------------
local tAvatars = {}
local function Avatar(p)
    local v = tAvatars[p]
    if not IsValid(v) then
        v = vgui.Create("AvatarImage")
        if not IsValid(v) then return nil end
        v:SetSize(116, 116)
        v:SetPlayer(p, 184)
        v:SetPaintedManually(true)
        tAvatars[p] = v
    end
    return v
end

timer.Create("SunsetPPA:Avatars", 30, 0, function()
    for p, v in pairs(tAvatars) do
        if not IsValid(p) then
            if IsValid(v) then v:Remove() end
            tAvatars[p] = nil
        end
    end
end)

-- SUNSET PERF 28/10/2026 : sommets reutilises (48 tables neuves par carte et par image avant ;
-- surface.DrawPoly les lit tout de suite)
local tDisque = {}
local function DisqueMasque(x, y, r)
    for i = 1, 48 do
        local a = math.rad(i / 48 * 360)
        local pt = tDisque[i]
        if not pt then pt = {} tDisque[i] = pt end
        pt.x, pt.y = x + math.cos(a) * r, y + math.sin(a) * r
    end
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(tDisque)
end

-- Photo ronde : le disque n'ecrit que le stencil (comparaison NEVER), puis
-- l'avatar n'est peint que dedans (meme technique que Sunset:CercleAvatar)
local function PhotoRonde(p, x, y, r)
    local v = Avatar(p)
    if not v then return false end
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
    DisqueMasque(x, y, r)
    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)
    v:SetPos(x - r, y - r)
    v:SetSize(r * 2, r * 2)
    v:PaintManual()
    render.SetStencilEnable(false)
    render.ClearStencil()
    return true
end

-- ---------------------------------------------------------------------------
-- Dessin de la carte
-- ---------------------------------------------------------------------------
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local s
    if Sunset and Sunset.Font3D2D then s = Sunset:Font3D2D(sGraisse, iTaille) end
    if not s then
        s = "SunsetPPA_Carte_" .. sCle
        surface.CreateFont(s, { font = "Montserrat " .. sGraisse, size = iTaille, weight = 600, extended = true })
    end
    tPolices[sCle] = s
    return s
end

local cFond = Color(17, 21, 44)
local cFond2 = Color(24, 29, 58)
local cTexte = Color(238, 240, 255)
local cGris = Color(154, 160, 195)
local cGris2 = Color(98, 104, 138)
local cOrange = Color(255, 122, 72)
local cRose = Color(255, 77, 109)
local cJaune = Color(255, 177, 85)
local cVide = Color(255, 255, 255, 10)
local tHolo = { Color(255, 177, 85), Color(255, 77, 109), Color(122, 92, 255), Color(46, 230, 168), Color(255, 194, 75) }

local function Maj(s)
    s = string.upper(s or "")
    for a, b in pairs({ ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["ç"] = "Ç", ["ô"] = "Ô", ["î"] = "Î" }) do
        s = string.gsub(s, a, b)
    end
    return s
end

local function NomRP(p)
    local s = p.getDarkRPVar and p:getDarkRPVar("rpname")
    if not s or s == "" then s = p:Nick() end
    return s
end

local function Initiales(s)
    local t = {}
    for mot in string.gmatch(s, "[^%s%-_]+") do
        t[#t + 1] = mot:sub(1, 1)
        if #t == 2 then break end
    end
    return string.upper(table.concat(t))
end

local function Tronquer(s, sPolice, iMax)
    surface.SetFont(sPolice)
    if surface.GetTextSize(s) <= iMax then return s end
    while #s > 1 and surface.GetTextSize(s .. "…") > iMax do s = s:sub(1, -2) end
    return s .. "…"
end

-- Sceau holographique : anneaux de couleurs qui tournent lentement
-- SUNSET PERF 28/10/2026 : un seul polygone reutilise (220 tables neuves par carte et par image avant)
local tSegment = { {}, {}, {}, {} }
local function Sceau(x, y, r)
    local t = CurTime() * 0.6
    draw.NoTexture()
    local p1, p2, p3, p4 = tSegment[1], tSegment[2], tSegment[3], tSegment[4]
    for i = 1, 20 do
        local a0 = t + (i - 1) / 20 * math.pi * 2
        local a1 = t + i / 20 * math.pi * 2
        local c = tHolo[(i % #tHolo) + 1]
        surface.SetDrawColor(c.r, c.g, c.b, 150)
        for k = 1, 2 do
            local rr = (k == 1) and r or r - 9
            p1.x, p1.y = x + math.cos(a0) * rr, y + math.sin(a0) * rr
            p2.x, p2.y = x + math.cos(a1) * rr, y + math.sin(a1) * rr
            p3.x, p3.y = x + math.cos(a1) * (rr - 4), y + math.sin(a1) * (rr - 4)
            p4.x, p4.y = x + math.cos(a0) * (rr - 4), y + math.sin(a0) * (rr - 4)
            surface.DrawPoly(tSegment)
        end
    end
end

-- Guilloche : cercles concentriques tres fins, coupes aux bords de la carte
-- (pas de decoupe possible en 3D2D : on ne trace que les segments dedans)
local function Guilloche(x, y, rMin, rMax, n)
    surface.SetDrawColor(255, 255, 255, 10)
    local m = 10
    for i = 0, n do
        local r = Lerp(i / n, rMin, rMax)
        local px, py
        for k = 0, 40 do
            local a = k / 40 * math.pi * 2
            local qx, qy = x + math.cos(a) * r, y + math.sin(a) * r
            local bDedans = qx > m and qx < W - m and qy > m and qy < H - m
            if px and bDedans then surface.DrawLine(px, py, qx, qy) end
            if bDedans then px, py = qx, qy else px = nil end
        end
    end
end

-- Puce de categorie (LEGER / LOURD)
local function Puce(x, y, w, h, sPermis, bObtenu)
    if bObtenu then
        draw.RoundedBox(h / 2, x, y, w, h, cOrange)
    else
        draw.RoundedBox(h / 2, x, y, w, h, cVide)
    end
    local m = Icone(sPermis)
    local iIco = h - 14
    if m then
        surface.SetMaterial(m)
        surface.SetDrawColor(255, 255, 255, bObtenu and 255 or 60)
        surface.DrawTexturedRect(x + 16, y + 7, iIco, iIco)
    end
    local tP = C.Permis[sPermis] or {}
    local sNom = Maj(string.Trim((string.gsub(tP.Nom or sPermis, "^PPA", ""))))
    draw.SimpleText(sNom, Police("Bold", 30), x + 24 + iIco, y + h / 2, bObtenu and cTexte or cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if not bObtenu then
        draw.SimpleText("—", Police("Bold", 30), x + w - 22, y + h / 2, cGris2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

-- SUNSET PERF 24/09/2026 : fond FIXE de la carte (cadre + guilloche, ~400 a 550
-- DrawLine) extrait pour etre dessine une seule fois dans une render target.
-- Le sceau, anime (il tourne), reste dessine a chaque image par-dessus.
local function FondFixe(bDos)
    draw.RoundedBox(28, 0, 0, W, H, cFond)
    draw.RoundedBox(22, 6, 6, W - 12, H - 12, cFond2)     -- liseré interieur (tout le tour)
    draw.RoundedBox(20, 8, 8, W - 16, H - 16, cFond)
    if bDos then
        Guilloche(W / 2, H / 2, 40, 300, 16)
    else
        Guilloche(W - 40, H + 10, 60, 360, 16)
    end
end

-- SUNSET PERF 24/09/2026 : une render target par face (recto / verso), remplie
-- au 1er affichage puis rafraichie toutes les 10 s seulement tant que la carte
-- est affichee (filet si le pilote perd le contenu de la RT, ex. alt-tab).
-- Fond vide = couleur du cadre en alpha 0 et alpha cumule en "over" : les coins
-- arrondis gardent le meme anticrenelage que le dessin direct.
local tFondRT = {}
local function FondRT(bDos)
    local sCle = bDos and "verso" or "recto"
    local t = tFondRT[sCle]
    local fNow = RealTime()
    if t and fNow < t.fProchain then return t.mat end

    if not t then
        local rt = GetRenderTargetEx("sunsetppa_carte_" .. sCle .. "_v1", W, H,
            RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_RGBA8888)
        if not rt then return nil end
        local mat = CreateMaterial("sunsetppa_carte_" .. sCle .. "_v1", "UnlitGeneric", {
            ["$basetexture"] = rt:GetName(),
            ["$translucent"] = "1",
            ["$vertexalpha"] = "1",
            ["$vertexcolor"] = "1",
        })
        t = { rt = rt, mat = mat }
        tFondRT[sCle] = t
    end
    t.fProchain = fNow + 10

    render.PushRenderTarget(t.rt)
    render.Clear(cFond.r, cFond.g, cFond.b, 0, true, true)
    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
        BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
    cam.Start2D()
        FondFixe(bDos)
    cam.End2D()
    render.OverrideBlend(false)
    render.PopRenderTarget()
    return t.mat
end

-- SUNSET PERF 24/09/2026 : mFond (optionnel) = materiau de la render target du
-- fond ; sans lui (appel externe), le fond est dessine en direct comme avant.
function SunsetPPA:DessinerCarte(p, bDos, mFond)
    if mFond then
        surface.SetMaterial(mFond)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, W, H)
    else
        FondFixe(bDos)
    end

    if bDos then
        Sceau(W / 2, H / 2 - 30, 44)
        draw.SimpleText("SUNSET EASYRP", Police("Bold", 46), W / 2, H / 2 + 50, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Permis de port d'arme  ·  document personnel", Police("Medium", 20), W / 2, H / 2 + 92, cGris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end

    -- (guilloche du recto : dans FondFixe / la render target -- SUNSET PERF 24/09/2026)

    -- en-tete
    draw.SimpleText("PRÉFECTURE DE SUNSET EASYRP", Police("SemiBold", 22), 36, 40, cGris, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Permis de port d'arme", Police("Bold", 36), 34, 78, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    Sceau(W - 64, 64, 32)

    -- monogramme du titulaire
    local sNom = NomRP(p)
    local mx, my, mr = 96, 190, 58
    -- photo de profil Steam dans un anneau orange (initiales si l'avatar n'est pas disponible)
    draw.RoundedBox(mr, mx - mr, my - mr, mr * 2, mr * 2, cOrange)
    draw.RoundedBox(mr - 5, mx - mr + 5, my - mr + 5, mr * 2 - 10, mr * 2 - 10, cFond)
    draw.RoundedBox(mr - 10, mx - mr + 10, my - mr + 10, mr * 2 - 20, mr * 2 - 20, cRose)
    if not PhotoRonde(p, mx, my, mr - 10) then
        draw.SimpleText(Initiales(sNom), Police("Bold", 50), mx, my, cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- identite
    local tx = 182
    draw.SimpleText("TITULAIRE", Police("SemiBold", 20), tx, 146, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local sPoliceNom = Police("Bold", 38)
    draw.SimpleText(Tronquer(sNom, sPoliceNom, W - tx - 36), sPoliceNom, tx, 178, cTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("N° DU PERMIS", Police("SemiBold", 20), tx, 218, cGris2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local iNum = (p.AccountID and p:AccountID() or 0) % 1000000
    draw.SimpleText(("PPA-%06d"):format(iNum), Police("Bold", 28), tx, 246, cJaune, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    -- validite : le permis n'est jamais sauvegarde
    draw.SimpleText("VALIDITÉ", Police("SemiBold", 20), W - 36, 218, cGris2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Cette session", Police("Bold", 24), W - 36, 246, cTexte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    -- categories
    local py, ph = 292, 58
    local pw = (W - 36 * 2 - 16) / 2
    Puce(36, py, pw, ph, "leger", p:GetNWBool("SunsetPPA:leger", false))
    Puce(36 + pw + 16, py, pw, ph, "lourd", p:GetNWBool("SunsetPPA:lourd", false))
end

-- Pose la carte dans l'espace : centre, normale du RECTO, axe "droite" du recto,
-- largeur en unites. Une seule face est dessinee : le recto si la camera est du
-- cote de la normale, sinon le verso (vu de derriere, donc droite et normale inversees).
function SunsetPPA:CarteDansLEspace(p, vCentre, vNormale, vDroite, fLargeur)
    local bDos = (EyePos() - vCentre):Dot(vNormale) < 0
    if bDos then vDroite, vNormale = -vDroite, -vNormale end
    local fEch = fLargeur / W
    local vBas = vDroite:Cross(vNormale)                 -- axe y du dessin (vers le bas)
    local vOrigine = vCentre - vDroite * (W / 2 * fEch) - vBas * (H / 2 * fEch)
    local mFond = FondRT(bDos) -- SUNSET PERF 24/09/2026 : prepare AVANT le cam.Start3D2D
    cam.Start3D2D(vOrigine, vDroite:AngleEx(vNormale), fEch)
        self:DessinerCarte(p, bDos, mFond)
    cam.End3D2D()
end

-- ---------------------------------------------------------------------------
-- La carte dans la main des autres joueurs (et de soi en vue a la 3e personne)
-- ---------------------------------------------------------------------------
local CLASSE = "weapon_sunseteasy_ppa_carte"
local cvDecalage = CreateClientConVar("ppa_carte_main", "4.5 -4 3.4", true, false,
    "Position de la carte dans la main des joueurs : avant droite haut (unites)")
local sDecalage, fDecA, fDecD, fDecH

local function CarteEnMain(p)
    local iOs = p:LookupBone("ValveBiped.Bip01_R_Hand")
    if not iOs then return end
    local vMain = p:GetBonePosition(iOs)
    if not vMain then return end

    -- carte tournee dans le sens du regard du joueur, TOUJOURS verticale (viser
    -- en haut ou en bas ne l'incline pas), lisible par celui qui est en face :
    -- la "droite" du dessin est la gauche du porteur
    local aVue = Angle(0, p:EyeAngles().y, 0)
    local vAvant, vDroiteJ, vHaut = aVue:Forward(), aVue:Right(), aVue:Up()
    -- SUNSET PERF 28/10/2026 : reglage relu seulement s'il change (string.Explode = une table par image)
    local s = cvDecalage:GetString()
    if s ~= sDecalage then
        local t = string.Explode(" ", s)
        sDecalage, fDecA, fDecD, fDecH = s, tonumber(t[1]) or 4.5, tonumber(t[2]) or -4, tonumber(t[3]) or 3.4
    end
    local fA, fD, fH = fDecA, fDecD, fDecH
    local vCentre = vMain + vAvant * fA + vDroiteJ * fD + vHaut * fH
    SunsetPPA:CarteDansLEspace(p, vCentre, vAvant, -vDroiteJ, 7.2)
end

-- Dessinee APRES toute la scene (et pas dans PostPlayerDraw) : un 3D2D n'ecrit
-- pas la profondeur, donc tout ce qui etait dessine apres le joueur (accessoires
-- de l'Ashop : echarpe, chapeau...) passait devant la carte. Ici la carte teste
-- la profondeur contre tout ce qui est deja la : les doigts restent devant.
-- SUNSET PERF 28/10/2026 : 202 Ko/s de dechets a la capture joueur du 28/10 alors que personne
-- ne sortait sa carte : player.GetAll() (une table) et GetPos() (un Vector) pour chaque joueur
-- proche, a chaque image. Meme test, dans un autre ordre (tous sans effet de bord) : l'arme en
-- main d'abord, la distance en dernier, et player.Iterator() (liste gardee par GMod, meme ordre).
-- SUNSET PERF 21/12/2026 : capture client du 21/12 (114 joueurs) : 0,05 ms par image pour ce tour des
-- joueurs. Les porteurs viennent de la liste commune SunsetPorteurs (zz_fix_darkrp_perf, 5 tours par
-- seconde pour tous les addons) ; tout le reste est toujours verifie a chaque image.
hook.Add("PostDrawTranslucentRenderables", "SunsetPPA:Carte", function(bProfondeur, bCiel)
    if bProfondeur or bCiel then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local vMoi
    for _, p in ipairs(SunsetPorteurs and SunsetPorteurs.De(CLASSE) or player.GetAll()) do
        local w = IsValid(p) and p:GetActiveWeapon()
        if IsValid(w) and w:GetClass() == CLASSE
            and p:Alive() and not p:GetNoDraw() and not p:IsDormant()
            and (p ~= ply or ply:ShouldDrawLocalPlayer()) then
            vMoi = vMoi or ply:GetPos()
            if p:GetPos():DistToSqr(vMoi) < 600 * 600 then CarteEnMain(p) end
        end
    end
end)

-- Vue subjective : appele par l'arme (PostDrawViewModel) avec la matrice de l'os
-- de la trousse du medkit, masquee.
local cvVM = CreateClientConVar("ppa_carte_vm", "0 0 0 8", true, false,
    "Carte en vue subjective : decalage x y z (repere de l'os) et largeur")
local sVM, tVM

function SunsetPPA:CarteVueSubjective(p, mOs)
    local vPos = mOs:GetTranslation()
    local aOs = mOs:GetAngles()
    local s = cvVM:GetString()
    if s ~= sVM then
        local t = string.Explode(" ", s)
        sVM, tVM = s, { tonumber(t[1]) or 0, tonumber(t[2]) or 0, tonumber(t[3]) or 0, tonumber(t[4]) or 8 }
    end
    local dx, dy, dz, fL = tVM[1], tVM[2], tVM[3], tVM[4]
    -- centre de la trousse dans le repere de son os (mesure dans c_medkit.mdl) + reglage
    local vCentre = LocalToWorld(Vector(-0.71 + dx, 0.25 + dy, dz), angle_zero, vPos, aOs)
    -- la trousse est a plat dans le plan XY de son os : on garde ce plan, face a la camera
    local vN = aOs:Up()
    local vOeil = EyePos()
    if vN:Dot(vOeil - vCentre) < 0 then vN = -vN end
    -- la "droite" du dessin : l'axe du plan le plus proche de la droite de l'ecran
    local vDroiteEcran = EyeAngles():Right()
    local vD = vDroiteEcran - vN * vDroiteEcran:Dot(vN)
    if vD:LengthSqr() < 0.01 then vD = aOs:Forward() end
    vD:Normalize()
    -- devant la face de la trousse (epaisseur 1,84 de chaque cote) : elle ecrit peut-etre
    -- encore la profondeur meme invisible
    self:CarteDansLEspace(p, vCentre + vN * 2.2, vN, vD, fL)
end
]=])
A("addons/sunseteasy_ppa/lua/","sunseteasy_ppa/cl_hud.lua",[=[
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Client : HUD de l'epreuve, en bas au centre de l'ecran

    Style "Epure" du serveur (13/12/2026) : pas de capsule, textes contoures
    et trait de couleur (outils Sunset.Epure de la lib), range avec les autres
    affichages du bas de l'ecran (Pile "bc").
      - une ligne : cibles touchees, erreurs (petits carres gris -> rouges), et
        dessous la barre fine du temps restant pour la cible en cours ;
      - le compte a rebours au milieu de l'ecran ;
      - le resultat a la place de la ligne pendant quelques secondes.
]]--

SunsetPPA = SunsetPPA or {}
local C = SunsetPPA.Config
local K = C.Couleurs

local ETAT_DEBUT, ETAT_CIBLE, ETAT_FIN, ETAT_ERREUR, ETAT_LANCE = 1, 2, 3, 4, 5
local BITS_ETAT = 3

-- Polices Montserrat du HUD (lib Sunset si presente, sinon equivalent local)
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "SunsetPPA_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "SunsetPPA:Polices", function() tPolices = {} end)

local function X(v) return math.Round(v / 1920 * ScrW()) end

-- Majuscules qui gardent les accents (string.upper laisse "é" tel quel)
local tAccents = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç", ["ô"] = "Ô", ["î"] = "Î", ["û"] = "Û" }
local function Maj(s)
    s = string.upper(s or "")
    for a, b in pairs(tAccents) do s = string.gsub(s, a, b) end
    return s
end

-- Etat local de l'epreuve (affichage seulement : le serveur decide de tout)
local E = nil   -- { sPermis, iTotal, iMax, fDebut, iTouches, iErreurs, fExpire, fDelai, fTouche, tErreurs, fSecousse }
local R = nil   -- resultat affiche quelques secondes

local function Son(s, iPitch, fVol)
    local p = LocalPlayer()
    if IsValid(p) then p:EmitSound(s, 75, iPitch or 100, fVol or 0.8, CHAN_AUTO) end
end

net.Receive("SunsetPPA:Etat", function()
    local iType = net.ReadUInt(BITS_ETAT)
    if iType == ETAT_DEBUT then
        E = { sPermis = net.ReadString(), iTotal = net.ReadUInt(8), iMax = net.ReadUInt(4), eStand = net.ReadEntity(),
              fLimite = net.ReadFloat(), bAttente = true, iTouches = 0, iErreurs = 0, tErreurs = {} }
        R = nil
        if SunsetPPA.FermerMenu then SunsetPPA:FermerMenu() end
    elseif iType == ETAT_LANCE then
        if not E then return end
        E.bAttente = false
        E.fDebut = net.ReadFloat()
    elseif iType == ETAT_CIBLE then
        if not E then return end
        local iTouches = net.ReadUInt(8)
        if iTouches > E.iTouches then
            E.fTouche = CurTime()
            Son("buttons/blip1.wav", 150 + math.min(iTouches, 30) * 2)
        end
        E.iTouches = iTouches
        E.fExpire = net.ReadFloat()
        E.fDelai = net.ReadFloat()
    elseif iType == ETAT_ERREUR then
        if not E then return end
        E.iErreurs = net.ReadUInt(4)
        net.ReadString()
        E.tErreurs[E.iErreurs] = CurTime()
        E.fSecousse = CurTime()
        Son("buttons/button10.wav", 110, 0.55)
    elseif iType == ETAT_FIN then
        local tE = E or {}
        R = { bOk = net.ReadBool(), sRaison = net.ReadString(), iTouches = net.ReadUInt(8), iTotal = net.ReadUInt(8),
              fDebut = CurTime(), fFin = CurTime() + 4.5, sPermis = tE.sPermis, iErreurs = tE.iErreurs or 0, iMax = tE.iMax or C.ErreursMax }
        E = nil
        if R.bOk then
            Son("buttons/blip1.wav", 200)
            timer.Simple(0.12, function() Son("buttons/blip1.wav", 240) end)
            Son("garrysmod/save_load4.wav", 100)
        else
            Son("buttons/button8.wav", 90)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
-- Outils Sunset.Epure de la lib, pris a la premiere image (la lib peut se charger
-- apres ce fichier). "E" est deja l'etat de l'epreuve dans ce fichier.
local Ep

local cMelange = Color(255, 255, 255)
local function Melange(a, b, t)
    cMelange.r, cMelange.g, cMelange.b = Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b)
    return cMelange
end

-- Erreurs : petits carres alignes a partir de x, creux tant que l'erreur n'est pas
-- commise, rouges ensuite (avec un petit sursaut)
local function LargeurErreurs(iMax)
    local s = math.max(6, Ep.U(9))
    return iMax * s + (iMax - 1) * Ep.U(5)
end

local function Erreurs(x, cy, iMax, iErreurs, tQuand, fNow)
    local s = math.max(6, Ep.U(9))
    local iPas = s + Ep.U(5)
    for i = 1, iMax do
        local px, py = math.Round(x + (i - 1) * iPas), math.Round(cy - s / 2)
        surface.SetDrawColor(0, 0, 0, 170)
        surface.DrawRect(px - 1, py - 1, s + 2, s + 2)
        if i <= iErreurs then
            local t = math.Clamp((fNow - (tQuand[i] or 0)) / 0.25, 0, 1)
            local g = math.Round(Ep.U(3) * (1 - t))
            surface.SetDrawColor(K.Rouge.r, K.Rouge.g, K.Rouge.b, 255)
            surface.DrawRect(px - g, py - g, s + g * 2, s + g * 2)
        else
            surface.SetDrawColor(130, 136, 160, 255)
            surface.DrawRect(px, py, s, s)
            surface.SetDrawColor(26, 29, 46, 255)
            surface.DrawRect(px + 2, py + 2, s - 4, s - 4)
        end
    end
end

hook.Add("HUDPaint", "SunsetPPA:Epreuve", function()
    if not E and not R then return end
    Ep = Ep or (Sunset and Sunset.Epure)
    if not Ep then return end
    local U = Ep.U
    local sw, sh = ScrW(), ScrH()
    local fNow = CurTime()

    if E then
        local tP = C.Permis[E.sPermis] or {}
        local iMax = E.iMax or C.ErreursMax

        -- une ligne : EXAMEN PPA  3 / 10 cibles   ERREURS [] [] []
        local pPetit, pGros = Police("Bold", 13), Police("Bold", 19)
        local sExamen = "EXAMEN " .. Maj(tP.Nom or "PPA")
        local sCibles = E.iTouches .. " / " .. E.iTotal .. " cibles"
        local wExamen, wCibles, wErr = Ep.Largeur(sExamen, pPetit), Ep.Largeur(sCibles, pGros), Ep.Largeur("ERREURS", pPetit)
        local wLigne = wExamen + U(10) + wCibles + U(22) + wErr + U(9) + LargeurErreurs(iMax)
        local hLigne, hBarre = U(26), math.max(3, U(4))
        local h = hLigne + U(5) + hBarre
        local w = U(12) + wLigne

        local x, y = math.Round(sw / 2 - w / 2), Ep.Pile("bc", "ppa", 4, h)
        -- petite secousse a chaque erreur
        if E.fSecousse and fNow - E.fSecousse < 0.3 then
            x = x + math.Round(math.sin((fNow - E.fSecousse) * 60) * U(6) * (1 - (fNow - E.fSecousse) / 0.3))
        end

        Ep.Trait(x, y + U(2), h - U(2), K.Jaune)
        local tx, cy = x + U(12), y + hLigne / 2
        Ep.Texte(sExamen, pPetit, tx, cy + U(1), Ep.cGris)
        tx = tx + wExamen + U(10)
        local fTouche = E.fTouche and math.Clamp((fNow - E.fTouche) / 0.2, 0, 1) or 1
        Ep.Texte(sCibles, pGros, tx, cy, Melange(K.Jaune, Ep.cTexte, fTouche))
        tx = tx + wCibles + U(22)
        Ep.Texte("ERREURS", pPetit, tx, cy + U(1), Ep.cGris)
        Erreurs(tx + wErr + U(9), cy + U(1), iMax, E.iErreurs, E.tErreurs, fNow)

        -- temps restant pour la cible en cours
        local f, c = 0, K.Jaune
        if E.fExpire and E.fDelai and E.fDelai > 0 then
            f = math.Clamp((E.fExpire - fNow) / E.fDelai, 0, 1)
            if f <= 0.35 then c = Melange(K.Rouge, K.Jaune, f / 0.35) end
        end
        Ep.Barre(x + U(12), y + hLigne + U(5), wLigne, hBarre, f, c)

        -- en attente du bouton rouge du comptoir
        if E.bAttente then
            local a = (180 + 75 * math.sin(fNow * 5)) / 255
            Ep.Texte("Appuie sur E en visant le bouton rouge du comptoir", Police("Bold", 22), sw / 2, sh * 0.40, Ep.cTexte, TEXT_ALIGN_CENTER, nil, a)
            Ep.Texte("pour lancer les cibles jaunes", Police("Bold", 17), sw / 2, sh * 0.40 + U(30), K.Jaune, TEXT_ALIGN_CENTER)
            Ep.Texte(("%d erreurs maximum : tir raté ou cible trop lente"):format(iMax), Police("Bold", 14), sw / 2, sh * 0.40 + U(56), Ep.cGris, TEXT_ALIGN_CENTER)
            return
        end

        -- compte a rebours au centre de l'ecran
        if E.fDebut and fNow < E.fDebut then
            local fReste = E.fDebut - fNow
            local iReste = math.ceil(fReste)
            if E.iDernierBip ~= iReste then
                E.iDernierBip = iReste
                Son("buttons/blip1.wav", 90)
            end
            local t = 1 - (fReste - math.floor(fReste))          -- 0 -> 1 pendant chaque seconde
            local a = math.Clamp(1.4 - t, 0, 1)
            Ep.Texte(tostring(iReste), Police("Bold", 110), sw / 2, sh * 0.42 - U(12) * t, Ep.cTexte, TEXT_ALIGN_CENTER, nil, a)
            Ep.Texte("Touche les cibles jaunes le plus vite possible", Police("Bold", 19), sw / 2, sh * 0.42 + U(84), Ep.cTexte, TEXT_ALIGN_CENTER)
            Ep.Texte(("%d erreurs maximum : tir raté ou cible trop lente"):format(iMax), Police("Bold", 14), sw / 2, sh * 0.42 + U(110), Ep.cGris, TEXT_ALIGN_CENTER)
        elseif E.fDebut and E.iDernierBip ~= 0 then
            E.iDernierBip = 0
            Son("buttons/blip1.wav", 160)
        end
        return
    end

    if R then
        if fNow > R.fFin then R = nil return end
        local tP = C.Permis[R.sPermis or ""] or {}
        local a = math.Clamp((R.fFin - fNow) / 0.5, 0, 1) * math.Clamp((fNow - R.fDebut) / 0.2, 0, 1)
        local c = R.bOk and K.Vert or K.Rouge
        local sTitre = R.bOk and ("PERMIS OBTENU  ·  " .. Maj(tP.Nom or "PPA")) or "EXAMEN ÉCHOUÉ"
        local sLigne = R.bOk and "Valable jusqu'à ta déconnexion"
            or ((R.sRaison ~= "" and R.sRaison or "Annulé") .. ("  ·  %d / %d cibles"):format(R.iTouches, R.iTotal))
        local pTitre, pLigne = Police("Bold", 22), Police("Bold", 15)
        local hT, hL = U(28), U(22)
        local h = hT + hL
        local w = U(12) + math.max((Ep.Largeur(sTitre, pTitre)), (Ep.Largeur(sLigne, pLigne)))
        local x, y = math.Round(sw / 2 - w / 2), Ep.Pile("bc", "ppa", 4, h)

        Ep.Trait(x, y + U(3), h - U(6), c, a)
        Ep.Texte(sTitre, pTitre, x + U(12), y + hT / 2, c, nil, nil, a)
        Ep.Texte(sLigne, pLigne, x + U(12), y + hT + hL / 2, Ep.cTexte, nil, nil, a)
    end
end)

-- Halo sur le bouton du comptoir tant qu'il n'a pas ete presse
local matHalo = Material("sprites/light_glow02_add")
hook.Add("PostDrawTranslucentRenderables", "SunsetPPA:Bouton", function(bProf, bCiel)
    if bCiel or not E or not E.bAttente or not IsValid(E.eStand) then return end
    local vPos = E.eStand:LocalToWorld(C.Bouton)
    local f = 0.6 + 0.4 * math.sin(CurTime() * 5)
    render.SetMaterial(matHalo)
    render.DrawSprite(vPos, 22 * f + 10, 22 * f + 10, Color(255, 60, 60, 200 * f))
end)

-- Le viseur de l'arme d'examen doit rester visible meme si un HUD le masque
hook.Add("HUDShouldDraw", "SunsetPPA:Viseur", function(sNom)
    if sNom == "CHudCrosshair" and E then return true end
end)
]=])
A("addons/sunseteasy_ppa/lua/","sunseteasy_ppa/cl_menu.lua",[=[
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Client : menu du PNJ en DHTML (theme Sunset F4, comme le marketplace)

    Chaque permis est dessine comme un document officiel : fond guilloche,
    sceau holographique, icone (imgur, C.Permis[..].Icone), champs a remplir, et un tampon
    "DELIVRE" quand le joueur l'a deja. Les donnees sont injectees a
    l'ouverture (__DATA__), le JS rappelle Lua par gmod.Choisir / gmod.Close.

    Clients 32 bits (ou "sunset_ui_lua 1") : meme menu en Lua pur avec le kit
    SunsetUI (section "Version Lua" plus bas), choisi par SunsetPPA:OuvrirMenu.
]]--

SunsetPPA = SunsetPPA or {}
local C = SunsetPPA.Config

local tSons = {
    click = "garrysmod/ui_click.wav",
    hover = "garrysmod/ui_hover.wav",
}

local sHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
  --txt:#eef0ff;--muted:#9aa0c3;--muted2:#6e7494;
  --stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);
  --card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);
  --acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
  --green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;display:flex;align-items:center;justify-content:center}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
#win{position:relative;z-index:1;width:64rem;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards;padding:1.6rem 1.8rem 1.4rem}
@keyframes popIn{0%{opacity:0;transform:scale(.94)}100%{opacity:1;transform:scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-16rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-18rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #win{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:scale(.95)}}

/* ---------- En-tete ---------- */
#head{position:relative;z-index:2;display:flex;align-items:center;gap:1.2rem;padding-bottom:1.2rem;border-bottom:1px solid var(--stroke)}
#logo{height:3.6rem;width:11rem;object-fit:cover;flex-shrink:0}
#logo.off{display:none}
#htxt b{display:block;font-size:1.45rem;font-weight:800;letter-spacing:.02em}
#htxt span{display:block;font-size:.78rem;color:var(--muted);font-weight:600;margin-top:.15rem}
#close{margin-left:auto;width:2.6rem;height:2.6rem;border-radius:.7rem;display:flex;align-items:center;justify-content:center;background:var(--card);border:1px solid var(--stroke);color:var(--muted);transition:all .15s ease}
#close:hover{background:rgba(255,93,108,.14);color:var(--red);border-color:rgba(255,93,108,.45)}
#close svg{width:1rem;height:1rem}

/* ---------- Stand occupe ---------- */
#busy{position:relative;z-index:2;display:none;align-items:center;gap:.7rem;margin-top:1rem;padding:.7rem 1rem;border-radius:.8rem;background:rgba(255,93,108,.08);border:1px solid rgba(255,93,108,.25);font-size:.82rem;font-weight:700;color:#ffc9ce}
#busy.show{display:flex}
#busy i{width:.6rem;height:.6rem;border-radius:50%;background:var(--red);box-shadow:0 0 0 0 rgba(255,93,108,.6);animation:ping 1.4s infinite}
@keyframes ping{70%{box-shadow:0 0 0 .6rem rgba(255,93,108,0)}100%{box-shadow:0 0 0 0 rgba(255,93,108,0)}}
#busy b{color:#fff}

/* ---------- Permis (documents) ---------- */
#docs{position:relative;z-index:2;display:grid;grid-template-columns:1fr 1fr;gap:1.3rem;margin-top:1.2rem}
.doc{position:relative;overflow:hidden;border-radius:1.1rem;border:1px solid var(--stroke);padding:1.2rem 1.3rem 1.2rem;min-height:21rem;display:flex;flex-direction:column;
  background:
    repeating-radial-gradient(circle at 88% 18%,rgba(255,255,255,.028) 0 .08rem,transparent .08rem .5rem),
    repeating-linear-gradient(115deg,rgba(255,177,85,.022) 0 .06rem,transparent .06rem .9rem),
    linear-gradient(155deg,rgba(255,255,255,.06),rgba(255,255,255,.015) 60%);
  transition:transform .2s ease,box-shadow .2s ease,border-color .2s ease}
.doc:hover{transform:translateY(-.25rem);border-color:var(--stroke2);box-shadow:0 1rem 2.4rem rgba(0,0,0,.45)}
.kick{display:flex;align-items:center;justify-content:space-between;font-size:.6rem;font-weight:800;letter-spacing:.22em;text-transform:uppercase;color:var(--muted2)}
.seal{width:3.4rem;height:3.4rem;border-radius:50%;flex-shrink:0;position:absolute;right:1.2rem;top:2.2rem;
  background:conic-gradient(from 0deg,#ffb155,#ff4d6d,#7a5cff,#2ee6a8,#ffc24b,#ffb155);opacity:.55;
  -webkit-mask:radial-gradient(circle,transparent 38%,#000 40%,#000 62%,transparent 64%,transparent 70%,#000 72%);
  animation:spin 14s linear infinite}
.doc:hover .seal{opacity:.9;animation-duration:3s}
@keyframes spin{to{transform:rotate(360deg)}}
.cls{margin-top:1.1rem;font-size:.72rem;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:var(--muted)}
.name{font-size:2.4rem;line-height:1.05;font-weight:800;text-transform:uppercase;letter-spacing:.02em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;margin-top:.1rem}
.desc{font-size:.82rem;color:var(--muted);font-weight:600;margin-top:.35rem;max-width:15rem;min-height:2.3rem}
.ico{position:absolute;right:1.6rem;top:5.8rem;width:6.8rem;height:6.8rem;object-fit:contain;filter:drop-shadow(0 .7rem 1.3rem rgba(0,0,0,.45));transition:transform .3s ease}
.ico.off{display:none}
.doc:hover .ico{transform:translateY(-.3rem) rotate(-4deg)}
.fields{display:grid;grid-template-columns:1fr 1.35fr 1fr;gap:.9rem;margin-top:auto;padding-top:1.1rem}
.fld label{display:block;font-size:.58rem;font-weight:800;letter-spacing:.18em;text-transform:uppercase;color:var(--muted2)}
.fld b{display:block;font-size:1rem;font-weight:800;margin-top:.25rem;padding-bottom:.35rem;border-bottom:1px dashed rgba(255,255,255,.18);white-space:nowrap}
.fld b small{font-size:.7rem;color:var(--muted);font-weight:700}
.act{display:flex;align-items:center;gap:1rem;margin-top:1.2rem}
.price{font-size:1.55rem;font-weight:800;color:var(--gold);white-space:nowrap}
.go{margin-left:auto;display:flex;align-items:center;gap:.55rem;padding:.8rem 1.35rem;border-radius:.7rem;font-weight:800;font-size:.8rem;letter-spacing:.07em;text-transform:uppercase;background:var(--grad);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.32);transition:all .15s ease}
.go:hover{filter:brightness(1.08);transform:translateY(-.1rem)}
.go svg{width:1rem;height:1rem}
.go.off{background:var(--card2);color:var(--muted2);box-shadow:none;cursor:default;border:1px solid var(--stroke)}
.go.off:hover{filter:none;transform:none}
.valid{margin-left:auto;font-size:.76rem;font-weight:700;color:var(--muted)}

/* tampon DELIVRE */
.stamp{display:none;position:absolute;left:50%;top:44%;transform:translate(-50%,-50%) rotate(-14deg);padding:.45rem 1.3rem;border:.28rem double rgba(46,230,168,.85);border-radius:.6rem;color:rgba(46,230,168,.9);font-size:2.1rem;font-weight:800;letter-spacing:.3em;text-transform:uppercase;text-align:center;line-height:1.1;
  -webkit-mask-image:repeating-linear-gradient(30deg,#000 0 .5rem,rgba(0,0,0,.72) .5rem .6rem,#000 .6rem 1.1rem)}
.stamp small{display:block;font-size:.6rem;letter-spacing:.2em;margin-top:.15rem}
.doc.got .stamp{display:block;animation:thump .45s cubic-bezier(.3,1.6,.5,1)}
@keyframes thump{0%{opacity:0;transform:translate(-50%,-50%) rotate(-14deg) scale(1.6)}100%{opacity:1;transform:translate(-50%,-50%) rotate(-14deg) scale(1)}}
.doc.got .ico,.doc.got .fields,.doc.got .name{opacity:.45}

#foot{position:relative;z-index:2;display:flex;align-items:center;gap:1.4rem;margin-top:1.3rem;padding-top:1rem;border-top:1px solid var(--stroke);font-size:.74rem;color:var(--muted2);font-weight:700}
#foot span{display:flex;align-items:center;gap:.45rem}
#foot svg{width:.95rem;height:.95rem;color:var(--acc2)}
</style>
</head>
<body>
<div id="dim" onclick="closeMenu()"></div>
<div id="win">
  <div id="head">
    <img id="logo" src="__LOGO__" onerror="this.className='off'">
    <div id="htxt"><b>Permis de port d'arme</b><span>Examen pratique au stand de tir &middot; un seul candidat à la fois</span></div>
    <button id="close" onclick="closeMenu()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg></button>
  </div>
  <div id="busy"><i></i><span><b id="busyName"></b> passe son examen en ce moment, reviens dans un instant.</span></div>
  <div id="docs"></div>
  <div id="foot">
    <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="4"/><path d="M12 1v4M12 19v4M1 12h4M19 12h4"/></svg>Tir raté ou cible trop lente = 1 erreur</span>
    <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 3l9 16H3z"/><path d="M12 10v4M12 17h.01"/></svg>__ERR__ erreurs : examen annulé, non remboursé</span>
    <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>Valable jusqu'à ta déconnexion</span>
  </div>
</div>
<script>
var DATA=__DATA__;
function snd(k){try{gmod.PlaySound(k||'click');}catch(e){}}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function sec(n){return String(Math.round(n*10)/10).replace('.',',');}

var CLASSES=['I','II','III','IV'];

function docHTML(p,i){
  var got=p.obtenu, btn;
  if(got){btn='<span class="valid">Valable jusqu\'à ta déconnexion</span>';}
  else if(DATA.occupant){btn='<button class="go off">Stand occupé</button>';}
  else if(!p.assez){btn='<button class="go off">Fonds insuffisants</button>';}
  else{btn='<button class="go" onclick="choisir(\''+esc(p.id)+'\')">Passer l\'examen<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M5 12h14M13 6l6 6-6 6"/></svg></button>';}
  return '<div class="doc'+(got?' got':'')+'" onmouseenter="snd(\'hover\')">'+
    '<div class="kick"><span>Préfecture de Sunset EasyRP</span><span>N&deg; PPA-'+(i+1)+'</span></div>'+
    '<div class="seal"></div>'+
    '<div class="cls">Permis de classe '+(CLASSES[i]||(i+1))+'</div>'+
    '<div class="name">'+esc(p.court)+'</div>'+
    '<div class="desc">'+esc(p.desc)+'</div>'+
    (p.icone?'<img class="ico" src="'+esc(p.icone)+'" onerror="this.className=\'ico off\'">':'')+
    '<div class="fields">'+
      '<div class="fld"><label>Cibles</label><b>'+p.cibles+'</b></div>'+
      '<div class="fld"><label>Temps par cible</label><b>'+sec(p.delai)+' <small>s</small></b></div>'+
      '<div class="fld"><label>Erreurs</label><b>'+p.erreurs+' <small>max</small></b></div>'+
    '</div>'+
    '<div class="act"><div class="price">'+esc(p.prix)+'</div>'+btn+'</div>'+
    '<div class="stamp">Délivré<small>'+esc(DATA.joueur)+'</small></div>'+
  '</div>';
}

function render(){
  var h='';
  for(var i=0;i<DATA.permis.length;i++)h+=docHTML(DATA.permis[i],i);
  document.getElementById('docs').innerHTML=h;
  if(DATA.occupant){document.getElementById('busyName').textContent=DATA.occupant;document.getElementById('busy').classList.add('show');}
}
function choisir(id){snd();try{gmod.Choisir(id);}catch(e){}closeMenu(true);}
function closeMenu(silent){
  if(document.body.classList.contains('closing'))return;
  if(!silent)snd();
  document.body.classList.add('closing');
  setTimeout(function(){try{gmod.Close();}catch(e){}},180);
}
document.addEventListener('keydown',function(e){if(e.keyCode===27)closeMenu();});
window.PPAClose=function(){document.body.classList.add('closing');};
render();
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- Donnees du menu (table) : lues telles quelles par la version Lua (32 bits)
local function DonneesTable(sOccupant)
    local ply = LocalPlayer()
    local t = { permis = {}, occupant = sOccupant or "", joueur = IsValid(ply) and ply:Nick() or "" }
    for _, sId in ipairs(C.Ordre) do
        local tP = C.Permis[sId]
        t.permis[#t.permis + 1] = {
            id = sId,
            court = string.Trim((string.gsub(tP.Nom, "^PPA", ""))),
            desc = tP.Description,
            prix = SunsetPPA:Argent(tP.Prix),
            cibles = tP.Cibles,
            delai = tP.Delai,
            erreurs = C.ErreursMax,
            icone = string.gsub(tostring(tP.Icone or ""), "[\"<>']", ""),
            obtenu = IsValid(ply) and ply:GetNWBool("SunsetPPA:" .. sId, false) or false,
            assez = not (IsValid(ply) and ply.canAfford) or ply:canAfford(tP.Prix),
        }
    end
    return t
end

-- Donnees du menu en JSON (injectees dans la page HTML a l'ouverture)
local function Donnees(sOccupant)
    -- "<" echappe : un pseudo ne peut pas fermer la balise <script>
    return (string.gsub(util.TableToJSON(DonneesTable(sOccupant)), "<", "\\u003c"))
end

-- =====================================================================
--  Version Lua (clients 32 bits, kit SunsetUI) : meme menu sans DHTML
--  Le rem de cette page vaut min(vh/52, vw/82) : identique au kit (K = 1).
--  Memes donnees (DonneesTable), meme demande (net "SunsetPPA:Demande").
--  Simplifie : pas de motifs guilloches ni de halos radiaux, tampon droit
--  (sans rotation ni texture d'encre), nom en accent uni (pas de texte degrade).
-- =====================================================================

local SUI, tCol -- kit et palette, resolus a l'ouverture (C = config PPA)

-- Couleurs propres au menu (pre-melangees sur la fenetre)
local cOccFond    = Color(37, 28, 52)        -- stand occupe : rgba(255,93,108,.08)
local cOccLigne   = Color(77, 40, 62)        -- rgba(255,93,108,.25)
local cOccTexte   = Color(255, 201, 206)     -- #ffc9ce
local cDocHaut    = Color(29, 32, 53)        -- document : rgba(255,255,255,.06)
local cDocBas     = Color(19, 22, 43)        -- -> rgba(255,255,255,.015)
local cDocLigne   = Color(34, 37, 57)        -- --stroke
local cDocLigneH  = Color(53, 56, 74)        -- --stroke2 (survol)
local cPointille  = Color(255, 255, 255)     -- border-bottom dashed rgba(255,255,255,.18)

-- Degrade conique du sceau holographique
local tHolo = {
    Color(255, 177, 85), Color(255, 77, 109), Color(122, 92, 255),
    Color(46, 230, 168), Color(255, 194, 75), Color(255, 177, 85),
}

-- Polices (peu de combinaisons, partagees avec le reste du kit)
local tPolicesLua = {
    titre  = { "Bold", 1.45 },      -- titre de la fenetre
    nom    = { "Bold", 2.4 },       -- LEGER / LOURD
    prix   = { "Bold", 1.55 },      -- prix, tampon
    champ  = { "Bold", 1 },         -- valeurs des champs
    btn    = { "Bold", 0.8 },       -- bouton, bandeau "stand occupe"
    petitb = { "Bold", 0.72 },      -- classe, pied de page, petites unites
    mini   = { "Bold", 0.6 },       -- en-tete du document, etiquettes
    texte  = { "SemiBold", 0.8 },   -- sous-titre, description
}
local tPolicesCache = {}

local function P(sCle)
    local sPolice = tPolicesCache[sCle]
    if sPolice then return sPolice end
    local t = tPolicesLua[sCle] or tPolicesLua.texte
    sPolice = SUI.Font(t[1], t[2])
    tPolicesCache[sCle] = sPolice
    return sPolice
end

hook.Add("OnScreenSizeChanged", "SunsetPPA:PolicesLua", function()
    tPolicesCache = {}
end)

-- sec() du JS : une decimale, virgule ("2,5" ; "3")
local function Sec(n)
    return (string.gsub(tostring(math.Round((tonumber(n) or 0) * 10) / 10), "%.", ","))
end

local CLASSES = { "I", "II", "III", "IV" }

-- Icone d'un permis : d'abord le fichier livre par l'addon (meme image que la
-- carte, cl_carte.lua), sinon l'image configuree (C.Permis[..].Icone)
local tIconesLua = {}
local function IconePermis(sId, sURL, fnPret)
    if tIconesLua[sId] == nil then
        local m = Material("sunseteasy_ppa/nom_" .. sId .. ".png", "smooth mips")
        tIconesLua[sId] = (m and not m:IsError()) and m or false
    end
    if tIconesLua[sId] then return tIconesLua[sId] end
    if isstring(sURL) and sURL ~= "" then return SUI.WebMaterial(sURL, fnPret) end
end

-- ---------------------------------------------------------------------------
-- Sceau holographique (.seal) : deux anneaux du degrade conique qui tournent
-- (14 s par tour, 3 s au survol). Anneaux du masque CSS : 40-62 % et 72-100 %.
-- Sommets pre-alloues par sceau : rien n'est cree a chaque image.
-- ---------------------------------------------------------------------------
local SCEAU_N = 24
local tAnneaux = { { 0.40, 0.62 }, { 0.72, 1.00 } }
local tSceauCouleurs
local tCos, tSin = {}, {}

local function SceauCouleurs()
    if tSceauCouleurs then return tSceauCouleurs end
    tSceauCouleurs = {}
    local cTmp = Color(0, 0, 0)
    for i = 1, SCEAU_N do
        local f = (i - 0.5) / SCEAU_N * (#tHolo - 1)
        local k = math.floor(f)
        SUI.LerpColor(f - k, tHolo[k + 1], tHolo[k + 2], cTmp)
        tSceauCouleurs[i] = Color(math.Round(cTmp.r), math.Round(cTmp.g), math.Round(cTmp.b))
    end
    return tSceauCouleurs
end

local function NouveauSceau()
    local t = { fAngle = math.Rand(0, math.pi * 2), tPolys = {} }
    for i = 1, SCEAU_N * #tAnneaux do
        t.tPolys[i] = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
    end
    return t
end

local function DessinerSceau(tS, cx, cy, r, fVitesse, iAlpha)
    tS.fAngle = (tS.fAngle + FrameTime() * fVitesse) % (math.pi * 2)
    for i = 0, SCEAU_N do
        local a = tS.fAngle + i / SCEAU_N * math.pi * 2
        tCos[i], tSin[i] = math.cos(a), math.sin(a)
    end
    local tCouleurs = SceauCouleurs()
    draw.NoTexture()
    for iA, tR in ipairs(tAnneaux) do
        local rIn, rOut = r * tR[1], r * tR[2]
        for i = 1, SCEAU_N do
            -- meme ordre de sommets que le Sceau de cl_carte.lua (sens horaire)
            local tP = tS.tPolys[(iA - 1) * SCEAU_N + i]
            local c0, s0, c1, s1 = tCos[i - 1], tSin[i - 1], tCos[i], tSin[i]
            tP[1].x, tP[1].y = cx + c0 * rOut, cy + s0 * rOut
            tP[2].x, tP[2].y = cx + c1 * rOut, cy + s1 * rOut
            tP[3].x, tP[3].y = cx + c1 * rIn, cy + s1 * rIn
            tP[4].x, tP[4].y = cx + c0 * rIn, cy + s0 * rIn
            local c = tCouleurs[i]
            surface.SetDrawColor(c.r, c.g, c.b, iAlpha)
            surface.DrawPoly(tP)
        end
    end
end

-- Bouton d'examen (.go) : degrade + fleche ; .go.off : grise, inactif
local function BoutonExamen(vParent, sLabel, bActif, iH)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor(bActif and "hand" or "arrow")
    v.fHover = 0
    sLabel = SUI.Upper(sLabel)
    local tw = SUI.TextSize(sLabel, P("btn"))
    local iI, iEsp = SUI.R(1), SUI.R(0.55)
    v:SetSize(SUI.R(1.35) * 2 + tw + (bActif and (iEsp + iI) or 0), iH)

    function v:Paint(w, h)
        local r = SUI.R(0.7)
        if not bActif then
            SUI.BoxStroke(r, 0, 0, w, h, tCol.Card2O, tCol.StrokeO)
            draw.SimpleText(sLabel, P("btn"), w / 2, h / 2, tCol.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end
        self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
        SUI.Accent(r, 0, 0, w, h)
        if self.fHover > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(tCol.White, 22 * self.fHover)) end
        local x = SUI.R(1.35)
        draw.SimpleText(sLabel, P("btn"), x, h / 2, tCol.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        SUI.DrawIcon("arrowr", x + tw + iEsp, (h - iI) / 2, iI, tCol.White)
        return true
    end
    function v:OnDepressed()
        if bActif then SUI.Sound("click") end
    end
    return v
end

-- Un permis dessine comme un document officiel (.doc)
local function CartePermis(vParent, tD, p, i, fnChoisir)
    local v = vParent:Add("DPanel")
    v.fHover = 0
    v.cTmpLigne = Color(0, 0, 0)
    v.tSceau = NouveauSceau()
    v.fApparition = RealTime()
    v.mIcone = IconePermis(p.id, p.icone, function(m) if IsValid(v) then v.mIcone = m end end)

    local bObtenu = p.obtenu == true
    local iA = bObtenu and 115 or 255   -- .doc.got : nom, icone et champs a 45 %
    local sKickG = SUI.Upper("Préfecture de Sunset EasyRP")
    local sKickD = "N° PPA-" .. i
    local sClasse = SUI.Upper("Permis de classe " .. (CLASSES[i] or tostring(i)))
    local sNom = SUI.Upper(p.court or "")
    local sPrix = tostring(p.prix or "")
    local sValable = "Valable jusqu'à ta déconnexion"
    local tDesc = SUI.Wrap(tostring(p.desc or ""), P("texte"), SUI.R(15), 3)
    local tChamps = {
        { SUI.Upper("Cibles"), tostring(p.cibles or 0) },
        { SUI.Upper("Temps par cible"), Sec(p.delai), " s" },
        { SUI.Upper("Erreurs"), tostring(p.erreurs or 0), " max" },
    }

    local iPadH, iPadX = SUI.R(1.2), SUI.R(1.3)
    local iLift = SUI.R(0.25)
    local iBtnH = draw.GetFontHeight(P("btn")) + SUI.R(0.8) * 2
    local iChampsH = draw.GetFontHeight(P("mini")) + SUI.R(0.25) + draw.GetFontHeight(P("champ")) + SUI.R(0.35) + 1

    -- Tampon "DELIVRE" : lettres espacees (letter-spacing), mesurees une fois
    local sTampon, sJoueur = SUI.Upper("Délivré"), SUI.Upper(tD.joueur or "")
    local tLettres, iTamponTW = {}, 0
    local iEspL = SUI.R(0.45)
    for _, iCode in utf8.codes(sTampon) do
        local sL = utf8.char(iCode)
        tLettres[#tLettres + 1] = { s = sL, x = iTamponTW }
        iTamponTW = iTamponTW + SUI.TextSize(sL, P("prix")) + iEspL
    end
    iTamponTW = iTamponTW - iEspL
    local iTamponW = math.max(iTamponTW, SUI.TextSize(sJoueur, P("mini"))) + SUI.R(1.3) * 2
    local iTamponH = SUI.R(0.45) * 2 + draw.GetFontHeight(P("prix")) + SUI.R(0.15) + draw.GetFontHeight(P("mini"))

    -- Bouton : deja obtenu -> texte "Valable..." ; stand occupe / fonds insuffisants -> inactif
    local vBouton
    if not bObtenu then
        local sLabel, bActif = "Passer l'examen", true
        if tD.occupant ~= "" then
            sLabel, bActif = "Stand occupé", false
        elseif not p.assez then
            sLabel, bActif = "Fonds insuffisants", false
        end
        vBouton = BoutonExamen(v, sLabel, bActif, iBtnH)
        if bActif then
            local sId = p.id
            function vBouton:DoClick() fnChoisir(sId) end
        end
    end

    -- Hauteur voulue (sans la marge de levee), min-height 21rem du CSS
    function v:Hauteur()
        local iH = iPadH + draw.GetFontHeight(P("mini")) + SUI.R(1.1) + draw.GetFontHeight(P("petitb")) + SUI.R(0.1)
            + draw.GetFontHeight(P("nom")) + SUI.R(0.35) + math.max(SUI.R(2.3), #tDesc * draw.GetFontHeight(P("texte")))
            + SUI.R(1.1) + iChampsH + SUI.R(1.2) + iBtnH + iPadH
        return math.max(SUI.R(21), iH)
    end

    function v:PerformLayout(w, h)
        if IsValid(vBouton) then
            vBouton:SetPos(w - iPadX - vBouton:GetWide(), (self.iY0 or iLift) + (h - iLift) - iPadH - iBtnH)
        end
    end

    function v:Paint(w, h)
        -- survol (le bouton enfant compte), son "hover" a l'entree comme le HTML
        local bDedans = self:IsHovered() or self:IsChildHovered()
        if bDedans and not self.bDedans then SUI.Sound("hover") end
        self.bDedans = bDedans
        self.fHover = SUI.Approach(self.fHover, bDedans and 1 or 0, 10)
        local f = self.fHover

        -- le document monte au survol (le bouton suit via PerformLayout)
        local y0 = math.Round(iLift * (1 - f))
        if y0 ~= self.iY0 then
            self.iY0 = y0
            self:InvalidateLayout()
        end
        local hh = h - iLift
        local r = SUI.R(1.1)

        draw.RoundedBox(r, 0, y0, w, hh, SUI.LerpColor(f, cDocLigne, cDocLigneH, self.cTmpLigne))
        SUI.GradientV(r - 1, 1, y0 + 1, w - 2, hh - 2, cDocHaut, cDocBas)

        -- en-tete du document
        local x, y = iPadX, y0 + iPadH
        draw.SimpleText(sKickG, P("mini"), x, y, tCol.Muted2)
        draw.SimpleText(sKickD, P("mini"), w - iPadX, y, tCol.Muted2, TEXT_ALIGN_RIGHT)

        local iR = SUI.R(1.7)
        DessinerSceau(self.tSceau, w - SUI.R(1.2) - iR, y0 + SUI.R(2.2) + iR, iR, Lerp(f, 0.449, 2.094), math.Round(Lerp(f, 140, 230)))

        -- icone du permis (object-fit contain), penchee et levee au survol
        local m = self.mIcone
        if m then
            local iS = SUI.R(6.8)
            local tw, th = m:Width(), m:Height()
            if tw > 0 and th > 0 then
                local fK = math.min(iS / tw, iS / th)
                local dw, dh = tw * fK, th * fK
                local cx = w - SUI.R(1.6) - iS / 2
                local cy = y0 + SUI.R(5.8) + iS / 2 - SUI.R(0.3) * f
                local fRot = 4 * f
                surface.SetMaterial(m)
                surface.SetDrawColor(0, 0, 0, bObtenu and 40 or 90)   -- drop-shadow simplifiee
                surface.DrawTexturedRectRotated(cx, cy + SUI.R(0.6), dw, dh, fRot)
                surface.SetDrawColor(255, 255, 255, iA)
                surface.DrawTexturedRectRotated(cx, cy, dw, dh, fRot)
            end
        end

        -- classe, nom (degrade du CSS -> accent uni), description
        y = y + draw.GetFontHeight(P("mini")) + SUI.R(1.1)
        draw.SimpleText(sClasse, P("petitb"), x, y, tCol.Muted)
        y = y + draw.GetFontHeight(P("petitb")) + SUI.R(0.1)
        draw.SimpleText(sNom, P("nom"), x, y, SUI.Alpha(tCol.Acc2, iA))
        y = y + draw.GetFontHeight(P("nom")) + SUI.R(0.35)
        local iLH = draw.GetFontHeight(P("texte"))
        for k, s in ipairs(tDesc) do
            draw.SimpleText(s, P("texte"), x, y + (k - 1) * iLH, tCol.Muted)
        end

        -- champs Cibles / Temps par cible / Erreurs (colonnes 1fr 1.35fr 1fr)
        local yAct = y0 + hh - iPadH - iBtnH
        local yCh = yAct - SUI.R(1.2) - iChampsH
        local iGap = SUI.R(0.9)
        local fUnite = (w - iPadX * 2 - iGap * 2) / 3.35
        local iDash, iEsp = math.max(2, SUI.S(4)), math.max(2, SUI.S(3))
        local cx = x
        for k, t in ipairs(tChamps) do
            local cw = math.floor(fUnite * (k == 2 and 1.35 or 1))
            draw.SimpleText(t[1], P("mini"), cx, yCh, SUI.Alpha(tCol.Muted2, iA))
            local yv = yCh + draw.GetFontHeight(P("mini")) + SUI.R(0.25)
            local vw = draw.SimpleText(t[2], P("champ"), cx, yv, SUI.Alpha(tCol.Txt, iA))
            if t[3] then
                draw.SimpleText(t[3], P("petitb"), cx + vw, yv + draw.GetFontHeight(P("champ")) - SUI.R(0.12), SUI.Alpha(tCol.Muted, iA), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            end
            local yl = yv + draw.GetFontHeight(P("champ")) + SUI.R(0.35)
            surface.SetDrawColor(cPointille.r, cPointille.g, cPointille.b, bObtenu and 21 or 46)
            for dx = 0, cw - 1, iDash + iEsp do
                surface.DrawRect(cx + dx, yl, math.min(iDash, cw - dx), 1)
            end
            cx = cx + cw + iGap
        end

        -- prix + bouton (ou "Valable..." si deja obtenu)
        draw.SimpleText(sPrix, P("prix"), x, yAct + iBtnH / 2, tCol.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if bObtenu then
            draw.SimpleText(sValable, P("petitb"), w - iPadX, yAct + iBtnH / 2, tCol.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

            -- tampon "DELIVRE" (droit, bordure double), apparait en fondu
            local fA = math.Clamp((RealTime() - self.fApparition) / 0.45, 0, 1)
            local bx = math.Round((w - iTamponW) / 2)
            local by = math.Round(y0 + hh * 0.44 - iTamponH / 2)
            local iT = math.max(1, math.Round(SUI.R(0.28) / 3))
            local cVert = SUI.Alpha(tCol.Green, 217 * fA)
            SUI.Outline(SUI.R(0.6), bx, by, iTamponW, iTamponH, cVert, iT)
            SUI.Outline(math.max(SUI.R(0.6) - iT * 2, 0), bx + iT * 2, by + iT * 2, iTamponW - iT * 4, iTamponH - iT * 4, cVert, iT)
            local cTexte = SUI.Alpha(tCol.Green, 230 * fA)
            local tx = bx + math.Round((iTamponW - iTamponTW) / 2)
            local ty = by + SUI.R(0.45)
            for _, tL in ipairs(tLettres) do
                draw.SimpleText(tL.s, P("prix"), tx + tL.x, ty, cTexte)
            end
            draw.SimpleText(sJoueur, P("mini"), bx + iTamponW / 2, ty + draw.GetFontHeight(P("prix")) + SUI.R(0.15), cTexte, TEXT_ALIGN_CENTER)
        end
    end
    return v
end

function SunsetPPA:OuvrirMenuLua(eNpc, sOccupant)
    SUI = SunsetUI
    tCol = SUI and SUI.Col
    if not SUI then return end
    if IsValid(self.vMenuLua) then self.vMenuLua:Remove() end

    local tD = DonneesTable(sOccupant)
    local bOccupe = tD.occupant ~= ""

    -- gmod.Choisir du HTML, puis fermeture silencieuse
    local function Choisir(sPermis)
        if C.Permis[sPermis] and IsValid(eNpc) then
            net.Start("SunsetPPA:Demande")
                net.WriteEntity(eNpc)
                net.WriteString(sPermis)
            net.SendToServer()
        end
        SunsetPPA:FermerMenu()
    end

    -- Clic sur le fond = fermer (le #dim du HTML), avec le son du clic
    local vMenu, vWin = SUI.CreateMenu({ w = 64, h = 40 })
    vMenu.bSUI = true
    self.vMenuLua = vMenu
    function vMenu:OnMousePressed(iCode)
        if iCode ~= MOUSE_LEFT then return end
        SUI.Sound("click")
        self:Close()
    end
    function vMenu:OnClose()
        if SunsetPPA.vMenuLua == self then SunsetPPA.vMenuLua = nil end
    end
    function vMenu:OnRemoved()
        if SunsetPPA.vMenuLua == self then SunsetPPA.vMenuLua = nil end
    end

    local iPadT, iPadX, iPadB = SUI.R(1.6), SUI.R(1.8), SUI.R(1.4)
    local iLift = SUI.R(0.25)
    vWin:DockPadding(iPadX, iPadT, iPadX, iPadB)

    -- ----- En-tete : logo, titre, croix -----
    local iLogoH = SUI.R(3.6)
    local vTete = vWin:Add("DPanel")
    vTete:Dock(TOP)
    vTete:SetTall(iLogoH + SUI.R(1.2))
    local vLogo = vTete:Add("SUI.Image")
    vLogo:SetURL(tostring(C.LogoURL or ""), "cover")
    vLogo:SetPos(0, 0)
    vLogo:SetSize(SUI.R(11), iLogoH)
    local vFermer = vTete:Add("SUI.Button")
    vFermer:SetStyle("close")
    vFermer:SetIcon("x")
    vFermer:SetSize(SUI.R(2.6), SUI.R(2.6))
    function vFermer:DoClick() SunsetPPA:FermerMenu() end
    function vTete:PerformLayout(w, h)
        vFermer:SetPos(w - vFermer:GetWide(), math.floor((iLogoH - vFermer:GetTall()) / 2))
    end
    local sTitre = "Permis de port d'arme"
    local sSousTitre = "Examen pratique au stand de tir · un seul candidat à la fois"
    function vTete:Paint(w, h)
        -- logo absent (erreur de chargement) : le texte prend sa place, comme le onerror du HTML
        local x = vLogo:HasImage() and (SUI.R(11) + SUI.R(1.2)) or 0
        local iMax = math.max(0, vFermer:GetX() - SUI.R(1.2) - x)
        draw.SimpleText(SUI.Ellipsis(sTitre, P("titre"), iMax), P("titre"), x, iLogoH / 2 + SUI.R(0.1), tCol.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(sSousTitre, P("texte"), iMax), P("texte"), x, iLogoH / 2 + SUI.R(0.25), tCol.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(tCol.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end
    local iH = iPadT + vTete:GetTall()

    -- ----- Stand occupe (point rouge qui pulse) -----
    if bOccupe then
        local vOcc = vWin:Add("DPanel")
        vOcc:Dock(TOP)
        vOcc:SetTall(draw.GetFontHeight(P("btn")) + SUI.R(0.7) * 2)
        vOcc:DockMargin(0, SUI.R(1), 0, 0)
        local sNomOcc = tostring(tD.occupant)
        local sSuite = " passe son examen en ce moment, reviens dans un instant."
        function vOcc:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.8), 0, 0, w, h, cOccFond, cOccLigne)
            local iD = SUI.R(0.3)
            local cx, cy = SUI.R(1) + iD, math.floor(h / 2)
            -- onde qui s'elargit et s'efface (animation "ping" du CSS, 1,4 s)
            local fT = (RealTime() % 1.4) / 1.4
            if fT < 0.7 then
                local fP = fT / 0.7
                local iOnde = math.Round(iD + SUI.R(0.6) * fP)
                draw.RoundedBox(iOnde, cx - iOnde, cy - iOnde, iOnde * 2, iOnde * 2, SUI.Alpha(tCol.Red, 153 * (1 - fP)))
            end
            draw.RoundedBox(iD, cx - iD, cy - iD, iD * 2, iD * 2, tCol.Red)
            local x = cx + iD + SUI.R(0.7)
            x = x + draw.SimpleText(sNomOcc, P("btn"), x, h / 2, tCol.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(sSuite, P("btn"), x, h / 2, cOccTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        iH = iH + SUI.R(1) + vOcc:GetTall()
    end

    -- ----- Permis : grille de 2 colonnes -----
    local iGapDocs = SUI.R(1.3)
    local vDocs = SUI.Container(vWin)
    vDocs:Dock(TOP)
    vDocs:DockMargin(0, SUI.R(1.2) - iLift, 0, 0)   -- la marge de levee est dans la carte
    local tCartes = {}
    for i, p in ipairs(tD.permis) do
        tCartes[i] = CartePermis(vDocs, tD, p, i, Choisir)
    end
    local iDocH = 0
    for _, v in ipairs(tCartes) do iDocH = math.max(iDocH, v:Hauteur()) end
    iDocH = iDocH + iLift
    local iRangs = math.ceil(#tCartes / 2)
    vDocs:SetTall(math.max(0, iRangs * iDocH + (iRangs - 1) * iGapDocs))
    function vDocs:PerformLayout(w, h)
        local iCw = math.floor((w - iGapDocs) / 2)
        for i, v in ipairs(tCartes) do
            local iCol, iRang = (i - 1) % 2, math.floor((i - 1) / 2)
            v:SetPos(iCol * (iCw + iGapDocs), iRang * (iDocH + iGapDocs))
            v:SetSize(iCw, iDocH)
        end
    end
    iH = iH + SUI.R(1.2) - iLift + vDocs:GetTall()

    -- ----- Pied : rappel des regles -----
    local vPied = vWin:Add("DPanel")
    vPied:Dock(TOP)
    vPied:DockMargin(0, SUI.R(1.3), 0, 0)
    vPied:SetTall(SUI.R(1) + math.max(draw.GetFontHeight(P("petitb")), SUI.R(0.95)))
    vPied:SetMouseInputEnabled(false)
    local tPied = {
        { "crosshair", "Tir raté ou cible trop lente = 1 erreur" },
        { "alert", tostring(C.ErreursMax) .. " erreurs : examen annulé, non remboursé" },
        { "clock", "Valable jusqu'à ta déconnexion" },
    }
    function vPied:Paint(w, h)
        surface.SetDrawColor(tCol.StrokeO)
        surface.DrawRect(0, 0, w, 1)
        local iI = SUI.R(0.95)
        local x, cy = 0, SUI.R(1) + (h - SUI.R(1)) / 2
        for _, t in ipairs(tPied) do
            SUI.DrawIcon(t[1], x, cy - iI / 2, iI, tCol.Acc2)
            x = x + iI + SUI.R(0.45)
            x = x + draw.SimpleText(t[2], P("petitb"), x, cy, tCol.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + SUI.R(1.4)
        end
    end
    iH = iH + SUI.R(1.3) + vPied:GetTall() + iPadB

    -- Hauteur automatique (comme le #win du HTML)
    vWin:SetTall(math.min(iH, ScrH() - SUI.R(1)))
    vWin:Center()
end

function SunsetPPA:FermerMenu()
    -- Version Lua : fondu de fermeture du kit SunsetUI
    if IsValid(self.vMenuLua) then self.vMenuLua:Close() end

    if IsValid(self.vHTML) then self.vHTML:QueueJavascript("window.PPAClose && PPAClose();") end
    local vCadre = self.vCadre
    self.vCadre, self.vHTML = nil, nil
    timer.Simple(0.22, function() if IsValid(vCadre) then vCadre:Remove() end end)
end

function SunsetPPA:OuvrirMenu(eNpc, sOccupant)
    if IsValid(self.vCadre) then self.vCadre:Remove() end

    -- Client 32 bits : version Lua (le DHTML plein ecran epuise la memoire)
    if SunsetUI and SunsetUI.UseLua() then
        return self:OuvrirMenuLua(eNpc, sOccupant)
    end

    local vCadre = vgui.Create("DPanel")
    vCadre:SetSize(ScrW(), ScrH())
    vCadre:SetPos(0, 0)
    vCadre:MakePopup()
    vCadre.Paint = function() end
    vCadre.OnKeyCodePressed = function(_, iKey)
        if iKey == KEY_ESCAPE then SunsetPPA:FermerMenu() end
    end
    self.vCadre = vCadre

    local vHTML = vgui.Create("DHTML", vCadre)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    self.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() SunsetPPA:FermerMenu() end)
    vHTML:AddFunction("gmod", "Ready", function() if IsValid(vHTML) then vHTML:RequestFocus() end end)
    vHTML:AddFunction("gmod", "PlaySound", function(sCle)
        if tSons[sCle] then surface.PlaySound(tSons[sCle]) end
    end)
    vHTML:AddFunction("gmod", "Choisir", function(sPermis)
        if not C.Permis[sPermis] or not IsValid(eNpc) then return end
        net.Start("SunsetPPA:Demande")
            net.WriteEntity(eNpc)
            net.WriteString(sPermis)
        net.SendToServer()
    end)

    local sLogo = string.gsub(tostring(C.LogoURL or ""), "[\"<>]", "")
    local sPage = sHTML
    sPage = string.gsub(sPage, "__LOGO__", function() return sLogo end, 1)
    sPage = string.gsub(sPage, "__ERR__", function() return tostring(C.ErreursMax) end, 1)
    sPage = string.gsub(sPage, "__DATA__", function() return Donnees(sOccupant) end, 1)
    vHTML:SetHTML(sPage)
    vHTML:MakePopup()
end

net.Receive("SunsetPPA:Menu", function()
    local eNpc = net.ReadEntity()
    local sOccupant = net.ReadString()
    SunsetPPA:OuvrirMenu(eNpc, sOccupant)
end)
]=])
A("addons/sunseteasy_ppa/lua/","sunseteasy_ppa/sh_config.lua",[=[
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Configuration partagee (serveur + client)

    Deux permis : LEGER (pistolets) et LOURD (fusils d'assaut, SMG, pompes...).
    On les passe au stand de tir en parlant au PNJ "sunseteasy_ppa_npc".
    Rien n'est sauvegarde : un permis est perdu a la deconnexion.
]]--

SunsetPPA = SunsetPPA or {}
SunsetPPA.Config = SunsetPPA.Config or {}
local C = SunsetPPA.Config

-- ---------------------------------------------------------------------------
-- Les deux permis et leur epreuve
--   Prix        : paye a CHAQUE tentative (un echec n'est pas rembourse)
--   Cibles      : nombre de cibles a toucher
--   Delai       : secondes pour toucher chaque cible (le meme pour toutes)
--   Echelle     : taille des cibles (1 = boule de 16 u de diametre, ~30 cm)
--   Profondeur  : distance des cibles dans le stand, du debut a la fin de
--                 l'epreuve (0 = pres du comptoir, 1 = contre le pare-balles) :
--                 chaque nouvelle cible apparait un peu plus loin derriere.
--   Arme        : arme d'examen fournie le temps de l'epreuve
--   Icone       : image (lien imgur) affichee sur la carte du permis dans le menu
-- ---------------------------------------------------------------------------
C.Permis = {
    leger = {
        Nom = "PPA léger",
        Description = "Pistolets et revolvers",
        Prix = 5000,
        Cibles = 20,
        Delai = 3.0,
        Echelle = 1.25,
        Profondeur = { 0.00, 0.55 },
        Arme = "weapon_sunseteasy_ppa_leger",
        Icone = "https://i.imgur.com/BbfReai.png",
    },
    lourd = {
        Nom = "PPA lourd",
        Description = "Fusils d'assaut, SMG, fusils à pompe et de précision",
        Prix = 15000,
        Cibles = 30,
        Delai = 2.5,
        Echelle = 1.0,
        Profondeur = { 0.25, 1.00 },
        Arme = "weapon_sunseteasy_ppa_lourd",
        Icone = "https://i.imgur.com/ZCJYcHH.png",
    },
}
C.Ordre = { "leger", "lourd" }

-- Le PPA lourd donne-t-il aussi le droit aux armes legeres ?
C.LourdInclutLeger = false

-- Erreurs autorisees : un tir rate OU une cible trop lente = 1 erreur (la
-- cible suivante apparait). A la derniere, l'examen est annule.
C.ErreursMax = 3

-- Compte a rebours avant la 1re cible (secondes), lance par le bouton rouge
-- du comptoir (touche E en le visant)
C.CompteARebours = 3

-- Temps laisse pour appuyer sur le bouton avant que l'examen soit annule
-- (non rembourse : le stand ne reste pas bloque par un joueur parti)
C.AttenteMax = 120

-- Un tir tire moins de X secondes apres avoir touche une cible ne compte pas
-- comme rate (double clic, 2e balle partie sur une cible deja detruite).
C.GraceApresTouche = 0.12

-- Delai entre deux tentatives d'un meme joueur (secondes)
C.DelaiEntreTentatives = 10

-- ---------------------------------------------------------------------------
-- Stand de tir (modele models/sunseteasy_ppa/stand_tir_v3.mdl, pose automatiquement)
-- Position = centre du sol de la salle. Yaw = direction de tir.
-- En jeu : "ppa_stand_ici" (staff) le deplace a vos pieds, dans la direction
-- ou vous regardez ; "ppa_stand_reset" revient a cette config.
-- ---------------------------------------------------------------------------
C.Stand = {
    ["rp_rockford_v2b"] = { Pos = Vector(-3266.560303, -6466.511719, 4864.031250), Yaw = 0 },
}
C.StandHausse = 1          -- remonte le stand de 1 u (pas de scintillement avec un sol deja la)

-- Reperes dans le stand (coordonnees locales du modele, ne pas toucher sans
-- regenerer le modele) : poste du tireur et volume ou naissent les cibles.
C.PosteTireur = Vector(-495, 0, 2)
C.Bouton = Vector(-442, 0, 46)      -- capot du bouton "LANCER" sur le comptoir
C.BoutonRayon = 7                   -- tolerance de visee pour l'appui (unites)
C.BoutonPortee = 110
C.ZoneCibles = {
    XProche = -200, XLoin = 470,  -- profondeur (0 -> 1)
    Y = 250,                      -- +/- largeur
    ZBas = 26, ZHaut = 220,       -- hauteur
    EcartMin = 110,               -- distance mini avec la cible precedente
}

-- ---------------------------------------------------------------------------
-- PNJ (entite "sunseteasy_ppa_npc", categorie SunsetEasyRP du spawnmenu,
-- a poser puis a sauvegarder en permaprop)
-- ---------------------------------------------------------------------------
C.ModelePNJ = "models/Humans/Group03/male_04.mdl"
C.DistancePNJ = 150

-- ---------------------------------------------------------------------------
-- Ce que le permis controle
-- ---------------------------------------------------------------------------
-- Par defaut le permis ne bloque RIEN : sans PPA on peut acheter, ramasser et
-- utiliser une arme. C'est un controle RP (la police verifie la carte ou
-- !verifppa et arrete le joueur sans permis). Les deux options ci-dessous
-- existent si un jour on veut un blocage technique.

-- Caisse de livraison de l'armurerie (mkguns) : impossible de l'ouvrir s'il
-- manque un permis pour une des armes qu'elle contient.
C.ControleArmurerie = false

-- Ramassage d'une arme DarkRP posee au sol (spawned_weapon : /drop, mort...).
C.ControleRamassage = false

-- Categorie de chaque arme : "leger", "lourd", ou false = aucun permis.
-- Une arme absente de la liste est classee d'apres sa tenue (HoldType) :
-- pistol / revolver -> leger ; ar2 / smg / shotgun / rpg / crossbow -> lourd.
C.Armes = {
    ["tfa_watergun"] = false,
    ["tfa_custom_ranger"] = "lourd",   -- fusil a pompe tenu comme un pistolet
}
C.TenuesLeger = { pistol = true, revolver = true, duel = true }
C.TenuesLourd = { ar2 = true, smg = true, shotgun = true, rpg = true, crossbow = true }

-- ---------------------------------------------------------------------------
-- Commandes de chat
--   !ppa       -> vos permis
--   !verifppa  -> (police) controle le joueur que vous regardez
-- ---------------------------------------------------------------------------
C.CommandeMesPermis = { ["!ppa"] = true, ["/ppa"] = true }
C.CommandeControle = { ["!verifppa"] = true, ["/verifppa"] = true }
C.DistanceControle = 160

-- Rangs autorises a deplacer le stand / donner-retirer un permis / annuler une
-- epreuve (en plus des superadmins et de la console)
C.RangsStaff = {
    ["superadmin"] = true,
    ["fondateur"] = true,
    ["responsablestaff"] = true,
}

-- Logo du serveur en haut du menu (meme image que le F4 / la Zone GF)
C.LogoURL = "https://i.imgur.com/o0W9WLl.png"

-- Couleurs du HUD de l'epreuve (theme Sunset : navy + degrade orange/rose)
C.Couleurs = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Orange = Color(255, 122, 72),
    Jaune = Color(255, 210, 40),
    Rouge = Color(255, 77, 94),
    Vert = Color(46, 230, 168),
    Vide = Color(52, 55, 72),
}
]=])
A("addons/sunseteasy_ppa/lua/","sunseteasy_ppa/sh_ppa.lua",[=[
--[[
    SunsetEasyRP - Permis de port d'arme (PPA)
    Fonctions partagees
]]--

SunsetPPA = SunsetPPA or {}
local C = SunsetPPA.Config

-- Le joueur a-t-il ce permis ? (NWBool : lisible par tous, pour le controle police)
function SunsetPPA:APermis(pPlayer, sPermis)
    if not IsValid(pPlayer) then return false end
    if pPlayer:GetNWBool("SunsetPPA:" .. sPermis, false) then return true end
    if sPermis == "leger" and C.LourdInclutLeger and pPlayer:GetNWBool("SunsetPPA:lourd", false) then
        return true
    end
    return false
end

-- Categorie d'une arme : "leger", "lourd" ou nil (aucun permis)
function SunsetPPA:CategorieArme(sClass)
    if not sClass then return nil end
    local v = C.Armes[sClass]
    if v ~= nil then return v or nil end

    local tWep = weapons.GetStored(sClass)
    if not tWep then return nil end
    local sHold = string.lower(tWep.HoldType or "")
    if C.TenuesLeger[sHold] then return "leger" end
    if C.TenuesLourd[sHold] then return "lourd" end
    return nil
end

-- Le joueur est-il en train de passer l'epreuve ?
function SunsetPPA:EnEpreuve(pPlayer)
    return IsValid(pPlayer) and pPlayer:GetNWBool("SunsetPPA:Epreuve", false)
end

function SunsetPPA:EstStaff(pPlayer)
    if not IsValid(pPlayer) then return true end -- console serveur
    if pPlayer:IsSuperAdmin() then return true end
    return C.RangsStaff[pPlayer:GetUserGroup()] == true
end

function SunsetPPA:Argent(n)
    if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(n) end
    return string.Comma(n) .. " $"
end

-- Pendant l'epreuve le tireur reste a son poste : on coupe les deplacements
-- et le saut (partage : pas de saccade de prediction cote client).
-- SUNSET PERF 29/10/2026 : capture du 28/10 23h47 (74 joueurs) : ce SetupMove
-- coute 0,060 ms/tick cote serveur (chaque commande de chaque joueur), pour un
-- GetNWBool presque toujours faux (une epreuve a la fois). Cote serveur,
-- sv_ppa.lua, seul a ecrire ce NWBool, en tient une copie dans
-- SunsetPPA.tEpreuve : les autres joueurs sortent sur une lecture de table.
-- Tant que sv_ppa.lua n'annonce pas sa copie (bMiroirEpreuve), et cote client,
-- c'est le NWBool comme avant. Meme blocage dans tous les cas.
local PPA = SunsetPPA
hook.Add("SetupMove", "SunsetPPA:Immobile", function(pPlayer, mv)
    if PPA.bMiroirEpreuve then
        if not PPA.tEpreuve[pPlayer] then return end
    elseif not pPlayer:GetNWBool("SunsetPPA:Epreuve", false) then
        return
    end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
    local v = mv:GetVelocity()
    mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
end)
]=])
A("addons/sunseteasy_promo/lua/","sunseteasy_promo/cl_list.lua",[=[
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    cl_list.lua : liste des entites de promo de la map (touche R du tool).

    Meme bande DHTML a droite que le menu d'edition. Chaque entree :
    titre, modele, distance, et les boutons Modifier / Y aller / Supprimer
    (suppression armee en deux clics comme dans le menu).
]]--

SunsetPromo = SunsetPromo or {}

local PANEL_W = 430

local HTML = [==[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
:root{
	--tx:#eef0ff;--tx2:#9aa0c3;--tx3:#6e7494;
	--line:rgba(255,255,255,.08);--line2:rgba(255,255,255,.16);
	--surf:rgba(255,255,255,.04);--surf2:rgba(255,255,255,.08);
	--g1:#ffb155;--g2:#ff7a48;--g3:#ff4d6d;--red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;}
html,body{width:100%;height:100%;overflow:hidden;background:transparent;
	font-family:'Plus Jakarta Sans','Segoe UI',Arial,sans-serif;color:var(--tx);
	-webkit-font-smoothing:antialiased;font-size:13px;}
#app{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;flex-direction:column;
	background:linear-gradient(180deg,rgba(16,21,45,.97) 0%,rgba(9,12,26,.97) 100%);
	border-left:1px solid var(--line2);
	transform:translateX(105%);transition:transform .2s ease;}
body.show #app{transform:translateX(0);}

#head{padding:16px 18px 14px;border-bottom:1px solid var(--line);
	display:flex;align-items:flex-start;justify-content:space-between;gap:10px;flex:0 0 auto;}
#head h1{font-size:16px;font-weight:800;letter-spacing:.4px;
	background:linear-gradient(90deg,var(--g1),var(--g3));-webkit-background-clip:text;
	-webkit-text-fill-color:transparent;}
#head .sub{font-size:10px;color:var(--tx3);margin-top:4px;letter-spacing:2.2px;text-transform:uppercase;}
#close{width:30px;height:30px;border-radius:8px;background:var(--surf);flex:0 0 auto;
	display:flex;align-items:center;justify-content:center;cursor:pointer;color:var(--tx2);
	font-size:14px;transition:.12s;}
#close:hover{background:var(--red);color:#fff;}

#content{flex:1;overflow-y:auto;padding:14px 18px;}
#content::-webkit-scrollbar{width:7px;}
#content::-webkit-scrollbar-thumb{background:rgba(255,255,255,.13);border-radius:4px;}

.item{background:var(--surf);border:1px solid var(--line);border-radius:12px;
	padding:11px 13px;margin-bottom:10px;}
.ihead{display:flex;align-items:baseline;justify-content:space-between;gap:10px;}
.ititle{font-size:13px;font-weight:800;color:var(--g1);word-break:break-word;}
.idist{font-size:10.5px;color:var(--tx3);font-weight:700;flex:0 0 auto;}
.imodel{font-family:Consolas,monospace;font-size:10px;color:var(--tx3);
	margin-top:4px;word-break:break-all;line-height:1.4;}
.ibtns{display:flex;gap:6px;margin-top:9px;}
.ibtn{flex:1;text-align:center;padding:7px 6px;border-radius:8px;font-size:11px;font-weight:700;
	cursor:pointer;border:1px solid var(--line2);color:var(--tx);background:rgba(0,0,0,.22);
	transition:.12s;user-select:none;}
.ibtn:hover{border-color:var(--g2);color:#fff;}
.ibtn.danger{color:var(--red);border-color:rgba(255,93,108,.35);}
.ibtn.danger:hover,.ibtn.danger.arm{background:var(--red);color:#fff;border-color:transparent;}

.empty{text-align:center;color:var(--tx3);font-size:12px;line-height:1.6;padding:30px 10px;}
#foot{flex:0 0 auto;padding:12px 18px 14px;border-top:1px solid var(--line);
	background:rgba(6,8,18,.55);}
.hint{font-size:10.5px;color:var(--tx3);text-align:center;line-height:1.45;}
</style></head>
<body>
<div id="app">
	<div id="head">
		<div>
			<h1>PROMO BOUTIQUE</h1>
			<div class="sub" id="subtitle">Liste des entites</div>
		</div>
		<div id="close">X</div>
	</div>
	<div id="content"></div>
	<div id="foot">
		<div class="hint">Modifier ouvre le menu de reglage sur place.<br>
			Y aller te teleporte devant l'entite.</div>
	</div>
</div>

<script>
var P = __PAYLOAD__;

function esc(s){return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function el(tag,cls,html){var d=document.createElement(tag);if(cls)d.className=cls;if(html!=null)d.innerHTML=html;return d;}

function makeItem(it){
	var card=el('div','item');
	var head=el('div','ihead');
	head.appendChild(el('div','ititle',esc(it.title||'(sans titre)')));
	head.appendChild(el('div','idist',it.dist+' m'));
	card.appendChild(head);
	card.appendChild(el('div','imodel',esc(it.model)));

	var btns=el('div','ibtns');
	var bEdit=el('div','ibtn','Modifier');
	bEdit.onclick=function(){gmod.listaction('edit',it.pid);};
	var bGoto=el('div','ibtn','Y aller');
	bGoto.onclick=function(){gmod.listaction('goto',it.pid);};
	var bDel=el('div','ibtn danger','Supprimer');
	var armed=false,tmr=null;
	bDel.onclick=function(){
		if(!armed){
			armed=true;bDel.classList.add('arm');bDel.textContent='Confirmer ?';
			tmr=setTimeout(function(){armed=false;bDel.classList.remove('arm');bDel.textContent='Supprimer';},3000);
			return;
		}
		clearTimeout(tmr);
		gmod.listaction('delete',it.pid);
	};
	btns.appendChild(bEdit);btns.appendChild(bGoto);btns.appendChild(bDel);
	card.appendChild(btns);
	return card;
}

function render(){
	var c=document.getElementById('content');
	c.innerHTML='';
	document.getElementById('subtitle').textContent=
		'Liste des entites ('+P.items.length+')';
	if(!P.items.length){
		c.appendChild(el('div','empty','Aucune entite de promo sur cette map.<br>'+
			'Clic gauche avec le tool pour en placer une.'));
		return;
	}
	P.items.forEach(function(it){c.appendChild(makeItem(it));});
}

document.getElementById('close').onclick=function(){gmod.closelist();};
document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.closelist();});

window.refresh=function(p){P=p;render();};
window.closeUI=function(){document.body.classList.remove('show');};

render();
setTimeout(function(){document.body.classList.add('show');},15);
</script>
</body></html>
]==]

-- =====================================================================
--  Ouverture / fermeture
-- =====================================================================

function SunsetPromo.CloseList()
    local pnl = SunsetPromo.ListMenu
    if not IsValid(pnl) then return end
    -- Version Lua (32 bits) : glissement vers la droite puis Remove
    if pnl.SlideOut then pnl:SlideOut() return end
    pnl:QueueJavascript("if(window.closeUI)closeUI()")
    timer.Simple(0.22, function() if IsValid(pnl) then pnl:Remove() end end)
end

local function buildPayload(tItems)
    -- distance + tri du plus proche au plus loin (1 m ~ 52.5 unites Source)
    local vMe = LocalPlayer():GetPos()
    for _, it in ipairs(tItems) do
        it.dist = math.Round(vMe:Distance(Vector(it.x, it.y, it.z)) / 52.5)
    end
    table.sort(tItems, function(a, b) return a.dist < b.dist end)
    return { items = tItems }
end

-- =====================================================================
--  VERSION LUA (clients 32 bits)
--  Le DHTML lance un navigateur Chromium : en 32 bits il epuise la memoire
--  du jeu -> crash. Meme liste en VGUI (kit SunsetUI), meme net
--  "SunsetPromo_ListAction". La bande vient de SunsetPromo.LuaPanel
--  (cl_menu.lua, charge avant ce fichier).
-- =====================================================================

local function sendListAction(sCmd, sPid)
    net.Start("SunsetPromo_ListAction")
        net.WriteString(tostring(sCmd))
        net.WriteString(tostring(sPid))
    net.SendToServer()
end

-- Carte d'une entite : titre, distance, modele, 3 boutons
local function listCardLua(vParent, it)
    local SUI = SunsetUI
    local C = SUI.Col
    local F = SunsetPromo.LuaFont
    local iPad = SUI.R(0.65)
    local iBtnH = SUI.R(1.8)
    local iTitleH = draw.GetFontHeight(F("b"))
    local iModelH = draw.GetFontHeight(F("s"))

    local sTitle = tostring(it.title or "")
    if sTitle == "" then sTitle = "(sans titre)" end
    local sDist = tostring(it.dist or 0) .. " m"
    local sModel = tostring(it.model or "")
    local sPid = tostring(it.pid or "")

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(0.5))
    v:SetTall(iPad + iTitleH + SUI.R(0.2) + iModelH + SUI.R(0.5) + iBtnH + iPad)
    v:DockPadding(iPad, 0, iPad, iPad)

    function v:Paint(w)
        SUI.BoxStroke(SUI.R(0.6), 0, 0, w, self:GetTall(), C.CardO, C.StrokeO)
        local iDistW = draw.SimpleText(sDist, F("sb"), w - iPad, iPad + iTitleH / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(SUI.Ellipsis(sTitle, F("b"), w - iPad * 2 - iDistW - SUI.R(0.5)), F("b"), iPad, iPad, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(SUI.Ellipsis(sModel, F("s"), w - iPad * 2), F("s"), iPad, iPad + iTitleH + SUI.R(0.2), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vBtns = SunsetPromo.LuaButtonRow(v, iBtnH)
    vBtns:Dock(BOTTOM)

    local vEdit = vBtns:Add("SUI.Button")
    vEdit:SetStyle("ghost")
    vEdit:SetFontSize(0.78)
    vEdit:SetLabel("Modifier")
    function vEdit:DoClick() sendListAction("edit", sPid) end

    local vGoto = vBtns:Add("SUI.Button")
    vGoto:SetStyle("ghost")
    vGoto:SetFontSize(0.78)
    vGoto:SetLabel("Y aller")
    function vGoto:DoClick() sendListAction("goto", sPid) end

    local vDel = vBtns:Add("SUI.Button")
    vDel:SetStyle("danger")
    vDel:SetFontSize(0.78)
    SunsetPromo.LuaArmButton(vDel, "Supprimer", "Confirmer ?", function()
        sendListAction("delete", sPid)
    end)
    return v
end

local function fillListLua(pnl, payload)
    local SUI = SunsetUI
    local tItems = payload.items or {}
    pnl:SetSub("Liste des entités (" .. #tItems .. ")")

    local vScroll = pnl.vScroll
    vScroll:Clear()
    if #tItems == 0 then
        local vEmpty = SUI.EmptyPanel(vScroll, "box", "Aucune entité de promo sur cette map.", "Clic gauche avec le tool pour en placer une.")
        vEmpty:Dock(TOP)
        vEmpty:SetTall(SUI.R(12))
        return
    end
    for _, it in ipairs(tItems) do
        listCardLua(vScroll, it)
    end
end

local function openListLua(payload)
    local SUI = SunsetUI

    -- deja ouverte -> simple rafraichissement sur place (sans re-animer)
    local pnl = SunsetPromo.ListMenu
    if IsValid(pnl) and pnl.SlideOut and not pnl.bClosing then
        fillListLua(pnl, payload)
        return
    end
    if IsValid(pnl) then pnl:Remove() end

    -- cl_menu.lua absent ou ancien : pas de bande Lua disponible
    if not SunsetPromo.LuaPanel then
        chat.AddText(Color(255, 122, 72), "[Sunset] ", color_white, "Liste des promos indisponible (cl_menu.lua non chargé).")
        return
    end

    pnl = SunsetPromo.LuaPanel("PROMO BOUTIQUE", "Liste des entités")
    SunsetPromo.ListMenu = pnl

    local vHint = SunsetPromo.LuaText(pnl.vFoot, "Modifier ouvre le menu de réglage sur place.\nY aller te téléporte devant l'entité.", "s", SUI.Col.Muted2, true)
    vHint:DockMargin(0, 0, 0, 0)

    function pnl:OnRemoved()
        if SunsetPromo.ListMenu == self then SunsetPromo.ListMenu = nil end
    end

    fillListLua(pnl, payload)
end

local function openList(tItems)
    -- rouvrir la liste ferme le menu d'edition (ce qui annule la session
    -- serveur via son OnRemove, comme une fermeture manuelle)
    if IsValid(SunsetPromo.Menu) then SunsetPromo.Menu:Remove() end

    -- Client 32 bits (SunsetUI) : le DHTML épuise la mémoire -> crash.
    -- Même liste en Lua (VGUI).
    if SunsetUI and SunsetUI.UseLua() then
        openListLua(buildPayload(tItems))
        return
    end

    local payload = buildPayload(tItems)
    local json = string.gsub(util.TableToJSON(payload), "</", "<\\/")

    -- deja ouverte -> simple rafraichissement sans re-animer
    if IsValid(SunsetPromo.ListMenu) then
        SunsetPromo.ListMenu:QueueJavascript("if(window.refresh)refresh(" .. json .. ")")
        return
    end

    local pnl = vgui.Create("DHTML")
    pnl:SetSize(PANEL_W, ScrH())
    pnl:SetPos(ScrW() - PANEL_W, 0)
    pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
    pnl:MakePopup()
    SunsetPromo.ListMenu = pnl

    pnl:AddFunction("gmod", "listaction", function(sCmd, sPid)
        net.Start("SunsetPromo_ListAction")
            net.WriteString(tostring(sCmd))
            net.WriteString(tostring(sPid))
        net.SendToServer()
    end)

    pnl:AddFunction("gmod", "closelist", function()
        SunsetPromo.CloseList()
    end)

    pnl.OnRemove = function(self)
        if SunsetPromo.ListMenu == self then SunsetPromo.ListMenu = nil end
    end
end

net.Receive("SunsetPromo_List", function()
    local tItems = util.JSONToTable(net.ReadString()) or {}
    openList(tItems)
end)
]=])
A("addons/sunseteasy_promo/lua/","sunseteasy_promo/cl_menu.lua",[=[
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    cl_menu.lua : menu d'edition DHTML colle a droite de l'ecran.

    Comme l'outil visuel : le menu ne couvre QUE la bande de droite et
    n'assombrit pas le reste -> on voit l'entite bouger EN DIRECT pendant
    qu'on manipule les sliders (taille / rotation / inclinaison / roulis /
    hauteur). Les valeurs partent au serveur via SunsetPromo_Live,
    throttlees a 60 ms.

    Ouverture : uniquement a la demande du serveur (clic du tool).
    Style Sunset habituel (navy + degrade orange->corail).
]]--

SunsetPromo = SunsetPromo or {}

local C = SunsetPromo.Config
local PANEL_W = 430

-- =====================================================================
--  Gabarit HTML / CSS / JS
-- =====================================================================
local HTML = [==[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
:root{
	--bg0:#0a0d1c;--card:#151a33;
	--tx:#eef0ff;--tx2:#9aa0c3;--tx3:#6e7494;
	--line:rgba(255,255,255,.08);--line2:rgba(255,255,255,.16);
	--surf:rgba(255,255,255,.04);--surf2:rgba(255,255,255,.08);
	--g1:#ffb155;--g2:#ff7a48;--g3:#ff4d6d;--green:#2ee6a8;--red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;}
html,body{width:100%;height:100%;overflow:hidden;background:transparent;
	font-family:'Plus Jakarta Sans','Segoe UI',Arial,sans-serif;color:var(--tx);
	-webkit-font-smoothing:antialiased;font-size:13px;}
#app{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;flex-direction:column;
	background:linear-gradient(180deg,rgba(16,21,45,.97) 0%,rgba(9,12,26,.97) 100%);
	border-left:1px solid var(--line2);
	transform:translateX(105%);transition:transform .2s ease;}
body.show #app{transform:translateX(0);}

/* ---- Header ---- */
#head{padding:16px 18px 14px;border-bottom:1px solid var(--line);
	display:flex;align-items:flex-start;justify-content:space-between;gap:10px;flex:0 0 auto;}
#head h1{font-size:16px;font-weight:800;letter-spacing:.4px;
	background:linear-gradient(90deg,var(--g1),var(--g3));-webkit-background-clip:text;
	-webkit-text-fill-color:transparent;}
#head .sub{font-size:10px;color:var(--tx3);margin-top:4px;letter-spacing:2.2px;text-transform:uppercase;}
#close{width:30px;height:30px;border-radius:8px;background:var(--surf);flex:0 0 auto;
	display:flex;align-items:center;justify-content:center;cursor:pointer;color:var(--tx2);
	font-size:14px;transition:.12s;}
#close:hover{background:var(--red);color:#fff;}

/* ---- Contenu ---- */
#content{flex:1;overflow-y:auto;padding:14px 18px 4px;}
#content::-webkit-scrollbar{width:7px;}
#content::-webkit-scrollbar-thumb{background:rgba(255,255,255,.13);border-radius:4px;}

.card{background:var(--surf);border:1px solid var(--line);border-radius:12px;
	padding:12px 13px;margin-bottom:11px;}
.chead{display:flex;align-items:center;gap:9px;font-size:12.5px;font-weight:700;
	letter-spacing:.3px;margin-bottom:4px;}
.chead .ic{width:21px;height:21px;border-radius:6px;flex:0 0 auto;display:flex;
	align-items:center;justify-content:center;font-size:10px;font-weight:800;color:#20121a;
	background:linear-gradient(140deg,var(--g1),var(--g3));}
.note{font-size:10.5px;color:var(--tx3);line-height:1.45;margin-top:7px;}

/* ---- Champs texte ---- */
.field{margin-top:8px;}
.field .flab{display:flex;align-items:baseline;justify-content:space-between;margin-bottom:5px;}
.field .flab span{font-size:11.5px;color:var(--tx2);font-weight:600;}
.field .flab i{font-style:normal;font-size:10px;color:var(--tx3);}
input[type=text],textarea{width:100%;background:rgba(0,0,0,.28);border:1px solid var(--line2);
	border-radius:8px;color:var(--tx);font-family:inherit;font-size:12px;padding:8px 10px;
	outline:none;transition:border-color .12s;}
input[type=text]:focus,textarea:focus{border-color:var(--g2);}
input.bad,textarea.bad{border-color:var(--red) !important;}
textarea{resize:none;height:74px;line-height:1.45;}
.mrow{display:flex;gap:7px;margin-top:8px;}
.mrow input{flex:1;font-family:Consolas,monospace;font-size:11px;}
.mbtn{flex:0 0 auto;padding:8px 13px;border-radius:8px;font-size:11.5px;font-weight:700;
	cursor:pointer;border:1px solid var(--line2);color:var(--tx);background:var(--surf2);
	transition:.12s;user-select:none;display:flex;align-items:center;}
.mbtn:hover{border-color:var(--g2);color:#fff;}
.rotrow{display:flex;gap:7px;}
.rotrow .mbtn{flex:1;justify-content:center;}

/* ---- Ligne de reglage ---- */
.row{padding:9px 0 3px;border-top:1px solid rgba(255,255,255,.05);}
.row:first-child{border-top:none;}
.row .lab{display:flex;align-items:baseline;justify-content:space-between;gap:10px;margin-bottom:6px;}
.row .lab span{font-size:12px;color:var(--tx2);font-weight:600;}
.row .lab b{font-size:12px;color:var(--g1);font-weight:800;min-width:52px;text-align:right;
	cursor:pointer;border-bottom:1px dotted transparent;}
.row .lab b:hover{border-bottom-color:var(--g2);}
.valinput{width:64px;background:rgba(0,0,0,.35);border:1px solid var(--g2);border-radius:6px;
	color:var(--g1);font-weight:800;font-size:12px;text-align:right;padding:2px 6px;
	outline:none;font-family:inherit;}
.srow{display:flex;align-items:center;gap:9px;}
.srow input[type=range]{flex:1;}
.rst{width:22px;height:22px;flex:0 0 auto;border:1px solid var(--line2);border-radius:6px;
	display:flex;align-items:center;justify-content:center;cursor:pointer;
	color:var(--tx3);font-size:12px;line-height:1;user-select:none;transition:.12s;}
.rst:hover{color:#fff;border-color:var(--g2);background:var(--surf2);}
input[type=range]{-webkit-appearance:none;width:100%;height:4px;border-radius:3px;
	background:rgba(255,255,255,.14);outline:none;display:block;}
input[type=range]::-webkit-slider-thumb{-webkit-appearance:none;width:13px;height:13px;
	border-radius:50%;background:#fff;cursor:pointer;box-shadow:0 0 0 3px rgba(255,122,72,.5);}

/* ---- Pied ---- */
#foot{flex:0 0 auto;padding:12px 18px 14px;border-top:1px solid var(--line);
	background:rgba(6,8,18,.55);}
.btnrow{display:flex;gap:8px;}
.btnrow + .btnrow{margin-top:8px;}
.btn{flex:1;text-align:center;padding:10px 12px;border-radius:9px;font-size:12px;font-weight:700;
	cursor:pointer;border:1px solid var(--line2);color:var(--tx);background:var(--surf);
	transition:.12s;user-select:none;}
.btn:hover{background:var(--surf2);}
.btn.grad{border:none;background:linear-gradient(90deg,var(--g1),var(--g2),var(--g3));color:#20121a;}
.btn.danger{color:var(--red);border-color:rgba(255,93,108,.35);}
.btn.danger:hover,.btn.danger.arm{background:var(--red);color:#fff;border-color:transparent;}
.hint{font-size:10.5px;color:var(--tx3);text-align:center;margin-top:9px;line-height:1.45;}
.hidden{display:none !important;}
</style></head>
<body>
<div id="app">
	<div id="head">
		<div>
			<h1 id="title">PROMO BOUTIQUE</h1>
			<div class="sub" id="subtitle">Nouvelle entite</div>
		</div>
		<div id="close">X</div>
	</div>
	<div id="content">

		<div class="card">
			<div class="chead"><div class="ic">M</div><div>Modele</div></div>
			<div class="mrow">
				<input type="text" id="model" spellcheck="false"
					placeholder="models/props_junk/wood_crate001a.mdl">
				<div class="mbtn" id="applymodel">Appliquer</div>
			</div>
			<div class="note">Chemin complet du modele (models/...). Il s'applique
				en direct sur l'entite.</div>
		</div>

		<div class="card">
			<div class="chead"><div class="ic">R</div><div>Reglages</div></div>
			<div id="sliders"></div>
		</div>

		<div class="card">
			<div class="chead"><div class="ic">T</div><div>Texte</div></div>
			<div class="field">
				<div class="flab"><span>Titre</span><i id="tcount"></i></div>
				<input type="text" id="ftitle" spellcheck="false" placeholder="Ex : Pack AK-47 Doree">
			</div>
			<div class="field">
				<div class="flab"><span>Description</span><i id="dcount"></i></div>
				<textarea id="fdescr" spellcheck="false"
					placeholder="Ce que verra le joueur dans la fiche produit..."></textarea>
			</div>
		</div>

		<div class="card">
			<div class="chead"><div class="ic">B</div><div>Boutique</div></div>
			<div class="field">
				<div class="flab"><span>Prix affiche</span></div>
				<input type="text" id="fprice" spellcheck="false" placeholder="Ex : 9,99 EUR">
			</div>
			<div class="field">
				<div class="flab"><span>Lien du produit boutique</span></div>
				<input type="text" id="flink" spellcheck="false" style="font-family:Consolas,monospace;font-size:11px;"
					placeholder="https://sunsetgames.fr/boutique/...">
			</div>
			<div class="note">Le bouton Acheter de la fiche envoie le joueur sur ce
				lien (avec un avertissement site externe). Vide = bouton indisponible.</div>
		</div>

	</div>
	<div id="foot">
		<div class="btnrow">
			<div class="btn" id="cancel">Annuler</div>
			<div class="btn grad" id="save">Creer</div>
		</div>
		<div class="btnrow" id="delrow">
			<div class="btn danger" id="del">Supprimer l'entite</div>
		</div>
		<div class="hint">Les sliders bougent l'entite en direct.<br>
			Rien n'est sauvegarde tant que tu n'enregistres pas.</div>
	</div>
</div>

<script>
var P = __PAYLOAD__;

function esc(s){return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function el(tag,cls,html){var d=document.createElement(tag);if(cls)d.className=cls;if(html!=null)d.innerHTML=html;return d;}
var DEG='\u00B0';

function fillTrack(inp){
	var mn=parseFloat(inp.min),mx=parseFloat(inp.max),v=parseFloat(inp.value);
	var p=mx>mn?((v-mn)/(mx-mn)*100):0;
	inp.style.background='linear-gradient(90deg,#ff7a48 '+p+'%,rgba(255,255,255,.14) '+p+'%)';
}

/* -------- Sliders (cle -> gmod.live) -------- */
/* Saisie directe : clic sur la valeur -> petit champ texte. Entree ou clic
   ailleurs applique (borne min/max), Echap annule. Les sliders sont trop
   imprecis pour viser un chiffre exact. */
function makeEditable(val,getRaw,setRaw,toDisplay){
	val.title='Clique pour taper la valeur';
	val.onclick=function(){
		if(val.style.display==='none')return;
		var inp2=document.createElement('input');
		inp2.type='text';inp2.className='valinput';
		inp2.value=toDisplay(getRaw());
		val.style.display='none';
		val.parentNode.insertBefore(inp2,val);
		inp2.focus();inp2.select();
		function done(apply){
			inp2.onblur=null;
			if(apply){
				var t=parseFloat(String(inp2.value).replace(',','.'));
				if(!isNaN(t))setRaw(t);
			}
			inp2.parentNode.removeChild(inp2);
			val.style.display='';
		}
		inp2.onblur=function(){done(true);};
		inp2.onkeydown=function(e){
			e.stopPropagation();
			if(e.key==='Enter')done(true);
			else if(e.key==='Escape')done(false);
		};
	};
}

var SLIDERS=[
	{key:'scale', label:'Taille',      min:P.lim.smin, max:P.lim.smax, def:100, mult:100,
		fmt:function(v){return 'x'+(v/100).toFixed(2);}},
	{key:'yaw',   label:'Rotation',    min:0,    max:360, def:0, fmt:function(v){return v+DEG;}},
	{key:'pitch', label:'Inclinaison', min:-90,  max:90,  def:0, fmt:function(v){return v+DEG;}},
	{key:'roll',  label:'Roulis',      min:-180, max:180, def:0, fmt:function(v){return v+DEG;}},
	{key:'hoff',  label:'Hauteur',     min:P.lim.hmin, max:P.lim.hmax, def:0,
		fmt:function(v){return (v>0?'+':'')+v;}},
	{key:'side',  label:'Gauche / Droite', min:-P.lim.shift, max:P.lim.shift, def:0,
		fmt:function(v){return v===0?'0':(v>0?v+' D':(-v)+' G');}},
	{key:'fwd',   label:'Avancer / Reculer', min:-P.lim.shift, max:P.lim.shift, def:0,
		fmt:function(v){return v===0?'0':(v>0?v+' A':(-v)+' R');}},
	{key:'titleh', label:'Hauteur du titre', min:P.lim.thmin, max:P.lim.thmax, def:0,
		fmt:function(v){return (v>0?'+':'')+v;}},
	{key:'tside', label:'Titre gauche / droite', min:-P.lim.shift, max:P.lim.shift, def:0,
		fmt:function(v){return v===0?'0':(v>0?v+' D':(-v)+' G');}},
	{key:'titlesize', label:'Taille du titre', min:P.lim.tsmin, max:P.lim.tsmax, def:100,
		fmt:function(v){return v+'%';}}
];

function makeSlider(s){
	var row=el('div','row');
	var lab=el('div','lab');
	var val=el('b',null,s.fmt(P[s.key]));
	lab.appendChild(el('span',null,esc(s.label)));
	lab.appendChild(val);
	row.appendChild(lab);
	var inp=document.createElement('input');
	inp.type='range';inp.min=s.min;inp.max=s.max;inp.step=1;inp.value=P[s.key];
	function setVal(v){
		P[s.key]=v;
		val.textContent=s.fmt(v);
		fillTrack(inp);
		gmod.live(s.key,v);
	}
	inp.oninput=function(){setVal(parseFloat(inp.value));};
	var mult=s.mult||1;
	makeEditable(val,
		function(){return P[s.key];},
		function(t){
			var raw=Math.round(t*mult);
			raw=Math.max(s.min,Math.min(s.max,raw));
			inp.value=raw;
			setVal(raw);
		},
		function(raw){return mult===1?String(raw):String(raw/mult);});
	var srow=el('div','srow');
	srow.appendChild(inp);
	var rst=el('div','rst');
	rst.textContent='\u21BA';
	rst.title='Remettre a '+s.fmt(s.def);
	rst.onclick=function(){
		inp.value=s.def;
		setVal(s.def);
	};
	srow.appendChild(rst);
	row.appendChild(srow);
	fillTrack(inp);
	return row;
}

var box=document.getElementById('sliders');
SLIDERS.forEach(function(s){box.appendChild(makeSlider(s));});

/* -------- Rotation du titre : boutons crantes a 90 degres -------- */
(function(){
	var row=el('div','row');
	var lab=el('div','lab');
	var val=el('b',null,Math.round(P.titleyaw)+DEG);
	lab.appendChild(el('span',null,'Rotation du titre'));
	lab.appendChild(val);
	row.appendChild(lab);
	var btns=el('div','rotrow');
	/* Crante sur les angles de base GMod (0/90/180/270) : un titre pose a
	   24 ou 235 degres saute d'abord au multiple de 90 le plus proche dans
	   le sens du clic, puis tourne par pas de 90. */
	function turn(d){
		var m=P.titleyaw/90;
		var v=(d>0?Math.ceil(m+1e-6):Math.floor(m-1e-6))*90;
		P.titleyaw=((v%360)+360)%360;
		val.textContent=Math.round(P.titleyaw)+DEG;
		gmod.live('titleyaw',P.titleyaw);
	}
	makeEditable(val,
		function(){return P.titleyaw;},
		function(t){
			P.titleyaw=((Math.round(t)%360)+360)%360;
			val.textContent=Math.round(P.titleyaw)+DEG;
			gmod.live('titleyaw',P.titleyaw);
		},
		function(v){return String(Math.round(v));});
	var b1=el('div','mbtn rot','-90'+DEG);
	b1.onclick=function(){turn(-90);};
	var b2=el('div','mbtn rot','+90'+DEG);
	b2.onclick=function(){turn(90);};
	btns.appendChild(b1);btns.appendChild(b2);
	row.appendChild(btns);
	box.appendChild(row);
})();

/* -------- Modele -------- */
var modelInp=document.getElementById('model');
modelInp.value=P.model||'';
function applyModel(){
	var m=modelInp.value.replace(/^\s+|\s+$/g,'');
	if(!m){modelInp.className='bad';return;}
	modelInp.className='';
	gmod.model(m);
}
document.getElementById('applymodel').onclick=applyModel;
modelInp.onkeydown=function(e){if(e.key==='Enter')applyModel();};

/* -------- Textes + compteurs -------- */
var tInp=document.getElementById('ftitle'),dInp=document.getElementById('fdescr');
var pInp=document.getElementById('fprice'),lInp=document.getElementById('flink');
tInp.maxLength=P.lim.tmax;dInp.maxLength=P.lim.dmax;
pInp.maxLength=P.lim.pmax;lInp.maxLength=P.lim.lmax;
tInp.value=P.title||'';dInp.value=P.descr||'';
pInp.value=P.price||'';lInp.value=P.link||'';
lInp.oninput=function(){lInp.className='';};
function counters(){
	document.getElementById('tcount').textContent=tInp.value.length+'/'+P.lim.tmax;
	document.getElementById('dcount').textContent=dInp.value.length+'/'+P.lim.dmax;
}
tInp.oninput=function(){tInp.className='';counters();};
dInp.oninput=counters;
counters();

/* -------- Entete / boutons selon nouveau ou existant -------- */
if(!P.isNew){
	document.getElementById('subtitle').textContent='Modification';
	document.getElementById('save').textContent='Enregistrer';
}else{
	document.getElementById('delrow').classList.add('hidden');
}

document.getElementById('save').onclick=function(){
	var title=tInp.value.replace(/^\s+|\s+$/g,'');
	if(!title){tInp.className='bad';tInp.focus();return;}
	var link=lInp.value.replace(/^\s+|\s+$/g,'');
	if(link&&!/^https?:\/\//i.test(link)){lInp.className='bad';lInp.focus();return;}
	gmod.action('save',JSON.stringify({title:title,descr:dInp.value,price:pInp.value,link:link}));
};

document.getElementById('cancel').onclick=function(){gmod.action('cancel','');};
document.getElementById('close').onclick=function(){gmod.action('cancel','');};

/* Supprimer : premier clic arme, second confirme (3 s pour se raviser). */
var delBtn=document.getElementById('del'),delArmed=false,delTimer=null;
delBtn.onclick=function(){
	if(!delArmed){
		delArmed=true;
		delBtn.classList.add('arm');
		delBtn.textContent='Confirmer la suppression ?';
		delTimer=setTimeout(function(){
			delArmed=false;
			delBtn.classList.remove('arm');
			delBtn.textContent="Supprimer l'entite";
		},3000);
		return;
	}
	clearTimeout(delTimer);
	gmod.action('delete','');
};

document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.action('cancel','');});

window.closeUI=function(){document.body.classList.remove('show');};

setTimeout(function(){document.body.classList.add('show');},15);
</script>
</body></html>
]==]

-- =====================================================================
--  Ouverture / fermeture
-- =====================================================================

-- Etat courant des sliders (unites d'affichage) + envoi throttle.
local liveState = nil
local liveDirty = false

local function sendLive()
    if not liveState then return end
    net.Start("SunsetPromo_Live")
        net.WriteFloat(liveState.scale / 100)
        net.WriteFloat(liveState.pitch)
        net.WriteFloat(liveState.yaw)
        net.WriteFloat(liveState.roll)
        net.WriteFloat(liveState.hoff)
        net.WriteFloat(liveState.side)
        net.WriteFloat(liveState.fwd)
        net.WriteFloat(liveState.titleh)
        net.WriteFloat(liveState.tside)
        net.WriteFloat(liveState.titleyaw)
        net.WriteFloat(liveState.titlesize)
    net.SendToServer()
end

local function sendAction(sCmd, sArg)
    net.Start("SunsetPromo_Action")
        net.WriteString(sCmd)
        net.WriteString(sArg or "")
    net.SendToServer()
end

local function closePanel(bFromServer)
    local pnl = SunsetPromo.Menu
    if not IsValid(pnl) then return end
    pnl.ClosedByServer = bFromServer and true or nil
    -- Version Lua (32 bits) : glissement vers la droite puis Remove
    if pnl.SlideOut then pnl:SlideOut() return end
    pnl:QueueJavascript("if(window.closeUI)closeUI()")
    timer.Simple(0.22, function() if IsValid(pnl) then pnl:Remove() end end)
end

-- =====================================================================
--  VERSION LUA (clients 32 bits)
--  En 32 bits, le DHTML lance un navigateur Chromium qui epuise la memoire
--  du jeu -> crash. Meme menu en VGUI avec le kit SunsetUI, memes envois
--  reseau : sendAction(...) et liveState/liveDirty + timer SunsetPromo_Live.
--  SunsetUI est resolu dans les fonctions (la lib peut se charger apres).
--  SunsetPromo.LuaPanel / LuaFont / LuaText servent aussi a cl_list.lua.
-- =====================================================================

-- Polices : peu de combinaisons (partagees avec le reste du kit)
local tLuaFontDefs = {
    h1 = { "Bold", 1 },
    b  = { "Bold", 0.78 },
    m  = { "Medium", 0.72 },
    s  = { "Medium", 0.62 },
    sb = { "Bold", 0.62 },
}
local tLuaFonts = {}

local function F(sKey)
    local sFont = tLuaFonts[sKey]
    if sFont then return sFont end
    local t = tLuaFontDefs[sKey] or tLuaFontDefs.m
    sFont = SunsetUI.Font(t[1], t[2])
    tLuaFonts[sKey] = sFont
    return sFont
end
SunsetPromo.LuaFont = F

hook.Add("OnScreenSizeChanged", "SunsetPromo:LuaFonts", function()
    tLuaFonts = {}
end)

-- Couleurs propres a la bande (creees une fois)
local cLuaTop   = Color(16, 21, 45, 248)  -- rgba(16,21,45,.97)
local cLuaBot   = Color(9, 12, 26, 248)   -- rgba(9,12,26,.97)
local cLuaFoot  = Color(6, 8, 18, 140)    -- rgba(6,8,18,.55)
local cLuaRow   = Color(255, 255, 255, 13)
local cLuaTrack = Color(255, 255, 255, 36)
local cLuaRing  = Color(255, 122, 72, 128)

-- ---------------------------------------------------------------------
--  Slider maison (le kit n'en a pas) : valeurs entieres, glisser-deposer
-- ---------------------------------------------------------------------
local SLIDER = {}

function SLIDER:Init()
    self.iMin, self.iMax, self.iValue = 0, 100, 0
    self:SetCursor("hand")
end

function SLIDER:SetRange(iMin, iMax) self.iMin, self.iMax = iMin, iMax end
function SLIDER:SetValue(v) self.iValue = math.Clamp(math.Round(tonumber(v) or 0), self.iMin, self.iMax) end
function SLIDER:GetValue() return self.iValue end

function SLIDER:UpdateFromCursor()
    local w, h = self:GetSize()
    local iPad = math.floor(h / 2)
    local x = self:CursorPos()
    local f = math.Clamp((x - iPad) / math.max(w - iPad * 2, 1), 0, 1)
    local v = math.Round(self.iMin + f * (self.iMax - self.iMin))
    if v ~= self.iValue then
        self.iValue = v
        if self.OnValueChanged then self:OnValueChanged(v) end
    end
end

function SLIDER:OnMousePressed(iCode)
    if iCode ~= MOUSE_LEFT then return end
    self.bDrag = true
    self:MouseCapture(true)
    self:UpdateFromCursor()
end

function SLIDER:OnMouseReleased(iCode)
    if iCode ~= MOUSE_LEFT then return end
    self.bDrag = false
    self:MouseCapture(false)
end

function SLIDER:Think()
    if not self.bDrag then return end
    if not input.IsMouseDown(MOUSE_LEFT) then
        self.bDrag = false
        self:MouseCapture(false)
        return
    end
    self:UpdateFromCursor()
end

function SLIDER:Paint(w, h)
    local SUI = SunsetUI
    local iPad = math.floor(h / 2)
    local iTrack = math.max(2, math.Round(h * 0.2))
    local y = math.floor((h - iTrack) / 2)
    local iRange = self.iMax - self.iMin
    local f = iRange > 0 and (self.iValue - self.iMin) / iRange or 0
    local iFill = math.Round((w - iPad * 2) * f)
    local r = math.floor(iTrack / 2)
    draw.RoundedBox(r, iPad, y, w - iPad * 2, iTrack, cLuaTrack)
    if iFill > 0 then draw.RoundedBox(r, iPad, y, iFill, iTrack, SUI.Col.Acc2) end
    local iKnob = math.floor(h * 0.3)
    SUI.Disc(iPad + iFill, h / 2, iKnob + math.max(2, math.Round(iKnob * 0.45)), cLuaRing)
    SUI.Disc(iPad + iFill, h / 2, iKnob, SUI.Col.White)
    return true
end

vgui.Register("SunsetPromo.Slider", SLIDER, "DPanel")

-- Valeur cliquable a droite d'un libelle (clic -> saisie directe)
local VALUE = {}

function VALUE:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.sVal = ""
end

function VALUE:SetVal(s) self.sVal = s end

function VALUE:Paint(w, h)
    local SUI = SunsetUI
    local sFont = F("b")
    local tw = draw.SimpleText(self.sVal, sFont, w, h / 2, SUI.Col.Acc1, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    if self:IsHovered() then
        surface.SetDrawColor(SUI.Col.Acc2)
        surface.DrawRect(w - tw, math.floor(h / 2 + draw.GetFontHeight(sFont) / 2), tw, 1)
    end
    return true
end

vgui.Register("SunsetPromo.Value", VALUE, "DButton")

-- Texte enveloppe (hauteur automatique), centre ou aligne a gauche
function SunsetPromo.LuaText(vParent, sText, sFontKey, cColor, bCenter)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetMouseInputEnabled(false)
    v:SetTall(1)
    v.sText = sText
    function v:SetTextValue(s) self.sText = s self:InvalidateLayout() end
    function v:PerformLayout(w, h)
        if w <= 0 then return end
        local sFont = F(sFontKey)
        self.tLines = SunsetUI.Wrap(self.sText, sFont, w)
        self.iLine = math.Round(draw.GetFontHeight(sFont) * 1.3)
        local iH = #self.tLines * self.iLine
        if h ~= iH then self:SetTall(iH) end
    end
    function v:Paint(w)
        local tLines = self.tLines
        if not tLines then return end
        local sFont = F(sFontKey)
        local x = bCenter and w / 2 or 0
        local iAlign = bCenter and TEXT_ALIGN_CENTER or TEXT_ALIGN_LEFT
        for i = 1, #tLines do
            draw.SimpleText(tLines[i], sFont, x, (i - 1) * self.iLine, cColor, iAlign, TEXT_ALIGN_TOP)
        end
    end
    return v
end

-- Panneau "auto-hauteur" : suit la hauteur de ses enfants dockes en haut
local function autoHeight(v)
    function v:PerformLayout()
        self:SizeToChildren(false, true)
        local _, _, _, iB = self:GetDockPadding()
        self:SetTall(self:GetTall() + iB)
    end
end
SunsetPromo.LuaAutoHeight = autoHeight

--[[
    Bande laterale droite (meme gabarit que le HTML : toute la hauteur,
    glisse depuis la droite, n'assombrit pas le reste de l'ecran).
    Renvoie le panel ; pnl.vScroll = contenu defilant, pnl.vFoot = pied.
    pnl:Close() (Echap, bouton X) = pnl:SlideOut() par defaut.
    pnl.OnRemoved(self) appele a la suppression.
]]
function SunsetPromo.LuaPanel(sTitle, sSub)
    local SUI = SunsetUI
    local C = SUI.Col
    local iW = math.min(SUI.R(21), math.floor(ScrW() * 0.5))

    local pnl = vgui.Create("EditablePanel")
    pnl:SetSize(iW, ScrH())
    pnl:SetPos(ScrW(), 0)
    pnl:MakePopup()
    pnl:MoveTo(ScrW() - iW, 0, 0.2, 0, 0.6)
    pnl.iRadius = 0 -- pour SunsetUI.Modal
    pnl.sTitle = sTitle
    pnl.sSub = SUI.Upper(sSub or "")
    SUI.PushMenu(pnl)

    function pnl:SetSub(s) self.sSub = SUI.Upper(s or "") end

    function pnl:Paint(w, h)
        SUI.GradientV(0, 0, 0, w, h, cLuaTop, cLuaBot)
        surface.SetDrawColor(C.Stroke2O)
        surface.DrawRect(0, 0, 1, h)
    end

    -- En-tete : titre + sous-titre + bouton X
    local vHead = pnl:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(3.6))
    function vHead:Paint(w, h)
        local x, y = SUI.R(0.9), SUI.R(0.75)
        draw.SimpleText(pnl.sTitle, F("h1"), x, y, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(pnl.sSub, F("sb"), x, y + draw.GetFontHeight(F("h1")) + SUI.R(0.15), C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w, 1)
    end

    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetSize(SUI.R(1.6), SUI.R(1.6))
    function vClose:DoClick() pnl:Close() end
    function vHead:PerformLayout(w)
        vClose:SetPos(w - SUI.R(0.9) - vClose:GetWide(), SUI.R(0.75))
    end

    -- Pied (hauteur auto). Place reservee en bas pour l'avis "menu 32 bits".
    local vFoot = pnl:Add("DPanel")
    vFoot:Dock(BOTTOM)
    local iNotice = SUI.Notice32 and SUI.R(2.9) or 0
    vFoot:DockPadding(SUI.R(0.9), SUI.R(0.7), SUI.R(0.9), SUI.R(0.7) + iNotice)
    function vFoot:Paint(w, h)
        surface.SetDrawColor(cLuaFoot)
        surface.DrawRect(1, 0, w - 1, h)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(1, 0, w - 1, 1)
    end
    autoHeight(vFoot)

    -- Contenu defilant (docke en dernier : prend le reste)
    local vScroll = pnl:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    vScroll:DockMargin(SUI.R(0.9), SUI.R(0.7), SUI.R(0.5), SUI.R(0.3))

    function pnl:SlideOut()
        if self.bClosing then return end
        self.bClosing = true
        SUI.PopMenu(self)
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        self:Stop()
        self:MoveTo(ScrW(), 0, 0.2, 0, -1, function()
            if IsValid(self) then self:Remove() end
        end)
    end
    pnl.Close = pnl.SlideOut

    function pnl:OnRemove()
        SUI.PopMenu(self)
        if self.OnRemoved then self:OnRemoved() end
    end

    if SUI.Notice32 then SUI.Notice32(pnl) end

    pnl.vScroll, pnl.vFoot = vScroll, vFoot
    return pnl
end

-- Bouton "deux clics" : 1er clic arme (libelle de confirmation), 2e valide.
-- Se desarme seul apres 3 s, comme le HTML.
function SunsetPromo.LuaArmButton(vBtn, sLabel, sConfirm, fnConfirm)
    vBtn:SetLabel(sLabel)
    function vBtn:DoClick()
        if not self.fArmed then
            self.fArmed = RealTime() + 3
            self:SetLabel(sConfirm)
            self.cTextOverride = SunsetUI.Col.White
            return
        end
        self.fArmed = nil
        self:SetLabel(sLabel)
        self.cTextOverride = nil
        fnConfirm()
    end
    function vBtn:Think()
        if self.fArmed and RealTime() > self.fArmed then
            self.fArmed = nil
            self:SetLabel(sLabel)
            self.cTextOverride = nil
        end
    end
end

-- Rangee de boutons de largeur egale (docke en haut)
local function buttonRow(vParent, iTall, iMarginTop)
    local SUI = SunsetUI
    local vRow = vParent:Add("DPanel")
    vRow:Dock(TOP)
    vRow:DockMargin(0, iMarginTop or 0, 0, 0)
    vRow:SetTall(iTall)
    vRow:SetPaintBackground(false)
    function vRow:Paint() end
    function vRow:PerformLayout(w, h)
        local tKids = self:GetChildren()
        local n = #tKids
        if n == 0 then return end
        local iGap = SUI.R(0.4)
        local iW = math.floor((w - iGap * (n - 1)) / n)
        for i, v in ipairs(tKids) do
            v:SetPos((i - 1) * (iW + iGap), 0)
            v:SetSize(i == n and (w - (i - 1) * (iW + iGap)) or iW, h)
        end
    end
    return vRow
end
SunsetPromo.LuaButtonRow = buttonRow

-- Saisie directe d'une valeur (clic sur le chiffre) : Entree ou perte du
-- focus applique, la valeur est bornee par l'appelant.
local function startValueEdit(vVal, sInit, fnApply)
    local SUI = SunsetUI
    if IsValid(vVal.vEdit) then return end
    local vRow = vVal:GetParent()
    local e = vRow:Add("SUI.Entry")
    e:SetFontSize(0.72)
    local iW = math.max(vVal:GetWide(), SUI.R(4))
    e:SetSize(iW, vVal:GetTall())
    local vx, vy = vVal:GetPos()
    e:SetPos(vx + vVal:GetWide() - iW, vy)
    e:SetFilter(function(sChar) return string.find(sChar, "^[%d%.,%-]$") ~= nil end)
    e:SetValue(sInit)
    vVal:SetVisible(false)
    vVal.vEdit = e

    local bDone = false
    local function done(bApply)
        if bDone then return end
        bDone = true
        if bApply then
            local t = tonumber((string.gsub(e:GetValue(), ",", ".")))
            if t then fnApply(t) end
        end
        if IsValid(vVal) then vVal:SetVisible(true) vVal.vEdit = nil end
        e:Remove()
    end
    function e:OnEnter() done(true) end
    e.fStart = RealTime()
    function e:Think()
        if RealTime() - self.fStart > 0.15 and not self:HasFocus() then done(true) end
    end

    e:RequestFocus()
    e.vEntry:SelectAllText(true)
end

-- Ligne de reglage : libelle, valeur cliquable, slider, bouton de remise a zero
local function luaSliderRow(vParent, s, P, fnLive, bFirst)
    local SUI = SunsetUI
    local C = SUI.Col
    local iMult = s.mult or 1
    local iLabH, iSlH, iGap = SUI.R(1.3), SUI.R(1.1), SUI.R(0.15)

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(iLabH + iGap + iSlH + SUI.R(0.45))
    function v:Paint(w)
        if not bFirst then
            surface.SetDrawColor(cLuaRow)
            surface.DrawRect(0, 0, w, 1)
        end
        draw.SimpleText(s.label, F("m"), 0, SUI.R(0.2) + iLabH / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vSl = v:Add("SunsetPromo.Slider")
    vSl:SetRange(s.min, s.max)
    vSl:SetValue(P[s.key])

    local vVal = v:Add("SunsetPromo.Value")
    vVal:SetVal(s.fmt(P[s.key]))

    local vRst = v:Add("SUI.Button")
    vRst:SetStyle("icon")
    vRst:SetIcon("refresh")
    vRst:SetRadius(SUI.R(0.35))

    local function setVal(iVal)
        P[s.key] = iVal
        vVal:SetVal(s.fmt(iVal))
        fnLive(s.key, iVal)
    end

    function vSl:OnValueChanged(iVal) setVal(iVal) end
    function vRst:DoClick()
        vSl:SetValue(s.def)
        setVal(vSl:GetValue())
    end
    function vVal:DoClick()
        local fCur = P[s.key]
        startValueEdit(self, iMult == 1 and tostring(fCur) or tostring(fCur / iMult), function(t)
            local iRaw = math.Clamp(math.Round(t * iMult), s.min, s.max)
            vSl:SetValue(iRaw)
            setVal(iRaw)
        end)
    end

    function v:PerformLayout(w)
        local iVw = SUI.R(4.5)
        vVal:SetPos(w - iVw, SUI.R(0.2))
        vVal:SetSize(iVw, iLabH)
        local y = SUI.R(0.2) + iLabH + iGap
        vRst:SetSize(iSlH, iSlH)
        vRst:SetPos(w - iSlH, y)
        vSl:SetPos(0, y)
        vSl:SetSize(w - iSlH - SUI.R(0.5), iSlH)
    end
    return v
end

-- Carte avec en-tete (icone + titre), hauteur auto
local function luaCard(vParent, sIcon, sTitle)
    local SUI = SunsetUI
    local v = vParent:Add("SUI.Card")
    v:Dock(TOP)
    v:DockMargin(0, 0, 0, SUI.R(0.6))
    v:SetHeader(sIcon, sTitle)
    local iPad = SUI.R(0.8)
    v:DockPadding(iPad, SUI.R(2.9) + SUI.R(0.4), iPad, iPad)
    autoHeight(v)
    return v
end

-- Libelle de champ avec compteur optionnel a droite
local function fieldLabel(vParent, sLabel, iMarginTop)
    local SUI = SunsetUI
    local C = SUI.Col
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:DockMargin(0, iMarginTop or 0, 0, SUI.R(0.25))
    v:SetTall(SUI.R(1.1))
    v.sCount = nil
    function v:Paint(w, h)
        draw.SimpleText(sLabel, F("m"), 0, h / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if self.sCount then
            draw.SimpleText(self.sCount, F("s"), w, h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    return v
end

local function luaEntry(vParent, sPlaceholder, iMaxLen, iTall)
    local SUI = SunsetUI
    local e = vParent:Add("SUI.Entry")
    e:Dock(TOP)
    e:SetTall(iTall or SUI.R(1.9))
    e:SetFontSize(0.72)
    if sPlaceholder then e:SetPlaceholder(sPlaceholder) end
    if iMaxLen then e:SetMaxLength(iMaxLen) end
    return e
end

local DEG = "°"

local function signed(v) return (v > 0 and "+" or "") .. v end
local function sideFmt(sPlus, sMinus)
    return function(v)
        if v == 0 then return "0" end
        if v > 0 then return v .. " " .. sPlus end
        return (-v) .. " " .. sMinus
    end
end

local function openMenuLua(P)
    local SUI = SunsetUI
    local C = SUI.Col
    local L = P.lim

    local pnl = SunsetPromo.LuaPanel("PROMO BOUTIQUE", P.isNew and "Nouvelle entité" or "Modification")
    SunsetPromo.Menu = pnl

    -- Slider bouge -> on note, le timer envoie au plus toutes les 60 ms
    local function live(sKey, fValue)
        if not liveState or liveState[sKey] == nil then return end
        liveState[sKey] = fValue
        liveDirty = true
    end

    local vScroll = pnl.vScroll

    -- ---- Modele ----
    local vModelCard = luaCard(vScroll, "box", "Modèle")
    local vMRow = vModelCard:Add("DPanel")
    vMRow:Dock(TOP)
    vMRow:SetTall(SUI.R(1.9))
    vMRow:SetPaintBackground(false)
    function vMRow:Paint() end

    local vApply = vMRow:Add("SUI.Button")
    vApply:Dock(RIGHT)
    vApply:DockMargin(SUI.R(0.4), 0, 0, 0)
    vApply:SetStyle("ghost")
    vApply:SetFontSize(0.78)
    vApply:SetLabel("Appliquer")
    vApply:SizeToLabel()

    local vModel = vMRow:Add("SUI.Entry")
    vModel:Dock(FILL)
    vModel:SetFontSize(0.72)
    vModel:SetPlaceholder("models/props_junk/wood_crate001a.mdl")
    vModel:SetValue(P.model or "")

    local function applyModel()
        local sModel = string.Trim(vModel:GetValue())
        if sModel == "" then vModel:SetError(true) return end
        vModel:SetError(false)
        sendAction("model", sModel)
    end
    vApply.DoClick = applyModel
    function vModel:OnEnter() applyModel() end
    function vModel:OnChange() self:SetError(false) end

    local vMNote = SunsetPromo.LuaText(vModelCard, "Chemin complet du modèle (models/...). Il s'applique en direct sur l'entité.", "s", C.Muted2)
    vMNote:DockMargin(0, SUI.R(0.45), 0, 0)

    -- ---- Reglages (memes sliders que le HTML) ----
    local tSliders = {
        { key = "scale", label = "Taille", min = L.smin, max = L.smax, def = 100, mult = 100,
          fmt = function(v) return string.format("x%.2f", v / 100) end },
        { key = "yaw", label = "Rotation", min = 0, max = 360, def = 0, fmt = function(v) return v .. DEG end },
        { key = "pitch", label = "Inclinaison", min = -90, max = 90, def = 0, fmt = function(v) return v .. DEG end },
        { key = "roll", label = "Roulis", min = -180, max = 180, def = 0, fmt = function(v) return v .. DEG end },
        { key = "hoff", label = "Hauteur", min = L.hmin, max = L.hmax, def = 0, fmt = signed },
        { key = "side", label = "Gauche / Droite", min = -L.shift, max = L.shift, def = 0, fmt = sideFmt("D", "G") },
        { key = "fwd", label = "Avancer / Reculer", min = -L.shift, max = L.shift, def = 0, fmt = sideFmt("A", "R") },
        { key = "titleh", label = "Hauteur du titre", min = L.thmin, max = L.thmax, def = 0, fmt = signed },
        { key = "tside", label = "Titre gauche / droite", min = -L.shift, max = L.shift, def = 0, fmt = sideFmt("D", "G") },
        { key = "titlesize", label = "Taille du titre", min = L.tsmin, max = L.tsmax, def = 100, fmt = function(v) return v .. "%" end },
    }

    local vSetCard = luaCard(vScroll, "settings", "Réglages")
    for i, s in ipairs(tSliders) do
        luaSliderRow(vSetCard, s, P, live, i == 1)
    end

    -- Rotation du titre : crans de 90 degres (meme logique que le HTML : un
    -- titre pose a 24 ou 235 degres saute d'abord au multiple de 90 le plus
    -- proche dans le sens du clic, puis tourne par pas de 90).
    do
        local iLabH, iBtnH = SUI.R(1.3), SUI.R(1.8)
        local vRot = vSetCard:Add("DPanel")
        vRot:Dock(TOP)
        vRot:SetTall(SUI.R(0.2) + iLabH + SUI.R(0.15) + iBtnH + SUI.R(0.45))
        function vRot:Paint(w)
            surface.SetDrawColor(cLuaRow)
            surface.DrawRect(0, 0, w, 1)
            draw.SimpleText("Rotation du titre", F("m"), 0, SUI.R(0.2) + iLabH / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local vVal = vRot:Add("SunsetPromo.Value")
        local function setYaw(fYaw)
            P.titleyaw = fYaw % 360
            vVal:SetVal(math.Round(P.titleyaw) .. DEG)
            live("titleyaw", P.titleyaw)
        end
        vVal:SetVal(math.Round(P.titleyaw) .. DEG)
        function vVal:DoClick()
            startValueEdit(self, tostring(math.Round(P.titleyaw)), function(t)
                setYaw(math.Round(t))
            end)
        end

        local function turn(iDir)
            local m = P.titleyaw / 90
            local iSnap = (iDir > 0) and math.ceil(m + 1e-6) or math.floor(m - 1e-6)
            setYaw(iSnap * 90)
        end

        local vBtns = buttonRow(vRot, iBtnH, 0)
        vBtns:Dock(NODOCK) -- place a la main sous le libelle (cf. PerformLayout)
        local vMinus = vBtns:Add("SUI.Button")
        vMinus:SetStyle("ghost")
        vMinus:SetFontSize(0.78)
        vMinus:SetLabel("-90" .. DEG)
        function vMinus:DoClick() turn(-1) end
        local vPlus = vBtns:Add("SUI.Button")
        vPlus:SetStyle("ghost")
        vPlus:SetFontSize(0.78)
        vPlus:SetLabel("+90" .. DEG)
        function vPlus:DoClick() turn(1) end

        function vRot:PerformLayout(w)
            local iVw = SUI.R(4.5)
            vVal:SetPos(w - iVw, SUI.R(0.2))
            vVal:SetSize(iVw, iLabH)
            vBtns:SetPos(0, SUI.R(0.2) + iLabH + SUI.R(0.15))
            vBtns:SetSize(w, iBtnH)
        end
    end

    -- ---- Texte ----
    local vTextCard = luaCard(vScroll, "edit", "Texte")
    local vTLab = fieldLabel(vTextCard, "Titre")
    local vTitle = luaEntry(vTextCard, "Ex : Pack AK-47 Dorée", L.tmax)
    vTitle:SetValue(P.title or "")
    local vDLab = fieldLabel(vTextCard, "Description", SUI.R(0.6))
    local vDescr = luaEntry(vTextCard, "Ce que verra le joueur dans la fiche produit...", L.dmax, SUI.R(4))
    vDescr:SetMultiline(true)
    vDescr:SetValue(P.descr or "")

    local function counters()
        vTLab.sCount = (utf8.len(vTitle:GetValue()) or 0) .. "/" .. L.tmax
        vDLab.sCount = (utf8.len(vDescr:GetValue()) or 0) .. "/" .. L.dmax
    end
    function vTitle:OnChange() self:SetError(false) counters() end
    function vDescr:OnChange() counters() end
    counters()

    -- ---- Boutique ----
    local vShopCard = luaCard(vScroll, "cart", "Boutique")
    fieldLabel(vShopCard, "Prix affiché")
    local vPrice = luaEntry(vShopCard, "Ex : 9,99 EUR", L.pmax)
    vPrice:SetValue(P.price or "")
    fieldLabel(vShopCard, "Lien du produit boutique", SUI.R(0.6))
    local vLink = luaEntry(vShopCard, "https://sunsetgames.fr/boutique/...", L.lmax)
    vLink:SetValue(P.link or "")
    function vLink:OnChange() self:SetError(false) end
    local vSNote = SunsetPromo.LuaText(vShopCard, "Le bouton Acheter de la fiche envoie le joueur sur ce lien (avec un avertissement site externe). Vide = bouton indisponible.", "s", C.Muted2)
    vSNote:DockMargin(0, SUI.R(0.45), 0, 0)

    -- ---- Pied ----
    local vFoot = pnl.vFoot
    local vRow1 = buttonRow(vFoot, SUI.R(2.1))
    local vCancel = vRow1:Add("SUI.Button")
    vCancel:SetStyle("ghost")
    vCancel:SetFontSize(0.78)
    vCancel:SetLabel("Annuler")
    function vCancel:DoClick() pnl:Close() end

    local vSave = vRow1:Add("SUI.Button")
    vSave:SetStyle("accent")
    vSave:SetFontSize(0.78)
    vSave:SetLabel(P.isNew and "Créer" or "Enregistrer")
    function vSave:DoClick()
        local sTitle = string.Trim(vTitle:GetValue())
        if sTitle == "" then
            vTitle:SetError(true)
            vTitle:RequestFocus()
            return
        end
        local sLink = string.Trim(vLink:GetValue())
        if sLink ~= "" and not string.find(string.lower(sLink), "^https?://") then
            vLink:SetError(true)
            vLink:RequestFocus()
            return
        end
        sendAction("save", util.TableToJSON({
            title = sTitle, descr = vDescr:GetValue(), price = vPrice:GetValue(), link = sLink,
        }))
    end

    if not P.isNew then
        local vRow2 = buttonRow(vFoot, SUI.R(2.1), SUI.R(0.4))
        local vDel = vRow2:Add("SUI.Button")
        vDel:SetStyle("danger")
        vDel:SetFontSize(0.78)
        -- Supprimer : premier clic arme, second confirme (3 s pour se raviser)
        SunsetPromo.LuaArmButton(vDel, "Supprimer l'entité", "Confirmer la suppression ?", function()
            sendAction("delete", "")
        end)
    end

    local vHint = SunsetPromo.LuaText(vFoot, "Les sliders bougent l'entité en direct.\nRien n'est sauvegardé tant que tu n'enregistres pas.", "s", C.Muted2, true)
    vHint:DockMargin(0, SUI.R(0.5), 0, 0)

    -- Echap / X / Annuler : on demande l'annulation au serveur, qui renvoie
    -- SunsetPromo_Close (comme le HTML). Filet : s'il ne repond pas (plus de
    -- session), on ferme quand meme au bout d'1,5 s.
    function pnl:Close()
        sendAction("cancel", "")
        timer.Create("SunsetPromo_LuaCloseFallback", 1.5, 1, function()
            if IsValid(self) and not self.bClosing then self:SlideOut() end
        end)
    end

    timer.Create("SunsetPromo_Live", 0.06, 0, function()
        if not IsValid(pnl) then timer.Remove("SunsetPromo_Live") return end
        if not liveDirty then return end
        liveDirty = false
        sendLive()
    end)

    function pnl:OnRemoved()
        timer.Remove("SunsetPromo_Live")
        timer.Remove("SunsetPromo_LuaCloseFallback")
        liveState = nil
        -- ferme autrement que par le serveur (Remove direct) -> on annule
        -- proprement cote serveur (no-op s'il n'y a plus de session)
        if not self.ClosedByServer then sendAction("cancel", "") end
        if SunsetPromo.Menu == self then SunsetPromo.Menu = nil end
    end
end

local function openMenu(tPayload)
    if IsValid(SunsetPromo.Menu) then SunsetPromo.Menu:Remove() end
    -- la liste (touche R) laisse la place au menu d'edition
    if IsValid(SunsetPromo.ListMenu) then SunsetPromo.ListMenu:Remove() end

    liveState = {
        scale = tPayload.scale,
        pitch = tPayload.pitch,
        yaw   = tPayload.yaw,
        roll  = tPayload.roll,
        hoff  = tPayload.hoff,
        side  = tPayload.side,
        fwd   = tPayload.fwd,
        titleh = tPayload.titleh,
        tside  = tPayload.tside,
        titleyaw = tPayload.titleyaw,
        titlesize = tPayload.titlesize,
    }
    liveDirty = false

    -- Client 32 bits (SunsetUI) : le DHTML épuise la mémoire -> crash.
    -- Même menu en Lua (VGUI), même session serveur.
    if SunsetUI and SunsetUI.UseLua() then
        openMenuLua(tPayload)
        return
    end

    local json = string.gsub(util.TableToJSON(tPayload), "</", "<\\/")

    local pnl = vgui.Create("DHTML")
    pnl:SetSize(PANEL_W, ScrH())
    pnl:SetPos(ScrW() - PANEL_W, 0)
    pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
    pnl:MakePopup()
    SunsetPromo.Menu = pnl

    -- Slider bouge -> on note, le timer envoie au plus toutes les 60 ms.
    pnl:AddFunction("gmod", "live", function(key, value)
        key = tostring(key)
        value = tonumber(value)
        if not liveState or liveState[key] == nil or not value then return end
        liveState[key] = value
        liveDirty = true
    end)

    pnl:AddFunction("gmod", "model", function(sModel)
        sendAction("model", tostring(sModel or ""))
    end)

    pnl:AddFunction("gmod", "action", function(sName, sArg)
        sName = tostring(sName)
        if sName == "save" or sName == "cancel" or sName == "delete" then
            sendAction(sName, tostring(sArg or ""))
        end
    end)

    timer.Create("SunsetPromo_Live", 0.06, 0, function()
        if not IsValid(pnl) then timer.Remove("SunsetPromo_Live") return end
        if not liveDirty then return end
        liveDirty = false
        sendLive()
    end)

    pnl.OnRemove = function(self)
        timer.Remove("SunsetPromo_Live")
        liveState = nil
        -- ferme autrement que par le serveur (Remove direct) -> on annule
        -- proprement cote serveur (no-op s'il n'y a plus de session)
        if not self.ClosedByServer then sendAction("cancel", "") end
        if SunsetPromo.Menu == self then SunsetPromo.Menu = nil end
    end
end

-- =====================================================================
--  Reseau
-- =====================================================================

net.Receive("SunsetPromo_Edit", function()
    local isNew = net.ReadBool()
    local model = net.ReadString()
    local scale = net.ReadFloat()
    local p     = net.ReadFloat()
    local y     = net.ReadFloat()
    local r     = net.ReadFloat()
    local title = net.ReadString()
    local descr = net.ReadString()
    local th    = net.ReadFloat()
    local price = net.ReadString()
    local link  = net.ReadString()
    local tyaw  = net.ReadFloat()
    local tsize = net.ReadFloat()

    openMenu({
        isNew = isNew,
        model = model,
        scale = math.Round(math.Clamp(scale, C.MinScale, C.MaxScale) * 100),
        pitch = math.Round(math.Clamp(p, -90, 90)),
        yaw   = math.Round(y % 360),
        roll  = math.Round(math.Clamp(r, -180, 180)),
        hoff  = 0,
        side  = 0,
        fwd   = 0,
        titleh = math.Round(math.Clamp(th, C.MinTitleH, C.MaxTitleH)),
        tside = 0, -- decalage relatif a la vue : repart de 0 a chaque session
        titleyaw = math.Round(tyaw % 360),
        titlesize = math.Round(math.Clamp(tsize, C.MinTitleSize, C.MaxTitleSize)),
        title = title,
        descr = descr,
        price = price,
        link  = link,
        lim = {
            smin = math.Round(C.MinScale * 100),
            smax = math.Round(C.MaxScale * 100),
            hmin = C.MinHeight,
            hmax = C.MaxHeight,
            shift = C.MaxShift,
            thmin = C.MinTitleH,
            thmax = C.MaxTitleH,
            tsmin = C.MinTitleSize,
            tsmax = C.MaxTitleSize,
            tmax = C.TitleMax,
            dmax = C.DescMax,
            pmax = C.PriceMax,
            lmax = C.LinkMax,
        },
    })
end)

net.Receive("SunsetPromo_Close", function()
    closePanel(true)
end)
]=])
A("addons/sunseteasy_promo/lua/","sunseteasy_promo/cl_popup.lua",[=[
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    cl_popup.lua : fiche produit vue par le joueur (E sur l'entite).

    Popup centre dans le style du menu echap (opti_sunset_echapmenu) :
    fond assombri, carte centree, degrade Sunset. Contenu volontairement
    epure : titre centre, separateur degrade, description, puis prix +
    bouton Acheter (pas d'apercu du modele : l'entite est deja sous les
    yeux du joueur).

    Acheter -> etape d'avertissement "site externe a Garry's Mod" ->
    Continuer ouvre le lien boutique (gui.OpenURL = navigateur overlay
    Steam). Lien vide = bouton indisponible.
]]--

SunsetPromo = SunsetPromo or {}

local HTML = [==[
<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
	--stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);
	--card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);
	--txt:#eef0ff;--muted:#9aa0c3;--muted2:#6e7494;
	--acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;
	--grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
	--gold:#ffc24b;--red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 60, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;
	overflow:hidden;color:var(--txt);background:transparent}
button{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;
	background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.9));
	opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}

#window{position:absolute;left:50%;top:50%;width:34rem;transform:translate(-50%,-50%);
	display:flex;flex-direction:column;border-radius:1.3rem;overflow:hidden;
	background:linear-gradient(165deg,#161c3a 0%,#0e1126 55%,#140f24 100%);
	border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);
	animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:translate(-50%,-48%) scale(.94)}
	100%{opacity:1;transform:translate(-50%,-50%) scale(1)}}
#window:before{content:'';position:absolute;width:22rem;height:22rem;left:-9rem;top:-11rem;
	background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}

body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #window{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:translate(-50%,-52%) scale(.95)}}

/* Croix flottante en haut a droite (pas de header, le titre est direct) */
#closeBtn{position:absolute;top:.9rem;right:.9rem;z-index:2;width:2.4rem;height:2.4rem;
	border-radius:.65rem;background:var(--card2);border:1px solid var(--stroke);
	color:var(--muted);display:flex;align-items:center;justify-content:center;cursor:pointer;
	transition:all .15s ease;font-size:.95rem;font-weight:800}
#closeBtn:hover{background:rgba(255,93,108,.18);color:var(--red);border-color:rgba(255,93,108,.45)}

#main,#confirm{padding:1.7rem 1.6rem 1.5rem;position:relative;z-index:1}
.hidden{display:none !important}

#title{font-size:1.7rem;font-weight:800;letter-spacing:.01em;line-height:1.25;
	background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;
	word-break:break-word;text-align:center;padding:0 2.6rem;margin-top:.4rem}
/* Fin separateur degrade sous le titre */
#sep{width:5rem;height:.18rem;border-radius:.2rem;background:var(--grad);
	margin:1.15rem auto 0;opacity:.85}
#descr{font-size:.9rem;color:var(--muted);line-height:1.7;margin-top:1.15rem;
	white-space:pre-wrap;word-break:break-word;max-height:16rem;overflow-y:auto;
	text-align:center;padding:0 .6rem}
#descr::-webkit-scrollbar{width:.35rem}
#descr::-webkit-scrollbar-thumb{background:rgba(255,255,255,.13);border-radius:.2rem}

#footer{display:flex;align-items:center;gap:.9rem;margin-top:1.5rem}
#price{display:flex;align-items:center;padding:.6rem 1.1rem;border-radius:2rem;
	background:rgba(255,194,75,.1);border:1px solid rgba(255,194,75,.3);color:var(--gold);
	font-weight:800;font-size:1rem;white-space:nowrap;flex:0 0 auto}
#buy{flex:1;padding:.85rem 1rem;border:none;border-radius:.85rem;background:var(--grad);
	color:#20121a;font-size:.95rem;font-weight:800;letter-spacing:.03em;cursor:pointer;
	transition:all .15s ease}
#buy:hover{transform:translateY(-2px);box-shadow:0 .5rem 1.6rem rgba(255,99,79,.35)}
#buy:active{transform:scale(.98)}
#buy.off{background:var(--card2);color:var(--muted2);cursor:default;box-shadow:none}
#buy.off:hover{transform:none}

/* ---- Etape redirection ---- */
#confirm .warn{width:3.2rem;height:3.2rem;border-radius:50%;margin:0 auto;
	background:rgba(255,194,75,.12);border:1px solid rgba(255,194,75,.35);color:var(--gold);
	display:flex;align-items:center;justify-content:center;font-size:1.5rem;font-weight:800}
#confirm h2{font-size:1.15rem;font-weight:800;text-align:center;margin-top:.9rem}
#confirm p{font-size:.85rem;color:var(--muted);line-height:1.6;text-align:center;margin-top:.6rem}
#linkbox{font-family:Consolas,monospace;font-size:.7rem;color:var(--acc1);text-align:center;
	margin-top:.9rem;padding:.7rem .9rem;border-radius:.7rem;background:rgba(0,0,0,.25);
	border:1px solid var(--stroke);word-break:break-all;line-height:1.5}
#confirm .btns{display:flex;gap:.7rem;margin-top:1.3rem}
#confirm .btns button{flex:1;padding:.8rem 1rem;border-radius:.85rem;font-size:.9rem;
	font-weight:800;cursor:pointer;transition:all .15s ease}
#back{background:var(--card);border:1px solid var(--stroke2);color:var(--txt)}
#back:hover{background:var(--card2)}
#go{border:none;background:var(--grad);color:#20121a}
#go:hover{transform:translateY(-2px);box-shadow:0 .5rem 1.6rem rgba(255,99,79,.35)}
</style></head>
<body>
<div id="dim"></div>
<div id="window">
	<div id="closeBtn">X</div>

	<div id="main">
		<div id="title"></div>
		<div id="sep"></div>
		<div id="descr"></div>
		<div id="footer">
			<div id="price"></div>
			<button id="buy">ACHETER</button>
		</div>
	</div>

	<div id="confirm" class="hidden">
		<div class="warn">!</div>
		<h2>Redirection vers la boutique</h2>
		<p>Tu vas etre redirige vers la boutique en ligne du serveur,<br>
			sur un site <b>externe a Garry's Mod</b>.</p>
		<div id="linkbox"></div>
		<div class="btns">
			<button id="back">Annuler</button>
			<button id="go">Continuer</button>
		</div>
	</div>
</div>

<script>
var P = __PAYLOAD__;

document.getElementById('title').textContent=P.title;
document.getElementById('descr').textContent=P.descr||'Aucune description.';

/* Mode "direct" (panneau VIP) : pas de fiche, on ouvre directement
   l'avertissement site externe. Annuler ferme alors le popup. */
if(P.direct){
	document.getElementById('main').classList.add('hidden');
	document.getElementById('linkbox').textContent=P.link;
	document.getElementById('confirm').classList.remove('hidden');
}

var price=document.getElementById('price');
if(P.price){price.textContent=P.price;}else{price.style.display='none';}

var buy=document.getElementById('buy');
if(!P.link){
	buy.className='off';
	buy.textContent='INDISPONIBLE';
}
buy.onclick=function(){
	if(!P.link)return;
	document.getElementById('linkbox').textContent=P.link;
	document.getElementById('main').classList.add('hidden');
	document.getElementById('confirm').classList.remove('hidden');
};
document.getElementById('back').onclick=function(){
	if(P.direct){closeUI();return;}
	document.getElementById('confirm').classList.add('hidden');
	document.getElementById('main').classList.remove('hidden');
};
document.getElementById('go').onclick=function(){gmod.buy();};

function closeUI(){
	document.body.classList.add('closing');
	setTimeout(function(){gmod.close();},210);
}
document.getElementById('closeBtn').onclick=closeUI;
document.getElementById('dim').onclick=closeUI;
document.addEventListener('keydown',function(e){if(e.key==='Escape')closeUI();});
</script>
</body></html>
]==]

-- =====================================================================
--  Version Lua (clients 32 bits, SunsetUI) : même popup sans DHTML
--  Le rem de ce popup vaut min(vh/60, vw/100), celui du kit min(vh/52,
--  vw/82) : K convertit les tailles du CSS vers le kit.
-- =====================================================================

local K = 52 / 60
local cGoldBg   = Color(52, 47, 46)    -- rgba(255,194,75,.1) sur la fenêtre
local cGoldLine = Color(91, 77, 58)    -- rgba(255,194,75,.3)
local cBuyTxt   = Color(32, 18, 26)    -- #20121a
local cLinkBg   = Color(12, 14, 31)

local function openPopupLua(tPayload)
    local SUI = SunsetUI
    local C = SUI.Col
    local function E(n) return SUI.R(n * K) end
    local function EF(sWeight, n) return SUI.Font(sWeight, n * K) end

    local sLink = tostring(tPayload.link or "")
    local sPrice = tostring(tPayload.price or "")
    local bDirect = tPayload.direct == true

    local vMenu = SUI.CreateMenu({ bNoWindow = true, bKeyboard = false })
    SunsetPromo.Popup = vMenu
    function vMenu:OnRemoved()
        if SunsetPromo.Popup == self then SunsetPromo.Popup = nil end
    end

    local iW = math.min(E(34), ScrW() - SUI.R(2))
    local iPadX, iPadT, iPadB = E(1.6), E(1.7), E(1.5)
    local iInner = iW - iPadX * 2

    local vWin = vMenu:Add("SUI.Window")
    vWin.iRadius = E(1.3)
    vWin:SetWide(iW)

    -- Étape 1 : fiche produit -------------------------------------------
    local fTitle, fDesc = EF("Bold", 1.7), EF("Medium", 0.9)
    local tTitle = SUI.Wrap(tPayload.title or "", fTitle, iInner - E(2.6) * 2)
    local sDescr = (tPayload.descr and tPayload.descr ~= "") and tPayload.descr or "Aucune description."
    local tDesc = SUI.Wrap(sDescr, fDesc, iInner - E(0.6) * 2)
    local iTitleLine = math.Round(draw.GetFontHeight(fTitle) * 1.15)
    local iDescLine = math.Round(draw.GetFontHeight(fDesc) * 1.45)
    local iDescH = math.min(#tDesc * iDescLine, E(16))

    local vMain = SUI.Container(vWin)
    vMain:Dock(TOP)
    vMain:DockPadding(iPadX, iPadT, iPadX, iPadB)
    vMain:SetTall(iPadT + E(0.4) + #tTitle * iTitleLine + E(1.15) + E(0.18) + E(1.15) + iDescH + E(1.5) + E(3) + iPadB)

    local vHead = vMain:Add("DPanel")
    vHead:Dock(TOP)
    vHead:SetTall(E(0.4) + #tTitle * iTitleLine + E(1.15) + E(0.18) + E(1.15))
    function vHead:Paint(w, h)
        local y = E(0.4)
        for _, s in ipairs(tTitle) do
            draw.SimpleText(s, fTitle, w / 2, y, C.Acc2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + iTitleLine
        end
        y = y + E(1.15)
        SUI.Accent(E(0.2), (w - E(5)) / 2, y, E(5), math.max(2, E(0.18)))
    end

    local vFoot = vMain:Add("DPanel")
    vFoot:Dock(BOTTOM)
    vFoot:SetTall(E(3))
    vFoot:DockMargin(0, E(1.5), 0, 0)
    vFoot:SetPaintBackground(false)
    function vFoot:Paint() end

    local vDesc = vMain:Add("SUI.Scroll")
    vDesc:Dock(FILL)
    local vDescTxt = vDesc:Add("DPanel")
    vDescTxt:Dock(TOP)
    vDescTxt:SetTall(#tDesc * iDescLine)
    vDescTxt:SetMouseInputEnabled(false)
    function vDescTxt:Paint(w, h)
        for i, s in ipairs(tDesc) do
            draw.SimpleText(s, fDesc, w / 2, (i - 1) * iDescLine, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end

    local vPrice
    if sPrice ~= "" then
        vPrice = vFoot:Add("DPanel")
        vPrice:Dock(LEFT)
        vPrice:SetWide(SUI.TextSize(sPrice, EF("Bold", 1)) + E(1.1) * 2)
        vPrice:DockMargin(0, 0, E(0.9), 0)
        function vPrice:Paint(w, h)
            SUI.BoxStroke(math.floor(h / 2), 0, 0, w, h, cGoldBg, cGoldLine)
            draw.SimpleText(sPrice, EF("Bold", 1), w / 2, h / 2, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local vBuy = vFoot:Add("SUI.Button")
    vBuy:Dock(FILL)
    vBuy:SetRadius(E(0.85))
    vBuy:SetFontSize(0.95 * K)
    if sLink ~= "" then
        vBuy:SetStyle("accent")
        vBuy:SetLabel("ACHETER")
        vBuy.cTextOverride = cBuyTxt
    else
        vBuy:SetStyle("ghost")
        vBuy:SetLabel("INDISPONIBLE")
        vBuy:SetEnabled(false)
    end

    -- Étape 2 : avertissement site externe ------------------------------
    local fH2, fP, fLink = EF("Bold", 1.15), EF("Medium", 0.85), EF("SemiBold", 0.75)
    local tP = SUI.Wrap("Tu vas être redirigé vers la boutique en ligne du serveur, sur un site externe à Garry's Mod.", fP, iInner)
    local tLink = SUI.Wrap(sLink, fLink, iInner - E(0.9) * 2)
    local iPLine = math.Round(draw.GetFontHeight(fP) * 1.4)
    local iLinkLine = math.Round(draw.GetFontHeight(fLink) * 1.35)
    local iLinkH = #tLink * iLinkLine + E(0.7) * 2

    local vConfirm = SUI.Container(vWin)
    vConfirm:Dock(TOP)
    vConfirm:DockPadding(iPadX, iPadT, iPadX, iPadB)
    local iTextH = E(3.2) + E(0.9) + draw.GetFontHeight(fH2) + E(0.6) + #tP * iPLine + E(0.9) + iLinkH
    vConfirm:SetTall(iPadT + iTextH + E(1.3) + E(3) + iPadB)

    local vCText = vConfirm:Add("DPanel")
    vCText:Dock(TOP)
    vCText:SetTall(iTextH)
    function vCText:Paint(w, h)
        local iC = E(3.2)
        SUI.Disc(w / 2, iC / 2, iC / 2, cGoldLine)
        SUI.Disc(w / 2, iC / 2, iC / 2 - 1, cGoldBg)
        draw.SimpleText("!", EF("Bold", 1.5), w / 2, iC / 2, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local y = iC + E(0.9)
        draw.SimpleText("Redirection vers la boutique", fH2, w / 2, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + draw.GetFontHeight(fH2) + E(0.6)
        for _, s in ipairs(tP) do
            draw.SimpleText(s, fP, w / 2, y, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + iPLine
        end
        y = y + E(0.9)
        SUI.BoxStroke(E(0.7), 0, y, w, iLinkH, cLinkBg, C.StrokeO)
        y = y + E(0.7)
        for _, s in ipairs(tLink) do
            draw.SimpleText(s, fLink, w / 2, y, C.Acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + iLinkLine
        end
    end

    local vBtns = SUI.Container(vConfirm)
    vBtns:Dock(TOP)
    vBtns:SetTall(E(3))
    vBtns:DockMargin(0, E(1.3), 0, 0)
    local vBack = vBtns:Add("SUI.Button")
    vBack:SetStyle("ghost")
    vBack:SetLabel("Annuler")
    vBack:SetRadius(E(0.85))
    local vGo = vBtns:Add("SUI.Button")
    vGo:SetStyle("accent")
    vGo:SetLabel("Continuer")
    vGo:SetRadius(E(0.85))
    vGo.cTextOverride = cBuyTxt
    function vBtns:PerformLayout(w, h)
        local iGap = E(0.7)
        local iHalf = math.floor((w - iGap) / 2)
        vBack:SetPos(0, 0) vBack:SetSize(iHalf, h)
        vGo:SetPos(iHalf + iGap, 0) vGo:SetSize(w - iHalf - iGap, h)
    end

    -- Affichage d'une étape : la fenêtre prend la hauteur de l'étape
    local function ShowStep(bConfirm)
        vMain:SetVisible(not bConfirm)
        vConfirm:SetVisible(bConfirm)
        vWin:SetTall(bConfirm and vConfirm:GetTall() or vMain:GetTall())
        vWin:Center()
    end

    function vBuy:DoClick()
        if sLink == "" then return end
        ShowStep(true)
    end
    function vBack:DoClick()
        if bDirect then vMenu:Close() return end
        ShowStep(false)
    end
    function vGo:DoClick()
        -- même vérification que le pont JS : on n'ouvre que du http(s)
        if sLink == "" or not string.find(sLink, "^https?://") then return end
        gui.OpenURL(sLink)
        vMenu:Close()
    end

    -- Croix flottante en haut à droite
    local vClose = vWin:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetSize(E(2.4), E(2.4))
    vClose:SetPos(iW - E(0.9) - E(2.4), E(0.9))
    function vClose:DoClick() vMenu:Close() end

    -- Mode "direct" (panneau VIP) : on ouvre directement l'avertissement
    ShowStep(bDirect)
end

-- =====================================================================
--  Ouverture
-- =====================================================================

local function openPopup(tPayload)
    if IsValid(SunsetPromo.Popup) then SunsetPromo.Popup:Remove() end

    -- Client 32 bits : version Lua (le DHTML plein écran épuise la mémoire)
    if SunsetUI and SunsetUI.UseLua() then
        return openPopupLua(tPayload)
    end

    local json = string.gsub(util.TableToJSON(tPayload), "</", "<\\/")

    local pnl = vgui.Create("DHTML")
    pnl:SetSize(ScrW(), ScrH())
    pnl:SetPos(0, 0)
    pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
    pnl:MakePopup()
    SunsetPromo.Popup = pnl

    pnl:AddFunction("gmod", "buy", function()
        local sLink = tostring(tPayload.link or "")
        if sLink == "" then return end
        -- re-verif cote Lua : on n'ouvre que du http(s)
        if not string.find(sLink, "^https?://") then return end
        gui.OpenURL(sLink)
        if IsValid(pnl) then pnl:Remove() end
    end)

    pnl:AddFunction("gmod", "close", function()
        if IsValid(pnl) then pnl:Remove() end
    end)

    pnl.OnRemove = function(self)
        if SunsetPromo.Popup == self then SunsetPromo.Popup = nil end
    end
end

net.Receive("SunsetPromo_Shop", function()
    openPopup({
        title  = net.ReadString(),
        model  = net.ReadString(),
        descr  = net.ReadString(),
        price  = net.ReadString(),
        link   = net.ReadString(),
        direct = net.ReadBool(), -- panneau VIP : avertissement direct
    })
end)
]=])
A("addons/sunseteasy_promo/lua/","sunseteasy_promo/sh_config.lua",[=[
--[[
    Sunset EasyRP - PROMO BOUTIQUE
    Config partagee
]]--

SunsetPromo = SunsetPromo or {}

SunsetPromo.Config = {
    -- Modele de depart quand on place une nouvelle entite (change ensuite
    -- dans le menu).
    DefaultModel = "models/props_junk/wood_crate001a.mdl",

    -- Bornes des sliders du menu.
    MinScale  = 0.1,   -- taille mini (x0.10)
    MaxScale  = 6,     -- taille maxi (x6.00)
    MinHeight = -100,  -- decalage hauteur mini (unites source)
    MaxHeight = 200,   -- decalage hauteur maxi
    MaxShift  = 100,   -- decalage lateral / avant-arriere maxi (+/-, unites source)
    MinTitleH = -150,  -- reglage hauteur du titre 3D2D mini
    MaxTitleH = 300,   -- reglage hauteur du titre 3D2D maxi
    MinTitleSize = 25, -- taille du texte du titre mini (%)
    MaxTitleSize = 300,-- taille du texte du titre maxi (%)

    -- Distance d'affichage des entites de promo (unites source) : au-dela,
    -- modele + titre ne sont plus rendus du tout (anti-lag au spawn).
    DrawDistance = 1250,

    -- Etiquette au-dessus de chaque promo : plaque sombre, titre, et le prix
    -- de la fiche en dessous. Elle s'estompe avec la distance.
    ShowPrice = true,
    FadeStart = 450,
    FadeEnd   = 650,
    WrapChars = 18, -- titre plus long : l'etiquette le coupe en 2 lignes

    -- Panneau de famille ("PISTOLETS", "SUNCOINS"...) : une promo avec ce
    -- modele et SANS prix n'affiche que son titre, en orange (pas de modele).
    EnseigneModele = "models/hunter/plates/plate025x025.mdl",


    -- Longueurs maxi des textes.
    TitleMax = 64,
    DescMax  = 300,
    PriceMax = 32,   -- texte libre ("9,99 EUR", "1500 Suncoins"...)
    LinkMax  = 256,  -- lien du produit sur la boutique web (https://...)
}

-- Modeles colles en bonemerge sur un modele de promo : les decors des armes
-- de Noel sont des modeles a part (sans eux, l'arme posee est nue).
-- Cle = modele de l'entite, en minuscules.
SunsetPromo.Config.Extras = {
    ["models/weapons/akm_noel/w_akm_noel.mdl"] = {
        "models/weapons/akm_noel/deco_akm_noel_w.mdl",
        "models/weapons/akm_noel/deco_akm_noel_haut_w.mdl",
        "models/weapons/akm_noel/traineau_akm_noel_w.mdl",
    },
    -- l'USP Noel n'a pas de modele monde : on pose son modele de vue, comme
    -- l'arme elle-meme le fait en 3e personne (WElements de tfa_usp_noel)
    ["models/weapons/usp_noel/c_usp_noel.mdl"] = {
        "models/weapons/usp_noel/deco_usp_noel.mdl",
        "models/weapons/usp_noel/deco_usp_noel_haut.mdl",
    },
}

-- Groupes de pieces (bodygroups) a afficher par modele, { nom = valeur }.
-- Motoneige Nagasaki du Pack Noel : sapin illumine, nez rouge, guirlandes
-- LED, bois de renne (cf. le QC dans _sources/sunseteasy_motoneige).
SunsetPromo.Config.Bodygroups = {
    ["models/sunseteasy_motoneige/motoneige.mdl"] = {
        ["Arriere"] = 3,
        ["Noel - nez rouge"] = 1,
        ["Noel - guirlande avant"] = 3,
        ["Noel - guirlande cotes"] = 3,
        ["Noel - bois de renne"] = 1,
    },
}

-- Qui a le droit d'utiliser l'outil / de modifier les entites.
function SunsetPromo.CanEdit(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:IsSuperAdmin()
end

-- =====================================================================
--  Panneau comparatif des grades VIP (3D2D)
--  Place avec la commande console `promo_vipboard` (ou !vipboard en chat),
--  supprime au clic droit du tool. E dessus -> lien boutique.
--  Tout le contenu du tableau se modifie ICI.
-- =====================================================================
SunsetPromo.VipBoard = {
    Link = "https://sunsetgames.fr/boutique-easyrp/rayon/vip",

    Title    = "COMPARATIF DES GRADES",
    TitleAcc = "VIP",   -- partie coloree du titre

    -- Meme contenu que le tableau de la page VIP de la boutique web
    -- (nouveau site boutique/js/reglages.js, partie vip) : a tenir a jour
    -- ensemble. Libelles raccourcis pour tenir dans la colonne de gauche.

    -- Colonne grise "sans VIP", puis les 3 grades (couleurs du site).
    Base = { top = "JOUEUR", name = "SANS VIP" },
    Cols = {
        { top = "VIP", name = "OR",        badge = "POUR COMMENCER",    color = Color(250, 201, 60) },
        { top = "VIP", name = "DIAMOND",   badge = "LE PLUS POPULAIRE", color = Color(93, 200, 250), vedette = true },
        { top = "VIP", name = "LEGENDARY", badge = "LE PLUS RENTABLE",  color = Color(250, 107, 120) },
    },

    -- { libelle, sans VIP, OR, DIAMOND, LEGENDARY } : false = rien (tiret),
    -- true = coche verte.
    Rows = {
        { "Salaire",                   false, "x1,5",  "x2",    "x4"    },
        { "Suncoins / 30 min de jeu",  false, "+1",    "+2",    "+5"    },
        { "Props de construction",     "50",  "75",    "100",   "150"   },
        { "Places d'inventaire",       "4",   "8",     "12",    "16"    },
        { "Places à la banque",        "20",  "20",    "30",    "40"    },
        { "Voitures sorties à la fois","1",   "2",     "4",     "6"     },
        { "Caméras",                   "1",   "2",     "4",     "6"     },
        { "Printers à la fois",        "1",   "2",     "2",     "2"     },
        { "Plats du Cuisinier",        false, "-10 %", "-25 %", "-50 %" },
        { "Vendeur d'armes",           false, "-10 %", "-25 %", "-50 %" },
        { "Grade VIP affiché",         false, true,    true,    true    },
    },

    -- Ligne cadeau (valeurs dorees) : offert au paiement puis a chaque
    -- renouvellement.
    Bonus = { "Argent offert chaque mois", false, "500.000 €", "1.500.000 €", "5.000.000 €" },

    -- Prix : gros chiffre + 2 sous-lignes courtes (une colonne fait 216 px).
    Prices = {
        { main = "Gratuit" },
        { main = "9,99 €",  sub = "par mois", sub2 = "soit 0,33 € / jour" },
        { main = "19,99 €", sub = "par mois", sub2 = "soit 0,67 € / jour" },
        { main = "49,99 €", sub = "par mois", sub2 = "soit 1,67 € / jour" },
    },

    -- Inclus dans les trois grades (3 colonnes, de gauche a droite).
    IncludedTitle = "Inclus dans les trois grades",
    Included = {
        "Un 3e personnage", "Métier Pyromane", "Métier Chef des pompiers VIP",
        "Métier Chef de Police VIP", "Pêche automatique", "Outil AdvDupe2",
        "Vidéos YouTube sur les télés", "Étoile VIP au-dessus de la tête",
    },

    BtnText  = "S'ABONNER",
    HintText = "Appuie sur [E] sur le panneau pour t'abonner",
}
]=])

