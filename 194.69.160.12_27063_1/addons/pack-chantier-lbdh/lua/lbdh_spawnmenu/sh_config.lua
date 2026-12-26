-- oink.industries
-- lua source: addons/pack-chantier-lbdh/lua/lbdh_spawnmenu/sh_config.lua
--[[ LBDH — Menu Q : configuration partagée (client et serveur). ]]--

LBDH_SpawnMenu = LBDH_SpawnMenu or {}
local SM = LBDH_SpawnMenu

--[[ Interrupteur serveur (08/11 : « laisse l'original ») : 0 = menu Q de GMod pour tout le monde, le menu LBDH
     reste charge mais ne s'ouvre pas ; 1 = menu LBDH. Repliquee aux clients, prend effet a la prochaine
     ouverture du menu. A mettre dans server.cfg (lbdh_spawnmenu_actif 1) le jour ou il est adopte. ]]--
SM.CvActif = CreateConVar("lbdh_spawnmenu_actif", "0", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY),
    "1 = menu Q LBDH a la place du menu GMod (0 = menu GMod d'origine)")

SM.Config = {
    --[[ Catégories du catalogue réservées à certains postes. Clé = nom EXACT de la catégorie dans
         lbdh_pack/data_0X.lua (ASCII, sans accent). groupes = command, specialityGroup ou category DarkRP
         du job (en minuscules). Le staff (permission SAM « vehicles », ou admin) passe toujours.
         Côté client la catégorie apparaît grisée avec un cadenas ; côté serveur la pose est refusée. ]]--
    Restrictions = {
        ["Mines & pieges"] = { groupes = { "us_engineer", "all_pionnier" }, label = "Pionniers et Génie" },
    },

    -- « Poser devant moi » : distance devant le joueur (unités) et délai entre deux poses (s).
    DistancePose = 80,
    DelaiPose = 0.25,

    -- Vignettes refaites par le menu (rendu hors écran, PNG en cache sur le disque du joueur). Puissance de 2.
    TailleIcone = 128,
    RendusParImage = 1,

    MaxRecents = 30,
    MaxResultats = 300,

    --[[ Vignettes des entités (onglet Entités) : les entités qui ne posent leur modèle qu'à l'Initialize n'ont
         pas d'ENT.Model lisible ; on donne ici le modèle à rendre. Les autres : ENT.Model / MDL / WorldModel, ou
         l'image entities/<classe>.png quand elle existe (canons et véhicules Panpito, armes ARC9). ]]--
    ModelesEntites = {
        limkits_armory = "models/codww2/auto/dun_gun_rack_vertical_01.mdl",
        limkits_armory_us = "models/codww2/auto/dun_gun_rack_vertical_01.mdl",
        lbdh_intendant = "models/formal/infantry/nco/formal_nco_01.mdl",
        limule_medical_box = "models/weapons/tfa_codww2/usa_health_cache/w_usa_health_cache.mdl",
        boitedemunlimule = "models/hts/ww2ns/props/eng/eng_supply_crate_01.mdl",
        courrier_boite_all = "models/codww2/auto/wlf_exterior_mailbox_01.mdl",
        courrier_boite_us = "models/props/cs_militia/mailbox01.mdl",
        courrier_carnet = "models/props/cs_havana/bookcase_small.mdl",
        gmt_instrument_piano = "models/fishy/furniture/piano.mdl",
        radio_allemand = "models/fallout3/vintageradio01.mdl",
        radio_anglais = "models/fallout3/vintageradio01.mdl",
        radio_francaise = "models/fallout3/vintageradio01.mdl",
        ww2_strategy_table = "models/hourofvictory/basedeskmap1.mdl",
        ent_lbdh_cloche = "models/props_church/sme_bell01.mdl",
        ent_lbdh_registre = "models/codww2/auto/par_office_binder_book_02.mdl",
        ent_lbdh_chaire = "models/codww2/auto/dun_belongings_book_03_opened.mdl",
        lbdh_blesse_lit_all = "models/props_c17/furnituremattress001a.mdl",
        lbdh_blesse_lit_us = "models/props_c17/furnituremattress001a.mdl",
        lbdh_entr_arti_all = "models/props_c17/furnituretable002a.mdl",
        lbdh_entr_arti_us = "models/props_c17/furnituretable002a.mdl",
        lbdh_entr_mines_champ = "models/codww2/auto/sign_mines_01.mdl",
        lbdh_entr_stand_all = "models/codww2/auto/sign_range_01.mdl",
        lbdh_entr_stand_us = "models/codww2/auto/sign_range_01.mdl",
    },

    -- Permissions SAM qui ouvrent les onglets staff (repli : IsAdmin).
    Permissions = {
        entites = "vehicles",       -- SAM n'a pas de permission « entities » active : même règle que les véhicules
        vehicules = "vehicles",
        armes = "spawn_weapons",
        pnj = "npcs",
    },
}

-- Staff au sens du menu : peut tout poser, voit les onglets Entités / Véhicules / Armes / PNJ.
function SM.EstStaff(ply)
    if not IsValid(ply) then return false end
    if ply.HasPermission then
        local ok, res = pcall(ply.HasPermission, ply, SM.Config.Permissions.vehicules)
        if ok and res then return true end
    end
    return ply:IsAdmin()
end

function SM.APermission(ply, nom)
    if not IsValid(ply) then return false end
    local perm = SM.Config.Permissions[nom]
    if perm and ply.HasPermission then
        local ok, res = pcall(ply.HasPermission, ply, perm)
        if ok then return res == true end
    end
    return ply:IsAdmin()
end

local function cle(v)
    if v == nil then return nil end
    local s = string.lower(string.Trim(tostring(v)))
    if s == "" then return nil end
    return s
end

-- Le poste du joueur fait-il partie des groupes autorisés d'une restriction ?
function SM.JobAutorise(ply, restriction)
    if not IsValid(ply) or not istable(restriction) then return false end
    local job = ply.getJobTable and ply:getJobTable()
    if not istable(job) then return false end
    local cles = { cle(job.command), cle(job.specialityGroup), cle(job.category) }
    for _, g in ipairs(restriction.groupes or {}) do
        local gg = cle(g)
        for _, k in ipairs(cles) do
            if k and k == gg then return true end
        end
    end
    return false
end

-- Restriction qui s'applique au joueur pour une catégorie (nil si libre).
function SM.VerrouCategorie(ply, nomCategorie)
    local r = SM.Config.Restrictions[nomCategorie]
    if not r then return nil end
    if SM.EstStaff(ply) or SM.JobAutorise(ply, r) then return nil end
    return r
end

