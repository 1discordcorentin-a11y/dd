-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_ark_coupe.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés.
-- ───────────────────────────────────────────────────────────────

-- LE PETIT NUAGE DU CHANGEMENT DE COUPE. Il part un instant avant la nouvelle coiffure (C.VOILE) et cache le passage de
-- l'une a l'autre. Ce sont les bouffees de la fumee d'invocation, seules : son anneau monterait au-dessus de la tete.

local C = ARK_COUPE

local FUMEE = "arkaia_invocation_fumee_c"
local SON   = "slayn/arkaia/arkaia_karatachi/smoke_1.wav"
local LOIN  = 2500 * 2500

-- Valeurs lues dans le PCF : a l'echelle 1, les bouffees naissent 52,5 unites au-dessus du point et couvrent un rayon
-- d'environ 90. A 0,2 : la tete et les cheveux longs.
local ECHELLE, HAUTEUR = 0.2, 52.5
-- A moins de 192 unites, le moteur estompe la fumee pres de ce qu'elle touche : autour d'une tete, elle ne cacherait
-- rien. Le nuage se pose donc un peu en avant de la tete, vers celui qui regarde, et reduit d'autant : il a la meme
-- taille a l'ecran.
local AVANCE, AVANCE_PART = 26, 0.3
-- En premiere personne, une seule bouffee au bord haut de l'image : on voit que ca se passe, sans perdre la vue.
local ECHELLE_YEUX = 0.09

game.AddParticles("particles/arkaia_invocation_fumee.pcf")
PrecacheParticleSystem(FUMEE)

-- La vue du jeu dessine le corps a la premiere personne (ARK_CORPS_PP) : « dessine » ne veut pas dire « vu de dehors ».
local function EnPremierePersonne(ply)
    return ply == LocalPlayer() and (not ply:ShouldDrawLocalPlayer() or (ARK_CORPS_PP ~= nil and ARK_CORPS_PP.Actif()))
end

local function Centre(ply)
    if EnPremierePersonne(ply) then
        local ang = EyeAngles()
        return EyePos() + ang:Forward() * 15 + ang:Up() * 12, ECHELLE_YEUX
    end
    local os = ply:LookupBone("ValveBiped.Bip01_Head1")
    local m = os and ply:GetBoneMatrix(os)
    local taille = ply:GetModelScale()
    local tete = (m and m:GetTranslation() or ply:EyePos()) + Vector(0, 0, 4 * taille)
    local vers = EyePos() - tete
    local loin = vers:Length()
    local avance = math.min(AVANCE * taille, loin * AVANCE_PART)
    vers:Normalize()
    return tete + vers * avance, ECHELLE * taille * (1 - avance / math.max(loin, 1))
end

-- Les bouffees suivent la tete : on peut changer de coupe en marchant.
local bouffees = {}
local function Suivre()
    for p, ply in pairs(bouffees) do
        if not p:IsValid() or not IsValid(ply) then
            bouffees[p] = nil
        elseif ARK_AuraCachee(ply) then
            -- Il se cache pendant le geste : le nuage part avec lui.
            p:StopEmissionAndDestroyImmediately()
            bouffees[p] = nil
        else
            local pos, echelle = Centre(ply)
            pos.z = pos.z - HAUTEUR * echelle
            p:SetControlPoint(0, pos)
        end
    end
    if not next(bouffees) then hook.Remove("Think", "ARK_Coupe_Nuage") end
end

local function Bouffee(ply)
    if not IsValid(ply) or ARK_AuraCachee(ply) then return end
    local pos, echelle = Centre(ply)
    pos.z = pos.z - HAUTEUR * echelle
    local p = CreateParticleSystemNoEntity(FUMEE, pos, angle_zero)
    if not p or not p:IsValid() then return end
    p:SetControlPoint(1, Vector(echelle, 0, 0))
    bouffees[p] = ply
    hook.Add("Think", "ARK_Coupe_Nuage", Suivre)
    timer.Simple(1, function() bouffees[p] = nil end)
end

local function Nuage(ply)
    sound.Play(SON, (Centre(ply)), 60, 115, 0.35)
    Bouffee(ply)
    -- Une bouffee dure 0,3 a 0,5 s : la seconde prend le relais, que le nuage se voie de loin.
    if not EnPremierePersonne(ply) then timer.Simple(C.VOILE, function() Bouffee(ply) end) end
end

net.Receive("ARK_Coupe_Pose", function()
    local idx, coupe, teinte, nuage = net.ReadUInt(16), net.ReadUInt(9), net.ReadString(), net.ReadBool()
    local ply = Entity(idx)
    -- Joueur cache (invisibilite, palourde, autre monde, Kamui) : un nuage trahirait sa position.
    nuage = nuage and IsValid(ply) and not ARK_AuraCachee(ply) and IsValid(ply.ARKHead) and not ply.ARKHead:GetNoDraw()
        and ply:GetPos():DistToSqr(EyePos()) < LOIN
    if nuage then Nuage(ply) end
    ARK_PoserCoiffure(idx, coupe, teinte, nuage and C.VOILE or 0)
end)

