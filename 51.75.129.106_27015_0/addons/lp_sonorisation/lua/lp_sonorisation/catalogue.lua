-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/catalogue.lua
local S = LP_Sono
-- Les chiffres commerciaux sont fictifs. Portées et gains règlent le jeu.
S.Lines = {"compact","club","festival"}
S.Brands = {
    compact={name="Mélio",style="Mobile",rgb={164,223,255},scale=0.82},
    club={name="Noxelle",style="Club",rgb={213,186,255},scale=1},
    festival={name="Orvane",style="Tournée",rgb={255,193,119},scale=1.15}
}
S.Products = {}
local function product(line,kind,ref,style,rating,reach,gain,extra)
    local brand = S.Brands[line]
    local id = kind..(line=="club" and "" or "_"..line)
    local p = {
        id=id,line=line,kind=kind,ref=brand.name.." "..ref,style=style,rating=rating,
        reach=reach,gain=gain,model="models/lp_sonorisation/"..line.."/"..kind..".mdl"
    }
    for k,v in pairs(extra or {}) do p[k]=v end
    S.Products[id]=p
    brand[kind]=p
end

product("compact","desk","Mix 2","Contrôleur mobile","Liaison 1 200 u",1200,1,{radius=800,scene="Club"})
product("club","desk","Duo 4","Régie de club","Liaison 2 400 u",2400,1,{radius=1500,scene="Club"})
product("festival","desk","FOH 8","Console de tournée","Liaison 4 000 u",4000,1,{radius=3200,scene="Festival"})

product("compact","speaker","Go 8","Enceinte sur pied 8″","150 W RMS",850,0.58)
product("club","speaker","Pulse 12","Façade active 12″","600 W RMS",2000,0.84)
product("festival","speaker","Array 210","Line array 2 × 10″","1 600 W RMS",4000,1)
product("compact","sub","Low 10","Caisson compact 10″","250 W RMS",650,0.48)
product("club","sub","Infra 18","Caisson bass-reflex 18″","1 000 W RMS",1550,0.8)
product("festival","sub","Quake 218","Double caisson 18″","3 200 W RMS",3200,1.25)

product("compact","head","Mini 40","Mini lyre","40 W",420,0.55,{width=21})
product("club","head","Spot 180","Lyre spot","180 W",780,0.85,{width=38})
product("festival","head","Beam 480","Lyre longue portée","480 W",1650,1.15,{width=27})
product("compact","wash","Dot 30","PAR compact","30 W",210,0.5)
product("club","wash","Arc 150","PAR RGBW","150 W",380,0.85)
product("festival","wash","Flood 600","Rampe de scène","600 W",690,1.15)
product("compact","laser","Ray 3","Laser 3 faisceaux","3 rayons",550,0.55,{rays=3})
product("club","laser","Prism 7","Laser 7 faisceaux","7 rayons",1050,0.85,{rays=7})
product("festival","laser","Fan 11","Laser 11 faisceaux","11 rayons",1900,1.1,{rays=11})
product("compact","strobe","Blink 60","Mini flash","60 W",260,0.5)
product("club","strobe","Flash 300","Stroboscope LED","300 W",540,0.8)
product("festival","strobe","Storm 1200","Barre stroboscopique","1 200 W",850,1.1)
product("compact","fog","Mist 400","Brume basse compacte","400 W",125,0.5,{watts=400,
    fog={interval=.15,speed=92,width=70,height=18,lifetime=6.4,alpha=123}})
product("club","fog","Haze 1200","Fumée basse dense","1 200 W",205,0.85,{watts=1200,
    fog={interval=.105,speed=134,width=108,height=25,lifetime=8.5,alpha=161}})
product("festival","fog","Jet 2500","Nappe de fumée large","2 500 W",290,1,{watts=2500,
    fog={interval=.08,speed=190,width=140,height=33,lifetime=10.6,alpha=184}})
-- jet : vitesse, taille et quantité des particules par rapport à la gamme Noxelle.
product("compact","confetti","Pop 90","Canon à confettis portable","90 W",150,1,
    {watts=90,jet={speed=.76,size=.8,amount=.65}})
product("club","confetti","Cascade 180","Canon à confettis","180 W",260,1,{watts=180})
product("festival","confetti","Grand Jet 420","Canon à confettis de tournée","420 W",420,1,
    {watts=420,jet={speed=1.35,size=1.15,amount=1.6}})
product("compact","flame","Flare 120","Petit jet de flammes virtuel","120 W",80,1,
    {watts=120,jet={speed=.64,size=.7,amount=.7}})
product("club","flame","Flare 350","Jet de flammes virtuel","350 W",125,1,{watts=350})
product("festival","flame","Flare Duo 700","Double jet de flammes virtuel","700 W",190,1,
    {watts=700,jet={speed=1.5,size=1.2,amount=1.8}})
product("compact","sparks","Éclat 90","Petite fontaine d’étincelles virtuelle","90 W",95,1,
    {watts=90,jet={speed=.78,size=.85,amount=.65}})
product("club","sparks","Étincelle 250","Fontaine d’étincelles virtuelle","250 W",155,1,{watts=250})
product("festival","sparks","Pluie 600","Grande fontaine d’étincelles virtuelle","600 W",240,1,
    {watts=600,jet={speed=1.24,size=1.15,amount=1.6}})

product("compact","bar","Line 6","Barre LED courte","6 segments",135,0.55,{pixels=6,length=22})
product("club","bar","Strip 12","Barre LED RGB","12 segments",225,0.8,{pixels=12,length=42})
product("festival","bar","Wall 24","Rampe LED panoramique","24 segments",340,1,{pixels=24,length=80})

function S.Product(e)
    return S.Products[e.LPProduct or e.LPKind]
end

function S.Description(p)
    local unit = p.kind=="fog" and "Taille du nuage" or "Portée"
    local reach = p.kind=="desk" and "" or "  •  "..unit.." "..p.reach.." u"
    return p.ref.."  /  "..p.style.."  •  "..p.rating..reach
end

function S.AudioGain(e,d,distance)
    local p = S.Product(e)
    local ratio = distance/math.min(d:GetRadius(),p.reach)
    return math.max(0,1-ratio*ratio)^2 * e:GetTrim()/100 * p.gain
end

