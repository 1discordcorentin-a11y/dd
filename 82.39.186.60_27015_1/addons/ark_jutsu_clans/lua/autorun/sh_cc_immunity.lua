-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/sh_cc_immunity.lua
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

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- Immunite CC/slow TEMPORAIRE a duree (accordee par technique via la cle panel
-- anti_cc, ou par n'importe quel systeme). NWFloat lu client+serveur ; CurTime()
-- est synchro donc l'expiration est coherente sans message net dedie.
function ARK_GrantTempCCImmune(ply, dur)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    dur = tonumber(dur) or 0
    if dur <= 0 then return end
    local now = CurTime()
    local cur = ply:GetNWFloat("Ark_TempCCImmuneUntil", 0)
    ply:SetNWFloat("Ark_TempCCImmuneUntil", math.max(cur, now + dur))  -- prolonge, ne raccourcit jamais
end

function ARK_IsCCImmune(ent)
    if not IsValid(ent) or not ent:IsPlayer() then return false end

    -- Palier ABSOLU (ark_core/cc/sh_ark_absolute.lua) : il englobe l'anti-CC.
    -- Le test est ici et non l'inverse pour que les ~30 consommateurs de
    -- ARK_IsCCImmune en heritent sans etre touches un a un.
    if ARK_IsAbsoluteImmune and ARK_IsAbsoluteImmune(ent) then return true end

    -- Immunite temporaire a duree (cle anti_cc des techniques).
    if ent:GetNWFloat("Ark_TempCCImmuneUntil", 0) > CurTime() then return true end

    -- Futon, Repulsion du Ciel : intouchable pendant le vol (champ serveur pose par la technique).
    if ent.Ark_RepulsionCielActive then return true end

    if ent:GetNWBool("SusanooCompletActive",  false) then return true end
    if ent:GetNWBool("SusanooParfaitActive",  false) then return true end

    -- Formes colossales (crapaud, serpent, araignee geants, Demon Poisson,
    -- taureau, Kurama...) : meme protection que le Susano Complet. La liste vit
    -- dans ark_core/cc/sh_ark_cc.lua (ARK_FORMES_INSAISISSABLES).
    if ARK_EstInsaisissable and ARK_EstInsaisissable(ent) then return true end

    if ent:GetNWBool("MokutonGolemActive", false) then return true end

    if ent:GetNWBool("SakinGolemActive", false) then return true end

    -- Flag unifie pose par TOUS les golems (sang/Chinoike, roche/Doton, bois/
    -- Mokuton, lave/Yoton, Sakin...). Les rend immunises a TOUT le CC
    -- (grab/root/stun/sleep/airborne), pas seulement au stun.
    if ent:GetNWBool("Ark_IsGolem", false) then return true end

    -- Invocation pilotee (Gamabunta, Katsuyu geante, Transformation Crapaud) :
    -- le joueur EST la bete geante, memes immunites qu'un golem (29/10/2026 :
    -- une Prison aqueuse ou un etourdissement de Minato la faisait tomber).
    if ent:GetNW2Bool("ArkInv_On", false) then return true end

    if ent:GetNWBool("MiriadeActive", false) then return true end

    -- ESSAIM VIVANT (clan Aburame) : le joueur EST la nuee, on ne l'enferme pas (report du 18/11/2026 : une Prison
    -- aqueuse gelait la nuee et cassait la technique).
    if ent:GetNWBool("Ark_AburameEssaim", false) then return true end

    if ent:GetNWBool("Ark_IzunoAntiCCActive", false) then return true end

    if ent:GetNWBool("Ark_JashinRitualActive", false) then return true end

    if ent:GetNWBool("Ark_OnSuitonMask", false) then return true end

    if ent:GetNWBool("Ark_IsEnmaForm", false) then return true end

    -- AILES DE BUKEN (clan Mugen), decision du 04/12/2026 : en vol, ni stun ni
    -- racine ni prise ne clouent le joueur (le vol suit ses touches, un stun
    -- le laissait de toute facon voler). Le drapeau tombe a la fin des ailes,
    -- a la mort et au retrait des ailes (mugen_ailes_buken.lua, OnRemove de
    -- jutsu_mugen_wings). Aucune reduction de degats, et le vol de chakra
    -- (bulle d'eau...) passe par ARK_TryStealChakra, qui ne lit pas ceci.
    if ent:GetNWBool("MugenFlightActive", false) then return true end

    -- LIQUEFACTION HOZUKI : on ne saisit pas de l'eau (report du 06/11/2026 : « les
    -- Hyuga nous prennent vers la fin de la liquefaction pour nous mettre leur combo »).
    -- Le Hakke avait deja sa garde (80f909021) ; toutes les autres prises et tous les
    -- controles la lisent ici.
    if ent:GetNWBool("Hozuki_Liquefaction_Active", false) then return true end

    -- L'Armure du Chaos (Kibutsuji) habille le joueur d'un modele de Susano.
    --
    -- L'immunite se lisait avant dans le NOM DU MODELE (« golem », « susano »,
    -- « miriade ») : tout modele porteur de ces mots rendait insensible au CC,
    -- y compris une apparence volee a un joueur transforme, gardee ensuite
    -- indefiniment. Chaque transformation pose deja son drapeau explicite
    -- (Ark_IsGolem pour tous les golems et la Miriade, Susano Parfait) ; seule
    -- l'Armure du Chaos dependait du nom, elle a desormais le sien.
    if ent:GetNWBool("KibutsujiArmureActive", false) then return true end

    return false
end

-- ─── Application auto de la cle anti_cc au cast ──────────────────────────────
-- Le hook ARK_JutsuUsed(ply, id) est fire a chaque appel de handler pour 5 des 6
-- familles (nature/sub/KG/tai/classe), reussi ou non. On resout la config de la
-- technique et, si anti_cc > 0 ET que le lancer a vraiment eu lieu, on accorde
-- l'immunite pour ce nombre de secondes. Le kenjutsu
-- (6e famille) est gere dans ARK_SWORD_ABILITIES:ActivateAbility.
if SERVER then include("ark_sv_blocs/autorun/sh_cc_immunity.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sh_cc_immunity.lua, plus envoyee aux joueurs

