-- oink.industries
-- lua source: addons/ark_craft/lua/sam/modules/ark_sam_craft.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  ARK_CRAFT — LES COMMANDES D'ADMINISTRATION (SAM)
--
--  Tout ce qu'un administrateur peut avoir à faire sur l'artisanat d'un joueur,
--  au même endroit : le métier, les ressources, les niveaux, les recettes.
--
--  LE MÉTIER EN TÊTE, parce que c'est la demande qui reviendra : le choix est
--  DÉFINITIF côté joueur, donc la seule façon de réparer un mauvais clic est
--  ici. `metier_reset` remet le personnage devant l'écran des trois voies.
--
--  PAS DE LISTE DÉROULANTE POUR LES RESSOURCES, et c'est un piège connu de ce
--  serveur : SAM fige les options d'un menu AU CHARGEMENT du module, et la
--  table des ressources vit dans un addon chargé après lui. On prend donc du
--  texte, validé À L'EXÉCUTION — `craft_ressources` donne les noms exacts.
--
--  Tout passe par les fonctions du jeu (`Choix.Imposer`, `Inv.Ajouter`,
--  `Metier.PoserNiveau`…) : pas de chemin parallèle qui écrirait la base
--  autrement que le jeu lui-même.
-- ============================================================================

if SAM_LOADED then return end

local sam, command = sam, sam.command

-- ── Les aides serveur ───────────────────────────────────────────────────────

local Cid, Rafraichir
if SERVER then
    --- Le personnage chargé d'une cible, ou nil et un mot d'explication.
    function Cid(target)
        if not IsValid(target) then return nil, "joueur invalide" end
        local cid = target.ark_char_id
        if not cid then return nil, "aucun personnage chargé" end
        if not ARK_CRAFT or not ARK_CRAFT.Inv or not ARK_CRAFT.Inv.Stock(cid) then
            return nil, "fiche d'artisanat pas encore chargée"
        end
        return cid
    end

    --- L'écran du joueur suit ce que l'administrateur vient de changer.
    function Rafraichir(target)
        if not IsValid(target) then return end
        if ARK_CRAFT.EnvoyerStock then ARK_CRAFT.EnvoyerStock(target) end
        if ARK_CRAFT.EnvoyerMetiers then ARK_CRAFT.EnvoyerMetiers(target) end
    end
end

--- Le verrou de développement, avant la permission SAM.
---
--- Tant qu'`ARK_CRAFT.DEV` est levé, seuls les comptes de sa liste passent —
--- le rang SAM ne suffit pas. Le drapeau éteint, cette fonction dit toujours
--- oui et les permissions déclarées sur chaque commande redeviennent seules
--- juges.
local function Verrouille(ply)
    if SERVER and ARK_CRAFT and ARK_CRAFT.DevAutorise
        and not ARK_CRAFT.DevAutorise(ply) then
        if ARK_CRAFT.DevRefuser then ARK_CRAFT.DevRefuser(ply) end
        return true
    end
    return false
end

local function Echec(ply, msg)
    if IsValid(ply) then
        ply:ChatPrint("[Artisanat] " .. msg)
    else
        print("[ark_craft] " .. msg)
    end
end

command.set_category("Arkaia Artisanat")

-- ── Le métier ───────────────────────────────────────────────────────────────

command.new("metier_reset")
    :SetPermission("ark_metier_reset", "admin")
    :Help("Efface le metier du personnage actuel : il rechoisira devant un poste.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        if not SERVER then return end
        if Verrouille(ply) then return end
        local target = targets[1]
        local cid, err = Cid(target)
        if not cid then Echec(ply, err) return end

        -- L'ANNONCE ATTEND LA BASE. Elle partait avant l'ecriture : une base
        -- indisponible annoncait publiquement un effacement qui n'avait pas eu
        -- lieu, et le metier revenait au rechargement.
        ARK_CRAFT.Choix.Imposer(cid, "",
            IsValid(ply) and ply:Nick() or "console",
            function(ok, motif)
                if not ok then Echec(ply, motif or "échec.") return end
                Rafraichir(target)
                sam.player.send_message(nil, "{A} a efface le metier de {T}",
                    { A = ply, T = { target } })
            end)
    end)
:End()

command.new("metier_definir")
    :SetPermission("ark_metier_definir", "admin")
    :Help("Impose un metier : atelier, forge ou alchimie.")
    :AddArg("player", { single_target = true })
    :AddArg("text", { hint = "atelier|forge|alchimie" })
    :OnExecute(function(ply, targets, poste)
        if not SERVER then return end
        if Verrouille(ply) then return end
        local target = targets[1]
        local cid, err = Cid(target)
        if not cid then Echec(ply, err) return end

        poste = string.lower(string.Trim(tostring(poste or "")))
        if not ARK_CRAFT.POSTES[poste] then
            Echec(ply, "Métier inconnu. Les trois : atelier, forge, alchimie.")
            return
        end

        -- L'ANNONCE ATTEND LA BASE, et les recettes de depart sont deja
        -- accordees quand elle part : `Imposer` s'en charge avant de rappeler.
        -- Le joueur n'a plus a se reconnecter pour les voir.
        ARK_CRAFT.Choix.Imposer(cid, poste,
            IsValid(ply) and ply:Nick() or "console",
            function(ok, motif, accordees)
                if not ok then Echec(ply, motif or "échec.") return end
                Rafraichir(target)

                sam.player.send_message(nil, "{A} a defini le metier de {T} : {V}",
                    { A = ply, T = { target }, V = ARK_CRAFT.POSTES[poste].nom })

                if IsValid(ply) and (accordees or 0) > 0 then
                    ply:ChatPrint(string.format(
                        "[Artisanat] %d recette(s) de départ accordée(s).", accordees))
                end
            end)
    end)
:End()

-- ── Les ressources ──────────────────────────────────────────────────────────

command.new("craft_donner")
    :SetPermission("ark_craft_donner", "superadmin")
    :Help("Donne des ressources d'artisanat. Noms exacts : craft_ressources.")
    :AddArg("player", { single_target = true })
    :AddArg("text", { hint = "ressource" })
    :AddArg("number", { hint = "quantite", min = 1, max = 1000, round = true })
    :OnExecute(function(ply, targets, res, qte)
        if not SERVER then return end
        if Verrouille(ply) then return end
        local target = targets[1]
        local cid, err = Cid(target)
        if not cid then Echec(ply, err) return end

        res = string.lower(string.Trim(tostring(res or "")))
        if not ARK_CRAFT.RES[res] then
            Echec(ply, "Ressource inconnue : « " .. res .. " ». Voir craft_ressources.")
            return
        end

        -- UN DON D'OBJETS PASSE PAR LA MEME PORTE QUE LES AUTRES. Depuis le
        -- 16/09, le give du staff n'est ouvert qu'au super-administrateur (ou
        -- vers un personnage d'animation) depuis SAM, et chaque don autorise
        -- est journalise ; la console, sans auteur, reste refusee.
        local details = string.format("%dx %s -> %s (perso %d)", qte, res, target:Nick(), cid)
        if ARK_GIVE_BLOQUE and not ARK_GIVE_BLOQUE.Autorise(ply, target, "craft_donner", details) then
            ARK_GIVE_BLOQUE.Refuser(ply, "craft_donner", details)
            return
        end

        -- Don du staff : il peut depasser le plafond de potions portees, et on
        -- le lui signale.
        local pris = ARK_CRAFT.Inv.Ajouter(cid, res, qte, true)
        Rafraichir(target)
        if pris > 0 and ArkInventory and ArkInventory.SignalerPotionsForcees then
            ArkInventory.SignalerPotionsForcees(ply, cid, ARK_CRAFT.ResVersF4 and ARK_CRAFT.ResVersF4(res) or res)
        end

        -- IL N'Y A PLUS DE PLAFOND DE RESSOURCES. `Ajouter` est tout-ou-rien :
        -- il rend la quantité entière, ou zéro. Un refus ne veut donc plus dire
        -- « sac plein » — ça n'existe plus — mais que le sac F4 n'était pas
        -- chargé, ou que la ressource n'a pas d'objet correspondant.
        if pris <= 0 then
            Echec(ply, "Rien n'a été donné : le sac F4 du personnage n'est pas "
                    .. "chargé, ou cette ressource n'a pas d'objet correspondant.")
        end
        if pris > 0 then
            sam.player.send_message(nil, "{A} a donne {V} a {T}",
                { A = ply, T = { target },
                  V = pris .. "x " .. (ARK_CRAFT.RES[res].label or res) })
        end
    end)
:End()

command.new("craft_retirer")
    :SetPermission("ark_craft_retirer", "superadmin")
    :Help("Retire des ressources d'artisanat.")
    :AddArg("player", { single_target = true })
    :AddArg("text", { hint = "ressource" })
    :AddArg("number", { hint = "quantite", min = 1, max = 1000, round = true })
    :OnExecute(function(ply, targets, res, qte)
        if not SERVER then return end
        if Verrouille(ply) then return end
        local target = targets[1]
        local cid, err = Cid(target)
        if not cid then Echec(ply, err) return end

        res = string.lower(string.Trim(tostring(res or "")))
        if not ARK_CRAFT.RES[res] then
            Echec(ply, "Ressource inconnue : « " .. res .. " ».")
            return
        end

        -- On retire ce qu'il a, pas ce qu'on demande : « retire 100 fers » sur
        -- un joueur qui en a 12 doit en retirer 12, pas échouer.
        local possede = ARK_CRAFT.Inv.Combien(cid, res)
        local n = math.min(qte, possede)
        if n <= 0 then
            Echec(ply, "Il n'en a pas.")
            return
        end

        ARK_CRAFT.Inv.Retirer(cid, res, n)
        Rafraichir(target)

        sam.player.send_message(nil, "{A} a retire {V} a {T}",
            { A = ply, T = { target },
              V = n .. "x " .. (ARK_CRAFT.RES[res].label or res) })
    end)
:End()

-- ── Les niveaux et les recettes ─────────────────────────────────────────────

command.new("craft_niveau")
    :SetPermission("ark_craft_niveau", "superadmin")
    :Help("Pose le niveau d'un metier (atelier, forge ou alchimie).")
    :AddArg("player", { single_target = true })
    :AddArg("text", { hint = "atelier|forge|alchimie" })
    :AddArg("number", { hint = "niveau", min = 1, max = 50, round = true })
    :OnExecute(function(ply, targets, poste, niveau)
        if not SERVER then return end
        if Verrouille(ply) then return end
        local target = targets[1]
        local cid, err = Cid(target)
        if not cid then Echec(ply, err) return end

        poste = string.lower(string.Trim(tostring(poste or "")))
        local ok, motif = ARK_CRAFT.Metier.PoserNiveau(cid, poste, niveau)
        if not ok then Echec(ply, motif or "Impossible.") return end

        Rafraichir(target)
        sam.player.send_message(nil, "{A} a mis {T} au niveau {V}",
            { A = ply, T = { target }, V = niveau .. " (" .. poste .. ")" })
    end)
:End()

command.new("craft_apprendre_tout")
    :SetPermission("ark_craft_apprendre", "superadmin")
    :Help("Marque TOUTES les recettes comme decouvertes (test, evenement).")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        if not SERVER then return end
        if Verrouille(ply) then return end
        local target = targets[1]
        local cid, err = Cid(target)
        if not cid then Echec(ply, err) return end

        local ok, n = ARK_CRAFT.Metier.ApprendreTout(cid)
        if not ok then Echec(ply, tostring(n)) return end

        Rafraichir(target)
        sam.player.send_message(nil, "{A} a revele {V} recettes a {T}",
            { A = ply, T = { target }, V = n })
    end)
:End()

command.new("craft_oublier")
    :SetPermission("ark_craft_oublier", "superadmin")
    :Help("Efface les recettes decouvertes : retour aux quatre de depart.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        if not SERVER then return end
        if Verrouille(ply) then return end
        local target = targets[1]
        local cid, err = Cid(target)
        if not cid then Echec(ply, err) return end

        local ok, motif = ARK_CRAFT.Metier.Oublier(cid)
        if not ok then Echec(ply, motif or "Impossible.") return end

        Rafraichir(target)
        sam.player.send_message(nil, "{A} a efface les recettes de {T}",
            { A = ply, T = { target } })
    end)
:End()

-- ── Regarder ────────────────────────────────────────────────────────────────

command.new("craft_voir")
    :SetPermission("ark_craft_voir", "admin")
    :Help("L'etat d'artisanat d'un joueur, dans ta console.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        if not SERVER then return end
        if Verrouille(ply) then return end
        local target = targets[1]
        local cid, err = Cid(target)
        if not cid then Echec(ply, err) return end

        local lignes = {}
        local metier = ARK_CRAFT.Choix.Metier(cid)
        lignes[#lignes + 1] = string.format("=== Artisanat de %s (perso %d) ===",
            target:Nick(), cid)
        lignes[#lignes + 1] = "metier : " ..
            (metier == "" and "(pas encore choisi)" or metier or "(fiche non lue)")

        for _, poste in ipairs(ARK_CRAFT.POSTE_NUM) do
            lignes[#lignes + 1] = string.format("%-9s niveau %d, %d xp",
                poste, ARK_CRAFT.Metier.Niveau(cid, poste),
                ARK_CRAFT.Metier.XP(cid, poste))
        end

        local total, sortes = 0, 0
        for _, q in pairs(ARK_CRAFT.Inv.Stock(cid) or {}) do
            total = total + q
            sortes = sortes + 1
        end
        -- PAS DE MAXIMUM AFFICHE. Les ressources vivent dans le sac F4, qui n'a
        -- ni limite de cases ni limite de pile : le poids ralentit le joueur, il
        -- ne lui refuse rien. Afficher « sur 400 » etait faux depuis le passage
        -- au F4 ; afficher un grand nombre a la place serait un faux maximum,
        -- que le staff finirait par prendre pour une vraie borne.
        lignes[#lignes + 1] = string.format(
            "Ressources F4 : %d unites — %d sortes", total, sortes)

        local connues = 0
        for id in pairs(ARK_CRAFT.CATALOGUE or {}) do
            if ARK_CRAFT.Metier.Connait(cid, id) then connues = connues + 1 end
        end
        lignes[#lignes + 1] = string.format("recettes connues : %d / %d",
            connues, table.Count(ARK_CRAFT.CATALOGUE or {}))

        local msg = table.concat(lignes, "\n")
        if IsValid(ply) then
            ply:PrintMessage(HUD_PRINTCONSOLE, msg)
            ply:ChatPrint("[Artisanat] État de " .. target:Nick() .. " dans ta console.")
        else
            print(msg)
        end
    end)
:End()

command.new("craft_ressources")
    :SetPermission("ark_craft_voir", "admin")
    :Help("Les noms exacts des ressources, dans ta console.")
    :OnExecute(function(ply)
        if not SERVER then return end
        if Verrouille(ply) then return end

        local t = {}
        for id in pairs(ARK_CRAFT.RES or {}) do t[#t + 1] = id end
        table.sort(t)

        local msg = "[Artisanat] " .. #t .. " ressources :\n" .. table.concat(t, ", ")
        if IsValid(ply) then
            ply:PrintMessage(HUD_PRINTCONSOLE, msg)
            ply:ChatPrint("[Artisanat] La liste est dans ta console.")
        else
            print(msg)
        end
    end)
:End()

-- (Retire) craft_kit_test et craft_poids_test : outils de mise au point de
-- l'artisanat. Le premier livrait des ressources et des equipements T1 dans
-- le sac, hors du give encadre du 16/09 ; le second levait la limite de poids
-- d'un joueur, applicable par un admin a lui-meme. Ni l'un ni l'autre n'a sa
-- place en production.



