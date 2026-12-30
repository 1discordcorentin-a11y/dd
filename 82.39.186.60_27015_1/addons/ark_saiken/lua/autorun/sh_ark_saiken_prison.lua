-- oink.industries
-- lua source: addons/ark_saiken/lua/autorun/sh_ark_saiken_prison.lua
-- 26/11 V2 (Toshi : « la bulle vient vers toi et en gros tu l'amenes ou tu veux ... c'est un grab », « faut une anim pour le frero a
-- l interieur ») : la bulle attrapee revient se coller a cote de Saiken et le suit (saisie) ; la personne enfermee a l'anim de la prison Suiton.
-- sh_ark_saiken_prison.lua (26/11/2026) : Saiken rang C « Bulle-prison » (choisi par Toshi, idee S4) : Saiken souffle une grosse
-- bulle qui file sur la cible visee et l'enferme ; la bulle monte, Saiken la promene a la visee (la cible flotte dedans, l'acide
-- la ronge), puis elle eclate (gerbe d'acide, la cible retombe). Rendu = celui des Bulles explosives (sh_ark_saiken_bulles.lua).
ARK_SAIKEN = ARK_SAIKEN or {}
ARK_SAIKEN.PRISON = ARK_SAIKEN.PRISON or {}
local S = ARK_SAIKEN.PRISON
local DOS = "slayn/arkaia/arkaia_saiken/saiken/"
S.R = 48                    -- rayon de la bulle autour de la cible
S.T_VOL = 0.42              -- vol de la bulle jusqu'a la cible
S.T_RETOUR = 0.65           -- la bulle revient se coller devant Saiken
S.T_TENUE = 5.0             -- duree totale dans la bulle avant l'eclat
S.GAUCHE, S.AVANT, S.HAUT = 100, 10, 64   -- bulle tenue A GAUCHE de Saiken (un peu en avant), centre a cette hauteur au-dessus de ses pieds
-- 26/11 : la personne enfermee a EXACTEMENT l'anim de la prison Suiton (pc8) : touche Storm 1cmnsta0 jouee au ralenti (flotte et
-- se debat lentement), puis a l'eclatement chute 1cmndwn0 et releve 1cmndxn0 (anims/saiken_reactions.lua, proxy du kit)
local SEQ_STA, SEQ_DWN, SEQ_DXN, DWN, DXN = "arkaia_doton_garde_sta0", "arkaia_doton_garde_dwn0", "arkaia_doton_garde_dxn0", 1.5667, 0.5333
if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("ArkSaiken_Prison")
    local function Son(e, f, niv, pit, vol)
        e:EmitSound(DOS .. f, niv or 80, pit or 100, vol or 1, CHAN_AUTO)
        hook.Run("ArkErm_Son", e, DOS .. f, "jouer", 0)
    end
    local function Evt(nom, ply, cible, p, v)
        net.Start("ArkSaiken_Prison")
        net.WriteString(nom)
        net.WriteEntity(ply)
        net.WriteEntity(cible or NULL)
        net.WriteVector(p or Vector())
        net.WriteFloat(v or 0)
        net.Broadcast()
    end
    local EN = {}            -- cible -> etat
    local function E_ANIM(c) return IsValid(c) and ARK_SAIKEN.EtatAnim and ARK_SAIKEN.ANIMS_PROXY and ARK_SAIKEN.ANIMS_PROXY[SEQ_STA] end
    S.EN = EN
    -- Arkaia : cibles et degats du serveur (ARK_SAIKEN.CibleValide / Degats, sv_arkaia.lua), sans raccord la regle du kit
    local function Valide(ply, b)
        local V = ARK_SAIKEN.CibleValide
        if V then return V(ply, b) end
        return b ~= ply and (b:IsPlayer() or b:IsNPC()) and (not b:IsPlayer() or b:Alive())
    end
    local function Degats(ply, b, dmg)
        if ARK_SAIKEN.Degats then return ARK_SAIKEN.Degats(ply, b, dmg, "prison") end
        local d = DamageInfo()
        d:SetAttacker(IsValid(ply) and ply or b)
        d:SetInflictor(IsValid(ply) and ply or b)
        d:SetDamage(dmg)
        d:SetDamageType(DMG_ACID)
        b:TakeDamageInfo(d)
    end
    -- Il faut voir la cible (17/12/2026) : le cone des bulles ne regarde pas les murs, la prison attrapait au travers.
    -- Le centre ou la tete suffit : un muret a mi-corps ne protege pas.
    local function Vue(ply, b)
        local o = ply:EyePos()
        for _, p in ipairs({ b:WorldSpaceCenter(), b:EyePos() }) do
            if not util.TraceLine({ start = o, endpos = p, mask = MASK_SOLID_BRUSHONLY }).Hit then return true end
        end
        return false
    end
    -- cfg (Arkaia) : valeurs du niveau (panel) : degats_acide (toutes les 0,45 s), degats_eclat (la cible), degats_autour,
    -- duree (tenue dans la bulle) ; sans cfg : celles du kit. La tenue passe par ARK_CC (« stuck ») : tenacite et immunites
    -- la raccourcissent ou la refusent (la bulle eclate alors tout de suite, sans degats).
    function S.Lancer(ply, cfg)
        if not IsValid(ply) or not ply:Alive() then return end
        cfg = istable(cfg) and cfg or {}
        local L = ARK_SAIKEN.BULLES and ARK_SAIKEN.BULLES.Cibles and ARK_SAIKEN.BULLES.Cibles(ply) or {}
        local cible
        for i = 1, #L do
            local b = L[i][1]
            if IsValid(b) and not EN[b] and Vue(ply, b) then cible = b break end
        end
        Son(ply, "s_souffle.wav", 80, 110, 0.8)
        if not IsValid(cible) then
            Evt("rate", ply, NULL, ply:EyePos() + ply:GetAimVector() * 520, S.T_VOL)
            return
        end
        Evt("lancer", ply, cible, ply:EyePos(), S.T_VOL)
        timer.Simple(S.T_VOL, function()
            if not IsValid(ply) or not IsValid(cible) or (cible:IsPlayer() and not cible:Alive()) then return end
            if EN[cible] or not Valide(ply, cible) then return end          -- Arkaia : deja tenue, ou devenue invalide en vol
            local c = cible:WorldSpaceCenter()
            local tenue = tonumber(cfg.duree) or S.T_TENUE
            if ARK_SAIKEN.Controle then
                tenue = ARK_SAIKEN.Controle(cible, "stuck", tenue, ply)
                if not tenue or tenue < 0.3 then Evt("eclat", ply, cible, c, S.R) return end
            end
            EN[cible] = { ply = ply, t0 = CurTime(), c = c, c0 = c, dmg = 0, tenue = tenue,
                acide = tonumber(cfg.degats_acide) or 4, eclat = tonumber(cfg.degats_eclat) or 30, autour = tonumber(cfg.degats_autour) or 15 }
            if E_ANIM(cible) then ARK_SAIKEN.EtatAnim(cible, { seq = SEQ_STA, t0 = CurTime(), vitesse = 1.4 / (tenue + 0.25), boucle = false, fin = 0.2, fout = 0, haut = false }) end
            Son(cible, "s_eau_choc.wav", 84, 128, 0.9)
            Son(cible, "s_eau.wav", 80, 96, 0.8)
        end)
    end
    local function Liberer(cible, e, eclat)
        EN[cible] = nil
        if not IsValid(cible) then return end
        cible.ArkSkPrisonFin = CurTime()
        if ARK_SAIKEN.FinControle then ARK_SAIKEN.FinControle(cible, "stuck") end   -- Arkaia : la tenue s'arrete avec la bulle
        if E_ANIM(cible) then
            if not (eclat and (not cible:IsPlayer() or cible:Alive())) then ARK_SAIKEN.EtatAnim(cible, nil, 0.2)
            else
                -- retombe : chute puis releve (comme la prison Suiton)
                local jeton = (cible.ArkSkReac or 0) + 1
                cible.ArkSkReac = jeton
                ARK_SAIKEN.EtatAnim(cible, { seq = SEQ_DWN, t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.15, fout = 0, haut = false })
                timer.Simple(DWN - 0.05, function()
                    if IsValid(cible) and cible.ArkSkReac == jeton then ARK_SAIKEN.EtatAnim(cible, { seq = SEQ_DXN, t0 = CurTime(), vitesse = 1, boucle = false, fin = 0.25, fout = 0.3, haut = false }) end
                end)
                timer.Simple(DWN + DXN + 0.05, function()
                    if IsValid(cible) and cible.ArkSkReac == jeton then ARK_SAIKEN.EtatAnim(cible, nil, 0.3) end
                end)
            end
        end
        if eclat then
            local p = e.c
            Evt("eclat", e.ply, cible, p, S.R)
            sound.Play(DOS .. "s_boum.wav", p, 88, 112, 0.9)
            sound.Play(DOS .. "s_eau_choc.wav", p, 84, 120, 0.9)
            local es = IsValid(cible) and cible or game.GetWorld()          -- 26/11 : eclat releve par les films (avant : muet a l'ecran)
            hook.Run("ArkErm_Son", es, DOS .. "s_boum.wav", "jouer", 0)
            hook.Run("ArkErm_Son", es, DOS .. "s_eau_choc.wav", "jouer", 0)
            for _, b in ipairs(ents.FindInSphere(p, S.R * 2.2)) do
                if Valide(e.ply, b) then Degats(e.ply, b, b == cible and (e.eclat or 30) or (e.autour or 15)) end
            end
        end
    end
    hook.Add("Think", "ArkSaiken_Prison", function()
        local t = CurTime()
        for cible, e in pairs(EN) do
            if not IsValid(cible) or (cible:IsPlayer() and not cible:Alive()) or not IsValid(e.ply) then
                Liberer(cible, e, false)
            else
                local a = t - e.t0
                if a >= (e.tenue or S.T_TENUE) then
                    Liberer(cible, e, true)
                else
                    -- point tenu : A GAUCHE de Saiken (26/11 : « la bulle soit sur la gauche ... elle le suit sur sa gauche
                    -- constamment ... la bulle ne touche jamais l'utilisateur ») ; d'abord la bulle revient vers lui en passant par sa gauche
                    local ya = Angle(0, e.ply:EyeAngles().y, 0)
                    local gauche, avant = -ya:Right(), ya:Forward()
                    local po = e.ply:GetPos()
                    local tenu = po + gauche * S.GAUCHE + avant * S.AVANT + Vector(0, 0, S.HAUT)
                    local but
                    if a < S.T_RETOUR then
                        local k = a / S.T_RETOUR
                        k = k * k * (3 - 2 * k)
                        but = e.c0 + (tenu - e.c0) * k + gauche * (70 * math.sin(3.1416 * k)) + Vector(0, 0, 40 * math.sin(3.1416 * k))
                    else
                        but = e.c + (tenu - e.c) * math.min(FrameTime() * 12, 1)
                    end
                    -- petite houle de la bulle
                    but = but + Vector(0, 0, 4 * math.sin(a * 3.1))
                    -- jamais sur Saiken : ecartee si elle s'approche trop (distance au sol entre son axe et le centre de la bulle)
                    local dx, dy = but.x - po.x, but.y - po.y
                    local dh = math.sqrt(dx * dx + dy * dy)
                    local mini = S.R + 34
                    if dh < mini then
                        if dh < 1 then dx, dy, dh = gauche.x, gauche.y, 1 end
                        but.x, but.y = po.x + dx / dh * mini, po.y + dy / dh * mini
                    end
                    e.c = but
                    -- la cible flotte au centre de la bulle (corrige sa vitesse, sans changer son type de mouvement)
                    local cc = cible:WorldSpaceCenter()
                    local vel = (but - cc) * 9
                    cible:SetVelocity(vel - cible:GetVelocity())
                    if cible:IsPlayer() then cible:SetGroundEntity(NULL) end
                    -- l'acide ronge
                    if t >= (e.prochain or 0) then
                        e.prochain = t + 0.45
                        Degats(e.ply, cible, e.acide or 4)
                    end
                end
            end
        end
    end)
    hook.Add("GetFallDamage", "ArkSaiken_Prison", function(p)
        if (p.ArkSkPrisonFin or 0) > CurTime() - 3 then return 0 end
    end)
    hook.Add("PlayerDeath", "ArkSaiken_Prison", function(p) EN[p] = nil end)
    -- Arkaia : changement de perso ou deconnexion du lanceur/de la cible : la bulle lache (sv_arkaia.lua)
    function S.Arreter(p)
        for cible, e in pairs(EN) do
            if cible == p or e.ply == p then Liberer(cible, e, false) end
        end
    end
    hook.Add("PlayerDisconnected", "ArkSaiken_Prison", function(p) S.Arreter(p) end)
    concommand.Add("ark_saiken_prison", function(ply)
        if not ARK_SAIKEN.COMMANDES_BANC then return end                    -- Arkaia : essai du banc seulement
        if IsValid(ply) and not ply:IsSuperAdmin() and not game.SinglePlayer() then return end
        S.Lancer(IsValid(ply) and ply or player.GetHumans()[1])
    end)
    return
end

-- ================================================================== CLIENT
local K = ARK_SAIKEN.K
local L, H = K.L, K.H
local sin, cos, exp, min, max = math.sin, math.cos, math.exp, math.min, math.max
local Z = Vector(0, 0, 1)
-- fausse entite pour reutiliser le dessin des Bulles explosives
local function Faux(g, R) return { GetGraine = function() return g end, GetRayon = function() return R end } end
local EV = {}
EV.lancer = function(ply, cible, p0, tv)
    local B = ARK_SAIKEN.BULLES
    if B and B.EV and B.EV.souffle then pcall(B.EV.souffle, ply, p0, IsValid(ply) and ply:GetAimVector() or Z, 0.45) end
    -- 12/12 (Toshi : « au lieu de cracher, il fait je jette les cles, une anim de base GMod ») : plus de geste GMod ; le crachat
    -- est l'anim de lancer jouee apres les signes (ark_mudras/sh_lancers.lua, suiton D/C).
    local g = (IsValid(cible) and cible:EntIndex() or 7) * 13 % 97
    local fe = Faux(g, S.R)
    local dep = IsValid(ply) and (ply:EyePos() + ply:GetAimVector() * 20 - Z * 4) or p0
    local cp = dep
    K.Ajouter({ dur = tv + S.T_TENUE + 0.1, dessin = function(t, cam)
        if not IsValid(cible) then return end
        local c = cible:WorldSpaceCenter()
        local pos, vel
        if t < tv then
            local k = t / tv
            k = 1 - (1 - k) * (1 - k)
            pos = dep + (c - dep) * k + Z * (40 * sin(3.1416 * k))
            vel = (c - dep) / tv
        else
            pos = c + Z * 2
            vel = (pos - cp) / max(FrameTime(), 0.001)
        end
        cp = pos
        -- la bulle gonfle pendant le vol (le dessin des bulles fait la mise a l'echelle avec t), garde sa taille ensuite
        local tb = t < tv and t * 0.55 or (tv * 0.55 + (t - tv) * 1.4)
        if t > tv + S.T_TENUE - 0.25 then                                -- se tend juste avant d'eclater
            local k = L(tv + S.T_TENUE - 0.25, tv + S.T_TENUE, t)
            fe = Faux(g, S.R * (1 + 0.10 * k + 0.04 * sin(t * 70) * k))
        end
        if t >= tv and t < tv + 0.3 and not fe.choc then
            fe.choc = true
            K.Secouer(1.8, 0.2)
        end
        pcall(B.Dessiner, fe, tb, cam, pos, vel * (t < tv and 1 or 0.35))
    end })
end
EV.rate = function(ply, cible, p, tv)
    local B = ARK_SAIKEN.BULLES
    if B and B.EV and B.EV.souffle then pcall(B.EV.souffle, ply, ply:EyePos(), ply:GetAimVector(), 0.45) end
    local dep = IsValid(ply) and ply:EyePos() or p
    local fe = Faux(31, S.R * 0.7)
    K.Ajouter({ dur = tv + 0.05, dessin = function(t, cam)
        local k = t / tv
        pcall(B.Dessiner, fe, t * 0.55, cam, dep + (p - dep) * k, (p - dep) / tv)
    end })
    timer.Simple(tv, function() if B and B.EV and B.EV.eclat then pcall(B.EV.eclat, NULL, p, Z, S.R * 0.7) end end)
end
EV.eclat = function(ply, cible, p, R)
    local B = ARK_SAIKEN.BULLES
    if B and B.EV and B.EV.eclat then pcall(B.EV.eclat, NULL, p, Z, R) end
    K.Secouer(3.2, 0.3)
end
net.Receive("ArkSaiken_Prison", function()
    local nom, ply, cible, p, v = net.ReadString(), net.ReadEntity(), net.ReadEntity(), net.ReadVector(), net.ReadFloat()
    if EV[nom] then K.AvecTech("saiken:prison", EV[nom], ply, cible, p, v) end    -- 08/12 : surveillance FPS (cl_sk.lua)
end)

