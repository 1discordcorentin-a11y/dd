-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/kunai_dieu_foudre.lua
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
local C = "kunai_dieu_foudre"
local ARME = "weapon_ark_minato_" .. C
local K = E.KUNAI_HIRAI
local PCF_ARME = "arkaia_minato_d61_subweapon"

local LUEUR_IMPACT, LUEUR_SPHERE = "arkaia_minato_kdf_lueur_impact", "arkaia_minato_kdf_lueur_sphere"
game.AddParticles("particles/arkaia_minato_kdf_lueur.pcf")
game.AddParticles("particles/arkaia_minato_hirai_impacts.pcf")
ARK_AA.PrecacheSysteme(LUEUR_IMPACT)
ARK_AA.PrecacheSysteme(LUEUR_SPHERE)

local MAX = 3
local NW_TP = "ArkMin_KDF_TP"
local NW_KDF, NW_T = "ArkKDF", "ArkKDF_T"
local NET = "ArkMin_KDF"
local EU = 0.453
local CFG = {

    vitesse = 1703, gravite = 118, rayon = 9, t_lacher = 6 / 30, t_lacher_air = 8 / 30, duree_anim = 24 / 30,
    contact = 100 * EU,
    centre = 88 * EU,

    degats_marque = 20, tp_recharge = 30, tp_chakra = 35,
    portee = 6000 * 0.4367,

    ramasser = 100,
    regard_cos = 0.87,

    gel = 0.35,
    echelle_ramasse = 0.45,
    guidage_cone = 6, guidage_rot = 60,
}
E.KDF_CFG = CFG

local function ChoisirParmi(src, dir, l, pos)
    local best, bestDot
    for _, e in ipairs(l) do
        local v = pos(e) - src
        v:Normalize()
        local d = v:Dot(dir)
        if not bestDot or d > bestDot then best, bestDot = e, d end
    end
    return best
end

local function DistSegment(a, b, p)
    local ab = b - a
    local t = math.Clamp((p - a):Dot(ab) / math.max(ab:LengthSqr(), 1e-6), 0, 1)
    return (a + ab * t):Distance(p)
end

if CLIENT then
    local KDF = E._KDF or { l = {} }
    E._KDF = KDF
    local JAUNE = Color(228, 240, 120)
    local BLANC, GRIS, NOIR = Color(255, 255, 255, 235), Color(200, 200, 200, 220), Color(0, 0, 0, 170)

    local J_HALO, J_SEL, J_N, J_HORS = Color(228, 240, 120, 55), Color(228, 240, 120, 255), Color(228, 240, 120, 205), Color(228, 240, 120, 140)
    local ORANGE, ROUGE, NOIR_PLEIN = Color(255, 170, 100), Color(255, 95, 80), Color(0, 0, 0, 230)
    surface.CreateFont("ArkMin_KDF", { font = "Roboto", size = math.max(18, math.floor(ScrH() / 40)), weight = 800 })
    surface.CreateFont("ArkMin_KDF_P", { font = "Roboto", size = math.max(16, math.floor(ScrH() / 44)), weight = 700 })
    surface.CreateFont("ArkMin_KDF_R", { font = "Roboto", size = math.max(22, math.floor(ScrH() / 30)), weight = 800 })
    local REFUS = { "3 kunai posés · ramasse-en un (R)", "Téléportation en recharge", "Aucun kunai posé", "Aucune place libre près du kunai",
                    "Pas assez de chakra", "Lancer du kunai non appris", "Téléportation non apprise" }

    net.Receive(NET, function()
        local op = net.ReadUInt(2)
        if op == 1 then
            local l = {}
            for i = 1, net.ReadUInt(3) do l[i] = { idx = net.ReadUInt(16), pos = net.ReadVector(), cible = net.ReadUInt(16) } end
            KDF.l = l
        elseif op == 2 then
            local code = net.ReadUInt(3)
            KDF.refus = { txt = REFUS[code] or "", fin = RealTime() + 1.6 }
            surface.PlaySound("common/wpn_denyselect.wav")
        end
    end)

    local function Pos(e)
        if e.cible > 0 then
            local c = Entity(e.cible)
            if IsValid(c) and not c:IsDormant() then return c:WorldSpaceCenter() end
        end
        return e.pos
    end
    function E.KDF_ListeClient() return KDF.l end
    function E.KDF_ChoisirClient()
        local ply = LocalPlayer()
        if not IsValid(ply) or #KDF.l == 0 then return end
        return ChoisirParmi(ply:EyePos(), ply:GetAimVector(), KDF.l, Pos)
    end

    local function Losange(x, y, s, col)
        draw.NoTexture()
        surface.SetDrawColor(col.r, col.g, col.b, col.a)
        surface.DrawTexturedRectRotated(x, y, s, s, 45)
    end

    local largeurs = {}
    local function Largeur(police, t)
        local c = largeurs[police]
        if not c then c = {} largeurs[police] = c end
        local w = c[t]
        if not w then
            surface.SetFont(police)
            w = surface.GetTextSize(t)
            c[t] = w
        end
        return w
    end
    local function Texte(police, t, x, y, col, ombre)
        local w = Largeur(police, t)
        surface.SetFont(police)
        x = math.floor(x - w / 2)
        surface.SetTextColor(0, 0, 0, 220)
        surface.SetTextPos(x + ombre, y + ombre)
        surface.DrawText(t)
        surface.SetTextColor(col.r, col.g, col.b, col.a)
        surface.SetTextPos(x, y)
        surface.DrawText(t)
    end

    local function Etiquette(e, d, proche)
        local mm = math.floor(d / 43.67 + 0.5)
        if e._m ~= mm or e._p ~= proche then
            e._m, e._p = mm, proche
            e._t = (proche and "R · " or "") .. (e.cible > 0 and "marqué · " or "") .. mm .. " m"
        end
        return e._t
    end
    local bandeau = {}

    function E.KDF_DessinerHUD()
        local t0 = E._KDF_Perf and SysTime()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return end
        local l = KDF.l
        local w = ply:GetActiveWeapon()

        local equipe = (IsValid(w) and (w:GetClass() == ARME or w.ArkMinatoArme == true)) or (#l > 0 and ply:GetNWBool("InCombatMode", false))
        local refus = KDF.refus and KDF.refus.fin > RealTime() and KDF.refus
        if #l == 0 and not equipe and not refus then return end
        local sw, sh = ScrW(), ScrH()
        local s0 = math.max(10, math.floor(sh / 68))
        local oeil, pieds = ply:EyePos(), ply:GetPos()
        local vise = equipe and #l > 0 and ChoisirParmi(oeil, ply:GetAimVector(), l, Pos) or nil
        local m = math.floor(sh / 30)
        local proche = false
        for _, e in ipairs(l) do
            local p = Pos(e)
            local sc = p:ToScreen()
            local dans = sc.visible and sc.x >= m and sc.x <= sw - m and sc.y >= m and sc.y <= sh - m
            local x, y = sc.x, sc.y
            if not dans then

                local loc = WorldToLocal(p, angle_zero, EyePos(), EyeAngles())
                local dx, dy = -loc.y, -loc.z
                if loc.x > 0 and sc.visible then dx, dy = sc.x - sw / 2, sc.y - sh / 2 end
                local n = math.sqrt(dx * dx + dy * dy)
                if n < 1e-3 then dx, dy, n = 0, 1, 1 end
                dx, dy = dx / n, dy / n
                local k = math.min((sw / 2 - m) / math.max(math.abs(dx), 1e-3), (sh / 2 - m) / math.max(math.abs(dy), 1e-3))
                x, y = sw / 2 + dx * k, sh / 2 + dy * k
            end
            local sel = vise == e
            local s = sel and s0 * 1.35 or s0
            if sel then Losange(x, y, s * 2.1, J_HALO) end
            Losange(x, y, s + 4, NOIR)
            Losange(x, y, s, dans and (sel and J_SEL or J_N) or J_HORS)
            local pr = DistSegment(pieds, oeil, p) <= CFG.ramasser
            proche = proche or pr
            local et = Etiquette(e, p:Distance(pieds), pr)
            local demi = Largeur("ArkMin_KDF_P", et) / 2 + 4
            local ty = math.min(y + s * 0.8 + 3, sh - m)
            Texte("ArkMin_KDF_P", et, math.Clamp(x, demi, sw - demi), ty, dans and BLANC or GRIS, 1)
        end

        if equipe then
            local pret = math.ceil(ply:GetNW2Float(NW_TP, 0) - CurTime())
            if bandeau.n ~= #l or bandeau.pret ~= pret or bandeau.proche ~= proche then
                bandeau.n, bandeau.pret, bandeau.proche = #l, pret, proche
                local etat = pret > 0 and ("E : TP dans " .. pret .. " s") or (#l > 0 and "E : TP prêt" or "clic droit : poser un kunai")
                bandeau.txt = "Kunai " .. #l .. " / " .. MAX .. "  ·  " .. etat .. (proche and "  ·  R : ramasser" or "")
                bandeau.w = Largeur("ArkMin_KDF", bandeau.txt)
                bandeau.col = (pret > 0 or #l == 0) and BLANC or JAUNE
            end
            local x, y = sw * 0.5, math.floor(sh * 0.84)
            surface.SetDrawColor(NOIR.r, NOIR.g, NOIR.b, NOIR.a)
            surface.DrawRect(math.floor(x - bandeau.w / 2 - 14), y - 6, bandeau.w + 28, math.floor(sh / 40) + 14)

            Texte("ArkMin_KDF", bandeau.txt, x, y, refus and ROUGE or bandeau.col, 1)
        end
        if refus then

            Texte("ArkMin_KDF_R", refus.txt, sw * 0.5, math.floor(sh * 0.24), ORANGE, 2)
        end
        if t0 then
            local pf = E._KDF_Perf
            local dt = SysTime() - t0
            pf.n, pf.s = pf.n + 1, pf.s + dt
            pf.max = math.max(pf.max or 0, dt)
            if pf.l then pf.l[#pf.l + 1] = dt end
        end
    end
    hook.Add("HUDPaint", "ArkMin_KDF_HUD", function() E.KDF_DessinerHUD() end)

    local function Eteindre(k)
        for _, p in ipairs(k.ArkKDF_Fx or {}) do if p:IsValid() then p:StopEmissionAndDestroyImmediately() end end
        k.ArkKDF_Fx = nil
    end
    local function Allumer(k, nom)
        local p = CreateParticleSystem(k, nom, PATTACH_ABSORIGIN_FOLLOW, 0, vector_origin)
        if not (p and p:IsValid()) then return end
        p:SetControlPoint(1, Vector(1, 0, 0))
        if E.SuiviCamera then E.SuiviCamera(p) end
        k.ArkKDF_Fx = k.ArkKDF_Fx or {}
        k.ArkKDF_Fx[#k.ArkKDF_Fx + 1] = p
    end
    -- 19/12 : les kunai sont tenus dans une liste (creation, retrait). Avant, ents.FindByClass parcourait toutes
    -- les entites de la map 4 fois par seconde sur CHAQUE client, toute la soiree, meme sans aucun kunai.
    local kunais = {}
    for _, k in ipairs(ents.FindByClass("ark_minato_kunai")) do kunais[k] = true end
    hook.Add("OnEntityCreated", "ArkMin_KDF_Liste", function(ent)
        if IsValid(ent) and ent:GetClass() == "ark_minato_kunai" then kunais[ent] = true end
    end)
    timer.Create("ArkMin_KDF_Lueurs", 0.25, 0, function()
        for k in pairs(kunais) do
            if not IsValid(k) then
                kunais[k] = nil
            elseif k:GetNW2Bool(NW_KDF, false) then
                if k:IsDormant() then
                    if k.ArkKDF_Fx then Eteindre(k) end
                else
                    local sphere = k.ArkKDF_Fx and k.ArkKDF_Fx[#k.ArkKDF_Fx]
                    if not (sphere and sphere:IsValid()) then
                        Eteindre(k)
                        if CurTime() - k:GetNW2Float(NW_T, 0) < 1 then Allumer(k, LUEUR_IMPACT) end
                        Allumer(k, LUEUR_SPHERE)
                    end
                end
            end
        end
    end)
    hook.Add("EntityRemoved", "ArkMin_KDF_Lueurs", function(ent)
        kunais[ent] = nil
        if ent.ArkKDF_Fx then Eteindre(ent) end
    end)
end

if SERVER then util.AddNetworkString(NET) end

local cvBanc = SERVER and CreateConVar("ark_minato_kdf_recharge_banc", "0", FCVAR_NONE,
    "BANC SEULEMENT : recharge du TP du Kunai du Dieu de la Foudre en s (0 = 30 s)", 0, 600) or nil
local function Recharge()
    local d = cvBanc and cvBanc:GetFloat() or 0
    return d > 0 and d or CFG.tp_recharge
end

local function SonCSK(f) return E.CheminSon("csk_eventail", f) end

local function Etat(ply)
    ply.ArkMin_KDF = ply.ArkMin_KDF or { kunais = {}, vol = {} }
    return ply.ArkMin_KDF
end

local function PosKunai(e)
    if IsValid(e.cible) then return e.cible:WorldSpaceCenter() end
    return e.ent:GetPos()
end

local function Nettoyer(s)
    local n = #s.kunais + #s.vol
    for i = #s.kunais, 1, -1 do if not IsValid(s.kunais[i].ent) then table.remove(s.kunais, i) end end
    for i = #s.vol, 1, -1 do if not IsValid(s.vol[i]) then table.remove(s.vol, i) end end
    return n ~= #s.kunais + #s.vol
end

local function Liste(ply)
    local l = {}
    if not IsValid(ply) or not ply.ArkMin_KDF then return l end
    for i, e in ipairs(ply.ArkMin_KDF.kunais) do
        if IsValid(e.ent) then l[#l + 1] = { ent = e.ent, i = i, cible = e.cible, fin = math.huge } end
    end
    return l
end
E.KDF_Liste = Liste

local function Choisir(ply, l)
    l = l or Liste(ply)
    return ChoisirParmi(ply:EyePos(), ply:GetAimVector(), l, PosKunai)
end
E.KDF_Choisir = Choisir

local function Envoyer(ply)
    if not IsValid(ply) or not ply:IsPlayer() or ply:IsBot() then return end
    local s = Etat(ply)
    Nettoyer(s)
    net.Start(NET)
        net.WriteUInt(1, 2)
        net.WriteUInt(#s.kunais, 3)
        for _, e in ipairs(s.kunais) do
            net.WriteUInt(e.ent:EntIndex(), 16)
            net.WriteVector(PosKunai(e))
            net.WriteUInt(IsValid(e.cible) and e.cible:EntIndex() or 0, 16)
        end
    net.Send(ply)
end
E.KDF_Envoyer = Envoyer

local function Refus(ply, code)
    if not IsValid(ply) or ply:IsBot() or (ply.ArkMin_KDF_Refus or 0) > CurTime() then return end
    ply.ArkMin_KDF_Refus = CurTime() + 0.6
    net.Start(NET)
        net.WriteUInt(2, 2)
        net.WriteUInt(code, 3)
    net.Send(ply)
end

local function ToutRetirer(ply)
    if not IsValid(ply) or not ply.ArkMin_KDF then return end
    for _, e in ipairs(ply.ArkMin_KDF.kunais) do if IsValid(e.ent) then e.ent:Remove() end end
    for _, k in ipairs(ply.ArkMin_KDF.vol) do if IsValid(k) then k:Remove() end end
    ply.ArkMin_KDF = { kunais = {}, vol = {} }
    Envoyer(ply)
end

E.KDF_ToutRetirer = ToutRetirer
E.KDF_Refus = Refus

local function Inscrire(ply, k, cible)
    local s = Etat(ply)
    for i = #s.vol, 1, -1 do if s.vol[i] == k or not IsValid(s.vol[i]) then table.remove(s.vol, i) end end
    for _, e in ipairs(s.kunais) do
        if e.ent == k then
            e.cible, e.marque_a = cible, CurTime()
            e.sol_a = not cible and (e.sol_a or CurTime()) or nil
            Envoyer(ply)
            return e
        end
    end
    Nettoyer(s)
    if #s.kunais >= MAX then k:Remove() Envoyer(ply) return nil end
    local e = { ent = k, cible = cible, t = CurTime(), marque_a = CurTime(), sol_a = not cible and CurTime() or nil }
    k.FinVie = math.huge
    k:SetNW2Bool(NW_KDF, true)
    k:SetNW2Float(NW_T, CurTime())
    s.kunais[#s.kunais + 1] = e
    Envoyer(ply)
    return e
end

local function PlanterSur(k, cible, ip, dir)
    local tr = util.TraceLine({ start = ip - dir * 40, endpos = ip + dir * 80, mask = MASK_SHOT,
        filter = function(e) return e == cible end })
    local point = (tr.Hit and tr.Entity == cible) and tr.HitPos or cible:NearestPoint(ip)
    local os_ = -1
    if tr.Hit and tr.Entity == cible and tr.HitBox and cible.GetHitBoxBone then
        os_ = cible:GetHitBoxBone(tr.HitBox, cible:GetHitboxSet()) or -1
    end
    if os_ < 0 then os_ = cible:LookupBone("ValveBiped.Bip01_Spine2") or -1 end
    local ang = dir:Angle()

    local pos = point - dir * (13.9 * K.echelle_vol - K.enfonce_corps)
    k:SetPos(pos)
    k:SetAngles(ang)
    local m = os_ >= 0 and cible:GetBoneMatrix(os_)
    if m then
        local lp, la = WorldToLocal(pos, ang, m:GetTranslation(), m:GetAngles())
        k:FollowBone(cible, os_)
        k:SetLocalPos(lp)
        k:SetLocalAngles(la)
    else
        local lp, la = WorldToLocal(pos, ang, cible:GetPos(), cible:GetAngles())
        k:SetParent(cible)
        k:SetLocalPos(lp)
        k:SetLocalAngles(la)
    end
    k.ArkKDF_Os = os_
    return point
end

local function Tomber(ply, e)
    if not IsValid(e.ent) then return end
    local k = e.ent
    local p = k:GetPos()
    k:SetParent(nil)
    k:SetPos(p)
    e.cible = nil
    e.sol_a = CurTime()
    local tr = util.TraceLine({ start = p + Vector(0, 0, 8), endpos = p - Vector(0, 0, 2000), mask = MASK_SOLID_BRUSHONLY })
    if not tr.Hit or tr.StartSolid then k:Remove() Envoyer(ply) return end
    local d = Vector(k.Dir.x, k.Dir.y, 0)
    if d:LengthSqr() < 0.01 then d = Vector(1, 0, 0) end
    d:Normalize()
    d = (d * 0.35 - Vector(0, 0, 1)):GetNormalized()
    k:SetAngles(d:Angle())
    k:SetPos(tr.HitPos - d * K.Recul(5))
    k.Normale, k.PointImpact = tr.HitNormal, tr.HitPos

    sound.Play(SonCSK("s_kunai_hitwall.wav"), tr.HitPos, 70, 115, 0.7)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), SonCSK("s_kunai_hitwall.wav"), "jouer")
    Envoyer(ply)
    hook.Run(E.PREFIXE .. "_Debug", string.format("KDF chute au sol (%.0f %.0f %.0f)", tr.HitPos.x, tr.HitPos.y, tr.HitPos.z))
end

local function LibererCible(vic)
    for _, p in ipairs(player.GetAll()) do
        if p.ArkMin_KDF then
            for _, e in ipairs(p.ArkMin_KDF.kunais) do if e.cible == vic then Tomber(p, e) end end
        end
    end
end

-- FIN DE LA MARQUE (17/12/2026, Slayn : « sa duree est reduite a 3 min »). Sans
-- elle, un joueur touche une fois restait suivi sur toute la map et rejoignable
-- sans limite. Au bout de la duree, le kunai tombe aux pieds du joueur, comme a sa
-- mort. En garde a vue et au changement de personnage il est retire : au sol, il
-- menerait le lanceur dans la cellule. Panel : minato_marque_duree (0 = avant).
-- KUNAI AU SOL (18/12/2026, relais : « une duree de vie au sol pour le kunai plante, reglable au panel. Valeur par defaut :
-- 3 min, comme sur un joueur ») : meme reglage. Le compte part de son arrivee au sol (pose, chute d'une cible) ; au bout,
-- il disparait au lieu de rester des heures dans une piece refermee. 0 = sans limite, comme avant.
local function DureeMarque()
    return tonumber(ARK_E and ARK_E("minato_marque_duree")) or 180
end
local function MarqueFinie(e, duree)
    -- Porteur devenu invisible (eclaireur, ombre, staff) : le kunai plante sur lui le montrerait
    -- a tous. La marque tombe la ou il est.
    if IsValid(e.cible) and e.cible:IsPlayer() and ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(e.cible) then
        return "tomber"
    end
    if duree <= 0 then return nil end
    if not IsValid(e.cible) then
        -- cible disparue sans chute (entite retiree) : le kunai est au sol depuis ce passage
        e.sol_a = e.sol_a or CurTime()
        if CurTime() - e.sol_a >= duree then return "retirer" end
        return nil
    end
    if e.cible:IsPlayer() and e.cible:GetNWBool("Ark_InCustody", false) then return "retirer" end
    if CurTime() - (e.marque_a or e.t) >= duree then return "tomber" end
    return nil
end
local function FinirMarques(ply, duree, partant)
    local s = ply.ArkMin_KDF
    if not s then return false end
    local fini = false
    for i = #s.kunais, 1, -1 do
        local e = s.kunais[i]
        -- e absent : Envoyer, plus bas, retire aussi les kunai disparus
        local fin = e and (IsValid(partant) and e.cible == partant and "retirer" or MarqueFinie(e, duree))
        if fin == "tomber" then
            fini = true
            Tomber(ply, e)
        elseif fin == "retirer" then
            fini = true
            table.remove(s.kunais, i)
            if IsValid(e.ent) then e.ent:Remove() end
            Envoyer(ply)
        end
    end
    return fini
end

local function EchelleSenko() return (ARK_AA and ARK_AA.Config and ARK_AA.Config.MINATO_SENKO_CP1) or 1 end
local function FlashM1(ctx, quoi, pieds, lacet, echelle)
    local sys = quoi == "depart" and "arkaia_minato_senko_depart" or "arkaia_minato_senko_arrivee"
    local wpos, wang = pieds + Vector(0, 0, CFG.centre), Angle(0, lacet, 0)
    if not echelle and util.NetworkStringToID("ark_aa_fxn") ~= 0 then
        net.Start("ark_aa_fxn")
            net.WriteString(sys)
            net.WriteString("")
            net.WriteUInt(0, 2)
            net.WriteEntity(NULL)
            net.WriteVector(Vector(0, 0, 0))
            net.WriteAngle(Angle(0, 0, 0))
            net.WriteVector(wpos)
            net.WriteAngle(wang)
            net.WriteFloat(2)
        local rf = RecipientFilter()
        rf:AddPVS(wpos)
        net.Send(rf)
    else
        E.FxLibre(sys, wpos, wang, 2, EchelleSenko() * (echelle or 1))
    end
end

local function SonM1(ply, nom)
    local f = "ark_aa/" .. nom .. ".wav"
    if ARK_AA and ARK_AA.EmettreSon then ARK_AA.EmettreSon(ply, f, 100, 0.5) else ply:EmitSound(f, 80, 100, 0.5) end
end

E.FlashM1, E.SonM1 = FlashM1, SonM1

-- DASH EN ECLAIR (29/10/2026). Kunai en main, les dashs gauche, droite et
-- arriere gardent tout du dash (poussee, recharge, invulnerabilite, animation)
-- mais leur effet devient celui de la teleportation : eclair au depart, eclair
-- a l'arrivee, a la place de la poussiere et de la trainee.
local DASH_ARRIVEE = 0.15     -- fin de la poussee du dash ANCIEN (sv_dash : impulsion 0,07 s, freinage a 0,15 s)
-- 16/11 : le dash de base passe a la longueur du taijutsu expert (dash_distance, ~585 u). Le kunai garde sa
-- distance d'avant (~645 u) : x1,1 du nouveau dash. DASH_PORTEE_ANCIEN : celui d'avant, si dash_ancien = 1 au panel.
local DASH_PORTEE = 1.1
local DASH_PORTEE_ANCIEN = 1.6
local KUNAI_VITESSE = 1.2     -- marche et course kunai en main (couche de vitesse, x1,2)
local COUCHE_VITESSE = "minato_kunai"
if SERVER then
    -- VITESSE KUNAI EN MAIN (29/10/2026) : une couche du systeme de vitesse,
    -- posee tant que le kunai est tenu et retiree des qu'il ne l'est plus
    -- (rangement, arme retiree, mort). Releve tous les quarts de seconde : le
    -- rangement ne passe pas toujours par Holster.
    local porteurs = {}
    local function Tenu(ply)
        if not ply:Alive() then return false end
        local w = ply:GetActiveWeapon()
        return IsValid(w) and w.ArkMinatoArme == true
    end
    local function Poser(ply, oui)
        ply.Ark_Runtime = ply.Ark_Runtime or {}
        ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
        ply.Ark_Runtime.SpeedLayers[COUCHE_VITESSE] = oui and KUNAI_VITESSE or nil
        porteurs[ply] = oui or nil
        if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    end
    E.KunaiVitesseReleve = function()
        for ply in pairs(porteurs) do
            if not IsValid(ply) then porteurs[ply] = nil elseif not Tenu(ply) then Poser(ply, false) end
        end
        for _, ply in player.Iterator() do
            if not porteurs[ply] and Tenu(ply) then Poser(ply, true) end
        end
    end
    timer.Create("ArkMin_KunaiVitesse", 0.25, 0, E.KunaiVitesseReleve)
    hook.Add("PlayerDisconnected", "ArkMin_KunaiVitesse", function(ply) porteurs[ply] = nil end)

    hook.Add("Ark_DashPortee", "ArkMin_DashEclair", function(ply)
        local w = ply:GetActiveWeapon()
        if IsValid(w) and w.ArkMinatoArme then return (ARK_DashAncien and ARK_DashAncien()) and DASH_PORTEE_ANCIEN or DASH_PORTEE end
    end)
    hook.Add("Ark_DashFx", "ArkMin_DashEclair", function(ply)
        local w = ply:GetActiveWeapon()
        if not (IsValid(w) and w.ArkMinatoArme) then return end
        FlashM1(nil, "depart", ply:GetPos(), ply:EyeAngles().y)
        SonM1(ply, "S_PL_SE_shunshin_02")
        if ARK_DashAncien and ARK_DashAncien() then
            -- dash ancien : sv_dash allongeait la duree d'un dash plus long (freinage a 0,15 s x DASH_PORTEE_ANCIEN)
            timer.Simple(DASH_ARRIVEE * DASH_PORTEE_ANCIEN, function()
                if IsValid(ply) and ply:Alive() then FlashM1(nil, "arrivee", ply:GetPos(), ply:EyeAngles().y) end
            end)
        else
            ply.ArkMin_EclairArrivee = true       -- l'eclair d'arrivee part a la fin exacte de la poussee (Ark_DashFin)
        end
        return true
    end)
    hook.Add("Ark_DashFin", "ArkMin_DashEclair", function(ply)
        if not ply.ArkMin_EclairArrivee then return end
        ply.ArkMin_EclairArrivee = nil
        if ply:Alive() then FlashM1(nil, "arrivee", ply:GetPos(), ply:EyeAngles().y) end
    end)
end

local function Ramasser(ply)
    if not ply:Alive() or ply:InVehicle() then return end
    local s = ply.ArkMin_KDF
    if not s or #s.kunais == 0 then return end
    local oeil, aim, pieds = ply:EyePos(), ply:GetAimVector(), ply:GetPos()
    local tr = util.TraceLine({ start = oeil, endpos = oeil + aim * CFG.ramasser, filter = ply, mask = MASK_SOLID })
    local vise = IsValid(tr.Entity) and tr.Entity or nil
    local best, bestCle
    for _, e in ipairs(s.kunais) do
        if IsValid(e.ent) then
            local p = PosKunai(e)
            local d = DistSegment(pieds, oeil, p)
            if d <= CFG.ramasser then
                local mur = util.TraceLine({ start = oeil, endpos = p, mask = MASK_SOLID_BRUSHONLY })
                if not mur.Hit or mur.HitPos:Distance(p) < 10 then
                    local v = (p - oeil):GetNormalized()
                    local dot = v:Dot(aim)
                    local regarde = dot >= CFG.regard_cos or (vise ~= nil and (vise == e.ent or vise == e.cible))
                    local cle = regarde and (2 + dot) or (1 - d / CFG.ramasser)
                    if not bestCle or cle > bestCle then best, bestCle = e, cle end
                end
            end
        end
    end
    if not best then return end
    local p = PosKunai(best)
    for i, x in ipairs(s.kunais) do if x == best then table.remove(s.kunais, i) break end end
    best.ent:Remove()

    FlashM1(nil, "depart", p - Vector(0, 0, CFG.centre), ply:EyeAngles().y, CFG.echelle_ramasse)
    sound.Play(SonCSK("s_kunai_swing.wav"), p, 65, 115, 0.7)
    hook.Run(E.PREFIXE .. "_Son", ply, SonCSK("s_kunai_swing.wav"), "jouer")
    Envoyer(ply)
    hook.Run(E.PREFIXE .. "_Debug", string.format("KDF RAMASSE a (%.0f %.0f %.0f), reste %d/%d", p.x, p.y, p.z, #s.kunais, MAX))
end
E.KDF_Ramasser = Ramasser

if SERVER then

    hook.Add("KeyPress", "ArkMin_KDF_Ramasser", function(ply, touche)
        if touche == IN_RELOAD and ply.ArkMin_KDF then Ramasser(ply) end
        if touche == IN_USE and ply.ArkMin_KDF and E.KDF_TouchE then E.KDF_TouchE(ply) end
    end)

    hook.Add("PlayerDeath", "ArkMin_KDF", function(vic) LibererCible(vic) end)
    hook.Add("PlayerSilentDeath", "ArkMin_KDF", function(vic) LibererCible(vic) end)
    hook.Add("OnNPCKilled", "ArkMin_KDF", function(vic) LibererCible(vic) end)
    hook.Remove("PlayerSpawn", "ArkMin_KDF")

    hook.Add("PlayerDisconnected", "ArkMin_KDF", function(ply)
        for _, p in ipairs(player.GetAll()) do
            if p ~= ply and p.ArkMin_KDF then
                for _, e in ipairs(p.ArkMin_KDF.kunais) do if e.cible == ply then Tomber(p, e) end end
            end
        end
        ToutRetirer(ply)
    end)

    -- les kunai du joueur qui change de personnage : retires par ArkMin_KDF_Personnage (ark_jutsu_subs, sub_minato.lua)
    hook.Add("ARK_OnCharacterSelected", "ArkMin_KDF_CibleChange", function(vic)
        local duree = DureeMarque()
        if duree <= 0 then return end
        for _, p in ipairs(player.GetAll()) do
            if p ~= vic and p.ArkMin_KDF then FinirMarques(p, duree, vic) end
        end
    end)

    timer.Create("ArkMin_KDF_Purge", 0.5, 0, function()
        local duree = DureeMarque()
        for _, p in player.Iterator() do
            local s = p.ArkMin_KDF
            if s then
                FinirMarques(p, duree)
                local change = Nettoyer(s)
                local marque = false
                for _, e in ipairs(s.kunais) do if IsValid(e.cible) then marque = true break end end
                if change or marque then Envoyer(p) end
            end
        end
    end)
end

local function Libre(ply, pieds, mins, maxs, filtre)
    local tr = util.TraceHull({ start = pieds, endpos = pieds, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID, filter = filtre })
    return not tr.StartSolid and not tr.AllSolid
end

local function ArriveeMarque(ply, cible, kunaiPos)
    local mins, maxs = ply:GetHull()
    local filtre = { ply, cible }
    local base = cible:GetPos()
    local cote = kunaiPos - base
    cote.z = 0
    if cote:LengthSqr() < 1 then cote = ply:GetPos() - base cote.z = 0 end
    if cote:LengthSqr() < 1 then cote = Vector(1, 0, 0) end
    local y0 = cote:Angle().y
    local depart = base + Vector(0, 0, 8)
    local centreCible = cible:WorldSpaceCenter()
    for _, r in ipairs({ CFG.contact, CFG.contact + 16, CFG.contact + 36 }) do
        for _, da in ipairs({ 0, 30, -30, 60, -60, 90, -90, 120, -120, 150, -150, 180 }) do
            local voulu = base + Angle(0, y0 + da, 0):Forward() * r + Vector(0, 0, 2)

            local tr = util.TraceHull({ start = depart, endpos = voulu, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID, filter = filtre })
            local p = tr.StartSolid and voulu or tr.HitPos
            if (p - base):Length2D() >= CFG.contact - 8 and Libre(ply, p, mins, maxs, filtre) then
                local vue = util.TraceLine({ start = centreCible, endpos = p + Vector(0, 0, (maxs.z - mins.z) * 0.5), mask = MASK_SOLID_BRUSHONLY })
                if not vue.Hit then return p end
            end
        end
    end
end

local function Visible(ply, v)
    ply:SetNoDraw(not v)
    local a = ply:GetActiveWeapon()
    if IsValid(a) then a:SetNoDraw(not v) end
end

local function TP(ctx)
    local ply = ctx.ply
    local s = Etat(ply)
    Nettoyer(s)
    local t = CurTime()

    local barre = ctx.jid and not string.StartWith(ctx.jid, "minato_")
    if barre and ARK_IsOnCooldown and ARK_IsOnCooldown(ply, ctx.jid) then Refus(ply, 2) ctx:Fin("recharge") return end
    if not barre and ply:GetNW2Float(NW_TP, 0) > t then Refus(ply, 2) ctx:Journal("TP en recharge") ctx:Fin("recharge") return end
    local choix = Choisir(ply)
    if not choix then Refus(ply, 3) ctx:Journal("TP : aucun kunai pose") ctx:Fin("aucun kunai") return end
    local e
    for _, x in ipairs(s.kunais) do if x.ent == choix.ent then e = x end end
    if not e then ctx:Fin("aucun kunai") return end
    local marque = IsValid(e.cible) and e.cible
    -- marque ou kunai au sol arrive a son terme entre deux passages de la purge
    if MarqueFinie(e, DureeMarque()) then FinirMarques(ply, DureeMarque()) Refus(ply, 3) ctx:Fin("aucun kunai") return end
    -- une cible marquee enfermee dans un autre monde (Reclusion du Vide) est hors d'atteinte
    if marque and ARK_MondesSepares and ARK_MondesSepares(ply, marque) then Refus(ply, 3) ctx:Fin("aucun kunai") return end
    local dest
    if marque then
        dest = ArriveeMarque(ply, marque, e.ent:GetPos())
    else
        dest = E.ArriveeSure and E.ArriveeSure(ply, e.ent.PointImpact or e.ent:GetPos(), e.ent.Normale or Vector(0, 0, 1), 24)
    end
    if not dest then
        Refus(ply, 4)
        ctx:Journal("TP refuse : aucune place libre")
        hook.Run(E.PREFIXE .. "_Debug", "KDF TP refuse : aucune place libre")
        ctx:Fin("pas de place")
        return
    end
    local cout = barre and tonumber(ctx.cfg.chakra) or CFG.tp_chakra
    local recharge = barre and tonumber(ctx.cfg.recharge) or Recharge()
    if ARK_TryConsumeChakra and not ARK_TryConsumeChakra(ply, cout) then Refus(ply, 5) ctx:Fin("chakra") return end
    if barre and ARK_SetJutsuCooldown then ARK_SetJutsuCooldown(ply, ctx.jid, recharge) end
    ply:SetNW2Float(NW_TP, t + recharge)
    local depart = ply:GetPos()

    SonM1(ply, "S_PL_SE_shunshin_02")
    SonM1(ply, "S_dash")
    SonM1(ply, "Minato_Jump_Vanish")
    FlashM1(ctx, "depart", depart, ply:EyeAngles().y)
    Visible(ply, false)
    ctx.cache = true
    ply:SetPos(dest)
    ply:SetLocalVelocity(Vector(0, 0, 0))
    if marque then
        local a = (marque:WorldSpaceCenter() - Vector(0, 0, 30 * EU) - (dest + Vector(0, 0, CFG.centre))):Angle()
        ply:SetEyeAngles(Angle(math.Clamp(math.NormalizeAngle(a.p), -89, 89), a.y, 0))
    end
    hook.Run(E.PREFIXE .. "_Warp", ply, depart, dest)
    hook.Run(E.PREFIXE .. "_Debug", string.format("KDF TP %s %.0f u -> (%.0f %.0f %.0f) recharge %.0f s", marque and ("sur " .. marque:Nick()) or "au sol",
        depart:Distance(dest), dest.x, dest.y, dest.z, Recharge()))

    ctx:Apres(0.02, function(c) FlashM1(c, "arrivee", ply:GetPos(), ply:EyeAngles().y) end)

    -- RENDU AU JOUEUR DES L'ARRIVEE (retour du 29/10/2026 : « quand je me TP,
    -- je dois pouvoir mettre une technique directement »). La technique
    -- durait 0,3 s, lanceur gele et toute autre technique Minato refusee ;
    -- elle s'arrete apres l'eclair d'arrivee, la reapparition suit seule.
    ctx:Apres(0.04, function(c)
        c.cache = false
        timer.Simple(0.11, function() if IsValid(ply) then Visible(ply, true) end end)
        c:Fin("tp fini")
    end)
end

local function Lancer(ctx)
    local ply = ctx.ply
    local s = Etat(ply)
    Nettoyer(s)
    if #s.kunais + #s.vol >= MAX then
        Refus(ply, 1)
        hook.Run(E.PREFIXE .. "_Debug", string.format("KDF lancer REFUSE : %d/%d poses + %d en vol", #s.kunais, MAX, #s.vol))
        ctx:Fin("plein")
        return
    end
    local air = not ply:IsOnGround()
    local dur = ctx:Anim(air and "arkaia_minato_csk_itmcad" or "arkaia_minato_csk_itmcgd", false, 1)
    if not dur or dur <= 0 then dur = CFG.duree_anim end
    ctx:Verrouiller(math.min(dur, CFG.duree_anim))
    if air then ctx.vitesse = Vector(0, 0, 0) end
    ctx:Apres(CFG.gel, function(c) c:Geler(false) end)
    ctx:Apres(air and CFG.t_lacher_air or CFG.t_lacher, function(c)
        c.vitesse = nil
        sound.Play(SonCSK("s_pl_se_throw_kunai_00.wav"), ply:GetPos(), 70, 100, 1)
        hook.Run(E.PREFIXE .. "_Son", ply, SonCSK("s_pl_se_throw_kunai_00.wav"), "jouer")
        local a = ply:EyeAngles()
        local pos = ply:GetShootPos() + a:Forward() * 30 + a:Right() * 10 - a:Up() * 12

        local src = ply:GetShootPos()
        local trv = util.TraceLine({ start = src, endpos = src + ply:GetAimVector() * CFG.portee, filter = ply, mask = MASK_SHOT })
        local cible = c:CibleVisee(CFG.guidage_cone, CFG.portee)

        local vise = IsValid(cible) and (cible:WorldSpaceCenter() + Vector(0, 0, 12)) or trv.HitPos
        local d = vise:Distance(pos)
        local tvol = d / CFG.vitesse
        local dir = (vise + Vector(0, 0, 0.5 * CFG.gravite * tvol * tvol)) - pos
        if dir:LengthSqr() < 100 then dir = ply:GetAimVector() end
        dir:Normalize()
        sound.Play(SonCSK("s_kunai_swing.wav"), pos, 70, 100, 1)
        hook.Run(E.PREFIXE .. "_Son", ply, SonCSK("s_kunai_swing.wav"), "jouer")
        local k
        k = E.KunaiHirai(c, {
            trainee = "kunai",
            lanceur = ply, pos = pos, dir = dir, vitesse = CFG.vitesse, gravite = CFG.gravite, rayon_perso = CFG.rayon,
            portee = CFG.portee, vie = 60,
            guidage = IsValid(cible) and { cible = cible, rot = CFG.guidage_rot, fin = 2, decalage = Vector(0, 0, 12) } or nil,
            SurPlante = function(ent, ip, n)
                if not IsValid(ply) then ent:Remove() return end
                if ent.ArkTrainee then c:FxArretProjectile(ent.ArkTrainee, 0.25) ent.ArkTrainee = nil end
                sound.Play(SonCSK("s_kunai_hitwall.wav"), ip, 75, 100, 1)
                hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), SonCSK("s_kunai_hitwall.wav"), "jouer")
                if n and n.z > 0.7 then

                    local d = Vector(ent.Dir.x, ent.Dir.y, 0)
                    if d:LengthSqr() < 0.01 then d = Vector(1, 0, 0) end
                    d:Normalize()
                    d = (d * 0.35 - Vector(0, 0, 1)):GetNormalized()
                    ent:SetAngles(d:Angle())
                    ent:SetPos(ip - d * K.Recul(6))
                end
                if not Inscrire(ply, ent, nil) then return end
                hook.Run(E.PREFIXE .. "_Debug", string.format("KDF POSE %d/%d a (%.0f %.0f %.0f) normale=(%.2f %.2f %.2f) dist=%.0f",
                    #Etat(ply).kunais, MAX, ip.x, ip.y, ip.z, n.x, n.y, n.z, ip:Distance(ply:GetPos())))
            end,
            SurCible = function(ent, ip, n, touchee)
                if not IsValid(ply) then ent:Remove() return end
                if ent.ArkTrainee then c:FxArretProjectile(ent.ArkTrainee, 0.25) ent.ArkTrainee = nil end
                local point = PlanterSur(ent, touchee, ip, ent.Dir)

                if E.ImpactCoup then E.ImpactCoup(touchee, point, "kunai_lance", ply) end
                local f = math.random(2) == 1 and "s_kunai_hit.wav" or "s_kunai_hit2.wav"
                sound.Play(SonCSK(f), point, 75, 100, 1)
                hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), SonCSK(f), "jouer")
                c:Toucher(touchee, { degats = c.cfg.degats_marque or CFG.degats_marque, cle = "kdf_" .. ent:EntIndex(), reaction = "Kunai", depuis = ply:GetPos() })
                local mort = (touchee:IsPlayer() and not touchee:Alive()) or (not touchee:IsPlayer() and touchee:Health() <= 0)
                local e = Inscrire(ply, ent, not mort and touchee or nil)
                if e and mort then Tomber(ply, e) end
                hook.Run(E.PREFIXE .. "_Debug", string.format("KDF MARQUE %s os=%s point=(%.0f %.0f %.0f)",
                    touchee:IsPlayer() and touchee:Nick() or touchee:GetClass(), tostring(ent.ArkKDF_Os), point.x, point.y, point.z))
            end,

        })
        if IsValid(k) then
            k.ArkKDF_Lanceur = ply
            s.vol[#s.vol + 1] = k
        end
    end)

    ctx:Apres(math.max(CFG.gel, (air and CFG.t_lacher_air or CFG.t_lacher) + 0.05), function(c) c.vitesse = nil c:Fin("lance", true) end)
end

local JID_TP = "sub_minato_kunai_tp"
local function OptionsTP(ply)
    local t = SUB_JUTSU_TREE and SUB_JUTSU_TREE[JID_TP]
    local lvl = ARK_GetSubJutsuLevel and tonumber(ARK_GetSubJutsuLevel(ply, JID_TP)) or 0
    if not t or not t.levels or lvl < 1 then return nil end
    lvl = math.Clamp(lvl, 1, #t.levels)
    return lvl, { jid = JID_TP, surcharge = t.levels[lvl], nom = t.name }
end
E.KDF_OptionsTP = OptionsTP

local function DemanderTP(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    local lvl, o = OptionsTP(ply)
    if o then
        if ARK_IsOnCooldown and ARK_IsOnCooldown(ply, JID_TP) then Refus(ply, 2) return end
        -- technique apprise : meme porte que la barre (menottes, silence, sceau, possession...)
        if ARK_DeclencherTechniqueDirecte then
            if not Choisir(ply) then Refus(ply, 3) return end
            ARK_DeclencherTechniqueDirecte(ply, JID_TP)
            return
        end
    elseif ply:GetNW2Float(NW_TP, 0) > CurTime() then Refus(ply, 2) return end
    if not Choisir(ply) then Refus(ply, 3) return end
    ply.ArkMin_KDF_Demande = "tp"
    local ok, r = E.Lancer(ply, C, lvl, false, o)
    if not ok then ply.ArkMin_KDF_Demande = nil end
    hook.Run(E.PREFIXE .. "_Debug", "KDF TP demande -> " .. tostring(ok) .. " " .. tostring(r))
end
E.KDF_DemanderTP = DemanderTP

function E.KDF_ObjetUtilisable(ply)
    local oeil = ply:EyePos()
    local tr = util.TraceLine({ start = oeil, endpos = oeil + ply:GetAimVector() * CFG.ramasser, filter = ply, mask = MASK_SOLID })
    local e = tr.Entity
    return IsValid(e) and not e:IsWorld() and e:GetClass() ~= "ark_minato_kunai", e
end
function E.KDF_TouchE(ply)
    if not ply:Alive() or ply:InVehicle() then return end
    local w = ply:GetActiveWeapon()

    local serveur = ply:GetNWBool("InCombatMode", false) and OptionsTP(ply) ~= nil
    local arme = IsValid(w) and w.ArkMinatoArme == true
    if not serveur and not arme and (not IsValid(w) or w:GetClass() ~= ARME) then return end
    local u, e = E.KDF_ObjetUtilisable(ply)
    if u then hook.Run(E.PREFIXE .. "_Debug", "KDF E ignore : objet utilisable vise (" .. tostring(e:GetClass()) .. ")") return end
    if arme and not serveur then Refus(ply, 7) return end
    DemanderTP(ply)
end

E.Definir(C, {
    nom = "Kunai du Dieu de la Foudre",
    instructions = "Clic droit : lancer / planter un kunai Hiraishin (3 max, ils restent) ; E : téléportation sur le kunai visé (30 s) ; R près d'un kunai : le ramasser ; clic gauche libre",
    sons = {},
    modeles = { K.modele },
    gel = true,
    duree_max = 2,
    commun = {},

    niveaux = { [1] = { recharge = CFG.duree_anim, chakra = 0 } },

    -- La teleportation passe meme pendant un Rasengan / Chidori : on arrive
    -- au contact de la cible marquee, face a elle, et la sphere la frappe.
    PendantAutre = function(ply) return ply.ArkMin_KDF_Demande == "tp" end,

    Mode = function(ply)
        local d = ply.ArkMin_KDF_Demande
        ply.ArkMin_KDF_Demande = nil
        return d
    end,

    Verifier = function(ply, cfg, o, mode)
        local s = Etat(ply)
        Nettoyer(s)
        if mode == "tp" then
            if not Choisir(ply) then Refus(ply, 3) return false, "aucun kunai" end
            return true
        end
        if #s.kunais + #s.vol >= MAX then Refus(ply, 1) return false, "plein" end
        return true
    end,
    Lancer = function(ctx)
        if ctx.mode == "tp" then return TP(ctx) end
        return Lancer(ctx)
    end,
    Nettoyer = function(ctx)
        if ctx.cache and IsValid(ctx.ply) then Visible(ctx.ply, true) end
    end,
})

do
    local sw = weapons.GetStored(ARME)
    if sw then
        function sw:PrimaryAttack() end
        function sw:SecondaryAttack()
            if not IsFirstTimePredicted() then return end
            self:SetNextSecondaryFire(CurTime() + 0.3)
            if SERVER then E.Lancer(self:GetOwner(), C) end
        end
        sw.Instructions = E.Techniques[C] and E.Techniques[C].instructions or sw.Instructions
    end
end

