-- oink.industries
-- lua source: addons/marnal_physblood/lua/ghm_physblood/cl_flesh.lua
--[[ ============================================================================
  GHM PhysBlood  -  (c) 2026 Yosuf Nikchighamsari.  All rights reserved.

  This file is part of the published Garry's Mod addon "GHM PhysBlood".
  You are free to install and play with it in Garry's Mod.

  You may NOT decompile, deobfuscate, copy, re-pack, re-upload, resell, or
  redistribute this addon or any part of it, in any form, without the written
  permission of the author. Only the author holds the right to decompile or
  modify this source.

  If you want to use part of this in your own work, ask first.
============================================================================ ]]
local G=GHMPB
G.Flesh=G.Flesh or{ }local FL=G.Flesh
local A=G.Anatomy
local U=G.U
FL.gibs=FL.gibs or{ }FL.stats=FL.stats or{severs=0,stumps=0,limbs=0,clones=0}local REGION= {head=A.NECK,l_upperarm=A.UPPERARM,r_upperarm=A.UPPERARM,l_forearm=A.FOREARM,r_forearm=A.FOREARM,l_hand=A.HAND,r_hand=A.HAND,l_thigh=A.THIGH,r_thigh=A.THIGH,l_calf=A.CALF,r_calf=A.CALF,l_foot=A.FOOT,r_foot=A.FOOT}local STRENGTH= {head=1.6,l_upperarm=1.3,r_upperarm=1.3,l_forearm=1.0,r_forearm=1.0,l_hand=0.6,r_hand=0.6,l_thigh=1.6,r_thigh=1.6,l_calf=1.1,r_calf=1.1,l_foot=0.7,r_foot=0.7}function FL.Active( )return GHMFL~=nil end
local function Chain(ent,key)if GHMFL and GHMFL.Anatomy and GHMFL.Anatomy.Get then
local ok,sk=pcall(GHMFL.Anatomy.Get,ent)if ok and sk and sk.chain and sk.chain[key]and#sk.chain[key] >0 then return sk.chain[key]end
end
local region=REGION[key]if key== "head"then region=A.HEAD end
local side=string.sub(key,1,2) == "l_"and-1 or(string.sub(key,1,2) == "r_"and 1 or 0)local sk=A.GetSkeleton(ent)if not sk or not region or not sk.regions[region]then return nil end
local best,bestDepth
for _,b in ipairs(sk.regions[region] )do
if sk.bones[b] .side==side then
local dpt,p=0,ent:GetBoneParent(b)while p and p>=0 and dpt<64 do dpt=dpt+1 p=ent:GetBoneParent(p)end
if not bestDepth or dpt<bestDepth then best,bestDepth=b,dpt end
end
end
if not best then return nil end
local out= {best}local function kids(b)for c=0, (ent:GetBoneCount( )or 0) -1 do
if ent:GetBoneParent(c) ==b then out[ #out+1] =c kids(c)end
end
end
kids(best)return out
end
local function OnSever(ent,key,gib)if not IsValid(ent)or not G.cv.enable:GetBool( )or not G.cv.flesh:GetBool( )then return end
if G.BloodTypeOf(ent) ==nil then return end
FL.stats.severs=FL.stats.severs+1
local chain=Chain(ent,key)if not chain then return end
local root=chain[1]local rm=ent:GetBoneMatrix(root)if not rm then return end
local joint=rm:GetTranslation( )local parent=ent:GetBoneParent(root)local pm=parent and parent>=0 and ent:GetBoneMatrix(parent)local out
if pm then out=joint-pm:GetTranslation( )end
if not out or out:LengthSqr( ) <0.01 then
local cm=chain[2]and ent:GetBoneMatrix(chain[2] )out=cm and(cm:GetTranslation( ) -joint)or Vector(0,0,1)end
out:Normalize( )local S= (STRENGTH[key]or 1) *G.cv.fleshbleed:GetFloat( )local region=REGION[key]or A.OTHER
if pm and S>0 then
G.Wounds.Stump(ent,parent,joint,out,region,S,false)FL.stats.stumps=FL.stats.stumps+1
end
if not IsValid(gib)then return end
local t=G.BloodTypeOf(ent)gib.ghmpbType=t==nil and false or t
FL.gibs[gib] =true
if G.Entities.domains[ent]and G.Entities.Clone(ent,gib)then FL.stats.clones=FL.stats.clones+1 end
if G.Wounds.MoveEmitters then G.Wounds.MoveEmitters(ent,gib,chain)end
if S>0 then
timer.Simple(0.05,function( )if not IsValid(gib)then return end
if not gib:GetBoneMatrix(root)then gib:SetupBones( )end
local gm=gib:GetBoneMatrix(root)if not gm then return end
G.Wounds.Stump(gib,root,gm:GetTranslation( ) , -out,region,S*0.6,true)FL.stats.limbs=FL.stats.limbs+1
end)end
if G.Smear and G.Smear.state then G.Smear.state[gib] =nil end
if U and U.RefreshCorpses then U.RefreshCorpses( )end
end
hook.Add( "GHMFL_ClientSever" , "ghmpb_flesh" ,function(ent,key,gib)local ok,err=pcall(OnSever,ent,key,gib)if not ok then ErrorNoHalt( "[GHMPB] GHM FLESH sever: " ..tostring(err) .. "\n" )end
end)function FL.IsGib(e)return IsValid(e)and(e.ghmflGib==true or FL.gibs[e] ==true)end
function FL.Update( )for e in pairs(FL.gibs)do if not IsValid(e)then FL.gibs[e] =nil end end
end
function FL.Clear( )FL.gibs= { }end

