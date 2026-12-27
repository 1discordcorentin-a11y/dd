-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/marnal_mrp_marnal_tom_branchages.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local models = {
    marnal_mrp_lvs_wheeldrive_upd_vbl = {"models/marnal/vehicules/mrp/694a0700d867971ea9d72054.mdl", 2, "models/marnal/vehicules/mrp/43a2f2d9cda60b9443cf88fe.mdl", {[1] = 0, [2] = 1}},
    marnal_mrp_lvs_wheeldrive_upd_vab127 = {"models/marnal/vehicules/mrp/9079f33a37ab2350e432ad69.mdl", 2, "models/marnal/vehicules/mrp/164ff30d1d0f97613cfebce2.mdl", {[1] = 0, [2] = 1}},
    marnal_mrp_lvs_wheeldrive_upd_vabm = {"models/marnal/vehicules/mrp/77ca2aeb24e63ef39a0c10f0.mdl", 1, "models/marnal/vehicules/mrp/c8b4ade2149e1ee97483dcdd.mdl", {[1] = 0, [2] = 1}},
    marnal_mrp_lvs_wheeldrive_upd_vbmr = {"models/marnal/vehicules/mrp/4fc3c2202dc491a7988e348c.mdl", 2, "models/marnal/vehicules/mrp/5b87ffa444ca7089f0aa3510.mdl", {[1] = 0, [2] = 1}},
    marnal_mrp_lvs_wheeldrive_upd_vbmr_unarmed = {"models/marnal/vehicules/mrp/4fc3c2202dc491a7988e348c.mdl", 2, "models/marnal/vehicules/mrp/5b87ffa444ca7089f0aa3510.mdl", {[1] = 0, [2] = 1}},
    marnal_mrp_lvs_wheeldrive_upd_amx = {"models/marnal/vehicules/mrp/bc08fca11497d03e048a309e.mdl", 1, "models/marnal/vehicules/mrp/a7b2aa3091405c8d5a8bb966.mdl", {[1] = 0, [2] = 1}},
    marnal_mrp_lvs_wheeldrive_upd_peugeotp4 = {"models/marnal/vehicules/mrp/fce3ce7896cc1f687fe62e8e.mdl", 2, "models/marnal/vehicules/mrp/01043a10191bb6c69f854933.mdl", {[1] = 0, [2] = 1, [3] = 0, [4] = 1}},
    marnal_mrp_lvs_wheeldrive_upd_panhard_vps = {"models/marnal/vehicules/mrp/257a0a4bd7ee05bb27c34b78.mdl", 2, "models/marnal/vehicules/mrp/ec4a178db18ecd988b1bdc99.mdl", {[1] = 1, [2] = 0}},
    marnal_mrp_lvs_wheeldrive_upd_vbci = {"models/marnal/vehicules/mrp/696ef209909b7cd798963982.mdl", 3, "models/marnal/vehicules/mrp/3a5f9ee643d9523553bbdf96.mdl", {[1] = 0, [2] = 1}},
}

if SERVER then
    AddCSLuaFile()
    return
end

local tracked = {}

local function track(vehicle)
    if not IsValid(vehicle) then return end
    local profile = models[vehicle:GetClass()]
    if profile then tracked[vehicle] = tracked[vehicle] or {profile = profile} end
end

local function clear(state)
    if IsValid(state.overlay) then state.overlay:Remove() end
    state.overlay = nil
end

hook.Add("InitPostEntity", "MarnalTomBranchages", function()
    for class in pairs(models) do
        for _, vehicle in ipairs(ents.FindByClass(class)) do track(vehicle) end
    end
end)

hook.Add("NetworkEntityCreated", "MarnalTomBranchages", track)

hook.Add("EntityRemoved", "MarnalTomBranchages", function(vehicle)
    local state = tracked[vehicle]
    if not state then return end
    tracked[vehicle] = nil
    clear(state)
end)

hook.Add("PostDrawOpaqueRenderables", "MarnalTomBranchages", function(drawingDepth, drawingSkybox)
    if drawingDepth or drawingSkybox then return end
    for vehicle, state in pairs(tracked) do
        local profile = state.profile
        if IsValid(vehicle) and not vehicle:IsDormant() and vehicle:GetModel() == profile[1] then
            local skin = profile[4][vehicle:GetBodygroup(profile[2])]
            if skin == nil then
                clear(state)
            elseif not vehicle:GetNoDraw() then
                if not IsValid(state.overlay) then
                    state.overlay = ClientsideModel(MarnalPackChemins.Model(profile[3]), RENDERGROUP_OPAQUE)
                    if IsValid(state.overlay) then state.overlay:SetNoDraw(true) end
                end
                local overlay = state.overlay
                if IsValid(overlay) then
                    if overlay:GetSkin() ~= skin then overlay:SetSkin(skin) end
                    overlay:SetPos(vehicle:GetPos())
                    overlay:SetAngles(vehicle:GetAngles())
                    overlay:SetupBones()
                    overlay:DrawModel()
                end
            end
        else
            clear(state)
        end
    end
end)

