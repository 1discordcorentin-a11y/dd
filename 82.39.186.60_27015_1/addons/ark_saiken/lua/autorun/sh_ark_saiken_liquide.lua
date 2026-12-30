-- oink.industries
-- lua source: addons/ark_saiken/lua/autorun/sh_ark_saiken_liquide.lua
-- sh_ark_saiken_liquide.lua (26/11/2026) : Saiken rang B « Corps liquide » (choisi par Toshi le 25/11, idee SB3, ses mots :
-- « Tu fonds en flaque de bave (intouchable), tu glisses sous les gens, puis tu jaillis sous la cible avec les 6 queues. »)
-- Deroule : (mudras Suiton rang B, sh_ark_saiken_mudras.lua) -> FONTE (le corps s'affaisse en flaque, intouchable) -> GLISSADE
-- (flaque rapide : file vers la cible visee, le joueur la devie avec ses touches ; sans cible il la dirige, clic = jaillir tout de
-- suite) -> JAILLISSEMENT sous la cible (6 queues de bave sortent du sol, l'enveloppent et la projettent en l'air) -> REFORME.
-- Dessin : lua/ark_saiken/liquide/cl_liquide.lua. Valeurs (degats, vitesses, durees) PROVISOIRES.
-- Fichier A PART (le rang A « Gueule de Saiken » est fait en meme temps dans le meme addon par un autre agent).
ARK_SAIKEN = ARK_SAIKEN or {}
ARK_SAIKEN.LIQUIDE = ARK_SAIKEN.LIQUIDE or {}
local S = ARK_SAIKEN.LIQUIDE
local DOS = "slayn/arkaia/arkaia_saiken/saiken/"
S.T_FONTE = 0.75            -- corps -> flaque
S.T_GLISSE = 2.2            -- glissade la plus longue (puis jaillit ou qu'elle soit)
S.T_CLIC = 0.25             -- clic accepte apres ce temps de glissade (jaillir tout de suite)
S.VIT = 640                 -- vitesse de la flaque (u/s)
S.PORTEE = 1100             -- cible cherchee dans ce rayon
S.D_JAILLIR = 44            -- distance au sol flaque -> cible qui declenche le jaillissement
S.DZ_JAILLIR = 72           -- 18/12 : ecart de hauteur au-dela duquel on ne jaillit pas sous elle (etage du dessus ou du dessous)
S.T_TOUCHE = 0.12           -- jaillissement -> la cible est projetee
S.T_REF0, S.T_REF = 0.32, 0.55   -- reforme : debut apres le jaillissement, duree
S.DEG_CIBLE, S.DEG_AUTOUR, S.R_AUTOUR = 55, 20, 100
S.VZ, S.VH = 470, 90        -- projection de la cible (vertical, dans le sens de la glissade) : ~185 u de haut, 1,6 s en l'air
S.VZ_AUTOUR = 320
S.VUE_FLAQUE = 18           -- hauteur des yeux en flaque

-- etat partage (NW2, lu aussi par la prediction du client) : F = debut de la fonte, E = jaillissement (0 avant), C = cible
function S.Phase(ply)
    local f = ply:GetNW2Float("ArkSkLiqF", 0)
    if f <= 0 then return nil end
    local now = CurTime()
    local e = ply:GetNW2Float("ArkSkLiqE", 0)
    if e > 0 then
        local te = now - e
        if te >= S.T_REF0 + S.T_REF then return nil end
        if te >= S.T_REF0 then return "reforme", te - S.T_REF0 end
        return "jaillit", te
    end
    local t = now - f
    if t < S.T_FONTE then return "fonte", t end
    return "glisse", t - S.T_FONTE
end

-- 19/12/2026 : cote serveur, SetupMove et Move tournaient pour chaque commande de chaque joueur (deux lectures NW2 et un
-- champ du joueur) alors que la flaque est rare. LIQ = les joueurs a regarder : pose par S.Lancer avant la phase, retire
-- quand la phase est finie et la vue rendue. Hors de LIQ, l'ancien chemin ne faisait rien (phase nulle : seul Lancer
-- ecrit ArkSkLiqF > 0, et Jaillir ne sert qu'un joueur lance). Au rechargement : tous les joueurs y entrent, puis en sortent.
local LIQ
if SERVER then
    LIQ = S._liq or setmetatable({}, { __mode = "k" })
    S._liq = LIQ
    for _, p in player.Iterator() do LIQ[p] = true end
end

local BOUTONS = bit.bor(IN_JUMP, IN_DUCK, IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_USE)
hook.Add("SetupMove", "ArkSaiken_Liquide", function(ply, mv)
    if SERVER and not LIQ[ply] then return end
    local ph, t = S.Phase(ply)
    -- yeux au ras du sol tant qu'il est flaque (rendus a la fin)
    local vo = ply.ArkSkLiqVO
    if ph and ph ~= "reforme" then
        if not vo then vo = ply:GetViewOffset() ply.ArkSkLiqVO = vo end
        local k = ph == "fonte" and math.Clamp(t / S.T_FONTE, 0, 1) or 1
        ply:SetViewOffset(LerpVector(k, vo, Vector(0, 0, S.VUE_FLAQUE)))
    elseif ph == "reforme" and vo then
        ply:SetViewOffset(LerpVector(math.Clamp(t / S.T_REF, 0, 1), Vector(0, 0, S.VUE_FLAQUE), vo))
    elseif vo then
        ply:SetViewOffset(vo)
        ply.ArkSkLiqVO = nil
    end
    if not ph then
        if SERVER then LIQ[ply] = nil end
        return
    end
    if SERVER and ph == "glisse" and bit.band(mv:GetButtons(), IN_ATTACK) ~= 0 then ply.ArkSkLiqClic = true end
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(BOUTONS)))
    if ph ~= "glisse" then                                  -- fonte, jaillissement, reforme : sur place
        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)
        local v = mv:GetVelocity()
        mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
    end
end)

-- GLISSADE : deplacement propre (le moteur ne bouge pas le joueur), traces contre le MONDE seulement -> passe sous les gens
local MINS, MAXS = Vector(-14, -14, 2), Vector(14, 14, 20)
local MINS_S, MAXS_S = Vector(-14, -14, 0), Vector(14, 14, 4)
local function Trace(a, b, mi, ma)
    return util.TraceHull({ start = a, endpos = b, mins = mi, maxs = ma, mask = MASK_PLAYERSOLID_BRUSHONLY })
end
function S.Voulu(ply, o, ya, fs, ss, t)
    local y = Angle(0, ya, 0)
    local fw, rt = y:Forward(), y:Right()
    local din = fw * fs + rt * ss
    din.z = 0
    local c = ply:GetNW2Entity("ArkSkLiqC")
    local wish, lim
    if IsValid(c) and (not c:IsPlayer() or c:Alive()) then
        local d = c:GetPos() - o
        d.z = 0
        local l = d:Length()
        if l > 1 then d:Mul(1 / l) end
        if din:LengthSqr() > 1 and l > 160 then din:Normalize() wish = d + din * 0.75 else wish = d end
        lim = l * 9 + 90
    else
        wish = din:LengthSqr() > 1 and din or fw
    end
    wish.z = 0
    wish:Normalize()
    local sp = S.VIT * math.min(1, 0.3 + t * 3.5)
    if lim then sp = math.min(sp, lim) end
    return wish, sp
end
hook.Add("Move", "ArkSaiken_Liquide", function(ply, mv)
    if SERVER and not LIQ[ply] then return end
    local ph, t = S.Phase(ply)
    if ph ~= "glisse" then return end
    local dt = FrameTime()
    local o = mv:GetOrigin()
    local wish, sp = S.Voulu(ply, o, mv:GetMoveAngles().y, mv:GetForwardSpeed(), mv:GetSideSpeed(), t)
    local v = mv:GetVelocity()
    local k = math.min(dt * 9, 1)
    local vx, vy, vz = v.x + (wish.x * sp - v.x) * k, v.y + (wish.y * sp - v.y) * k, v.z
    local tr = Trace(o, o + Vector(vx * dt, vy * dt, 0), MINS, MAXS)
    local np = tr.StartSolid and o or tr.HitPos
    if tr.Hit and not tr.StartSolid then                    -- glisse le long du mur
        local n = tr.HitNormal
        local vv = Vector(vx, vy, 0)
        vv = vv - n * vv:Dot(n)
        vx, vy = vv.x, vv.y
        local t2 = Trace(np, np + Vector(vx, vy, 0) * dt * (1 - tr.Fraction), MINS, MAXS)
        if not t2.StartSolid then np = t2.HitPos end
    end
    local ts = Trace(np + Vector(0, 0, 18), np - Vector(0, 0, 22 + math.max(-vz * dt, 0)), MINS_S, MAXS_S)
    if ts.Hit and not ts.StartSolid then
        np = ts.HitPos
        vz = 0
    else
        vz = vz - 600 * dt
        np = np + Vector(0, 0, vz * dt)
    end
    mv:SetOrigin(np)
    mv:SetVelocity(Vector(vx, vy, vz))
    return true
end)

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_saiken/liquide/cl_liquide.lua")
    util.AddNetworkString("ArkSaiken_Liquide")
    -- reactions de la victime (memes anims que la Bulle-prison : chute 1cmndwn0, releve 1cmndxn0)
    local SEQ_DWN, SEQ_DXN, DWN, DXN = "arkaia_doton_garde_dwn0", "arkaia_doton_garde_dxn0", 1.5667, 0.5333
    local function E_ANIM(c) return IsValid(c) and ARK_SAIKEN.EtatAnim and ARK_SAIKEN.ANIMS_PROXY and ARK_SAIKEN.ANIMS_PROXY[SEQ_DWN] end
    -- TOUT son passe aussi par ArkErm_Son (bande son des films)
    local function Son(e, f, niv, pit, vol)
        if not IsValid(e) then return end
        e:EmitSound(DOS .. f, niv or 80, pit or 100, vol or 1, CHAN_AUTO)
        hook.Run("ArkErm_Son", e, DOS .. f, "jouer", 0)
    end
    local function Evt(nom, ply, cible, p, d)
        net.Start("ArkSaiken_Liquide")
        net.WriteString(nom)
        net.WriteEntity(ply)
        net.WriteEntity(cible or NULL)
        net.WriteVector(p or Vector())
        net.WriteVector(d or Vector())
        net.Broadcast()
    end
    local EN, VOL = {}, {}
    S.EN, S.VOL = EN, VOL
    local function Vivant(b) return IsValid(b) and (b:IsNPC() or (b:IsPlayer() and b:Alive())) end
    -- Arkaia : cibles et degats du serveur (ARK_SAIKEN.CibleValide / Degats, sv_arkaia.lua), sans raccord la regle du kit
    local function Valide(ply, b)
        local V = ARK_SAIKEN.CibleValide
        if V then return V(ply, b) end
        return b ~= ply and (b:IsPlayer() or b:IsNPC()) and Vivant(b)
    end
    -- cible visee : la plus proche du viseur (cone), dans la portee
    function S.Cible(ply)
        local o, f = ply:EyePos(), ply:GetAimVector()
        local best, bs
        for _, b in ipairs(ents.FindInSphere(ply:GetPos(), S.PORTEE)) do
            if Valide(ply, b) then
                local d = b:WorldSpaceCenter() - o
                local l = d:Length()
                d:Normalize()
                local dot = d:Dot(f)
                if dot > 0.6 then
                    local sc = (1 - dot) * 3000 + l * 0.15
                    if not bs or sc < bs then best, bs = b, sc end
                end
            end
        end
        return best
    end
    -- cible (option) : imposee par un harnais de test ; sinon celle qui est visee
    -- cfg (Arkaia) : valeurs du niveau (panel) : degats_cible, degats_autour ; sans cfg : celles du kit
    function S.Lancer(ply, cible, cfg)
        if not IsValid(ply) or not ply:Alive() or EN[ply] then return end
        if not Vivant(cible) or not Valide(ply, cible) then cible = S.Cible(ply) end
        local t = CurTime()
        cfg = istable(cfg) and cfg or {}
        EN[ply] = { f0 = t, cible = cible, cg = ply:GetCollisionGroup(), son = 0,
            deg_cible = tonumber(cfg.degats_cible) or S.DEG_CIBLE, deg_autour = tonumber(cfg.degats_autour) or S.DEG_AUTOUR }
        ply.ArkSkLiqClic = nil
        LIQ[ply] = true                                       -- avant la phase : SetupMove et Move le regardent
        ply:SetNW2Float("ArkSkLiqE", 0)
        ply:SetNW2Entity("ArkSkLiqC", cible or NULL)
        ply:SetNW2Float("ArkSkLiqF", t)
        ply:SetCollisionGroup(COLLISION_GROUP_WEAPON)        -- les autres passent a travers la flaque
        local v0 = ply:GetVelocity()
        ply:SetVelocity(Vector(-v0.x, -v0.y, 0))
        Evt("fonte", ply, cible, ply:GetPos())
        Son(ply, "s_eau.wav", 78, 92, 0.9)
        timer.Simple(0.24, function() if EN[ply] then Son(ply, "s_souffle.wav", 74, 86, 0.7) end end)
        timer.Simple(S.T_FONTE - 0.12, function() if EN[ply] then Son(ply, "s_swing.wav", 76, 92, 0.85) end end)
        hook.Run("ArkErm_Debug", "liquide " .. ply:Nick() .. " fonte, cible " .. tostring(cible))
    end
    local function Fin(ply)
        local e = EN[ply]
        EN[ply] = nil
        if not IsValid(ply) then return end
        ply:SetNW2Float("ArkSkLiqF", 0)
        ply:SetNW2Float("ArkSkLiqE", 0)
        ply:SetNW2Entity("ArkSkLiqC", NULL)
        if e then ply:SetCollisionGroup(e.cg or COLLISION_GROUP_PLAYER) end
        ply.ArkSkLiqClic = nil
    end
    S.Fin = Fin
    -- la victime retombe : chute deja en cours (dwn0 jouee pendant le vol), puis releve
    local function Projeter(ply, b, vz, vh, dir, dmg)
        if ARK_SAIKEN.Degats then                                           -- Arkaia : CombatDamage, identifiant de la technique
            ARK_SAIKEN.Degats(ply, b, dmg, "liquide")
        else
            local d = DamageInfo()
            d:SetAttacker(ply)
            d:SetInflictor(ply)
            d:SetDamage(dmg)
            d:SetDamageType(DMG_ACID)
            b:TakeDamageInfo(d)
        end
        if not Vivant(b) then return end
        b:SetVelocity(Vector(dir.x * vh, dir.y * vh, vz) - b:GetVelocity())
        if b:IsPlayer() then b:SetGroundEntity(NULL) end
        local air = 2 * vz / 600
        local jeton = (b.ArkSkReac or 0) + 1
        b.ArkSkReac = jeton
        b.ArkSkLiqVol = CurTime()
        VOL[b] = { t0 = CurTime(), jeton = jeton, fin = CurTime() + air + 0.35 }
        if E_ANIM(b) then
            ARK_SAIKEN.EtatAnim(b, { seq = SEQ_DWN, t0 = CurTime(), vitesse = DWN / (air + 0.35), boucle = false, fin = 0.12, fout = 0, haut = false })
        end
    end
    function S.Jaillir(ply, e)
        local o = ply:GetPos()
        local c = Vivant(e.cible) and e.cible or nil
        local dir = ply:GetVelocity()
        dir.z = 0
        if dir:LengthSqr() < 100 then dir = Angle(0, ply:EyeAngles().y, 0):Forward() end
        dir:Normalize()
        local P
        -- 18/12 : on ne jaillit que sous une cible au niveau de la flaque et vue d'elle (ni l'etage voisin, ni derriere un mur)
        local V, bas = ARK_SAIKEN.VoitCible, o + Vector(0, 0, 20)
        local function Dessus(b) return math.abs(b:GetPos().z - o.z) < S.DZ_JAILLIR and (not V or V(bas, b)) end
        if c and (c:GetPos() - o):Length2D() <= S.D_JAILLIR + 20 and Dessus(c) then P = c:GetPos()
        else
            P = o + dir * 30
            -- 18/12 : le jaillissement reste du cote de la flaque, pas dans ni derriere le mur qu'elle touche
            if util.TraceLine({ start = bas, endpos = P + Vector(0, 0, 20), mask = MASK_SOLID_BRUSHONLY }).Hit then P = o end
            c = nil
            local bd
            for _, b in ipairs(ents.FindInSphere(P, S.R_AUTOUR)) do       -- sans cible : la plus proche au-dessus de la flaque
                if Valide(ply, b) and Dessus(b) then
                    local dd = (b:GetPos() - P):Length2D()
                    if not bd or dd < bd then c, bd = b, dd end
                end
            end
            if c then P = c:GetPos() end
        end
        e.P, e.dir, e.c, e.tj = P, dir, c, CurTime()
        ply:SetNW2Float("ArkSkLiqE", CurTime())
        Evt("jaillir", ply, c, P, dir)
        Son(ply, "s_eau_choc.wav", 84, 96, 1)
        Son(ply, "s_swing_grand.wav", 82, 100, 0.9)
        hook.Run("ArkErm_Debug", "liquide " .. ply:Nick() .. " jaillit sous " .. tostring(c) .. " " .. tostring(P))
        timer.Simple(S.T_TOUCHE, function()
            if not IsValid(ply) or EN[ply] ~= e then return end
            for _, b in ipairs(ents.FindInSphere(P, S.R_AUTOUR + 40)) do     -- 18/12 : vue depuis le jaillissement (mur, plancher)
                if Valide(ply, b) and (b == c or (b:GetPos() - P):Length2D() <= S.R_AUTOUR) and (not V or V(P + Vector(0, 0, 20), b)) then
                    local h = b:GetPos() - P
                    h.z = 0
                    local hd = h:Length() > 4 and h:GetNormalized() or dir
                    if b == c then Projeter(ply, b, S.VZ, S.VH, dir, e.deg_cible or S.DEG_CIBLE) Son(b, "s_hit.wav", 82, 100, 0.9)
                    else Projeter(ply, b, S.VZ_AUTOUR, 160, hd, e.deg_autour or S.DEG_AUTOUR) end
                end
            end
        end)
        timer.Simple(S.T_REF0, function() if IsValid(ply) and EN[ply] == e then Son(ply, "s_eau.wav", 78, 112, 0.8) end end)
    end
    hook.Add("Think", "ArkSaiken_Liquide", function()
        local t = CurTime()
        for ply, e in pairs(EN) do
            if not IsValid(ply) or not ply:Alive() then Fin(ply)
            elseif e.tj then
                if t - e.tj >= S.T_REF0 + S.T_REF then Fin(ply) end
            else
                local tg = t - e.f0 - S.T_FONTE
                if tg >= 0 then
                    if t >= e.son then                     -- bulles sous la flaque tant qu'elle glisse
                        e.son = t + 1.0
                        Son(ply, "s_grave.wav", 72, 100, 0.6)
                    end
                    local c = e.cible
                    local d = Vivant(c) and c:GetPos() - ply:GetPos()
                    local proche = d and d:Length2D() <= S.D_JAILLIR and math.abs(d.z) < S.DZ_JAILLIR
                    if proche or tg >= S.T_GLISSE or (ply.ArkSkLiqClic and tg >= S.T_CLIC) then S.Jaillir(ply, e) end
                end
            end
        end
        for b, v in pairs(VOL) do
            if not IsValid(b) or not Vivant(b) then VOL[b] = nil
            elseif not v.sol and t - v.t0 > 0.3 and b:IsOnGround() then
                v.sol = true
                Evt("chute", b, NULL, b:GetPos())
                Son(b, "s_eau_choc.wav", 76, 110, 0.6)
                local jeton = v.jeton
                local reste = math.max(v.fin - t, 0.2)
                if E_ANIM(b) then
                    timer.Simple(reste, function()
                        if IsValid(b) and b.ArkSkReac == jeton then ARK_SAIKEN.EtatAnim(b, { seq = SEQ_DXN, t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.25, fout = 0.3, haut = false }) end
                    end)
                    timer.Simple(reste + DXN + 0.05, function()
                        if IsValid(b) and b.ArkSkReac == jeton then ARK_SAIKEN.EtatAnim(b, nil, 0.3) end
                    end)
                end
                VOL[b] = nil
            elseif t - v.t0 > 6 then VOL[b] = nil end
        end
    end)
    -- intouchable tant qu'il est liquide
    hook.Add("EntityTakeDamage", "ArkSaiken_Liquide", function(ent, dmg)
        if ent:IsPlayer() and EN[ent] then dmg:SetDamage(0) return true end
    end)
    -- Arkaia : les degats de combat et des techniques passent par ARK_PreDamageAbsorb (CombatDamage), pas tous par
    -- EntityTakeDamage : la flaque est intouchable sur les deux chemins
    hook.Add("ARK_PreDamageAbsorb", "ArkSaiken_Liquide", function(ent)
        if IsValid(ent) and ent:IsPlayer() and EN[ent] then return true end
    end)
    hook.Add("GetFallDamage", "ArkSaiken_Liquide", function(p)
        if (p.ArkSkLiqVol or 0) > CurTime() - 5 then return 0 end
    end)
    hook.Add("ArkMudras_Bloquer", "ArkSaiken_Liquide", function(p) if EN[p] then return "liquide" end end)
    hook.Add("PlayerDeath", "ArkSaiken_Liquide", function(p) Fin(p) VOL[p] = nil end)
    hook.Add("PlayerSpawn", "ArkSaiken_Liquide", function(p) Fin(p) VOL[p] = nil end)
    hook.Add("PlayerDisconnected", "ArkSaiken_Liquide", function(p) EN[p] = nil VOL[p] = nil end)
    concommand.Add("ark_saiken_liquide", function(ply)
        if not ARK_SAIKEN.COMMANDES_BANC then return end                    -- Arkaia : essai du banc seulement
        if IsValid(ply) and not ply:IsSuperAdmin() and not game.SinglePlayer() then return end
        S.Lancer(IsValid(ply) and ply or player.GetHumans()[1])
    end)
    return
end

include("ark_saiken/liquide/cl_liquide.lua")

