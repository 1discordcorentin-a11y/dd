-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/cl_ark_toshi_fx.lua
-- ───────────────────────────────────────────────────────────────
-- Auto-attaques : particules (client)
--
-- VFX PCF (C.VFX_PCF) : le serveur envoie un système PCF de l'addon
-- (particles/ark_toshi_fx_*.pcf), sa pose au lancement et, s'il suit un
-- porteur, son décalage local. Le point de contrôle 0 est recollé au porteur
-- à chaque image, l'émission arrêtée à échéance, le système suivi jusqu'à
-- extinction. Aucun dessin ici.
--
-- Particules du serveur (C.PARTICULES, si C.VFX_PCF = false ou repli d'un PCF
-- absent) : genre, position et direction du coup ; point de contrôle 1 devant
-- l'impact, arrêtées au bout de leur durée.
-- ───────────────────────────────────────────────────────────────

local C = Ark_Toshi.Config
local actifs = {}
local MAX, DISTANCE = 12, 1500
local CENTRE = 88 * C.ECHELLE        -- hauteur du centre du porteur

local function Jouer(p, pos, dir, sol)
    if #actifs >= MAX then return end
    local ok, fx = pcall(CreateParticleSystemNoEntity, Ark_Toshi.Particule(p[1]), pos, sol and Angle(0, 0, 0) or dir:Angle())
    if not ok or not IsValid(fx) then return end
    fx:SetControlPoint(1, pos + dir * 35)
    actifs[#actifs + 1] = {fx = fx, fin = CurTime() + p[2]}
end

local function JouerGenre(g, pos, dir)
    if dir:LengthSqr() < 0.001 then dir = Vector(1, 0, 0) end
    dir:Normalize()
    if g.tous then
        for _, p in ipairs(g.tous) do Jouer(p, pos, dir, g.sol) end
    else
        Jouer(g.choix[math.random(#g.choix)], pos, dir, g.sol)
    end
end

local function Proche(pos)
    local vue = LocalPlayer()
    return IsValid(vue) and vue:EyePos():DistToSqr(pos) <= DISTANCE * DISTANCE
end

net.Receive("ark_toshi_fx", function()
    local genre, pos, dir = net.ReadString(), net.ReadVector(), net.ReadVector()
    local g = C.PARTICULES[genre]
    if g and Proche(pos) then JouerGenre(g, pos, dir) end
end)

-- Secousse de caméra : le serveur ne l'envoie qu'au joueur concerné ; elle
-- joue aussi en l'air (combos aériens)
net.Receive("ark_toshi_secousse", function()
    local amplitude, frequence, duree = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if frequence < 0 then
        -- échelle n (ScreenShake(n)) : tremblement de touche sur la caméra de combat, sinon repli GMod
        local K = Ark_Toshi.Combat
        if K and K.Secousse and K.VueActive and K.VueActive(ply) then return K.Secousse(amplitude) end
        return util.ScreenShake(ply:GetPos(), math.min(amplitude * 2, 12), 25, duree, 5000, true)
    end
    util.ScreenShake(ply:GetPos(), amplitude, frequence, duree, 5000, true)
end)

-- Sons (sv_ark_toshi.lua EmettreSon) -------------------------------------------------------------------------
-- Une ANCRE invisible par son (GMod coupe un 2e patch du même fichier sur la même entité : -78 dB), niveau Source 140
-- (gain constant de 64 à 4 000 u) et atténuation en VOLUME, reposée à chaque image d'après la vue rendue : 1 jusqu'à
-- 400 cm, puis 1 - (d - 400) / 3 600 cm, muet au-delà. Un patch terminé n'est plus touché (ChangeVolume le relancerait).
local ANCRE = "models/hunter/blocks/cube025x025x025.mdl"
local SON_MIN, SON_MAX = 400 * C.ECHELLE, 3600 * C.ECHELLE
local NIVEAU_PLAT = 140
local sons = {}
Ark_Toshi.SonsActifs = sons
local vue = {}
hook.Add("RenderScene", "Ark_Toshi_Vue", function(o) vue.o, vue.t = o, CurTime() end)

local function Auditeur()
    if ARK_NT and ARK_NT.VueRendue then return (ARK_NT.VueRendue()) end
    if vue.o and CurTime() - vue.t < 0.5 then return vue.o end
    local p = LocalPlayer()
    return IsValid(p) and p:EyePos() or Vector(0, 0, 0)
end

local function GainSon(pos)
    local d = pos:Distance(Auditeur())
    if d <= SON_MIN then return 1 end
    return math.Clamp(1 - (d - SON_MIN) / SON_MAX, 0, 1)
end

-- Chemin PRINCIPAL quand l'addon des natures (ARK_NT) est présent : le son est joué par son runtime SON (ARK_NT.CL_Son)
-- (gain de sortie 0,794, panoramique par ancres virtuelles, atténuation 400 / 3 600 cm depuis le PERSONNAGE local, son
-- attaché au porteur, fondu de coupure à 4 s, pas de ChangeVolume sur un patch fini). Les 7 sons STÉRÉO
-- (Dans_le_vent_1..4, taijutsu_impact_7 / 9, EM_Fire_IMPACT_Punch_02 : mono dans sound/ark_toshi/) sont joués par leurs
-- DEUX voies (sound/ark_toshi/voies/) (stéréo = 0,738 x fichier par canal contre 0,351 en mono : +6,5 dB). Repli
-- (runtime des natures absent) : ancre ci-dessous, en mono.
local STEREO = {Dans_le_vent_1 = true, Dans_le_vent_2 = true, Dans_le_vent_3 = true, Dans_le_vent_4 = true,
                taijutsu_impact_7 = true, taijutsu_impact_9 = true, EM_Fire_IMPACT_Punch_02 = true}
local GAIN_SORTIE = 0.794           -- gain de sortie d'un patch mono de face
local function SonNatures(ent, s, pitch, vol)
    if not (ARK_NT and ARK_NT.CL_Son and ARK_NT.Acteur_GMod and ARK_NT.Assets and ARK_NT.Assets.SONS) then return false end
    local nom = s:match("^ark_toshi/(.+)%.wav$")
    local acteur = nom and ARK_NT.Acteur_GMod(ent)
    if not acteur then return false end
    local A = ARK_NT.Assets
    local cle = "ark_toshi__" .. nom
    if not A.SONS[cle] then
        A.SONS[cle] = s
        A.SONS_VOIES = A.SONS_VOIES or {}
        if STEREO[nom] and file.Exists("sound/ark_toshi/voies/" .. nom .. "__vg.wav", "GAME") then
            A.SONS_VOIES[s] = {"ark_toshi/voies/" .. nom .. "__vg.wav", "ark_toshi/voies/" .. nom .. "__vd.wav"}
        end
    end
    local ok, err = pcall(ARK_NT.CL_Son, acteur, "arkaia-game::" .. cle, {nVolume = vol, nPitch = pitch / 100})
    if not ok then MsgN("[Ark_Toshi] son par le runtime des natures en échec : " .. tostring(err)) return false end
    return true
end

-- Retours 5 (7) (« un joueur entend encore mes coups après que j'ai arrêté de taper ») : le son partait à la RÉCEPTION
-- du message, le geste du même coup à l'heure du serveur (t0 de ark_toshi_anim, sh_ark_toshi_anim.lua). Quand la file
-- fiable d'un joueur prend du retard (monde, perte de paquets), le geste arrivé en retard saute sa partie passée, ou est
-- déjà fini ; le son, lui, rejouait en entier, et tous les sons en attente partaient d'un bloc : des coups entendus
-- alors que le frappeur était déjà au repos. Désormais : retard = heure locale - t0 du serveur ; au-delà de
-- SON_RETARD_MAX (0,3 s), le son est dépassé et ne joue pas. Rien n'est gardé ni rejoué plus tard.
local SON_RETARD_MAX = C.SON_RETARD_MAX or 0.3
Ark_Toshi.SonsEnRetard = Ark_Toshi.SonsEnRetard or 0        -- (diagnostic : sons jetés car arrivés trop tard)
net.Receive("ark_toshi_son", function()
    local ent, s, pitch, vol = net.ReadEntity(), net.ReadString(), net.ReadUInt(8), net.ReadFloat()
    local t0 = net.ReadDouble()
    if CurTime() - t0 > SON_RETARD_MAX then
        Ark_Toshi.SonsEnRetard = Ark_Toshi.SonsEnRetard + 1
        return
    end
    if not IsValid(ent) then return end
    if Ark_Toshi.Cache and ent:IsPlayer() and Ark_Toshi.Cache(ent) and ent:Alive() then return end     -- retours 3 : invisible, muet
    local pos = ent:WorldSpaceCenter()
    local g = GainSon(pos)
    hook.Run("Ark_Toshi_SonJoue", ent, s, pitch, vol, g)
    if SonNatures(ent, s, pitch, vol) then return end
    vol = vol * GAIN_SORTIE
    if g <= 0 then return end
    local a = ClientsideModel(ANCRE, RENDERGROUP_OTHER)
    if not IsValid(a) then return end
    a:SetNoDraw(true)
    a:SetPos(pos)
    local patch = CreateSound(a, s)
    if not patch then a:Remove() return end
    patch:SetSoundLevel(NIVEAU_PLAT)
    patch:PlayEx(vol * g, pitch)
    local duree = SoundDuration and SoundDuration(s) or 0
    sons[#sons + 1] = {ent = ent, ancre = a, patch = patch, vol = vol,
                       fin = CurTime() + math.min(math.max(duree, 0.1) * 100 / math.max(pitch, 1), 5) + 0.5}
end)

hook.Add("Think", "Ark_Toshi_Sons", function()
    local t = CurTime()
    for i = #sons, 1, -1 do
        local s = sons[i]
        if t > s.fin or not s.patch:IsPlaying() then
            s.patch:Stop()
            if IsValid(s.ancre) then s.ancre:Remove() end
            table.remove(sons, i)
        else
            if IsValid(s.ent) and IsValid(s.ancre) then s.ancre:SetPos(s.ent:WorldSpaceCenter()) end
            if IsValid(s.ancre) then s.patch:ChangeVolume(s.vol * GainSon(s.ancre:GetPos()), 0) end
        end
    end
end)

-- VFX PCF -----------------------------------------------------------------------

local effetsPcf = {}
Ark_Toshi.FxPcf = effetsPcf               -- (diagnostic : effets PCF en cours)
local TRAINE = 4                     -- s de suivi au plus après l'arrêt d'émission
local SUIT, SUIT_POS = 1, 2          -- 0 = posé dans le monde

local function Lacet(ent)
    return ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y
end

-- pose courante du point de contrôle 0 d'un effet qui suit son porteur
local function Pose(a)
    local o = a.suivi:GetPos()
    o.z = o.z + CENTRE
    if a.mode == SUIT then return LocalToWorld(a.lpos, a.lang, o, Angle(0, Lacet(a.suivi), 0)) end
    return o + a.lpos, a.wang
end

local function Orienter(fx, ang)
    fx:SetControlPointOrientation(0, ang:Forward(), ang:Right(), ang:Up())
end

-- PCF ou système absent chez ce client : particules du serveur à la place (ou
-- rien). Un impact regarde l'attaquant : le coup va dans l'autre sens.
local function Repli(repli, mode, wpos, wang)
    local g = repli ~= "" and C.PARTICULES[repli]
    if g then JouerGenre(g, wpos, mode == SUIT_POS and -wang:Forward() or wang:Forward()) end
end

net.Receive("ark_toshi_fxn", function()
    local systeme, repli, mode = net.ReadString(), net.ReadString(), net.ReadUInt(2)
    local suivi = net.ReadEntity()
    local lpos, lang = net.ReadVector(), net.ReadAngle()
    local wpos, wang = net.ReadVector(), net.ReadAngle()
    local duree = net.ReadFloat()
    if not Proche(wpos) then return end
    -- retours 3 : rien sur un joueur invisible (l'effet le trahirait), ni qui le suive
    if IsValid(suivi) and suivi:IsPlayer() and suivi:Alive() and Ark_Toshi.Cache and Ark_Toshi.Cache(suivi) then return end
    if not C.FX_PCF_DISPO[systeme] then return Repli(repli, mode, wpos, wang) end
    if #effetsPcf >= (C.FX_PCF_MAX or 24) then return end
    local a = {mode = mode, lpos = lpos, lang = lang, wang = wang}
    if mode ~= 0 and IsValid(suivi) then a.suivi = suivi end
    local pos, ang = wpos, wang
    if a.suivi then pos, ang = Pose(a) end
    local ok, fx = pcall(CreateParticleSystemNoEntity, systeme, pos, ang)
    if not ok or not IsValid(fx) then
        -- système refusé par le moteur : repli désormais, signalé une fois
        C.FX_PCF_DISPO[systeme] = nil
        MsgN("[Ark_Toshi] VFX : système " .. systeme .. " introuvable, repli sur les particules du serveur")
        return Repli(repli, mode, wpos, wang)
    end
    local t = CurTime()
    a.fx, a.fin, a.limite = fx, t + math.max(duree, 0), t + math.max(duree, 0) + TRAINE
    effetsPcf[#effetsPcf + 1] = a
end)

hook.Add("Think", "Ark_Toshi_Particules", function()
    local t = CurTime()
    for i = #actifs, 1, -1 do
        local a = actifs[i]
        if not IsValid(a.fx) or t >= a.fin then
            if IsValid(a.fx) then a.fx:StopEmission(false, true) end
            table.remove(actifs, i)
        end
    end
    for i = #effetsPcf, 1, -1 do
        local a = effetsPcf[i]
        local fx = a.fx
        if not IsValid(fx) or t >= a.limite or (a.arrete and fx:IsFinished()) then
            if IsValid(fx) then fx:StopEmissionAndDestroyImmediately() end
            table.remove(effetsPcf, i)
        else
            if a.suivi then
                if IsValid(a.suivi) then
                    local pos, ang = Pose(a)
                    fx:SetControlPoint(0, pos)
                    Orienter(fx, ang)
                else
                    a.suivi = nil              -- porteur disparu : l'effet reste où il est
                end
            end
            -- échéance : plus d'émission, les
            -- particules vont au bout de leur vie
            if not a.arrete and t >= a.fin then
                fx:StopEmission(false, false)
                a.arrete = true
            end
        end
    end
end)

-- Bouclier de la garde parfaite (18/11) ------------------------------------------------------------------------------
-- Toshi : « mettre une sorte de particule de parade en face de lui ». ARK_Shield_Parade (ark_toshi_fx_shield_parade),
-- jusqu'ici joué une fois par parade au clic (centre du perso, émission 2 s, message ark_toshi_fxn), est tenu ici pendant
-- toute la fenêtre de 2 s : devant le pareur (PARADE.bouclier.avant), à hauteur de buste (.hauteur), tourné avec lui.
-- Démarré par le message de la posture de parade (sh_ark_toshi_anim.lua -> Ark_Toshi.BouclierParade), aucun message
-- de plus. Le système peut être un émetteur sans fin : il n'est JAMAIS laissé dans le monde. Il appartient au pareur
-- (CreateParticleSystem sur son entité, point de contrôle 0 posé par nous : il disparaît avec l'entité), il est relu à
-- chaque image et arrêté dès que sa fenêtre n'est plus vraie (K.FenetreParfaite : échéance passée, garde baissée ou
-- brisée, mort, arrêt d'anims du serveur), dès que le pareur n'est plus valide (déconnexion, sortie du PVS) ou caché ;
-- arrêt = fin d'émission, puis détruit au plus tard BOUCLIER_FONDU s après. Au-delà de DISTANCE (1 500 u, celle des
-- autres effets d'ark_toshi), il est détruit et recréé à l'approche. Rien d'alloué par image hors la position du joueur
-- (GetPos) : point et axes dans des scratch.
local boucliers = {}                 -- pareur -> {fx = système ou nil}
local enFondu = {}                   -- systèmes arrêtés : {fx, limite}
Ark_Toshi.Boucliers = boucliers      -- (diagnostic et banc)
local BOUCLIER_FONDU = 0.25
local DIST2 = DISTANCE * DISTANCE
local pointB, avantB, droiteB, hautB = Vector(), Vector(), Vector(), Vector(0, 0, 1)

local function ArreterBouclier(b, t)
    local fx = b.fx
    b.fx = nil
    if not IsValid(fx) then return end
    fx:StopEmission(false, false)
    enFondu[#enFondu + 1] = {fx = fx, limite = t + BOUCLIER_FONDU}
end

function Ark_Toshi.BouclierParade(ent)
    if not IsValid(ent) then return end
    boucliers[ent] = boucliers[ent] or {}
end

-- point et axes du bouclier devant le pareur (scratch du fichier)
local function PoserBouclier(ent, o, fx, B)
    local y = math.rad(ent:EyeAngles().y)
    local cy, sy = math.cos(y), math.sin(y)
    local E = C.ECHELLE
    avantB.x, avantB.y, avantB.z = cy, sy, 0
    droiteB.x, droiteB.y, droiteB.z = sy, -cy, 0
    pointB.x = o.x + cy * B.avant * E
    pointB.y = o.y + sy * B.avant * E
    pointB.z = o.z + B.hauteur * E
    fx:SetControlPoint(0, pointB)
    fx:SetControlPointOrientation(0, avantB, droiteB, hautB)
end

hook.Add("Think", "Ark_Toshi_BouclierParade", function()
    local t = CurTime()
    for i = #enFondu, 1, -1 do
        local f = enFondu[i]
        if not IsValid(f.fx) or t >= f.limite or f.fx:IsFinished() then
            if IsValid(f.fx) then f.fx:StopEmissionAndDestroyImmediately() end
            table.remove(enFondu, i)
        end
    end
    if next(boucliers) == nil then return end
    local K = Ark_Toshi.Combat
    local B = K and K.CFG.PARADE.bouclier
    local def = B and C.FX_PCF and C.FX_PCF[B.fx]
    local vue = LocalPlayer()
    local oeil = IsValid(vue) and vue:EyePos()
    for ent, b in pairs(boucliers) do
        if not IsValid(ent) or not def or not K.FenetreParfaite(ent) then
            ArreterBouclier(b, t)
            boucliers[ent] = nil
        else
            local o = ent:GetPos()
            if ent:IsDormant() or (Ark_Toshi.Cache and Ark_Toshi.Cache(ent)) or not oeil or o:DistToSqr(oeil) > DIST2
                or not C.FX_PCF_DISPO[def.systeme] or (ent == vue and not ent:ShouldDrawLocalPlayer()) then
                -- hors PVS, caché, trop loin, système absent, ou soi en vue subjective (le bouclier serait collé à
                -- l'objectif) : rien à l'écran, repris plus tard
                ArreterBouclier(b, t)
            else
                if not IsValid(b.fx) then
                    local ok, fx = pcall(CreateParticleSystem, ent, def.systeme, PATTACH_CUSTOMORIGIN)
                    b.fx = (ok and IsValid(fx)) and fx or nil
                end
                if b.fx then PoserBouclier(ent, o, b.fx, B) end
            end
        end
    end
end)

