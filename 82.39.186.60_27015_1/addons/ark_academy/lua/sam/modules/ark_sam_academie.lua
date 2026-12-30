-- oink.industries
-- lua source: addons/ark_academy/lua/sam/modules/ark_sam_academie.lua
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

if SAM_LOADED then return end

-- ============================================================================
--  Commandes d'administration de l'académie (catégorie SAM dédiée).
--
--  La gestion quotidienne — nommer, payer, composer les équipes — se fait EN
--  JEU, au bureau du directeur. Ce module couvre ce que le jeu ne peut pas :
--
--    · L'AMORÇAGE. `IsDirecteur` exige une ligne en base, et le seul écran qui
--      en crée une est le bureau du directeur : sans commande, personne ne peut
--      nommer le premier. `acadirecteur` est la porte d'entrée du système.
--
--    · LE HORS LIGNE. Le bureau ne parle qu'aux personnages connectés. Ici on
--      vise un `ark_char_id` choisi dans l'annuaire, en ligne ou non — même
--      couple d'arguments que les commandes médicales (`ark_steamid64` puis
--      `ark_id_character`).
--
--    · LA RÉPARATION. Une salle restée verrouillée, une note à corriger.
-- ============================================================================

local sam, command = sam, sam.command

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

local function NomDe(ply)
    if not IsValid(ply) then return "console" end
    local n = ply:GetNWString("CharacterName", "")
    return n ~= "" and n or ply:Nick()
end

local function Charge()
    return ARK_ACADEMY and ARK_ACADEMY_STAFF and ARK_ACADEMY.Cours
        and ARK_ACADEMY.Equipes and ARK_ACADEMY.Banque
end

-- La nomination d'un DIRECTEUR a sa propre permission. Elle partageait le nom
-- `ark_academie_staff` avec les commandes du personnel (rang admin) : SAM
-- donne une permission par NOM, et le rang admin l'avait donc aussi — un admin
-- se nommait directeur et heritait de la caisse du village. Le nom est neuf
-- parce que SAM garde en base les permissions deja accordees a un rang.
local PERM_DIRECTEUR = "ark_academie_directeur"

local function PeutNommerDirecteur(ply)
    if not IsValid(ply) then return true end   -- la console serveur
    if ply.HasPermission then return ply:HasPermission(PERM_DIRECTEUR) end
    return ply:IsSuperAdmin()
end

--- Le personnage vise appartient-il au compte qui tape la commande ?
--- Un administrateur ne se verse rien a lui-meme, sur aucun de ses personnages.
local function EstASoi(ply, info)
    if not IsValid(ply) or not info then return false end
    local sid = tostring(info.sid or "")
    return sid ~= "" and sid == (ply:SteamID64() or "")
end

--- Résout un personnage puis exécute. Facteur commun de presque toutes les
--- commandes : sans le village, aucune écriture n'est autorisée (c'est lui qui
--- empêche un village de toucher au personnel d'un autre).
local function AvecLePersonnage(ply, charId, suite)
    if not Charge() then
        arkMsg(ply, "[ARK] Systeme d'academie indisponible.")
        return
    end

    ARK_ACADEMY_STAFF.InfosPersonnage(charId, function(info, pourquoi)
        if not info then
            arkMsg(ply, "[ARK] " .. (pourquoi or "Personnage introuvable."))
            return
        end
        if info.faction == "" then
            arkMsg(ply, "[ARK] Ce personnage n'a pas de village : "
                .. "impossible de le rattacher a une academie.")
            return
        end
        suite(info)
    end)
end

-- Tables PERSISTANTES : SAM garde la référence et relit `arg.options` AU CLIC,
-- pas à l'enregistrement. On les remplit dès que les systèmes sont là, sinon au
-- démarrage complet — l'ordre de chargement des addons n'a plus d'importance.
local OPT_ROLES    = {}
local OPT_MATIERES = {}

local function RemplirOptions()
    table.Empty(OPT_ROLES)
    table.Empty(OPT_MATIERES)

    local C = ARK_ACADEMY and ARK_ACADEMY.Config
    if not C then return end

    for id in SortedPairs(C.Roles or {}) do OPT_ROLES[#OPT_ROLES + 1] = id end
    for _, m in ipairs(C.Matieres or {}) do
        -- Lisible ET analysable : « Ninjutsu [ninjutsu] ».
        OPT_MATIERES[#OPT_MATIERES + 1] = m.nom .. "  [" .. m.id .. "]"
    end
end

local function IdDepuisEtiquette(s)
    s = tostring(s or "")
    -- tolère aussi l'identifiant tapé nu, sans passer par la liste
    return string.match(s, "%[([%w_]+)%]%s*$") or string.lower(string.Trim(s))
end

RemplirOptions()
hook.Add("InitPostEntity", "ARK_Academie_SamOptions", function()
    timer.Simple(6, RemplirOptions)
end)

command.set_category("Arkaia Academie")

-- ── Le personnel ────────────────────────────────────────────────────────────

command.new("acadirecteur")
    :Aliases("setacadirecteur", "acachef")
    :SetPermission(PERM_DIRECTEUR, "superadmin")
    :Help("Nomme un PERSONNAGE directeur de l'academie de SON village (annuaire, "
        .. "online ou offline). C'est la commande d'amorçage : sans elle, personne "
        .. "ne peut ouvrir le bureau de direction. PLUSIEURS directeurs peuvent "
        .. "coexister : nommer quelqu'un ne retrograde plus personne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, _, charId)
        AvecLePersonnage(ply, charId, function(info)
            -- PLUSIEURS DIRECTEURS SONT AUTORISES. Cette commande retrogradait
            -- l'ancien dans le meme geste, au motif que deux directeurs peuvent
            -- se renvoyer l'un l'autre. Le risque est desormais traite a sa vraie
            -- place : dans le bureau en jeu, un directeur ne peut ni renvoyer ni
            -- changer le role d'un autre directeur. Plus besoin, donc, de limiter
            -- l'academie a une seule tete.
            local dejaLa = {}
            for _, r in ipairs(ARK_ACADEMY_STAFF.Liste(info.faction)) do
                if r.role == "directeur" and r.cid ~= info.cid then
                    dejaLa[#dejaLa + 1] = r.nom
                end
            end
            if #dejaLa > 0 then
                arkMsg(ply, "[ARK] Deja directeur(s) : " .. table.concat(dejaLa, ", ")
                    .. " — ils le restent.")
            end

            ARK_ACADEMY_STAFF.Nommer(info.cid, info.faction, info.nom, "directeur")
            ARK_ACADEMY_STAFF.Journal(info.faction, info.nom, info.cid,
                "Nomination : Directeur", 0, NomDe(ply))

            arkMsg(ply, "[ARK] " .. info.nom .. " (#" .. info.cid .. ") dirige l'academie de "
                .. info.faction .. ".")
        end)
    end)
:End()

command.new("acaprof")
    :Aliases("setacaprof", "acaprofesseur")
    :SetPermission("ark_academie_staff", "admin")
    :Help("Nomme un PERSONNAGE professeur de l'academie de son village (annuaire, online ou offline).")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, _, charId)
        AvecLePersonnage(ply, charId, function(info)
            ARK_ACADEMY_STAFF.Nommer(info.cid, info.faction, info.nom, "professeur")
            ARK_ACADEMY_STAFF.Journal(info.faction, info.nom, info.cid,
                "Nomination : Professeur", 0, NomDe(ply))

            arkMsg(ply, "[ARK] " .. info.nom .. " (#" .. info.cid .. ") enseigne a l'academie de "
                .. info.faction .. ".")
        end)
    end)
:End()

command.new("acarole")
    :SetPermission("ark_academie_staff", "admin")
    :Help("Change le role d'un membre du personnel de l'academie (directeur / professeur).")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("dropdown", { hint = "role", options = OPT_ROLES })
    :OnExecute(function(ply, _, charId, role)
        role = string.lower(string.Trim(tostring(role or "")))

        local C = ARK_ACADEMY and ARK_ACADEMY.Config
        if not (C and C.Roles[role]) then
            arkMsg(ply, "[ARK] Role inconnu : directeur ou professeur.")
            return
        end

        -- Faire un directeur, c'est ce que fait `acadirecteur` : meme permission,
        -- sinon ce changement de role serait la porte de service de la commande.
        if role == "directeur" and not PeutNommerDirecteur(ply) then
            arkMsg(ply, "[ARK] Nommer un directeur est reserve a la commande acadirecteur.")
            return
        end

        AvecLePersonnage(ply, charId, function(info)
            ARK_ACADEMY_STAFF.Nommer(info.cid, info.faction, info.nom, role)
            ARK_ACADEMY_STAFF.Journal(info.faction, info.nom, info.cid,
                "Nomination : " .. C.Roles[role].nom, 0, NomDe(ply))

            arkMsg(ply, "[ARK] " .. info.nom .. " est desormais " .. C.Roles[role].nom .. ".")
        end)
    end)
:End()

command.new("acarenvoi")
    :Aliases("acaremove", "removeacaprof")
    :SetPermission("ark_academie_staff", "admin")
    :Help("Retire un PERSONNAGE du personnel de l'academie (annuaire, online ou offline). "
        .. "Si il animait un cours, la salle est liberee.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, _, charId)
        AvecLePersonnage(ply, charId, function(info)
            if not ARK_ACADEMY_STAFF.Renvoyer(info.cid, info.faction) then
                arkMsg(ply, "[ARK] " .. info.nom .. " n'enseigne pas a l'academie de "
                    .. info.faction .. ".")
                return
            end

            -- Renvoye en plein cours : la salle se libere tout de suite, sinon
            -- personne ne peut la reprendre.
            local CO = ARK_ACADEMY.Cours
            local pl = CO.JoueurDuCid and CO.JoueurDuCid(info.cid) or nil
            if IsValid(pl) and CO.InstructeurParti then CO.InstructeurParti(pl) end

            ARK_ACADEMY_STAFF.Journal(info.faction, info.nom, info.cid, "Renvoi", 0, NomDe(ply))
            arkMsg(ply, "[ARK] " .. info.nom .. " ne fait plus partie de l'academie.")
        end)
    end)
:End()

command.new("acapersonnel")
    :Aliases("acastaff", "acaqui")
    :SetPermission("ark_academie_staff", "admin")
    :Help("Liste le personnel d'une academie en console (village vide = tous).")
    :AddArg("text", { hint = "village (vide = tous)", optional = true })
    :OnExecute(function(ply, faction)
        if not Charge() then arkMsg(ply, "[ARK] Systeme d'academie indisponible.") return end

        faction = string.Trim(tostring(faction or ""))
        arkMsg(ply, "[ARK] Personnel de l'academie : voir la console.")

        MsgC(Color(96, 200, 200), "\n[ARK ACADEMIE] Personnel\n")
        for _, v in ipairs(faction ~= "" and { faction } or { "Konoha", "Kiri" }) do
            MsgC(Color(238, 178, 62), "  " .. v .. "\n")

            local liste = ARK_ACADEMY_STAFF.Liste(v)
            if #liste == 0 then
                MsgC(Color(130, 156, 164), "      aucun personnel\n")
            end
            for _, r in ipairs(liste) do
                MsgC(Color(200, 200, 200), string.format(
                    "      #%-6d %-24s %-11s salaire=%d\n", r.cid, r.nom, r.role, r.salaire))
            end
        end
        MsgC(Color(96, 200, 200), "\n")
    end)
:End()

-- ── L'argent ────────────────────────────────────────────────────────────────

command.new("acasalaire")
    :SetPermission("ark_academie_paie", "admin")
    :Help("Fixe le salaire de reference d'un professeur. C'est une PROPOSITION : "
        .. "rien n'est preleve tant que personne n'appuie sur payer.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "salaire", min = 0, round = true })
    :OnExecute(function(ply, _, charId, montant)
        AvecLePersonnage(ply, charId, function(info)
            if EstASoi(ply, info) then
                arkMsg(ply, "[ARK] Vous ne fixez pas le salaire de vos propres personnages.")
                return
            end
            if not ARK_ACADEMY_STAFF.DefinirSalaire(info.cid, info.faction, montant) then
                arkMsg(ply, "[ARK] " .. info.nom .. " n'enseigne pas a l'academie de "
                    .. info.faction .. ".")
                return
            end
            arkMsg(ply, "[ARK] Salaire de " .. info.nom .. " : "
                .. string.Comma(math.floor(tonumber(montant) or 0)) .. " ryos.")
        end)
    end)
:End()

command.new("acapayer")
    :SetPermission("ark_academie_paie", "admin")
    :Help("Verse un montant a un professeur DEPUIS LA TRESORERIE DU VILLAGE. "
        .. "Si le coffre refuse, personne n'est paye et rien n'est ecrit.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "montant", min = 1, round = true })
    :OnExecute(function(ply, _, charId, montant)
        AvecLePersonnage(ply, charId, function(info)
            -- La tresorerie est celle d'un village : l'administrateur qui paie
            -- ne se paie pas lui-meme. Cadence et plafonds du jour sont ceux du
            -- bureau, appliques dans PayerDepuis.
            if EstASoi(ply, info) then
                arkMsg(ply, "[ARK] Vous ne vous versez pas de salaire a vous-meme.")
                return
            end
            ARK_ACADEMY_STAFF.PayerDepuis(info.faction, info.cid, montant, NomDe(ply),
                function(ok, err)
                    if not ok then arkMsg(ply, "[ARK] " .. (err or "Echec.")) return end
                    arkMsg(ply, "[ARK] " .. info.nom .. " a recu "
                        .. string.Comma(math.floor(tonumber(montant) or 0)) .. " ryos.")
                end)
        end)
    end)
:End()

command.new("acacaisse")
    :SetPermission("ark_academie_paie", "admin")
    :Help("Affiche le solde de la tresorerie qui finance l'academie de chaque village.")
    :OnExecute(function(ply)
        if not Charge() then arkMsg(ply, "[ARK] Systeme d'academie indisponible.") return end

        for _, v in ipairs({ "Konoha", "Kiri" }) do
            ARK_ACADEMY.Banque.Solde(v, function(solde, pourquoi)
                arkMsg(ply, "[ARK] " .. v .. " : " .. (solde
                    and (string.Comma(solde) .. " ryos")
                    or ("indisponible — " .. tostring(pourquoi))))
            end)
        end
    end)
:End()

-- ── Les cours ───────────────────────────────────────────────────────────────

command.new("acacours")
    :SetPermission("ark_academie_cours", "admin")
    :Help("Liste les cours ouverts en ce moment, salle par salle.")
    :OnExecute(function(ply)
        if not Charge() then arkMsg(ply, "[ARK] Systeme d'academie indisponible.") return end

        local n = 0
        MsgC(Color(96, 200, 200), "\n[ARK ACADEMIE] Cours ouverts\n")

        for _, s in pairs(ARK_ACADEMY.Cours.Sessions) do
            n = n + 1
            local inscrits = 0
            for _ in pairs(s.inscrits) do inscrits = inscrits + 1 end

            MsgC(Color(238, 178, 62), "  " .. s.faction .. " / " .. s.salle .. "\n")
            MsgC(Color(200, 200, 200), string.format(
                "      %s — %s | %d inscrit(s), %d present(s) | ouvert depuis %d s\n",
                s.titre, s.instructeurNom, inscrits,
                #ARK_ACADEMY.Cours.Presents(s), math.floor(CurTime() - s.debut)))
        end

        if n == 0 then MsgC(Color(130, 156, 164), "  aucun cours ouvert\n") end
        MsgC(Color(96, 200, 200), "\n")

        arkMsg(ply, "[ARK] " .. n .. " cours ouvert(s) — detail en console.")
    end)
:End()

command.new("acacours_fermer")
    :Aliases("acafermer")
    :SetPermission("ark_academie_cours", "admin")
    :Help("Ferme de force le cours d'une salle, sans noter ni payer personne. "
        .. "Salle vide = TOUS les cours. Sert quand une salle reste verrouillee.")
    :AddArg("text", { hint = "salle (vide = toutes)", optional = true })
    :OnExecute(function(ply, salle)
        if not Charge() then arkMsg(ply, "[ARK] Systeme d'academie indisponible.") return end

        local n = ARK_ACADEMY.Cours.FermerSalle(salle, nil)
        arkMsg(ply, "[ARK] " .. n .. " cours ferme(s).")
    end)
:End()

command.new("acanote")
    :SetPermission("ark_academie_cours", "admin")
    :Help("Inscrit une note au bulletin d'un PERSONNAGE sans passer par un cours. "
        .. "Repare une note ratee — aucune experience n'est versee.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("dropdown", { hint = "matiere", options = OPT_MATIERES })
    :AddArg("number", { hint = "note sur 20", min = 0, max = 20 })
    :OnExecute(function(ply, _, charId, matiere, note)
        local mat = IdDepuisEtiquette(matiere)

        AvecLePersonnage(ply, charId, function(info)
            ARK_ACADEMY.Cours.NoterDeForce(info.cid, info.faction, info.nom, mat, note,
                NomDe(ply), function(ok, err, posee)
                    if not ok then arkMsg(ply, "[ARK] " .. (err or "Echec.")) return end
                    arkMsg(ply, string.format("[ARK] %s : %.1f/20 en %s.",
                        info.nom, posee or 0, mat))
                end)
        end)
    end)
:End()

command.new("acabulletin")
    :SetPermission("ark_academie_cours", "admin")
    :Help("Affiche le bulletin d'un PERSONNAGE en console : moyenne par matiere.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, _, charId)
        AvecLePersonnage(ply, charId, function(info)
            ARK_ACADEMY.Cours.Bulletin(info.cid, info.faction, function(lignes)
                MsgC(Color(96, 200, 200), "\n[ARK ACADEMIE] Bulletin de "
                    .. info.nom .. " (#" .. info.cid .. ")\n")

                if #lignes == 0 then
                    MsgC(Color(130, 156, 164), "  aucune note\n\n")
                    arkMsg(ply, "[ARK] " .. info.nom .. " n'a aucune note.")
                    return
                end

                local somme = 0
                for _, l in ipairs(lignes) do
                    somme = somme + l.moyenne
                    MsgC(Color(200, 200, 200), string.format(
                        "  %-22s %5.2f / 20   (%d cours)\n", l.matiere, l.moyenne, l.cours))
                end

                local gen = somme / #lignes
                MsgC(Color(238, 178, 62), string.format(
                    "  %-22s %5.2f / 20\n\n", "MOYENNE GENERALE", gen))

                arkMsg(ply, string.format("[ARK] %s : %.2f/20 de moyenne — detail en console.",
                    info.nom, gen))
            end)
        end)
    end)
:End()

-- ── Les équipes ─────────────────────────────────────────────────────────────

command.new("acaequipe_creer")
    :SetPermission("ark_academie_equipes", "admin")
    :Help("Cree une equipe ninja dans un village.")
    :AddArg("text", { hint = "village (Konoha, Kiri...)" })
    :AddArg("text", { hint = "nom de l'equipe" })
    :GetRestArgs(true)
    :OnExecute(function(ply, faction, nom)
        if not Charge() then arkMsg(ply, "[ARK] Systeme d'academie indisponible.") return end

        ARK_ACADEMY.Equipes.Creer(faction, nom, function(e, pourquoi)
            if not e then arkMsg(ply, "[ARK] " .. (pourquoi or "Echec.")) return end
            arkMsg(ply, "[ARK] Equipe « " .. e.nom .. " » creee a " .. faction
                .. " (#" .. e.id .. ").")
        end)
    end)
:End()

command.new("acaequipe_affecter")
    :Aliases("acaequipe_membre")
    :SetPermission("ark_academie_equipes", "admin")
    :Help("Affecte un PERSONNAGE a une equipe (voir acaequipes pour les identifiants). "
        .. "Il quitte automatiquement son equipe precedente.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "id de l'equipe", min = 1, round = true })
    :OnExecute(function(ply, _, charId, teamId)
        AvecLePersonnage(ply, charId, function(info)
            local ok, pourquoi = ARK_ACADEMY.Equipes.Affecter(teamId, info.faction,
                info.cid, info.nom)
            if not ok then arkMsg(ply, "[ARK] " .. (pourquoi or "Echec.")) return end

            arkMsg(ply, "[ARK] " .. info.nom .. " rejoint l'equipe #" .. teamId .. ".")
        end)
    end)
:End()

command.new("acaequipe_sensei")
    :SetPermission("ark_academie_equipes", "admin")
    :Help("Designe le sensei d'une equipe.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "id de l'equipe", min = 1, round = true })
    :OnExecute(function(ply, _, charId, teamId)
        AvecLePersonnage(ply, charId, function(info)
            local ok, pourquoi = ARK_ACADEMY.Equipes.Sensei(teamId, info.faction,
                info.cid, info.nom)
            if not ok then arkMsg(ply, "[ARK] " .. (pourquoi or "Echec.")) return end

            arkMsg(ply, "[ARK] " .. info.nom .. " est sensei de l'equipe #" .. teamId .. ".")
        end)
    end)
:End()

command.new("acaequipe_retirer")
    :SetPermission("ark_academie_equipes", "admin")
    :Help("Retire un PERSONNAGE de son equipe.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, _, charId)
        AvecLePersonnage(ply, charId, function(info)
            local ok, pourquoi = ARK_ACADEMY.Equipes.Retirer(info.cid, info.faction)
            if not ok then arkMsg(ply, "[ARK] " .. (pourquoi or "Echec.")) return end

            arkMsg(ply, "[ARK] " .. info.nom .. " n'a plus d'equipe.")
        end)
    end)
:End()

command.new("acaequipe_dissoudre")
    :SetPermission("ark_academie_equipes", "admin")
    :Help("Dissout une equipe : ses membres redeviennent sans affectation.")
    :AddArg("text", { hint = "village (Konoha, Kiri...)" })
    :AddArg("number", { hint = "id de l'equipe", min = 1, round = true })
    :OnExecute(function(ply, faction, teamId)
        if not Charge() then arkMsg(ply, "[ARK] Systeme d'academie indisponible.") return end

        local ok, pourquoi = ARK_ACADEMY.Equipes.Dissoudre(teamId, faction)
        if not ok then arkMsg(ply, "[ARK] " .. (pourquoi or "Echec.")) return end

        arkMsg(ply, "[ARK] Equipe #" .. teamId .. " dissoute.")
    end)
:End()

command.new("acaequipes")
    :SetPermission("ark_academie_equipes", "admin")
    :Help("Liste les equipes ninjas en console, avec leurs identifiants et leurs membres.")
    :AddArg("text", { hint = "village (vide = tous)", optional = true })
    :OnExecute(function(ply, faction)
        if not Charge() then arkMsg(ply, "[ARK] Systeme d'academie indisponible.") return end

        faction = string.Trim(tostring(faction or ""))
        MsgC(Color(96, 200, 200), "\n[ARK ACADEMIE] Equipes ninjas\n")

        local total = 0
        for _, v in ipairs(faction ~= "" and { faction } or { "Konoha", "Kiri" }) do
            MsgC(Color(238, 178, 62), "  " .. v .. "\n")

            local liste = ARK_ACADEMY.Equipes.Liste(v)
            if #liste == 0 then MsgC(Color(130, 156, 164), "      aucune equipe\n") end

            for _, e in ipairs(liste) do
                total = total + 1
                local noms = {}
                for _, m in ipairs(e.membres) do noms[#noms + 1] = m.nom end

                MsgC(Color(200, 200, 200), string.format("      #%-4d %-24s sensei=%s\n",
                    e.id, e.nom, e.senseiNom ~= "" and e.senseiNom or "aucun"))
                MsgC(Color(130, 156, 164), "           membres : "
                    .. (#noms > 0 and table.concat(noms, ", ") or "aucun") .. "\n")
            end
        end
        MsgC(Color(96, 200, 200), "\n")

        arkMsg(ply, "[ARK] " .. total .. " equipe(s) — detail en console.")
    end)
:End()

