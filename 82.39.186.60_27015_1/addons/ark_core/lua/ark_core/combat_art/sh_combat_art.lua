-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/combat_art/sh_combat_art.lua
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

-- ART DE COMBAT — Taijutsu, Kenjutsu OU Bukijutsu : un seul des trois.
--
-- Un personnage se spécialise dans UN art. LE CHOIX SE POSE AU CLIC SUR LA
-- CARTE, comme pour les natures : le joueur confirme, le menu envoie
-- ARK_Art_Select, le serveur écrit. L'autre arbre devient définitivement fermé,
-- sauf jeton de reset.
--
-- Le premier point dépensé reste un FILET, pas le mécanisme de choix : si un
-- personnage arrive sans art dans un gestionnaire d'apprentissage — client
-- forgé, fiche héritée d'avant ce message, migration — ClaimOrCheck lui pose
-- l'art de l'arbre qu'il apprend plutôt que de le laisser dépenser dans les
-- deux. C'est de la défense en profondeur, et ça ne doit plus être le chemin
-- normal.
--
-- POURQUOI LE VERROU EST ICI ET PAS DANS LE MENU :
-- le menu est du client. Un client ne décide de rien — il envoie
-- Ark_TaiJutsuUpgrade ou Ark_KenJutsuUpgrade, et n'importe qui peut envoyer ces
-- messages à la main. Le verrou vit donc dans les deux gestionnaires serveur,
-- AVANT la dépense de points. Le menu ne fait que refléter l'état.
--
-- CE MODULE NE REMPLACE PAS ark_combat_styles.
-- Celui-là est un autre concept (trois styles à bonus passifs) qui n'a jamais
-- rien persisté. On lui emprunte uniquement sa colonne, ark_combat_style, qui
-- était vide sur les 4103 personnages.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

ARK_ART = ARK_ART or {}

ARK_ART.TAIJUTSU = "taijutsu"
ARK_ART.KENJUTSU = "kenjutsu"
-- 12/12/2026 : troisième art, les armes de jet et le rouleau (addon ark_bukijutsu). Son arbre est rangé dans la table du
-- Kenjutsu (comme le Kenjutsu Expert) : la clé de l'art, elle, est bien à part.
ARK_ART.BUKIJUTSU = "bukijutsu"

ARK_ART.List = {
    [ARK_ART.TAIJUTSU] = { name = "Taijutsu", desc = "Le corps comme seule arme." },
    [ARK_ART.KENJUTSU] = { name = "Kenjutsu", desc = "La voie du sabre." },
    [ARK_ART.BUKIJUTSU] = { name = "Bukijutsu", desc = "Le rouleau et ses mille armes." },
}

-- NWString plutôt qu'une requête : le menu la lit à chaque frame pour griser
-- l'arbre fermé, et l'art d'un personnage ne change qu'une poignée de fois dans
-- sa vie. C'est exactement le profil d'une variable réseau.
local NW_ART = "Ark_CombatArt"

local PLAYER = FindMetaTable("Player")

-- "" = aucun art choisi. Jamais nil : les appelants comparent des chaînes.
function PLAYER:Ark_GetArt()
    return self:GetNWString(NW_ART, "")
end

function PLAYER:Ark_HasArt(art)
    return self:Ark_GetArt() == art
end

function ARK_ART.Label(art)
    local d = ARK_ART.List[art or ""]
    return d and d.name or "aucun"
end

if CLIENT then return end

-- ───────────────────────────────────────────────────────────────
-- Écriture
-- ───────────────────────────────────────────────────────────────
-- Trois endroits doivent rester d'accord : la base (source de vérité entre deux
-- sessions), Ark_CharacterData (ce que lisent les autres systèmes serveur) et la
-- NWString (ce que voit le client). En écrire deux sur trois donne un joueur qui
-- voit un art et en subit un autre.
local function WriteArt(ply, art)
    if not IsValid(ply) or not ply.Ark_CharacterData then return false end
    local charId = tonumber(ply.Ark_CharacterData.ark_char_id)
    if not charId then return false end

    ply:SetNWString(NW_ART, art or "")
    ply.Ark_CharacterData.ark_combat_style = (art ~= "" and art) or nil

    if ArkaiaDB then
        ArkaiaDB:ArkaiaRunQuery(string.format(
            "UPDATE `ark_characters` SET `ark_combat_style` = %s WHERE `ark_char_id` = %d;",
            (art and art ~= "") and ARK_SQLQuote(art) or "NULL", charId))
    end
    return true
end

function ARK_ART.Set(ply, art)
    if not ARK_ART.List[art] then return false end
    return WriteArt(ply, art)
end

function ARK_ART.Clear(ply)
    return WriteArt(ply, "")
end

-- ───────────────────────────────────────────────────────────────
-- Le choix, demandé par l'écran
-- ───────────────────────────────────────────────────────────────
-- Calqué sur ARK_Class_SelectClass : mêmes gardes, même silence sur refus.
--
-- LE CLIENT NE DÉCIDE TOUJOURS RIEN. Il demande, et le serveur vérifie trois
-- choses avant d'écrire : que la fiche est chargée, que l'art existe, et
-- qu'aucun art n'est déjà posé. Un deuxième envoi ne peut donc pas écraser le
-- premier — changer d'art passe par un jeton de reset, jamais par ce message.
util.AddNetworkString("ARK_Art_Select")

-- LA VOIE DE L'EXPERT IMPOSE SON ART (sv_voies.lua) : a qui n'en a pas encore, jamais a qui en a deja un.
-- Contrairement aux autres refus de ce message, celui-ci vient d'un vrai clic : le joueur recoit la raison.
local function RefusDeVoie(ply, art)
    local refus = ARK_VOIES and ARK_VOIES.RefusArt(ply.Ark_CharacterData, art)
    if refus then ARK_VOIES.Dire(ply, "Art de combat", refus) end
    return refus
end

ARK_NET_ANTISPAM.Receive("ARK_Art_Select", function(len, ply)
    if not IsValid(ply) then return end
    if ply.Ark_IsLoadingCharacter then return end
    if not ply.Ark_CharacterData or (tonumber(ply.Ark_CharacterData.ark_char_id) or 0) <= 0 then return end
    -- Un choix se fait d'un clic ; la ligne de console d'un art invalide ne
    -- doit pas pouvoir etre repetee a la cadence d'un paquet.
    if (ply.Ark_ArtProchain or 0) > CurTime() then return end
    ply.Ark_ArtProchain = CurTime() + 1

    local art = net.ReadString()
    if not ARK_ART.List[art] then
        print(string.format("[ARKAIA SECURITY] Art invalide envoyé par %s : %s",
            ply:Nick(), tostring(art)))
        return
    end

    -- DÉJÀ UN ART : on ne dit rien de plus que le menu ne montre déjà (l'autre
    -- carte y est grisée et sans zone de clic). Un message ici ne pourrait
    -- venir que d'un client forgé.
    if ply:Ark_GetArt() ~= "" then return end
    if RefusDeVoie(ply, art) then return end

    if not ARK_ART.Set(ply, art) then return end

    -- La trace : c'est irréversible sans jeton, on doit pouvoir répondre à
    -- « pourquoi je suis en taijutsu ? » des mois plus tard.
    print(string.format("[ARK ART] %s (%s, char %s) choisit : %s (clic carte)",
        ply:Nick(), ply:SteamID(),
        tostring(ply.Ark_CharacterData.ark_char_id), art))
end)

-- ───────────────────────────────────────────────────────────────
-- Lecture au chargement du personnage
-- ───────────────────────────────────────────────────────────────
-- La requête de chargement est un SELECT *, donc la colonne arrive déjà dans
-- Ark_CharacterData. On ne fait que la reporter sur la NWString.
function ARK_ART.Restore(ply)
    if not IsValid(ply) then return end
    local art = ply.Ark_CharacterData and ply.Ark_CharacterData.ark_combat_style
    ply:SetNWString(NW_ART, (art and ARK_ART.List[art]) and art or "")
end

hook.Add("ARK_OnCharacterSelected", "ARK_Art_Restore", function(ply)
    ARK_ART.Restore(ply)
end)

-- Filet : un personnage déjà en jeu au moment d'un rechargement à chaud n'a pas
-- rejoué ARK_OnCharacterSelected. Sans ça, son art paraîtrait « non choisi » et
-- le premier apprentissage le réattribuerait — potentiellement à l'autre arbre.
hook.Add("PlayerSpawn", "ARK_Art_RestoreOnSpawn", function(ply)
    timer.Simple(1, function()
        if IsValid(ply) and ply:Ark_GetArt() == "" then ARK_ART.Restore(ply) end
    end)
end)

-- ───────────────────────────────────────────────────────────────
-- Le verrou
-- ───────────────────────────────────────────────────────────────
-- Appelé par les deux gestionnaires d'apprentissage, AVANT toute dépense.
-- Retourne : autorisé (bool), motif (string, pour le joueur).
--
-- Le choix est IMPLICITE : dépenser son premier point dans un arbre, c'est
-- choisir cet art. Pas de fenêtre de confirmation côté serveur — le menu se
-- charge de prévenir, et le serveur ne fait jamais confiance au menu de toute
-- façon.
function ARK_ART.CanLearn(ply, art)
    if not IsValid(ply) or not ARK_ART.List[art] then return false, "art inconnu" end

    local current = ply:Ark_GetArt()
    if current == "" then
        local refus = RefusDeVoie(ply, art)
        return not refus, refus
    end
    if current == art then return true, nil end

    return false, string.format(
        "Tu as choisi la voie du %s. Le %s t'est fermé — il faut un jeton de reset pour changer d'art.",
        ARK_ART.Label(current), ARK_ART.Label(art))
end

-- Vérifie ET revendique. C'est ce que les gestionnaires appellent : un seul
-- appel, donc aucune fenêtre entre le contrôle et la prise du verrou.
function ARK_ART.ClaimOrCheck(ply, art)
    local ok, why = ARK_ART.CanLearn(ply, art)
    if not ok then return false, why end

    if ply:Ark_GetArt() == "" then
        ARK_ART.Set(ply, art)

        -- AUCUNE notification, volontairement.
        --
        -- Le menu dit deja tout : des le choix pose, l'autre arbre passe en gris
        -- et devient inerte. Une bulle par-dessus n'apprend rien de plus et
        -- alourdit l'ecran. L'interface montre, elle n'annonce pas.
        --
        -- La trace serveur, elle, reste : c'est un evenement irreversible sans
        -- jeton de reset, on doit pouvoir repondre a « pourquoi je suis en
        -- taijutsu ? » des mois plus tard.
        print(string.format("[ARK ART] %s (%s, char %s) choisit : %s",
            ply:Nick(), ply:SteamID(),
            tostring(ply.Ark_CharacterData and ply.Ark_CharacterData.ark_char_id), art))
    end

    return true, nil
end

print("[ARKAIA ART] Art de combat charge (Taijutsu / Kenjutsu / Bukijutsu exclusifs).")

