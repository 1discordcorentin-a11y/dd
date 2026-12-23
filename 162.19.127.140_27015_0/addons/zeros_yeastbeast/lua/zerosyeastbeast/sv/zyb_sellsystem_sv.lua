-- oink.industries
-- lua source: addons/zeros_yeastbeast/lua/zerosyeastbeast/sv/zyb_sellsystem_sv.lua
if not SERVER then return end
zyb = zyb or {}
zyb.f = zyb.f or {}


function zyb.f.IsMoonshineProducer(ply)
    if BaseWars then
        return true
    else
        if table.Count(zyb.config.MoonShine_Customer) > 0 then
            if table.HasValue(zyb.config.MoonShine_Customer,team.GetName(ply:Team())) then
                return true
            else
                return false
            end
        else
            return true
        end
    end
end

function zyb.f.SellMoonshine(npc,ply)
    if zyb.f.IsMoonshineProducer(ply) then

        local jarCount = ply:zyb_GetMoonshineJars()

        if jarCount > 0 then

            local earning = jarCount * npc:GetPrice()

            zyb.f.GiveMoney(ply, earning)

            // Custom Hook
            hook.Run("zyb_OnMoonshineSold" ,ply, npc, earning, jarCount)

            local sellInfo = zyb.language.NPC["SellInfo"]
            sellInfo = string.Replace(sellInfo, "$Amount", jarCount)
            sellInfo = string.Replace(sellInfo, "$Currency", zyb.config.Currency)
            sellInfo = string.Replace(sellInfo, "$MoneyAmount", earning)
            zyb.f.Notify(ply, sellInfo, 0)

            npc:EmitSound("zyb_npc_sell")

            ply:zyb_AddMoonshineJarSold(jarCount)
            ply:zyb_Reset_MoonshineJar()
        else
            zyb.f.Notify(ply, zyb.language.NPC["NoMoonshine"], 1)
            npc:EmitSound("zyb_npc_wrongjob")
        end

    else
        zyb.f.Notify(ply,zyb.language.NPC["WrongJob"], 1)
        npc:EmitSound("zyb_npc_wrongjob")
    end
end

