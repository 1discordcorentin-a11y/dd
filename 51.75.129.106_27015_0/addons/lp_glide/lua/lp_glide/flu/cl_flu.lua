-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/flu/cl_flu.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : flèche lumineuse de toit (FLU) — CLIENT
    - Lève / rabat le panneau de l'accessoire FLU (os « MAIN » du modèle W4nou),
      comme Photon : rotation de l'os en roulis (BoneOperations du composant).
    - Dessine ses LED : flèche orange (gauche, croix, droite) et LED bleues
      avec les gyrophares, aux positions Photon (relatives à l'os du panneau).
    - Aide en bas d'écran ; commande « lp_flu_diag » (vise le véhicule).
    Coût : seulement pour les véhicules à FLU dessinés ; LED coupées au-delà
    de F.DIST_DESSIN ou panneau pas entièrement levé.
---------------------------------------------------------------------------]]
local F = LPFlu
local vehicules = {} -- [ent] = true (véhicules à FLU dessinés par ce client)

local MAT_LED = Material("sprites/light_glow02_add")
local HALO = Color(255, 150, 20, 90)       -- couleur recopiée de la LED à chaque dessin, alpha fixe
local COEUR = Color(255, 236, 200)
local COULEURS = {
    AMBER = Color(255, 150, 20), BLUE = Color(40, 100, 255), RED = Color(255, 40, 30), WHITE = Color(255, 255, 255),
}
local PAS = 0.07 -- durée d'une étape de motif (s)

-- Valeurs de secours (composant Photon absent) : relevées dans lp_glide_scan (10/12)
local function RE(x, y, z) return { { "RE", "MAIN", Vector(x, y, z), Angle(0, 0, -90) }, nil, "led_single_orange_flu" } end
local SECOURS = {
    positions = {
        { Vector(-12, 22.5, 0) }, { Vector(-12, 13.5, 0) }, { Vector(-12, 4.5, 0) },
        { Vector(-12, -4.5, 0) }, { Vector(-12, -13.5, 0) }, { Vector(-12, -22.5, 0) },
        RE(22, 2, 10.65), RE(22, 2, 19.5), RE(22, 2, 28.5), RE(-22, 2, 10.65), RE(-22, 2, 19.5), RE(-22, 2, 28.5),
        RE(0, 2, 27), RE(6.3, 2, 20.6), RE(-6.3, 2, 20.6), RE(6.3, 2, 33.4), RE(-6.3, 2, 33.4),
        RE(12.6, 2, 14.4), RE(-12.6, 2, 14.4), RE(12.6, 2, 39.5), RE(-12.6, 2, 39.5), RE(19, 2, 46), RE(-19, 2, 46),
        { { "RE", "MAIN", Vector(22, 2.75, 37.5), Angle(0, 0, -90) }, nil, "led_single_blue_flu" },
        { { "RE", "MAIN", Vector(-22, 2.75, 37.5), Angle(0, 0, -90) }, nil, "led_single_blue_flu" },
    },
    sections = {
        orange = {
            { {1}, {2}, {3}, {4}, {5}, {6}, {7}, {8}, {9}, {10}, {11}, {12}, {13}, {14}, {15}, {16}, {17}, {18}, {19}, {20}, {21}, {22}, {23} },
            { {1}, {2}, {3}, {7}, {8}, {9}, {13}, {14}, {18}, {17}, {21}, {23} },
            { {4}, {5}, {6}, {10}, {11}, {12}, {13}, {15}, {16}, {19}, {20}, {22} },
            { {13}, {14}, {15}, {16}, {17}, {18}, {19}, {20}, {21} },
        },
        blue = { { {24, "BLUE"}, {25, "BLUE"} } },
    },
    patterns = {
        orange = {
            left    = { 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0 },
            diverge = { 4, 4, 4, 4, 4, 4, 0, 0, 0, 0, 0, 0 },
            right   = { 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0, 0 },
        },
        blue = { code1 = { 1, 1, 1, 1, 0, 0, 0, 0 } },
    },
    angleRepos = 0,
    angleLeve = 90, -- non vérifié : à confirmer avec lp_flu_diag si le composant Photon manque
}

-- Géométrie : composant Photon du serveur s'il est chargé (exact), sinon secours.
-- Mise en cache ; en secours, nouvel essai toutes les 10 s (Photon chargé plus tard).
local geo, prochainEssai = nil, 0
local function Geo()
    if geo and (geo.photon or CurTime() < prochainEssai) then return geo end
    prochainEssai = CurTime() + 10
    local c = EMVU and EMVU.Auto and EMVU.Auto[F.COMPOSANT]
    local g = { photon = istable(c), os = {}, leve = {} }
    g.positions = (c and istable(c.Positions) and c.Positions) or SECOURS.positions
    g.sections  = (c and istable(c.Sections) and c.Sections) or SECOURS.sections
    g.patterns  = (c and istable(c.Patterns) and c.Patterns) or SECOURS.patterns
    g.bones     = (c and istable(c.Bones) and c.Bones) or {}
    g.repos     = SECOURS.angleRepos
    -- Angle du panneau par mode : BoneOperations de l'os (Photon : { "S", angle, vitesse })
    local principal = g.bones.MAIN and g.bones.MAIN.Bone
    local ops = principal and c and istable(c.BoneOperations) and c.BoneOperations[principal]
    if istable(ops) then
        if istable(ops.Default) and isnumber(ops.Default[2]) then g.repos = ops.Default[2] end
        for m, def in pairs(F.MODES) do
            local a = def.etape and ((istable(ops.Auxiliary) and ops.Auxiliary[def.etape]) or (istable(ops.Primary) and ops.Primary[def.etape]))
            if istable(a) and isnumber(a[2]) then g.leve[m] = a[2] end
        end
    end
    for m in pairs(F.MODES) do
        if m > 0 and not g.leve[m] then g.leve[m] = SECOURS.angleLeve end
    end
    -- Motif orange de chaque mode (Modes.Auxiliary du composant s'il le précise)
    g.motifs = {}
    for m, def in pairs(F.MODES) do
        local aux = c and istable(c.Modes) and istable(c.Modes.Auxiliary) and c.Modes.Auxiliary[def.etape or ""]
        g.motifs[m] = (istable(aux) and aux.orange) or def.motif
    end
    geo = g
    return g
end

local function Lisse(x) return x * x * (3 - 2 * x) end

-- Accessoire FLU du véhicule (créé par lp_gl_base dans ent.lpProps)
local function Accessoire(ent)
    local e = ent.lpfProp
    if IsValid(e) then return e end
    for _, p in ipairs(ent.lpProps or {}) do
        if IsValid(p.ent) and string.find(p.ent:GetModel() or "", F.MOTIF_MODELE, 1, true) then
            ent.lpfProp = p.ent
            return p.ent
        end
    end
end

local function IndexOs(e, g, nom)
    local b = g.bones[nom]
    if istable(b) and isnumber(b.Bone) then return b.Bone end
    local id = e:LookupBone(nom)
    return id or 1
end

-- Appelé par lp_gl_base avant de dessiner les accessoires : anime l'os du panneau
function F.Animer(ent, csm)
    local e = Accessoire(ent)
    if not IsValid(e) then return end
    vehicules[ent] = true
    local g = Geo()
    local mode = ent:GetNW2Int("lpf_mode", 0)
    if mode > 0 then ent.lpfDernier = mode end
    local cible = mode > 0 and 1 or 0
    local f = ent.lpfF or cible
    if f ~= cible then
        local pas = F.VIT * FrameTime()
        f = cible > f and math.min(cible, f + pas) or math.max(cible, f - pas)
        if not ent.lpfSon then
            ent.lpfSon = CreateSound(ent, "plats/elevator_move_loop1.wav")
            ent.lpfSon:PlayEx(0.3, 150)
            ent:CallOnRemove("LP_FLU_Son", function(x) if x.lpfSon then x.lpfSon:Stop() end end)
        end
    elseif ent.lpfSon then
        ent.lpfSon:Stop()
        ent.lpfSon = nil
        ent:EmitSound("buttons/lever7.wav", 65, 115, 0.5)
    end
    ent.lpfF = f

    -- même axe que Photon (roulis de l'os) ; chemin le plus court entre repos et levé
    local leve = g.leve[ent.lpfDernier or 1] or g.repos
    local roll = g.repos + math.AngleDifference(leve, g.repos) * Lisse(f)
    local os = IndexOs(e, g, "MAIN")
    if ent.lpfRoll ~= roll then
        e:ManipulateBoneAngles(os, Angle(0, 0, roll))
        ent.lpfRoll = roll
    end
end

-- Position monde d'une LED (même calcul que Photon, repère du véhicule)
local function PosLED(e, csm, g, p)
    local d = p[1]
    if istable(d) and d[1] == "RE" then
        local m = e:GetBoneMatrix(IndexOs(e, g, d[2]))
        if not m then return end
        local bonePos = csm:WorldToLocal(m:GetTranslation())
        local boneAng = csm:WorldToLocalAngles(m:GetAngles())
        local pa = d[4] or Angle()
        local na = Angle(boneAng.p + pa.p, boneAng.y + pa.y, boneAng.r + pa.r)
        local v = Vector(d[3])
        v:Rotate(na)
        return csm:LocalToWorld(bonePos + v)
    elseif isvector(d) then
        return e:LocalToWorld(d * e:GetModelScale())
    end
end

local function DessinerSection(e, csm, g, section, defaut, taille, oeil, arriere)
    for _, item in ipairs(section or {}) do
        local p = g.positions[item[1]]
        local w = p and PosLED(e, csm, g, p)
        if w then
            -- 17/12 : LED trop faibles en jeu (sprite à moitié caché dans le panneau) → sprite sorti du panneau
            -- vers l'arrière, plus gros, avec un halo large et un cœur presque blanc
            w = w + arriere * F.LED_DECALAGE
            local vue = (oeil - w):GetNormalized():Dot(arriere)
            if vue > 0 then
                local col = COULEURS[item[2]] or defaut
                local t = taille * (0.55 + 0.45 * vue)
                HALO.r, HALO.g, HALO.b = col.r, col.g, col.b
                render.DrawSprite(w, t * F.LED_HALO, t * F.LED_HALO, HALO)
                render.DrawSprite(w, t, t, col)
                render.DrawSprite(w, t, t, col)
                render.DrawSprite(w, t * 0.45, t * 0.45, COEUR)
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "LP_FLU_Feux", function(_, ciel)
    if ciel then return end
    local oeil = EyePos()
    local g
    for ent in pairs(vehicules) do
        if not IsValid(ent) then
            vehicules[ent] = nil
        elseif (ent.lpfF or 0) >= 0.98 and IsValid(ent.lpfProp) and IsValid(ent.lpVisual)
            and oeil:DistToSqr(ent:GetPos()) < F.DIST_DESSIN ^ 2 then
            g = g or Geo()
            local e, csm = ent.lpfProp, ent.lpVisual
            e:SetupBones()
            local arriere = -csm:GetForward() -- le panneau levé fait face à l'arrière
            render.SetMaterial(MAT_LED)
            local etape = math.floor(CurTime() / PAS)
            local mode = ent:GetNW2Int("lpf_mode", 0)
            local motif = g.patterns.orange and g.patterns.orange[g.motifs[mode] or ""]
            if istable(motif) and #motif > 0 then
                local idx = motif[etape % #motif + 1]
                if idx and idx > 0 then DessinerSection(e, csm, g, g.sections.orange and g.sections.orange[idx], COULEURS.AMBER, F.LED_TAILLE, oeil, arriere) end
            end
            if ent.GetSirenState and ent:GetSirenState() > 0 then
                local bleu = g.patterns.blue and (g.patterns.blue.code1 or g.patterns.blue.code3)
                if istable(bleu) and #bleu > 0 then
                    local idx = bleu[etape % #bleu + 1]
                    if idx and idx > 0 then DessinerSection(e, csm, g, g.sections.blue and g.sections.blue[idx], COULEURS.BLUE, F.LED_TAILLE_BLEUE, oeil, arriere) end
                end
            end
        end
    end
end)

-- Aide discrète en bas d'écran quand on est assis dans un véhicule à FLU
surface.CreateFont("LPFlu_Texte", { font = "Roboto", size = 17, weight = 500, antialias = true })
hook.Add("HUDPaint", "LP_FLU_Aide", function()
    local ent = F.VehiculeDe(LocalPlayer())
    if not ent then return end
    local mode = F.MODES[ent:GetNW2Int("lpf_mode", 0)] or F.MODES[0]
    local t = string.format("J : flèche lumineuse (%s)   B : rabattre", mode.nom)
    surface.SetFont("LPFlu_Texte")
    local w = surface.GetTextSize(t)
    -- au-dessus de la capsule lp_hud (file commune du bas, LPHud.BasY, lp_hud ≥ 2.3.12) ;
    -- v210 (16/12) : sans BasY, repli au-dessus de la capsule (avant : ScrH() − 46, caché dessous)
    local y = (LPHud and LPHud.BasY) and LPHud.BasY("glide_dir", 28, 20) or (math.floor(ScrH() * 0.86) - 28)
    draw.RoundedBox(6, ScrW() * 0.5 - w * 0.5 - 12, y, w + 24, 28, Color(15, 17, 22, 200))
    draw.SimpleText(t, "LPFlu_Texte", ScrW() * 0.5, y + 14, Color(235, 235, 240), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- Diagnostic : vise le véhicule (ou assieds-toi dedans) puis « lp_flu_diag »
concommand.Add("lp_flu_diag", function()
    local ply = LocalPlayer()
    local ent = F.VehiculeDe(ply) or ply:GetEyeTrace().Entity
    geo, prochainEssai = nil, 0
    local g = Geo()
    print("[LP FLU] source : " .. (g.photon and ("composant Photon « " .. F.COMPOSANT .. " »") or "valeurs de secours (composant Photon introuvable)"))
    print("[LP FLU] angle repos : " .. g.repos .. " ; levé : G " .. g.leve[1] .. " / X " .. g.leve[2] .. " / D " .. g.leve[3])
    if not IsValid(ent) or not ent.LPFlu then print("[LP FLU] vise un véhicule à FLU (Trafic CRS) pour le détail de l'accessoire.") return end
    local e = Accessoire(ent)
    if not IsValid(e) then print("[LP FLU] accessoire FLU non trouvé (modèle absent ?)") return end
    print("[LP FLU] modèle " .. e:GetModel() .. ", os MAIN = " .. IndexOs(e, g, "MAIN") .. ", mode " .. ent:GetNW2Int("lpf_mode", 0) .. ", levé à " .. math.Round((ent.lpfF or 0) * 100) .. " %")
    for i = 0, e:GetBoneCount() - 1 do print("    os " .. i .. " : " .. tostring(e:GetBoneName(i))) end
end)

