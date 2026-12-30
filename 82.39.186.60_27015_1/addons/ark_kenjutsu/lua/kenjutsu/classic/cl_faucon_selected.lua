-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_faucon_selected.lua
if not CLIENT then return end
local P=ARK_KEN_CLASSIC
if P.FauconSelected then P.FauconSelected.Clear() end
hook.Remove("PostDrawTranslucentRenderables","ArkaiaKenClassic_FauconSwordParticles")
local N=P.NativeTechVFX
local F={Actors={},Impacts={}};P.FauconSelected=F
function F.Preload()return N.Preload()end
function F.StopSword(p)
    local r=F.Actors[p]
    if r then N.Stop(r.wind,true);F.Actors[p]=nil end
end
function F.Clear()
    for p in pairs(F.Actors) do F.StopSword(p) end
    for _,r in ipairs(F.Impacts) do N.Stop(r) end
    F.Impacts={}
end
local function burst(p,role,pos,angle,life)
    local r=N.Emit(p,role,pos,angle,life)
    if r then F.Impacts[#F.Impacts+1]=r end
end
function F.Start(p,pos)
    if not IsValid(p) or not N.Visible(pos) or F.Actors[p] or table.Count(F.Actors)>=8 then return end
    F.Actors[p]={weapon=p:GetActiveWeapon(),origin=pos,born=CurTime()}
end
function F.Impact(p,pos,normal)
    F.StopSword(p)
    local a=normal:Angle();a:RotateAroundAxis(a:Right(),-90)
    for _,role in ipairs({"h_ground","h_offer","h_debris"}) do
        burst(p,role,pos+normal*4,a,role=="h_offer" and 1.8 or 1.4)
    end
end
function F.Hit(p,pos)
    burst(p,"h_hit",pos,Angle(0,IsValid(p) and p:GetAngles().y or 0,0),1.1)
end
function F.VictimLanding(p,pos,normal)
    -- The area belongs to the caster's landing, not each victim's rebound.
end
hook.Add("Think","ArkaiaKenClassic_FauconSelected",function()
    if P.VFX and not P.VFX:GetBool() then F.Clear();return end
    local now=CurTime()
    for p,r in pairs(F.Actors) do
        local w=r.weapon
        if not IsValid(p) or not p:Alive() or not IsValid(w) or p:GetActiveWeapon()~=w or w.PilotHolster
            or w:GetNWBool("ArkPilotHidden",false) or now-r.born>8 then F.StopSword(p)
        else
            local state=P.GetVisualState(p);local phase=state and state.name
            if phase=="faucon_rise" or phase=="faucon_hover" or phase=="faucon_dive" then
                local id=p:LookupAttachment("chest");local attachment=id>0 and p:GetAttachment(id)
                r.center=attachment and attachment.Pos or p:WorldSpaceCenter()
                -- Model-bound native auras follow the actor bones.
                local a=Angle(0,p:GetAngles().y,0)
                local origin=p:GetPos()
                local role=phase=="faucon_dive" and "h_dive" or "h_aura"
                if not r.launched then burst(p,"h_jump",r.origin,Angle(0,0,0),.9);r.launched=true end
                r.phase=phase
                if r.role~=role then
                    N.Stop(r.wind,true);r.role=role
                    r.wind=N.Emit(p,role,origin,a,8)
                end
                N.Move(r.wind,origin,a)
            elseif r.phase then N.Stop(r.wind,true);r.wind=nil;r.phase=nil;r.role=nil end
        end
    end
    for i=#F.Impacts,1,-1 do if F.Impacts[i].dead or now>=F.Impacts[i].expires then N.Stop(F.Impacts[i]);table.remove(F.Impacts,i) end end
end)
hook.Add("EntityRemoved","ArkaiaKenClassic_FauconSelected",function(e)F.StopSword(e)end)
hook.Add("PostCleanupMap","ArkaiaKenClassic_FauconSelected",F.Clear)
hook.Add("ShutDown","ArkaiaKenClassic_FauconSelected",F.Clear)

