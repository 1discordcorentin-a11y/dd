-- oink.industries
-- lua source: addons/ark_ermite_limace/lua/ark_ermite/techniques/_limace_commun.lua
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

local E = ARK_ERMITE
if SERVER then AddCSLuaFile("ark_ermite/cl_rdl_rendu.lua") elseif not RDL then include("ark_ermite/cl_rdl_rendu.lua") end
E.LIMACE_FX = E.LIMACE_FX or {}
function E.RDL_Aura(rim, bruit)
    return { rim = { couleur = rim, boost = 1.6, exposant = 3.8 },
        bruit = { couleur = bruit, alpha = 0.06, echelle = 2.0, vitesse = 0.6 },
        lueur = { intensite = 0.6, serre = 0.08, moyen = 0.3, large = 0.5, seuil = true, coque = 0.2 } }
end
if SERVER then
    E.LimaceBuffs = E.LimaceBuffs or {}
    local BUFFS = E.LimaceBuffs

    -- ALLIES = MEME FACTION DE PERSONNAGE. Sur ce serveur tous les joueurs ont la meme Team() : le test
    -- d'origine faisait de tout le monde un allie. Meme regle que la Katsuyu du serveur
    -- (ark_summon_katsuyu, HealTick) : un joueur sans faction n'est l'allie de personne ; un allie a
    -- terre (KO) n'est pas soigne. Le hook ArkErm_Allie reste prioritaire.
    function E.LimaceAllie(ply, e)
        if not IsValid(e) or e == ply or not e:IsPlayer() or not e:Alive() then return false end
        local r = hook.Run("ArkErm_Allie", ply, e)
        if r ~= nil then return r and true or false end
        if e:GetNWBool("Ark_KO", false) then return false end
        local f = IsValid(ply) and ply:IsPlayer() and ply:GetNWString("CharacterFaction", "") or ""
        return f ~= "" and e:GetNWString("CharacterFaction", "") == f
    end
    function E.LimaceAllies(ply, centre, rayon)
        local out = {}
        for _, e in ipairs(ents.FindInSphere(centre, rayon)) do
            if E.LimaceAllie(ply, e) then out[#out + 1] = e end
        end
        return out
    end

    -- SOIN PAR LE CHEMIN ARKAIA. Les PV des joueurs sont ceux du core (ARK_GetHP), pas Health() :
    -- SetHealth ne soignait personne. ARK_AddHP(cible, soin, source) est le seul chemin qui affiche le
    -- chiffre vert, et il applique les bonus de soin sortants de la source (le lanceur).
    function E.LimaceSoin(e, n, source)
        if not IsValid(e) or n <= 0 then return 0 end
        if e:IsPlayer() and not e:Alive() then return 0 end
        local gain
        if e:IsPlayer() and ARK_AddHP and ARK_GetHP then
            local avant = ARK_GetHP(e)
            ARK_AddHP(e, n, IsValid(source) and source or nil)
            gain = ARK_GetHP(e) - avant
        else
            local avant = e:Health()
            e:SetHealth(math.min(math.max(e:GetMaxHealth(), avant), avant + n))
            gain = e:Health() - avant
        end
        hook.Run("ArkErm_Soin", e, gain)
        return gain
    end

    function E.LimaceFxCible(e, cle, duree)
        if not IsValid(e) then return end
        e:SetNW2Int("ArkErm_LBn_" .. cle, (e:GetNW2Int("ArkErm_LBn_" .. cle, 0) + 1) % 1000)
        e:SetNW2Float("ArkErm_LB_" .. cle, CurTime() + duree)
    end
    function E.LimaceFxCibleArret(e, cle)
        if IsValid(e) then e:SetNW2Float("ArkErm_LB_" .. cle, 0) end
    end

    function E.LimaceBuff(e, cle, o)
        if not IsValid(e) then return end
        E.LimaceBuffRetirer(e, cle, "rafraichi", true)
        local t = CurTime()
        local b = {
            fin = t + (o.duree or 10), cd_mult = o.cd_mult or 1, dmg_mult = o.dmg_mult or 1, subis_mult = o.subis_mult or 1,
            soin = o.soin or 0, periode = o.soin_periode or 1, prochain = t + (o.soin_periode or 1), fx = o.fx,
            fondu = o.fondu_son or 0.5, code = o.code or cle,
            defense_mult = o.defense_mult or 1, melee_mult = o.melee_mult or 1, attaque_mult = o.attaque_mult or 1,
            malus = o.malus and true or false, SurFin = o.SurFin, source = o.source,
        }
        if o.son then
            local s = CreateSound(e, o.son)
            if s then s:SetSoundLevel(75) s:Play() b.son = s hook.Run(E.PREFIXE .. "_Son", e, o.son, "jouer") end
        end
        if b.fx then E.LimaceFxCible(e, b.fx, o.duree or 10) end
        BUFFS[e] = BUFFS[e] or {}
        BUFFS[e][cle] = b
        hook.Run("ArkErm_Buff", e, cle, "debut")
    end

    function E.LimaceBuffRetirer(e, cle, motif, sansFx)
        local l = BUFFS[e]
        local b = l and l[cle]
        if not b then return end
        l[cle] = nil
        if next(l) == nil then BUFFS[e] = nil end
        if b.son then b.son:FadeOut(b.fondu) end
        if b.fx and not sansFx then E.LimaceFxCibleArret(e, b.fx) end
        if b.SurFin then pcall(b.SurFin, e, motif) end
        hook.Run("ArkErm_Buff", e, cle, "fin", motif)
    end

    -- Le soin retire les malus du module ET les controles doux du core (ralenti, enracinement,
    -- silence, aveuglement, vertige, peur). Jamais l'etourdissement ni le sommeil : ARK_CC.ClearAll les
    -- retirerait aussi, donc type par type. Pas les controles que le joueur s'est poses
    -- lui-meme (contrepartie d'une technique : Armure du Chaos, Bubulle, Rasenshuriken) :
    -- meme regle que ARK_CC.CoupeIncantation, auteur == joueur.
    local MALUS_CC = { "slow", "root", "silence", "blind", "vertige", "fear" }
    function E.LimaceRetirerMalus(e)
        for cle, b in pairs(BUFFS[e] or {}) do if b.malus then E.LimaceBuffRetirer(e, cle, "malus retire") end end
        if IsValid(e) and e:IsPlayer() and e._CC and ARK_CC and ARK_CC.Remove and ARK_CC.Types then
            local par = e._CC_Par
            for _, t in ipairs(MALUS_CC) do
                if ARK_CC.Types[t] and e._CC[t] then
                    local aRetirer = {}
                    for src in pairs(e._CC[t]) do
                        if not (par and par[t .. "|" .. src] == e) then aRetirer[#aRetirer + 1] = src end
                    end
                    for _, src in ipairs(aRetirer) do ARK_CC.Remove(e, t, src) end
                end
            end
        end
    end

    function E.LimaceMult(e, champ)
        local l = BUFFS[e]
        if not l then return 1 end
        local m = 1
        for _, b in pairs(l) do m = m * (b[champ] or 1) end
        return m
    end

    timer.Create("ArkErm_LimaceBuffs", 0.1, 0, function()
        local t = CurTime()
        for e, l in pairs(BUFFS) do
            if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then
                for cle in pairs(l) do E.LimaceBuffRetirer(e, cle, "mort") end
            else
                for cle, b in pairs(l) do
                    if t >= b.fin then
                        E.LimaceBuffRetirer(e, cle, "fin")
                    else
                        if b.soin > 0 and t >= b.prochain then
                            b.prochain = b.prochain + b.periode
                            E.LimaceSoin(e, b.soin, b.source)
                        end

                        if b.cd_mult > 1 and e:IsPlayer() then
                            local pre = e:SteamID64() .. "_"
                            for k, fin in pairs(E.Recharges) do
                                if fin > t and string.sub(k, 1, #pre) == pre then E.Recharges[k] = fin - 0.1 * (b.cd_mult - 1) end
                            end
                        end
                    end
                end
            end
        end
    end)

    hook.Add("EntityTakeDamage", "ArkErm_LimaceBuffs", function(cible, dmg)
        if next(BUFFS) == nil then return end
        local att = dmg:GetAttacker()
        local ty = dmg:GetDamageType()
        local m = 1 / E.LimaceMult(cible, "defense_mult")
        if IsValid(att) then
            m = m * E.LimaceMult(att, "attaque_mult")
            if bit.band(ty, DMG_PREVENT_PHYSICS_FORCE) ~= 0 and dmg:GetInflictor() == att then
                m = m * E.LimaceMult(att, "dmg_mult") * E.LimaceMult(cible, "subis_mult")
            end
            if bit.band(ty, bit.bor(DMG_CLUB, DMG_SLASH)) ~= 0 then m = m * E.LimaceMult(att, "melee_mult") end
        end
        if m ~= 1 then dmg:ScaleDamage(m) end
    end)
    hook.Add("PlayerDeath", "ArkErm_LimaceBuffs", function(p) for cle in pairs(BUFFS[p] or {}) do E.LimaceBuffRetirer(p, cle, "mort") end end)
    hook.Add("PlayerDisconnected", "ArkErm_LimaceBuffs", function(p) for cle in pairs(BUFFS[p] or {}) do E.LimaceBuffRetirer(p, cle, "deconnexion") end end)
end
if CLIENT then

    local OS_CP = {
        [10] = "ValveBiped.Bip01_Head1", [11] = "ValveBiped.Bip01_R_Hand", [12] = "ValveBiped.Bip01_L_Hand",
        [13] = "ValveBiped.Bip01_R_UpperArm", [14] = "ValveBiped.Bip01_L_UpperArm", [15] = "ValveBiped.Bip01_R_Forearm",
        [16] = "ValveBiped.Bip01_L_Forearm", [17] = "ValveBiped.Bip01_Spine1", [18] = "ValveBiped.Bip01_Spine2",
        [19] = "ValveBiped.Bip01_R_Calf", [20] = "ValveBiped.Bip01_L_Calf", [21] = "ValveBiped.Bip01_R_Foot",
        [22] = "ValveBiped.Bip01_L_Foot", [23] = "ValveBiped.Bip01_Pelvis",
    }
    function E.LimacePoserOs(p, e, cps, haut)
        local corps = (E.CorpsVisible and E.CorpsVisible(e)) or e
        local repli
        for _, cp in ipairs(cps) do
            local pos
            if cp == 24 then pos = e:GetPos()
            else
                local i = OS_CP[cp] and corps:LookupBone(OS_CP[cp])
                local m = i and corps:GetBoneMatrix(i)
                pos = m and m:GetTranslation()
            end
            if not pos then
                repli = repli or (e:GetPos() + Vector(0, 0, haut or 40))
                pos = repli
            end
            p:SetControlPoint(cp, pos)
        end
    end

    -- NOMS NW2 PRECALCULES (P-L01) : plus de concatenation par joueur et par cle a chaque passage.
    local function Noms(cle, d)
        d.nw, d.nwn = d.nw or ("ArkErm_LB_" .. cle), d.nwn or ("ArkErm_LBn_" .. cle)
        return d.nw, d.nwn
    end
    -- Ensemble actif : un joueur n'est examine que si une de ses NW2 d'aura vient de changer, ou s'il a
    -- deja une aura a suivre. Au repos (aucun soin en cours), le module ne coute rien.
    local actifs = {}
    local prefixeNW = "ArkErm_LB"
    hook.Add("EntityNetworkedVarChanged", "ArkErm_LimaceFx", function(ent, nom)
        if string.sub(nom, 1, #prefixeNW) == prefixeNW and IsValid(ent) and ent:IsPlayer() then actifs[ent] = true end
    end)

    local vus = setmetatable({}, { __mode = "k" })
    local V = Vector()
    local ANG = Angle()
    timer.Create("ArkErm_LimaceFx", 0.2, 0, function()
        if next(actifs) == nil and next(vus) == nil then return end
        local t = CurTime()
        for e in pairs(vus) do actifs[e] = true end
        for e in pairs(actifs) do
            actifs[e] = nil
            if not IsValid(e) then continue end
            local rec = vus[e]
            local reste = false
            for cle, d in pairs(E.LIMACE_FX) do
                local nw, nwn = Noms(cle, d)
                local fin = e:GetNW2Float(nw, 0)
                local r = rec and rec[cle]
                if fin > t and not e:IsDormant() then
                    reste = true
                    local n = e:GetNW2Int(nwn, 0)
                    if not r or r.n ~= n or not (r.p and r.p:IsValid()) and d.boucle then
                        if r and r.p and r.p:IsValid() then r.p:StopEmission() end

                        local function Creer(sys, os_)
                            V:SetUnpacked(0, 0, d.haut or 0)
                            ANG.y = e:GetAngles().y
                            local q = CreateParticleSystemNoEntity(sys, e:GetPos() + V, ANG)
                            if q and q:IsValid() then
                                q:SetControlPoint(1, Vector(1, 0, 0))
                                E.SuiviCamera(q)
                                if os_ then E.LimacePoserOs(q, e, os_, d.haut or 0) end
                            end
                            return q
                        end
                        if r then for _, q in ipairs(r.freres or {}) do if q.p and q.p:IsValid() then q.p:StopEmission() end end end
                        if r and RDL then RDL.Retirer(r) end
                        local p = Creer(d.systeme, d.os)
                        local freres = {}
                        for _, fr in ipairs(d.freres or {}) do freres[#freres + 1] = { p = Creer(fr.systeme, fr.os), os = fr.os } end
                        rec = rec or {}
                        vus[e] = rec
                        rec[cle] = { n = n, p = p, haut = d.haut or 0, os = d.os, freres = freres }
                        if RDL and d.rdl and p then
                            local corps = (E.CorpsVisible and E.CorpsVisible(e)) or e
                            rec[cle].rdl, rec[cle].rdlCorps = d.rdl, corps
                            RDL.Ajouter(rec[cle], corps, { p }, d.rdl)
                        end
                    end
                elseif r and r.p then
                    if RDL then RDL.Retirer(r) end
                    if r.p:IsValid() then r.p:StopEmission() end
                    r.p = nil
                    for _, q in ipairs(r.freres or {}) do if q.p and q.p:IsValid() then q.p:StopEmission() end end
                    r.freres = nil
                end
            end
            -- plus rien a suivre sur ce joueur : il sort du suivi (et de la boucle par image)
            if not reste and rec then
                local vide = true
                for _, r in pairs(rec) do if r.p then vide = false break end end
                if vide then vus[e] = nil end
            end
        end
    end)

    -- Suivi par image des auras posees (P-L02) : sortie immediate s'il n'y en a aucune, un seul
    -- vecteur de travail (SetUnpacked) au lieu d'un Vector() par effet et par image.
    local VB = Vector()
    hook.Add("Think", "ArkErm_LimaceFxSuivi", function()
        if next(vus) == nil then return end
        for e, rec in pairs(vus) do
            if IsValid(e) then
                local base = e:GetPos()
                for _, r in pairs(rec) do
                    if r.p and r.p:IsValid() then
                        VB:SetUnpacked(base.x, base.y, base.z + r.haut)
                        r.p:SetControlPoint(0, VB)
                        if r.os then E.LimacePoserOs(r.p, e, r.os, r.haut) end
                        if r.rdl and RDL then
                            local corps = (E.CorpsVisible and E.CorpsVisible(e)) or e
                            if corps ~= r.rdlCorps then r.rdlCorps = corps RDL.Ajouter(r, corps, { r.p }, r.rdl) end
                        end
                    end
                    for _, q in ipairs(r.freres or {}) do
                        if q.p and q.p:IsValid() then
                            VB:SetUnpacked(base.x, base.y, base.z + r.haut)
                            q.p:SetControlPoint(0, VB)
                            if q.os then E.LimacePoserOs(q.p, e, q.os, r.haut) end
                        end
                    end
                end
            end
        end
    end)
end

