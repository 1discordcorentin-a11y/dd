-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/stun/sh_stun.lua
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

if SERVER then
    util.AddNetworkString("ARK_ApplyStun")
end

local PLAYER = FindMetaTable("Player")

-- report-bug Dragon/Bulle (staff, 22/12 : « Dragon Mokuton et Bulle d'eau : retirer la limite de stun sur ces deux
-- techniques. ») : `source` facultatif. Une source de ARK_STUN_RES.PrisesExemptes (une prise) n'est ni raccourcie par la
-- tenacite ni filtree par le budget, comme dans ARK_CC.Add. Sans source : rien ne change.
function PLAYER:Ark_Stun(duration, attacker, noReflectStun, source)
    duration = tonumber(duration) or 1
    local prise = SERVER and ARK_STUN_RES ~= nil and ARK_STUN_RES.EstPrise ~= nil and ARK_STUN_RES.EstPrise(source) == true

    if SERVER then

        if IsValid(attacker) and attacker:IsPlayer() and attacker ~= self then
            local untilT = self.Ark_StunBlockUntil
            if untilT and CurTime() <= untilT and self.Ark_StunBlockAttacker == attacker then
                return
            end
        end

        if self:GetNWBool("ARK_InStaffMode", false) then return end

        -- 19/12 : comme ARK_CC.Add, aucun etourdissement sur son camp (escouade de qui decide, lien, joueur interdit)
        if attacker ~= nil and ARK_AlliesProteges and ARK_AlliesProteges(attacker, self) then return end

        -- Meme veto que ARK_CC.Add (ex. un Rempart de terre entre l'auteur et
        -- sa cible) : `true` = refuse.
        if hook.Run("ARK_CC_Refuser", self, "stun", "ark_stun", duration, attacker) == true then return end

        if ARK_IsCCImmune and ARK_IsCCImmune(self) then
            self:ChatPrint("🛡️ Immunisé à l'étourdissement !")
            return
        end

        if self:GetNWBool("Shukaku:Active", false) then return end
        if self:GetNWBool("Isobu:Active", false)   then return end

        if self.Ark_GunbaiActive or self.KamuiActive or IsValid(self.Ark_InkutonGardien) or self:GetNWBool("Ark_IsGolem", false) then
            local reason = "Immunité"
            if self.KamuiActive then reason = "Kamui"
            elseif self.Ark_GunbaiActive then reason = "Gunbai"
            elseif self:GetNWBool("Ark_IsGolem", false) then reason = "Golem de Bois"
            elseif IsValid(self.Ark_InkutonGardien) then
                reason = "Inkuton : Gardien"

                local targetAttacker = attacker
                if not IsValid(targetAttacker) and (CurTime() - (self.Ark_LastAttackerTime or 0) < 0.5) then
                    targetAttacker = self.Ark_FatalAttacker
                end

                if IsValid(targetAttacker) and targetAttacker:IsPlayer() and targetAttacker ~= self then
                    targetAttacker:Ark_Stun(duration)
                    targetAttacker:ChatPrint("⚠️ Votre étourdissement a été reposté par le Gardien !")
                    targetAttacker:EmitSound("slayn/arkaia/arkaia_physics_metal/metal_solid_impact_bullet1.wav", 80, 100)
                end

                if self.Ark_InkutonGardien.TakeDamageFromOwner then

                    self.Ark_InkutonGardien:TakeDamageFromOwner(0, IsValid(targetAttacker) and targetAttacker:GetPos())
                end
            end

            self:ChatPrint("🛡️ Étourdissement bloqué par " .. reason .. " !")
            self:EmitSound("slayn/arkaia/arkaia_kenjutsu/ken01_start.wav", 80, 100)
            return
        end

        if ArkStats and ArkStats[self] then
            local imm = ArkStats[self].CC_IMMUNITY
            if imm and imm.stun then
                return
            end
        end

        local tenacity = 0
        if ArkStats and ArkStats[self] then
            tenacity = ArkStats[self].TENACITY or 0
        end

        -- 08/12 : plafond lu au panel (cc_tenacity_cap), 70 sans reglage ; decision de Slayn « suivre le panel »
        tenacity = math.Clamp(tenacity, 0, math.Clamp(tonumber(ARK_E and ARK_E("cc_tenacity_cap")) or 70, 0, 95))

        if not prise then duration = duration * (1 - tenacity / 100) end

        -- 08/12 : plancher lu au panel (cc_stun_min_duration, 0,1 par defaut ; la cle n'etait lue nulle part)
        duration = math.max(duration, tonumber(ARK_E and ARK_E("cc_stun_min_duration")) or 0.1)

        -- RÉSILIENCE AUX ÉTOURDISSEMENTS — le MÊME budget que `ARK_CC.Add`.
        --
        -- Le serveur a deux chemins d'étourdissement : celui-ci et le système CC.
        -- S'ils comptaient chacun de leur côté, il suffirait d'alterner les deux
        -- pour subir le double avant d'être immunisé. Ils tapent donc dans le même
        -- compteur, porté par le joueur.
        --
        -- 08/12 (relevé des stuns Raiton) : un étourdissement déjà plus long en cours rend celui-ci sans effet. On sort
        -- AVANT le budget : il le débitait quand même, et la cible perdait du budget pour un stun qu'elle ne subissait
        -- pas (Éclair V1 : une frappe toutes les 0,2 à 0,45 s). Le test d'après reste : il empêche un stun raccourci par
        -- le budget d'écourter celui en cours.
        if self.Ark_Stunned and self.Ark_StunEnd and self.Ark_StunEnd > CurTime() + duration then
            return
        end
        if not prise and ARK_STUN_RES and ARK_STUN_RES.Filtrer then
            duration = ARK_STUN_RES.Filtrer(self, duration)
            if duration <= 0 then
                self:EmitSound("slayn/arkaia/arkaia_kenjutsu/ken01_start.wav", 75, 130, 0.7, CHAN_AUTO)
                return
            end
        end

        if self.Ark_Stunned and self.Ark_StunEnd and self.Ark_StunEnd > CurTime() + duration then
            return
        end

        -- Renvoi de stun : Éveil Marque Maudite de la Terre
        if not noReflectStun and self.Ark_EveilTerre_Active
           and IsValid(attacker) and attacker:IsPlayer() and attacker ~= self then
            attacker:Ark_Stun(duration, self, true)
            attacker:EmitSound("physics/metal/metal_solid_impact_bullet" .. math.random(1, 4) .. ".wav", 70, 110)
        end
    end

    self.Ark_Stunned = true
    self.Ark_StunEnd = CurTime() + duration
    if SERVER then
        self:SetNWBool("IsStunned", true)

        -- 08/12 (B9) : la fin vue par le client est la plus lointaine des deux (cet Ark_Stun, le stun ARK_CC)
        self.Ark_StunPropreFin = CurTime() + duration
        -- 22/12 : fin de la prise en cours (Dragon de bois) : le filet d'immunite plus bas ne la relache pas
        if prise then self.Ark_StunPriseFin = math.max(self.Ark_StunPriseFin or 0, CurTime() + duration) end
        ARK_StunCalerFin(self)
    end

    if SERVER then
        self.Ark_AnimLocked = CurTime() + duration
        self.Ark_CombatFrozen = true
        self.Ark_TaijutsuLocked = true
        self:SetNWBool("Ark_TaijutsuLocked", true)

        local animDur = 1.0
        if ARK_ANIM and ARK_ANIM.Play then
            animDur = ARK_ANIM:Play(self, "arkaia_m_beaten_d29nj1_start") or 1.0
        end

        local loopInterval = animDur * 0.95
        local timerName = "ARK_StunLoop_" .. self:EntIndex()

        timer.Create(timerName, loopInterval, 0, function()
            if not IsValid(self) or not self.Ark_Stunned or CurTime() >= (self.Ark_StunEnd or 0) then
                timer.Remove(timerName)
                return
            end

            if ARK_ANIM and ARK_ANIM.Play then
                ARK_ANIM:Play(self, "arkaia_m_beaten_d29nj1_start")
            end
        end)

        local eidx = self:EntIndex()
        timer.Create("ARK_StunAutoClear_" .. eidx, duration + 0.05, 1, function()
            if IsValid(self) and self.Ark_Stunned then
                -- 08/12 (B9) : un controle dur ARK_CC (stun, sommeil, projection, hmz) court encore au-dela de cet
                -- Ark_Stun. ARK_ClearStun levait ses verrous et l'affichage : la cible se voyait libre (touches,
                -- etoiles) alors que le serveur la bloquait encore. Ses verrous restent a ARK_CC (_OnRemove les leve a
                -- la fin du dernier, ce minuteur n'existant plus) ; l'affichage se cale sur la fin du stun ARK_CC.
                if ARK_StunControleDurEnCours(self) then
                    timer.Remove("ARK_StunLoop_" .. eidx)
                    self.Ark_StunPropreFin = nil
                    local fin = ARK_StunCalerFin(self)
                    if fin > CurTime() then self.Ark_StunEnd = fin else self:SetNWBool("IsStunned", false) end
                    return
                end
                ARK_ClearStun(self)
            end
        end)

        -- signes en cours coupes des la pose (ARK_SignesInterrompus, sh_ark_cc.lua)
        if ARK_SignesVerifier then ARK_SignesVerifier(self) end
    end
end

if SERVER then
    -- IsStunned est un drapeau PARTAGE : une dizaine de techniques le posent en
    -- direct (Senju Chakra, Lotus, Kakuzu Katon, Kami Faucheuse, Kuton
    -- Fragmentation, Shoton...) sans jamais passer par PLAYER:Ark_Stun, donc
    -- sans poser Ark_Stunned.
    --
    -- Cette fonction refusait autrefois d'agir quand Ark_Stunned etait faux
    -- (`if not ply.Ark_Stunned then return end`). Consequence : si le minuteur
    -- individuel d'une de ces techniques se perdait, le drapeau reseau restait
    -- vrai et PLUS RIEN ne pouvait le lever — ni ce nettoyeur, ni le minuteur
    -- automatique, qui testait la meme condition. Le joueur ne pouvait alors
    -- plus lancer un jutsu ni frapper (sv_melee lit IsStunned), tout en pouvant
    -- basculer son mode combat, ce qui rendait la panne incomprehensible.
    -- Il fallait litteralement se faire RE-etourdir par le systeme central pour
    -- etre desetourdi : c'est lui, en se nettoyant, qui liberait l'ancien.
    --
    -- Desormais le drapeau reseau est TOUJOURS relache. En revanche le reste
    -- (blocage d'animation, gel de combat) n'appartient qu'au stun central : on
    -- n'y touche que s'il etait bien le notre, sinon on libererait un verrou
    -- pose par une toute autre mecanique.
    -- 08/12 (B9) : la fin d'etourdissement que voit le client (Ark_StunEnd : touches bloquees et etoiles, cl_stun.lua)
    -- est la PLUS LOINTAINE des deux mecaniques, Ark_Stun et le stun ARK_CC. Avant, chacune l'ecrasait avec la sienne :
    -- un second stun plus court la raccourcissait, un stun ARK_CC qui prolongeait (deja actif) ne la repoussait pas.
    -- Appelee par Ark_Stun et par ARK_CC (pose, retrait, synchro). ARK_ClearStun, souverain, la remet toujours a 0.
    function ARK_StunCalerFin(ply)
        if not IsValid(ply) then return 0 end
        local now = CurTime()
        local fin = 0
        if ply.Ark_Stunned and (ply.Ark_StunPropreFin or 0) > now then fin = ply.Ark_StunPropreFin end
        local cc = ARK_CC and ARK_CC.GetRemaining and ARK_CC.GetRemaining(ply, "stun") or 0
        if cc > 0 then fin = math.max(fin, now + cc) end
        ply:SetNWFloat("Ark_StunEnd", fin)
        return fin
    end

    local DURS = { "stun", "sleep", "airborne", "hmz" }
    function ARK_StunControleDurEnCours(ply)
        if not (ARK_CC and ARK_CC.Has) then return false end
        for _, t in ipairs(DURS) do
            if ARK_CC.Has(ply, t) then return true end
        end
        return false
    end

    function ARK_ClearStun(ply)
        if not IsValid(ply) then return end

        ply:SetNWBool("IsStunned", false)
        ply:SetNWFloat("Ark_StunEnd", 0)
        ply.Ark_StunEnd = nil
        ply.Ark_StunPropreFin = nil
        ply.Ark_StunPriseFin = nil      -- 22/12 : prise relachee avec le reste
        timer.Remove("ARK_StunLoop_" .. ply:EntIndex())
        timer.Remove("ARK_StunAutoClear_" .. ply:EntIndex())

        if not ply.Ark_Stunned then return end
        ply.Ark_Stunned = false
        ply.Ark_CombatFrozen = false
        ply.Ark_TaijutsuLocked = false
        ply:SetNWBool("Ark_TaijutsuLocked", false)
        ply.Ark_AnimLocked = nil
    end

    local function ForceClearStun(ply)
        if not IsValid(ply) then return end

        ply.Ark_Stunned = nil
        ply.Ark_StunEnd = nil
        ply.Ark_StunPropreFin = nil
        ply.Ark_StunPriseFin = nil      -- 22/12 : prise relachee avec le reste
        ply.Ark_AnimLocked = nil
        ply.Ark_CombatFrozen = false
        ply.Ark_TaijutsuLocked = false
        ply:SetNWBool("IsStunned", false)
        ply:SetNWBool("Ark_TaijutsuLocked", false)
        ply:SetNWFloat("Ark_StunEnd", 0)
        timer.Remove("ARK_StunLoop_" .. ply:EntIndex())
        timer.Remove("ARK_StunAutoClear_" .. ply:EntIndex())
    end
    hook.Add("PlayerDeath",        "ARK_Stun_CleanupDeath",        ForceClearStun)
    hook.Add("PlayerSpawn",        "ARK_Stun_CleanupSpawn",        ForceClearStun)
    hook.Add("PlayerDisconnected", "ARK_Stun_CleanupDisconnect",   ForceClearStun)

    -- ── Sentinelle : le filet sous les techniques qui posent IsStunned seules
    --
    -- Rendre ARK_ClearStun souverain repare le nettoyage, mais encore faut-il
    -- que quelqu'un l'appelle : les techniques qui court-circuitent le systeme
    -- central n'ont, elles, aucun minuteur de secours. Si le leur se perd,
    -- personne ne vient.
    --
    -- On ne se fie PAS a une duree maximale arbitraire, qui casserait le jour ou
    -- une technique legitime durerait plus longtemps. On se fie a un invariant :
    -- un etourdissement vivant a TOUJOURS une echeance lisible — Ark_StunEnd
    -- pour le systeme central, Ark_AnimLocked pour celles qui posent le drapeau
    -- en direct (Lotus le fait), ou une entree dans ARK_CC. Un IsStunned sans
    -- aucune de ces trois traces est un orphelin, par definition.
    --
    -- Une passe de grace de 5 s evite de trancher pendant le tick ou une
    -- technique pose le drapeau juste avant son echeance.
    timer.Create("ARK_Stun_Watchdog", 3, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) then continue end

            if not ply:GetNWBool("IsStunned", false) then
                ply.Ark_StunOrphanSince = nil
                continue
            end

            local vivant = (ply.Ark_StunEnd or 0) > CurTime()
                        or (ply.Ark_AnimLocked or 0) > CurTime()
                        or (ARK_CC and ARK_CC.Has and ARK_CC.Has(ply, "stun") or false)
            if vivant then
                ply.Ark_StunOrphanSince = nil
                continue
            end

            ply.Ark_StunOrphanSince = ply.Ark_StunOrphanSince or CurTime()
            if CurTime() - ply.Ark_StunOrphanSince < 5 then continue end

            ply.Ark_StunOrphanSince = nil
            ARK_ClearStun(ply)
            -- Trace volontaire : un orphelin signale une technique dont le
            -- minuteur se perd. Sans ce journal on repare le symptome a vie sans
            -- jamais trouver la coupable.
            if ARK_LogWarn then
                ARK_LogWarn("STUN", "IsStunned orphelin leve sur %s", ply:Nick())
            end
        end
    end)
end

if SERVER then
    -- Les touches d'un etourdi etaient videes par son seul client (cl_stun.lua,
    -- ARK_Stun_BlockControls). Meme geste ici : pour un client normal la commande
    -- arrive deja vide. Le delai de grace couvre l'aller-retour reseau. S'accroupir
    -- n'est pas retire : des auras l'imposent par le meme chemin.
    local GRACE = 0.3
    hook.Add("StartCommand", "ARK_Stun_Commande", function(ply, cmd)
        if ply:GetNWFloat("Ark_StunEnd", 0) <= CurTime() then
            if ply.Ark_StunVuDepuis then ply.Ark_StunVuDepuis = nil end
            return
        end
        local depuis = ply.Ark_StunVuDepuis
        if not depuis then ply.Ark_StunVuDepuis = CurTime() return end
        if CurTime() - depuis < GRACE then return end
        local BA = ARK_BlockActions
        if BA and BA.MarcheDuServeur and BA.MarcheDuServeur(ply) then return end
        cmd:ClearMovement()
        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)
        cmd:RemoveKey(IN_JUMP)
        cmd:RemoveKey(IN_RELOAD)
        cmd:RemoveKey(IN_SPEED)
    end)
end

-- Gel de combat qui laisse MARCHER. Une technique qui pose Ark_CombatFrozen sur
-- son propre lanceur (pour lui couper dash, double saut, taijutsu...) peut
-- vouloir lui laisser ses jambes : elle pose alors Ark_GelMarcheJusqua (un
-- CurTime) et borne elle-meme la vitesse dans son propre SetupMove. Une
-- echeance plutot qu'un booleen : oubliee par un nettoyage rate, elle s'eteint
-- seule au lieu de laisser marcher le joueur sous le gel suivant.
local function ArkGelLaisseMarcher(ply)
    local jusqua = ply.Ark_GelMarcheJusqua
    return jusqua ~= nil and CurTime() < jusqua
end

hook.Add("SetupMove", "ARK_Stun_Enforce_Movement", function(ply, mv, cmd)

    if ply.KamuiIntangActive then return end

    -- ── L'IMMUNITÉ RATTRAPE LES RESQUILLEURS ────────────────────────────────
    --
    -- Une vingtaine de techniques posent `IsStunned` À LA MAIN sans passer ni
    -- par `PLAYER:Ark_Stun` ni par `ARK_CC.Add` (Senju Chakra, Lotus, Kakuzu
    -- Katon, Kami Faucheuse, Kuton Fragmentation, Shoton, Mokuton, la moitié des
    -- capacités de sabre...). Elles ne voient donc aucun budget et ne peuvent
    -- pas être filtrées à la source sans réécrire vingt fichiers.
    --
    -- On les rattrape ICI, au tick, à l'endroit même où le blocage prend effet :
    -- si l'immunité court, l'étourdissement est relâché avant d'avoir coûté une
    -- seule frame de jeu. Sans ce filet, le budget serait respecté par le
    -- système central et contourné par presque tout le reste — donc inutile.
    -- (04/11/2026) le test « etourdi ? » d'abord : rare et peu couteux. L'immunite (deux lectures
    -- reseau) n'est plus calculee pour tous les joueurs a chaque tick. Lectures pures : meme resultat.
    if SERVER and ARK_STUN_RES and ply:GetNWBool("IsStunned", false)
       and ARK_STUN_RES.EstImmunise(ply) then
        -- 22/12 : un Ark_Stun de PRISE (source de PrisesExemptes, Dragon de bois) tient sa duree pendant l'immunite,
        -- comme les prises ARK_CC ci-dessous ; les autres etourdissements sont relaches comme avant.
        if not (ply.Ark_StunPriseFin and ply.Ark_StunPriseFin > CurTime()) then ARK_ClearStun(ply) end
        -- `Has` avant `Clear` : `Clear` recalcule les blocages ET rediffuse un
        -- message reseau. L'appeler sur cinq types dont aucun n'est posé, c'est
        -- cinq envois pour rien, à chaque tick d'immunité.
        -- LES PRISES RESTENT. Vider le type entier retirait aussi la prise
        -- d'une technique qui porte sa victime (Enchainement Aerien, Perceuse,
        -- Tombeau), pourtant exemptee du budget : la victime tombait en
        -- pleine figure. On ne retire que les sources qui ne sont pas des prises.
        if ARK_CC and ARK_CC.Remove and ARK_CC.Has and ply._CC then
            for ccType in pairs(ARK_STUN_RES.TypesBloquants) do
                if ARK_CC.Has(ply, ccType) then
                    local aRetirer = {}
                    for source in pairs(ply._CC[ccType] or {}) do
                        if not ARK_STUN_RES.EstPrise(source) then aRetirer[#aRetirer + 1] = source end
                    end
                    for _, source in ipairs(aRetirer) do ARK_CC.Remove(ply, ccType, source) end
                end
            end
        end
    end

    local isStunned = false

    if SERVER then

        if ARK_CC then

            -- (04/11/2026) le drapeau d'abord : ARK_CC.Has parcourt une table, pour rien si le joueur n'est pas fige
            if ply.Ark_CombatFrozen and not ARK_CC.Has(ply, "stun") and not ArkGelLaisseMarcher(ply) then
                if not ply:GetNWBool("IsMudrasActive", false) then
                    isStunned = true
                end
            end
        else

            isStunned = ply.Ark_Stunned or ply:GetNWBool("IsStunned", false) or (ply.Ark_AnimLocked and CurTime() < ply.Ark_AnimLocked)
            if not isStunned and ply.Ark_CombatFrozen and not ArkGelLaisseMarcher(ply) then
                if not ply:GetNWBool("IsMudrasActive", false) then
                    isStunned = true
                end
            end
        end
    else

        local endT = ply:GetNWFloat("Ark_StunEnd", 0)
        isStunned = (CurTime() < endT)

        if ARK_CC then isStunned = false end
    end

    if isStunned then
        mv:SetMaxSpeed(0)
        if not ply:GetNWBool("IsChargingChakra", false) then
            mv:SetButtons(0)
        end
    end
end)

