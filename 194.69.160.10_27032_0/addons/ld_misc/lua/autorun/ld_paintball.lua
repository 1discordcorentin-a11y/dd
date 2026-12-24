-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_paintball.lua
if SERVER then AddCSLuaFile() end

LD_Paintball = LD_Paintball or {}
local PB = LD_Paintball
PB.Colors = {
    {"rouge", "Rouge", Color(255, 35, 45)},
    {"bleu", "Bleu", Color(35, 100, 255)},
    {"vert", "Vert", Color(60, 255, 55)},
    {"jaune", "Jaune", Color(255, 230, 20)},
    {"orange", "Orange", Color(255, 125, 15)},
    {"violet", "Violet", Color(190, 45, 255)}
}

if SERVER then
    util.AddNetworkString("LD_PaintballImpact")
    util.AddNetworkString("LD_PaintballClearDecals")

    -- Declare uniquement les ressources du pack paintball aux clients.
    local resources = {
        "models/paintball/paintball.dx80.vtx",
        "models/paintball/paintball.dx90.vtx",
        "models/paintball/paintball.mdl",
        "models/paintball/paintball.phy",
        "models/paintball/paintball.sw.vtx",
        "models/paintball/paintball.vvd",
        "models/weapons/v_blazer.dx80.vtx",
        "models/weapons/v_blazer.dx90.vtx",
        "models/weapons/v_blazer.mdl",
        "models/weapons/v_blazer.sw.vtx",
        "models/weapons/v_blazer.vvd",
        "models/weapons/w_blazer.dx80.vtx",
        "models/weapons/w_blazer.dx90.vtx",
        "models/weapons/w_blazer.mdl",
        "models/weapons/w_blazer.phy",
        "models/weapons/w_blazer.sw.vtx",
        "models/weapons/w_blazer.vvd",
        "materials/decals/splat1.vmt",
        "materials/decals/splat1.vtf",
        "materials/decals/splat10.vmt",
        "materials/decals/splat10.vtf",
        "materials/decals/splat11.vmt",
        "materials/decals/splat11.vtf",
        "materials/decals/splat12.vmt",
        "materials/decals/splat12.vtf",
        "materials/decals/splat2.vmt",
        "materials/decals/splat2.vtf",
        "materials/decals/splat3.vmt",
        "materials/decals/splat3.vtf",
        "materials/decals/splat4.vmt",
        "materials/decals/splat4.vtf",
        "materials/decals/splat5.vmt",
        "materials/decals/splat5.vtf",
        "materials/decals/splat6.vmt",
        "materials/decals/splat6.vtf",
        "materials/decals/splat7.vmt",
        "materials/decals/splat7.vtf",
        "materials/decals/splat8.vmt",
        "materials/decals/splat8.vtf",
        "materials/decals/splat9.vmt",
        "materials/decals/splat9.vtf",
        "materials/models/paintball.vmt",
        "materials/models/paintball.vtf",
        "materials/models/weapons/arm_hand.vmt",
        "materials/models/weapons/arm_hand.vtf",
        "materials/models/weapons/arm_hand_normal.vtf",
        "materials/models/weapons/blazer.vmt",
        "materials/models/weapons/blazer.vtf",
        "materials/models/weapons/blazer_normal.vtf",
        "materials/models/weapons/blazer_specmap.vtf",
        "materials/models/weapons/dpb_blazereframe.vmt",
        "materials/models/weapons/dpb_blazereframe.vtf",
        "materials/models/weapons/dpb_blazereframe_normal.vtf",
        "materials/models/weapons/dpb_brl_lpc.vtf",
        "materials/models/weapons/dpb_brl_lpc_normal.vtf",
        "materials/models/weapons/dpb_co2_20oz.vmt",
        "materials/models/weapons/dpb_co2_20oz.vtf",
        "materials/models/weapons/dpb_co2_20oz_normal.vtf",
        "materials/models/weapons/dpb_gravhopper_lid.vmt",
        "materials/models/weapons/dpb_gravhopper_lid.vtf",
        "materials/models/weapons/dpb_gravhopper_main.vmt",
        "materials/models/weapons/dpb_gravhopper_main.vtf",
        "materials/models/weapons/dpb_gravhopper_main_normal.vtf",
        "materials/models/weapons/dpb_ppsbar_blk.vmt",
        "materials/models/weapons/dpb_ppsbar_blk.vtf",
        "materials/models/weapons/dpb_ppsbar_brs.vmt",
        "materials/models/weapons/dpb_ppsbar_brs.vtf",
        "materials/models/weapons/dpb_ppsbar_svr.vmt",
        "materials/models/weapons/dpb_ppsbar_svr.vtf",
        "materials/models/weapons/drop_asa.vmt",
        "materials/models/weapons/drop_asa.vtf",
        "materials/models/weapons/drop_asa_normal.vtf",
        "materials/models/weapons/gripsthing.vmt",
        "materials/models/weapons/gripsthing.vtf",
        "materials/models/weapons/gripsthing_normal.vtf",
        "materials/models/weapons/hosefittings.vmt",
        "materials/models/weapons/hosefittings.vtf",
        "materials/models/weapons/newhandstex.vmt",
        "materials/models/weapons/newhandstex.vtf",
        "materials/models/weapons/pod_glass.vmt",
        "materials/models/weapons/pod_glass.vtf",
        "materials/models/weapons/pod_main.vmt",
        "materials/models/weapons/pod_main.vtf",
        "materials/models/weapons/pod_main_normal.vtf",
        "materials/models/weapons/reg_stabilizer_black.vmt",
        "materials/models/weapons/reg_stabilizer_black.vtf",
        "materials/models/weapons/w_blazer.vmt",
        "materials/models/weapons/w_blazer.vtf",
        "materials/paintball/paintball.vmt",
        "materials/paintball/paintball.vtf",
        "materials/paintball/paintball_solid.vmt",
        "materials/paintball/paintball_solid.vtf",
        "materials/paintball/pb.vmt",
        "materials/paintball/pb.vtf",
        "materials/scope/scope_normal.vmt",
        "materials/scope/scope_normal.vtf",
        "materials/sprites/pb.vmt",
        "materials/sprites/pb.vtf",
        "sound/marker/pbfire.wav",
        "sound/marker/pbhit.wav",
    }
    for _, path in ipairs(resources) do resource.AddFile(path) end
    for _, entry in ipairs(PB.Colors) do
        resource.AddFile("materials/ld_paintball/original_splat_" .. entry[1] .. ".vmt")
        resource.AddFile("materials/ld_paintball/original_splat_" .. entry[1] .. ".vtf")
    end

    -- Impact : trace (table), couleur (number), tireur (Player), arme (Weapon) ; nil.
    function PB.Impact(trace, index, attacker, weapon)
        if not trace.Hit or trace.HitSky then return end
        local target = trace.Entity
        if IsValid(target) and target:IsPlayer() and target:GetNW2Float("LD_PaintballProtectedUntil", 0) > CurTime() then return end
        if PB.ScoreHit then PB.ScoreHit(attacker, target, index, weapon) end
        net.Start("LD_PaintballImpact")
        net.WriteVector(trace.HitPos)
        net.WriteNormal(trace.HitNormal)
        net.WriteEntity(IsValid(target) and target or Entity(0))
        net.WriteUInt(index, 3)
        net.Broadcast()
    end

    -- Efface le marquage a chaque nouvelle vie ; joueur (Player), retour nil.
    hook.Add("PlayerSpawn", "LD_PaintballClean", function(ply)
        ply:SetNW2Int("LD_PaintballColor", 0)
        ply:SetNW2Float("LD_PaintballUntil", 0)
    end)
else
    local splats = {}
    for index, entry in ipairs(PB.Colors) do
        splats[index] = Material("ld_paintball/original_splat_" .. entry[1])
    end
    -- Supprime aussi l'ancien rendu lors d'un lua_refresh.
    hook.Remove("PostPlayerDraw", "LD_PaintballMarks")
    PB.DrawingPaintOverlay = false

    -- Les decals moteur sont nettoyes sur chaque client lors du reset serveur.
    net.Receive("LD_PaintballClearDecals", function()
        RunConsoleCommand("r_cleardecals")
        PB.LastHitUntil = 0
    end)

    -- Recoit les impacts serveur et pose une decal sur le modele touche.
    net.Receive("LD_PaintballImpact", function()
        local pos, normal, target = net.ReadVector(), net.ReadNormal(), net.ReadEntity()
        local index = net.ReadUInt(3)
        local entry = PB.Colors[index]
        if not entry then return end
        if target == LocalPlayer() then
            PB.LastHitUntil = CurTime() + 0.5
            PB.LastHitColor = entry[3]
        end
        if not IsValid(target) then target = Entity(0) end
        util.DecalEx(splats[index], target, pos, normal, color_white, 1.5, 1.5)
        sound.Play("marker/pbhit.wav", pos, 65, math.random(95, 105), 0.7)
        local emitter = ParticleEmitter(pos)
        if not emitter then return end
        for _ = 1, 10 do
            local particle = emitter:Add("sprites/light_glow02_add", pos + normal)
            if particle then
                particle:SetVelocity(normal * 65 + VectorRand() * 85)
                particle:SetDieTime(0.3)
                particle:SetStartAlpha(220)
                particle:SetEndAlpha(0)
                particle:SetStartSize(3)
                particle:SetEndSize(0)
                particle:SetColor(entry[3].r, entry[3].g, entry[3].b)
                particle:SetGravity(Vector(0, 0, -250))
            end
        end
        emitter:Finish()
    end)

end

