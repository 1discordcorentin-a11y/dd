-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/deplacement/cl_dash.lua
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

-- Hors mode combat, le dash ne part qu'EN L'AIR, si le panel le permet (deplacements_hors_combat,
-- ARK_DeplacementsLibres, sh_equilibrage.lua, 22/11/2026) ; sans le panel, mode combat requis comme avant.
local function DashHorsCombatPermis(ply, enLAir)
    if not enLAir then return false end
    return ARK_DeplacementsLibres ~= nil and ARK_DeplacementsLibres(ply) == true
end

if not CLIENT then return end

local DASH_COOLDOWN      = 10
local DASH_DETECT_WINDOW = 0.3

local DASH_LEFT   = 1
local DASH_RIGHT  = 2
local DASH_BACK   = 3

local function effectiveDashCooldown()
    local lp = LocalPlayer()
    if IsValid(lp) and lp:GetNWBool("Ark_Sokuton_CineticActive", false) then
        return DASH_COOLDOWN / 3
    end
    return DASH_COOLDOWN
end

local dashReadyLeft   = 0
local dashReadyRight  = 0
local dashReadyBack   = 0

local dashOppLockUntil = 0
local lastDashDirNet   = nil
local lastLeftPress   = 0
local lastRightPress  = 0
local lastBackPress   = 0
local prevLeft   = false
local prevRight  = false
local prevBack   = false

net.Receive("ARK_Dash_Execute", function()
    local dir = net.ReadUInt(2)
    local animDur = net.ReadFloat()
    local cd = effectiveDashCooldown()
    if dir == DASH_LEFT then
        dashReadyLeft = CurTime() + cd
    elseif dir == DASH_RIGHT then
        dashReadyRight = CurTime() + cd
    elseif dir == DASH_BACK then
        dashReadyBack = CurTime() + cd
    end
    lastDashDirNet = dir
    dashOppLockUntil = CurTime() + math.max(animDur, 0.05)

    -- L'arc de ce dash, autour du reticule, se vide puis se remplit.
    if ARK_RESSENTI and ARK_RESSENTI.Dash then
        ARK_RESSENTI.Dash(dir, CurTime() + cd, cd)
    end
end)

-- Un dash tente pendant SA recharge (pas pendant le verrou du dash oppose) :
-- l'appui ne faisait rien ; son arc tremble maintenant en rouge.
local function Refuse(dir)
    if ARK_RESSENTI and ARK_RESSENTI.RefusDash then ARK_RESSENTI.RefusDash(dir) end
end

-- Poussiere et trainee du dash, jouees en local pour tous les clients du PVS.
-- Le serveur ne cree plus d'entite info_particle_system par dash (sv_dash.lua) :
-- il envoie la position et l'angle du pied, et chaque client spawne les deux
-- rafales lui-meme. Meme rendu, zero entite reseau, et le budget
-- ARK_ParticleCap de guerre n'est plus mange par les deplacements. Les deux
-- noms sont dans le catalogue partage d'ark_particules, donc deja precaches ici.
local DASH_FX_DUST  = "arkaia_dust_01_2"
local DASH_FX_TRAIL = "arkaia_dash_2"

net.Receive("ARK_Dash_FX", function()
    local pos = net.ReadVector()
    local ang = net.ReadAngle()
    ParticleEffect(DASH_FX_DUST, pos, ang)
    ParticleEffect(DASH_FX_TRAIL, pos, ang)
end)

hook.Add("StartCommand", "ARK_Dash_ClientDetect", function(ply, cmd)
    if ply ~= LocalPlayer() then return end
    if not ply:Alive() then return end
    -- corps laisse en transe : les touches de direction pilotent la technique, pas d'esquive
    if (ply.Ark_CorpsInerte or 0) > CurTime() then return end

    -- 22/11 : hors mode combat, dash en l'air seulement (meme regle que sv_dash.lua)
    if not ply:GetNWBool("InCombatMode", false) and not DashHorsCombatPermis(ply, not ply:IsOnGround()) then return end

    local now = CurTime()
    local leftDown  = cmd:KeyDown(IN_MOVELEFT)
    local rightDown = cmd:KeyDown(IN_MOVERIGHT)
    local backDown  = cmd:KeyDown(IN_BACK)
    -- meme refus que le serveur (sv_dash.lua, crochet Ark_DeplacementRefuse) : le dash n'est pas demande, refus ressenti
    -- et tenu par un controle (etourdi, endormi, enracine... : ARK_CC.Gele, comme sv_dash.lua) : l'appui est refuse
    -- ici aussi, au lieu de partir au serveur pour rien
    local fige = ((leftDown and not prevLeft) or (rightDown and not prevRight) or (backDown and not prevBack))
        and (hook.Run("Ark_DeplacementRefuse", ply, "dash") == true
            or ply:GetNWBool("IsStunned", false)
            or (ARK_CC and ARK_CC.Gele and ARK_CC.Gele(ply)) == true)

    if leftDown and not prevLeft then
        if (now - lastLeftPress) < DASH_DETECT_WINDOW then

            local oppBlocked = lastDashDirNet and lastDashDirNet ~= DASH_LEFT and now < dashOppLockUntil
            if oppBlocked or fige or now < dashReadyLeft then
                if not oppBlocked then Refuse(DASH_LEFT) end
                lastLeftPress = 0
            else
                net.Start("ARK_Dash_Execute")
                    net.WriteUInt(DASH_LEFT, 2)
                net.SendToServer()
                lastLeftPress = 0
            end
        else
            lastLeftPress = now
        end
    end

    if rightDown and not prevRight then
        if (now - lastRightPress) < DASH_DETECT_WINDOW then

            local oppBlocked = lastDashDirNet and lastDashDirNet ~= DASH_RIGHT and now < dashOppLockUntil
            if oppBlocked or fige or now < dashReadyRight then
                if not oppBlocked then Refuse(DASH_RIGHT) end
                lastRightPress = 0
            else
                net.Start("ARK_Dash_Execute")
                    net.WriteUInt(DASH_RIGHT, 2)
                net.SendToServer()
                lastRightPress = 0
            end
        else
            lastRightPress = now
        end
    end

    if backDown and not prevBack then
        if (now - lastBackPress) < DASH_DETECT_WINDOW then
            local oppBlocked = lastDashDirNet and lastDashDirNet ~= DASH_BACK and now < dashOppLockUntil
            if oppBlocked or fige or now < dashReadyBack then
                if not oppBlocked then Refuse(DASH_BACK) end
                lastBackPress = 0
            else
                net.Start("ARK_Dash_Execute")
                    net.WriteUInt(DASH_BACK, 2)
                net.SendToServer()
                lastBackPress = 0
            end
        else
            lastBackPress = now
        end
    end

    prevLeft  = leftDown
    prevRight = rightDown
    prevBack  = backDown
end)

local lastSokutonCinetic = false
hook.Add("Think", "ARK_Dash_ResetOnSokutonCinetic", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local on = lp:GetNWBool("Ark_Sokuton_CineticActive", false)
    if on and not lastSokutonCinetic then
        dashReadyLeft = 0
        dashReadyRight = 0
        dashReadyBack = 0
        dashOppLockUntil = 0
        lastDashDirNet = nil
    end
    lastSokutonCinetic = on
end)

