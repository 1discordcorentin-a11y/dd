-- oink.industries
-- lua source: addons/ark_combat/lua/ark_mode/cl_mode_combat.lua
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

-- Declare ici, defini plus bas : le relachement de la charge de chakra doit
-- etre appelable depuis ce handler, et il depend d'helpers ecrits apres lui.
local RelacherCharge

net.Receive("ARK_UpdateCombatMode", function()
    local isInCombat = net.ReadBool()
    _G.ARK_COMBAT_MODE_ACTIVE = isInCombat

    -- LE MODE TOMBE PENDANT QU'ON CHARGE : on relache TOUT DE SUITE, ici, sans
    -- attendre un tour de Think. C'est le second filet ; le premier est la
    -- restructuration du Think lui-meme, plus bas.
    if not isInCombat and RelacherCharge then RelacherCharge() end

    local ply = LocalPlayer()
    if IsValid(ply) then
        ply:SetNWBool("InCombatMode", isInCombat)
    end

    if not isInCombat and ARK_COMBAT then

        -- LE SERVEUR OUBLIE LE SLOT EN MEME TEMPS QUE NOUS. On deselectionne
        -- ici en local, mais le serveur gardait son Ark_SelectedSlot : revenu
        -- en mode combat, le HUD ne montrait plus aucun slot, le clic droit
        -- partait donc vers l'arme... et l'arme le refusait, parce que le
        -- serveur croyait encore a une selection. C'est le clic droit de la
        -- Flute (et de l'Eventail, et la garde des lames) qui ne repondait
        -- « presque jamais », jusqu'a reselectionner puis deselectionner un
        -- slot. On previent donc le serveur des qu'un des deux cotes croit a
        -- une selection : la valeur que le serveur nous copie rattrape le cas
        -- ou le client l'a deja effacee lui-meme (menu des personnages).
        local avaitUnSlot = (ARK_COMBAT.SelectedSlot or 0) ~= 0
            or ARK_COMBAT.JutsuMode
            or (IsValid(ply) and ply:GetNWInt("Ark_SelectedSlot", 0) > 0)

        ARK_COMBAT.SelectedSlot = 0
        ARK_COMBAT.JutsuMode = false

        net.Start("ArkCombat_CleanupWeapon")
        net.SendToServer()

        if avaitUnSlot then
            net.Start("ArkCombat_ExitJutsuMode")
            net.SendToServer()
        end
    end
end)

net.Receive("ARK_CombatModePVS", function()
    local ply = net.ReadEntity()
    local state = net.ReadBool()
    if IsValid(ply) and ply ~= LocalPlayer() then
        ply:SetNWBool("InCombatMode", state)
    end
end)

-- Les deux auras de recharge possibles (voir sv_mode_combat.lua) : la compacte
-- par defaut, et l'ancienne grande que le panel peut remettre. Le serveur
-- choisit au debut de la charge ; ici on ne sait pas laquelle tourne, donc on
-- arrete les deux. Arreter un nom absent ne fait rien.
local CHAKRA_RECHARGE_PCF        = "arkaia_1_chakra_add"
local CHAKRA_RECHARGE_PCF_GRANDE = "arkaia_1_chakra"

local function ARK_StopChakraRechargePCFOnEntity(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    -- L'aura Jûgo ne passe pas par ici : elle est posée et arrêtée par le
    -- scan IsChargingChakra plus bas (CreateParticleSystem / StopEmission).
    -- On gère uniquement l'aura commune ici.
    if not ply:GetNWBool("Ark_JugoChakra", false) then
        if ply.StopParticlesNamed then
            ply:StopParticlesNamed(CHAKRA_RECHARGE_PCF)
            ply:StopParticlesNamed(CHAKRA_RECHARGE_PCF_GRANDE)
        else
            ply:StopParticles()
        end
    end
end

net.Receive("ARK_ChakraRecharge_StopParticle", function()
    local ply = net.ReadEntity()
    ARK_StopChakraRechargePCFOnEntity(ply)
end)

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

-- L'AURA DE RECHARGE JUGO ENTOURE LE CORPS. Son systeme fait naitre ses
-- particules sur le MODELE de l'entite qui le porte : sur le porteur invisible
-- du serveur (une canette a l'origine du joueur), elle restait au sol. On la
-- pose ici sur le joueur lui-meme, et on n'arrete qu'ELLE (StopEmission), jamais
-- ply:StopParticles(), qui eteignait aussi les auras de mode (bug du 13/10).
-- Rangee ici et pas sur le joueur : a la deconnexion, l'entite n'existe plus.
local JUGO_RECHARGE_PCF = "arkaia_taijutsu_aura_8_2"
local auraJugo = {}

local function ArreterAuraJugo(ply)
    local p = auraJugo[ply]
    auraJugo[ply] = nil
    if p and p:IsValid() then p:StopEmission() end
end

-- L'AURA JUGO SE REESSAIE TOUTE SEULE. Un RegisterBool("IsChargingChakra")
-- n'appelait son onAdd qu'au DEBUT de la recharge : si Ark_JugoChakra n'etait
-- pas encore arrivee chez ce client a cet instant, il abandonnait et ne
-- reessayait qu'a la recharge suivante. Le joueur n'avait alors aucune aura,
-- pas meme la commune (le serveur ne pose pas de porteur pour un Jugo). Le test
-- complet est relu a chaque scan : des que les trois conditions tiennent,
-- l'aura est posee ; des que l'une tombe (fin de recharge, invisibilite), elle
-- s'arrete.
local function JugoEnRecharge(ply)
    if not ply:GetNWBool("IsChargingChakra", false) then return false end
    if not ply:GetNWBool("Ark_JugoChakra", false) then return false end
    -- Meme regle que le serveur : l'aura ne trahit pas un joueur invisible.
    if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ply) then return false end
    return true
end

local function PoserAuraJugo(ply)
    if not IsValid(ply) then return end
    ArreterAuraJugo(ply)
    local p = CreateParticleSystem(ply, JUGO_RECHARGE_PCF, PATTACH_ABSORIGIN_FOLLOW, 0)
    if not p then return end
    p:StartEmission()
    auraJugo[ply] = p
end

local jugoActive = {}
ARK_FxScan.RegisterCustom(JugoEnRecharge, jugoActive,
    PoserAuraJugo,
    function(ply)
        ArreterAuraJugo(ply)
        ARK_StopChakraRechargePCFOnEntity(ply)
    end
)

-- Un systeme pose cote client sur un joueur meurt quand ce joueur sort de la
-- vue (dormant) : le scan, lui, le croit toujours actif. Meme reparation que
-- l'armure d'eau (cl_suiton_armure_eau.lua) : on le repose a son retour.
timer.Create("ARK_JugoRecharge_Repair", 0.5, 0, function()
    for ply in pairs(jugoActive) do
        if IsValid(ply) and not ply:IsDormant() then
            local p = auraJugo[ply]
            if not (p and p:IsValid()) then PoserAuraJugo(ply) end
        end
    end
end)

-- Fin de recharge pour TOUS les joueurs : on garde l'arret de l'aura commune
-- (filet, elle vit sur le porteur du serveur), qui ne passe plus par le scan
-- Jugo ci-dessus pour un joueur ordinaire.
local chargingActive = {}
ARK_FxScan.RegisterBool("IsChargingChakra", chargingActive, nil,
    function(ply)
        ARK_StopChakraRechargePCFOnEntity(ply)
    end
)

local nextPredictScan = 0
hook.Add("Think", "ARK_ChakraRecharge_VFXSync", function()
    local now = CurTime()
    if now < nextPredictScan then return end
    nextPredictScan = now + 0.2

    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local pr = lp.Ark_PredictCharging and true or false
    local prevPr = lp._ArkLastPredictCharging
    if prevPr == true and pr == false then
        ARK_StopChakraRechargePCFOnEntity(lp)
    end
    lp._ArkLastPredictCharging = pr
end)

local isCharging = false
local nextSend = 0
local gardeDepuis, gardeProchain = nil, 0

--- Relache la charge cote client, et le dit au serveur.
---
--- C'EST LA SEULE SORTIE, ET ELLE DOIT ETRE ATTEIGNABLE QUOI QU'IL ARRIVE.
--- Le Think sortait en tete des que le mode combat tombait — donc AVANT la
--- branche qui relache. Un joueur qui rangeait ses armes touche enfoncee
--- gardait `Ark_PredictCharging` a vrai pour toujours : `CreateMove` lui
--- coupait le deplacement, et l'animation de charge restait posee. Il etait
--- immobile, dans la pose, jusqu'a ce qu'il repasse en mode combat et
--- appuie a nouveau. Le serveur, lui, avait deja tout relache par son
--- delai de 0,6 s ; seul le client se croyait encore en charge.
RelacherCharge = function()
    if not isCharging then return end
    isCharging = false

    local lp = LocalPlayer()
    if IsValid(lp) then
        lp.Ark_PredictCharging = false
        ARK_StopChakraRechargePCFOnEntity(lp)
    end

    net.Start("ARK_ChakraChargeStop")
    net.SendToServer()
end

hook.Add("Think", "ARK_CombatChakraCharge", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local chargeKey = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("chakra_charge") or KEY_R

    -- Toutes les raisons de NE PAS charger sont reunies en une condition, et
    -- aucune ne fait sortir avant le relachement : quelle que soit celle qui
    -- tombe — mode range, course chakra, touche lachee — la charge en cours
    -- se termine proprement.
    -- LE SABRE EN MAIN N'EMPECHE PLUS DE CHARGER (25 septembre 2026). Sortir
    -- la lame coupe toujours une charge EN COURS (sv_kenjutsu_mode), mais on
    -- peut recharger ensuite, lame en main.
    -- Le mode combat est ferme de force dans le Susano Complet : sans cette
    -- exception, le client n'envoyait meme pas la demande de recharge. Lui
    -- seul, et non toute forme golem : ailleurs R sert deja (sortie du Susano
    -- parfait, ruee du taureau...) et la charge gelait le joueur par-dessus.
    -- Le serveur garde le dernier mot (recharge_mult = 0 au panel la coupe).
    -- Meme chose pour les formes de vol ou le serveur accepte la recharge hors
    -- mode combat (nuage Sakin, oiseau Bakuton, ailes de Buken) : la liste est
    -- partagee (ARK_COMBAT.VOLS_RECHARGE, sh_mode_combat.lua). Avant, l'oiseau
    -- Bakuton fermait le mode et le client n'envoyait plus rien.
    -- La touche est lue en premier : sans elle, aucune lecture NW par image.
    local peut = input.IsButtonDown(chargeKey)
        and (_G.ARK_COMBAT_MODE_ACTIVE or lp:GetNWBool("SusanooCompletActive", false)
            or (ARK_COMBAT and ARK_COMBAT.EnVolRecharge and ARK_COMBAT.EnVolRecharge(lp)))
        and not lp:GetNWBool("IsNarutoRunning", false)
        and not lp:GetNWBool("Ark_SakinTrone", false)          -- sur le trone, R pose un sceau

    if peut then
        if not isCharging then
            isCharging = true

            lp.Ark_PredictCharging = true
            net.Start("ARK_ChakraChargeStart")
            net.SendToServer()
        end

        if CurTime() > nextSend then
            net.Start("ARK_ChakraChargeTick")
            net.SendToServer()
            nextSend = CurTime() + 0.3
        end
    else
        RelacherCharge()

        -- CHIEN DE GARDE. Le serveur nous croit encore en charge (sa NWVar est
        -- restee a vrai) alors qu'on ne charge plus depuis plus d'une seconde :
        -- l'animation de charge resterait posee et les autres nous verraient
        -- figes. On lui renvoie un Stop — idempotent chez lui — au plus une
        -- fois toutes les deux secondes, jusqu'a ce que la NWVar retombe.
        if lp:GetNWBool("IsChargingChakra", false) then
            gardeDepuis = gardeDepuis or CurTime()
            if CurTime() - gardeDepuis > 1.0 and CurTime() > gardeProchain then
                gardeProchain = CurTime() + 2.0
                net.Start("ARK_ChakraChargeStop")
                net.SendToServer()
            end
        else
            gardeDepuis = nil
        end
    end
end)

local CHAKRA_SOUND = "ark_sound/chakra_reload.wav"
local soundHandle = nil
local nextSoundPlay = 0

hook.Add("Think", "ARK_ClientChakraSound", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local charging = ply:GetNWBool("IsChargingChakra", false)

    if charging then
        if not soundHandle then
            soundHandle = CreateSound(ply, CHAKRA_SOUND)
            if soundHandle then
                soundHandle:Play()
                soundHandle:SetSoundLevel(20)
                soundHandle:ChangeVolume(0.1, 0)

                local duration = SoundDuration(CHAKRA_SOUND) or 1
                nextSoundPlay = CurTime() + duration * 0.98
            end
        elseif CurTime() >= nextSoundPlay then

            local duration = SoundDuration(CHAKRA_SOUND) or 1
            soundHandle:Stop()
            soundHandle:ChangeVolume(0.3, 0)
            soundHandle:Play()
            nextSoundPlay = CurTime() + duration * 0.98
        end

    elseif soundHandle then
        soundHandle:FadeOut(0.3)
        soundHandle = nil
        nextSoundPlay = 0
    end
end)

-- LE BLOCAGE SE REDERIVE DE LA TOUCHE, A CHAQUE IMAGE. Il ne tient plus a un
-- drapeau : ni a `Ark_PredictCharging` seul, ni a la NWVar du serveur. Un
-- drapeau, ca se perd — un tour de Think saute, une NWVar `false` noyee dans
-- la rafale d'un changement de mode (kenjutsu : arme donnee, deux messages,
-- deux NWVars d'un coup) — et le joueur restait fige « definitivement », sans
-- que rien ne puisse le liberer sauf recommencer la charge. Ici, touche
-- relachee = deplacement rendu, quoi que disent les drapeaux. C'est la seule
-- forme de garantie qui ne depende d'aucun evenement.
hook.Add("CreateMove", "ARK_BlockMovementDuringChakraCharge", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply.Ark_PredictCharging then return end

    local chargeKey = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("chakra_charge") or KEY_R
    if not input.IsButtonDown(chargeKey) then
        -- Drapeau orphelin : on le tombe ici meme, sans attendre le Think.
        ply.Ark_PredictCharging = false
        return
    end
    if not ply:IsOnGround() then return end

    cmd:SetForwardMove(0)
    cmd:SetSideMove(0)
end)

-- Le kenjutsu classique pose ce blocage pendant ses techniques, mais il
-- ecoute encore certaines touches (clic pour plonger en visee du Faucon,
-- espace pour poursuivre la frappe ascendante) : on lui laisse celles qu'il
-- declare (ARK_KEN_CLASSIC.KeptInputs), le serveur les efface lui-meme apres
-- lecture.
local TOUCHES_BLOQUEES = { IN_JUMP, IN_DUCK, IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_USE }
hook.Add("CreateMove", "ARK_GlobalBlockActions", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_BlockActions", false) then return end

    cmd:ClearMovement()
    local garde = ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.InputsToKeep and ARK_KEN_CLASSIC.InputsToKeep(ply)
    for i = 1, #TOUCHES_BLOQUEES do
        local touche = TOUCHES_BLOQUEES[i]
        if not (garde and garde[touche]) then cmd:RemoveKey(touche) end
    end
end)

hook.Add("CreateMove", "ARK_BlockMovementDuringMudras", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("IsMudrasActive", false) then return end

    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
end)

hook.Add("CreateMove", "ARK_BlockActionsDuringKomyoton2", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_Komyoton2_ActionLock", false) then return end

    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
end)

local castBarAlpha = 0

-- Couleurs mutables réutilisées + cache du nom formaté (gsub/upper par frame évités)
local CAST_COL_BG   = Color(0, 0, 0, 255)
local CAST_COL_FILL = Color(100, 180, 255, 255)
local CAST_COL_TEXT = Color(255, 255, 255, 255)
local castCachedName, castCachedDisplay = nil, ""

hook.Add("HUDPaint", "Ark_CastBar", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local endTime = ply:GetNWFloat("Ark_CastEndTime", 0)
    if endTime <= 0 then
        castBarAlpha = math.Approach(castBarAlpha, 0, FrameTime() * 500)
        if castBarAlpha <= 0 then return end
    else
        castBarAlpha = math.Approach(castBarAlpha, 255, FrameTime() * 1000)
    end

    local remaining = math.max(0, endTime - CurTime())
    local jutsuName = ply:GetNWString("Ark_CastingJutsu", "")

    if endTime > 0 and not ply._castBarStartTime then
        ply._castBarStartTime = CurTime()
        ply._castBarDuration = endTime - CurTime()
    end

    local totalDuration = ply._castBarDuration or 1
    local progress = 1 - (remaining / totalDuration)
    progress = math.Clamp(progress, 0, 1)

    if remaining <= 0 and endTime > 0 then
        ply._castBarStartTime = nil
        ply._castBarDuration = nil
    end

    local barW = 300
    local barH = 20
    local x = ScrW() / 2 - barW / 2
    local y = ScrH() * 0.65

    local alpha = castBarAlpha

    CAST_COL_BG.a   = alpha * 0.8
    CAST_COL_FILL.a = alpha
    CAST_COL_TEXT.a = alpha

    draw.RoundedBox(6, x - 2, y - 2, barW + 4, barH + 4, CAST_COL_BG)

    local fillW = barW * progress
    draw.RoundedBox(4, x, y, fillW, barH, CAST_COL_FILL)

    local timeText = string.format("%.1fs", remaining)
    draw.SimpleText(timeText, "DermaDefaultBold", x + barW + 10, y + barH / 2, CAST_COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    if jutsuName ~= castCachedName then
        castCachedName = jutsuName
        local displayName = string.gsub(jutsuName, "_", " ")
        castCachedDisplay = string.upper(string.sub(displayName, 1, 1)) .. string.sub(displayName, 2)
    end
    draw.SimpleText(castCachedDisplay, "DermaDefaultBold", x + barW / 2, y - 12, CAST_COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

