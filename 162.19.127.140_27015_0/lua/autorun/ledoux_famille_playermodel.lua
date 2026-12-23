-- oink.industries
-- lua source: lua/autorun/ledoux_famille_playermodel.lua
-- KAVEN - familles v10 (18/11/2026, v7 du 17/11 + mise a jour de l'auteur du 18/11 : sons des bottes et des braises retires) :
-- copie auditee de « Famille Ledoux - PlayerModel » (atelier 3835447892, mise a jour
-- du 17/11/2026). Rien d'autre ne change que le passage marque KAVEN. Aucun acces reseau, aucun code venu d'ailleurs.
-- Famille Ledoux : citoyen de Garry's Mod (long manteau, capuche, yeux qui brillent, visage dualite)
-- Trois rangs : Membre (manteau noir sobre, yeux rouges), Sous-Chef (manteau rouge sang et or, yeux
-- argent) et Chef (manteau blanc ivoire et or, yeux de dragon dores).
-- Modele joueur + accessoires (bas du manteau qui flotte en marchant, capuche levee ou baissee,
-- chaine, medaillon, aiguillette, bagues) colles au squelette, pose d'attente quand le personnage
-- est immobile les mains vides, et effets (yeux qui brillent, brume, braises). Effets : ledoux_effets 0
-- Capuche : !capuche ou /capuche dans le chat, ou la commande console "ledoux_capuche".
-- Reverence : !reverence ou /reverence dans le chat, ou la commande console "ledoux_reverence".
if SERVER then
    AddCSLuaFile()
end

LedouxFamille = LedouxFamille or {}

local ACCESSORIES = "models/player/ledoux/ledoux_mk_accessories.mdl"
-- version femme : accessoires ajustes au corps de la citoyenne (memes textures, memes skins)
local ACCESSORIES_F = "models/player/ledoux/ledoux_fk_accessories.mdl"
-- path -> rank
local RANKS = {
    ["models/player/ledoux/ledoux_famille.mdl"] = "membre",
    ["models/player/ledoux/ledoux_chef.mdl"] = "chef",
    ["models/player/ledoux/ledoux_souschef.mdl"] = "souschef",
    ["models/player/ledoux/ledoux_femme.mdl"] = "membre",
    ["models/player/ledoux/ledoux_femme_chef.mdl"] = "chef",
    ["models/player/ledoux/ledoux_femme_souschef.mdl"] = "souschef",
}
local FEMALE = {
    ["models/player/ledoux/ledoux_femme.mdl"] = true,
    ["models/player/ledoux/ledoux_femme_chef.mdl"] = true,
    ["models/player/ledoux/ledoux_femme_souschef.mdl"] = true,
}
-- Mains vue a la 1re personne : manches de la couleur du manteau du rang, mains nues avec bagues
-- et tatouage
local HANDS = {
    membre = "models/weapons/c_arms_ldxmk.mdl",   -- manches noires
    souschef = "models/weapons/c_arms_ldxms.mdl", -- manches rouge sang
    chef = "models/weapons/c_arms_ldxmc.mdl",     -- manches blanc ivoire
}
-- version femme : memes manches et memes mains brulees que les hommes de son rang
local HANDS_F = {
    membre = "models/weapons/c_arms_ldxfk.mdl",
    souschef = "models/weapons/c_arms_ldxfs.mdl",
    chef = "models/weapons/c_arms_ldxfc.mdl",
}
local MODELS = {
    { key = "ledoux_famille", name = "Famille Ledoux", path = "models/player/ledoux/ledoux_famille.mdl", rank = "membre" },
    { key = "ledoux_chef", name = "Famille Ledoux - Chef", path = "models/player/ledoux/ledoux_chef.mdl", rank = "chef" },
    { key = "ledoux_souschef", name = "Famille Ledoux - Sous-Chef", path = "models/player/ledoux/ledoux_souschef.mdl", rank = "souschef" },
    { key = "ledoux_femme", name = "Famille Ledoux (femme)", path = "models/player/ledoux/ledoux_femme.mdl", rank = "membre" },
    { key = "ledoux_femme_chef", name = "Famille Ledoux - Chef (femme)", path = "models/player/ledoux/ledoux_femme_chef.mdl", rank = "chef" },
    { key = "ledoux_femme_souschef", name = "Famille Ledoux - Sous-Chef (femme)", path = "models/player/ledoux/ledoux_femme_souschef.mdl", rank = "souschef" },
}
for _, m in ipairs(MODELS) do
    player_manager.AddValidModel(m.key, m.path)
    list.Set("PlayerOptionsModel", m.key, m.path)
    player_manager.AddValidHands(m.key, (FEMALE[m.path] and HANDS_F or HANDS)[m.rank], 0, "0000000")
end

local HOOD_NW = "LedouxCapucheBaissee" -- true = capuche baissee (visage decouvert)
local REVERENCE_NW = "LedouxReverence"  -- heure (CurTime du serveur) du debut de la derniere reverence
local REVERENCE_TIME = 4.0              -- duree du geste (s'incliner, rester, se relever)

local rankCache = {} -- model path as given by the engine -> rank (or false)
local function rankOf(ent)
    if not IsValid(ent) or not ent.GetModel then
        return nil
    end
    local mdl = ent:GetModel()
    if not isstring(mdl) then
        return nil
    end
    local r = rankCache[mdl]
    if r == nil then
        r = RANKS[string.lower(mdl)] or false
        rankCache[mdl] = r
    end
    return r or nil
end

local function isLedoux(ent)
    return rankOf(ent) ~= nil
end

local function isFemale(ent)
    local mdl = IsValid(ent) and ent.GetModel and ent:GetModel()
    return isstring(mdl) and FEMALE[string.lower(mdl)] == true
end

-- Un vrai joueur avec ce modele (pas un PNJ, un nextbot ou un apercu qui reutilise le modele)
local function isLedouxPlayer(ent)
    return IsValid(ent) and ent:IsPlayer() and isLedoux(ent)
end

-- Protection : une erreur dans un hook de cet addon ne casse jamais le jeu. Elle est ecrite une
-- seule fois dans garrysmod/data/ledoux_famille_erreurs.txt (pour pouvoir la corriger).
local ERROR_LOG = "ledoux_famille_erreurs.txt"
local reported = {}
local function safe(name, fn)
    return function(...)
        local ok, a, b = xpcall(fn, debug.traceback, ...)
        if ok then
            return a, b
        end
        if not reported[name] then
            reported[name] = true
            local realm = SERVER and "SERVEUR" or "CLIENT"
            pcall(file.Append, ERROR_LOG, os.date("[%Y-%m-%d %H:%M:%S] ") .. realm .. " " .. name .. "\n" .. tostring(a) .. "\n\n")
            MsgC(Color(255, 90, 90), "[Famille Ledoux] erreur interceptee dans " .. name .. " (voir data/" .. ERROR_LOG .. ")\n")
        end
    end
end

-- ---------------------------------------------------------------------------
-- Bruitages (sons crees pour l'addon, dans sound/ledoux/) :
--   capuche_up / capuche_down : froissement de la laine quand on leve / baisse la capuche ;
-- Les pas gardent le bruit normal du jeu et l'aura est silencieuse (aucun son de bottes ni de braises).
-- ---------------------------------------------------------------------------
local SND_HOOD_UP = "ledoux/capuche_up.wav"
local SND_HOOD_DOWN = "ledoux/capuche_down.wav"
local ALL_SOUNDS = { SND_HOOD_UP, SND_HOOD_DOWN }
for _, s in ipairs(ALL_SOUNDS) do
    util.PrecacheSound(s)
end

if SERVER then
    util.PrecacheModel(ACCESSORIES)
    util.PrecacheModel(ACCESSORIES_F)

    -- Capuche levee / baissee : chaque joueur ne change que SA propre capuche.
    -- L'etat est une simple variable reseau de l'entite (NWBool), visible par tous.
    local nextToggle = {}
    function LedouxFamille.ToggleHood(ply)
        if not IsValid(ply) or not ply:IsPlayer() or not isLedoux(ply) then return end
        local now = CurTime()
        if (nextToggle[ply] or 0) > now then return end -- anti-spam
        nextToggle[ply] = now + 0.6
        local down = not ply:GetNWBool(HOOD_NW, false)
        ply:SetNWBool(HOOD_NW, down)
        ply:EmitSound(down and SND_HOOD_DOWN or SND_HOOD_UP, 62, math.random(96, 104), 0.7)
    end

    concommand.Add("ledoux_capuche", function(ply)
        LedouxFamille.ToggleHood(ply)
    end, nil, "Famille Ledoux : lever / baisser sa capuche")

    hook.Add("PlayerSay", "LedouxFamille.HoodChat", safe("HoodChat", function(ply, text)
        local t = string.lower(string.Trim(text or ""))
        if t == "!capuche" or t == "/capuche" then
            LedouxFamille.ToggleHood(ply)
            return ""
        end
    end))

    hook.Add("PlayerDisconnected", "LedouxFamille.HoodCleanup", function(ply)
        nextToggle[ply] = nil
    end)

    -- Reverence : "!reverence" (ou /reverence) dans le chat, ou "ledoux_reverence" en console. Le
    -- joueur Ledoux fait la reverence de Garry's Mod (environ 4 s). Seule l'heure du debut est
    -- envoyee (variable reseau de son entite) ; chaque ecran joue le geste. Rien d'autre ne change.
    -- Pas de reverence assis dans un vehicule.
    local nextBow = {}
    function LedouxFamille.Reverence(ply)
        if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or not isLedoux(ply) then return end
        if ply:InVehicle() then return end
        local now = CurTime()
        if (nextBow[ply] or 0) > now then return end -- anti-spam : une reverence a la fois
        nextBow[ply] = now + REVERENCE_TIME + 0.5
        ply:SetNWFloat(REVERENCE_NW, now)
    end

    concommand.Add("ledoux_reverence", function(ply)
        LedouxFamille.Reverence(ply)
    end, nil, "Famille Ledoux : faire la reverence (le salut de la famille)")

    hook.Add("PlayerSay", "LedouxFamille.ReverenceChat", safe("ReverenceChat", function(ply, text)
        local t = string.lower(string.Trim(text or ""))
        -- "\195\169" = e accent aigu (UTF-8) : la commande tapee avec les accents marche aussi
        if t == "!reverence" or t == "/reverence" or t == "!r\195\169v\195\169rence" or t == "/r\195\169v\195\169rence" then
            LedouxFamille.Reverence(ply)
            return ""
        end
    end))

    hook.Add("PlayerDisconnected", "LedouxFamille.ReverenceCleanup", function(ply)
        nextBow[ply] = nil
    end)

    -- Mains en vue 1re personne : un joueur Ledoux a toujours les mains Ledoux (manches du manteau,
    -- chevaliere, tatouage), meme si le gamemode ou un autre addon choisit les mains autrement.
    local function handsFor(ply)
        local set = isFemale(ply) and HANDS_F or HANDS
        return set[rankOf(ply)] or set.membre
    end

    local function applyHands(ent, model)
        ent:SetModel(model)
        ent:SetSkin(0)
        ent:SetBodyGroups("0000000")
    end

    hook.Add("PlayerSetHandsModel", "LedouxFamille.Hands", safe("PlayerSetHandsModel", function(ply, ent)
        if not IsValid(ent) or not isLedouxPlayer(ply) then return end
        applyHands(ent, handsFor(ply))
        return true
    end))

    -- filet de securite : si un autre addon remplace ensuite les mains d'un joueur Ledoux, ou si le
    -- joueur change de rang sans reapparaitre
    timer.Create("LedouxFamille.HandsCheck", 2, 0, safe("HandsCheck", function()
        for _, ply in ipairs(player.GetAll()) do
            if isLedouxPlayer(ply) and ply:Alive() then
                local hands = ply:GetHands()
                local want = handsFor(ply)
                if IsValid(hands) and string.lower(hands:GetModel() or "") ~= want then
                    applyHands(hands, want)
                end
            end
        end
    end))
    return
end

for _, m in ipairs(MODELS) do
    language.Add("playermodel_" .. m.key, m.name)
end

-- duree du geste de capuche, et moment (fraction) ou la capuche change d'etat : les mains sont dessus
local HOOD_ANIM_TIME = 1.0
local HOOD_SWITCH_AT = 0.47

local function hoodDown(ent)
    if not IsValid(ent) then return false end
    if ent.LedouxRagdollHoodDown ~= nil then return ent.LedouxRagdollHoodDown end
    local nw = ent.GetNWBool and ent:GetNWBool(HOOD_NW, false) or false
    -- pendant le geste, la capuche garde son ancien etat jusqu'a ce que les mains la saisissent
    local a = ent.LedouxHoodAnim
    if a and a.to == nw and CurTime() - a.start < HOOD_ANIM_TIME * HOOD_SWITCH_AT then
        return a.from
    end
    return nw
end

-- ---------------------------------------------------------------------------
-- Geste de capuche : quand un Ledoux leve ou baisse sa capuche, ses deux mains montent la saisir
-- et la tirent (vers l'avant pour la lever, vers l'arriere pour la baisser), puis les bras
-- reviennent. Cote client, sur chaque ecran : les bras sont places par cinematique inverse
-- (2 os par bras) par-dessus l'animation en cours (rappel BuildBonePositions), seulement pendant
-- la seconde du geste. Rien n'est envoye au serveur.
-- ---------------------------------------------------------------------------
local ARMS = {
    { up = "ValveBiped.Bip01_L_UpperArm", fore = "ValveBiped.Bip01_L_Forearm", hand = "ValveBiped.Bip01_L_Hand", out = -1 },
    { up = "ValveBiped.Bip01_R_UpperArm", fore = "ValveBiped.Bip01_R_Forearm", hand = "ValveBiped.Bip01_R_Hand", out = 1 },
}
local HEAD_BONE = "ValveBiped.Bip01_Head1"

local function smoothstep(e0, e1, x)
    local t = math.Clamp((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)
end

-- every bone below `bone` (cached per model)
local descCache = {}
local function descendants(ent, bone)
    local key = (ent:GetModel() or "") .. "#" .. bone
    local list = descCache[key]
    if list then return list end
    list = {}
    local stack = { bone }
    while #stack > 0 do
        local b = table.remove(stack)
        for _, c in ipairs(ent:GetChildBones(b) or {}) do
            list[#list + 1] = c
            stack[#stack + 1] = c
        end
    end
    descCache[key] = list
    return list
end

-- turn `bone` (and everything below it) so that its length axis points along `dir`;
-- w = 0..1 blends from the animated pose to the full turn
local function turnBone(ent, bone, dir, w)
    local m = ent:GetBoneMatrix(bone)
    if not m then return end
    local pivot = m:GetTranslation()
    local old = m:GetForward()
    dir = dir:GetNormalized()
    local axis = old:Cross(dir)
    local s = axis:Length()
    if s < 1e-4 then return end
    axis:Mul(1 / s)
    local deg = math.deg(math.atan2(s, old:Dot(dir))) * w
    local rot = Angle(0, 0, 0)
    rot:RotateAroundAxis(axis, deg)
    local function apply(b)
        local mb = ent:GetBoneMatrix(b)
        if not mb then return end
        local p = mb:GetTranslation() - pivot
        p:Rotate(rot)
        local a = mb:GetAngles()
        a:RotateAroundAxis(axis, deg)
        mb:SetTranslation(pivot + p)
        mb:SetAngles(a)
        ent:SetBoneMatrix(b, mb)
    end
    apply(bone)
    for _, c in ipairs(descendants(ent, bone)) do
        apply(c)
    end
end

-- quadratic curve through the three hood points (start -> crown -> end)
local function curve(p0, p1, p2, t)
    local u = 1 - t
    return p0 * (u * u) + p1 * (2 * u * t) + p2 * (t * t)
end

local function hoodGestureBones(ent)
    local a = ent.LedouxHoodAnim
    if not a then return end
    local f = (CurTime() - a.start) / HOOD_ANIM_TIME
    if f >= 1 or f < 0 then
        ent.LedouxHoodAnim = nil
        return
    end
    -- reach (0 -> 0.3), pull the hood along its path (0.3 -> 0.62), let go and come back (0.62 -> 1)
    local w = smoothstep(0, 0.3, f) * (1 - smoothstep(0.66, 1, f))
    local p = smoothstep(0.3, 0.62, f)
    local hb = ent:LookupBone(HEAD_BONE)
    local hm = hb and ent:GetBoneMatrix(hb)
    if not hm or w <= 0 then return end
    local yaw = ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y
    local fwd = Angle(0, yaw, 0):Forward()
    local right = Angle(0, yaw, 0):Right()
    local up = Vector(0, 0, 1)
    local head = hm:GetTranslation() + up * 3.2 + fwd * 0.8
    for _, arm in ipairs(ARMS) do
        local ub, fb = ent:LookupBone(arm.up), ent:LookupBone(arm.fore)
        local mu = ub and ent:GetBoneMatrix(ub)
        local mf = fb and ent:GetBoneMatrix(fb)
        local hb2 = ent:LookupBone(arm.hand)
        local mh = hb2 and ent:GetBoneMatrix(hb2)
        if mu and mf and mh then
            local side = right * arm.out
            local front = head + fwd * 3.0 + up * 2.2 + side * 4.3   -- edge of the hood at the temple
            local crown = head + up * 5.8 - fwd * 0.6 + side * 3.5   -- over the top of the head
            local back = head - fwd * 4.4 - up * 2.6 + side * 4.0    -- hood lying on the nape
            local target = a.to and curve(front, crown, back, p) or curve(back, crown, front, p)
            -- 2-bone inverse kinematics, elbow out to the side and a little forward
            local S = mu:GetTranslation()
            local la = S:Distance(mf:GetTranslation())
            local lb = mf:GetTranslation():Distance(mh:GetTranslation())
            local toT = target - S
            local d = math.Clamp(toT:Length(), math.abs(la - lb) + 0.05, la + lb - 0.05)
            local dir = toT:GetNormalized()
            local cosA = math.Clamp((la * la + d * d - lb * lb) / (2 * la * d), -1, 1)
            local sinA = math.sqrt(math.max(0, 1 - cosA * cosA))
            local pole = side * 0.9 + fwd * 0.45 - up * 0.8
            local perp = pole - dir * pole:Dot(dir)
            perp:Normalize()
            local elbow = S + dir * (la * cosA) + perp * (la * sinA)
            turnBone(ent, ub, elbow - S, w)
            local mf2 = ent:GetBoneMatrix(fb)
            if mf2 then
                turnBone(ent, fb, (S + dir * d) - mf2:GetTranslation(), w)
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Reverence (!reverence) : l'animation de reverence de Garry's Mod (celle de "act bow"), jouee en
-- couche par-dessus l'animation en cours : elle marche quelle que soit l'arme en main. Chaque ecran
-- la joue quand le serveur annonce une reverence ; la pose d'attente est suspendue pendant ce temps.
-- ---------------------------------------------------------------------------
-- couche "custom", comme les animations "act" (la couche VCD sert au geste "tape dans le chat", qui
-- l'ecraserait juste apres avoir tape !reverence) ; la pose d'attente utilise la meme couche et est
-- arretee au debut de la reverence
local BOW_SLOT = GESTURE_SLOT_CUSTOM

local function ensureGestureCallback(ent)
    if ent.LedouxGestureCB then return end
    ent.LedouxGestureCB = ent:AddCallback("BuildBonePositions", function(e)
        if e.LedouxHoodAnim then
            local ok, err = pcall(hoodGestureBones, e)
            if not ok then
                e.LedouxHoodAnim = nil
                ErrorNoHalt("[Famille Ledoux] geste de capuche : " .. tostring(err) .. "\n")
            end
        end
    end)
end

-- start the gesture when a player's hood state changes (seen on this screen)
hook.Add("Think", "LedouxFamille.HoodGesture", safe("HoodGesture", function()
    for _, ply in ipairs(player.GetAll()) do
        if isLedouxPlayer(ply) then
            local nw = ply:GetNWBool(HOOD_NW, false)
            if ply.LedouxHoodSeen == nil then
                ply.LedouxHoodSeen = nw
            elseif ply.LedouxHoodSeen ~= nw then
                ply.LedouxHoodSeen = nw
                if ply:Alive() and not ply:IsDormant() then
                    ply.LedouxHoodAnim = { start = CurTime(), from = not nw, to = nw }
                    ensureGestureCallback(ply)
                end
            end
            -- reverence demandee (heure de debut envoyee par le serveur)
            local bow = ply:GetNWFloat(REVERENCE_NW, 0)
            if bow > 0 and bow ~= ply.LedouxReverenceSeen then
                ply.LedouxReverenceSeen = bow
                if CurTime() - bow < REVERENCE_TIME and ply:Alive() and not ply:IsDormant() then
                    ply.LedouxBowUntil = CurTime() + REVERENCE_TIME
                    -- the idle pose shares this layer: hand it over without resetting the bow
                    ply.LedouxPoseOn = false
                    ply.LedouxPoseWeight = 0
                    ply.LedouxIdleSince = nil
                    ply:AnimRestartGesture(BOW_SLOT, ACT_GMOD_GESTURE_BOW, true)
                    ply:AnimSetGestureWeight(BOW_SLOT, 1)
                end
            end
        end
    end
end))

-- ---------------------------------------------------------------------------
-- Pose d'attente (une seule) : seulement quand le personnage tient les cles DarkRP ou l'inventaire
-- (pocket), ou n'a aucune arme, et reste immobile 3 secondes : il prend la pose penchee en avant,
-- menacante, et la garde jusqu'a ce qu'il bouge ou sorte autre chose.
-- Elle est jouee comme les animations "act" de Garry's Mod (couche d'animation par-dessus le
-- personnage), donc elle marche aussi avec les addons qui modifient les animations du joueur.
-- ---------------------------------------------------------------------------
local IDLE_POSE = "idle_all_angry"
local IDLE_DELAY = 3
local POSE_SLOT = GESTURE_SLOT_CUSTOM
-- cles et inventaire DarkRP (et "aucune arme") se tiennent avec le hold type "normal"
local EMPTY_HANDS = { normal = true }

local function holdTypeOf(ply)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or not isfunction(wep.GetHoldType) then
        return "normal"
    end
    local hold = wep:GetHoldType()
    return isstring(hold) and hold or "normal"
end

local function canPose(ply)
    if not ply:Alive() or ply:InVehicle() or not ply:IsOnGround() then return false end
    if ply:GetMoveType() ~= MOVETYPE_WALK then return false end -- noclip, echelle, etc.
    if ply:Crouching() or ply:WaterLevel() > 1 then return false end
    if ply:IsPlayingTaunt() then return false end
    if (ply.LedouxBowUntil or 0) > CurTime() then return false end -- pendant la reverence
    if ply:GetVelocity():Length2DSqr() > 30 then return false end
    return EMPTY_HANDS[holdTypeOf(ply)] == true
end

local function stopPose(ply)
    if ply.LedouxPoseOn then
        ply:AnimResetGestureSlot(POSE_SLOT)
    end
    ply.LedouxPoseOn = false
    ply.LedouxPoseWeight = 0
end

hook.Add("Think", "LedouxFamille.IdlePose", safe("IdlePose", function()
    local now = CurTime()
    local ft = FrameTime()
    for _, ply in ipairs(player.GetAll()) do
        if isLedouxPlayer(ply) and not ply:IsDormant() and canPose(ply) then
            ply.LedouxIdleSince = ply.LedouxIdleSince or now
            if now - ply.LedouxIdleSince >= IDLE_DELAY then
                local seq = ply:LookupSequence(IDLE_POSE)
                if seq and seq > 0 then
                    if not ply.LedouxPoseOn then
                        ply:AddVCDSequenceToGestureSlot(POSE_SLOT, seq, 0, false)
                        ply.LedouxPoseOn = true
                        ply.LedouxPoseWeight = 0
                    end
                    -- fade in, then keep it at full weight
                    ply.LedouxPoseWeight = math.min(1, (ply.LedouxPoseWeight or 0) + ft * 2.5)
                    ply:AnimSetGestureWeight(POSE_SLOT, ply.LedouxPoseWeight)
                end
            end
        else
            ply.LedouxIdleSince = nil
            if ply.LedouxPoseOn then
                stopPose(ply)
            end
        end
    end
end))

-- ---------------------------------------------------------------------------
-- Accessoires : un modele par entite (joueur ou ragdoll), colle os par os (bonemerge).
-- Skin 0 = Membre (sobre), 1 = Chef (or), 2 = Sous-Chef ; bodygroup "capuche" : 0 levee, 1 baissee ;
-- bodygroup "ornements" : 0 chaine de poitrine + aiguillette (Chef), 1 chaine (Sous-Chef), 2 rien (Membres).
-- Le bas du manteau flotte en marchant : le modele d'accessoires a une animation "ldx_flow"
-- (0 = au repos, 1 = arriere du manteau souleve) que l'on regle selon la vitesse du joueur, pour que
-- les jambes ne passent pas a travers quand on regarde le personnage de dos.
-- ---------------------------------------------------------------------------
local attached = {}
local FLOW_SPEED = 320 -- vitesse (unites/s) a laquelle le manteau flotte au maximum
-- skin of the accessories model and "ornements" bodygroup for each rank
local RANK_SKIN = { membre = 0, chef = 1, souschef = 2 }
local RANK_ORNAMENTS = { chef = 0, souschef = 1, membre = 2 } -- chain+aiguillette / chain / none

local function accessoriesFor(ent)
    local want = isFemale(ent) and ACCESSORIES_F or ACCESSORIES
    local acc = attached[ent]
    if IsValid(acc) then
        if acc.LedouxAccModel == want then
            return acc
        end
        acc:Remove() -- the player switched between the men's and women's models
    end
    acc = ClientsideModel(want, RENDERGROUP_OPAQUE)
    if not IsValid(acc) then
        return nil
    end
    acc.LedouxAccModel = want
    acc:SetNoDraw(true)
    acc:SetParent(ent)
    acc:AddEffects(EF_BONEMERGE)
    acc.LedouxHoodGroup = acc:FindBodygroupByName("capuche")
    acc.LedouxOrnGroup = acc:FindBodygroupByName("ornements")
    acc.LedouxFlowParam = acc:LookupPoseParameter("ldx_flow")
    acc.LedouxFlow = 0
    attached[ent] = acc
    return acc
end

local function updateCoat(ent, acc)
    if not acc.LedouxFlowParam or acc.LedouxFlowParam < 0 then return end
    local speed = (ent:IsPlayer() and ent:IsOnGround()) and ent:GetVelocity():Length2D() or 0
    if ent:IsPlayer() and not ent:IsOnGround() then
        speed = ent:GetVelocity():Length() * 0.6 -- jumping / falling: the coat lifts too
    end
    local target = math.Clamp(speed / FLOW_SPEED, 0, 1) ^ 0.7
    if speed > 30 then
        target = math.Clamp(target + math.sin(CurTime() * 7.5) * 0.06, 0, 1) -- the cloth ripples
    end
    acc.LedouxFlow = Lerp(math.min(1, FrameTime() * 6), acc.LedouxFlow, target)
    acc:SetPoseParameter("ldx_flow", acc.LedouxFlow)
    acc:InvalidateBoneCache()
end

local FACE_OPEN = "models/ledx/mk/mike_facemap_open"
local FACE_OPEN_F = "models/ledx/fk/joey_facemap_open"

-- visage decouvert quand la capuche est baissee (sinon le visage reste dans l'ombre)
local function updateFace(ent)
    local model = ent:GetModel()
    local want = (isLedoux(ent) and hoodDown(ent)) and (isFemale(ent) and FACE_OPEN_F or FACE_OPEN) or ""
    if ent.LedouxFaceModel == model and ent.LedouxFaceSub == want then return end
    if ent.LedouxFaceModel ~= model then
        -- the player changed model: undo our face material on the old one first
        if ent.LedouxFaceIdx and ent.LedouxFaceSub ~= "" then
            ent:SetSubMaterial(ent.LedouxFaceIdx, "")
        end
        ent.LedouxFaceIdx = nil
        if isLedoux(ent) then
            for i, mat in ipairs(ent:GetMaterials() or {}) do
                if string.find(mat, "mike_facemap", 1, true) or string.find(mat, "joey_facemap", 1, true) then
                    ent.LedouxFaceIdx = i - 1
                    break
                end
            end
        end
        ent.LedouxFaceModel = model
        ent.LedouxFaceSub = ""
    end
    if ent.LedouxFaceIdx and ent.LedouxFaceSub ~= want then
        ent:SetSubMaterial(ent.LedouxFaceIdx, want)
    end
    ent.LedouxFaceSub = want
end

local drawingAccessories = false

local function drawAccessories(ent)
    if drawingAccessories then
        return -- already drawing (re-entrant call from another addon): do nothing
    end
    local rank = rankOf(ent)
    if not rank then
        return
    end
    local acc = accessoriesFor(ent)
    if not IsValid(acc) then
        return
    end
    if acc:GetParent() ~= ent then
        acc:SetParent(ent)
        acc:AddEffects(EF_BONEMERGE)
    end
    local skin = RANK_SKIN[rank] or 0
    if acc:GetSkin() ~= skin then
        acc:SetSkin(skin)
    end
    local group = acc.LedouxHoodGroup
    if group and group >= 0 then
        local want = hoodDown(ent) and 1 or 0
        if acc:GetBodygroup(group) ~= want then
            acc:SetBodygroup(group, want)
        end
    end
    -- chest chain and gold aiguillette: only the Chef wears them
    local orn = acc.LedouxOrnGroup
    if orn and orn >= 0 then
        local want = RANK_ORNAMENTS[rank] or 2
        if acc:GetBodygroup(orn) ~= want then
            acc:SetBodygroup(orn, want)
        end
    end
    updateCoat(ent, acc)
    -- Some server addons re-run the PostPlayerDraw hook while another model attached to the
    -- player is being drawn: without this lock, drawing the accessories would call this
    -- function again and again (infinite loop). The lock is always released, even on error.
    drawingAccessories = true
    local ok, err = pcall(acc.DrawModel, acc)
    drawingAccessories = false
    if not ok then
        error(err, 0)
    end
end

-- Avant de dessiner le joueur : visage decouvert ou dans l'ombre selon la capuche.
hook.Add("PrePlayerDraw", "LedouxFamille.Face", safe("PrePlayerDraw", function(ply)
    if IsValid(ply) and (isLedoux(ply) or ply.LedouxFaceModel ~= nil) then
        updateFace(ply)
    end
end))

-- Dessine avec le joueur : cache en vue 1re personne, visible pour les autres et en 3e personne.
-- Certains addons (miroirs, apercus, HUD 3D...) appellent ce hook avec une entite qui n'est pas
-- un joueur : on ne lui demande donc "vivant ?" que si c'est vraiment un joueur.
hook.Add("PostPlayerDraw", "LedouxFamille.Accessories", safe("PostPlayerDraw", function(ply)
    if not IsValid(ply) then return end
    if ply:IsPlayer() and not ply:Alive() then return end
    drawAccessories(ply)
end))

-- Le ragdoll de mort garde le manteau, la capuche (dans le meme etat) et le rang.
-- Avec les effets actives, quelques secondes apres la mort le corps noircit puis part en cendres
-- (LedouxAshAt est pose plus bas, dans la partie effets).
local ASH_TIME = 2.5
local function ashFade(ent)
    if not ent.LedouxAshAt then return 0 end
    return math.Clamp((CurTime() - ent.LedouxAshAt) / ASH_TIME, 0, 1)
end
local drawRagdoll = safe("RagdollRender", function(self)
    updateFace(self)
    local t = ashFade(self)
    if t >= 1 then return end
    if t <= 0 then
        self:DrawModel()
        drawAccessories(self)
        return
    end
    -- it blackens first, then fades away
    local k = 1 - 0.85 * math.min(1, t * 2)
    render.SetColorModulation(k, k * 0.9, k * 0.85)
    render.SetBlend(1 - t)
    local ok, err = pcall(function()
        self:DrawModel()
        drawAccessories(self)
    end)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    if not ok then
        error(err, 0)
    end
end)
hook.Add("CreateClientsideRagdoll", "LedouxFamille.Accessories", safe("CreateClientsideRagdoll", function(owner, ragdoll)
    if not isLedoux(ragdoll) then
        return
    end
    ragdoll.LedouxRagdollHoodDown = IsValid(owner) and owner.GetNWBool and owner:GetNWBool(HOOD_NW, false) or false
    ragdoll.LedouxRagdoll = true
    ragdoll.RenderOverride = drawRagdoll
end))

-- (KAVEN, 08/11/2026, repris le 17/11/2026) le remplacement de Entity.DrawModel pour les apercus est retire de
-- notre copie : il passait par chaque entite dessinee du jeu, a chaque image, pour tous les joueurs.

hook.Add("EntityRemoved", "LedouxFamille.Accessories", safe("EntityRemoved", function(ent)
    local acc = attached[ent]
    if IsValid(acc) then
        acc:Remove()
    end
    attached[ent] = nil
end))

-- ---------------------------------------------------------------------------
-- Effets : yeux qui brillent (rouge sang : Membres, argent : Sous-Chef, ambre-or : Chef), brume sombre
-- et braises aux pieds. Seulement a portee de vue, pour les 8 Ledoux les plus proches au maximum
-- (performances), et desactivables par chaque joueur : ledoux_effets 0
-- ---------------------------------------------------------------------------
local cvEffects = CreateClientConVar("ledoux_effets", "1", true, false,
    "Famille Ledoux : yeux lumineux, brume et braises (1 = oui, 0 = non)", 0, 1)

local EFFECT_RANGE = 1600 * 1600
local MAX_WITH_EFFECTS = 8
local GLOW = Material("sprites/light_glow02_add")
-- position of each eye in the head bone (measured on the model), slightly in front of the eyeball
local EYES = { Vector(3.24, -4.15, -1.14), Vector(3.30, -4.15, 1.41) }
local EYES_F = { Vector(2.65, -4.77, -1.21), Vector(2.64, -4.77, 1.28) } -- version femme
local EYE_COLOR = {
    membre = { glow = Color(255, 18, 8, 220), core = Color(255, 120, 90, 255) },
    -- Chef: molten gold, with a thin horizontal flare across each eye
    chef = { glow = Color(255, 160, 30, 230), core = Color(255, 240, 180, 255), streak = Color(255, 190, 70, 150) },
    souschef = { glow = Color(190, 210, 255, 200), core = Color(240, 245, 255, 255) },
}
local SMOKE = {}
for i = 1, 9 do
    SMOKE[i] = "particle/smokesprites_000" .. i
end

-- the nearest Ledoux players that get effects (refreshed twice a second)
local withEffects, nextScan = {}, 0
local function refreshEffectList()
    if RealTime() < nextScan then return end
    nextScan = RealTime() + 0.5
    local eye = EyePos()
    local found = {}
    for _, ply in ipairs(player.GetAll()) do
        if isLedouxPlayer(ply) and ply:Alive() and not ply:IsDormant() then
            local d = ply:GetPos():DistToSqr(eye)
            if d < EFFECT_RANGE then
                found[#found + 1] = { ply = ply, d = d }
            end
        end
    end
    table.sort(found, function(x, y) return x.d < y.d end)
    withEffects = {}
    for i = 1, math.min(#found, MAX_WITH_EFFECTS) do
        withEffects[found[i].ply] = true
    end
end

local function shouldShowEffects(ply)
    if not cvEffects:GetBool() or not withEffects[ply] then return false end
    if not IsValid(ply) or not ply:Alive() or ply:GetNoDraw() then return false end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return false end
    return true
end

hook.Add("PostDrawTranslucentRenderables", "LedouxFamille.EyeGlow", safe("EyeGlow", function(depth, skybox, skybox3d)
    if depth or skybox or skybox3d then return end
    if not cvEffects:GetBool() then return end
    local pulse = 0.85 + 0.15 * math.sin(RealTime() * 2.4)
    for ply in pairs(withEffects) do
        if shouldShowEffects(ply) then
            local bone = ply:LookupBone("ValveBiped.Bip01_Head1")
            local m = bone and ply:GetBoneMatrix(bone)
            if m then
                local hpos, hang = m:GetTranslation(), m:GetAngles()
                local col = EYE_COLOR[rankOf(ply)] or EYE_COLOR.membre
                -- hood down: the face is lit, so the glow is smaller
                local size = (hoodDown(ply) and 2.0 or 3.2) * pulse
                render.SetMaterial(GLOW)
                for _, eye in ipairs(isFemale(ply) and EYES_F or EYES) do
                    local p = LocalToWorld(eye, angle_zero, hpos, hang)
                    render.DrawSprite(p, size, size, col.glow)
                    render.DrawSprite(p, 1.1, 1.1, col.core)
                    if col.streak then
                        render.DrawSprite(p, size * 2.4, size * 0.22, col.streak)
                    end
                end
            end
        end
    end
end))

-- l'aura (capuche baissee) est silencieuse : plus de crepitements de braises, seulement les effets visuels

local emitter
local nextPuff = {}

hook.Add("Think", "LedouxFamille.Aura", safe("Aura", function()
    if not cvEffects:GetBool() then return end
    refreshEffectList()
    local now = CurTime()
    for ply in pairs(withEffects) do
        if shouldShowEffects(ply) and (nextPuff[ply] or 0) <= now then
            nextPuff[ply] = now + 0.14
            if not emitter or not emitter:IsValid() then
                emitter = ParticleEmitter(ply:GetPos(), false)
            end
            if emitter then
                local feet = ply:GetPos()
                emitter:SetPos(feet)
                -- low dark mist rolling around the feet
                local ang = math.Rand(0, math.pi * 2)
                local off = Vector(math.cos(ang), math.sin(ang), 0) * math.Rand(4, 14)
                local p = emitter:Add(SMOKE[math.random(#SMOKE)], feet + off + Vector(0, 0, 2))
                if p then
                    p:SetVelocity(off * 0.6 + Vector(0, 0, math.Rand(2, 6)))
                    p:SetDieTime(math.Rand(1.6, 2.6))
                    p:SetStartAlpha(70)
                    p:SetEndAlpha(0)
                    p:SetStartSize(math.Rand(5, 8))
                    p:SetEndSize(math.Rand(16, 24))
                    p:SetRoll(math.Rand(0, 360))
                    p:SetRollDelta(math.Rand(-0.6, 0.6))
                    p:SetColor(22, 4, 6)
                    p:SetAirResistance(40)
                    p:SetLighting(false)
                end
                -- a few embers rising from the hem of the coat (gold ones for the Chef)
                if math.random() < 0.35 then
                    local e = emitter:Add("sprites/light_glow02_add", feet + off * 0.8 + Vector(0, 0, math.Rand(8, 22)))
                    if e then
                        e:SetVelocity(Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(10, 22)))
                        e:SetDieTime(math.Rand(1.2, 2.0))
                        e:SetStartAlpha(255)
                        e:SetEndAlpha(0)
                        e:SetStartSize(math.Rand(0.8, 1.4))
                        e:SetEndSize(0)
                        local rk = rankOf(ply)
                        if rk == "chef" then
                            e:SetColor(255, math.random(140, 190), 40)
                        elseif rk == "souschef" then
                            e:SetColor(255, math.random(90, 130), 30)
                        else
                            e:SetColor(255, math.random(30, 70), 20)
                        end
                        e:SetGravity(Vector(0, 0, 6))
                        e:SetAirResistance(20)
                    end
                end
                -- hood down: thin wisps of smoke rising from the burnt skull
                if hoodDown(ply) and math.random() < 0.5 then
                    local bone = ply:LookupBone("ValveBiped.Bip01_Head1")
                    local hp = bone and ply:GetBonePosition(bone)
                    if hp then
                        local w = emitter:Add(SMOKE[math.random(#SMOKE)], hp + VectorRand() * 2.2 + Vector(0, 0, 5))
                        if w then
                            w:SetVelocity(Vector(math.Rand(-2, 2), math.Rand(-2, 2), math.Rand(8, 14)))
                            w:SetDieTime(math.Rand(1.4, 2.2))
                            w:SetStartAlpha(45)
                            w:SetEndAlpha(0)
                            w:SetStartSize(math.Rand(1.2, 2.0))
                            w:SetEndSize(math.Rand(6, 9))
                            w:SetRoll(math.Rand(0, 360))
                            w:SetRollDelta(math.Rand(-0.8, 0.8))
                            local g = math.random(45, 60)
                            w:SetColor(g, g - 4, g - 6)
                            w:SetAirResistance(30)
                            w:SetLighting(false)
                        end
                    end
                end
            end
        end
    end
end))

-- Braises : les fissures de la peau brulee rougeoient (self-illumination des materiaux du visage
-- decouvert et des mains en vue 1re personne) avec une lente pulsation.
local EMBER_MATS = {}
local EMBER_PATHS = {
    "models/ledx/mk/mike_facemap_open",
    "models/ledx/fk/joey_facemap_open",
    "models/ledx/mkarms/c_arms_citizen_hands",
    "models/ledx/mcarms/c_arms_citizen_hands",
    "models/ledx/msarms/c_arms_citizen_hands",
    "models/ledx/fkarms/c_arms_citizen_hands",
    "models/ledx/fsarms/c_arms_citizen_hands",
    "models/ledx/fcarms/c_arms_citizen_hands",
}
for _, path in ipairs(EMBER_PATHS) do
    local mat = Material(path)
    if mat and not mat:IsError() then
        EMBER_MATS[#EMBER_MATS + 1] = mat
    end
end
local EMBER_BASE = Vector(1.0, 0.42, 0.08)
local nextEmber = 0
hook.Add("Think", "LedouxFamille.Embers", safe("Embers", function()
    local now = RealTime()
    if now < nextEmber then return end
    nextEmber = now + 0.05
    local k = 0.8
    if cvEffects:GetBool() then
        k = 0.65 + 0.35 * math.sin(now * 1.8) + 0.1 * math.sin(now * 5.3)
    end
    local v = EMBER_BASE * k
    for _, mat in ipairs(EMBER_MATS) do
        mat:SetVector("$selfillumtint", v)
    end
end))

-- Mort : 3 secondes apres, le corps noircit et part en cendres et en braises (2,5 s), puis disparait.
local ASH_DELAY = 3.0
local ashing = {}
local ashEmitter
local nextAsh = 0
hook.Add("CreateClientsideRagdoll", "LedouxFamille.Ash", safe("AshStart", function(owner, ragdoll)
    if not cvEffects:GetBool() or not IsValid(ragdoll) or not isLedoux(ragdoll) then return end
    if ragdoll:GetPos():DistToSqr(EyePos()) > EFFECT_RANGE then return end
    ragdoll.LedouxAshAt = CurTime() + ASH_DELAY
    ashing[ragdoll] = true
end))
hook.Add("Think", "LedouxFamille.Ash", safe("Ash", function()
    if next(ashing) == nil then return end
    local now = CurTime()
    local emit = now >= nextAsh
    if emit then
        nextAsh = now + 0.04
    end
    for rag in pairs(ashing) do
        if not IsValid(rag) then
            ashing[rag] = nil
        else
            local t = (now - rag.LedouxAshAt) / ASH_TIME
            if t >= 1 then
                rag:SetNoDraw(true)
                ashing[rag] = nil
            elseif t >= 0 and emit then
                if not ashEmitter or not ashEmitter:IsValid() then
                    ashEmitter = ParticleEmitter(rag:GetPos(), false)
                end
                local count = rag:GetBoneCount() or 0
                if ashEmitter and count > 0 then
                    for _ = 1, 3 do
                        local pos = rag:GetBonePosition(math.random(0, count - 1))
                        if pos then
                            pos = pos + VectorRand() * 3
                            -- glowing ember
                            local e = ashEmitter:Add("sprites/light_glow02_add", pos)
                            if e then
                                e:SetVelocity(VectorRand() * 6 + Vector(0, 0, math.Rand(14, 30)))
                                e:SetDieTime(math.Rand(0.8, 1.6))
                                e:SetStartAlpha(255)
                                e:SetEndAlpha(0)
                                e:SetStartSize(math.Rand(0.8, 1.6))
                                e:SetEndSize(0)
                                e:SetColor(255, math.random(70, 140), 20)
                                e:SetGravity(Vector(0, 0, 10))
                                e:SetAirResistance(25)
                            end
                            -- grey ash flake drifting up and away
                            local a = ashEmitter:Add(SMOKE[math.random(#SMOKE)], pos)
                            if a then
                                a:SetVelocity(VectorRand() * 8 + Vector(0, 0, math.Rand(6, 16)))
                                a:SetDieTime(math.Rand(1.2, 2.4))
                                a:SetStartAlpha(110)
                                a:SetEndAlpha(0)
                                a:SetStartSize(math.Rand(1.5, 3))
                                a:SetEndSize(math.Rand(8, 14))
                                a:SetRoll(math.Rand(0, 360))
                                a:SetRollDelta(math.Rand(-1, 1))
                                local g = math.random(30, 55)
                                a:SetColor(g, g - 3, g - 5)
                                a:SetAirResistance(35)
                                a:SetLighting(false)
                            end
                        end
                    end
                end
            end
        end
    end
end))

hook.Add("EntityRemoved", "LedouxFamille.AuraCleanup", function(ent)
    nextPuff[ent] = nil
    withEffects[ent] = nil
end)

