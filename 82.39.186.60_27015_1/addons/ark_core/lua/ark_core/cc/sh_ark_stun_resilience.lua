-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/cc/sh_ark_stun_resilience.lua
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

--
-- RÉSILIENCE AUX ÉTOURDISSEMENTS
--
-- Le problème qu'il règle : à plusieurs, on peut enchaîner les étourdissements
-- sans fin. Dix secondes durant lesquelles le joueur regarde son écran sans
-- jouer. Aucune technique n'est fautive prise seule — c'est leur addition qui
-- l'est, et aucune ne peut la voir depuis son coin.
--
-- Le principe, en trois nombres :
--   · un BUDGET — le total de secondes d'étourdissement qu'une chaîne peut
--     poser sur une même cible ;
--   · une IMMUNITÉ — une fois le budget épuisé, plus rien n'étourdit pendant
--     ce temps-là ;
--   · une FENÊTRE — sans nouvel étourdissement pendant ce délai, la chaîne est
--     considérée rompue et le budget repart à plein.
--
-- L'étourdissement qui dépasse le budget n'est pas REFUSÉ, il est RACCOURCI à
-- ce qu'il reste. Sans ça, un joueur subirait un troisième étourdissement de
-- plein fouet puis un quatrième sans effet du tout : le même total, mais
-- illisible. Là, la cible sait exactement ce qu'elle a : le budget, puis la
-- paix.
--
-- L'immunité ne démarre PAS à l'instant du calcul mais à la FIN de
-- l'étourdissement en cours. La faire courir pendant qu'on est encore au sol
-- reviendrait à l'offrir à personne.

AddCSLuaFile()

ARK_STUN_RES = ARK_STUN_RES or {}

--- Les types de CC qui comptent dans le budget.
---
--- UNIQUEMENT ceux qui retirent le contrôle en entier. `root` cloue les pieds
--- mais on frappe et on lance encore ; `slow`, `silence`, `blind`, `vertige`,
--- `hitstun` laissent tous jouer. La plainte à l'origine de ce fichier est
--- « la personne ne joue même pas » : c'est cette liste-là, et pas une autre.
---
--- Y ajouter un type suffit à l'y soumettre, ici et nulle part ailleurs.
ARK_STUN_RES.TypesBloquants = {
    stun     = true,
    sleep    = true,
    stuck    = true,
    hmz      = true,
    airborne = true,
}

--- Les PRISES : des sources de stun qui echappent au budget.
---
--- Une prise tient physiquement sa victime — l'etranglement Fuma la colle au
--- lanceur, a bout de bras, pendant tout le maintien. Ce n'est pas un maillon
--- d'une chaine d'etourdissements, c'est LA technique : la faire raccourcir
--- ou refuser par le budget lui retirait son but. Slayn, 12 septembre :
--- « la personne reste stuck dedans meme si ca fait 4 s qu'elle est stun ».
---
--- Une prise ne CONSOMME pas le budget non plus : elle ne compte ni pour ni
--- contre ce qui suivra. Le stun d'apres-prise (`fuma_strangle_post`), lui,
--- reste un stun ordinaire et passe par le budget comme les autres.
---
--- On exempte par SOURCE, pas par type : c'est la source qui dit « je tiens la
--- victime », et c'est elle que le banc relie au fichier de la technique.
ARK_STUN_RES.PrisesExemptes = {
    fuma_strangle_hold = true,
    -- Tombeau du Sabre : la victime est emportee en l'air par le lanceur. Sa
    -- capture de 4 s etait raccourcie au budget restant (ou refusee pendant
    -- l'immunite) : la prise lachait la victime en pleine montee, ou ne la
    -- soulevait pas — « des fois ca le monte pas », 25 septembre 2026.
    ken_classic_tombeau = true,
    -- Coup special du katana (frappe ascendante) : meme figure, la victime est
    -- levee puis tenue en l'air pendant le combo. Sa prise de 7 s passait par
    -- le budget : apres deux etourdissements elle etait refusee et la cible
    -- n'etait plus soulevee — « apres 2 stun le coup spe n'envoie plus en
    -- l'air », 15 octobre 2026.
    ken_classic_launcher = true,
    -- Kenjutsu Expert, memes figures : la victime est emportee par le lanceur
    -- (en l'air pour l'Enchainement Aerien, devant la ruee pour la Perceuse).
    -- Raccourcie par le budget, la prise la lachait en pleine figure.
    ken_expert_tkj = true,
    ken_expert_perceuse = true,
    -- Enchainement du Singe (heritage Ermite Singe, 29/11/2026) : la cible est tenue du 1er coup a l'ecrasement
    -- (1,8 s), lancee en l'air au 4e. Raccourcie, la prise la lacherait en pleine montee.
    sub_ermite_singe_enchainement = true,
    -- Calvaire des Kikaichu (genjutsu Aburame, 02/12/2026) : l'illusion tient la victime une duree fixe, comme
    -- l'etranglement Fuma. Son etourdissement de reveil (`sub_aburame_calvaire_reveil`), lui, reste ordinaire et
    -- passe par le budget. Sans l'exemption, l'illusion mangeait le budget et le reveil etait coupe de moitie.
    sub_aburame_calvaire = true,
    -- Contrainte Infinie (Inuzuka, technique perso, 02/12/2026) : la Predation plaque la cible au sol et la tient
    -- pendant les griffures et les morsures (ci_prise_duree). Raccourcie, elle se relevait sous le loup.
    sub_inuzuka_contrainte_prise = true,
    hoshigaki_hamecon_piege = true, -- Hamecon Hoshigaki (04/12/2026, Toshi) : retient tout le monde, duree pleine
    -- Filet electrique (Raiton V2, 08/12/2026) : la cible est enroulee puis ramenee jusqu'au lanceur (root ENROULE + 2 s).
    -- Raccourcie par la tenacite (0,73 s a 70 %), la prise lachait la cible en pleine traction. La chute du kit
    -- (`nv2_raiton`), elle, reste un root ordinaire, raccourci par la tenacite.
    nv2_raiton_filet = true,
    -- Dragon de bois (Mokuton, 09/12/2026, Toshi) : la proie est tenue par le dragon jusqu'a la fin de la prise ; son silence
    -- (pas de technique pendant la prise) tient toute la duree, sans etre raccourci par la tenacite.
    -- 22/12 (staff : « Dragon Mokuton et Bulle d'eau : retirer la limite de stun sur ces deux techniques. ») : son
    -- etourdissement aussi (PLAYER:Ark_Stun recoit cette source) : ni refuse ni raccourci, et il ne debite plus le budget.
    mokuton_dragon_prise = true,
    -- Prison aqueuse (Suiton V2, la « bulle d'eau », 22/12, meme demande du staff) : la bulle tient sa cible toute sa duree,
    -- sans etre raccourcie par la tenacite. La chute qui suit l'eclatement garde « nv2_suiton », ordinaire.
    nv2_suiton_prison = true,
}

--- Cette source est-elle une prise, hors budget ?
function ARK_STUN_RES.EstPrise(source)
    return isstring(source) and ARK_STUN_RES.PrisesExemptes[source] == true
end

--- Valeurs par défaut. Le panel d'équilibrage les écrase à chaud.
local DEFAUTS = {
    actif    = 1,
    budget   = 4.0,   -- secondes d'etourdissement encaissables par chaine
    immunite = 5.0,   -- secondes intouchables une fois le budget epuise
    fenetre  = 8.0,   -- silence necessaire pour que la chaine soit rompue
}

local function cfg(cle)
    local v = ARK_E and ARK_E("stunres_" .. cle)
    v = tonumber(v)
    if v == nil then return DEFAUTS[cle] end
    return v
end

--- L'immunité court-elle EN CE MOMENT sur ce joueur ?
---
--- DEUX bornes, et la première n'est pas décorative. `Ark_StunImmuneUntil` est
--- posé dès que le budget est épuisé — c'est-à-dire pendant que la cible est
--- encore au sol, en train de subir l'étourdissement qu'on vient de lui
--- accorder. Ne tester que cette borne-là ferait donc croire à l'immunité au
--- pire moment : la sentinelle relâcherait aussitôt un étourdissement
--- parfaitement légitime, et le budget ne servirait plus à rien.
---
--- L'immunité ne commence qu'à `Ark_StunImmuneFrom`, la fin de cet
--- étourdissement.
---
--- Lisible des deux côtés : le serveur pour trancher, le client pour l'afficher.
function ARK_STUN_RES.EstImmunise(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local maintenant = CurTime()
    return maintenant >= (ply:GetNWFloat("Ark_StunImmuneFrom", 0) or 0)
       and maintenant <  (ply:GetNWFloat("Ark_StunImmuneUntil", 0) or 0)
end

--- Secondes d'immunité restantes (0 si aucune).
function ARK_STUN_RES.ImmuniteRestante(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return 0 end
    return math.max(0, (ply:GetNWFloat("Ark_StunImmuneUntil", 0) or 0) - CurTime())
end

--- Secondes de budget encore disponibles (informatif : HUD, panel, debug).
function ARK_STUN_RES.BudgetRestant(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return 0 end
    local budget = cfg("budget")
    if (ply.Ark_StunRes_Dernier or 0) + cfg("fenetre") < CurTime() then return budget end
    return math.max(0, budget - (ply.Ark_StunRes_Consomme or 0))
end

if SERVER then

--- Remet le compteur à zéro. Mort, réapparition, déconnexion : une nouvelle vie
--- ne traîne pas la dette de la précédente.
function ARK_STUN_RES.Reinitialiser(ply)
    if not IsValid(ply) then return end
    ply.Ark_StunRes_Consomme = 0
    ply.Ark_StunRes_Dernier  = nil
    ply.Ark_StunRes_VuQuand  = nil
    ply.Ark_StunRes_VuDemande = nil
    ply.Ark_StunRes_VuAccorde = nil
    if ply:GetNWFloat("Ark_StunImmuneUntil", 0) ~= 0 then
        ply:SetNWFloat("Ark_StunImmuneUntil", 0)
        ply:SetNWFloat("Ark_StunImmuneFrom",  0)
    end
end

--- 08/12 (relevé des stuns Raiton, B4b) : fin du blocage DEJA en cours (Ark_Stun et controles bloquants ARK_CC), pour
--- ne debiter du budget que ce qu'un nouveau stun y AJOUTE. Le panel dit « secondes d'etourdissement encaissables par
--- chaine » : un stun qui chevauchait etait debite en entier, et l'immunite s'ouvrait avant 4 s de stun reellement subi.
--- Seuls le stun ARK_CC et l'Ark_Stun comptent : un sommeil se rompt au premier coup (ARK_CC_BreakSleep), une projection
--- a l'atterrissage ; un stun pose dessus serait sinon gratuit.
local function FinEnCours(ply, maintenant)
    local fin = maintenant
    if ply.Ark_Stunned and (ply.Ark_StunPropreFin or 0) > fin then fin = ply.Ark_StunPropreFin end
    local r = ARK_CC and ARK_CC.GetRemaining and tonumber(ARK_CC.GetRemaining(ply, "stun")) or 0
    if maintenant + r > fin then fin = maintenant + r end
    return fin
end

--- Memorise la reponse rendue, pour que le garde du meme coup la retrouve.
local function memoriser(ply, demande, accorde)
    ply.Ark_StunRes_VuQuand   = CurTime()
    ply.Ark_StunRes_VuDemande = demande
    ply.Ark_StunRes_VuAccorde = accorde
    return accorde
end

--- LE POINT DE PASSAGE. Rend la durée réellement applicable, ou 0 si l'immunité
--- couvre la cible.
---
--- Tous les chemins d'étourdissement du serveur l'appellent : `ARK_CC.Add` pour
--- les types bloquants, et `PLAYER:Ark_Stun` pour l'ancien chemin. Les deux
--- partagent donc le MÊME budget — sans quoi il suffirait d'alterner les deux
--- pour doubler la durée subie.
---
--- @param ply Player       la cible
--- @param duree number     la durée demandée par la technique
--- @return number          la durée autorisée (0 = rien ne passe)
function ARK_STUN_RES.Filtrer(ply, duree)
    duree = tonumber(duree) or 0
    if duree <= 0 then return 0 end
    if not IsValid(ply) or not ply:IsPlayer() then return duree end
    if cfg("actif") < 1 then return duree end

    local maintenant = CurTime()

    local jusqua = ply:GetNWFloat("Ark_StunImmuneUntil", 0) or 0

    -- Immunité en cours : rien ne passe, et la durée demandée n'entame pas le
    -- budget. Insister ne coûte rien à la cible et ne prolonge rien.
    if maintenant < jusqua then
        return memoriser(ply, duree, 0)
    end

    -- ── L'IMMUNITÉ VIENT D'EXPIRER : LE BUDGET REPART PLEIN ─────────────────
    --
    -- Sans ça, la cible sortait de son immunité avec un budget toujours vide.
    -- Le coup suivant tombait donc dans la branche « plus rien à donner », qui
    -- ROUVRE une immunité — et rebelote, indéfiniment : un joueur devenait
    -- définitivement inétourdissable, chaque tentative repoussant sa propre
    -- expiration de cinq secondes.
    --
    -- Une chaîne qui s'est fait interrompre par une immunité EST terminée. On ne
    -- lui demande pas d'attendre en plus la fenêtre de repos.
    if jusqua ~= 0 then
        ply.Ark_StunRes_Consomme = 0
        ply:SetNWFloat("Ark_StunImmuneUntil", 0)
        ply:SetNWFloat("Ark_StunImmuneFrom",  0)
    end

    -- ── MÊME COUP, DEUX CHEMINS ─────────────────────────────────────────────
    --
    -- Six techniques appellent `ARK_CC.Add` PUIS `Ark_Stun` coup sur coup pour un
    -- seul étourdissement (Chidori, Chidori Ketsumei, taupe Doton, Jugement
    -- fulgurant, Porte de Lumière, Appel au combat). Sans ce garde, ce coup-là
    -- débiterait le budget deux fois : la limite tomberait à la moitié de ce que
    -- le panel affiche, et pour ces techniques-là seulement. Le pire des
    -- réglages — celui qui ment.
    --
    -- Une seconde demande de MÊME DURÉE dans le même souffle est le même coup :
    -- on rend la même réponse sans rien redébiter. Deux durées différentes
    -- restent deux coups, et comptent chacun.
    if ply.Ark_StunRes_VuQuand and (maintenant - ply.Ark_StunRes_VuQuand) < 0.05
       and ply.Ark_StunRes_VuDemande
       and math.abs(duree - ply.Ark_StunRes_VuDemande) < 0.01 then
        return ply.Ark_StunRes_VuAccorde or 0
    end

    local budget  = cfg("budget")
    local fenetre = cfg("fenetre")

    -- Chaîne rompue : personne ne l'a touché depuis assez longtemps.
    if (ply.Ark_StunRes_Dernier or 0) + fenetre < maintenant then
        ply.Ark_StunRes_Consomme = 0
    end

    local consomme = ply.Ark_StunRes_Consomme or 0
    local reste    = budget - consomme

    -- Budget déjà à sec sans immunité posée : cas de bord (budget réglé à 0 au
    -- panel, ou raccourci pile à la limite). On ouvre l'immunité et on refuse.
    if reste <= 0 then
        ply.Ark_StunRes_Dernier = maintenant
        ply:SetNWFloat("Ark_StunImmuneFrom",  maintenant)
        ply:SetNWFloat("Ark_StunImmuneUntil", maintenant + cfg("immunite"))
        return memoriser(ply, duree, 0)
    end

    -- 08/12 (B4b) : seul ce qui PROLONGE le blocage en cours est subi, donc debite. Le stun rendu couvre le blocage
    -- deja la plus ce que le budget accorde au-dela, sans jamais depasser la duree demandee.
    local deja = math.max(0, FinEnCours(ply, maintenant) - maintenant)
    local ajout = math.min(math.max(0, duree - deja), reste)
    local accorde = math.min(duree, deja + ajout)
    ply.Ark_StunRes_Consomme = consomme + ajout
    ply.Ark_StunRes_Dernier  = maintenant

    -- Budget épuisé par CE coup : l'immunité s'ouvre à la fin de l'étourdissement
    -- qu'on vient d'accorder, pas maintenant.
    if ply.Ark_StunRes_Consomme >= budget - 0.001 then
        ply:SetNWFloat("Ark_StunImmuneFrom",  maintenant + accorde)
        ply:SetNWFloat("Ark_StunImmuneUntil", maintenant + accorde + cfg("immunite"))
    end

    return memoriser(ply, duree, accorde)
end

hook.Add("PlayerDeath",        "ARK_StunRes_Mort",   ARK_STUN_RES.Reinitialiser)
hook.Add("PlayerSpawn",        "ARK_StunRes_Spawn",  ARK_STUN_RES.Reinitialiser)
hook.Add("PlayerDisconnected", "ARK_StunRes_Deco",   ARK_STUN_RES.Reinitialiser)

end

