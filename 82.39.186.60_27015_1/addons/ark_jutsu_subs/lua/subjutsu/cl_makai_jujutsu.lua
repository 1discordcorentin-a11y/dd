-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_makai_jujutsu.lua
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

-- MAKAI JUJUTSU, CLIENT (18/12/2026). La sphere elle-meme (sceau, bandelettes, coque, eclat, sons) se dessine dans
-- entities/ark_makai_sphere.lua. Ici, ce qui depend de QUI regarde :
--   * le lanceur en charge : relacher le clic droit ferme la sphere (comme le Meteore volcanique), petite jauge ;
--   * un joueur DANS la sphere fermee : il fait noir (couleurs eteintes, brume a 3-8 m), des murmures montent ;
--   * le lanceur dedans : il voit la silhouette des ennemis enfermes (les sceaux en oeil regardent pour lui) ;
--   * tout le monde : les fissures violettes de la necrose sur les ennemis enfermes.
if not CLIENT then return end

local MK = ARK_MAKAI
local CurTime, IsValid, LocalPlayer = CurTime, IsValid, LocalPlayer
local Clamp, min, max, sin, floor = math.Clamp, math.min, math.max, math.sin, math.floor

MK.Cibles = MK.Cibles or {}       -- [sphere] = { joueurs }

-- les spheres vivantes (tenues par l'entite : ARK_MAKAI_LISTE) ; vide presque toujours, les crochets sortent aussitot
local VIDE = {}
local function Spheres() return ARK_MAKAI_LISTE or VIDE end

--- La sphere fermee ou se trouve `p` (nil dehors).
function MK.SphereDe(p)
    for e in pairs(Spheres()) do
        if IsValid(e) and e:GetPhase() == MK.PHASE_CLOS and e:Contient(p) then return e end
    end
end

net.Receive("ArkMakai_Cibles", function()
    local e = net.ReadEntity()
    local n = net.ReadUInt(6)
    local l = {}
    for i = 1, n do l[i] = net.ReadEntity() end
    if IsValid(e) then MK.Cibles[e] = l end
end)

-- ── la charge du lanceur : relacher le clic droit ─────────────────────────────────────────────────────────────────
local tenu = false
local maSphere
hook.Add("Think", "ArkMakai_Relache", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    maSphere = nil
    for e in pairs(Spheres()) do
        if IsValid(e) and e:GetPhase() == MK.PHASE_CHARGE and e:GetMkLanceur() == lp then maSphere = e break end
    end
    if not maSphere then tenu = false return end
    local bas = input.IsMouseDown(MOUSE_RIGHT)
    if tenu and not bas then
        net.Start("ArkMakai_Relache")
        net.SendToServer()
    end
    tenu = bas
end)

hook.Add("HUDPaint", "ArkMakai_Jauge", function()
    local e = maSphere
    if not IsValid(e) then return end
    local f = Clamp((CurTime() - e:GetT0()) / max(e:GetChargeMax(), 0.1), 0, 1)
    local fige = e:GetTFige() > 0
    local w, h = 220, 6
    local x, y = ScrW() * 0.5 - w / 2, ScrH() * 0.62
    surface.SetDrawColor(10, 12, 16, 210)
    surface.DrawRect(x - 8, y - 22, w + 16, h + 32)
    surface.SetDrawColor(40, 44, 52, 255)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(fige and Color(120, 124, 132) or Color(214, 176, 92))
    surface.DrawRect(x, y, w * f, h)
    local r = e:RayonActuel() / 40
    draw.SimpleText(string.format("Makai Jujutsu · %.0f m", r), "DermaDefaultBold", x, y - 6, Color(230, 232, 236), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(fige and "chakra épuisé" or "relâche le clic droit pour fermer", "DermaDefault", x + w, y - 6,
        Color(150, 200, 214), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end)

-- ── dedans : le noir, la brume, les murmures ──────────────────────────────────────────────────────────────────────
local dedans, depuis
-- Les murmures (2,7 s, sans boucle, fondus dans le fichier) sont relances en chevauchement avant leur fin, a hauteur
-- un peu changeante : une nappe continue qui monte pendant toute la sphere. CHAN_STATIC : les relances s'empilent
-- (deux CreateSound du meme son sur la meme entite risquent de se couper) ; StopSound les tait toutes a la sortie.
local prochain, joue = 0, nil
local HAUTEURS = { 94, 100, 97, 103 }
hook.Add("Think", "ArkMakai_Dedans", function()
    if dedans == nil and next(Spheres()) == nil then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local e = MK.SphereDe(lp)
    local now = CurTime()
    if e ~= dedans then
        dedans = e
        depuis = now
        if joue then lp:StopSound(joue) joue = nil end
        prochain = now
    end
    if not IsValid(dedans) or now < prochain then return end
    local son = MK.Interne("son_murmures")
    if not isstring(son) then return end
    -- les murmures montent avec le temps
    local t = Clamp((now - depuis) / max(dedans:GetDuree(), 1), 0, 1)
    lp:EmitSound(son, 0, HAUTEURS[(math.floor(now) % 4) + 1], 0.25 + 0.6 * t, CHAN_STATIC)
    joue = son
    local d = SoundDuration(son)
    prochain = now + max(0.8, (d and d > 0 and d or 2.7) * 0.78)
end)

local NOIR = {
    ["$pp_colour_addr"] = 0.02, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0.04,
    ["$pp_colour_brightness"] = -0.16, ["$pp_colour_contrast"] = 0.72, ["$pp_colour_colour"] = 0.45,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
hook.Add("RenderScreenspaceEffects", "ArkMakai_Noir", function()
    if not IsValid(dedans) then return end
    local t = Clamp((CurTime() - depuis) / 0.6, 0, 1)
    NOIR["$pp_colour_brightness"] = -0.16 * t
    NOIR["$pp_colour_contrast"] = 1 - 0.28 * t
    NOIR["$pp_colour_colour"] = 1 - 0.55 * t
    DrawColorModify(NOIR)
end)

local function Brume(echelle)
    if not IsValid(dedans) then return end
    local k = echelle or 1
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(MK.Interne("brume_debut", 120) * k)
    render.FogEnd(MK.Interne("brume_fin", 320) * k)
    render.FogMaxDensity(0.96)
    render.FogColor(8, 2, 14)
    return true
end
hook.Add("SetupWorldFog", "ArkMakai_Brume", function() return Brume(1) end)
hook.Add("SetupSkyboxFog", "ArkMakai_Brume", function(s) return Brume(s) end)

-- ── le lanceur voit les ennemis enfermes ──────────────────────────────────────────────────────────────────────────
hook.Add("PreDrawHalos", "ArkMakai_Silhouettes", function()
    local e = dedans
    if not IsValid(e) or e:GetMkLanceur() ~= LocalPlayer() then return end
    local l = MK.Cibles[e]
    if not l or #l == 0 then return end
    local vivants = {}
    for _, p in ipairs(l) do if IsValid(p) and p:Alive() then vivants[#vivants + 1] = p end end
    if #vivants > 0 then halo.Add(vivants, Color(170, 70, 255), 2, 2, 1, true, true) end
end)

-- ── la necrose : des fissures violettes qui courent sur les ennemis enfermes ─────────────────────────────────────
local MAT_FISSURE = CreateMaterial("ArkMakai_Fissure", "UnlitGeneric", {
    ["$basetexture"] = "slayn/arkaia/arkaia_dagues_maudites/fx_trainee", ["$additive"] = "1", ["$vertexcolor"] = "1",
    ["$vertexalpha"] = "1", ["$nocull"] = "1" })
local OS = { "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_L_Forearm",
    "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Calf",
    "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_Pelvis" }
local CHAINES = { {1, 2, 3, 10}, {2, 4, 6}, {2, 5, 7}, {10, 8}, {10, 9} }
-- sans allocation par image (sauf la position de chaque os, que GetTranslation rend neuve) : un point par os et par
-- joueur, un coude et deux couleurs reutilises
local PTS = {}
local COUDE = Vector()
local C_COUDE, C_POINT = Color(190, 90, 255, 230), Color(170, 70, 255, 255)

local function Points(p)
    for i = 1, #OS do
        local b = p:LookupBone(OS[i])
        local m = b and p:GetBoneMatrix(b)
        PTS[i] = m and m:GetTranslation() or false
    end
end

hook.Add("PostDrawTranslucentRenderables", "ArkMakai_Fissures", function(profondeur, ciel, ciel3d)
    if profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
    if next(MK.Cibles) == nil then return end
    local now = CurTime()
    local oeil = EyePos()
    for e, l in pairs(MK.Cibles) do
        if not IsValid(e) then
            MK.Cibles[e] = nil
        else
            local ph = e:GetPhase()
            -- les fissures restent 3 s apres l'eclat, puis s'effacent
            local a = 1
            if ph == MK.PHASE_ECLAT then a = Clamp(1 - (now - e:GetTFin()) / 3, 0, 1) end
            if ph >= MK.PHASE_CLOS and a > 0 then
                local debut = e:GetTFerme() + MK.Interne("fermeture", 0.8)
                local montee = Clamp((now - debut) / max(e:GetDuree(), 1), 0.15, 1)
                local nChaines = max(1, floor(#CHAINES * montee + 0.5))
                C_COUDE.a, C_POINT.a = floor(230 * a), floor(255 * a)
                render.SetMaterial(MAT_FISSURE)
                for i = 1, #l do
                    local p = l[i]
                    if IsValid(p) and p:Alive() and not p:GetNoDraw() and not p:IsDormant()
                        and not (ARK_MondeCache and ARK_MondeCache(p)) and p:GetPos():DistToSqr(oeil) < 6250000 then
                        Points(p)
                        local idx = p:EntIndex()
                        for ci = 1, nChaines do
                            local ch = CHAINES[ci]
                            render.StartBeam(#ch * 2 - 1)
                            local prec
                            for k = 1, #ch do
                                local pt = PTS[ch[k]]
                                if pt then
                                    if prec then
                                        -- un coude en zigzag entre deux os (fige par joueur, tremble un peu)
                                        COUDE:SetUnpacked((prec.x + pt.x) * 0.5 + sin(idx * 3.1 + k + ci) * 3,
                                            (prec.y + pt.y) * 0.5 + sin(idx * 1.7 + k * 2) * 3,
                                            (prec.z + pt.z) * 0.5 + sin(now * 9 + k) * 1.2)
                                        render.AddBeam(COUDE, 2.2, k * 0.5 - 0.25, C_COUDE)
                                    end
                                    render.AddBeam(pt, 1.6 + 0.8 * sin(now * 6 + ci), k * 0.5, C_POINT)
                                    prec = pt
                                end
                            end
                            render.EndBeam()
                        end
                    end
                end
            end
        end
    end
end)

