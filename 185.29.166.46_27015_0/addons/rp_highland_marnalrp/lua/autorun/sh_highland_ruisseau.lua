-- oink.industries
-- lua source: addons/rp_highland_marnalrp/lua/autorun/sh_highland_ruisseau.lua
-- Pas dans le petit ruisseau de Highland (demande de Mickael, 25/12) : l'eau y est peu profonde et dessinée par des modèles, le jeu ne la connaît donc pas
-- comme de l'eau. Quand un pied se pose sous le niveau de l'eau, le bruit de pas dans l'eau s'ajoute au pas normal. Rien à calculer hors du ruisseau.
if not string.StartWith(game.GetMap(), "rp_highland_marnalrp") then return end
-- x, y, hauteur de l'eau, demi-largeur, tous les 48 u le long du courant
local EAU = {12545,-8382,-63.5,87, 12545,-8334,-63.0,92, 12545,-8286,-62.1,93, 12545,-8238,-61.7,74, 12545,-8190,-61.3,74, 12545,-8142,-61.2,74, 12545,-8094,-61.0,73, 12545,-8046,-60.8,71, 12545,-7998,-60.7,69, 12545,-7950,-60.6,67, 12545,-7902,-60.6,65, 12545,-7854,-60.6,63, 12537,-7807,-60.6,61, 12521,-7762,-60.5,60, 12499,-7719,-60.5,59, 12472,-7679,-60.5,59, 12442,-7643,-60.4,60, 12408,-7608,-60.4,61, 12374,-7574,-60.4,63, 12343,-7538,-60.4,65, 12315,-7499,-60.4,69, 12292,-7457,-60.4,72, 12275,-7412,-60.4,75, 12266,-7365,-60.4,76, 12265,-7317,-60.4,76, 12264,-7269,-60.4,76, 12262,-7221,-60.4,74, 12260,-7173,-60.4,69, 12258,-7125,-60.4,66, 12253,-7077,-60.4,60, 12239,-7031,-60.4,58, 12221,-6987,-60.4,58, 12202,-6943,-60.4,57, 12182,-6899,-62.0,53, 12163,-6855,-74.7,58, 12150,-6809,-75.6,66, 12145,-6761,-76.3,70, 12145,-6713,-78.1,71, 12145,-6665,-79.3,71, 12145,-6617,-91.6,76, 12145,-6569,-92.8,83, 12145,-6521,-93.9,84, 12145,-6473,-95.4,83, 12145,-6425,-104.8,76, 12137,-6378,-114.3,82, 12122,-6332,-115.1,84, 12106,-6287,-116.3,84, 12090,-6242,-117.9,80, 12074,-6197,-129.3,75, 12060,-6151,-133.8,80, 12052,-6103,-134.8,80, 12048,-6055,-136.3,78, 12037,-6009,-145.7,69, 12019,-5964,-154.5,72, 11995,-5923,-155.0,73, 11968,-5883,-156.3,73, 11938,-5846,-157.2,72, 11906,-5810,-158.5,71, 11876,-5773,-159.1,71, 11850,-5732,-160.2,70, 11829,-5689,-161.2,70, 11813,-5644,-161.6,69, 11806,-5597,-162.3,66, 11805,-5549,-162.9,64, 11803,-5501,-163.5,60, 11793,-5454,-164.1,58, 11776,-5409,-164.7,58, 11752,-5367,-164.9,58, 11724,-5329,-164.9,58, 11692,-5293,-165.0,58, 11658,-5258,-165.1,58, 11625,-5224,-165.1,58, 11595,-5187,-165.2,58, 11568,-5147,-165.3,58, 11547,-5104,-165.4,58, 11532,-5058,-165.5,58, 11526,-5011,-165.5,58, 11531,-4963,-165.6,58, 11543,-4917,-165.7,58, 11563,-4873,-165.8,58, 11584,-4830,-165.9,58, 11605,-4787,-165.9,58, 11624,-4743,-166.0,58, 11638,-4697,-166.1,58, 11645,-4650,-166.1,58, 11645,-4602,-166.2,62, 11645,-4554,-166.3,65, 11645,-4506,-166.4,69, 11645,-4458,-166.4,71, 11645,-4410,-166.5,72, 11645,-4362,-166.6,74, 11645,-4314,-166.6,76, 11644,-4266,-166.7,78, 11635,-4219,-166.8,80, 11619,-4173,-166.8,82, 11603,-4128,-166.9,85, 11587,-4083,-167.0,87, 11570,-4038,-167.0,89, 11558,-3991,-167.1,90, 11555,-3943,-167.2,90, 11555,-3895,-167.2,89, 11555,-3847,-167.3,86, 11555,-3799,-172.9,78, 11553,-3752,-176.7,95, 11547,-3704,-176.4,114, 11539,-3657,-176.6,131, 11530,-3610,-177.0,149, 11519,-3563,-177.5,159}
local X1, X2, Y1, Y2 = 11360, 12638, -8442, -3503
local SONS = {"player/footsteps/slosh1.wav", "player/footsteps/slosh2.wav", "player/footsteps/slosh3.wav", "player/footsteps/slosh4.wav"}
for _, s in ipairs(SONS) do util.PrecacheSound(s) end

local function profondeur(p)      -- hauteur d'eau au-dessus du pied, ou nil hors du ruisseau
    if p.x < X1 or p.x > X2 or p.y < Y1 or p.y > Y2 then return end
    local m, k = 1e9
    for i = 1, #EAU, 4 do local dx, dy = p.x - EAU[i], p.y - EAU[i + 1]; local d = dx * dx + dy * dy; if d < m then m, k = d, i end end
    if m > EAU[k + 3] ^ 2 then return end
    local z = EAU[k + 2]      -- entre deux relevés, on prend le niveau intermédiaire, sinon les petites chutes sonneraient faux
    for _, j in ipairs({k - 4, k + 4}) do
        if EAU[j] then
            local ax, ay = EAU[j] - EAU[k], EAU[j + 1] - EAU[k + 1]; local t = ((p.x - EAU[k]) * ax + (p.y - EAU[k + 1]) * ay) / (ax * ax + ay * ay)
            if t > 0 then z = z + (EAU[j + 2] - z) * math.min(t, 1); break end
        end
    end
    local h = z - p.z; if h > -0.5 and h < 40 then return h end
end
MARNAL_RUISSEAU_PROFONDEUR = profondeur

local function bruit(ply, h, fort, filtre)
    if ply:GetNoDraw() or (ParadoxMRP and ParadoxMRP.Cloak and ParadoxMRP.Cloak.IsHidden and ParadoxMRP.Cloak.IsHidden(ply)) or ply:WaterLevel() > 0 then return end      -- joueur masqué, ou vraie eau : le jeu fait déjà le bruit
    local s, vol = SONS[math.random(4)], math.Clamp(fort * (0.55 + h * 0.05), 0.2, 1)
    if SERVER then ply:EmitSound(s, 70, math.random(94, 106), vol, CHAN_AUTO, 0, 0, filtre) else ply:EmitSound(s, 70, math.random(94, 106), vol, CHAN_AUTO) end
end

-- Aucune valeur rendue : les autres scripts branchés sur les pas gardent la main.
hook.Add("PlayerFootstep", "marnal_ruisseau_pas", function(ply, pos, _, _, volume, filtre)
    local h = profondeur(ply:GetPos()); if h then bruit(ply, h, ply:Crouching() and 0.5 or 1, filtre) end
end)
hook.Add("OnPlayerHitGround", "marnal_ruisseau_saut", function(ply, eau, _, vitesse)
    if CLIENT or eau or vitesse < 150 then return end
    local h = profondeur(ply:GetPos()); if h then bruit(ply, h, 1.3) end
end)

