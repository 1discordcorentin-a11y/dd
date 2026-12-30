-- oink.industries
-- lua source: addons/ark_combo/lua/ark_combo/cl_ark_combo_camera.lua
-- Local practice camera; never changes the server camera or player movement.
if SERVER or not game.SinglePlayer() then return end
local enabled=false
local function Active(ply)
    return enabled and IsValid(ply) and ply==LocalPlayer() and ply:Alive() and not ply:InVehicle()
end
concommand.Add('ark_combo_camera',function(_,_,args)
    if args[1]=='1' then enabled=true
    elseif args[1]=='0' then enabled=false
    else enabled=not enabled end
    print('[M1 camera] '..(enabled and 'Troisieme personne active' or 'Camera de test desactivee'))
end)
hook.Add('CalcView','ArkCombo_PracticeCamera',function(ply,_,angles,fov)
    if not Active(ply) then return end
    local start=ply:EyePos()
    local wanted=start-angles:Forward()*115+angles:Right()*22+Vector(0,0,10)
    local trace=util.TraceHull({start=start,endpos=wanted,filter=ply,
        mins=Vector(-4,-4,-4),maxs=Vector(4,4,4),mask=MASK_SOLID})
    local origin=trace.StartSolid and start or (trace.Hit and trace.HitPos+trace.HitNormal*4 or wanted)
    return {origin=origin,angles=angles,fov=fov,drawviewer=true}
end)
hook.Add('ShouldDrawLocalPlayer','ArkCombo_PracticeCamera',function(ply)
    if Active(ply) then return true end
end)


