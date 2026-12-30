-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_ermite/techniques/aburame_mouchard.lua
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

-- CLAN ABURAME : HIJUTSU, SHINDOCHU (le mouchard). Technique RP autant que PvP.
-- Shino entre en transe, mains jointes : son esprit passe dans une mouche qui s'echappe de sa manche. Il la pilote
-- librement (avancer vers ou il regarde, monter avec Saut, descendre avec Accroupi) ; la camera la suit de tout
-- pres et la vue prend la couleur d'un oeil d'insecte. Il ENTEND ce qui se dit autour d'elle (voix et chat de
-- proximite). La mouche est une vraie mouche : les autres la voient voler et l'entendent bourdonner. Clic gauche
-- pres d'un adversaire : elle se pose sur lui et le marque (revele a Shino et a son escouade), le lien se rompt.
-- Utiliser : retour au corps. Le corps reste sur place, immobile et vulnerable : le moindre coup rompt le lien
-- (Shino revient sonne, ralenti). La mouche est tenue en laisse (portee) et ne traverse pas les murs. Elle prend
-- les passages de la map (frontieres, souterrains) comme un joueur : la laisse repart alors du point d'arrivee.
local E = ARK_ERMITE
local C = "aburame_mouchard"
local SONS = "aburame_commun"
local ANIM = "arkaia_insect_a_p0011_v00_c00_basecharge01_1"

local MINS, MAXS = Vector(-4, -4, -4), Vector(4, 4, 4)
local HAUT = Vector(0, 0, 1)

ARK_ABURAME = ARK_ABURAME or {}
local pilotes = {}           -- [ply] = { mouche, ctx, cfg, x, y, z, attaque, retour, vel, ancre, dans }
ARK_ABURAME.Pilotes = pilotes

--- d'ou ecoute ce joueur ? (position de sa mouche, ou nil) : lu par ark_voice et par le chat de proximite
function ARK_ABURAME.EcouteDe(ply)
    local p = pilotes[ply]
    if p and IsValid(p.mouche) then return p.mouche:GetPos() end
end

local function Net(op)
    net.Start("ArkAburame_Mouchard")
        net.WriteUInt(op, 2)
end
local function SonPos(f, pos, niveau, ton)
    local chemin = E.CheminSon(SONS, f)
    sound.Play(chemin, pos, niveau or 70, ton or 100, 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

--- La cible que le pilote vise depuis sa mouche : un autre joueur, en vue directe, dans le cone de son regard et a
--- portee de visee ; ou, a defaut, le plus proche a portee de pose. Meme critere chez le serveur et chez le client
--- (qui montre la cible avant l'appui). exclu(e) -> true ecarte un joueur (intouchables, cote serveur).
function ARK_ABURAME.CibleMarque(ply, pos, dir, cfg, exclu)
    local portee = cfg.portee_visee or 700
    local cosMax = math.cos(math.rad(cfg.cone_visee or 30))
    local pres = cfg.portee_marque or 90
    local best, bs
    for _, e in ipairs(player.GetAll()) do
        if e ~= ply and e:Alive() and not (exclu and exclu(e)) then
            local c = e:WorldSpaceCenter()
            local v = c - pos
            local d = v:Length()
            if d <= portee then
                local cosA = d > 1 and v:Dot(dir) / d or 1
                if d <= pres or cosA >= cosMax then
                    if not util.TraceLine({ start = pos, endpos = c, mask = MASK_SOLID_BRUSHONLY }).Hit then
                        -- l'axe du regard d'abord, puis la distance
                        local sc = (1 - cosA) * 3 + d / portee
                        if not bs or sc < bs then best, bs = e, sc end
                    end
                end
            end
        end
    end
    return best
end

--- rompt le lien : la mouche disparait, la vue revient au corps
local function Couper(ply, motif)
    local p = pilotes[ply]
    if not p then return end
    pilotes[ply] = nil
    if IsValid(ply) then ply.Ark_CorpsInerte = nil end
    if IsValid(p.mouche) then
        SonPos("ailes_2.wav", p.mouche:GetPos(), 60, 140)
        p.mouche:Remove()
    end
    if IsValid(ply) then
        Net(2) net.WriteString(motif or "") net.Send(ply)
        ARK_ABURAME.Effet(14, ply) net.WriteFloat(0) net.WriteFloat(0) ARK_ABURAME.Envoyer(ply:GetPos())
        if motif == "corps touche" and ARK_ApplySlow then ARK_ApplySlow(ply, "aburame_mouchard", p.cfg.ralenti_retour, 2) end
    end
    if p.ctx and not p.ctx.fini then p.ctx:Fin(motif or "fin", false) end
end
ARK_ABURAME.CouperMouchard = Couper

if SERVER then

-- LES PASSAGES DE LA MAP. Un joueur qui entre dans leur declencheur est envoye ailleurs (trigger_multiple ->
-- logic_case arkaia_tpcase_N -> point_teleport arkaia_tp_pt_N, voir sv_arkaia_safe_teleports.lua). La mouche n'est
-- pas un joueur : le declencheur ne la voit pas. Les liaisons sont donc relevees dans les sorties Hammer au
-- chargement de la map, et la mouche qui entre dans un declencheur actif passe comme un joueur.
local sorties = ARK_ABURAME.SortiesCarte or setmetatable({}, { __mode = "k" })
ARK_ABURAME.SortiesCarte = sorties
local ENTREES_TP = { teleport = true, pickrandom = true, pickrandomshuffle = true }
local DECLENCHE = { onstarttouch = true, onstarttouchall = true, ontrigger = true }
hook.Add("EntityKeyValue", "ArkAburame_Passages", function(ent, cle, valeur)
    cle = string.lower(cle)
    if string.sub(cle, 1, 2) ~= "on" then return end
    local morceaux = string.Explode(string.find(valeur, "\27", 1, true) and "\27" or ",", valeur)
    local entree = string.lower(morceaux[2] or "")
    if not ENTREES_TP[entree] then return end
    sorties[ent] = sorties[ent] or {}
    table.insert(sorties[ent], { cle = cle, cible = morceaux[1] or "", entree = entree })
end)

local function Arrivees(nom, vus, liste)
    for _, e in ipairs(ents.FindByName(nom)) do
        if not vus[e] then
            vus[e] = true
            if e:GetClass() == "point_teleport" then
                liste[#liste + 1] = e
            else
                for _, s in ipairs(sorties[e] or {}) do
                    if s.entree == "teleport" then Arrivees(s.cible, vus, liste) end
                end
            end
        end
    end
end

local passages
local function Passages()
    if passages then return passages end
    passages = {}
    for ent, liste in pairs(sorties) do
        if IsValid(ent) and string.sub(ent:GetClass(), 1, 8) == "trigger_" then
            local arrivees, vus = {}, {}
            for _, s in ipairs(liste) do
                if DECLENCHE[s.cle] then Arrivees(s.cible, vus, arrivees) end
            end
            if #arrivees > 0 then
                local mi, ma = ent:WorldSpaceAABB()
                passages[#passages + 1] = { trig = ent, arrivees = arrivees, mi = mi, ma = ma }
            end
        end
    end
    return passages
end
ARK_ABURAME.PassagesMouche = Passages
hook.Add("PostCleanupMap", "ArkAburame_Passages", function() passages = nil end)

-- la boite de la mouche, balayee de a a b, touche-t-elle le declencheur ? (une mouche rapide ne saute pas un
-- declencheur mince entre deux tics)
local function Touche(ps, a, b)
    local mi, ma = ps.mi, ps.ma
    return math.min(a.x, b.x) + MINS.x <= ma.x and math.max(a.x, b.x) + MAXS.x >= mi.x
        and math.min(a.y, b.y) + MINS.y <= ma.y and math.max(a.y, b.y) + MAXS.y >= mi.y
        and math.min(a.z, b.z) + MINS.z <= ma.z and math.max(a.z, b.z) + MAXS.z >= mi.z
end

-- la mouche entre dans un declencheur (elle n'y etait pas au tic d'avant) : elle passe, a hauteur d'yeux, face ou
-- le passage oriente les joueurs ; la laisse repart de l'arrivee. Le declencheur du retour, souvent pose sur
-- l'arrivee, ne compte qu'une fois qu'elle en est sortie.
local OEIL = Vector(0, 0, 48)
local function Passer(ply, p, a, b)
    local passe
    for _, ps in ipairs(Passages()) do
        local t = ps.trig
        if IsValid(t) then
            local touche = Touche(ps, a, b)
            if touche and not p.dans[t] and not t:GetInternalVariable("m_bDisabled") then passe = passe or ps end
            p.dans[t] = touche or nil
        end
    end
    if not passe then return end
    local arrivee = passe.arrivees[math.random(#passe.arrivees)]
    if not IsValid(arrivee) then return end
    local pos = arrivee:GetPos() + OEIL
    p.mouche:SetPos(pos)
    p.ancre = pos
    p.vel = Vector()
    for _, ps in ipairs(Passages()) do
        if IsValid(ps.trig) then p.dans[ps.trig] = Touche(ps, pos, pos) or nil end
    end
    ply:SetEyeAngles(arrivee:GetAngles())
    ply:ScreenFade(SCREENFADE.IN, color_black, 0.4, 0)
    Net(0) net.WriteVector(pos) net.WriteVector(p.ancre) net.Send(ply)
end

-- commandes du pilote : le corps ne bouge plus, les touches dirigent la mouche
hook.Add("StartCommand", "ArkAburame_Mouchard", function(ply, cmd)
    local p = pilotes[ply]
    if not p then return end
    local x, y, z = 0, 0, 0
    if cmd:KeyDown(IN_FORWARD) then y = y + 1 end
    if cmd:KeyDown(IN_BACK) then y = y - 1 end
    if cmd:KeyDown(IN_MOVERIGHT) then x = x + 1 end
    if cmd:KeyDown(IN_MOVELEFT) then x = x - 1 end
    if cmd:KeyDown(IN_JUMP) then z = z + 1 end
    if cmd:KeyDown(IN_DUCK) then z = z - 1 end
    if not p.script then p.x, p.y, p.z = x, y, z end
    local att = cmd:KeyDown(IN_ATTACK)
    if att and not p.attPrec then p.attaque = true end
    p.attPrec = att
    p.retour = p.retour or cmd:KeyDown(IN_USE)
    cmd:ClearMovement()
    cmd:RemoveKey(IN_ATTACK) cmd:RemoveKey(IN_ATTACK2) cmd:RemoveKey(IN_JUMP) cmd:RemoveKey(IN_DUCK) cmd:RemoveKey(IN_USE)
end)

-- vol (serveur, chaque tic) : elle prend de la vitesse lentement et derive en s'arretant (vol flottant d'insecte),
-- glisse contre les murs, laisse de portee (depuis le corps, ou depuis le dernier passage pris), prend les passages
hook.Add("Think", "ArkAburame_Mouchard", function()
    if next(pilotes) == nil then return end
    local dt = FrameTime()
    local AB = ARK_ABURAME
    for ply, p in pairs(pilotes) do
        local m = p.mouche
        if not IsValid(ply) or not ply:Alive() or not IsValid(m) then
            Couper(ply, "perdu")
        elseif p.retour then
            Couper(ply, "retour")
        elseif p.saut then
            -- la mouche file droit sur la cible choisie et se pose : marquee, le lien se rompt
            local s = p.saut
            local c = IsValid(s.cible) and s.cible:Alive() and s.cible:WorldSpaceCenter()
            if not c or CurTime() > s.fin then
                p.saut = nil
                Net(3) net.WriteEntity(NULL) net.Send(ply)
            else
                local pos = m:GetPos()
                local d = c - pos
                local l = d:Length()
                if l <= 40 then
                    AB.Reveler(s.cible, ply, p.cfg.duree_marque)
                    AB.Effet(15, ply) net.WriteEntity(s.cible) AB.Envoyer(s.cible:GetPos())
                    SonPos("morsure.wav", s.cible:GetPos(), 62, 120)
                    Couper(ply, "marque")
                else
                    m:SetPos(pos + d * math.min(1, (p.cfg.vitesse_pose or 1600) * dt / l))
                    m:SetAngles(d:Angle())
                end
            end
        else
            local a = ply:EyeAngles()
            local v = p.cfg.vitesse
            local cible = a:Forward() * (p.y * v) + a:Right() * (p.x * v) + HAUT * (p.z * v * 0.5)
            local k = math.min(1, dt * ((p.x ~= 0 or p.y ~= 0 or p.z ~= 0) and p.cfg.acceleration or p.cfg.freinage))
            p.vel = LerpVector(k, p.vel, cible)
            local pos = m:GetPos()
            local tr = util.TraceHull({ start = pos, endpos = pos + p.vel * dt, mins = MINS, maxs = MAXS, filter = { m, ply },
                mask = MASK_PLAYERSOLID })
            local dest = tr.HitPos
            local d = dest - p.ancre
            if d:LengthSqr() > p.cfg.portee * p.cfg.portee then dest = p.ancre + d:GetNormalized() * p.cfg.portee end
            m:SetPos(dest)
            m:SetAngles(a)
            Passer(ply, p, pos, dest)
            dest = m:GetPos()
            -- se poser et marquer (clic gauche ou touche du menu des touches) : la cible visee depuis la mouche,
            -- loin s'il le faut ; la mouche file s'y poser (ci-dessus)
            if p.attaque then
                p.attaque = false
                local cible = ARK_ABURAME.CibleMarque(ply, dest, a:Forward(), p.cfg, AB.Intouchable)
                if cible then
                    p.saut = { cible = cible, fin = CurTime() + 2 }
                    p.vel = Vector()
                    Net(3) net.WriteEntity(cible) net.Send(ply)
                    SonPos("ailes_1.wav", dest, 62, 160)
                elseif ARK_SendNotification then
                    ARK_SendNotification(ply, "Insecte Espion", "Aucune cible en vue", "warning", 2)
                end
            end
        end
    end
end)

-- le corps en transe ne lance rien d'autre (seul false refuse) : toutes ses touches sont a la mouche
hook.Add("CanPlayerUseJutsu", "ArkAburame_Mouchard", function(ply)
    if pilotes[ply] then return false end
end)

-- la touche « se poser et marquer » du menu des touches (ark_keybindings : aburame_marquer)
net.Receive("ArkAburame_Marquer", function(_, ply)
    local p = IsValid(ply) and pilotes[ply]
    if not p or (ply.ArkAbuMarqueT or 0) > CurTime() then return end
    ply.ArkAbuMarqueT = CurTime() + 0.3
    p.attaque = true
end)

-- le monde autour de la mouche est envoye au pilote
hook.Add("SetupPlayerVisibility", "ArkAburame_Mouchard", function(ply)
    local p = pilotes[ply]
    if p and IsValid(p.mouche) then AddOriginToPVS(p.mouche:GetPos()) end
end)

-- sans ark_voice (labo) : il entend les voix proches de la mouche ; avec ark_voice, c'est lui qui lit EcouteDe
hook.Add("InitPostEntity", "ArkAburame_Mouchard_Voix", function()
    local h = hook.GetTable().PlayerCanHearPlayersVoice
    if h and h.ARK_VOICE_RangeCheck then return end
    hook.Add("PlayerCanHearPlayersVoice", "ArkAburame_Mouchard", function(ecoute, parle)
        local p = pilotes[ecoute]
        if not p or not IsValid(p.mouche) or not IsValid(parle) then return end
        if parle:GetPos():DistToSqr(p.mouche:GetPos()) < p.cfg.portee_ecoute ^ 2 then return true, true end
    end)
end)

-- le corps touche : le lien se rompt (les deux chemins de degats)
local function Corps(cible)
    if pilotes[cible] then Couper(cible, "corps touche") end
end
-- 19/12/2026 : sans mouche pilotee par la cible, rien a rompre : sortie avant tout appel (props et PNJ compris)
hook.Add("EntityTakeDamage", "ArkAburame_Mouchard", function(cible, dmg)
    if pilotes[cible] == nil then return end
    if IsValid(cible) and cible:IsPlayer() and dmg:GetDamage() > 0 then Corps(cible) end
end)
hook.Add("ARK_PreDamageAbsorb", "ArkAburame_Mouchard", function(cible, montant)
    if pilotes[cible] == nil then return end
    if IsValid(cible) and (tonumber(montant) or 0) > 0 then Corps(cible) end
end)
hook.Add("PlayerDeath", "ArkAburame_Mouchard", function(ply) Couper(ply, "mort") end)
hook.Add("PlayerDisconnected", "ArkAburame_Mouchard", function(ply) Couper(ply, "deconnexion") end)

end

E.Definir(C, {
    nom = "Insecte Espion",
    systemes = {},
    gel = true,
    duree_max = 620,
    commun = { t_sortie = 0.7, vitesse = 600, acceleration = 2.2, freinage = 2.8, portee_ecoute = 650, portee_marque = 90,
        portee_visee = 800, cone_visee = 40, vitesse_pose = 1600,
        duree_marque = 30, ralenti_retour = 0.6 },
    niveaux = {
        [1] = { duration = 90, portee = 3000, chakra = 90, recharge = 90 },
        [2] = { duration = 180, portee = 6000, chakra = 90, recharge = 75 },
        [3] = { duration = 300, portee = 10000, chakra = 90, recharge = 60 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local AB = ARK_ABURAME
        ctx:Anim(ANIM, true, 1)
        ctx:Verrouiller(cfg.duration + 1)
        SonPos("essaim_1.wav", ply:GetPos(), 70)
        ctx:Apres(cfg.t_sortie, function(c)
            local depart = c:PosAttache("anim_attachment_RH") + ply:GetForward() * 18 + HAUT * 6
            local m = ents.Create("ent_ark_aburame_mouche")
            if not IsValid(m) then c:Fin("insecte impossible") return end
            m:SetPos(depart)
            m:SetOwner(ply)
            m:Spawn()
            c:Posseder(m)
            pilotes[ply] = { mouche = m, ctx = c, cfg = cfg, x = 0, y = 0, z = 0, vel = ply:GetAimVector() * 80, ancre = ply:GetPos(),
                dans = {} }
            -- le corps est laisse en transe : saut, double saut, esquive et coups du mode combat ne partent plus de
            -- lui (ark_core et ark_combat lisent ce drapeau) ; toutes ses touches pilotent la mouche
            ply.Ark_CorpsInerte = CurTime() + cfg.duration + 1
            -- la mouche sort de la manche ; la transe : un voile d'insectes reste sur le corps (il est vulnerable,
            -- et ca se voit)
            AB.Effet(13, ply) net.WriteVector(depart) AB.Envoyer(depart)
            -- le corps reste tourne ou il etait : le pilote tourne la tete pour diriger sa mouche, pas son corps
            AB.Effet(14, ply) net.WriteFloat(cfg.duration) net.WriteFloat(ply:EyeAngles().y) AB.Envoyer(ply:GetPos())
            SonPos("ailes_1.wav", depart, 62, 150)
            -- le client ne connait pas encore une entite nee dans cette image : on attend un peu. Il recoit aussi de
            -- quoi faire voler la mouche chez lui (meme vol que le serveur, sans attendre ses tics)
            c:Apres(0.2, function()
                local p = pilotes[ply]
                if not IsValid(m) or not p then return end
                Net(1) net.WriteEntity(m) net.WriteFloat(cfg.duration - 0.2) net.WriteFloat(cfg.portee)
                    net.WriteFloat(cfg.vitesse) net.WriteFloat(cfg.acceleration) net.WriteFloat(cfg.freinage)
                    net.WriteVector(p.ancre) net.WriteVector(m:GetPos()) net.WriteVector(p.vel)
                    net.WriteFloat(cfg.portee_visee) net.WriteFloat(cfg.cone_visee) net.WriteFloat(cfg.portee_marque)
                net.Send(ply)
            end)
            c:Apres(cfg.duration, function() Couper(ply, "duree") end)
        end)
    end,

    Nettoyer = function(ctx, motif)
        if pilotes[ctx.ply] and pilotes[ctx.ply].ctx == ctx then Couper(ctx.ply, motif) end
    end,
})

