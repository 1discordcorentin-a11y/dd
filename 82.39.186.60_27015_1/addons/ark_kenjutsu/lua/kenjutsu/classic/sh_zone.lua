-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_zone.lua
-- Zone Classic : cinq coupes par cible, coûts et CD dans l’arbre.
--
-- CINQ PASSAGES, PAS DEUX. Une cible prise dans la Danse encaisse cinq
-- coupes ; le tour de piste recommence tant qu'il reste des passages. La
-- duree maximum suit : cinq passages sur six cibles, c'est deux fois plus de
-- temps qu'avant, et la technique se coupait en plein vol a huit secondes.
local P=ARK_KEN_CLASSIC
P.ZoneConfig={radius=420,maxTargets=6,rounds=5,damage=18,windup=.25,
    recovery=.3,standOff=70,maxHeight=160,contactRange=105,maxDuration=16}
-- maxHeight 80 -> 160 (4 octobre 2026) : une cible sur une marche haute ou un
-- rebord etait exclue de la Danse.
-- Selection unique et stable; le serveur parcourt ce snapshot deux fois.
function P.ZoneOrder(rows,center,config)
    local out,seen={},{}
    for _,r in ipairs(rows) do
        local dx,dy,dz=r.pos.x-center.x,r.pos.y-center.y,r.pos.z-center.z
        local distance=dx*dx+dy*dy
        if not seen[r.entity] and distance<=config.radius*config.radius and math.abs(dz)<=config.maxHeight then
            seen[r.entity]=true;out[#out+1]={entity=r.entity,distance=distance,id=r.id}
        end
    end
    table.sort(out,function(a,b)return a.distance==b.distance and a.id<b.id or a.distance<b.distance end)
    while #out>config.maxTargets do table.remove(out) end
    return out
end

