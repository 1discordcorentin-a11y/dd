-- oink.industries
-- lua source: addons/lp_armes/lua/lp_armes/sh_fas.lua
--[[-------------------------------------------------------------------------
    lp_armes 1.1.0 : migration des armes à feu TFA → FA:S 2.0 (décision du 07/12/2026, table validée le 08/12)
    Seules les armes à feu changent. Taser, lacrymo, grenades, C4, molotov et mêlée restent en TFA / nos systèmes.

    - LPArmes.FAS.Remplace : arme TFA → arme FA:S. Sert à convertir :
        · les armes rangées (sac, coffres de la banque, coffres de véhicule) à leur lecture (lp_inventaire, lp_garage) ;
        · les armes des métiers DarkRP (RPExtraTeams, armes par défaut) au démarrage ;
        · tout Give d'une ancienne classe par un autre addon (filet de sécurité, sv_fas.lua).
    - Armes de service (métier / police) : classes dérivées lp_fas_*_metier / _police (lua/weapons/), comme avant
      avec les variantes TFA, pour qu'elles restent distinctes des armes civiles.
    - Réglages appliqués à toutes les armes FA:S (tables enregistrées, jamais les fichiers des packs) :
        · accessoires : coupés en 1.1.0 ; depuis 1.1.9 tous montés d'office et réglables (F.Accessoires, sv_fas.lua) ;
        · plus de chargeurs offerts à chaque prise en main (ExtraMags : FA:S en donne dès que le mode dérive de
          sandbox, donc sur DarkRP → munitions infinies en rangeant / ressortant l'arme) ;
        · un chargeur plein à la remise de l'arme, sans réserve en plus (DefaultClip = ClipSize) ;
        · munitions ramenées aux 6 types du F4 (ammo.lua inchangé, réserve des joueurs conservée) ;
        · noms affichés.
---------------------------------------------------------------------------]]
local A = LPArmes
A.FAS = A.FAS or {}
local F = A.FAS

F.Remplace = {
    -- pistolets
    tfa_ins2_glock_p80        = "fas2_glock20",
    tfa_ins2_glock_p80_metier = "lp_fas_glock20_metier",
    tfa_ins2_glock_p80_police = "lp_fas_glock20_police",
    tfa_ins2_m9               = "fas2_m1911",
    tfa_ins2_m9_metier        = "lp_fas_m1911_metier",
    tfa_ins2_m9_police        = "lp_fas_p226_police",
    tfa_ins2_cz75             = "fas2_m1911",
    tfa_ins2_gsh18            = "fas2_ots33",
    tfa_ins2_deagle           = "fas2_deagle",
    tfa_ins2_thanez_cobra     = "fas2_ragingbull",
    -- pistolets-mitrailleurs
    tfa_mwr_uzi               = "fas2_uzi",
    tfa_mwr_mac10             = "fas2_mac11",
    tfa_mwr_vz61              = "fas2_mac11",
    tfa_mwr_fang45            = "fas2_mp5k",
    tfa_ins2_spectre          = "fas2_mp5k",
    tfa_ins2_mp7              = "fas2_pp19",
    tfa_ins2_krissv           = "fas2_pp19",
    tfa_mwr_mp5_police        = "lp_fas_mp5a5_police",
    tfa_ins2_ump45_police     = "lp_fas_mp5sd6_police",
    -- fusils
    tfa_ins2_ak12             = "fas2_ak12",
    tfa_ins2_ak74_r           = "fas2_ak74",
    tfa_mwr_ak74u             = "fas2_ak47",
    tfa_ins2_rpk_r            = "fas2_rpk",
    tfa_ins2_cw_ar15_police   = "fas2_m4a1",     -- arsenal du RAID : armes ordinaires (comme avant)
    tfa_ins2_fas2_g36c_police = "fas2_g36c",
    tfa_ins2_417_police       = "fas2_sr25",
    -- pompe
    tfa_ins2_nova             = "fas2_rem870",
    tfa_ins2_ksg_police       = "fas2_m3s90",
    tfa_ins2_m590o_police     = "lp_fas_rem870_police",
    -- précision
    tfa_ins2_remington_m24_sws        = "fas2_m24",
    tfa_ins2_remington_m24_sws_metier = "lp_fas_m24_metier",
    tfa_ins2_k98              = "fas2_m14",
    tfa_ins2_gol              = "fas2_m21",
    tfa_ins2_m107_police      = "fas2_m82",      -- vendu aux civils et à l'arsenal du RAID (comme avant)
}

-- munitions : types des 6 boîtes du F4 (darkrpmodification ammo.lua)
local MUN = {
    pistol = { "fas2_glock20", "fas2_m1911", "fas2_ots33", "fas2_p226" },
    ["357"] = { "fas2_deagle", "fas2_ragingbull" },
    smg1 = { "fas2_uzi", "fas2_mac11", "fas2_mp5k", "fas2_pp19", "fas2_mp5a5", "fas2_mp5sd6" },
    ar2 = { "fas2_ak12", "fas2_ak74", "fas2_ak47", "fas2_rpk", "fas2_an94", "fas2_galil", "fas2_rk95", "fas2_sks",
            "fas2_g3", "fas2_famas", "fas2_sg550", "fas2_sg552", "fas2_m4a1", "fas2_g36c", "fas2_sr25" },
    buckshot = { "fas2_rem870", "fas2_m3s90", "fas2_toz34", "fas2_ks23" },
    SniperPenetratedRound = { "fas2_m24", "fas2_m14", "fas2_m21", "fas2_m82" },
}
-- 1.1.9 (09/12, demande) : accessoires FA:S. Toute arme FA:S arrive avec un accessoire monté dans chaque emplacement
-- (viseur, canon/silencieux, chargeur, poignée, bipied, crosse, munitions) ; le joueur garde tous les accessoires et
-- ajuste dans le menu de personnalisation FA:S (touche V depuis 1.1.14, puis touches 1 à 9).
F.Accessoires = F.Accessoires or {
    Actifs     = true,       -- false : accessoires coupés comme en 1.1.0
    MonterTout = true,       -- un accessoire monté d'office dans chaque emplacement, à la première prise en main
    Viseur     = "compm4",   -- viseur préféré (point rouge Aimpoint) quand l'arme le propose, sinon le premier de la liste
}

F.Munitions = {}
for typ, l in pairs(MUN) do for _, c in ipairs(l) do F.Munitions[c] = typ end end

F.Noms = {
    fas2_glock20 = "Glock 20", fas2_m1911 = "M1911", fas2_ots33 = "OTs-33 Pernach", fas2_p226 = "SIG P226",
    fas2_deagle = "Desert Eagle", fas2_ragingbull = "Raging Bull",
    fas2_uzi = "Uzi", fas2_mac11 = "M11A1", fas2_mp5k = "MP5K", fas2_pp19 = "PP-19 Bizon",
    fas2_mp5a5 = "MP5A5", fas2_mp5sd6 = "MP5SD6",
    fas2_ak12 = "AK-12", fas2_ak74 = "AK-74", fas2_ak47 = "AK-47", fas2_rpk = "RPK-47", fas2_an94 = "AN-94",
    fas2_galil = "Galil", fas2_rk95 = "Sako RK-95", fas2_sks = "SKS", fas2_g3 = "G3A3", fas2_famas = "FAMAS F1",
    fas2_sg550 = "SG 550", fas2_sg552 = "SG 552", fas2_m4a1 = "M4A1", fas2_g36c = "G36C", fas2_sr25 = "SR-25",
    fas2_rem870 = "Remington 870", fas2_m3s90 = "M3 Super 90", fas2_toz34 = "TOZ-34", fas2_ks23 = "KS-23",
    fas2_m24 = "M24", fas2_m14 = "M14", fas2_m21 = "M21", fas2_m82 = "Barrett M82",
}

-- 1.1.5 : position de l'arme dans la main (vue des autres joueurs / 3e personne). FA:S dessine le modèle CS:S à la
-- main droite décalé de WMPos (droite, avant, haut) et tourné de WMAng (tangage, lacet, roulis). Le P226 du pack avait
-- un réglage faux (arme au-dessus de la main).
-- 1.1.11 (09/12) : la 1.1.5 reprenait le réglage du M1911 en le croyant sur le même modèle : FAUX, le M1911 dessine
-- w_1911.mdl (SWEP.WM), tourné de 180° ; le P226 dessine le modèle CS:S w_pist_p228.mdl → canon vers le joueur.
-- On reprend le réglage du Glock 20 du même auteur, lui aussi un modèle CS:S (w_pist_glock18.mdl) : pas de demi-tour.
-- Les classes dérivées (lp_fas_p226_police) en héritent. Réglage en jeu : lp_armes_main (cl_compat.lua).
F.Main = {
    fas2_p226 = { pos = Vector(-1.5, 3.5, -2), ang = Vector(0, 0, 180) },
}

-- arme TFA → équivalent FA:S (ou la classe elle-même)
function F.Convertir(classe)
    return isstring(classe) and F.Remplace[classe] or classe
end

local function estFAS(classe)
    return weapons.IsBasedOn(classe, "fas2_base") or weapons.IsBasedOn(classe, "fas2_base_shotgun")
end
F.EstFAS = estFAS

-- type de munitions d'une classe FA:S (les dérivées lp_fas_* prennent celui de leur arme de base)
local function munitionDe(classe)
    local c, garde = classe, 0
    while isstring(c) and garde < 6 do
        if F.Munitions[c] then return F.Munitions[c] end
        local s = weapons.GetStored(c)
        c, garde = s and s.Base, garde + 1
    end
end

-- réglages communs à toutes les armes FA:S (idempotent)
function F.Appliquer()
    local n = 0
    for _, t in ipairs(weapons.GetList()) do
        local c = t.ClassName
        if isstring(c) and c ~= "fas2_base" and c ~= "fas2_base_shotgun" and estFAS(c) then
            local s = weapons.GetStored(c)
            local e = weapons.Get(c)
            if s and e then
                -- 1.1.9 : serveur = menu autorisé (fas2_attach / detach) ; client = jamais (la touche C reste au menu C
                -- de lp_hud ; la personnalisation s'ouvre depuis son entrée « Accessoires de l'arme »)
                s.NoAttachmentMenu = CLIENT or not F.Accessoires.Actifs
                s.ExtraMags = false
                s.AttOnPickUp = false
                if not istable(s.Primary) then s.Primary = {} end
                local typ = munitionDe(c)
                if typ then s.Primary.Ammo = typ end
                local cs = tonumber(e.Primary and e.Primary.ClipSize)
                if cs and cs > 0 then s.Primary.DefaultClip = cs end
                if F.Noms[c] then s.PrintName = F.Noms[c] end
                -- 1.1.9 : client : la table « last » de chaque emplacement existe d'avance (FA:S ne la crée qu'en
                -- parcourant les accessoires dans son menu ; un accessoire monté par le serveur avant planterait sinon)
                if CLIENT and istable(s.Attachments) then
                    for _, g in pairs(s.Attachments) do if istable(g) and not istable(g.last) then g.last = {} end end
                end
                local m = F.Main[c]
                if m then s.WMPos, s.WMAng = Vector(m.pos), Vector(m.ang) end
                for _, w in ipairs(ents.FindByClass(c)) do
                    if m then w.WMPos, w.WMAng = Vector(m.pos), Vector(m.ang) end
                    w.NoAttachmentMenu, w.ExtraMags, w.AttOnPickUp = s.NoAttachmentMenu, false, false
                    if CLIENT and istable(w.Attachments) then
                        for _, g in pairs(w.Attachments) do if istable(g) and not istable(g.last) then g.last = {} end end
                    end
                    if typ and istable(w.Primary) then w.Primary.Ammo = typ end
                    if F.Noms[c] then w.PrintName = F.Noms[c] end
                end
                n = n + 1
            end
        end
    end
    F.Applique = true
    F.Nombre = n
    return n
end

---------------------------------------------------------------- métiers DarkRP
local function convertirListe(l)
    local n = 0
    if not istable(l) then return 0 end
    for i, c in ipairs(l) do
        local nv = F.Remplace[c]
        if nv then l[i] = nv n = n + 1 end
    end
    return n
end

-- Armes des métiers DarkRP (RPExtraTeams[].weapons) et armes par défaut : anciennes classes TFA remplacées au
-- démarrage, des deux côtés pour les éventuelles anciennes configurations. Indispensable : lp_inventaire reconnaît une arme de métier
-- en la cherchant dans cette liste (sinon une arme de métier FA:S serait vue comme ordinaire → rangeable, revendable).
function F.ConvertirMetiers()
    local n = 0
    for _, job in pairs(RPExtraTeams or {}) do n = n + convertirListe(job.weapons) end
    local cfg = GAMEMODE and GAMEMODE.Config
    if cfg then n = n + convertirListe(cfg.DefaultWeapons) end
    F.MetiersConvertis = (F.MetiersConvertis or 0) + n
    return n
end


