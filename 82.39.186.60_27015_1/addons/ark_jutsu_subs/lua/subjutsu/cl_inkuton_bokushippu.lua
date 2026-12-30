-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_inkuton_bokushippu.lua
--[[
    INKUTON : BOKUSHIPPU — rendu (client). Logique et config : autorun/sub_inkuton_bokushippu.lua.
    DA (v3, 26/11, retours de xwq) : encre noire et blanc papier, le style de l'Inkuton ; plus de cramoisi.

    - Elan : l'encre monte des pieds a la tete du lanceur (le corps ET la tete du personnage, redessines avec une
      peau d'encre luisante sous un plan de coupe qui monte), gouttes qui convergent ; un pinceau d'encre (celui de
      Shomei, reduit) se forme dans sa main droite.
    - Ruee : une trainee d'encre de son point de depart a son arrivee, a travers la cible (grand trait noir cerne de
      blanc et deux fouets qui s'enroulent), gerbes au depart, le long de la course et a l'arrivee.
    - Le coup : UN seul coup de pinceau (geste « pinceau et parchemin ») ; la pointe laisse un trait d'encre dans
      l'air. Ensuite le pinceau se defait en gouttes et le lanceur perd sa peau d'encre.
    - La prison : quand le coup porte, des liens d'encre jaillissent du sol et s'enroulent autour de la cible (jusque
      par-dessus la tete), l'encre lui monte aux hanches, une flaque a ses pieds, pendant l'etourdissement.
    - La zone : l'encre se repand d'elle-meme depuis la cible (pas de geste du lanceur) : les liens et la peau
      coulent vers le sol, la flaque s'etend, des coulees filent jusqu'au bord, le cercle se trace ; la cible est
      relachee quand l'encre a fini de couler. Brume et projections tiennent toute la duree.
    - Voile : chez un ennemi dans la zone (NW ArkBoku_Voile, pose par le serveur seulement s'il est aveugle),
      l'encre couvre l'ecran (aveugle_opacite), coule, puis s'efface aveugle_apres s apres sa sortie.
]]
local B = ARK_INKUTON_BOKU
if not B then return end
local DOS = "slayn/arkaia/arkaia_inkuton_bokushippu/"
local SH = "slayn/arkaia/arkaia_inkuton_shomei/"        -- encre commune (Shomei Massatsu)

local function Sprite(chemin, additif, alias)
    local p = { ["$basetexture"] = chemin, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 }
    if additif then p["$additive"] = 1 else p["$translucent"] = 1 end
    return CreateMaterial("ark_boku_" .. alias, "UnlitGeneric", p)
end
local M = {
    peau = CreateMaterial("ark_boku_peau3", "VertexLitGeneric", { ["$basetexture"] = DOS .. "encre_peau",
        ["$envmap"] = "env_cubemap", ["$envmaptint"] = "[0.22 0.22 0.24]", ["$translucent"] = 1, ["$halflambert"] = 1 }),
    trait = Sprite(SH .. "encre_trait", false, "trait"),
    halo = Sprite(SH .. "encre_trait_halo", false, "halo"),
    goutte = { Sprite(SH .. "goutte_1", false, "goutte1"), Sprite(SH .. "goutte_2", false, "goutte2"),
               Sprite(SH .. "goutte_3", false, "goutte3") },
    brume = Sprite(SH .. "goutte_4", false, "brume"),
    sol = Sprite(DOS .. "sol_encre", false, "sol"),
    ecran = Sprite(DOS .. "ecran_encre", false, "ecran"),
    coulures = Sprite(DOS .. "coulures", false, "coulures"),
    bord = Sprite(DOS .. "bord_encre", false, "bord"),
}
B.M = M

local NOIR = Color(10, 8, 10)
local BLANC = Color(246, 244, 238)
local HAUT = Vector(0, 0, 1)
local function Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end

local function Interne(cle, defaut)
    local e = SUB_JUTSU_TREE and SUB_JUTSU_TREE[B.JID]
    local v = e and e.interne and e.interne[cle]
    return v ~= nil and v or defaut
end
local function Son(cle, pos, niveau, vol, ton)
    local s = Interne(cle)
    if s then sound.Play(s, pos, niveau or 80, ton or 100, vol or 1) end
    local s2 = Interne(cle .. "_2")
    if s2 then sound.Play(s2, pos, niveau or 80, ton or 100, (vol or 1) * (Interne(cle .. "_2_vol", 0.8))) end
end

local MDL_PINCEAU = Interne("pinceau", "models/slayn/arkaia/arkaia_inkuton_pinceau/arkaia_inkuton_pinceau.mdl")
util.PrecacheModel(MDL_PINCEAU)
-- le pinceau dans la main droite : repere de l'os de la main (ValveBiped), la paume a `pos`, le manche selon
-- l'axe Z de `ang` ; modele de Shomei (pointe a l'origine, manche vers +Z, 153 u) reduit a `ech`, tenu a `prise` u
-- de la pointe (unites du modele). Regle au banc : tenu comme une arme, poils vers l'avant (cote du pouce).
B.PINCEAU = B.PINCEAU or { pos = Vector(3.5, -1.5, 0), ang = Angle(0, 0, 90), ech = 0.17, prise = 118 }

local Peaux = {}        -- [ent] = { debut, monte, finPrevue, fin, cocon, hmax, fonte }
local Pinceaux = {}     -- [lanceur] = { debut, finPrevue, coup, fin, csm, pointe, hist }
local Effets = {}       -- trainees, prisons
local Zones = {}
B.Peaux, B.Pinceaux, B.Effets, B.Zones = Peaux, Pinceaux, Effets, Zones

local function Emetteur(pos)
    return ParticleEmitter(pos, false)
end

local function Gerbe(pos, n, force, haut, tailles)
    local em = Emetteur(pos)
    if not em then return end
    for _ = 1, n do
        local q = em:Add(M.goutte[math.random(1, 3)], pos + VectorRand() * 6)
        if q then
            local v = VectorRand()
            v.z = math.abs(v.z) * 0.8 + (haut or 0.2)
            q:SetVelocity(v * math.Rand(force * 0.4, force)) q:SetGravity(Vector(0, 0, -560))
            q:SetDieTime(math.Rand(0.6, 1.2)) q:SetStartAlpha(250) q:SetEndAlpha(0)
            q:SetStartSize(math.Rand(tailles or 1.5, (tailles or 1.5) * 2.6)) q:SetEndSize(0.6)
            q:SetRoll(math.Rand(0, 6.28)) q:SetCollide(true) q:SetBounce(0.04)
        end
    end
    em:Finish()
end

local function Hauteur(e)
    return (e:OBBMaxs().z + 6) * (e:GetModelScale() or 1)
end

local function Vu(e)
    return IsValid(e) and not e:IsDormant() and not (e == LocalPlayer() and not e:ShouldDrawLocalPlayer())
end

-- ── reseau ─────────────────────────────────────────────────────────────────────────────────────────────
net.Receive("ArkBoku_Elan", function()
    local ply = net.ReadEntity()
    local cible = net.ReadEntity()
    local depart = net.ReadVector()
    local arrivee = net.ReadVector()
    local elan = net.ReadFloat()
    if not IsValid(ply) then return end
    local now = CurTime()
    Peaux[ply] = { debut = now, monte = math.max(0.12, elan * 0.75), finPrevue = now + elan + 2.5 }
    local ancien = Pinceaux[ply]
    if ancien and IsValid(ancien.csm) then ancien.csm:Remove() end
    Pinceaux[ply] = { debut = now, finPrevue = now + elan + 2.5, hist = {} }
    Son("son_elan", ply:GetPos(), 78, 0.9)
    -- l'encre converge sur lui : des gouttes montent du sol et filent vers son corps
    local c = ply:WorldSpaceCenter()
    local em = Emetteur(c)
    if em then
        for k = 1, 34 do
            local a, r = (k / 34) * 6.283 + math.Rand(-0.1, 0.1), math.Rand(50, 95)
            local p = ply:GetPos() + Vector(math.cos(a) * r, math.sin(a) * r, math.Rand(2, 40))
            local q = em:Add(M.goutte[math.random(1, 3)], p)
            if q then
                local but = c + Vector(0, 0, math.Rand(-24, 26))
                q:SetVelocity((but - p) / math.max(0.12, elan * 0.9)) q:SetAirResistance(0)
                q:SetDieTime(math.max(0.12, elan * 0.9)) q:SetStartAlpha(0) q:SetEndAlpha(255)
                q:SetStartSize(math.Rand(1.2, 2.6)) q:SetEndSize(math.Rand(2.4, 4.2)) q:SetRoll(math.Rand(0, 6.28))
            end
        end
        em:Finish()
    end
end)

net.Receive("ArkBoku_Impact", function()
    local ply = net.ReadEntity()
    local cible = net.ReadEntity()
    local d0 = net.ReadVector()
    local arrivee = net.ReadVector()
    local coup = net.ReadFloat()
    local geste = net.ReadFloat()
    local now = CurTime()
    local A, Bp = d0 + HAUT * 44, arrivee + HAUT * 44
    local milieu = IsValid(cible) and cible:WorldSpaceCenter() or (A + Bp) * 0.5
    Effets[#Effets + 1] = { type = "trainee", t0 = now, A = A, B = Bp, M = milieu, graine = math.random(1, 999) }
    -- gerbes : au depart, le long de la course, a l'arrivee
    Gerbe(A, 14, 260, 0.2, 1.5)
    for k = 1, 5 do Gerbe(LerpVector(k / 6, A, Bp) + VectorRand() * 8, 4, 160, 0.3, 1.2) end
    Gerbe(Bp, 18, 320, 0.1, 1.8)
    Son("son_ruee", Bp, 85, 1)
    -- le coup de pinceau : le trait suit la pointe pendant le geste ; puis le pinceau se defait, l'encre tombe
    local p = IsValid(ply) and Pinceaux[ply]
    if p then
        p.coup = now
        p.finCoup = now + math.max(0.3, coup + 0.35)
        p.finPrevue = now + math.max(0.5, math.min(geste, coup + 0.9))
    end
    local pe = IsValid(ply) and Peaux[ply]
    if pe and not pe.cocon then pe.finPrevue = now + math.max(0.5, math.min(geste, coup + 0.9)) end
    -- le corps face a la cible pendant le coup (sinon les jambes gardent le cap de la course : coup dos a la cible)
    if IsValid(ply) then
        local vers = (IsValid(cible) and cible:GetPos() or d0) - arrivee
        if vers:Length2DSqr() > 1 then
            ply.ArkBokuCapLacet = vers:Angle().y
            ply.ArkBokuCapFin = now + math.max(0.3, geste) + 0.1
        end
    end
    timer.Simple(math.max(0, coup - 0.12), function()
        if IsValid(ply) then Son("son_coup", ply:WorldSpaceCenter(), 84, 1) end
    end)
end)

net.Receive("ArkBoku_Prison", function()
    local ply = net.ReadEntity()
    local cible = net.ReadEntity()
    local stun = net.ReadFloat()
    local now = CurTime()
    -- l'encre gicle de la pointe du pinceau
    local p = IsValid(ply) and Pinceaux[ply]
    if p and p.pointe then Gerbe(p.pointe, 10, 200, 0.2, 1.4) end
    if not IsValid(cible) or stun <= 0 then return end
    local H = Hauteur(cible)
    Peaux[cible] = { debut = now, monte = 0.3, finPrevue = now + stun, cocon = true, hmax = 0.46 }
    local liens = {}
    local n = 7
    for k = 1, n do
        local haut = k <= 2          -- deux liens se referment par-dessus la tete
        liens[k] = { ph = (k / n) * 6.283 + math.Rand(-0.3, 0.3), sens = (k % 2 == 0) and 1 or -1,
                     tours = math.Rand(0.9, 1.5), h0 = haut and math.Rand(0, 8) or math.Rand(0, 22),
                     h1 = haut and H * math.Rand(1.0, 1.08) or H * math.Rand(0.55, 0.92),
                     r = math.Rand(12, 17), larg = math.Rand(4, 6.5), dl = math.Rand(0, 0.14),
                     vit = math.Rand(0.35, 0.8), haut = haut }
    end
    Effets[#Effets + 1] = { type = "prison", t0 = now, fin = now + stun, cible = cible, liens = liens,
                            rot = math.Rand(0, 360) }
    local milieu = cible:WorldSpaceCenter()
    Gerbe(cible:GetPos() + HAUT * 6, 24, 260, 0.6, 1.8)
    local em = Emetteur(milieu)
    if em then
        local c = em:Add(M.goutte[3], milieu + (EyePos() - milieu):GetNormalized() * 10)
        if c then c:SetDieTime(0.3) c:SetStartAlpha(255) c:SetEndAlpha(0) c:SetStartSize(12) c:SetEndSize(46) c:SetRoll(math.Rand(0, 6.28)) end
        em:Finish()
    end
    Son("son_impact", milieu, 90, 1)
    if cible == LocalPlayer() then util.ScreenShake(cible:GetPos(), 8, 18, 0.5, 200) end
end)

local function CreerCoulees(z)
    -- des coulees d'encre filent du centre jusqu'au bord, en serpentant (posees sur le sol une fois pour toutes)
    z.coulees = {}
    for k = 1, 9 do
        local a = (k / 9) * 6.283 + math.Rand(-0.3, 0.3)
        local L = z.rayon * math.Rand(0.62, 1.0)
        local ond, ph, ond2, ph2 = math.Rand(30, 60), math.Rand(0, 6.28), math.Rand(8, 18), math.Rand(0, 6.28)
        local pts = {}
        for i = 1, 10 do
            local s = (i - 1) / 9
            local d = Vector(math.cos(a), math.sin(a), 0)
            local cote = Vector(-d.y, d.x, 0)
            local p = z.centre + d * (L * s) + cote * ((math.sin(s * 4 + ph) * ond + math.sin(s * 13 + ph2) * ond2) * s)
            local tr = util.TraceLine({ start = p + Vector(0, 0, 80), endpos = p - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
            pts[i] = Vector(p.x, p.y, (tr.Hit and tr.HitPos.z or z.centre.z) + 2.2)
        end
        z.coulees[k] = { pts = pts, dl = math.Rand(0, 0.25), larg = math.Rand(14, 22) }
    end
end

net.Receive("ArkBoku_Zone", function()
    local ply = net.ReadEntity()
    local centre = net.ReadVector()
    local rayon = net.ReadUInt(11)
    local duree = net.ReadFloat()
    local source = net.ReadEntity()
    local now = CurTime()
    local z = { lanceur = ply, centre = centre, rayon = rayon, t0 = now, fin = now + duree, reste = 0 }
    Zones[#Zones + 1] = z
    CreerCoulees(z)
    -- l'encre quitte la cible : liens et peau coulent vers le sol jusqu'a ce qu'elle soit relachee
    if IsValid(source) then
        for _, fx in ipairs(Effets) do
            if fx.type == "prison" and fx.cible == source and not fx.fonte then fx.fonte = now end
        end
        local p = Peaux[source]
        if p and p.cocon and not p.fonte then p.fonte = now end
    end
    Gerbe(centre + HAUT * 8, 30, 380, 0.25, 2.0)
    Son("son_liberation", centre + HAUT * 20, 92, 1)
    z.prochainSon = now + 0.9
    if EyePos():DistToSqr(centre) < (rayon + 300) ^ 2 then util.ScreenShake(centre, 5, 14, 0.7, rayon + 300) end
end)

-- ── le cap du lanceur pendant le coup ──────────────────────────────────────────────────────────────────
-- Inscrit au catalogue du dessin des joueurs (ark_core cl_ark_dessin_joueur.lua) : appele seulement pendant le coup.
local capSauve = setmetatable({}, { __mode = "k" })
local capFixe = Angle()
local function PoserCap(ply)
    local fin = ply.ArkBokuCapFin
    if not fin then return false end
    -- fin depassee : l'etat s'efface, le catalogue cesse d'appeler ce hook
    if CurTime() > fin or not ply.ArkBokuCapLacet then ply.ArkBokuCapFin, ply.ArkBokuCapLacet = nil, nil return false end
    local s = capSauve[ply]
    if not s then s = Angle() capSauve[ply] = s end
    s:Set(ply:GetRenderAngles())
    capFixe.y = ply.ArkBokuCapLacet
    ply:SetRenderAngles(capFixe)
    ply.ArkBokuCapPose = true
    return true
end
local function RendreCap(ply)
    if not ply.ArkBokuCapPose then return end
    ply.ArkBokuCapPose = nil
    local s = capSauve[ply]
    if s then ply:SetRenderAngles(s) end
end
hook.Add("PrePlayerDraw", "ArkBoku_Cap", function(ply) PoserCap(ply) end)
hook.Add("PostPlayerDraw", "ArkBoku_CapFin", function(ply) RendreCap(ply) end)

-- ── peau d'encre (corps + tete du personnage, redessines) ──────────────────────────────────────────────
local function DessinerPeaux(now)
    for e, p in pairs(Peaux) do
        if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then
            Peaux[e] = nil
        else
            if not p.fin and now >= p.finPrevue then p.fin = now end
            local a = 1
            if p.fin then a = 1 - Lisse((now - p.fin) / 0.35) end
            if a <= 0.01 then
                Peaux[e] = nil
            elseif Vu(e) then
                local base = e:GetPos().z
                local k = Lisse((now - p.debut) / p.monte)
                -- la fonte : l'encre redescend jusqu'au sol avant que la cible soit relachee
                if p.fonte then k = k * (1 - Lisse((now - p.fonte) / math.max(0.2, p.finPrevue - p.fonte))) end
                local h = base + Hauteur(e) * (p.hmax or 1) * k
                local ancien = render.EnableClipping(true)
                render.PushCustomClipPlane(Vector(0, 0, -1), -h)
                render.MaterialOverride(M.peau)
                render.SetBlend((p.cocon and 0.95 or 0.88) * a)
                local garde = ARK_PasseRefraction
                ARK_PasseRefraction = true            -- les cosmetiques (lames d'Enketsu...) ne se redessinent pas
                -- (DrawModel d'un joueur repasse par Pre/PostPlayerDraw : le cap du coup s'y applique aussi)
                e:DrawModel()
                if IsValid(e.ARKHead) then e.ARKHead:DrawModel() end
                ARK_PasseRefraction = garde
                render.SetBlend(1)
                render.MaterialOverride(nil)
                render.PopCustomClipPlane()
                render.EnableClipping(ancien)
                -- l'encre coule
                if (p.prochaineGoutte or 0) < now and a > 0.5 and h - base > 6 then
                    p.prochaineGoutte = now + (p.cocon and 0.12 or 0.06)
                    local em = Emetteur(e:GetPos())
                    if em then
                        local q = em:Add(M.goutte[math.random(1, 2)], e:GetPos() + Vector(math.Rand(-10, 10), math.Rand(-10, 10),
                            math.Rand(6, math.max(8, h - base - 4))))
                        if q then
                            q:SetVelocity(Vector(0, 0, -20)) q:SetGravity(Vector(0, 0, -480)) q:SetDieTime(0.7)
                            q:SetStartAlpha(240) q:SetEndAlpha(0) q:SetStartSize(math.Rand(0.8, 1.6)) q:SetEndSize(0.5)
                            q:SetCollide(true)
                        end
                        em:Finish()
                    end
                end
            end
        end
    end
end

-- ── le pinceau dans la main ────────────────────────────────────────────────────────────────────────────
local function DessinerPinceaux(now)
    for e, p in pairs(Pinceaux) do
        if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then
            if IsValid(p.csm) then p.csm:Remove() end
            Pinceaux[e] = nil
        else
            if not p.fin and now >= p.finPrevue then
                p.fin = now
                -- le pinceau se defait en gouttes
                if p.pointe then Gerbe(p.pointe, 12, 140, 0.3, 1.3) end
            end
            local a = p.fin and (1 - Lisse((now - p.fin) / 0.25)) or 1
            if a <= 0.01 then
                if IsValid(p.csm) then p.csm:Remove() end
                Pinceaux[e] = nil
            elseif Vu(e) then
                local main = e:LookupBone("ValveBiped.Bip01_R_Hand")
                local mat = main and e:GetBoneMatrix(main)
                if mat then
                    if not IsValid(p.csm) then
                        p.csm = ClientsideModel(MDL_PINCEAU, RENDERGROUP_OPAQUE)
                        if IsValid(p.csm) then p.csm:SetNoDraw(true) end
                    end
                    if IsValid(p.csm) then
                        local R = B.PINCEAU
                        -- il se forme d'encre : grandit depuis la paume
                        local ech = R.ech * Lisse((now - p.debut) / 0.22)
                        local pos, ang = LocalToWorld(R.pos, R.ang, mat:GetTranslation(), mat:GetAngles())
                        local pointe = pos - ang:Up() * (R.prise * ech)
                        p.csm:SetModelScale(math.max(0.01, ech))
                        p.csm:SetPos(pointe)
                        p.csm:SetAngles(ang)
                        p.csm:SetupBones()
                        render.SetBlend(a)
                        p.csm:DrawModel()
                        render.SetBlend(1)
                        p.pointe = pointe
                        -- le trait suit la pointe pendant le coup ; un saut de plus de 60 u (la ruee, vue avec le
                        -- retard d'interpolation) repart de zero : pas de trait a travers la carte
                        if p.coup and now <= (p.finCoup or 0) then
                            local h = p.hist
                            local dernier = h[#h]
                            if dernier and dernier.pos:DistToSqr(pointe) > 3600 then
                                table.Empty(h)
                                dernier = nil
                            end
                            if not dernier or dernier.pos:DistToSqr(pointe) > 4 then
                                h[#h + 1] = { pos = pointe, t = now }
                                if #h > 40 then table.remove(h, 1) end
                            end
                        end
                    end
                end
            end
        end
    end
end

-- ── rubans ─────────────────────────────────────────────────────────────────────────────────────────────
local function Ruban(mat, pts, n, largeur, r, g, b, a, u0, u1)
    if n < 2 or a < 1 then return end
    local oeil = EyePos()
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for i = 1, n - 1 do
        local p0, p1 = pts[i], pts[i + 1]
        local c0 = (p1 - p0):Cross(oeil - p0)
        c0:Normalize()
        local s0, s1 = (i - 1) / (n - 1), i / (n - 1)
        local w0, w1 = largeur(s0) * 0.5, largeur(s1) * 0.5
        local ua, ub = Lerp(s0, u0, u1), Lerp(s1, u0, u1)
        mesh.Position(p0 - c0 * w0) mesh.TexCoord(0, ua, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p0 + c0 * w0) mesh.TexCoord(0, ua, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p1 + c0 * w1) mesh.TexCoord(0, ub, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p1 - c0 * w1) mesh.TexCoord(0, ub, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    end
    mesh.End()
end

-- ruban pose a plat sur le sol (coulees de la zone)
local function RubanSol(mat, pts, n, largeur, r, g, b, a, u0, u1)
    if n < 2 or a < 1 then return end
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for i = 1, n - 1 do
        local p0, p1 = pts[i], pts[i + 1]
        local c0 = (p1 - p0):Cross(HAUT)
        c0:Normalize()
        local s0, s1 = (i - 1) / (n - 1), i / (n - 1)
        local w0, w1 = largeur(s0) * 0.5, largeur(s1) * 0.5
        local ua, ub = Lerp(s0, u0, u1), Lerp(s1, u0, u1)
        mesh.Position(p0 - c0 * w0) mesh.TexCoord(0, ua, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p0 + c0 * w0) mesh.TexCoord(0, ua, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p1 + c0 * w1) mesh.TexCoord(0, ub, 0) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
        mesh.Position(p1 - c0 * w1) mesh.TexCoord(0, ub, 1) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    end
    mesh.End()
end

local pts = {}
for i = 1, 120 do pts[i] = Vector() end

-- la trainee : le coup de pinceau file de A a B (la cible au milieu), puis se resorbe depuis le depart ;
-- un grand trait (sec a la queue, gorge d'encre a la tete, leger arc) et deux fouets qui s'enroulent autour
local function Course(fx, s)
    if s < 0.5 then return LerpVector(s * 2, fx.A, fx.M) end
    return LerpVector((s - 0.5) * 2, fx.M, fx.B)
end

local function DessinerTrainee(fx, now)
    local t = now - fx.t0
    if t >= 0.75 then return true end
    local tete = Lisse(t / 0.09)
    local queue = Lisse((t - 0.1) / 0.6)
    if tete - queue < 0.004 then return false end
    local a = 1 - Lisse((t - 0.5) / 0.25)
    local dir = fx.B - fx.A
    dir:Normalize()
    local cote = dir:Cross(HAUT)
    cote:Normalize()
    local haut = cote:Cross(dir)
    local n = 24
    local g = fx.graine
    for i = 1, n do
        local s = Lerp((i - 1) / (n - 1), queue, tete)
        pts[i]:Set(Course(fx, s) + haut * (math.sin(s * math.pi) * 9) + cote * (math.sin(s * 4.2 + g) * 7))
    end
    local function Large(W)
        return function(u) return W * (0.18 + 0.82 * u ^ 0.8) * math.min(1, (1 - u) * 9 + 0.4) end
    end
    Ruban(M.halo, pts, n, Large(62), BLANC.r, BLANC.g, BLANC.b, 105 * a, 0, 0.62)
    Ruban(M.trait, pts, n, Large(32), 255, 255, 255, 255 * a, 0.02, 0.62)
    for j = 1, 2 do
        local ph = j * math.pi + g
        for i = 1, n do
            local s = Lerp((i - 1) / (n - 1), queue, tete)
            local ang = s * 6.283 * 1.4 + ph + t * 5
            local r = 22 * math.sin(math.pi * s) + 5
            pts[i]:Set(Course(fx, s) + haut * (math.sin(s * math.pi) * 9 + math.sin(ang) * r) + cote * (math.cos(ang) * r))
        end
        if j == 2 then
            Ruban(M.halo, pts, n, function(u) return 16 * math.sin(math.pi * u) + 1 end, BLANC.r, BLANC.g, BLANC.b, 150 * a, 0, 0.62)
        end
        Ruban(M.trait, pts, n, function(u) return 7.5 * math.sin(math.pi * u) + 0.6 end, 255, 255, 255, 240 * a, 0.08, 0.6)
    end
    return false
end

-- le trait du coup de pinceau : les positions recentes de la pointe (la queue seche en 0,3 s), lissees
-- (Catmull-Rom, 3 points par intervalle : une image par point ne donne qu'une ligne brisee)
local brut = {}
local function DessinerCoups(now)
    for e, p in pairs(Pinceaux) do
        local h = p.hist
        if h and h[2] then
            local m = 0
            for i = 1, #h do
                if now - h[i].t <= 0.3 then
                    m = m + 1
                    brut[m] = h[i].pos
                end
            end
            local n = 0
            if m >= 2 then
                for i = 1, m - 1 do
                    local p0, p1, p2, p3 = brut[math.max(1, i - 1)], brut[i], brut[i + 1], brut[math.min(m, i + 2)]
                    for k = 0, 2 do
                        if n >= 118 then break end
                        local t = k / 3
                        local t2, t3 = t * t, t * t * t
                        n = n + 1
                        pts[n]:Set((p1 * 2 + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2
                            + (p1 * 3 - p0 - p2 * 3 + p3) * t3) * 0.5)
                    end
                end
                n = n + 1
                pts[n]:Set(brut[m])
            end
            if n >= 2 then
                local function Large(u) return 13 * u ^ 0.7 * math.min(1, (1 - u) * 6 + 0.5) + 0.5 end
                Ruban(M.halo, pts, n, function(u) return Large(u) * 2.1 + 2 end, BLANC.r, BLANC.g, BLANC.b, 120, 0, 0.62)
                Ruban(M.trait, pts, n, Large, 255, 255, 255, 250, 0.02, 0.62)
            end
        end
    end
end

-- la prison : des liens d'encre s'enroulent autour de la cible, l'encre lui monte aux hanches ; a la liberation de
-- la zone, tout coule vers le sol et s'etale, puis la cible est relachee
local function DessinerPrison(fx, now)
    local e = fx.cible
    if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then return true end
    if now >= fx.fin then
        local c = e:WorldSpaceCenter()
        Gerbe(e:GetPos() + HAUT * 10, 22, 260, 0.35, 1.8)
        Son("son_brise", c, 80, 1)
        return true
    end
    if e:IsDormant() then return false end
    local t = now - fx.t0
    local base = e:GetPos()
    local H = Hauteur(e)
    local fonte = fx.fonte and Lisse((now - fx.fonte) / math.max(0.2, fx.fin - fx.fonte)) or 0
    local a = 1 - Lisse((now - (fx.fin - 0.15)) / 0.15)
    -- la flaque a ses pieds, qui s'etale a la fonte
    local tf = Lisse(t / 0.25) * (58 + 70 * fonte)
    if tf > 1 then
        render.SetMaterial(M.sol)
        render.DrawQuadEasy(base + HAUT * 1.5, HAUT, tf, tf, Color(255, 255, 255, 235 * a), fx.rot + t * 6)
    end
    local n = 18
    for _, l in ipairs(fx.liens) do
        local pousse = Lisse((t - l.dl) / 0.32)
        if pousse > 0.02 then
            for i = 1, n do
                local s = (i - 1) / (n - 1) * pousse
                local ang = l.ph + l.sens * (s * l.tours * 6.283 + t * l.vit)
                local z = l.h0 + (l.h1 - l.h0) * s
                local r = l.r * (1 + 0.18 * math.sin(s * 9 + l.ph))
                -- au sommet, les liens hauts se referment sur la tete
                if l.haut then r = r * (1 - 0.7 * Lisse((s - 0.72) / 0.28)) end
                -- la fonte : l'encre coule vers le sol et s'ecarte
                z = z * (1 - fonte)
                r = r * (1 + 1.8 * fonte)
                pts[i]:SetUnpacked(base.x + math.cos(ang) * r, base.y + math.sin(ang) * r, base.z + z + 1)
            end
            local W = l.larg
            local function Large(u) return W * (1 - 0.78 * u) * math.min(1, u * 10 + 0.35) end
            -- l'encre : la forme douce du halo teintee de noir (le trait de Shomei a un coeur blanc), deux epaisseurs
            Ruban(M.halo, pts, n, function(u) return Large(u) * 1.5 + 1 end, NOIR.r + 4, NOIR.g + 4, NOIR.b + 6, 235 * a, 0, 0.62)
            Ruban(M.halo, pts, n, Large, NOIR.r, NOIR.g, NOIR.b, 255 * a, 0, 0.62)
            -- reflet : un filet blanc au coeur du lien (encre luisante)
            Ruban(M.halo, pts, n, function(u) return Large(u) * 0.24 end, BLANC.r, BLANC.g, BLANC.b, 85 * a, 0.1, 0.7)
        end
    end
    -- l'encre goutte des liens
    if (fx.prochaineGoutte or 0) < now then
        fx.prochaineGoutte = now + 0.09
        local em = Emetteur(base)
        if em then
            local l = fx.liens[math.random(1, #fx.liens)]
            local ang = l.ph + math.Rand(0, 6.28)
            local q = em:Add(M.goutte[math.random(1, 2)], base + Vector(math.cos(ang) * l.r, math.sin(ang) * l.r,
                math.Rand(8, l.h1) * (1 - fonte)))
            if q then
                q:SetVelocity(Vector(0, 0, -30)) q:SetGravity(Vector(0, 0, -520)) q:SetDieTime(0.7)
                q:SetStartAlpha(240) q:SetEndAlpha(0) q:SetStartSize(math.Rand(1, 2)) q:SetEndSize(0.5) q:SetCollide(true)
            end
            em:Finish()
        end
    end
    return false
end

-- ── au sol : la flaque epouse le relief (comme Meiyun & Meiyin) ─────────────────────────────────────────
local GRILLE = 17
local function Relief(z)
    local g = {}
    local R = z.rayon * 1.12
    local c = z.centre
    for i = 0, GRILLE - 1 do
        for j = 0, GRILLE - 1 do
            local x, y = (i / (GRILLE - 1) * 2 - 1) * R, (j / (GRILLE - 1) * 2 - 1) * R
            local p = Vector(c.x + x, c.y + y, c.z)
            local tr = util.TraceLine({ start = p + Vector(0, 0, 160), endpos = p - Vector(0, 0, 260), mask = MASK_SOLID_BRUSHONLY })
            g[i * GRILLE + j + 1] = Vector(p.x, p.y, (tr.Hit and tr.HitPos.z or c.z) + 1.5)
        end
    end
    z.relief = g
end

local function SurSol(z, mat, rt, rot, r, g, b, a, dz)
    local grid = z.relief
    if not grid or rt < 1 or a < 1 then return end
    local c = z.centre
    local co, si = math.cos(rot), math.sin(rot)
    local k = 1 / (2 * rt)
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, (GRILLE - 1) * (GRILLE - 1))
    for i = 0, GRILLE - 2 do
        for j = 0, GRILLE - 2 do
            for q = 1, 4 do
                local ii = i + ((q == 2 or q == 3) and 1 or 0)
                local jj = j + ((q >= 3) and 1 or 0)
                local p = grid[ii * GRILLE + jj + 1]
                local x, y = p.x - c.x, p.y - c.y
                mesh.Position(Vector(p.x, p.y, p.z + dz))
                mesh.TexCoord(0, (x * co - y * si) * k + 0.5, (x * si + y * co) * k + 0.5)
                mesh.Color(r, g, b, a)
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

local function DessinerZone(z, now)
    if not z.relief then Relief(z) end
    local t = now - z.t0
    local a = Lisse(t / 0.2) * (1 - Lisse((now - (z.fin - 0.8)) / 0.8))
    local R = z.rayon
    -- l'encre se repand d'elle-meme depuis la cible : la flaque s'etend (le bord arrive a ~0,9 R, ses bras au cercle)
    local v = Lisse(t / 0.95)
    SurSol(z, M.sol, R * 1.1 * (0.04 + 0.96 * v), t * 0.05, 255, 255, 255, 240 * a, 0)
    SurSol(z, M.sol, R * 0.6 * (0.06 + 0.94 * Lisse(t / 0.7)), -t * 0.12 + 1.7, 255, 255, 255, 150 * a, 0.3)
    -- les coulees filent jusqu'au bord devant la flaque, puis s'y fondent
    local ac = a * (1 - Lisse((t - 1.0) / 0.7))
    if ac > 0.01 and z.coulees then
        for _, c in ipairs(z.coulees) do
            local tete = Lisse((t - c.dl) / 0.8)
            if tete > 0.03 then
                local n = math.max(2, math.ceil(10 * tete))
                for i = 1, n do
                    local s = (i - 1) / (n - 1) * tete * 9 + 1
                    local i0 = math.min(9, math.floor(s))
                    pts[i]:Set(LerpVector(s - i0, c.pts[i0], c.pts[i0 + 1]))
                end
                local W = c.larg
                local function Large(u) return W * (1 - 0.7 * u) * math.min(1, (1 - u) * 8 + 0.3) end
                RubanSol(M.halo, pts, n, function(u) return Large(u) * 1.25 + 2 end, NOIR.r, NOIR.g, NOIR.b, 245 * ac, 0, 0.62)
                RubanSol(M.halo, pts, n, function(u) return Large(u) * 0.22 end, BLANC.r, BLANC.g, BLANC.b, 60 * ac, 0.1, 0.7)
            end
        end
    end
    -- la bordure : un cercle trace au pinceau (liseré blanc), qui se trace quand l'encre l'atteint ; texture : cercle a 0,9
    local vb = Lisse((t - 0.55) / 0.5)
    local b = 0.985 + 0.015 * math.sin(t * 2.4)
    SurSol(z, M.bord, R / 0.9 * b * (0.9 + 0.1 * vb), t * 0.03, 255, 255, 255, 245 * a * vb, 0.6)
    -- l'onde : le front de l'encre file jusqu'au bord et s'evapore
    if t < 1.1 then
        local k = Lisse(t / 1.1)
        SurSol(z, M.bord, R / 0.9 * (0.05 + 1.0 * k), 1.3, 255, 255, 255, 255 * (1 - k * k), 0.9)
    end
end

local function AmbianceZone(z, now, dt)
    if now > z.fin - 0.6 or now < z.t0 + 0.5 then return end
    z.reste = z.reste + dt * 26
    if z.reste < 1 then return end
    local em = Emetteur(z.centre)
    if not em then z.reste = 0 return end
    while z.reste >= 1 do
        z.reste = z.reste - 1
        local a, r = math.Rand(0, 6.283), math.sqrt(math.Rand(0, 1)) * z.rayon * 0.95
        local p = z.centre + Vector(math.cos(a) * r, math.sin(a) * r, 6)
        if math.random() < 0.45 then
            -- brume d'encre qui monte
            local q = em:Add(M.brume, p + HAUT * math.Rand(10, 40))
            if q then
                q:SetVelocity(Vector(math.Rand(-10, 10), math.Rand(-10, 10), math.Rand(14, 30))) q:SetAirResistance(30)
                q:SetDieTime(math.Rand(1.6, 2.6))
                q:SetStartSize(math.Rand(30, 50)) q:SetEndSize(math.Rand(70, 110)) q:SetRoll(math.Rand(0, 6.28))
                q:SetStartAlpha(110) q:SetEndAlpha(0)
            end
        else
            -- projections : l'encre gicle du sol et retombe
            local q = em:Add(M.goutte[math.random(1, 3)], p)
            if q then
                q:SetVelocity(Vector(math.Rand(-60, 60), math.Rand(-60, 60), math.Rand(140, 300))) q:SetGravity(Vector(0, 0, -560))
                q:SetDieTime(math.Rand(0.6, 1.1)) q:SetStartAlpha(240) q:SetEndAlpha(0)
                q:SetStartSize(math.Rand(1.4, 3.4)) q:SetEndSize(0.6) q:SetCollide(true) q:SetBounce(0)
            end
        end
    end
    em:Finish()
end

-- ── image par image ────────────────────────────────────────────────────────────────────────────────────
hook.Add("Think", "ArkBoku_Zones", function()
    if not Zones[1] then return end
    local now, dt = CurTime(), FrameTime()
    for i = #Zones, 1, -1 do
        local z = Zones[i]
        if now >= z.fin then
            table.remove(Zones, i)
        else
            if z.prochainSon and now >= z.prochainSon and now < z.fin - 0.6 then
                z.prochainSon = now + math.Rand(1.3, 2.3)
                local a, r = math.Rand(0, 6.283), math.sqrt(math.Rand(0, 1)) * z.rayon * 0.85
                Son("son_zone", z.centre + Vector(math.cos(a) * r, math.sin(a) * r, 10), 64, 0.4, math.random(85, 110))
            end
            AmbianceZone(z, now, dt)
        end
    end
end)

-- 3e argument : seule la passe de la skybox 3D est sautee. Le 2e (« dessine la skybox ») est VRAI dans la vue
-- principale la ou le ciel 2D se voit (Kiri) : le tester n'y dessinait rien (banc 28/11, Meiyun & Meiyin)
-- ARK_KIRI_RENDU : la passe qui rend la salle du ciel de Kiri (ark_cycle_map.lua, « ark_kiri_ciel ») ; rien a y dessiner.
hook.Add("PostDrawOpaqueRenderables", "ArkBoku_Peaux", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU then return end
    local now = CurTime()
    if next(Peaux) then DessinerPeaux(now) end
    if next(Pinceaux) then DessinerPinceaux(now) end
end)

hook.Add("PostDrawTranslucentRenderables", "ArkBoku_Dessin", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU then return end
    local now = CurTime()
    for _, z in ipairs(Zones) do DessinerZone(z, now) end
    for i = #Effets, 1, -1 do
        local fx = Effets[i]
        local fini
        if fx.type == "trainee" then fini = DessinerTrainee(fx, now) else fini = DessinerPrison(fx, now) end
        if fini then table.remove(Effets, i) end
    end
    if next(Pinceaux) then DessinerCoups(now) end
end)

-- ── le voile d'encre sur l'ecran (ennemis dans la zone) ────────────────────────────────────────────────
local voile = { a = 0, vu = 0 }
hook.Add("RenderScreenspaceEffects", "ArkBoku_Voile", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local fin = lp:GetNWFloat("ArkBoku_Voile", 0)
    local now = CurTime()
    if fin <= now and voile.a <= 0 then return end
    -- niveau du lanceur de l'encre, pose par le serveur (08/12)
    local cfg = B.Config and B.Config(lp:GetNWInt("ArkBoku_VoileNiv", 1)) or {}
    local opac = math.Clamp(tonumber(cfg.aveugle_opacite) or 0.85, 0, 1)
    local apres = math.max(0.1, tonumber(cfg.aveugle_apres) or 1)
    local reste = fin - now
    local cible = (reste > 0 and lp:Alive()) and math.min(1, reste / apres) or 0
    if cible > voile.a and voile.a <= 0.05 then
        -- l'encre vient de gicler sur l'ecran
        voile.debut = now
        local s = Interne("son_aveugle")
        if s then surface.PlaySound(s) end
    end
    voile.a = math.Approach(voile.a, cible, FrameTime() * (cible > voile.a and 6 or 2))
    if voile.a <= 0.002 then voile.a = 0 return end
    local W, H = ScrW(), ScrH()
    local a = voile.a * opac
    local ech = 1 + 0.25 * (1 - Lisse((now - (voile.debut or 0)) / 0.18))
    cam.Start2D()
        -- l'obscurite d'abord, puis l'encre et ses coulures par-dessus
        surface.SetDrawColor(NOIR.r, NOIR.g, NOIR.b, 255 * a * 0.78)
        surface.DrawRect(0, 0, W, H)
        surface.SetMaterial(M.ecran)
        surface.SetDrawColor(255, 255, 255, 255 * a)
        local w, h = W * 1.15 * ech, H * 1.15 * ech
        surface.DrawTexturedRect(W * 0.5 - w * 0.5, H * 0.5 - h * 0.5, w, h)
        -- les coulures pendent du haut et s'allongent (l'encre coule sur l'ecran)
        surface.SetMaterial(M.coulures)
        surface.SetDrawColor(255, 255, 255, 235 * a)
        surface.DrawTexturedRect(0, 0, W, H * (0.22 + 0.78 * Lisse((now - (voile.debut or 0)) / 2.8)))
    cam.End2D()
end)

hook.Add("EntityRemoved", "ArkBoku_Oubli", function(e)
    Peaux[e] = nil
    local p = Pinceaux[e]
    if p then
        if IsValid(p.csm) then p.csm:Remove() end
        Pinceaux[e] = nil
    end
end)

