-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_74a15d2ea65b.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cartes/rp_rockford_v2b_noel.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Decorations d'hiver et de Noel par defaut de rp_rockford_v2b

    Ajoutees a la liste de la carte (meme format que M.deco), recalees au sol en jeu, modifiables
    a l'outil. Marche de Noel sur la pelouse ouest de la mairie : deux rangees de quatre chalets (stands
    de nourriture et stands rigolos, voir sv_repas.lua), le grand sapin de la carte decore au bout de
    l'allee (cl_sapin.lua) ; petits sapins et cadeaux sur le parvis.
]]--

SunsetSaisons = SunsetSaisons or {}
SunsetSaisons.Cartes = SunsetSaisons.Cartes or {}
local M = SunsetSaisons.Cartes["rp_rockford_v2b"]
if not M or not M.deco then return end

for _, d in ipairs({
    -- marche de Noel
    { "chalet", -6230, -5460, 8, 0, 1, 0 },
    { "chalet", -6230, -5660, 8, 0, 1, 1 },
    { "chalet", -6230, -5860, 8, 0, 1, 2 },
    { "chalet", -5770, -5460, 8, 180, 1, 2 },
    { "chalet", -5770, -5660, 8, 180, 1, 0 },
    { "chalet", -5770, -5860, 8, 180, 1, 1 },
    { "chalet", -6230, -6060, 8, 0, 1, 1 },
    { "chalet", -5770, -6060, 8, 180, 1, 2 },
    { "sucre_orge", -6060, -6000, 8, 0, 1.4, 0 },
    { "sucre_orge", -5940, -6000, 8, 0, 1.4, 0 },
    -- cadeaux en cercle au pied du grand sapin de la carte (decore par cl_sapin.lua)
    { "cadeau_deco", -5958, -5354, 8, 35, 1.5, 0 },
    { "cadeau_deco", -5948, -5285, 8, 301, 1.2, 2 },
    { "cadeau_deco", -6025, -5289, 8, 235, 1.0, 3 },
    { "cadeau_deco", -6102, -5249, 8, 169, 1.6, 1 },
    { "cadeau_deco", -6119, -5337, 8, 131, 1.3, 0 },
    { "cadeau_deco", -6141, -5409, 8, 51, 1.1, 3 },
    { "cadeau_deco", -6058, -5421, 8, 359, 1.4, 2 },
    { "cadeau_deco", -5989, -5473, 8, 279, 1.2, 1 },
    { "cadeau_deco", -5983, -5385, 8, 185, 1.0, 0 },
    { "cadeau_deco", -5897, -5366, 8, 0, 1.3, 2 },

    -- parvis de la mairie
    { "sapin", -4900, -6340, 8, 0, 1, 1 },
    { "sapin", -4400, -6340, 8, 0, 1, 1 },
    { "cadeau_deco", -4860, -6320, 8, 30, 1, 0 },
    { "cadeau_deco", -4935, -6310, 8, 110, 0.9, 2 },
    { "cadeau_deco", -4365, -6320, 8, 200, 1, 3 },
    { "cadeau_deco", -4440, -6310, 8, 280, 0.9, 1 },

    -- saison entiere (hiver) : le long de la rue, cote parking
    { "bonhomme_deco", -6340, -6120, 8, 300, 1, 0 },
    { "sapin", -6380, -6280, 8, 0, 1, 0 },
    { "sapin", -6360, -5300, 8, 40, 1, 0 },
}) do
    M.deco[#M.deco + 1] = d
end

-- Grand sapin de la carte (props_foliage/ah_medium_pine en -6036, -5352, 380), mesure dans la BSP :
-- profil du feuillage (hauteur, rayon) pour poser guirlandes et boules dessus, etoile a la cime.
M.sapin = {
    centre = Vector(-6036.5, -5354, 0),
    profil = { 150, 172, 230, 170, 310, 150, 390, 130, 470, 120, 550, 116, 630, 95, 710, 82, 790, 52, 830, 37, 870, 21, 895, 6 },
    etoile = 922,
}

-- l'ancien sapin geant pose a cote et les cadeaux d'avant : retires des fichiers data
M.deco_anciennes = M.deco_anciennes or {}
for _, s in ipairs({ "sapin_geant@-6000,-5330", "cadeau_deco@-6040,-5390", "cadeau_deco@-5950,-5400",
    "cadeau_deco@-6000,-5425", "cadeau_deco@-5920,-5360", "cadeau_deco@-6085,-5350" }) do
    M.deco_anciennes[#M.deco_anciennes + 1] = s
end

-- Poteaux en bois de la carte (x, y, z, orientation) : decors lumineux. Genere depuis la BSP.
M.poteaux = {
    -7058, 8226, 0, 90, -6428, 8111, 0, 45, -6307, 5445, 0, 0, -6272, 3540, 0, 0, -13896, 12800, 512, 90,
    -12837, 12807, 504, 90, -11685, 12807, 512, 90, -9749, 12759, 616, 90, -7925, 12839, 688, 90, -6277, 12887, 704, 90,
    -4544, 12792, 624, 90, -2949, 12775, 512, 90, -1813, 12807, 512, 90, -341, 12791, 512, 90, 1147, 12871, 640, 90,
    2203, 13000, 767, 90, 3376, 13031, 991, 90, 4635, 13001, 1199, 75, 6128, 12807, 1423, 90, 7611, 12775, 1535, 90,
    9547, 12519, 1535, 75, 11457, 12071, 1535, 75, 13187, 11006, 1535, 45, 13766, 10145, 1535, 0, 13768, 8837, 1535, 0,
    13768, 7045, 1535, 0, 13720, 5637, 1535, 0, 13720, 4069, 1535, 0, 13799, 2709, 1519, 0, 13751, 1349, 1503, 0,
    13751, 197, 1519, 0, 13736, -731, 1519, 0, 13772, -2364, 1519, 330, 12872, -5035, 303, 0, 13035, -7221, 303, 345,
    12793, -8530, 303, 330, 12023, -9880, 303, 315, 10720, -10799, 303, 300, 9034, -11400, 303, 285, 7567, -11703, 303, 270,
    5877, -11736, 303, 270, 4101, -11813, 303, 285, 2255, -12090, 271, 270, 693, -12057, 175, 255, -1824, -11592, -1, 270,
    -3803, -11511, -1, 270, -5611, -11226, -1, 255, -7536, -10872, -1, 270, -9697, -11080, -1, 285, -11505, -11336, -1, 285,
    -13393, -11562, -1, 270, -15179, -11560, -1, 270, -6400, -2688, 8, 138, -6400, -2048, 8, 225, -7040, -2048, 8, 312,
    -7072, -2720, 8, 45, -9536, -2048, 8, 312, -8960, -2048, 8, 231, -8928, -2720, 8, 132, -9536, -2688, 8, 45,
}
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_ambiance.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : brume, filtre de couleur, ciel teinte

    Reglages melanges en fondu (Config.Fondu) :
      - automne : brume chaude, filtre leger, ciel dore (fin de brume calee juste avant la
        coupure d'affichage (farz) de rp_rockford_v2b pour l'adoucir) ;
      - halloween (par-dessus) : brume grise-verte plus epaisse, filtre plus sombre et
        desature, ciel crepusculaire violet ;
      - hiver : brume froide, ciel gris clair, couleurs un peu lavees ;
      - tempete de neige (par-dessus l'hiver) : brume blanche tres proche ;
      - crepuscule (le temps d'un feu d'artifice) : ciel, brume et filtre tombent vers la nuit.
]]--

local C = SunsetSaisons.Config
local H = C.Halloween
local fFondu = 0          -- 0 = decor eteint, 1 = actif
local fNuit = 0           -- 0 = automne, 1 = halloween
local fTempete = 0        -- 0 = temps normal, 1 = tempete de neige (hiver)
local fCrep = 0           -- 0 = jour, 1 = crepuscule (feu d'artifice)
local fFinCrep = 0
local CR = C.Noel.Crepuscule
local tCielOrig = {}
local tMod = {}
local SIDES = { "bk", "dn", "ft", "lf", "rt", "up" }
local tBrume = { couleur = { 0, 0, 0 } }

local function BrouillardAutomne()
    if SunsetSaisons.bHiver then return C.Hiver.Brouillard end
    local tCarte = SunsetSaisons:Carte()
    return (tCarte and tCarte.brouillard) or C.Brouillard
end

local function TeinteAutomne()
    if SunsetSaisons.bHiver then return C.Hiver.Ciel.teinte end
    local tCarte = SunsetSaisons:Carte()
    return (tCarte and tCarte.ciel and tCarte.ciel.teinte) or C.Ciel.teinte
end

-- reglages du moment (melange automne / halloween)
local function Brouillard()
    local a, h = BrouillardAutomne(), H.Brouillard
    tBrume.debut = Lerp(fNuit, a.debut, h.debut)
    tBrume.fin = Lerp(fNuit, a.fin, h.fin)
    tBrume.densite = Lerp(fNuit, a.densite, h.densite)
    for i = 1, 3 do tBrume.couleur[i] = Lerp(fNuit, a.couleur[i], h.couleur[i]) end
    if fTempete > 0 then
        local b = C.Hiver.Tempete.Brouillard
        tBrume.debut = Lerp(fTempete, tBrume.debut, b.debut)
        tBrume.fin = Lerp(fTempete, tBrume.fin, b.fin)
        tBrume.densite = Lerp(fTempete, tBrume.densite, b.densite)
        for i = 1, 3 do tBrume.couleur[i] = Lerp(fTempete, tBrume.couleur[i], b.couleur[i]) end
    end
    if fCrep > 0 then
        local b = CR.Brouillard
        tBrume.debut = Lerp(fCrep, tBrume.debut, b.debut)
        tBrume.fin = Lerp(fCrep, tBrume.fin, b.fin)
        tBrume.densite = Lerp(fCrep, tBrume.densite, b.densite)
        for i = 1, 3 do tBrume.couleur[i] = Lerp(fCrep, tBrume.couleur[i], b.couleur[i]) end
    end
    return tBrume
end

local function Teinte()
    local a, h = TeinteAutomne(), H.Ciel.teinte
    local n = CR.Ciel
    return Vector(Lerp(fCrep, Lerp(fNuit, a.x, h.x), n.x), Lerp(fCrep, Lerp(fNuit, a.y, h.y), n.y), Lerp(fCrep, Lerp(fNuit, a.z, h.z), n.z))
end

local tCielCache
local function MateriauxCiel()
    if tCielCache and next(tCielCache) then return tCielCache end
    local cv = GetConVar("sv_skyname")
    local sSky = cv and cv:GetString() or ""
    if sSky == "" then return {} end
    local tNoms = { sSky }
    if string.EndsWith(sSky, "_hdr") then
        tNoms[2] = string.sub(sSky, 1, -5)
    else
        tNoms[2] = sSky .. "_hdr"
    end
    local tOut = {}
    for _, sBase in ipairs(tNoms) do
        for _, sSide in ipairs(SIDES) do
            local sName = "skybox/" .. sBase .. sSide
            local mat = Material(sName)
            if mat and not mat:IsError() then tOut[sName] = mat end
        end
    end
    tCielCache = tOut
    return tOut
end

-- ---------------------------------------------------------------------------
-- Skybox Halloween : on echange les textures des 6 faces du ciel de la carte (meme convention
-- bk/dn/ft/lf/rt/up), on retire la version HDR compressee de la carte (sinon le moteur l'utilise
-- en HDR) et on etire les faces laterales comme le VMT d'origine du skybox ("scale 1 2").
-- Tout est remis a l'identique en sortant d'Halloween. Skybox absent (pas telecharge) : on
-- garde le ciel de la carte, teinte en violet.
-- ---------------------------------------------------------------------------
local tSkyOrig = {}
local bSkybox = false
local fProchainEssai = 0

local function SkyboxDisponible()
    local sNom = H.Ciel.skybox
    return sNom and sNom ~= "" and file.Exists("materials/skybox/" .. sNom .. "bk.vtf", "GAME")
end

local function PoserSkybox()
    local sNom = H.Ciel.skybox
    for sName, mat in pairs(MateriauxCiel()) do
        local sFace = string.sub(sName, -2)
        tSkyOrig[sName] = {
            base = mat:GetTexture("$basetexture"),
            hdrb = mat:GetTexture("$hdrbasetexture"),
            hdrc = mat:GetTexture("$hdrcompressedtexture"),
            m = mat:GetMatrix("$basetexturetransform"),
        }
        local sTex = "skybox/" .. sNom .. sFace
        mat:SetTexture("$basetexture", sTex)
        mat:SetTexture("$hdrbasetexture", sTex)
        if tSkyOrig[sName].hdrc then mat:SetUndefined("$hdrcompressedtexture") end
        local m = Matrix()
        if sFace ~= "up" and sFace ~= "dn" then m:Scale(Vector(1, 2, 1)) end
        mat:SetMatrix("$basetexturetransform", m)
    end
    bSkybox = true
end

local function RetirerSkybox()
    for sName, t in pairs(tSkyOrig) do
        local mat = Material(sName)
        if t.base then mat:SetTexture("$basetexture", t.base) end
        if t.hdrb then mat:SetTexture("$hdrbasetexture", t.hdrb) end
        if t.hdrc then mat:SetTexture("$hdrcompressedtexture", t.hdrc) end
        mat:SetMatrix("$basetexturetransform", t.m or Matrix())
    end
    tSkyOrig = {}
    bSkybox = false
end

local function AppliquerCiel()
    local vT = Teinte()
    for sName, mat in pairs(MateriauxCiel()) do
        if not tCielOrig[sName] then
            tCielOrig[sName] = mat:GetVector("$color") or Vector(1, 1, 1)
        end
        local o = tCielOrig[sName]
        if bSkybox then
            mat:SetVector("$color", H.Ciel.couleur or Vector(1, 1, 1))
        else
            mat:SetVector("$color", Vector(o.x * Lerp(fFondu, 1, vT.x), o.y * Lerp(fFondu, 1, vT.y), o.z * Lerp(fFondu, 1, vT.z)))
        end
    end
end

hook.Add("Think", "SunsetSaisons:Ambiance", function()
    local fCible = SunsetSaisons.bActif and 1 or 0
    local bHalloween = SunsetSaisons.bActif and SunsetSaisons:Periode() == "halloween"
    local fCibleNuit = bHalloween and 1 or 0
    -- le skybox change d'un coup (la brume, elle, arrive en fondu)
    local bVeutSkybox = bHalloween and fNuit >= 0.5
    if bVeutSkybox and not bSkybox and CurTime() > fProchainEssai then
        fProchainEssai = CurTime() + 10
        if SkyboxDisponible() then
            PoserSkybox()
            AppliquerCiel()
        end
    elseif not bVeutSkybox and bSkybox then
        RetirerSkybox()
        AppliquerCiel()
    end
    local fCibleTempete = (SunsetSaisons.bHiver and GetGlobalBool("SunsetSaisons.Tempete", false)) and 1 or 0
    local fCibleCrep = (SunsetSaisons.bHiver and CurTime() < fFinCrep) and 1 or 0
    if fFondu == fCible and fNuit == fCibleNuit and fTempete == fCibleTempete and fCrep == fCibleCrep then return end
    fFondu = math.Approach(fFondu, fCible, FrameTime() * C.Fondu)
    fNuit = math.Approach(fNuit, fCibleNuit, FrameTime() * C.Fondu)
    fTempete = math.Approach(fTempete, fCibleTempete, FrameTime() * C.Fondu * 0.4)
    fCrep = math.Approach(fCrep, fCibleCrep, FrameTime() / CR.Fondu)
    AppliquerCiel()
end)

function SunsetSaisons:Nuit()
    return fNuit * fFondu
end

function SunsetSaisons:Tempete()
    return fTempete
end

-- La nuit tombe jusqu'a l'instant fFin (CurTime), puis le jour revient en fondu
function SunsetSaisons:Crepuscule(fFin)
    fFinCrep = fFin
end

-- ---------------------------------------------------------------------------
-- Brume
-- ---------------------------------------------------------------------------
-- Purge d'Halloween (sunseteasy_purge) en cours : son brouillard remplace celui-ci
local function PurgeAmbiance()
    return SunsetPurge and SunsetPurge.Ambiance and SunsetPurge:Ambiance()
end

local function Brume(fScale)
    if fFondu <= 0.001 or not SunsetSaisons.CV.brouillard:GetBool() or PurgeAmbiance() then return end
    local b = Brouillard()
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(b.debut * fScale)
    render.FogEnd(b.fin * fScale)
    render.FogMaxDensity(b.densite * fFondu)
    render.FogColor(b.couleur[1], b.couleur[2], b.couleur[3])
    return true
end

hook.Add("SetupWorldFog", "SunsetSaisons:Brume", function()
    return Brume(1)
end)

hook.Add("SetupSkyboxFog", "SunsetSaisons:Brume", function(fScale)
    return Brume(fScale)
end)

-- ---------------------------------------------------------------------------
-- Filtre de couleur
-- ---------------------------------------------------------------------------
local tFiltreCalcule, fFonduCalcule, fNuitCalcule, fCrepCalcule
hook.Add("RenderScreenspaceEffects", "SunsetSaisons:Filtre", function()
    if fFondu <= 0.01 or not SunsetSaisons.CV.filtre:GetBool() or PurgeAmbiance() then return end
    local tFiltre = SunsetSaisons.bHiver and C.Hiver.Filtre or C.Filtre
    -- SUNSET PERF 21/12/2026 : recalcule seulement pendant un fondu (le reste du temps, les memes valeurs a chaque image)
    if tFiltre ~= tFiltreCalcule or fFondu ~= fFonduCalcule or fNuit ~= fNuitCalcule or fCrep ~= fCrepCalcule then
        tFiltreCalcule, fFonduCalcule, fNuitCalcule, fCrepCalcule = tFiltre, fFondu, fNuit, fCrep
        for k, v in pairs(tFiltre) do
            local fBase = (k == "$pp_colour_contrast" or k == "$pp_colour_colour") and 1 or 0
            local fSaison = Lerp(fNuit, v, H.Filtre[k] or v)
            tMod[k] = Lerp(fCrep, Lerp(fFondu, fBase, fSaison), CR.Filtre[k] or v)
        end
    end
    DrawColorModify(tMod)
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_chasse.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : chasses saisonnieres (messages, effet de la trouvaille, aide "touche E")
]]--

local T_TROUVE, T_LIMITE, T_ANNONCE, T_SCORE, T_JOUR = 1, 2, 3, 4, 5
local colTexte, colGain = Color(235, 228, 218), Color(120, 230, 120)
local MAT_ETINCELLE = Material("sprites/light_glow02_add")

-- Textes et couleurs de chaque chasse (bNoel = cadeaux, sinon citrouilles)
local tHalloween = { tag = "[Halloween] ", col = Color(236, 120, 30), un = "citrouille", une = "Citrouille trouvée ! ", plusieurs = "citrouilles",
    son = "sunseteasy_automn/citrouille_trouvee.wav", couleur = function() return 255, math.random(110, 190), 30 end, epoque = "Halloween",
    aide = "Appuie sur E pour ramasser la citrouille", colAide = Color(255, 170, 60), cmd = "!citrouilles", chacune = " chacune" }
local tNoel = { tag = "[Noël] ", col = Color(214, 48, 49), un = "cadeau", une = "Cadeau trouvé ! ", plusieurs = "cadeaux",
    son = "sunseteasy_saisons/cadeau_trouve_v2.wav", couleur = function()
        if math.random() < 0.5 then return 230, 60, 60 end
        return 90, 220, 120
    end, epoque = "Noël", aide = "Appuie sur E pour ouvrir le cadeau", colAide = Color(255, 110, 110), cmd = "!cadeaux", chacune = " chacun" }

local function Chat(t, ...)
    chat.AddText(t.col, t.tag, colTexte, ...)
end

local function Etincelles(t, v)
    local em = ParticleEmitter(v)
    if not em then return end
    for _ = 1, 26 do
        local p = em:Add(MAT_ETINCELLE, v + Vector(0, 0, 8))
        if p then
            p:SetVelocity(Vector(math.Rand(-90, 90), math.Rand(-90, 90), math.Rand(80, 220)))
            p:SetGravity(Vector(0, 0, -320))
            p:SetDieTime(math.Rand(0.6, 1.3))
            p:SetStartSize(math.Rand(4, 8))
            p:SetEndSize(0)
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetColor(t.couleur())
            p:SetAirResistance(30)
        end
    end
    em:Finish()
end

local function Gain(iCoins, iArgent)
    local tParts = {}
    if iCoins > 0 then tParts[#tParts + 1] = "+" .. iCoins .. " Suncoin" .. (iCoins > 1 and "s" or "") end
    if iArgent > 0 then tParts[#tParts + 1] = "+" .. iArgent .. " €" end
    return table.concat(tParts, " et ")
end

net.Receive("SunsetSaisons:Chasse", function()
    local n = net.ReadUInt(3)
    local bNoel = net.ReadBool()
    local tC = bNoel and tNoel or tHalloween
    if n == T_TROUVE then
        local v = net.ReadVector()
        local iCoins, iArgent = net.ReadUInt(8), net.ReadUInt(16)
        local iTotal, iMax = net.ReadUInt(16), net.ReadUInt(16)
        surface.PlaySound(tC.son)
        Etincelles(tC, v)
        local sSuite = bNoel and (iTotal .. " / " .. iMax .. " cadeaux pour avoir le bonnet de Noël") or
            (iTotal .. " / " .. iMax .. " Suncoins pour Halloween")
        Chat(tC, tC.une, colGain, Gain(iCoins, iArgent), colTexte, iMax > 0 and ("  (" .. sSuite .. ")") or "")
    elseif n == T_LIMITE then
        local iTotal = net.ReadUInt(16)
        if bNoel then
            Chat(tC, "Tu as trouvé tes " .. iTotal .. " cadeaux, bravo ! Laisse les autres chercher.")
        else
            Chat(tC, "Tu as déjà gagné " .. iTotal .. " Suncoins avec les citrouilles : c'est le maximum pour Halloween. Laisse les autres chercher !")
        end
    elseif n == T_JOUR then
        local i = net.ReadUInt(8)
        Chat(tC, "Tu as déjà trouvé " .. i .. " " .. tC.plusieurs .. " aujourd'hui, reviens demain !")
    elseif n == T_ANNONCE then
        local i, iCoins, iArgent, iMax = net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(16), net.ReadUInt(16)
        local sMax = ""
        if iMax > 0 then
            sMax = bNoel and (". Trouve-en " .. iMax .. " pour gagner le bonnet de Noël") or (", jusqu'à " .. iMax .. " Suncoins")
        end
        Chat(tC, i .. " " .. tC.plusieurs .. " sont cachés dans la ville ! Trouve-les (touche E) : ", colGain, Gain(iCoins, iArgent),
            colTexte, tC.chacune .. sMax .. ". Ton score : " .. tC.cmd)
    elseif n == T_SCORE then
        local bEnCours = net.ReadBool()
        local iTotal, iMax, nActives = net.ReadUInt(16), net.ReadUInt(16), net.ReadUInt(8)
        local iLignes = net.ReadUInt(4)
        if not bEnCours then
            Chat(tC, "La chasse aux " .. tC.plusieurs .. " n'a lieu que pendant " .. tC.epoque .. ".")
        else
            local sTotal = iTotal .. (iMax > 0 and (" / " .. iMax) or "")
            Chat(tC, bNoel and ("Tu as trouvé " .. sTotal .. " cadeaux. ") or ("Tu as gagné " .. sTotal .. " Suncoins avec les citrouilles. "),
                nActives .. " " .. tC.plusieurs .. " sont cachés en ce moment.")
        end
        for i = 1, iLignes do
            local sNom, iPts = net.ReadString(), net.ReadUInt(16)
            chat.AddText(tC.col, "  " .. i .. ". ", colTexte, sNom, colGain, "  " .. iPts)
        end
    end
end)

-- aide a l'ecran quand on regarde un objet cache de pres
hook.Add("HUDPaint", "SunsetSaisons:Chasse", function()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end
    local tr = pLocal:GetEyeTrace()
    local ent = tr.Entity
    if not IsValid(ent) then return end
    local sClasse = ent:GetClass()
    local tC
    if sClasse == "sunseteasy_citrouille_chasse" then tC = tHalloween
    elseif sClasse == "sunseteasy_cadeau_chasse" or sClasse == "sunseteasy_cadeau_traineau" then tC = tNoel
    else return end
    if tr.HitPos:DistToSqr(pLocal:EyePos()) > 130 * 130 then return end
    draw.SimpleTextOutlined(tC.aide, "DermaLarge", ScrW() / 2, ScrH() * 0.58,
        tC.colAide, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 200))
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_deco.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : decorations non solides (modeles clients) + decorations automatiques

    - La liste vient du serveur (sv_deco.lua). Les decorations solides sont des entites serveur
      et ne passent pas par ici ; les autres sont des ClientsideModel crees seulement a moins de
      Config.Deco.Rayon du joueur et detruits au-dela (aucun cout reseau).
    - Decorations automatiques du centre-ville (Config.Deco.Auto) : une gerbe de mais autour du
      pied de chaque lampadaire et une citrouille au bout des bancs exterieurs. Chaque objet est
      verifie en jeu (sol trouve, dehors, place libre) avant d'etre affiche.
    - Tas de feuilles : un joueur qui le traverse en courant fait voler des feuilles (bruit de
      froissement).
]]--

local C = SunsetSaisons.Config
local tListe = {}          -- decorations du serveur
local tAuto                -- decorations automatiques (generees une fois)
local tModeles = {}        -- [cle] = ClientsideModel
local tTas = {}            -- [cle] = { pos, r2, prochain }
local tTrace = { mask = MASK_SOLID_BRUSHONLY }
local tNoms = {}           -- [id] = { nom, epitaphe } des tombes nominatives

-- SUNSET 30/10/2026 : lua refresh de ce fichier. La liste recue du serveur et les noms des tombes
-- sont repris de la version precedente (sinon plus aucune decoration du serveur jusqu'au prochain
-- envoi), et ses modeles clients sont retires (sinon ils resteraient en double avec les nouveaux,
-- recrees au passage suivant). Au premier chargement, rien de tout cela n'existe encore.
if istable(SunsetSaisons._tListeDeco) then tListe = SunsetSaisons._tListeDeco end
if istable(SunsetSaisons._tNomsDeco) then tNoms = SunsetSaisons._tNomsDeco end
if SunsetSaisons.ModelesClients then
    for _, ent in pairs(SunsetSaisons:ModelesClients() or {}) do
        if IsValid(ent) then ent:Remove() end
    end
end

local function SolAu(x, y, z, fHaut, fBas)
    tTrace.start = Vector(x, y, z + (fHaut or 64))
    tTrace.endpos = Vector(x, y, z - (fBas or 256))
    local tr = util.TraceLine(tTrace)
    if tr.Hit and not tr.StartSolid then return tr.HitPos.z, tr.HitNormal end
end

local function Dehors(v)
    local tr = util.TraceLine({ start = v + Vector(0, 0, 8), endpos = v + Vector(0, 0, 3000), mask = MASK_SOLID_BRUSHONLY })
    return tr.HitSky or not tr.Hit
end

local function PlaceLibre(v, fRayon, fHaut)
    local tr = util.TraceHull({ start = v + Vector(0, 0, fHaut * 0.5 + 2), endpos = v + Vector(0, 0, fHaut * 0.5 + 2),
        mins = Vector(-fRayon, -fRayon, -fHaut * 0.5), maxs = Vector(fRayon, fRayon, fHaut * 0.5), mask = MASK_SOLID })
    return not tr.Hit and not tr.StartSolid
end

-- ---------------------------------------------------------------------------
-- Reception de la liste
-- ---------------------------------------------------------------------------
local function Vider(sPrefixe)
    for k, ent in pairs(tModeles) do
        if not sPrefixe or string.StartWith(k, sPrefixe) then
            if IsValid(ent) then ent:Remove() end
            tModeles[k] = nil
            tTas[k] = nil
        end
    end
end

net.Receive("SunsetSaisons:Deco", function()
    local iLen = net.ReadUInt(32)
    local sData = net.ReadData(iLen)
    local sJson = sData and util.Decompress(sData)
    local t = sJson and util.JSONToTable(sJson)
    if not istable(t) then return end
    tListe = {}
    for _, d in ipairs(t) do
        tListe[#tListe + 1] = { cle = "s" .. d[1], graine = d[1], p = d[2], x = d[3], y = d[4], z = d[5], a = d[6], s = d[7],
            k = d[8], d = d[9], n = d[10], e = (d[11] and d[11] > 0) and d[11] or nil,
            t = (isstring(d[12]) and d[12] ~= "") and d[12] or nil }
    end
    tNoms = SunsetSaisons:NomsTombes(tListe, "graine")
    SunsetSaisons._tListeDeco, SunsetSaisons._tNomsDeco = tListe, tNoms -- repris au lua refresh
    Vider("s")
end)

hook.Add("InitPostEntity", "SunsetSaisons:Deco", function()
    timer.Simple(3, function()
        net.Start("SunsetSaisons:Pret")
        net.SendToServer()
    end)
end)

-- ---------------------------------------------------------------------------
-- Decorations automatiques du centre-ville
-- ---------------------------------------------------------------------------
local function Hash(n)
    local x = math.sin(n * 91.345 + 47.853) * 43758.5453
    return x - math.floor(x)
end

local LUMIERES = { "lumiere_etoile", "lumiere_flocon", "lumiere_boule", "lumiere_sucre", "lumiere_comete" }

local function GenererAuto()
    tAuto = {}
    local tCarte = SunsetSaisons:Carte()
    if not C.Deco.Auto or not tCarte or not tCarte.centre then return end
    local vC, fR = tCarte.centre.pos, tCarte.centre.rayon
    local l = tCarte.lampadaires or {}
    if SunsetSaisons.bHiver then
        -- une couronne au mat de chaque lampadaire du centre-ville, tournee vers la rue
        for i = 1, #l - 3, 4 do
            local x, y, z, fYaw = l[i], l[i + 1], l[i + 2], l[i + 3]
            local vF = Angle(0, fYaw, 0):Forward()
            if (x - vC.x) ^ 2 + (y - vC.y) ^ 2 < fR * fR then
                tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = "couronne", x = x + vF.x * 9, y = y + vF.y * 9,
                    z = z, e = C.Hiver.CouronneHauteur, a = fYaw, s = 0.8, k = 0, n = 1, auto = "lampadaire" }
            end
            -- decors lumineux : tous les lampadaires de la carte, vus deux fois plus loin (loin = true)
            tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = LUMIERES[(i - 1) / 4 % #LUMIERES + 1],
                x = x + vF.x * 9, y = y + vF.y * 9, z = z, e = C.Hiver.LumiereHauteur, a = fYaw, s = 1, k = 0, n = 1, auto = "lampadaire", loin = true }
        end
        -- poteaux et mats de feux : leur propre liste (cartes/rp_rockford_v2b_noel.lua)
        local tP = tCarte.poteaux or {}
        for i = 1, #tP - 3, 4 do
            local x, y, z, fYaw = tP[i], tP[i + 1], tP[i + 2], tP[i + 3]
            local vF = Angle(0, fYaw, 0):Forward()
            tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = LUMIERES[(i + 2) / 4 % #LUMIERES + 1],
                x = x + vF.x * 10, y = y + vF.y * 10, z = z, e = C.Hiver.PoteauHauteur, a = fYaw, s = 0.85, k = 0, n = 1, auto = "lampadaire", loin = true }
        end
        return
    end
    for i = 1, #l - 3, 4 do
        local x, y, z = l[i], l[i + 1], l[i + 2]
        if (x - vC.x) ^ 2 + (y - vC.y) ^ 2 < fR * fR then
            tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = "bottes_mais", x = x, y = y, z = z, a = Hash(x + y) * 360,
                s = 1, k = 0, n = 1, auto = "lampadaire" }
        end
    end
    local b = tCarte.bancs or {}
    for i = 1, #b - 4, 5 do
        local x, y, z, fYaw, fLong = b[i], b[i + 1], b[i + 2], b[i + 3], b[i + 4]
        if (x - vC.x) ^ 2 + (y - vC.y) ^ 2 < fR * fR then
            local vRight = Angle(0, fYaw, 0):Right()
            local fSens = Hash(x * 3 + y) > 0.5 and 1 or -1
            local v = Vector(x, y, z) + vRight * fSens * (fLong * 0.5 + 16)
            tAuto[#tAuto + 1] = { cle = "a" .. #tAuto, graine = 100000 + #tAuto, p = "citrouille", x = v.x, y = v.y, z = z, a = Hash(y) * 360,
                s = 0.9 + Hash(x) * 0.35, k = math.floor(Hash(x + 1) * 3), n = 1, auto = "banc" }
        end
    end
end

-- ---------------------------------------------------------------------------
-- Creation / destruction selon la distance
-- ---------------------------------------------------------------------------
local function Resoudre(e)
    if e.pos ~= nil then return e.pos end
    local z = e.z
    if e.n == 1 then
        local zSol = SolAu(e.x, e.y, e.z)
        if not zSol then e.pos = false return false end
        z = zSol + (e.e or 0)
    end
    local v = Vector(e.x, e.y, z)
    if e.auto then
        -- decoration automatique : dehors, pres du sol attendu, place libre (sauf la gerbe
        -- qui entoure volontairement le lampadaire)
        if math.abs(z - (e.e or 0) - e.z) > 24 or not Dehors(v) or (e.auto == "banc" and not PlaceLibre(v, 8, 12)) then
            e.pos = false
            return false
        end
    end
    e.pos = v
    return v
end

local function Creer(e)
    local tProp = SunsetSaisons.Props[e.p]
    if not tProp then return end
    local v = Resoudre(e)
    if not v then return end
    local sModele, iSkin, sEffectif = SunsetSaisons:ModeleDeco(e.p, e.graine, e.k or 0)
    local tEff = SunsetSaisons.Props[sEffectif] or tProp
    local ent = ClientsideModel(sModele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return end
    local fEchelle = e.s or 1
    local vBase = v
    if tEff.flotte then vBase = v + Vector(0, 0, tEff.flotte * fEchelle) end
    ent:SetPos(vBase)
    ent:SetAngles(Angle(0, e.a or 0, 0))
    ent:SetSkin(iSkin)
    if fEchelle ~= 1 then ent:SetModelScale(fEchelle, 0) end
    -- infos pour les effets (halos, fantomes qui flottent) de cl_halloween.lua
    ent.AutomnProp = sEffectif
    ent.AutomnBase = vBase
    ent.AutomnYaw = e.a or 0
    ent.AutomnScale = fEchelle
    ent.AutomnPhase = Hash(e.graine or 0) * 6.28
    if tEff.nomme and tNoms[e.graine] then
        ent.AutomnNom, ent.AutomnEpi = tNoms[e.graine][1], tNoms[e.graine][2]
    end
    tModeles[e.cle] = ent
    if tProp.bruisse then
        tTas[e.cle] = { pos = v, r2 = (tProp.bruisse * fEchelle) ^ 2, prochain = 0 }
    end
end

function SunsetSaisons:ModelesClients()
    return tModeles
end

local function Visible()
    return SunsetSaisons.bActif and SunsetSaisons.CV.decors:GetBool()
end

-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : en arrivant en ville (teleporteur du spawn),
-- toutes les decorations a portee etaient creees dans la meme image : 147 ms (modeles clients,
-- chargement des modeles). Au plus MAX_CREATIONS par image ; s'il en reste, le passage reprend a
-- l'image suivante au lieu d'attendre la seconde suivante. Memes decorations aux memes places, elles
-- apparaissent sur quelques images. Les suppressions (decors hors de portee) ne sont pas limitees.
-- (2) capture joueur du 30/10 14h37 : 28 a 50 ms par image avec 3 creations (chaque decoration charge
-- son modele la 1re fois, 10 a 15 ms) et parfois deux passages dans la meme image (celui de la
-- seconde + la suite) : 1 creation par image au plus, tous passages confondus.
local MAX_CREATIONS = 1
local iCreations, bReste = 0, false
local iImageCreation = -1 -- image de la derniere creation
-- SUNSET PERF 22/12/2026 : [objet] = visible pendant cette periode ? Garde le temps d'un passage seulement (avant : periode
-- et saison relues pour chacune des centaines de decorations a portee, a chaque passage).
local tVisible = {}

local function Parcourir(tL, vEye, r2)
    for _, e in ipairs(tL) do
        if e.d ~= 1 then
            local d2 = (e.x - vEye.x) ^ 2 + (e.y - vEye.y) ^ 2
            local ent = tModeles[e.cle]
            local bVu = d2 < (e.loin and r2 * 4 or r2)
            if bVu and e.p == nil then
                bVu = false -- decor de poteau sans objet (GenererAuto) : jamais visible, comme PropVisible(nil)
            elseif bVu then
                bVu = tVisible[e.p]
                if bVu == nil then
                    bVu = SunsetSaisons:PropVisible(e.p)
                    tVisible[e.p] = bVu
                end
            end
            if bVu then
                if not IsValid(ent) and e.pos ~= false then
                    if iCreations < MAX_CREATIONS then
                        iCreations = iCreations + 1
                        tModeles[e.cle] = nil
                        Creer(e)
                    else
                        bReste = true
                    end
                end
            elseif ent then
                if IsValid(ent) then ent:Remove() end
                tModeles[e.cle] = nil
                tTas[e.cle] = nil
            end
        end
    end
end

local function Passage()
    if not IsValid(LocalPlayer()) then return end
    if not Visible() then
        if next(tModeles) then Vider() end
        return
    end
    if not tAuto then GenererAuto() end
    local vEye = EyePos()
    local r2 = C.Deco.Rayon * C.Deco.Rayon
    local iImage = FrameNumber()
    iCreations = (iImage == iImageCreation) and MAX_CREATIONS or 0 -- deja une creation dans cette image
    bReste = false
    table.Empty(tVisible)
    Parcourir(tListe, vEye, r2)
    Parcourir(tAuto, vEye, r2)
    if iCreations > 0 and iImage ~= iImageCreation then iImageCreation = iImage end
    if bReste then timer.Create("SunsetSaisons:DecoSuite", 0, 1, Passage) end
end

timer.Create("SunsetSaisons:Deco", 1, 0, Passage)

-- ---------------------------------------------------------------------------
-- Tas de feuilles qu'on traverse
-- ---------------------------------------------------------------------------
local tPas = C.Sons.Pas
-- SUNSET PERF 28/10/2026 : 99 Ko/s de dechets a la capture joueur du 28/10 : pour CHAQUE tas proche,
-- player.GetAll() (une table) et un GetPos() (un Vector) par joueur, 7 fois par seconde. Les
-- positions sont maintenant lues une seule fois par passage (a la 1re tas proche) et servent a
-- toutes les tas : memes valeurs (rien ne bouge pendant le passage), memes joueurs dans le meme
-- ordre (player.Iterator), memes effets dans le meme ordre. JaillirFeuilles ne modifie pas v.
local tJoueurs, tPositions = {}, {}
timer.Create("SunsetSaisons:Tas", 0.15, 0, function()
    if not next(tTas) or not Visible() then return end
    local vEye = EyePos()
    local t = CurTime()
    local fVol = math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1)
    local nJ
    for _, tT in pairs(tTas) do
        if t > tT.prochain and tT.pos:DistToSqr(vEye) < 1500 * 1500 then
            if not nJ then
                nJ = 0
                for _, ply in player.Iterator() do
                    nJ = nJ + 1
                    tJoueurs[nJ], tPositions[nJ] = ply, ply:GetPos()
                end
            end
            for i = 1, nJ do
                local ply, v = tJoueurs[i], tPositions[i]
                local dx, dy = v.x - tT.pos.x, v.y - tT.pos.y
                if dx * dx + dy * dy < tT.r2 and math.abs(v.z - tT.pos.z) < 40 and ply:GetVelocity():Length2DSqr() > 3600 then
                    tT.prochain = t + 0.35
                    SunsetSaisons:JaillirFeuilles(v, 8, 1)
                    if fVol > 0 then
                        sound.Play(tPas[math.random(#tPas)], v, 65, math.random(90, 110), 0.7 * fVol)
                    end
                    break
                end
            end
        end
    end
end)

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Deco", function()
    Vider()
    tAuto = nil
end)

-- automne <-> halloween, hiver <-> noel : on reconstruit (objets de la periode, citrouilles sculptees)
hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Deco", function()
    Vider()
    tAuto = nil
end)

cvars.AddChangeCallback("saisons_decors", function(_, _, sNew)
    if sNew == "0" then Vider() end
end, "SunsetSaisons:Deco")
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_feuilles.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : vent, arbres proches, feuilles qui tombent

    - Vent : calcule depuis CurTime (synchronise), donc identique chez tous les joueurs,
      avec des rafales regulieres (plus de feuilles, son de rafale, tourbillon au sol).
    - Les feuilles tombent des houppiers des arbres a feuilles caduques de la carte (positions
      dans cartes/<carte>.lua), seulement autour du joueur, en particules 3D qui tournoient puis
      se posent a plat quelques secondes. Plafond de particules selon l'option du joueur.
]]--

local C = SunsetSaisons.Config
local F = C.Feuilles

-- ---------------------------------------------------------------------------
-- Arbres de la carte (grille pour trouver vite les plus proches)
-- ---------------------------------------------------------------------------
local CELL = 1024
local tArbres, tGrille, bIndexe = {}, {}, false

local function Cle(ix, iy)
    return ix * 4096 + iy
end

local function Indexer()
    if bIndexe then return end
    bIndexe = true
    local tCarte = SunsetSaisons:Carte()
    if not tCarte or not tCarte.arbres then return end
    local a = tCarte.arbres
    for i = 1, #a - 3, 4 do
        tArbres[#tArbres + 1] = { pos = Vector(a[i], a[i + 1], a[i + 2]), type = a[i + 3], idx = #tArbres + 1 }
        local k = Cle(math.floor(a[i] / CELL) + 64, math.floor(a[i + 1] / CELL) + 64)
        tGrille[k] = tGrille[k] or {}
        table.insert(tGrille[k], #tArbres)
    end
end

function SunsetSaisons:Arbres()
    Indexer()
    return tArbres
end

function SunsetSaisons:TypeArbre(iType)
    local tCarte = self:Carte()
    return tCarte and tCarte.types_arbres and tCarte.types_arbres[iType]
end

-- Indices des arbres a moins de fRayon (plan horizontal) ; tOut est reutilise
function SunsetSaisons:ArbresProches(vPos, fRayon, tOut)
    Indexer()
    tOut = tOut or {}
    local n = 0
    local r2 = fRayon * fRayon
    local x0, x1 = math.floor((vPos.x - fRayon) / CELL) + 64, math.floor((vPos.x + fRayon) / CELL) + 64
    local y0, y1 = math.floor((vPos.y - fRayon) / CELL) + 64, math.floor((vPos.y + fRayon) / CELL) + 64
    for ix = x0, x1 do
        for iy = y0, y1 do
            local l = tGrille[Cle(ix, iy)]
            if l then
                for _, idx in ipairs(l) do
                    local p = tArbres[idx].pos
                    local dx, dy = p.x - vPos.x, p.y - vPos.y
                    if dx * dx + dy * dy < r2 and math.abs(p.z - vPos.z) < 2000 then
                        n = n + 1
                        tOut[n] = idx
                    end
                end
            end
        end
    end
    for i = n + 1, #tOut do tOut[i] = nil end
    return tOut, n
end

-- ---------------------------------------------------------------------------
-- Vent (deterministe : meme vent pour tout le monde)
-- ---------------------------------------------------------------------------
local function Hash(n)
    local x = math.sin(n * 127.1 + 311.7) * 43758.5453
    return x - math.floor(x)
end

function SunsetSaisons:Vent(t)
    t = t or CurTime()
    local V = C.Vent
    local fDir = math.rad(V.Direction + 55 * math.sin(t / 211) + 20 * math.sin(t / 47))
    local fBase = V.Vitesse * (0.8 + 0.25 * math.sin(t / 37) + 0.1 * math.sin(t / 11))
    local R = V.Rafale
    local k = math.floor(t / R.Periode)
    local t0 = k * R.Periode + Hash(k + 7) * (R.Periode - R.Duree)
    local fRafale = 0
    if Hash(k) < R.Chance and t >= t0 and t <= t0 + R.Duree then
        fRafale = math.sin((t - t0) / R.Duree * math.pi) ^ 2
    end
    local f = fBase * (1 + R.Force * fRafale)
    return Vector(math.cos(fDir) * f, math.sin(fDir) * f, 0), fRafale
end

-- ---------------------------------------------------------------------------
-- Dehors ? (ciel au-dessus de la camera, verifie toutes les 0,5 s)
-- ---------------------------------------------------------------------------
local bDehors, fProchainDehors = true, 0
local tTraceDehors = { mask = MASK_SOLID_BRUSHONLY }

function SunsetSaisons:Dehors()
    local t = CurTime()
    if t > fProchainDehors then
        fProchainDehors = t + 0.5
        local v = EyePos()
        tTraceDehors.start = v
        tTraceDehors.endpos = v + Vector(0, 0, 3000)
        local tr = util.TraceLine(tTraceDehors)
        bDehors = tr.HitSky or not tr.Hit
        -- lieux couverts qui ne sont pas des brushes de la map (ex. salles admin sous le terrain,
        -- opti_sunset_adminsys/client/cl_salles.lua) : pas de neige ni de feuilles dedans
        if bDehors and hook.Run("SunsetSaisons.Abrite", v) then bDehors = false end
    end
    return bDehors
end

-- ---------------------------------------------------------------------------
-- Particules
-- ---------------------------------------------------------------------------
local tMats = {}
for i = 1, 8 do tMats[i] = Material("sunseteasy_automn/feuilles/feuille" .. i) end

-- SUNSET PERF 29/10/2026 : lua refresh : on reprend l'etat de la version deja chargee (upvalues de son
-- Think) : les feuilles en vol gardent leur emetteur et suivent toujours le vent (vVent est mis a jour
-- sur place), la rafale en cours n'est pas rejouee, les accumulateurs continuent.
local tAncien = {}
do
    local tThink = hook.GetTable().Think
    local fn = tThink and tThink["SunsetSaisons:Feuilles"]
    for _ = 1, 2 do
        if not isfunction(fn) then break end
        local fMesure
        for i = 1, 255 do
            local sNom, v = debug.getupvalue(fn, i)
            if sNom == nil then break end
            tAncien[sNom] = v
            if sNom == "fn" and isfunction(v) then fMesure = v end
        end
        if tAncien.vVent ~= nil then break end
        tAncien, fn = {}, fMesure   -- enveloppe du profileur : on regarde la fonction mesuree
    end
end

local pEmitter = IsValid(tAncien.pEmitter) and tAncien.pEmitter or nil
local vVent, fRafale = isvector(tAncien.vVent) and tAncien.vVent or Vector(0, 0, 0), 0
local vZero, aZero = Vector(0, 0, 0), Angle(0, 0, 0)
local vVitesse, vOndule = Vector(0, 0, 0), Vector(0, 0, 0)

local function Emetteur()
    if not pEmitter then pEmitter = ParticleEmitter(EyePos(), true) end
    return pEmitter
end

local function Qualite()
    return SunsetSaisons.CV.feuilles:GetInt()
end

-- feuille posee : a plat, immobile, puis retrecit avant de disparaitre
local function Poser(p, vHit, vNormal)
    if p.pose then return end
    p.pose = true
    p:SetVelocity(vZero)
    p:SetGravity(vZero)
    p:SetAngleVelocity(aZero)
    local ang = vNormal:Angle()
    ang:RotateAroundAxis(vNormal, math.Rand(0, 360))
    p:SetAngles(ang)
    p:SetPos(vHit + vNormal * 0.4)
    p:SetCollide(false)
    p:SetDieTime(p:GetLifeTime() + F.AuSol * math.Rand(0.7, 1.3))
end

local function Penser(p)
    if p.pose then
        local fReste = p:GetDieTime() - p:GetLifeTime()
        if fReste < 1 then
            local s = p.taille * math.max(fReste, 0)
            p:SetStartSize(s)
            p:SetEndSize(s)
        end
        p:SetNextThink(CurTime() + 0.1)
        return
    end
    if not p.jet then
        local t = CurTime() * p.freq + p.phase
        -- SUNSET PERF 29/10/2026 : appele par le moteur pour chaque feuille en vol toutes les 0,12 s (jusqu'a
        -- 120 feuilles : ~1 000 appels/s, invisibles au profileur) : 3 Vector par appel -> 0. Meme somme en
        -- float que vVent * p.prise + Vector(...) (Mul puis Add du moteur), SetVelocity copie le vecteur.
        vVitesse:Set(vVent)
        vVitesse:Mul(p.prise)
        vOndule:SetUnpacked(math.cos(t) * p.amp, math.sin(t * 1.3) * p.amp, -p.chute + math.sin(t * 2.1) * 6)
        vVitesse:Add(vOndule)
        p:SetVelocity(vVitesse)
    end
    p:SetNextThink(CurTime() + 0.12)
end

local function NouvelleFeuille(vPos)
    local em = Emetteur()
    local p = em:Add(tMats[math.random(#tMats)], vPos)
    if not p then return nil end
    local s = math.Rand(F.Taille[1], F.Taille[2])
    p.taille = s
    p:SetStartSize(s)
    p:SetEndSize(s)
    p:SetStartAlpha(255)
    p:SetEndAlpha(255)
    p:SetDieTime(math.Rand(F.DureeVie[1], F.DureeVie[2]))
    p:SetAngles(AngleRand())
    p:SetAngleVelocity(Angle(math.Rand(-140, 140), math.Rand(-140, 140), math.Rand(-140, 140)))
    p:SetLighting(true)
    p:SetCollide(true)
    p:SetBounce(0)
    p:SetCollideCallback(Poser)
    p.phase = math.Rand(0, 6.28)
    p.freq = math.Rand(1.2, 2.2)
    p.amp = math.Rand(8, 22)
    p.prise = math.Rand(0.45, 0.9)
    p.chute = math.Rand(F.Chute[1], F.Chute[2])
    p:SetThinkFunction(Penser)
    p:SetNextThink(CurTime())
    return p
end

local function Plafond()
    local q = Qualite()
    return F.MaxParticules[q] or 0
end

local function PeutEmettre()
    return pEmitter == nil or pEmitter:GetNumActiveParticles() < Plafond()
end

-- Feuilles projetees (quelqu'un traverse un tas de feuilles)
function SunsetSaisons:JaillirFeuilles(vPos, n, fForce)
    if not self.bActif or Qualite() == 0 then return end
    fForce = fForce or 1
    for _ = 1, n do
        if not PeutEmettre() then return end
        local p = NouvelleFeuille(vPos + Vector(math.Rand(-12, 12), math.Rand(-12, 12), math.Rand(2, 8)))
        if not p then return end
        p.jet = true
        p:SetVelocity(Vector(math.Rand(-70, 70), math.Rand(-70, 70), math.Rand(90, 170)) * fForce)
        p:SetGravity(Vector(0, 0, -300))
        p:SetAirResistance(25)
        p:SetDieTime(math.Rand(5, 8))
    end
end

-- ---------------------------------------------------------------------------
-- Emission depuis les arbres
-- ---------------------------------------------------------------------------
local tProches = istable(tAncien.tProches) and tAncien.tProches or {}
local fProchainScan = isnumber(tAncien.fProchainScan) and tAncien.fProchainScan or 0
if next(tProches) ~= nil then Indexer() end   -- indices repris : tArbres doit etre rempli avant le prochain Think
local tAccu = istable(tAncien.tAccu) and tAncien.tAccu or {}
local bRafaleEnCours = tAncien.bRafaleEnCours == true
local tTraceSol = { mask = MASK_SOLID_BRUSHONLY }

local function Tourbillon()
    -- rafale : des feuilles balayees au ras du sol, en amont du joueur
    if not SunsetSaisons:Dehors() or #tProches == 0 then return end
    local vEye = EyePos()
    local vDir = vVent:GetNormalized()
    local vCote = Vector(-vDir.y, vDir.x, 0)
    local n = Qualite() == 2 and 22 or 10
    for _ = 1, n do
        if not PeutEmettre() then return end
        local vP = vEye - vDir * math.Rand(150, 520) + vCote * math.Rand(-320, 320)
        tTraceSol.start = vP + Vector(0, 0, 60)
        tTraceSol.endpos = vP - Vector(0, 0, 300)
        local tr = util.TraceLine(tTraceSol)
        if tr.Hit and not tr.StartSolid then
            local p = NouvelleFeuille(tr.HitPos + Vector(0, 0, math.Rand(4, 36)))
            if p then
                p.prise = math.Rand(1.2, 1.8)
                p.chute = math.Rand(4, 12)
                p:SetDieTime(math.Rand(6, 10))
            end
        end
    end
end

hook.Add("Think", "SunsetSaisons:Feuilles", function()
    if not SunsetSaisons.bAutomne then return end
    -- SUNSET PERF 29/10/2026 : capture du 28/10 : 31 Ko/s. vVent garde le meme objet (lu par Penser et par les
    -- feuilles d'avant un lua refresh), l'oeil est lu une fois par image (2 EyePos -> 1)
    local vNouveau
    vNouveau, fRafale = SunsetSaisons:Vent()
    vVent:Set(vNouveau)
    local vEye = EyePos()
    if pEmitter then pEmitter:SetPos(vEye) end

    -- debut de rafale : son + tourbillon (une fois par rafale)
    if fRafale > 0.35 and not bRafaleEnCours then
        bRafaleEnCours = true
        hook.Run("SunsetSaisons.Rafale", vVent)
        if Qualite() > 0 then Tourbillon() end
    elseif fRafale < 0.1 then
        bRafaleEnCours = false
    end

    local q = Qualite()
    if q == 0 then return end
    local t = CurTime()
    if t > fProchainScan then
        fProchainScan = t + 0.5
        SunsetSaisons:ArbresProches(vEye, F.Rayon, tProches)
    end
    if #tProches == 0 or not PeutEmettre() then return end

    local dt = FrameTime()
    local fMult = (1 + fRafale * 2.5) * (q == 2 and 1 or 0.45)
    local vFwd = EyeVector()
    for _, idx in ipairs(tProches) do
        local tA = tArbres[idx]
        local tT = SunsetSaisons:TypeArbre(tA.type)
        if tT then
            local a = (tAccu[idx] or math.random()) + tT.chute * dt * fMult
            if a >= 1 then
                a = a - 1
                -- seulement les arbres dans le champ de vision (ou tout pres)
                local vTo = tA.pos - vEye
                local fDist = vTo:Length()
                if fDist < 700 or vTo:Dot(vFwd) > fDist * 0.2 then
                    local h = tT.houppier
                    local r = h[3] * math.sqrt(math.random()) * 0.9
                    local th = math.random() * 6.2832
                    NouvelleFeuille(tA.pos + Vector(math.cos(th) * r, math.sin(th) * r, math.Rand(h[1], h[2])))
                    if not PeutEmettre() then tAccu[idx] = a return end
                end
            end
            tAccu[idx] = a
        end
    end
end)

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Feuilles", function()
    if not SunsetSaisons.bAutomne and pEmitter then
        pEmitter:Finish()
        pEmitter = nil
    end
end)

hook.Add("ShutDown", "SunsetSaisons:Feuilles", function()
    if pEmitter then pEmitter:Finish() pEmitter = nil end
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_feux_formes.lua",[=[
-- GENERE par _sources/sunseteasy_hiver/build_formes.py : ne pas modifier a la main.
-- Formes des feux d'artifice : { { r, g, b, points x1, y1, x2, y2... de -100 a 100 } } par couche de couleur.
SunsetSaisons.FormesFeu = {
    pere_noel = {
        { 255, 60, 60, -25, 80, -20, 79, -16, 78, -12, 77, -7, 76, -2, 75, 2, 74, 6, 73, 11, 72, 16, 71, 20, 70, 22, 66, 25, 62, 27, 58, 29, 53, 32, 49, 34, 45, 36, 40, 38, 36, 41, 32, 43, 28, 40, 25, 35, 25, 30, 25, 26, 25, 22, 25, 17, 25, 12, 25, 8, 25, 3, 25, -1, 25, -6, 25, -10, 25, -14, 25, -19, 25, -24, 25, -28, 25, -32, 25, -37, 25, -42, 25, -46, 26, -48, 30, -51, 34, -54, 38, -56, 42, -59, 46, -62, 50, -64, 54, -61, 58, -57, 60, -53, 62, -49, 65, -45, 68, -41, 70, -37, 72, -33, 75, -29, 78 },
        { 255, 255, 255, -69, 62, -65, 62, -62, 60, -58, 57, -57, 53, -58, 49, -60, 45, -63, 43, -67, 42, -71, 43, -74, 45, -76, 49, -77, 53, -76, 57, -72, 60 },
        { 255, 255, 255, -46, 30, -42, 30, -38, 30, -34, 30, -30, 30, -26, 30, -22, 30, -18, 30, -14, 30, -10, 30, -6, 30, -2, 30, 2, 30, 6, 30, 10, 30, 14, 30, 18, 30, 22, 30, 26, 30, 30, 30, 34, 30, 38, 30, 42, 30, 46, 30, 50, 28, 52, 24, 52, 20, 52, 16, 50, 13, 46, 12, 42, 11, 38, 11, 34, 11, 30, 11, 26, 11, 22, 11, 18, 11, 14, 11, 10, 11, 6, 11, 2, 11, -2, 11, -6, 11, -10, 11, -14, 11, -18, 11, -22, 11, -26, 11, -30, 11, -34, 11, -38, 11, -42, 11, -46, 11, -50, 13, -52, 16, -52, 20, -52, 24, -50, 28 },
        { 255, 170, 130, -5, 15, -1, 15, 3, 15, 7, 14, 11, 14, 15, 12, 19, 11, 23, 9, 26, 7, 30, 4, 32, 2, 34, -2, 36, -6, 37, -10, 38, -14, 37, -18, 36, -22, 34, -25, 30, -28, 27, -31, 24, -34, 20, -36, 16, -37, 12, -38, 8, -39, 4, -40, 0, -40, -4, -40, -8, -40, -12, -38, -16, -38, -20, -36, -23, -34, -26, -32, -30, -29, -32, -26, -34, -23, -36, -19, -38, -15, -38, -11, -36, -7, -35, -3, -33, 0, -30, 4, -27, 6, -24, 8, -20, 10, -16, 12, -12, 14 },
        { 120, 180, 255, -16, -1, -14, -1, -13, -2, -12, -3, -11, -4, -10, -6, -11, -8, -12, -9, -13, -10, -14, -10, -16, -10, -18, -10, -18, -8, -20, -6, -20, -5, -18, -3, 10, -5, 10, -6, 11, -8, 12, -10, 14, -10, 15, -10, 16, -10, 18, -10, 18, -8, 20, -6, 20, -5, 18, -3, 17, -2, 16, -1, 14, -1, 12, -2 },
        { 255, 60, 60, -2, -14, 0, -14, 2, -14, 4, -16, 6, -17, 6, -19, 6, -21, 6, -23, 4, -25, 3, -26, 1, -26, -1, -26, -3, -26, -4, -25, -6, -23, -6, -21, -6, -19, -6, -17, -4, -16 },
        { 255, 255, 255, -48, -20, -47, -25, -47, -29, -46, -34, -46, -38, -46, -42, -45, -47, -45, -52, -44, -56, -40, -58, -36, -61, -32, -64, -28, -66, -24, -69, -20, -72, -16, -74, -12, -77, -8, -80, -5, -82, -1, -85, 3, -84, 8, -81, 11, -78, 15, -76, 19, -73, 23, -70, 26, -68, 30, -65, 34, -62, 38, -60, 42, -57, 45, -54, 46, -49, 46, -44, 46, -40, 46, -36, 46, -31, 47, -26, 48, -22, 43, -23, 38, -25, 34, -26, 30, -29, 25, -31, 21, -32, 16, -32, 12, -33, 8, -34, 3, -34, -2, -34, -6, -34, -10, -33, -15, -32, -20, -32, -24, -32, -28, -30, -33, -27, -38, -25, -42, -23 },
    },
    bonhomme = {
        { 255, 255, 255, -4, -12, 0, -12, 5, -12, 10, -13, 14, -14, 18, -17, 22, -20, 25, -23, 29, -25, 32, -30, 34, -34, 36, -38, 37, -42, 38, -47, 38, -52, 38, -56, 36, -60, 35, -65, 32, -69, 30, -73, 27, -76, 24, -80, 20, -82, 16, -84, 11, -86, 6, -88, 2, -88, -2, -88, -7, -88, -12, -86, -16, -84, -20, -82, -24, -80, -27, -76, -30, -72, -33, -69, -35, -64, -36, -60, -38, -56, -38, -51, -38, -46, -37, -42, -36, -38, -34, -33, -32, -29, -28, -25, -26, -22, -22, -19, -18, -16, -14, -14, -9, -13 },
        { 255, 255, 255, -4, 33, 1, 33, 6, 32, 10, 31, 14, 29, 18, 26, 22, 23, 24, 19, 26, 14, 27, 10, 28, 6, 27, 1, 26, -3, 25, -8, 22, -12, 19, -15, 16, -18, 12, -20, 7, -22, 2, -23, -2, -23, -6, -22, -11, -20, -16, -18, -19, -16, -22, -12, -24, -8, -26, -3, -28, 1, -28, 6, -28, 10, -26, 14, -24, 18, -22, 22, -18, 26, -14, 28, -10, 31 },
        { 255, 255, 255, -3, 68, 1, 68, 5, 68, 9, 66, 12, 64, 16, 62, 18, 58, 20, 54, 20, 50, 21, 46, 20, 43, 19, 38, 17, 35, 14, 32, 10, 30, 7, 28, 3, 27, -1, 26, -5, 27, -9, 28, -12, 30, -16, 34, -18, 37, -20, 40, -20, 44, -21, 48, -20, 52, -19, 56, -17, 60, -14, 63, -10, 66, -7, 68 },
        { 120, 180, 255, -16, 96, -12, 96, -8, 96, -4, 96, 0, 96, 4, 96, 8, 96, 12, 96, 16, 96, 16, 92, 16, 88, 16, 84, 16, 80, 16, 76, 20, 75, 24, 75, 25, 71, 21, 70, 17, 70, 13, 70, 9, 70, 5, 70, 1, 70, -3, 70, -7, 70, -11, 70, -15, 70, -19, 70, -23, 70, -25, 74, -21, 75, -17, 75, -16, 79, -16, 83, -16, 87, -16, 91 },
        { 255, 130, 40, 2, 50, 2, 48, 2, 46, 2, 44, 2, 42, 2, 40, 4, 40, 6, 40, 8, 41, 10, 41, 12, 42, 14, 42, 16, 42, 18, 42, 20, 43, 23, 43, 25, 43, 26, 43, 28, 43, 28, 45, 30, 45, 32, 44, 34, 44, 36, 44, 26, 45, 25, 46, 23, 46, 20, 46, 18, 47, 16, 48, 14, 48, 12, 48, 10, 48, 8, 48, 6, 49, 4, 50 },
        { 255, 60, 60, -20, 29, -17, 29, -14, 29, -10, 29, -6, 29, -3, 29, 0, 29, 4, 29, 8, 29, 11, 29, 14, 29, 18, 29, 22, 28, 23, 24, 20, 22, 17, 21, 14, 21, 10, 21, 6, 21, 3, 21, 0, 21, -4, 21, -8, 21, -11, 21, -14, 21, -18, 21, -22, 22, -22, 26 },
        { 120, 180, 255, -8, 57, -7, 57, -6, 56, -4, 54, -4, 53, -6, 52, -8, 51, -9, 52, -10, 53, -10, 54, 4, 54, 4, 53, 6, 52, 8, 51, 9, 52, 10, 53, 10, 54, 10, 56, 8, 57, 6, 57, 1, 8, 0, 8, -2, 7, -3, 6, -3, 4, -2, 3, 0, 2, 1, 2, 2, 4, 3, 6, 1, -10, 0, -10, -2, -10, -3, -12, -3, -14, -2, -14, 0, -16, 1, -15, 2, -14, 3, -12 },
    },
    sapin = {
        { 70, 235, 110, 0, 80, -3, 76, -6, 72, -9, 68, -12, 64, -15, 60, -18, 56, -22, 52, -24, 48, -28, 44, -30, 40, -30, 35, -26, 35, -20, 35, -20, 30, -23, 26, -26, 22, -29, 18, -32, 14, -35, 10, -38, 6, -41, 2, -44, -2, -47, -6, -50, -10, -45, -12, -40, -12, -36, -12, -30, -12, -26, -12, -28, -18, -32, -22, -35, -25, -38, -30, -42, -34, -45, -38, -48, -42, -52, -46, -55, -50, -58, -54, -62, -58, -64, -62, -68, -66, -63, -68, -58, -68, -53, -68, -48, -68, -43, -68, -38, -68, -33, -68, -28, -68, -23, -68, -18, -68, -13, -68, -8, -68, -3, -68, 2, -68, 7, -68, 12, -68, 17, -68, 22, -68, 27, -68, 32, -68, 37, -68, 42, -68, 47, -68, 52, -68, 57, -68, 62, -68, 67, -68, 66, -62, 62, -58, 60, -54, 56, -50, 53, -46, 50, -42, 46, -38, 43, -34, 40, -30, 36, -26, 33, -23, 30, -18, 26, -14, 32, -12, 36, -12, 42, -12, 46, -12, 50, -8, 46, -4, 44, 0, 40, 4, 37, 8, 34, 12, 31, 16, 28, 20, 25, 24, 22, 28, 18, 32, 23, 35, 27, 35, 32, 35, 31, 40, 28, 44, 25, 48, 22, 52, 18, 56, 16, 60, 12, 64, 10, 68, 6, 72, 3, 76, 52, -12 },
        { 255, 130, 40, -11, -68, -8, -68, -4, -68, 0, -68, 3, -68, 6, -68, 10, -68, 11, -71, 11, -74, 11, -78, 11, -82, 11, -85, 11, -88, 8, -90, 4, -90, 0, -90, -3, -90, -6, -90, -10, -90, -11, -86, -11, -83, -11, -80, -11, -76, -11, -72 },
        { 255, 205, 80, 0, 98, 0, 96, -2, 94, -2, 92, -4, 89, -4, 86, -7, 86, -10, 86, -12, 86, -14, 86, -17, 86, -14, 84, -12, 82, -10, 80, -8, 79, -8, 76, -8, 74, -9, 72, -10, 69, -8, 68, -6, 69, -4, 70, -2, 72, 1, 72, 3, 70, 6, 70, 8, 68, 9, 70, 8, 72, 8, 75, 7, 78, 8, 80, 10, 81, 12, 82, 14, 84, 13, 86, 10, 86, 8, 86, 6, 86, 3, 88, 3, 90, 2, 92, 16, 86, 10, 68, -10, 66 },
        { 255, 60, 60, -16, 16, -14, 16, -13, 16, -12, 14, -11, 13, -11, 12, -12, 10, -14, 9, -15, 8, -16, 9, -18, 10, -18, 12, -19, 13, -18, 14, 16, -1, 16, -3, 16, -4, 18, -6, 20, -6, 21, -6, 23, -6, 24, -4, 24, -2, 24, -1, 23, 0, 21, 1, 20, 2, 18, 1, 24, -41, 25, -41, 27, -42, 28, -43, 29, -44, 29, -46, 28, -48, 26, -48, 25, -49, 24, -48, 22, -48, 22, -46, 21, -44, 22, -43, -21, -41, -21, -40, -22, -38, -23, -37, -24, -36, -26, -36, -28, -37, -28, -38, -29, -40, -28, -42, -28, -43, -26, -44, -24, -44, -23, -44 },
    },
    etoile = {
        { 255, 205, 80, 0, 85, -2, 80, 2, 78, 4, 74, 6, 69, 7, 64, 8, 60, 10, 56, 12, 51, 13, 46, 15, 42, 16, 38, 18, 33, 20, 28, 21, 24, 25, 24, 30, 24, 34, 24, 39, 24, 44, 24, 48, 24, 52, 24, 57, 24, 62, 24, 66, 23, 70, 23, 75, 23, 80, 23, 84, 23, 80, 18, 76, 16, 72, 13, 68, 10, 64, 8, 61, 4, 57, 2, 54, -1, 50, -4, 46, -6, 42, -10, 38, -12, 35, -15, 35, -20, 36, -24, 38, -28, 39, -33, 40, -38, 42, -42, 43, -46, 44, -51, 46, -56, 47, -60, 48, -64, 50, -69, 51, -74, 46, -74, 43, -70, 39, -68, 35, -66, 32, -62, 27, -60, 24, -58, 20, -54, 16, -52, 12, -50, 8, -46, 4, -44, 0, -42, -4, -44, -8, -46, -12, -49, -16, -52, -20, -54, -23, -57, -27, -60, -31, -62, -35, -64, -38, -68, -43, -70, -46, -72, -51, -72, -52, -76, -50, -68, -48, -63, -48, -58, -46, -54, -44, -50, -43, -45, -42, -40, -40, -36, -39, -32, -38, -27, -36, -23, -35, -18, -37, -14, -41, -11, -44, -8, -48, -6, -52, -2, -56, 0, -60, 3, -63, 6, -67, 8, -70, 12, -74, 14, -78, 17, -82, 20, -85, 23, -78, 23, -74, 23, -69, 23, -64, 23, -60, 24, -56, 24, -51, 24, -46, 24, -42, 24, -38, 24, -33, 24, -28, 24, -24, 24, -20, 27, -19, 32, -18, 36, -16, 40, -14, 45, -12, 50, -11, 54, -10, 58, -8, 63, -6, 68, -4, 72 },
    },
    coeur = {
        { 255, 60, 60, -45, 59, -40, 59, -36, 58, -32, 58, -27, 56, -22, 55, -18, 52, -15, 50, -12, 46, -8, 43, -6, 39, -4, 34, -2, 30, 2, 32, 4, 36, 6, 40, 10, 44, 12, 48, 16, 50, 20, 54, 24, 56, 28, 57, 33, 58, 38, 59, 42, 59, 46, 58, 51, 58, 56, 56, 60, 54, 64, 52, 68, 48, 71, 45, 74, 42, 76, 38, 78, 34, 80, 29, 82, 24, 82, 20, 82, 16, 82, 11, 80, 6, 79, 2, 76, -2, 74, -6, 72, -10, 69, -14, 66, -18, 63, -21, 60, -25, 56, -27, 53, -30, 50, -34, 46, -36, 42, -40, 40, -43, 36, -46, 32, -49, 29, -52, 25, -55, 22, -58, 18, -61, 16, -64, 12, -68, 9, -71, 6, -75, 4, -79, 2, -84, -2, -84, -4, -79, -7, -75, -10, -71, -12, -68, -16, -64, -19, -61, -22, -58, -26, -55, -30, -52, -33, -49, -36, -46, -40, -43, -43, -40, -46, -36, -50, -34, -54, -30, -57, -27, -60, -25, -64, -21, -66, -18, -70, -14, -72, -10, -75, -6, -77, -2, -80, 2, -80, 6, -82, 11, -82, 16, -82, 20, -82, 24, -81, 29, -80, 34, -77, 38, -74, 42, -72, 45, -68, 48, -65, 52, -61, 54, -56, 56, -52, 58, 0, -88 },
    },
    cadeau = {
        { 255, 60, 60, -60, 30, -55, 30, -50, 30, -45, 30, -40, 30, -35, 30, -30, 30, -25, 30, -20, 30, -15, 30, -10, 30, -5, 30, 0, 30, 5, 30, 10, 30, 15, 30, 20, 30, 25, 30, 30, 30, 35, 30, 40, 30, 45, 30, 50, 30, 55, 30, 60, 30, 60, 25, 60, 20, 60, 15, 60, 10, 60, 5, 60, 0, 60, -5, 60, -10, 60, -15, 60, -20, 60, -25, 60, -30, 60, -35, 60, -40, 60, -45, 60, -50, 60, -55, 60, -60, 60, -65, 60, -70, 55, -70, 50, -70, 45, -70, 40, -70, 35, -70, 30, -70, 25, -70, 20, -70, 15, -70, 10, -70, 5, -70, 0, -70, -5, -70, -10, -70, -15, -70, -20, -70, -25, -70, -30, -70, -35, -70, -40, -70, -45, -70, -50, -70, -55, -70, -60, -70, -60, -65, -60, -60, -60, -55, -60, -50, -60, -45, -60, -40, -60, -35, -60, -30, -60, -25, -60, -20, -60, -15, -60, -10, -60, -5, -60, 0, -60, 5, -60, 10, -60, 15, -60, 20, -60, 25 },
        { 255, 205, 80, -9, 30, -6, 30, -2, 30, 1, 30, 5, 30, 8, 30, 9, 26, 9, 23, 9, 20, 9, 16, 9, 12, 9, 9, 9, 6, 9, 2, 9, -1, 9, -5, 9, -8, 9, -12, 9, -16, 9, -19, 9, -23, 9, -26, 9, -30, 9, -33, 9, -36, 9, -40, 9, -44, 9, -47, 9, -50, 9, -54, 9, -58, 9, -61, 9, -64, 9, -68, 6, -70, 2, -70, -1, -70, -4, -70, -8, -70, -9, -66, -9, -63, -9, -60, -9, -56, -9, -52, -9, -49, -9, -46, -9, -42, -9, -38, -9, -35, -9, -32, -9, -28, -9, -25, -9, -21, -9, -18, -9, -14, -9, -10, -9, -7, -9, -3, -9, 0, -9, 4, -9, 7, -9, 10, -9, 14, -9, 18, -9, 21, -9, 24 },
        { 255, 205, 80, -60, -8, -56, -8, -53, -8, -50, -8, -46, -8, -43, -8, -39, -8, -36, -8, -32, -8, -28, -8, -25, -8, -22, -8, -18, -8, -14, -8, -11, -8, -8, -8, -4, -8, 0, -8, 3, -8, 6, -8, 10, -8, 14, -8, 17, -8, 20, -8, 24, -8, 27, -8, 31, -8, 34, -8, 38, -8, 42, -8, 45, -8, 48, -8, 52, -8, 56, -8, 59, -8, 60, -11, 60, -14, 60, -18, 60, -22, 60, -25, 56, -25, 53, -25, 50, -25, 46, -25, 42, -25, 39, -25, 36, -25, 32, -25, 28, -25, 25, -25, 22, -25, 18, -25, 14, -25, 11, -25, 8, -25, 4, -25, 0, -25, -3, -25, -6, -25, -10, -25, -14, -25, -17, -25, -20, -25, -24, -25, -28, -25, -31, -25, -34, -25, -38, -25, -42, -25, -45, -25, -48, -25, -52, -25, -56, -25, -59, -25, -60, -22, -60, -18, -60, -14, -60, -11 },
        { 255, 205, 80, -24, 60, -20, 60, -18, 60, -14, 60, -12, 58, -8, 58, -6, 56, -4, 54, -2, 51, 1, 51, 0, 48, 0, 43, 1, 40, -2, 39, -4, 36, -6, 34, -9, 32, -12, 32, -15, 30, -18, 30, -21, 30, -24, 30, -27, 31, -30, 32, -33, 34, -36, 36, -38, 38, -39, 41, -40, 44, -40, 47, -39, 50, -37, 52, -35, 55, -32, 56, -29, 58, 3, 54, 6, 56, 8, 58, 12, 58, 14, 60, 18, 60, 20, 60, 24, 60, 26, 59, 30, 58, 32, 56, 35, 54, 38, 52, 39, 50, 40, 46, 40, 44, 39, 40, 38, 38, 35, 36, 32, 34, 30, 32, 26, 31, 24, 30, 20, 30, 18, 30, 14, 30, 12, 32, 8, 32, 6, 34, 3, 36 },
    },
    easyrp = {
        { 255, 205, 80, -91, 14, -88, 14, -86, 14, -84, 14, -81, 14, -78, 14, -76, 14, -74, 14, -71, 14, -68, 14, -66, 14, -66, 8, -68, 8, -71, 8, -74, 8, -76, 8, -78, 8, -81, 8, -81, 2, -78, 2, -76, 2, -74, 2, -71, 2, -68, 2, -66, 2, -66, 0, -66, -3, -68, -4, -70, -4, -73, -4, -76, -4, -78, -4, -80, -4, -80, -11, -78, -11, -76, -11, -73, -11, -70, -11, -68, -11, -66, -11, -60, -11, -59, -8, -57, -7, -54, -6, -52, -5, -52, -2, -50, 0, -49, -4, -46, -4, -44, -3, -43, -1, -43, -8, -45, -8, -48, -8, -50, -10, -51, -12, -46, -14, -44, -12, -44, -16, -45, -18, -48, -18, -51, -18, -54, -18, -56, -18, -58, -16, -64, -18, -66, -18, -69, -18, -72, -18, -74, -18, -76, -18, -79, -18, -82, -18, -84, -18, -86, -18, -89, -18, -59, -1, -58, 2, -56, 4, -54, 5, -52, 6, -50, 6, -47, 6, -44, 6, -42, 6, -40, 6, -37, 4, -35, 2, -34, -1, -34, -3, -34, -6, -34, -8, -34, -11, -34, -14, -34, -16, -36, -18, -38, -18, -40, -18, -30, -13, -28, -12, -28, -16, -26, -17, -24, -18, -21, -18, -18, -18, -16, -18, -14, -18, -10, -18, -8, -16, -6, -14, -5, -12, -5, -9, -6, -6, -9, -4, -12, -3, -14, -3, -14, 0, -16, 1, -20, 1, -21, -1, -18, -2, -20, -8, -22, -8, -24, -8, -26, -6, -28, -3, -29, -1, -28, 2, -27, 4, -24, 5, -21, 6, -18, 6, -16, 6, -14, 6, -11, 6, -8, 4, -7, 2, -10, 0, -2, 2, -2, 4, 0, 6, 2, 6, 5, 6, 7, 4, 8, 2, 8, -1, 10, -4, 10, -6, 12, -7, 11, -9, 14, -4, 14, -1, 15, 2, 16, 5, 18, 6, 21, 6, 24, 6, 24, 2, 23, 0, 22, -3, 20, -6, 20, -8, 18, -11, 18, -14, 16, -16, 16, -20, 14, -22, 13, -25, 11, -26, 8, -27, 6, -27, 3, -27, -1, -27, -2, -24, 4, -22, 6, -20, 6, -17, 6, -14, 4, -12, 3, -10, 2, -7, 1, -4, 0, -1, -14, -10, -14, -13, -17, -9, -21, -11, -19, -14, -55, -2, 28, -2, 28, 0, 28, 3, 28, 6, 28, 8, 28, 10, 28, 13, 30, 14, 33, 14, 36, 14, 38, 14, 40, 14, 43, 14, 46, 14, 48, 14, 51, 14, 54, 13, 56, 11, 58, 8, 58, 4, 56, 1, 55, -1, 53, -2, 52, -4, 54, -6, 55, -8, 56, -10, 58, -14, 60, -16, 58, -18, 55, -18, 52, -18, 50, -18, 48, -16, 47, -14, 46, -11, 44, -8, 42, -6, 40, -4, 40, 1, 42, 1, 44, 2, 47, 2, 48, 6, 46, 8, 43, 8, 40, 8, 28, -4, 28, -7, 28, -10, 28, -12, 28, -14, 28, -17, 31, -18, 34, -18, 36, -18, 64, -18, 67, -18, 70, -18, 72, -18, 74, -6, 77, -6, 80, -6, 82, -6, 84, -5, 87, -4, 89, -2, 90, 0, 92, 2, 92, 4, 92, 8, 90, 10, 89, 12, 87, 14, 84, 14, 82, 14, 79, 14, 76, 14, 74, 14, 72, 14, 69, 14, 66, 14, 74, 8, 77, 8, 80, 8, 82, 6, 82, 4, 80, 2, 77, 0, 74, 0 },
    },
    sunset = {
        { 255, 130, 40, -82, 14, -79, 14, -76, 14, -74, 13, -70, 12, -68, 10, -67, 8, -66, 6, -70, 5, -73, 5, -75, 6, -77, 8, -80, 8, -82, 8, -82, 5, -80, 4, -77, 3, -74, 2, -72, 2, -70, 0, -68, -1, -66, -3, -66, -6, -66, -8, -66, -11, -68, -13, -70, -14, -72, -16, -75, -16, -78, -16, -80, -16, -84, -16, -86, -15, -88, -14, -90, -12, -91, -9, -91, -6, -86, -6, -84, -6, -82, -8, -81, -10, -78, -11, -76, -11, -74, -9, -74, -6, -78, -4, -80, -4, -83, -3, -86, -2, -88, 0, -90, 2, -90, 4, -90, 6, -90, 9, -88, 11, -86, 12, -60, 12, -60, 10, -60, 8, -60, 5, -60, 2, -60, 0, -60, -2, -60, -5, -60, -8, -59, -11, -58, -13, -56, -14, -52, -16, -50, -16, -48, -16, -45, -16, -42, -16, -39, -16, -37, -14, -35, -12, -34, -9, -33, -6, -26, -6, -26, -4, -26, -1, -26, 1, -26, 4, -26, 6, -26, 8, -26, 11, -25, 13, -22, 13, -20, 13, -18, 12, -16, 10, -14, 8, -13, 6, -12, 3, -10, 1, -8, -1, -7, 0, -7, 3, -7, 6, -7, 8, -7, 10, -7, 13, -4, 13, -2, 13, 0, 13, 8, 9, 10, 11, 12, 12, 14, 13, 17, 14, 20, 14, 22, 14, 25, 13, 27, 12, 29, 10, 30, 8, 31, 6, 27, 5, 25, 5, 23, 6, 20, 8, 18, 8, 16, 8, 16, 5, 18, 4, 20, 3, 23, 2, 25, 2, 28, 0, 30, -1, 32, -3, 32, -6, 32, -8, 31, -11, 30, -13, 27, -14, 25, -16, 23, -16, 20, -16, 18, -16, 14, -16, 11, -15, 9, -14, 8, -12, 6, -9, 6, -6, 11, -6, 14, -6, 15, -8, 16, -10, 19, -11, 22, -11, 24, -9, 23, -6, 20, -4, 18, -4, 14, -3, 12, -2, 10, 0, 8, 2, 7, 4, 7, 6, 1, -16, -2, -16, -4, -16, -6, -16, -8, -14, -10, -12, -12, -10, -13, -8, -14, -5, -16, -3, -26, -9, -26, -12, -26, -14, -25, -16, -22, -16, -20, -16, -42, -8, -42, -5, -42, -2, -42, 0, -42, 2, -42, 5, -42, 8, -42, 10, -42, 12, -39, 13, -36, 13, -34, 13, -52, 13, -54, 13, -57, 13, -52, -6, -50, -9, -44, -10, 37, -16, 40, -16, 42, -16, 44, -16, 47, -16, 50, -16, 52, -16, 54, -16, 57, -16, 60, -16, 60, -10, 57, -10, 54, -10, 52, -10, 50, -10, 47, -10, 47, -3, 50, -3, 52, -3, 54, -3, 57, -3, 60, -3, 60, 3, 57, 3, 54, 3, 52, 3, 50, 3, 47, 3, 47, 6, 50, 6, 52, 6, 54, 6, 57, 6, 60, 6, 61, 8, 61, 11, 60, 13, 57, 13, 54, 13, 52, 13, 50, 13, 47, 13, 44, 13, 42, 13, 40, 13, 37, 13, 64, 13, 67, 13, 70, 13, 72, 13, 74, 13, 77, 13, 80, 13, 82, 13, 84, 13, 87, 13, 90, 13, 90, 6, 87, 6, 84, 6, 82, 5, 82, 2, 82, 0, 82, -2, 82, -5, 82, -8, 82, -10, 82, -12, 82, -15, 80, -16, 78, -16, 75, -16, 74, -14, 74, -12, 74, -9, 74, -6, 74, -4, 74, -1, 74, 1, 74, 4, 74, 6, 71, 6, 68, 6, 66, 6 },
    },
    an2027 = {
        { 255, 255, 255, -72, 22, -69, 22, -66, 22, -62, 22, -58, 21, -54, 19, -52, 16, -50, 14, -49, 6, -50, 2, -52, 0, -54, -3, -57, -6, -60, -8, -63, -10, -66, -12, -66, -16, -62, -16, -59, -16, -56, -16, -52, -16, -48, -16, -41, -14, -42, -11, -42, -8, -42, 3, -42, 7, -40, 11, -39, 14, -37, 18, -34, 20, -30, 22, -26, 22, -22, 22, -19, 22, -15, 22, -12, 20, -9, 18, -6, 14, -5, 11, -4, 8, -4, 4, 3, 8, 3, 11, 4, 14, 6, 18, 10, 20, 13, 22, 18, 22, 21, 22, 25, 22, 28, 22, 32, 21, 36, 19, 38, 16, 40, 14, 48, 14, 48, 17, 48, 20, 52, 22, 55, 22, 58, 22, 62, 22, 66, 22, 69, 22, 72, 22, 76, 22, 80, 22, 83, 22, 86, 22, 86, 13, 84, 10, 82, 8, 80, 4, 78, 2, 76, -2, 74, -6, 72, -9, 72, -12, 70, -16, 70, -20, 70, -23, 69, -26, 66, -26, 62, -26, 58, -26, 56, -24, 57, -20, 58, -16, 59, -13, 60, -10, 62, -6, 63, -2, 65, 1, 67, 4, 69, 7, 72, 10, 68, 11, 64, 11, 61, 11, 58, 11, 54, 11, 50, 11, 41, 6, 40, 2, 38, 0, 36, -3, 33, -6, 30, -8, 27, -10, 24, -12, 24, -16, 27, -16, 31, -16, 34, -16, 38, -16, 42, -16, 42, -26, 38, -26, 34, -26, 31, -26, 27, -26, 24, -26, 20, -26, 17, -26, 14, -26, 10, -26, 6, -26, 3, -26, 2, -23, 4, -19, 6, -16, 8, -12, 11, -10, 14, -7, 17, -4, 20, -2, 24, 0, 26, 3, 28, 6, 28, 10, 26, 13, 20, 14, 18, 12, 16, 8, 10, 7, -4, -8, -4, -12, -4, -15, -6, -18, -8, -22, -10, -25, -14, -26, -19, -27, -22, -27, -26, -27, -30, -26, -34, -25, -36, -23, -39, -20, -48, -26, -52, -26, -56, -26, -59, -26, -62, -26, -66, -26, -70, -26, -73, -26, -76, -26, -80, -26, -84, -26, -87, -26, -88, -23, -86, -19, -84, -16, -82, -12, -79, -10, -76, -7, -73, -4, -70, -2, -66, 0, -64, 3, -62, 6, -62, 10, -64, 13, -70, 14, -72, 12, -74, 8, -80, 7, -86, 8, -86, 11, -86, 14, -84, 18, -80, 20, -77, 22, -28, 8, -29, 5, -27, 12, -21, 14, -18, 11, -17, 8, -16, 4, -16, -8, -17, -12, -18, -16, -20, -18, -24, -18, -28, -16, -28, -12, -29, -9 },
    },
    bonne_annee = {
        { 255, 205, 80, -74, 32, -72, 32, -70, 31, -68, 30, -66, 29, -65, 28, -64, 26, -64, 24, -64, 22, -64, 20, -65, 18, -66, 16, -67, 15, -69, 14, -71, 13, -73, 13, -75, 13, -77, 14, -79, 15, -81, 17, -82, 18, -82, 21, -82, 23, -82, 25, -81, 28, -80, 29, -78, 30, -75, 27, -76, 25, -77, 22, -77, 20, -76, 18, -74, 17, -72, 17, -70, 18, -69, 20, -69, 24, -70, 26, -72, 27, -61, 27, -61, 29, -60, 31, -58, 31, -56, 31, -54, 30, -53, 28, -52, 26, -51, 24, -50, 23, -53, 20, -54, 22, -52, 18, -51, 16, -50, 15, -48, 14, -46, 14, -44, 14, -44, 16, -44, 18, -44, 20, -44, 22, -44, 24, -44, 26, -44, 28, -44, 30, -45, 31, -47, 31, -40, 31, -38, 31, -36, 31, -34, 30, -33, 28, -32, 27, -30, 25, -29, 23, -33, 21, -34, 22, -32, 19, -30, 17, -29, 16, -28, 14, -26, 14, -24, 14, -23, 15, -23, 17, -23, 19, -23, 21, -23, 23, -23, 25, -23, 27, -23, 29, -23, 31, -25, 31, -27, 31, -19, 31, -17, 31, -15, 31, -13, 31, -11, 31, -9, 31, -7, 31, -5, 31, -4, 29, -6, 28, -8, 28, -10, 28, -12, 28, -14, 28, -14, 25, -12, 25, -10, 25, -8, 25, -6, 25, -5, 23, -6, 21, -8, 21, -10, 21, -12, 21, -12, 18, -10, 18, -8, 18, -6, 18, -4, 18, -4, 14, -6, 14, -8, 14, -10, 14, -12, 14, -14, 14, -16, 14, -18, 14, -35, 14, -37, 14, -39, 14, -40, 15, -40, 17, -40, 19, -40, 21, -40, 23, -40, 25, -40, 27, -61, 25, -61, 23, -61, 21, -61, 19, -61, 17, -61, 15, -60, 14, -58, 14, -56, 14, -85, 18, -85, 20, -86, 21, -87, 22, -86, 24, -86, 26, -86, 28, -87, 30, -89, 31, -91, 31, -93, 31, -95, 31, -97, 31, -99, 31, -96, 28, -94, 28, -92, 27, -91, 25, -93, 24, -95, 24, -95, 21, -93, 21, -91, 21, -90, 18, -92, 17, -94, 17, -96, 19, -96, 14, -98, 14, -100, 14, -94, 14, -92, 14, -90, 14, -87, 14, -86, 15, 6, 14, 8, 14, 10, 14, 11, 14, 12, 16, 14, 16, 16, 16, 18, 16, 19, 15, 20, 14, 23, 14, 25, 14, 24, 16, 23, 18, 23, 20, 22, 22, 21, 24, 20, 26, 19, 28, 19, 30, 17, 31, 15, 31, 13, 31, 12, 30, 11, 28, 10, 26, 9, 24, 9, 22, 8, 20, 7, 18, 6, 16, 13, 20, 15, 20, 17, 21, 16, 23, 14, 24, 15, 26, 14, 22, 27, 22, 27, 24, 27, 26, 27, 28, 27, 30, 29, 31, 31, 31, 32, 30, 34, 29, 35, 27, 36, 25, 37, 24, 38, 22, 35, 20, 34, 21, 32, 23, 27, 20, 27, 18, 27, 16, 27, 14, 29, 14, 31, 14, 36, 17, 37, 16, 38, 14, 40, 14, 42, 14, 44, 15, 44, 17, 44, 19, 44, 21, 44, 23, 44, 25, 44, 27, 44, 29, 44, 31, 42, 31, 40, 31, 48, 31, 50, 31, 52, 31, 54, 30, 55, 28, 56, 27, 57, 25, 58, 23, 55, 21, 54, 22, 56, 19, 57, 17, 58, 16, 59, 14, 61, 14, 63, 14, 65, 15, 65, 17, 65, 19, 65, 21, 65, 23, 65, 25, 65, 27, 65, 29, 65, 31, 63, 31, 61, 31, 68, 31, 70, 31, 72, 31, 74, 31, 76, 31, 78, 31, 80, 31, 82, 31, 83, 29, 82, 28, 80, 28, 78, 28, 76, 28, 74, 28, 74, 25, 76, 25, 78, 25, 80, 25, 82, 25, 82, 23, 81, 21, 79, 21, 77, 21, 75, 21, 75, 18, 77, 18, 79, 18, 81, 18, 83, 18, 83, 14, 81, 14, 79, 14, 77, 14, 75, 14, 73, 14, 71, 14, 69, 14, 53, 14, 51, 14, 49, 14, 48, 15, 48, 17, 48, 19, 48, 21, 48, 23, 48, 25, 48, 27, 86, 31, 88, 31, 90, 31, 92, 31, 94, 31, 96, 31, 98, 31, 98, 28, 96, 28, 94, 28, 92, 28, 92, 25, 94, 25, 96, 25, 98, 25, 98, 21, 96, 21, 94, 21, 92, 21, 92, 18, 94, 18, 96, 18, 98, 18, 98, 14, 96, 14, 94, 14, 92, 14, 90, 14, 88, 14, 86, 14 },
        { 255, 60, 60, -42, -7, -40, -7, -38, -7, -36, -7, -34, -8, -32, -8, -31, -10, -30, -12, -29, -14, -29, -16, -29, -18, -30, -20, -32, -22, -33, -23, -35, -24, -36, -25, -38, -27, -40, -28, -38, -29, -36, -29, -34, -29, -32, -29, -30, -29, -28, -30, -28, -32, -28, -34, -30, -36, -32, -36, -34, -36, -36, -36, -38, -36, -40, -36, -42, -36, -44, -36, -46, -36, -48, -36, -50, -36, -52, -36, -52, -34, -51, -32, -50, -30, -49, -28, -48, -26, -46, -25, -45, -24, -43, -23, -41, -21, -40, -20, -38, -18, -37, -17, -37, -14, -38, -13, -41, -12, -43, -13, -44, -15, -46, -16, -48, -16, -50, -16, -52, -16, -51, -14, -51, -12, -50, -10, -48, -8, -46, -8, -24, -14, -23, -12, -22, -10, -21, -9, -19, -8, -17, -7, -15, -7, -13, -7, -11, -7, -9, -7, -7, -8, -5, -10, -4, -11, -3, -13, -2, -15, -2, -17, -2, -19, -2, -23, -2, -25, -2, -27, -3, -29, -4, -31, -5, -33, -6, -34, -8, -35, -10, -36, -12, -36, -14, -36, -16, -36, -18, -36, -20, -34, -22, -33, -23, -32, -24, -30, -24, -27, -25, -25, -25, -24, -25, -20, -25, -18, -17, -18, -17, -16, -16, -14, -15, -12, -13, -12, -11, -13, -10, -15, -10, -17, -10, -19, -10, -24, -10, -26, -10, -28, -11, -30, -14, -31, -16, -30, -17, -28, -17, -26, -17, -24, 2, -16, 4, -16, 6, -16, 8, -16, 10, -16, 10, -14, 12, -12, 14, -12, 16, -13, 17, -16, 16, -18, 14, -19, 13, -20, 11, -22, 10, -23, 8, -25, 6, -26, 5, -27, 3, -29, 2, -31, 1, -33, 1, -36, 3, -36, 6, -36, 8, -36, 10, -36, 12, -36, 14, -36, 16, -36, 18, -36, 20, -36, 22, -36, 24, -36, 25, -34, 25, -32, 25, -30, 23, -29, 21, -29, 19, -29, 17, -29, 15, -29, 13, -29, 14, -27, 16, -26, 18, -25, 19, -24, 21, -23, 22, -21, 23, -19, 24, -18, 25, -14, 24, -12, 23, -10, 22, -9, 20, -8, 18, -7, 15, -7, 13, -7, 11, -7, 9, -7, 7, -8, 5, -8, 4, -10, 3, -12, 2, -14, 28, -14, 30, -14, 32, -14, 34, -14, 36, -14, 38, -14, 40, -14, 41, -16, 40, -18, 39, -19, 38, -21, 37, -23, 36, -25, 35, -27, 34, -29, 34, -31, 34, -33, 33, -35, 35, -36, 37, -36, 39, -36, 41, -35, 41, -33, 42, -31, 42, -29, 43, -27, 43, -25, 44, -23, 45, -21, 46, -19, 47, -17, 48, -16, 50, -14, 51, -13, 52, -11, 52, -9, 50, -7, 48, -7, 46, -7, 44, -7, 42, -7, 40, -7, 38, -7, 36, -7, 34, -7, 32, -7, 30, -7 },
    },
}
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_guirlandes.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : guirlandes lumineuses (periode noel)

    L'ancien script dessinait chaque ampoule a chaque image. Ici tout est prepare une fois dans
    des blocs (IMesh) regroupes par zone : quelques dessins par image, quel que soit le nombre
    d'ampoules, et rien au-dela de Config.Guirlandes.Distance. Le scintillement ne change qu'une
    valeur de materiau toutes les 0,6 s. Aucune lumiere dynamique.

    Guirlandes : celles posees a l'outil + une entre les lampadaires voisins du centre-ville.
]]--

local G = SunsetSaisons.Config.Guirlandes

local MAT_CABLE = Material("sunseteasy_saisons/neige/cable")
local function MateriauHalo(sNom)
    return CreateMaterial(sNom, "UnlitGeneric", {
        ["$basetexture"] = "sunseteasy_saisons/neige/halo",
        ["$additive"] = "1",
        ["$vertexcolor"] = "1",
        ["$vertexalpha"] = "1",
        ["$nocull"] = "1",
    })
end
local tHalos = { MateriauHalo("sunseteasy_saisons_halo_a"), MateriauHalo("sunseteasy_saisons_halo_b") }

local tRecues = {}        -- guirlandes de l'outil
local tZones = {}         -- [cle] = { centre, cable = IMesh, halos = { IMesh, IMesh } }
local tAttente = {}       -- zones restant a construire
local bPretes = false
local iScintille = 0

-- ---------------------------------------------------------------------------
-- Construction
-- ---------------------------------------------------------------------------
local function Chainette(a, b, fFleche, fPas)
    local n = math.max(2, math.ceil(a:Distance(b) / fPas))
    local t = {}
    for i = 0, n do
        local f = i / n
        local v = LerpVector(f, a, b)
        v.z = v.z - fFleche * 4 * f * (1 - f)
        t[#t + 1] = v
    end
    return t
end

local function Decouper()
    local tSegments = {}
    for _, g in ipairs(tRecues) do
        tSegments[#tSegments + 1] = { Vector(g[1], g[2], g[3]), Vector(g[4], g[5], g[6]) }
    end
    local tCarte = SunsetSaisons:Carte()
    if tCarte and tCarte.centre and tCarte.lampadaires then
        local vC, fR, l = tCarte.centre.pos, tCarte.centre.rayon, tCarte.lampadaires
        local tLamp = {}
        for i = 1, #l - 3, 4 do
            local v = Vector(l[i], l[i + 1], l[i + 2] + G.HauteurLampadaire)
            if v:Distance2DSqr(vC) < fR * fR then tLamp[#tLamp + 1] = v end
        end
        local tTrace = { mask = MASK_SOLID_BRUSHONLY }
        local tVus = {}
        for i, a in ipairs(tLamp) do
            for j, b in ipairs(tLamp) do
                local d = a:Distance(b)
                if i < j and d > G.EcartLampadaires[1] and d < G.EcartLampadaires[2] and math.abs(a.z - b.z) < 24
                    and (tVus[i] or 0) < 2 and (tVus[j] or 0) < 2 then
                    tTrace.start, tTrace.endpos = a, b
                    if not util.TraceLine(tTrace).Hit then
                        tVus[i], tVus[j] = (tVus[i] or 0) + 1, (tVus[j] or 0) + 1
                        tSegments[#tSegments + 1] = { a, b }
                    end
                end
            end
        end
    end
    return tSegments
end

local function Regrouper(tSegments)
    local tBrut = {}
    for _, s in ipairs(tSegments) do
        local vM = (s[1] + s[2]) * 0.5
        local sCle = math.floor(vM.x / G.Zone) .. ":" .. math.floor(vM.y / G.Zone)
        local z = tBrut[sCle]
        if not z then
            z = { segments = {}, centre = Vector(0, 0, 0), n = 0 }
            tBrut[sCle] = z
        end
        z.segments[#z.segments + 1] = s
        z.centre = z.centre + vM
        z.n = z.n + 1
    end
    for _, z in pairs(tBrut) do
        z.centre = z.centre / z.n
        tAttente[#tAttente + 1] = z
    end
end

local function Quad(v1, v2, v3, v4, r, g, b)
    mesh.Position(v1) mesh.TexCoord(0, 0, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v2) mesh.TexCoord(0, 1, 0) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v3) mesh.TexCoord(0, 1, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
    mesh.Position(v4) mesh.TexCoord(0, 0, 1) mesh.Color(r, g, b, 255) mesh.AdvanceVertex()
end

local vEpais = Vector(0, 0, 0.7)

local function ConstruireZone(z)
    local tPoints = {}
    local nCable = 0
    for _, s in ipairs(z.segments) do
        local tP = Chainette(s[1], s[2], G.Fleche, G.Pas)
        tPoints[#tPoints + 1] = tP
        nCable = nCable + #tP - 1
    end
    local mCable = Mesh(MAT_CABLE)
    mesh.Begin(mCable, MATERIAL_QUADS, nCable)
    for _, tP in ipairs(tPoints) do
        for i = 1, #tP - 1 do
            local a, b = tP[i], tP[i + 1]
            Quad(a - vEpais, b - vEpais, b + vEpais, a + vEpais, 255, 255, 255)
        end
    end
    mesh.End()

    local tAmpoules = { {}, {} }
    local iRang = 0
    for _, tP in ipairs(tPoints) do
        for i = 1, #tP do
            iRang = iRang + 1
            local t = tAmpoules[iRang % 2 + 1]
            t[#t + 1] = { tP[i], G.Couleurs[iRang % #G.Couleurs + 1] }
        end
    end
    local tMeshes = {}
    local r = G.TailleAmpoule
    for i = 1, 2 do
        local m = Mesh(tHalos[i])
        mesh.Begin(m, MATERIAL_QUADS, #tAmpoules[i] * 2)
        for _, a in ipairs(tAmpoules[i]) do
            local v, c = a[1], a[2]
            local vX, vY, vZ = Vector(r, 0, 0), Vector(0, r, 0), Vector(0, 0, r)
            Quad(v - vX - vZ, v + vX - vZ, v + vX + vZ, v - vX + vZ, c[1], c[2], c[3])
            Quad(v - vY - vZ, v + vY - vZ, v + vY + vZ, v - vY + vZ, c[1], c[2], c[3])
        end
        mesh.End()
        tMeshes[i] = m
    end
    tZones[#tZones + 1] = { centre = z.centre, cable = mCable, halos = tMeshes }
end

local function Vider()
    for _, z in ipairs(tZones) do
        z.cable:Destroy()
        z.halos[1]:Destroy()
        z.halos[2]:Destroy()
    end
    tZones, tAttente = {}, {}
    bPretes = false
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
local function Dessiner(bDepth, bSky)
    if bDepth or bSky then return end
    -- une zone construite par image, jamais tout d'un coup
    local z = table.remove(tAttente)
    if z then ConstruireZone(z) end
    if not tZones[1] then return end
    local vEye = EyePos()
    local fMax = G.Distance * G.Distance
    local iEtape = math.floor(CurTime() / 0.6) % 2
    if iEtape ~= iScintille then
        iScintille = iEtape
        tHalos[1]:SetFloat("$alpha", iEtape == 0 and 1 or 0.35)
        tHalos[2]:SetFloat("$alpha", iEtape == 0 and 0.35 or 1)
    end
    for _, tZ in ipairs(tZones) do
        if tZ.centre:DistToSqr(vEye) < fMax then
            render.SetMaterial(MAT_CABLE)
            tZ.cable:Draw()
            render.SetMaterial(tHalos[1])
            tZ.halos[1]:Draw()
            render.SetMaterial(tHalos[2])
            tZ.halos[2]:Draw()
        end
    end
end

local function Reconstruire()
    Vider()
    if SunsetSaisons:Periode() ~= "noel" or not SunsetSaisons.CV.decors:GetBool() then
        hook.Remove("PostDrawTranslucentRenderables", "SunsetSaisons:Guirlandes")
        return
    end
    Regrouper(Decouper())
    bPretes = true
    hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:Guirlandes", Dessiner)
end

net.Receive("SunsetSaisons:Guirlandes", function()
    local iLen = net.ReadUInt(24)
    local sData = net.ReadData(iLen)
    local sJson = sData and util.Decompress(sData)
    local t = sJson and util.JSONToTable(sJson)
    if not istable(t) then return end
    tRecues = t
    if bPretes then Reconstruire() end
end)

hook.Add("InitPostEntity", "SunsetSaisons:Guirlandes", function()
    timer.Simple(4, function()
        net.Start("SunsetSaisons:GuirlandesPret")
        net.SendToServer()
    end)
end)

hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Guirlandes", Reconstruire)
cvars.AddChangeCallback("saisons_decors", function() Reconstruire() end, "SunsetSaisons:Guirlandes")
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_halloween.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : effets de la periode Halloween

    - Halos (citrouilles sculptees, lanternes, chaudron, fantomes) et auto-illumination qui
      vacille comme une bougie ;
    - chaudron : bulles vertes, vapeur, glougloutement ;
    - fantomes qui flottent et se balancent ;
    - chauves-souris qui tournoient au-dessus du joueur quand il est dehors ;
    - sons lugubres de temps en temps (hibou, loup lointain, craquements, glas) ; pas de vent.
    Tout est local (aucun reseau) et plafonne par l'option "feuilles" du joueur (0 = rien).
]]--

local C = SunsetSaisons.Config
local H = C.Halloween
local MAT_HALO = Material("sprites/light_glow02_add")
local MAT_BULLE = Material("effects/bubble")
local MAT_VAPEUR = Material("particle/smokesprites_0001")

local function Halloween()
    return SunsetSaisons.bActif and SunsetSaisons:Periode() == "halloween"
end

local function Qualite()
    return SunsetSaisons.CV.feuilles:GetInt()
end

local function VolumeJoueur()
    return math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1)
end

-- ---------------------------------------------------------------------------
-- Objets lumineux : modeles clients + entites serveur (chaudron solide, citrouilles de la chasse)
-- ---------------------------------------------------------------------------
local LUEURS = {   -- position locale (echelle 1), taille, couleur, alpha
    citrouille = { Vector(9.2, 0, 6.5), 30, Color(255, 150, 40), 120 },
    lanterne = { Vector(0, 0, 11), 48, Color(255, 196, 110), 130 },
    chaudron = { Vector(0, 0, 24.5), 90, Color(110, 255, 120), 90 },
    fantome = { Vector(0, 0, 30), 120, Color(200, 220, 255), 40 },
}
local tServeur = {}         -- entites serveur lumineuses : { ent, lueur }
local tChaudrons = {}       -- positions des chaudrons proches (effets)

timer.Create("SunsetSaisons:HalloweenScan", 1, 0, function()
    tServeur = {}
    if not Halloween() then return end
    for _, ent in ipairs(ents.FindByClass("sunseteasy_saisons_prop")) do
        local sProp = SunsetSaisons.PropParModele[ent:GetModel() or ""]
        local t = sProp and SunsetSaisons.Props[sProp]
        if t and t.lueur then tServeur[#tServeur + 1] = { ent, t.lueur } end
    end
    for _, ent in ipairs(ents.FindByClass("sunseteasy_citrouille_chasse")) do
        tServeur[#tServeur + 1] = { ent, "citrouille" }
    end
end)

local function Scintillement(fPhase)
    local t = CurTime() * 7 + fPhase
    return 0.82 + 0.1 * math.sin(t) + 0.08 * math.sin(t * 2.3 + 1.7)
end

-- SUNSET PERF 28/10/2026 : 634 Ko/s de dechets a la capture joueur du 28/10 (un Vector par
-- GetPos, un pour L[1] * echelle, un pour LocalToWorld et une Color neuve, pour chaque halo a
-- chaque image), avec des pics a 77 ms quand le ramasse-miettes tombait dedans. Les decors
-- clients ne bougent jamais apres leur creation (sauf les fantomes, deplaces dans le Think) :
-- leur position et le point du halo sont calcules une fois et gardes dans tHaloFixe (cles
-- faibles : un modele detruit en sort tout seul ; une table plutot que des champs sur l'entite,
-- qui passeraient chacun par le __index des entites). Une seule couleur reutilisee (memes
-- valeurs que Color(), plafonnees a 255). Rendu identique.
local colHalo = Color(255, 255, 255, 255)
local tHaloFixe = setmetatable({}, { __mode = "k" })   -- [modele] = false | true (fantome) | { pos, lueur, echelle, phase, point }

local function Halo(ent, sLueur, fEchelle, fPhase, vMonde)
    local L = LUEURS[sLueur]
    if not L then return end
    local v = vMonde or ent:LocalToWorld(fEchelle == 1 and L[1] or L[1] * fEchelle)
    local f = (sLueur == "fantome") and 1 or Scintillement(fPhase)
    local s = L[2] * fEchelle * (0.9 + 0.1 * f)
    local c = L[3]
    colHalo.r, colHalo.g, colHalo.b, colHalo.a = c.r, c.g, c.b, math.min(L[4] * f, 255)
    render.DrawSprite(v, s, s, colHalo)
end

local function DessinerHalos(bDepth, bSky)
    if bDepth or bSky or not Halloween() then return end
    local vEye = EyePos()
    render.SetMaterial(MAT_HALO)
    for _, ent in pairs(SunsetSaisons:ModelesClients()) do
        if IsValid(ent) then
            local h = tHaloFixe[ent]
            if h == nil then
                -- 1re fois : sans halo (false), fantome qui bouge (true) ou decor fixe (calcule une fois)
                h = false
                local t = ent.AutomnProp and SunsetSaisons.Props[ent.AutomnProp]
                if t and t.lueur then
                    if ent.AutomnProp == "fantome" then
                        h = true
                    else
                        local fEchelle = ent.AutomnScale or 1
                        local L = LUEURS[t.lueur]
                        h = { ent:GetPos(), t.lueur, fEchelle, ent.AutomnPhase or 0,
                              L and ent:LocalToWorld(fEchelle == 1 and L[1] or L[1] * fEchelle) }
                    end
                end
                tHaloFixe[ent] = h
            end
            if h == true then
                local t = SunsetSaisons.Props[ent.AutomnProp]
                if t and t.lueur and ent:GetPos():DistToSqr(vEye) < 2200 * 2200 then
                    Halo(ent, t.lueur, ent.AutomnScale or 1, ent.AutomnPhase or 0)
                end
            elseif h and h[1]:DistToSqr(vEye) < 2200 * 2200 then
                Halo(ent, h[2], h[3], h[4], h[5])
            end
        end
    end
    for i, x in ipairs(tServeur) do
        if IsValid(x[1]) and x[1]:GetPos():DistToSqr(vEye) < 2200 * 2200 then
            Halo(x[1], x[2], 1, i * 1.3)
        end
    end
end

-- auto-illumination qui vacille (materiaux partages)
-- Material() renvoie DEUX valeurs (materiau, temps de chargement) : jamais en fin de
-- constructeur de table, sinon le temps devient un element de la liste. Une affectation par ligne.
local tMatsBougie = {}
for i, sMat in ipairs({ "citrouille_h1", "citrouille_h2", "citrouille_h3", "lanterne" }) do
    tMatsBougie[i] = Material("models/sunseteasy_automn/" .. sMat)
end
local matChaudron = Material("models/sunseteasy_automn/chaudron")
local vTeinte = Vector(1, 1, 1)
-- SUNSET PERF 28/10/2026 : 45 Ko/s a la capture du 28/10 (un Vector pour le chaudron, un
-- Vector et un Angle par fantome, a chaque image) : objets reutilises. SetVector, SetPos et
-- SetAngles copient la valeur ; base + decalage donne le meme flottant dans les deux sens.
local vTeinteChaudron = Vector(1, 1, 1)
local vFantome, aFantome = Vector(0, 0, 0), Angle(0, 0, 0)

local function Animer()
    if not Halloween() then return end
    local t = CurTime()
    local f = Scintillement(0)
    vTeinte.x, vTeinte.y, vTeinte.z = f, f, f
    for _, m in ipairs(tMatsBougie) do m:SetVector("$selfillumtint", vTeinte) end
    local g = 0.85 + 0.15 * math.sin(t * 2.1)
    vTeinteChaudron:SetUnpacked(g, g, g)
    matChaudron:SetVector("$selfillumtint", vTeinteChaudron)

    -- fantomes : flottent et se balancent
    local vEye = EyePos()
    for _, ent in pairs(SunsetSaisons:ModelesClients()) do
        if IsValid(ent) and ent.AutomnProp == "fantome" and ent.AutomnBase and ent.AutomnBase:DistToSqr(vEye) < 3000 * 3000 then
            local ph = ent.AutomnPhase or 0
            local s = ent.AutomnScale or 1
            vFantome:SetUnpacked(math.sin(t * 0.4 + ph) * 6 * s, math.cos(t * 0.33 + ph) * 6 * s, math.sin(t * 1.3 + ph) * 5 * s)
            vFantome:Add(ent.AutomnBase)
            ent:SetPos(vFantome)
            aFantome:SetUnpacked(0, (ent.AutomnYaw or 0) + math.sin(t * 0.6 + ph) * 12, math.sin(t * 1.1 + ph) * 4)
            ent:SetAngles(aFantome)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Chaudron : bulles, vapeur, glougloutement
-- ---------------------------------------------------------------------------
local pEmBulles
local fProchainSon = 0

timer.Create("SunsetSaisons:Chaudron", 0.12, 0, function()
    if not Halloween() or Qualite() == 0 then return end
    local vEye = EyePos()
    tChaudrons = {}
    for _, x in ipairs(tServeur) do
        if IsValid(x[1]) and x[2] == "chaudron" and x[1]:GetPos():DistToSqr(vEye) < 900 * 900 then
            tChaudrons[#tChaudrons + 1] = x[1]:GetPos()
        end
    end
    for _, ent in pairs(SunsetSaisons:ModelesClients()) do
        if IsValid(ent) and ent.AutomnProp == "chaudron" and ent:GetPos():DistToSqr(vEye) < 900 * 900 then
            tChaudrons[#tChaudrons + 1] = ent:GetPos()
        end
    end
    if #tChaudrons == 0 then return end
    pEmBulles = pEmBulles or ParticleEmitter(vEye)
    pEmBulles:SetPos(vEye)
    local t = CurTime()
    for _, v in ipairs(tChaudrons) do
        local a, r = math.Rand(0, 6.28), math.Rand(0, 10)
        local p = pEmBulles:Add(MAT_BULLE, v + Vector(math.cos(a) * r, math.sin(a) * r, 23))
        if p then
            p:SetVelocity(Vector(0, 0, math.Rand(6, 14)))
            p:SetDieTime(math.Rand(0.4, 0.9))
            p:SetStartSize(math.Rand(0.8, 2.0))
            p:SetEndSize(math.Rand(2.2, 3.2))
            p:SetStartAlpha(220)
            p:SetEndAlpha(0)
            p:SetColor(150, 255, 140)
        end
        if math.random() < 0.35 then
            local s = pEmBulles:Add(MAT_VAPEUR, v + Vector(math.Rand(-6, 6), math.Rand(-6, 6), 26))
            if s then
                s:SetVelocity(Vector(math.Rand(-5, 5), math.Rand(-5, 5), math.Rand(14, 26)))
                s:SetDieTime(math.Rand(2, 3.5))
                s:SetStartSize(6)
                s:SetEndSize(math.Rand(24, 34))
                s:SetStartAlpha(45)
                s:SetEndAlpha(0)
                s:SetRoll(math.Rand(0, 360))
                s:SetRollDelta(math.Rand(-0.5, 0.5))
                s:SetColor(120, 200, 120)
            end
        end
    end
    if t > fProchainSon and VolumeJoueur() > 0 then
        fProchainSon = t + 3.1
        for _, v in ipairs(tChaudrons) do
            if v:DistToSqr(vEye) < 700 * 700 then
                sound.Play("sunseteasy_automn/chaudron.wav", v + Vector(0, 0, 20), 62, math.random(92, 108), 0.6 * VolumeJoueur())
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Chauves-souris (nuee qui tourne autour d'un point qui se deplace pres du joueur)
-- ---------------------------------------------------------------------------
local tMatsBat = {}
for i = 1, 4 do tMatsBat[i] = Material("sunseteasy_automn/halloween/chauvesouris" .. i) end
local tBats = {}
local vAncre, vAncreCible, fProchaineAncre = nil, nil, 0
local tTraceSol = { mask = MASK_SOLID_BRUSHONLY }
local vBat, colBat = Vector(0, 0, 0), Color(40, 32, 40)

local function NouvelleAncre()
    local vEye = EyePos()
    local a = math.Rand(0, 6.28)
    local d = math.Rand(300, 1100)
    local v = vEye + Vector(math.cos(a) * d, math.sin(a) * d, 0)
    tTraceSol.start = v + Vector(0, 0, 400)
    tTraceSol.endpos = v - Vector(0, 0, 1500)
    local tr = util.TraceLine(tTraceSol)
    local z = (tr.Hit and not tr.StartSolid) and tr.HitPos.z or vEye.z
    return Vector(v.x, v.y, z + math.Rand(320, 650))
end

local function PreparerBats(n)
    if #tBats == n then return end
    tBats = {}
    for i = 1, n do
        tBats[i] = { r = math.Rand(70, 230), w = math.Rand(0.9, 1.8) * (math.random() < 0.5 and -1 or 1), ph = math.Rand(0, 6.28),
                     h = math.Rand(-60, 60), taille = math.Rand(13, 20), frame = math.Rand(0, 4), vit = math.Rand(11, 16) }
    end
end

local function DessinerBats(bDepth, bSky)
    if bDepth or bSky or not Halloween() then return end
    local q = Qualite()
    local n = H.ChauvesSouris[q] or 0
    if n == 0 or not SunsetSaisons:Dehors() then return end
    PreparerBats(n)
    local t = CurTime()
    if not vAncre or t > fProchaineAncre then
        fProchaineAncre = t + math.Rand(18, 35)
        vAncreCible = NouvelleAncre()
        vAncre = vAncre or vAncreCible
    end
    vAncre = LerpVector(FrameTime() * 0.15, vAncre, vAncreCible)
    local vNormal = -EyeVector()
    for _, b in ipairs(tBats) do
        local a = t * b.w + b.ph
        -- SUNSET PERF 28/10/2026 : 167 Ko/s a la capture du 28/10 (2 Vector et 1 Color par
        -- chauve-souris et par image) : un Vector et une couleur reutilises (DrawQuadEasy les lit
        -- tout de suite). decalage + ancre = ancre + decalage au flottant pres : rendu identique.
        vBat:SetUnpacked(math.cos(a) * b.r, math.sin(a * 1.1) * b.r, b.h + math.sin(t * 2.3 + b.ph) * 25)
        vBat:Add(vAncre)
        local iFrame = math.floor(t * b.vit + b.frame) % 4 + 1
        render.SetMaterial(tMatsBat[iFrame])
        render.DrawQuadEasy(vBat, vNormal, b.taille, b.taille * 0.5, colBat, 180)
    end
end

-- ---------------------------------------------------------------------------
-- Sons lugubres
-- ---------------------------------------------------------------------------
local fProchainSonH, fProchaineCloche = 0, 0
local tProches = {}

local function PointAutour(fMin, fMax, fHaut)
    local a = math.Rand(0, 6.28)
    local d = math.Rand(fMin, fMax)
    return EyePos() + Vector(math.cos(a) * d, math.sin(a) * d, fHaut or 0)
end

timer.Create("SunsetSaisons:SonsHalloween", 1, 0, function()
    if not Halloween() then return end
    local fVol = VolumeJoueur()
    local t = CurTime()
    if fVol <= 0 then return end
    if fProchainSonH == 0 then fProchainSonH = t + math.Rand(H.SonDelai[1], H.SonDelai[2]) end
    if fProchaineCloche == 0 then fProchaineCloche = t + math.Rand(60, 180) end
    if not SunsetSaisons:Dehors() then return end

    if t > fProchaineCloche then
        fProchaineCloche = t + math.Rand(H.ClocheDelai[1], H.ClocheDelai[2])
        local v = PointAutour(3000, 4500, 600)
        for k = 0, 2 do
            timer.Simple(k * 3.2, function() sound.Play("sunseteasy_automn/cloche.wav", v, 100, 100, 0.45 * fVol) end)
        end
    end
    if t < fProchainSonH then return end
    fProchainSonH = t + math.Rand(H.SonDelai[1], H.SonDelai[2])

    local _, n = SunsetSaisons:ArbresProches(EyePos(), 1500, tProches)
    local r = math.random()
    if r < 0.5 then
        local v = PointAutour(500, 1100, 350)
        if n > 0 then
            local tA = SunsetSaisons:Arbres()[tProches[math.random(n)]]
            local tT = tA and SunsetSaisons:TypeArbre(tA.type)
            if tT then v = tA.pos + Vector(0, 0, tT.houppier[2] * 0.8) end
        end
        sound.Play("sunseteasy_automn/hibou.wav", v, 85, math.random(94, 104), 0.55 * fVol)
    elseif r < 0.75 then
        sound.Play("sunseteasy_automn/loup.wav", PointAutour(2500, 4000, 200), 100, math.random(92, 104), 0.4 * fVol)
    else
        sound.Play("ambient/materials/wood_creak" .. math.random(1, 6) .. ".wav", PointAutour(200, 600, 60), 75, math.random(80, 100), 0.4 * fVol)
    end
end)

-- SUNSET PERF 22/12/2026 : ces trois hooks (chaque image) ne sont branches que pendant Halloween
local function Brancher(b)
    if b then
        hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:Halos", DessinerHalos)
        hook.Add("Think", "SunsetSaisons:Halloween", Animer)
        hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:ChauvesSouris", DessinerBats)
    else
        hook.Remove("PostDrawTranslucentRenderables", "SunsetSaisons:Halos")
        hook.Remove("Think", "SunsetSaisons:Halloween")
        hook.Remove("PostDrawTranslucentRenderables", "SunsetSaisons:ChauvesSouris")
    end
end
Brancher(Halloween())   -- rechargement a chaud ; au demarrage, c'est le hook ci-dessous

hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Halloween", function(sPeriode)
    Brancher(sPeriode == "halloween")
    if sPeriode ~= "halloween" then
        tServeur = {}
        tBats = {}
        vAncre = nil
        if pEmBulles then pEmBulles:Finish() pEmBulles = nil end
    end
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_hiver.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : neige qui tombe, bruit des pas dans la neige

    Pense pour couter presque rien (joueurs en 32 bits, PC modestes) :
      - la neige est faite de deux blocs de flocons (IMesh) prepares une fois, deplaces d'un bloc
        pour suivre la camera : 8 dessins par image, aucun calcul par flocon, aucune trace ;
      - dehors / dedans : un seul test partage, deux fois par seconde (SunsetSaisons:Dehors) ;
      - hors de l'hiver, les hooks de ce fichier sont retires.
]]--

local C = SunsetSaisons.Config
local H = C.Hiver
local N = H.Neige
local fDistPas = H.Pas.Distance

local MAT_FLOCON = Material("sunseteasy_saisons/neige/flocons")

local tCouches = {}       -- { mesh, bloc, hauteur, chute }
local fVisible = 0        -- 0 = dedans, 1 = dehors
local fAlphaPosee = -1

-- ---------------------------------------------------------------------------
-- Blocs de flocons
-- ---------------------------------------------------------------------------
local function Detruire()
    for _, c in ipairs(tCouches) do
        if c.mesh then c.mesh:Destroy() end
    end
    tCouches = {}
end

-- Un flocon = deux carres en croix (visibles de tous les cotes sans avoir a les tourner vers la
-- camera). Le bloc contient deux fois la hauteur : le bas est la copie du haut, la chute boucle
-- sans raccord en decalant simplement le bloc.
local function Construire(tR, iQualite)
    local n = tR.Flocons[iQualite]
    if not n or n <= 0 then return end
    local fTuile = 1 / N.Atlas
    local v = Vector()
    local m = Mesh(MAT_FLOCON)
    mesh.Begin(m, MATERIAL_QUADS, n * 4)
    for _ = 1, n do
        local x, y, z = math.Rand(0, tR.Bloc), math.Rand(0, tR.Bloc), math.Rand(0, tR.Hauteur)
        local r = math.Rand(tR.Taille[1], tR.Taille[2])
        local a = math.Rand(0, 3.14)
        local cx, cy = math.cos(a) * r, math.sin(a) * r
        local u = math.random(0, N.Atlas - 1) * fTuile
        local w = math.random(0, N.Atlas - 1) * fTuile
        local iAlpha = math.random(150, 255)
        for iEtage = 0, 1 do
            local zz = z + iEtage * tR.Hauteur
            for iSens = 0, 1 do
                local dx, dy = cx, cy
                if iSens == 1 then dx, dy = -cy, cx end
                v:SetUnpacked(x - dx, y - dy, zz - r)
                mesh.Position(v) mesh.TexCoord(0, u, w + fTuile) mesh.Color(255, 255, 255, iAlpha) mesh.AdvanceVertex()
                v:SetUnpacked(x + dx, y + dy, zz - r)
                mesh.Position(v) mesh.TexCoord(0, u + fTuile, w + fTuile) mesh.Color(255, 255, 255, iAlpha) mesh.AdvanceVertex()
                v:SetUnpacked(x + dx, y + dy, zz + r)
                mesh.Position(v) mesh.TexCoord(0, u + fTuile, w) mesh.Color(255, 255, 255, iAlpha) mesh.AdvanceVertex()
                v:SetUnpacked(x - dx, y - dy, zz + r)
                mesh.Position(v) mesh.TexCoord(0, u, w) mesh.Color(255, 255, 255, iAlpha) mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
    tCouches[#tCouches + 1] = { mesh = m, bloc = tR.Bloc, hauteur = tR.Hauteur, chute = tR.Chute }
end

local function Reconstruire()
    Detruire()
    if not SunsetSaisons.bHiver then return end
    local iQualite = SunsetSaisons.CV.feuilles:GetInt()
    if iQualite <= 0 then return end
    -- une couche par image : l'ecriture d'un IMesh ne peut pas etre coupee en plusieurs images
    Construire(N.Pres, iQualite)
    timer.Simple(0, function()
        if SunsetSaisons.bHiver and #tCouches == 1 then Construire(N.Loin, iQualite) end
    end)
end

-- ---------------------------------------------------------------------------
-- Dessin
-- ---------------------------------------------------------------------------
local mBloc = Matrix()
local vDecal = Vector()
local fDxVent, fDyVent, fDernier = 0, 0, 0

local function DessinerNeige(vEye, t)
    local fTempete = SunsetSaisons:Tempete()
    fVisible = math.Approach(fVisible, SunsetSaisons:Dehors() and 1 or 0, FrameTime() * 1.6)
    if fVisible <= 0.01 then return end
    local fAlpha = fVisible * Lerp(fTempete, N.Alpha, N.AlphaTempete)
    if math.abs(fAlpha - fAlphaPosee) > 0.01 then
        fAlphaPosee = fAlpha
        MAT_FLOCON:SetFloat("$alpha", fAlpha)
    end
    -- le vent s'accumule pour que changer de vitesse (tempete) ne fasse pas sauter les flocons
    local vVent = SunsetSaisons:Vent(t)
    local fDt = math.min(t - fDernier, 0.2)
    fDernier = t
    local fForce = Lerp(fTempete, 1, H.Tempete.Vent)
    fDxVent = fDxVent + vVent.x * fForce * fDt
    fDyVent = fDyVent + vVent.y * fForce * fDt

    render.SetMaterial(MAT_FLOCON)
    for _, c in ipairs(tCouches) do
        local L, fH = c.bloc, c.hauteur
        local fChute = t * c.chute * Lerp(fTempete, 1, 1.5)
        local ox, oy = fDxVent % L, fDyVent % L
        local ix = math.floor((vEye.x - ox) / L + 0.5)
        local iy = math.floor((vEye.y - oy) / L + 0.5)
        local z = math.floor((vEye.z + fChute) / fH) * fH - fChute - fH * 0.5
        for a = -1, 0 do
            for b = -1, 0 do
                vDecal:SetUnpacked((ix + a) * L + ox, (iy + b) * L + oy, z)
                mBloc:SetTranslation(vDecal)
                cam.PushModelMatrix(mBloc)
                c.mesh:Draw()
                cam.PopModelMatrix()
            end
        end
    end
end

local function Dessiner(bDepth, bSky)
    if bDepth or bSky then return end
    local t = CurTime()
    if tCouches[1] then DessinerNeige(EyePos(), t) end
end

-- ---------------------------------------------------------------------------
-- Pas dans la neige (son), seulement autour de la camera
-- ---------------------------------------------------------------------------
local tResPas = {}
local vDebutPas, vFinPas = Vector(), Vector()
local tTracePas = { mask = MASK_SOLID_BRUSHONLY, start = vDebutPas, endpos = vFinPas, output = tResPas }
local vBas, vHaut = Vector(0, 0, -24), Vector(0, 0, 6)

local function Pas(pPlayer, vPos)
    if vPos:DistToSqr(EyePos()) > fDistPas * fDistPas then return end
    local fVol = math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1) * H.Sons.Volume
    if fVol <= 0 then return end -- sons coupes : pas de trace pour rien
    vDebutPas:Set(vPos)
    vDebutPas:Add(vHaut)
    vFinPas:Set(vPos)
    vFinPas:Add(vBas)
    util.TraceLine(tTracePas)
    local tr = tResPas
    if not tr.Hit or not SunsetSaisons:SurNeige(tr) then return end
    sound.Play(H.Sons.Pas[math.random(#H.Sons.Pas)], tr.HitPos, 62, math.random(92, 108), fVol)
end

-- ---------------------------------------------------------------------------
-- Allumage / extinction
-- ---------------------------------------------------------------------------
local function Etat()
    if SunsetSaisons.bHiver then
        hook.Add("PostDrawTranslucentRenderables", "SunsetSaisons:Neige", Dessiner)
        hook.Add("PlayerFootstep", "SunsetSaisons:Neige", Pas)
        Reconstruire()
    else
        hook.Remove("PostDrawTranslucentRenderables", "SunsetSaisons:Neige")
        hook.Remove("PlayerFootstep", "SunsetSaisons:Neige")
        Detruire()
    end
end

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Neige", Etat)
cvars.AddChangeCallback("saisons_qualite", function() Reconstruire() end, "SunsetSaisons:Neige")

-- ---------------------------------------------------------------------------
-- Boule de neige recue : l'ecran se voile de blanc un court instant
-- ---------------------------------------------------------------------------
local fFinVoile = 0
local function Voile()
    local fReste = fFinVoile - CurTime()
    if fReste <= 0 then
        hook.Remove("HUDPaint", "SunsetSaisons:VoileNeige")
        return
    end
    surface.SetDrawColor(255, 255, 255, math.min(fReste, 0.5) * 220)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end

net.Receive("SunsetSaisons:BouleTouche", function()
    fFinVoile = CurTime() + 0.7
    hook.Add("HUDPaint", "SunsetSaisons:VoileNeige", Voile)
end)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_loisirs.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : grande roue, patins, luge et sa camera, son de la glace

    La roue n'est pas une entite : le rotor et les nacelles sont dessines a partir de la formule
    de sh_loisirs.lua, et seulement si elle est dans le champ et a portee. Une nacelle = le meme
    modele dessine 16 fois. Les patins : un seul modele, deplace sur chaque patineur.
]]--

local C = SunsetSaisons.Config
local P, R, L = C.Patinoire, C.Roue, C.Luge
local PATINE, LUGE = SunsetSaisons.LoisirPatine, SunsetSaisons.LoisirLuge

-- ---------------------------------------------------------------------------
-- Grande roue
-- ---------------------------------------------------------------------------
local eRotor, eNacelle
local vAxe, aNacelle
local fRayonVue = R.Rayon + 120
local fSinYaw, fCosYaw = 0, 1
-- objets reutilises a chaque image (16 nacelles : pas de Vector/Angle neufs pour le ramasse-miettes)
local aRotor, vPivot = Angle(), Vector()
local STEP_NACELLE = 360 / R.Nacelles
local function Recalculer()
    vAxe = R.Pos + Vector(0, 0, R.Axe)
    aNacelle = Angle(0, R.Yaw, 0)
    fSinYaw, fCosYaw = math.sin(math.rad(R.Yaw)), math.cos(math.rad(R.Yaw))
end
Recalculer()
hook.Add("SunsetSaisons.Placements", "SunsetSaisons:LoisirsCl", Recalculer)   -- roue deplacee a l'outil

local function ModeleRoue(sModele)
    local ent = ClientsideModel(sModele, RENDERGROUP_OPAQUE)
    if IsValid(ent) then ent:SetNoDraw(true) end
    return ent
end

local function DessinerRoue(bDepth, bSky)
    if bDepth or bSky then return end
    local vEye = EyePos()
    if vEye:DistToSqr(vAxe) > R.Distance * R.Distance then return end
    -- derriere la camera, a plus d'un rayon de roue : rien a dessiner
    local vD = vAxe - vEye
    if vD:Dot(EyeVector()) < -fRayonVue and vD:LengthSqr() > fRayonVue * fRayonVue then return end
    if not IsValid(eRotor) then eRotor = ModeleRoue(R.ModeleRotor) end
    if not IsValid(eNacelle) then eNacelle = ModeleRoue(R.ModeleNacelle) end
    if not IsValid(eRotor) or not IsValid(eNacelle) then return end
    local fRoue = SunsetSaisons:AngleRoue(CurTime())
    eRotor:SetPos(vAxe)
    aRotor:SetUnpacked(0, R.Yaw, fRoue)
    eRotor:SetAngles(aRotor)
    eRotor:SetupBones()
    eRotor:DrawModel()
    eNacelle:SetAngles(aNacelle)
    for i = 0, R.Nacelles - 1 do
        -- meme resultat que SunsetSaisons:PivotNacelle : vAxe + Angle(0, Yaw, roulis):Up() * Rayon,
        -- avec Up() d'un angle sans tangage = (sin r * sin y, -sin r * cos y, cos r)
        local fR = math.rad((fRoue + i * STEP_NACELLE) % 360)
        local fSinR = math.sin(fR) * R.Rayon
        vPivot:SetUnpacked(vAxe.x + fSinR * fSinYaw, vAxe.y - fSinR * fCosYaw, vAxe.z + math.cos(fR) * R.Rayon)
        eNacelle:SetPos(vPivot)
        eNacelle:SetSkin(i % R.Skins)
        eNacelle:SetupBones()
        eNacelle:DrawModel()
    end
end

-- ---------------------------------------------------------------------------
-- Patins : dessines apres le joueur, sur l'os de chaque pied
-- ---------------------------------------------------------------------------
local ePatin
local tOs = { { "ValveBiped.Bip01_L_Foot", P.Patin.AngG }, { "ValveBiped.Bip01_R_Foot", P.Patin.AngD } }

local function DessinerPatins(pPlayer)
    if not IsValid(ePatin) then
        ePatin = ClientsideModel(P.Patin.Modele, RENDERGROUP_OPAQUE)
        if not IsValid(ePatin) then return end
        ePatin:SetNoDraw(true)
    end
    for _, t in ipairs(tOs) do
        local iOs = pPlayer:LookupBone(t[1])
        if iOs then
            local v, a = pPlayer:GetBonePosition(iOs)
            if v then
                local vP, aP = LocalToWorld(P.Patin.Pos, t[2], v, a)
                ePatin:SetPos(vP)
                ePatin:SetAngles(aP)
                ePatin:SetupBones()
                ePatin:DrawModel()
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Luge : un seul modele, deplace sous chaque coureur et couche sur la pente
-- ---------------------------------------------------------------------------
local eLuge

local function DessinerUneLuge(pPlayer)
    if not IsValid(eLuge) then
        eLuge = ClientsideModel(L.Modele, RENDERGROUP_OPAQUE)
        if not IsValid(eLuge) then return end
        eLuge:SetNoDraw(true)
    end
    local v = pPlayer:GetPos()
    local vF = pPlayer:GetVelocity()
    vF.z = 0
    if vF:LengthSqr() < 400 then vF = Angle(0, pPlayer:EyeAngles().y, 0):Forward() else vF:Normalize() end
    local tr = util.TraceLine({ start = v + Vector(0, 0, 40), endpos = v - Vector(0, 0, 120), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then vF = vF - tr.HitNormal * vF:Dot(tr.HitNormal) end
    eLuge:SetPos(v - Vector(0, 0, L.Siege) + vF * 7.5)    -- assise du modele centree a x = -7,5
    eLuge:SetAngles(vF:Angle())
    eLuge:SetupBones()
    eLuge:DrawModel()
end

-- SUNSET PERF 22/12/2026 : un seul hook pour la luge et les patins (avant : deux par joueur dessine)
local function DessinerLoisir(pPlayer)
    local iMode = SunsetSaisons:LoisirVu(pPlayer)
    if iMode == 0 then return end
    if iMode == LUGE then DessinerUneLuge(pPlayer) elseif iMode == PATINE then DessinerPatins(pPlayer) end
end

-- ---------------------------------------------------------------------------
-- Vue de 3e personne : toujours active sur la luge, et calee sur sa direction
-- ---------------------------------------------------------------------------
local fDernierSuivi = 0

local function EnLuge(pPlayer)
    return IsValid(pPlayer) and pPlayer:GetNW2Int("Saisons.Loisir", 0) == LUGE
end

-- La vue revient d'elle-meme derriere la luge des qu'elle avance : le coureur regarde ainsi devant lui,
-- sur tous les ecrans. A l'arret, la souris reste libre pour choisir ou pousser.
local function SuivreLuge(cmd)
    local fT = RealTime()
    local dt = math.min(fT - fDernierSuivi, 0.1)
    fDernierSuivi = fT
    local pLocal = LocalPlayer()
    if not EnLuge(pLocal) then return end
    local vV = pLocal:GetVelocity()
    vV.z = 0
    if vV:LengthSqr() < 400 then return end
    local a = cmd:GetViewAngles()
    local f = 1 - math.exp(-L.Camera.Suivi * dt)
    a.y = a.y + math.AngleDifference(vV:Angle().y, a.y) * f
    a.p = a.p + (L.Camera.Inclinaison - a.p) * f
    a.r = 0
    cmd:SetViewAngles(a)
end

local function VueLuge(pPlayer, vPos, aAngles, fFov)
    if not EnLuge(pPlayer) then return end
    local vFin = vPos - aAngles:Forward() * L.Camera.Distance + Vector(0, 0, L.Camera.Hauteur)
    local tr = util.TraceLine({ start = vPos, endpos = vFin, mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then vFin = tr.HitPos + tr.HitNormal * 8 end    -- jamais dans la pente, derriere soi
    return { origin = vFin, angles = aAngles, fov = fFov }
end

local function VoirCoureur(pPlayer)
    if EnLuge(pPlayer) then return true end
end

-- ---------------------------------------------------------------------------
-- Son de la glace et petit rappel a l'ecran pour le joueur local
-- ---------------------------------------------------------------------------
local sonGlisse

local function ArreterGlisse()
    if sonGlisse then
        sonGlisse:Stop()
        sonGlisse = nil
    end
end

timer.Create("SunsetSaisons:Glisse", 0.25, 0, function()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or pLocal:GetNW2Int("Saisons.Loisir", 0) ~= PATINE then
        ArreterGlisse()
        return
    end
    if not sonGlisse then
        sonGlisse = CreateSound(pLocal, P.Son)
        if sonGlisse then sonGlisse:PlayEx(0, 100) end
    end
    if sonGlisse then
        local f = math.Clamp(pLocal:GetVelocity():Length2D() / P.VitesseMax, 0, 1)
        sonGlisse:ChangeVolume(f * 0.5 * math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1), 0.25)
        sonGlisse:ChangePitch(85 + f * 30, 0.25)
    end
end)

-- ---------------------------------------------------------------------------
-- Message quand on vise une nacelle : cherche 6 fois par seconde, seulement pres de la roue
-- ---------------------------------------------------------------------------
local bVise = false

-- Chrono de la luge
local colFond, colTexte = Color(0, 0, 0, 170), Color(255, 240, 200)
local colChrono = Color(255, 255, 255)

local function AfficherLuge()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or pLocal:GetNW2Int("Saisons.Loisir", 0) ~= LUGE then return end
    local w = ScrW() / 2
    local fReste = pLocal:GetNW2Float("Saisons.LoisirT", 0) - CurTime()
    if fReste > 0 then
        draw.SimpleTextOutlined(tostring(math.ceil(fReste)), "DermaLarge", w, ScrH() * 0.35, colChrono, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
        return
    end
    local iRatees = pLocal:GetNW2Int("Saisons.LugeRatees", 0)
    local iPorte = math.min(pLocal:GetNW2Int("Saisons.LugePorte", 1), #L.Portes + 1)
    local s = string.format("%.2f s   Porte %d / %d", -fReste + iRatees * L.Penalite, iPorte - 1, #L.Portes)
    if iRatees > 0 then s = s .. string.format("   (%d ratée%s)", iRatees, iRatees > 1 and "s" or "") end
    draw.WordBox(8, w, ScrH() - 150, s, "DermaLarge", colFond, colTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function Viser()
    local pLocal = LocalPlayer()
    bVise = IsValid(pLocal) and pLocal:GetNW2Int("Saisons.Loisir", 0) == 0 and SunsetSaisons:NacelleVisee(pLocal) ~= nil
end

local function AfficherVise()
    if not bVise then return end
    local w, h = ScrW() / 2, ScrH() * 0.58
    draw.WordBox(8, w, h, "E : monter dans la nacelle", "DermaLarge", colFond, colTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- ---------------------------------------------------------------------------
-- Allumage / extinction
-- ---------------------------------------------------------------------------
local function Etat()
    if SunsetSaisons.bHiver then
        timer.Create("SunsetSaisons:Viser", 0.15, 0, Viser)
        hook.Add("HUDPaint", "SunsetSaisons:Viser", AfficherVise)
        hook.Add("HUDPaint", "SunsetSaisons:Luge", AfficherLuge)
        hook.Add("PostPlayerDraw", "SunsetSaisons:Luge", DessinerLoisir)
        hook.Add("CreateMove", "SunsetSaisons:Luge", SuivreLuge)
        hook.Add("CalcView", "SunsetSaisons:Luge", VueLuge)
        hook.Add("ShouldDrawLocalPlayer", "SunsetSaisons:Luge", VoirCoureur)
        hook.Add("PostDrawOpaqueRenderables", "SunsetSaisons:Roue", DessinerRoue)
        hook.Remove("PostPlayerDraw", "SunsetSaisons:Patins")   -- ancien hook, apres un rechargement a chaud
    else
        timer.Remove("SunsetSaisons:Viser")
        hook.Remove("HUDPaint", "SunsetSaisons:Viser")
        hook.Remove("HUDPaint", "SunsetSaisons:Luge")
        hook.Remove("PostPlayerDraw", "SunsetSaisons:Luge")
        hook.Remove("CreateMove", "SunsetSaisons:Luge")
        hook.Remove("CalcView", "SunsetSaisons:Luge")
        hook.Remove("ShouldDrawLocalPlayer", "SunsetSaisons:Luge")
        if IsValid(eLuge) then eLuge:Remove() end
        bVise = false
        hook.Remove("PostDrawOpaqueRenderables", "SunsetSaisons:Roue")
        hook.Remove("PostPlayerDraw", "SunsetSaisons:Patins")
        if IsValid(eRotor) then eRotor:Remove() end
        if IsValid(eNacelle) then eNacelle:Remove() end
        if IsValid(ePatin) then ePatin:Remove() end
    end
end

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Loisirs", Etat)
]=])
A("addons/sunseteasy_saisons/lua/","sunseteasy_saisons/cl_noel.lua",[=[
--[[
    SunsetEasyRP - Saisons
    Client : traineau, feux d'artifice, calendrier de l'Avent, bonnet, carillon du marche

    Rien ne tourne en continu : le traineau et les feux n'existent que pendant leur passage, le
    bonnet n'est dessine que pour ceux qui l'ont, et le carillon ne joue que pres du marche.
]]--

local C = SunsetSaisons.Config
local NO = C.Noel

local M_TRAINEAU, M_FEU, M_AVIS_FEU, M_TEMPETE, M_AVENT, M_AVENT_GAIN, M_BONNET, M_CADEAU = 1, 2, 3, 4, 5, 6, 7, 8
local colTag, colTexte, colGain = Color(214, 48, 49), Color(235, 228, 218), Color(120, 230, 120)

local function Chat(...)
    chat.AddText(colTag, "[Noël] ", colTexte, ...)
end

local function VolumeSons()
    return math.Clamp(SunsetSaisons.CV.sons:GetFloat(), 0, 1)
end

-- ---------------------------------------------------------------------------
-- Traineau : un modele client le temps du passage
-- ---------------------------------------------------------------------------
local tPassage

local function FinTraineau()
    hook.Remove("Think", "SunsetSaisons:Traineau")
    if tPassage then
        if IsValid(tPassage.ent) then tPassage.ent:Remove() end
        if tPassage.son then tPassage.son:Stop() end
    end
    tPassage = nil
end

local function TraineauThink()
    local t = CurTime()
    local p = tPassage
    if not p or t > p.fin then FinTraineau() return end
    -- avance a vitesse constante le long des points du trace, en tournant en douceur dans les virages
    local fD = math.Clamp((t - p.debut) / (p.fin - p.debut), 0, 1) * p.total
    local i = 2
    while i < #p.pts and p.cumul[i] < fD do i = i + 1 end
    local fSeg = p.cumul[i] - p.cumul[i - 1]
    local v = LerpVector(fSeg > 0 and (fD - p.cumul[i - 1]) / fSeg or 1, p.pts[i - 1], p.pts[i])
    v.z = v.z + math.sin(t * 1.3) * 18
    p.ent:SetPos(v)
    p.ang = LerpAngle(math.Clamp(FrameTime() * 2.5, 0, 1), p.ang, (p.pts[i] - p.pts[i - 1]):Angle())
    p.ent:SetAngles(p.ang)
    if p.son then
        local fDist = v:Distance(EyePos())
        p.son:ChangeVolume(math.Clamp(1 - fDist / 4000, 0, 1) * 0.5 * VolumeSons(), 0.2)
    end
end

local function DemarrerTraineau(iRoute, fDebut, fDuree)
    FinTraineau()
    local tR = NO.Traineau.Routes[iRoute]
    if not tR or #tR < 2 then return end
    local ent = ClientsideModel(NO.Traineau.Modele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return end
    ent:SetAngles((tR[2] - tR[1]):Angle())
    ent:SetModelScale(NO.Traineau.Echelle, 0)
    ent:SetPos(tR[1])
    local pLocal = LocalPlayer()
    local son = IsValid(pLocal) and CreateSound(pLocal, NO.Traineau.Son) or nil
    if son then son:PlayEx(0, 100) end
    local tCumul, fTotal = { 0 }, 0
    for i = 2, #tR do
        fTotal = fTotal + tR[i - 1]:Distance(tR[i])
        tCumul[i] = fTotal
    end
    tPassage = { ent = ent, pts = tR, cumul = tCumul, total = fTotal, ang = (tR[2] - tR[1]):Angle(),
        debut = fDebut, fin = fDebut + fDuree, son = son }
    hook.Add("Think", "SunsetSaisons:Traineau", TraineauThink)
end

-- ---------------------------------------------------------------------------
-- Feux d'artifice : pas de tir le plus proche, un seul emetteur partage
-- ---------------------------------------------------------------------------
local MAT_FUSEE = Material("sunseteasy_saisons/neige/fusee")
local tCouleurs = { { 255, 70, 70 }, { 90, 230, 110 }, { 255, 215, 90 }, { 110, 170, 255 }, { 255, 120, 230 }, { 255, 255, 255 } }
local tSonsBoom = { "sunseteasy_saisons/fusee_boom_v2.wav" }

local function SiteProche()
    local vEye, vBest, fBest = EyePos(), nil, math.huge
    for _, v in ipairs(NO.Feux.Sites) do
        local d = v.pos:DistToSqr(vEye)
        if d < fBest then vBest, fBest = v, d end
    end
    return vBest
end

local function Explosion(v, tCol, fTaille)
    local iQualite = SunsetSaisons.CV.feuilles:GetInt()
    local em = ParticleEmitter(v)
    if not em then return end
    local n = NO.Feux.Etincelles[iQualite] or NO.Feux.Etincelles[1]
    for _ = 1, n do
        local p = em:Add(MAT_FUSEE, v)
        if p then
            local vDir = VectorRand()
            vDir:Normalize()
            p:SetVelocity(vDir * math.Rand(0.75, 1) * 520 * fTaille)
            p:SetGravity(Vector(0, 0, -110))
            p:SetAirResistance(90)
            p:SetDieTime(math.Rand(1.4, 2.3))
            p:SetStartSize(math.Rand(42, 62))
            p:SetEndSize(0)
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetColor(tCol[1], tCol[2], tCol[3])
        end
    end
    em:Finish()
    local fVol = VolumeSons()
    if fVol > 0 then
        sound.Play(tSonsBoom[math.random(#tSonsBoom)], v, 95, math.random(90, 110), 0.6 * fVol)
    end
end

-- Forme dessinee : chaque point part du centre et s'ecarte jusqu'a sa place, le dessin grandit sans se
-- deformer. Tournee vers celui qui regarde : chacun la voit de face.
local tNomsFormes = {}

local tFormeNormale = { Taille = NO.Feux.TailleForme, Duree = 2.6, Depart = 0.4, Particule = 30 }

local function ExplosionForme(v, sNom, tR)
    local tForme = SunsetSaisons.FormesFeu[sNom]
    local em = tForme and ParticleEmitter(v)
    if not em then return end
    tR = tR or tFormeNormale
    local vD = (v - EyePos()):Angle():Right()
    local iPas = SunsetSaisons.CV.feuilles:GetInt() >= 2 and 2 or 4
    for _, c in ipairs(tForme) do
        for i = 4, #c - 1, iPas do
            local vO = vD * (c[i] * tR.Taille)
            vO.z = c[i + 1] * tR.Taille
            local p = em:Add(MAT_FUSEE, v + vO * tR.Depart)
            if p then
                p:SetVelocity(vO * ((1 - tR.Depart) / tR.Duree))
                p:SetGravity(Vector(0, 0, -6))
                p:SetDieTime(tR.Duree)
                p:SetStartSize(tR.Particule)
                p:SetEndSize(tR.Particule * 0.5)
                p:SetStartAlpha(255)
                p:SetEndAlpha(0)
                p:SetColor(c[1], c[2], c[3])
            end
        end
    end
    em:Finish()
    local fVol = VolumeSons()
    if fVol > 0 then
        sound.Play(tSonsBoom[math.random(#tSonsBoom)], v, 95, math.random(90, 110), 0.6 * fVol)
    end
end

local function TirerFusee(bGrande)
    if SunsetSaisons.CV.feuilles:GetInt() <= 0 then return end
    local vSite = SiteProche()
    if not vSite then return end
    local vBas = vSite.pos + Vector(math.Rand(-500, 500), math.Rand(-500, 500), 0)
    local bForme = math.random() < NO.Feux.ChanceForme
    local fHaut = bForme and vSite.haut[1] or math.Rand(vSite.haut[1], vSite.haut[2])
    local em = ParticleEmitter(vBas)
    if em then
        local p = em:Add(MAT_FUSEE, vBas)
        if p then
            p:SetVelocity(Vector(0, 0, fHaut / 1.1))
            p:SetDieTime(1.1)
            p:SetStartSize(14)
            p:SetEndSize(6)
            p:SetStartAlpha(255)
            p:SetEndAlpha(200)
            p:SetColor(255, 220, 170)
        end
        em:Finish()
    end
    local fV = VolumeSons()
    if fV > 0 then   -- sifflement du depart, porte moyenne
        sound.Play("sunseteasy_saisons/fusee_depart_v2.wav", vBas, 80, math.random(95, 105), 0.5 * fV)
    end
    local tCol = tCouleurs[math.random(#tCouleurs)]
    timer.Simple(1.1, function()
        if bForme then
            ExplosionForme(vBas + Vector(0, 0, fHaut), tNomsFormes[math.random(#tNomsFormes)])
        else
            Explosion(vBas + Vector(0, 0, fHaut), tCol, bGrande and 1.5 or 1)
        end
    end)
end

for sNom in pairs(SunsetSaisons.FormesFeu or {}) do
    if sNom ~= "bonne_annee" then tNomsFormes[#tNomsFormes + 1] = sNom end
end

-- Bandeau a l'ecran : compteur du 31 decembre (date publiee par le serveur), puis spectacle en cours
local fDebutFeu, fFinFeu, bFeuFinal = 0, 0, false
local colBandeau, colBandeauTexte = Color(14, 18, 44, 210), Color(255, 225, 130)

local function Duree(n)
    n = math.ceil(n)
    if n >= 3600 then return string.format("%d:%02d:%02d", math.floor(n / 3600), math.floor(n / 60) % 60, n % 60) end
    return string.format("%d:%02d", math.floor(n / 60), n % 60)
end

local function BandeauFeu()
    local t = CurTime()
    local sTexte
    if t < fFinFeu then
        if t < fDebutFeu then
            sTexte = (bFeuFinal and "Feu d'artifice final" or "Feu d'artifice") .. " au centre-ville dans " .. Duree(fDebutFeu - t)
        else
            sTexte = (bFeuFinal and "Feu d'artifice final" or "Feu d'artifice") .. " en cours au centre-ville !"
        end
    else
        local fProchain = GetGlobalFloat("SunsetSaisons.FeuProchain", 0)
        if fProchain <= t then return end
        sTexte = (GetGlobalBool("SunsetSaisons.FeuFinal", false) and "Feu d'artifice final" or "Prochain feu d'artifice") ..
            " au centre-ville dans " .. Duree(fProchain - t)
    end
    draw.WordBox(8, ScrW() / 2, 92, sTexte, "DermaLarge", colBandeau, colBandeauTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local function AnnoncerFeu(fDebut, fFin, bFinale)
    fDebutFeu, fFinFeu, bFeuFinal = fDebut, fFin, bFinale == true
end

local fFinBonneAnnee = 0

local function DemarrerFeu(fDebut, fDuree, bFinale)
    local BA = NO.Feux.BonneAnnee
    SunsetSaisons:Crepuscule(fDebut + fDuree + (bFinale and BA.Duree + 2 or 4))
    AnnoncerFeu(fDebut, fDebut + fDuree, bFinale)
    Chat("Le feu d'artifice commence au centre-ville, levez les yeux !")
    timer.Create("SunsetSaisons:Feu", 0.2, 0, function()
        local t = CurTime()
        if t > fDebut + fDuree then
            timer.Remove("SunsetSaisons:Feu")
            return
        end
        if t < fDebut then return end
        -- de plus en plus dense ; salve finale sur les 20 dernieres secondes
        local fReste = fDebut + fDuree - t
        local fChance = fReste < 20 and 0.8 or 0.42
        if math.random() < fChance then TirerFusee(math.random() < (bFinale and 0.3 or 0.12)) end
    end)
    if bFinale then
        -- derniere image du spectacle : BONNE ANNEE 2027 geant dans le ciel, sur le pas de tir le plus proche
        timer.Create("SunsetSaisons:BonneAnnee", math.max(0.1, fDebut + fDuree - 2 - CurTime()), 1, function()
            local vSite = SiteProche()
            if vSite then ExplosionForme(vSite.pos + Vector(0, 0, vSite.haut[1]), "bonne_annee", BA) end
        end)
        fFinBonneAnnee = fDebut + 12
        hook.Add("HUDPaint", "SunsetSaisons:BonneAnnee", function()
            local t = CurTime()
            if t > fFinBonneAnnee then
                hook.Remove("HUDPaint", "SunsetSaisons:BonneAnnee")
                return
            end
            local fA = math.Clamp((fFinBonneAnnee - t) / 2, 0, 1) * 255
            draw.SimpleTextOutlined("BONNE ANNÉE !", "DermaLarge", ScrW() / 2, ScrH() * 0.2, Color(255, 225, 120, fA),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, fA * 0.8))
        end)
    end
end

-- ---------------------------------------------------------------------------
-- Calendrier de l'Avent (menu 100 % Lua : pas de DHTML, qui fait planter les clients 32 bits)
-- ---------------------------------------------------------------------------
local function OuvrirAvent(bOuvert, iJour, iMasque)
    if IsValid(SunsetSaisons.pAvent) then SunsetSaisons.pAvent:Remove() end
    if not bOuvert then
        Chat("Le calendrier de l'Avent n'est ouvert que du 1er au 24 décembre.")
        return
    end
    local pFrame = vgui.Create("DFrame")
    SunsetSaisons.pAvent = pFrame
    pFrame:SetSize(516, 420)
    pFrame:Center()
    pFrame:SetTitle("")
    pFrame:MakePopup()
    pFrame.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(20, 26, 30, 245))
        draw.RoundedBoxEx(8, 0, 0, w, 34, Color(120, 24, 28), true, true, false, false)
        draw.SimpleText("Calendrier de l'Avent", "DermaLarge", 14, 17, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    for i = 1, 24 do
        local bFaite = bit.band(iMasque, bit.lshift(1, i - 1)) ~= 0
        local bAujourdhui = i == iJour
        local p = vgui.Create("DButton", pFrame)
        p:SetPos(12 + ((i - 1) % 6) * 82, 46 + math.floor((i - 1) / 6) * 90)
        p:SetSize(76, 84)
        p:SetText("")
        p:SetEnabled(bAujourdhui and not bFaite)
        p.Paint = function(s, w, h)
            local col = Color(44, 54, 60)
            if bFaite then col = Color(38, 90, 62)
            elseif bAujourdhui then col = s:IsHovered() and Color(216, 62, 62) or Color(176, 42, 44) end
            draw.RoundedBox(6, 0, 0, w, h, col)
            draw.SimpleText(tostring(i), "DermaLarge", w / 2, h / 2 - 6, (i > iJour and not bFaite) and Color(120, 128, 134) or color_white,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if bFaite then
                draw.SimpleText("ouvert", "DermaDefault", w / 2, h - 14, Color(190, 235, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            elseif bAujourdhui then
                draw.SimpleText("ouvrir", "DermaDefault", w / 2, h - 14, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        p.DoClick = function()
            net.Start("SunsetSaisons:AventOuvrir")
            net.SendToServer()
        end
    end
end

-- ---------------------------------------------------------------------------
-- Bonnet de Noel : un seul modele client, deplace sur chaque joueur qui l'a gagne
-- ---------------------------------------------------------------------------
local B = NO.Bonnet
local eBonnet
local DIST_BONNET = 2000 * 2000     -- au-dela, le bonnet fait quelques pixels : on ne le dessine pas

-- Certains skins (John Wick) ont un attachement "eyes" mal oriente : il pointe vers le plafond et le bonnet se couchait
-- sur le visage. On le compare une fois par modele a l'os de la tete ; s'il est de travers, on part de l'os, avec la
-- place habituelle des yeux (la meme sur tous les modeles du jeu).
local YEUX_POS, YEUX_ANG = Vector(3.67, -4.32, 0), Angle(0, -80, -90)
local tDeTravers = {}              -- [modele] = true / false

local function RepereYeux(pPlayer, tAtt, sModele)
    if not sModele or tDeTravers[sModele] == false then return tAtt.Pos, tAtt.Ang end
    local iOs = pPlayer:LookupBone("ValveBiped.Bip01_Head1")
    local mOs = iOs and pPlayer:GetBoneMatrix(iOs)
    if not mOs then return tAtt.Pos, tAtt.Ang end
    if tDeTravers[sModele] == nil then
        -- l'axe X de l'os suit le haut du crane : le haut des yeux doit aller dans le meme sens
        tDeTravers[sModele] = tAtt.Ang:Up():Dot(mOs:GetForward()) < 0.8
        if not tDeTravers[sModele] then return tAtt.Pos, tAtt.Ang end
    end
    return LocalToWorld(YEUX_POS, YEUX_ANG, mOs:GetTranslation(), mOs:GetAngles())
end

-- SUNSET PERF 21/12/2026 : sans bonnet, reverifie 4 fois par seconde (plus a chaque image) ; oeil lu une fois par image ;
-- numero de l'attachement garde par modele ; position calculee sans creer 5 Vector.
local tSansBonnet = setmetatable({}, { __mode = "k" })
local tAttYeux = {}                -- [modele] = numero de l'attachement "eyes"
local iImage, vOeil = -1, nil

local function DessinerBonnet(pPlayer)
    local fNow = RealTime()
    if (tSansBonnet[pPlayer] or 0) > fNow then return end
    if not pPlayer:GetNWBool("Saisons.Bonnet", false) then
        tSansBonnet[pPlayer] = fNow + 0.25
        return
    end
    local n = FrameNumber()
    if n ~= iImage then iImage, vOeil = n, EyePos() end
    if pPlayer:GetPos():DistToSqr(vOeil) > DIST_BONNET then return end
    local sModele = pPlayer:GetModel()
    local iAtt = sModele and tAttYeux[sModele]
    if not iAtt then
        iAtt = pPlayer:LookupAttachment("eyes")
        if iAtt <= 0 then return end
        if sModele then tAttYeux[sModele] = iAtt end
    end
    local tAtt = pPlayer:GetAttachment(iAtt)
    if not tAtt then return end
    if not IsValid(eBonnet) then
        eBonnet = ClientsideModel(B.Modele, RENDERGROUP_OPAQUE)
        if not IsValid(eBonnet) then return end
        eBonnet:SetNoDraw(true)
        if B.Echelle ~= 1 then eBonnet:SetModelScale(B.Echelle, 0) end
    end
    local vYeux, a = RepereYeux(pPlayer, tAtt, sModele)
    -- vYeux + haut * B.Haut - avant * B.Arriere
    local vPose, vAvant = a:Up(), a:Forward()
    vPose:Mul(B.Haut)
    vPose:Add(vYeux)
    vAvant:Mul(B.Arriere)
    vPose:Sub(vAvant)
    eBonnet:SetPos(vPose)
    eBonnet:SetAngles(a)
    eBonnet:SetupBones()
    eBonnet:DrawModel()
end

-- ---------------------------------------------------------------------------
-- Carillon du marche de Noel : une verification par seconde, joue seulement a proximite
-- ---------------------------------------------------------------------------
local MA = NO.Marche
local PA = C.Patinoire
local sonCarillon

local function ArreterCarillon()
    if sonCarillon then
        sonCarillon:Stop()
        sonCarillon = nil
    end
end

local function Carillon()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return end
    local fVol = VolumeSons() * MA.Volume
    local vEye = EyePos()
    local fDist = math.min(MA.Pos:Distance(vEye), PA.Pos:Distance(vEye))     -- aussi autour de la patinoire
    if fDist > MA.RayonSon or fVol <= 0 then
        ArreterCarillon()
        return
    end
    if not sonCarillon then
        sonCarillon = CreateSound(pLocal, MA.Son)
        if sonCarillon then sonCarillon:PlayEx(0, 100) end
    end
    if sonCarillon then sonCarillon:ChangeVolume(fVol * (1 - fDist / MA.RayonSon), 1) end
end

-- ---------------------------------------------------------------------------
-- Messages du serveur
-- ---------------------------------------------------------------------------
net.Receive("SunsetSaisons:Noel", function()
    local n = net.ReadUInt(4)
    if n == M_TRAINEAU then
        local iRoute, fDebut, fDuree = net.ReadUInt(4), net.ReadFloat(), net.ReadFloat()
        DemarrerTraineau(iRoute, fDebut, fDuree)
        Chat("Le traîneau du Père Noël traverse le centre-ville ! Écoute les grelots, il va lâcher des cadeaux.")
    elseif n == M_FEU then
        local fDebut, fDuree, bFinale = net.ReadFloat(), net.ReadFloat(), net.ReadBool()
        DemarrerFeu(fDebut, fDuree, bFinale)
    elseif n == M_AVIS_FEU then
        local bFinale, fDebut = net.ReadBool(), net.ReadFloat()
        AnnoncerFeu(fDebut, fDebut + 1, bFinale)
        Chat(bFinale and "Dernier feu d'artifice dans 5 minutes au centre-ville : rendez-vous pour le passage à la nouvelle année !"
            or "Feu d'artifice dans 5 minutes au centre-ville !")
    elseif n == M_TEMPETE then
        Chat(net.ReadBool() and "Une tempête de neige s'abat sur la ville, prudence sur la route !" or "La tempête se calme.")
    elseif n == M_AVENT then
        local bOuvert, iJour, iMasque = net.ReadBool(), net.ReadUInt(5), net.ReadUInt(24)
        OuvrirAvent(bOuvert, iJour, iMasque)
    elseif n == M_AVENT_GAIN then
        local iJour, iArgent, iCoins = net.ReadUInt(5), net.ReadUInt(20), net.ReadUInt(12)
        surface.PlaySound("sunseteasy_saisons/cadeau_trouve_v2.wav")
        Chat("Case du " .. iJour .. " décembre : ", colGain, "+" .. iArgent .. " €" .. (iCoins > 0 and (" et +" .. iCoins .. " Suncoins") or ""))
    elseif n == M_BONNET then
        Chat(net.ReadString() .. " a trouvé tous les cadeaux et gagne le bonnet de Noël !")
    elseif n == M_CADEAU then
        local v, iArgent = net.ReadVector(), net.ReadUInt(20)
        surface.PlaySound("sunseteasy_saisons/cadeau_trouve_v2.wav")
        Explosion(v + Vector(0, 0, 30), tCouleurs[math.random(#tCouleurs)], 0.2)
        Chat("Cadeau du Père Noël : ", colGain, "+" .. iArgent .. " €")
    end
end)

-- ---------------------------------------------------------------------------
-- Allumage / extinction
-- ---------------------------------------------------------------------------
local bConseil = false

local function Etat()
    if SunsetSaisons.bHiver then
        if not bConseil then
            bConseil = true
            timer.Simple(45, function()
                if SunsetSaisons.bHiver then Chat("Regarde la neige par terre et appuie sur E pour faire une boule de neige !") end
            end)
        end
        hook.Add("PostPlayerDraw", "SunsetSaisons:Bonnet", DessinerBonnet)
    else
        hook.Remove("PostPlayerDraw", "SunsetSaisons:Bonnet")
        FinTraineau()
    end
end

local function Periode(sPeriode)
    if sPeriode == "noel" then
        timer.Create("SunsetSaisons:Carillon", 1, 0, Carillon)
        hook.Add("HUDPaint", "SunsetSaisons:BandeauFeu", BandeauFeu)
    else
        timer.Remove("SunsetSaisons:Carillon")
        hook.Remove("HUDPaint", "SunsetSaisons:BandeauFeu")
        ArreterCarillon()
    end
end

hook.Add("SunsetSaisons.Etat", "SunsetSaisons:Noel", Etat)
hook.Add("SunsetSaisons.Periode", "SunsetSaisons:Noel", Periode)

-- lua refresh : sans ca, l'ancien dessin du bonnet resterait en place jusqu'a la reconnexion
if SunsetSaisons.bHiver then hook.Add("PostPlayerDraw", "SunsetSaisons:Bonnet", DessinerBonnet) end
]=])

