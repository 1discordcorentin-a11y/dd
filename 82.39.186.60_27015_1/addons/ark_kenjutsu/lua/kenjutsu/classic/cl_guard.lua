-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_guard.lua
if not CLIENT then return end
local P=ARK_KEN_CLASSIC
hook.Remove("PostDrawTranslucentRenderables","ArkaiaKenClassic_GuardHearts")

-- Jauge de garde du classique, PARTAGEE (retours 5 de Toshi) : ark_toshi dessine
-- sa garde et son endurance avec elle, au meme endroit, a la meme echelle, avec la
-- meme texture et les memes couleurs. Une seule source : aucune copie ailleurs.
--   P.OuvrirJaugeGarde(pos, hauteur, view) : cam.Start3D2D a cote du perso, face camera
--     (pos = GetPos() du joueur, hauteur = OBBMaxs().z) ; refermer par cam.End3D2D().
--   P.DessinerJaugeGarde(fraction, brise[, couleur]) : bande remplie + ellipse ; brise
--     (secondes restantes > 0, ou true) = bande vide.
--   P.Anneau(rInt, rExt, n) / P.RemplirAnneau(anneau, fraction, couleur) : anneau a
--     secteurs precalcules, rempli dans le sens des aiguilles d'une montre depuis midi.
--   P.CouleurGarde(valeur) : rouge, orange, jaune, cyan, bleu (couleur scratch, a
--     utiliser tout de suite).
-- Rien n'est alloue par image : secteurs, couleur, position et angle sont des
-- scratch de ce fichier.

local ellipse=Material("slayn/arkaia/arkaia_ken_classic/guard_ellipse.png","smooth")
local function Anneau(innerRadius,outerRadius,n)
    local sectors={}
    for i=0,n-1 do
        local a,b=math.rad(-90-i*360/n),math.rad(-90-(i+1)*360/n)
        sectors[i+1]={
            {x=math.cos(a)*outerRadius,y=math.sin(a)*outerRadius},
            {x=math.cos(a)*innerRadius,y=math.sin(a)*innerRadius},
            {x=math.cos(b)*innerRadius,y=math.sin(b)*innerRadius},
            {x=math.cos(b)*outerRadius,y=math.sin(b)*outerRadius}}
    end
    return {sectors=sectors,inner=innerRadius,outer=outerRadius,n=n,partial={{},{},{},{}}}
end
P.Anneau=Anneau
local function RemplirAnneau(ring,fraction,color)
    local n=ring.n
    local finish=math.Clamp(fraction,0,1)*n
    if finish<=0 then return end
    surface.SetDrawColor(color)
    local sectors=ring.sectors
    local whole=math.floor(finish)
    for i=1,whole do surface.DrawPoly(sectors[i]) end
    if whole<n and finish>whole then
        local partial,base=ring.partial,sectors[whole+1]
        partial[1].x,partial[1].y=base[1].x,base[1].y
        partial[2].x,partial[2].y=base[2].x,base[2].y
        local a=math.rad(-90-finish*360/n)
        partial[3].x,partial[3].y=math.cos(a)*ring.inner,math.sin(a)*ring.inner
        partial[4].x,partial[4].y=math.cos(a)*ring.outer,math.sin(a)*ring.outer
        surface.DrawPoly(partial)
    end
end
P.RemplirAnneau=RemplirAnneau
-- The empty band in the supplied 189x187 texture lies between radii
-- 72 and 91 pixels. At its displayed size these become 48 and 60.67.
-- 23/11/2026 (fps) : 32 secteurs (96 avant) ; un secteur = un surface.DrawPoly = un appel de dessin en 3D2D
-- (2,3 us chacun au banc). Ecart au cercle vrai : 0,3 unite sur 60, sous l'ellipse dessinee par-dessus.
local band=Anneau(48,60.6667,32)
P.BANDE_GARDE=band

local guardColors={
    {at=0,r=245,g=55,b=65},
    {at=.25,r=255,g=130,b=45},
    {at=.5,r=255,g=211,b=65},
    {at=.75,r=65,g=198,b=230},
    {at=1,r=59,g=117,b=255}
}
local scratchColor=Color(0,0,0,255)
local function guardColor(value)
    value=math.Clamp(value,0,1)
    for i=2,#guardColors do
        local a,b=guardColors[i-1],guardColors[i]
        if value<=b.at then
            local t=(value-a.at)/(b.at-a.at)
            scratchColor.r=math.floor(a.r+(b.r-a.r)*t+.5)
            scratchColor.g=math.floor(a.g+(b.g-a.g)*t+.5)
            scratchColor.b=math.floor(a.b+(b.b-a.b)*t+.5)
            return scratchColor
        end
    end
end
P.CouleurGarde=guardColor

-- couleur (facultative, 22/11) : couleur de la bande a la place de celle de la
-- valeur (ark_toshi : fenetre de la garde parfaite, bande bleue qui se vide).
function P.DessinerJaugeGarde(value,brise,couleur)
    draw.NoTexture()
    local vide=brise==true or (type(brise)=="number" and brise>0)
    local amount=vide and 0 or value
    local color=couleur or guardColor(value)
    -- Only the functional fill and the user's unmodified image.
    RemplirAnneau(band,amount,color)
    surface.SetMaterial(ellipse)
    surface.SetDrawColor(255,255,255,255)
    surface.DrawTexturedRect(-63,-62.3333,126,124.6667)
    draw.NoTexture()
end

-- A cote du perso : p:GetPos() + hauteur x 0,65 en z, 30 u a gauche de la vue ; plan
-- tourne face a la camera (vue tournee de 90 degres autour de sa droite, puis de -90
-- autour de son haut), echelle 0,13. Droite et haut calcules sans Vector neuf (formule
-- de AngleVectors du moteur, dans les scratch axe).
local posJauge,angJauge,axe=Vector(),Angle(),Vector()
local ECHELLE=.13
local function Droite(ang,v)
    local sp,cp=math.sin(math.rad(ang.p)),math.cos(math.rad(ang.p))
    local sy,cy=math.sin(math.rad(ang.y)),math.cos(math.rad(ang.y))
    local sr,cr=math.sin(math.rad(ang.r)),math.cos(math.rad(ang.r))
    v.x,v.y,v.z=-sr*sp*cy+cr*sy,-sr*sp*sy-cr*cy,-sr*cp
    return v
end
local function Haut(ang,v)
    local sp,cp=math.sin(math.rad(ang.p)),math.cos(math.rad(ang.p))
    local sy,cy=math.sin(math.rad(ang.y)),math.cos(math.rad(ang.y))
    local sr,cr=math.sin(math.rad(ang.r)),math.cos(math.rad(ang.r))
    v.x,v.y,v.z=cr*sp*cy+sr*sy,cr*sp*sy-sr*cy,cr*cp
    return v
end
function P.OuvrirJaugeGarde(pos,hauteur,view)
    local d=Droite(view,axe)
    posJauge.x=pos.x+0-d.x*30
    posJauge.y=pos.y+0-d.y*30
    posJauge.z=pos.z+hauteur*.65-d.z*30
    angJauge.p,angJauge.y,angJauge.r=view.p,view.y,view.r
    angJauge:RotateAroundAxis(Droite(angJauge,axe),90);angJauge:RotateAroundAxis(Haut(angJauge,axe),-90)
    cam.Start3D2D(posJauge,angJauge,ECHELLE)
end

-- 22/11/2026 : la jauge de la garde du classique (hook ArkaiaKenClassicGuardGauge,
-- variables ArkClassicGuard*) est retiree avec cette garde. Restent les outils de
-- dessin ci-dessus, partages avec ark_toshi (cercle de la parade parfaite).
hook.Remove("PostDrawTranslucentRenderables","ArkaiaKenClassicGuardGauge")

