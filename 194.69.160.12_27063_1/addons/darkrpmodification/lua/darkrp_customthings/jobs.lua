-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/jobs.lua
-- doit référencer "Spawn"/"Civil" (catégories inexistantes -> jobs non enregistrés).
--[[---------------------------------------------------------------------------
DarkRP custom jobs
---------------------------------------------------------------------------
This file contains your custom jobs.
This file should also contain jobs from DarkRP that you edited.

Note: If you want to edit a default DarkRP job, first disable it in darkrp_config/disabled_defaults.lua
      Once you've done that, copy and paste the job to this file and edit it.

The default jobs can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/jobrelated.lua

For examples and explanation please visit this wiki page:
https://darkrp.miraheze.org/wiki/DarkRP:CustomJobFields

Add your custom jobs under the following line:
---------------------------------------------------------------------------]]
-- Alors pour l'addon déguisement il vous faut (t'sais le mec qui se prend pour cyril lignac) :
-- showInDisguiseKit = true, -- false si tu le veux pas dans le menu déguisement
-- prefix = "le préfix avant le nom du job"
-- Void


--[[---------------------------------------------------------------------------
Jobs adaptés au F4 SANS RankCategories.
Chemin : F4 -> Alliés/Axe -> Régiment -> tous les jobs du régiment.
---------------------------------------------------------------------------]]

-- ====== ACCÈS STAFF (SAM) ======
-- Hiérarchie 2026 (lbdh_staff_ranks) : noms ASCII, minuscules, sans espaces.
-- "admin" est le rang technique natif dont hérite administrateur.
-- Les ANIMATEURS ne sont PAS staff : ils sont exclus volontairement.
local LBDH_STAFF_GROUPS = {
    ["helpeur"]           = true,
    ["moderateur"]        = true,
    ["administrateur"]    = true,
    ["super_admin"]       = true,
    ["admin"]             = true,
    ["superadmin"]        = true,
    ["developpeur"]       = true,
}

local function LBDH_IsStaff(ply)
    if not IsValid(ply) then return false end

    local group = string.lower(ply:GetUserGroup() or "")
    -- Jamais la branche animation (animateur*, responsable_animation).
    if string.find(group, "anim", 1, true) then return false end
    if LBDH_STAFF_GROUPS[group] then return true end

    -- Filet de sécurité : admin natif (couvre un futur rang hérité d'admin).
    if ply:IsAdmin() or ply:IsSuperAdmin() then return true end
    return false
end


-- ============================================================================
-- CAP DE SLOTS PAR RÉGIMENT (aviation)
-- Le champ `max` de DarkRP est PAR JOB (par grade). Pour plafonner un régiment
-- ENTIER, tous grades confondus, on utilise un customCheck qui compte les joueurs
-- présents dans toutes les teams du régiment et refuse au-delà du plafond.
-- On EXCLUT le joueur qui tente de rejoindre, pour qu'un changement de grade
-- INTERNE au régiment (déjà dedans) ne soit jamais bloqué. Vérifié côté serveur.
-- ============================================================================
local LBDH_AVIATION_SLOTS = 4

-- teamGlobals : liste des NOMS des variables globales TEAM_* du régiment. On les
-- résout au runtime (via _G) car toutes les teams ne sont pas encore définies au
-- moment où ce customCheck est attaché au premier grade du régiment.
local function LBDH_RegimentSlotCap(teamGlobals, cap)
    return function(ply)
        if not IsValid(ply) then return true end

        local ids = {}
        for _, name in ipairs(teamGlobals) do
            local id = _G[name]
            if id ~= nil then ids[id] = true end
        end

        local count = 0
        for _, p in ipairs(player.GetAll()) do
            if p ~= ply and ids[p:Team()] then
                count = count + 1
            end
        end
        return count < cap
    end
end

local USAAF_TEAMS = {
    "TEAM_USAAF_EN", "TEAM_USAAF_JNCO", "TEAM_USAAF_SNCO", "TEAM_USAAF_CO", "TEAM_USAAF_GO",
}
local LUFTWAFFE_TEAMS = {
    "TEAM_LW_MANN", "TEAM_LW_UFFZ", "TEAM_LW_UFFZP", "TEAM_LW_OFFZ", "TEAM_LW_GEN",
}


TEAM_SPAWN = DarkRP.createJob("Spawn", {
    color = Color(200, 200, 200),
    model = {
        "models/player/group01/male_02.mdl"
    },
    description = [[]],
    weapons = {},
    command = "spawn",
    max = 0,
    category = "Au spawn",
    salary = 0,
    admin = 0,
    vote = false,
    hasLicense = false,
    sortOrder = 1,
    props_limit = 0,
    showInDisguiseKit = false,
    prefix = "",

    icon = "materials/f4/grades/civil_spawn.png",
})

-- Job AFK (05/10, sa demande : « un job AFK qui donne 15 points par heure ») : pour rester connecte sans jouer.
-- Points de caisses au temps de jeu meme sans bouger (lbdh_caisses, sv_temps.lua : isAFK, C.TempsDeJeu.afk) ;
-- fige au spawn, ni degats recus ni infliges, pas de vehicule (lbdh_config, lbdh_job_afk.lua). Apparition : celle du spawn,
-- ou un point a lui (/setspawn afk, a l'endroit voulu).
TEAM_AFK = DarkRP.createJob("AFK Farm", {
    color = Color(150, 150, 150),
    model = {
        "models/player/group01/male_02.mdl"
    },
    description = [[En pause : tu restes figé au spawn, connecté sans jouer, et tu gagnes des points de caisses (15 par heure). Ni dégâts, ni véhicules. Reprends un job (F4) pour jouer.]],
    weapons = {},
    command = "afk",
    max = 0,
    category = "Au spawn",
    salary = 0,
    admin = 0,
    vote = false,
    hasLicense = false,
    sortOrder = 2,
    props_limit = 0,
    showInDisguiseKit = false,
    prefix = "AFK Farm",
    isAFK = true,

    icon = "materials/f4/grades/civil_spawn.png",
})

TEAM_STAFF = DarkRP.createJob("Staff", {
    color = Color(52, 110, 255),
    model = {
        "models/player/gman_high.mdl"
    },
    description = [[Staff]],
    weapons = {},
    command = "staff",
    max = 0,
    salary = 0,
    admin = 0,
    vote = false,
    category = "Staff",
    hasLicense = false,
    sortOrder = 1,
    props_limit = 100,
	canSeeHealth = true,
    showInDisguiseKit = false,
    prefix = "Staff",
    isStaff = true, -- affichage dans l'onglet Staff du F4
    customCheck = function(ply) return LBDH_IsStaff(ply) end, -- réservé au staff (Helpeur et au-dessus, SAM)
    CustomCheckFailMsg = "Réservé au staff.",
    PlayerSpawn = function(ply)
		if SERVER then ply:GodEnable() end
	end,

    icon = "materials/f4/grades/jobstaff.png",
})
-- =========================================================
-- ALLEMANDS
-- =========================================================

TEAM_GER_SPECIALITE_MG = DarkRP.createJob("Specialite ALL - MG", {
color = Color(70, 70, 70, 255),
model = {
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
},
description = "Vous êtes un mitrailleur d'une escouade d'infanterie allemande. Votre rôle est de soutenir votre groupe avec la puissance de feu de vôtre arme. Vous êtes le pilier des tactiques d'infanterie allemande.",
weapons = {},
command = "specialite_all_mg",
prefix = "37.", -- tag d'unite ; le joueur ecrit le reste avec /name
max = 0,
salary = 0,
admin = 0,
vote = false,
icon = "materials/f4/grades/lmg.png",
hasLicense = false,
canParachute = true,
category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
canDemote = false,
squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
})

TEAM_GER_SPECIALITE_FUNKER = DarkRP.createJob("Specialite ALL - Funker", {
color = Color(70, 70, 70, 255),
model = {
    "models/hts/comradebear/pm0v3/player/wss/signals/en/m40_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/signals/en/m40_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/signals/en/m40_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/signals/nco/m40_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/signals/nco/m40_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/signals/nco/m40_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
},
description = "Vous êtes le transmetteur radio de l'escouade. Votre objectif est de relayer les informations entre les chefs d'escouade et le commandement.",
weapons = {},
command = "specialite_all_funker",
prefix = "37.", -- tag d'unite ; le joueur ecrit le reste avec /name
max = 0,
salary = 0,
admin = 0,
vote = false,
hasLicense = false,
canParachute = true,
regiment = "37. Panzergrenadier-Regiment",
icon = "materials/f4/grades/radio.png",
side = "ALL",
sortOrder = 101,
category = "37. Panzergrenadier-Regiment",
canDemote = false,
squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
})

TEAM_GER_SPECIALITE_STURMTRUPP = DarkRP.createJob("Specialite ALL - Sturmtrupp", {
color = Color(70, 70, 70, 255),
-- Uniquement les tenues Fallschirmjager (memes modeles que le job ✠
-- Fallschirmjager / fsm60) : c'est un role d'escouade reserve aux
-- parachutistes. Les modeles d'infanterie de ligne ont ete retires
-- volontairement, ne pas les remettre.
model = {
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
},
description = "Vous êtes le grenadier d'assaut de l'escouade. Votre objectif est de percer les défenses ennemies pour votre escouade lors des incursions.",
weapons = {},
command = "specialite_all_sturm",
prefix = "37.", -- tag d'unite ; le joueur ecrit le reste avec /name
-- RETIRÉ le 11/10 (sa demande) : ce rôle d'assaut vient de l'ancienne formule,
-- celle des parachutistes, et faisait doublon avec « Sturmtruppe ».
-- On ne supprime PAS le createJob : DarkRP numérote les jobs dans l'ordre des
-- appels, et retirer celui-ci décalerait le numéro de tous les suivants — or FPP
-- range ses restrictions d'outils par numéro, en base (voir l'en-tête des
-- emplacements d'événement). L'emplacement reste donc en place : plus personne ne
-- peut le prendre, et le F4 ne l'affiche plus à personne.
customCheck = function() return false end,
CustomCheckFailMsg = "Rôle retiré : prenez « Sturmtruppe ».",
f4Hidden = true, -- le F4 ne lit pas customCheck (fonction, pas envoyée au client)
max = 0,
salary = 0,
admin = 0,
vote = false,
hasLicense = false,
canParachute = true,
icon = "materials/f4/grades/grenade.png",
regiment = "37. Panzergrenadier-Regiment",
side = "ALL",
sortOrder = 102,
category = "37. Panzergrenadier-Regiment",
canDemote = false,
squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
-- Specialite d'ESCOUADE (Sturmtruppe Fallschirmjager), reservee aux
-- parachutistes : meme nature que Funker ou MG, pas une specialite a
-- progression. Ne pas lui remettre `level` ni `specialityGroup`, sinon l'addon
-- lbdh_specialites la reprendrait comme specialite a paliers.
})

-- Remplace l'ancien "Specialite ALL - Medic" (Sanitater) : le medic n'est plus un
-- role d'escouade. Meme emplacement dans le fichier volontairement, pour ne pas
-- decaler les index de team de tous les jobs suivants.
TEAM_GER_SPECIALITE_STURMTRUPPE = DarkRP.createJob("Specialite ALL - Sturmtruppe", {
color = Color(70, 70, 70, 255),
-- Memes tenues que le job de specialite Panzer Jager (infanterie de ligne) :
-- c'est le pendant "ligne" du Sturmtrupp Fallschirmjager, qui lui garde ses
-- tenues parachutistes.
model = {
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_06.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
    "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
    "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
},
description = "Vous êtes le grenadier d'assaut de l'escouade. Votre objectif est de percer les défenses ennemies pour votre escouade lors des incursions.",
weapons = {},
command = "specialite_all_sturmtruppe",
prefix = "37.", -- tag d'unite ; le joueur ecrit le reste avec /name
max = 0,
salary = 0,
admin = 0,
vote = false,
hasLicense = false,
canParachute = true,
regiment = "37. Panzergrenadier-Regiment",
side = "ALL",
icon = "materials/f4/grades/grenade.png",
sortOrder = 103,
category = "37. Panzergrenadier-Regiment",
canDemote = false,
squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
-- Specialite d'ESCOUADE, pas une specialite a progression : ne pas lui remettre
-- `level` ni `specialityGroup` (l'addon lbdh_specialites la reprendrait comme
-- specialite a paliers, et le soldbuch la compterait comme job medical).
})

-- =========================================================
-- US
-- =========================================================

TEAM_US_SPECIALITE_MG = DarkRP.createJob("Specialite US - Machine Gunner", {
color = Color(45, 75, 110, 255),
model = {
    "models/combat/infantry/en/m37_s1_01.mdl",
    "models/combat/infantry/en/m37_s1_04.mdl",
    "models/combat/infantry/en/m37_s1_06.mdl",
    "models/combat/infantry/en/m41_s1_01.mdl",
    "models/combat/infantry/en/m41_s1_04.mdl",
    "models/combat/infantry/en/m41_s1_06.mdl",
    "models/models/usarmy_ranger_m41_01.mdl",
    "models/models/usarmy_ranger_m41_02.mdl",
    "models/models/usarmy_ranger_m41_03.mdl",
    "models/models/m43_01.mdl",
    "models/models/m43_02.mdl",
    "models/models/m43_03.mdl",
    "models/combat/infantry/nco/m37_s1_01.mdl",
    "models/combat/infantry/nco/m37_s1_04.mdl",
    "models/combat/infantry/nco/m37_s1_06.mdl",
    "models/combat/infantry/nco/m41_s1_01.mdl",
    "models/combat/infantry/nco/m41_s1_04.mdl",
    "models/combat/infantry/nco/m41_s1_06.mdl",
    "models/lbdh/manteau/manteau_us_01.mdl",
    "models/lbdh/manteau/manteau_us_04.mdl",
    "models/lbdh/manteau/manteau_us_06.mdl"
},
description = "Vous êtes le mitrailleur de l'escouade américaine. Votre objectif est de soutenir l'escouade avec votre puissance de feu importante. Vous êtes un pilier de la tactique d'infanterie américaine.",
weapons = {},
command = "specialite_us_mg",
prefix = "41st", -- tag d'unite ; le joueur ecrit le reste avec /name
max = 0,
salary = 0,
admin = 0,
vote = false,
hasLicense = false,
canParachute = true,
icon = "materials/f4/grades/lmg.png",
regiment = "41st Armored Infantry Regiment (2nd Armored)",
side = "US",
sortOrder = 100,
category = "41st Armored Infantry Regiment (2nd Armored)",
canDemote = false,
squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
})

TEAM_US_SPECIALITE_RADIOMAN = DarkRP.createJob("Specialite US - Radioman", {
color = Color(45, 75, 110, 255),
model = {
    "models/combat/radio/en/m41_s1_01.mdl",
    "models/combat/radio/en/m41_s1_04.mdl",
    "models/combat/radio/en/m41_s1_06.mdl",
    "models/combat/infantry/en/m37_s1_01.mdl",
    "models/combat/infantry/en/m37_s1_04.mdl",
    "models/combat/infantry/en/m37_s1_06.mdl",
    "models/combat/infantry/en/m41_s1_01.mdl",
    "models/combat/infantry/en/m41_s1_04.mdl",
    "models/combat/infantry/en/m41_s1_06.mdl",
    "models/models/usarmy_ranger_m41_01.mdl",
    "models/models/usarmy_ranger_m41_02.mdl",
    "models/models/usarmy_ranger_m41_03.mdl",
    "models/models/m43_01.mdl",
    "models/models/m43_02.mdl",
    "models/models/m43_03.mdl",
    "models/lbdh/manteau/manteau_us_01.mdl",
    "models/lbdh/manteau/manteau_us_04.mdl",
    "models/lbdh/manteau/manteau_us_06.mdl"
},
description = "Vous êtes le transmetteur radio de l'escouade. Votre objectif est de relayer les informations entre les chefs d'escouade et le commandement.",
weapons = {},
command = "specialite_us_radio",
prefix = "41st", -- tag d'unite ; le joueur ecrit le reste avec /name
max = 0,
salary = 0,
admin = 0,
vote = false,
hasLicense = false,
icon = "materials/f4/grades/radio.png",
canParachute = true,
regiment = "41st Armored Infantry Regiment (2nd Armored)",
side = "US",
sortOrder = 101,
category = "41st Armored Infantry Regiment (2nd Armored)",
canDemote = false,
squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
})

TEAM_US_SPECIALITE_ASSAULT = DarkRP.createJob("Specialite US - Assault", {
color = Color(45, 75, 110, 255),
-- Uniquement les tenues aeroportees de la 506e : c'est un role d'escouade
-- reserve aux parachutistes. Les modeles d'infanterie de ligne (m41/m37) ont ete
-- retires volontairement, ne pas les remettre.
model = {
    "models/combat/infantry/en/m37_s1_01.mdl",
    "models/combat/infantry/en/m37_s1_04.mdl",
    "models/combat/infantry/en/m37_s1_06.mdl",
    "models/combat/infantry/en/m41_s1_01.mdl",
    "models/combat/infantry/en/m41_s1_04.mdl",
    "models/combat/infantry/en/m41_s1_06.mdl",
    "models/models/usarmy_ranger_m41_01.mdl",
    "models/models/usarmy_ranger_m41_02.mdl",
    "models/models/usarmy_ranger_m41_03.mdl",
    "models/models/m43_01.mdl",
    "models/models/m43_02.mdl",
    "models/models/m43_03.mdl",
    "models/lbdh/manteau/manteau_us_01.mdl",
    "models/lbdh/manteau/manteau_us_04.mdl",
    "models/lbdh/manteau/manteau_us_06.mdl"
},
description = "Vous êtes le grenadier d'assaut de l'escouade. Votre objectif est de percer les défenses ennemies pour votre escouade lors des incursions.",
weapons = {},
command = "specialite_us_assault",
prefix = "41st", -- tag d'unite ; le joueur ecrit le reste avec /name
-- RETIRÉ le 11/10 (sa demande) : ce rôle d'assaut vient de l'ancienne formule,
-- celle des parachutistes, et faisait doublon avec « Grenadier ».
-- On ne supprime PAS le createJob : DarkRP numérote les jobs dans l'ordre des
-- appels, et retirer celui-ci décalerait le numéro de tous les suivants — or FPP
-- range ses restrictions d'outils par numéro, en base (voir l'en-tête des
-- emplacements d'événement). L'emplacement reste donc en place : plus personne ne
-- peut le prendre, et le F4 ne l'affiche plus à personne.
customCheck = function() return false end,
CustomCheckFailMsg = "Rôle retiré : prenez « Grenadier ».",
f4Hidden = true, -- le F4 ne lit pas customCheck (fonction, pas envoyée au client)
max = 0,
salary = 0,
admin = 0,
vote = false,
hasLicense = false,
canParachute = true,
icon = "materials/f4/grades/grenade.png",
regiment = "41st Armored Infantry Regiment (2nd Armored)",
side = "US",
sortOrder = 102,
category = "41st Armored Infantry Regiment (2nd Armored)",
canDemote = false,
squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
-- Specialite d'ESCOUADE (Airborn Assault), reservee aux parachutistes : meme
-- nature que Radioman ou MG, pas une specialite a progression. Ne pas lui
-- remettre `level` ni `specialityGroup`, sinon l'addon lbdh_specialites la
-- reprendrait comme specialite a paliers.
})

-- Remplace l'ancien "Specialite US - Combat Medic" : le medic n'est plus un role
-- d'escouade. Meme emplacement dans le fichier volontairement, pour ne pas
-- decaler les index de team de tous les jobs suivants.
TEAM_US_SPECIALITE_GRENADIER = DarkRP.createJob("Specialite US - Grenadier", {
color = Color(45, 75, 110, 255),
-- Memes tenues que le job de specialite Anti-Tank (infanterie de ligne) : c'est
-- le pendant "ligne" de l'Assault Airborne, qui lui garde ses tenues
-- parachutistes.
model = {
    "models/combat/infantry/en/m37_s1_01.mdl",
    "models/combat/infantry/en/m37_s1_04.mdl",
    "models/combat/infantry/en/m37_s1_06.mdl",
    "models/combat/infantry/en/m41_s1_01.mdl",
    "models/combat/infantry/en/m41_s1_04.mdl",
    "models/combat/infantry/en/m41_s1_06.mdl",
    "models/models/usarmy_ranger_m41_01.mdl",
    "models/models/usarmy_ranger_m41_02.mdl",
    "models/models/usarmy_ranger_m41_03.mdl",
    "models/models/m43_01.mdl",
    "models/models/m43_02.mdl",
    "models/models/m43_03.mdl",
    "models/combat/infantry/nco/m37_s1_01.mdl",
    "models/combat/infantry/nco/m37_s1_04.mdl",
    "models/combat/infantry/nco/m37_s1_06.mdl",
    "models/combat/infantry/nco/m41_s1_01.mdl",
    "models/combat/infantry/nco/m41_s1_04.mdl",
    "models/combat/infantry/nco/m41_s1_06.mdl",
    "models/lbdh/manteau/manteau_us_01.mdl",
    "models/lbdh/manteau/manteau_us_04.mdl",
    "models/lbdh/manteau/manteau_us_06.mdl"
},
description = "Vous êtes le grenadier d'assaut de l'escouade. Votre objectif est de percer les défenses ennemies pour votre escouade lors des incursions.",
weapons = {},
command = "specialite_us_grenadier",
prefix = "41st", -- tag d'unite ; le joueur ecrit le reste avec /name
max = 0,
salary = 0,
admin = 0,
vote = false,
hasLicense = false,
canParachute = true,
regiment = "41st Armored Infantry Regiment (2nd Armored)",
side = "US",
icon = "materials/f4/grades/grenade.png",
sortOrder = 103,
category = "41st Armored Infantry Regiment (2nd Armored)",
canDemote = false,
squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
-- Specialite d'ESCOUADE, pas une specialite a progression : ne pas lui remettre
-- `level` ni `specialityGroup` (l'addon lbdh_specialites la reprendrait comme
-- specialite a paliers, et le soldbuch la compterait comme job medical).
})

TEAM_LBDH_US_ANTITANK_0 = DarkRP.createJob("✪ Anti-Tank", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un soldat armé d'un lance roquettes antichar. Votre objectif est de trouver les véhicules blindés ennemis et de les détruire.]],
    weapons = {},
    command = "us_antitank_0",
    max = 0,   -- illimite, comme les autres specialites d'escouade (MG, Radioman...)
    salary = 120,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 10,
    prefix = "41st",
    icon = "materials/f4/grades/at.png",
    -- Job simple, sans progression : il s'affiche et se joue comme Machine
    -- Gunner ou Radioman. Ses 3 anciens paliers (Niveau 15/45/75) ont ete
    -- supprimes ; ne pas remettre `level` ni `specialityGroup` ici, sinon
    -- l'addon lbdh_specialites le reprendrait comme specialite.
    -- La limite de 2 par faction est simplement le `max` ci-dessus.
    squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})


TEAM_LBDH_US_ENGINEER_0 = DarkRP.createJob("✪ Engineer", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un soldat du génie militaire. Vous constituez des défenses avancés avec du matériel spécial afin d'enrayer la progression ennemie.]],
    weapons = {},
    command = "us_engineer_0",
    max = 2,
    salary = 120,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 20,
    level = 0,
    prefix = "41st",
    icon = "materials/f4/grades/enginer.png",
    specialityGroup = "us_engineer",
    specialityTitle = "Engineer",
    specialityStage = "Base",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 55,
})


TEAM_LBDH_US_ENGINEER_15 = DarkRP.createJob("✪ Engineer · Niveau 15", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un soldat du génie militaire. Vous constituez des défenses avancés avec du matériel spécial afin d'enrayer la progression ennemie.]],
    weapons = {},
    command = "us_engineer_15",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 140,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 21,
    level = 15,
    prefix = "41st",
    icon = "materials/f4/grades/enginer.png",
    specialityGroup = "us_engineer",
    specialityTitle = "Engineer",
    specialityStage = "Avancé",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 55,
})


TEAM_LBDH_US_ENGINEER_45 = DarkRP.createJob("✪ Engineer · Niveau 45", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un soldat du génie militaire. Vous constituez des défenses avancés avec du matériel spécial afin d'enrayer la progression ennemie.]],
    weapons = {},
    command = "us_engineer_45",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 165,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 22,
    level = 45,
    prefix = "41st",
    icon = "materials/f4/grades/enginer.png",
    specialityGroup = "us_engineer",
    specialityTitle = "Engineer",
    specialityStage = "Vétéran",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 55,
})


TEAM_LBDH_US_ENGINEER_75 = DarkRP.createJob("✪ Engineer · Niveau 75", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un soldat du génie militaire. Vous constituez des défenses avancés avec du matériel spécial afin d'enrayer la progression ennemie.]],
    weapons = {},
    command = "us_engineer_75",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 190,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 23,
    level = 75,
    prefix = "41st",
    icon = "materials/f4/grades/enginer.png",
    specialityGroup = "us_engineer",
    specialityTitle = "Engineer",
    specialityStage = "Élite",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 55,
})


TEAM_LBDH_US_OBSERVER = DarkRP.createJob("✪ Observer", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un soldat des troupes de reconnaissance. Votre objectif est de vous infiltrer dans les lignes ennemies avec votre tireur de précision afin de prendre des informations et d'effectuer des éliminations de cibles prioritaires. Vous évoluez en duo et dirigez le groupe afin de donner des ordres à votre tireur.]],
    weapons = {},
    command = "us_observer",
    max = 1,
    salary = 120,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 30,
    level = 0,
    prefix = "41st",
    icon = "materials/f4/grades/observer.png",
    specialityGroup = "us_recon",
    specialityTitle = "Recon",
    specialityStage = "Observer",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 15,
})


TEAM_LBDH_US_MARKSMAN = DarkRP.createJob("✪ Marksman", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un soldat des troupes de reconnaissance. Votre objectif est de vous infiltrer dans les lignes ennemies avec votre observateur afin d'effectuer de la prise d'information et des éliminations de cibles prioritaires avec votre fusil à lunette. Vous évoluez en duo et suivez strictement les ordres de votre observateur.]],
    weapons = {},
    command = "us_marksman",
    max = 1,
    salary = 120,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 31,
    level = 0,
    prefix = "41st",
    icon = "materials/f4/grades/sniper.png",
    specialityGroup = "us_recon",
    specialityTitle = "Recon",
    specialityStage = "Marksman",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 15,
})


TEAM_LBDH_US_ARTILLERY_0 = DarkRP.createJob("✪ Artillery", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un opérateur d'artillerie. Votre objectif est de fournir une puissance de feu conséquente à votre commandement pour détruire les positions ennemies afin de renverser le cours de la bataille.]],
    weapons = {},
    command = "us_artillery_0",
    max = 2,
    salary = 120,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 40,
    level = 0,
    prefix = "41st",
    icon = "materials/f4/grades/artillery.png",
    specialityGroup = "us_artillery",
    specialityTitle = "Artillery",
    specialityStage = "Base",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})


TEAM_LBDH_US_ARTILLERY_15 = DarkRP.createJob("✪ Artillery · Niveau 15", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un opérateur d'artillerie. Votre objectif est de fournir une puissance de feu conséquente à votre commandement pour détruire les positions ennemies afin de renverser le cours de la bataille.]],
    weapons = {},
    command = "us_artillery_15",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 140,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 41,
    level = 15,
    prefix = "41st",
    icon = "materials/f4/grades/artillery.png",
    specialityGroup = "us_artillery",
    specialityTitle = "Artillery",
    specialityStage = "Avancé",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})


TEAM_LBDH_US_ARTILLERY_45 = DarkRP.createJob("✪ Artillery · Niveau 45", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un opérateur d'artillerie. Votre objectif est de fournir une puissance de feu conséquente à votre commandement pour détruire les positions ennemies afin de renverser le cours de la bataille.]],
    weapons = {},
    command = "us_artillery_45",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 165,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 42,
    level = 45,
    prefix = "41st",
    icon = "materials/f4/grades/artillery.png",
    specialityGroup = "us_artillery",
    specialityTitle = "Artillery",
    specialityStage = "Vétéran",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})


TEAM_LBDH_US_ARTILLERY_75 = DarkRP.createJob("✪ Artillery · Niveau 75", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un opérateur d'artillerie. Votre objectif est de fournir une puissance de feu conséquente à votre commandement pour détruire les positions ennemies afin de renverser le cours de la bataille.]],
    weapons = {},
    command = "us_artillery_75",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 190,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 43,
    level = 75,
    prefix = "41st",
    icon = "materials/f4/grades/artillery.png",
    specialityGroup = "us_artillery",
    specialityTitle = "Artillery",
    specialityStage = "Élite",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})
TEAM_BRA = DarkRP.createJob("✪ Litter Bearer", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/medic/en/m41_s1_01.mdl",
        "models/combat/medic/en/m41_s1_04.mdl",
        "models/combat/medic/en/m41_s1_06.mdl",
        "models/combat/medic/nco/m41_s1_01.mdl",
        "models/combat/medic/nco/m41_s1_04.mdl",
        "models/combat/medic/nco/m41_s1_06.mdl",
        "models/combat/medic/co/medicco_01.mdl",
        "models/combat/medic/co/medicco_04.mdl",
        "models/combat/medic/co/medicco_06.mdl",
        "models/formal/infantry/en/formal_en_01.mdl",
        "models/formal/infantry/en/formal_en_04.mdl",
        "models/formal/infantry/en/formal_en_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un brancardier de la 41st. Votre objectif est de secourir les blessés au combat afin de les stabiliser et les convoyer vers le poste de secours.]],
    weapons = {},
    command = "bra",
    max = 2,
    salary = 65,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 2,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "Lit. B. ",
    props_limit = 30,
    level = 0,
    specialityGroup = "us_medical",
    specialityTitle = "Service de Santé",
    specialityStage = "Brancardier",

    icon = "materials/f4/grades/medic2.png",
})
TEAM_INF = DarkRP.createJob("✪ Field Medic", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/medic/en/m41_s1_01.mdl",
        "models/combat/medic/en/m41_s1_04.mdl",
        "models/combat/medic/en/m41_s1_06.mdl",
        "models/combat/medic/nco/m41_s1_01.mdl",
        "models/combat/medic/nco/m41_s1_04.mdl",
        "models/combat/medic/nco/m41_s1_06.mdl",
        "models/combat/medic/co/medicco_01.mdl",
        "models/combat/medic/co/medicco_04.mdl",
        "models/combat/medic/co/medicco_06.mdl",
        "models/formal/infantry/nco/formal_nco_01.mdl",
        "models/formal/infantry/nco/formal_nco_04.mdl",
        "models/formal/infantry/nco/formal_nco_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Infirmier de la 41st. Assure les soins prolongés au poste de secours et encadre les brancardiers.]],
    weapons = {},
    command = "inf",
    max = 2,
    salary = 65,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 3,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "Med. ",
    props_limit = 30,
    level = 0,
    specialityGroup = "us_medical",
    specialityTitle = "Service de Santé",
    specialityStage = "Infirmier",

    icon = "materials/f4/grades/medic2.png",
})
TEAM_DOC = DarkRP.createJob("✪ Doctor", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/medic/co/medicco_01.mdl",
        "models/combat/medic/co/medicco_04.mdl",
        "models/combat/medic/co/medicco_06.mdl",
        "models/combat/medic/nco/m41_s1_01.mdl",
        "models/combat/medic/nco/m41_s1_04.mdl",
        "models/combat/medic/nco/m41_s1_06.mdl",
        "models/formal/infantry/co/formal_co_01.mdl",
        "models/formal/infantry/co/formal_co_04.mdl",
        "models/formal/infantry/co/formal_co_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Docteur de la 41st. Officier du Service de Santé : supervise médics, brancardiers et infirmiers, et dirige les soins lourds.]],
    weapons = {},
    command = "doc",
    max = 1,
    salary = 65,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 4,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "Dr. ",
    props_limit = 60,
    level = 0,
    specialityGroup = "us_medical",
    specialityTitle = "Service de Santé",
    specialityStage = "Docteur",

    icon = "materials/f4/grades/medic2.png",
})
TEAM_US1 = DarkRP.createJob("✪ Recruit", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/formal/infantry/en/formal_en_01.mdl",
        "models/formal/infantry/en/formal_en_04.mdl",
        "models/formal/infantry/en/formal_en_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes une recrue de l'United States Army. Vous devez passer votre basic training (entraînement de base) afin de pouvoir intégrer les unités de combat.]],
    weapons = {},
    command = "usrecruit",
    max = 0,
    salary = 65,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    rankTier = "enlisted",
    side = "US",
    hasLicense = false,
    sortOrder = 1,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "Recruit",
    props_limit = 30,

    icon = "materials/f4/grades/private_first_class.png",
})

TEAM_US2 = DarkRP.createJob("✪ Enlisted Man", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/formal/infantry/en/formal_en_01.mdl",
        "models/formal/infantry/en/formal_en_04.mdl",
        "models/formal/infantry/en/formal_en_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un soldat d'infanterie. Votre responsabilité est d'obéir aux ordres de vos supérieurs dans la mesure de vos capacités.]],
    weapons = {},
    command = "usenlisted",
    max = 0,
    salary = 65,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    rankTier = "enlisted",
    side = "US",
    hasLicense = false,
    sortOrder = 2,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "41st",
    props_limit = 30,

    icon = "materials/f4/grades/private_first_class.png",
})

TEAM_US4 = DarkRP.createJob("✪ Junior NCO", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/formal/infantry/nco/formal_nco_01.mdl",
        "models/formal/infantry/nco/formal_nco_04.mdl",
        "models/formal/infantry/nco/formal_nco_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous exercez une grande influence sur la vie quotidienne et les activités de vos hommes. Vous êtes chargé de missions d’encadrement, de formation et d’exécution des tâches opérationnelles. Vous servez de relais entre les soldats et les officiers.]],
    weapons = {},
    command = "usjuniornco",
    max = 0,
    salary = 95,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    rankTier = "nco",
    side = "US",
    hasLicense = false,
    sortOrder = 4,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "41st",
    props_limit = 30,

    icon = "materials/f4/grades/sergeant.png",
})

TEAM_US6 = DarkRP.createJob("✪ Senior NCO", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/formal/infantry/nco/formal_nco_01.mdl",
        "models/formal/infantry/nco/formal_nco_04.mdl",
        "models/formal/infantry/nco/formal_nco_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous encadrez, assurez la formation des jeunes sous-officiers et soldats, conseillez les officiers, gérez l'opérationnel et la logistique.]],
    weapons = {},
    command = "usseniornco",
    max = 0,
    salary = 125,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    rankTier = "nco",
    side = "US",
    hasLicense = false,
    sortOrder = 5,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "41st",
    props_limit = 30,

    icon = "materials/f4/grades/technical_sergeant.png",
})

TEAM_US10 = DarkRP.createJob("✪ Commissioned Officer", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/co/m37_s1_01.mdl",
        "models/combat/infantry/co/m37_s1_04.mdl",
        "models/combat/infantry/co/m37_s1_06.mdl",
        "models/combat/infantry/co/m41_s1_01.mdl",
        "models/combat/infantry/co/m41_s1_04.mdl",
        "models/combat/infantry/co/m41_s1_06.mdl",
        "models/formal/infantry/co/formal_co_01.mdl",
        "models/formal/infantry/co/formal_co_04.mdl",
        "models/formal/infantry/co/formal_co_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un officier de l'armée américaine. Vous commandez une unité au combat et administrez celle-ci. Vos escouades comptent sur votre charisme et votre expertise stratégique pour remporter la victoire.]],
    weapons = {},
    command = "usco",
    max = 0,
    salary = 170,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    rankTier = "officer",
    side = "US",
    hasLicense = false,
    sortOrder = 8,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "41st",
    props_limit = 30,

    icon = "materials/f4/grades/second_lieutenant.png",
})

TEAM_US110 = DarkRP.createJob("✪ General officer", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/co/m37_s1_01.mdl",
        "models/combat/infantry/co/m37_s1_04.mdl",
        "models/combat/infantry/co/m37_s1_06.mdl",
        "models/combat/infantry/co/m41_s1_01.mdl",
        "models/combat/infantry/co/m41_s1_04.mdl",
        "models/combat/infantry/co/m41_s1_06.mdl",
        "models/formal/go/general_01.mdl",
        "models/formal/go/us_general_04.mdl",
        "models/formal/go/us_general_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous commandez des unités stratégiques, participez à la planification militaire et conseillez les gouvernements sur les questions de défense. Vous êtes souvent impliqué dans la prise de décision politique ou stratégique.]],
    weapons = {},
    command = "usgo",
    max = 0,
    salary = 185,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    rankTier = "officer",
    side = "US",
    hasLicense = false,
    sortOrder = 9,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "41st",
    props_limit = 30,

    icon = "materials/f4/grades/general.png",
})

TEAM_US20 = DarkRP.createJob("✪ Enlisted Man · Armored", {
    color = Color(107, 142, 35),
    model = {
        "models/lbdh/tankiste/en/tankiste_us_01.mdl",
        "models/lbdh/tankiste/en/tankiste_us_04.mdl",
        "models/lbdh/tankiste/en/tankiste_us_06.mdl",
        "models/formal/infantry/en/formal_en_01.mdl",
        "models/formal/infantry/en/formal_en_04.mdl",
        "models/formal/infantry/en/formal_en_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous occupez le poste de chargeur ou de pilote au sein d'un équipage, sous les ordres du commandant de char. Vous chargez les obus sur ordre ou conduisez le véhicule selon les indications reçues, sans prendre d'initiative. Restez discipliné, parlez peu, répondez "Oui Sergent/Caporal" à vos supérieurs.]],
    weapons = {},
    command = "armen",
    max = 0,
    salary = 50,
    admin = 0,
    vote = false,
    category = "67th Armored Regiment (2nd Armored)",
    regiment = "67th Armored Regiment (2nd Armored)",
    rankTier = "enlisted",
    side = "US",
    hasLicense = false,
    sortOrder = 1,
    showInDisguiseKit = true,
    prefix = "67th",
    props_limit = 30,

    icon = "materials/f4/grades/private_first_class.png",
})

TEAM_US23 = DarkRP.createJob("✪ Junior NCO · Armored", {
    color = Color(107, 142, 35),
    model = {
        "models/lbdh/tankiste/nco/tankiste_us_01.mdl",
        "models/lbdh/tankiste/nco/tankiste_us_04.mdl",
        "models/lbdh/tankiste/nco/tankiste_us_06.mdl",
        "models/formal/infantry/nco/formal_nco_01.mdl",
        "models/formal/infantry/nco/formal_nco_04.mdl",
        "models/formal/infantry/nco/formal_nco_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes commandant de char : vous occupez la tourelle, choisissez la cible, donnez l'ordre de tir au tireur, dirigez le pilote vers la position voulue, et coordonnez votre char avec l'infanterie au sol. Vous commandez l'équipage et les caporaux sous vos ordres. Gardez une autorité calme, décidez vite sous pression.]],
    weapons = {},
    command = "armjuniornco",
    max = 0,
    salary = 95,
    admin = 0,
    vote = false,
    category = "67th Armored Regiment (2nd Armored)",
    regiment = "67th Armored Regiment (2nd Armored)",
    rankTier = "nco",
    side = "US",
    hasLicense = false,
    sortOrder = 4,
    showInDisguiseKit = true,
    prefix = "67th",
    props_limit = 30,

    icon = "materials/f4/grades/sergeant.png",
})

TEAM_US25 = DarkRP.createJob("✪ Senior NCO · Armored", {
    color = Color(107, 142, 35),
    model = {
        "models/lbdh/tankiste/nco/tankiste_us_01.mdl",
        "models/lbdh/tankiste/nco/tankiste_us_04.mdl",
        "models/lbdh/tankiste/nco/tankiste_us_06.mdl",
        "models/formal/infantry/nco/formal_nco_01.mdl",
        "models/formal/infantry/nco/formal_nco_04.mdl",
        "models/formal/infantry/nco/formal_nco_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous encadrez, assurez la formation des jeunes sous-officiers et soldats, conseillez les officiers, gérez l'opérationnel et la logistique.]],
    weapons = {},
    command = "armseniornco",
    max = 0,
    salary = 125,
    admin = 0,
    vote = false,
    category = "67th Armored Regiment (2nd Armored)",
    regiment = "67th Armored Regiment (2nd Armored)",
    rankTier = "nco",
    side = "US",
    hasLicense = false,
    sortOrder = 6,
    showInDisguiseKit = true,
    prefix = "67th",
    props_limit = 30,

    icon = "materials/f4/grades/technical_sergeant.png",
})

TEAM_U28 = DarkRP.createJob("✪ Commissioned Officer · Armored", {
    color = Color(107, 142, 35),
    model = {
        "models/lbdh/tankiste/co/tankiste_us_01.mdl",
        "models/lbdh/tankiste/co/tankiste_us_04.mdl",
        "models/lbdh/tankiste/co/tankiste_us_06.mdl",
        "models/combat/infantry/co/m37_s1_01.mdl",
        "models/combat/infantry/co/m37_s1_04.mdl",
        "models/combat/infantry/co/m37_s1_06.mdl",
        "models/combat/infantry/co/m41_s1_01.mdl",
        "models/combat/infantry/co/m41_s1_04.mdl",
        "models/combat/infantry/co/m41_s1_06.mdl",
        "models/formal/infantry/co/formal_co_01.mdl",
        "models/formal/infantry/co/formal_co_04.mdl",
        "models/formal/infantry/co/formal_co_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous commandez votre char et une unité de chars (plusieurs équipages) : vous planifiez les objectifs simples, donnez la formation d'avance, désignez les priorités de tir au niveau du peloton. Vous commandez les Sergents. Imposez votre autorité malgré l'inexpérience.]],
    weapons = {},
    command = "armco",
    max = 0,
    salary = 170,
    admin = 0,
    vote = false,
    category = "67th Armored Regiment (2nd Armored)",
    regiment = "67th Armored Regiment (2nd Armored)",
    rankTier = "officer",
    side = "US",
    hasLicense = false,
    sortOrder = 9,
    showInDisguiseKit = true,
    prefix = "67th",
    props_limit = 30,

    icon = "materials/f4/grades/second_lieutenant.png",
})

TEAM_US29 = DarkRP.createJob("✪ General Officer · Armored", {
    color = Color(107, 142, 35),
    model = {
        "models/lbdh/tankiste/co/tankiste_us_01.mdl",
        "models/lbdh/tankiste/co/tankiste_us_04.mdl",
        "models/lbdh/tankiste/co/tankiste_us_06.mdl",
        "models/combat/infantry/co/m37_s1_01.mdl",
        "models/combat/infantry/co/m37_s1_04.mdl",
        "models/combat/infantry/co/m37_s1_06.mdl",
        "models/combat/infantry/co/m41_s1_01.mdl",
        "models/combat/infantry/co/m41_s1_04.mdl",
        "models/combat/infantry/co/m41_s1_06.mdl",
        "models/formal/go/general_01.mdl",
        "models/formal/go/us_general_04.mdl",
        "models/formal/go/us_general_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous commandez des unités stratégiques, participez à la planification militaire et conseillez les gouvernements sur les questions de défense. Vous êtes souvent impliqué dans la prise de décision politique ou stratégique.]],
    weapons = {},
    command = "armgen",
    max = 0,
    salary = 185,
    admin = 0,
    vote = false,
    category = "67th Armored Regiment (2nd Armored)",
    regiment = "67th Armored Regiment (2nd Armored)",
    rankTier = "officer",
    side = "US",
    hasLicense = false,
    sortOrder = 10,
    showInDisguiseKit = true,
    prefix = "67th",
    props_limit = 30,

    icon = "materials/f4/grades/general.png",
})

-- =========================================================
-- 2nd Military Police Platoon
-- Grades complets dans l'ordre, avec les galons US de la 41st
-- =========================================================

TEAM_MP01 = DarkRP.createJob("✪ Enlisted Man · Military Police", {
    color = Color(40, 80, 180),
    model = {
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/en/m41_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/en/m41_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/en/m41_s1_06.mdl",
        "models/formal/infantry/en/formal_en_01.mdl",
        "models/formal/infantry/en/formal_en_04.mdl",
        "models/formal/infantry/en/formal_en_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous patrouillez, contrôlez les identités/uniformes sous supervision, exécutez les ordres. Vous êtes disciplinés, professionnels et prenez peu d'initiative seul.]],
    weapons = {},
    command = "mpen",
    max = 0,
    salary = 50,
    admin = 0,
    vote = false,
    category = "2nd Military Police Platoon",
    regiment = "2nd Military Police Platoon",
    rankTier = "enlisted",
    side = "US",
    hasLicense = false,
    sortOrder = 1,
    canParachute = false,
    prefix = "MP",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/private_first_class.png",
})

TEAM_MP04 = DarkRP.createJob("✪ Junior NCO · Military Police", {
    color = Color(40, 80, 180),
    model = {
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/nco/m41_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/nco/m41_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/nco/m41_s1_06.mdl",
        "models/formal/infantry/nco/formal_nco_01.mdl",
        "models/formal/infantry/nco/formal_nco_04.mdl",
        "models/formal/infantry/nco/formal_nco_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous commandez une équipe complète de Police Militaire : répartition des patrouilles, gestion des arrestations, remontée des fautes graves. Vous gardez une autorité posée et n'agissez jamais par excès de zèle gratuit.]],
    weapons = {},
    command = "mpjuniornco",
    max = 0,
    salary = 95,
    admin = 0,
    vote = false,
    category = "2nd Military Police Platoon",
    regiment = "2nd Military Police Platoon",
    rankTier = "nco",
    side = "US",
    hasLicense = false,
    sortOrder = 4,
    canParachute = false,
    prefix = "MP",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/sergeant.png",
})

TEAM_MP06 = DarkRP.createJob("✪ Senior NCO · Military Police", {
    color = Color(40, 80, 180),
    model = {
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/nco/m41_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/nco/m41_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/nco/m41_s1_06.mdl",
        "models/formal/infantry/nco/formal_nco_01.mdl",
        "models/formal/infantry/nco/formal_nco_04.mdl",
        "models/formal/infantry/nco/formal_nco_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous encadrez, assurez la formation des jeunes sous-officiers et soldats, conseillez les officiers, gérez l'opérationnel et la logistique.]],
    weapons = {},
    command = "mpseniornco",
    max = 0,
    salary = 125,
    admin = 0,
    vote = false,
    category = "2nd Military Police Platoon",
    regiment = "2nd Military Police Platoon",
    rankTier = "nco",
    side = "US",
    hasLicense = false,
    sortOrder = 6,
    canParachute = false,
    prefix = "MP",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/technical_sergeant.png",
})

TEAM_MP09 = DarkRP.createJob("✪ Commissioned Officer · Military Police", {
    color = Color(40, 80, 180),
    model = {
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/co/m41_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/co/m41_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/co/m41_s1_06.mdl",
        "models/formal/infantry/co/formal_co_01.mdl",
        "models/formal/infantry/co/formal_co_04.mdl",
        "models/formal/infantry/co/formal_co_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes officier de Police Militaire, vous supervisez un peloton de patrouilles/checkpoints. Vous montrez l'exemple en premier, vu le rôle de contrôle des policier militaires.]],
    weapons = {},
    command = "mpco",
    max = 0,
    salary = 170,
    admin = 0,
    vote = false,
    category = "2nd Military Police Platoon",
    regiment = "2nd Military Police Platoon",
    rankTier = "officer",
    side = "US",
    hasLicense = false,
    sortOrder = 9,
    canParachute = false,
    prefix = "MP",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/second_lieutenant.png",
})

TEAM_MP14 = DarkRP.createJob("✪ General Officer · Military Police", {
    color = Color(40, 80, 180),
    model = {
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/co/m41_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/co/m41_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/usarmy/militarypolice/co/m41_s1_06.mdl",
        "models/formal/go/general_01.mdl",
        "models/formal/go/us_general_04.mdl",
        "models/formal/go/us_general_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous commandez des unités stratégiques, participez à la planification militaire et conseillez les gouvernements sur les questions de défense. Vous êtes souvent impliqué dans la prise de décision politique ou stratégique.]],
    weapons = {},
    command = "mpgo",
    max = 0,
    salary = 245,
    admin = 0,
    vote = false,
    category = "2nd Military Police Platoon",
    regiment = "2nd Military Police Platoon",
    rankTier = "officer",
    side = "US",
    hasLicense = false,
    sortOrder = 14,
    canParachute = false,
    prefix = "MP",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/general.png",
})

--------------------------------------------------------------------
--------------------------------------------------------------------

TEAM_LBDH_ALL_PANZERJAGER_0 = DarkRP.createJob("✠ Panzer Jäger", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un soldat armé d'un lance roquettes antichar. Votre objectif est de trouver les véhicules blindés ennemis et de les détruire.]],
    weapons = {},
    command = "all_panzerjager_0",
    max = 0,   -- illimite, comme les autres specialites d'escouade (MG, Radioman...)
    salary = 120,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 10,
    prefix = "37.",
    icon = "materials/f4/grades/at.png",
    -- Job simple, sans progression : voir la note sur us_antitank_0.
    -- Ses 3 anciens paliers ont ete supprimes ; la limite de 2 par faction
    -- est simplement le `max` ci-dessus.
    squadSpeciality = true, -- regroupe le job dans le menu deroulant du F4
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})


TEAM_LBDH_ALL_PIONNIER_0 = DarkRP.createJob("✠ Pionnier", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un soldat du génie militaire. Vous constituez des défenses avancés avec du matériel spécial afin d'enrayer la progression ennemie.]],
    weapons = {},
    command = "all_pionnier_0",
    max = 2,
    salary = 120,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 20,
    level = 0,
    prefix = "37.",
    icon = "materials/f4/grades/enginer.png",
    specialityGroup = "all_pionnier",
    specialityTitle = "Pionnier / Engineer",
    specialityStage = "Base",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 55,
})


TEAM_LBDH_ALL_PIONNIER_15 = DarkRP.createJob("✠ Pionnier · Niveau 15", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un soldat du génie militaire. Vous constituez des défenses avancés avec du matériel spécial afin d'enrayer la progression ennemie.]],
    weapons = {},
    command = "all_pionnier_15",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 140,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 21,
    level = 15,
    prefix = "37.",
    icon = "materials/f4/grades/enginer.png",
    specialityGroup = "all_pionnier",
    specialityTitle = "Pionnier / Engineer",
    specialityStage = "Avancé",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 55,
})


TEAM_LBDH_ALL_PIONNIER_45 = DarkRP.createJob("✠ Pionnier · Niveau 45", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un soldat du génie militaire. Vous constituez des défenses avancés avec du matériel spécial afin d'enrayer la progression ennemie.]],
    weapons = {},
    command = "all_pionnier_45",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 165,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 22,
    level = 45,
    prefix = "37.",
    icon = "materials/f4/grades/enginer.png",
    specialityGroup = "all_pionnier",
    specialityTitle = "Pionnier / Engineer",
    specialityStage = "Vétéran",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 55,
})


TEAM_LBDH_ALL_PIONNIER_75 = DarkRP.createJob("✠ Pionnier · Niveau 75", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un soldat du génie militaire. Vous constituez des défenses avancés avec du matériel spécial afin d'enrayer la progression ennemie.]],
    weapons = {},
    command = "all_pionnier_75",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 190,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 23,
    level = 75,
    prefix = "37.",
    icon = "materials/f4/grades/enginer.png",
    specialityGroup = "all_pionnier",
    specialityTitle = "Pionnier / Engineer",
    specialityStage = "Élite",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 55,
})


TEAM_LBDH_ALL_BEOBACHTER = DarkRP.createJob("✠ Beobachter", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un soldat des troupes de reconnaissance. Votre objectif est de vous infiltrer dans les lignes ennemies avec votre tireur de précision afin de prendre des informations et d'effectuer des éliminations de cibles prioritaires. Vous évoluez en duo et dirigez le groupe afin de donner des ordres à votre tireur.]],
    weapons = {},
    command = "all_beobachter",
    max = 1,
    salary = 120,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 30,
    level = 0,
    prefix = "37.",
    icon = "materials/f4/grades/observer.png",
    specialityGroup = "all_recon",
    specialityTitle = "Aufklärung",
    specialityStage = "Beobachter",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 15,
})


TEAM_LBDH_ALL_SCHARFSCHUTZE = DarkRP.createJob("✠ Scharfschütze", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un soldat des troupes de reconnaissance. Votre objectif est de vous infiltrer dans les lignes ennemies avec votre observateur afin d'effectuer de la prise d'information et des éliminations de cibles prioritaires avec votre fusil à lunette. Vous évoluez en duo et suivez strictement les ordres de votre observateur.]],
    weapons = {},
    command = "all_scharfschutze",
    max = 1,
    salary = 120,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 31,
    level = 0,
    prefix = "37.",
    icon = "materials/f4/grades/sniper.png",
    specialityGroup = "all_recon",
    specialityTitle = "Aufklärung",
    specialityStage = "Scharfschütze",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 15,
})


TEAM_LBDH_ALL_ARTILLERIE_0 = DarkRP.createJob("✠ Artillerie", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un opérateur d'artillerie. Votre objectif est de fournir une puissance de feu conséquente à votre commandement pour détruire les positions ennemies afin de renverser le cours de la bataille.]],
    weapons = {},
    command = "all_artillerie_0",
    max = 2,
    salary = 120,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 40,
    level = 0,
    prefix = "37.",
    icon = "materials/f4/grades/artillery.png",
    specialityGroup = "all_artillerie",
    specialityTitle = "Artillerie / Artillery",
    specialityStage = "Base",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})


TEAM_LBDH_ALL_ARTILLERIE_15 = DarkRP.createJob("✠ Artillerie · Niveau 15", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un opérateur d'artillerie. Votre objectif est de fournir une puissance de feu conséquente à votre commandement pour détruire les positions ennemies afin de renverser le cours de la bataille.]],
    weapons = {},
    command = "all_artillerie_15",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 140,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 41,
    level = 15,
    prefix = "37.",
    icon = "materials/f4/grades/artillery.png",
    specialityGroup = "all_artillerie",
    specialityTitle = "Artillerie / Artillery",
    specialityStage = "Avancé",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})


TEAM_LBDH_ALL_ARTILLERIE_45 = DarkRP.createJob("✠ Artillerie · Niveau 45", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un opérateur d'artillerie. Votre objectif est de fournir une puissance de feu conséquente à votre commandement pour détruire les positions ennemies afin de renverser le cours de la bataille.]],
    weapons = {},
    command = "all_artillerie_45",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 165,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 42,
    level = 45,
    prefix = "37.",
    icon = "materials/f4/grades/artillery.png",
    specialityGroup = "all_artillerie",
    specialityTitle = "Artillerie / Artillery",
    specialityStage = "Vétéran",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})


TEAM_LBDH_ALL_ARTILLERIE_75 = DarkRP.createJob("✠ Artillerie · Niveau 75", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/artillery/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un opérateur d'artillerie. Votre objectif est de fournir une puissance de feu conséquente à votre commandement pour détruire les positions ennemies afin de renverser le cours de la bataille.]],
    weapons = {},
    command = "all_artillerie_75",
    max = 0,   -- illimite cote DarkRP : la limite globale de la specialite
               -- (max du job de palier 0) est appliquee par lbdh_specialites.
    salary = 190,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 43,
    level = 75,
    prefix = "37.",
    icon = "materials/f4/grades/artillery.png",
    specialityGroup = "all_artillerie",
    specialityTitle = "Artillerie / Artillery",
    specialityStage = "Élite",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})
TEAM_KRKNT = DarkRP.createJob("✠ Krankenträger", {
    color = Color(218, 184, 0),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/co/m38_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/co/m38_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/co/m38_s1_06.mdl"
    },
    description = [[Krankenträger de la 17. Évacue les blessés du front vers les postes de secours à l'arrière.]],
    weapons = {},
    command = "krknt",
    max = 2,
    salary = 65,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 2,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "Kr.Tr. ",
    props_limit = 60,
    level = 0,
    specialityGroup = "all_medical",
    specialityTitle = "Sanitätsdienst",
    specialityStage = "Brancardier",

    icon = "materials/f4/grades/medic2.png",
})
TEAM_KRKNS = DarkRP.createJob("✠ Krankenpfleger", {
    color = Color(218, 184, 0),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/co/m38_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/co/m38_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/co/m38_s1_06.mdl"
    },
    description = [[Krankenschwester de la 17. Assure les soins au poste de secours et l'accompagnement des blessés.]],
    weapons = {},
    command = "krknpf",
    max = 2,
    salary = 65,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 3,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "Kr. Pfl. ",
    props_limit = 60,
    level = 0,
    specialityGroup = "all_medical",
    specialityTitle = "Sanitätsdienst",
    specialityStage = "Infirmier",

    icon = "materials/f4/grades/medic2.png",
})
TEAM_DKT = DarkRP.createJob("✠ Doktor", {
    color = Color(218, 184, 0),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/co/m38_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/co/m38_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/medic/co/m38_s1_06.mdl"
    },
    description = [[Doktor de la 17. Chef du service de santé : supervise le personnel médical et les soins lourds.]],
    weapons = {},
    command = "dkt",
    max = 1,
    salary = 65,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 4,
    showInDisguiseKit = false,
	canParachute = false,
    prefix = "Dr. ",
    props_limit = 60,
    level = 0,
    specialityGroup = "all_medical",
    specialityTitle = "Sanitätsdienst",
    specialityStage = "Docteur",

    icon = "materials/f4/grades/medic2.png",
})
TEAM_ALL20 = DarkRP.createJob("✠ Mannschaft · Panzer", {
    color = Color(243, 130, 177),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/panzer/en/panzerwrap_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/en/panzerwrap_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/en/panzerwrap_s1_06.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous occupez le poste de chargeur ou de pilote au sein d'un équipage, sous les ordres du commandant de char. Vous chargez les obus sur ordre ou conduisez le véhicule selon les indications reçues.]],
    weapons = {},
    command = "pzmann",
    max = 0,
    salary = 50,
    admin = 0,
    vote = false,
    category = "17. Panzer-Abteilung",
    regiment = "17. Panzer-Abteilung",
    rankTier = "enlisted",
    side = "ALL",
    hasLicense = false,
    sortOrder = 1,
    showInDisguiseKit = true,
    prefix = "17.Pz",
    props_limit = 30,

    icon = "materials/f4/grades/grenadier.png",
})

TEAM_ALL24 = DarkRP.createJob("✠ Unteroffizier ohne Portepee · Panzer", {
    color = Color(243, 130, 177),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/panzer/nco/panzerwrap_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/nco/panzerwrap_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/nco/panzerwrap_s1_06.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous êtes commandant de char : vous occupez la tourelle, choisissez la cible, donnez l'ordre de tir, dirigez le pilote, et coordonnez avec l'infanterie au sol. Gardez une autorité calme, décidez vite.]],
    weapons = {},
    command = "pzuffz",
    max = 0,
    salary = 110,
    admin = 0,
    vote = false,
    category = "17. Panzer-Abteilung",
    regiment = "17. Panzer-Abteilung",
    rankTier = "nco",
    side = "ALL",
    hasLicense = false,
    sortOrder = 5,
    showInDisguiseKit = true,
    prefix = "17.Pz",
    props_limit = 30,

    icon = "materials/f4/grades/unterscharfuhrer.png",
})

TEAM_ALL26 = DarkRP.createJob("✠ Unteroffizier mit Portepee · Panzer", {
    color = Color(243, 130, 177),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/panzer/nco/panzerwrap_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/nco/panzerwrap_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/nco/panzerwrap_s1_06.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous encadrez, assurez la formation des jeunes sous-officiers et soldats, conseillez les officiers, gérez l'opérationnel et la logistique.]],
    weapons = {},
    command = "pzuffzp",
    max = 0,
    salary = 140,
    admin = 0,
    vote = false,
    category = "17. Panzer-Abteilung",
    regiment = "17. Panzer-Abteilung",
    rankTier = "nco",
    side = "ALL",
    hasLicense = false,
    sortOrder = 7,
    showInDisguiseKit = true,
    prefix = "17.Pz",
    props_limit = 30,

    icon = "materials/f4/grades/oberscharfuhrer.png",
})

TEAM_ALL29 = DarkRP.createJob("✠ Offizier · Panzer", {
    color = Color(243, 130, 177),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/panzer/co/panzerwrap_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/co/panzerwrap_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/co/panzerwrap_s1_06.mdl",
        "models/lbdh/manteau_all/officier_01.mdl",
        "models/lbdh/manteau_all/officier_04.mdl",
        "models/lbdh/manteau_all/officier_06.mdl"
    },
    description = [[Vous commandez votre char et un peloton de chars : objectifs simples, formation d'avance, priorités de tir au niveau du peloton. Imposez votre autorité malgré l'inexpérience.]],
    weapons = {},
    command = "pzoffz",
    max = 0,
    salary = 185,
    admin = 0,
    vote = false,
    category = "17. Panzer-Abteilung",
    regiment = "17. Panzer-Abteilung",
    rankTier = "officer",
    side = "ALL",
    hasLicense = false,
    sortOrder = 10,
    showInDisguiseKit = true,
    prefix = "17.Pz",
    props_limit = 30,

    icon = "materials/f4/grades/untersturmfuhrer.png",
})

TEAM_ALL34 = DarkRP.createJob("✠ General · Panzer", {
    color = Color(243, 130, 177),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/panzer/co/panzerwrap_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/co/panzerwrap_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/panzer/co/panzerwrap_s1_06.mdl"
    },
    description = [[Vous commandez des unités stratégiques, participez à la planification militaire et conseillez les gouvernements sur les questions de défense. Vous êtes souvent impliqué dans la prise de décision politique ou stratégique.]],
    weapons = {},
    command = "pzgen",
    max = 0,
    salary = 260,
    admin = 0,
    vote = false,
    category = "17. Panzer-Abteilung",
    regiment = "17. Panzer-Abteilung",
    rankTier = "officer",
    side = "ALL",
    hasLicense = false,
    sortOrder = 15,
    showInDisguiseKit = true,
    prefix = "17.Pz",
    props_limit = 30,

    icon = "materials/f4/grades/gruppenfuhrer.png",
})

TEAM_ALL1 = DarkRP.createJob("✠ Anwärter (Recrue)", {
    color = Color(222, 0, 0),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous êtes un soldat d'infanterie peu expérimenté et pouvez être désignés par des termes comme « recrue » ou « stagiaire ». Votre responsabilité est d'obéir aux ordres de vos supérieurs dans la mesure de vos capacités.]],
    weapons = {},
    command = "anwarter",
    max = 0,
    salary = 50,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    rankTier = "enlisted",
    side = "ALL",
    hasLicense = false,
    sortOrder = 1,
    showInDisguiseKit = true,
    prefix = "Anwärter",
    props_limit = 30,

    icon = "materials/f4/grades/grenadier.png",
})

TEAM_ALL2 = DarkRP.createJob("✠ Mannschaft", {
    color = Color(222, 0, 0),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous êtes un soldat d'infanterie ayant reçu une disctintion d'expérience. Votre responsabilité est d'obéir aux ordres de vos supérieurs dans la mesure de vos capacités.]],
    weapons = {},
    command = "allmann",
    max = 0,
    salary = 65,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    rankTier = "enlisted",
    side = "ALL",
    hasLicense = false,
    sortOrder = 2,
    showInDisguiseKit = true,
    prefix = "37.",
    props_limit = 30,

    icon = "materials/f4/grades/obergrenadier.png",
})

TEAM_ALL5 = DarkRP.createJob("✠ Unteroffizier ohne Portepee", {
    color = Color(222, 0, 0),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous exercez une grande influence sur la vie quotidienne et les activités de vos hommes. Vous êtes chargé de missions d’encadrement, de formation et d’exécution des tâches opérationnelles. Vous servez de relais entre les soldats et les officiers.]],
    weapons = {},
    command = "alluffz",
    max = 0,
    salary = 110,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    rankTier = "nco",
    side = "ALL",
    hasLicense = false,
    sortOrder = 5,
    showInDisguiseKit = true,
    prefix = "37.",
    props_limit = 30,

    icon = "materials/f4/grades/unterscharfuhrer.png",
})

TEAM_ALL7 = DarkRP.createJob("✠ Unteroffizier mit Portepee", {
    color = Color(222, 0, 0),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous encadrez, assurez la formation des jeunes sous-officiers et soldats, conseillez les officiers, gérez l'opérationnel et la logistique.]],
    weapons = {},
    command = "alluffzp",
    max = 0,
    salary = 140,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    rankTier = "nco",
    side = "ALL",
    hasLicense = false,
    sortOrder = 7,
    showInDisguiseKit = true,
    prefix = "37.",
    props_limit = 30,

    icon = "materials/f4/grades/oberscharfuhrer.png",
})

TEAM_ALL10 = DarkRP.createJob("✠ Offizier", {
    color = Color(222, 0, 0),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m38_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m38_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m38_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl",
        "models/lbdh/manteau_all/officier_01.mdl",
        "models/lbdh/manteau_all/officier_04.mdl",
        "models/lbdh/manteau_all/officier_06.mdl"
    },
    description = [[Vous êtes un officier de premier échelon. Vous commandez un peloton (20-50 hommes) au combat. Vos escouades comptent sur votre charisme et votre expertise stratégique pour remporter la victoire.]],
    weapons = {},
    command = "alloffz",
    max = 0,
    salary = 185,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    rankTier = "officer",
    side = "ALL",
    hasLicense = false,
    sortOrder = 10,
    showInDisguiseKit = true,
    prefix = "37.",
    props_limit = 30,

    icon = "materials/f4/grades/untersturmfuhrer.png",
})

TEAM_ALL15 = DarkRP.createJob("✠ General", {
    color = Color(222, 0, 0),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/gen/m38_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/gen/m38_s1_02.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/gen/m38_s1_03.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/gen/m38_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/gen/m38_s1_05.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/gen/m38_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m38_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m38_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m38_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/co/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous commandez des unités stratégiques, participez à la planification militaire et conseillez les gouvernements sur les questions de défense. Vous êtes souvent impliqué dans la prise de décision politique ou stratégique.]],
    weapons = {},
    command = "allgen",
    max = 0,
    salary = 260,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    rankTier = "officer",
    side = "ALL",
    hasLicense = false,
    sortOrder = 15,
    showInDisguiseKit = true,
    props_limit = 30,

    icon = "materials/f4/grades/gruppenfuhrer.png",
})

-- =========================================================
-- Feldgendarmerie-Kompanie 17
-- Grades complets dans l'ordre, avec les galons SS
-- =========================================================


TEAM_FELD01 = DarkRP.createJob("✠ Mannschaft · Feldgendarmerie", {
    color = Color(120, 70, 20),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/en/m40_s1_06.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous patrouillez, contrôlez les identités/uniformes sous supervision, exécutez les ordres. Vous êtes disciplinés, professionnels et prenez peu d'initiative seul.]],
    weapons = {},
    command = "feldmann",
    max = 0,
    salary = 50,
    admin = 0,
    vote = false,
    category = "Feldgendarmerie-Kompanie 17",
    regiment = "Feldgendarmerie-Kompanie 17",
    rankTier = "enlisted",
    side = "ALL",
    hasLicense = false,
    sortOrder = 1,
    canParachute = false,
    prefix = "Feld",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/grenadier.png",
})

TEAM_FELD05 = DarkRP.createJob("✠ Unteroffizier ohne Portepee · Feldgendarmerie", {
    color = Color(120, 70, 20),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/nco/m40_s1_06.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous exercez une grande influence sur la vie quotidienne et les activités de vos hommes. Vous êtes chargé de missions d’encadrement, de formation et d’exécution des tâches opérationnelles. Vous servez de relais entre les soldats et les officiers.]],
    weapons = {},
    command = "felduffz",
    max = 0,
    salary = 110,
    admin = 0,
    vote = false,
    category = "Feldgendarmerie-Kompanie 17",
    regiment = "Feldgendarmerie-Kompanie 17",
    rankTier = "nco",
    side = "ALL",
    hasLicense = false,
    sortOrder = 5,
    canParachute = false,
    -- Tag d'unite SEUL : le grade est saisi par le joueur dans /name. Un
    -- "Uscha" ici se cumulait avec le grade tape ("Feld Uscha Hscha. Nom").
    prefix = "Feld",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/unterscharfuhrer.png",
})

TEAM_FELD07 = DarkRP.createJob("✠ Unteroffizier mit Portepee · Feldgendarmerie", {
    color = Color(120, 70, 20),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/nco/m40_s1_06.mdl",
        "models/lbdh/manteau_all/troupe_01.mdl",
        "models/lbdh/manteau_all/troupe_04.mdl",
        "models/lbdh/manteau_all/troupe_06.mdl"
    },
    description = [[Vous encadrez, assurez la formation des jeunes sous-officiers et soldats, conseillez les officiers, gérez l'opérationnel et la logistique.]],
    weapons = {},
    command = "felduffzp",
    max = 0,
    salary = 140,
    admin = 0,
    vote = false,
    category = "Feldgendarmerie-Kompanie 17",
    regiment = "Feldgendarmerie-Kompanie 17",
    rankTier = "nco",
    side = "ALL",
    hasLicense = false,
    sortOrder = 7,
    canParachute = false,
    prefix = "Feld",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/oberscharfuhrer.png",
})

TEAM_FELD10 = DarkRP.createJob("✠ Offizier · Feldgendarmerie", {
    color = Color(120, 70, 20),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/co/m38_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/co/m38_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/co/m38_s1_06.mdl",
        "models/lbdh/manteau_all/officier_01.mdl",
        "models/lbdh/manteau_all/officier_04.mdl",
        "models/lbdh/manteau_all/officier_06.mdl"
    },
    description = [[Vous êtes le premier officier de Police Militaire, vous supervisez un peloton de patrouilles/checkpoints. Vous montrez l'exemple en premier, vu le rôle de contrôle des policier militaires.]],
    weapons = {},
    command = "feldoffz",
    max = 0,
    salary = 185,
    admin = 0,
    vote = false,
    category = "Feldgendarmerie-Kompanie 17",
    regiment = "Feldgendarmerie-Kompanie 17",
    rankTier = "officer",
    side = "ALL",
    hasLicense = false,
    sortOrder = 10,
    canParachute = false,
    prefix = "Feld",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/untersturmfuhrer.png",
})

TEAM_FELD15 = DarkRP.createJob("✠ General · Feldgendarmerie", {
    color = Color(120, 70, 20),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/co/m38_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/co/m38_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/feldgendarmerie/co/m38_s1_06.mdl"
    },
    description = [[Vous commandez des unités stratégiques, participez à la planification militaire et conseillez les gouvernements sur les questions de défense. Vous êtes souvent impliqué dans la prise de décision politique ou stratégique.]],
    weapons = {},
    command = "feldgen",
    max = 0,
    salary = 260,
    admin = 0,
    vote = false,
    category = "Feldgendarmerie-Kompanie 17",
    regiment = "Feldgendarmerie-Kompanie 17",
    rankTier = "officer",
    side = "ALL",
    hasLicense = false,
    sortOrder = 15,
    canParachute = false,
    prefix = "Feld",
    showInDisguiseKit = false,
    props_limit = 30,
    icon = "materials/f4/grades/gruppenfuhrer.png",
})
-- =========================================================
-- CIVIL
-- =========================================================

TEAM_CIVIL = DarkRP.createJob("Civil", {
    color = Color(120, 160, 120),
    model = {
        "models/civil/male_01.mdl",
        "models/civil/male_02.mdl",
        "models/civil/male_03.mdl",
        "models/civil/male_04.mdl",
        "models/civil/male_05.mdl",
        "models/civil/male_06.mdl",
        "models/priest/priest_01.mdl",
        "models/priest/priest_02.mdl",
        "models/priest/priest_03.mdl",
        "models/priest/priest_04.mdl",
        "models/priest/priest_05.mdl",
        "models/priest/priest_06.mdl",
        "models/priest/priest_07.mdl",
        "models/priest/priest_08.mdl",
        "models/priest/priest_09.mdl",
        "models/player/group01/male_01.mdl",
        "models/player/group01/male_02.mdl",
        "models/player/group01/male_03.mdl",
        "models/player/group01/male_04.mdl",
        "models/player/group01/male_05.mdl",
        "models/player/group01/male_06.mdl",
        "models/player/group01/male_07.mdl",
        "models/player/group01/male_08.mdl",
        "models/player/group01/male_09.mdl",
        "models/players/western_05.mdl",
        "models/players/western_06.mdl",
        "models/players/western_11.mdl",
        "models/players/western_13.mdl",
        "models/players/western_17.mdl",
        "models/players/western_18.mdl",
        "models/players/western_19.mdl",
        "models/players/western_81.mdl",
        "models/players/western_86.mdl",
        "models/players/western_91.mdl",
        "models/players/western_94.mdl",
        "models/players/western_95.mdl",
        "models/players/western_97.mdl",
        "models/players/western_100.mdl"
    },
    description = [[Vous êtes un civil. Vous n'appartenez à aucune armée. Vous tentez de survivre dans le plus grand conflit mondial de l'Histoire.]],
    weapons = {},
    command = "civil",
    max = 0,
    salary = 20,
    admin = 0,
    vote = false,
    category = "Citizens",
    hasLicense = false,
    sortOrder = 1,
    canParachute = false,
    props_limit = 30,
    showInDisguiseKit = false,
    prefix = "Civil",
    isCivil = true, -- onglet Civil du F4 (mojito_f4/lua/lbdh_f4/cl_data.lua)
    icon = "materials/f4/grades/civil.png",
})

-- =========================================================
-- ÉVÉNEMENTS : 5 EMPLACEMENTS RÉUTILISABLES
-- ---------------------------------------------------------
-- Les jobs d'un événement (DAK et SAS au dernier) se posent dans ces cinq
-- emplacements, qu'on RÉÉCRIT d'un événement à l'autre au lieu d'en créer de
-- nouveaux. Un emplacement ne se supprime jamais : DarkRP numérote les jobs
-- dans l'ordre des createJob, et retirer un job ici décalerait le numéro de
-- tous les suivants (FPP range des restrictions d'outils par numéro, en base).
--
-- Emplacement VIDE (état par défaut) : il ne se prend pas (customCheck) et le
-- F4 ne l'affiche nulle part. Il reste visible dans le menu Whitelist de GAS,
-- comme le Brevet DCA.
--
-- Pour un événement : donner au moins name, model et description, puis
-- eventActive = true. Le job apparaît alors dans l'onglet ÉVÉNEMENT du F4.
-- Tout champ DarkRP est accepté (weapons, max, side, icon…) ; un customCheck
-- fourni s'ajoute à la condition « emplacement actif ». Exemple :
--
--     TEAM_EVENT1 = LBDH_EventJob(1, "jobevent", {
--         eventActive = true,
--         name = "DAK - Mannschaft",
--         model = { "models/delos/afrika/heer/en/m40_s1_06.mdl" },
--         description = [[Soldat de l'Afrikakorps.]],
--     })
--
-- Garder le numéro d'emplacement et la commande (jobevent, jobevent2…) : la
-- commande identifie le job pour les whitelists GAS.
-- =========================================================

local function LBDH_EventJob(slot, command, fields)
    fields = fields or {}

    local active = fields.eventActive == true
    local extraCheck = fields.customCheck

    local job = {
        color = Color(170, 130, 60),
        model = { "models/player/group01/male_02.mdl" },
        description = [[Emplacement réservé aux événements. Aucun événement en cours.]],
        weapons = {},
        command = command,
        max = 0,
        salary = 20,
        admin = 0,
        vote = false,
        category = "Événement",
        hasLicense = false,
        sortOrder = slot,
        canParachute = true,
        props_limit = 25,
        showInDisguiseKit = false,
        prefix = "Event",
        icon = "materials/f4/grades/evenement.png",
    }

    for key, value in pairs(fields) do job[key] = value end

    local name = job.name or ("Événement · emplacement " .. slot)
    job.name = nil

    -- Posés APRÈS la fusion : ce sont eux qui décident de la visibilité et de
    -- l'accès, un champ d'événement ne doit pas les écraser par mégarde.
    job.isEvent = true
    job.eventActive = active
    job.customCheck = function(ply)
        if not active then return false end
        if isfunction(extraCheck) then return extraCheck(ply) end
        return true
    end

    if not active then
        job.CustomCheckFailMsg = "Aucun événement en cours sur cet emplacement."
    end

    return DarkRP.createJob(name, job)
end

TEAM_EVENT1 = LBDH_EventJob(1, "jobevent")
TEAM_EVENT2 = LBDH_EventJob(2, "jobevent2")
TEAM_EVENT3 = LBDH_EventJob(3, "jobevent3")
TEAM_EVENT4 = LBDH_EventJob(4, "jobevent4")
TEAM_EVENT5 = LBDH_EventJob(5, "jobevent5")

-- =========================================================
-- SPÉCIALITÉ : LANCE-FLAMMES (whitelist via GAS.JobWhitelist, comme les autres spés)
-- Limité à 1 personne par côté. Armes gérées par le kit régiment (weapons vide).
-- =========================================================

TEAM_LBDH_US_FLAMETHROWER = DarkRP.createJob("✪ Flamethrower", {
    color = Color(218, 96, 30),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes un ingénieur de combat armé d'un lance-flammes. Votre objectif est d'anihiller les défenses ennemies en milieu confiné.]],
    weapons = {}, -- armes gérées par le kit LimKits (sh_config)
    command = "us_flamethrower",
    max = 1,
    salary = 120,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 40,
    level = 0,
    prefix = "41st",
    icon = "materials/f4/grades/flamethrower.png",
    specialityGroup = "us_flamethrower",
    specialityTitle = "Flamethrower",
    specialityStage = "Base",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})

TEAM_LBDH_ALL_FLAMMENWERFER = DarkRP.createJob("✠ Flammenwerfer", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes un ingénieur de combat armé d'un lance-flammes. Votre objectif est d'anihiller les défenses ennemies en milieu confiné.]],
    weapons = {}, -- armes gérées par le kit LimKits (sh_config)
    command = "all_flammenwerfer",
    max = 1,
    salary = 120,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 40,
    level = 0,
    prefix = "37.",
    icon = "materials/f4/grades/flamethrower.png",
    specialityGroup = "all_flammenwerfer",
    specialityTitle = "Flammenwerfer",
    specialityStage = "Base",
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})

-- =========================================================
-- FORMATEURS (US + ALL)
-- Rôle d'encadrement réservé à la whitelist : la whitelist GAS de ces deux jobs
-- est activée automatiquement par l'addon `lbdh_formateur`, donc personne ne peut
-- les prendre tant qu'un staff ne l'a pas whitelisté (F4 -> Whitelist GAS).
-- Limite de props (45) gérée par l'addon `limule_propslimit` via la clé de command
-- `us_formateur` / `all_formateur`. Le `props_limit` natif ci-dessous reste aligné
-- comme documentation / filet.
-- =========================================================

TEAM_LBDH_US_FORMATEUR = DarkRP.createJob("✪ Formateur", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes formateur : vous encadrez et entraînez les nouvelles recrues du camp allié.]],
    weapons = {},
    command = "us_formateur",
    max = 0,
    salary = 120,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 60,
    prefix = "Form",
    icon = "materials/f4/grades/enginer.png",
    canParachute = true,
    showInDisguiseKit = false,
    props_limit = 45,
})

TEAM_LBDH_ALL_FORMATEUR = DarkRP.createJob("✠ Formateur", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/pioneer/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes formateur : vous encadrez et entraînez les nouvelles recrues du camp de l'Axe.]],
    weapons = {},
    command = "all_formateur",
    max = 0,
    salary = 120,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 60,
    prefix = "Form",
    icon = "materials/f4/grades/enginer.png",
    canParachute = true,
    showInDisguiseKit = false,
    props_limit = 45,
})


--[[---------------------------------------------------------------------------
USAAF - IX Tactical Air Command (aviation alliée)
Grades calqués sur l'échelle du 67th Armored. Tenues : les playermodels
pilotes PM0V3 (addon PM US) — blouson de vol, trois visages du serveur ;
casquette, insignes de grade, casque de vol, lunettes et parachute en
bodygroups.
---------------------------------------------------------------------------]]

TEAM_USAAF_EN = DarkRP.createJob("✪ Enlisted Man · USAAF", {
    color = Color(74, 98, 138),
    model = {
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_01_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_04_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_06_pilot.mdl",
        "models/formal/infantry/en/formal_en_01.mdl",
        "models/formal/infantry/en/formal_en_04.mdl",
        "models/formal/infantry/en/formal_en_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Personnel du IX Tactical Air Command. Vous armez, ravitaillez et guidez les appareils qui appuient la percée en Normandie, sous les ordres de vos sous-officiers et officiers.]],
    weapons = {},
    command = "usaafen",
    customCheck = LBDH_RegimentSlotCap(USAAF_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 50,
    admin = 0,
    vote = false,
    category = "USAAF – IX Tactical Air Command",
    regiment = "USAAF – IX Tactical Air Command",
    rankTier = "enlisted",
    side = "US",
    hasLicense = false,
    sortOrder = 1,
    showInDisguiseKit = true,
    prefix = "IX TAC",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/private_first_class.png",
})

TEAM_USAAF_JNCO = DarkRP.createJob("✪ Junior NCO · USAAF", {
    color = Color(74, 98, 138),
    model = {
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_01_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_04_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_06_pilot.mdl",
        "models/formal/infantry/nco/formal_nco_01.mdl",
        "models/formal/infantry/nco/formal_nco_04.mdl",
        "models/formal/infantry/nco/formal_nco_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Sous-officier subalterne du IX Tactical Air Command. Vous encadrez le personnel au sol et assurez la liaison entre les équipages et le commandement.]],
    weapons = {},
    command = "usaafjnco",
    customCheck = LBDH_RegimentSlotCap(USAAF_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 95,
    admin = 0,
    vote = false,
    category = "USAAF – IX Tactical Air Command",
    regiment = "USAAF – IX Tactical Air Command",
    rankTier = "nco",
    side = "US",
    hasLicense = false,
    sortOrder = 2,
    showInDisguiseKit = true,
    prefix = "IX TAC",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/sergeant.png",
})

TEAM_USAAF_SNCO = DarkRP.createJob("✪ Senior NCO · USAAF", {
    color = Color(74, 98, 138),
    model = {
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_01_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_04_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_06_pilot.mdl",
        "models/formal/infantry/nco/formal_nco_01.mdl",
        "models/formal/infantry/nco/formal_nco_04.mdl",
        "models/formal/infantry/nco/formal_nco_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Sous-officier supérieur du IX Tactical Air Command. Vous dirigez les équipes au sol, planifiez les rotations et veillez à la discipline de l'unité.]],
    weapons = {},
    command = "usaafsnco",
    customCheck = LBDH_RegimentSlotCap(USAAF_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 125,
    admin = 0,
    vote = false,
    category = "USAAF – IX Tactical Air Command",
    regiment = "USAAF – IX Tactical Air Command",
    rankTier = "nco",
    side = "US",
    hasLicense = false,
    sortOrder = 3,
    showInDisguiseKit = true,
    prefix = "IX TAC",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/technical_sergeant.png",
})

TEAM_USAAF_CO = DarkRP.createJob("✪ Commissioned Officer · USAAF", {
    color = Color(74, 98, 138),
    model = {
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_01_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_04_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_06_pilot.mdl",
        "models/formal/infantry/co/formal_co_01.mdl",
        "models/formal/infantry/co/formal_co_04.mdl",
        "models/formal/infantry/co/formal_co_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Officier du IX Tactical Air Command. Vous commandez les missions d'appui aérien et répondez de vos hommes devant l'état-major.]],
    weapons = {},
    command = "usaafco",
    customCheck = LBDH_RegimentSlotCap(USAAF_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 170,
    admin = 0,
    vote = false,
    category = "USAAF – IX Tactical Air Command",
    regiment = "USAAF – IX Tactical Air Command",
    rankTier = "officer",
    side = "US",
    hasLicense = false,
    sortOrder = 4,
    showInDisguiseKit = true,
    prefix = "IX TAC",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/second_lieutenant.png",
})

TEAM_USAAF_GO = DarkRP.createJob("✪ General Officer · USAAF", {
    color = Color(74, 98, 138),
    model = {
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_01_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_04_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_06_pilot.mdl",
        "models/formal/go/general_01.mdl",
        "models/formal/go/us_general_04.mdl",
        "models/formal/go/us_general_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Général du IX Tactical Air Command. Vous dirigez l'ensemble de l'appui aérien tactique du secteur et coordonnez l'aviation avec les régiments au sol.]],
    weapons = {},
    command = "usaafgo",
    customCheck = LBDH_RegimentSlotCap(USAAF_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 185,
    admin = 0,
    vote = false,
    category = "USAAF – IX Tactical Air Command",
    regiment = "USAAF – IX Tactical Air Command",
    rankTier = "officer",
    side = "US",
    hasLicense = false,
    sortOrder = 5,
    showInDisguiseKit = true,
    prefix = "IX TAC",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/general.png",
})

-- Servant de DCA du IX TAC. Rattache au regiment aerien mais PAS a son cap de
-- 4 places : pas de LBDH_RegimentSlotCap ici, ses 2 slots s'ajoutent aux
-- aviateurs. `max = 2` suffit, DarkRP le compte par job.
-- Pas de `level` ni de `specialityGroup` : c'est un role d'escouade simple,
-- comme Anti-Tank. `squadSpeciality` le range dans la bonne famille du F4.
-- Le metier vaut brevet DCA : le servant peut s'asseoir sur sa piece sans
-- whitelist GAS (addons/lbdh_dca, BrevetExemptJobs). Le nombre de Bofors
-- POSEES est plafonne dans le meme addon (Quotas), a une par metier.
TEAM_LBDH_US_ANTIAIR = DarkRP.createJob("✪ Anti-Air", {
    color = Color(74, 98, 138),
    model = {
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_01_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_04_pilot.mdl",
        "models/models/hts/comradebear/pm0v3/player/usnavy/pilot/m41_s1_06_pilot.mdl",
        "models/formal/infantry/en/formal_en_01.mdl",
        "models/formal/infantry/en/formal_en_04.mdl",
        "models/formal/infantry/en/formal_en_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous servez une pièce de défense antiaérienne du IX Tactical Air Command. Votre objectif est de déployer une DCA fixe (M45 Quadmount, Bofors L60 ou 90 mm M1A1) ou mobile sur les axes d'approche et d'interdire le ciel aux appareils ennemis.]],
    weapons = {},
    command = "us_antiair",
    max = 2,
    salary = 120,
    admin = 0,
    vote = false,
    category = "USAAF – IX Tactical Air Command",
    regiment = "USAAF – IX Tactical Air Command",
    side = "US",
    hasLicense = false,
    sortOrder = 10,
    prefix = "AA",
    icon = "materials/f4/grades/artillery.png",
    squadSpeciality = true,
    -- F4 : affiché juste après les grades du régiment, pas dans la section
    -- « Spécialités d'escouade ». squadSpeciality reste pour son règlement.
    f4InlineRole = true,
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})

--[[---------------------------------------------------------------------------
Luftwaffe - Luftflotte 3 (aviation de l'Axe)
Grades calqués sur l'échelle du 17. Panzer. Tenue : la veste de vol en cuir
Luftwaffe (addon PM ALL), trois visages du serveur.
---------------------------------------------------------------------------]]

TEAM_LW_MANN = DarkRP.createJob("✠ Mannschaft · Luftwaffe", {
    color = Color(96, 106, 126),
    -- Veste de vol + tenue de ceremonie. Ce sont les memes m40formal que la
    -- FSM (cf. Specialite ALL - Sturmtrupp), en variante `en` pour le palier
    -- Hommes du rang : le pack PM ALL n'a pas de tenue de parade Luftwaffe
    -- propre. Meme montage que les jobs USAAF, qui ajoutent models/formal aux
    -- modeles de pilote.
    model = {
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_01.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl"
    },
    description = [[Personnel de la Luftflotte 3. Vous armez et ravitaillez les appareils qui défendent le ciel de Normandie, sous les ordres de vos supérieurs.]],
    weapons = {},
    command = "lwmann",
    customCheck = LBDH_RegimentSlotCap(LUFTWAFFE_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 50,
    admin = 0,
    vote = false,
    category = "Luftwaffe – Luftflotte 3",
    regiment = "Luftwaffe – Luftflotte 3",
    rankTier = "enlisted",
    side = "ALL",
    hasLicense = false,
    sortOrder = 1,
    showInDisguiseKit = true,
    prefix = "Lft.3",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/grenadier.png",
})

TEAM_LW_UFFZ = DarkRP.createJob("✠ Unteroffizier ohne Portepee · Luftwaffe", {
    color = Color(96, 106, 126),
    -- Tenue de ceremonie : variante `nco` (voir TEAM_LW_MANN).
    model = {
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_01.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl"
    },
    description = [[Sous-officier subalterne de la Luftflotte 3. Vous encadrez le personnel au sol et assurez la liaison entre les équipages et le commandement.]],
    weapons = {},
    command = "lwuffz",
    customCheck = LBDH_RegimentSlotCap(LUFTWAFFE_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 95,
    admin = 0,
    vote = false,
    category = "Luftwaffe – Luftflotte 3",
    regiment = "Luftwaffe – Luftflotte 3",
    rankTier = "nco",
    side = "ALL",
    hasLicense = false,
    sortOrder = 2,
    showInDisguiseKit = true,
    prefix = "Lft.3",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/unterscharfuhrer.png",
})

TEAM_LW_UFFZP = DarkRP.createJob("✠ Unteroffizier mit Portepee · Luftwaffe", {
    color = Color(96, 106, 126),
    -- Tenue de ceremonie : variante `nco` (voir TEAM_LW_MANN).
    model = {
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_01.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl"
    },
    description = [[Sous-officier supérieur de la Luftflotte 3. Vous dirigez les équipes au sol, planifiez les rotations et veillez à la discipline de l'unité.]],
    weapons = {},
    command = "lwuffzp",
    customCheck = LBDH_RegimentSlotCap(LUFTWAFFE_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 125,
    admin = 0,
    vote = false,
    category = "Luftwaffe – Luftflotte 3",
    regiment = "Luftwaffe – Luftflotte 3",
    rankTier = "nco",
    side = "ALL",
    hasLicense = false,
    sortOrder = 3,
    showInDisguiseKit = true,
    prefix = "Lft.3",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/oberscharfuhrer.png",
})

TEAM_LW_OFFZ = DarkRP.createJob("✠ Offizier · Luftwaffe", {
    color = Color(96, 106, 126),
    -- Tenue de ceremonie : variante `nco` faute de tenue de parade `co` cote
    -- allemand dans le pack (les officiers US, eux, ont models/formal/infantry/co).
    model = {
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_01.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl"
    },
    description = [[Officier de la Luftflotte 3. Vous commandez les missions aériennes du secteur et répondez de vos hommes devant l'état-major.]],
    weapons = {},
    command = "lwoffz",
    customCheck = LBDH_RegimentSlotCap(LUFTWAFFE_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 170,
    admin = 0,
    vote = false,
    category = "Luftwaffe – Luftflotte 3",
    regiment = "Luftwaffe – Luftflotte 3",
    rankTier = "officer",
    side = "ALL",
    hasLicense = false,
    sortOrder = 4,
    showInDisguiseKit = true,
    prefix = "Lft.3",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/untersturmfuhrer.png",
})

TEAM_LW_GEN = DarkRP.createJob("✠ General · Luftwaffe", {
    color = Color(96, 106, 126),
    -- Tenue de ceremonie : variante `nco` (voir TEAM_LW_OFFZ).
    model = {
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_01.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl"
    },
    description = [[Général de la Luftflotte 3. Vous dirigez l'ensemble de l'aviation du secteur et coordonnez la Luftwaffe avec les régiments au sol.]],
    weapons = {},
    command = "lwgen",
    customCheck = LBDH_RegimentSlotCap(LUFTWAFFE_TEAMS, LBDH_AVIATION_SLOTS),
    CustomCheckFailMsg = "Régiment complet : 4 joueurs maximum (tous grades confondus).",
    max = 0,
    salary = 185,
    admin = 0,
    vote = false,
    category = "Luftwaffe – Luftflotte 3",
    regiment = "Luftwaffe – Luftflotte 3",
    rankTier = "officer",
    side = "ALL",
    hasLicense = false,
    sortOrder = 5,
    showInDisguiseKit = true,
    prefix = "Lft.3",
    props_limit = 30,
    canParachute = true,
    icon = "materials/f4/grades/gruppenfuhrer.png",
})

-- Pendant allemand de ✪ Anti-Air. Memes regles : hors du cap de 4 places du
-- regiment, 2 slots propres, role d'escouade sans progression. Metier valant
-- brevet, et une seule Flak 18 posee a la fois (addons/lbdh_dca).
-- Historiquement la Flak lourde etait bien servie par la Luftwaffe, d'ou son
-- rattachement a la Luftflotte 3 plutot qu'au 37. Panzergrenadier.
TEAM_LBDH_ALL_FLAKARTILLERIST = DarkRP.createJob("✠ Flakartillerist", {
    color = Color(96, 106, 126),
    model = {
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_01.mdl",
        "models/jacket_luftwaffe_lf/jacket_luftwaffe_lf_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl"
    },
    description = [[Vous servez une pièce de Flak de la Luftflotte 3. Votre objectif est de mettre en batterie une DCA fixe (Flakvierling 38, 3,7 cm Flak 37 ou Flak 18 de 88) ou mobile sur les axes d'approche et d'interdire le ciel aux appareils ennemis.]],
    weapons = {},
    command = "all_flakartillerist",
    max = 2,
    salary = 120,
    admin = 0,
    vote = false,
    category = "Luftwaffe – Luftflotte 3",
    regiment = "Luftwaffe – Luftflotte 3",
    side = "ALL",
    hasLicense = false,
    sortOrder = 10,
    prefix = "Flak",
    icon = "materials/f4/grades/artillery.png",
    squadSpeciality = true,
    -- Même règle que ✪ Anti-Air : après les grades dans le F4.
    f4InlineRole = true,
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})

-- ============================================================================
-- BREVETS — jobs PORTEURS, jamais jouables
-- ============================================================================
--
-- Un brevet est une qualification attachee au JOUEUR, pas a son metier : le
-- servant de DCA garde son brevet qu'il joue Pionnier, Artilleur ou fusilier.
-- GAS ne sait whitelister que des JOBS, on cree donc un job qui ne sert qu'a
-- porter la whitelist. Le staff whiteliste les joueurs dessus (F4 -> Whitelist),
-- et addons/lbdh_dca interroge cette whitelist pour autoriser le siege.
--
-- Whitelister sur le vrai job Artilleur aurait donne au brevete le droit de le
-- JOUER, et fait sauter la limite de places du regiment. D'ou le job porteur.
--
-- Le job est injouable a trois niveaux :
--   * customCheck renvoie false -> DarkRP refuse le changement d'equipe ;
--   * ni `side` ni `regiment` ni isCivil/isStaff -> le F4 LBDH ne l'affiche
--     nulle part (mojito_f4/lua/lbdh_f4/cl_data.lua ne range que ces familles) ;
--   * la categorie "Brevets" a canSee = false pour le F4 DarkRP d'origine.
--
-- Il reste en revanche visible dans le menu Whitelist de GAS, qui liste les jobs
-- par categorie DarkRP sans consulter canSee. Les permissions GAS sont par job :
-- pour que le staff puisse delivrer le brevet, il lui faut
-- gmodadminsuite_jobwhitelist/<identifiant>/whitelist/... sur CE job.

TEAM_LBDH_BREVET_DCA = DarkRP.createJob("Brevet DCA", {
    color = Color(150, 150, 150),
    model = { "models/player/gman_high.mdl" }, -- jamais joue : modele neutre
    description = [[Qualification servant de DCA. Ce n'est pas un poste : il ne se prend pas, il se delivre depuis la whitelist GAS.]],
    weapons = {},
    command = "brevet_dca",
    max = 0,
    salary = 0,
    admin = 0,
    vote = false,
    category = "Brevets",
    hasLicense = false,
    sortOrder = 1,
    showInDisguiseKit = false,
    customCheck = function(ply) return false end,
    CustomCheckFailMsg = "Le brevet DCA n'est pas un poste : il se delivre par la whitelist.",
})

-- =========================================================
-- CLERGÉ (addon lbdh_clerge)
-- ---------------------------------------------------------
-- L'addon reconnaît le clergé à `clergy = true` et lit le grade dans
-- `clergyRank` (1 sacristain, 2 prêtre, 3 curé ; droits dans
-- lbdh_clerge/lua/lbdh_clerge/sh_config.lua). Aucun nom de job n'y est codé en
-- dur : on peut renommer ces jobs, ou donner les deux champs à un aumônier
-- militaire, sans toucher à l'addon.
-- Faute de ces jobs, l'ancienne version refusait tout à tout le monde.
-- Le F4 les range dans le groupe « Clergé » de l'onglet Civil, d'après leur
-- catégorie DarkRP (F4.Config.CivilGroups, mojito_f4/lua/lbdh_f4/sh_config.lua).
-- Placés EN FIN de liste : un job inséré plus haut décalerait le numéro
-- d'équipe de tous les jobs suivants (données rangées par numéro).
-- `clergySkin = 1` habillerait en évêque (skin 1 des soutanes « priest »).
-- =========================================================

TEAM_LBDH_CLERGE_SACRISTAIN = DarkRP.createJob("Sacristain", {
    color = Color(150, 120, 80),
    model = {
        "models/civil/male_01.mdl",
        "models/civil/male_02.mdl",
        "models/civil/male_03.mdl",
        "models/civil/male_04.mdl",
        "models/civil/male_05.mdl",
        "models/civil/male_06.mdl"
    },
    description = [[Vous veillez sur l'église. Vous sonnez les cloches (l'Angélus, la volée de la messe, le glas des obsèques, le tocsin quand le village est menacé), vous entretenez les cierges et vous servez la messe à l'encensoir.]],
    weapons = { "weapon_lbdh_encensoir" },
    command = "sacristain",
    max = 2,
    salary = 45,
    admin = 0,
    vote = false,
    category = "Clergé",
    hasLicense = false,
    sortOrder = 20,
    canParachute = false,
    props_limit = 30,
    showInDisguiseKit = false,
    prefix = "Sacr.",
    isCivil = true,
    clergy = true,
    clergyRank = 1,
    icon = "materials/f4/grades/sacristain.png",
})

TEAM_LBDH_CLERGE_VICAIRE = DarkRP.createJob("Vicaire", {
    color = Color(70, 60, 55),
    model = {
        "models/priest/priest_01.mdl",
        "models/priest/priest_02.mdl",
        "models/priest/priest_03.mdl",
        "models/priest/priest_04.mdl",
        "models/priest/priest_05.mdl",
        "models/priest/priest_06.mdl",
        "models/priest/priest_07.mdl",
        "models/priest/priest_08.mdl",
        "models/priest/priest_09.mdl"
    },
    description = [[Prêtre de la paroisse. Vous célébrez la messe, bénissez les fidèles, lisez l'Écriture, gravez les tombes et tenez le registre ; vous pouvez installer la cloche et le missel. Sur le champ de bataille, vous donnez l'extrême-onction aux mourants : elle leur laisse un peu plus de temps pour qu'un médecin arrive. Vous n'êtes d'aucun camp.]],
    weapons = { "weapon_lbdh_bible", "weapon_lbdh_benediction", "weapon_lbdh_encensoir" },
    command = "vicaire",
    max = 2,
    salary = 70,
    admin = 0,
    vote = false,
    category = "Clergé",
    hasLicense = false,
    sortOrder = 21,
    canParachute = false,
    props_limit = 30,
    showInDisguiseKit = false,
    prefix = "Abbé",
    isCivil = true,
    clergy = true,
    clergyRank = 2,
    icon = "materials/f4/grades/vicaire.png",
})

TEAM_LBDH_CLERGE_CURE = DarkRP.createJob("Curé", {
    color = Color(40, 35, 35),
    model = {
        "models/priest/priest_01.mdl",
        "models/priest/priest_02.mdl",
        "models/priest/priest_03.mdl",
        "models/priest/priest_04.mdl",
        "models/priest/priest_05.mdl",
        "models/priest/priest_06.mdl",
        "models/priest/priest_07.mdl",
        "models/priest/priest_08.mdl",
        "models/priest/priest_09.mdl"
    },
    description = [[Le curé de la paroisse. Vous faites tout ce que fait le vicaire, et vous répondez de l'église : vous seul pouvez rayer un acte du registre et installer le registre paroissial. Vous êtes la voix de la paroisse auprès des deux armées et de la population.]],
    weapons = { "weapon_lbdh_bible", "weapon_lbdh_benediction", "weapon_lbdh_encensoir" },
    command = "cure",
    max = 1,
    salary = 110,
    admin = 0,
    vote = false,
    category = "Clergé",
    hasLicense = false,
    sortOrder = 22,
    canParachute = false,
    props_limit = 30,
    showInDisguiseKit = false,
    prefix = "Curé",
    isCivil = true,
    clergy = true,
    clergyRank = 3,
    icon = "materials/f4/grades/cure.png",
})

--[[---------------------------------------------------------------------------
Canonniers antichar (MAJ escouades, 22/10)
-----------------------------------------------------------------------------
Seuls a poser le canon antichar a l'outil d'emplacement (custom_emplacementtool :
PaK 38 puis PaK 40 et PaK 43 / 57 mm M1 puis 3 pouces M5, selon le niveau
general) ; poste « canonnier » de l'escouade Pionniers. ACCESSIBLE EN ESCOUADE
SEULEMENT (24/10) : le chef de l'escouade le donne comme la MG d'un groupe
(ww2_squads, WW2Squads.RoleJobs, changeTeam force) ; au F4, le customCheck
refuse. Un par camp (une escouade Pionniers par camp). Pas de paliers.
Places ICI, a la fin du fichier : DarkRP numerote les jobs dans l'ordre des
createJob, et FPP range ses restrictions d'outils par numero, en base. Les
inserer plus haut decalerait le numero de tous les jobs suivants.
L'icone est provisoire (celle de l'antichar) : la vraie est a dessiner, sur
ebauches d'abord.
---------------------------------------------------------------------------]]
TEAM_LBDH_ALL_PAKSCHUETZE = DarkRP.createJob("✠ Pak-Richtschütze", {
    color = Color(150, 57, 45),
    model = {
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40c_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m40formal_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m43dot44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/nco/m44_s1_06.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_01.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_04.mdl",
        "models/hts/comradebear/pm0v3/player/wss/infantry/en/kharkovparka_a1_06.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_01_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_04_a5wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a1wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a3wf.mdl",
        "models/models/hts/comradebear/pm0v3/player/wss/infantry/en/m42smock_s1_06_a5wf.mdl"
    },
    description = [[Vous êtes le chef de pièce du canon antichar du Pioniertrupp, poste donné par le chef de l'escouade. Vous seul pouvez poser le canon antichar avec l'outil d'emplacement, au choix dès l'entrée : PaK 36, PaK 38, PaK 97/38, PaK 40 ou PaK 43/41. Les pionniers vous aident à le monter à la pelle. Votre objectif est de barrer une route aux blindés ennemis. Le canon disparaît 30 secondes après votre mort.]],
    weapons = {},
    command = "all_pakschuetze",
    max = 1,
    customCheck = function(ply) return false end, -- donné par l'escouade seulement
    CustomCheckFailMsg = "Poste donné par le chef d'une escouade de Pionniers (F2).",
    salary = 120,
    admin = 0,
    vote = false,
    category = "37. Panzergrenadier-Regiment",
    regiment = "37. Panzergrenadier-Regiment",
    side = "ALL",
    hasLicense = false,
    sortOrder = 11,
    prefix = "37.",
    icon = "materials/f4/grades/at.png",
    squadSpeciality = true, -- avec les rôles d'escouade dans le F4 (job simple, sans paliers)
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})

TEAM_LBDH_US_ATGUNNER = DarkRP.createJob("✪ AT Gunner", {
    color = Color(218, 184, 0),
    model = {
        "models/combat/infantry/en/m37_s1_01.mdl",
        "models/combat/infantry/en/m37_s1_04.mdl",
        "models/combat/infantry/en/m37_s1_06.mdl",
        "models/combat/infantry/en/m41_s1_01.mdl",
        "models/combat/infantry/en/m41_s1_04.mdl",
        "models/combat/infantry/en/m41_s1_06.mdl",
        "models/models/usarmy_ranger_m41_01.mdl",
        "models/models/usarmy_ranger_m41_02.mdl",
        "models/models/usarmy_ranger_m41_03.mdl",
        "models/models/m43_01.mdl",
        "models/models/m43_02.mdl",
        "models/models/m43_03.mdl",
        "models/combat/infantry/nco/m37_s1_01.mdl",
        "models/combat/infantry/nco/m37_s1_04.mdl",
        "models/combat/infantry/nco/m37_s1_06.mdl",
        "models/combat/infantry/nco/m41_s1_01.mdl",
        "models/combat/infantry/nco/m41_s1_04.mdl",
        "models/combat/infantry/nco/m41_s1_06.mdl",
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
    },
    description = [[Vous êtes le chef de pièce du canon antichar de l'Engineer Squad, poste donné par le chef de l'escouade. Vous seul pouvez poser le canon antichar avec l'outil d'emplacement, au choix dès l'entrée : canon de 37 mm M3, canon de 57 mm M1 ou canon de 3 pouces M5 (affût M1 ou M6). Les engineers vous aident à le monter à la pelle. Votre objectif est de barrer une route aux blindés ennemis. Le canon disparaît 30 secondes après votre mort.]],
    weapons = {},
    command = "us_atgunner",
    max = 1,
    customCheck = function(ply) return false end, -- donné par l'escouade seulement
    CustomCheckFailMsg = "Poste donné par le chef d'un Engineer Squad (F2).",
    salary = 120,
    admin = 0,
    vote = false,
    category = "41st Armored Infantry Regiment (2nd Armored)",
    regiment = "41st Armored Infantry Regiment (2nd Armored)",
    side = "US",
    hasLicense = false,
    sortOrder = 11,
    prefix = "41st",
    icon = "materials/f4/grades/at.png",
    squadSpeciality = true, -- avec les rôles d'escouade dans le F4 (job simple, sans paliers)
    canParachute = false,
    showInDisguiseKit = false,
    props_limit = 30,
})

--[[---------------------------------------------------------------------------
Chiens de police militaire (07/11)
-----------------------------------------------------------------------------
RP passif uniquement, réservé aux joueurs Premium, un chien par camp.
Règles et animation : addon lbdh_chien_police (pas d'arme, aucun dégât
infligé, ni véhicule, ni achat, ni capture ; il peut mourir).
Places ICI, à la fin du fichier, pour ne pas décaler les numéros de job
(restrictions FPP rangées par numéro).
L'icône est provisoire (celle du premier grade du régiment).
---------------------------------------------------------------------------]]
local function LBDH_ChienVIP(ply)
    local g = string.lower(IsValid(ply) and ply:GetUserGroup() or "")
    return g == "premium" or g == "prenium_gold"
end

TEAM_LBDH_US_CHIEN = DarkRP.createJob("✪ Sentry Dog · Military Police", {
    color = Color(40, 80, 180),
    model = { "models/lbdh/chien/berger_allemand.mdl" },
    description = [[Chien de garde du 2nd Military Police Platoon. Vous accompagnez les patrouilles et les postes de contrôle : vous flairez, aboyez, grognez, vous asseyez ou vous couchez sur ordre. RP passif uniquement : un chien ne porte aucune arme, ne blesse personne, ne conduit pas, n'achète rien et ne prend aucun point. Réservé aux joueurs Premium.]],
    weapons = {},
    command = "mpdog",
    max = 1,
    salary = 50,
    admin = 0,
    vote = false,
    customCheck = LBDH_ChienVIP,
    CustomCheckFailMsg = "Réservé aux joueurs Premium (boutique du serveur).",
    category = "2nd Military Police Platoon",
    regiment = "2nd Military Police Platoon",
    side = "US",
    hasLicense = false,
    sortOrder = 15,
    canParachute = false,
    prefix = "K-9",
    showInDisguiseKit = false,
    props_limit = 0,
    icon = "materials/f4/grades/private_first_class.png",
    chienPolice = true,
    rpPassif = true,
        "models/lbdh/manteau/manteau_us_01.mdl",
        "models/lbdh/manteau/manteau_us_04.mdl",
        "models/lbdh/manteau/manteau_us_06.mdl"
})

TEAM_LBDH_ALL_CHIEN = DarkRP.createJob("✠ Diensthund · Feldgendarmerie", {
    color = Color(120, 70, 20),
    model = { "models/lbdh/chien/berger_allemand.mdl" },
    description = [[Chien de service de la Feldgendarmerie-Kompanie 17. Vous accompagnez les patrouilles et les postes de contrôle : vous flairez, aboyez, grognez, vous asseyez ou vous couchez sur ordre. RP passif uniquement : un chien ne porte aucune arme, ne blesse personne, ne conduit pas, n'achète rien et ne prend aucun point. Réservé aux joueurs Premium.]],
    weapons = {},
    command = "feldhund",
    max = 1,
    salary = 50,
    admin = 0,
    vote = false,
    customCheck = LBDH_ChienVIP,
    CustomCheckFailMsg = "Réservé aux joueurs Premium (boutique du serveur).",
    category = "Feldgendarmerie-Kompanie 17",
    regiment = "Feldgendarmerie-Kompanie 17",
    side = "ALL",
    hasLicense = false,
    sortOrder = 15,
    canParachute = false,
    prefix = "Hund",
    showInDisguiseKit = false,
    props_limit = 0,
    icon = "materials/f4/grades/grenadier.png",
    chienPolice = true,
    rpPassif = true,
})


--[[---------------------------------------------------------------------------
Define which team joining players spawn into and what team you change to if demoted
---------------------------------------------------------------------------]]
GAMEMODE.DefaultTeam = TEAM_SPAWN

--[[---------------------------------------------------------------------------
Define which teams belong to civil protection
IMPORTANT : Ne pas mettre TEAM_POLICE / TEAM_CHIEF / TEAM_MAYOR si ces teams n'existent pas.
---------------------------------------------------------------------------]]
GAMEMODE.CivilProtection = {
    [TEAM_STAFF] = true,
}

--[[---------------------------------------------------------------------------
Hitman teams
IMPORTANT : Ton serveur n'utilise pas TEAM_MOB ici, donc on ne l'ajoute pas.
---------------------------------------------------------------------------]]
-- DarkRP.addHitmanTeam(TEAM_MOB)

