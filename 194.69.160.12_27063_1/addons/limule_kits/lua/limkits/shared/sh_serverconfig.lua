-- oink.industries
-- lua source: addons/limule_kits/lua/limkits/shared/sh_serverconfig.lua
--[[ limule_kits — réglages de l'armurerie en jeu, sur LimuleLib v3 (A.Config), PARTAGÉ.
     Depuis le 11/11 : limule_menu > Armurerie > Configuration, deux sections :
       - Kits : catalogue d'armes, armes de base par poste, armes autorisées par poste (niveau requis), armes
         communes, et le bouton « Ouvrir la liste à cocher » (champ custom « Listes ») qui ouvre l'éditeur à cocher
         de ces trois champs (limkits/client/cl_reglage_listes.lua, même config, mêmes contrôles) ;
       - Vitesse : course, marche, vitesse mini, poids avant blocage du saut, saut avec l'arme principale,
         bodygroups par arme.
     Avant : deux configs de l'ancienne lib (LimuleLib.ServerConfig « kits » et « vitesse », page « Réglages LBDH »).
     Fichier v3 : data/limule/config/limkits.json. Au PREMIER démarrage sans ce fichier, les anciens fichiers
     data/limulelib/config/kits.json et vitesse.json passent par leurs reprises historiques (ci-dessous, inchangées),
     puis sont recopiés dans le fichier v3 : les kits réglés en jeu sont gardés. Les anciens fichiers restent en
     place comme sauvegarde ; ils ne sont plus lus ensuite.
     Champs envoyés aux joueurs (client = true) : ceux que le menu et le F4 lisent (catalogue, kits, seuils de
     poids). Le reste (vitesses de base, bodygroups) reste sur le serveur.
     onApply MUTE LimKits.Config et LimKits.Speed.Config (lus par ww2_squads, limule_mechanic_system, mojito_f4),
     garde le coût par arme du .lua, et réapplique la vitesse des joueurs. Charge après sh_config. ]]

local A = Limule.GetAddon("limkits")
local C = LimKits.Config

-- Textes de l'addon (nom, description, libellés de l'éditeur) : français d'abord, anglais à côté.
Limule.Lang("limkits", "fr", {
    ["nom"] = "Armurerie",
    ["desc"] = "Choix de l'équipement au râtelier, kits par poste et vitesse selon le poids porté.",
    ["cat.kits"] = "Kits",
    ["cat.vitesse"] = "Vitesse",
    ["cfg.weapons"] = "Catalogue d'armes",
    ["cfg.weapons.desc"] = "Nom, catégorie et poids de chaque arme. Une arme absente du catalogue compte comme un équipement.",
    ["cfg.class"] = "Classe (id de l'arme)",
    ["cfg.name"] = "Nom affiché",
    ["cfg.description"] = "Description",
    ["cfg.category"] = "Catégorie",
    ["cfg.weight"] = "Poids",
    ["cat.primary"] = "Principale",
    ["cat.secondary"] = "Secondaire",
    ["cat.equipment"] = "Équipement",
    ["cfg.jobbase"] = "Armes de base par job",
    ["cfg.jobbase.desc"] = "Fournies d'office avec le kit. Clé : nom exact du poste DarkRP.",
    ["cfg.joballowed"] = "Armes autorisées par job",
    ["cfg.joballowed.desc"] = "Au choix du poste, avec le niveau requis (0 : aucun). Clé : nom exact du poste DarkRP.",
    ["cfg.common"] = "Armes communes (tous)",
    ["cfg.common.desc"] = "Au choix de tous les postes.",
    ["cfg.listes"] = "Liste à cocher des kits",
    ["cfg.listes.desc"] = "Coche les postes DarkRP et les armes du catalogue au lieu de taper leurs noms (armes de base, armes autorisées et niveau requis, armes communes).",
    ["cfg.baserun"] = "Vitesse de course",
    ["cfg.basewalk"] = "Vitesse de marche",
    ["cfg.minspeed"] = "Vitesse mini % (surcharge)",
    ["cfg.nojump"] = "Poids max avant blocage saut",
    ["cfg.nojumpprimary"] = "Saut bloqué avec l'arme principale en main",
    ["cfg.bodygroups"] = "Bodygroups par arme",
    ["cfg.bgclass"] = "Classe d'arme",
    ["cfg.bg"] = "Bodygroup",
    ["cfg.bgvalue"] = "Valeur",
    ["doc.catalogue"] = "Catalogue d'armes",
    ["doc.catalogue_ok"] = "{n} armes au catalogue",
    ["doc.catalogue_vide"] = "Le catalogue d'armes est vide : toutes les armes comptent comme équipement.",
    ["doc.catalogue_fix"] = "Remplir le catalogue dans Configuration > Kits.",
    ["val.poste"] = "Poste inconnu de DarkRP : {noms}. Recopie le nom exact du poste.",
    ["val.arme"] = "Arme absente du catalogue : {noms}. Ajoute-la d'abord au catalogue.",
    ["val.arme_base"] = "Arme introuvable : {noms}. Vérifie la classe de l'arme.",
})
Limule.Lang("limkits", "en", {
    ["nom"] = "Armoury",
    ["desc"] = "Equipment choice at the rack, kits per post and speed based on carried weight.",
    ["cat.kits"] = "Kits",
    ["cat.vitesse"] = "Speed",
    ["cfg.weapons"] = "Weapon catalogue",
    ["cfg.weapons.desc"] = "Name, category and weight of each weapon. A weapon missing from the catalogue counts as equipment.",
    ["cfg.class"] = "Class (weapon id)",
    ["cfg.name"] = "Display name",
    ["cfg.description"] = "Description",
    ["cfg.category"] = "Category",
    ["cfg.weight"] = "Weight",
    ["cat.primary"] = "Primary",
    ["cat.secondary"] = "Secondary",
    ["cat.equipment"] = "Equipment",
    ["cfg.jobbase"] = "Base weapons per job",
    ["cfg.jobbase.desc"] = "Issued as standard with the kit. Key: exact DarkRP job name.",
    ["cfg.joballowed"] = "Allowed weapons per job",
    ["cfg.joballowed.desc"] = "Chosen by the post, with the required level (0: none). Key: exact DarkRP job name.",
    ["cfg.common"] = "Common weapons (everyone)",
    ["cfg.common.desc"] = "Available to every post.",
    ["cfg.listes"] = "Kit checklist",
    ["cfg.listes.desc"] = "Tick DarkRP jobs and catalogue weapons instead of typing their names (base weapons, allowed weapons and required level, common weapons).",
    ["cfg.baserun"] = "Run speed",
    ["cfg.basewalk"] = "Walk speed",
    ["cfg.minspeed"] = "Minimum speed % (overload)",
    ["cfg.nojump"] = "Max weight before jumping is blocked",
    ["cfg.nojumpprimary"] = "No jumping with the primary weapon in hand",
    ["cfg.bodygroups"] = "Bodygroups per weapon",
    ["cfg.bgclass"] = "Weapon class",
    ["cfg.bg"] = "Bodygroup",
    ["cfg.bgvalue"] = "Value",
    ["doc.catalogue"] = "Weapon catalogue",
    ["doc.catalogue_ok"] = "{n} weapons in the catalogue",
    ["doc.catalogue_vide"] = "The weapon catalogue is empty: every weapon counts as equipment.",
    ["doc.catalogue_fix"] = "Fill in the catalogue in Configuration > Kits.",
    ["val.poste"] = "Unknown DarkRP job: {noms}. Copy the exact job name.",
    ["val.arme"] = "Weapon missing from the catalogue: {noms}. Add it to the catalogue first.",
    ["val.arme_base"] = "Weapon not found: {noms}. Check the weapon class.",
})

--[[ Anciens fichiers de l'ancienne lib (JSON à plat : { champ = valeur }), lus et écrits sans elle : la v3 charge
     l'addon avant que l'ancienne lib n'existe. Les reprises historiques ci-dessous ne tournent que tant que le
     fichier v3 n'existe pas (REPRISE) : une fois la config passée sur la v3, l'ancien fichier n'est plus touché. ]]
local V3_FICHIER = "limule/config/limkits.json"
local V2_KITS, V2_VITESSE = "limulelib/config/kits.json", "limulelib/config/vitesse.json"

local function lireV2(path)
    if not file.Exists(path, "DATA") then return nil end
    local t = util.JSONToTable(file.Read(path, "DATA") or "")
    return istable(t) and t or nil
end

local function ecrireV2(path, t)
    file.CreateDir(string.GetPathFromFilename(path))
    file.Write(path, util.TableToJSON(t, true) or "{}")
end

local REPRISE = SERVER and not file.Exists(V3_FICHIER, "DATA")

-- ---------------------------------------------------------------------
-- Reprise one-shot des kits par job (v2).
--
-- Les jobs du configurateur viennent du fichier persiste
-- data/limulelib/config/kits.json, qui PRIME sur les defauts de sh_config :
-- une cle presente mais vide ({}) reste vide, elle ne retombe pas sur le
-- defaut. La purge v1 avait vide JobBase/JobAllowed dans ce fichier pour en
-- sortir les jobs de l'ancien F4 ; resultat, plus aucun job n'avait de kit et
-- l'armurerie etait vide pour tout le monde.
--
-- On re-seme donc les jobs depuis sh_config, mais UNIQUEMENT ceux qui sont
-- absents ou vides dans le fichier : tout job deja configure en jeu est
-- conserve tel quel. Le marqueur garantit que ca ne tourne qu'une fois, pour
-- qu'un job volontairement vide par un admin le reste.
-- ---------------------------------------------------------------------
if REPRISE then
    local MARKER = "limkits/jobs_seed_v2.txt"
    if not file.Exists(MARKER, "DATA") then
        local path = "limulelib/config/kits.json"
        local saved = lireV2(path)

        if istable(saved) then
            local added = 0

            -- On ne seme QUE les jobs absents du fichier. Un job present mais
            -- vide est un choix explicite de l'admin (job volontairement sans
            -- arme) : on n'y touche pas. La purge v1 avait vide la table
            -- entiere, donc tous ses jobs sont "absents" et seront bien repris.
            local function seed(key, defaults)
                if not istable(saved[key]) then saved[key] = {} end
                for job, kit in pairs(defaults or {}) do
                    if saved[key][job] == nil then
                        saved[key][job] = table.Copy(kit)
                        added = added + 1
                    end
                end
            end

            seed("JobBase", C.JobBaseWeapons)
            seed("JobAllowed", C.JobAllowedWeapons)

            if added > 0 then
                ecrireV2(path, saved)
                A.log.info("Kits par job restaures dans kits.json (" .. added .. " entrees semees).")
            end
        end

        file.CreateDir("limkits")
        file.Write(MARKER, "1")
    end
end

-- ---------------------------------------------------------------------
-- Lance-flammes ARC9 -> TFA (18/09).
--
-- Les portages ARC9 de l'item Workshop 3752341579 sont retires au profit des
-- versions TFA CoD WW2 (tfa_at_call_of_duty_ww2_compressed_3401426465/lua/
-- autorun/lbdh_lance_flammes.lua). Le kits.json de la prod les cite dans le
-- catalogue et dans les armes autorisees des metiers lance-flammes : on renomme
-- les classes a CHAQUE chargement, sans marqueur, et on n'ecrit que si quelque
-- chose a change. Une ancienne config re-sauvegardee en jeu avant le changement
-- de map est ainsi rattrapee au chargement suivant.
-- ---------------------------------------------------------------------
if REPRISE then
    local REMPLACE = {
        arc9_codww2_flamethrower    = "tfa_codww2_flamethrower",
        arc9_codww2_flammenwerfer35 = "tfa_codww2_flammenwerfer35",
    }
    local path = "limulelib/config/kits.json"
    local saved = lireV2(path)

    if istable(saved) then
        local n = 0

        local function liste(l)
            if not istable(l) then return end
            for i, class in ipairs(l) do
                if REMPLACE[class] then
                    l[i] = REMPLACE[class]
                    n = n + 1
                end
            end
        end

        -- Catalogue : l'entree ARC9 prend la classe TFA (nom, poids et categorie
        -- conserves) ; si la classe TFA y est deja, le doublon ARC9 est retire.
        if istable(saved.Weapons) then
            local present = {}
            for _, e in ipairs(saved.Weapons) do
                if istable(e) and e.class then present[e.class] = true end
            end
            for i = #saved.Weapons, 1, -1 do
                local e = saved.Weapons[i]
                local neuf = istable(e) and REMPLACE[e.class]
                if neuf then
                    if present[neuf] then
                        table.remove(saved.Weapons, i)
                    else
                        e.class = neuf
                        present[neuf] = true
                    end
                    n = n + 1
                end
            end
        end

        -- Armes de base par job et armes communes : listes de classes.
        if istable(saved.JobBase) then
            for _, l in pairs(saved.JobBase) do liste(l) end
        end
        liste(saved.CommonAllowed)

        -- Armes autorisees : { classe = niveau }, ou liste de classes (ancien format).
        if istable(saved.JobAllowed) then
            for _, t in pairs(saved.JobAllowed) do
                if istable(t) and t[1] ~= nil then
                    liste(t)
                elseif istable(t) then
                    for vieux, neuf in pairs(REMPLACE) do
                        if t[vieux] ~= nil then
                            if t[neuf] == nil then t[neuf] = t[vieux] end
                            t[vieux] = nil
                            n = n + 1
                        end
                    end
                end
            end
        end

        if n > 0 then
            ecrireV2(path, saved)
            A.log.info("Lance-flammes ARC9 remplaces par les versions TFA dans kits.json (" .. n .. " references).")
        end
    end
end

-- ---------------------------------------------------------------------
-- Echelle des pionniers (21/09).
--
-- weapon_ladder_yl (Workshop 3411066267, modele WW2 par lbdh_echelles_ww2)
-- rejoint les armes de base des Pionniers et Engineers. kits.json primant sur
-- sh_config, on l'ajoute UNE fois aux kits deja configures (marqueur) : si un
-- admin la retire ensuite en jeu, elle ne revient pas.
-- ---------------------------------------------------------------------
if REPRISE then
    local MARKER = "limkits/echelles_v1.txt"
    if not file.Exists(MARKER, "DATA") then
        local path = "limulelib/config/kits.json"
        local saved = lireV2(path)
        if istable(saved) then
            local CLASSE = "weapon_ladder_yl"
            local n = 0

            if istable(saved.JobBase) then
                for job, l in pairs(saved.JobBase) do
                    if istable(l) and isstring(job)
                        and (string.StartWith(job, "✠ Pionnier") or string.StartWith(job, "✪ Engineer"))
                        and not table.HasValue(l, CLASSE) then
                        l[#l + 1] = CLASSE
                        n = n + 1
                    end
                end
            end

            if istable(saved.Weapons) then
                local present = false
                for _, e in ipairs(saved.Weapons) do
                    if istable(e) and e.class == CLASSE then present = true break end
                end
                local d = C.WeaponDatabase and C.WeaponDatabase[CLASSE]
                if not present and d then
                    saved.Weapons[#saved.Weapons + 1] = { class = CLASSE, name = d.name, description = d.description, category = d.category, weight = d.weight }
                    n = n + 1
                end
            end

            if n > 0 then
                ecrireV2(path, saved)
                A.log.info("Echelle ajoutee aux kits des pionniers dans kits.json (" .. n .. " entrees).")
            end
        end
        file.CreateDir("limkits")
        file.Write(MARKER, "1")
    end
end

-- ---------------------------------------------------------------------
-- Pistolets (12/10).
--
-- Seuls le P38 et le M1911 etaient distribues : Luger, PPK, C96, M712,
-- Browning HP et S&W M1917 (qui ont tous leurs skins) ne servaient a
-- personne. Chaque job recoit ses pistolets selon son camp et son grade,
-- avec un niveau requis : { classe = niveau }. La police, l'aviation et le
-- service de sante ont en plus l'arme de poing propre a leur service. Les
-- recrues restent sans arme.
--
-- Ajout UNE fois a kits.json (marqueur) et seulement pour les armes absentes
-- du job : un niveau deja regle en jeu est garde, et une arme retiree ensuite
-- par un admin ne revient pas. Les memes regles completent les defauts de
-- sh_config (serveur sans kits.json).
-- ---------------------------------------------------------------------
local function trouve(job, ...)
    for _, mot in ipairs({ ... }) do
        if string.find(job, mot, 1, true) then return true end
    end
    return false
end

local function pistoletsDuJob(job)
    if not isstring(job) then return nil end
    local p = {}

    if string.StartWith(job, "✠") or string.StartWith(job, "Specialite ALL") or string.StartWith(job, "DAK") then
        if trouve(job, "Anwärter") then
            return nil -- les recrues n'ont aucune arme
        elseif trouve(job, "Doktor", "Kranken") then
            p.arc9_doi_p38, p.arc9_doi_ppk, p.arc9_doi_luger = 0, 0, 15
        elseif trouve(job, "Unteroffizier") then
            p.arc9_doi_p38, p.arc9_doi_luger, p.arc9_doi_c96, p.arc9_doi_c96_carbine = 0, 0, 20, 45
        elseif trouve(job, "Offizier", "General", "Formateur") then
            p.arc9_doi_p38, p.arc9_doi_luger, p.arc9_doi_ppk, p.arc9_doi_c96, p.arc9_doi_c96_carbine = 0, 0, 0, 10, 30
        else
            p.arc9_doi_p38, p.arc9_doi_luger, p.arc9_doi_c96 = 0, 15, 30
            if trouve(job, "Sturmtrupp") then p.arc9_doi_c96_carbine = 40 end
        end
        if trouve(job, "Feldgendarmerie", "Luftwaffe") then p.arc9_doi_ppk = 0 end
        return p
    end

    if string.StartWith(job, "✪") or string.StartWith(job, "Specialite US") then
        if trouve(job, "Recruit") then
            return nil -- les recrues n'ont aucune arme
        elseif trouve(job, "Doctor", "Field Medic", "Litter Bearer") then
            p.arc9_doi_m1911, p.arc9_doi_sw1917 = 0, 0
        elseif trouve(job, "NCO") then
            p.arc9_doi_m1911, p.arc9_doi_browninghp = 0, 25
        elseif trouve(job, "Officer", "officer", "Formateur") then
            p.arc9_doi_m1911, p.arc9_doi_browninghp = 0, 0
        else
            p.arc9_doi_m1911, p.arc9_doi_browninghp = 0, 40
        end
        -- Le revolver M1917 reste l'arme de la Military Police (et des sanitaires).
        if trouve(job, "Military Police") then p.arc9_doi_sw1917 = 0 end
        return p
    end

    return nil -- autres camps (SAS...) : inchanges
end

-- Ajoute a une table JobAllowed les armes que regles(job, t) donne et que le
-- job n'a pas encore ; rend le nombre d'ajouts.
local function completer(jobAllowed, regles)
    local n = 0
    for job, t in pairs(jobAllowed or {}) do
        local p = istable(t) and regles(job, t)
        if p then
            local liste = t[1] ~= nil -- ancien format : liste de classes
            for class, niveau in pairs(p) do
                if liste then
                    if not table.HasValue(t, class) then t[#t + 1] = class n = n + 1 end
                elseif t[class] == nil then
                    t[class] = niveau
                    n = n + 1
                end
            end
        end
    end
    return n
end

local function completerPistolets(jobAllowed)
    return completer(jobAllowed, pistoletsDuJob)
end

completerPistolets(C.JobAllowedWeapons)

if REPRISE then
    local MARKER = "limkits/pistolets_v1.txt"
    if not file.Exists(MARKER, "DATA") then
        local path = "limulelib/config/kits.json"
        local saved = lireV2(path)
        if istable(saved) then
            local n = 0
            if istable(saved.JobAllowed) then n = completerPistolets(saved.JobAllowed) end

            -- Chaque pistolet doit figurer au catalogue, sinon il retombe en
            -- "equipment" et sort du slot Secondaire de l'armurerie.
            if istable(saved.Weapons) then
                local present = {}
                for _, e in ipairs(saved.Weapons) do
                    if istable(e) and e.class then present[e.class] = true end
                end
                for _, class in ipairs({ "arc9_doi_p38", "arc9_doi_luger", "arc9_doi_ppk", "arc9_doi_c96", "arc9_doi_c96_carbine",
                                          "arc9_doi_m1911", "arc9_doi_sw1917", "arc9_doi_browninghp" }) do
                    local d = C.WeaponDatabase and C.WeaponDatabase[class]
                    if not present[class] and d then
                        saved.Weapons[#saved.Weapons + 1] = { class = class, name = d.name, description = d.description, category = d.category, weight = d.weight }
                        n = n + 1
                    end
                end
            end

            if n > 0 then
                ecrireV2(path, saved)
                A.log.info("Pistolets ajoutes aux kits dans kits.json (" .. n .. " entrees).")
            end
        end
        file.CreateDir("limkits")
        file.Write(MARKER, "1")
    end
end

-- ---------------------------------------------------------------------
-- Canonniers antichar (MAJ escouades, 22/10).
--
-- Deux jobs nouveaux (✠ Pak-Richtschütze, ✪ AT Gunner) : kits.json primant
-- sur sh_config, on y seme leurs kits UNE fois (marqueur), seulement s'ils en
-- sont absents. Pistolets compris (memes regles que ci-dessus).
-- ---------------------------------------------------------------------
if REPRISE then
    local MARKER = "limkits/canonniers_v1.txt"
    if not file.Exists(MARKER, "DATA") then
        local path = "limulelib/config/kits.json"
        local saved = lireV2(path)
        if istable(saved) then
            local n = 0
            saved.JobBase = istable(saved.JobBase) and saved.JobBase or {}
            saved.JobAllowed = istable(saved.JobAllowed) and saved.JobAllowed or {}
            for _, job in ipairs({ "✠ Pak-Richtschütze", "✪ AT Gunner" }) do
                if saved.JobBase[job] == nil and C.JobBaseWeapons[job] then
                    saved.JobBase[job] = table.Copy(C.JobBaseWeapons[job])
                    n = n + 1
                end
                if saved.JobAllowed[job] == nil and C.JobAllowedWeapons[job] then
                    saved.JobAllowed[job] = table.Copy(C.JobAllowedWeapons[job])
                    n = n + 1
                end
            end
            if n > 0 then
                ecrireV2(path, saved)
                A.log.info("Kits des canonniers antichar ajoutes dans kits.json (" .. n .. " entrees).")
            end
        end
        file.CreateDir("limkits")
        file.Write(MARKER, "1")
    end
end

-- ---------------------------------------------------------------------
-- Armes principales a skins inutilisees (12/10).
--
-- Ithaca 37 et MKb-42(W) n'etaient dans aucun kit ; Thompson M1928, BAR et
-- MP-34 dans un ou deux. Elles rejoignent les kits des grades (et de
-- quelques specialites) avec un niveau requis. Seuls les jobs qui ont DEJA
-- une arme principale en recoivent : un job sans principale (aviateurs,
-- sanitaires, generaux, recrues) l'est volontairement. Les mitrailleuses
-- restent aux mitrailleurs. Meme mecanique que les pistolets : ajout unique
-- a kits.json (marqueur), armes absentes seulement.
-- ---------------------------------------------------------------------
local function aUnePrincipale(t)
    for k, v in pairs(t) do
        local class = isstring(k) and k or v
        local d = C.WeaponDatabase and C.WeaponDatabase[class]
        if d and d.category == "primary" then return true end
    end
    return false
end

local function armesDuJob(job, t)
    if not isstring(job) or not aUnePrincipale(t) then return nil end
    local p = {}

    if string.StartWith(job, "✠") or string.StartWith(job, "Specialite ALL") or string.StartWith(job, "DAK") then
        if trouve(job, "Anwärter", "Doktor", "Kranken") then return nil end
        if trouve(job, "Sturmtrupp") then
            p.arc9_doi_mkb42w, p.arc9_doi_mp34 = 0, 15
        elseif trouve(job, "Unteroffizier") then
            p.arc9_doi_mp34, p.arc9_doi_mkb42w = 15, 25
        elseif trouve(job, "Offizier", "General", "Formateur") then
            p.arc9_doi_mp34, p.arc9_doi_mkb42w = 0, 15
        elseif trouve(job, "Pionnier") then
            p.arc9_doi_mp34 = 30
        end
        return p
    end

    if string.StartWith(job, "✪") or string.StartWith(job, "Specialite US") then
        if trouve(job, "Recruit", "Doctor", "Field Medic", "Litter Bearer") then return nil end
        local mp = trouve(job, "Military Police")
        if trouve(job, "Specialite US - Assault") then
            p.arc9_doi_ithaca, p.arc9_doi_tommy = 0, 15
        elseif trouve(job, "NCO") then
            p.arc9_doi_tommy, p.arc9_doi_ithaca = 20, 25
            if not mp and not trouve(job, "Armored") then p.arc9_doi_bar = 40 end
        elseif trouve(job, "Officer", "officer", "Formateur") then
            p.arc9_doi_tommy, p.arc9_doi_ithaca = 0, 15
        elseif trouve(job, "Engineer") then
            p.arc9_doi_ithaca = 30
        elseif trouve(job, "Enlisted Man") then
            p.arc9_doi_bar = 45
            if mp then p.arc9_doi_ithaca = 20 end
        end
        -- Le fusil a pompe est l'arme de maintien de l'ordre de la MP.
        if mp and p.arc9_doi_ithaca then p.arc9_doi_ithaca = 0 end
        return p
    end

    return nil
end

completer(C.JobAllowedWeapons, armesDuJob)

if REPRISE then
    local MARKER = "limkits/armes_skins_v1.txt"
    if not file.Exists(MARKER, "DATA") then
        local path = "limulelib/config/kits.json"
        local saved = lireV2(path)
        if istable(saved) then
            local n = 0
            if istable(saved.JobAllowed) then n = completer(saved.JobAllowed, armesDuJob) end

            if istable(saved.Weapons) then
                local present = {}
                for _, e in ipairs(saved.Weapons) do
                    if istable(e) and e.class then present[e.class] = true end
                end
                for _, class in ipairs({ "arc9_doi_ithaca", "arc9_doi_mkb42w", "arc9_doi_tommy", "arc9_doi_bar", "arc9_doi_mp34" }) do
                    local d = C.WeaponDatabase and C.WeaponDatabase[class]
                    if not present[class] and d then
                        saved.Weapons[#saved.Weapons + 1] = { class = class, name = d.name, description = d.description, category = d.category, weight = d.weight }
                        n = n + 1
                    end
                end
            end

            if n > 0 then
                ecrireV2(path, saved)
                A.log.info("Armes a skins ajoutees aux kits dans kits.json (" .. n .. " entrees).")
            end
        end
        file.CreateDir("limkits")
        file.Write(MARKER, "1")
    end
end

-- ---------------------------------------------------------------------
-- Pistolets de signalisation (25/10).
--
-- Leuchtpistole 34 (allemands) et AN-M8 (americains), addon
-- lbdh_pistolet_signal : arme de BASE de tous les sous-officiers et
-- officiers, generaux et formateurs compris, toutes armes confondues (char,
-- aviation, police). Meme mecanique que l'echelle : ajout UNE fois a
-- kits.json (marqueur), seulement aux jobs qui ne l'ont pas ; une arme
-- retiree ensuite par un admin ne revient pas. Les defauts de sh_config
-- sont completes a chaque chargement.
-- ---------------------------------------------------------------------
local function signalDuJob(job)
    if not isstring(job) then return nil end
    if string.StartWith(job, "✠") and trouve(job, "Unteroffizier", "Offizier", "General", "Formateur") then
        return "lbdh_leuchtpistole"
    end
    if string.StartWith(job, "✪") and trouve(job, "NCO", "Officer", "officer", "Formateur") then
        return "lbdh_pistolet_m8"
    end
    return nil
end

local function completerSignal(jobBase)
    local n = 0
    for job, l in pairs(jobBase or {}) do
        local class = istable(l) and signalDuJob(job)
        if class and not table.HasValue(l, class) then
            l[#l + 1] = class
            n = n + 1
        end
    end
    return n
end

completerSignal(C.JobBaseWeapons)

if REPRISE then
    local MARKER = "limkits/signal_v1.txt"
    if not file.Exists(MARKER, "DATA") then
        local path = "limulelib/config/kits.json"
        local saved = lireV2(path)
        if istable(saved) then
            local n = 0
            if istable(saved.JobBase) then n = completerSignal(saved.JobBase) end

            if istable(saved.Weapons) then
                local present = {}
                for _, e in ipairs(saved.Weapons) do
                    if istable(e) and e.class then present[e.class] = true end
                end
                for _, class in ipairs({ "lbdh_leuchtpistole", "lbdh_pistolet_m8" }) do
                    local d = C.WeaponDatabase and C.WeaponDatabase[class]
                    if not present[class] and d then
                        saved.Weapons[#saved.Weapons + 1] = { class = class, name = d.name, description = d.description, category = d.category, weight = d.weight }
                        n = n + 1
                    end
                end
            end

            if n > 0 then
                ecrireV2(path, saved)
                A.log.info("Pistolets de signalisation ajoutes aux kits dans kits.json (" .. n .. " entrees).")
            end
        end
        file.CreateDir("limkits")
        file.Write(MARKER, "1")
    end
end

-- ---------------------------------------------------------------------
-- Passage sur LimuleLib v3 (11/11) : reprise UNIQUE des deux anciennes
-- configs vers data/limule/config/limkits.json, au premier démarrage sans
-- ce fichier (après les reprises historiques ci-dessus, qui ont mis
-- l'ancien kits.json à jour). Les valeurs gardent leur forme : la lib v3 a
-- les mêmes types (list, map, levelmap, strlist) et les revérifie au
-- chargement. Les anciens fichiers restent sur le disque.
-- ---------------------------------------------------------------------
local CHAMPS_KITS = { "Weapons", "JobBase", "JobAllowed", "CommonAllowed" }
local CHAMPS_VITESSE = { "BaseRun", "BaseWalk", "MinSpeed", "NoJump", "NoJumpPrimary", "Bodygroups" }

if REPRISE then
    local kits, vitesse = lireV2(V2_KITS), lireV2(V2_VITESSE)
    local values, n = {}, 0
    for _, k in ipairs(CHAMPS_KITS) do
        if kits and kits[k] ~= nil then values[k] = kits[k] n = n + 1 end
    end
    for _, k in ipairs(CHAMPS_VITESSE) do
        if vitesse and vitesse[k] ~= nil then values[k] = vitesse[k] n = n + 1 end
    end
    if n > 0 then
        if Limule.Files.WriteJSON(V3_FICHIER, { rev = 1, values = values }) then
            A.log.info("Anciens réglages kits/vitesse repris dans %s (%d champs).", V3_FICHIER, n)
        else
            A.log.error("Reprise des anciens réglages kits/vitesse impossible : %s non écrit.", V3_FICHIER)
        end
    end
end

-- Snapshot des coûts (non éditables ici) pour les réinjecter à l'apply.
local original = table.Copy(C.WeaponDatabase or {})

local function dbToList()
    local l = {}
    for class, d in pairs(C.WeaponDatabase or {}) do
        l[#l + 1] = { class = class, name = d.name, description = d.description, category = d.category, weight = d.weight }
    end
    table.sort(l, function(a, b) return (a.name or a.class) < (b.name or b.class) end)
    return l
end

-- Convertit JobAllowedWeapons (job -> liste de classes, format fichier) vers
-- job -> { classe = niveau requis }. Si déjà au format niveau, on le conserve.
local function allowedToLevelMap()
    local out = {}
    for job, list in pairs(C.JobAllowedWeapons or {}) do
        local inner = {}
        if istable(list) then
            if list[1] ~= nil then -- liste de classes -> niveau 0 par défaut
                for _, class in ipairs(list) do inner[class] = 0 end
            else -- déjà { classe = niveau }
                for class, lvl in pairs(list) do inner[class] = tonumber(lvl) or 0 end
            end
        end
        out[job] = inner
    end
    return out
end

local SP = LimKits.Speed.Config
local bgDefault = {}
for class, data in pairs(SP.WeaponBodygroups) do
    bgDefault[#bgDefault + 1] = { class = class, bg = data.id, value = data.value }
end

--[[ Vérification des noms tapés à la main (retouche du 11/11, relecture). L'éditeur de la lib n'a pas de liste de
     postes ni d'armes pour les champs map, levelmap et strlist (LimuleUIKVEditor et LimuleUIChips sont des champs
     libres ; un champ custom n'est pas enregistré par A.Config). Sans ce contrôle, une faute de frappe laissait un
     poste sans arme, sans aucun message. validate tourne sur le serveur (qui tranche) et dans l'éditeur (message
     sous le champ). Seuls les noms AJOUTÉS sont refusés : un ancien poste retiré de DarkRP ou une ancienne arme
     déjà enregistrés ne bloquent pas l'enregistrement du reste. ]]
local function postesConnus()
    if not istable(RPExtraTeams) or #RPExtraTeams == 0 then return nil end -- DarkRP pas là : pas de contrôle
    local t = {}
    for _, job in ipairs(RPExtraTeams) do
        if istable(job) and isstring(job.name) then t[job.name] = true end
    end
    return t
end

-- Classes du catalogue tel qu'il sera enregistré (celui de l'éditeur s'il change en même temps).
local function catalogueDe(prospective)
    local t = {}
    local liste = istable(prospective) and prospective.Weapons
    if istable(liste) then
        for _, e in ipairs(liste) do
            if istable(e) and isstring(e.class) and e.class ~= "" then t[e.class] = true end
        end
    else
        for class in pairs(C.WeaponDatabase or {}) do t[class] = true end
    end
    return t
end

local function ensemble(v)
    local t = {}
    if not istable(v) then return t end
    if v[1] ~= nil then
        for _, s in ipairs(v) do if isstring(s) then t[s] = true end end
    else
        for k in pairs(v) do if isstring(k) then t[k] = true end end
    end
    return t
end

local function message(cle, noms)
    if #noms == 0 then return nil end
    table.sort(noms)
    local extrait = {}
    for i = 1, math.min(#noms, 3) do extrait[i] = "« " .. noms[i] .. " »" end
    local texte = table.concat(extrait, ", ") .. (#noms > 3 and ", …" or "")
    return A.L(cle, { noms = texte })
end

-- Postes et armes ajoutés dans une table poste -> armes (JobBase : liste ; JobAllowed : { classe = niveau }).
-- horsCatalogue : une arme installée mais absente du catalogue est acceptée (armes de base : outils, radio…).
local function verifierParPoste(key, horsCatalogue)
    return function(value, prospective)
        if not istable(value) then return nil end
        local avant = Limule.Config.Get("limkits", key)
        avant = istable(avant) and avant or {}
        local postes, cat = postesConnus(), catalogueDe(prospective)
        local mauvaisPostes, mauvaisesArmes, vus = {}, {}, {}
        for job, armes in pairs(value) do
            if postes and avant[job] == nil and not postes[job] then mauvaisPostes[#mauvaisPostes + 1] = tostring(job) end
            local deja = ensemble(avant[job])
            for class in pairs(ensemble(armes)) do
                -- l'arme installée n'est cherchée que pour une arme ajoutée (pas pour tout le fichier à chaque fois)
                if not deja[class] and not vus[class]
                    and not (cat[class] or (horsCatalogue and weapons.GetStored(class) ~= nil)) then
                    vus[class] = true
                    mauvaisesArmes[#mauvaisesArmes + 1] = class
                end
            end
        end
        return message("val.poste", mauvaisPostes)
            or message(horsCatalogue and "val.arme_base" or "val.arme", mauvaisesArmes)
    end
end

local function verifierCommunes(value, prospective)
    if not istable(value) then return nil end
    local deja, cat, mauvaises = ensemble(Limule.Config.Get("limkits", "CommonAllowed")), catalogueDe(prospective), {}
    for class in pairs(ensemble(value)) do
        if not deja[class] and not cat[class] then mauvaises[#mauvaises + 1] = class end
    end
    return message("val.arme", mauvaises)
end

-- Le F4 (mojito_f4) garde en cache le kit qu'il affiche : on le prévient quand les kits changent chez le joueur.
local function prevenirF4()
    local F4 = LBDH and LBDH.F4
    if istable(F4) and isfunction(F4.InvalidateKits) then pcall(F4.InvalidateKits) end
end

A.Config({
    name = "limkits.nom",
    fields = {
        -- Kits
        { key = "Weapons", name = "limkits.cfg.weapons", desc = "limkits.cfg.weapons.desc", category = "limkits.cat.kits",
          type = "list", client = true, default = dbToList(),
          entry = {
              { key = "class",       name = "limkits.cfg.class",       type = "string", max = 128 },
              { key = "name",        name = "limkits.cfg.name",        type = "string", max = 128 },
              { key = "description", name = "limkits.cfg.description", type = "text", max = 1024 },
              { key = "category",    name = "limkits.cfg.category",    type = "choice", default = "equipment",
                choices = { "primary", "secondary", "equipment" },
                labels = { primary = "limkits.cat.primary", secondary = "limkits.cat.secondary", equipment = "limkits.cat.equipment" } },
              { key = "weight",      name = "limkits.cfg.weight",      type = "int", default = 0, min = 0, max = 100 },
          } },
        -- Liste à cocher des trois champs qui suivent (demande du 11/11), placée avant eux pour se voir sans faire
        -- défiler leurs longues listes : un bouton qui ouvre l'éditeur de limkits/client/cl_reglage_listes.lua.
        -- Champ custom : ni valeur, ni fichier, ni envoi (la lib les ignore) ; l'éditeur enregistre JobBase,
        -- JobAllowed et CommonAllowed de cette même config.
        { key = "Listes", name = "limkits.cfg.listes", desc = "limkits.cfg.listes.desc", category = "limkits.cat.kits",
          type = "custom", panel = function(row) return LimKits.BoutonListes and LimKits.BoutonListes(row) end },
        { key = "JobBase", name = "limkits.cfg.jobbase", desc = "limkits.cfg.jobbase.desc", category = "limkits.cat.kits",
          type = "map", client = true, default = table.Copy(C.JobBaseWeapons or {}), validate = verifierParPoste("JobBase", true) },
        { key = "JobAllowed", name = "limkits.cfg.joballowed", desc = "limkits.cfg.joballowed.desc", category = "limkits.cat.kits",
          type = "levelmap", client = true, levelMin = 0, levelMax = 999, default = allowedToLevelMap(),
          validate = verifierParPoste("JobAllowed", false) },
        { key = "CommonAllowed", name = "limkits.cfg.common", desc = "limkits.cfg.common.desc", category = "limkits.cat.kits",
          type = "strlist", client = true, default = table.Copy(C.CommonAllowedWeapons or {}), validate = verifierCommunes },

        -- Vitesse (seuils de poids envoyés aux joueurs : la jauge du menu les affiche)
        { key = "BaseRun",  name = "limkits.cfg.baserun",  category = "limkits.cat.vitesse", type = "int", default = SP.BaseRun,  min = 50, max = 1000 },
        { key = "BaseWalk", name = "limkits.cfg.basewalk", category = "limkits.cat.vitesse", type = "int", default = SP.BaseWalk, min = 50, max = 1000 },
        { key = "MinSpeed", name = "limkits.cfg.minspeed", category = "limkits.cat.vitesse", type = "int", client = true,
          default = SP.WeightThresholds.MinSpeed, min = 0, max = 100 },
        { key = "NoJump",   name = "limkits.cfg.nojump",   category = "limkits.cat.vitesse", type = "int", client = true,
          default = SP.WeightThresholds.NoJump, min = 0, max = 200 },
        { key = "NoJumpPrimary", name = "limkits.cfg.nojumpprimary", category = "limkits.cat.vitesse", type = "bool", default = SP.NoJumpPrimary },
        { key = "Bodygroups", name = "limkits.cfg.bodygroups", category = "limkits.cat.vitesse", type = "list", default = bgDefault,
          entry = {
              { key = "class", name = "limkits.cfg.bgclass", type = "string", max = 128 },
              { key = "bg",    name = "limkits.cfg.bg",      type = "int", default = 0, min = 0, max = 16 },
              { key = "value", name = "limkits.cfg.bgvalue", type = "int", default = 0, min = 0, max = 16 },
          } },
    },
    -- Serveur : toutes les valeurs. Client : seulement les champs client = true (les autres valent nil, on n'y
    -- touche pas). changed est vide au chargement, rempli à la réception des valeurs du serveur.
    onApply = function(cfg, changed)
        -- Catalogue (coût réinjecté depuis le snapshot d'origine).
        -- Un catalogue vide n'est jamais un choix d'admin : sans lui, toute arme
        -- retombe sur la catégorie "equipment" et disparaît donc des slots
        -- Principale / Secondaire de l'armurerie. On garde alors le catalogue du
        -- .lua plutôt que de l'effacer (config partielle, sync tronquée...).
        -- CLIENT uniquement : cote serveur, un catalogue vide est une decision
        -- d'admin qui doit s'appliquer.
        if cfg.Weapons ~= nil then
            local weapons = cfg.Weapons
            if CLIENT and #weapons == 0 and next(original) ~= nil then
                A.log.warn("Config reçue sans aucune arme : catalogue local conservé.")
            else
                table.Empty(C.WeaponDatabase)
                for _, e in ipairs(weapons) do
                    if e.class and e.class ~= "" then
                        local o = original[e.class]
                        C.WeaponDatabase[e.class] = {
                            category = e.category or "equipment",
                            name = (e.name ~= nil and e.name ~= "") and e.name or e.class,
                            description = e.description or "",
                            weight = e.weight or 0,
                            cost = (o and o.cost) or 0,
                        }
                    end
                end
            end
        end

        -- Armes de base par job.
        if cfg.JobBase ~= nil then
            C.JobBaseWeapons = C.JobBaseWeapons or {}
            table.Empty(C.JobBaseWeapons)
            for job, list in pairs(cfg.JobBase) do C.JobBaseWeapons[job] = list end
        end

        -- Armes autorisées par job.
        if cfg.JobAllowed ~= nil then
            C.JobAllowedWeapons = C.JobAllowedWeapons or {}
            table.Empty(C.JobAllowedWeapons)
            for job, list in pairs(cfg.JobAllowed) do C.JobAllowedWeapons[job] = list end
        end

        -- Armes communes à tous.
        if cfg.CommonAllowed ~= nil then
            C.CommonAllowedWeapons = C.CommonAllowedWeapons or {}
            table.Empty(C.CommonAllowedWeapons)
            for _, class in ipairs(cfg.CommonAllowed) do C.CommonAllowedWeapons[#C.CommonAllowedWeapons + 1] = class end
        end

        -- Vitesse.
        if cfg.BaseRun ~= nil then SP.BaseRun = cfg.BaseRun end
        if cfg.BaseWalk ~= nil then SP.BaseWalk = cfg.BaseWalk end
        if cfg.MinSpeed ~= nil then SP.WeightThresholds.MinSpeed = cfg.MinSpeed end
        if cfg.NoJump ~= nil then SP.WeightThresholds.NoJump = cfg.NoJump end
        if cfg.NoJumpPrimary ~= nil then SP.NoJumpPrimary = cfg.NoJumpPrimary end
        if cfg.Bodygroups ~= nil then
            table.Empty(SP.WeaponBodygroups)
            for _, e in ipairs(cfg.Bodygroups) do
                if e.class and e.class ~= "" then
                    SP.WeaponBodygroups[e.class] = { id = e.bg, value = e.value }
                end
            end
        end

        if CLIENT then
            -- Valeurs du serveur reçues (et non les défauts du .lua posés au chargement) : le menu le sait.
            if istable(changed) and #changed > 0 then LimKits.ConfigRecue = true end
            prevenirF4()
        end

        -- Rafraîchit la vitesse des joueurs vivants (les poids sont lus du catalogue).
        if SERVER and LimKits.Speed.UpdateAll then LimKits.Speed.UpdateAll() end
    end,
})

