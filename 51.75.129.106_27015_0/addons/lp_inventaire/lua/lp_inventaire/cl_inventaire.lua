-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/cl_inventaire.lua
--[[-------------------------------------------------------------------------
    lp_inventaire : état local du sac à dos et réseau (client)
    Le sélecteur d'armes reste celui du jeu ; le sac à dos est un objet de l'équipement (lp_sac_a_dos).
---------------------------------------------------------------------------]]
local cfg = LPInv.Config

LPInv.C = LPInv.C or { cases = {}, visibles = cfg.Cases, ouvertes = cfg.Cases, charge = false }
local C = LPInv.C

net.Receive("LPInv.Etat", function()
    C.visibles = net.ReadUInt(3)
    C.ouvertes = net.ReadUInt(3)
    C.charge = net.ReadBool()
    C.cases = {}
    for k = 1, C.visibles do
        if net.ReadBool() then
            local it = { o = net.ReadString(), n = net.ReadUInt(16) }
            local c, serie, kevlar = net.ReadString(), net.ReadString(), net.ReadUInt(8)
            if c ~= "" then it.c = c end
            if serie ~= "" then it.d = { serie = serie } end
            if LPInv.GiletParObjet[it.o] then it.d = { k = kevlar } end
            C.cases[k] = it
        end
    end
    hook.Run("LPInv_Etat")
end)

net.Receive("LPInv.Sac", function()
    local idx = net.ReadUInt(16)
    if idx == 0 then C.sac = nil hook.Run("LPInv_Sac") return end
    local _ = net.ReadString()
    local n = net.ReadUInt(4)
    local l = {}
    for i = 1, n do
        local it = { o = net.ReadString(), n = net.ReadUInt(16) }
        local c = net.ReadString()
        if c ~= "" then it.c = c end
        l[i] = it
    end
    C.sac = { ent = idx, items = l }
    hook.Run("LPInv_Sac")
end)

-- op + emplacements (UInt3) ou classe d'arme (ranger)
function LPInv.Action(op, a, b)
    net.Start("LPInv.Action")
        net.WriteUInt(op, 4)
        if isstring(a) then net.WriteString(a)
        else
            if a then net.WriteUInt(a, 3) end
            if b then net.WriteUInt(b, 3) end
        end
    net.SendToServer()
end

function LPInv.Occupe()
    local n = 0
    for k = 1, C.visibles do if C.cases[k] then n = n + 1 end end
    return n
end

-- armes / objets portés que l'on peut ranger
function LPInv.Rangeables()
    local ply = LocalPlayer()
    local l = {}
    for _, w in ipairs(ply:GetWeapons()) do
        if LPInv.RangeableSac(ply, w:GetClass()) then l[#l + 1] = w end
    end
    table.sort(l, function(a, b) return a:GetClass() < b:GetClass() end)
    return l
end

