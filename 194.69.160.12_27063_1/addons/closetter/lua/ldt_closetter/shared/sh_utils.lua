-- oink.industries
-- lua source: addons/closetter/lua/ldt_closetter/shared/sh_utils.lua
-- Returns the currently active language
function LDT_Closetter.GetLanguage(id)
    return LDT_Closetter.Language[LDT_Closetter.Config.Language][id]
end

-- Returns the correct User Group
function LDT_Closetter.GetPlayerGroup(ply)
    if SG then
        return ply:GetSecondaryUserGroup() or ply:GetUserGroup()
    else
        return ply:GetUserGroup()
    end
end

function LDT_Closetter.TableHasValue( tbl, str )
    local f = false
    for i = 0, #tbl do
        if type( tbl[i] ) == "table" then
            f = hasValue( tbl[i], str )  --  return value from recursion
            if f then break end  --  if it returned true, break out of loop
        elseif tbl[i] == str then
            return true
        end
    end
    return f
end

function LDT_Closetter.ValidateBodygroupChange(targetPly, bodygroupID, bodygroupValue)
    if not IsValid(targetPly) or not targetPly:IsPlayer() then return false end

    local job = targetPly:getJobTable()

    local bodygroupName = targetPly:GetBodygroupName(bodygroupID)
    local bodygroupIsRestrictedByUserGroup = false

    if job.userGroupWhitelist then 
        for _, group in pairs(job.userGroupWhitelist) do
            if group.bodygroups and group.bodygroups[bodygroupName] and LDT_Closetter.TableHasValue( group.bodygroups[bodygroupName], bodygroupValue) then
                bodygroupIsRestrictedByUserGroup = true
                break
            end
        end
    end
    
    if job.bodygroups and job.bodygroups[bodygroupName] and not LDT_Closetter.Config.AdminRanks[LDT_Closetter.GetPlayerGroup(targetPly)] and not bodygroupIsRestrictedByUserGroup then 
        if not LDT_Closetter.TableHasValue( job.bodygroups[bodygroupName], bodygroupValue) then
            return false
        end
    end
    
    if job.userGroupWhitelist and bodygroupIsRestrictedByUserGroup and not job.userGroupWhitelist[LDT_Closetter.GetPlayerGroup(targetPly)] and not LDT_Closetter.Config.AdminRanks[LDT_Closetter.GetPlayerGroup(targetPly)] then 
        return false
    end

    if job.userGroupWhitelist and bodygroupIsRestrictedByUserGroup and job.userGroupWhitelist[LDT_Closetter.GetPlayerGroup(targetPly)] and not LDT_Closetter.Config.AdminRanks[LDT_Closetter.GetPlayerGroup(targetPly)] then 
        if not job.userGroupWhitelist[LDT_Closetter.GetPlayerGroup(targetPly)].bodygroups or not LDT_Closetter.TableHasValue( job.userGroupWhitelist[LDT_Closetter.GetPlayerGroup(targetPly)].bodygroups[bodygroupName], bodygroupValue) then
            return false
        end
    end

    return true
end

function LDT_Closetter.ValidateSkinChange(targetPly, skinID)
    if not IsValid(targetPly) or not targetPly:IsPlayer() then return false end

    local job = targetPly:getJobTable()

    local skinIsRestrictedByUserGroup = false
    if job.userGroupWhitelist then 
        for _, group in pairs(job.userGroupWhitelist) do
            if group.skins and LDT_Closetter.TableHasValue( group.skins, skinID) then
                skinIsRestrictedByUserGroup = true
                break
            end
        end
    end

    
    if job.skins and not skinIsRestrictedByUserGroup and not LDT_Closetter.Config.AdminRanks[LDT_Closetter.GetPlayerGroup(targetPly)] then 
        if not LDT_Closetter.TableHasValue( job.skins, skinID) then
            return false
        end
    end
    
    if job.userGroupWhitelist and skinIsRestrictedByUserGroup and not job.userGroupWhitelist[LDT_Closetter.GetPlayerGroup(targetPly)] and not LDT_Closetter.Config.AdminRanks[LDT_Closetter.GetPlayerGroup(targetPly)] then 
        return false
    end

    if job.userGroupWhitelist and skinIsRestrictedByUserGroup and job.userGroupWhitelist[LDT_Closetter.GetPlayerGroup(targetPly)] and not LDT_Closetter.Config.AdminRanks[LDT_Closetter.GetPlayerGroup(targetPly)] then 
        if not job.userGroupWhitelist[LDT_Closetter.GetPlayerGroup(targetPly)].skins or not LDT_Closetter.TableHasValue( job.userGroupWhitelist[LDT_Closetter.GetPlayerGroup(targetPly)].skins, skinID) then
            return false
        end
    end

    return true
end

-- LBDH : passage de l'ancre enregistree (convention de l'ancienne armoire) a l'origine du modele, et retour.
-- Meme transformation locale dans les deux sens : l'aller-retour est exact, quel que soit l'angle.
local function DecalageAncre()
    local cfg = LDT_Closetter.Config
    local off = cfg.ClosetModelOffset or Vector(0, 0, 0)
    return Vector(off.x, off.y, off.z - (cfg.ClosetGroundOffset or 0))
end

function LDT_Closetter.AncreVersOrigine(ancre, ang)
    return (LocalToWorld(DecalageAncre(), Angle(0, 0, 0), ancre, ang))
end

function LDT_Closetter.OrigineVersAncre(origine, ang)
    return (LocalToWorld(-DecalageAncre(), Angle(0, 0, 0), origine, ang))
end

