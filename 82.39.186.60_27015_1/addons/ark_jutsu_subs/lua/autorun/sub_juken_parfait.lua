-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_juken_parfait.lua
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

AddCSLuaFile()

local JID = "sub_juken_parfait"

if CLIENT then

    concommand.Add("ark_juken_parfait_disable", function()
        net.Start("ARK_JukenParfait_Disable")
        net.SendToServer()
    end)

    local PFX_AURA = "arkaia_sword_blue"
    local TRAIL_INTERVAL = 0.11
    local TRAIL_BURST_LIFE = 0.2

    local bodyFx = {}

    local function JukenParfait_StopBodyAura(ply)
        local fx = bodyFx[ply]
        if fx and fx ~= true then
            if IsValid(fx) and fx.StopEmission then pcall(function() fx:StopEmission(true, true) end) end
        elseif fx == true then
            if IsValid(ply) and ply.StopParticlesNamed then
                ply:StopParticlesNamed(PFX_AURA)
            end
        end
        bodyFx[ply] = nil
    end

    local function JukenParfait_SpawnBodyAura(ply)
        if not IsValid(ply) then return end
        if not ply:GetNWBool("Ark_JukenParfaitActive", false) then return end
        JukenParfait_StopBodyAura(ply)
        if CreateParticleSystem then
            local ok, res = pcall(CreateParticleSystem, ply, PFX_AURA, PATTACH_ABSORIGIN_FOLLOW, 0, vector_origin)
            if ok and res then bodyFx[ply] = res end
        end
        if not bodyFx[ply] then
            ParticleEffectAttach(PFX_AURA, PATTACH_ABSORIGIN_FOLLOW, ply, 0)
            bodyFx[ply] = true
        end
    end

    -- Ids d'attachment des mains caches par (joueur, modele) : LookupAttachment par nom
    -- scanne la liste du modele a chaque appel, et la trainee le demandait 18 fois par
    -- seconde. Cle sur le modele obligatoire (vol d'apparence, transformations) ;
    -- sentinelle `false` pour un attachment absent afin de ne jamais re-payer le rate.
    local function JukenParfait_HandAttachments(ply)
        local model = ply:GetModel()
        local c = ply._ArkJPAtt
        if c and c.model == model then return c.lh, c.rh end
        local lh = ply:LookupAttachment("anim_attachment_LH")
        local rh = ply:LookupAttachment("anim_attachment_RH")
        if not lh or lh <= 0 then lh = false end
        if not rh or rh <= 0 then rh = false end
        ply._ArkJPAtt = { model = model, lh = lh, rh = rh }
        return lh, rh
    end

    local function JukenParfait_HandTrailBurst(ply)
        if not IsValid(ply) or not ply:GetNWBool("Ark_JukenParfaitActive", false) then return end
        if not CreateParticleSystem then return end
        -- Au loin (ou en mode ULTRA) les trainees de mains ne se distinguent pas de
        -- l'aura corps : on ne cree pas 18 systemes/s pour un porteur a 3000 u.
        -- L'aura corps, elle, reste : l'adversaire doit voir que le mode est actif.
        if ARK_CosmeticCulled and ARK_CosmeticCulled(ply) then return end

        local lh, rh = JukenParfait_HandAttachments(ply)

        local function burst(att)
            if not att then return end
            local ok, fx = pcall(CreateParticleSystem, ply, PFX_AURA, PATTACH_POINT_FOLLOW, att, vector_origin)
            if ok and fx and fx.StopEmission then
                local fxKeep = fx
                timer.Simple(TRAIL_BURST_LIFE, function()
                    if IsValid(fxKeep) then pcall(function() fxKeep:StopEmission(true, true) end) end
                end)
            end
        end

        burst(rh)
        burst(lh)
    end

    -- Stub ARK_FxScan (ordre de chargement : le module peut charger apres ce fichier)
    ARK_FxScan = ARK_FxScan or {}
    ARK_FxScan._pending = ARK_FxScan._pending or {}
    local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
    ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
    ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
    ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

    -- Active Set : membership 5Hz via FxScan, le Think ne boucle que sur les actifs
    local jukenActive = {}
    ARK_FxScan.RegisterBool("Ark_JukenParfaitActive", jukenActive, nil, function(p)
        -- replique l'ancien else du Think : stop aura + reset des etats trail
        JukenParfait_StopBodyAura(p)
        if IsValid(p) then
            p.Ark_JukenParfaitAuraPending = nil
            p.Ark_JukenParfait_NextTrail = nil
        end
    end)

    hook.Add("Think", "Ark_JukenParfait_ClientFx", function()
        if not next(jukenActive) then return end

        local now = CurTime()
        for p in pairs(jukenActive) do
            if not IsValid(p) then continue end
            -- Porteur hors PVS : le NWBool natif reste vrai sur l'entite dormante, il
            -- restait donc dans le set et payait aura + trainees sur une position figee.
            if p:IsDormant() then continue end

            if not bodyFx[p] and not p.Ark_JukenParfaitAuraPending then
                p.Ark_JukenParfaitAuraPending = true
                timer.Simple(0.06, function()
                    if not IsValid(p) then return end
                    p.Ark_JukenParfaitAuraPending = nil
                    if not p:GetNWBool("Ark_JukenParfaitActive", false) then return end
                    JukenParfait_SpawnBodyAura(p)
                end)
            end

            local nt = p.Ark_JukenParfait_NextTrail or 0
            if now >= nt then
                p.Ark_JukenParfait_NextTrail = now + TRAIL_INTERVAL
                JukenParfait_HandTrailBurst(p)
            end
        end
    end)

    local function RSX_Juken(v) return v * (ScrH() / 1080) end
    local function RSY_Juken(v) return v * (ScrH() / 1080) end

    hook.Add("ArkCombat_AfterSpeedText", "Ark_JukenParfait_ChargeBar", function(ply, centerX, textBottomY, speedNum)
        if ply ~= LocalPlayer() then return end
        if not IsValid(ply) or not ply:Alive() then return end
        if not ply:GetNWBool("Ark_JukenParfaitActive", false) then return end

        local maxC = 2
        local charges = math.Clamp(ply:GetNWInt("Ark_JukenParfait_DashCharges", 0), 0, maxC)
        local seg = ply:GetNWInt("Ark_JukenParfait_HitSeg", 0)
        local need = math.max(1, ply:GetNWInt("Ark_JukenParfait_HitsPerDash", 6))
        local partial = math.Clamp(seg / need, 0, 1)

        local fill01 = (charges >= maxC) and 1 or math.Clamp((charges + partial) / maxC, 0, 1)

        surface.SetFont("ArkCombat_HUD_Speed")
        local tw, th = surface.GetTextSize("Vitesse : " .. tostring(speedNum))
        local pad = RSX_Juken(12)
        local barW = RSX_Juken(132)
        local barH = math.max(RSY_Juken(18), 18)
        local x = centerX + tw * 0.5 + pad
        local y = textBottomY - th * 0.5 - barH * 0.5

        local fr, fg, fb
        if charges >= 2 then
            fr, fg, fb = 230, 55, 55
        elseif charges >= 1 then
            fr, fg, fb = 255, 145, 45
        else
            fr, fg, fb = 55, 140, 255
        end

        surface.SetDrawColor(18, 20, 28, 210)
        surface.DrawRect(x, y, barW, barH)

        surface.SetDrawColor(fr, fg, fb, 235)
        surface.DrawRect(x, y, barW * fill01, barH)

        surface.SetDrawColor(255, 255, 255, 200)
        surface.DrawRect(x + barW * 0.5 - math.max(1, RSX_Juken(1)), y, math.max(2, RSX_Juken(2)), barH)

        surface.SetDrawColor(255, 255, 255, 70)
        surface.DrawOutlinedRect(x, y, barW, barH, 1)
    end)

    -- Rythme du combo (vitesse de son geste, selon le niveau du Juken) : envoye au seul joueur a l'activation du mode.
    -- Le joueur local en a besoin pour predire son combo dans le nouveau combat (cl_ark_toshi_poings.lua).
    net.Receive("ARK_JukenParfait_Rythme", function()
        local pb = net.ReadDouble()
        local p = LocalPlayer()
        if IsValid(p) then p.Ark_JukenParfait_Rythme = pb end
    end)

    local SND_JUKEN_TP = "ark_sound/tp_juken.mp3"

    hook.Add("InitPostEntity", "Ark_JukenParfait_PrecacheSound", function()
        util.PrecacheSound(SND_JUKEN_TP)
    end)

    net.Receive("ARK_JukenParfait_DashFX", function()
        local ply = net.ReadEntity()
        net.ReadBool()
        local oldPos = net.ReadVector()
        local newPos = net.ReadVector()
        if not IsValid(ply) or not ply:IsPlayer() then return end

        local puffPos = oldPos + Vector(0, 0, 10)
        local ok = pcall(function()
            ParticleEffect("arkaia_smoke_jump_2", puffPos, Angle(0, 0, 0), nil)
        end)
        if not ok then
            local effect = EffectData()
            effect:SetOrigin(puffPos)
            util.Effect("GlassImpact", effect)
        end

        sound.Play(SND_JUKEN_TP, oldPos, 80, 100, 1)
        sound.Play(SND_JUKEN_TP, newPos, 80, 100, 1)
    end)

    local lastDashUseDown = false
    local lastDashNetAt = 0

    hook.Add("CreateMove", "Ark_JukenParfait_DashUse", function(cmd)
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end

        local useDown = cmd:KeyDown(IN_USE)
        if not ply:GetNWBool("Ark_JukenParfaitActive", false) then
            lastDashUseDown = useDown
            return
        end

        local rising = useDown and not lastDashUseDown
        lastDashUseDown = useDown

        if not rising then return end
        if vgui.CursorVisible() or gui.IsGameUIVisible() then return end
        if CurTime() - lastDashNetAt < 0.1 then return end

        lastDashNetAt = CurTime()
        net.Start("ARK_JukenParfait_DashRequest")
        net.SendToServer()
    end)

end

if SERVER then

    util.AddNetworkString("ARK_JukenParfait_DashFX")
    util.AddNetworkString("ARK_JukenParfait_Disable")
    util.AddNetworkString("ARK_JukenParfait_DashRequest")
    util.AddNetworkString("ARK_JukenParfait_Rythme")

    if util.PrecacheSound then
        util.PrecacheSound("ark_sound/tp_juken.mp3")
    end

    local SafeNetReceive = ARK_SafeNetReceive or include("ark_core/net/sv_safe_receive.lua")

    ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

    local function IsHyuga(ply)
        if not IsValid(ply) then return false end
        return string.lower(ply:GetNWString("CharacterClan", "") or "") == "hyuga"
    end

    -- Deplacement horizontal minimal pour qu'un dash compte comme un dash.
    --
    -- 40 unites : un joueur en fait 32 de large, en dessous le teleport ne se
    -- voit pas. Le plus court dash LEGITIME est la prise de flanc au contact,
    -- sqrt(52^2 + 32^2) = 61 unites — le seuil ne peut donc pas en refuser un.
    local DASH_DEPLACEMENT_MIN = 40

    -- Geometrie moteur, pas de l'equilibrage : gabarit d'un joueur debout
    -- (32 x 32 x 72) et hauteur de marche franchissable (sv_stepsize).
    local HULL_MINS = Vector(-16, -16, 0)
    local HULL_MAXS = Vector(16, 16, 72)
    local STEP = 18

    -- Sonde de sol : une PLAQUE, pas un joueur. On cherche le point de repos,
    -- et une empreinte 32x32 (jamais une TraceLine) parce qu'un joueur repose
    -- sur le point le plus HAUT de son empreinte.
    local SONDE_MAXS = Vector(16, 16, 1)

    -- Hauteurs de depart de la sonde : 96 rattrape un sol plus haut que le point
    -- vise (marche, pente, caisse), STEP est le repli quand un plafond est plus
    -- bas que ca.
    local SONDE_DEPARTS = { 96, STEP }

    -- LA PLACE DU JOUEUR SE VERIFIE LA OU IL SE POSE, PAS 36 PLUS HAUT.
    --
    -- La sonde partait de pos+36 avec un hull de 72 : elle testait la bande
    -- [pos+36, pos+108], donc ni les jambes du joueur, et elle exigeait 108
    -- unites de degagement pour un gabarit qui en fait 72.
    local function HullClearAt(ply, pos)
        local tr = util.TraceHull({
            start = pos,
            endpos = pos,
            mins = HULL_MINS,
            maxs = HULL_MAXS,
            filter = ply,
            mask = MASK_PLAYERSOLID,
        })
        return not (tr.Hit or tr.StartSolid or tr.AllSolid)
    end

    -- CHERCHER LE SOL, PAS LA PLACE DU JOUEUR.
    --
    -- La descente partait de dest+96 avec un hull de 72 de haut : le volume
    -- teste A L'INSTANT DU DEPART allait de dest+96 a dest+168, alors que le
    -- joueur n'en occupe que 72. Sous un plafond, un linteau, un pont ou un
    -- auvent la trace demarrait dans le decor, StartSolid, et le dash etait
    -- refuse sans un mot. Une plaque de hauteur 1 rend exactement le meme
    -- HitPos (en descente, seule la face du bas touche) sans jamais buter dans
    -- un plafond.
    local function GroundUnder(dest, ply)
        for i = 1, #SONDE_DEPARTS do
            local tr = util.TraceHull({
                start = dest + Vector(0, 0, SONDE_DEPARTS[i]),
                endpos = dest + Vector(0, 0, -256),
                mins = HULL_MINS,
                maxs = SONDE_MAXS,
                filter = ply,
                mask = MASK_PLAYERSOLID,
            })
            if not tr.StartSolid and not tr.AllSolid then
                if not tr.Hit then return nil end
                if tr.HitNormal and tr.HitNormal.z < 0.5 then return nil end
                return tr.HitPos + Vector(0, 0, 2)
            end
        end
        return nil
    end

    local function GroundTeleportPos(dest, ply)
        local pos = GroundUnder(dest, ply)
        if not pos then return nil end
        -- La sonde ne prouve que le sol. Le gabarit debout se verifie ici :
        -- sinon on teleporte une tete dans le beton. Rien de libre = on ANNULE.
        if not HullClearAt(ply, pos) then return nil end
        return pos
    end

    local function ResolveDashHorizontal(ply, horizontalGoal)
        if ply:IsOnGround() then
            return GroundTeleportPos(horizontalGoal, ply)
        end
        local z = ply:GetPos().z
        local dest = Vector(horizontalGoal.x, horizontalGoal.y, z)
        if HullClearAt(ply, dest) then return dest end
        return nil
    end

    -- L'ARRIVEE « DERRIERE LA CIBLE » DOIT ETRE ATTEIGNABLE DEPUIS LA CIBLE.
    --
    -- Le point est calcule a 52 unites de son dos, et seuls le sol et le gabarit
    -- y etaient verifies. Une cible adossee a une cloison, une porte ou une
    -- vitrine faisait donc atterrir le lanceur de l'autre cote : entree dans une
    -- piece fermee. Meme regle que la destination du saut Hiraishin : une ligne
    -- a mi-hauteur, du centre de la cible au centre de l'arrivee, ne doit rien
    -- traverser. Une ligne et pas un gabarit : un escalier entre les deux ne
    -- doit pas refuser le dash, une cloison si.
    local MI_HAUTEUR = Vector(0, 0, 36)
    local function ArriveeAtteignable(ply, ent, dest)
        local tr = util.TraceLine({
            start = ent:WorldSpaceCenter(),
            endpos = dest + MI_HAUTEUR,
            filter = { ply, ent },
            mask = MASK_PLAYERSOLID,
        })
        return not (tr.Hit or tr.StartSolid)
    end

    -- Porte d'etat du teleport, reprise du saut Hiraishin : mort, KO, menotte,
    -- en vehicule, agrippe ou porte sur le dos, on ne part pas.
    local function PeutSeTeleporter(ply)
        if not ply:Alive() then return false end
        if ply:GetNWBool("Ark_KO", false) then return false end
        if ply:GetNWBool("Ark_Cuffed", false) then return false end
        if ply:InVehicle() then return false end
        if IsValid(ply:GetParent()) then return false end
        if ply.IsCarried and ply:IsCarried() then return false end
        return true
    end

    -- Granularite de la marche simulee. 16 : la tolerance de pente ne depend pas
    -- du pas (le balayage suit le sol), mais un escalier raide (12/12) veut un
    -- pas assez court pour que la montee par pas reste sous STEP.
    local DASH_PAS = 16

    -- LE MOTEUR NE FAIT PAS UNE SEULE TRACE.
    --
    -- CGameMovement rejoue le mouvement pas a pas et reprend appui au sol a
    -- chaque pas (TryPlayerMove + StepMove). Une trace unique a z constant ne
    -- tolerait que 32 unites de denivele sur TOUTE la course, la ou le joueur en
    -- franchit 18 PAR PAS sans limite cumulee : le dash mourait des 20 degres de
    -- pente, etait totalement inerte dans un escalier, et se faisait raboter a
    -- 40-130 unites sur un faux plat. Le sol exterieur etant du displacement,
    -- aucune surface n'est vraiment plane.
    local function DoBlink(ply, goalFlat)
        local start = ply:GetPos()
        local preserveZ = start.z

        local delta = goalFlat - start
        delta.z = 0
        local total = delta:Length()
        if total < 1 then return nil, start end
        local dir = delta / total

        -- Borne a STEP : Korameguron monte le StepSize du joueur a 96, ce qui
        -- ecraserait le hull du balayage a 1 unite de haut et laisserait le dash
        -- traverser les murs.
        local lift = math.Clamp(ply:GetStepSize() or STEP, 0, STEP)
        local liftVec = Vector(0, 0, lift)
        -- maxs.z reduit d'autant : le toit du hull ne doit pas monter, sinon un
        -- linteau de porte a 90 se met a bloquer un passage que le joueur
        -- franchit debout.
        local sweepMaxs = Vector(16, 16, math.max(1, 72 - lift))

        local onGround = ply:IsOnGround()
        local pos = Vector(start)   -- copie : les Vector GMod sont des references
        local done = 0

        while done < total do
            local hop = math.min(DASH_PAS, total - done)
            local nxt = pos + dir * hop

            -- Cible du pas : le sol s'il reste a portee de marche (montee comme
            -- descente), sinon on survole a altitude constante — trou, riviere,
            -- bord de toit — et c'est l'ancrage final qui decidera de la chute.
            local cible = nxt
            if onGround then
                local sol = GroundUnder(nxt, ply)
                if sol and math.abs(sol.z - pos.z) <= STEP then cible = sol end
            end

            -- Balayage du pas, suivant le sol : c'est ce qui rend une rampe a 45
            -- degres franchissable, la ou une trace horizontale butait dans la
            -- pente au bout de quelques dizaines d'unites.
            local tr = util.TraceHull({
                start = pos + liftVec,
                endpos = cible + liftVec,
                mins = HULL_MINS,
                maxs = sweepMaxs,
                filter = ply,
                mask = MASK_PLAYERSOLID,
            })
            if tr.Hit or tr.StartSolid or tr.AllSolid then break end

            pos = cible
            done = done + hop
        end

        -- Aucun recul de 32 unites : le dernier pas retenu est deja un pas
        -- VALIDE (balayage propre + sol non solide), et le gabarit debout est
        -- verifie juste en dessous. L'ancien recul inconditionnel amputait de 32
        -- unites la portee configuree, meme sans le moindre obstacle.
        local moved = pos - start
        moved.z = 0
        if moved:Length() < 1 then return nil, start end

        if onGround then
            return GroundTeleportPos(pos, ply), start
        end

        local dest = Vector(pos.x, pos.y, preserveZ)
        if HullClearAt(ply, dest) then return dest, start end
        return nil, start
    end

    local function BroadcastDashFX(ply, targeted, oldPos, dest)
        if not IsValid(ply) then return end
        net.Start("ARK_JukenParfait_DashFX")
        net.WriteEntity(ply)
        net.WriteBool(targeted and true or false)
        net.WriteVector(oldPos or ply:GetPos())
        net.WriteVector(dest or ply:GetPos())
        net.Broadcast()
    end

    local function RestoreJukenIdleAnim(ply)
        timer.Simple(0, function()
            if not IsValid(ply) or not ply:GetNWBool("Ark_JukenParfaitActive", false) then return end
            if ARK_Melee_JukenParfait_PlayIdleLoop then
                ARK_Melee_JukenParfait_PlayIdleLoop(ply)
            end
        end)
    end

    function ARK_JukenParfait_Disable(ply, silent)
        if not IsValid(ply) then return end

        if ARK_Melee_JukenParfait_OnSpellDisabled then
            ARK_Melee_JukenParfait_OnSpellDisabled(ply)
        end

        timer.Remove("JukenParfaitDrain_" .. ply:EntIndex())
        timer.Remove("JukenParfait_IdleTick_" .. ply:EntIndex())

        ply.Ark_JukenParfaitActive = nil
        ply:SetNWBool("Ark_JukenParfaitActive", false)
        ply:SetNWInt("Ark_JukenParfait_DashCharges", 0)
        ply:SetNWInt("Ark_JukenParfait_HitSeg", 0)
        ply:SetNWInt("Ark_JukenParfait_HitsPerDash", 0)
        ply.Ark_JukenParfait_M1Playback = nil
        ply.Ark_JukenParfait_Charges = nil
        ply.Ark_JukenParfait_HitSeg = nil

        if ply.Ark_Runtime then
            if ply.Ark_Runtime.SpeedLayers then
                ply.Ark_Runtime.SpeedLayers.juken_parfait = nil
            end
            if ply.Ark_Runtime.DamageLayers and ply.Ark_Runtime.DamageLayers.physical then
                ply.Ark_Runtime.DamageLayers.physical["juken_parfait"] = nil
            end
            if ARK_RecalculateFinalSpeed then
                ARK_RecalculateFinalSpeed(ply)
            elseif ARK_ApplySpeed then
                ARK_ApplySpeed(ply)
            end
        end

        -- 19/12 : plus de ply:StopParticles() ici. L'aura et les trainees du Juken sont posees cote client et
        -- s'eteignent cote client quand Ark_JukenParfaitActive tombe (ARK_FxScan) ; la ligne coupait aussi les
        -- auras des autres techniques du joueur.

        if ARK_StopDuration then
            ARK_StopDuration(ply, JID)
        end
    end

    local function EnableMode(ply, cfg)
        if ply:GetNWBool("Ark_JukenParfaitActive", false) then return end

        ARK_InitDamageLayers(ply)
        ply.Ark_Runtime = ply.Ark_Runtime or {}
        ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
        ply.Ark_Runtime.DamageLayers.physical = ply.Ark_Runtime.DamageLayers.physical or {}

        local spd = tonumber(cfg.speed_bonus) or 55
        local phys = tonumber(cfg.physical_damage_bonus) or 0.08
        ply.Ark_Runtime.SpeedLayers.juken_parfait = spd
        ply.Ark_Runtime.DamageLayers.physical["juken_parfait"] = phys

        ply.Ark_JukenParfait_M1Playback = tonumber(cfg.m1_playback_mult) or 1.32
        -- au seul joueur, une fois par activation : le rythme de son combo, pour qu'il le predise (nouveau combat)
        if not ply:IsBot() then
            net.Start("ARK_JukenParfait_Rythme")
            net.WriteDouble(ply.Ark_JukenParfait_M1Playback)
            net.Send(ply)
        end

        if ARK_RecalculateFinalSpeed then
            ARK_RecalculateFinalSpeed(ply)
        elseif ARK_ApplySpeed then
            ARK_ApplySpeed(ply)
        end

        ply.Ark_JukenParfaitActive = true
        ply:SetNWBool("Ark_JukenParfaitActive", true)

        local needHits = math.max(1, math.floor(tonumber(cfg.hits_per_dash_charge) or 6))
        ply.Ark_JukenParfait_Charges = 0
        ply.Ark_JukenParfait_HitSeg = 0
        ply:SetNWInt("Ark_JukenParfait_DashCharges", 0)
        ply:SetNWInt("Ark_JukenParfait_HitSeg", 0)
        ply:SetNWInt("Ark_JukenParfait_HitsPerDash", needHits)

        local ei = ply:EntIndex()
        local drainName = "JukenParfaitDrain_" .. ei
        timer.Remove(drainName)
        timer.Create(drainName, 1, 0, function()
            if not IsValid(ply) or not ply.Ark_JukenParfaitActive then
                timer.Remove(drainName)
                return
            end

            local lvl = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID) or 1
            local ccfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
            local rate = tonumber(ccfg and ccfg.chakra_per_second) or 0
            if rate <= 0 then return end

            if not ARK_TryConsumeChakra or not ARK_TryConsumeChakra(ply, rate, "sub_jutsu") then
                ARK_JukenParfait_Disable(ply, true)
                timer.Remove(drainName)
            end
        end)

        local idleTick = "JukenParfait_IdleTick_" .. ei
        timer.Remove(idleTick)
        timer.Create(idleTick, 0.12, 0, function()
            if not IsValid(ply) or not ply.Ark_JukenParfaitActive then
                timer.Remove(idleTick)
                return
            end
            if ARK_Melee_JukenParfait_UpdateStationaryIdle then
                ARK_Melee_JukenParfait_UpdateStationaryIdle(ply)
            end
        end)

        ply:EmitSound("ambient/energy/weld1.wav", 68, 110, 0.45)
    end

    local function DoDash(ply, cfg)
        if not ply.Ark_JukenParfaitActive then return end

        -- Le client n'envoie qu'une INTENTION : l'etat de controle se revalide
        -- ICI. ARK_CC.Types declare "dash" bloque par stun / root / sleep /
        -- airborne / hitstun / hmz / water / stuck ; personne ne lisait ce
        -- drapeau, on se teleportait donc en plein stun. Le RemoveKey(IN_USE)
        -- de cl_mode_combat n'est qu'un confort client, jamais la regle.
        -- Place avant toute lecture de charge ou de cout : un refus ne facture
        -- rien.
        -- Volontairement PAS IsBlocked(ply, "dash") : cette categorie inclut
        -- "hitstun", pose 0,22 a 0,40 s a CHAQUE coup encaisse. Le brancher tel
        -- quel supprimerait le dash de tout echange au corps-a-corps, ce qui est
        -- un changement d'equilibrage, pas une correction de bug.
        -- On ne retient donc que les etats ou se teleporter est un ABUS et que
        -- personne ne defendrait : immobilisation, sommeil, prison, encastrement.
        if ARK_CC and ARK_CC.Has then
            for _, cc in ipairs({ "root", "sleep", "hmz", "stuck" }) do
                if ARK_CC.Has(ply, cc) then return end
            end
            -- Etourdi ou K.O. : le type "stun" manquait a la liste, c'etait le defaut
            -- decrit plus haut. ARK_CC.Assomme le lit, sans le hitstun.
            if ARK_CC.Assomme and ARK_CC.Assomme(ply) then return end
        end
        if not PeutSeTeleporter(ply) then return end

        local charges = tonumber(ply.Ark_JukenParfait_Charges)
        if charges == nil then charges = ply:GetNWInt("Ark_JukenParfait_DashCharges", 0) end
        if charges <= 0 then
            return
        end

        local cd = tonumber(cfg.dash_cooldown) or 0.5
        if ply.Ark_JukenNextDash and CurTime() < ply.Ark_JukenNextDash then
            return
        end

        local dcost = tonumber(cfg.chakra_cost_dash) or 30

        local rangeTarget = tonumber(cfg.dash_range_target) or 850
        local rangeFree = tonumber(cfg.dash_range_free) or 1400
        local freeDist = tonumber(cfg.free_dash_distance) or 500
        local stunDur = tonumber(cfg.stun_targeted) or 0.35

        local function commitDash(dest, targeted, stunEnt)
            -- UN DASH QUI NE DEPLACE PAS N'EST PAS UN DASH.
            --
            -- La destination pouvait tomber sur la position de depart. Le
            -- chakra, la charge, le cooldown, la fumee et les deux sons de
            -- teleportation partaient quand meme : on payait le prix fort pour
            -- rester sur place, et les deux sons se jouaient au meme endroit.
            -- On refuse ICI, avant la moindre consommation.
            local ecart = dest - ply:GetPos()
            ecart.z = 0
            if ecart:LengthSqr() < DASH_DEPLACEMENT_MIN * DASH_DEPLACEMENT_MIN then
                return false
            end

            if not ARK_TryConsumeChakra or not ARK_TryConsumeChakra(ply, dcost, "sub_jutsu") then
                return false
            end

            local oldPos = ply:GetPos()

            local vel = ply:GetVelocity()
            ply:SetPos(dest)
            ply:SetAbsVelocity(vel)

            ply.Ark_JukenNextDash = CurTime() + cd

            ply.Ark_JukenParfait_Charges = charges - 1
            ply:SetNWInt("Ark_JukenParfait_DashCharges", ply.Ark_JukenParfait_Charges)

            BroadcastDashFX(ply, targeted, oldPos, dest)

            if IsValid(stunEnt) and ARK_CC then
                ARK_CC.Add(stunEnt, "stun", "juken_dash_target", stunDur, ply)
            end

            RestoreJukenIdleAnim(ply)
            return true
        end

        local tr = util.TraceLine({
            start = ply:GetShootPos(),
            endpos = ply:GetShootPos() + ply:GetAimVector() * rangeTarget,
            filter = ply,
            mask = MASK_SHOT_HULL,
        })

        local ent = tr.Entity
        -- Joueur ou mannequin d'entrainement : on passe dans son dos.
        -- Un invisible n'est pas une cible : le dash ne passe pas dans son dos.
        if ARK_EstCibleCombat(ent) and ent:Alive() and ent ~= ply
            and not (ent:IsPlayer() and ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ent)) then
            local back = -ent:GetForward()
            back.z = 0
            if back:LengthSqr() < 0.01 then back = Vector(1, 0, 0) end
            back:Normalize()
            local goal = ent:GetPos() + back * 52

            -- LE POINT D'ARRIVEE NE REGARDAIT QUE LA CIBLE.
            --
            -- « 52 unites derriere son dos » est un point absolu : la position
            -- du lanceur n'entrait nulle part dans le calcul. Or le cas d'usage
            -- numero un du dash, c'est poursuivre quelqu'un qui fuit — donc qui
            -- nous tourne le dos. Ce point tombait alors pile sur nous : dash de
            -- zero unite a 52 de distance, et carrement un recul en dessous.
            -- Un second dash sur une cible immobilisee ne bougeait pas non plus,
            -- puisqu'on etait deja pose dessus.
            --
            -- Dans ce cas on traverse la cible et on ressort de l'autre cote.
            -- De face — le cas nominal — le dos de la cible pointe deja vers
            -- nous, la destination est donc identique et rien ne change.
            local ecart = goal - ply:GetPos()
            ecart.z = 0
            if ecart:LengthSqr() < 100 * 100 then
                local traverse = ent:GetPos() - ply:GetPos()
                traverse.z = 0
                if traverse:LengthSqr() > 1 then
                    traverse:Normalize()
                    goal = ent:GetPos() + traverse * 52
                end
            end

            local dest = ResolveDashHorizontal(ply, goal)
            if dest and not ArriveeAtteignable(ply, ent, dest) then dest = nil end
            if dest then
                -- Dans le dos d'un allie : on s'y place, sans l'etourdir.
                local etourdi = not (ARK_AlliesProteges and ARK_AlliesProteges(ply, ent)) and ent or nil
                if commitDash(dest, true, etourdi) then
                    local yaw = (ent:WorldSpaceCenter() - ply:GetShootPos()):Angle().y
                    ply:SetEyeAngles(Angle(0, yaw, 0))
                end
                return
            end
        end

        local flat = ply:GetAimVector()
        flat.z = 0
        if flat:LengthSqr() < 0.04 then
            flat = ply:GetForward()
            flat.z = 0
        end
        flat:Normalize()

        local goalFlat = ply:GetPos() + flat * math.min(freeDist, rangeFree)
        local dest, _ = DoBlink(ply, goalFlat)
        if dest then
            commitDash(dest, false, nil)
        end
    end

    ARK_JUTSU_HANDLER[JID] = function(ply)
        if not IsValid(ply) then return end
        if not IsHyuga(ply) then
            return
        end

        local lvl = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID) or 1
        local cfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
        if not cfg then
            return
        end

        if ply:GetNWBool("Ark_JukenParfaitActive", false) then
            ARK_JukenParfait_Disable(ply, false)
            return
        end

        local cost = tonumber(cfg.chakra_cost) or 40
        if not ARK_TryConsumeChakra or not ARK_TryConsumeChakra(ply, cost, "sub_jutsu") then
            return
        end

        EnableMode(ply, cfg)
    end

    -- CADENCE DE LA REQUETE. Le client en envoie une par appui, au plus toutes
    -- les 0,1 s. Un dash rate (vide sous la visee, rien d'atteignable) ne posait
    -- ni cooldown ni cout : la requete suivante relancait jusqu'a une centaine
    -- de traces. Un echec impose donc un court delai avant le prochain essai.
    local DASH_NET_CADENCE = 0.1
    local DASH_RETRY_APRES_ECHEC = 0.3

    SafeNetReceive("ARK_JukenParfait_DashRequest", function(_, ply)
        if not IsValid(ply) or not ply:Alive() then return end
        if not ply:GetNWBool("Ark_JukenParfaitActive", false) then return end

        local now = CurTime()
        if (ply._JukenDashNet or 0) > now then return end
        ply._JukenDashNet = now + DASH_NET_CADENCE

        local lvl = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(ply, JID) or 1
        local cfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
        if not cfg then return end

        local avant = ply.Ark_JukenNextDash
        DoDash(ply, cfg)
        if ply.Ark_JukenNextDash == avant then
            ply._JukenDashNet = now + DASH_RETRY_APRES_ECHEC
        end
    end)

    hook.Add("PlayerDeath", "Ark_JukenParfait_Death", function(ply)
        if IsValid(ply) and ply:GetNWBool("Ark_JukenParfaitActive", false) then
            ARK_JukenParfait_Disable(ply, true)
        end
    end)

    hook.Add("PlayerDisconnected", "Ark_JukenParfait_Disconnect", function(ply)
        if IsValid(ply) and ply.Ark_JukenParfaitActive then
            ARK_JukenParfait_Disable(ply, true)
        end
    end)

    SafeNetReceive("ARK_JukenParfait_Disable", function(_, ply)
        if not IsValid(ply) then return end
        if not ply:GetNWBool("Ark_JukenParfaitActive", false) then return end
        ARK_JukenParfait_Disable(ply, false)
    end)

    local function JukenParfait_ChargeOnHit(att, targ)
        if not IsValid(att) or not att:IsPlayer() then return end
        if not att:GetNWBool("Ark_JukenParfaitActive", false) then return end
        -- Les coups sur un mannequin d'entrainement chargent le dash aussi.
        if not ARK_EstCibleCombat(targ) or targ == att then return end

        local lvl = ARK_GetSubJutsuLevel and ARK_GetSubJutsuLevel(att, JID) or 1
        local cfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig and ARK_SUBJUTSU_SV.GetJutsuConfig(JID, lvl)
        local need = math.max(1, math.floor(tonumber(cfg and cfg.hits_per_dash_charge) or 6))
        local maxC = 2

        if (att.Ark_JukenParfait_Charges or 0) >= maxC then
            return
        end

        att.Ark_JukenParfait_HitSeg = (att.Ark_JukenParfait_HitSeg or 0) + 1
        while (att.Ark_JukenParfait_Charges or 0) < maxC and att.Ark_JukenParfait_HitSeg >= need do
            att.Ark_JukenParfait_Charges = (att.Ark_JukenParfait_Charges or 0) + 1
            att.Ark_JukenParfait_HitSeg = att.Ark_JukenParfait_HitSeg - need
        end

        att:SetNWInt("Ark_JukenParfait_DashCharges", att.Ark_JukenParfait_Charges or 0)
        att:SetNWInt("Ark_JukenParfait_HitSeg", att.Ark_JukenParfait_HitSeg or 0)
        att:SetNWInt("Ark_JukenParfait_HitsPerDash", need)
    end

    hook.Add("ARK_Melee_AfterStandardLeftHit", "Ark_JukenParfait_DashCharge", function(att, targ, _)
        JukenParfait_ChargeOnHit(att, targ)
    end)

    hook.Add("ARK_Taijutsu_AfterHit", "Ark_JukenParfait_DashChargeTai", function(att, targ, _, _)
        JukenParfait_ChargeOnHit(att, targ)
    end)

end

