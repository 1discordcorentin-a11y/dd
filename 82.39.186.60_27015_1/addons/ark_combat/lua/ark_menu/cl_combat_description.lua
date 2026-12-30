-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/cl_combat_description.lua
-- Presentation uniquement : les valeurs proviennent de MenuData.Level (equilibrage inclus).
local function number(v)
    return string.format("%.2f",v):gsub("0+$", ""):gsub("%.$", "")
end
local extra={
    ProjectileCount={"Projectiles",""}, hit_count={"Coups",""},
    MaxDistance={"Portée"," u"}, zone_radius={"Rayon"," u"}, radius={"Rayon"," u"},
    cast_time={"Incantation"," s"}, root_duration={"Immobilisation"," s"},
    stun_duration={"Étourdissement"," s"}, silence_duration={"Silence"," s"},
    burn_duration={"Brûlure"," s"}, burn_damage_per_tick={"Brûlure / tic",""},
    burn_tick_rate={"Intervalle brûlure"," s"}, burn_tick={"Intervalle brûlure"," s"},
    heal_per_tick={"Soin / tic",""}, heal_duration={"Durée du soin"," s"},
    heal_boost={"Bonus de soin"," %"}, chakra_drain={"Chakra / s",""},
    damage_per_tick={"Dégâts / tic",""}, tick_interval={"Intervalle"," s"},
    -- 3e champ : facteur d'affichage. Les « Dégâts » d'une zone dégressive sont ceux du
    -- centre ; sans cette ligne, un joueur touché au bord lisait 300 et en prenait le tiers.
    -- Affichée seulement si la baisse est allumée (degats_degressifs > 0) : éteinte, les
    -- dégâts sont les mêmes partout et edge_damage_percent ne règle plus que le recul.
    edge_damage_percent={"Dégâts au bord de la zone"," %",100},
}
local basic={damage="Dégâts",heal="Soin",chakra_cost="Chakra",cooldown="Recharge",duration="Durée",range="Portée"}
local order={"damage","edge_damage_percent","heal","chakra_cost","cooldown","ProjectileCount","hit_count","duration","burn_damage_per_tick","burn_duration","heal_per_tick","root_duration","stun_duration"}
return function(def,data,labels,format)
    local values={}
    for k,v in pairs(data) do values[k]=v end
    for k,v in pairs(type(data.buffs)=="table" and data.buffs or {}) do if values[k]==nil then values[k]=v end end
    local rows,used={},{}
    local function add(k)
        local v=values[k]
        if used[k] or type(v)~="number" or v~=v or v==math.huge or v==-math.huge then return end
        if k=="edge_damage_percent" and not ((tonumber(values.degats_degressifs) or 0)>0) then return end
        local spec=extra[k]
        local label=(spec and spec[1]) or basic[k] or (labels or {})[k]
        if not label then return end
        used[k]=true
        local rendered
        if spec then rendered=number(v*(spec[3] or 1))..spec[2]
        elseif format then rendered=format(k,v)
        else rendered=number(v)..((k=="cooldown" or k=="duration") and " s" or k=="range" and " u" or "") end
        rows[#rows+1]=label.." : "..rendered
    end
    for _,k in ipairs(order) do add(k) end
    local keys={}
    for k in pairs(values) do if extra[k] or basic[k] or (labels or {})[k] then keys[#keys+1]=k end end
    table.sort(keys)
    for _,k in ipairs(keys) do add(k) end
    local description=tostring(data.description or def.description or ""):gsub("<[^>]+>",""):gsub("%s+"," "):match("^%s*(.-)%s*$")
    if description=="" then
        if values.heal or values.heal_per_tick then description="Technique de soin."
        elseif values.damage or values.damage_per_tick then description="Technique offensive."
        elseif type(data.buffs)=="table" then description="Modifie les capacités du personnage."
        else description=def.name or "Technique de jutsu." end
    end
    -- Les effets particuliers restent consultables, sans tronquer une condition importante.
    return table.concat(rows,"\n")..(#rows>0 and "\n\n" or "")..description,rows,description
end

