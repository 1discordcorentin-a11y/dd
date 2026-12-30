-- oink.industries
-- lua source: addons/ark_medical/lua/sam/modules/ark_sam_medical.lua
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

-- Commandes d'administration du système hospitalier (catégorie SAM dédiée).
-- La gestion quotidienne (personnel, tarifs, registre) se fait EN JEU depuis
-- le bureau de direction — ici uniquement la nomination du chef.

local sam, command = sam, sam.command

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

command.set_category("Arkaia Medic")

command.new("medchef")
    :Aliases("setmedchef")
    :SetPermission("ark_medchef", "admin")
    :Help("Nomme le personnage actuel d'un joueur CHEF DE L'HOPITAL de son village.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        local target = targets[1]
        if not IsValid(target) then return end
        if not (ARK_MEDICAL_STAFF and ARK_MEDICAL_STAFF.SetChief) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end
        local ok, err = ARK_MEDICAL_STAFF.SetChief(target)
        if ok then
            sam.player.send_message(nil, "{A} a nomme {T} chef de l'hopital.", {
                A = ply, T = targets,
            })
        else
            arkMsg(ply, "[ARK] " .. (err or "Echec."))
        end
    end)
:End()

command.new("medchef_remove")
    :Aliases("removemedchef", "unmedchef")
    :SetPermission("ark_medchef", "admin")
    :Help("Revoque le personnage actuel d'un joueur de son poste de chef de l'hopital.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        local target = targets[1]
        if not IsValid(target) then return end
        if not (ARK_MEDICAL_STAFF and ARK_MEDICAL_STAFF.RemoveChief) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end
        local ok, err = ARK_MEDICAL_STAFF.RemoveChief(target)
        if ok then
            sam.player.send_message(nil, "{A} a revoque {T} de la direction de l'hopital.", {
                A = ply, T = targets,
            })
        else
            arkMsg(ply, "[ARK] " .. (err or "Echec."))
        end
    end)
:End()

command.new("medata_remove")
    :Aliases("removeata", "clearata")
    :SetPermission("ark_medata", "superadmin")
    :Help("Retire de FORCE l'ATA d'un PERSONNAGE (annuaire, online ou offline). Les blessures restent.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, _, charId)
        if not (ARK_MEDICAL_SV and ARK_MEDICAL_SV.ClearATAChar) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end
        ARK_MEDICAL_SV.ClearATAChar(charId, function(ok, err)
            if ok then
                arkMsg(ply, "[ARK] ATA retire du personnage #" .. tostring(charId) .. ".")
            else
                arkMsg(ply, "[ARK] " .. (err or "Echec."))
            end
        end)
    end)
:End()

-- séquelles posables de force (libellé -> {blessure, zone})
local SEQUELAE = {
    ["Oeil creve"]           = { "oeil_creve", "tete" },
    ["Bras droit ampute"]    = { "amputation_bras", "bras_d" },
    ["Bras gauche ampute"]   = { "amputation_bras", "bras_g" },
    ["Jambe droite mutilee"] = { "jambe_mutilee", "jambe_d" },
    ["Jambe gauche mutilee"] = { "jambe_mutilee", "jambe_g" },
}
local SEQUELAE_OPTIONS = {}
for label in pairs(SEQUELAE) do SEQUELAE_OPTIONS[#SEQUELAE_OPTIONS + 1] = label end
table.sort(SEQUELAE_OPTIONS)

command.new("medsequelle")
    :Aliases("medinjure_force")
    :SetPermission("ark_medsequelle", "admin")
    :Help("Pose de FORCE une sequelle sur un PERSONNAGE (annuaire, online ou offline) — reparable en jeu par greffe/prothese.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("dropdown", { hint = "sequelle", options = SEQUELAE_OPTIONS })
    :OnExecute(function(ply, _, charId, choix)
        local seq = SEQUELAE[choix]
        if not seq then
            arkMsg(ply, "[ARK] Sequelle inconnue.")
            return
        end
        if not (ARK_MEDICAL_SV and ARK_MEDICAL_SV.ForceSequelaChar) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end
        ARK_MEDICAL_SV.ForceSequelaChar(charId, seq[1], seq[2], function(ok, err)
            if ok then
                arkMsg(ply, "[ARK] Sequelle posee sur le personnage #" .. tostring(charId) .. " : " .. choix .. ".")
            else
                arkMsg(ply, "[ARK] " .. (err or "Echec."))
            end
        end)
    end)
:End()

-- ----------------------------------------------------------------------------
-- Infliger N'IMPORTE QUELLE blessure du catalogue (entorse, plaie à suturer,
-- fracture, commotion…). Elle pose l'ATA et apparaît immédiatement dans la
-- radiographie et la chirurgie, avec sa chaîne d'actes normale.
--
-- ----------------------------------------------------------------------------

local ZONES = { "tete", "oeil_g", "oeil_d", "bras_d", "bras_g", "jambe_d", "jambe_g", "auto" }

-- ── Liste déroulante des blessures ──────────────────────────────────────────
--
-- Le champ était en TEXTE parce que « les options d'un dropdown sont figées au
-- chargement, or la table des blessures vient d'un autre addon qui peut charger
-- après ». L'obstacle n'existe pas : le type dropdown de SAM lit arg.options AU
-- MOMENT DU CLIC (son DoClick parcourt arg.options à l'ouverture du menu), pas
-- à l'enregistrement. On passe donc une table vide et on la remplit ensuite —
-- l'ordre de chargement n'a plus d'importance.
--
-- Chaque entrée est lisible ET analysable : « Entorse  (gravite 1) [entorse] ».
-- L'admin voit le vrai nom, le code retrouve l'identifiant entre crochets.
local OPT_BLESSURES = {}

local function EtiquetteBlessure(id, def)
    return string.format("%s  (gravite %d) [%s]", def.name or id, def.severity or 1, id)
end

local function IdDepuisEtiquette(s)
    s = tostring(s or "")
    -- tolère aussi l'identifiant tapé nu, sans passer par la liste
    return string.match(s, "%[([%w_]+)%]%s*$") or string.lower(string.Trim(s))
end

function ARK_MED_RafraichirOptions()
    table.Empty(OPT_BLESSURES)
    if not (ARK_MEDICAL and ARK_MEDICAL.Injuries) then return 0 end
    local n = 0
    for id, def in SortedPairs(ARK_MEDICAL.Injuries) do
        n = n + 1
        OPT_BLESSURES[n] = EtiquetteBlessure(id, def)
    end
    return n
end

-- Maintenant si le catalogue est déjà là, sinon après l'init des addons.
ARK_MED_RafraichirOptions()
hook.Add("InitPostEntity", "ARK_Med_SamOptions", function()
    timer.Simple(6, ARK_MED_RafraichirOptions)
end)

command.new("medblessures")
    :Aliases("medlist")
    :SetPermission("ark_medsequelle", "admin")
    :Help("Liste toutes les blessures posables (id, zones, actes de soin).")
    :OnExecute(function(ply)
        if not (ARK_MEDICAL and ARK_MEDICAL.Injuries) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end
        arkMsg(ply, "[ARK] Blessures posables (voir la console pour le detail) :")
        MsgC(Color(96, 200, 200), "\n[ARK MEDICAL] Catalogue des blessures\n")
        for id, def in SortedPairs(ARK_MEDICAL.Injuries) do
            MsgC(Color(238, 178, 62), "  " .. id)
            MsgC(Color(200, 200, 200), string.format("  — %s  (gravite %d)\n",
                def.name or "?", def.severity or 1))
            MsgC(Color(130, 156, 164), "      zones : " ..
                table.concat(def.zones or {}, ", ") .. "\n")
            MsgC(Color(130, 156, 164), "      soins : " ..
                table.concat(def.acts or {}, " -> ") .. "\n")
        end
        MsgC(Color(96, 200, 200), "  Usage : medblessure <joueur> <perso> <id> <zone|auto>\n\n")
    end)
:End()

command.new("medblessure")
    :Aliases("medinjure")
    :SetPermission("ark_medsequelle", "admin")
    :Help("Inflige une blessure a un PERSONNAGE (online ou offline). Choisissez dans la liste ; medblessures detaille le catalogue en console.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("dropdown", { hint = "blessure", options = OPT_BLESSURES })
    :AddArg("dropdown", { hint = "zone", options = ZONES, default = "auto" })
    :OnExecute(function(ply, _, charId, injID, zone)
        injID = IdDepuisEtiquette(injID)
        local def = ARK_MEDICAL and ARK_MEDICAL.Injuries and ARK_MEDICAL.Injuries[injID]
        if not def then
            arkMsg(ply, "[ARK] Blessure inconnue : " .. injID .. " — tapez medblessures.")
            return
        end
        -- zone "auto" (ou absente) : la première zone valable de la blessure
        zone = tostring(zone or "auto")
        if zone == "auto" or zone == "" then
            zone = def.zones and def.zones[1]
        end
        if not zone or not table.HasValue(def.zones or {}, zone) then
            arkMsg(ply, "[ARK] Zone invalide pour " .. injID .. " — possibles : " ..
                table.concat(def.zones or {}, ", "))
            return
        end
        if not (ARK_MEDICAL_SV and ARK_MEDICAL_SV.ForceSequelaChar) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end
        ARK_MEDICAL_SV.ForceSequelaChar(charId, injID, zone, function(ok, err)
            if ok then
                arkMsg(ply, string.format("[ARK] %s (%s) posee sur le personnage #%s. ATA actif.",
                    def.name or injID, zone, tostring(charId)))
            else
                arkMsg(ply, "[ARK] " .. (err or "Echec."))
            end
        end)
    end)
:End()

command.new("medconvalescence")
    :Aliases("medconval", "resetconval")
    :SetPermission("ark_medsequelle", "admin")
    :Help("Leve la convalescence forcee d'un PERSONNAGE (annuaire, online ou offline) : ses blessures redeviennent operables tout de suite. Elles ne sont PAS soignees.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, _, charId)
        if not (ARK_MEDICAL_SV and ARK_MEDICAL_SV.ClearConvalescenceChar) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end
        ARK_MEDICAL_SV.ClearConvalescenceChar(charId, function(ok, err)
            if ok then
                arkMsg(ply, "[ARK] Convalescence levee sur le personnage #"
                    .. tostring(charId) .. " : ses blessures sont de nouveau operables.")
            else
                arkMsg(ply, "[ARK] " .. (err or "Echec."))
            end
        end)
    end)
:End()

-- PERMISSION A PART, ET SUPERADMIN. Cette commande leve l'ATA et efface la
-- facture impayee : c'est plus que `medata_remove`, deja reserve au
-- superadmin. Elle partageait le nom `ark_medsequelle` (admin), et un admin
-- effacait ainsi l'ATA et la dette de qui il voulait. Un nom neuf, parce que
-- SAM garde en base les permissions deja accordees a un rang.
command.new("medheal")
    :Aliases("medclear")
    :SetPermission("ark_medheal", "superadmin")
    :Help("Retablit ENTIEREMENT un PERSONNAGE (annuaire, online ou offline) : blessures, sequelles, ATA et facture.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, _, charId)
        if not (ARK_MEDICAL_SV and ARK_MEDICAL_SV.AdminHealChar) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end
        ARK_MEDICAL_SV.AdminHealChar(charId, function(ok, err)
            if ok then
                arkMsg(ply, "[ARK] Personnage #" .. tostring(charId) .. " entierement retabli.")
            else
                arkMsg(ply, "[ARK] " .. (err or "Echec."))
            end
        end)
    end)
:End()

-- ----------------------------------------------------------------------------
-- La banque du sang
--
-- Deux gestes que le service ne peut pas faire lui-même : sortir une poche du
-- stock, et remplir un réservoir vide. Le reste — prélever, analyser,
-- transfuser — reste entre les mains des médecins, en jeu.
-- ----------------------------------------------------------------------------

-- Table PERSISTANTE : SAM garde la référence et relit `arg.options` au clic, pas
-- à l'enregistrement. On la remplit depuis le système dès qu'il est là, sinon
-- au démarrage complet — l'ordre de chargement des addons n'a plus d'importance.
local OPT_GROUPES = {}

local function RemplirGroupes()
    table.Empty(OPT_GROUPES)
    local liste = (ARK_MEDICAL_BLOOD and ARK_MEDICAL_BLOOD.GROUPES)
        or { "O-", "O+", "A-", "A+", "B-", "B+", "AB-", "AB+" }
    for i, g in ipairs(liste) do OPT_GROUPES[i] = g end
end

RemplirGroupes()
hook.Add("InitPostEntity", "ARK_Med_SamGroupes", function()
    timer.Simple(6, RemplirGroupes)
end)

command.new("medpoche")
    :Aliases("medsangdonne", "givepoche")
    :SetPermission("ark_medsequelle", "admin")
    :Help("Depose des poches de sang analysees dans le sac d'un PERSONNAGE CONNECTE. "
        .. "Elles se transfusent comme les autres : un groupe incompatible fera un rejet.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("dropdown", { hint = "groupe sanguin", options = OPT_GROUPES })
    :AddArg("number", { hint = "nombre de poches", optional = true, default = 1,
                        min = 1, max = 10, round = true })
    :AddArg("text", { hint = "nom du donneur", optional = true, default = "don anonyme" })
    :OnExecute(function(ply, _, charId, groupe, nb, donneur)
        if not (ARK_MEDICAL_BLOOD and ARK_MEDICAL_BLOOD.DonnerPoche) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end

        ARK_MEDICAL_BLOOD.DonnerPoche(charId, groupe, nb, donneur, function(ok, err, n)
            if not ok then
                arkMsg(ply, "[ARK] " .. (err or "Echec."))
                return
            end
            arkMsg(ply, string.format(
                "[ARK] %d poche(s) de sang %s remise(s) au personnage #%s.",
                n, tostring(groupe), tostring(charId)))
        end)
    end)
:End()

command.new("medvolemie")
    :Aliases("medsangplein", "medrefillsang")
    :SetPermission("ark_medsequelle", "admin")
    :Help("Remet TOUTE sa volemie a un PERSONNAGE (annuaire, online ou offline). "
        .. "Les blessures restent : si l'hemorragie court toujours, la jauge redescendra.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, _, charId)
        if not (ARK_MEDICAL_SV and ARK_MEDICAL_SV.RefillBloodChar) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end

        ARK_MEDICAL_SV.RefillBloodChar(charId, function(ok, err, avant)
            if not ok then
                arkMsg(ply, "[ARK] " .. (err or "Echec."))
                return
            end
            arkMsg(ply, string.format(
                "[ARK] Volemie du personnage #%s retablie (elle etait a %d %%).",
                tostring(charId), tonumber(avant) or 0))
        end)
    end)
:End()

command.new("medchef_clear")
    :SetPermission("ark_medchef", "admin")
    :Help("Revoque le chef de l'hopital d'un VILLAGE (couvre un chef hors ligne / autre perso). Ex : medchef_clear Konoha")
    :AddArg("text", { hint = "village (Konoha, Kiri...)" })
    :OnExecute(function(ply, faction)
        if not (ARK_MEDICAL_STAFF and ARK_MEDICAL_STAFF.RemoveChiefByFaction) then
            arkMsg(ply, "[ARK] Systeme hospitalier indisponible.")
            return
        end
        local ok, res = ARK_MEDICAL_STAFF.RemoveChiefByFaction(tostring(faction or ""))
        if ok then
            arkMsg(ply, "[ARK] Chef de l'hopital revoque : " .. tostring(res) .. ".")
        else
            arkMsg(ply, "[ARK] " .. (res or "Echec."))
        end
    end)
:End()

