-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_diagnostic.lua
-- Diagnostic local en lecture seule : ne change ni PM, ni progression.
local K=ARK_KEN_CLASSIC
concommand.Add("ark_ken_classic_check",function()
    local p=LocalPlayer();if not IsValid(p) then return end
    local seen,missing={},{}
    local function check(seq)
        if not seq or seen[seq] then return end
        seen[seq]=true
        local id=p:LookupSequence(seq)
        if not id or id<0 then missing[#missing+1]=seq end
    end
    -- Un clip a deux noms possibles : on signale ce qui repond vraiment.
    local v2,ancien=0,0
    for _,d in pairs(K.Data)do
        if d.legacy then
            local id,nom=K.SequenceId(p,d)
            if id>=0 and nom==d.sequence then v2=v2+1 elseif id>=0 then ancien=ancien+1 end
            if id<0 then check(d.sequence) end
        else
            check(d.sequence)
        end
    end
    print(("[Kenjutsu Classic] locomotion : %d sequences V2, %d anciennes"):format(v2,ancien))
    for name,c in pairs(ARK_COMBOS or {})do
        if name:find("arkaia_ken_classic_",1,true)==1 then
            for _,clip in ipairs(c.clips)do check(clip.seq)end
        end
    end
    table.sort(missing)
    print("[Kenjutsu Classic] PM : "..p:GetModel())
    for _,seq in ipairs(missing)do print("Animation absente : "..seq)end
    print("[Kenjutsu Classic] "..#missing.." animation(s) absente(s). Aucun modèle n'a été changé.")
end)

-- Etat reel, a relever immobile : ne change aucun os ni animation.
concommand.Add("ark_ken_classic_pose",function()
    local p=LocalPlayer();if not IsValid(p) then return end
    local w=p:GetActiveWeapon();local seq=p:GetSequence()
    print("[Kenjutsu Pose] PM : "..p:GetModel())
    print("[Kenjutsu Pose] arme="..(IsValid(w) and w:GetClass() or "aucune")..
        " holdtype="..(IsValid(w) and w:GetHoldType() or "aucun"))
    print("[Kenjutsu Pose] sequence="..p:GetSequenceName(seq).." cycle="..p:GetCycle()..
        " lecteur="..tostring(K.DrivesAnimation(p)).." combo="..tostring(p.ArkCombo and p.ArkCombo.name))
    for _,name in ipairs({"ValveBiped.Bip01_Spine2","ValveBiped.Bip01_L_Clavicle",
        "ValveBiped.Bip01_R_Clavicle","ValveBiped.Bip01_L_UpperArm","ValveBiped.Bip01_R_UpperArm"}) do
        local bone=p:LookupBone(name)
        if bone then print("[Kenjutsu Pose] "..name.." rotation="..tostring(p:GetManipulateBoneAngles(bone))) end
    end
    local keep=K.InputsToKeep and K.InputsToKeep(p)
    print("[Kenjutsu Pose] version touches="..tostring(K.InputsToKeep~=nil)..
        " saut conserve="..tostring(keep and keep[IN_JUMP]==true))
    for _,path in ipairs({"models/player/wiltos/anim_base.mdl","models/ark_pilot/single/katana_locomotion_v1.mdl"}) do
        local raw=file.Read(path,"GAME")
        print("[Kenjutsu Pose] "..path.." CRC="..(raw and util.CRC(raw) or "absent"))
    end
end)

