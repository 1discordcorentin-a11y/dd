-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_berserker_transformation.lua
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
    util.AddNetworkString("Ark_Berserker_Toggle")
end

local JUTSU_ID = "sub_berserker_transformation"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- 19/12 : lanceur a terre (K.O., etourdi, endormi, Nuibari, tenu par le Hakke) : regle commune de fin d'armement.
local function LanceurTombe(ply)
    return ply:GetNWBool("Ark_KO", false)
        or (ARK_CC and ARK_CC.Assomme and ARK_CC.Assomme(ply))
        or (ARK_HakkeTient and ARK_HakkeTient(ply))
        or false
end

local function DoActivationBlast(ply, stats)
    if not IsValid(ply) then return end

    local blastRadius   = stats.blast_radius       or 250
    local blastDamage   = stats.blast_damage        or 150
    local knockback     = stats.blast_knockback     or 500
    local knockbackUp   = stats.blast_knockback_up  or 250

    local origin  = ply:GetPos()
    local targets = ents.FindInSphere(origin, blastRadius)

    for _, ent in ipairs(targets) do
        if ent == ply then continue end
        if not (ent:IsPlayer() or ent:IsNPC()) then continue end

        if CombatDamage and CombatDamage.ApplyPhysical then
            CombatDamage:ApplyPhysical(ply, ent, blastDamage)
        else
            local d = DamageInfo()
            d:SetDamage(blastDamage)
            d:SetAttacker(ply)
            d:SetInflictor(ply)
            d:SetDamageType(DMG_BLAST)
            ent:TakeDamageInfo(d)
        end

        -- 19/12 : le souffle ne projette plus son camp (escouade, lien, interdits) ; la poussee passe par le point
        -- commun (immunite, autre monde, refus des autres systemes), meme vecteur.
        if not (ARK_AlliesProteges and ARK_AlliesProteges(ply, ent)) then
            local dir = (ent:GetPos() - origin):GetNormalized()
            if dir:IsZero() then dir = VectorRand():GetNormalized() end
            local pousse = dir * knockback + Vector(0, 0, knockbackUp)
            if ARK_ApplyKnockback then ARK_ApplyKnockback(ent, pousse, ply) else ent:SetVelocity(pousse) end
        end

        local ed = EffectData()
        ed:SetOrigin(ent:GetPos() + Vector(0, 0, 40))
        util.Effect("BloodImpact", ed)
    end

    ply:EmitSound("ambient/explosions/explode_" .. math.random(1, 9) .. ".wav", 100, 100, 0.8)
end

local function EndBerserker(ply)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_IsBerserker") then return end

    ARK_StopDuration(ply, JUTSU_ID)
    ply:SetNWBool("Ark_IsBerserker", false)

    if ply.Ark_Runtime then
        if ply.Ark_Runtime.DamageLayers then
            if ply.Ark_Runtime.DamageLayers.physical then
                ply.Ark_Runtime.DamageLayers.physical["berserker_transformation"] = nil
            end
            if ply.Ark_Runtime.DamageLayers.jutsu then
                ply.Ark_Runtime.DamageLayers.jutsu["berserker_transformation"] = nil
            end
        end

        if ply.Ark_Runtime.SpeedLayers then
            ply.Ark_Runtime.SpeedLayers.berserker_transformation = nil
            if ARK_RecalculateFinalSpeed then
                ARK_RecalculateFinalSpeed(ply)
            end
        end
    end

    net.Start("Ark_Berserker_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(false)
    net.SendPVS(ply:GetPos())

end

local function ActivateBerserker(ply, stats)
    if not IsValid(ply) then return end

    local dmgPhys   = stats.damage_bonus_physical or 0.20
    local dmgJutsu  = stats.damage_bonus_jutsu    or 0.15
    local speedMult = stats.move_speed_bonus      or 0.20

    ARK_InitDamageLayers(ply)

    ply.Ark_Runtime.DamageLayers.physical = ply.Ark_Runtime.DamageLayers.physical or {}
    ply.Ark_Runtime.DamageLayers.physical["berserker_transformation"] = dmgPhys

    ply.Ark_Runtime.DamageLayers.jutsu = ply.Ark_Runtime.DamageLayers.jutsu or {}
    ply.Ark_Runtime.DamageLayers.jutsu["berserker_transformation"] = dmgJutsu

    if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.berserker_transformation = 1 + speedMult
        if ARK_RecalculateFinalSpeed then
            ARK_RecalculateFinalSpeed(ply)
        end
    end

    ply:SetNWBool("Ark_IsBerserker", true)

    DoActivationBlast(ply, stats)

    local ed = EffectData()
    ed:SetOrigin(ply:GetPos())
    ed:SetScale(1)
    util.Effect("Explosion", ed)

    net.Start("Ark_Berserker_Toggle")
    net.WriteEntity(ply)
    net.WriteBool(true)
    net.WriteFloat(stats.duration)
    net.SendPVS(ply:GetPos())

    ARK_StartDuration(ply, JUTSU_ID, "Transformation Berserker", stats.duration, {220, 50, 50})

    timer.Create("Ark_Berserker_" .. ply:SteamID64(), stats.duration, 1, function()
        EndBerserker(ply)
    end)
end

hook.Add("PlayerDeath", "Ark_Berserker_RestoreOnDeath_" .. JUTSU_ID, function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_IsBerserker") then
        timer.Remove("Ark_Berserker_" .. ply:SteamID64())
        EndBerserker(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_Berserker_RestoreOnDC_" .. JUTSU_ID, function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("Ark_IsBerserker") then
        timer.Remove("Ark_Berserker_" .. ply:SteamID64())
        EndBerserker(ply)
    end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end
    -- 19/12 : rien ne part d'un lanceur mort ou a terre.
    if not ply:Alive() or LanceurTombe(ply) then return end

    local lvl   = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not stats then return end

    if ply:GetNWBool("Ark_IsBerserker") then
        return
    end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then return end

    ARK_SetJutsuCooldown(ply, JUTSU_ID, stats.cooldown)

    local dur = 1
    if ARK_ANIM then
        dur = ARK_ANIM:Play(ply, "ark_senju") or 1
    end

    ply.Ark_AnimLocked = CurTime() + dur

    timer.Simple(dur, function()
        -- 19/12 : mort ou tombe pendant la mise en forme : ni souffle ni forme (chakra et recharge restent pris, comme a
        -- la fin d'une incantation coupee).
        if IsValid(ply) and ply:Alive() and not LanceurTombe(ply) then
            ActivateBerserker(ply, stats)
        end
    end)
end

if SERVER then return end

net.Receive("Ark_Berserker_Toggle", function()
    local ply      = net.ReadEntity()
    local enable   = net.ReadBool()
    local duration = enable and net.ReadFloat() or nil

    if not IsValid(ply) then return end

    if enable then

        local ed = EffectData()
        ed:SetOrigin(ply:GetPos())
        util.Effect("Explosion", ed)

        ParticleEffectAttach("arkaia_aura_buff_monkey_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

        ParticleEffectAttach("arkaia_taijutsu_aura_saiyan_kiri_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)

        local lhID = ply:LookupAttachment("anim_attachment_LH")
        if lhID and lhID > 0 then
            ParticleEffectAttach("arkaia_1_rengoku_effet", PATTACH_POINT_FOLLOW, ply, lhID)
        end

        local rhID = ply:LookupAttachment("anim_attachment_RH")
        if rhID and rhID > 0 then
            ParticleEffectAttach("arkaia_1_rengoku_effet", PATTACH_POINT_FOLLOW, ply, rhID)
        end

        ply:EmitSound("npc/antlion_guard/angry1.wav", 75, 85, 0.7)
        ply:EmitSound("ark_rage.wav", 80, 100, 1)

        if ply == LocalPlayer() then

            local flash = vgui.Create("DPanel")
            flash:SetSize(ScrW(), ScrH())
            flash:SetPos(0, 0)
            flash.StartTime = CurTime()
            flash.Paint = function(self, w, h)
                local alpha = math.max(0, 200 - (CurTime() - self.StartTime) * 400)
                draw.RoundedBox(0, 0, 0, w, h, Color(180, 50, 0, alpha))
            end
            timer.Simple(0.5, function()
                if IsValid(flash) then flash:Remove() end
            end)

            local vignette = vgui.Create("DPanel")
            vignette:SetSize(ScrW(), ScrH())
            vignette:SetPos(0, 0)
            vignette.Paint = function(self, w, h)
                if not IsValid(ply) or not ply:GetNWBool("Ark_IsBerserker") then
                    if IsValid(self) then self:Remove() end
                    return
                end
                local pulse = math.sin(CurTime() * 4) * 0.3 + 0.5
                local alpha = 20 + (pulse * 15)
                surface.SetDrawColor(180, 50, 0, alpha)
                surface.DrawRect(0, 0, w, h * 0.12)
                surface.DrawRect(0, h * 0.88, w, h * 0.12)
                surface.DrawRect(0, 0, w * 0.08, h)
                surface.DrawRect(w * 0.92, 0, w * 0.08, h)
            end

            if duration then
                timer.Simple(duration, function()
                    if IsValid(vignette) then vignette:Remove() end
                end)
            end

            timer.Simple(0.2, function()
                if IsValid(ply) then
                    ply:EmitSound("player/heartbeat1.wav", 60, 100, 0.5)
                end
            end)
        end

    else

        -- 19/12 : seulement les particules posees plus haut (un StopParticles() general effacait chez ce client toutes
        -- les auras du joueur)
        ply:StopParticlesNamed("arkaia_aura_buff_monkey_2")
        ply:StopParticlesNamed("arkaia_taijutsu_aura_saiyan_kiri_2")
        ply:StopParticlesNamed("arkaia_1_rengoku_effet")
        ply:EmitSound("player/pl_pain7.wav", 70, 80, 0.4)
        if ply == LocalPlayer() then
            ply:StopSound("player/heartbeat1.wav")
        end
    end
end)

