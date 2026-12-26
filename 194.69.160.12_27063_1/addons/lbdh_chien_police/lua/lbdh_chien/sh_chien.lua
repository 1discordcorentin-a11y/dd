-- oink.industries
-- lua source: addons/lbdh_chien_police/lua/lbdh_chien/sh_chien.lua
--[[----------------------------------------------------------------------------
    Chien de police : réglages et animation (partagé)
------------------------------------------------------------------------------]]

local C = LBDH_Chien

C.Modele = "models/lbdh/chien/berger_allemand.mdl"
C.Arme = "weapon_lbdh_chien"

-- Grades SAM qui ont accès aux jobs (sa demande : Premium seulement).
C.GroupesVIP = {
    ["premium"]      = true, -- Premium (boutique Tebex, nom moderne)
    ["prenium_gold"] = true, -- Premium Gold (grade historique)
}

-- Boîte de collision : un berger allemand fait ~40 u au sommet de la tête,
-- ~22 u couché. Les valeurs humaines sont remises en quittant le job.
C.Hull      = { Vector(-13, -13, 0), Vector(13, 13, 40) }
C.HullDuck  = { Vector(-13, -13, 0), Vector(13, 13, 22) }
C.Vue       = Vector(0, 0, 34)
C.VueDuck   = Vector(0, 0, 19)
C.HumainHull     = { Vector(-16, -16, 0), Vector(16, 16, 72) }
C.HumainHullDuck = { Vector(-16, -16, 0), Vector(16, 16, 36) }
C.HumainVue      = Vector(0, 0, 64)
C.HumainVueDuck  = Vector(0, 0, 28)

-- Séquences du modèle et vitesse au sol à la cadence 1 (sh_poses.lua).
C.Sol = { walk = 48, run = 150, sneak = 40 }
C.SeuilTrot = 110 -- u/s : au-delà, le chien trotte

-- Sons (CS:S, recopiés dans le pack de contenu sous sound/lbdh/chien/).
sound.Add({
    name = "LBDH.Chien.Aboi", channel = CHAN_VOICE, volume = 1.0, level = 85, pitch = { 94, 106 },
    sound = { "lbdh/chien/aboi1.wav", "lbdh/chien/aboi2.wav", "lbdh/chien/aboi3.wav",
              "lbdh/chien/aboi4.wav", "lbdh/chien/aboi5.wav", "lbdh/chien/aboi6.wav" },
})
sound.Add({
    name = "LBDH.Chien.Grogne", channel = CHAN_VOICE, volume = 0.9, level = 72, pitch = { 92, 104 },
    sound = { "lbdh/chien/grogne1.wav", "lbdh/chien/grogne2.wav", "lbdh/chien/grogne3.wav" },
})

function C.EstChien(ply)
    if not IsValid(ply) then return false end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and job.chienPolice == true
end

function C.EstVIP(ply)
    return IsValid(ply) and C.GroupesVIP[string.lower(ply:GetUserGroup() or "")] == true
end

--[[ Boîte de collision et hauteur des yeux : appelé par le serveur à
     l'apparition et par le client pour son propre joueur (prédiction). ]]
function C.Corps(ply, chien)
    if chien then
        ply:SetHull(C.Hull[1], C.Hull[2])
        ply:SetHullDuck(C.HullDuck[1], C.HullDuck[2])
        ply:SetViewOffset(C.Vue)
        ply:SetViewOffsetDucked(C.VueDuck)
        ply.LBDH_ChienCorps = true
    elseif ply.LBDH_ChienCorps then
        ply:SetHull(C.HumainHull[1], C.HumainHull[2])
        ply:SetHullDuck(C.HumainHullDuck[1], C.HumainHullDuck[2])
        ply:SetViewOffset(C.HumainVue)
        ply:SetViewOffsetDucked(C.HumainVueDuck)
        ply.LBDH_ChienCorps = nil
    end
end

--[[----------------------------------------------------------------------------
    Animation : le modèle a ses propres séquences (idle, walk, run, sneak,
    sit, lie). Ctrl = se coucher (avancer accroupi = pas furtif), R = assis.
------------------------------------------------------------------------------]]

local function Sequence(ply, nom)
    local mdl = ply:GetModel()
    if ply.LBDH_ChienMdl ~= mdl then
        ply.LBDH_ChienMdl = mdl
        ply.LBDH_ChienSeq = {}
    end
    local id = ply.LBDH_ChienSeq[nom]
    if id == nil then
        id = ply:LookupSequence(nom)
        ply.LBDH_ChienSeq[nom] = id
    end
    return id
end

local function Choisir(ply, vitesse)
    if not ply:OnGround() and ply:WaterLevel() < 2 then return "run" end
    if ply:Crouching() then return vitesse > 8 and "sneak" or "lie" end
    if vitesse > C.SeuilTrot then return "run" end
    if vitesse > 8 then return "walk" end
    if ply:GetNW2Bool("LBDH_ChienAssis", false) then return "sit" end
    return "idle"
end

hook.Add("CalcMainActivity", "LBDH_Chien_Animation", function(ply, vel)
    if not C.EstChien(ply) then return end
    local nom = Choisir(ply, vel:Length2D())
    local seq = Sequence(ply, nom)
    if not seq or seq < 0 then return end -- modèle absent : animations humaines
    ply.LBDH_ChienAllure = nom
    return ACT_MP_STAND_IDLE, seq
end)

hook.Add("UpdateAnimation", "LBDH_Chien_Animation", function(ply, vel)
    if not C.EstChien(ply) or not ply.LBDH_ChienAllure then return end
    local sol = C.Sol[ply.LBDH_ChienAllure]
    local rate = 1
    if sol then
        rate = math.Clamp(vel:Length2D() / sol, 0.4, 2.2)
    end
    ply:SetPlaybackRate(rate)
    return true
end)

-- Pas de chien : les pas humains, en plus doux et plus aigus.
hook.Add("PlayerFootstep", "LBDH_Chien_Pas", function(ply, pos, pied, son, volume)
    if not C.EstChien(ply) then return end
    if CLIENT then
        ply:EmitSound(son, 58, 135, volume * 0.35)
    end
    return true
end)

