-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/chastiefol/sh_chastiefol.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- CHASTIEFOL, LA LANCE SPIRITUELLE (dossier chastiefol) : arme unique qui ne se tient pas en main. Rangee, la lance
-- flotte en travers du dos ; degainee, elle plane au-dessus de l'epaule droite du porteur, qui la commande du geste.
--   M1 : cinq coups (estoc, fauche, envol, moulinet, puis la Lance spirituelle lancee comme un javelot, qui transperce
--        tout sur sa ligne et eclate en croix de lumiere au bout de sa course) ;
--   clic droit tenu : la parade (la lance tournoie devant le porteur, comme un bouclier) ;
--   E  : la Proliferation, cinquieme forme : la lance se divise en une volee de lames de jade qui se deploient en
--        eventail au-dessus du porteur puis fondent sur la cible visee (sv_chastiefol.lua).
-- Ce fichier : ce que le serveur et les clients doivent lire pareil (cadence, coups, gestes, eventail, vol des lames).
ARK_CHASTIEFOL = ARK_CHASTIEFOL or {}
local CH = ARK_CHASTIEFOL

CH.CLASSE = "ark_swep_chastiefol"
CH.OBJET = "chastiefol"
CH.NOM = "Chastiefol, la Lance spirituelle"
CH.MODELE = "models/slayn/arkaia/arkaia_chastiefol/arkaia_chastiefol.mdl"
CH.MODELE_LAME = "models/slayn/arkaia/arkaia_chastiefol_lame/arkaia_chastiefol_lame.mdl"

-- types de contact envoyes par le serveur (ArkChastiefol_Contact : gerbes de feuilles et de lumiere), lus par le
-- receveur du client (18/12 : ils n'etaient poses qu'au serveur)
CH.CONTACT = { COUP = 1, CROIX = 2, PARADE = 3, PARFAITE = 4, TRANSPERCE = 5 }

-- LES SONS (25/11/2026, demande de Slayn : « il y a forcement des sons de lances et d'epees dans nos assets ») : la
-- lance joue des sons DEJA EN JEU (articles Workshop 5 et 8) : coups et touches du kenjutsu, lancer de katana, cristal
-- du Shoton, miroir de glace du Hyoton, salve et souffles de Fuma, vents du Futon. Les entrees *2 sont jouees EN MEME
-- TEMPS que leur entree principale (deux couches). Les sons faits pour la lance (arkaia_chastiefol/*.wav) ne sont plus
-- joues ; les boucles synthetiques d'avant (vol_boucle, vol_drone : « bruit de tondeuse ») non plus.
local K8, KS = "slayn/arkaia/arkaia_kenjutsu_autoattacks/", "slayn/arkaia/arkaia_shoton/"
CH.SONS = {
    coup = { K8 .. "sword_autoattack_01.wav", K8 .. "sword_autoattack_02.wav", K8 .. "sword_autoattack_03.wav" },
    lourd = K8 .. "sword_autoattack_04.wav",
    touche = { K8 .. "sword_autoattack_01_hit.wav", K8 .. "sword_autoattack_02_hit.wav", K8 .. "sword_autoattack_03_hit.wav" },
    moulinet = "slayn/arkaia/arkaia_kenjutsu/naginataloop.wav",
    lancer = "ark_aa/S_PL_SE_throw_katana_00.wav",
    lancer2 = KS .. "shoton_sword_projectile.wav",
    transperce = "slayn/arkaia/arkaia_kenjutsu/ken01_hit.wav",
    croix = KS .. "shoton_sword_attack03_impact.wav",
    croix2 = "slayn/arkaia/arkaia_ab_battle/hitse_itigeki_finish.wav",
    parade = "slayn/arkaia/arkaia_hyoton/hyoton_mirror_hit.wav",
    parfaite = KS .. "shoton_armor_hit.wav",
    parfaite2 = "slayn/arkaia/arkaia_jutsu_kenjutsu/ken04_impact.wav",
    division = KS .. "shoton_special_start01.wav",
    salve = "ark_sound/fuma/ark_volley.wav",
    lame = "ark_sound/fuma/ark_shuriken_hit.wav",
    vol_depart = "slayn/arkaia/arkaia_ab_battle/dashse_air.wav",
    vol_rappel = "ark_sound/fuma/ark_air.wav",
    intercepte = "slayn/arkaia/arkaia_x/jiton_iron_projectile_hit.wav",
    degainer = KS .. "shoton_armor_start.wav",
    rengainer = "slayn/arkaia/arkaia_hyoton/hyoton_mirror_end.wav",
    reforme = KS .. "shoton_special_start02.wav",
    -- les sons longs tenus : le vent de la monture (boucle), le cyclone du Vol libre et le bouclier de vent de la garde
    -- (20 s d'un seul tenant : plus long que le vol et que la garde)
    vent_monture = "kael/kael_kiri_wind_loop3.wav",
    vol_libre = "slayn/arkaia/arkaia_futon/cyclone_eye.wav",
    garde = "slayn/arkaia/arkaia_futon/wind_shield.wav",
}

-- Les cinq coups, en secondes a la cadence de base (attackDelay 0.5 au panel) : duree du geste de la lance, instant
-- du contact, et a partir de quand le coup suivant peut partir. `reaction` = recul classique de la cible.
CH.COUPS = {
    { nom = "Estoc",             duree = 0.48, contact = 0.17, suite = 0.27, reaction = "front" },
    { nom = "Fauche",            duree = 0.56, contact = 0.22, suite = 0.30, reaction = "left" },
    { nom = "Envol",             duree = 0.56, contact = 0.22, suite = 0.31, reaction = "front" },
    { nom = "Moulinet",          duree = 0.72, contact = 0.32, suite = 0.42, reaction = "heavy" },
    { nom = "Lance spirituelle", duree = 1.10, contact = 0.30, suite = 0.80, reaction = "heavy", finisseur = true },
}
-- sans nouveau clic apres la fin d'un coup, l'enchainement repart du premier (enchainement_delai au panel)
CH.RESET = 0.9
-- la Lance spirituelle : apres l'arrivee, elle reste plantee puis revient en main (lancer_plantee, lancer_retour)
CH.PLANTEE, CH.RETOUR = 0.18, 0.36

function CH.Cfg()
    return ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig(CH.CLASSE)
end
function CH.Capacite()
    local c = CH.Cfg()
    return c and c.ability
end
function CH.Num(t, k, d) return tonumber(t and t[k]) or d end

-- La cadence suit l'attackDelay du panel (0.5 = cadence de base). Serveur et client lisent le meme nombre : le
-- porteur predit son coup sans attendre le serveur. La borne ne garde que d'un 0 ou d'un nombre absurde.
function CH.Cadence()
    local c = CH.Cfg()
    return math.Clamp((tonumber(c and c.attackDelay) or 0.5) / 0.5, 0.2, 6)
end

-- les temps du panel, relus a chaque appel (serveur et clients pareil) ; les constantes ci-dessus en repli
function CH.Reprise() return CH.Num(CH.Cfg(), "enchainement_delai", CH.RESET) end
function CH.Plantee() return CH.Num(CH.Cfg(), "lancer_plantee", CH.PLANTEE) end
function CH.Retour() return CH.Num(CH.Cfg(), "lancer_retour", CH.RETOUR) end

-- Le coup qui part maintenant, apres le coup k lance a `debut` (0 = aucun).
function CH.Prochain(k, debut, now)
    local c = CH.COUPS[k]
    if not c or k >= #CH.COUPS then return 1 end
    if now > debut + c.duree * CH.Cadence() + CH.Reprise() then return 1 end
    return k + 1
end

-- ── LA PROLIFERATION : temps et eventail, lus pareil des deux cotes ─────────────────────────────────────────
-- La lance monte au-dessus du porteur et se divise a DIVISION ; les lames gagnent leur place dans l'eventail, puis
-- partent l'une apres l'autre (delai et intervalle au panel).
CH.DIVISION = 0.28

-- Bornes : 24 lames au plus (le rendu en prepare 24, NB_LAMES de cl_chastiefol.lua) ; la salve ne part pas avant que
-- la lance se soit divisee et que les lames aient gagne l'eventail ; l'ecart entre deux lames n'est borne que contre
-- l'absurde (le serveur attend la derniere lame, sv_chastiefol.lua).
function CH.Prolif()
    local ab = CH.Capacite() or {}
    local n = math.Clamp(math.floor(CH.Num(ab, "lames", 12)), 3, 24)
    local delai = math.max(CH.Num(ab, "delai_salve", 0.55), CH.DIVISION + 0.12)
    return n, delai, math.Clamp(CH.Num(ab, "intervalle_lames", 0.045), 0, 1), ab
end

-- place de la lame i (sur n) dans l'eventail : un demi-cercle au-dessus et un peu derriere le porteur, qui respire.
-- yaw et base (position du porteur) peuvent etre fournis deja lus (rendu : aucune allocation par lame).
local vF, vR = Vector(), Vector()
function CH.Eventail(out, ply, i, n, now, yaw, base)
    local y = math.rad(yaw or ply:EyeAngles().y)
    vF.x, vF.y, vF.z = math.cos(y), math.sin(y), 0
    vR.x, vR.y, vR.z = math.sin(y), -math.cos(y), 0
    local a = math.pi * (i - 0.5) / n
    local r = 64 + math.sin(now * 2.3 + i * 1.7) * 3
    base = base or ply:GetPos()
    local cr, sr = math.cos(a) * r, math.sin(a) * r * 0.78
    out.x = base.x - vF.x * 14 + vR.x * cr
    out.y = base.y - vF.y * 14 + vR.y * cr
    out.z = base.z + 84 + sr + math.sin(now * 3.1 + i) * 2
    return out
end

-- une lame en vol : elle file a `v` et tourne vers `but` d'au plus `guidage` degres par seconde
local vers = Vector()
function CH.Voler(b, dt, but, v, guidage)
    if but then
        vers:Set(but) vers:Sub(b.pos)
        local l = vers:Length()
        if l > 1 then
            vers:Mul(1 / l)
            local cosA = math.Clamp(b.dir:Dot(vers), -1, 1)
            local ang = math.acos(cosA)
            local maxi = math.rad(guidage) * dt
            if ang > 1e-4 then
                local f = math.min(1, maxi / ang)
                b.dir:Mul(1 - f) vers:Mul(f) b.dir:Add(vers) b.dir:Normalize()
            end
        end
    end
    b.pos.x, b.pos.y, b.pos.z = b.pos.x + b.dir.x * v * dt, b.pos.y + b.dir.y * v * dt, b.pos.z + b.dir.z * v * dt
end

-- LES GESTES DU PORTEUR. Il ne tient pas la lance : il la commande du bras. Chaque coup joue un montage ARK_COMBO
-- d'un seul clip sur la couche du corps (comme le M1 classique) : on garde ses jambes pour avancer.
local GESTES = {
    { seq = "arkaia_m_attack_chakrafist_b_palm",           dur = 0.48, c0 = 0.00, c1 = 0.72 },
    { seq = "arkaia_m_attack_chakrafista_palm_large",       dur = 0.56, c0 = 0.05, c1 = 0.70 },
    { seq = "arkaia_m_ni_def_ninjutsu_d82nj1_start",       dur = 0.56, c0 = 0.05, c1 = 0.72 },
    { seq = "arkaia_m_throw_paperseal",                    dur = 0.72, c0 = 0.10, c1 = 0.62 },
    { seq = "arkaia_m_throw_kunai_front",                  dur = 1.00, c0 = 0.05, c1 = 0.75 },
}
local GESTE_PROLIF = { seq = "arkaia_m_ni_atk_ninjutsu_almightypush_start", dur = 0.90, c0 = 0.05, c1 = 0.65 }

function CH.Geste(k) return "arkaia_chastiefol_" .. tostring(k) end

-- pendant le Vol libre, le porteur commande sa lance, le bras tendu : sa posture d'attente change le temps du vol
-- (lue a chaque image par sh_movement_anims.lua sur l'arme). Appele au Think de l'arme et au rendu de chaque client.
CH.POSTURE_VOL = "arkaia_m_ni_sht_ninjutsu_giantflamebombs_loop"
function CH.PostureVol(wep)
    local vol = wep:VolEnCours()
    if vol == (wep.CH_PostureVol or false) then return end
    wep.CH_PostureVol = vol
    if vol then
        wep.CH_StanceBase, wep.CH_MarcheBase = wep.ArkStanceIdle, wep.ArkStanceWalk
        wep.ArkStanceIdle, wep.ArkStanceWalk = CH.POSTURE_VOL, CH.POSTURE_VOL
    else
        wep.ArkStanceIdle, wep.ArkStanceWalk = wep.CH_StanceBase, wep.CH_MarcheBase
    end
end

-- LA MONTURE (23/11/2026, demande d'un joueur relayee par Slayn : « monter sur l'arme comme dans 7DS ») : touche du
-- menu des touches « Monter sur la Chastiefol » (F par defaut). La lance passe sous les pieds du porteur et l'emporte :
-- ZQSD suit le regard, Espace monte, Ctrl descend, Maj = elan ; la touche a nouveau, la fin du temps (monture_duree),
-- une entrave, la mort ou l'arme rangee le reposent (sans degats de chute). Pendant la monture, la lance ne frappe pas.
-- Posture : celle du vol sur une invocation (lue par sh_movement_anims.lua, drapeau rare ArkChastiefol_Monte).
CH.POSTURE_MONTE = "arkaia_sumnj02_customman_ride_fly_loop"
function CH.Monte(ply) return IsValid(ply) and ply:GetNWBool("ArkChastiefol_Monte", false) end

-- 24/11/2026 (retour de Polio) : immobile en vol, le porteur se tient debout sur sa lance, bras croises (boucle de
-- l'emote « Bras croises » des modeles joueurs ; « Bras dans le dos » si elle manque). Il reprend la posture de vol
-- des qu'il bouge. Seuils differents a l'arret et au depart (pas de va-et-vient a la limite).
CH.POSTURES_MONTE_STATIQUE = { "arkaia_act_bras_croise_idle", "arkaia_act_bras_dos_idle" }
CH.MONTE_ARRET, CH.MONTE_DEPART, CH.MONTE_DELAI = 70, 130, 0.35

-- LE REPOS (26/11/2026, demande de Polio : « mon personnage allonge sur la lance, ou je peux rester indefiniment ;
-- fonction uniquement RP ») : touche « Se reposer sur la Chastiefol » (P par defaut), depuis le sol ou depuis la
-- monture. La lance se couche a plat a repos_hauteur du sol et le porteur s'y allonge, endormi (l'emote « Couche ventre
-- a terre » des modeles joueurs ; « Allonge dos a terre » si elle manque), le corps tourne une fois pour toutes vers
-- ou il regardait. Aucune limite de temps et aucun effet de jeu : la touche a nouveau, un deplacement, un saut, un clic,
-- un coup recu ou une entrave le relevent, debout sur sa lance (la monture reprend). C'est un etat de la monture
-- (ArkChastiefol_Monte reste vrai) : sa posture passe par PostureMonte, lue par sh_movement_anims.lua.
-- 27/11 (retour de Slayn : « comme sur l'image ») : cl_chastiefol.lua tord l'emote couchee en la pose du dormeur de
-- l'image (CH.POSE_DORMEUR : joue sur l'avant-bras, un bras qui pend, un genou leve), la lance passe sous lui la
-- pointe vers les pieds, et trois « z » montent de sa tete.
CH.POSTURES_REPOS = { "arkaia_lobby_etc_emotion_sleep_type03_loop", "arkaia_lobby_etc_emotion_dying_type03_loop" }
function CH.Repos(ply) return IsValid(ply) and ply:GetNWBool("ArkChastiefol_Repos", false) end

function CH.PostureMonte(ply, vel)
    if ply:GetNWBool("ArkChastiefol_Repos", false) then return CH.POSTURES_REPOS end
    local v2 = vel and vel:LengthSqr() or 0
    local now = CurTime()
    if v2 > CH.MONTE_DEPART * CH.MONTE_DEPART or (v2 > CH.MONTE_ARRET * CH.MONTE_ARRET and not ply.CH_MonteStatique) then
        ply.CH_MonteBouge = now
    end
    ply.CH_MonteStatique = now - (ply.CH_MonteBouge or 0) > CH.MONTE_DELAI
    if ply.CH_MonteStatique then return CH.POSTURES_MONTE_STATIQUE end
    return CH.POSTURE_MONTE
end

local ICI = Vector()
hook.Add("SetupMove", "ArkChastiefol_Monture", function(ply, mv)
    if not ply:GetNWBool("ArkChastiefol_Monte", false) then return end
    -- allonge : la lance glisse a sa place (descente douce quand on s'allonge en vol, a la verticale deja verifiee par
    -- le serveur), puis plus rien ne bouge ; aucune commande de deplacement n'est suivie (elles relevent le porteur)
    if ply:GetNWBool("ArkChastiefol_Repos", false) then
        local but = ply:GetNWVector("ArkChastiefol_ReposPos", vector_origin)
        if but ~= vector_origin then
            -- 27/11 : vitesse plafonnee (160 u/s, ralentie a l'arrivee) : allonge en plein vol, il redescend en planant
            -- au lieu de tomber (avant : 4 x l'ecart par seconde, 150 u en 0,3 s, la lance restait en l'air)
            ICI:Set(mv:GetOrigin())
            local dx, dy, dz = but.x - ICI.x, but.y - ICI.y, but.z - ICI.z
            local l = math.sqrt(dx * dx + dy * dy + dz * dz)
            if l > 0.05 then
                local pas = math.min(l, math.min(l * 2.5 + 8, 160) * FrameTime()) / l
                ICI.x, ICI.y, ICI.z = ICI.x + dx * pas, ICI.y + dy * pas, ICI.z + dz * pas
                mv:SetOrigin(ICI)
            end
        end
        mv:SetVelocity(vector_origin)
        mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
        return
    end
    local cfg = CH.Cfg()
    local v = mv:KeyDown(IN_SPEED) and CH.Num(cfg, "monture_vitesse_elan", 1100) or CH.Num(cfg, "monture_vitesse", 620)
    -- les ralentissements du porteur freinent sa lance : le serveur pose sur l'arme la part qu'ils retirent
    -- (MontureFrein, sv_chastiefol.lua), lue ici pareil des deux cotes (le pilotage est predit)
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w.GetMontureFrein then v = v * math.Clamp(1 - w:GetMontureFrein(), 0, 1) end
    local monte = CH.Num(cfg, "monture_montee", 0.8)
    local ang = mv:GetMoveAngles()
    local f, r = ang:Forward(), ang:Right()
    local maxs = math.max(mv:GetMaxSpeed(), 1)
    local voulu = f * (mv:GetForwardSpeed() / maxs) + r * (mv:GetSideSpeed() / maxs)
    if mv:KeyDown(IN_JUMP) then voulu.z = voulu.z + monte end
    if mv:KeyDown(IN_DUCK) then voulu.z = voulu.z - monte end
    if voulu:LengthSqr() > 1 then voulu:Normalize() end
    voulu:Mul(v)
    -- pose au sol pendant la monture : il faut decoller la boite du sol pour repartir vers le haut
    if voulu.z > 0 and ply:OnGround() then
        local o = mv:GetOrigin()
        o.z = o.z + 2
        mv:SetOrigin(o)
    end
    local cur = mv:GetVelocity()
    local k = math.min(1, FrameTime() * CH.Num(cfg, "monture_acceleration", 4))
    mv:SetVelocity(cur + (voulu - cur) * k)
end)

-- LA PARADE (25/11/2026 : une invulnerabilite, sv_chastiefol.lua) : tant que la lance tournoie autour de lui, le
-- porteur ne marche qu'a garde_ralenti de sa vitesse. Lu des deux cotes (le mouvement est predit).
-- 26/11/2026 (audit apres le retour de Polio) : rien ne le deplace non plus. Entre la fin d'un mouvement et le debut du
-- suivant, la place et la vitesse d'un joueur ne changent que si quelqu'un les ecrit de dehors : SetPos d'une
-- technique (levage du bras de Kakuzu, combos aeriens, echange de place, portail, prison) ou poussee sous le seuil de
-- l'immunite absolue (420 u/s : mur de papier de Kami, traction du Nuibari). En garde, il repart d'ou son dernier
-- mouvement l'a laisse, a la vitesse qu'il avait.
local SAUT2, ELAN2 = 16 * 16, 40 * 40
hook.Add("SetupMove", "ArkChastiefol_Garde", function(ply, mv)
    if not ply:GetNWBool("ArkChastiefolParade", false) then return end
    local k = math.Clamp(CH.Num(CH.Cfg(), "garde_ralenti", 0.55), 0, 1)
    mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * k)
    mv:SetMaxSpeed(mv:GetMaxSpeed() * k)
    local fin, v = ply.CH_GardeFin, ply.CH_GardeV
    if fin and CurTime() - (ply.CH_GardeT or 0) < 0.5 then
        if mv:GetOrigin():DistToSqr(fin) > SAUT2 then mv:SetOrigin(fin) end
        if v and (mv:GetVelocity() - v):LengthSqr() > ELAN2 then mv:SetVelocity(v) end
    end
    ply.CH_GardeDep = mv:GetOrigin()
end)
-- ... ni emporte PENDANT son mouvement : une technique qui reecrit sa vitesse dans son propre crochet SetupMove ou
-- Move (repulsion du Jugement de vitesse Sokuton, elans des combos) passe apres le debut du mouvement. En fin de
-- mouvement, un pas plus long que ce que permet sa marche en garde (ou une montee de plus d'une marche d'escalier)
-- vient de dehors : il reste ou il etait. La chute n'est jamais retenue.
local MARCHE_Z = 20
hook.Add("FinishMove", "ArkChastiefol_Garde", function(ply, mv)
    if not ply:GetNWBool("ArkChastiefolParade", false) then
        if ply.CH_GardeFin then ply.CH_GardeFin, ply.CH_GardeV, ply.CH_GardeDep = nil, nil, nil end
        return
    end
    local dep = ply.CH_GardeDep
    if dep then
        local o = mv:GetOrigin()
        -- sa vitesse de course a lui (pas celle du mouvement : une technique peut la relever pour l'emporter)
        local k = math.Clamp(CH.Num(CH.Cfg(), "garde_ralenti", 0.55), 0, 1)
        local pas = math.max(math.max(ply:GetRunSpeed(), ply:GetWalkSpeed()) * k, 150) * FrameTime() * 1.3 + 1
        local dx, dy = o.x - dep.x, o.y - dep.y
        if dx * dx + dy * dy > pas * pas or o.z - dep.z > MARCHE_Z then
            mv:SetOrigin(dep)
            local w = mv:GetVelocity()
            mv:SetVelocity(Vector(0, 0, math.min(w.z, 0)))
        end
    end
    ply.CH_GardeFin, ply.CH_GardeV, ply.CH_GardeT = mv:GetOrigin(), mv:GetVelocity(), CurTime()
end)

local function Monter(nom, g)
    ARK_COMBOS[nom] = { duration = g.dur, events = {},
        clips = { { seq = g.seq, layer = 1, start = 0, dur = g.dur, cycleIn = g.c0, cycleOut = g.c1, blendIn = 0.08, cancelAt = 1 } } }
end
ARK_COMBOS = ARK_COMBOS or {}
for k, g in ipairs(GESTES) do Monter(CH.Geste(k), g) end
Monter(CH.Geste("prolif"), GESTE_PROLIF)

