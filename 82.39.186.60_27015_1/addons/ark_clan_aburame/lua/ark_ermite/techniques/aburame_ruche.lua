-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_ermite/techniques/aburame_ruche.lua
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

-- CLAN ABURAME, rang S : HIJUTSU, KIKAICHU : LA RUCHE.
-- Shino pose les mains au sol : une tornade d'insectes jaillit et tisse une ruche-cocon geante qui flotte au-dessus
-- de lui, et l'y emporte : son corps monte au coeur du cocon et y reste, enferme. Lui et les allies qui se tiennent
-- dans son enceinte sont a l'abri : TOUT coup qui les vise est encaisse par la ruche (reserve de PV affichee), et
-- la ruche les soigne a chaque battement. Un coup la fait frissonner et projette des insectes. A la fin, ou quand sa
-- reserve est videe, elle se dechire en petales, une maree d'insectes repousse et mord les ennemis proches, et Shino
-- retombe (sans degats de chute). Au sol seulement ; Utiliser = rompre la ruche plus tot.
local E = ARK_ERMITE
local C = "aburame_ruche"
local SONS = "aburame_commun"
local ANIM = "arkaia_insect_a_p0011_v00_c00_basecharge01_1"

local ruches = {}            -- [id] = { owner, ctx, centre, sol, pv, pvMax, rayon, haut, cfg }
local proprios = {}          -- [ply] = id de sa ruche
local nId = 0

-- Geometrie du cocon (cl_cocon.lua) : corps de Z_BAS a Z_HAUT en unites du modele, echelle verticale echelle x 0,88,
-- pied du corps a `flotte` au-dessus du sol. Le lanceur est tenu les pieds a COEUR - 36 : son bassin au milieu.
local Z_BAS, Z_HAUT = -6, 83
local function Coeur(cfg) return cfg.flotte + (Z_HAUT - Z_BAS) * 0.5 * cfg.echelle * 0.88 - 36 end

-- TENUE (partagee : le client predit la meme position que le serveur, sans a-coups) : [ply] = { de, vers, t0,
-- montee, fin }. Le joueur monte du sol au coeur du cocon, puis n'en bouge plus.
ARK_ABURAME = ARK_ABURAME or {}
ARK_ABURAME.Tenues = ARK_ABURAME.Tenues or {}
local TENUES = ARK_ABURAME.Tenues
local SANS_SAUT = bit.bnot(bit.bor(IN_JUMP, IN_DUCK))
hook.Add("SetupMove", "ArkAburame_Ruche", function(ply, mv)
    local h = TENUES[ply]
    if not h then return end
    local now = CurTime()
    if now > h.fin then TENUES[ply] = nil return end
    local k = math.Clamp((now - h.t0) / h.montee, 0, 1)
    k = k * k * (3 - 2 * k)
    mv:SetOrigin(LerpVector(k, h.de, h.vers))
    mv:SetVelocity(vector_origin)
    mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), SANS_SAUT))
end)

local function Net(op, id)
    net.Start("ArkAburame_Cocon")
        net.WriteUInt(op, 2)
        net.WriteUInt(id, 16)
end
local function SonPos(f, pos, niveau, ton)
    local chemin = E.CheminSon(SONS, f)
    sound.Play(chemin, pos, niveau or 85, ton or 100, 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

-- un joueur est-il dans l'enceinte de la ruche ?
local function Dedans(r, p)
    local d = p:GetPos() - r.sol
    return d.z > -40 and d.z < r.haut and (d.x * d.x + d.y * d.y) < r.rayon * r.rayon
end

if SERVER then

-- la ruche encaisse tout coup qui vise un abrite ; a la sortie, la chute ne blesse pas
hook.Add("ARK_PreDamageAbsorb", "ArkAburame_Ruche", function(cible, montant, _, dmginfo)
    -- 19/12/2026 : sans dmginfo (chemin du core) la chute ne compte pas ; sans ruche, rien a encaisser
    if not dmginfo and next(ruches) == nil then return end
    if not IsValid(cible) or not cible:IsPlayer() then return end
    if (cible.ArkAbuChute or 0) > CurTime() and dmginfo and dmginfo.IsFallDamage and dmginfo:IsFallDamage() then return true end
    if next(ruches) == nil then return end
    local AB = ARK_ABURAME
    for id, r in pairs(ruches) do
        if r.pv > 0 and IsValid(r.owner) and AB.Allie(r.owner, cible) and Dedans(r, cible) then
            local m = tonumber(montant) or 0
            r.pv = r.pv - m
            Net(2, id) net.WriteVector(cible:WorldSpaceCenter()) net.WriteFloat(math.max(r.pv, 0) / r.pvMax) net.SendPVS(r.sol)
            SonPos("morsure.wav", r.centre, 80, 85)
            if r.pv <= 0 and r.ctx and not r.ctx.fini then r.ctx:Fin("brisee", false) end
            return true
        end
    end
end)

hook.Add("GetFallDamage", "ArkAburame_Ruche", function(ply)
    if (ply.ArkAbuChute or 0) > CurTime() then return 0 end
end)

-- Utiliser (front montant) : il rompt la ruche et en sort
hook.Add("StartCommand", "ArkAburame_Ruche", function(ply, cmd)
    local id = proprios[ply]
    if not id then return end
    local bas = cmd:KeyDown(IN_USE)
    local r = ruches[id]
    if bas and not ply.ArkAbuRuchePrev and r and r.ctx and not r.ctx.fini then r.ctx:Fin("rompue", false) end
    ply.ArkAbuRuchePrev = bas
    cmd:RemoveKey(IN_USE)
end)

end

E.Definir(C, {
    nom = "Ruche Forteresse",
    systemes = {},
    gel = true,
    au_sol = true,
    duree_max = 9,
    commun = { t_tissage = 1.6, tic = 0.7, rayon = 220, haut = 360, rayon_eclat = 480, chakra_tic = 5, echelle = 5.4, flotte = 110,
        montee = 0.8 },
    niveaux = {
        [1] = { duration = 5, pv = 800, soin = 100, degats_eclat = 60, ralenti = 0.6, chakra = 200, recharge = 70 },
        [2] = { duration = 5, pv = 1200, soin = 150, degats_eclat = 80, ralenti = 0.55, chakra = 200, recharge = 70 },
        [3] = { duration = 5, pv = 1600, soin = 200, degats_eclat = 100, ralenti = 0.5, chakra = 200, recharge = 70 },
    },

    Lancer = function(ctx)
        local ply, cfg = ctx.ply, ctx.cfg
        local sol = ply:GetPos()
        nId = (nId + 1) % 65000
        local id = nId
        ctx.ruche = id
        ctx:Anim(ANIM, true, 1)
        ctx:Verrouiller(cfg.t_tissage + cfg.duration + 0.5)
        SonPos("essaim_3.wav", ply:GetPos(), 92)
        SonPos("rafale_1.wav", sol, 95)
        util.ScreenShake(sol, 6, 14, cfg.t_tissage, 900)
        Net(1, id) net.WriteVector(sol) net.WriteFloat(ply:EyeAngles().y) net.WriteFloat(cfg.echelle)
            net.WriteFloat(cfg.t_tissage) net.WriteFloat(cfg.t_tissage + cfg.duration + 2) net.WriteFloat(cfg.tic) net.WriteFloat(cfg.flotte)
            net.WriteEntity(ply) net.WriteFloat(Coeur(cfg)) net.WriteFloat(cfg.montee) net.WriteFloat(cfg.t_tissage * 0.6)
        net.SendPVS(sol)
        proprios[ply] = id
        -- l'abri commence des que la ruche se referme ; le cocon emporte Shino en son coeur
        ctx:Apres(cfg.t_tissage * 0.6, function(c)
            ruches[id] = { owner = ply, ctx = c, sol = sol, centre = sol + Vector(0, 0, cfg.haut * 0.5), pv = cfg.pv, pvMax = cfg.pv,
                rayon = cfg.rayon, haut = cfg.haut, cfg = cfg }
            TENUES[ply] = { de = sol, vers = sol + Vector(0, 0, Coeur(cfg)), t0 = CurTime(), montee = cfg.montee,
                fin = CurTime() + cfg.t_tissage * 0.4 + cfg.duration + 1 }
            -- (le grondement tenu de la ruche est joue par les clients, sur le cocon : cl_cocon.lua)
        end)
        -- battements : soin et chakra pour chaque abrite
        ctx:Apres(cfg.t_tissage, function(c)
            local AB = ARK_ABURAME
            c:Repeter(cfg.tic, function(cc)
                local r = ruches[id]
                if not r then return end
                for _, p in ipairs(player.GetAll()) do
                    -- un ennemi qui force l'enceinte est mordu et rejete dehors
                    if p:Alive() and Dedans(r, p) and AB.Adversaire(ply, p) and not AB.Intouchable(p) then
                        local d = p:GetPos() - r.sol d.z = 0
                        if d:LengthSqr() < 1 then d = Vector(1, 0, 0) end
                        d:Normalize()
                        if ARK_ApplyKnockbackDir then ARK_ApplyKnockbackDir(p, d, 520, 160, ply)
                        else p:SetVelocity(d * 520 + Vector(0, 0, 160)) end
                        cc:Toucher(p, { degats = cfg.degats_eclat * 0.25, cle = "rejet_" .. CurTime() })
                    elseif p:Alive() and AB.Allie(ply, p) and Dedans(r, p) then
                        if ARK_AddHP then ARK_AddHP(p, cfg.soin, ply)
                        else p:SetHealth(math.min(p:GetMaxHealth(), p:Health() + cfg.soin)) end
                        if ARK_SendHealNumber then ARK_SendHealNumber(p, cfg.soin, p:GetPos() + Vector(0, 0, 40)) end
                        if ARK_GetChakra and ARK_SetChakra then ARK_SetChakra(p, ARK_GetChakra(p) + cfg.chakra_tic) end
                    end
                end
            end)
            c:Apres(cfg.duration, function(cc) cc:Fin("fin", false) end)
        end)
    end,

    -- toujours : la ruche se dechire, et la maree d'insectes repousse les ennemis proches
    Nettoyer = function(ctx, motif)
        local id = ctx.ruche
        if not id then return end
        local r = ruches[id]
        ruches[id] = nil
        local ply = ctx.ply
        if IsValid(ply) then
            if proprios[ply] == id then proprios[ply] = nil end
            -- la ruche le lache : il retombe, sans degats de chute
            if TENUES[ply] then TENUES[ply] = nil ply.ArkAbuChute = CurTime() + 4 end
        end
        local sol = r and r.sol or (IsValid(ctx.ply) and ctx.ply:GetPos())
        if not sol then return end
        local brise = motif == "brisee"
        Net(3, id) net.WriteBool(brise) net.SendPVS(sol)
        SonPos("rafale_3.wav", sol, 105)
        SonPos("rafale_2.wav", sol + Vector(0, 0, 200), 100)
        util.ScreenShake(sol, 14, 24, 1.2, 1600)
        local cfg = ctx.cfg
        if IsValid(ctx.ply) and cfg then
            for _, e in ipairs(ctx:Cibles(sol + Vector(0, 0, 60), cfg.rayon_eclat)) do
                if ARK_ABURAME.Adversaire(ctx.ply, e) then
                    ctx:Toucher(e, { degats = cfg.degats_eclat, cle = "eclat", recul = 420, haut = 180, depuis = sol })
                    -- le ralenti passe par le point commun (immunites et resistances d'equipement)
                    if ARK_ApplySlow then ARK_ApplySlow(e, "aburame_ruche", cfg.ralenti, 2, ctx.ply) end
                end
            end
        end
    end,
})

