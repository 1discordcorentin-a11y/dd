-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_jinchuriki.lua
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

-- ───────────────────────────────────────────────────────────────

-- Commande SAM : jinchuriki <player> <0|1>
-- Definit le statut Jinchuriki du perso actuel d'un joueur.
-- Stocke dans ark_characters.ark_jinchuriki (per-character).
-- Sync via NWBool Ark_Jinchuriki, lue par la recharge de chakra
-- (sv_mode_combat.lua) pour appliquer le multiplicateur de regen
-- (cle equilibrage jinchuriki_regen_mult).
-- ───────────────────────────────────────────────────────────────
if SAM_LOADED then return end

local sam, command = sam, sam.command

local ApplyJinchuriki
if SERVER then
    function ApplyJinchuriki(target, enabled)
        if not IsValid(target) then return false, "invalid_target" end
        local char = target.Ark_CharacterData
        if not char or not char.ark_char_id then return false, "no_character" end

        -- [SECURITY] Couche A : cap Jinchuriki actifs sur le serveur (incident
        -- ZGUA : 2 jinchuriki forcés). Compte les porteurs EN LIGNE (NWBool) hors
        -- cible. Placé ici -> couvre aussi _G.ARK_SetJinchuriki. Tous rangs.
        -- Limite connue : un porteur hors-ligne (row DB=1, pas de NWBool) n'est
        -- pas compté ; le cap vise le vecteur d'abus (activation en rafale).
        if enabled and ((not ARK_SEC) or ARK_SEC.Enabled()) then
            local capCv = GetConVar("ark_sec_jinchuriki_max")
            local cap = capCv and capCv:GetInt() or 1
            local count = 0
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p ~= target and p:GetNWBool("Ark_Jinchuriki", false) then
                    count = count + 1
                end
            end
            if count >= cap then
                return false, string.format("Limite Jinchuriki atteinte (%d max sur le serveur).", cap)
            end
        end

        local val = enabled and 1 or 0
        char.ark_jinchuriki = val
        target:SetNWBool("Ark_Jinchuriki", enabled == true)

        if ArkaiaDB and ArkaiaDB.connection then
            local q = string.format(
                "UPDATE `ark_characters` SET `ark_jinchuriki` = %d WHERE `ark_char_id` = %d;",
                val, tonumber(char.ark_char_id)
            )
            ArkaiaDB:ArkaiaRunQuery(q)
        end

        return true
    end
    _G.ARK_SetJinchuriki = ApplyJinchuriki
end

command.set_category("Arkaia")

command.new("jinchuriki")
    :Aliases("ark_jinchuriki")
    :SetPermission("ark_jinchuriki", "admin")
    :Help("Definit le statut Jinchuriki (recharge chakra acceleree) sur le perso actuel d'un joueur.")
    :AddArg("player", { single_target = true })
    :AddArg("number", { hint = "0 ou 1", min = 0, max = 1 })
    :OnExecute(function(ply, targets, val)
        if not SERVER then return end
        local target = targets[1]
        if not IsValid(target) then return end
        -- Un staff ne se l'applique pas a lui-meme (sauf superadmin), comme
        -- les autres commandes qui servent un compte.
        if IsValid(ply) and target == ply and not ply:IsSuperAdmin() then
            ply:ChatPrint("[ARK] Vous ne pouvez pas vous appliquer cette commande : demandez a un autre membre du staff.")
            return
        end
        local enabled = (tonumber(val) or 0) == 1
        local ok, err = ApplyJinchuriki(target, enabled)
        if ok then
            sam.player.send_message(nil,
                "{A} a defini le statut Jinchuriki de {T} : {V}",
                { A = ply, T = { target }, V = enabled and "ACTIF" or "INACTIF" }
            )
        else
            if IsValid(ply) then ply:ChatPrint("[ARK] Echec : " .. tostring(err)) end
        end
    end)
:End()

