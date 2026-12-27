-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_292fc95466dc.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunseteasy_gunshop/lua/","mkguns/sh_constants.lua",[=[
MKGunS.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKGunS.Constants["cColors"] = {

	["white"] = color_white,

	["black_bg1"] = Color(20, 20, 20),
	["black_bg2"] = Color(40, 40, 40),
	["black_bg3"] = Color(50, 50, 50),

	["gray_bg1"] = Color(187, 185, 185),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["blue_bg1"] = Color(21, 152, 240),
	["blue_bg2"] = Color(13, 102, 180),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),

	["yellow_bg1"] = Color(202, 163, 8),
	["yellow_bg2"] = Color(158, 128, 8)

}

-- Query allowed types
MKGunS.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_gunshop/lua/","mkguns/shared/sh_functions.lua",[=[
-- Get a const from the table MKGunS.Constants
function MKGunS:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKGunS.Constants[sCategoryName] then
        return false, error("MKGunS.Constants[sCategory] is not a valid category")
    end

    return MKGunS.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKGunS.Utils
function MKGunS:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKGunS:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKGunS.Constants
function MKGunS:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKGunS.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKGunS.Constants
function MKGunS:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKGunS.Constants["cColors"][sColorName]

end

-- Get the infos of a weapon
function MKGunS:GetWeaponInfos(sWeaponClass)

    if not isstring(sWeaponClass) then
        return false, error("sWeaponClass is not valid string")
    end

    local tWeaponsList = weapons.GetList()

    for i, t in ipairs(tWeaponsList) do

        if t.ClassName == sWeaponClass then
            return t
        end

    end

    return false

end

-- Get the price of a item by the rank of a player
function MKGunS:GetDiscountPrice(pPlayer, iAmount)
   
	if not IsValid(pPlayer) or not isnumber(iAmount) then return end
    -- La meilleure réduction entre le grade SAM et le VIP (à part depuis le 14/12/2026, addon sunseteasy_vip)
    local sGroup = SunsetVIP and SunsetVIP.MeilleureCle(pPlayer, MKGunS.Config.RanksDiscount, true) or pPlayer:GetUserGroup()
    if not isnumber(MKGunS.Config.RanksDiscount[sGroup]) then return iAmount end
    
    local iFinalPourcent = MKGunS.Config.RanksDiscount[sGroup]
    return (iAmount * iFinalPourcent)
    
end]=])
A("addons/opti_sunseteasy_gunshop/lua/","mkguns/shared/sh_register.lua",[=[
--[[
    MKGunS - Caisse enregistreuse (catalogue partagé)

    Le catalogue de commande est dérivé automatiquement de ce que le vendeur
    d'armes vend déjà : les boutons du distributeur (les en-têtes bNoButton
    deviennent les catégories) + la boîte à munitions (catégorie "Munitions").
    Utilisé côté client (affichage) et côté serveur (validation des commandes).
]]--

-- Nettoie un titre d'en-tête ("-------  Fusil d'assault  -------" -> "Fusil d'assault")
-- gsub renvoie 2 valeurs : sans le local intermédiaire, le compteur de
-- remplacements partirait en 2e argument de Trim (= caractère à rogner), le
-- trim échouerait et la catégorie garderait ses espaces (doublons d'en-tête).
local function CleanCategory(sText)
    local sClean = (sText or ""):gsub("%-", "")
    return string.Trim(sClean)
end

-- Limites applicables à un article : quantité max, et s'il compte dans le
-- quota total de la commande (les munitions en sont exclues par défaut)
function MKGunS:GetItemLimits(tItem)

    local tConfig = MKGunS.Config.CashRegisterConfig
    local tLimit = (tConfig.tTypeLimits or {})[tItem.sType or ""] or {}

    return tLimit.iMax or tConfig.iMaxPerItem, not tLimit.bIgnoreTotal

end

-- Retourne { tItems = {..}, tCategories = {..}, tById = {[sId] = tItem} }
-- Reconstruit à chaque appel (pas de cache : une table mémorisée survivrait à
-- l'autorefresh Lua et servirait un catalogue périmé après une mise à jour)
function MKGunS:GetRegisterCatalog()

    local tItems, tCategories, tById = {}, {}, {}

    local function AddCategory(sName)
        if not table.HasValue(tCategories, sName) then
            table.insert(tCategories, sName)
        end
    end

    local function AddItem(tItem)
        -- Normalise le nom de catégorie : deux libellés qui ne diffèrent que par
        -- des espaces ne doivent jamais produire deux sections distinctes
        tItem.sCategory = string.Trim(tostring(tItem.sCategory or "Divers"))
        if tItem.sCategory == "" then tItem.sCategory = "Divers" end

        table.insert(tItems, tItem)
        tById[tItem.sId] = tItem
        AddCategory(tItem.sCategory)
    end

    -- Armes / kevlar du distributeur
    local sCategory = "Divers"
    for i, t in ipairs(MKGunS.Config.VendingMachineConfig.tButtons) do

        if t.bNoButton then
            local sClean = CleanCategory(t.sText)
            if sClean ~= "" then sCategory = sClean end
        else
            AddItem({
                sId = "vm" .. i,
                sName = t.sText,
                sCategory = sCategory,
                iPrice = t.iPrice or 0,
                sClass = t.sClassWeapon,
                sType = t.bIsArmor and "armor" or "weapon",
                iArmor = t.iArmor,
            })
        end

    end

    -- Munitions de la boîte à munitions
    for i, t in ipairs(MKGunS.Config.AmmoboxConfig.tButtons) do

        if not t.bNoButton then
            AddItem({
                sId = "am" .. i,
                sName = "Munitions " .. (t.sText or "?"),
                sCategory = "Munitions",
                iPrice = t.iPrice or 0,
                sClass = t.sAmmoClass,
                sType = "ammo",
            })
        end

    end

    -- Articles vendus uniquement via la caisse enregistreuse (ex : paliers de kevlar)
    for i, t in ipairs(MKGunS.Config.CashRegisterConfig.tExtraItems or {}) do
        AddItem({
            sId = "ex" .. i,
            sName = t.sName,
            sCategory = t.sCategory or "Divers",
            iPrice = t.iPrice or 0,
            sClass = t.sClass,
            sType = t.sType or "armor",
            iArmor = t.iArmor,
        })
    end

    -- Regroupe les articles par catégorie (les extras rejoignent leur section
    -- au lieu de créer un doublon d'en-tête dans la vue "Tout")
    local tOrdered = {}
    for _, sCat in ipairs(tCategories) do

        local tGroup = {}
        for _, tItem in ipairs(tItems) do
            if tItem.sCategory == sCat then
                table.insert(tGroup, tItem)
            end
        end

        -- Trie les paliers de kevlar par pourcentage croissant (uniquement si
        -- toute la catégorie en a un, pour ne pas déranger l'ordre des armes)
        local bAllArmor = #tGroup > 1
        for _, tItem in ipairs(tGroup) do
            if not tItem.iArmor then bAllArmor = false break end
        end
        if bAllArmor then
            table.sort(tGroup, function(a, b) return a.iArmor < b.iArmor end)
        end

        for _, tItem in ipairs(tGroup) do
            table.insert(tOrdered, tItem)
        end

    end

    -- Purge un éventuel cache resté d'une ancienne version du fichier
    self.tRegisterCatalog = nil

    return { tItems = tOrdered, tCategories = tCategories, tById = tById }

end
]=])
A("addons/opti_sunseteasy_hobojob/lua/","shobojob/client/cl_network.lua",[=[
-- Precache the sounds once on load to avoid a first-use hitch when a player farts/rots.
for _, sPath in ipairs(SHoboJob.Config.FartSounds) do util.PrecacheSound(sPath) end
for _, sPath in ipairs(SHoboJob.Config.RotSounds) do util.PrecacheSound(sPath) end

-- When a player fart or rot with the SDF Swep, we make the particule and sound
net.Receive("SHoboJob:ActionsSWEP", function(_, pPlayer)
    
    local iAction = net.ReadUInt(4)
    local pPlayerOwner = net.ReadPlayer()

    if not IsValid(pPlayerOwner) then return end

    if iAction == 1 then -- Fart action

        vape_do_pulse(pPlayerOwner, 1, 0, 1, Color(5, 180, 49), pPlayerOwner:GetPos() + Vector(0, 0, 35), true)

        local tFartSounds = SHoboJob.Config.FartSounds
        local iFartSound = math.random(1, #tFartSounds)
        -- EmitSound is engine-precached and 3D-positional: far cheaper than sound.PlayFile,
        -- which re-decodes the file from disk on every call.
        pPlayerOwner:EmitSound(tFartSounds[iFartSound], SHoboJob.Config.SoundLevel, 100, SHoboJob.Config.FartVolume)

    elseif iAction == 2 then -- Rot action

        vape_do_pulse(pPlayerOwner, 1, 0, 5, Color(209, 231, 5))

        local tRotSounds = SHoboJob.Config.RotSounds
        local iRotSound = math.random(1, #tRotSounds)
        pPlayerOwner:EmitSound(tRotSounds[iRotSound], SHoboJob.Config.SoundLevel, 100, SHoboJob.Config.RotVolume)

    elseif iAction == 3 then -- Poop action

        local vecPos = net.ReadVector()

        -- Trace to find the ground position
        local traceData = {}
        traceData.start = vecPos
        traceData.endpos = vecPos - Vector(0, 0, 10000) -- Trace downward
        traceData.filter = nil -- No specific filter
        local traceResult = util.TraceLine(traceData)

        local groundPos = traceResult.HitPos or vecPos

        local ePoopModel = ClientsideModel("models/poo/poo.mdl")
        if not IsValid(ePoopModel) then return end

        ePoopModel:SetPos(groundPos)
        ePoopModel:Spawn()

        timer.Simple(5, function()
            if IsValid(ePoopModel) then ePoopModel:Remove() end
        end)

    end

end)]=])
A("addons/opti_sunseteasy_hobojob/lua/","shobojob/sh_config.lua",[=[
-- Path of the fart sound (relative to the "sound/" folder, EmitSound format)
SHoboJob.Config.FartSounds = {
    "shobojob/fart.wav",
    "shobojob/fart.wav"
}

-- Path of the rot sound (relative to the "sound/" folder, EmitSound format)
SHoboJob.Config.RotSounds = {
    "shobojob/rot.wav",
    "shobojob/rot.wav",
}

-- Sound attenuation level (how far the sound carries). 75 is the engine default.
SHoboJob.Config.SoundLevel = 75

-- Cooldown before a fart can be used again
SHoboJob.Config.FartCooldown = 3

-- Cooldown before a rot can be used again
SHoboJob.Config.RotCooldown = 3

-- Volume of the fart sound (0.0 to 1.0 because 1 is 100%)
SHoboJob.Config.FartVolume = 1

-- Volume of the rot sound (0.0 to 1.0 because 1 is 100%)
SHoboJob.Config.RotVolume = 0.5

-- Cooldown before a another poop can be launch again
SHoboJob.Config.PoopCooldown = 1

-- Max distance to hear the fart/poop sound
SHoboJob.Config.MaxDistanceSound = 500 ^ 2

-- Max distance at which the poop model (when it lands) is networked/drawn for clients.
-- Bigger than the sound distance because a model is visible from further away than a sound is heard.
-- Players beyond this distance won't receive the network message (saves bandwidth at high player counts).
SHoboJob.Config.MaxDistancePoopVisual = 2000 ^ 2

-- Safety lifetime (seconds) for a thrown poop entity that never collides (anti-accumulation).
-- In normal play the poop explodes on impact long before this; this is only a fallback.
SHoboJob.Config.PoopMaxLifetime = 15]=])
A("addons/opti_sunseteasy_mecano/lua/","mkmecanic/client/cl_functions.lua",[=[
MKMecanic.ScrW = MKMecanic.ScrW or ScrW()
MKMecanic.ScrH = MKMecanic.ScrH or ScrH()

-- Resolution scaling helpers (kept under the MKMecanic namespace to avoid
-- polluting / colliding with the global table used by other addons).
function MKMecanic.RX(x) return x / 1920 * MKMecanic.ScrW end
function MKMecanic.RY(y) return y / 1080 * MKMecanic.ScrH end

-- Local aliases for fast lookups inside render loops.
local RX, RY = MKMecanic.RX, MKMecanic.RY

function MKMecanic:Font(sFont, iSize, iWeigth, b3D2D)

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKMecanic:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKMecanic:Font:3D2D:%s:%i" or "MKMecanic:Font:%s:%i")):format(sFont, iSize)

    if not MKMecanic.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKMecanic.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKMecanic:Font3D2D(sFont, iSize)
    return MKMecanic:Font(sFont, iSize, nil, true)
end]=])
A("addons/opti_sunseteasy_mecano/lua/","mkmecanic/client/cl_hooks.lua",[=[
-- Local aliases for fast lookups inside render loops
local RX, RY = MKMecanic.RX, MKMecanic.RY

-- Pre-built font names so we don't reformat/lookup a font every frame
local fHealthFont  = MKMecanic:Font3D2D("Bold", 220)

-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKMecanic:OnScreenSizeChanged", function()

	MKMecanic.ScrW = ScrW()
	MKMecanic.ScrH = ScrH()

	MKMecanic.tRegistedFonts = {}

	-- Rebuild the cached font names for the new resolution
	fHealthFont  = MKMecanic:Font3D2D("Bold", 220)

end)

-- Shared early-out: returns the local player only if he is a mechanic
-- currently holding the wrench, nil otherwise.
local function GetActiveMecanic()

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end

	local eActiveWeapon = ply:GetActiveWeapon()
	if not IsValid(eActiveWeapon) or eActiveWeapon:GetClass() ~= "mkmecanic_wrench" then return end
	if not MKMecanic.Config.MechanicsJobs[team.GetName(ply:Team())] then return end

	return ply

end

-- Reparation en cours : style "Epure" du serveur (13/12/2026), un titre, le
-- pourcentage et une barre fine sous le viseur (outil Sunset.Epure.Action de la lib)
local fBarLerp = 0
hook.Add("HUDPaint", "MKMecanic:HUDPaint", function()

	local ply = GetActiveMecanic()
	if not ply then return end

	local bIsReparing = ply:GetNWBool("MKMecanic:Repairing", false)
	if not bIsReparing then fBarLerp = 0 return end

	local E = Sunset and Sunset.Epure
	if not E then return end

	local iTime = ply:GetNWInt("MKMecanic:RepairTime", 0)

	local iRepairTime = MKMecanic.Config.RepairTime or 5
	local iPercentage = math.Round(iTime / iRepairTime * 100)

	fBarLerp = Lerp(FrameTime() * 3, fBarLerp, math.Clamp(iPercentage / 100, 0, 1))

	E.Action("RÉPARATION DU VÉHICULE", ("%i %%"):format(iPercentage), fBarLerp, E.cAmbre)

end)

-- Draw the health of the vehicle
-- The expensive nearby-vehicle scan is cached and only refreshed a few times
-- per second instead of every single frame.
local tCachedVehicles, flNextScan = {}, 0
hook.Add("PostDrawTranslucentRenderables", "MKMecanic:PostDrawTranslucentRenderables", function(bDepth, bSky)

	if bDepth or bSky then return end

	local ply = GetActiveMecanic()
	if not ply then return end

	if CurTime() >= flNextScan then
		tCachedVehicles = MKMecanic:FindVehiclesAroundPlayer(ply, MKMecanic.Config.DistanceHealth)
		flNextScan = CurTime() + 0.25
	end

	local iEyeYaw = ply:EyeAngles().y - 90

	for i, e in ipairs(tCachedVehicles) do

		if not IsValid(e) then continue end
		if not SVMOD or not SVMOD:IsVehicle(e) then continue end

		local vecPos = e:GetPos() + e:GetUp() * (e:OBBMaxs().z + 20)
		local angPos = Angle(0, iEyeYaw, 90)

		local iHealthVehicle = math.Round(e:SV_GetPercentHealth())

		cam.Start3D2D(vecPos, angPos, 0.05)
			draw.SimpleTextOutlined(("%i%%"):format(iHealthVehicle), fHealthFont, 0, 0, color_white, 1, 1, 4, color_black)
		cam.End3D2D()

	end

end)
]=])
A("addons/opti_sunseteasy_mecano/lua/","mkmecanic/sh_config.lua",[=[
-- Distance to see the health of a vehicle
MKMecanic.Config.DistanceHealth = 500 ^ 2

-- Time to repair a vehicle
MKMecanic.Config.RepairTime = 10

-- Distance to repair a vehicle
MKMecanic.Config.DistanceRepair = 200 ^ 2

-- Mechanics jobs config
MKMecanic.Config.MechanicsJobs = {
    ["Mecanicien"] = true 
}]=])
A("addons/opti_sunseteasy_mecano/lua/","mkmecanic/sh_constants.lua",[=[
MKMecanic.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKMecanic.Constants["cColors"] = {

	["white"] = color_white,

	["black_bg1"] = Color(20, 20, 20),
	["black_bg2"] = Color(40, 40, 40),
	["black_bg3"] = Color(50, 50, 50),

	["gray_bg1"] = Color(187, 185, 185),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["blue_bg1"] = Color(21, 152, 240),
	["blue_bg2"] = Color(13, 102, 180),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),

	["yellow_bg1"] = Color(228, 152, 12)

}

-- Query allowed types
MKMecanic.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_mecano/lua/","mkmecanic/shared/sh_functions.lua",[=[
-- Get a const from the table MKMecanic.Constants
function MKMecanic:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKMecanic.Constants[sCategoryName] then
        return false, error("MKMecanic.Constants[sCategory] is not a valid category")
    end

    return MKMecanic.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKMecanic.Utils
function MKMecanic:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKMecanic:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKMecanic.Constants
function MKMecanic:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKMecanic.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKMecanic.Constants
function MKMecanic:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKMecanic.Constants["cColors"][sColorName]

end

-- Find all the vehicles around a player and a maxdistance
-- iMaxDistance is the SQUARED distance (see MKMecanic.Config.DistanceHealth)
function MKMecanic:FindVehiclesAroundPlayer(pPlayer, iMaxDistance)

    if not IsValid(pPlayer) then return {} end
    if not isnumber(iMaxDistance) then return {} end

    local tVehicles = {}

    -- ents.FindInSphere is implemented engine-side and only returns nearby
    -- entities, so we avoid iterating over the whole ents.GetAll() list.
    for i, e in ipairs(ents.FindInSphere(pPlayer:GetPos(), math.sqrt(iMaxDistance))) do

        if not IsValid(e) then continue end
        if not e:IsVehicle() then continue end

        tVehicles[#tVehicles + 1] = e

    end

    return tVehicles

end]=])
A("addons/opti_sunseteasy_pdg/lua/","mkentrep/client/cl_functions.lua",[=[
MKEntreP.ScrW = MKEntreP.ScrW or ScrW()
MKEntreP.ScrH = MKEntreP.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKEntreP.ScrW end
RY = RY or function(y) return y / 1080 * MKEntreP.ScrH end

function MKEntreP:Font(sFont, iSize, iWeigth, b3D2D)

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKEntreP:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKEntreP:Font:3D2D:%s:%i" or "MKEntreP:Font:%s:%i")):format(sFont, iSize)

    if not MKEntreP.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKEntreP.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

MKEntreP.tFont3D2DKeys = MKEntreP.tFont3D2DKeys or {}
function MKEntreP:Font3D2D(sFont, iSize)

    local sKey = (sFont or "Medium") .. (iSize or 25)
    local sCached = MKEntreP.tFont3D2DKeys[sKey]
    if sCached then return sCached end

    local sFontName = MKEntreP:Font(sFont, iSize, nil, true)
    MKEntreP.tFont3D2DKeys[sKey] = sFontName

    return sFontName

end

-- Auto wrap a text (cached: the input text/font are static, no need to recompute every frame)
MKEntreP.tWrapCache = MKEntreP.tWrapCache or {}
function MKEntreP:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local sCacheKey = ("%s|%s|%s|%s"):format(sText, iSizeMax, sFont, iMaxLines)
	if MKEntreP.tWrapCache[sCacheKey] then return MKEntreP.tWrapCache[sCacheKey] end

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	MKEntreP.tWrapCache[sCacheKey] = sShouldDraw
	return sShouldDraw

end

-- Load particles
game.AddParticles("particles/zclib_vfx.pcf")
PrecacheParticleSystem("zclib_sell")

-- Play the money particle
function MKEntreP:MoneyParticle(vecPos, angPos, eEntity)

    vecPos = vecPos or Vector()
    angPos = angPos or Angle()
    eEntity = eEntity or NULL

    ParticleEffect("zclib_sell", vecPos, angPos, eEntity)

end]=])
A("addons/opti_sunseteasy_pdg/lua/","mkentrep/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKEntreP:OnScreenSizeChanged", function()

    MKEntreP.ScrW = ScrW()
    MKEntreP.ScrH = ScrH()

    MKEntreP.tRegistedFonts = {}
    MKEntreP.tFont3D2DKeys = {}
    MKEntreP.tWrapCache = {}

end)]=])
A("addons/opti_sunseteasy_pdg/lua/","mkentrep/client/cl_interfaces.lua",[=[
-- Show the start menu
function MKEntreP:ShowStartMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    WasiedImgur:GetMaterial(MKEntreP.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(1782, 580, 1500, 580, 0)

    end)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonStartPanel", 300, 1150, 2965, 420, function() 

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Lancer mon entreprise", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the start menu
function MKEntreP:ShowChoiceMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    WasiedImgur:GetMaterial(MKEntreP.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(1782, 580, 1500, 580, 0)

    end)

    draw.SimpleText("Type d'entreprise pour ce bureau", MKEntreP:Font3D2D("Bold", 200), 3565/2, 1100, MKEntreP:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonLegal", 300, 1350, 2965/2 - 50, 420, function() 

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(7, 8)
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))

        WasiedImgur:GetMaterial("https://i.imgur.com/ilLd68M.png", function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + 200, y + 200, 200, 200, 0)
    
        end)

        draw.SimpleText("Légal", MKEntreP:Font3D2D("Bold", 120), x + w / 2, y + h / 2 - 50, MKEntreP:GetColor("white"), 1, 1)
        draw.SimpleText("Production x1", MKEntreP:Font3D2D("Medium", 110), x + w / 2, y + h / 2 + 50, MKEntreP:GetColor("white"), 1, 1)

    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonIllegal", 300 + 2965/2, 1350, 2965/2 - 50, 420, function() 

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(7, 8)
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
    
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
    
        WasiedImgur:GetMaterial("https://i.imgur.com/6YHOcFR.png", function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + 200, y + 200, 200, 200, 0)
    
        end)

        draw.SimpleText("Illégal", MKEntreP:Font3D2D("Bold", 120), x + w / 2, y + h / 2 - 50, MKEntreP:GetColor("white"), 1, 1)
        draw.SimpleText(("Production x%s"):format(MKEntreP.Config.MultiplicationIllegal), MKEntreP:Font3D2D("Medium", 110), x + w / 2, y + h / 2 + 50, MKEntreP:GetColor("white"), 1, 1)
    
    end, false)

end

-- Show the main menu
function MKEntreP:ShowMainMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount, iTabletChoice = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2), eEntity:GetTabletChoice()
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    draw.RoundedBox(0, 100, 100, 850, 420, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKEntreP:Font3D2D("Bold", 150), 525, 295, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText("Bureau d'employée", MKEntreP:Font3D2D("Bold", 150), 1830, 295, MKEntreP:GetColor("white"), 1, 1)

    draw.SimpleText(eEntity:GetPanelName() or "Maxime", MKEntreP:Font3D2D("Bold", 150), 1830, 695, MKEntreP:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKEntreP.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    WasiedImgur:GetMaterial((iTabletChoice == 1 and "https://i.imgur.com/ilLd68M.png" or "https://i.imgur.com/6YHOcFR.png"), function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 620, 200, 200, 0)

    end)

    draw.SimpleText((iTabletChoice == 1 and "Légal" or "Illégal"), MKEntreP:Font3D2D("Bold", 110), 3070, 780, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 100, 900, 3365, 380, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Document produit: %s"):format(iCocaineAmount), MKEntreP:Font3D2D("Bold", 160), 3565/2, 1080, MKEntreP:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonProduc", 100, 1850, 1645, 420, function()
    
        if eEntity.iMenuId == 9 then return end
        eEntity.iMenuId = 9

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "gray_bg1" or "gray_bg2")))
        draw.SimpleText("Voir la production", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonResell", 1825, 1850, 1645, 420, function()
    
        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(6, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg2")))
        draw.SimpleText("Revendre les documents", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonShop", 100, 1350, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg1" or "yellow_bg2")))
        draw.SimpleText("Accèdez a la boutique", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, color_black, 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonLevel", 100, 560, 850, 300, function()
    
        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(5, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Acheter un niveau", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 100), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Shop menu
function MKEntreP:ShowShopMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostProduc", 100, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 3 then return end
        eEntity.iMenuId = 3
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de production", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostResell", 100, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 4 then return end
        eEntity.iMenuId = 4
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de revente", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostSpeed", 100, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 5 then return end
        eEntity.iMenuId = 5
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de vitesses", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonSilent", 3365/2 + 120, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 6 then return end
        eEntity.iMenuId = 6
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Machine silencieuse", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonAuto", 3365/2 + 120, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 7 then return end
        eEntity.iMenuId = 7
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Production automatique", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonStock", 3365/2 + 120, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 8 then return end
        eEntity.iMenuId = 8
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Stockage", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    draw.SimpleText("Les achats de boosts sont permanant", MKEntreP:Font3D2D("Bold", 180), 3565/2, 1530, MKEntreP:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Produc menu
function MKEntreP:ShowBoostProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iProducBoost = eEntity:GetBoostProducLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_produc"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iProducBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuyProduc", 100, 530, 3365, 420, function() 

        if iProducBoost == tConfig.iMaxLevel then return end
        
        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_produc")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iProducBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iProducBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Resell menu
function MKEntreP:ShowBoostResellMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iResellBoost = eEntity:GetBoostResellLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_resell"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iResellBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuyResell", 100, 530, 3365, 420, function() 

        if iResellBoost == tConfig.iMaxLevel then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_resell")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iResellBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iResellBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Speed menu
function MKEntreP:ShowBoostSpeedMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_speed"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iSpeedBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuySpeed", 100, 530, 3365, 420, function() 

        if iSpeedBoost == tConfig.iMaxLevel then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_speed")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSpeedBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iSpeedBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Silent menu
function MKEntreP:ShowBoostSilentMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iSilentBoost = eEntity:GetBoostSilentLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_silent"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iSilentBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("%s%%"):format((1 - i * tConfig.iBoostPerLevel) * 100), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuySilent", 100, 530, 3365, 420, function() 

        if iSilentBoost == tConfig.iMaxLevel then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_silent")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSilentBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (%s%%) - %i SunCoins"):format((1 - (iSilentBoost+1) * tConfig.iBoostPerLevel) * 100, tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost AutoProduc menu
function MKEntreP:ShowBoostAutoMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local bAutoProduc = eEntity:GetAutoProduc()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))

    local tConfig = MKEntreP.Config.ShopConfig["produc_auto"]
    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuyAutoProduc", 100, 100, 3365, 420, function() 

        if bAutoProduc then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("produc_auto")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((bAutoProduc and "Boost achetée" or ("Acheter la production automatique - %i SunCoins"):format(tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 8)
    
    draw.RoundedBox(0, 100, 600, 3365, 1180, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 660, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Stock menu
function MKEntreP:ShowBoostStockMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iStockBoost = eEntity:GetBoostStockLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKEntreP:GetColor("blue_bg2"))

    local tConfig = MKEntreP.Config.ShopConfig["boost_stock"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKEntreP:GetColor((iStockBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKEntreP:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonBoostBuyStock", 100, 530, 3365, 420, function() 

        if iStockBoost == tConfig.iMaxLevel then return end

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_stock")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iStockBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iStockBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKEntreP:AutoWrapText(tConfig.sDesc, 2900, MKEntreP:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKEntreP:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKEntreP:Font3D2D("Bold", 130), 160, 1080, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

-- Show the produc menu
local iLerpTime = 0
function MKEntreP:ShowProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkentrep_panel" then return end
    eEntity.iLerpTime = eEntity.iLerpTime or 0

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local bProducStart = eEntity:GetProducStarted()

    local iMaxStock = MKEntreP:CalculateMaxStock(eEntity)

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKEntreP:GetColor("blue_bg1"))
    draw.RoundedBox(0, 1747, 600, 40, 1150, color_black)

    draw.RoundedBox(0, 100, 100, 850, 420, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKEntreP:Font3D2D("Bold", 150), 525, 295, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText("Bureau d'employée", MKEntreP:Font3D2D("Bold", 150), 1830, 295, MKEntreP:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKEntreP.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    local iTabletChoice = eEntity:GetTabletChoice()
    local iStockSeed, iStockSoil, iStockWater, iStockFertilizer = eEntity:GetSeedStock(), eEntity:GetSoilStock(), eEntity:GetWaterStock(), eEntity:GetFertilizerStock()

    draw.RoundedBox(0, 100, 600, 1550, 260, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("%s: %i/%i"):format(MKEntreP:GetElementStage(iTabletChoice, 1), iStockSeed, iMaxStock), MKEntreP:Font3D2D("Bold", 140), 180, 730, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonSeed", 1430, 640, 180, 180, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(1, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKEntreP.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 895, 1550, 260, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("%s: %i/%i"):format(MKEntreP:GetElementStage(iTabletChoice, 2), iStockSoil, iMaxStock), MKEntreP:Font3D2D("Bold", 140), 180, 1020, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonSoil", 1430, 935, 180, 180, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(2, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKEntreP.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1185, 1550, 260, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("%s: %i/%i"):format(MKEntreP:GetElementStage(iTabletChoice, 3), iStockWater, iMaxStock), MKEntreP:Font3D2D("Bold", 140), 180, 1310, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonWater", 1430, 1225, 180, 180, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(3, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKEntreP.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1475, 1550, 260, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("%s: %i/%i"):format(MKEntreP:GetElementStage(iTabletChoice, 4), iStockFertilizer, iMaxStock), MKEntreP:Font3D2D("Bold", 140), 180, 1600, MKEntreP:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonFertilizer", 1430, 1515, 180, 180, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(4, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKEntreP.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 1885, 600, 1550, 340, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Document produit: %s"):format(iCocaineAmount), MKEntreP:Font3D2D("Bold", 150), 2650, 760, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1000, 1550, 340, MKEntreP:GetColor("blue_bg2"))
    draw.SimpleText(("Valeur: %s"):format(DarkRP.formatMoney(math.floor(MKEntreP:CalculateValuesCocaine(eEntity)))), MKEntreP:Font3D2D("Bold", 150), 2650, 1160, MKEntreP:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1400, 1550, 340, MKEntreP:GetColor("blue_bg2"))

    local iTimeProduc = eEntity:GetTimeProduc()
    local iCalcProduc = MKEntreP:CalculatuteProducTime(eEntity)

    local iPercentage = math.Clamp((iTimeProduc / iCalcProduc) * 100, 0, 100)
    eEntity.iLerpTime = Lerp(FrameTime() * 2, eEntity.iLerpTime, (iTimeProduc / iCalcProduc) * 1550)

    draw.RoundedBox(0, 1885, 1400, eEntity.iLerpTime, 340, MKEntreP:GetColor("green_bg2"))

    if eEntity:GetProducStarted() then
        draw.SimpleText(("%i%%"):format(iPercentage), MKEntreP:Font3D2D("Bold", 150), 2650, 1560, MKEntreP:GetColor("white"), 1, 1)
    end

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonStartStop", 100, 1850, 1632, 420, function()

        net.Start("MKEntreP:ActionsEntity")
            net.WriteUInt(4, 8)
            net.WriteEntity(eEntity)
            net.WriteBool(not bProducStart)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "green_bg1" or "green_bg2")))
        draw.SimpleText((bProducStart and "Arrêter la production" or "Lancer la production"), MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKEntreP:Tablet:ButtonReturn", 1807, 1850, 1632, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKEntreP:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKEntreP:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKEntreP:GetColor("white"), 1, 1)
    end, false)

end

local tMenuTable = {

    [-1] = function(eEntity) MKEntreP:ShowChoiceMenu(eEntity) end,
    [0] = function(eEntity) MKEntreP:ShowStartMenu(eEntity) end,
    [1] = function(eEntity) MKEntreP:ShowMainMenu(eEntity) end,
    [2] = function(eEntity) MKEntreP:ShowShopMenu(eEntity) end,
    [3] = function(eEntity) MKEntreP:ShowBoostProducMenu(eEntity) end,
    [4] = function(eEntity) MKEntreP:ShowBoostResellMenu(eEntity) end,
    [5] = function(eEntity) MKEntreP:ShowBoostSpeedMenu(eEntity) end,
    [6] = function(eEntity) MKEntreP:ShowBoostSilentMenu(eEntity) end,
    [7] = function(eEntity) MKEntreP:ShowBoostAutoMenu(eEntity) end,
    [8] = function(eEntity) MKEntreP:ShowBoostStockMenu(eEntity) end,
    [9] = function(eEntity) MKEntreP:ShowProducMenu(eEntity) end

}

function MKEntreP:Show3D2DMenu(iMenuId, eEntity)

    if not isnumber(iMenuId) then return end

    if tMenuTable[iMenuId] then
        tMenuTable[iMenuId](eEntity)
    end

end]=])
A("addons/opti_sunseteasy_pdg/lua/","mkentrep/client/cl_network.lua",[=[
-- When a player do a action with a menu and receive a response
net.Receive("MKEntreP:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkentrep_panel" then return end

        ePanel.iMenuId = -1

    elseif iAction == 2 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkentrep_panel" then return end

        MKEntreP:MoneyParticle(ePanel:GetPos(), Angle(), ePanel)
        surface.PlaySound("buttons/lightswitch2.wav")

    elseif iAction == 3 then

        MKEntreP:MoneyParticle(LocalPlayer():GetPos(), Angle(), LocalPlayer())
        surface.PlaySound("buttons/lightswitch2.wav")

    elseif iAction == 4 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkentrep_panel" then return end

        ePanel.iMenuId = 1

    end

end)]=])
A("addons/opti_sunseteasy_pdg/lua/","mkentrep/libraries/cl_w3d_vgui.lua",[=[
-- This library has been created by Wasied on may2022
-- You are allowed to use it anywhere but you must credit the author (Wasied)
-- I do not provide any support to this library. You can still try opening an issue on GitHub to get help.
-- Have fun, Wasied.

w3d = {}
w3d.tCache = w3d.tCache or { tButtons = {} }

--[[-------------------------------------------------]]--
--[[                   LOCAL CACHE                   ]]--
--[[     As we need to optimize the best we can,     ]]--
--[[   I'm trying to CPU-optimize everything I can   ]]--
--[[-------------------------------------------------]]--

local tVGUIList = {}
local pLocal

--[[-----------------]]--
--[[ LOCAL FUNCTIONS ]]--
--[[-----------------]]--

-- Clear buttons from the cache when they are not existing anymore
local function ClearButtonsCache()

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        if SysTime() - RealFrameTime() > tInfos.iLastTime then
            w3d.tCache.tButtons[sId] = nil
        end
    end

end

--[[------------------]]--
--[[ PUBLIC FUNCTIONS ]]--
--[[------------------]]--

-- Start 3D2D context
function w3d.Start3D2D(vecTarget, angTarget, iScale, iUseDistance)

    if not IsValid(pLocal) then
        pLocal = LocalPlayer()
    end

    cam.Start3D2D(vecTarget, angTarget, iScale)

    local tTrace = pLocal:GetEyeTrace()
    local vecHitPos = util.IntersectRayWithPlane(tTrace.StartPos, tTrace.Normal, vecTarget, angTarget:Up())

    if iUseDistance and tTrace.StartPos:DistToSqr(vecTarget) > iUseDistance then
    
        w3d.tCache.iMouseX = nil
        w3d.tCache.iMouseY = nil
    
    elseif vecHitPos then
        
        local vecDelta = vecTarget - vecHitPos

        w3d.tCache.iMouseX = vecDelta:Dot(-angTarget:Forward()) / iScale
        w3d.tCache.iMouseY = vecDelta:Dot(-angTarget:Right()) / iScale
    
    end

    return true

end

-- End 3D2D context
function w3d.End3D2D()

    cam.End3D2D()
    return true

end

-- Get the mouse position relative to the screen
function w3d.GetMousePos()
    return w3d.tCache.iMouseX or 0, w3d.tCache.iMouseY or 0
end

-- Check if the mouse is hovering something on the screen
function w3d.IsHovered(x, y, w, h)

    local iMouseX, iMouseY = w3d.GetMousePos()

    if iMouseX and iMouseY then
        return iMouseX >= x and iMouseX <= x + w and iMouseY >= y and iMouseY <= y + h
    end

end

-- Create a new vgui element
function w3d.Create(sType, sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    if not isfunction(tVGUIList[sType]) then return false, "Invalid vgui type (#1)" end
    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end

    tVGUIList[sType](sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

end

-- Remove a vgui element
function w3d.Remove(sId)

    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end
    w3d.tCache.tButtons[sId] = nil 

end

-- Recreate the table of the buttons
function w3d.ReworkButtonsTable()

    local tButtons = {}

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        tInfos.sId = sId
        table.insert(tButtons, tInfos)
    end

    return tButtons

end

--[[-----------]]--
--[[ OUR HOOKS ]]--
--[[-----------]]--

-- Called when the player press the primary attack button
hook.Add("KeyPress", "w3d:KeyPress", function(pPlayer, iKey)

    if not IsFirstTimePredicted() then return end
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
    if iKey ~= IN_USE then return end

    ClearButtonsCache()

    for i, tInfos in ipairs(w3d.ReworkButtonsTable() or {}) do

        if tInfos.bHovered and not tInfos.bNoButton and tInfos.iCooldown <= os.time() then
            tInfos.iCooldown = os.time() + 2
            tInfos.fcCallback(tInfos.sId)
            hook.Run("w3d:ButtonPressed", tInfos.sId)
        end

    end

end)

--[[----------------------------------------------------]]--
--[[             CUSTOM 3D2D VGUI ELEMENTS              ]]--
--[[  In order to make the usage easy, I created some   ]]--
--[[  predefined elements that you can easily create.   ]]--
--[[----------------------------------------------------]]--

-- Button creation callback
local function CreateButton(sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    local bHovered = w3d.IsHovered(x, y, w, h)
    bNoButton = bNoButton or false

    -- Paint the button (custom or by default)
    if isfunction(fcPaint) then
        fcPaint(x, y, w, h, bHovered)
    else
        
        surface.SetDrawColor(bHovered and Color(87, 75, 144, 220) or Color(48, 57, 82, 200))
        surface.DrawRect(x, y, w, h)

        draw.SimpleText("Wasied", "Trebuchet24", x + w / 2, y + h / 2, color_white, 1, 1)

    end

    -- Make a default callback just to show it works
    if not isfunction(fcCallback) then
        fcCallback = function()
            chat.AddText(Color(0, 110, 255), "Such a great developer! This is the default callback function")
        end
    end

    -- Register the button in order to make it clickable (reuse the table to avoid per-frame allocations)
    local tBtn = w3d.tCache.tButtons[sId]
    if tBtn then
        tBtn.x, tBtn.y, tBtn.w, tBtn.h = x, y, w, h
        tBtn.bHovered = bHovered
        tBtn.fcCallback = fcCallback
        tBtn.iLastTime = SysTime()
        tBtn.iCooldown = os.time()
        tBtn.bNoButton = bNoButton
    else
        w3d.tCache.tButtons[sId] = { x = x, y = y, w = w, h = h, bHovered = bHovered, fcCallback = fcCallback, iLastTime = SysTime(), iCooldown = os.time(), bNoButton = bNoButton }
    end

end
tVGUIList["DButton"] = CreateButton]=])
A("addons/opti_sunseteasy_pdg/lua/","mkentrep/libraries/cl_wasiedimgur.lua",[=[
-- just because joeyyfrench is so fucking stupid, we need to rework it entirely just for mkprod...
-- and make it 2000% easier because why tf is it that hard?

WasiedImgur = WasiedImgur or {}
WasiedImgur.Cache = {}
WasiedImgur.CacheExpire = {}
WasiedImgur.Downloading = {}
WasiedImgur.DownloadQueue = {}

-- Some configurations
local iCacheDuration = 10 * 60 -- How long the image will be memory-stored before being automatically deleted

-- Get the filename based on a imgur link
function WasiedImgur:GetFilenameFromLink(sLink)
    return string.match(sLink, "i%.imgur%.com/(.+)$")
end

-- Download an imgur image and return the material containing the image
-- Warning: This must be a link with this format: i.imgur.com/XXX.XXX
function WasiedImgur:DownloadFromImgur(sImageLink, fcSuccess, fcError)

    if not string.match(sImageLink, "^https?://i%.imgur%.com/[%w%p]+%.%a%a%a%a?$") then
        return fcError(("Invalid imgur link format: '%s'"):format(sImageLink))
    end

    http.Fetch(sImageLink, function(sData)

        if not file.IsDir("wasied_imgur", "DATA") then
            file.CreateDir("wasied_imgur")
        end

        local sFilename = "wasied_imgur/"..self:GetFilenameFromLink(sImageLink)
        file.Write(sFilename, sData)

        if isfunction(fcSuccess) then
        
            local mMaterial = Material(("../data/%s"):format(sFilename))
            fcSuccess(mMaterial)
        
        end

        -- SUNSET 16/12/2026 : le fichier reste sur le disque. Quand le jeu recharge ses textures
        -- (alt-tab en plein écran, 2e jeu lancé...), il relit l'image depuis ce fichier. Il était effacé
        -- ici : le logo et l'étoile VIP devenaient des carrés de couleur jusqu'au redémarrage du jeu.

    end, function(sError)

        if isfunction(fcError) then
            fcError(("Unable to download image '%s' from HTTP. Error: %s"):format(sImageLink, sError))
        end

    end)

end

-- Get a material or download it if it's not already existing
function WasiedImgur:GetMaterial(sLink, fcHasCallback)

    -- If the cache exists, call the draw function
    if WasiedImgur.Cache[sLink] then

        WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration
        if isfunction(fcHasCallback) then fcHasCallback(WasiedImgur.Cache[sLink]) end

        return WasiedImgur.Cache[sLink]

    end

    -- If not, then download it and do not draw
    if WasiedImgur.Downloading[sLink] then return end
    WasiedImgur.Downloading[sLink] = true

    -- Insert it to the download queue
    local iIdx = table.insert(WasiedImgur.DownloadQueue, {
        sLink = sLink,
        fcDo = function()
            WasiedImgur:DownloadFromImgur(sLink, function(mMaterial)
                
                WasiedImgur.Cache[sLink] = mMaterial
                WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                fcHasCallback(mMaterial)

                -- Trigger the next download if there's any
                if WasiedImgur.DownloadQueue[1] then
                    WasiedImgur.DownloadQueue[1].fcDo()
                end

            end, function(sError)

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                print("WasiedImgur Error: ", sError)

            end)
        end
    })

    if iIdx == 1 then
        WasiedImgur.DownloadQueue[1].fcDo()
    end

end

-- Create the timer that will clear the cache
timer.Create("WasiedImgur:ClearCache", 5, 0, function()
    ProtectedCall(function()
    
        local iCur = CurTime()

        for sLink, iExpireAt in pairs(WasiedImgur.CacheExpire) do
            
            if iExpireAt < iCur then
                WasiedImgur.Cache[sLink] = nil
                WasiedImgur.CacheExpire[sLink] = nil
            end
        
        end
    
    end)
end)]=])
A("addons/opti_sunseteasy_pdg/lua/","mkentrep/sh_config.lua",[=[
-- Distance to see the cocaine tablet
MKEntreP.Config.DistanceCocaineTablet = 500 ^ 2

-- Distance to take action on the tablet
MKEntreP.Config.DistanceActionTablet = 150 ^ 2

-- Logo of the cocaine system
MKEntreP.Config.LogoImgur = "https://i.imgur.com/XffiGVO.png"

-- Default sound level
MKEntreP.Config.DefaultSoundLevel = 100

-- Multiplication for the illegal system
MKEntreP.Config.MultiplicationIllegal = 1.50

-- Jobs who can use the tablet and sell
MKEntreP.Config.JobsTablet = {
    ["PDG d'entreprise"] = true,
}

-- Elements of production per stage
MKEntreP.Config.ElementsProduction = {

    [1] = { -- Légal

        [1] = "Papier",
        [2] = "Stylo",
        [3] = "Dossier",
        [4] = "Client"

    },
    [2] = { -- Illégal

        [1] = "Bitcoin",
        [2] = "Virus",
        [3] = "Serveur",
        [4] = "Botnet"

    }
    
}

-- Name of the NPC (random)
MKEntreP.Config.NPCName = {
    "Pierre",
    "Jean",
    "Paul",
    "Jacques",
    "Marie",
    "Sophie",
    "Lucie",
    "Julie",
    "Thomas",
    "Nicolas",
    "Alexandre",
    "Antoine",
    "Maxime",
    "Romain",
    "Baptiste",
    "Laurent",
    "François",
    "Sylvain",
    "Sébastien",
    "Guillaume",
    "Mathilde",
    "Connor",
    "Marley",
    "Maya",
    "Winter",
}

-- Icon of basket
MKEntreP.Config.IconBasket = "https://i.imgur.com/O1uTxwx.png"

-- Price of a kg of cocaine
MKEntreP.Config.PriceCocaine = 2875

-- Time to produce a cocaine
MKEntreP.Config.TimeToProduce = 60

-- Percent of produce per level
MKEntreP.Config.PercentProducePerLevel = 0.02

-- Default amount of cocaine produced
MKEntreP.Config.DefaultAmountProduce = 0.1

-- Default amount max of a stock
MKEntreP.Config.DefaultMaxStock = 5

-- Price of a stock
MKEntreP.Config.StockPrice = 10

-- Max level on a tablet
MKEntreP.Config.MaxLevelTablet = 10

-- Price of a level of tablet
MKEntreP.Config.TabletPrice = 2500

-- Tablet Shop configuration
MKEntreP.Config.ShopConfig = {

    ["boost_produc"] = {
        bIsBoost = true,
        sName = "Boost de production",
        sDesc = "Augmente la production globale, permettant de générer plus de récoltes à chaque cycle. Idéal pour maximiser vos profits rapidement !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_resell"] = {
        bIsBoost = true,
        sName = "Boost de revente",
        sDesc = "Augmente le prix de revente de votre production. Obtenez des marges plus élevées et maximisez vos revenus à chaque transaction.",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_speed"] = {
        bIsBoost = true,
        sName = "Boost de vitesse",
        sDesc = "Accélère le processus, réduisant le temps d'attente pour une récolte prête. Plus rapide, plus rentable !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_silent"] = {
        bIsBoost = true,
        sName = "Machine silencieuse",
        sDesc = "Réduit la bruit de votre machine, diminuant les risques d'attirer l'attention. Restez discret tout en produisant à pleine capacité.",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 0.25
    },
    
    ["produc_auto"] = {
        bIsBoost = false,
        sName = "Production automatique",
        sDesc = "Automatise la récolte de votre production. Détendez-vous pendant que vos machines travaillent pour vous !",
        iCoinsPrice = 500,
        iMaxLevel = 1,
        iBoostPerLevel = 3600
    },
    
    ["boost_stock"] = {
        bIsBoost = true,
        sName = "Stockage amélioré",
        sDesc = "Augmente la capacité de stockage de vos ingrédients essentiels à la production. Ne laissez plus une pénurie freiner vos activités lucratives !",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 1
    },
    
    

}]=])
A("addons/opti_sunseteasy_pdg/lua/","mkentrep/sh_constants.lua",[=[
MKEntreP.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKEntreP.Constants["cColors"] = {

	["white"] = color_white,

    ["blue_bg1"] = Color(27, 28, 37),
    ["blue_bg2"] = Color(19, 21, 29),
    ["blue_bg3"] = Color(11, 12, 19),
    ["blue_bg4"] = Color(23, 25, 44),
	["blue_bg5"] = Color(10, 167, 214),

	["gray_bg1"] = Color(114, 110, 110),
	["gray_bg2"] = Color(105, 100, 100),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),
    ["green_bg4"] = Color(39, 174, 96),
    ["green_bg5"] = Color(76, 209, 55),

	["yellow_bg1"] = Color(253, 138, 7),
	["yellow_bg2"] = Color(221, 112, 10)

}

-- Query allowed types
MKEntreP.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_pdg/lua/","mkentrep/shared/sh_functions.lua",[=[
-- Get a const from the table MKEntreP.Constants
function MKEntreP:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKEntreP.Constants[sCategoryName] then
        return false, error("MKEntreP.Constants[sCategory] is not a valid category")
    end

    return MKEntreP.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKEntreP.Utils
function MKEntreP:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKEntreP:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKEntreP.Constants
function MKEntreP:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKEntreP.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKEntreP.Constants
function MKEntreP:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKEntreP.Constants["cColors"][sColorName]

end

-- Get a time played formatted
function MKEntreP:GetFormattedTime(iTime, iType)

    iTime = iTime or 60
    iType = iType or 4

    local iHours = math.floor(iTime / 3600)
    local iMinutes = math.floor((iTime % 3600) / 60)
    local iRemainSeconds = iTime % 60

    local tTypes = {
        [1] = iHours,
        [2] = iMinutes,
        [3] = iRemainSeconds,
        [4] = iTime
    }

    return tTypes[iType]

end

-- Find a package by his unique id
function MKEntreP:GetPackageByID(sConfigId)

    if not isstring(sConfigId) then
        return false, error("sConfigId is not valid string")
    end

    return MKEntreP.Config.ShopConfig[sConfigId] or false

end

function MKEntreP:CalculateMaxStock(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKEntreP.Config.ShopConfig["boost_stock"]
    local iStockBoost = eEntity:GetBoostStockLevel()

    local iBoost = (tConfig.iBoostPerLevel * iStockBoost) + 1
    return (MKEntreP.Config.DefaultMaxStock * iBoost)

end

function MKEntreP:CalculatuteProducTime(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKEntreP.Config.ShopConfig["boost_speed"]
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    local iTime = ((tConfig.iBoostPerLevel) * iSpeedBoost) + 1
    return math.Round(MKEntreP.Config.TimeToProduce / iTime)

end

function MKEntreP:CalculateValuesCocaine(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKEntreP.Config.ShopConfig["boost_resell"]

	local iTabletChoice = eEntity:GetTabletChoice()
    local iResellBoost = eEntity:GetBoostResellLevel()

    local iCocaineAmount = math.Round(eEntity:GetCocaineAmount(), 2)
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1
	local iDefaultPrice = MKEntreP.Config.PriceCocaine
    
    if iTabletChoice == 1 then
        return ((iDefaultPrice * iCocaineAmount) * iBoost)
    end

	return (((iDefaultPrice * MKEntreP.Config.MultiplicationIllegal) * iCocaineAmount) * iBoost)
    
end

function MKEntreP:CalculateValuesCocainePlayer(iResellBoost, iCocaineAmount, iTabletChoice)

    iResellBoost = iResellBoost or 0
    iCocaineAmount = iCocaineAmount or 0
    iTabletChoice = iTabletChoice or 1

    local tConfig = MKEntreP.Config.ShopConfig["boost_resell"]
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1
    local iDefaultPrice = MKEntreP.Config.PriceCocaine

    if iTabletChoice == 1 then
        return ((iDefaultPrice * iCocaineAmount) * iBoost)
    end

    return (((iDefaultPrice * MKEntreP.Config.MultiplicationIllegal) * iCocaineAmount) * iBoost)

end

-- Get the element of a stage
function MKEntreP:GetElementStage(iStage, iElement)

    iStage = iStage or 1
    iElement = iElement or 1

    return MKEntreP.Config.ElementsProduction[iStage][iElement]

end

-- Calculate the sound level of the entity
function MKEntreP:CalculateSoundLevel(iBoostLevel)

    iBoostLevel = iBoostLevel or 0
    local tBoosts = {
        [0] = 70,
        [1] = 52.5,
        [2] = 35,
        [3] = 17.5,
        [4] = 0
    }

    return tBoosts[iBoostLevel]

end

function MKEntreP:CalculateAmountCocaine(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKEntreP.Config.ShopConfig["boost_produc"]

    local iEntityLevel = eEntity:GetTabletLevel()
    local iProducBoost = eEntity:GetBoostProducLevel()

    local iAmountPerLevel = (MKEntreP.Config.PercentProducePerLevel * iEntityLevel)
    local iBoost = (tConfig.iBoostPerLevel * iProducBoost) + 1

    return ((MKEntreP.Config.DefaultAmountProduce * iBoost) + (MKEntreP.Config.DefaultAmountProduce * iAmountPerLevel))

end]=])
A("addons/opti_sunseteasy_peche/lua/","mkfishs/client/cl_functions.lua",[=[
MKFishs.ScrW = MKFishs.ScrW or ScrW()
MKFishs.ScrH = MKFishs.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKFishs.ScrW end
RY = RY or function(y) return y / 1080 * MKFishs.ScrH end

function MKFishs:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKFishs:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKFishs:Font:3D2D:%s:%i" or "MKFishs:Font:%s:%i")):format(sFont, iSize)

    if not MKFishs.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKFishs.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKFishs:Font3D2D(sFont, iSize)
    return MKFishs:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKFishs:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	return sShouldDraw

end

-- Load particles
game.AddParticles("particles/zclib_vfx.pcf")
PrecacheParticleSystem("zclib_sell")

-- Play the money particle
function MKFishs:MoneyParticle(vecPos, angPos, eEntity)

    vecPos = vecPos or Vector()
    angPos = angPos or Angle()
    eEntity = eEntity or NULL

    ParticleEffect("zclib_sell", vecPos, angPos, eEntity)

end]=])
A("addons/opti_sunseteasy_peche/lua/","mkfishs/client/cl_hooks.lua",[=[
MKFishs.tPlayerInventory = MKFishs.tPlayerInventory or {}
MKFishs.tInventoryCounts = MKFishs.tInventoryCounts or {}
MKFishs.tFishingZones = MKFishs.tFishingZones or {}
MKFishs.tToolConfig = MKFishs.tToolConfig or {}

-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKFishs:OnScreenSizeChanged", function()

    MKFishs.ScrW = ScrW()
    MKFishs.ScrH = ScrH()

    MKFishs.tRegistedFonts = {}

end)

-- Sac de peche, consigne et peche en cours.
-- Style "Epure" du serveur (13/12/2026) : pas de boite, textes contoures et trait
-- de couleur. Outils Sunset.Epure de la lib, pris a la premiere image (la lib peut
-- se charger apres ce fichier). Le sac n'affiche que les poissons qu'on a.
local E
local fBarLerp = 0
local iAlphaText = 0
hook.Add("HUDPaint", "MKFishs:HUDPaint", function()

    local ply = LocalPlayer()
    if not ply:Alive() then return end
    if not MKFishs.Config.FishingJobs[team.GetName(ply:Team())] then return end

    E = E or (Sunset and Sunset.Epure)
    if not E then return end
    local U = E.U

    local tInvCounts = MKFishs.tInventoryCounts
    local tFishsConfig = MKFishs.Config.FishsTypes

    -- sac : une ligne par sorte de poisson qu'on a, le total a cote du titre
    local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
    local hTitre, hLigne = U(22), U(20)

    local iLignes, iTotal, wNb, wNom = 0, 0, 0, 0
    for i, t in ipairs(tFishsConfig) do
        local c = tInvCounts[t.sFishName]
        if c and (c.count or 0) > 0 then
            iLignes = iLignes + 1
            iTotal = iTotal + (c.total or 0)
            wNb = math.max(wNb, (E.Largeur("x" .. c.count, pVal)))
            wNom = math.max(wNom, (E.Largeur(t.sFishName, pVal)))
        end
    end

    local h = hTitre + iLignes * hLigne
    local x = U(25)
    local y = E.Pile("hg", "peche", 5, h)
    local xT = x + E.Trait(x, y + U(2), h - U(4), E.cBleu) + U(9)

    local tw = E.Texte("SAC DE PÊCHE", pTitre, xT, y + hTitre / 2, E.cTexte)
    if iLignes == 0 then
        E.Texte("vide", pPetit, xT + tw + U(9), y + hTitre / 2, E.cGris)
    else
        E.Texte(DarkRP.formatMoney(iTotal), pPetit, xT + tw + U(9), y + hTitre / 2, E.cVert)
    end

    local ly = y + hTitre + hLigne / 2
    for i, t in ipairs(tFishsConfig) do
        local c = tInvCounts[t.sFishName]
        if c and (c.count or 0) > 0 then
            E.Texte("x" .. c.count, pVal, xT, ly, E.cBleu)
            E.Texte(t.sFishName, pVal, xT + wNb + U(8), ly, E.cTexte)
            E.Texte(DarkRP.formatMoney(c.total or 0), pPetit, xT + wNb + U(8) + wNom + U(14), ly, E.cGris)
            ly = ly + hLigne
        end
    end

    local iFrameTime = FrameTime()

    -- consigne dans une zone de peche (en haut au centre, rangee avec les annonces)
    local bInZone = ply:GetNWBool("MKFishs:InFishingZone", false)
    iAlphaText = Lerp(iFrameTime * 8, iAlphaText, (bInZone and 255 or 0))

    if iAlphaText > 3 then
        local eActiveWeapon = ply:GetActiveWeapon()
        local bCanne = IsValid(eActiveWeapon) and eActiveWeapon:GetClass() == "mkfishs_rod"
        local hy = E.Pile("hc", "peche_consigne", 7, U(24))
        E.Texte(bCanne and "Clic gauche pour pêcher" or "Prenez votre canne à pêche en main", Sunset:CreateFont("Bold", 17),
            ScrW() / 2, hy + U(12), E.cTexte, TEXT_ALIGN_CENTER, nil, iAlphaText / 255)
    end

    -- peche en cours : barre fine sous le viseur, et la touche de la peche automatique
    local bIsFishing = ply:GetNWBool("MKFishs:FishingPlayer", false)
    if bIsFishing then
        
        local iFishingTime = (MKFishs.Config.FishingTime or 5)
        local iTime = math.min(ply:GetNWInt("MKFishs:FishingTime", 0), iFishingTime)
        local bAutoFish = ply:GetNWBool("MKFishs:AutoFishing", false)

        local iPercentage = math.Round(iTime / iFishingTime * 100)
        fBarLerp = Lerp(iFrameTime * 3, fBarLerp, math.Clamp(iPercentage / 100, 0, 1))

        local iBas = E.Action("PÊCHE EN COURS", ("%i %%"):format(iPercentage), fBarLerp, E.cAmbre)

        local sAuto = bAutoFish and "Arrêter la pêche automatique" or "Lancer la pêche automatique"
        local pAuto = Sunset:CreateFont("Bold", 14)
        local kw = E.LargeurTouche("E", 12)
        local ax = (ScrW() - kw - U(8) - (E.Largeur(sAuto, pAuto))) / 2
        local ay = iBas + U(20)
        E.Touche(ax, ay, "E", 12)
        E.Texte(sAuto, pAuto, ax + kw + U(8), ay, bAutoFish and E.cVert or E.cGris)

    else
        fBarLerp = 0
    end

end)

-- Draw a box in the world
hook.Add("PostDrawTranslucentRenderables", "MKFishs:PostDrawTranslucentRenderables", function()

    -- SUNSET PERF 22/12/2026 : rien a dessiner tant que l'outil n'a pas pose un coin (tous les joueurs sauf un admin)
    if not MKFishs.tToolConfig.bShouldDrawBox then return end

    local eActiveWeapon = (LocalPlayer():GetActiveWeapon() or false)
    local tSelectedTool = (LocalPlayer():GetTool() or {Mode = "nil"})

    local tToolConfig = MKFishs.tToolConfig
    local bIsUsingTool = (IsValid(eActiveWeapon) and eActiveWeapon:GetClass() == "gmod_tool" and tSelectedTool.Mode == "mkfishs_config")
	
    if bIsUsingTool and tToolConfig.bShouldDrawBox then

        local vecEndPos = (isvector(tToolConfig.vecEndPos) and tToolConfig.vecEndPos or LocalPlayer():GetEyeTrace().HitPos)
        render.SetColorMaterial()

        cam.IgnoreZ(true)
		    render.DrawWireframeBox(Vector(), Angle(), tToolConfig.vecStartPos, vecEndPos, color_white)
        cam.IgnoreZ(false)

	end
		
end)]=])
A("addons/opti_sunseteasy_peche/lua/","mkfishs/client/cl_network.lua",[=[
-- When a player fishing a new fish in his inventory
net.Receive("MKFishs:ActionsPlayer", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then

        local iCount = net.ReadUInt(16)
        local tFishInventory = {}
        local tTypes = MKFishs.Config.FishsTypes

        -- Rebuild per-type counts/totals once, here, instead of every HUD frame.
        local tCounts = {}

        for i = 1, iCount do

            local tFish = tTypes[net.ReadUInt(8)]
            if tFish then

                tFishInventory[#tFishInventory + 1] = tFish

                local c = tCounts[tFish.sFishName]
                if c then
                    c.count = c.count + 1
                    c.total = c.total + tFish.iFishPrice
                else
                    tCounts[tFish.sFishName] = { count = 1, total = tFish.iFishPrice }
                end

            end

        end

        MKFishs.tPlayerInventory = tFishInventory
        MKFishs.tInventoryCounts = tCounts

    elseif iAction == 2 then

        local tFishingZones = net.ReadTable()
        if not tFishingZones then return end

        MKFishs.tFishingZones = tFishingZones

    elseif iAction == 3 then

        MKFishs:MoneyParticle(LocalPlayer():GetPos(), Angle(), LocalPlayer())
        surface.PlaySound("buttons/lightswitch2.wav")

    end

end)

-- When a administrator use the tool config
net.Receive("MKFishs:ActionsTool", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then
        
        MKFishs.tToolConfig.bShouldDrawBox = false
        MKFishs.tToolConfig.vecStartPos = nil
        MKFishs.tToolConfig.vecEndPos = nil

        local eActiveWeapon = (LocalPlayer():GetActiveWeapon() or false)
        local tSelectedTool = (LocalPlayer():GetTool() or {Mode = "nil"})
    
        local bIsUsingTool = (IsValid(eActiveWeapon) and eActiveWeapon:GetClass() == "gmod_tool" and tSelectedTool.Mode == "mkfishs_config")       

        if bIsUsingTool then
            tSelectedTool.iToolState = 1
        end

    end

end)]=])
A("addons/opti_sunseteasy_peche/lua/","mkfishs/sh_config.lua",[=[
-- Admin ranks who can configurate the zones
MKFishs.Config.AdminRanks = {

    ["superadmin"] = true,
    ["supersuperadmin"] = true

}

-- VIPs ranks who can autofishing
MKFishs.Config.VIPRanks = {

    ["superadmin"] = true,
    ["viplegendary"] = true,
    ["vipdiamond"] = true,
    ["vipor"] = true

}

-- Limit of the inventory
MKFishs.Config.InventoryLimit = 100

-- Jobs who can fishing
MKFishs.Config.FishingJobs = {
    ["Pecheur"] = true
}

-- Time to fishing a fish in the water
MKFishs.Config.FishingTime = 5

-- Types of fishs that can be fished
MKFishs.Config.FishsTypes = {

    {
        sFishName = "Sardine",
        iFishPrice = 50,
        iFishChance = 0.60,
        iFishRarety = 1 -- 60% chance de pêcher ce poisson
    },
    {
        sFishName = "Merlan",
        iFishPrice = 75,
        iFishChance = 0.25,
        iFishRarety = 1 -- 25% chance de pêcher ce poisson
    },
    {
        sFishName = "Dorade",
        iFishPrice = 100,
        iFishChance = 0.10,
        iFishRarety = 2 -- 10% chance de pêcher ce poisson
    },
    {
        sFishName = "Thon",
        iFishPrice = 200,
        iFishChance = 0.04,
        iFishRarety = 3 -- 4% chance de pêcher ce poisson
    },
    {
        sFishName = "Espadon",
        iFishPrice = 300,
        iFishChance = 0.01,
        iFishRarety = 4 -- 1% chance de pêcher ce poisson
    },
    {
        sFishName = "Requin",
        iFishPrice = 10000,
        iFishChance = 0.01,
        iFishRarety = 5 -- 1% chance de pêcher ce poisson
    }
    

}]=])
A("addons/opti_sunseteasy_peche/lua/","mkfishs/sh_constants.lua",[=[
MKFishs.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKFishs.Constants["mMaterials"] = {
	["polygons_draw"] = Material("debug/debugdrawflatpolygons")
}

MKFishs.Constants["cColors"] = {

	["white"] = color_white,

	["black_bg1"] = Color(20, 20, 20),
	["black_bg2"] = Color(40, 40, 40),
	["black_bg3"] = Color(50, 50, 50),

	["gray_bg1"] = Color(187, 185, 185),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["blue_bg1"] = Color(21, 152, 240),
	["blue_bg2"] = Color(13, 102, 180),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),

	["yellow_bg1"] = Color(202, 163, 8),
	["yellow_bg2"] = Color(158, 128, 8),

    ["armory_blue"] = Color(0, 63, 255),
    ["armory_green"] = Color(19, 246, 0)

}

-- Query allowed types
MKFishs.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_peche/lua/","mkfishs/shared/sh_functions.lua",[=[
-- Get a const from the table MKPoliceS.Constants
function MKFishs:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKFishs.Constants[sCategoryName] then
        return false, error("MKFishs.Constants[sCategory] is not a valid category")
    end

    return MKFishs.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKFishs.Utils
function MKFishs:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKFishs:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKFishs.Constants
function MKFishs:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKFishs.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKFishs.Constants
function MKFishs:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKFishs.Constants["cColors"][sColorName]

end

-- Check if a world-space AABB (eMins/eMaxs) overlaps a box defined by two arbitrary corners.
-- Corners are normalized with min/max so the zone works regardless of the order they were placed.
local function AABBOverlapsBox( eMins, eMaxs, vecA, vecB )

    local minX, maxX = math.min(vecA.x, vecB.x), math.max(vecA.x, vecB.x)
    local minY, maxY = math.min(vecA.y, vecB.y), math.max(vecA.y, vecB.y)
    local minZ, maxZ = math.min(vecA.z, vecB.z), math.max(vecA.z, vecB.z)

    return eMins.x <= maxX and eMaxs.x >= minX
       and eMins.y <= maxY and eMaxs.y >= minY
       and eMins.z <= maxZ and eMaxs.z >= minZ

end

-- Check if a player is in a box zone.
-- Same "the player's volume touches the zone" semantics as the old ents.FindInBox version,
-- but with pure vector math: no per-tick entity query, no disk access.
function MKFishs:CheckPlayerZone( pPlayer, tFishingZones )

    if not IsValid(pPlayer) then return false end
    if not tFishingZones then return false end

    local eMins, eMaxs = pPlayer:WorldSpaceAABB()

    for i = 1, #tFishingZones do

        local t = tFishingZones[i]
        if t.vecStartPos and t.vecEndPos and AABBOverlapsBox( eMins, eMaxs, t.vecStartPos, t.vecEndPos ) then
            return true
        end

    end

    return false

end

-- Resolve a fish type name to its index in the config (built lazily, cached).
-- Used to send inventories over the network as compact type indices instead of full tables.
function MKFishs:GetFishTypeIndex(sFishName)

    if not MKFishs.tFishIndexByName then

        MKFishs.tFishIndexByName = {}
        for i = 1, #MKFishs.Config.FishsTypes do
            MKFishs.tFishIndexByName[MKFishs.Config.FishsTypes[i].sFishName] = i
        end

    end

    return MKFishs.tFishIndexByName[sFishName] or 0

end

-- Give a random fish to a player (calculate the rarity by chance in the configuration)
function MKFishs:GiveRandomFish()

    -- Tirage pondéré par iFishChance : chaque poisson sort avec la probabilité
    -- de la config (l'ancien calcul "chance la plus proche" rendait le Requin impossible)
    local tFishs = MKFishs.Config.FishsTypes

    local iTotal = 0
    for i = 1, #tFishs do
        iTotal = iTotal + math.max(tFishs[i].iFishChance or 0, 0)
    end
    if iTotal <= 0 then return false end

    local iRoll = math.Rand(0, iTotal)
    for i = 1, #tFishs do
        iRoll = iRoll - math.max(tFishs[i].iFishChance or 0, 0)
        if iRoll <= 0 then return tFishs[i] end
    end

    return tFishs[#tFishs]

end

-- Check how much same fish in the player inventory
function MKFishs:CheckFishInInventory(tFishsTable, sFishName)

    if not istable(tFishsTable) then return false end
    if not isstring(sFishName) then return false end

    local iCount, iTotalAmount = 0, 0
    for i = 1, #tFishsTable do

        local tFish = tFishsTable[i]
        if tFish.sFishName == sFishName then
            iCount = iCount + 1
            iTotalAmount = iTotalAmount + tFish.iFishPrice
        end

    end

    return iCount, iTotalAmount

end]=])
A("addons/opti_sunseteasy_policesystem/lua/","mkpolices/client/cl_functions.lua",[=[
MKPoliceS.ScrW = MKPoliceS.ScrW or ScrW()
MKPoliceS.ScrH = MKPoliceS.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKPoliceS.ScrW end
RY = RY or function(y) return y / 1080 * MKPoliceS.ScrH end

-- Caches client (vidés sur changement de résolution dans cl_hooks)
MKPoliceS.tFontCache = MKPoliceS.tFontCache or {}
MKPoliceS.tWrapCache = MKPoliceS.tWrapCache or {}

function MKPoliceS:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then

		local sKey = ("%s|%s|%s|%s"):format(tostring(sFont), tostring(iSize), tostring(iWeigth), tostring(b3D2D))
		local xCached = MKPoliceS.tFontCache[sKey]
		if xCached ~= nil then return xCached end

		local xFont = Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
		if xFont ~= nil then MKPoliceS.tFontCache[sKey] = xFont end

		return xFont

	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKPoliceS:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKPoliceS:Font:3D2D:%s:%i" or "MKPoliceS:Font:%s:%i")):format(sFont, iSize)

    if not MKPoliceS.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKPoliceS.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKPoliceS:Font3D2D(sFont, iSize)
    return MKPoliceS:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKPoliceS:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local sCacheKey = ("%s|%s|%s|%s"):format(tostring(sText), tostring(iSizeMax), tostring(sFont), tostring(iMaxLines))
	local sCached = MKPoliceS.tWrapCache[sCacheKey]
	if sCached ~= nil then return sCached end

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	MKPoliceS.tWrapCache[sCacheKey] = sShouldDraw

	return sShouldDraw

end]=])
A("addons/opti_sunseteasy_policesystem/lua/","mkpolices/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKPoliceS:OnScreenSizeChanged", function()

    MKPoliceS.ScrW = ScrW()
    MKPoliceS.ScrH = ScrH()

    MKPoliceS.tRegistedFonts = {}
    MKPoliceS.tFontCache = {}
    MKPoliceS.tWrapCache = {}

end)]=])
A("addons/opti_sunseteasy_policesystem/lua/","mkpolices/client/cl_interfaces.lua",[=[
-- Open the weapons menu
-- Anciens menus (Sunset:Frame jaune) : gardés en secours si le kit SunsetUI
-- n'est pas chargé. Les menus normaux sont plus bas (OpenPoliceShop).
function MKPoliceS:OpenWeaponMenuOld(tPlayerData, bNoAnim, iConfigId)

    if IsValid(self.vWeaponMenu) then
        self.vWeaponMenu:Remove()
    end

    tPlayerData = tPlayerData or {}
    bNoAnim = bNoAnim or false

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(900), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Armurerie de Police")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vWeaponMenu = vFrame
    local tWeaponsConfig = MKPoliceS.Config.WeaponsConfig

    local vContentPanel = vFrame:Add("DPanel")
    vContentPanel:Dock(FILL)
    vContentPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vContentPanel.sClassSelected = ""
    function vContentPanel:Paint(w, h)

        draw.RoundedBox(0, RX(10), RY(10), RX(520), RY(50), MKPoliceS:GetColor("yellow_bg1"))
        draw.SimpleText("LÉTAL", MKPoliceS:Font("Bold", 26), RX(270), RY(34), color_black, 1, 1)
        
    end

    local vScrollPanel = vgui.Create("DScrollPanel", vContentPanel)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(10), RY(70), RX(350), RY(10))
    vScrollPanel:GetVBar():SetWide(0)

    local function CreateWeaponInfos(sClassName, tConfig, iConfigId)

        if not isstring(sClassName) or not istable(tConfig) then return end
        if not isnumber(iConfigId) then return end

        if IsValid(vContentPanel.vWeaponPanel) then vContentPanel.vWeaponPanel:Remove() end

        local tWeaponInfos = MKPoliceS:GetWeaponInfos(sClassName) or {PrintName = "Not found"}
        local vWeaponPanel = vgui.Create("DPanel", vContentPanel)
        vWeaponPanel:SetSize(RX(335), RY(510))
        vWeaponPanel:SetPos(RX(540), RY(10))
        function vWeaponPanel:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, RY(200), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(215), w, RY(50), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(280), w, RY(150), MKPoliceS:GetColor("black_bg3"))
            
            surface.SetDrawColor(color_white)
            surface.DrawOutlinedRect(0, RY(215), w, RY(50), 1)
    
            draw.SimpleText(tWeaponInfos.PrintName, MKPoliceS:Font("Medium", 20), RX(15), RY(239), color_white, 0, 1)
            draw.SimpleText(tConfig.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(239), color_white, 2, 1)

            local sDescription = MKPoliceS:AutoWrapText(tConfig.sDescription, RX(235), MKPoliceS:Font("Medium", 20), 6)
            draw.DrawText(sDescription, MKPoliceS:Font("Medium", 20), RX(15), RY(295), color_white, 0, 1)

        end

        vContentPanel.vWeaponPanel = vWeaponPanel

        local vWeaponModel = vgui.Create("SpawnIcon", vWeaponPanel)
        vWeaponModel:SetSize(RX(335), RY(200))
        vWeaponModel:SetPos(0, 0)
        vWeaponModel:SetModel(tWeaponInfos.WorldModel or "models/weapons/w_pist_deagle.mdl")
        vWeaponModel:SetTooltip(false)
        vWeaponModel.PaintOver = nil

        local vTakeButton = vgui.Create("DButton", vWeaponPanel)
        vTakeButton:SetSize(RX(335), RY(50))
        vTakeButton:SetPos(0, RY(450))
        vTakeButton:SetText("")
        function vTakeButton:Paint(w, h)

            self.bHavePackage = MKPoliceS:HavePackageClient(tConfig.iUniqueId, tPlayerData)
    
            draw.RoundedBox(0, 0, 0, w, h, MKPoliceS:GetColor("yellow_bg1"))
            draw.SimpleText((LocalPlayer():HasWeapon(tConfig.sClassName) and "Déjà prise" or (tConfig.bBuyable and (self.bHavePackage and "Prendre" or ("Déverouiller %i SunCoins"):format(tConfig.iCoinsPrice)) or "Prendre")), MKPoliceS:Font("Bold", 26), RX(160), RY(25), color_black, 1, 1)
    
        end
        function vTakeButton:DoClick()

            if LocalPlayer():HasWeapon(tConfig.sClassName) then
                return notification.AddLegacy("Vous avez déjà cette arme sur vous", NOTIFY_ERROR, 5)
            end

            net.Start("MKPoliceS:ActionsMenu")
                net.WriteUInt((tConfig.bBuyable and (self.bHavePackage and 1 or 2) or 1), 8)
                net.WriteUInt(iConfigId, 16)
            net.SendToServer()

        end

    end

    local tWeaponConfig = tWeaponsConfig[iConfigId]
    vContentPanel.sClassSelected = tWeaponConfig.sClassName
    CreateWeaponInfos(tWeaponConfig.sClassName, tWeaponConfig, iConfigId)

    for i, t in ipairs(tWeaponsConfig) do
        
        local tWeaponInfos = MKPoliceS:GetWeaponInfos(t.sClassName) or {PrintName = "Not found"}
        local vWeapon = vScrollPanel:Add("DButton")
        vWeapon:Dock(TOP)
        vWeapon:SetTall(RY(50))
        vWeapon:DockMargin(0, 0, 0, 0)
        vWeapon:SetText("")
        function vWeapon:Paint(w, h)
            
            local bSelected = (vContentPanel.sClassSelected == t.sClassName)

            if bSelected then
                draw.RoundedBox(0, 0, 0, w, h, (bSelected and ColorAlpha(MKPoliceS:GetColor("yellow_bg2"), 200) or ColorAlpha(color_black, 200)))
            end

            if i ~= #tWeaponsConfig then
                draw.RoundedBox(0, 0, h - RY(1), w, RY(2), color_white)
            end

            draw.SimpleText(tWeaponInfos.PrintName, MKPoliceS:Font((bSelected and "Bold" or "Medium"), 20), RX(15), RY(25), (bSelected and color_black or color_white), 0, 1)
            draw.SimpleText(t.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(25), (bSelected and color_black or color_white), 2, 1)

        end
        function vWeapon:DoClick()

            vContentPanel.sClassSelected = t.sClassName
            CreateWeaponInfos(t.sClassName, t, i)

        end

    end

end

-- Open the clothes/equipments menu
function MKPoliceS:OpenClothesMenuOld(tPlayerData, bNoAnim, iConfigId)

    tPlayerData = tPlayerData or {}
    bNoAnim = bNoAnim or false
    iConfigId = iConfigId or 1

    if IsValid(self.vWeaponMenu) then
        self.vWeaponMenu:Remove()
    end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(900), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Vestiaire de Police")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vWeaponMenu = vFrame
    local tClothesConfig = MKPoliceS.Config.ClothesConfig

    local vContentPanel = vFrame:Add("DPanel")
    vContentPanel:Dock(FILL)
    vContentPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vContentPanel.sModelConfig = ""
    vContentPanel.sCategorySelected = "clothes"
    function vContentPanel:Paint(w, h)

        draw.RoundedBox(0, RX(10), RY(10), RX(520), RY(50), color_black)

    end

    local vClothesButton = vgui.Create("DButton", vContentPanel)
    vClothesButton:SetSize(RX(258), RY(50))
    vClothesButton:SetPos(RX(10), RY(10))
    vClothesButton:SetText("")
    function vClothesButton:Paint(w, h)
    
        local bSelected = (vContentPanel.sCategorySelected == "clothes")

        draw.RoundedBox(0, 0, 0, w, h, (bSelected and MKPoliceS:GetColor("yellow_bg1") or color_white))
        draw.SimpleText("UNIFORMES", MKPoliceS:Font("Bold", 22), w/2, RY(25), color_black, 1, 1)

    end
    function vClothesButton:DoClick()
        vContentPanel.sCategorySelected = "clothes"
        MKPoliceS:OpenClothesMenuOld(tPlayerData, true)
    end

    local vEquipmentButton = vgui.Create("DButton", vContentPanel)
    vEquipmentButton:SetSize(RX(258), RY(50))
    vEquipmentButton:SetPos(RX(272), RY(10))
    vEquipmentButton:SetText("")
    function vEquipmentButton:Paint(w, h)
    
        local bSelected = (vContentPanel.sCategorySelected == "equipments")

        draw.RoundedBox(0, 0, 0, w, h, (bSelected and MKPoliceS:GetColor("yellow_bg1") or color_white))
        draw.SimpleText("ÉQUIPEMENT", MKPoliceS:Font("Bold", 22), w/2, RY(25), color_black, 1, 1)

    end
    function vEquipmentButton:DoClick()
        vContentPanel.sCategorySelected = "equipments"
        MKPoliceS:OpenEquipsMenuOld(tPlayerData, true)
    end

    local vScrollPanel = vgui.Create("DScrollPanel", vContentPanel)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(10), RY(70), RX(350), RY(10))
    vScrollPanel:GetVBar():SetWide(0)

    local function CreateClotheInfos(sModelPlayer, tConfig, iConfigId)

        if not isstring(sModelPlayer) or not istable(tConfig) then return end
        if not isnumber(iConfigId) then return end

        if IsValid(vContentPanel.vClothePanel) then vContentPanel.vClothePanel:Remove() end

        local vClothePanel = vgui.Create("DPanel", vContentPanel)
        vClothePanel:SetSize(RX(335), RY(510))
        vClothePanel:SetPos(RX(540), RY(10))
        function vClothePanel:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, RY(200), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(215), w, RY(50), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(280), w, RY(150), MKPoliceS:GetColor("black_bg3"))
            
            surface.SetDrawColor(color_white)
            surface.DrawOutlinedRect(0, RY(215), w, RY(50), 1)
    
            draw.SimpleText(tConfig.sModelName, MKPoliceS:Font("Medium", 20), RX(15), RY(239), color_white, 0, 1)
            draw.SimpleText(tConfig.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(239), color_white, 2, 1)

            local sDescription = MKPoliceS:AutoWrapText(tConfig.sDescription, RX(235), MKPoliceS:Font("Medium", 20), 6)
            draw.DrawText(sDescription, MKPoliceS:Font("Medium", 20), RX(15), RY(295), color_white, 0, 1)

        end

        vContentPanel.vClothePanel = vClothePanel

        local vClotheModel = vgui.Create("DModelPanel", vClothePanel)
        vClotheModel:SetSize(RX(335), RY(200))
        vClotheModel:SetPos(0, 0)
        vClotheModel:SetCamPos( Vector( 300, 0, 45 ) )
        vClotheModel:SetLookAt( Vector( 0, 0, 34 ) )
        vClotheModel:SetModel(tConfig.sModelPlayer)
        vClotheModel:SetFOV(26)
        vClotheModel.Entity:SetSequence(vClotheModel.Entity:LookupSequence("pose_standing_02"))
        function vClotheModel:LayoutEntity(eEnt) return end

        local sPlayerModel
        local vTakeButton = vgui.Create("DButton", vClothePanel)
        vTakeButton:SetSize(RX(335), RY(50))
        vTakeButton:SetPos(0, RY(450))
        vTakeButton:SetText("")
        function vTakeButton:Paint(w, h)

            sPlayerModel = LocalPlayer():GetModel()
            self.bHavePackage = MKPoliceS:HavePackageClient(tConfig.iUniqueId, tPlayerData)

            draw.RoundedBox(0, 0, 0, w, h, MKPoliceS:GetColor("yellow_bg1"))
            draw.SimpleText(((sPlayerModel == tConfig.sModelPlayer:lower()) and "Déjà prise" or (tConfig.bBuyable and (self.bHavePackage and "Prendre" or ("Déverouiller %i SunCoins"):format(tConfig.iCoinsPrice)) or "Prendre")), MKPoliceS:Font("Bold", 26), RX(160), RY(25), color_black, 1, 1)
    
        end
        function vTakeButton:DoClick()

            if (sPlayerModel == tConfig.sModelPlayer:lower()) then
                return notification.AddLegacy("Vous avez déjà cette tenue sur vous", NOTIFY_ERROR, 5)
            end

            net.Start("MKPoliceS:ActionsMenu")
                net.WriteUInt((tConfig.bBuyable and (self.bHavePackage and 3 or 4) or 3), 8)
                net.WriteUInt(iConfigId, 16)
            net.SendToServer()

        end

    end

    local tClothConfig = tClothesConfig[iConfigId]
    vContentPanel.sModelConfig = tClothConfig.sModelPlayer
    CreateClotheInfos(tClothConfig.sModelPlayer, tClothConfig, iConfigId)

    for i, t in ipairs(tClothesConfig) do
        
        local vClothe = vScrollPanel:Add("DButton")
        vClothe:Dock(TOP)
        vClothe:SetTall(RY(50))
        vClothe:DockMargin(0, 0, 0, 0)
        vClothe:SetText("")
        function vClothe:Paint(w, h)
            
            local bSelected = (vContentPanel.sModelConfig == t.sModelPlayer)

            if bSelected then
                draw.RoundedBox(0, 0, 0, w, h, (bSelected and ColorAlpha(MKPoliceS:GetColor("yellow_bg2"), 200) or ColorAlpha(color_black, 200)))
            end

            if i ~= #tClothesConfig then
                draw.RoundedBox(0, 0, h - RY(1), w, RY(2), color_white)
            end

            draw.SimpleText(t.sModelName, MKPoliceS:Font((bSelected and "Bold" or "Medium"), 20), RX(15), RY(25), (bSelected and color_black or color_white), 0, 1)
            draw.SimpleText(t.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(25), (bSelected and color_black or color_white), 2, 1)

        end
        function vClothe:DoClick()

            vContentPanel.sModelConfig = t.sModelPlayer
            CreateClotheInfos(t.sModelPlayer, t, i)

        end

    end

end

-- Open the clothes/equipments menu
function MKPoliceS:OpenEquipsMenuOld(tPlayerData, bNoAnim, iConfigId)

    tPlayerData = tPlayerData or {}
    bNoAnim = bNoAnim or false
    iConfigId = iConfigId or 1

    if IsValid(self.vWeaponMenu) then
        self.vWeaponMenu:Remove()
    end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(900), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Vestiaire de Police")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vWeaponMenu = vFrame
    local tEquipsConfig = MKPoliceS.Config.EquipsConfig

    local vContentPanel = vFrame:Add("DPanel")
    vContentPanel:Dock(FILL)
    vContentPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vContentPanel.sModelConfig = ""
    vContentPanel.sCategorySelected = "equipments"
    function vContentPanel:Paint(w, h)

        draw.RoundedBox(0, RX(10), RY(10), RX(520), RY(50), color_black)

    end

    local vClothesButton = vgui.Create("DButton", vContentPanel)
    vClothesButton:SetSize(RX(258), RY(50))
    vClothesButton:SetPos(RX(10), RY(10))
    vClothesButton:SetText("")
    function vClothesButton:Paint(w, h)
    
        local bSelected = (vContentPanel.sCategorySelected == "clothes")

        draw.RoundedBox(0, 0, 0, w, h, (bSelected and MKPoliceS:GetColor("yellow_bg1") or color_white))
        draw.SimpleText("UNIFORMES", MKPoliceS:Font("Bold", 22), w/2, RY(25), color_black, 1, 1)

    end
    function vClothesButton:DoClick()
        vContentPanel.sCategorySelected = "clothes"
        MKPoliceS:OpenClothesMenuOld(tPlayerData, true)
    end

    local vEquipmentButton = vgui.Create("DButton", vContentPanel)
    vEquipmentButton:SetSize(RX(258), RY(50))
    vEquipmentButton:SetPos(RX(272), RY(10))
    vEquipmentButton:SetText("")
    function vEquipmentButton:Paint(w, h)
    
        local bSelected = (vContentPanel.sCategorySelected == "equipments")

        draw.RoundedBox(0, 0, 0, w, h, (bSelected and MKPoliceS:GetColor("yellow_bg1") or color_white))
        draw.SimpleText("ÉQUIPEMENT", MKPoliceS:Font("Bold", 22), w/2, RY(25), color_black, 1, 1)

    end
    function vEquipmentButton:DoClick()
        vContentPanel.sCategorySelected = "equipments"
        MKPoliceS:OpenEquipsMenuOld(tPlayerData, true)
    end

    local vScrollPanel = vgui.Create("DScrollPanel", vContentPanel)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(10), RY(70), RX(350), RY(10))
    vScrollPanel:GetVBar():SetWide(0)

    local function CreateEquipFrame(sModelPlayer, tConfig, iConfigId)

        if not isstring(sModelPlayer) or not istable(tConfig) then return end
        if not isnumber(iConfigId) then return end

        if IsValid(vContentPanel.vEquipPanel) then vContentPanel.vEquipPanel:Remove() end

        local vEquipPanel = vgui.Create("DPanel", vContentPanel)
        vEquipPanel:SetSize(RX(335), RY(510))
        vEquipPanel:SetPos(RX(540), RY(10))
        function vEquipPanel:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, RY(200), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(215), w, RY(50), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(280), w, RY(150), MKPoliceS:GetColor("black_bg3"))
            
            surface.SetDrawColor(color_white)
            surface.DrawOutlinedRect(0, RY(215), w, RY(50), 1)
    
            draw.SimpleText(tConfig.sEntityName, MKPoliceS:Font("Medium", 20), RX(15), RY(239), color_white, 0, 1)
            draw.SimpleText(tConfig.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(239), color_white, 2, 1)

            local sDescription = MKPoliceS:AutoWrapText(tConfig.sDescription, RX(235), MKPoliceS:Font("Medium", 20), 6)
            draw.DrawText(sDescription, MKPoliceS:Font("Medium", 20), RX(15), RY(295), color_white, 0, 1)

        end

        vContentPanel.vEquipPanel = vEquipPanel

        local vEquipModel = vgui.Create("SpawnIcon", vEquipPanel)
        vEquipModel:SetSize(RX(335), RY(200))
        vEquipModel:SetPos(0, 0)
        vEquipModel:SetModel(tConfig.sEntityModel)
        vEquipModel:SetTooltip(false)
        vEquipModel.PaintOver = nil

        local vTakeButton = vgui.Create("DButton", vEquipPanel)
        vTakeButton:SetSize(RX(335), RY(50))
        vTakeButton:SetPos(0, RY(450))
        vTakeButton:SetText("")
        function vTakeButton:Paint(w, h)

            self.bHavePackage = MKPoliceS:HavePackageClient(tConfig.iUniqueId, tPlayerData)
    
            draw.RoundedBox(0, 0, 0, w, h, MKPoliceS:GetColor("yellow_bg1"))
            draw.SimpleText((tConfig.fcCheckAction(LocalPlayer()) and "Déjà prise" or (tConfig.bBuyable and (self.bHavePackage and "Prendre" or ("Déverouiller %i SunCoins"):format(tConfig.iCoinsPrice)) or "Prendre")), MKPoliceS:Font("Bold", 26), RX(160), RY(25), color_black, 1, 1)
    
        end
        function vTakeButton:DoClick()

            if tConfig.fcCheckAction(LocalPlayer()) then
                return notification.AddLegacy("Vous avez déjà cette objet sur vous", NOTIFY_ERROR, 5)
            end

            net.Start("MKPoliceS:ActionsMenu")
                net.WriteUInt((tConfig.bBuyable and (self.bHavePackage and 5 or 6) or 5), 8)
                net.WriteUInt(iConfigId, 16)
            net.SendToServer()

        end

    end

    local tEquipConfig = tEquipsConfig[iConfigId]
    vContentPanel.sModelConfig = tEquipConfig.sEntityModel
    CreateEquipFrame(tEquipConfig.sEntityModel, tEquipConfig, iConfigId)

    for i, t in ipairs(tEquipsConfig) do
        
        local vEquip = vScrollPanel:Add("DButton")
        vEquip:Dock(TOP)
        vEquip:SetTall(RY(50))
        vEquip:DockMargin(0, 0, 0, 0)
        vEquip:SetText("")
        function vEquip:Paint(w, h)
            
            local bSelected = (vContentPanel.sEntityName == t.sEntityName)

            if bSelected then
                draw.RoundedBox(0, 0, 0, w, h, (bSelected and ColorAlpha(MKPoliceS:GetColor("yellow_bg2"), 200) or ColorAlpha(color_black, 200)))
            end

            if i ~= #tEquipsConfig then
                draw.RoundedBox(0, 0, h - RY(1), w, RY(2), color_white)
            end

            draw.SimpleText(t.sEntityName, MKPoliceS:Font((bSelected and "Bold" or "Medium"), 20), RX(15), RY(25), (bSelected and color_black or color_white), 0, 1)
            draw.SimpleText(t.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(25), (bSelected and color_black or color_white), 2, 1)

        end
        function vEquip:DoClick()

            vContentPanel.sEntityName = t.sEntityName
            CreateEquipFrame(t.sEntityModel, t, i)

        end

    end

end

-- Ancien garage (Sunset:Frame jaune) : gardé en secours si le kit SunsetUI
-- n'est pas chargé. Le garage normal est MKPoliceS:OpenVehiclesMenu, plus bas.
function MKPoliceS:OpenVehiclesMenuOld(tPlayerData, bNoAnim, iConfigId)

    if IsValid(self.vVehicleMenu) then
        self.vVehicleMenu:Remove()
    end

    tPlayerData = tPlayerData or {}
    bNoAnim = bNoAnim or false

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(900), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Garage de Police")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vVehicleMenu = vFrame
    local tVehiclesConfig = MKPoliceS.Config.VehiclesConfig

    local vContentPanel = vFrame:Add("DPanel")
    vContentPanel:Dock(FILL)
    vContentPanel:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vContentPanel.sClassSelected = ""
    function vContentPanel:Paint(w, h)

        draw.RoundedBox(0, RX(10), RY(10), RX(520), RY(50), MKPoliceS:GetColor("yellow_bg1"))
        draw.SimpleText("GARAGE", MKPoliceS:Font("Bold", 26), RX(270), RY(34), color_black, 1, 1)
        
    end

    local vScrollPanel = vgui.Create("DScrollPanel", vContentPanel)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(10), RY(70), RX(350), RY(10))
    vScrollPanel:GetVBar():SetWide(0)

    local function CreateVehiclePanel(sClassName, tConfig, iConfigId)

        if not isstring(sClassName) or not istable(tConfig) then return end
        if not isnumber(iConfigId) then return end

        if IsValid(vContentPanel.vVehicleContent) then vContentPanel.vVehicleContent:Remove() end
        local tVehicleInfos = MKPoliceS:GetVehicleInfos(sClassName) or {Name = "Not found"}

        local vVehicleContent = vgui.Create("DPanel", vContentPanel)
        vVehicleContent:SetSize(RX(335), RY(510))
        vVehicleContent:SetPos(RX(540), RY(10))
        function vVehicleContent:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, RY(200), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(215), w, RY(50), MKPoliceS:GetColor("black_bg3"))
            draw.RoundedBox(0, 0, RY(280), w, RY(150), MKPoliceS:GetColor("black_bg3"))
            
            surface.SetDrawColor(color_white)
            surface.DrawOutlinedRect(0, RY(215), w, RY(50), 1)
    
            draw.SimpleText(tVehicleInfos["Name"], MKPoliceS:Font("Medium", 20), RX(15), RY(239), color_white, 0, 1)
            draw.SimpleText(tConfig.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(239), color_white, 2, 1)

            local sDescription = MKPoliceS:AutoWrapText(tConfig.sDescription, RX(235), MKPoliceS:Font("Medium", 20), 6)
            draw.DrawText(sDescription, MKPoliceS:Font("Medium", 20), RX(15), RY(295), color_white, 0, 1)

        end

        vContentPanel.vVehicleContent = vVehicleContent

        local vVehicleModel = vgui.Create("SpawnIcon", vVehicleContent)
        vVehicleModel:SetSize(RX(335), RY(200))
        vVehicleModel:SetPos(0, 0)
        vVehicleModel:SetModel(tVehicleInfos.Model or "models/weapons/w_pist_deagle.mdl")
        vVehicleModel:SetTooltip(false)
        vVehicleModel.PaintOver = nil

        local vTakeButton = vgui.Create("DButton", vVehicleContent)
        vTakeButton:SetSize(RX(335), RY(50))
        vTakeButton:SetPos(0, RY(450))
        vTakeButton:SetText("")
        function vTakeButton:Paint(w, h)
            
            self.sSpawnedVehicle = LocalPlayer():GetNWString("MKPoliceS:SpawnedVehicle", "")
            self.bHavePackage = MKPoliceS:HavePackageClient(tConfig.iUniqueId, tPlayerData)
    
            draw.RoundedBox(0, 0, 0, w, h, MKPoliceS:GetColor("yellow_bg1"))
            draw.SimpleText((self.sSpawnedVehicle == tConfig.sClassName and "Ranger" or (self.sSpawnedVehicle ~= "" and "Véhicule déjà sorti" or (tConfig.bBuyable and (self.bHavePackage and "Sortir" or ("Déverouiller %i SunCoins"):format(tConfig.iCoinsPrice)) or "Sortir"))), MKPoliceS:Font("Bold", 26), RX(160), RY(25), color_black, 1, 1)
    
        end
        function vTakeButton:DoClick()

            net.Start("MKPoliceS:ActionsMenu")
                net.WriteUInt((tConfig.bBuyable and (self.bHavePackage and (self.sSpawnedVehicle == tConfig.sClassName and 9 or 7) or 8) or (self.sSpawnedVehicle == tConfig.sClassName and 9 or 7)), 8)
                net.WriteUInt(iConfigId, 16)
            net.SendToServer()

        end

    end

    local tVehicleConfig = tVehiclesConfig[iConfigId]
    vContentPanel.sClassSelected = tVehicleConfig.sClassName
    CreateVehiclePanel(tVehicleConfig.sClassName, tVehicleConfig, iConfigId)

    for i, t in ipairs(tVehiclesConfig) do
        
        local tVehicleInfos = MKPoliceS:GetVehicleInfos(t.sClassName) or {PrintName = "Not found"}
        local vVehicle = vScrollPanel:Add("DButton")
        vVehicle:Dock(TOP)
        vVehicle:SetTall(RY(50))
        vVehicle:DockMargin(0, 0, 0, 0)
        vVehicle:SetText("")
        function vVehicle:Paint(w, h)
            
            local bSelected = (vContentPanel.sClassSelected == t.sClassName)

            if bSelected then
                draw.RoundedBox(0, 0, 0, w, h, (bSelected and ColorAlpha(MKPoliceS:GetColor("yellow_bg2"), 200) or ColorAlpha(color_black, 200)))
            end

            if i ~= #tVehiclesConfig then
                draw.RoundedBox(0, 0, h - RY(1), w, RY(2), color_white)
            end

            draw.SimpleText(tVehicleInfos.Name, MKPoliceS:Font((bSelected and "Bold" or "Medium"), 20), RX(15), RY(25), (bSelected and color_black or color_white), 0, 1)
            draw.SimpleText(t.sRankName, MKPoliceS:Font("Medium", 20), w - RX(20), RY(25), (bSelected and color_black or color_white), 2, 1)

        end
        function vVehicle:DoClick()

            vContentPanel.sClassSelected = t.sClassName
            CreateVehiclePanel(t.sClassName, t, i)

        end

    end

end

--------------------------------------------------------------------------
-- Garage de police : menu en Lua pur, style boutique F1 (kit SunsetUI)
-- (09/12/2026, maquette validée par l'utilisateur)
--
--   - prix en SunCoins visible dès la liste (pastille orange + cadenas)
--   - solde affiché en haut, et le solde après achat avant de payer
--   - confirmation avant de dépenser (avant : un clic = achat direct)
--   - pas assez de SunCoins : bouton grisé, ce qu'il manque, « Recharger »
--   - un état clair par véhicule : Gratuit / À débloquer / Débloqué / En service
--
-- Pas de HTML : marche aussi en 32 bits. Le serveur ne change pas :
--   action 7 = sortir, 8 = acheter, 9 = ranger (sv_network.lua). Après un
--   achat, le serveur renvoie l'action 4 : le menu ouvert est mis à jour sur
--   place (GarageRefresh) au lieu d'être recréé.
-- SunsetUI est chargé après cet addon (ordre alphabétique des autoruns) :
-- on ne le lit qu'à l'ouverture du menu.
--------------------------------------------------------------------------

-- Couleurs pré-mélangées sur le fond de la fenêtre (comme SunsetUI.Col)
local tGarageCol = {
    SelBg     = Color(44, 34, 52),    -- ligne choisie : corail 10 %
    SelLine   = Color(220, 107, 69),  -- corail 85 %
    OrBg      = Color(53, 45, 55),    -- pastille prix : orange 14 %
    OrLine    = Color(126, 93, 69),   -- orange 45 %
    CoinLine  = Color(79, 62, 59),    -- carte solde : orange 25 %
    BoxMid    = Color(44, 36, 55),    -- encadré d'achat (dégradé orange -> rose)
    BoxA      = Color(48, 42, 54),
    BoxB      = Color(39, 28, 55),
    BoxLine   = Color(102, 78, 62),   -- orange 35 %
    SumBg     = Color(34, 28, 42),    -- bandeau du solde dans l'encadré
    GrBg      = Color(23, 49, 64),    -- pastille verte
    GrLine    = Color(29, 96, 91),
    BlBg      = Color(33, 44, 79),    -- pastille « En service »
    BlLine    = Color(56, 82, 132),
    BlTxt     = Color(143, 188, 255),
    Soft      = Color(195, 200, 228), -- texte secondaire clair
    Red       = Color(255, 125, 137),
    CoinRim   = Color(255, 217, 122),
    CoinIn    = Color(255, 177, 85),
    CoinTxt   = Color(122, 53, 16),
    PrevTop   = Color(28, 33, 64),    -- fond sombre de l'aperçu 3D
    PrevBot   = Color(14, 17, 36),
    PrevGlow  = Color(255, 122, 72, 20), -- lueur orange en bas de l'aperçu
    ThumbBg   = Color(16, 19, 40),    -- vignettes de la liste
    GrdBox    = Color(24, 31, 60),    -- encadré « réservé au grade »
    MBox      = Color(31, 35, 66),    -- récap dans la confirmation
    MLine     = Color(44, 49, 80),
    Ring      = Color(21, 26, 51),
}

local sGarageStore = "https://sunsetgames.fr/boutique-easyrp/"

-- 1250 -> "1 250"
local function GarageCoins(n)
    n = math.floor(tonumber(n) or 0)
    local s = tostring(math.abs(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
    s = s:gsub("^ ", "")
    return (n < 0 and "-" or "") .. s
end

-- Lignes d'un menu depuis sa config : nom propre, catégorie tirée de la
-- description (« [Véhicule d'intervention] ... »), unité, prix, grade.
-- fnInfo(t) renvoie sName, sModel, iGrade (grade imposé, facultatif).
local function ShopEntries(tConfig, fnInfo)
    local tOut = {}
    for i, t in ipairs(tConfig or {}) do
        local sName, sModel, iGradeForce = fnInfo(t)
        sName = tostring(sName or "?")
        local bNew = sName:find("^%s*%[NOUVEAU%]") ~= nil
        sName = string.Trim((sName:gsub("^%s*%b[]%s*", "")))
        local sDesc = tostring(t.sDescription or "")
        local sCat = sDesc:match("^%s*%[(.-)%]")
        local sShort
        if sCat then
            sDesc = string.Trim((sDesc:gsub("^%s*%b[]%s*", "")))
            sShort = sCat:gsub("^[Vv]éhicule%s+", ""):gsub("^[dD]'", "")
            sShort = sShort:sub(1, 1):upper() .. sShort:sub(2)
        elseif bNew then
            sCat, sShort = "Nouveau", "Nouveau"
        end
        local iGrade = tonumber(iGradeForce) or tonumber(t.iGradeMin)
        local e = {
            iId = i,
            t = t,
            sName = sName,
            sModel = sModel,
            sUnit = tostring(t.sRankName or ""),
            sCat = sCat,
            sShort = sShort,
            sDesc = sDesc,
            iPrice = math.max(0, tonumber(t.iCoinsPrice) or 0),
            bBuyable = t.bBuyable == true,
            -- grade minimum (objets de service gratuits), nil = aucun
            iGrade = (t.bBuyable ~= true and iGrade and iGrade > 1) and iGrade or nil,
            sGrade = isstring(t.sGradeName) and t.sGradeName or nil,
            -- modèle introuvable (pack pas installé) : on ne l'affiche pas
            bMissing = not (isstring(sModel) and sModel ~= ""),
        }
        if e.iGrade and not e.sGrade then
            local iTbl = (JobRanksConfig and JobRanksConfig.JobsRankTables and TEAM_POLICE and JobRanksConfig.JobsRankTables[TEAM_POLICE]) or 1
            local tTbl = JobRanks and JobRanks[iTbl]
            e.sGrade = (tTbl and tTbl.NameRanks and tTbl.NameRanks[e.iGrade]) or ("grade " .. e.iGrade)
        end
        tOut[i] = e
    end
    return tOut
end

-- Grade du joueur dans le métier Policier (opti_gms_police_rank)
local function GaragePoliceTable()
    local iTbl = (JobRanksConfig and JobRanksConfig.JobsRankTables and TEAM_POLICE and JobRanksConfig.JobsRankTables[TEAM_POLICE]) or 1
    return JobRanks and JobRanks[iTbl], iTbl
end

-- Renvoie bChef, iRang, sNomDuGrade
local function GarageMyGrade()
    local p = LocalPlayer()
    if not IsValid(p) then return false, 1 end
    if TEAM_CHIEF and p:Team() == TEAM_CHIEF then return true end
    local iRank = isfunction(p.GetJobRank) and tonumber(p:GetJobRank()) or 1
    local tTbl = GaragePoliceTable()
    return false, iRank, tTbl and tTbl.NameRanks and tTbl.NameRanks[iRank]
end

-- Menu commun (garage, armurerie, vestiaire, équipements). S = description du
-- menu (textes, actions réseau, état « sur toi / sorti ») : voir les tShop* plus bas.
local function OpenPoliceShop(self, S, tPlayerData, bNoAnim, iConfigId)

    local SUI = SunsetUI
    if not (SUI and SUI.CreateMenu and SUI.Modal and SUI.Font) then
        return S.fnOld(self, tPlayerData, bNoAnim, iConfigId)
    end

    tPlayerData = istable(tPlayerData) and tPlayerData or {}
    local R = SUI.R
    local tEntries = S.fnEntries()

    -- Deux groupes : service (gratuits, triés par grade) puis premium (par prix)
    local tFree, tPaid = {}, {}
    for _, e in ipairs(tEntries) do
        if not e.bMissing then table.insert(e.bBuyable and tPaid or tFree, e) end
    end
    table.sort(tFree, function(a, b)
        if (a.iGrade or 0) ~= (b.iGrade or 0) then return (a.iGrade or 0) < (b.iGrade or 0) end
        return a.iId < b.iId
    end)
    table.sort(tPaid, function(a, b)
        if a.iPrice ~= b.iPrice then return a.iPrice < b.iPrice end
        return a.iId < b.iId
    end)
    local tFirst = tFree[1] or tPaid[1]
    if not tFirst then return end

    -- Déjà ouvert (le serveur renvoie le menu après un achat) : mise à jour sur place
    local vOld = self[S.sField]
    if IsValid(vOld) and not vOld.bClosing and vOld.ShopRefresh and vOld.sShop == S.sId then
        vOld:ShopRefresh(tPlayerData, iConfigId)
        return
    end
    if not isnumber(iConfigId) or not tEntries[iConfigId] or tEntries[iConfigId].bMissing then iConfigId = tFirst.iId end
    if IsValid(vOld) then vOld:Remove() end

    local C, K = SUI.Col, tGarageCol

    -- Taille de la fenêtre (en rem) : liste sur 2 colonnes si l'écran est assez
    -- large, hauteur calculée pour tout voir sans défiler (défilement en secours
    -- seulement sur les petits écrans)
    local bTwoCols = ScrW() >= R(76)
    local function Lines(n) return bTwoCols and math.ceil(n / 2) or n end
    local nLines = Lines(#tFree) + Lines(#tPaid)
    local fListRem = 1.5 + nLines * 4.4 + ((#tFree > 0 and #tPaid > 0) and 2.1 or 0) + (S.iAll and 0.7 or 0)
    local fInfoRem = bTwoCols and 4.4 or 8.6
    local fWRem = bTwoCols and 73.2 or 52
    local fHRem = math.max(32, 4.35 + fListRem + 0.8 + fInfoRem + 1.15 + 1.2)
    local vMenu, vWin = SUI.CreateMenu({ w = fWRem, h = fHRem, bNotice = false })
    vMenu.tPlayerData = tPlayerData
    vMenu.iSel = iConfigId
    self[S.sField] = vMenu
    vMenu.sShop = S.sId
    function vMenu:CustomRemove() self:Close() end -- action 5 (véhicule sorti)

    ----------------------------------------------------------------------
    -- État du joueur (lu en direct : solde, véhicule sorti, packs achetés)
    ----------------------------------------------------------------------
    local function Coins()
        local p = LocalPlayer()
        if not IsValid(p) or not isfunction(p.GetSunCoins) then return 0 end
        return tonumber(p:GetSunCoins()) or 0
    end

    local function SpawnedClass()
        local p = LocalPlayer()
        return IsValid(p) and p:GetNWString("MKPoliceS:SpawnedVehicle", "") or ""
    end

    local function IsOwned(e)
        if not e.bBuyable then return true end
        if not isnumber(e.t.iUniqueId) then return false end
        return MKPoliceS:HavePackageClient(e.t.iUniqueId, vMenu.tPlayerData) == true
    end

    local function HasGrade(e)
        if not e.iGrade then return true end
        local bChef, iRank = GarageMyGrade()
        return bChef or (iRank or 1) >= e.iGrade
    end

    -- "out" (sorti) | "free" | "grade" (grade trop bas) | "owned" | "locked"
    local function StateOf(e, sSpawned)
        if S.fnActive(e) then return "out" end
        if not e.bBuyable then return HasGrade(e) and "free" or "grade" end
        return IsOwned(e) and "owned" or "locked"
    end

    local function OpenStore()
        local sUrl = (ashop and ashop.Config and isstring(ashop.Config.StoreLink)) and ashop.Config.StoreLink or sGarageStore
        gui.OpenURL(sUrl)
    end

    ----------------------------------------------------------------------
    -- Petits dessins
    ----------------------------------------------------------------------
    local function DrawCoin(cx, cy, r)
        SUI.Disc(cx, cy, r, K.CoinRim)
        SUI.Disc(cx, cy, r - math.max(1, math.Round(r * 0.12)), K.CoinIn)
        draw.SimpleText("S", SUI.Font("Bold", math.Round(r * 1.25) / R(1)), cx, cy, K.CoinTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Pastille alignée à droite sur xr, centrée sur cy ; renvoie sa largeur
    local function DrawPill(xr, cy, sText, cBg, cLine, cTxt, sIcon, cIco, bCoin)
        local sFont = SUI.Font("Bold", bCoin and 0.72 or 0.6)
        local tw = SUI.TextSize(sText, sFont)
        local h = R(1.6)
        local iIco = bCoin and R(0.95) or (sIcon and R(0.7) or 0)
        local iGap = iIco > 0 and R(0.3) or 0
        local iPadL = bCoin and R(0.35) or R(0.55)
        local w = iPadL + iIco + iGap + tw + R(0.55)
        local x, y = xr - w, math.Round(cy - h / 2)
        SUI.BoxStroke(R(0.45), x, y, w, h, cBg, cLine)
        local ix = x + iPadL
        if bCoin then
            DrawCoin(ix + iIco / 2, cy, iIco / 2)
        elseif sIcon == "dot" then
            SUI.Disc(ix + iIco / 2, cy, R(0.18), cIco)
        elseif sIcon then
            SUI.DrawIconC(sIcon, ix + iIco / 2, cy, iIco, cIco)
        end
        draw.SimpleText(sText, sFont, ix + iIco + iGap, cy, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return w
    end

    -- Puce grise (unité, catégorie) alignée à gauche ; renvoie sa largeur
    local function DrawChip(x, cy, sText)
        local sFont = SUI.Font("Bold", 0.55)
        local tw = SUI.TextSize(sText, sFont)
        local w, h = tw + R(0.75), R(1.1)
        draw.RoundedBox(R(0.35), x, math.Round(cy - h / 2), w, h, C.Card2O)
        draw.SimpleText(sText, sFont, x + w / 2, cy, K.Soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return w
    end

    ----------------------------------------------------------------------
    -- Mise en page (rem du kit : 1 rem ~ 21 px en 1080p)
    ----------------------------------------------------------------------
    local W, H = vWin:GetSize()
    local P = R(1.15)
    local iHeadH = R(2.3)
    local iTop = P + iHeadH + R(0.9)
    local iBodyH = H - iTop - P
    local iColGap = R(0.6)
    local iListW = bTwoCols and (R(20.5) * 2 + iColGap) or R(20.5)
    local iDetX = P + iListW + R(1)
    local iDetW = W - iDetX - P

    -- En-tête : pictogramme, titre, solde, fermer
    local vHead = vWin:Add("DPanel")
    vHead:SetPos(P, P)
    vHead:SetSize(W - P * 2, iHeadH)
    function vHead:Paint(w, h)
        SUI.Accent(R(0.65), 0, 0, h, h)
        SUI.DrawIconC("shieldok", h / 2, h / 2, math.Round(h * 0.5), C.White)
        local x = h + R(0.7)
        draw.SimpleText(S.sTitle, SUI.Font("Bold", 1.05), x, h / 2 + R(0.1), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(S.sSub, SUI.Font("Medium", 0.62), x, h / 2 + R(0.2), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local vClose = vHead:Add("SUI.Button")
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetLabel("")
    vClose:SetSize(iHeadH, iHeadH)
    vClose:SetPos(vHead:GetWide() - iHeadH, 0)
    function vClose:DoClick() vMenu:Close() end

    local iCoinW = R(11.5)
    local vCoin = vHead:Add("DPanel")
    vCoin:SetSize(iCoinW, iHeadH)
    vCoin:SetPos(vHead:GetWide() - iHeadH - R(0.6) - iCoinW, 0)
    function vCoin:Paint(w, h)
        local r = R(0.7)
        draw.RoundedBox(r, 0, 0, w, h, K.CoinLine)
        SUI.Gradient(r - 1, 1, 1, w - 2, h - 2, K.BoxMid, K.BoxA, K.BoxB)
        local iC = R(0.68)
        DrawCoin(R(0.6) + iC, h / 2, iC)
        local x = R(0.6) + iC * 2 + R(0.5)
        draw.SimpleText("TON SOLDE", SUI.Font("Bold", 0.48), x, h / 2 - R(0.02), K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        local yB = h / 2 + R(0.95)
        local tw = draw.SimpleText(GarageCoins(Coins()), SUI.Font("Bold", 0.8), x, yB, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("SunCoins", SUI.Font("Bold", 0.52), x + tw + R(0.25), yB - R(0.08), C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end

    local iPlus = iHeadH - R(0.7)
    local vPlus = vCoin:Add("DButton")
    vPlus:SetText("")
    vPlus:SetCursor("hand")
    vPlus:SetSize(iPlus, iPlus)
    vPlus:SetPos(iCoinW - iPlus - R(0.35), R(0.35))
    vPlus:SetTooltip("Acheter des SunCoins")
    function vPlus:Paint(w, h)
        local bH = self:IsHovered()
        if bH then
            SUI.Accent(R(0.45), 0, 0, w, h)
        else
            SUI.BoxStroke(R(0.45), 0, 0, w, h, K.OrBg, K.OrLine)
        end
        SUI.DrawIconC("plus", w / 2, h / 2, math.Round(h * 0.5), bH and C.White or C.Acc1)
        return true
    end
    function vPlus:DoClick()
        SUI.Sound("click")
        OpenStore()
    end

    if istable(S.tTabs) then
        local iTabW, iTabH = R(7.2), iHeadH - R(0.5)
        local xTab = (vHead:GetWide() - iHeadH - R(0.6) - iCoinW) - R(0.8) - #S.tTabs * iTabW - (#S.tTabs - 1) * R(0.4)
        for k, tTab in ipairs(S.tTabs) do
            local bOn = tTab.sId == S.sId
            local vTab = vHead:Add("DButton")
            vTab:SetText("")
            vTab:SetCursor(bOn and "arrow" or "hand")
            vTab:SetSize(iTabW, iTabH)
            vTab:SetPos(xTab + (k - 1) * (iTabW + R(0.4)), R(0.25))
            function vTab:Paint(w, h)
                if bOn then
                    SUI.Accent(R(0.5), 0, 0, w, h)
                else
                    SUI.BoxStroke(R(0.5), 0, 0, w, h, self:IsHovered() and C.HoverO or C.CardO, C.StrokeO)
                end
                draw.SimpleText(tTab.sLabel, SUI.Font("Bold", 0.66), w / 2, h / 2, bOn and C.White or K.Soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return true
            end
            function vTab:DoClick()
                if bOn then return end
                SUI.Sound("click")
                tTab.fn(vMenu.tPlayerData)
            end
        end
    end

    ----------------------------------------------------------------------
    -- Colonne de gauche : liste des véhicules + encadré « premium »
    ----------------------------------------------------------------------
    -- Encadré du bas : comment on débloque (grade / SunCoins)
    local sInfoT, sInfoB = SUI.Font("Bold", 0.6), SUI.Font("Medium", 0.58)
    local iInfoPad, iInfoIco = R(0.75), R(0.95)
    local iInfoColW = bTwoCols and math.floor((iListW - iInfoPad * 2 - R(1.2)) / 2) or (iListW - iInfoPad * 2)
    local iInfoTxtW = iInfoColW - iInfoIco - R(0.55)
    surface.SetFont(sInfoB)
    local _, iAgH = surface.GetTextSize("Ag")
    local iInfoLineH = math.Round(iAgH * 1.25)
    local iInfoTH = draw.GetFontHeight(sInfoT)
    local tInfo = {}
    if #tFree > 0 then
        table.insert(tInfo, { sIcon = "grade", sTitle = S.sFreeTitle,
            tLines = SUI.Wrap(S.sFreeInfo, sInfoB, iInfoTxtW) })
    end
    if #tPaid > 0 then
        table.insert(tInfo, { sIcon = "coin", sTitle = S.sPaidTitle,
            tLines = SUI.Wrap(S.sPaidInfo, sInfoB, iInfoTxtW) })
    end
    local iInfoGap = R(0.6)
    local iInfoH = iInfoPad * 2
    local iInfoMax = 0
    for k, t in ipairs(tInfo) do
        t.iH = iInfoTH + R(0.2) + #t.tLines * iInfoLineH
        iInfoMax = math.max(iInfoMax, t.iH)
        if not bTwoCols then iInfoH = iInfoH + t.iH + (k > 1 and iInfoGap or 0) end
    end
    if bTwoCols then iInfoH = iInfoH + iInfoMax end

    local bGroups = #tFree > 0 and #tPaid > 0
    local sTopLabel = (#tFree > 0) and (S.sFreeLabel .. " · %d"):format(#tFree) or (S.sPaidLabel .. " · %d"):format(#tPaid)

    -- (plus haut quand il y a le bouton « Tout équiper » à droite du titre)
    local iLabelH = S.iAll and R(1.9) or R(1.2)
    local vLeft = vWin:Add("DPanel")
    vLeft:SetPos(P, iTop)
    vLeft:SetSize(iListW, iBodyH)
    function vLeft:Paint(w, h)
        draw.SimpleText(sTopLabel, SUI.Font("Bold", 0.55), 0, iLabelH / 2, C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if #tInfo == 0 then return end
        local y = h - iInfoH
        SUI.BoxStroke(R(0.65), 0, y, w, iInfoH, C.CardO, C.StrokeO)
        y = y + iInfoPad
        local y0 = y
        for k, t in ipairs(tInfo) do
            local x0 = iInfoPad
            if bTwoCols then
                x0 = iInfoPad + (k - 1) * (iInfoColW + R(1.2))
                y = y0
                if k > 1 then
                    surface.SetDrawColor(C.StrokeO)
                    surface.DrawRect(x0 - R(0.6), y0, 1, iInfoMax)
                end
            elseif k > 1 then
                surface.SetDrawColor(C.StrokeO)
                surface.DrawRect(iInfoPad, y + iInfoGap / 2, w - iInfoPad * 2, 1)
                y = y + iInfoGap
            end
            local x = x0 + iInfoIco + R(0.55)
            local icx, icy = x0 + iInfoIco / 2, y + iInfoTH / 2
            if t.sIcon == "coin" then
                DrawCoin(icx, icy, iInfoIco / 2)
            else
                SUI.Disc(icx, icy, iInfoIco / 2, K.BlLine)
                SUI.DrawIconC("shieldok", icx, icy, math.Round(iInfoIco * 0.62), C.White)
            end
            draw.SimpleText(t.sTitle, sInfoT, x, y, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            SUI.DrawLines(t.tLines, sInfoB, x, y + iInfoTH + R(0.2), K.Soft, TEXT_ALIGN_LEFT, 1.25)
            y = y + t.iH
        end
    end

    local vScroll = vLeft:Add("SUI.Scroll")
    vScroll:SetPos(0, iLabelH + R(0.3))
    vScroll:SetSize(iListW, iBodyH - iLabelH - R(0.3) - iInfoH - R(0.8))

    local SelectVehicle -- défini plus bas (aperçu 3D)

    local iRowH, iThW, iThH, iThX = R(3.9), R(3.8), R(2.6), R(0.6)
    local function AddRow(i, e, vLine)
        local vRow = vLine:Add("DButton")
        vRow:SetTall(iRowH)
        vRow:SetText("")
        vRow:SetCursor("hand")
        vRow.fHover = 0
        vRow.cTmp = Color(0, 0, 0)

        -- Vignette : icône du modèle (image en cache, pas de 3D)
        if isstring(e.sModel) and e.sModel ~= "" then
            local vIcon = vRow:Add("ModelImage")
            vIcon:SetSize(iThH, iThH)
            vIcon:SetPos(iThX + math.Round((iThW - iThH) / 2), math.Round((iRowH - iThH) / 2))
            vIcon:SetModel(e.sModel)
            vIcon:SetMouseInputEnabled(false)
        end

        function vRow:Paint(w, h)
            local bSel = vMenu.iSel == i
            self.fHover = SUI.Approach(self.fHover, (self:IsHovered() and not bSel) and 1 or 0, 14)
            local r = R(0.7)
            if bSel then
                SUI.BoxStroke(r, 0, 0, w, h, K.SelBg, K.SelLine)
            else
                SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(self.fHover, C.CardO, C.HoverO, self.cTmp), C.StrokeO)
            end
            SUI.BoxStroke(R(0.5), iThX, math.Round((h - iThH) / 2), iThW, iThH, K.ThumbBg, C.StrokeO)

            -- Pastille d'état, à droite
            local st = StateOf(e, SpawnedClass())
            local xr, cy = w - R(0.6), h / 2
            local iPw
            if st == "out" then
                iPw = DrawPill(xr, cy, S.sOutPill, K.BlBg, K.BlLine, K.BlTxt, "dot", K.BlTxt)
            elseif st == "free" then
                iPw = DrawPill(xr, cy, "Gratuit", K.GrBg, K.GrLine, C.Green)
            elseif st == "owned" then
                iPw = DrawPill(xr, cy, "Débloqué", C.Card2O, C.Stroke2O, C.Txt, "check", C.Green)
            elseif st == "grade" then
                iPw = DrawPill(xr, cy, "Grade", K.BlBg, K.BlLine, K.BlTxt, "lock", K.BlTxt)
            else
                iPw = DrawPill(xr, cy, GarageCoins(e.iPrice), K.OrBg, K.OrLine, C.Gold, nil, nil, true)
            end

            -- Nom + puces (unité, catégorie) ; grade trop bas : une puce bleue « Dès <grade> »
            local x = iThX + iThW + R(0.7)
            local sF = SUI.Font("Bold", 0.7)
            draw.SimpleText(SUI.Ellipsis(e.sName, sF, xr - iPw - R(0.6) - x), sF, x, cy - R(0.1), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            local cx = x
            if st == "grade" then
                local sFC = SUI.Font("Bold", 0.55)
                local iMax = xr - R(0.4) - cx
                local sT = SUI.Ellipsis("Dès " .. tostring(e.sGrade), sFC, iMax - R(0.75))
                local cw, ch = SUI.TextSize(sT, sFC) + R(0.75), R(1.1)
                local cyC = cy + R(0.65)
                SUI.BoxStroke(R(0.35), cx, math.Round(cyC - ch / 2), cw, ch, K.BlBg, K.BlLine)
                draw.SimpleText(sT, sFC, cx + cw / 2, cyC, K.BlTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return true
            end
            if e.sUnit ~= "" then cx = cx + DrawChip(cx, cy + R(0.65), e.sUnit) + R(0.3) end
            if e.sShort then DrawChip(cx, cy + R(0.65), e.sShort) end
            return true
        end

        -- Cadenas sur la vignette (par-dessus l'icône du modèle) : orange = SunCoins, bleu = grade
        function vRow:PaintOver(w, h)
            local st = StateOf(e, SpawnedClass())
            if st ~= "locked" and st ~= "grade" then return end
            local cx, cy, rr = iThX + iThW - R(0.15), math.Round((h - iThH) / 2) + R(0.15), R(0.55)
            SUI.Disc(cx, cy, rr + R(0.12), K.Ring)
            SUI.Disc(cx, cy, rr, st == "grade" and K.BlLine or C.Acc2)
            SUI.DrawIconC("lock", cx, cy, R(0.6), C.White)
        end

        function vRow:DoClick()
            if vMenu.iSel == i then return end
            SUI.Sound("click")
            SelectVehicle(i)
        end
    end

    -- Une ligne = 1 véhicule (petit écran) ou 2 côte à côte
    local function AddGroup(tGroup)
        local iPer = bTwoCols and 2 or 1
        for k = 1, #tGroup, iPer do
            local vLine = vScroll:Add("DPanel")
            vLine:Dock(TOP)
            vLine:SetTall(iRowH)
            vLine:DockMargin(0, 0, 0, R(0.5))
            vLine:SetPaintBackground(false)
            vLine.Paint = nil
            for j = k, math.min(k + iPer - 1, #tGroup) do AddRow(tGroup[j].iId, tGroup[j], vLine) end
            function vLine:PerformLayout(w, h)
                local tKids = self:GetChildren()
                local iW = math.floor((w - iColGap * (iPer - 1)) / iPer)
                for n, v in ipairs(tKids) do
                    v:SetPos((n - 1) * (iW + iColGap), 0)
                    v:SetSize(iW, h)
                end
            end
        end
    end

    AddGroup(tFree)

    -- Ligne de séparation : pièce + « VÉHICULES PREMIUM · n » + trait orange
    if bGroups then
        local vSep = vScroll:Add("DPanel")
        vSep:Dock(TOP)
        vSep:SetTall(R(1.4))
        vSep:DockMargin(0, R(0.25), 0, R(0.45))
        vSep:SetMouseInputEnabled(false)
        local sSep = (S.sPaidLabel .. " · %d"):format(#tPaid)
        function vSep:Paint(w, h)
            local cy = math.Round(h / 2)
            local iC = R(0.42)
            DrawCoin(iC, cy, iC)
            local x = iC * 2 + R(0.4)
            x = x + draw.SimpleText(sSep, SUI.Font("Bold", 0.55), x, cy, C.Acc1, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + R(0.6)
            if x < w then
                surface.SetDrawColor(K.OrLine)
                surface.DrawRect(x, cy, w - x, 1)
            end
        end
    end

    AddGroup(tPaid)

    ----------------------------------------------------------------------
    -- Colonne de droite : aperçu 3D, infos, bloc d'action
    ----------------------------------------------------------------------
    local iPrevH = math.max(R(10.2), math.min(iBodyH - R(0.7) - R(6.3) - R(0.8) - R(8.75), math.Round(iDetW * 0.6)))
    local vPrev = vWin:Add("DPanel")
    vPrev:SetPos(iDetX, iTop)
    vPrev:SetSize(iDetW, iPrevH)
    -- Fond sombre (dégradé bleu nuit) + lueur orange en bas, comme un sol éclairé
    function vPrev:Paint(w, h)
        local r = R(0.8)
        draw.RoundedBox(r, 0, 0, w, h, C.StrokeO)
        SUI.GradientV(r - 1, 1, 1, w - 2, h - 2, K.PrevTop, K.PrevBot)
        SUI.ClipBegin(r - 1, 1, 1, w - 2, h - 2)
        surface.SetMaterial(SUI.Mat.GradD)
        surface.SetDrawColor(K.PrevGlow)
        surface.DrawTexturedRect(1, math.Round(h * 0.45), w - 2, h - math.Round(h * 0.45) - 1)
        SUI.ClipEnd()
    end
    function vPrev:PaintOver(w, h)
        local e = tEntries[vMenu.iSel]
        if not e then return end
        local st = StateOf(e, SpawnedClass())
        if st ~= "locked" and st ~= "grade" then return end
        local sF = SUI.Font("Bold", 0.6)
        local s = (st == "grade") and ("Réservé au grade %s"):format(tostring(e.sGrade)) or ("Premium · %s SunCoins"):format(GarageCoins(e.iPrice))
        local cT = (st == "grade") and K.BlTxt or C.Gold
        local tw = SUI.TextSize(s, sF)
        local iIco = R(0.65)
        local bw, bh = R(0.55) * 2 + iIco + R(0.3) + tw, R(1.5)
        local x, y = R(0.6), R(0.6)
        draw.RoundedBox(R(0.45), x, y, bw, bh, C.WinTop)
        SUI.DrawIconC("lock", x + R(0.55) + iIco / 2, y + bh / 2, iIco, cT)
        draw.SimpleText(s, sF, x + R(0.55) + iIco + R(0.3), y + bh / 2, cT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vModel = vPrev:Add("DModelPanel")
    vModel:Dock(FILL)
    vModel:SetMouseInputEnabled(false)
    vModel:SetAmbientLight(Color(110, 112, 125))
    vModel:SetDirectionalLight(BOX_TOP, Color(255, 255, 255))
    vModel:SetDirectionalLight(BOX_FRONT, Color(200, 200, 210))
    -- La voiture tourne sur elle-même autour du centre de ses bounds (pas de
    -- son origine, souvent sur un essieu) : elle reste au milieu de l'aperçu
    vModel.aSpin = Angle(0, 0, 0)
    vModel.vSpin = Vector(0, 0, 0)
    function vModel:LayoutEntity(eEnt)
        local ang = self.aSpin
        ang.y = (RealTime() * 22) % 360
        eEnt:SetAngles(ang)
        local vC = self.vCenter
        if vC then
            local v = self.vSpin
            v.x, v.y, v.z = vC.x, vC.y, 0
            v:Rotate(ang)
            v.x, v.y = -v.x, -v.y
            eEnt:SetPos(v)
        end
    end

    -- Cadrage. Le FOV des panels 3D GMod est HORIZONTAL : dans un aperçu
    -- très large, l'angle vertical est bien plus petit. On recule donc
    -- jusqu'à ce que la voiture tienne en largeur (diagonale au sol, elle
    -- tourne) ET en hauteur (vue un peu plongeante), avec une marge.
    local fHFov, fElev = 40, math.rad(13)
    local function FitModel()
        local eEnt = vModel:GetEntity()
        if not IsValid(eEnt) then return end
        local vMin, vMax = eEnt:GetRenderBounds()
        vModel.vCenter = (vMin + vMax) * 0.5
        local fL, fW, fH = vMax.x - vMin.x, vMax.y - vMin.y, vMax.z - vMin.z
        local fFoot = math.max(math.sqrt(fL * fL + fW * fW), 1)
        local fTanH = math.tan(math.rad(fHFov / 2))
        local fTanV = fTanH * iPrevH / math.max(iDetW, 1)
        local fHalfH = (fH * math.cos(fElev) + fFoot * math.sin(fElev)) / 2
        local fDist = math.max((fFoot / 2) / fTanH, fHalfH / fTanV) * 1.18
        local vLook = Vector(0, 0, (vMin.z + vMax.z) * 0.5)
        vModel:SetFOV(fHFov)
        vModel:SetLookAt(vLook)
        vModel:SetCamPos(vLook + Vector(math.cos(fElev), 0, math.sin(fElev)) * fDist)
    end

    local iInfoY = iTop + iPrevH + R(0.7)
    local vInfo = vWin:Add("DPanel")
    vInfo:SetPos(iDetX, iInfoY)
    vInfo:SetSize(iDetW, R(6.3))
    vInfo:SetMouseInputEnabled(false)
    function vInfo:Paint(w, h)
        local e = tEntries[vMenu.iSel]
        if not e then return end
        local sFN = SUI.Font("Bold", 1.05)
        draw.SimpleText(SUI.Ellipsis(e.sName, sFN, w), sFN, 0, 0, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local y = draw.GetFontHeight(sFN) + R(0.35)
        local cx = 0
        if e.sUnit ~= "" then cx = cx + DrawChip(cx, y + R(0.55), e.sUnit) + R(0.3) end
        if e.sCat then DrawChip(cx, y + R(0.55), e.sCat) end
        y = y + R(1.1) + R(0.45)
        local sFD = SUI.Font("Medium", 0.64)
        SUI.DrawLines(SUI.Wrap(e.sDesc, sFD, w, 3), sFD, 0, y, K.Soft, TEXT_ALIGN_LEFT, 1.3)
    end

    -- Bloc d'action (en bas) : encadré d'achat ou ligne d'état + boutons
    local iActPad, iBtnH = R(0.8), R(2.4)
    local vAct = vWin:Add("DPanel")

    local vMain = vAct:Add("SUI.Button")      -- Débloquer / Sortir (dégradé)
    vMain:SetStyle("accent")
    vMain:SetFontSize(0.78)

    local vSec = vAct:Add("SUI.Button")       -- Ranger
    vSec:SetStyle("ghost")
    vSec:SetFontSize(0.74)

    local vOff = vAct:Add("SUI.Button")       -- bouton grisé (impossible pour l'instant)
    vOff:SetStyle("ghost")
    vOff:SetFontSize(0.74)
    vOff:SetEnabled(false)

    local vRecharge = vAct:Add("SUI.Button")  -- ouvre la boutique (SunCoins)
    vRecharge:SetStyle("ghost")
    vRecharge:SetFontSize(0.74)
    vRecharge:SetIcon("plus")
    vRecharge:SetLabel("Recharger")
    vRecharge.cTextOverride = C.Acc1
    function vRecharge:DoClick() OpenStore() end

    local function ComputeAction()
        local e = tEntries[vMenu.iSel]
        local sSp = SpawnedClass()
        local st = StateOf(e, sSp)
        local sMode, sOut
        if st == "grade" then
            sMode = "grade"
        elseif st == "locked" then
            sMode = (Coins() >= e.iPrice) and "buy" or "poor"
        elseif st == "out" then
            sMode = S.bExclusive and "ranger" or "taken"
        elseif S.bExclusive and sSp ~= "" then
            sMode = "blocked"
            for _, o in ipairs(tEntries) do
                if o.t.sClassName == sSp then sOut = o.sName break end
            end
        else
            sMode = "sortir"
        end
        return e, st, sMode, sOut
    end

    local function RefreshAction(bForce)
        local e, st, sMode, sOut = ComputeAction()
        local sKey = vMenu.iSel .. "|" .. st .. "|" .. sMode .. "|" .. tostring(vMenu.bPending) .. "|" .. tostring(vMenu.iBought)
        if not bForce and sKey == vAct.sKey then return end
        vAct.sKey, vAct.e, vAct.st, vAct.sMode, vAct.sOut = sKey, e, st, sMode, sOut

        local bBox = sMode == "buy" or sMode == "poor" or sMode == "grade"
        local iH = bBox and R(8.75) or R(5.7)
        vAct:SetSize(iDetW, iH)
        vAct:SetPos(iDetX, iTop + iBodyH - iH)

        local w = iDetW - iActPad * 2
        local yB = iH - iActPad - iBtnH
        vMain:SetVisible(false)
        vSec:SetVisible(false)
        vOff:SetVisible(false)
        vRecharge:SetVisible(false)

        if sMode == "buy" then
            vMain:SetVisible(true)
            vMain:SetIcon("lock")
            vMain:SetLabel(vMenu.bPending and "Achat en cours..." or ("Débloquer pour %s SunCoins"):format(GarageCoins(e.iPrice)))
            vMain:SetEnabled(not vMenu.bPending)
            vMain:SetPos(iActPad, yB)
            vMain:SetSize(w, iBtnH)
        elseif sMode == "poor" then
            local iRW = vRecharge:GetContentWide()
            vRecharge:SetVisible(true)
            vRecharge:SetPos(iActPad + w - iRW, yB)
            vRecharge:SetSize(iRW, iBtnH)
            vOff:SetVisible(true)
            vOff:SetIcon("lock")
            vOff:SetLabel("Pas assez de SunCoins")
            vOff:SetPos(iActPad, yB)
            vOff:SetSize(w - iRW - R(0.5), iBtnH)
        elseif sMode == "grade" then
            vOff:SetVisible(true)
            vOff:SetIcon("lock")
            vOff:SetLabel(("Grade %s requis"):format(tostring(e.sGrade)))
            vOff:SetPos(iActPad, yB)
            vOff:SetSize(w, iBtnH)
        elseif sMode == "sortir" then
            vMain:SetVisible(true)
            vMain:SetIcon(nil)
            vMain:SetLabel(S.sTakeBtn)
            vMain:SetEnabled(true)
            vMain:SetPos(iActPad, yB)
            vMain:SetSize(w, iBtnH)
        elseif sMode == "ranger" then
            vSec:SetVisible(true)
            vSec:SetLabel("Ranger le véhicule")
            vSec:SetPos(iActPad, yB)
            vSec:SetSize(w, iBtnH)
        else
            vOff:SetVisible(true)
            vOff:SetIcon(nil)
            vOff:SetLabel(sMode == "taken" and S.sTakenBtn or "Range d'abord ton autre véhicule")
            vOff:SetPos(iActPad, yB)
            vOff:SetSize(w, iBtnH)
        end
    end

    -- Solde, véhicule sorti, achat : tout peut changer menu ouvert
    function vAct:Think() RefreshAction(false) end

    function vAct:Paint(w, h)
        local e, sMode = self.e, self.sMode
        if not e then return end
        local r = R(0.8)

        -- Véhicule de service réservé à un grade plus haut
        if sMode == "grade" then
            SUI.BoxStroke(r, 0, 0, w, h, K.GrdBox, K.BlLine)
            local x, y, s = iActPad, iActPad, R(2)
            draw.RoundedBox(R(0.55), x, y, s, s, K.BlLine)
            SUI.DrawIconC("shieldok", x + s / 2, y + s / 2, R(1.05), C.White)
            draw.SimpleText("Gratuit", SUI.Font("Bold", 1.1), w - iActPad, y + s / 2, C.Green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            local tx = x + s + R(0.6)
            local iTW = w - iActPad - R(4.5) - tx
            local sFT = SUI.Font("Bold", 0.75)
            draw.SimpleText(SUI.Ellipsis(("Réservé au grade %s"):format(tostring(e.sGrade)), sFT, iTW), sFT, tx, y + s / 2 + R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            local sFS0 = SUI.Font("SemiBold", 0.6)
            draw.SimpleText(SUI.Ellipsis("Tu l'auras gratuitement en atteignant ce grade.", sFS0, iTW), sFS0, tx, y + s / 2 + R(0.15), K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            -- Bandeau : ton grade / temps de jeu restant
            local yS, iSH = y + s + R(0.6), R(1.55)
            draw.RoundedBox(R(0.45), iActPad, yS, w - iActPad * 2, iSH, K.SumBg)
            local sFS, sFSB = SUI.Font("SemiBold", 0.6), SUI.Font("Bold", 0.6)
            local cy = yS + iSH / 2
            local _, iRank, sRank = GarageMyGrade()
            local rx = w - iActPad - R(0.6)
            -- Pas de temps restant affiché (choix de l'utilisateur : ça peut démotiver)
            rx = rx - draw.SimpleText("Monte en grade en jouant policier", sFS, rx, cy, K.Soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            local lx = iActPad + R(0.6)
            lx = lx + draw.SimpleText("Ton grade : ", sFS, lx, cy, K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(SUI.Ellipsis(tostring(sRank or ("grade " .. tostring(iRank or 1))), sFSB, rx - R(0.5) - lx), sFSB, lx, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return
        end

        if sMode == "buy" or sMode == "poor" then
            draw.RoundedBox(r, 0, 0, w, h, K.BoxLine)
            SUI.Gradient(r - 1, 1, 1, w - 2, h - 2, K.BoxMid, K.BoxA, K.BoxB)

            -- Cadenas, titre, prix
            local x, y, s = iActPad, iActPad, R(2)
            SUI.Accent(R(0.55), x, y, s, s)
            SUI.DrawIconC("lock", x + s / 2, y + s / 2, R(0.9), C.White)
            local sFP = SUI.Font("Bold", 1.3)
            local sPrice = GarageCoins(e.iPrice)
            local pw = SUI.TextSize(sPrice, sFP)
            draw.SimpleText(sPrice, sFP, w - iActPad, y + s / 2, C.Gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            local iC = R(0.65)
            DrawCoin(w - iActPad - pw - R(0.35) - iC, y + s / 2, iC)
            local tx = x + s + R(0.6)
            draw.SimpleText(S.sPremiumTitle, SUI.Font("Bold", 0.75), tx, y + s / 2 + R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(S.sPremiumSub, SUI.Font("SemiBold", 0.6), tx, y + s / 2 + R(0.15), K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            -- Bandeau : solde actuel / après l'achat (ou ce qu'il manque)
            local yS, iSH = y + s + R(0.6), R(1.55)
            draw.RoundedBox(R(0.45), iActPad, yS, w - iActPad * 2, iSH, K.SumBg)
            local sFS, sFSB = SUI.Font("SemiBold", 0.6), SUI.Font("Bold", 0.6)
            local iCoins = Coins()
            local cy = yS + iSH / 2
            local lx = iActPad + R(0.6)
            lx = lx + draw.SimpleText("Ton solde : ", sFS, lx, cy, K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(GarageCoins(iCoins), sFSB, lx, cy, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local rx = w - iActPad - R(0.6)
            if sMode == "buy" then
                rx = rx - draw.SimpleText(GarageCoins(iCoins - e.iPrice), sFSB, rx, cy, C.Txt, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Après l'achat : ", sFS, rx, cy, K.Soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            else
                rx = rx - draw.SimpleText(GarageCoins(e.iPrice - iCoins) .. " SunCoins", sFSB, rx, cy, K.Red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText("Il te manque : ", sFS, rx, cy, K.Soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            return
        end

        SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
        local sLine, cLine, sIcon = S.sFreeLine, C.Green, "check"
        if sMode == "ranger" or sMode == "taken" then
            sLine, cLine, sIcon = S.sOutLine, K.BlTxt, "info"
        elseif sMode == "blocked" then
            sLine, cLine, sIcon = ("Ton %s est déjà sorti."):format(self.sOut or "véhicule"), C.Gold, "alert"
        elseif e.bBuyable then
            sLine = (vMenu.iBought == e.iId) and S.sBoughtLine or S.sOwnedLine
        elseif e.iGrade then
            sLine = GarageMyGrade() and S.sChefLine
                or ("Débloqué par ton grade (dès %s), gratuit."):format(tostring(e.sGrade))
        end
        local iI = R(1.05)
        local cy = iActPad + iI / 2
        SUI.DrawIconC(sIcon, iActPad + iI / 2, cy, iI, cLine)
        local sF = SUI.Font("Bold", 0.66)
        draw.SimpleText(SUI.Ellipsis(sLine, sF, w - iActPad * 2 - iI - R(0.5)), sF, iActPad + iI + R(0.5), cy, cLine, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local function SendAction(iAction, iId)
        net.Start("MKPoliceS:ActionsMenu")
            net.WriteUInt(iAction, 8)
            net.WriteUInt(iId, 16)
        net.SendToServer()
    end

    -- Bouton « Tout équiper » (vestiaire, onglet équipement) à droite du titre
    -- de la liste : le serveur donne tout l'équipement de service d'un coup.
    if S.iAll then
        local iAllH = R(1.55)
        local vAll = vLeft:Add("SUI.Button")
        vAll:SetStyle("success")
        vAll:SetIcon("check")
        vAll:SetLabel(S.sAllBtn or "Tout équiper")
        vAll:SetFontSize(0.6)
        vAll:SetRadius(R(0.45))
        vAll:SizeToLabel()
        vAll:SetTall(iAllH)
        vAll:SetPos(iListW - vAll:GetWide(), math.Round((iLabelH - iAllH) / 2))
        vAll:SetTooltip(S.sAllTip)
        function vAll:DoClick()
            if (self.fNext or 0) > CurTime() then return end
            self.fNext = CurTime() + 1
            SendAction(S.iAll, 0)
        end
    end

    ----------------------------------------------------------------------
    -- Confirmation d'achat
    ----------------------------------------------------------------------
    local function OpenConfirm()
        local e = tEntries[vMenu.iSel]
        if not e or StateOf(e, SpawnedClass()) ~= "locked" or vMenu.bPending then return end
        if IsValid(vMenu.vConfirm) then vMenu.vConfirm:Remove() end

        local vCard, vOv = SUI.Modal(vWin, R(21), R(19))
        vMenu.vConfirm = vOv

        local fnBase = vCard.Paint
        function vCard:Paint(w, h)
            fnBase(self, w, h)
            local iCoins = Coins()
            local cx = w / 2
            DrawCoin(cx, R(2.5), R(1.35))
            draw.SimpleText(S.sConfirmTitle, SUI.Font("Bold", 0.95), cx, R(4.3), C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            local sFN = SUI.Font("SemiBold", 0.65)
            draw.SimpleText(SUI.Ellipsis(e.sName, sFN, w - R(2.4)), sFN, cx, R(5.7), K.Soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

            -- Récap : prix, solde, après l'achat
            local bx, by, bw, bh = R(1.2), R(7.1), w - R(2.4), R(5)
            SUI.BoxStroke(R(0.6), bx, by, bw, bh, K.MBox, K.MLine)
            local sFL, sFV = SUI.Font("SemiBold", 0.64), SUI.Font("Bold", 0.64)
            local lx, rx = bx + R(0.75), bx + bw - R(0.75)
            local function Row(yc, sLabel, sValue, cValue)
                draw.SimpleText(sLabel, sFL, lx, yc, K.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(sValue, sFV, rx, yc, cValue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            Row(by + R(1.0), "Prix", GarageCoins(e.iPrice) .. " SunCoins", C.Gold)
            Row(by + R(2.2), "Ton solde", GarageCoins(iCoins), C.Txt)
            surface.SetDrawColor(K.MLine)
            surface.DrawRect(lx, by + R(3.1), rx - lx, 1)
            Row(by + R(4.0), "Après l'achat", GarageCoins(iCoins - e.iPrice), iCoins >= e.iPrice and C.Txt or K.Red)

            local sFT = SUI.Font("Medium", 0.58)
            local tLines = SUI.Wrap(S.sConfirmNote, sFT, w - R(3), 2)
            SUI.DrawLines(tLines, sFT, cx, by + bh + R(0.7), C.Muted, TEXT_ALIGN_CENTER, 1.3)
        end

        local iBH = R(2.3)
        local iBY = vCard:GetTall() - R(1.2) - iBH
        local iBW = math.floor((vCard:GetWide() - R(2.4) - R(0.6)) / 2)

        local vNo = vCard:Add("SUI.Button")
        vNo:SetStyle("ghost")
        vNo:SetLabel("Annuler")
        vNo:SetPos(R(1.2), iBY)
        vNo:SetSize(iBW, iBH)
        function vNo:DoClick() vOv:Close() end

        local vYes = vCard:Add("SUI.Button")
        vYes:SetStyle("accent")
        vYes:SetLabel(("Confirmer · %s"):format(GarageCoins(e.iPrice)))
        vYes:SetPos(vCard:GetWide() - R(1.2) - iBW, iBY)
        vYes:SetSize(iBW, iBH)
        function vYes:DoClick()
            if vMenu.bPending then return end
            if Coins() < e.iPrice then
                vOv:Close()
                SUI.Toast(vWin, "Pas assez de SunCoins", 2, C.Red)
                return
            end
            vMenu.bPending = true
            MKPoliceS.tGarageBought = { iId = e.iId, sShop = S.sId, fTime = CurTime() }
            SendAction(S.iBuy, e.iId)
            vOv:Close()
            -- Sans réponse (refus du serveur, déjà notifié par DarkRP) : on débloque le bouton
            timer.Simple(4, function()
                if IsValid(vMenu) then vMenu.bPending = nil end
            end)
        end
    end

    function vMain:DoClick()
        local sMode = vAct.sMode
        if sMode == "buy" then
            OpenConfirm()
        elseif sMode == "sortir" then
            SendAction(S.iTake, vMenu.iSel)
        end
    end

    function vSec:DoClick()
        if vAct.sMode == "ranger" and S.iStore then SendAction(S.iStore, vMenu.iSel) end
    end

    ----------------------------------------------------------------------
    -- Sélection, retour du serveur après un achat
    ----------------------------------------------------------------------
    SelectVehicle = function(i)
        local e = tEntries[i]
        if not e then return end
        vMenu.iSel = i
        if vMenu.iBought ~= i then vMenu.iBought = nil end
        if IsValid(vMenu.vConfirm) then vMenu.vConfirm:Remove() end
        if isstring(e.sModel) and e.sModel ~= "" then
            vModel:SetModel(e.sModel)
            if S.fnPrepare and IsValid(vModel:GetEntity()) then S.fnPrepare(vModel:GetEntity()) end
            FitModel()
        end
        RefreshAction(true)
    end

    function vMenu:ShopRefresh(tData, iId)
        if istable(tData) then self.tPlayerData = tData end
        self.bPending = nil
        if not tEntries[iId] or tEntries[iId].bMissing then iId = self.iSel end
        local tB = MKPoliceS.tGarageBought
        if tB and tB.sShop == S.sId and tB.iId == iId and CurTime() - tB.fTime < 20 and IsOwned(tEntries[iId]) then
            MKPoliceS.tGarageBought = nil
            self.iBought = iId
            SUI.Toast(vWin, S.sToastBought, 2, C.Green)
        end
        SelectVehicle(iId)
    end

    SelectVehicle(iConfigId)

end

----------------------------------------------------------------------
-- Les quatre menus : textes, actions réseau (voir server/sv_network.lua)
-- et état « en service / sur toi ».
----------------------------------------------------------------------
local function ShopLocal() local p = LocalPlayer() return IsValid(p) and p or nil end

local tShopVehicles = {
    sId = "vehicles", sField = "vVehicleMenu",
    fnOld = function(self, ...) return self:OpenVehiclesMenuOld(...) end,
    fnEntries = function()
        return ShopEntries(MKPoliceS.Config.VehiclesConfig, function(t)
            local tI = (isstring(t.sClassName) and MKPoliceS:GetVehicleInfos(t.sClassName)) or {}
            return tI.Name or t.sClassName, tI.Model
        end)
    end,
    fnActive = function(e)
        local p = ShopLocal()
        local s = p and p:GetNWString("MKPoliceS:SpawnedVehicle", "") or ""
        return s ~= "" and s == e.t.sClassName
    end,
    bExclusive = true, iTake = 7, iBuy = 8, iStore = 9,
    sTitle = "Garage de Police", sSub = "Véhicules de fonction · Police Nationale",
    sFreeLabel = "VÉHICULES DE SERVICE", sPaidLabel = "VÉHICULES PREMIUM",
    sFreeTitle = "Véhicules de service", sPaidTitle = "Véhicules premium",
    sFreeInfo = "Gratuits : ils se débloquent en montant en grade dans la police. Le Chef de Police les a tous.",
    sPaidInfo = "Un seul achat en SunCoins, puis tu les sors gratuitement, autant de fois que tu veux.",
    sOutPill = "En service",
    sTakeBtn = "Sortir le véhicule", sTakenBtn = "Ranger le véhicule",
    sFreeLine = "Véhicule de service, gratuit pour tous les policiers.",
    sOutLine = "En service : range-le ici quand tu as fini.",
    sOwnedLine = "Débloqué : il est à toi, sors-le quand tu veux.",
    sBoughtLine = "Débloqué ! Il est à toi pour de bon.",
    sChefLine = "Accès Chef de Police : véhicule de service gratuit.",
    sPremiumTitle = "Véhicule premium à débloquer", sPremiumSub = "Un seul achat, il reste à toi ensuite.",
    sConfirmTitle = "Débloquer ce véhicule ?",
    sConfirmNote = "Le véhicule reste débloqué sur ton compte : tu pourras le sortir quand tu veux.",
    sToastBought = "Véhicule débloqué !",
}

local tShopWeapons = {
    sId = "weapons", sField = "vWeaponMenu",
    fnOld = function(self, ...) return self:OpenWeaponMenuOld(...) end,
    fnEntries = function()
        return ShopEntries(MKPoliceS.Config.WeaponsConfig, function(t)
            local tI = (isstring(t.sClassName) and MKPoliceS:GetWeaponInfos(t.sClassName)) or {}
            -- le serveur refuse les armes « Policier » au Stagiaire (grade 1)
            return tI.PrintName or t.sClassName, tI.WorldModel, (t.sRankName == "Policier") and 2 or nil
        end)
    end,
    fnActive = function(e)
        local p = ShopLocal()
        return p ~= nil and isstring(e.t.sClassName) and p:HasWeapon(e.t.sClassName)
    end,
    iTake = 1, iBuy = 2,
    sTitle = "Armurerie de Police", sSub = "Armes de service · Police Nationale",
    sFreeLabel = "ARMES DE SERVICE", sPaidLabel = "ARMES PREMIUM",
    sFreeTitle = "Armes de service", sPaidTitle = "Armes premium",
    sFreeInfo = "Gratuites pour les policiers, dès le grade de Gardien de la Paix. Le Chef de Police les a toutes.",
    sPaidInfo = "Un seul achat en SunCoins, puis tu la prends gratuitement à chaque service.",
    sOutPill = "Sur toi",
    sTakeBtn = "Prendre l'arme", sTakenBtn = "Déjà sur toi",
    sFreeLine = "Arme de service, gratuite pour tous les policiers.",
    sOutLine = "Tu as déjà cette arme sur toi.",
    sOwnedLine = "Débloquée : elle est à toi, prends-la quand tu veux.",
    sBoughtLine = "Débloquée ! Elle est à toi pour de bon.",
    sChefLine = "Accès Chef de Police : arme de service gratuite.",
    sPremiumTitle = "Arme premium à débloquer", sPremiumSub = "Un seul achat, elle reste à toi ensuite.",
    sConfirmTitle = "Débloquer cette arme ?",
    sConfirmNote = "L'arme reste débloquée sur ton compte : tu pourras la prendre à chaque service.",
    sToastBought = "Arme débloquée !",
}

-- Vestiaire : deux onglets (uniformes / équipement) dans la même fenêtre
local tVestiaireTabs = {
    { sId = "clothes", sLabel = "Uniformes", fn = function(tData) MKPoliceS:OpenClothesMenu(tData, true) end },
    { sId = "equips", sLabel = "Équipement", fn = function(tData) MKPoliceS:OpenEquipsMenu(tData, true) end },
}

local tShopClothes = {
    sId = "clothes", sField = "vWeaponMenu", tTabs = tVestiaireTabs,
    fnOld = function(self, ...) return self:OpenClothesMenuOld(...) end,
    fnEntries = function()
        return ShopEntries(MKPoliceS.Config.ClothesConfig, function(t)
            return t.sModelName, t.sModelPlayer
        end)
    end,
    fnActive = function(e)
        local p = ShopLocal()
        return p ~= nil and isstring(e.t.sModelPlayer) and string.lower(p:GetModel() or "") == string.lower(e.t.sModelPlayer)
    end,
    -- pose debout pour l'aperçu (comme l'ancien vestiaire)
    fnPrepare = function(eEnt)
        local iSeq = eEnt:LookupSequence("pose_standing_02")
        if not iSeq or iSeq < 0 then iSeq = eEnt:LookupSequence("idle_all_01") end
        if iSeq and iSeq >= 0 then eEnt:SetSequence(iSeq) end
    end,
    iTake = 3, iBuy = 4,
    sTitle = "Vestiaire de Police", sSub = "Uniformes · Police Nationale",
    sFreeLabel = "UNIFORMES DE SERVICE", sPaidLabel = "UNIFORMES PREMIUM",
    sFreeTitle = "Uniformes de service", sPaidTitle = "Uniformes premium",
    sFreeInfo = "Gratuits pour tous les policiers, change de tenue quand tu veux.",
    sPaidInfo = "Un seul achat en SunCoins, puis tu la mets gratuitement à chaque service.",
    sOutPill = "Portée",
    sTakeBtn = "Mettre la tenue", sTakenBtn = "Tu la portes déjà",
    sFreeLine = "Uniforme de service, gratuit pour tous les policiers.",
    sOutLine = "Tu portes déjà cette tenue.",
    sOwnedLine = "Débloquée : elle est à toi, mets-la quand tu veux.",
    sBoughtLine = "Débloquée ! Elle est à toi pour de bon.",
    sChefLine = "Accès Chef de Police : uniforme de service gratuit.",
    sPremiumTitle = "Tenue premium à débloquer", sPremiumSub = "Un seul achat, elle reste à toi ensuite.",
    sConfirmTitle = "Débloquer cette tenue ?",
    sConfirmNote = "La tenue reste débloquée sur ton compte : tu pourras la mettre à chaque service.",
    sToastBought = "Tenue débloquée !",
}

local tShopEquips = {
    sId = "equips", sField = "vWeaponMenu", tTabs = tVestiaireTabs,
    fnOld = function(self, ...) return self:OpenEquipsMenuOld(...) end,
    fnEntries = function()
        return ShopEntries(MKPoliceS.Config.EquipsConfig, function(t)
            -- le serveur refuse le tazer au Stagiaire (grade 1)
            return t.sEntityName, t.sEntityModel, (t.sEntityName == "Tazer") and 2 or nil
        end)
    end,
    fnActive = function(e)
        local p = ShopLocal()
        return p ~= nil and isfunction(e.t.fcCheckAction) and e.t.fcCheckAction(p) == true
    end,
    iTake = 5, iBuy = 6, iAll = 10,
    sAllBtn = "Tout équiper",
    sAllTip = "Radio, menottes, carnet d'amendes, spray au poivre, tazer (selon ton grade) et ton meilleur kevlar",
    sTitle = "Vestiaire de Police", sSub = "Équipement · Police Nationale",
    sFreeLabel = "ÉQUIPEMENT DE SERVICE", sPaidLabel = "ÉQUIPEMENT PREMIUM",
    sFreeTitle = "Équipement de service", sPaidTitle = "Équipement premium",
    sFreeInfo = "Gratuit pour tous les policiers. Le tazer s'obtient dès le grade de Gardien de la Paix.",
    sPaidInfo = "Un seul achat en SunCoins, puis tu le prends gratuitement à chaque service.",
    sOutPill = "Sur toi",
    sTakeBtn = "Prendre", sTakenBtn = "Déjà sur toi",
    sFreeLine = "Équipement de service, gratuit pour tous les policiers.",
    sOutLine = "Tu l'as déjà sur toi.",
    sOwnedLine = "Débloqué : il est à toi, prends-le quand tu veux.",
    sBoughtLine = "Débloqué ! Il est à toi pour de bon.",
    sChefLine = "Accès Chef de Police : équipement de service gratuit.",
    sPremiumTitle = "Équipement premium à débloquer", sPremiumSub = "Un seul achat, il reste à toi ensuite.",
    sConfirmTitle = "Débloquer cet équipement ?",
    sConfirmNote = "L'équipement reste débloqué sur ton compte : tu pourras le prendre à chaque service.",
    sToastBought = "Équipement débloqué !",
}

function MKPoliceS:OpenVehiclesMenu(tPlayerData, bNoAnim, iConfigId)
    return OpenPoliceShop(self, tShopVehicles, tPlayerData, bNoAnim, iConfigId)
end

function MKPoliceS:OpenWeaponMenu(tPlayerData, bNoAnim, iConfigId)
    return OpenPoliceShop(self, tShopWeapons, tPlayerData, bNoAnim, iConfigId)
end

function MKPoliceS:OpenClothesMenu(tPlayerData, bNoAnim, iConfigId)
    return OpenPoliceShop(self, tShopClothes, tPlayerData, bNoAnim, iConfigId)
end

function MKPoliceS:OpenEquipsMenu(tPlayerData, bNoAnim, iConfigId)
    return OpenPoliceShop(self, tShopEquips, tPlayerData, bNoAnim, iConfigId)
end
]=])
A("addons/opti_sunseteasy_policesystem/lua/","mkpolices/client/cl_network.lua",[=[
-- When a player open a menu
net.Receive("MKPoliceS:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    local tPlayerData = (net.ReadTable() or {})

    local bNoAnim = (net.ReadBool() or false)
    local iConfigId = (net.ReadUInt(16) or 1)
        
    if iAction == 1 then
        MKPoliceS:OpenWeaponMenu(tPlayerData, bNoAnim, iConfigId)
    elseif iAction == 2 then
        MKPoliceS:OpenClothesMenu(tPlayerData, bNoAnim, iConfigId)
    elseif iAction == 3 then
        MKPoliceS:OpenEquipsMenu(tPlayerData, bNoAnim, iConfigId)
    elseif iAction == 4 then
        MKPoliceS:OpenVehiclesMenu(tPlayerData, bNoAnim, iConfigId)
    elseif iAction == 5 then

        if IsValid(MKPoliceS.vVehicleMenu) then
            MKPoliceS.vVehicleMenu:CustomRemove()
        end

        if IsValid(MKPoliceS.vWeaponMenu) then
            MKPoliceS.vWeaponMenu:CustomRemove()
        end

        if IsValid(MKPoliceS.vClothesMenu) then
            MKPoliceS.vClothesMenu:CustomRemove()
        end

        if IsValid(MKPoliceS.vEquipsMenu) then
            MKPoliceS.vEquipsMenu:CustomRemove()
        end

    end

end)]=])

