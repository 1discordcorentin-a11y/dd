-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_chinoike_explosion_sang_preview.lua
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

if not CLIENT then return end

surface.CreateFont("ChinoikeBloodExp_Preview", {
    font = "Trebuchet MS",
    size = 56,
    weight = 800,
    antialias = true,
})

local MAX_DIST_SQR = 2000 * 2000

-- Active Set (scan 5Hz partage) : ce hook scannait player.GetAll() + un
-- GetNWBool PAR JOUEUR, PAR FRAME, x2 passes — meme quand PERSONNE n'avait de
-- preview actif. C'est le pattern interdit d'OPTIMISATION.md §2. Mesure en
-- guerre (profil 06/08) : 41,9 ms sur 5 s, #7 du profil, pour un affichage qui
-- ne sert que pendant la charge d'une technique de clan.
local ActivePreview = {}
ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, { kind = k, args = { ... } }) end end
ARK_FxScan.RegisterBool = ARK_FxScan.RegisterBool or _fxstub("bool")
ARK_FxScan.RegisterBool("ChinoikeBloodExp_Show", ActivePreview)

hook.Add("PostDrawTranslucentRenderables", "ChinoikeBloodExp_Preview3D2D", function(bDepth, bSky)
    -- Garde depth/skybox : l'evenement fire 2x par frame (passe skybox 3D),
    -- l'ancien hook payait tout en double.
    if bDepth or bSky then return end
    if not next(ActivePreview) then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local ang = EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    for ply in pairs(ActivePreview) do
        if IsValid(ply) and ply:Alive() and ply:GetNWBool("ChinoikeBloodExp_Show", false) then
            local raw = ply:GetNWFloat("ChinoikeBloodExp_Preview", 0)
            local txt = string.format("%.0f", math.ceil(raw))

            local pos
            local bone = ply:LookupBone("ValveBiped.Bip01_Head1")
            if bone then
                local mat = ply:GetBoneMatrix(bone)
                if mat then
                    pos = mat:GetTranslation()
                end
            end
            if not pos then
                pos = ply:GetPos() + Vector(0, 0, ply:Crouching() and 58 or 78)
            end
            pos = pos + Vector(0, 0, 14)

            if pos:DistToSqr(lp:GetPos()) <= MAX_DIST_SQR then
                cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.14)
                    draw.SimpleTextOutlined(txt, "ChinoikeBloodExp_Preview", 0, 0, Color(220, 40, 55), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 4, Color(0, 0, 0, 220))
                cam.End3D2D()
            end
        end
    end
end)

