-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/frp_toolcontext/config.lua
-- New standalone addon: Tool Gun and C only.
FRPToolContext=FRPToolContext or {}
FRPToolContext.Config={
    Staff={admin=true,superadmin=true,modo=true,moderator=true,moderateur=true,["modérateur"]=true,
        ["modo test"]=true,modotest=true,["modo [test]"]=true,["modo [ test]"]=true,["modo [ test ]"]=true},
    Tools={floridarp_vehiclecolour=true,floridarp_propmaterial=true,floridarp_propremover=true,
        floridarp_securitygate=true,floridarp_garagegate=true},
    ColourProperty="floridarp_contextcolour",
    VehicleProperty="floridarp_windowtint",
    -- true : menu Bodygroups complet sur les vehicules personnels.
    -- false : uniquement les vitres et accessoires identifies.
    AllVehicleBodygroups=true,
    Materials={
        "models/debug/debugwhite","brick/brick_model","models/props_pipes/GutterMetal01a",
        "models/props_pipes/Pipesystem01a_skin3","models/props_wasteland/wood_fence01a",
        "models/props_foliage/tree_deciduous_01a_trunk","models/props_c17/FurnitureFabric003a",
        "models/props_c17/FurnitureMetal001a","models/props_c17/paper01",
        "phoenix_storms/metalset_1-2","phoenix_storms/metalfloor_2-3","phoenix_storms/plastic",
        "phoenix_storms/wood","phoenix_storms/bluemetal","phoenix_storms/gear","phoenix_storms/stripes","hunter/myplastic",
    },
    TintGroups={windowtint=true,windowstint=true,tintedwindow=true,tintedwindows=true,glasstint=true,windshieldtint=true,
        frontwindowtint=true,rearwindowtint=true,sidewindowtint=true,windowtinting=true,vitresteintees=true,teintedesvitres=true},
    GlassGroups={window=true,windows=true,glass=true,windshield=true,frontwindows=true,rearwindows=true,
        sidewindows=true,frontglass=true,rearglass=true,sideglass=true,vitres=true},
    Accessories={
        spoiler="Becquet",rearspoiler="Becquet arriere",wing="Aileron",rearwing="Aileron arriere",
        roofrack="Galerie de toit",roofracks="Galerie de toit",roofbar="Barres de toit",roofbars="Barres de toit",
        roofbox="Coffre de toit",luggagerack="Porte-bagages",antenna="Antenne",aerial="Antenne",
        towbar="Attelage",towball="Attelage",trailerhitch="Attelage",hitch="Attelage",bullbar="Pare-buffle",
        runningboard="Marchepied",runningboards="Marchepieds",sidestep="Marchepied",sidesteps="Marchepieds",
        mudflap="Bavette",mudflaps="Bavettes",windowvisor="Deflecteur",windowvisors="Deflecteurs",
        winddeflector="Deflecteur",frontlip="Lame avant",rearlip="Lame arriere",splitter="Splitter",
        frontsplitter="Splitter avant",sideskirt="Bas de caisse additionnel",sideskirts="Bas de caisse additionnels",
        diffuser="Diffuseur",reardiffuser="Diffuseur arriere",exhausttips="Embouts d'echappement",
    },
    ExtraGroups={accessory=true,accessories=true,extras=true,cosmeticextras=true},
    Gates={
        Normal={Limit=10,MinWidth=28,MaxWidth=90,MinHeight=65,MaxHeight=150,MaxDepth=24,Range=250,FloorRange=60,Lateral=12,Height=24},
        Garage={Limit=3,MinWidth=91,MaxWidth=512,MinHeight=65,MaxHeight=320,MaxDepth=64,Range=350,FloorRange=100,Lateral=24,Height=32},
        DoorClasses={prop_door_rotating=true,func_door=true,func_door_rotating=true},
        Offset=9,UseDistance=100,UseCooldown=0.5,PickTime=20,PickUnlock=25,RamHits=3,RamCooldown=1.25,RequireWarrant=true,
        Police={policemunicipale=true,policenationale=true,police=true,bst=true,crs=true,bac=true,bri=true,
            commissaire=true,responsablegeneral=true,sousresponsable=true,eris=true},
        Lockpick={lockpick=true},Ram={door_ram=true},
    },
}

