-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/tempete_kunai.lua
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

local E = ARK_MINATO
local C = "tempete_kunai"
local EU = 0.453
local M = "arkaia_hirai_minato_m1_"
local B = "arkaia_m_beaten_"
local PA = "arkaia_minato_asc_"
local MDL_ANIMS = "models/slayn/arkaia/arkaia_minato/anims/arkaia_minato_anims.mdl"
local LANCER_ANIM = "arkaia_minato_csk_itmcgd"
local FX_COUP, FX_COUPE = "arkaia_minato_hirai_coup_fort", "arkaia_minato_hirai_coup_kunai"
local FX_SOL, FX_TRAINEE, FX_TRAINEE_FIN = "arkaia_minato_asc_sol", "arkaia_minato_asc_trainee", "arkaia_minato_asc_trainee_fin"
game.AddParticles("particles/arkaia_minato_hirai_impacts.pcf")
game.AddParticles("particles/arkaia_minato_asc_fx.pcf")
game.AddParticles("particles/arkaia_minato_asc_doton.pcf")
local FX_DOTON = "arkaia_minato_asc_doton"
for _, s in ipairs({ FX_COUP, FX_COUPE, FX_SOL, FX_TRAINEE, FX_TRAINEE_FIN, FX_DOTON }) do ARK_AA.PrecacheSysteme(s) end

local CFG = {

    t_lacher = 6 / 30, contact = 100 * EU, centre = 88 * EU,
    passes = {
        { M .. "2fou_cmb04d", 0.40, "S_PL_SE_throw_katana_00", "S_PL_SE_hit_punch_01" },
        { M .. "2fou_cmb05d", 0.30, "S_PL_SE_swing_small_00", "S_PL_SE_hit_punch_00" },
        { M .. "2fou_cmb03d", 0.22, "S_PL_SE_swing_small_00", "S_PL_SE_hit_kick_01" },
    },

    cone = 22, portee = 2200 * EU, zone = 1400 * EU, max_cibles = 6,
    couronnes = { { n = 10, r = 1.0, dy = 0 }, { n = 6, r = 0.5, dy = 30 } },
    vol = 0.34, ecart_lancer = 0.012, arc = 70,

    t_rafale = 0.80, periode = 0.28, t_touche = 0.19, rate = 1.4,
    passes_n = 8, pas_kunai = 5,
    degats_passe = 40, degats_final = 130,
    t_final = 3.04, t_plongeon = 0.12, v_chute = 900, t_chute_finale = 0.16,

    lever = 140, t_lever = 0.25, lever_min = 40, v_air = PA .. "dga2", v_tombe = PA .. "fal0", poing_ventre = Vector(-15, 0, 27),
    tenue_poing = 0.08, retard_vue = 1.0,
    onde_final = 1.15, doton_final = 1.3, onde_cible = 0.32, postfx_force = 0.9, postfx_couleur = Color(255, 228, 70),
    dessus = { -76, 170 },

    t_effacer = 4.00, duree = 4.40, t_retour = 0.25,

    rem_duree = 0.24,
    v_ecrase = PA .. "col0", v_sol = PA .. "kno0", v_releve = PA .. "dxn0", t_sol_kno = 0.55, t_sol_releve = 0.95,
    recharge_rate = 5, ralenti = 0.5,
    echelle_flash = 0.35, echelle_flash_final = 0.6,
    main_pos = Vector(1, -2.6, 0), main_ang = Angle(90, 0, 0),
}
E.TK_CFG = CFG

local DUREES = { [LANCER_ANIM] = 0.7667, [PA .. "col0"] = 0.9667, [PA .. "kno0"] = 1.6333, [PA .. "dxn0"] = 0.5333 }
local function Enregistrer()
    if not (ARK_AA and ARK_AA.Config) then return end
    local K = ARK_AA.Config
    K.MODELES_ANIM = K.MODELES_ANIM or {}
    if not table.HasValue(K.MODELES_ANIM, MDL_ANIMS) then table.insert(K.MODELES_ANIM, MDL_ANIMS) end
    ARK_AA.DureeSeq = ARK_AA.DureeSeq or {}
    for k, v in pairs(DUREES) do if not ARK_AA.DureeSeq[k] then ARK_AA.DureeSeq[k] = v end end
    if CLIENT and K.FX_PCF_DISPO then
        K.MINATO_SENKO = K.MINATO_SENKO or {}
        for _, s in ipairs({ FX_SOL, FX_TRAINEE, FX_TRAINEE_FIN, FX_COUP, FX_COUPE }) do
            K.FX_PCF_DISPO[s] = true
            K.MINATO_SENKO[s] = true
        end
    end
end
Enregistrer()
hook.Add("Initialize", "ArkMin_TKEnreg", function() Enregistrer() end)
hook.Add("InitPostEntity", "ArkMin_TKEnreg", function() Enregistrer() end)

local K = E.KUNAI_HIRAI
local Lancer, Effacer, Liberer

if SERVER then
local POSE, SUIT_POS = 0, 2
local function FxAA(sys, mode, suivi, wpos, wang, duree)
    if util.NetworkStringToID("ark_aa_fxn") == 0 then return E.FxLibre(sys, wpos, wang, duree, 1) end
    local lpos = mode ~= POSE and IsValid(suivi) and (wpos - (suivi:GetPos() + Vector(0, 0, CFG.centre))) or Vector(0, 0, 0)
    net.Start("ark_aa_fxn")
        net.WriteString(sys)
        net.WriteString("")
        net.WriteUInt(mode, 2)
        net.WriteEntity(mode ~= POSE and suivi or NULL)
        net.WriteVector(lpos)
        net.WriteAngle(wang)
        net.WriteVector(wpos)
        net.WriteAngle(wang)
        net.WriteFloat(duree or 1.5)
    local rf = RecipientFilter()
    rf:AddPVS(wpos)
    net.Send(rf)
end
E.TK_FxAA = FxAA

local function Dbg(s) hook.Run(E.PREFIXE .. "_Debug", s) end
local function SonAA(ent, nom, vol)
    local f = "ark_aa/" .. nom .. ".wav"
    if ARK_AA and ARK_AA.EmettreSon then ARK_AA.EmettreSon(ent, f, 100, vol or 0.5) else ent:EmitSound(f, 80, 100, vol or 0.5) end
end
local function SonCSK(pos, f)
    local ch = E.CheminSon("csk_eventail", f)
    sound.Play(ch, pos, 75, 100, 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), ch, "jouer")
end

local function Visible(e, v)
    if not IsValid(e) then return end
    e:SetNoDraw(not v)
    local a = e:IsPlayer() and e:GetActiveWeapon()
    if IsValid(a) then a:SetNoDraw(not v) end
end

local function Libre(e, pos, filtre)
    local mins, maxs = e:OBBMins(), e:OBBMaxs()
    local tr = util.TraceHull({ start = pos, endpos = pos, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID, filter = filtre })
    return not tr.StartSolid and not tr.AllSolid
end

local function Place(ply, cible, y)
    local mins, maxs = ply:GetHull()
    local filtre = { ply, cible }
    local base = cible:GetPos()
    local depart = base + Vector(0, 0, 8)
    local cc = cible:WorldSpaceCenter()
    for _, r in ipairs({ CFG.contact, CFG.contact + 14, CFG.contact + 30 }) do
        for _, da in ipairs({ 0, 25, -25, 50, -50, 80, -80, 115, -115, 150, -150, 180 }) do
            local voulu = base + Angle(0, y + da, 0):Forward() * r + Vector(0, 0, 2)
            local tr = util.TraceHull({ start = depart, endpos = voulu, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID, filter = filtre })
            local p = tr.StartSolid and voulu or tr.HitPos
            if (p - base):Length2D() >= CFG.contact - 8 and Libre(ply, p, filtre) then
                local vue = util.TraceLine({ start = cc, endpos = p + Vector(0, 0, 36), mask = MASK_SOLID_BRUSHONLY })
                if not vue.Hit then return p, da end
            end
        end
    end
end

local function PointKunai(centre, y, r)
    local dir = Angle(0, y, 0):Forward()
    local h = Vector(0, 0, 40)
    local tr = util.TraceLine({ start = centre + h, endpos = centre + h + dir * r, mask = MASK_SOLID_BRUSHONLY })
    local p = tr.Hit and (tr.HitPos - dir * 14) or (centre + h + dir * r)
    local sol = util.TraceLine({ start = p, endpos = p - Vector(0, 0, 260), mask = MASK_SOLID_BRUSHONLY })
    if sol.Hit and not sol.StartSolid then return sol.HitPos, true end
    return p - h, false
end

local function PointsZone(centre, base)
    local pts = {}
    for _, cz in ipairs(CFG.couronnes) do
        for k = 0, cz.n - 1 do
            local y = base + cz.dy + k * 360 / cz.n
            local fin, sol = PointKunai(centre, y, CFG.zone * cz.r)
            pts[#pts + 1] = { pos = fin, sol = sol, y = y }
        end
    end
    return pts
end

local function Trait(ctx, a, b, t, duree)
    local k = E.Kunai({ lanceur = ctx.ply, pos = a, dir = (b - a):GetNormalized(), vitesse = 0, echelle = 0.01, vie = t + duree + 1 })
    if not IsValid(k) then return end
    k:SetPlante(true)
    ctx:Posseder(k)
    local id = ctx:Fx(K.trainees.csk, { ent = k, libre = true, cp1 = 1 })
    local n = math.max(2, math.floor(duree / engine.TickInterval()))
    for i = 1, n do
        timer.Simple(t + duree * i / n, function() if IsValid(k) then k:SetPos(LerpVector(i / n, a, b)) end end)
    end

    timer.Simple(t + duree + 0.05, function() ctx:FxArretProjectile(id, CFG.trait_fondu or 0.15) end)
    SafeRemoveEntityDelayed(k, t + duree + 0.8)
end

local function LancerKunai(ctx, base)
    local ply = ctx.ply
    local a = ply:EyeAngles()
    local main = ply:GetShootPos() + a:Forward() * 30 + a:Right() * 10 - a:Up() * 12
    ctx.kunais = {}
    ctx.t_lacher0 = CurTime()
    SonCSK(main, "s_pl_se_throw_kunai_00.wav")
    local vols = {}
    for k, pt in ipairs(ctx.pts) do
        local t0 = (k - 1) * CFG.ecart_lancer
        timer.Simple(t0, function()
            if not ctx:Actif() then return end

            local kn = E.KunaiHirai(ctx, { trainee = "saisie", lanceur = ply, pos = main, dir = (pt.pos - main):GetNormalized(), vitesse = 0, vie = 7 })
            if not IsValid(kn) then return end
            kn:SetPlante(true)
            ctx:Posseder(kn)
            ctx.kunais[k] = { ent = kn, pos = pt.pos, y = pt.y }
            if k % 4 == 0 then SonCSK(main, "s_kunai_swing.wav") end
            vols[#vols + 1] = { kn = kn, k = k, pt = pt, tA = CurTime() }
        end)
    end
    local nom = "ArkMin_TKZ_" .. ply:EntIndex()
    timer.Create(nom, engine.TickInterval(), 0, function()
        if not ctx:Actif() then timer.Remove(nom) return end
        local t = CurTime()
        for i = #vols, 1, -1 do
            local v = vols[i]
            local kn, fin = v.kn, v.pt.pos
            if not IsValid(kn) then table.remove(vols, i) else
                local s = math.min((t - v.tA) / CFG.vol, 1)
                local d = (fin - main) + Vector(0, 0, CFG.arc * 4 * (1 - 2 * s))
                if s < 1 then
                    kn:SetPos(LerpVector(s, main, fin) + Vector(0, 0, CFG.arc * 4 * s * (1 - s)))
                    kn:SetAngles(d:Angle())
                else
                    table.remove(vols, i)

                    local dh = Vector(d.x, d.y, 0)
                    if dh:LengthSqr() < 0.01 then dh = Vector(1, 0, 0) end
                    dh:Normalize()
                    local dd = v.pt.sol and (dh * 0.35 - Vector(0, 0, 1)):GetNormalized() or dh
                    kn:SetAngles(dd:Angle())
                    kn:SetPos(fin - dd * K.Recul(6))
                    if kn.ArkTrainee then ctx:FxArretProjectile(kn.ArkTrainee, 0.25) kn.ArkTrainee = nil end
                    if v.k % 3 == 0 then SonCSK(fin, "s_kunai_hitwall.wav") end
                end
            end
        end
        if #vols == 0 and t > ctx.t_lacher0 + #ctx.pts * CFG.ecart_lancer + 0.05 then timer.Remove(nom) end
    end)
end

local AVANT = { B .. "upfront_head", B .. "stagger_belly" }
local function Reaction(cible, depuis, i)
    local y = (depuis - cible:GetPos()):Angle().y
    local rel = math.AngleDifference(y, cible:EyeAngles().y)
    local seq
    if math.abs(rel) <= 50 then seq = AVANT[(i % 2) + 1]
    elseif rel > 50 and rel < 130 then seq = B .. "left"
    elseif rel < -50 and rel > -130 then seq = B .. "right"
    else seq = B .. "stagger_belly" end
    ARK_AA.JouerAnim(cible, seq, 1, 0, false, 0.08, 0.25)
    return seq
end

local function Impact(cible, depuis, type, att)
    local c = cible:WorldSpaceCenter()

    if E.ImpactCoup then pcall(E.ImpactCoup, cible, c, type, att) return true end
    return false
end

local function Remanent(c, pos, seq, off, vers, duree)
    if not E.Remanent then return end
    local v = (IsValid(vers) and vers:GetPos() or pos) - pos
    v.z = 0
    local lacet = v:LengthSqr() > 1 and v:Angle().y or c.ply:EyeAngles().y
    duree = duree or CFG.rem_duree
    E.Remanent(c.ply, pos, lacet, seq, CFG.rate, off, duree)
    c:Apres(duree, function(c2) E.FlashM1(c2, "depart", pos, lacet, CFG.echelle_flash) end)
    return lacet
end

function Effacer(ctx)
    if IsValid(ctx.ply) then timer.Remove("ArkMin_TKZ_" .. ctx.ply:EntIndex()) end
    for _, e in pairs(ctx.kunais or {}) do if IsValid(e.ent) then e.ent:Remove() end end
    ctx.kunais = {}
end

function Liberer(ctx)
    local ply = ctx.ply
    if IsValid(ply) then
        Visible(ply, true)
        ply:RemoveEffects(EF_NOINTERP)
        ARK_AA.Gravite(ply, 1)
        ply.ArkMin_TKInvul = nil
        ply.ArkAA_Intouchable = nil
    end
    for _, e in ipairs(ctx.ralentis or {}) do if IsValid(e) then ARK_AA.Ralentir(e, 1) end end
    ctx.ralentis = nil
    if IsValid(ply) and ctx.groupe0 then ply:SetCollisionGroup(ctx.groupe0) ctx.groupe0 = nil end
    for e in pairs(ctx.en_l_air or {}) do if IsValid(e) then ARK_AA.Gravite(e, 1) end end
end

local function Vivantes(c)
    local out = {}
    for _, e in ipairs(c.cibles or {}) do
        if IsValid(e) and e:Alive() and (e:GetPos() - c.centre):Length2D() <= CFG.zone + 160 then out[#out + 1] = e end
    end
    return out
end

local function CoteKunai(c, cible, i, j)
    local idx = ((i * CFG.pas_kunai + (j - 1) * 3) % #c.pts) + 1
    local kn = c.kunais and c.kunais[idx]
    local kp = kn and kn.pos or c.pts[idx].pos
    local v = kp - cible:GetPos()
    v.z = 0
    return v:LengthSqr() > 1600 and v:Angle().y or c.pts[idx].y, kn
end

local function Passe(c, i)
    local ply = c.ply
    local cibles = Vivantes(c)
    if #cibles == 0 then c:Fin("cibles perdues", true) return end
    local jr = ((i - 1) % #cibles) + 1
    local p = CFG.passes[((i - 1) % #CFG.passes) + 1]
    local off = math.max(0, p[2] - CFG.t_touche * CFG.rate)
    local frappes = {}
    for j, cible in ipairs(cibles) do
        local y, kn = CoteKunai(c, cible, i, j)
        if j == jr then
            local dest = Place(ply, cible, y)
            if dest then
                local depart = ply:GetPos()
                for _, s in ipairs({ "S_PL_SE_shunshin_02", "S_dash", "Minato_Jump_Vanish" }) do E.SonM1(ply, s) end
                E.FlashM1(c, "depart", depart, ply:EyeAngles().y, i > 1 and CFG.echelle_flash or nil)
                Visible(ply, false)
                ply:SetPos(dest)
                ply:SetLocalVelocity(Vector(0, 0, 0))
                ARK_AA.Arreter(ply)
                local cc = cible:WorldSpaceCenter() - Vector(0, 0, 30 * EU)
                local a = (cc - (dest + Vector(0, 0, CFG.centre))):Angle()
                ply:SetEyeAngles(Angle(math.Clamp(math.NormalizeAngle(a.p), -89, 89), a.y, 0))
                hook.Run(E.PREFIXE .. "_Warp", ply, depart, dest)

                ARK_AA.JouerAnim(ply, p[1], CFG.rate, off, false, 0.10, 0.08)

                if i > 1 then Remanent(c, depart, p[1], off, c.derniere) end
                c:Main(K.modele, CFG.periode + 0.1, CFG.main_pos, CFG.main_ang)

                if kn and IsValid(kn.ent) then Trait(c, kn.pos + Vector(0, 0, CFG.centre), dest + Vector(0, 0, CFG.centre), 0, 0.06) end
                c:Apres(0.02, function(c2) E.FlashM1(c2, "arrivee", ply:GetPos(), ply:EyeAngles().y, CFG.echelle_flash) end)
                c:Apres(0.14, function() Visible(ply, true) end)
                c:Apres(CFG.t_touche - 0.09, function() E.SonM1(ply, p[3]) end)
                c.derniere = cible
                frappes[#frappes + 1] = { cible = cible }
            end
        else

            local rp = Place(ply, cible, y)
            if rp then
                local lac = Remanent(c, rp, p[1], off, cible)
                E.FlashM1(c, "arrivee", rp, lac or 0, CFG.echelle_flash)
                frappes[#frappes + 1] = { cible = cible, depuis = rp }
            end
        end
    end
    c:Apres(CFG.t_touche, function(c2)
        local n = 0
        for _, f in ipairs(frappes) do
            local cible = f.cible
            if IsValid(cible) and cible:Alive() then
                local depuis = f.depuis or ply:GetPos()
                ARK_AA.Arreter(cible)
                if c2:Toucher(cible, { degats = c2.cfg.degats_passe or CFG.degats_passe, cle = "tk_" .. i, depuis = depuis }) then n = n + 1 end
                if cible:Alive() then
                    if c2.en_l_air and c2.en_l_air[cible] then ARK_AA.JouerAnim(cible, CFG.v_air, 1.4, 0, false, 0.05, 0.12) else Reaction(cible, depuis, i) end
                end
                if not Impact(cible, depuis, "kunai", ply) then SonAA(cible, p[4], 0.5) end
            end
        end
        if i == 1 then

            c2.en_l_air = c2.en_l_air or {}
            for _, f in ipairs(frappes) do
                local e = f.cible
                if IsValid(e) and e:Alive() then
                    local mins, maxs = e:OBBMins(), e:OBBMaxs()
                    local tr = util.TraceHull({ start = e:GetPos() + Vector(0, 0, 2), endpos = e:GetPos() + Vector(0, 0, CFG.lever), mins = mins, maxs = maxs,
                        mask = MASK_PLAYERSOLID_BRUSHONLY, filter = e })
                    local hl = tr.StartSolid and 0 or math.max(0, tr.HitPos.z - e:GetPos().z - 4)
                    if hl >= CFG.lever_min then
                        ARK_AA.Gravite(e, 0)
                        if e:IsPlayer() then e:SetPos(e:GetPos() + Vector(0, 0, 2)) end
                        ARK_AA.Elan(e, Vector(0, 0, hl / CFG.t_lever), CFG.t_lever)
                        c2.en_l_air[e] = true
                        c2:Apres(CFG.t_lever, function() if IsValid(e) then ARK_AA.Arreter(e) end end)
                    end
                end
            end
        elseif i == 2 then
            ARK_AA.Gravite(ply, 0)
        end
        Dbg(string.format("TK passe %d : %d ennemi(s) touche(s) (Minato + %d image(s) remanente(s))", i, n, math.max(#frappes - 1, 0)))
    end)
end

local function Retour(c)
    local ply, cible = c.ply, c.cible
    if not IsValid(ply) or not c.base0 then return end
    local dest = c.base0
    if not Libre(ply, dest, { ply }) then dest = (E.ArriveeSure and E.ArriveeSure(ply, dest, Vector(0, 0, 1), 24)) or dest end
    local depart = ply:GetPos()
    for _, s in ipairs({ "S_PL_SE_shunshin_02", "S_dash", "Minato_Jump_Vanish" }) do E.SonM1(ply, s) end
    E.FlashM1(c, "depart", depart, ply:EyeAngles().y)
    Visible(ply, false)
    ply:AddEffects(EF_NOINTERP)
    ARK_AA.Gravite(ply, 1)
    ply:SetPos(dest)
    ply:SetLocalVelocity(Vector(0, 0, 0))
    local vise = IsValid(cible) and cible:GetPos() or (dest + Angle(0, c.lacet0 or 0, 0):Forward() * 100)
    local v = vise - dest
    v.z = 0
    ply:SetEyeAngles(Angle(0, v:LengthSqr() > 1 and v:Angle().y or (c.lacet0 or 0), 0))
    ARK_AA.StopAnim(ply)
    hook.Run(E.PREFIXE .. "_Warp", ply, depart, dest)
    c:Apres(0.02, function(c2) E.FlashM1(c2, "arrivee", ply:GetPos(), ply:EyeAngles().y) end)
    c:Apres(0.05, function() if IsValid(ply) then Visible(ply, true) ply:RemoveEffects(EF_NOINTERP) end end)
    Dbg(string.format("TK retour a la base : ecart %.1f u", dest:Distance(c.base0)))
end

local function Ecrasee(cible)
    if not (IsValid(cible) and cible:Alive()) then return end
    local hirai = E.ASC_DUREES and E.ASC_DUREES[CFG.v_ecrase]
    ARK_AA.Etourdir(cible, CFG.t_sol_releve + 0.6)
    if hirai then
        ARK_AA.JouerAnim(cible, CFG.v_ecrase, 1, 0, false, 0.04, 0.15)
        timer.Simple(CFG.t_sol_kno, function() if IsValid(cible) and cible:Alive() then ARK_AA.JouerAnim(cible, CFG.v_sol, 1, 0, true, 0.12, 0.15) end end)
        timer.Simple(CFG.t_sol_releve, function() if IsValid(cible) and cible:Alive() then ARK_AA.JouerAnim(cible, CFG.v_releve, 1, 0, false, 0.12, 0.25) end end)
    else
        ARK_AA.JouerAnim(cible, B .. "downhit", 1, 0, false, 0.04, 0.15)
        timer.Simple(0.5, function() if IsValid(cible) and cible:Alive() then ARK_AA.JouerAnim(cible, B .. "downtofloor", 1, 0, false, 0.1, 0.2) end end)
    end
end

local function SolSous(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, 300), mask = MASK_SOLID_BRUSHONLY })
    return (tr.Hit and not tr.StartSolid) and tr.HitPos or pos
end

local function Final(c)
    local ply = c.ply
    local cibles = Vivantes(c)
    if #cibles == 0 then c:Fin("cibles perdues", true) return end
    local cible = cibles[1]
    for _, e in ipairs(cibles) do if e == c.cible then cible = e end end
    c.cible = cible
    local base = cible:GetPos()
    local dh = ply:GetPos() - base
    dh.z = 0
    if dh:LengthSqr() < 1 then dh = -cible:GetForward() dh.z = 0 end
    dh:Normalize()
    local lacet = (-dh):Angle().y
    local pvd = CFG.poing_ventre
    local dest = base + dh * (-pvd.x) + Vector(0, 0, pvd.z)
    local mins, maxs = ply:GetHull()
    local tr = util.TraceHull({ start = base + Vector(0, 0, 4), endpos = dest, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = { ply, cible } })
    dest = tr.HitPos
    local depart = ply:GetPos()
    c.groupe0 = c.groupe0 or ply:GetCollisionGroup()
    ply:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    ARK_AA.JouerAnim(ply, M .. "3mnt_cma03s", 2.2, 0.20, false, 0.06, 0.05)
    c:Main(K.modele, 1.0, CFG.main_pos, CFG.main_ang)
    for _, s in ipairs({ "S_PL_SE_shunshin_02", "S_dash", "Minato_Jump_Vanish" }) do E.SonM1(ply, s) end
    E.FlashM1(c, "depart", depart, ply:EyeAngles().y, CFG.echelle_flash)
    Remanent(c, depart, CFG.passes[1][1], math.max(0, CFG.passes[1][2] - CFG.t_touche * CFG.rate), c.derniere)
    Visible(ply, false)
    ARK_AA.Gravite(ply, 0)
    ply:SetPos(dest)
    ply:SetLocalVelocity(Vector(0, 0, 0))
    ply:SetEyeAngles(Angle(40, lacet, 0))
    hook.Run(E.PREFIXE .. "_Warp", ply, depart, dest)
    c:Apres(0.02, function(c2) E.FlashM1(c2, "arrivee", ply:GetPos(), ply:EyeAngles().y, CFG.echelle_flash_final) end)
    c:Apres(0.10, function() Visible(ply, true) end)

    local sols, autres = {}, {}
    for _, e in ipairs(cibles) do
        sols[e] = SolSous(e:GetPos())
        if e ~= cible then
            local v = e:GetPos() - c.centre
            v.z = 0
            local d2 = v:LengthSqr() > 100 and v:GetNormalized() or dh
            autres[#autres + 1] = { e = e, rp = e:GetPos() + d2 * (-pvd.x) + Vector(0, 0, pvd.z), lac = (-d2):Angle().y }
        end
    end
    local h = math.max(base.z - sols[cible].z, 0)
    local tv = CFG.t_chute_finale

    local R = E.RetardClient and E.RetardClient() * CFG.retard_vue or 0

    c:Apres(CFG.t_plongeon, function(c2)
        ARK_AA.JouerAnim(ply, M .. "3mnt_cma03l", 1, 0, true, 0.04, 0.05)
        E.SonM1(ply, "S_PL_SE_swing_small_00")
        if h > 4 then c2:Apres(R, function() if IsValid(ply) then ARK_AA.Elan(ply, Vector(0, 0, -h / tv), tv) end end) end
        for _, e in ipairs(cibles) do
            if IsValid(e) and e:Alive() then
                local he = math.max(e:GetPos().z - sols[e].z, 0)
                if he > 4 then ARK_AA.Elan(e, Vector(0, 0, -he / tv), tv) end
                e.ArkMin_AscChute = CurTime() + tv + 1.0
                ARK_AA.JouerAnim(e, CFG.v_tombe, 1, 0, true, 0.04, 0.08)
            end
        end
        for _, o in ipairs(autres) do
            E.Remanent(ply, o.rp, o.lac, M .. "3mnt_cma03l", 1, 0, tv * 0.75)
            E.FlashM1(c2, "arrivee", o.rp, o.lac, CFG.echelle_flash)
        end
    end)
    c:Apres(CFG.t_plongeon + tv, function()

        for _, e in ipairs(cibles) do
            if IsValid(e) then
                ARK_AA.Arreter(e)
                ARK_AA.Gravite(e, 1)
                if e:GetPos().z - sols[e].z > 6 and Libre(e, sols[e] + Vector(0, 0, 1), { e }) then e:SetPos(sols[e] + Vector(0, 0, 1)) end
            end
        end
    end)
    c:Apres(CFG.t_plongeon + tv + R, function(c2)
        ARK_AA.Arreter(ply)

        for _, o in ipairs(autres) do
            if IsValid(o.e) and sols[o.e] then
                local dv = o.rp - o.e:GetPos()
                dv.z = 0
                E.Remanent(ply, sols[o.e] + dv + Vector(0, 0, CFG.poing_ventre.z), o.lac, M .. "3mnt_cma03l", 1, 0.25, 0.30)
            end
        end
        local pc = sols[cible] or ply:GetPos()
        if E.RFB_Onde then E.RFB_Onde(SolSous(c2.centre), CFG.onde_final, lacet) end
        if E.FxLibre then E.FxLibre(FX_DOTON, pc + Vector(0, 0, 2), Angle(0, lacet, 0), 4.0, CFG.doton_final) end
        SonAA(ply, "S_PL_SE_break_rock_00", 0.7)
        if ARK_POSTFX and ARK_POSTFX.Declencher then
            ARK_POSTFX.Declencher("atterrissage_geant", SolSous(c2.centre), 3000, ply, { force = CFG.postfx_force, couleur = CFG.postfx_couleur })
        else
            util.ScreenShake(pc, 6, 20, 0.45, 900)
        end
        local n = 0
        local function Plaquer(e, depuis, principal)
            if not (IsValid(e) and e:Alive()) then return end
            if c2:Toucher(e, { degats = c2.cfg.degats_final or CFG.degats_final, cle = "tk_final", depuis = depuis }) then n = n + 1 end
            if not Impact(e, depuis, "final", ply) then
                SonAA(e, "S_PL_SE_break_rock_00", 0.6)
                SonAA(e, "S_PL_SE_hit_final_00", 0.6)
            end
            if not principal and E.RFB_Onde then E.RFB_Onde(sols[e] or SolSous(e:GetPos()), CFG.onde_cible, lacet) end
            Ecrasee(e)
        end
        Plaquer(cible, ply:GetPos(), true)
        for _, o in ipairs(autres) do Plaquer(o.e, o.rp, false) end
        Dbg(string.format("TK final de zone : %d ennemi(s) eclate(s) au sol", n))

        c2:Apres(CFG.tenue_poing, function(c3)
            if not IsValid(ply) then return end
            local hm = math.max(ply:GetPos().z - (sols[cible] or ply:GetPos()).z, 0)
            if hm > 4 then ARK_AA.Elan(ply, Vector(0, 0, -hm / 0.10), 0.10) end
            c3:Apres(0.10, function(c4)
                ARK_AA.Gravite(ply, 1)
                ARK_AA.Arreter(ply)
                if c4.groupe0 then ply:SetCollisionGroup(c4.groupe0) c4.groupe0 = nil end
                ARK_AA.JouerAnim(ply, M .. "3mnt_cma03e", 1.2, 0, false, 0.05, 0.25)
                c4:Apres(CFG.t_retour, Retour)
            end)
        end)
    end)
end

function Lancer(ctx)
    local ply = ctx.ply
    if not (ARK_AA and ARK_AA.JouerAnim and E.FlashM1) then ctx:Journal("ARK_AA absent") ctx:Fin("ARK_AA absent") return end
    Enregistrer()

    local visee = ctx:CibleVisee(CFG.cone, CFG.portee)
    -- VERROUILLAGE AUTOMATIQUE (retour du 29/10/2026) : lancee en l'air ou
    -- a cote, la tempete visait le decor touche par le reticule -- dans le
    -- ciel, rien -- et ne trouvait personne. Sans cible dans le cone, elle
    -- prend l'ennemi a portee et a vue le plus proche du reticule, dans
    -- n'importe quelle direction.
    if not IsValid(visee) then visee = ctx:CibleVisee(180, CFG.portee) end
    local centre
    if IsValid(visee) then
        centre = visee:GetPos()
    else
        local src = ply:GetShootPos()
        local tr = util.TraceLine({ start = src, endpos = src + ply:GetAimVector() * CFG.portee, mask = MASK_SOLID_BRUSHONLY, filter = ply })
        centre = SolSous(tr.HitPos - ply:GetAimVector() * 8)
    end

    local liste = ctx:Cibles(centre + Vector(0, 0, 40), CFG.zone)
    table.sort(liste, function(x, y)
        if x == visee then return true elseif y == visee then return false end
        return x:GetPos():DistToSqr(centre) < y:GetPos():DistToSqr(centre)
    end)
    while #liste > CFG.max_cibles do table.remove(liste) end
    ARK_AA.JouerAnim(ply, LANCER_ANIM, 1, 0, false, 0.05, 0.1)
    if #liste == 0 then

        ctx:RechargeCourte(CFG.recharge_rate)
        ctx:Apres(CFG.t_lacher, function() SonCSK(ply:GetShootPos(), "s_pl_se_throw_kunai_00.wav") end)
        Dbg("TK sans cible : lancer dans le vide")
        ctx:Apres(0.6, function(c) c:Fin("rate", true) end)
        return
    end
    ctx.cibles, ctx.cible, ctx.centre = liste, liste[1], centre
    ctx.base0, ctx.lacet0 = ply:GetPos(), ply:EyeAngles().y
    local vers = centre - ply:GetPos()
    vers.z = 0
    ctx.base = vers:Angle().y + 180
    ctx.pts = PointsZone(centre, ctx.base)
    ply:SetEyeAngles(Angle(0, vers:Angle().y, 0))
    ctx.ralentis = {}
    for _, e in ipairs(liste) do ARK_AA.Ralentir(e, CFG.ralenti) ctx.ralentis[#ctx.ralentis + 1] = e end
    Dbg(string.format("TK lancement : zone %.0f u a %.0f u, %d ennemi(s)", CFG.zone, vers:Length(), #liste))
    ctx:Apres(CFG.t_lacher, function(c) LancerKunai(c, c.base) end)

    ctx:Apres(CFG.t_rafale - 0.01, function(c)
        for _, e in ipairs(c.ralentis or {}) do if IsValid(e) then ARK_AA.Ralentir(e, 1) end end
        c.ralentis = nil
        c.cibles = Vivantes(c)
        if #c.cibles == 0 then Dbg("TK plus aucun ennemi dans la zone : arret") c:Fin("sortie", true) return end
        for _, e in ipairs(c.cibles) do ARK_AA.Etourdir(e, CFG.t_final - CFG.t_rafale + 0.6) end

        ply.ArkMin_TKInvul = CurTime() + (CFG.t_effacer - CFG.t_rafale)
        ply.ArkAA_Intouchable = ply.ArkMin_TKInvul
    end)
    for i = 1, CFG.passes_n do
        ctx:Apres(CFG.t_rafale + (i - 1) * CFG.periode, function(c) Passe(c, i) end)
    end
    ctx:Apres(CFG.t_final, Final)
    ctx:Apres(CFG.t_effacer, Effacer)
    ctx:Apres(CFG.duree, function(c)
        if IsValid(ply) and not Libre(ply, ply:GetPos(), { ply }) then
            local s = E.ArriveeSure and E.ArriveeSure(ply, ply:GetPos(), Vector(0, 0, 1), 24)
            if s then ply:SetPos(s) end
            Dbg("TK Minato decoince -> " .. tostring(s))
        end
        Dbg(string.format("TK fin : Minato sol=%s ; ecart au depart %.0f u", tostring(ply:OnGround()), c.base0 and ply:GetPos():Distance(c.base0) or -1))
        c:Fin("fini", true)
    end)
end

hook.Add("EntityTakeDamage", "ArkMin_TempeteKunai", function(cible, dmg)
    if not cible:IsPlayer() or (cible.ArkMin_TKInvul or 0) <= CurTime() then return end
    if dmg:GetAttacker() == cible then return end
    dmg:SetDamage(0)
    dmg:SetDamageForce(Vector(0, 0, 0))
end)
end

E.Definir(C, {
    nom = "Tempête de kunai du Dieu de la Foudre",
    instructions = "Clic gauche : 16 kunai plantés sur une zone de 14 m autour de la cible visée, TOUS les ennemis de la zone soulevés et frappés en l'air (Hiraishin + images rémanentes), éclatés au sol à la fin, retour au point de départ (4,4 s)",
    modeles = { K.modele },
    gel = true,
    duree_max = 7.0,
    commun = {},

    niveaux = { [1] = { chakra = 160, recharge = 120 } },
    Lancer = Lancer,
    Nettoyer = function(ctx, motif)
        Effacer(ctx)
        Liberer(ctx)
        if motif ~= "fini" and motif ~= "rate" and IsValid(ctx.ply) then ARK_AA.StopAnim(ctx.ply) end
    end,
})

