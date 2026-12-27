-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_b305640e6058.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_de.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "de" then
	zgo2.language[ "Close" ] = "Schließen"
	zgo2.language[ "Back" ] = "Zurück"
	zgo2.language[ "Delete" ] = "Löschen"
	zgo2.language[ "Save" ] = "Speichern"
	zgo2.language[ "Edit" ] = "Bearbeiten"
	zgo2.language[ "confirm_delete" ] = "Löschen?"
	zgo2.language[ "confirm_duplicate" ] = "Duplizieren?"
	zgo2.language[ "Duplicate" ] = "Duplizieren"
	zgo2.language[ "ClipboardTooltip" ] = "In die Zwischenablage kopieren"
	zgo2.language[ "Create" ] = "Erstellen"
	zgo2.language[ "Randomize" ] = "Randomisieren"
	zgo2.language[ "Randomize Style" ] = "Stil randomisieren"
	zgo2.language[ "Randomizing" ] = "Randomisierung......"
	zgo2.language[ "Price" ] = "Preis"
	zgo2.language[ "Capacity" ] = "Kapazität"
	zgo2.language[ "Name" ] = "Name"
	zgo2.language[ "Rank Restriction" ] = "Rangbeschränkung"
	zgo2.language[ "Job Restriction" ] = "Jobbeschränkung"
	zgo2.language[ "Basic" ] = "Basis"
	zgo2.language[ "Main" ] = "Haupt"
	zgo2.language[ "Mesh" ] = "Geflecht"
	zgo2.language[ "Color" ] = "Farbe"
	zgo2.language[ "Image" ] = "Bild"
	zgo2.language[ "Shine" ] = "Schimmer"
	zgo2.language[ "Exponent" ] = "Exponent"
	zgo2.language[ "Boost" ] = "Schub"
	zgo2.language[ "Tint" ] = "Farbton"
	zgo2.language[ "Fresnel" ] = "Fresnel"
	zgo2.language[ "PositionX" ] = "PositionX"
	zgo2.language[ "PositionY" ] = "PositionY"
	zgo2.language[ "Scale" ] = "Maßstab"
	zgo2.language[ "Color01" ] = "Farbe01"
	zgo2.language[ "Color02" ] = "Farbe02"
	zgo2.language[ "Stat Editor" ] = "Stat-Editor"
	zgo2.language[ "Seed Editor" ] = "Saatgut-Editor"
	zgo2.language[ "Effect Editor" ] = "Effekt-Editor"
	zgo2.language[ "Width" ] = "Breite"
	zgo2.language[ "Height" ] = "Höhe"
	zgo2.language[ "Style - Stem" ] = "Stil - Stem"
	zgo2.language[ "Style - Leaf01" ] = "Stil - Blatt01"
	zgo2.language[ "Style - Leaf02" ] = "Stil - Blatt02"
	zgo2.language[ "Style - Bud" ] = "Stil - Knospe"
	zgo2.language[ "Style - Hair" ] = "Stil - Haar"
	zgo2.language[ "Title" ] = "Titel"
	zgo2.language[ "Display" ] = "Anzeigen"
	zgo2.language[ "Imgur" ] = "Imgur"
	zgo2.language[ "ImgurID" ] = "ImgurID"
	zgo2.language[ "Texture" ] = "Textur"
	zgo2.language[ "Alpha" ] = "Alpha"
	zgo2.language[ "Spin - Speed" ] = "Dreh - Geschwindigkeit"
	zgo2.language[ "Spin - Step" ] = "Dreh - Schritt"
	zgo2.language[ "Blink - Interval" ] = "Blink - Intervall"
	zgo2.language[ "Blink - Min" ] = "Blinzeln - Min"
	zgo2.language[ "Blink - Max" ] = "Blinzeln - Max"
	zgo2.language[ "Bounce - Interval" ] = "Prellen - Intervall"
	zgo2.language[ "Bounce - Min" ] = "Prellen - Min"
	zgo2.language[ "Bounce - Max" ] = "Prellen - Max"
	zgo2.language[ "Warp (Normalmap Refraction)" ] = "Warp (Normalmap-Refraktion)"
	zgo2.language[ "Refraction" ] = "Refraktion"
	zgo2.language[ "Blur" ] = "Blur"
	zgo2.language[ "Bloom" ] = "Bloom"
	zgo2.language[ "Darken" ] = "Abdunkeln"
	zgo2.language[ "Multiply" ] = "Multiplizieren"
	zgo2.language[ "SizeX" ] = "GrößeX"
	zgo2.language[ "SizeY" ] = "GrößeY"
	zgo2.language[ "Passes" ] = "Durchgänge"
	zgo2.language[ "ColorMultiply" ] = "Farbe Multiplizieren"
	zgo2.language[ "Ranks" ] = "Ränge"
	zgo2.language[ "Jobs" ] = "Jobs"
	zgo2.language[ "Add Item" ] = "Gegenstand hinzufügen"
	zgo2.language[ "Motion Blur" ] = "Motion Blur"
	zgo2.language[ "AddAlpha" ] = "Alpha hinzufügen"
	zgo2.language[ "DrawAlpha" ] = "Alpha zeichnen"
	zgo2.language[ "Delay" ] = "Verzögerung"
	zgo2.language[ "Music File" ] = "Musikdatei"
	zgo2.language[ "Music Libary" ] = "Musikbibliothek"
	zgo2.language[ "Invalid File" ] = "Ungültige Datei!"
	zgo2.language[ "Play" ] = "Abspielen"
	zgo2.language[ "Stop" ] = "Anhalten"
	zgo2.language[ "BlendMode" ] = "BlendMode"
	zgo2.language[ "ClipboardNotify" ] = "Daten in die Zwischenablage kopiert!"
	zgo2.language[ "Yes" ] = "Ja"
	zgo2.language[ "No" ] = "Nein"
	zgo2.language[ "Cached Images" ] = "Zwischengespeicherte Bilder"
	zgo2.language[ "Loading" ] = "Laden"
	zgo2.language[ "Audio" ] = "Audio"
	zgo2.language[ "Bong Selection" ] = "Bong-Auswahl"
	zgo2.language[ "Bong Editor" ] = "Bong-Editor"
	zgo2.language[ "Missing Weed" ] = "Gras Fehlt!"
	zgo2.language[ "Missing Jar" ] = "Fehlender Krug!"
	zgo2.language[ "WrongWeedTypeJar" ] = "Falscher Gras-Typ im Krug!"
	zgo2.language[ "WrongJob" ] = "Du hast nicht den richtigen Job dafür!"
	zgo2.language[ "WrongRank" ] = "Du hast nicht den richtigen Rang dafür!"
	zgo2.language[ "StartPoint" ] = "Startpunkt setzen"
	zgo2.language[ "EndPoint" ] = "Endpunkt setzen"
	zgo2.language[ "Cancel" ] = "Abbrechen"
	zgo2.language[ "Confirm" ] = "Bestätigen"
	zgo2.language[ "Connect" ] = "Verbinden"
	zgo2.language[ "Disconnect" ] = "Trennen"
	zgo2.language[ "Light Color" ] = "Lichtfarbe"
	zgo2.language[ "Logbook" ] = "Logbuch"
	zgo2.language[ "Logbook_share_tooltip" ] = "Logbuch mit einem anderen Spieler teilen. (Seine / Ihre Logdaten werden zu deinem Logbuch hinzugefügt)"
	zgo2.language[ "Logbook_reset_tooltip" ] = "Setzt deine Logbuchdaten zurück."
	zgo2.language[ "Share" ] = "Teilen"
	zgo2.language[ "Amount" ] = "Betrag"
	zgo2.language[ "Expenses" ] = "Ausgaben"
	zgo2.language[ "Earnings" ] = "Einkommen"
	zgo2.language[ "Shipping Cost" ] = "Lieferkosten"
	zgo2.language[ "Dryline Rope" ] = "Trockenseil"
	zgo2.language[ "Choose Mule" ] = "Maultier wählen"
	zgo2.language[ "Speed" ] = "Geschwindigkeit"
	zgo2.language[ "Spillage" ] = "Verlust"
	zgo2.language[ "Choose" ] = "Wählen"
	zgo2.language[ "NotEnoughMoney" ] = "Du hast nicht genug Geld!"
	zgo2.language[ "Export" ] = "Exportieren"
	zgo2.language[ "Export_tooltip" ] = "Exportieren das Unkraut zu einem anderen Marktplatz mit Verwendung eines Maultiers."
	zgo2.language[ "Select Destination" ] = "Ziel wählen"
	zgo2.language[ "Start" ] = "Start"
	zgo2.language[ "km" ] = "km"
	zgo2.language[ "Contracts" ] = "Verträge"
	zgo2.language[ "Fee" ] = "Gebühr"
	zgo2.language[ "transfer_limit" ] = "Überweisungslimit erreicht!"
	zgo2.language[ "no_selection" ] = "Nichts ausgewählt!"
	zgo2.language[ "invalid_cargo_destination" ] = "Deine Fracht ist bereits hier!"
	zgo2.language[ "cargo_export_tooltip" ] = "Exportiere die ausgewählte Fracht zu einem anderen Marktplatz."
	zgo2.language[ "cargo_sell_tooltip" ] = "Verkaufe die ausgewählte Fracht auf dem aktuellen Marktplatz."
	zgo2.language[ "Sell" ] = "Verkaufen"
	zgo2.language[ "NoCargo" ] = "[ Keine Fracht ]"
	zgo2.language[ "Select Amount" ] = "Betrag wählen"
	zgo2.language[ "California" ] = "Kalifornien"
	zgo2.language[ "Jamaica" ] = "Jamaika"
	zgo2.language[ "Amsterdam" ] = "Amsterdam"
	zgo2.language[ "Tokyo" ] = "Tokyo"
	zgo2.language[ "Sydney" ] = "Sydney"
	zgo2.language[ "Taiwan" ] = "Taiwan"
	zgo2.language[ "Tansania" ] = "Tansania"
	zgo2.language[ "Chile" ] = "Chile"
	zgo2.language[ "Paris" ] = "Paris"
	zgo2.language[ "Kiev" ] = "Kiev"
	zgo2.language[ "Moscow" ] = "Moskau"
	zgo2.language[ "New York" ] = "New York"
	zgo2.language[ "Beijing" ] = "Beijing"
	zgo2.language[ "Grow Time" ] = "Wachstumszeit"
	zgo2.language[ "Harvest Amount" ] = "Erntemenge"
	zgo2.language[ "Speed Boost" ] = "Geschwindigkeitsschub"
	zgo2.language[ "Harvest Boost" ] = "Ernteschub"
	zgo2.language[ "Capacity" ] = "Kapazität"
	zgo2.language[ "RefillRate" ] = "Nachfüllrate"
	zgo2.language[ "Fuel Capacity" ] = "Treibstoffkapazität"
	zgo2.language[ "PowerRate" ] = "Energierate"
	zgo2.language[ "Purchase" ] = "Kaufen"
	zgo2.language[ "PotsToRackRequierment" ] = "Töpfe müssen auf ein Gestell oder in ein Zelt gestellt werden!"
	zgo2.language[ "LampsToTentRequierment" ] = "Diese Lampe kann nur in ein Zelt gestellt werden!"
	zgo2.language[ "MotorToClipper" ] = "Diese Lampe kann nur in den Unkrautstecher eingebaut werden!"
	zgo2.language[ "BulbToSodiumLamp" ] = "Diese Lampe kann nur in Natriumlampen eingebaut werden!"
	zgo2.language[ "BatteryToMachine" ] = "Dies kann nur in Lampen oder dem Unkrautstecher installiert werden!"
	zgo2.language[ "ClipperNeedsMotor" ] = "Du brauchst erst ein Motor-Upgrade!"
	zgo2.language[ "Weed Dealer" ] = "Gras händler"
	zgo2.language[ "Export Manager" ] = "Export Manager"
	zgo2.language[ "Cargo Info" ] = "Fracht Info"
	zgo2.language[ "Cargo Info Tooltip" ] = "Zeigt an, welche Ladung du hier verkaufen darfst."
	zgo2.language[ "Request Pickup" ] = "Abholung anfordern"
	zgo2.language[ "Request Pickup Tooltip" ] = "Schicken deine Waren an den globalen Marktplatz."
	zgo2.language[ "Marketplace" ] = "Marktplatz"
	zgo2.language[ "Marketplace Tooltip" ] = "Öffnen den Marktplatzkarte"
	zgo2.language[ "Buy Bongs" ] = "Bongs kaufen"
	zgo2.language[ "Buy Bongs Tooltip" ] = "Öffnet den Bong-Shop"
	zgo2.language[ "Quick Sell" ] = "Schnellverkauf"
	zgo2.language[ "Quick Sell Tooltip" ] = "Verkaufe kleine Gras Mengen direkt "
	zgo2.language[ "Bongs" ] = "Bongs"
	zgo2.language[ "Quick Sell Cooldown" ] = "Ich kann jetzt nicht, komm später wieder!"
	zgo2.language[ "NoCargoToSell" ] = "[ Keine Ladung zu verkaufen ]"
	zgo2.language[ "Quick Sell Failed" ] = "Komm wieder, wenn du etwas für mich hast!"
	zgo2.language[ "RequestPickup_failed" ] = "Ich habe zur Zeit keinen freien Übergabepunkt, komm später wieder!"
	zgo2.language[ "RequestPickup_failed02" ] = "Ich habe dir bereits einen Übergabepunkt zugewiesen!"
	zgo2.language[ "RequestPickup_accepted" ] = "Liefere deine Ware an der markierten Stelle ab, damit meine Maultiere sie abholen können!"
	zgo2.language[ "RequestPickup_completed" ] = "Deine Ware wurde erfolgreich an $Location gebracht"
	zgo2.language[ "Drop" ] = "Ablegen"
	zgo2.language[ "Packer_NeedMoreWeed" ] = "Mehr Gras benötigt!"
	zgo2.language[ "Plant Selection" ] = "Pflanzenauswahl"
	zgo2.language[ "Plant Editor" ] = "Pflanzen-Editor"
	zgo2.language[ "MoneyPer" ] = "Geld pro $Unit :"
	zgo2.language[ "Grow Stats" ] = "Wachstumsstatistiken"
	zgo2.language[ "Water" ] = "Wasser"
	zgo2.language[ "RequiereLightcolor" ] = "Requiere Lichtfarbe"
	zgo2.language[ "Lightcolor" ] = "Lichtfarbe"
	zgo2.language[ "Weed Stats" ] = "Gras-Statistik"
	zgo2.language[ "THC" ] = "THC"
	zgo2.language[ "Gradient" ] = "Farbverlauf"
	zgo2.language[ "Dots" ] = "Punkte"
	zgo2.language[ "ZickZack" ] = "ZickZack"
	zgo2.language[ "Sphere" ] = "Kugel"
	zgo2.language[ "Polygon" ] = "Polygon"
	zgo2.language[ "Pyramid" ] = "Pyramide"
	zgo2.language[ "Star" ] = "Stern"
	zgo2.language[ "Stripes" ] = "Streifen"
	zgo2.language[ "Weave" ] = "Geflecht"
	zgo2.language[ "Pot Selection" ] = "Topfauswahl"
	zgo2.language[ "Pot Editor" ] = "Topf-Editor"
	zgo2.language[ "Grow Boost" ] = "Wachstumsschub"
	zgo2.language[ "Hose Connection" ] = "Ernteschub"
	zgo2.language[ "Harvest Ready" ] = "Erntebereit"
	zgo2.language[ "Missing Light!" ] = "Fehlendes Licht!"
	zgo2.language[ "Wrong Color!" ] = "Falsche Farbe!"
	zgo2.language[ "Overheat!" ] = "Überhitzen!"
	zgo2.language[ "Is cramped!" ] = "Zu wenig Platz!"
	zgo2.language[ "Missing Water!" ] = "Wasser Fehlt!"
	zgo2.language[ "ConnectionLimitReached" ] = "Verbindungslimit erreicht!"
	zgo2.language[ "Plant" ] = "Pflanze"
	zgo2.language[ "PotMissingRack" ] = "Töpfe müssen erst auf ein Gestell oder in ein Zelt gestellt werden!"
	zgo2.language[ "Seeds" ] = "Saatgut"
	zgo2.language[ "Soil" ] = "Boden"
	zgo2.language[ "Jar Crate" ] = "Krugkiste"
	zgo2.language[ "Drying Line" ] = "Trocknungslinie"
	zgo2.language[ "Weed Clipper" ] = "Gras Schneider"
	zgo2.language[ "Weed Clipper - Motor" ] = "Gras Stecher - Motor"
	zgo2.language[ "Weed Packer" ] = "Gras Stampfer"
	zgo2.language[ "Palette" ] = "Palette"
	zgo2.language[ "Jar" ] = "Krug"
	zgo2.language[ "Transport Crate" ] = "Transportkiste"
	zgo2.language[ "Log Book" ] = "Logbuch"
	zgo2.language[ "Water Pump" ] = "Wasserpumpe"
	zgo2.language[ "Battery" ] = "Batterie"
	zgo2.language[ "Fuel" ] = "Treibstoff"
	zgo2.language[ "Sodium Bulb" ] = "Natriumbirne"
	zgo2.language[ "No free socket found!" ] = "Keine freie Steckdose gefunden!"
	zgo2.language[ "Place" ] = "Platzieren"
	zgo2.language[ "Generator - Small" ] = "Generator - Klein"
	zgo2.language[ "Generator - Large" ] = "Generator - Groß"
	zgo2.language[ "Sodium - Small" ] = "Natrium - Klein"
	zgo2.language[ "Sodium - Medium" ] = "Natrium - Mittel"
	zgo2.language[ "Sodium - Big" ] = "Natrium - Groß"
	zgo2.language[ "LED - Small" ] = "LED - Klein"
	zgo2.language[ "LED - Medium" ] = "LED - Mittel"
	zgo2.language[ "LED - Big" ] = "LED - Groß"
	zgo2.language[ "Tent - Sodium" ] = "Zelt - Natrium"
	zgo2.language[ "Tent - LED" ] = "Zelt - LED"
	zgo2.language[ "Rack" ] = "Gestell"
	zgo2.language[ "Tent - Small" ] = "Zelt - Klein"
	zgo2.language[ "Tent - Big" ] = "Zelt - Groß"
	zgo2.language[ "Watertank - Small" ] = "Wassertank - Klein"
	zgo2.language[ "Watertank - Big" ] = "Wassertank - Groß"

	-- 1.0.1
	zgo2.language[ "DryFirst" ] = "Das ganja muss zuerst getrocknet werden!"

	-- 1.1.0
	zgo2.language[ "Remove" ] = "Remove"
	zgo2.language[ "DoobyTable" ] = "DoobyTable"

	-- 1.2.0
	zgo2.language["Spawnlimit"] = "Spawnlimit reached!"
	zgo2.language["DisplaySplicedPlantConfigs"] = "Display spliced plant configs"
	zgo2.language["Created by"] = "Created by"
	zgo2.language["InvalidPlantData"] = "This weed data does not exist anymore."
	zgo2.language["SplicerNotEnoughData"] = "Not enough weed data!"
	zgo2.language["InvalidName"] = "Invalid name!"
	zgo2.language["NameToShort"] = "Name to short!"
	zgo2.language["NameToLong"] = "Name to long!"
	zgo2.language["EnterPlantName"] = "Enter plant name"
	zgo2.language["Splice"] = "Splice"
	zgo2.language["Splicer"] = "Splicer"
	zgo2.language["Splicing"] = "Splicing"
	zgo2.language["ToomanyPlants"] = "Too many different plants exist at the moment!"
	zgo2.language["Tryagainlater"] = "Try again later."

	-- 1.2.1
	zgo2.language["Cooldown"] = "Cooldown"
	zgo2.language["Chooseposition"] = "Choose position"

	-- 1.3.0
	zgo2.language["Mixer"] = "Mixer"
	zgo2.language["Oven"] = "Oven"

	-- 1.3.7
	zgo2.language[ "Randomize Color" ] = "Randomize Color"

	-- 1.4.0
	zgo2.language[ "Backpack" ] = "Backpack"
	zgo2.language[ "Deletion" ] = "Deletion"
	zgo2.language[ "SeedLibary" ] = "SeedLibary"
	zgo2.language["seedlibary_reset_tooltip"] = "Manually resets the inactivity timer for all your spliced weed seeds which are stored in here."

	-- 1.4.1
	zgo2.language[ "Backpack_pickup_blocked" ] = "This entity class is being blocked!"
	zgo2.language[ "Backpack_pickup_notowner" ] = "You dont own this!"
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_en.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "en" then
	zgo2.language[ "Close" ] = "Close"
	zgo2.language[ "Back" ] = "Back"
	zgo2.language[ "Delete" ] = "Delete"
	zgo2.language[ "Save" ] = "Save"
	zgo2.language[ "Edit" ] = "Edit"
	zgo2.language[ "confirm_delete" ] = "Delete?"
	zgo2.language[ "confirm_duplicate" ] = "Duplicate?"
	zgo2.language[ "Duplicate" ] = "Duplicate"
	zgo2.language[ "ClipboardTooltip" ] = "Copy to clipboard"
	zgo2.language[ "Create" ] = "Create"
	zgo2.language[ "Randomize" ] = "Randomize"
	zgo2.language[ "Randomize Style" ] = "Randomize Style"
	zgo2.language[ "Randomizing" ] = "Randomizing..."
	zgo2.language[ "Price" ] = "Price"
	zgo2.language[ "Capacity" ] = "Capacity"
	zgo2.language[ "Name" ] = "Name"
	zgo2.language[ "Rank Restriction" ] = "Rank Restriction"
	zgo2.language[ "Job Restriction" ] = "Job Restriction"
	zgo2.language[ "Basic" ] = "Basic"
	zgo2.language[ "Main" ] = "Main"
	zgo2.language[ "Mesh" ] = "Mesh"
	zgo2.language[ "Color" ] = "Color"
	zgo2.language[ "Image" ] = "Image"
	zgo2.language[ "Shine" ] = "Shine"
	zgo2.language[ "Exponent" ] = "Exponent"
	zgo2.language[ "Boost" ] = "Boost"
	zgo2.language[ "Tint" ] = "Tint"
	zgo2.language[ "Fresnel" ] = "Fresnel"
	zgo2.language[ "PositionX" ] = "PositionX"
	zgo2.language[ "PositionY" ] = "PositionY"
	zgo2.language[ "Scale" ] = "Scale"
	zgo2.language[ "Color01" ] = "Color01"
	zgo2.language[ "Color02" ] = "Color02"
	zgo2.language[ "Stat Editor" ] = "Stat Editor"
	zgo2.language[ "Seed Editor" ] = "Seed Editor"
	zgo2.language[ "Effect Editor" ] = "Effect Editor"
	zgo2.language[ "Width" ] = "Width"
	zgo2.language[ "Height" ] = "Height"
	zgo2.language[ "Style - Stem" ] = "Style - Stem"
	zgo2.language[ "Style - Leaf01" ] = "Style - Leaf01"
	zgo2.language[ "Style - Leaf02" ] = "Style - Leaf02"
	zgo2.language[ "Style - Bud" ] = "Style - Bud"
	zgo2.language[ "Style - Hair" ] = "Style - Hair"
	zgo2.language[ "Title" ] = "Title"
	zgo2.language[ "Display" ] = "Display"
	zgo2.language[ "Imgur" ] = "Imgur"
	zgo2.language[ "ImgurID" ] = "ImgurID"
	zgo2.language[ "Texture" ] = "Texture"
	zgo2.language[ "Alpha" ] = "Alpha"
	zgo2.language[ "Spin - Speed" ] = "Spin - Speed"
	zgo2.language[ "Spin - Step" ] = "Spin - Step"
	zgo2.language[ "Blink - Interval" ] = "Blink - Interval"
	zgo2.language[ "Blink - Min" ] = "Blink - Min"
	zgo2.language[ "Blink - Max" ] = "Blink - Max"
	zgo2.language[ "Bounce - Interval" ] = "Bounce - Interval"
	zgo2.language[ "Bounce - Min" ] = "Bounce - Min"
	zgo2.language[ "Bounce - Max" ] = "Bounce - Max"
	zgo2.language[ "Warp (Normalmap Refraction)" ] = "Warp (Normalmap Refraction)"
	zgo2.language[ "Refraction" ] = "Refraction"
	zgo2.language[ "Blur" ] = "Blur"
	zgo2.language[ "Bloom" ] = "Bloom"
	zgo2.language[ "Darken" ] = "Darken"
	zgo2.language[ "Multiply" ] = "Multiply"
	zgo2.language[ "SizeX" ] = "SizeX"
	zgo2.language[ "SizeY" ] = "SizeY"
	zgo2.language[ "Passes" ] = "Passes"
	zgo2.language[ "ColorMultiply" ] = "Color Multiply"
	zgo2.language[ "Ranks" ] = "Ranks"
	zgo2.language[ "Jobs" ] = "Jobs"
	zgo2.language[ "Add Item" ] = "Add Item"
	zgo2.language[ "Motion Blur" ] = "Motion Blur"
	zgo2.language[ "AddAlpha" ] = "AddAlpha"
	zgo2.language[ "DrawAlpha" ] = "DrawAlpha"
	zgo2.language[ "Delay" ] = "Delay"
	zgo2.language[ "Music File" ] = "Music File"
	zgo2.language[ "Music Libary" ] = "Music Libary"
	zgo2.language[ "Invalid File" ] = "Invalid File!"
	zgo2.language[ "Play" ] = "Play"
	zgo2.language[ "Stop" ] = "Stop"
	zgo2.language[ "BlendMode" ] = "BlendMode"
	zgo2.language[ "ClipboardNotify" ] = "Data copied to clipboard!"
	zgo2.language[ "Yes" ] = "Yes"
	zgo2.language[ "No" ] = "No"
	zgo2.language[ "Cached Images" ] = "Cached Images"
	zgo2.language[ "Loading" ] = "Loading"
	zgo2.language[ "Audio" ] = "Audio"
	zgo2.language[ "Bong Selection" ] = "Bong Selection"
	zgo2.language[ "Bong Editor" ] = "Bong Editor"
	zgo2.language[ "Missing Weed" ] = "Missing Weed!"
	zgo2.language[ "Missing Jar" ] = "Missing Jar!"
	zgo2.language[ "WrongWeedTypeJar" ] = "Wrong weed type in jar!"
	zgo2.language[ "WrongJob" ] = "You dont have the correct job for this!"
	zgo2.language[ "WrongRank" ] = "You dont have the correct rank for this!"
	zgo2.language[ "StartPoint" ] = "Set StartPoint"
	zgo2.language[ "EndPoint" ] = "Set EndPoint"
	zgo2.language[ "Cancel" ] = "Cancel"
	zgo2.language[ "Confirm" ] = "Confirm"
	zgo2.language[ "Connect" ] = "Connect"
	zgo2.language[ "Disconnect" ] = "Disconnect"
	zgo2.language[ "Light Color" ] = "Light Color"
	zgo2.language[ "Logbook" ] = "Logbook"
	zgo2.language[ "Logbook_share_tooltip" ] = "Share Logbook with another player. (His / Her log data will be added to your Logbook)"
	zgo2.language[ "Logbook_reset_tooltip" ] = "Resets your logged data."
	zgo2.language[ "Share" ] = "Share"
	zgo2.language[ "Amount" ] = "Amount"
	zgo2.language[ "Expenses" ] = "Expenses"
	zgo2.language[ "Earnings" ] = "Earnings"
	zgo2.language[ "Shipping Cost" ] = "Shipping Cost"
	zgo2.language[ "Dryline Rope" ] = "Dryline Rope"
	zgo2.language[ "Choose Mule" ] = "Choose Mule"
	zgo2.language[ "Speed" ] = "Speed"
	zgo2.language[ "Spillage" ] = "Spillage"
	zgo2.language[ "Choose" ] = "Choose"
	zgo2.language[ "NotEnoughMoney" ] = "You dont have enough money!"
	zgo2.language[ "Export" ] = "Export"
	zgo2.language[ "Export_tooltip" ] = "Export the weed to a different marketplace using the selected mule."
	zgo2.language[ "Select Destination" ] = "Select Destination"
	zgo2.language[ "Start" ] = "Start"
	zgo2.language[ "km" ] = "km"
	zgo2.language[ "Contracts" ] = "Contracts"
	zgo2.language[ "Fee" ] = "Fee"
	zgo2.language[ "transfer_limit" ] = "Transfer limit reached!"
	zgo2.language[ "no_selection" ] = "Nothing selected!"
	zgo2.language[ "invalid_cargo_destination" ] = "Your cargo is already here!"
	zgo2.language[ "cargo_export_tooltip" ] = "Export the selected cargo to a different marketplace."
	zgo2.language[ "cargo_sell_tooltip" ] = "Sell the selected cargo at the current marketplace."
	zgo2.language[ "Sell" ] = "Sell"
	zgo2.language[ "NoCargo" ] = "[ No Cargo ]"
	zgo2.language[ "Select Amount" ] = "Select Amount"
	zgo2.language[ "California" ] = "California"
	zgo2.language[ "Jamaica" ] = "Jamaica"
	zgo2.language[ "Amsterdam" ] = "Amsterdam"
	zgo2.language[ "Tokyo" ] = "Tokyo"
	zgo2.language[ "Sydney" ] = "Sydney"
	zgo2.language[ "Taiwan" ] = "Taiwan"
	zgo2.language[ "Tansania" ] = "Tansania"
	zgo2.language[ "Chile" ] = "Chile"
	zgo2.language[ "Paris" ] = "Paris"
	zgo2.language[ "Kiev" ] = "Kiev"
	zgo2.language[ "Moscow" ] = "Moscow"
	zgo2.language[ "New York" ] = "New York"
	zgo2.language[ "Beijing" ] = "Beijing"
	zgo2.language[ "Grow Time" ] = "Grow Time"
	zgo2.language[ "Harvest Amount" ] = "Harvest Amount"
	zgo2.language[ "Speed Boost" ] = "Speed Boost"
	zgo2.language[ "Harvest Boost" ] = "Harvest Boost"
	zgo2.language[ "Capacity" ] = "Capacity"
	zgo2.language[ "RefillRate" ] = "RefillRate"
	zgo2.language[ "Fuel Capacity" ] = "Fuel Capacity"
	zgo2.language[ "PowerRate" ] = "PowerRate"
	zgo2.language[ "Purchase" ] = "Purchase"
	zgo2.language[ "PotsToRackRequierment" ] = "Pots needs to be placed on a rack or in a tent!"
	zgo2.language[ "LampsToTentRequierment" ] = "This lamp can only be placed in a tent!"
	zgo2.language[ "MotorToClipper" ] = "This can only be installed in the weed clipper!"
	zgo2.language[ "BulbToSodiumLamp" ] = "This can only be installed in sodium lamps!"
	zgo2.language[ "BatteryToMachine" ] = "This can only be installed on lamps or the weedclipper!"
	zgo2.language[ "ClipperNeedsMotor" ] = "A motor upgrade is requiered first!"
	zgo2.language[ "Weed Dealer" ] = "Weed Dealer"
	zgo2.language[ "Export Manager" ] = "Export Manager"
	zgo2.language[ "Cargo Info" ] = "Cargo Info"
	zgo2.language[ "Cargo Info Tooltip" ] = "Shows what cargo you are allowed to sell here."
	zgo2.language[ "Request Pickup" ] = "Request Pickup"
	zgo2.language[ "Request Pickup Tooltip" ] = "Send your goods to the global marketplace."
	zgo2.language[ "Marketplace" ] = "Marketplace"
	zgo2.language[ "Marketplace Tooltip" ] = "Open the Marketplace map"
	zgo2.language[ "Buy Bongs" ] = "Buy Bongs"
	zgo2.language[ "Buy Bongs Tooltip" ] = "Opens the bong shop"
	zgo2.language[ "Quick Sell" ] = "Quick Sell"
	zgo2.language[ "Quick Sell Tooltip" ] = "Sell small amounts of weed directly."
	zgo2.language[ "Bongs" ] = "Bongs"
	zgo2.language[ "Quick Sell Cooldown" ] = "I cant right now, come back later!"
	zgo2.language[ "NoCargoToSell" ] = "[ No Cargo to sell ]"
	zgo2.language[ "Quick Sell Failed" ] = "Come back when you got something for me!"
	zgo2.language[ "RequestPickup_failed" ] = "I dont have any free drop point currently, Come back later!"
	zgo2.language[ "RequestPickup_failed02" ] = "I already assigned you a drop point!"
	zgo2.language[ "RequestPickup_accepted" ] = "Deliver your goods at the marked location so my mules can pick it up!"
	zgo2.language[ "RequestPickup_completed" ] = "Your goods got successfully moved to $Location"
	zgo2.language[ "Drop" ] = "Drop"
	zgo2.language[ "Packer_NeedMoreWeed" ] = "More weed requiered!"
	zgo2.language[ "Plant Selection" ] = "Plant Selection"
	zgo2.language[ "Plant Editor" ] = "Plant Editor"
	zgo2.language[ "MoneyPer" ] = "Money per $Unit :"
	zgo2.language[ "Grow Stats" ] = "Grow Stats"
	zgo2.language[ "Water" ] = "Water"
	zgo2.language[ "RequiereLightcolor" ] = "Requiere Lightcolor"
	zgo2.language[ "Lightcolor" ] = "Lightcolor"
	zgo2.language[ "Weed Stats" ] = "Weed Stats"
	zgo2.language[ "THC" ] = "THC"
	zgo2.language[ "Gradient" ] = "Gradient"
	zgo2.language[ "Dots" ] = "Dots"
	zgo2.language[ "ZickZack" ] = "ZickZack"
	zgo2.language[ "Sphere" ] = "Sphere"
	zgo2.language[ "Polygon" ] = "Polygon"
	zgo2.language[ "Pyramid" ] = "Pyramid"
	zgo2.language[ "Star" ] = "Star"
	zgo2.language[ "Stripes" ] = "Stripes"
	zgo2.language[ "Weave" ] = "Weave"
	zgo2.language[ "Pot Selection" ] = "Pot Selection"
	zgo2.language[ "Pot Editor" ] = "Pot Editor"
	zgo2.language[ "Grow Boost" ] = "Grow Boost"
	zgo2.language[ "Hose Connection" ] = "Hose Connection"
	zgo2.language[ "Harvest Ready" ] = "Harvest Ready"
	zgo2.language[ "Missing Light!" ] = "Missing Light!"
	zgo2.language[ "Wrong Color!" ] = "Wrong Color!"
	zgo2.language[ "Overheat!" ] = "Overheat!"
	zgo2.language[ "Is cramped!" ] = "Is cramped!"
	zgo2.language[ "Missing Water!" ] = "Missing Water!"
	zgo2.language[ "ConnectionLimitReached" ] = "Connection limit reached!"
	zgo2.language[ "Plant" ] = "Plant"
	zgo2.language[ "PotMissingRack" ] = "Pots needs to be placed on a Rack or in a Tent first!"
	zgo2.language[ "Seeds" ] = "Seeds"
	zgo2.language[ "Soil" ] = "Soil"
	zgo2.language[ "Jar Crate" ] = "Jar Crate"
	zgo2.language[ "Drying Line" ] = "Drying Line"
	zgo2.language[ "Weed Clipper" ] = "Weed Clipper"
	zgo2.language[ "Weed Clipper - Motor" ] = "Weed Clipper - Motor"
	zgo2.language[ "Weed Packer" ] = "Weed Packer"
	zgo2.language[ "Palette" ] = "Palette"
	zgo2.language[ "Jar" ] = "Jar"
	zgo2.language[ "Transport Crate" ] = "Transport Crate"
	zgo2.language[ "Log Book" ] = "Log Book"
	zgo2.language[ "Water Pump" ] = "Water Pump"
	zgo2.language[ "Battery" ] = "Battery"
	zgo2.language[ "Fuel" ] = "Fuel"
	zgo2.language[ "Sodium Bulb" ] = "Sodium Bulb"
	zgo2.language[ "No free socket found!" ] = "No free socket found!"
	zgo2.language[ "Place" ] = "Place"
	zgo2.language[ "Generator - Small" ] = "Generator - Small"
	zgo2.language[ "Generator - Large" ] = "Generator - Large"
	zgo2.language[ "Sodium - Small" ] = "Sodium - Small"
	zgo2.language[ "Sodium - Medium" ] = "Sodium - Medium"
	zgo2.language[ "Sodium - Big" ] = "Sodium - Big"
	zgo2.language[ "LED - Small" ] = "LED - Small"
	zgo2.language[ "LED - Medium" ] = "LED - Medium"
	zgo2.language[ "LED - Big" ] = "LED - Big"
	zgo2.language[ "Tent - Sodium" ] = "Tent - Sodium"
	zgo2.language[ "Tent - LED" ] = "Tent - LED"
	zgo2.language[ "Rack" ] = "Rack"
	zgo2.language[ "Tent - Small" ] = "Tent - Small"
	zgo2.language[ "Tent - Big" ] = "Tent - Big"
	zgo2.language[ "Watertank - Small" ] = "Watertank - Small"
	zgo2.language[ "Watertank - Big" ] = "Watertank - Big"

	-- 1.0.1
	zgo2.language[ "DryFirst" ] = "Weedbranch needs to be dried first!"

	-- 1.1.0
	zgo2.language[ "Remove" ] = "Remove"
	zgo2.language[ "DoobyTable" ] = "DoobyTable"

	-- 1.2.0
	zgo2.language["Spawnlimit"] = "Spawnlimit reached!"
	zgo2.language["DisplaySplicedPlantConfigs"] = "Display spliced plant configs"
	zgo2.language["Created by"] = "Created by"
	zgo2.language["InvalidPlantData"] = "This weed data does not exist anymore."
	zgo2.language["SplicerNotEnoughData"] = "Not enough weed data!"
	zgo2.language["InvalidName"] = "Invalid name!"
	zgo2.language["NameToShort"] = "Name to short!"
	zgo2.language["NameToLong"] = "Name to long!"
	zgo2.language["EnterPlantName"] = "Enter plant name"
	zgo2.language["Splice"] = "Splice"
	zgo2.language["Splicer"] = "Splicer"
	zgo2.language["Splicing"] = "Splicing"
	zgo2.language["ToomanyPlants"] = "Too many different plants exist at the moment!"
	zgo2.language["Tryagainlater"] = "Try again later."

	-- 1.2.1
	zgo2.language["Cooldown"] = "Cooldown"
	zgo2.language["Chooseposition"] = "Choose position"

	-- 1.3.0
	zgo2.language["Mixer"] = "Mixer"
	zgo2.language["Oven"] = "Oven"

	-- 1.3.7
	zgo2.language[ "Randomize Color" ] = "Randomize Color"

	-- 1.4.0
	zgo2.language[ "Backpack" ] = "Backpack"
	zgo2.language[ "Deletion" ] = "Deletion"
	zgo2.language[ "SeedLibary" ] = "Seed Libary"
	zgo2.language["seedlibary_reset_tooltip"] = "Manually resets the inactivity timer for all your spliced weed seeds which are stored in here."

	-- 1.4.1
	zgo2.language[ "Backpack_pickup_blocked" ] = "This entity class is being blocked!"
	zgo2.language[ "Backpack_pickup_notowner" ] = "You dont own this!"
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_es.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "es" then
	zgo2.language[ "Close" ] = "Cerrar"
	zgo2.language[ "Back" ] = "Atrás"
	zgo2.language[ "Delete" ] = "Eliminar"
	zgo2.language[ "Save" ] = "Guardar"
	zgo2.language[ "Edit" ] = "Editar"
	zgo2.language[ "confirm_delete" ] = "¿Eliminar?"
	zgo2.language[ "confirm_duplicate" ] = "¿Duplicar?"
	zgo2.language[ "Duplicate" ] = "Duplicar"
	zgo2.language[ "ClipboardTooltip" ] = "Copiar al Portapapeles"
	zgo2.language[ "Create" ] = "Crear"
	zgo2.language[ "Randomize" ] = "Aleatorio"
	zgo2.language[ "Randomize Style" ] = "Estilo Aleatorio"
	zgo2.language[ "Randomizing" ] = "Creando estilo..."
	zgo2.language[ "Price" ] = "Precio"
	zgo2.language[ "Capacity" ] = "Capacidad"
	zgo2.language[ "Name" ] = "Nombre"
	zgo2.language[ "Rank Restriction" ] = "Restricción de Rangos"
	zgo2.language[ "Job Restriction" ] = "Restricción de Trabajos"
	zgo2.language[ "Basic" ] = "Básico"
	zgo2.language[ "Main" ] = "Principal"
	zgo2.language[ "Mesh" ] = "Malla"
	zgo2.language[ "Color" ] = "Color"
	zgo2.language[ "Image" ] = "Imagen"
	zgo2.language[ "Shine" ] = "Brillo"
	zgo2.language[ "Exponent" ] = "Exponente"
	zgo2.language[ "Boost" ] = "Aumento"
	zgo2.language[ "Tint" ] = "Tinte"
	zgo2.language[ "Fresnel" ] = "Fresnel"
	zgo2.language[ "PositionX" ] = "PosiciónX"
	zgo2.language[ "PositionY" ] = "PosiciónY"
	zgo2.language[ "Scale" ] = "Escala"
	zgo2.language[ "Color01" ] = "Color01"
	zgo2.language[ "Color02" ] = "Color02"
	zgo2.language[ "Stat Editor" ] = "Editor de Estads."
	zgo2.language[ "Seed Editor" ] = "Editor de Semillas"
	zgo2.language[ "Effect Editor" ] = "Editor de Efectos"
	zgo2.language[ "Width" ] = "Largo"
	zgo2.language[ "Height" ] = "Altura"
	zgo2.language[ "Style - Stem" ] = "Estilo - Tallo"
	zgo2.language[ "Style - Leaf01" ] = "Estilo - Hoja01"
	zgo2.language[ "Style - Leaf02" ] = "Estilo - Hoja02"
	zgo2.language[ "Style - Bud" ] = "Estilo - Brote"
	zgo2.language[ "Style - Hair" ] = "Estilo - Pelo"
	zgo2.language[ "Title" ] = "Título"
	zgo2.language[ "Display" ] = "Monitor"
	zgo2.language[ "Imgur" ] = "Imgur"
	zgo2.language[ "ImgurID" ] = "ID de Imgur"
	zgo2.language[ "Texture" ] = "Textura"
	zgo2.language[ "Alpha" ] = "Alfa"
	zgo2.language[ "Spin - Speed" ] = "Giro - Velocidad"
	zgo2.language[ "Spin - Step" ] = "Giro - Paso"
	zgo2.language[ "Blink - Interval" ] = "Parpadeo - Intervalo"
	zgo2.language[ "Blink - Min" ] = "Destello - Mín."
	zgo2.language[ "Blink - Max" ] = "Destello - Máx."
	zgo2.language[ "Bounce - Interval" ] = "Rebote - Interval"
	zgo2.language[ "Bounce - Min" ] = "Rebote - Mín."
	zgo2.language[ "Bounce - Max" ] = "Rebote - Máx."
	zgo2.language[ "Warp (Normalmap Refraction)" ] = "Deformación (Refracción del Normalmap)"
	zgo2.language[ "Refraction" ] = "Refracción "
	zgo2.language[ "Blur" ] = "Difuminado"
	zgo2.language[ "Bloom" ] = "Resplandor"
	zgo2.language[ "Darken" ] = "Oscurecimiento"
	zgo2.language[ "Multiply" ] = "Multiplo"
	zgo2.language[ "SizeX" ] = "TamañoX"
	zgo2.language[ "SizeY" ] = "TamañoY"
	zgo2.language[ "Passes" ] = "Pasa"
	zgo2.language[ "ColorMultiply" ] = "Múltiplo de Color"
	zgo2.language[ "Ranks" ] = "Rangos"
	zgo2.language[ "Jobs" ] = "Trabajos"
	zgo2.language[ "Add Item" ] = "Añadir Objeto"
	zgo2.language[ "Motion Blur" ] = "Desenfoque"
	zgo2.language[ "AddAlpha" ] = "AñadirAlfa"
	zgo2.language[ "DrawAlpha" ] = "DibujarAlfa"
	zgo2.language[ "Delay" ] = "Retraso"
	zgo2.language[ "Music File" ] = "Archivo de Música"
	zgo2.language[ "Music Libary" ] = "Librería de Música"
	zgo2.language[ "Invalid File" ] = "¡Archivo Inválido!"
	zgo2.language[ "Play" ] = "Iniciar"
	zgo2.language[ "Stop" ] = "Detener"
	zgo2.language[ "BlendMode" ] = "ModoMezcla"
	zgo2.language[ "ClipboardNotify" ] = "¡Datos copiados al portapapeles!"
	zgo2.language[ "Yes" ] = "Sí"
	zgo2.language[ "No" ] = "No"
	zgo2.language[ "Cached Images" ] = "Imágenes en Caché"
	zgo2.language[ "Loading" ] = "Cargando"
	zgo2.language[ "Audio" ] = "Audio"
	zgo2.language[ "Bong Selection" ] = "Selector de Bong"
	zgo2.language[ "Bong Editor" ] = "Editor de Bong"
	zgo2.language[ "Missing Weed" ] = "¡Falta la Hierba!"
	zgo2.language[ "Missing Jar" ] = "Falta un Frasco!"
	zgo2.language[ "WrongWeedTypeJar" ] = "¡Tipo de Hierba del Frasco incorrecto!"
	zgo2.language[ "WrongJob" ] = "¡No tienes el trabajo adecuado para hacer esto!"
	zgo2.language[ "WrongRank" ] = "¡No tienes el rango adecuado para hacer esto!"
	zgo2.language[ "StartPoint" ] = "Establecer PuntoInicial"
	zgo2.language[ "EndPoint" ] = "Establecer PuntoFinal"
	zgo2.language[ "Cancel" ] = "Cancelar"
	zgo2.language[ "Confirm" ] = "Confirmar"
	zgo2.language[ "Connect" ] = "Conectar"
	zgo2.language[ "Disconnect" ] = "Desconectarse"
	zgo2.language[ "Light Color" ] = "Color de la Luz"
	zgo2.language[ "Logbook" ] = "Cuaderno de Registros"
	zgo2.language[ "Logbook_share_tooltip" ] = "Comparte tu Cuaderno de Registros con otro jugador. (Tus/Sus registros serán añadidos a tu Cuaderno de Registros)"
	zgo2.language[ "Logbook_reset_tooltip" ] = "Reinicia la información registrada."
	zgo2.language[ "Share" ] = "Compartir"
	zgo2.language[ "Amount" ] = "Cantidad"
	zgo2.language[ "Expenses" ] = "Expensas"
	zgo2.language[ "Earnings" ] = "Ganancias"
	zgo2.language[ "Shipping Cost" ] = "Costo de Envío"
	zgo2.language[ "Dryline Rope" ] = "Cuerda de línea seca"
	zgo2.language[ "Choose Mule" ] = "Elegir Mula"
	zgo2.language[ "Speed" ] = "Velocidad"
	zgo2.language[ "Spillage" ] = "Derrame"
	zgo2.language[ "Choose" ] = "Elegir"
	zgo2.language[ "NotEnoughMoney" ] = "¡No tienes el dinero suficiente!"
	zgo2.language[ "Export" ] = "Exportar"
	zgo2.language[ "Export_tooltip" ] = "Exportar la hierba a un mercado diferente a través de la mula seleccionada."
	zgo2.language[ "Select Destination" ] = "Seleccionar Destino"
	zgo2.language[ "Start" ] = "Iniciar"
	zgo2.language[ "km" ] = "km"
	zgo2.language[ "Contracts" ] = "Contratos"
	zgo2.language[ "Fee" ] = "Monto"
	zgo2.language[ "transfer_limit" ] = "¡Límite de transferencia alcanzado!"
	zgo2.language[ "no_selection" ] = "¡Nada seleccionado!"
	zgo2.language[ "invalid_cargo_destination" ] = "¡Tu cargamento ya está aquí!"
	zgo2.language[ "cargo_export_tooltip" ] = "Exporta el cargamento a un mercado diferente."
	zgo2.language[ "cargo_sell_tooltip" ] = "Vender el cargamento seleccionado en el mercado actual."
	zgo2.language[ "Sell" ] = "Vender"
	zgo2.language[ "NoCargo" ] = "[ Sin Cargamento ]"
	zgo2.language[ "Select Amount" ] = "Seleccionar Cantidad"
	zgo2.language[ "California" ] = "California"
	zgo2.language[ "Jamaica" ] = "Jamaica"
	zgo2.language[ "Amsterdam" ] = "Amsterdam"
	zgo2.language[ "Tokyo" ] = "Tokyo"
	zgo2.language[ "Sydney" ] = "Sydney"
	zgo2.language[ "Taiwan" ] = "Taiwan"
	zgo2.language[ "Tansania" ] = "Tansania"
	zgo2.language[ "Chile" ] = "Chile"
	zgo2.language[ "Paris" ] = "Paris"
	zgo2.language[ "Kiev" ] = "Kiev"
	zgo2.language[ "Moscow" ] = "Moscú"
	zgo2.language[ "New York" ] = "Nueva York"
	zgo2.language[ "Beijing" ] = "Beijing"
	zgo2.language[ "Grow Time" ] = "Tiempo de Crecimiento"
	zgo2.language[ "Harvest Amount" ] = "Cantidad Cosechada"
	zgo2.language[ "Speed Boost" ] = "Aumento de Velocidad"
	zgo2.language[ "Harvest Boost" ] = "Aumento de Cosecha"
	zgo2.language[ "Capacity" ] = "Capacidad"
	zgo2.language[ "RefillRate" ] = "TasaDeRecarga"
	zgo2.language[ "Fuel Capacity" ] = "Capacidad de Combustible"
	zgo2.language[ "PowerRate" ] = "TasaDePotencia"
	zgo2.language[ "Purchase" ] = "Adquirir"
	zgo2.language[ "PotsToRackRequierment" ] = "¡Las macetas requieren ser colocadas en un estante o en una carpa!"
	zgo2.language[ "LampsToTentRequierment" ] = "¡Esta lámpara puede ser colocada únicamente en una carpa!"
	zgo2.language[ "MotorToClipper" ] = "¡Esto puede ser instalado únicamente en un cortador de hierba!"
	zgo2.language[ "BulbToSodiumLamp" ] = "¡Esto puede ser instalado únicamente en lámparas de sodio!"
	zgo2.language[ "BatteryToMachine" ] = "¡Esto puede ser instalado únicamente en lámparas o en el cortador de hierba!"
	zgo2.language[ "ClipperNeedsMotor" ] = "¡Debes instalar una mejora de motor primero!"
	zgo2.language[ "Weed Dealer" ] = "Traficante de Hierba"
	zgo2.language[ "Export Manager" ] = "Admin. de Exportaciones"
	zgo2.language[ "Cargo Info" ] = "Info. del Cargamento"
	zgo2.language[ "Cargo Info Tooltip" ] = "Muestra qué cargamento tienes permitido vender aquí."
	zgo2.language[ "Request Pickup" ] = "Solicitar Retiro"
	zgo2.language[ "Request Pickup Tooltip" ] = "Vende tus bienes en el mercado global."
	zgo2.language[ "Marketplace" ] = "Mercado"
	zgo2.language[ "Marketplace Tooltip" ] = "Abre el menú de mercados"
	zgo2.language[ "Buy Bongs" ] = "Adquirir Bongs"
	zgo2.language[ "Buy Bongs Tooltip" ] = "Abre la tienda de Bongs"
	zgo2.language[ "Quick Sell" ] = "Venta Rápida"
	zgo2.language[ "Quick Sell Tooltip" ] = "Vender pequeñas sumas de hierba directamente."
	zgo2.language[ "Bongs" ] = "Bongs"
	zgo2.language[ "Quick Sell Cooldown" ] = "¡Ahora mismo no estoy disponible, regresa más tarde!"
	zgo2.language[ "NoCargoToSell" ] = "[ No hay cargamentos para vender ]"
	zgo2.language[ "Quick Sell Failed" ] = "¡Regresa cuando tengas algo para mí!"
	zgo2.language[ "RequestPickup_failed" ] = "¡No hay ningún punto de entrega disponible, regresa más tarde!"
	zgo2.language[ "RequestPickup_failed02" ] = "¡Te he asignado un punto de entrega!"
	zgo2.language[ "RequestPickup_accepted" ] = "¡Entrega tus bienes en la ubicación marcada para que mis mulas los recojan!"
	zgo2.language[ "RequestPickup_completed" ] = "Tus bienes fueron transportados hacia $Location"
	zgo2.language[ "Drop" ] = "Soltar"
	zgo2.language[ "Packer_NeedMoreWeed" ] = "¡Se requiere más hierba!"
	zgo2.language[ "Plant Selection" ] = "Selección de Plantas"
	zgo2.language[ "Plant Editor" ] = "Editor de Plantas"
	zgo2.language[ "MoneyPer" ] = "Dinero por $Unit :"
	zgo2.language[ "Grow Stats" ] = "Estadísticas de Crecimiento"
	zgo2.language[ "Water" ] = "Agua"
	zgo2.language[ "RequiereLightcolor" ] = "Requiere color claro"
	zgo2.language[ "Lightcolor" ] = "Color claro"
	zgo2.language[ "Weed Stats" ] = "Estadísticas de Hierba"
	zgo2.language[ "THC" ] = "THC"
	zgo2.language[ "Gradient" ] = "Degradado"
	zgo2.language[ "Dots" ] = "Puntos"
	zgo2.language[ "ZickZack" ] = "ZickZack"
	zgo2.language[ "Sphere" ] = "Esfera"
	zgo2.language[ "Polygon" ] = "Polígono"
	zgo2.language[ "Pyramid" ] = "Pirámide"
	zgo2.language[ "Star" ] = "Estrella"
	zgo2.language[ "Stripes" ] = "Rayas"
	zgo2.language[ "Weave" ] = "Tejido"
	zgo2.language[ "Pot Selection" ] = "Selección de Maceta"
	zgo2.language[ "Pot Editor" ] = "Editor de Maceta"
	zgo2.language[ "Grow Boost" ] = "Mejora de Crecimiento"
	zgo2.language[ "Hose Connection" ] = "Conexión de Manguera"
	zgo2.language[ "Harvest Ready" ] = "Cosecha Lista"
	zgo2.language[ "Missing Light!" ] = "¡Falta la luz!"
	zgo2.language[ "Wrong Color!" ] = "¡Color incorrecto!"
	zgo2.language[ "Overheat!" ] = "¡Sobrecalentamiento!"
	zgo2.language[ "Is cramped!" ] = "¡Demasiado estrecho!"
	zgo2.language[ "Missing Water!" ] = "¡Falta el agua!"
	zgo2.language[ "ConnectionLimitReached" ] = "¡Límite de conexiones alcanzado!"
	zgo2.language[ "Plant" ] = "Planta"
	zgo2.language[ "PotMissingRack" ] = "¡Las macetas deben ser colocadas en un estante o en una carpa primero!"
	zgo2.language[ "Seeds" ] = "Semillas"
	zgo2.language[ "Soil" ] = "Tierra"
	zgo2.language[ "Jar Crate" ] = "Cargamento de Tarros"
	zgo2.language[ "Drying Line" ] = "Línea de Secado"
	zgo2.language[ "Weed Clipper" ] = "Cortador de Hierbas"
	zgo2.language[ "Weed Clipper - Motor" ] = "Cortador de Hierbas - Motor"
	zgo2.language[ "Weed Packer" ] = "Empaquetador de Hierbas"
	zgo2.language[ "Palette" ] = "Paleta"
	zgo2.language[ "Jar" ] = "Tarro"
	zgo2.language[ "Transport Crate" ] = "Caja Transportadora"
	zgo2.language[ "Log Book" ] = "Cuaderno de Registros"
	zgo2.language[ "Water Pump" ] = "Bomba de Agua"
	zgo2.language[ "Battery" ] = "Batería"
	zgo2.language[ "Fuel" ] = "Combustible"
	zgo2.language[ "Sodium Bulb" ] = "Bombilla de Sodio"
	zgo2.language[ "No free socket found!" ] = "¡No se encontró un espacio libre!"
	zgo2.language[ "Place" ] = "Colocar"
	zgo2.language[ "Generator - Small" ] = "Generador - Pequeño"
	zgo2.language[ "Generator - Large" ] = "Generador - Grande"
	zgo2.language[ "Sodium - Small" ] = "Sodio - Pequeño"
	zgo2.language[ "Sodium - Medium" ] = "Sodio - Mediano"
	zgo2.language[ "Sodium - Big" ] = "Sodio - Grande"
	zgo2.language[ "LED - Small" ] = "LED - Pequeño"
	zgo2.language[ "LED - Medium" ] = "LED - Mediano"
	zgo2.language[ "LED - Big" ] = "LED - Grande"
	zgo2.language[ "Tent - Sodium" ] = "Carpa - Sodio"
	zgo2.language[ "Tent - LED" ] = "Carpa - LED"
	zgo2.language[ "Rack" ] = "Estante"
	zgo2.language[ "Tent - Small" ] = "Carpa - Pequeña"
	zgo2.language[ "Tent - Big" ] = "Carpa - Grande"
	zgo2.language[ "Watertank - Small" ] = "Tanque de agua - Pequeño"
	zgo2.language[ "Watertank - Big" ] = "Tanque de agua - Grande"

	-- 1.0.1
	zgo2.language[ "DryFirst" ] = "¡La rama de hierba necesita secarse primero!"

	-- 1.1.0
	zgo2.language[ "Remove" ] = "Remover"
	zgo2.language[ "DoobyTable" ] = "Mesa para Picar"

	-- 1.2.0
	zgo2.language["Spawnlimit"] = "Spawnlimit reached!"
	zgo2.language["DisplaySplicedPlantConfigs"] = "Display spliced plant configs"
	zgo2.language["Created by"] = "Created by"
	zgo2.language["InvalidPlantData"] = "This weed data does not exist anymore."
	zgo2.language["SplicerNotEnoughData"] = "Not enough weed data!"
	zgo2.language["InvalidName"] = "Invalid name!"
	zgo2.language["NameToShort"] = "Name to short!"
	zgo2.language["NameToLong"] = "Name to long!"
	zgo2.language["EnterPlantName"] = "Enter plant name"
	zgo2.language["Splice"] = "Splice"
	zgo2.language["Splicer"] = "Splicer"
	zgo2.language["Splicing"] = "Splicing"
	zgo2.language["ToomanyPlants"] = "Too many different plants exist at the moment!"
	zgo2.language["Tryagainlater"] = "Try again later."

	-- 1.2.1
	zgo2.language["Cooldown"] = "Cooldown"
	zgo2.language["Chooseposition"] = "Choose position"

	-- 1.3.0
	zgo2.language["Mixer"] = "Mixer"
	zgo2.language["Oven"] = "Oven"

	-- 1.3.7
	zgo2.language[ "Randomize Color" ] = "Randomize Color"

	-- 1.4.0
	zgo2.language[ "Backpack" ] = "Backpack"
	zgo2.language[ "Deletion" ] = "Deletion"
	zgo2.language[ "SeedLibary" ] = "SeedLibary"
	zgo2.language["seedlibary_reset_tooltip"] = "Manually resets the inactivity timer for all your spliced weed seeds which are stored in here."

	-- 1.4.1
	zgo2.language[ "Backpack_pickup_blocked" ] = "This entity class is being blocked!"
	zgo2.language[ "Backpack_pickup_notowner" ] = "You dont own this!"
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_fr.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "fr" then
	zgo2.language[ "Close" ] = "Fermer"
	zgo2.language[ "Back" ] = "Retour"
	zgo2.language[ "Delete" ] = "Effacer"
	zgo2.language[ "Save" ] = "Sauver"
	zgo2.language[ "Edit" ] = "Éditer"
	zgo2.language[ "confirm_delete" ] = "Effacer?"
	zgo2.language[ "confirm_duplicate" ] = "Dupliquer?"
	zgo2.language[ "Duplicate" ] = "Dupliquer"
	zgo2.language[ "ClipboardTooltip" ] = "Copier dans presse-papier"
	zgo2.language[ "Create" ] = "Créer"
	zgo2.language[ "Randomize" ] = "Randomiser"
	zgo2.language[ "Randomize Style" ] = "Style randomiser"
	zgo2.language[ "Randomizing" ] = "Randomisation..."
	zgo2.language[ "Price" ] = "Prix"
	zgo2.language[ "Capacity" ] = "Capacité"
	zgo2.language[ "Name" ] = "Nom"
	zgo2.language[ "Rank Restriction" ] = "Restriction de rang"
	zgo2.language[ "Job Restriction" ] = "Restriction d'emploi"
	zgo2.language[ "Basic" ] = "Basique"
	zgo2.language[ "Main" ] = "Principal"
	zgo2.language[ "Mesh" ] = "Cadrer"
	zgo2.language[ "Color" ] = "Couleur"
	zgo2.language[ "Image" ] = "Image"
	zgo2.language[ "Shine" ] = "Briller"
	zgo2.language[ "Exponent" ] = "Exposant"
	zgo2.language[ "Boost" ] = "Augmenter"
	zgo2.language[ "Tint" ] = "Teinte"
	zgo2.language[ "Fresnel" ] = "Fresnel"
	zgo2.language[ "PositionX" ] = "PositionX"
	zgo2.language[ "PositionY" ] = "PositionY"
	zgo2.language[ "Scale" ] = "Échelle"
	zgo2.language[ "Color01" ] = "Couleur01"
	zgo2.language[ "Color02" ] = "Couleur02"
	zgo2.language[ "Stat Editor" ] = "Éditeur de Statistiques"
	zgo2.language[ "Seed Editor" ] = "Éditeur de Seed"
	zgo2.language[ "Effect Editor" ] = "Éditeur d'Effets"
	zgo2.language[ "Width" ] = "Largeur"
	zgo2.language[ "Height" ] = "Hauteur"
	zgo2.language[ "Style - Stem" ] = "Style - Potence"
	zgo2.language[ "Style - Leaf01" ] = "Style - Feuille01"
	zgo2.language[ "Style - Leaf02" ] = "Style - Feuille02"
	zgo2.language[ "Style - Bud" ] = "Style - Bourgeon"
	zgo2.language[ "Style - Hair" ] = "Style - Cheveux"
	zgo2.language[ "Title" ] = "Titre"
	zgo2.language[ "Display" ] = "Affichage"
	zgo2.language[ "Imgur" ] = "Imgur"
	zgo2.language[ "ImgurID" ] = "ImgurID"
	zgo2.language[ "Texture" ] = "Texture"
	zgo2.language[ "Alpha" ] = "Alpha"
	zgo2.language[ "Spin - Speed" ] = "Tour - Rapidité"
	zgo2.language[ "Spin - Step" ] = "Tour - Étape"
	zgo2.language[ "Blink - Interval" ] = "Clignage - Intervalle"
	zgo2.language[ "Blink - Min" ] = "Clignage - Min"
	zgo2.language[ "Blink - Max" ] = "Clignage - Max"
	zgo2.language[ "Bounce - Interval" ] = "Rebondissement - Intervalle"
	zgo2.language[ "Bounce - Min" ] = "Rebondissement - Min"
	zgo2.language[ "Bounce - Max" ] = "Rebondissement - Max"
	zgo2.language[ "Warp (Normalmap Refraction)" ] = "Chaîne (Réfraction de Cartenormale)"
	zgo2.language[ "Refraction" ] = "Refraction"
	zgo2.language[ "Blur" ] = "Estomper"
	zgo2.language[ "Bloom" ] = "Éclaircir"
	zgo2.language[ "Darken" ] = "Assombrir"
	zgo2.language[ "Multiply" ] = "Multiplier"
	zgo2.language[ "SizeX" ] = "TailleX"
	zgo2.language[ "SizeY" ] = "TailleY"
	zgo2.language[ "Passes" ] = "Laissez-passer"
	zgo2.language[ "ColorMultiply" ] = "Multiplier les couleurs"
	zgo2.language[ "Ranks" ] = "Rangs"
	zgo2.language[ "Jobs" ] = "Travaux"
	zgo2.language[ "Add Item" ] = "Ajouter un item"
	zgo2.language[ "Motion Blur" ] = "Flou de mouvement"
	zgo2.language[ "AddAlpha" ] = "PlusAlpha"
	zgo2.language[ "DrawAlpha" ] = "DessinAlpha"
	zgo2.language[ "Delay" ] = "Retard"
	zgo2.language[ "Music File" ] = "Fichier Musical"
	zgo2.language[ "Music Libary" ] = "Bibliothèque Musicale"
	zgo2.language[ "Invalid File" ] = "Fichier Invalide!"
	zgo2.language[ "Play" ] = "Jouer"
	zgo2.language[ "Stop" ] = "Arrêt"
	zgo2.language[ "BlendMode" ] = "Mode de fusion"
	zgo2.language[ "ClipboardNotify" ] = "Données copiées dans le presse-papier!"
	zgo2.language[ "Yes" ] = "Oui"
	zgo2.language[ "No" ] = "Non"
	zgo2.language[ "Cached Images" ] = "Images en cache"
	zgo2.language[ "Loading" ] = "Chargement"
	zgo2.language[ "Audio" ] = "Audio"
	zgo2.language[ "Bong Selection" ] = "Sélection de Bongs"
	zgo2.language[ "Bong Editor" ] = "Éditeur de Bongs"
	zgo2.language[ "Missing Weed" ] = "Weed Disparu!"
	zgo2.language[ "Missing Jar" ] = "Pot Manquant!"
	zgo2.language[ "WrongWeedTypeJar" ] = "Mauvais type de Weed dans le bocal!"
	zgo2.language[ "WrongJob" ] = "Vous n'avez pas le bon travail pour ça!"
	zgo2.language[ "WrongRank" ] = "Vous n'avez pas le bon rang pour ça!"
	zgo2.language[ "StartPoint" ] = "Définir Point de départ"
	zgo2.language[ "EndPoint" ] = "Définir Point final"
	zgo2.language[ "Cancel" ] = "Annuler"
	zgo2.language[ "Confirm" ] = "Confirmer"
	zgo2.language[ "Connect" ] = "Connecter"
	zgo2.language[ "Disconnect" ] = "Déconnecter"
	zgo2.language[ "Light Color" ] = "Couleur Claire"
	zgo2.language[ "Logbook" ] = "Registre"
	zgo2.language[ "Logbook_share_tooltip" ] = "Partagez le journal de bord avec un autre joueur. (Ses données de journal seront ajoutées au votre)"
	zgo2.language[ "Logbook_reset_tooltip" ] = "Réinitialise vos données enregistrées."
	zgo2.language[ "Share" ] = "Partager"
	zgo2.language[ "Amount" ] = "Montant"
	zgo2.language[ "Expenses" ] = "Dépenses"
	zgo2.language[ "Earnings" ] = "Gains"
	zgo2.language[ "Shipping Cost" ] = "Frais de port"
	zgo2.language[ "Dryline Rope" ] = "Corde Sèche"
	zgo2.language[ "Choose Mule" ] = "Choisissez la mule"
	zgo2.language[ "Speed" ] = "Rapidité"
	zgo2.language[ "Spillage" ] = "Déversement"
	zgo2.language[ "Choose" ] = "Choisir"
	zgo2.language[ "NotEnoughMoney" ] = "Vous n'avez pas assez d'argent!"
	zgo2.language[ "Export" ] = "Exporter"
	zgo2.language[ "Export_tooltip" ] = "Exportez la weed vers un autre marché en utilisant la mule sélectionnée."
	zgo2.language[ "Select Destination" ] = "Sélectionner la destination"
	zgo2.language[ "Start" ] = "Commencer"
	zgo2.language[ "km" ] = "km"
	zgo2.language[ "Contracts" ] = "Contrats"
	zgo2.language[ "Fee" ] = "Frais"
	zgo2.language[ "transfer_limit" ] = "Limite de transfert atteinte!"
	zgo2.language[ "no_selection" ] = "Rien de sélectionné!"
	zgo2.language[ "invalid_cargo_destination" ] = "Votre cargaison est déjà là!"
	zgo2.language[ "cargo_export_tooltip" ] = "Exportez la cargaison sélectionnée vers un autre marché."
	zgo2.language[ "cargo_sell_tooltip" ] = "Vendez la cargaison sélectionnée sur le marché actuel."
	zgo2.language[ "Sell" ] = "Vendre"
	zgo2.language[ "NoCargo" ] = "[ Pas de fret ]"
	zgo2.language[ "Select Amount" ] = "Sélectionnez montant"
	zgo2.language[ "California" ] = "Californie"
	zgo2.language[ "Jamaica" ] = "Jamaïque"
	zgo2.language[ "Amsterdam" ] = "Amsterdam"
	zgo2.language[ "Tokyo" ] = "Tokyo"
	zgo2.language[ "Sydney" ] = "Sidney"
	zgo2.language[ "Taiwan" ] = "Taïwan"
	zgo2.language[ "Tansania" ] = "Tanzanie"
	zgo2.language[ "Chile" ] = "Chili"
	zgo2.language[ "Paris" ] = "Paris"
	zgo2.language[ "Kiev" ] = "Kiev"
	zgo2.language[ "Moscow" ] = "Moscou"
	zgo2.language[ "New York" ] = "New York"
	zgo2.language[ "Beijing" ] = "Pékin"
	zgo2.language[ "Grow Time" ] = "Temps de croissance"
	zgo2.language[ "Harvest Amount" ] = "Montant de la récolte"
	zgo2.language[ "Speed Boost" ] = "Accélération de la vitesse"
	zgo2.language[ "Harvest Boost" ] = "Boost de récolte"
	zgo2.language[ "Capacity" ] = "Capacité"
	zgo2.language[ "RefillRate" ] = "Taux de recharge"
	zgo2.language[ "Fuel Capacity" ] = "Capacité de carburant"
	zgo2.language[ "PowerRate" ] = "Taux de puissance"
	zgo2.language[ "Purchase" ] = "Acheter"
	zgo2.language[ "PotsToRackRequierment" ] = "Les pots doivent être placés sur un support ou dans une tente!"
	zgo2.language[ "LampsToTentRequierment" ] = "Cette lampe ne peut être placée que dans une tente!"
	zgo2.language[ "MotorToClipper" ] = "Cela ne peut être installé que dans le coupe-weed!"
	zgo2.language[ "BulbToSodiumLamp" ] = "Cela ne peut être installé que dans des lampes au sodium!"
	zgo2.language[ "BatteryToMachine" ] = "Cela ne peut être installé que sur les lampes ou le coupe-weed!"
	zgo2.language[ "ClipperNeedsMotor" ] = "Une mise à niveau du moteur est nécessaire en premier!"
	zgo2.language[ "Weed Dealer" ] = "Marchand de Weed"
	zgo2.language[ "Export Manager" ] = "Chef d'Exportation"
	zgo2.language[ "Cargo Info" ] = "Fret Infos"
	zgo2.language[ "Cargo Info Tooltip" ] = "Indique quelle cargaison vous êtes autorisé à vendre ici."
	zgo2.language[ "Request Pickup" ] = "Demande de ramassage"
	zgo2.language[ "Request Pickup Tooltip" ] = "Envoyez vos marchandises sur le marché mondial."
	zgo2.language[ "Marketplace" ] = "Marché"
	zgo2.language[ "Marketplace Tooltip" ] = "Ouvrir la carte du marché"
	zgo2.language[ "Buy Bongs" ] = "Acheter des Bongs"
	zgo2.language[ "Buy Bongs Tooltip" ] = "Ouvre la boutique de Bongs"
	zgo2.language[ "Quick Sell" ] = "Vente rapide"
	zgo2.language[ "Quick Sell Tooltip" ] = "Vendez directement de petites quantités de weed."
	zgo2.language[ "Bongs" ] = "Bongs"
	zgo2.language[ "Quick Sell Cooldown" ] = "Je ne peux pas maintenant, reviens plus tard!"
	zgo2.language[ "NoCargoToSell" ] = "[ Aucune cargaison à vendre ]"
	zgo2.language[ "Quick Sell Failed" ] = "Reviens quand tu auras quelque chose pour moi!"
	zgo2.language[ "RequestPickup_failed" ] = "Je n'ai pas de point de chute gratuit pour le moment, revenez plus tard!"
	zgo2.language[ "RequestPickup_failed02" ] = "Je vous ai déjà attribué un point de chute!"
	zgo2.language[ "RequestPickup_accepted" ] = "Livrez vos marchandises à l'endroit indiqué pour que mes mules puissent les récupérer!"
	zgo2.language[ "RequestPickup_completed" ] = "Vos marchandises ont été transférées avec succès vers $Location"
	zgo2.language[ "Drop" ] = "Dépôt"
	zgo2.language[ "Packer_NeedMoreWeed" ] = "Plus de weed nécessaires!"
	zgo2.language[ "Plant Selection" ] = "Sélection des plantes"
	zgo2.language[ "Plant Editor" ] = "Éditeur de plantes"
	zgo2.language[ "MoneyPer" ] = "Argent par $Unit:"
	zgo2.language[ "Grow Stats" ] = "Augmenter les statistiques"
	zgo2.language[ "Water" ] = "Eau"
	zgo2.language[ "RequiereLightcolor" ] = "Exige une Couleurclaire"
	zgo2.language[ "Lightcolor" ] = "Couleurclaire"
	zgo2.language[ "Weed Stats" ] = "Statistiques de la Weed"
	zgo2.language[ "THC" ] = "THC"
	zgo2.language[ "Gradient" ] = "Pente"
	zgo2.language[ "Dots" ] = "Points"
	zgo2.language[ "ZickZack" ] = "ZigZag"
	zgo2.language[ "Sphere" ] = "Sphère"
	zgo2.language[ "Polygon" ] = "Polygone"
	zgo2.language[ "Pyramid" ] = "Pyramide"
	zgo2.language[ "Star" ] = "Étoile"
	zgo2.language[ "Stripes" ] = "Rayures"
	zgo2.language[ "Weave" ] = "Tisser"
	zgo2.language[ "Pot Selection" ] = "Sélection de Casseroles"
	zgo2.language[ "Pot Editor" ] = "Éditeur de Casseroles"
	zgo2.language[ "Grow Boost" ] = "Augmentation de Croissance"
	zgo2.language[ "Hose Connection" ] = "Connexion de tuyau"
	zgo2.language[ "Harvest Ready" ] = "Prêt pour la récolte"
	zgo2.language[ "Missing Light!" ] = "Lumière manquante!"
	zgo2.language[ "Wrong Color!" ] = "Mauvaise couleur!"
	zgo2.language[ "Overheat!" ] = "Surchauffe!"
	zgo2.language[ "Is cramped!" ] = "Est à l'étroit!"
	zgo2.language[ "Missing Water!" ] = "Manque d'eau!"
	zgo2.language[ "ConnectionLimitReached" ] = "Limite de connexion atteinte!"
	zgo2.language[ "Plant" ] = "Plante"
	zgo2.language[ "PotMissingRack" ] = "Les pots doivent d'abord être placés sur un rack ou dans une tente!"
	zgo2.language[ "Seeds" ] = "Graines"
	zgo2.language[ "Soil" ] = "Sol"
	zgo2.language[ "Jar Crate" ] = "Caisse de pot"
	zgo2.language[ "Drying Line" ] = "Ligne de séchage"
	zgo2.language[ "Weed Clipper" ] = "Coupe-Weed"
	zgo2.language[ "Weed Clipper - Motor" ] = "Coupe-Weed - Moteur"
	zgo2.language[ "Weed Packer" ] = "Emballeur de Weed"
	zgo2.language[ "Palette" ] = "Palette"
	zgo2.language[ "Jar" ] = "Pot"
	zgo2.language[ "Transport Crate" ] = "Caisse de transport"
	zgo2.language[ "Log Book" ] = "Journal de bord"
	zgo2.language[ "Water Pump" ] = "Pompe à eau"
	zgo2.language[ "Battery" ] = "Batterie"
	zgo2.language[ "Fuel" ] = "Carburant"
	zgo2.language[ "Sodium Bulb" ] = "Ampoule de sodium"
	zgo2.language[ "No free socket found!" ] = "Aucune prise libre trouvée!"
	zgo2.language[ "Place" ] = "Place"
	zgo2.language[ "Generator - Small" ] = "Générateur - Petit"
	zgo2.language[ "Generator - Large" ] = "Générateur - Grand"
	zgo2.language[ "Sodium - Small" ] = "Sodium - Petit"
	zgo2.language[ "Sodium - Medium" ] = "Sodium - Moyen"
	zgo2.language[ "Sodium - Big" ] = "Sodium - Grand"
	zgo2.language[ "LED - Small" ] = "LED - Petite"
	zgo2.language[ "LED - Medium" ] = "LED - Moyenne"
	zgo2.language[ "LED - Big" ] = "LED - Grande"
	zgo2.language[ "Tent - Sodium" ] = "Tente - Sodium"
	zgo2.language[ "Tent - LED" ] = "Tente - LED"
	zgo2.language[ "Rack" ] = "Rack"
	zgo2.language[ "Tent - Small" ] = "Tente - Petite"
	zgo2.language[ "Tent - Big" ] = "Tente - Grande"
	zgo2.language[ "Watertank - Small" ] = "Réservoir d'eau - Petit"
	zgo2.language[ "Watertank - Big" ] = "Réservoir d'eau - Grand"

	-- 1.0.1
    zgo2.language[ "DryFirst" ] = "La branche de weed doit d'abord être séchée!"

    -- 1.1.0
    zgo2.language[ "Remove" ] = "Retirer"
    zgo2.language[ "DoobyTable" ] = "DoobyTable"

	-- 1.2.0
	zgo2.language[ "Spawnlimit" ] = "Limite d'apparition atteinte!"
	zgo2.language[ "DisplaySplicedPlantConfigs" ] = "Afficher les configurations de plantes épissées"
	zgo2.language[ "Created by" ] = "Créé par"
	zgo2.language[ "InvalidPlantData" ] = "Ces données de weed n'existent plus."
	zgo2.language[ "SplicerNotEnoughData" ] = "Pas assez de données sur la weed!"
	zgo2.language[ "InvalidName" ] = "Nom incorrect!"
	zgo2.language[ "NameToShort" ] = "Nom trop court!"
	zgo2.language[ "NameToLong" ] = "Nom trop long!"
	zgo2.language[ "EnterPlantName" ] = "Entrez le nom"
	zgo2.language[ "Splice" ] = "Coller"
	zgo2.language[ "Splicer" ] = "Colleuse"
	zgo2.language[ "Splicing" ] = "Collage"
	zgo2.language[ "ToomanyPlants" ] = "Trop de plantes différentes existent en ce moment!"
	zgo2.language[ "Tryagainlater" ] = "Réessayez plus tard."

	-- 1.2.1
	zgo2.language[ "Cooldown" ] = "Délai"
	zgo2.language[ "Chooseposition" ] = "Choisissez la position"

	-- 1.3.0
    zgo2.language["Mixer"] = "Mixer"
    zgo2.language["Oven"] = "Four"

	-- 1.3.7
	zgo2.language[ "Randomize Color" ] = "Couleur aléatoire"

	-- 1.4.0
	zgo2.language[ "Backpack" ] = "Sac à dos"
	zgo2.language[ "Deletion" ] = "Effacement"
	zgo2.language[ "SeedLibary" ] = "SeedLibary"
	zgo2.language["seedlibary_reset_tooltip"] = "Réinitialise manuellement la minuterie d'inactivité pour toutes vos graines de weed épissées qui sont stockées ici."

	-- 1.4.1
	zgo2.language[ "Backpack_pickup_blocked" ] = "Cette classe d'entité est bloquée!"
    zgo2.language[ "Backpack_pickup_notowner" ] = "Vous ne possédez pas ceci!"
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_it.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "it" then
	zgo2.language["Close"] = "Chiudi"
	zgo2.language["Back"] = "Indietro"
	zgo2.language["Delete"] = "Elimina"
	zgo2.language["Save"] = "Salva"
	zgo2.language["Edit"] = "Modifica"
	zgo2.language["confirm_delete"] = "Eliminare?"
	zgo2.language["confirm_duplicate"] = "Duplicare?"
	zgo2.language["Duplicate"] = "Duplica"
	zgo2.language["ClipboardTooltip"] = "Copia negli appunti"
	zgo2.language["Create"] = "Crea"
	zgo2.language["Randomize"] = "Randomizza"
	zgo2.language["Randomize Style"] = "Stile Randomizzato"
	zgo2.language["Randomizing"] = "Randomizzazione..."
	zgo2.language["Price"] = "Prezzo"
	zgo2.language["Capacity"] = "Capacità"
	zgo2.language["Name"] = "Nome"
	zgo2.language["Rank Restriction"] = "Restrizione di Grado"
	zgo2.language["Job Restriction"] = "Restrizione di Lavoro"
	zgo2.language["Basic"] = "Base"
	zgo2.language["Main"] = "Principale"
	zgo2.language["Mesh"] = "Maglia"
	zgo2.language["Color"] = "Colore"
	zgo2.language["Image"] = "Immagine"
	zgo2.language["Shine"] = "Brillare"
	zgo2.language["Exponent"] = "Esponente"
	zgo2.language["Boost"] = "Potenziare"
	zgo2.language["Tint"] = "Tinta"
	zgo2.language["Fresnel"] = "Fresnel"
	zgo2.language["PositionX"] = "PosizioneX"
	zgo2.language["PositionY"] = "PosizioneY"
	zgo2.language["Scale"] = "Scala"
	zgo2.language["Color01"] = "Colore01"
	zgo2.language["Color02"] = "Colore02"
	zgo2.language["Stat Editor"] = "Editor di Statistiche"
	zgo2.language["Seed Editor"] = "Editor di Semi"
	zgo2.language["Effect Editor"] = "Editor di Effetti"
	zgo2.language["Width"] = "Larghezza"
	zgo2.language["Height"] = "Altezza"
	zgo2.language["Style - Stem"] = "Stile - Stelo"
	zgo2.language["Style - Leaf01"] = "Stile - Foglia01"
	zgo2.language["Style - Leaf02"] = "Stile - Foglia02"
	zgo2.language["Style - Bud"] = "Stile - Germoglio"
	zgo2.language["Style - Hair"] = "Stile - Capelli"
	zgo2.language["Title"] = "Titolo"
	zgo2.language["Display"] = "Visualizza"
	zgo2.language["Imgur"] = "Imgur"
	zgo2.language["ImgurID"] = "ID Imgur"
	zgo2.language["Texture"] = "Texture"
	zgo2.language["Alpha"] = "Alfa"
	zgo2.language["Spin - Speed"] = "Rotazione - Velocità"
	zgo2.language["Spin - Step"] = "Rotazione - Passo"
	zgo2.language["Blink - Interval"] = "Lampeggio - Intervallo"
	zgo2.language["Blink - Min"] = "Lampeggio - Min"
	zgo2.language["Blink - Max"] = "Lampeggio - Max"
	zgo2.language["Bounce - Interval"] = "Rimbalzo - Intervallo"
	zgo2.language["Bounce - Min"] = "Rimbalzo - Min"
	zgo2.language["Bounce - Max"] = "Rimbalzo - Max"
	zgo2.language["Warp (Normalmap Refraction)"] = "Distorsione (Rifrazione Mappanormale)"
	zgo2.language["Refraction"] = "Rifrazione"
	zgo2.language["Blur"] = "Sfocatura"
	zgo2.language["Bloom"] = "Fioritura"
	zgo2.language["Darken"] = "Oscura"
	zgo2.language["Multiply"] = "Moltiplica"
	zgo2.language["SizeX"] = "DimensioneX"
	zgo2.language["SizeY"] = "DimensioneY"
	zgo2.language["Passes"] = "Passaggi"
	zgo2.language["ColorMultiply"] = "Moltiplica Colori"
	zgo2.language["Ranks"] = "Gradi"
	zgo2.language["Jobs"] = "Lavori"
	zgo2.language["Add Item"] = "Aggiungi Oggetto"
	zgo2.language["Motion Blur"] = "Sfocatura di Movimento"
	zgo2.language["AddAlpha"] = "AggiungiAlfa"
	zgo2.language["DrawAlpha"] = "DisegnaAlfa"
	zgo2.language["Delay"] = "Ritardo"
	zgo2.language["Music File"] = "File Musicale"
	zgo2.language["Music Libary"] = "Libreria Musicale"
	zgo2.language["Invalid File"] = "File non valido!"
	zgo2.language["Play"] = "Riproduci"
	zgo2.language["Stop"] = "Ferma"
	zgo2.language["BlendMode"] = "Modalità di Fusione"
	zgo2.language["ClipboardNotify"] = "Dati copiati negli appunti!"
	zgo2.language["Yes"] = "Sì"
	zgo2.language["No"] = "No"
	zgo2.language["Cached Images"] = "Immagini in Cache"
	zgo2.language["Loading"] = "Caricamento"
	zgo2.language["Audio"] = "Audio"
	zgo2.language["Bong Selection"] = "Selezione Bong"
	zgo2.language["Bong Editor"] = "Editor di Bong"
	zgo2.language["Missing Weed"] = "Erba Mancante!"
	zgo2.language["Missing Jar"] = "Barattolo Mancante!"
	zgo2.language["WrongWeedTypeJar"] = "Tipo di Erba Errato nel Barattolo!"
	zgo2.language["WrongJob"] = "Lavoro non Adatto!"
	zgo2.language["WrongRank"] = "Grado non Adatto!"
	zgo2.language["StartPoint"] = "Imposta Punto di Partenza"
	zgo2.language["EndPoint"] = "Imposta Punto Finale"
	zgo2.language["Cancel"] = "Annulla"
	zgo2.language["Confirm"] = "Conferma"
	zgo2.language["Connect"] = "Collega"
	zgo2.language["Disconnect"] = "Scollega"
	zgo2.language["Light Color"] = "Colore Luminoso"
	zgo2.language["Logbook"] = "Registro"
	zgo2.language["Logbook_share_tooltip"] = "Condividi il registro di bordo con un altro giocatore. (I suoi dati del registro verranno aggiunti al tuo)"
	zgo2.language["Logbook_reset_tooltip"] = "Reimposta i tuoi dati salvati."
	zgo2.language["Share"] = "Condividi"
	zgo2.language["Amount"] = "Quantità"
	zgo2.language["Expenses"] = "Spese"
	zgo2.language["Earnings"] = "Guadagni"
	zgo2.language["Shipping Cost"] = "Costo di Spedizione"
	zgo2.language["Dryline Rope"] = "Corda per Asciugatura"
	zgo2.language["Choose Mule"] = "Scegli la Mula"
	zgo2.language["Speed"] = "Velocità"
	zgo2.language["Spillage"] = "Perdita"
	zgo2.language["Choose"] = "Scegli"
	zgo2.language["NotEnoughMoney"] = "Non hai abbastanza denaro!"
	zgo2.language["Export"] = "Esporta"
	zgo2.language["Export_tooltip"] = "Esporta l'erba verso un altro mercato usando la mula selezionata."
	zgo2.language["Select Destination"] = "Seleziona Destinazione"
	zgo2.language["Start"] = "Inizia"
	zgo2.language["km"] = "km"
	zgo2.language["Contracts"] = "Contratti"
	zgo2.language["Fee"] = "Tariffa"
	zgo2.language["transfer_limit"] = "Limite di trasferimento raggiunto!"
	zgo2.language["no_selection"] = "Niente selezionato!"
	zgo2.language["invalid_cargo_destination"] = "Il tuo carico è già lì!"
	zgo2.language["cargo_export_tooltip"] = "Esporta il carico selezionato verso un altro mercato."
	zgo2.language["cargo_sell_tooltip"] = "Vendi il carico selezionato sul mercato attuale."
	zgo2.language["Sell"] = "Vendi"
	zgo2.language["NoCargo"] = "[ Nessun carico ]"
	zgo2.language["Select Amount"] = "Seleziona Quantità"
	zgo2.language["California"] = "California"
	zgo2.language["Jamaica"] = "Giamaica"
	zgo2.language["Amsterdam"] = "Amsterdam"
	zgo2.language["Tokyo"] = "Tokyo"
	zgo2.language["Sydney"] = "Sydney"
	zgo2.language["Taiwan"] = "Taiwan"
	zgo2.language["Tansania"] = "Tanzania"
	zgo2.language["Chile"] = "Cile"
	zgo2.language["Paris"] = "Parigi"
	zgo2.language["Kiev"] = "Kiev"
	zgo2.language["Moscow"] = "Mosca"
	zgo2.language["New York"] = "New York"
	zgo2.language["Beijing"] = "Pechino"
	zgo2.language["Grow Time"] = "Tempo di Crescita"
	zgo2.language["Harvest Amount"] = "Quantità di Raccolto"
	zgo2.language["Speed Boost"] = "Incremento di Velocità"
	zgo2.language["Harvest Boost"] = "Incremento di Raccolto"
	zgo2.language["Capacity"] = "Capacità"
	zgo2.language["RefillRate"] = "Tasso di Ricarica"
	zgo2.language["Fuel Capacity"] = "Capacità di Carburante"
	zgo2.language["PowerRate"] = "Tasso di Potenza"
	zgo2.language["Purchase"] = "Acquista"
	zgo2.language["PotsToRackRequierment"] = "I vasi devono essere posizionati su uno scaffale o in una tenda!"
	zgo2.language["LampsToTentRequierment"] = "Questa lampada può essere posizionata solo in una tenda!"
	zgo2.language["MotorToClipper"] = "Questo può essere installato solo nella tagliaerba!"
	zgo2.language["BulbToSodiumLamp"] = "Questo può essere installato solo nelle lampade al sodio!"
	zgo2.language["BatteryToMachine"] = "Questo può essere installato solo sulle lampade o sulla tagliaerba!"
	zgo2.language["ClipperNeedsMotor"] = "È necessario prima un aggiornamento del motore!"
	zgo2.language["Weed Dealer"] = "Venditore di Erba"
	zgo2.language["Export Manager"] = "Responsabile dell'Esportazione"
	zgo2.language["Cargo Info"] = "Informazioni sul Carico"
	zgo2.language["Cargo Info Tooltip"] = "Mostra quali carichi sei autorizzato a vendere qui."
	zgo2.language["Request Pickup"] = "Richiesta di Ritiro"
	zgo2.language["Request Pickup Tooltip"] = "Invia le tue merci al mercato globale."
	zgo2.language["Marketplace"] = "Mercato"
	zgo2.language["Marketplace Tooltip"] = "Apri la mappa del mercato"
	zgo2.language["Buy Bongs"] = "Compra Bong"
	zgo2.language["Buy Bongs Tooltip"] = "Apri il negozio di Bong"
	zgo2.language["Quick Sell"] = "Vendita Rapida"
	zgo2.language["Quick Sell Tooltip"] = "Vendi direttamente piccole quantità di erba."
	zgo2.language["Bongs"] = "Bong"
	zgo2.language["Quick Sell Cooldown"] = "Non posso ora, torna più tardi!"
	zgo2.language["NoCargoToSell"] = "[ Nessun carico da vendere ]"
	zgo2.language["Quick Sell Failed"] = "Torna quando hai qualcosa per me!"
	zgo2.language["RequestPickup_failed"] = "Non ho punti di ritiro liberi al momento, torna più tardi!"
	zgo2.language["RequestPickup_failed02"] = "Ti ho già assegnato un punto di ritiro!"
	zgo2.language["RequestPickup_accepted"] = "Consegna le tue merci al punto indicato affinché le mie mule possano prenderle!"
	zgo2.language["RequestPickup_completed"] = "Le tue merci sono state trasferite con successo a $Location"
	zgo2.language["Drop"] = "Deposito"
	zgo2.language["Packer_NeedMoreWeed"] = "Serve più erba!"
	zgo2.language["Plant Selection"] = "Selezione Piante"
	zgo2.language["Plant Editor"] = "Editor di Piante"
	zgo2.language["MoneyPer"] = "Denaro per $Unit:"
	zgo2.language["Grow Stats"] = "Statistiche di Crescita"
	zgo2.language["Water"] = "Acqua"
	zgo2.language["RequiereLightcolor"] = "Richiede un Colore Luminoso"
	zgo2.language["Lightcolor"] = "Colore Luminoso"
	zgo2.language["Weed Stats"] = "Statistiche dell'Erba"
	zgo2.language["THC"] = "THC"
	zgo2.language["Gradient"] = "Gradiente"
	zgo2.language["Dots"] = "Punti"
	zgo2.language["ZickZack"] = "ZigZag"
	zgo2.language["Sphere"] = "Sfera"
	zgo2.language["Polygon"] = "Poligono"
	zgo2.language["Pyramid"] = "Piramide"
	zgo2.language["Star"] = "Stella"
	zgo2.language["Stripes"] = "Strisce"
	zgo2.language["Weave"] = "Intreccio"
	zgo2.language["Pot Selection"] = "Selezione Vasi"
	zgo2.language["Pot Editor"] = "Editor di Vasi"
	zgo2.language["Grow Boost"] = "Incremento di Crescita"
	zgo2.language["Hose Connection"] = "Collegamento Tubo"
	zgo2.language["Harvest Ready"] = "Raccolto Pronto"
	zgo2.language["Missing Light!"] = "Luce Mancante!"
	zgo2.language["Wrong Color!"] = "Colore Errato!"
	zgo2.language["Overheat!"] = "Sovraccarico!"
	zgo2.language["Is cramped!"] = "È ristretto!"
	zgo2.language["Missing Water!"] = "Mancanza d'Acqua!"
	zgo2.language["ConnectionLimitReached"] = "Limite di Connessione Raggiunto!"
	zgo2.language["Plant"] = "Pianta"
	zgo2.language["PotMissingRack"] = "I vasi devono essere posizionati prima su uno scaffale o in una tenda!"
	zgo2.language["Seeds"] = "Semi"
	zgo2.language["Soil"] = "Terra"
	zgo2.language["Jar Crate"] = "Cassa di Barattoli"
	zgo2.language["Drying Line"] = "Linea di Asciugatura"
	zgo2.language["Weed Clipper"] = "Tagliaerba"
	zgo2.language["Weed Clipper - Motor"] = "Tagliaerba - Motore"
	zgo2.language["Weed Packer"] = "Impacchettatrice di Erba"
	zgo2.language["Palette"] = "Paletta"
	zgo2.language["Jar"] = "Barattolo"
	zgo2.language["Transport Crate"] = "Cassa di Trasporto"
	zgo2.language["Log Book"] = "Registro di Bordo"
	zgo2.language["Water Pump"] = "Pompa dell'Acqua"
	zgo2.language["Battery"] = "Batteria"
	zgo2.language["Fuel"] = "Carburante"
	zgo2.language["Sodium Bulb"] = "Lampadina al Sodio"
	zgo2.language["No free socket found!"] = "Nessuna presa libera trovata!"
	zgo2.language["Place"] = "Posiziona"
	zgo2.language["Generator - Small"] = "Generatore - Piccolo"
	zgo2.language["Generator - Large"] = "Generatore - Grande"
	zgo2.language["Sodium - Small"] = "Sodio - Piccolo"
	zgo2.language["Sodium - Medium"] = "Sodio - Medio"
	zgo2.language["Sodium - Big"] = "Sodio - Grande"
	zgo2.language["LED - Small"] = "LED - Piccolo"
	zgo2.language["LED - Medium"] = "LED - Medio"
	zgo2.language["LED - Big"] = "LED - Grande"
	zgo2.language["Tent - Sodium"] = "Tenda - Sodio"
	zgo2.language["Tent - LED"] = "Tenda - LED"
	zgo2.language["Rack"] = "Scaffale"
	zgo2.language["Tent - Small"] = "Tenda - Piccola"
	zgo2.language["Tent - Big"] = "Tenda - Grande"
	zgo2.language["Watertank - Small"] = "Serbatoio d'Acqua - Piccolo"
	zgo2.language["Watertank - Big"] = "Serbatoio d'Acqua - Grande"

	-- 1.0.1
    zgo2.language["DryFirst"] = "Il ramo di erba deve essere asciugato prima!"

    -- 1.1.0
    zgo2.language["Remove"] = "Rimuovi"
    zgo2.language["DoobyTable"] = "Tavolo Dooby"

	-- 1.2.0
	zgo2.language["Spawnlimit"] = "Limite di generazione raggiunto!"
	zgo2.language["DisplaySplicedPlantConfigs"] = "Mostra le configurazioni di piante intrecciate"
	zgo2.language["Created by"] = "Creato da"
	zgo2.language["InvalidPlantData"] = "Questi dati sull'erba non esistono più."
	zgo2.language["SplicerNotEnoughData"] = "Dati insufficienti sull'erba!"
	zgo2.language["InvalidName"] = "Nome non valido!"
	zgo2.language["NameToShort"] = "Nome troppo corto!"
	zgo2.language["NameToLong"] = "Nome troppo lungo!"
	zgo2.language["EnterPlantName"] = "Inserisci il nome della pianta"
	zgo2.language["Splice"] = "Unire"
	zgo2.language["Splicer"] = "Unione"
	zgo2.language["Splicing"] = "Unendo"
	zgo2.language["ToomanyPlants"] = "Ci sono troppe piante diverse esistenti al momento!"
	zgo2.language["Tryagainlater"] = "Riprova più tardi."

	-- 1.2.1
	zgo2.language["Cooldown"] = "Tempo di attesa"
	zgo2.language["Chooseposition"] = "Scegli la posizione"

	-- 1.3.0
    zgo2.language["Mixer"] = "Miscelatore"
    zgo2.language["Oven"] = "Forno"

	-- 1.3.7
	zgo2.language["Randomize Color"] = "Colore Casuale"

	-- 1.4.0
	zgo2.language["Backpack"] = "Zaino"
	zgo2.language["Deletion"] = "Cancellazione"
	zgo2.language["SeedLibary"] = "Libreria di Semi"
	zgo2.language["seedlibary_reset_tooltip"] = "Reimposta manualmente il timer di inattività per tutti i tuoi semi di erba intrecciati che sono conservati qui."

	-- 1.4.1
	zgo2.language["Backpack_pickup_blocked"] = "Questa classe di entità è bloccata!"
    zgo2.language["Backpack_pickup_notowner"] = "Non sei il proprietario di questo!"
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_pl.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

//Translated by Heretic Anthem - https://steamcommunity.com/id/ame0nna > https://www.gmodstore.com/users/76561198148198630

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "pl" then
	zgo2.language[ "Close" ] = "Zamknąć"
	zgo2.language[ "Back" ] = "Wroć"
	zgo2.language[ "Delete" ] = "Usunąć"
	zgo2.language[ "Save" ] = "Zapisz"
	zgo2.language[ "Edit" ] = "Edytować"
	zgo2.language[ "confirm_delete" ] = "Usunąć?"
	zgo2.language[ "confirm_duplicate" ] = "Duplikować?"
	zgo2.language[ "Duplicate" ] = "Duplikat"
	zgo2.language[ "ClipboardTooltip" ] = "Skopiować do schowka"
	zgo2.language[ "Create" ] = "Utworzyć"
	zgo2.language[ "Randomize" ] = "Random"
	zgo2.language[ "Randomize Style" ] = "Randomnuj Styl"
	zgo2.language[ "Randomizing" ] = "Randomize..."
	zgo2.language[ "Price" ] = "Cena"
	zgo2.language[ "Capacity" ] = "Pojemność"
	zgo2.language[ "Name" ] = "Imie"
	zgo2.language[ "Rank Restriction" ] = "Ograniczenie rangi"
	zgo2.language[ "Job Restriction" ] = "Ograniczenia pracy"
	zgo2.language[ "Basic" ] = "Podstawowy"
	zgo2.language[ "Main" ] = "Główny"
	zgo2.language[ "Mesh" ] = "Siatka"
	zgo2.language[ "Color" ] = "Kolor"
	zgo2.language[ "Image" ] = "Obraz"
	zgo2.language[ "Shine" ] = "Połysk"
	zgo2.language[ "Exponent" ] = "Wyraziciel"
	zgo2.language[ "Boost" ] = "Wzmocnienie"
	zgo2.language[ "Tint" ] = "Odcień"
	zgo2.language[ "Fresnel" ] = "Fresnela"
	zgo2.language[ "PositionX" ] = "PozycjaX"
	zgo2.language[ "PositionY" ] = "PozycjaY"
	zgo2.language[ "Scale" ] = "Skala"
	zgo2.language[ "Color01" ] = "Kolor01"
	zgo2.language[ "Color02" ] = "Kolor02"
	zgo2.language[ "Stat Editor" ] = "Edycja statystyk"
	zgo2.language[ "Seed Editor" ] = "Edycja nasion"
	zgo2.language[ "Effect Editor" ] = "Edycja efektów"
	zgo2.language[ "Width" ] = "Szerokość"
	zgo2.language[ "Height" ] = "Wzrost"
	zgo2.language[ "Style - Stem" ] = "Styl - Trzon"
	zgo2.language[ "Style - Leaf01" ] = "Styl - Liść01"
	zgo2.language[ "Style - Leaf02" ] = "Styl - Liść02"
	zgo2.language[ "Style - Bud" ] = "Styl - Zarodek"
	zgo2.language[ "Style - Hair" ] = "Styl - Włosy"
	zgo2.language[ "Title" ] = "Tytuł"
	zgo2.language[ "Display" ] = "Wyświetlacz" -- if its mean Monitor to PC - leave as is. If its mean like a exapmle display text - edit it to "Pokazać"
	zgo2.language[ "Imgur" ] = "Imgur"
	zgo2.language[ "ImgurID" ] = "ImgurID"
	zgo2.language[ "Texture" ] = "Tekstura"
	zgo2.language[ "Alpha" ] = "Alfa"
	zgo2.language[ "Spin - Speed" ] = "Spin - Szybkośc"
	zgo2.language[ "Spin - Step" ] = "Spin - Krok"
	zgo2.language[ "Blink - Interval" ] = "Miganie — Interwał"
	zgo2.language[ "Blink - Min" ] = "Miganie - Min"
	zgo2.language[ "Blink - Max" ] = "Miganie - Maks"
	zgo2.language[ "Bounce - Interval" ] = "Odbicie — Interwał"
	zgo2.language[ "Bounce - Min" ] = "Odbicie - Min"
	zgo2.language[ "Bounce - Max" ] = "Odbicie - Maks"
	zgo2.language[ "Warp (Normalmap Refraction)" ] = "Osnowa (Normalmap refrakcja)"
	zgo2.language[ "Refraction" ] = "Refrakcja"
	zgo2.language[ "Blur" ] = "Plama"
	zgo2.language[ "Bloom" ] = "Kwitnąć"
	zgo2.language[ "Darken" ] = "Zaciemniać"
	zgo2.language[ "Multiply" ] = "Mnożenie"
	zgo2.language[ "SizeX" ] = "RozmiarX"
	zgo2.language[ "SizeY" ] = "RozmiarY"
	zgo2.language[ "Passes" ] = "Podanie"
	zgo2.language[ "ColorMultiply" ] = "Mnożenie kolorów"
	zgo2.language[ "Ranks" ] = "Ranki"
	zgo2.language[ "Jobs" ] = "Pracy"
	zgo2.language[ "Add Item" ] = "Dodać Przedmiot"
	zgo2.language[ "Motion Blur" ] = "Rozmycie w ruchu"
	zgo2.language[ "AddAlpha" ] = "DodaćAlfa"
	zgo2.language[ "DrawAlpha" ] = "RysuwaćAlfa"
	zgo2.language[ "Delay" ] = "Opóźnienie"
	zgo2.language[ "Music File" ] = "Plik muzyczny"
	zgo2.language[ "Music Libary" ] = "Biblioteka muzyczna"
	zgo2.language[ "Invalid File" ] = "Niepoprawny plik!"
	zgo2.language[ "Play" ] = "Włącz się"
	zgo2.language[ "Stop" ] = "Stop"
	zgo2.language[ "BlendMode" ] = "Tryb mieszania"
	zgo2.language[ "ClipboardNotify" ] = "Dane skopiowane do schowka!"
	zgo2.language[ "Yes" ] = "Tak"
	zgo2.language[ "No" ] = "Nie"
	zgo2.language[ "Cached Images" ] = "Obrazy w pamięci podręcznej"
	zgo2.language[ "Loading" ] = "Ładowanie"
	zgo2.language[ "Audio" ] = "Audio"
	zgo2.language[ "Bong Selection" ] = "Wybór Bonga"
	zgo2.language[ "Bong Editor" ] = "Edycja Bonga"
	zgo2.language[ "Missing Weed" ] = "Brak marihuany!"
	zgo2.language[ "Missing Jar" ] = "Brak słoiku!"
	zgo2.language[ "WrongWeedTypeJar" ] = "Wrong weed type in jar!"
	zgo2.language[ "WrongJob" ] = "Nieprawidłowa praca!"
	zgo2.language[ "WrongRank" ] = "Nieprawidłowy rang!"
	zgo2.language[ "StartPoint" ] = "Ustaw punkt startowy"
	zgo2.language[ "EndPoint" ] = "Ustaw punkt końcowy"
	zgo2.language[ "Cancel" ] = "Anuluj"
	zgo2.language[ "Confirm" ] = "Potwierdzić"
	zgo2.language[ "Connect" ] = "Łączyć"
	zgo2.language[ "Disconnect" ] = "Odłączyć"
	zgo2.language[ "Light Color" ] = "Jasny kolor"
	zgo2.language[ "Logbook" ] = "Logbook"
	zgo2.language[ "Logbook_share_tooltip" ] = "Share Logbook with another player. (His / Her log data will be added to your Logbook)"
	zgo2.language[ "Logbook_reset_tooltip" ] = "Resets your logged data."
	zgo2.language[ "Share" ] = "Dzielić"
	zgo2.language[ "Amount" ] = "Ilość"
	zgo2.language[ "Expenses" ] = "Wydatki"
	zgo2.language[ "Earnings" ] = "Zarobek"
	zgo2.language[ "Shipping Cost" ] = "Koszt wysyłki"
	zgo2.language[ "Dryline Rope" ] = "Lina sucha"
	zgo2.language[ "Choose Mule" ] = "Wybierz Muła"
	zgo2.language[ "Speed" ] = "Szybkośc"
	zgo2.language[ "Spillage" ] = "Rozlanie"
	zgo2.language[ "Choose" ] = "Wybierz"
	zgo2.language[ "NotEnoughMoney" ] = "Nie masz wystarczająco pieniędzy!"
	zgo2.language[ "Export" ] = "Eksport"
	zgo2.language[ "Export_tooltip" ] = "Wyeksportuj marihuany na inny rynek za pomocą wybranego muła."
	zgo2.language[ "Select Destination" ] = "Wybierz miejsce docelowe"
	zgo2.language[ "Start" ] = "Start"
	zgo2.language[ "km" ] = "km"
	zgo2.language[ "Contracts" ] = "Kontrakty"
	zgo2.language[ "Fee" ] = "Taksa"
	zgo2.language[ "transfer_limit" ] = "Osiągnięto limit transferu!"
	zgo2.language[ "no_selection" ] = "Niczego nie wybrano!"
	zgo2.language[ "invalid_cargo_destination" ] = "Twój ładunek już tutaj jest!"
	zgo2.language[ "cargo_export_tooltip" ] = "Eksportuj wybrany ładunek na inny rynek."
	zgo2.language[ "cargo_sell_tooltip" ] = "Sprzedaj wybrany ładunek na aktualnym rynke."
	zgo2.language[ "Sell" ] = "Sprzedać"
	zgo2.language[ "NoCargo" ] = "[ Brak ładunku ]"
	zgo2.language[ "Select Amount" ] = "Wybierz kwotę"
	zgo2.language[ "California" ] = "Kalifornia"
	zgo2.language[ "Jamaica" ] = "Jamajca"
	zgo2.language[ "Amsterdam" ] = "Amsterdam"
	zgo2.language[ "Tokyo" ] = "Tokio"
	zgo2.language[ "Sydney" ] = "Sydnej"
	zgo2.language[ "Taiwan" ] = "Tajwan"
	zgo2.language[ "Tansania" ] = "Tanzania"
	zgo2.language[ "Chile" ] = "Chile"
	zgo2.language[ "Paris" ] = "Paryż"
	zgo2.language[ "Kiev" ] = "Kijów"
	zgo2.language[ "Moscow" ] = "Moskwa"
	zgo2.language[ "New York" ] = "Nowy Jork"
	zgo2.language[ "Beijing" ] = "Beijing"
	zgo2.language[ "Grow Time" ] = "Czas wzrostu"
	zgo2.language[ "Harvest Amount" ] = "Ilość zbiorów"
	zgo2.language[ "Speed Boost" ] = "Wzmocnienie prędkości"
	zgo2.language[ "Harvest Boost" ] = "Wzmocnienie zbiorów"
	zgo2.language[ "Capacity" ] = "Pojemność"
	zgo2.language[ "RefillRate" ] = "Szybkość uzupełniania"
	zgo2.language[ "Fuel Capacity" ] = "Pojemność paliwa"
	zgo2.language[ "PowerRate" ] = "WspółczynnikMocy"
	zgo2.language[ "Purchase" ] = "Kupić"
	zgo2.language[ "PotsToRackRequierment" ] = "Doniczki należy postawić na stojaku lub w namiocie!"
	zgo2.language[ "LampsToTentRequierment" ] = "Tę lampy można umieścić tylko w namiocie!"
	zgo2.language[ "MotorToClipper" ] = "Można go zainstalować tylko w maszynce do strzyżenia marihuany!"
	zgo2.language[ "BulbToSodiumLamp" ] = "Można go zainstalować tylko w lampach sodowych!"
	zgo2.language[ "BatteryToMachine" ] = "Można go zainstalować tylko na lampach lub maszynce do strzyżenia marihuany!"
	zgo2.language[ "ClipperNeedsMotor" ] = "Najpierw wymagana jest aktualizacja silnika!"
	zgo2.language[ "Weed Dealer" ] = "Sprzedawca marihuany"
	zgo2.language[ "Export Manager" ] = "Kierownik eksportu" -- manager is who? if yes - leave it. if is a export editor - edit to "Edycja Eksportu"
	zgo2.language[ "Cargo Info" ] = "Informacje o ładunku"
	zgo2.language[ "Cargo Info Tooltip" ] = "Pokazuje, jaki ładunek możesz tutaj sprzedać."
	zgo2.language[ "Request Pickup" ] = "Poproś o odbiór"
	zgo2.language[ "Request Pickup Tooltip" ] = "Wyślij swoje towary na rynek globalny."
	zgo2.language[ "Marketplace" ] = "Plac targowy"
	zgo2.language[ "Marketplace Tooltip" ] = "Otwórz mapę Rynku"
	zgo2.language[ "Buy Bongs" ] = "Kup bonga"
	zgo2.language[ "Buy Bongs Tooltip" ] = "Otwiera sklep z bongami"
	zgo2.language[ "Quick Sell" ] = "Szybka sprzedaż"
	zgo2.language[ "Quick Sell Tooltip" ] = "Sprzedawaj bezpośrednio małe ilości marihuany."
	zgo2.language[ "Bongs" ] = "Bongi"
	zgo2.language[ "Quick Sell Cooldown" ] = "Nie mogę teraz. Wróć później!"
	zgo2.language[ "NoCargoToSell" ] = "[ Brak ładunku do sprzedania ]"
	zgo2.language[ "Quick Sell Failed" ] = "Wracaj, gdy coś dla mnie masz!"
	zgo2.language[ "RequestPickup_failed" ] = "Obecnie nie mam żadnego darmowego punktu zrzutu, wróć później!"
	zgo2.language[ "RequestPickup_failed02" ] = "Przydzieliłem Ci już punkt zrzutu!"
	zgo2.language[ "RequestPickup_accepted" ] = "Dostarcz swoje towary we wskazane miejsce, aby moje muły mogły go odebrać!"
	zgo2.language[ "RequestPickup_completed" ] = "Twoje towary zostały pomyślnie przeniesione do $Location"
	zgo2.language[ "Drop" ] = "Wyrzuć"
	zgo2.language[ "Packer_NeedMoreWeed" ] = "Wymagane więcej marihuany!"
	zgo2.language[ "Plant Selection" ] = "Wybór roślin"
	zgo2.language[ "Plant Editor" ] = "Edycja roślin"
	zgo2.language[ "MoneyPer" ] = "Pieniądze za $Unit :"
	zgo2.language[ "Grow Stats" ] = "Statystyki wzrostu"
	zgo2.language[ "Water" ] = "Woda"
	zgo2.language[ "RequiereLightcolor" ] = "Wymagaj jasnego koloru"
	zgo2.language[ "Lightcolor" ] = "Jasny kolor"
	zgo2.language[ "Weed Stats" ] = "Statystyki marihuany"
	zgo2.language[ "THC" ] = "THC"
	zgo2.language[ "Gradient" ] = "Gradient"
	zgo2.language[ "Dots" ] = "Kropki"
	zgo2.language[ "ZickZack" ] = "ZickZack"
	zgo2.language[ "Sphere" ] = "Kula"
	zgo2.language[ "Polygon" ] = "Wielokąt"
	zgo2.language[ "Pyramid" ] = "Piramida"
	zgo2.language[ "Star" ] = "Gwiazda"
	zgo2.language[ "Stripes" ] = "Paski"
	zgo2.language[ "Weave" ] = "Tkać"
	zgo2.language[ "Pot Selection" ] = "Wybór garnków"
	zgo2.language[ "Pot Editor" ] = "Edycja garnków"
	zgo2.language[ "Grow Boost" ] = "Wzmocnij wzrost"
	zgo2.language[ "Hose Connection" ] = "Przyłącze węża"
	zgo2.language[ "Harvest Ready" ] = "Gotowe do zbiorów"
	zgo2.language[ "Missing Light!" ] = "Brak światła!"
	zgo2.language[ "Wrong Color!" ] = "Zły kolor!"
	zgo2.language[ "Overheat!" ] = "Przegrzać!"
	zgo2.language[ "Is cramped!" ] = "Jest ciasno!"
	zgo2.language[ "Missing Water!" ] = "Brak wody!"
	zgo2.language[ "ConnectionLimitReached" ] = "Osiągnięto limit połączenia!"
	zgo2.language[ "Plant" ] = "Roślina"
	zgo2.language[ "PotMissingRack" ] = "Doniczki należy najpierw postawić na stojaku lub w namiocie!"
	zgo2.language[ "Seeds" ] = "Nasiona"
	zgo2.language[ "Soil" ] = "Grunt"
	zgo2.language[ "Jar Crate" ] = "Skrzynia słoika"
	zgo2.language[ "Drying Line" ] = "Linia do suszenia"
	zgo2.language[ "Weed Clipper" ] = "Clipper marihuany"
	zgo2.language[ "Weed Clipper - Motor" ] = "Clipper marihuany - Silnik"
	zgo2.language[ "Weed Packer" ] = "Pakowacz marihuany"
	zgo2.language[ "Palette" ] = "Paleta"
	zgo2.language[ "Jar" ] = "Słoik"
	zgo2.language[ "Transport Crate" ] = "Skrzynia transportowa"
	zgo2.language[ "Log Book" ] = "Log Book"
	zgo2.language[ "Water Pump" ] = "Pompa wodna"
	zgo2.language[ "Battery" ] = "Bateria"
	zgo2.language[ "Fuel" ] = "Paliwo"
	zgo2.language[ "Sodium Bulb" ] = "Żarówka sodowa"
	zgo2.language[ "No free socket found!" ] = "Nie znaleziono wolnego gniazda!"
	zgo2.language[ "Place" ] = "Miejsce"
	zgo2.language[ "Generator - Small" ] = "Generator - Mały"
	zgo2.language[ "Generator - Large" ] = "Generator - Duży"
	zgo2.language[ "Sodium - Small" ] = "Sód - Mały"
	zgo2.language[ "Sodium - Medium" ] = "Sód - Średni"
	zgo2.language[ "Sodium - Big" ] = "Sód - Duży"
	zgo2.language[ "LED - Small" ] = "LED - Mały"
	zgo2.language[ "LED - Medium" ] = "LED - Średni"
	zgo2.language[ "LED - Big" ] = "LED - Duży"
	zgo2.language[ "Tent - Sodium" ] = "Namiot - Sód"
	zgo2.language[ "Tent - LED" ] = "Namiot - LED"
	zgo2.language[ "Rack" ] = "Stojak"
	zgo2.language[ "Tent - Small" ] = "Namiot - Mały"
	zgo2.language[ "Tent - Big" ] = "Namiot - Duży"
	zgo2.language[ "Watertank - Small" ] = "ZbiornikWodny - Mały"
	zgo2.language[ "Watertank - Big" ] = "ZbiornikWodny - Duży"

	-- 1.0.1
	zgo2.language[ "DryFirst" ] = "Najpierw trzeba wysuszyć gałąź marihuany!"

	-- 1.1.0
	zgo2.language[ "Remove" ] = "Remove"
	zgo2.language[ "DoobyTable" ] = "DoobyTable"

	-- 1.2.0
	zgo2.language["Spawnlimit"] = "Spawnlimit reached!"
	zgo2.language["DisplaySplicedPlantConfigs"] = "Display spliced plant configs"
	zgo2.language["Created by"] = "Created by"
	zgo2.language["InvalidPlantData"] = "This weed data does not exist anymore."
	zgo2.language["SplicerNotEnoughData"] = "Not enough weed data!"
	zgo2.language["InvalidName"] = "Invalid name!"
	zgo2.language["NameToShort"] = "Name to short!"
	zgo2.language["NameToLong"] = "Name to long!"
	zgo2.language["EnterPlantName"] = "Enter plant name"
	zgo2.language["Splice"] = "Splice"
	zgo2.language["Splicer"] = "Splicer"
	zgo2.language["Splicing"] = "Splicing"
	zgo2.language["ToomanyPlants"] = "Too many different plants exist at the moment!"
	zgo2.language["Tryagainlater"] = "Try again later."


	-- 1.2.1
	zgo2.language["Cooldown"] = "Cooldown"
	zgo2.language["Chooseposition"] = "Choose position"

	-- 1.3.0
	zgo2.language["Mixer"] = "Mixer"
	zgo2.language["Oven"] = "Oven"

	-- 1.3.7
	zgo2.language[ "Randomize Color" ] = "Randomize Color"

	-- 1.4.0
	zgo2.language[ "Backpack" ] = "Backpack"
	zgo2.language[ "Deletion" ] = "Deletion"
	zgo2.language[ "SeedLibary" ] = "SeedLibary"
	zgo2.language["seedlibary_reset_tooltip"] = "Manually resets the inactivity timer for all your spliced weed seeds which are stored in here."

	-- 1.4.1
	zgo2.language[ "Backpack_pickup_blocked" ] = "This entity class is being blocked!"
	zgo2.language[ "Backpack_pickup_notowner" ] = "You dont own this!"
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_ptbr.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "ptbr" then
    zgo2.language[ "Close" ] = "Fechar"
    zgo2.language[ "Back" ] = "Voltar"
    zgo2.language[ "Delete" ] = "Deletar"
    zgo2.language[ "Save" ] = "Salvar"
    zgo2.language[ "Edit" ] = "Editar"
    zgo2.language[ "confirm_delete" ] = "Deletar?"
    zgo2.language[ "confirm_duplicate" ] = "Duplicar?"
    zgo2.language[ "Duplicate" ] = "Duplicar"
    zgo2.language[ "ClipboardTooltip" ] = "Copiar para área de transferência"
    zgo2.language[ "Create" ] = "Criar"
    zgo2.language[ "Randomize" ] = "Aleatório"
    zgo2.language[ "Randomize Style" ] = "Estilo aleatório"
    zgo2.language[ "Randomizing" ] = "Randomizando..."
    zgo2.language[ "Price" ] = "Preço"
    zgo2.language[ "Capacity" ] = "Capacidade"
    zgo2.language[ "Name" ] = "Nome"
    zgo2.language[ "Rank Restriction" ] = "Restrição de nível"
    zgo2.language[ "Job Restriction" ] = "Restrição de Job"
    zgo2.language[ "Basic" ] = "Basico"
    zgo2.language[ "Main" ] = "Principal"
    zgo2.language[ "Mesh" ] = "malha"
    zgo2.language[ "Color" ] = "Cor"
    zgo2.language[ "Image" ] = "Imagem"
    zgo2.language[ "Shine" ] = "Brilho"
    zgo2.language[ "Exponent" ] = "Exponente"
    zgo2.language[ "Boost" ] = "Impulso"
    zgo2.language[ "Tint" ] = "Tinta"
    zgo2.language[ "Fresnel" ] = "Fresnel"
    zgo2.language[ "PositionX" ] = "PosiçãoX"
    zgo2.language[ "PositionY" ] = "PosiçãoY"
    zgo2.language[ "Scale" ] = "Escala"
    zgo2.language[ "Color01" ] = "Cor01"
    zgo2.language[ "Color02" ] = "Cor02"
    zgo2.language[ "Stat Editor" ] = "Editor de Status"
    zgo2.language[ "Seed Editor" ] = "Editor de Semente"
    zgo2.language[ "Effect Editor" ] = "Editor de Efeito"
    zgo2.language[ "Width" ] = "Largura"
    zgo2.language[ "Height" ] = "Altura"
    zgo2.language[ "Style - Stem" ] = "Estilo - Stem"
    zgo2.language[ "Style - Leaf01" ] = "Estilo - Folha01"
    zgo2.language[ "Style - Leaf02" ] = "Estilo - Folha02"
    zgo2.language[ "Style - Bud" ] = "Estilo - Planta"
    zgo2.language[ "Style - Hair" ] = "Estilo - Cabelo"
    zgo2.language[ "Title" ] = "Título"
    zgo2.language[ "Display" ] = "Exibir"
    zgo2.language[ "Imgur" ] = "Imgur"
    zgo2.language[ "ImgurID" ] = "ImgurID"
    zgo2.language[ "Texture" ] = "Textura"
    zgo2.language[ "Alpha" ] = "Alpha"
    zgo2.language[ "Spin - Speed" ] = "Spin - Velocidade"
    zgo2.language[ "Spin - Step" ] = "Spin - Passo"
    zgo2.language[ "Blink - Interval" ] = "Piscar - Intervalo"
    zgo2.language[ "Blink - Min" ] = "Piscar - Minimo"
    zgo2.language[ "Blink - Max" ] = "Piscar - Máximo"
    zgo2.language[ "Bounce - Interval" ] = "Rebatir - Intervalo"
    zgo2.language[ "Bounce - Min" ] = "Bounce - Min"
    zgo2.language[ "Bounce - Max" ] = "Bounce - Max"
    zgo2.language[ "Warp (Normalmap Refraction)" ] = "Warp (refração de mapa normal)"
    zgo2.language[ "Refraction" ] = "Refração"
    zgo2.language[ "Blur" ] = "Desfoque"
    zgo2.language[ "Bloom" ] = "Bloom"
    zgo2.language[ "Darken" ] = "Escurecer"
    zgo2.language[ "Multiply" ] = "Multiplicar"
    zgo2.language[ "SizeX" ] = "TamanhoX"
    zgo2.language[ "SizeY" ] = "TamanhoY"
    zgo2.language[ "Passes" ] = "Passos"
    zgo2.language[ "ColorMultiply" ] = "Multiplicar Cor"
    zgo2.language[ "Ranks" ] = "Níveis"
    zgo2.language[ "Jobs" ] = "Jobs"
    zgo2.language[ "Add Item" ] = "Adicionar Item"
    zgo2.language[ "Motion Blur" ] = "Desfoque de Movimento"
    zgo2.language[ "AddAlpha" ] = "Adicionar Alpha"
    zgo2.language[ "DrawAlpha" ] = "Desenhar Alpha"
    zgo2.language[ "Delay" ] = "Atraso"
    zgo2.language[ "Music File" ] = "Arquivo de Música"
    zgo2.language[ "Music Libary" ] = "Biblioteca de Música"
    zgo2.language[ "Invalid File" ] = "Arquivo Inválido"
    zgo2.language[ "Play" ] = "Tocar"
    zgo2.language[ "Stop" ] = "Parar"
    zgo2.language[ "BlendMode" ] = "Modo de Mistura"
    zgo2.language[ "ClipboardNotify" ] = "Copiado para área de transferência"
    zgo2.language[ "Yes" ] = "Sim"
    zgo2.language[ "No" ] = "Não"
    zgo2.language[ "Cached Images" ] = "Imagens em Cache"
    zgo2.language[ "Loading" ] = "Carregando..."
    zgo2.language[ "Audio" ] = "Áudio"
    zgo2.language[ "Bong Selection" ] = "Seleção de Bong"
    zgo2.language[ "Bong Editor" ] = "Editor de Bong"
    zgo2.language[ "Missing Weed" ] = "Maconha faltando"
    zgo2.language[ "Missing Jar" ] = "Jarro faltando"
    zgo2.language[ "WrongWeedTypeJar" ] = "Tipo de Maconha errado para o Jarro"
    zgo2.language[ "WrongJob" ] = "Você não tem o trabalho correto para isso!"
    zgo2.language[ "WrongRank" ] = "Você não tem a classificação correta para isso!"
    zgo2.language[ "StartPoint" ] = "Ponto de Início"
    zgo2.language[ "EndPoint" ] = "Definir ponto final"
    zgo2.language[ "Cancel" ] = "Cancelar"
    zgo2.language[ "Confirm" ] = "Confirmar"
    zgo2.language[ "Connect" ] = "Conectar"
    zgo2.language[ "Disconnect" ] = "Desconectar"
    zgo2.language[ "Light Color" ] = "Cor da Luz"
    zgo2.language[ "Logbook" ] = "Livro de Registro"
    zgo2.language[ "Logbook_share_tooltip" ] = "Compartilhe Logbook com outro jogador. (Os dados de log dele/dela serão adicionados ao seu Logbook)"
    zgo2.language[ "Logbook_reset_tooltip" ] = "Redefine seus dados registrados."
    zgo2.language[ "Share" ] = "Compartilhar"
    zgo2.language[ "Amount" ] = "Quantidade"
    zgo2.language[ "Expenses" ] = "Despesas"
    zgo2.language[ "Earnings" ] = "Renda"
    zgo2.language[ "Shipping Cost" ] = "Custo de Envio"
    zgo2.language[ "Dryline Rope" ] = "Corda de Secagem"
    zgo2.language[ "Choose Mule" ] = "Escolha Mule"
    zgo2.language[ "Speed" ] = "Velocidade"
    zgo2.language[ "Spillage" ] = "Espalhar"
    zgo2.language[ "Choose" ] = "Escolha"
    zgo2.language[ "NotEnoughMoney" ] = "Você não tem dinheiro suficiente!"
    zgo2.language[ "Export" ] = "Exportar"
    zgo2.language[ "Export_tooltip" ] = "Exporte a erva para um mercado diferente usando a mula selecionada."
    zgo2.language[ "Select Destination" ] = "Selecione Destino"
    zgo2.language[ "Start" ] = "Iniciar"
    zgo2.language[ "km" ] = "km"
    zgo2.language[ "Contracts" ] = "Contratos"
    zgo2.language[ "Fee" ] = "Taxa"
    zgo2.language[ "transfer_limit" ] = "Limite de transferência atingido!"
    zgo2.language[ "no_selection" ] = "Nada selecionado!"
    zgo2.language[ "invalid_cargo_destination" ] = "Sua carga já está aqui!"
    zgo2.language[ "cargo_export_tooltip" ] = "Exporte a carga selecionada para um mercado diferente."
    zgo2.language[ "cargo_sell_tooltip" ] = "Venda a carga selecionada."
    zgo2.language[ "Sell" ] = "Vender"
    zgo2.language[ "NoCargo" ] = "[ Nenhuma Carga ]"
    zgo2.language[ "Select Amount" ] = "Selecione Quantidade"
    zgo2.language[ "California" ] = "California"
    zgo2.language[ "Jamaica" ] = "Jamaica"
    zgo2.language[ "Amsterdam" ] = "Amsterdam"
    zgo2.language[ "Tokyo" ] = "Tokyo"
    zgo2.language[ "Sydney" ] = "Sydney"
    zgo2.language[ "Taiwan" ] = "Taiwan"
    zgo2.language[ "Tansania" ] = "Tansania"
    zgo2.language[ "Chile" ] = "Chile"
    zgo2.language[ "Paris" ] = "Paris"
    zgo2.language[ "Kiev" ] = "Kiev"
    zgo2.language[ "Moscow" ] = "Moscow"
    zgo2.language[ "New York" ] = "New York"
    zgo2.language[ "Beijing" ] = "Beijing"
    zgo2.language[ "Grow Time" ] = "Tempo de Crescimento"
    zgo2.language[ "Harvest Amount" ] = "Quantidade de Recolhimento"
    zgo2.language[ "Speed Boost" ] = "Aumento de velocidade"
    zgo2.language[ "Harvest Boost" ] = "Impulso de colheita"
    zgo2.language[ "Capacity" ] = "Capacidade"
    zgo2.language[ "RefillRate" ] = "Taxa de Recarga"
    zgo2.language[ "Fuel Capacity" ] = "Capacidade de combustível"
    zgo2.language[ "PowerRate" ] = "Taxa de Potência"
    zgo2.language[ "Purchase" ] = "Comprar"
    zgo2.language[ "PotsToRackRequierment" ] = "Requerimento de Pote para Rack"
    zgo2.language[ "LampsToTentRequierment" ] = "Este candeeiro só pode ser colocado numa tenda!"
    zgo2.language[ "MotorToClipper" ] = "Este motor só pode ser colocado numa clipper!"
    zgo2.language[ "BulbToSodiumLamp" ] = "Isso só pode ser instalado em lâmpadas de sódio!"
    zgo2.language[ "BatteryToMachine" ] = "Isso só pode ser instalado em lâmpadas ou no cortador de ervas daninhas!"
    zgo2.language[ "ClipperNeedsMotor" ] = "Uma atualização do motor é necessária primeiro!"
    zgo2.language[ "Weed Dealer" ] = "Traficante de ervas daninhas"
    zgo2.language[ "Export Manager" ] = "Gerente de Exportação"
    zgo2.language[ "Cargo Info" ] = "Informações de Carga"
    zgo2.language[ "Cargo Info Tooltip" ] = "Mostra qual carga você tem permissão para vender aqui."
    zgo2.language[ "Request Pickup" ] = "Solicitar coleta"
    zgo2.language[ "Request Pickup Tooltip" ] = "Solicita a coleta de carga para você."
    zgo2.language[ "Marketplace" ] = "Mercado"
    zgo2.language[ "Marketplace Tooltip" ] = "Abre o mercado para comprar ou vender carga."
    zgo2.language[ "Buy Bongs" ] = "Compra Bongs"
    zgo2.language[ "Buy Bongs Tooltip" ] = "Abrir a loja de bongs"
    zgo2.language[ "Quick Sell" ] = "Venda Rápida"
    zgo2.language[ "Quick Sell Tooltip" ] = "Venda de pequenas quantidades de maconha diretamente."
    zgo2.language[ "Bongs" ] = "Bongs"
    zgo2.language[ "Quick Sell Cooldown" ] = "Eu não posso agora, volte mais tarde!"
    zgo2.language[ "NoCargoToSell" ] = "[ Sem carga para vender ]"
    zgo2.language[ "Quick Sell Failed" ] = "Volte quando tiver algo para mim!"
    zgo2.language[ "RequestPickup_failed" ] = "Eu não tenho nenhum ponto de entrega grátis no momento, volte mais tarde!"
    zgo2.language[ "RequestPickup_failed02" ] = "Já lhe atribuí um ponto de entrega!"
    zgo2.language[ "RequestPickup_accepted" ] = "Entregue suas mercadorias no local marcado para que minhas mulas possam buscá-las!"
    zgo2.language[ "RequestPickup_completed" ] = "Suas mercadorias foram movidas com sucesso para $Location"
    zgo2.language[ "Drop" ] = "Dropa"
    zgo2.language[ "Packer_NeedMoreWeed" ] = "Precisa de mais erva!"
    zgo2.language[ "Plant Selection" ] = "Seleção de Plantas"
    zgo2.language[ "Plant Editor" ] = "Editor de Plantas"
    zgo2.language[ "MoneyPer" ] = "Dinheiro por unidade $:"
    zgo2.language[ "Grow Stats" ] = "Estatísticas de Crescimento"
    zgo2.language[ "Water" ] = "Água"
    zgo2.language[ "RequiereLightcolor" ] = "Requer Cor clara"
    zgo2.language[ "Lightcolor" ] = "Cor clara"
    zgo2.language[ "Weed Stats" ] = "Status da erva"
    zgo2.language[ "THC" ] = "THC"
    zgo2.language[ "Gradient" ] = "Gradiente"
    zgo2.language[ "Dots" ] = "Pontos"
    zgo2.language[ "ZickZack" ] = "ZickZack"
    zgo2.language[ "Sphere" ] = "Esfera"
    zgo2.language[ "Polygon" ] = "Polígono"
    zgo2.language[ "Pyramid" ] = "Pirâmide"
    zgo2.language[ "Star" ] = "Estrela"
    zgo2.language[ "Stripes" ] = "Listras"
    zgo2.language[ "Weave" ] = "Tecer"
    zgo2.language[ "Pot Selection" ] = "Seleção    de Pote"
    zgo2.language[ "Pot Editor" ] = "Editor de Pote"
    zgo2.language[ "Grow Boost" ] = "Impulso de crescimento"
    zgo2.language[ "Hose Connection" ] = "Conexão de tubo"
    zgo2.language[ "Harvest Ready" ] = "Recolhimento pronto"
    zgo2.language[ "Missing Light!" ] = "Faltou Luz!"
    zgo2.language[ "Wrong Color!" ] = "Cor Errada!"
    zgo2.language[ "Overheat!" ] = "Aquecimento!"
    zgo2.language[ "Is cramped!" ] = "Está cheio!"
    zgo2.language[ "Missing Water!" ] = "Faltou Água!"
    zgo2.language[ "ConnectionLimitReached" ] = "Você atingiu o limite de conexões!"
    zgo2.language[ "Plant" ] = "Planta"
    zgo2.language[ "PotMissingRack" ] = "Os potes precisam ser colocados em um rack ou em uma tenda primeiro!"
    zgo2.language[ "Seeds" ] = "Sementes"
    zgo2.language[ "Soil" ] = "Solo"
    zgo2.language[ "Jar Crate" ] = "Caixa de jarros"
    zgo2.language[ "Drying Line" ] = "Linha de secagem"
    zgo2.language[ "Weed Clipper" ] = "Cortador de ervas daninhas"
    zgo2.language[ "Weed Clipper - Motor" ] = "Cortador de ervas daninhas - Motor"
    zgo2.language[ "Weed Packer" ] = "Pacotador de ervas daninhas"
    zgo2.language[ "Palette" ] = "Palette"
    zgo2.language[ "Jar" ] = "Jarro"
    zgo2.language[ "Transport Crate" ] = "Caixa de transporte"
    zgo2.language[ "Log Book" ] = "Livro de registro"
    zgo2.language[ "Water Pump" ] = "Bomba de água"
    zgo2.language[ "Battery" ] = "Bateria"
    zgo2.language[ "Fuel" ] = "Combustível"
    zgo2.language[ "Sodium Bulb" ] = "Bulbo de sodício"
    zgo2.language[ "No free socket found!" ] = "Nenhum socket livre encontrado!"
    zgo2.language[ "Place" ] = "Coloca"
    zgo2.language[ "Generator - Small" ] = "Gerador - Pequeno"
    zgo2.language[ "Generator - Large" ] = "Gerador - Grande"
    zgo2.language[ "Sodium - Small" ] = "Sódio - Pequeno"
    zgo2.language[ "Sodium - Medium" ] = "Sódio - Médio"
    zgo2.language[ "Sodium - Big" ] = "Sódio - Grande"
    zgo2.language[ "LED - Small" ] = "LED - Pequeno"
    zgo2.language[ "LED - Medium" ] = "LED - Médio"
    zgo2.language[ "LED - Big" ] = "LED - Grande"
    zgo2.language[ "Tent - Sodium" ] = "Tenda - Sódio"
    zgo2.language[ "Tent - LED" ] = "Tenda - LED"
    zgo2.language[ "Rack" ] = "Rack"
    zgo2.language[ "Tent - Small" ] = "Tenda - Pequena"
    zgo2.language[ "Tent - Big" ] = "Tenda - Grande"
    zgo2.language[ "Watertank - Small" ] = "Tanque de água - Pequeno"
    zgo2.language[ "Watertank - Big" ] = "Tanque de água - Grande"

    -- 1.0.1
    zgo2.language[ "DryFirst" ] = "Ramo de erva daninha precisa ser seco primeiro!"

	-- 1.1.0
	zgo2.language[ "Remove" ] = "Remover"
	zgo2.language[ "DoobyTable" ] = "DoobyTable"

	-- 1.2.0
	zgo2.language["Spawnlimit"] = "Limite de spawn alcançado!"
	zgo2.language["DisplaySplicedPlantConfigs"] = "Exibir configurações de planta emendada"
	zgo2.language["Created by"] = "Criado por"
	zgo2.language["InvalidPlantData"] = "Esses dados sobre ervas daninhas não existem mais."
	zgo2.language["SplicerNotEnoughData"] = "Dados insuficientes sobre ervas daninhas!"
	zgo2.language["InvalidName"] = "Nome inválido!"
	zgo2.language["NameToShort"] = "Nome para abreviar!"
	zgo2.language["NameToLong"] = "Nome muito longo!"
	zgo2.language["EnterPlantName"] = "Digite o nome da planta"
	zgo2.language["Splice"] = "Emendar"
	zgo2.language["Splicer"] = "Emendador"
	zgo2.language["Splicing"] = "Emenda"
	zgo2.language["ToomanyPlants"] = "Existem muitas plantas diferentes no momento!"
	zgo2.language["Tryagainlater"] = "Tente mais tarde."


	-- 1.2.1
	zgo2.language["Cooldown"] = "Cooldown"
	zgo2.language["Chooseposition"] = "Escolha a posição"

	-- 1.3.0
	zgo2.language["Mixer"] = "Misturador"
	zgo2.language["Oven"] = "Forno"

	-- 1.3.7
	zgo2.language[ "Randomize Color" ] = "  Randomizar cor"

	-- 1.4.0
	zgo2.language[ "Backpack" ] = "Mochila"
	zgo2.language[ "Deletion" ] = "Eliminação"
	zgo2.language[ "SeedLibary" ] = "Biblioteca de Sementes"
	zgo2.language["seedlibary_reset_tooltip"] = "Redefine manualmente o cronômetro de inatividade para todas as sementes de ervas daninhas emendadas que estão armazenadas aqui."

	-- 1.4.1
	zgo2.language[ "Backpack_pickup_blocked" ] = "Esta classe de entidade está sendo bloqueada!"
	zgo2.language[ "Backpack_pickup_notowner" ] = "Você não é dono disso!"
end
// PT-BR by: pop pic (https://www.gmodstore.com/users/poppic)
]=])
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_ru.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "ru" then
	zgo2.language[ "Close" ] = "Закрыть"
	zgo2.language[ "Back" ] = "Назад"
	zgo2.language[ "Delete" ] = "Удалить"
	zgo2.language[ "Save" ] = "Сохранить"
	zgo2.language[ "Edit" ] = "Редактировать"
	zgo2.language[ "confirm_delete" ] = "Удалить?"
	zgo2.language[ "confirm_duplicate" ] = "Дублировать?"
	zgo2.language[ "Duplicate" ] = "Дублировать"
	zgo2.language[ "ClipboardTooltip" ] = "Скопировать"
	zgo2.language[ "Create" ] = "Создать"
	zgo2.language[ "Randomize" ] = "Рандом"
	zgo2.language[ "Randomize Style" ] = "Тип рандома"
	zgo2.language[ "Randomizing" ] = "Рандомизируем..."
	zgo2.language[ "Price" ] = "Цена"
	zgo2.language[ "Capacity" ] = "Вместимость"
	zgo2.language[ "Name" ] = "Название"
	zgo2.language[ "Rank Restriction" ] = "Ограничение ранга"
	zgo2.language[ "Job Restriction" ] = "Ограничение работ"
	zgo2.language[ "Basic" ] = "Обычный"
	zgo2.language[ "Main" ] = "Главный"
	zgo2.language[ "Mesh" ] = "Меш"
	zgo2.language[ "Color" ] = "Цвет"
	zgo2.language[ "Image" ] = "Картинка"
	zgo2.language[ "Shine" ] = "Сияние"
	zgo2.language[ "Exponent" ] = "Степень"
	zgo2.language[ "Boost" ] = "Буст"
	zgo2.language[ "Tint" ] = "Оттенок"
	zgo2.language[ "Fresnel" ] = "Френеля"
	zgo2.language[ "PositionX" ] = "ПозицияX"
	zgo2.language[ "PositionY" ] = "ПозицияY"
	zgo2.language[ "Scale" ] = "Размер"
	zgo2.language[ "Color01" ] = "Цвет01"
	zgo2.language[ "Color02" ] = "Цвет02"
	zgo2.language[ "Stat Editor" ] = "Редактор статистики"
	zgo2.language[ "Seed Editor" ] = "Редактор семян"
	zgo2.language[ "Effect Editor" ] = "Редактор эффекта"
	zgo2.language[ "Width" ] = "Ширина"
	zgo2.language[ "Height" ] = "Высота"
	zgo2.language[ "Style - Stem" ] = "Стиль - Основа"
	zgo2.language[ "Style - Leaf01" ] = "Стиль - Лист01"
	zgo2.language[ "Style - Leaf02" ] = "Стиль - Лист02"
	zgo2.language[ "Style - Bud" ] = "Стиль - Зачаток"
	zgo2.language[ "Style - Hair" ] = "Стиль - Ворс"
	zgo2.language[ "Title" ] = "Заголовок"
	zgo2.language[ "Display" ] = "Дисплей"
	zgo2.language[ "Imgur" ] = "Imgur"
	zgo2.language[ "ImgurID" ] = "ImgurID"
	zgo2.language[ "Texture" ] = "Текстура"
	zgo2.language[ "Alpha" ] = "Альфа"
	zgo2.language[ "Spin - Speed" ] = "Вращение - Скорость"
	zgo2.language[ "Spin - Step" ] = "Вращение - Ступень"
	zgo2.language[ "Blink - Interval" ] = "Мерцание - Интервал"
	zgo2.language[ "Blink - Min" ] = "Мерцание - Минимум"
	zgo2.language[ "Blink - Max" ] = "Мерцание - Максимум"
	zgo2.language[ "Bounce - Interval" ] = "Скачок - Интервал"
	zgo2.language[ "Bounce - Min" ] = "Скачок - Минимум"
	zgo2.language[ "Bounce - Max" ] = "Скачок - Максимум"
	zgo2.language[ "Warp (Normalmap Refraction)" ] = "Деформировать (Нормальная рефракция на карте)"
	zgo2.language[ "Refraction" ] = "Рефракция"
	zgo2.language[ "Blur" ] = "Размытость"
	zgo2.language[ "Bloom" ] = "Цветение"
	zgo2.language[ "Darken" ] = "Затемнение"
	zgo2.language[ "Multiply" ] = "Умножение"
	zgo2.language[ "SizeX" ] = "РазмерX"
	zgo2.language[ "SizeY" ] = "РазмерY"
	zgo2.language[ "Passes" ] = "Пропуск"
	zgo2.language[ "ColorMultiply" ] = "Приумножение цвета"
	zgo2.language[ "Ranks" ] = "Ранги"
	zgo2.language[ "Jobs" ] = "Работы"
	zgo2.language[ "Add Item" ] = "Добавить предмет"
	zgo2.language[ "Motion Blur" ] = "Размытие движения"
	zgo2.language[ "AddAlpha" ] = "Добавить Альфа"
	zgo2.language[ "DrawAlpha" ] = "Рисовать Альфа"
	zgo2.language[ "Delay" ] = "Задержка"
	zgo2.language[ "Music File" ] = "Муызкальный файл"
	zgo2.language[ "Music Libary" ] = "Музыкальная библиотека"
	zgo2.language[ "Invalid File" ] = "Неизвестный файл!"
	zgo2.language[ "Play" ] = "Играть"
	zgo2.language[ "Stop" ] = "Остановить"
	zgo2.language[ "BlendMode" ] = "Режим смешивания"
	zgo2.language[ "ClipboardNotify" ] = "Данные, скопированные в буфер обмена!"
	zgo2.language[ "Yes" ] = "Да"
	zgo2.language[ "No" ] = "Нет"
	zgo2.language[ "Cached Images" ] = "Кэшированные изображения"
	zgo2.language[ "Loading" ] = "Загрузка"
	zgo2.language[ "Audio" ] = "Аудио"
	zgo2.language[ "Bong Selection" ] = "Выбор Бонга"
	zgo2.language[ "Bong Editor" ] = "Редактор Бонга"
	zgo2.language[ "Missing Weed" ] = "Неизвестное семя!"
	zgo2.language[ "Missing Jar" ] = "Неизвестная банка!"
	zgo2.language[ "WrongWeedTypeJar" ] = "Неправильный тип семян в банке!"
	zgo2.language[ "WrongJob" ] = "У вас нет подходящей работы для этого!"
	zgo2.language[ "WrongRank" ] = "У вас нет подходящего ранга для этого!"
	zgo2.language[ "StartPoint" ] = "Установить начальную точку"
	zgo2.language[ "EndPoint" ] = "Установить конечную точку"
	zgo2.language[ "Cancel" ] = "Отменить"
	zgo2.language[ "Confirm" ] = "Подтвердить"
	zgo2.language[ "Connect" ] = "Подключить"
	zgo2.language[ "Disconnect" ] = "Отключить"
	zgo2.language[ "Light Color" ] = "Цвет света"
	zgo2.language[ "Logbook" ] = "Журнал"
	zgo2.language[ "Logbook_share_tooltip" ] = "Поделитесь журналом с другим игроком. (Их данные журнала будут добавлены в ваш журнал)"
	zgo2.language[ "Logbook_reset_tooltip" ] = "Сброс ваших зарегистрированных данных."
	zgo2.language[ "Share" ] = "Поделиться"
	zgo2.language[ "Amount" ] = "Количество"
	zgo2.language[ "Expenses" ] = "Расходы"
	zgo2.language[ "Earnings" ] = "Заработок"
	zgo2.language[ "Shipping Cost" ] = "Стоимость доставки"
	zgo2.language[ "Dryline Rope" ] = "Канат для сухих растений"
	zgo2.language[ "Choose Mule" ] = "Выберите Мул"
	zgo2.language[ "Speed" ] = "Скорость"
	zgo2.language[ "Spillage" ] = "Пролив"
	zgo2.language[ "Choose" ] = "Выбор"
	zgo2.language[ "NotEnoughMoney" ] = "У вас недостаточно денег!"
	zgo2.language[ "Export" ] = "Экспорт"
	zgo2.language[ "Export_tooltip" ] = "Экспортируйте семя на другой рынок, используя выбранный мул."
	zgo2.language[ "Select Destination" ] = "Выберите пункт назначения"
	zgo2.language[ "Start" ] = "Запустить"
	zgo2.language[ "km" ] = "км"
	zgo2.language[ "Contracts" ] = "Контракты"
	zgo2.language[ "Fee" ] = "Гонорар"
	zgo2.language[ "transfer_limit" ] = "Лимит перевода достигнут!"
	zgo2.language[ "no_selection" ] = "Ничего не выбрано!"
	zgo2.language[ "invalid_cargo_destination" ] = "Ваш груз уже здесь!"
	zgo2.language[ "cargo_export_tooltip" ] = "Экспортируйте выбранный груз на другую торговую площадку."
	zgo2.language[ "cargo_sell_tooltip" ] = "Продайте выбранный груз на текущей торговой площадке."
	zgo2.language[ "Sell" ] = "Продать"
	zgo2.language[ "NoCargo" ] = "[ Нет груза ]"
	zgo2.language[ "Select Amount" ] = "Выбрать количество"
	zgo2.language[ "California" ] = "Калифорния"
	zgo2.language[ "Jamaica" ] = "Ямайка"
	zgo2.language[ "Amsterdam" ] = "Амстердам"
	zgo2.language[ "Tokyo" ] = "Токио"
	zgo2.language[ "Sydney" ] = "Сидней"
	zgo2.language[ "Taiwan" ] = "Тайвань"
	zgo2.language[ "Tansania" ] = "Тансания"
	zgo2.language[ "Chile" ] = "Чили"
	zgo2.language[ "Paris" ] = "Париж"
	zgo2.language[ "Kiev" ] = "Киев"
	zgo2.language[ "Moscow" ] = "Москва" -- Motherland =)
	zgo2.language[ "New York" ] = "Нью Йорк"
	zgo2.language[ "Beijing" ] = "Пекин"
	zgo2.language[ "Grow Time" ] = "Время роста"
	zgo2.language[ "Harvest Amount" ] = "Количество урожая"
	zgo2.language[ "Speed Boost" ] = "Скорость урожая"
	zgo2.language[ "Harvest Boost" ] = "Повышение урожая"
	zgo2.language[ "Capacity" ] = "Вместимость"
	zgo2.language[ "RefillRate" ] = "Повторное наполнение"
	zgo2.language[ "Fuel Capacity" ] = "Запас топлива"
	zgo2.language[ "PowerRate" ] = "Мощность"
	zgo2.language[ "Purchase" ] = "Приобрести"
	zgo2.language[ "PotsToRackRequierment" ] = "Горшки нужно ставить на стойку или в палатку!"
	zgo2.language[ "LampsToTentRequierment" ] = "Эту лампу можно разместить только в палатке!"
	zgo2.language[ "MotorToClipper" ] = "Это может быть установлено только в машинке для стрижки сорняков!"
	zgo2.language[ "BulbToSodiumLamp" ] = "Это может быть установлено только в натриевых лампах!"
	zgo2.language[ "BatteryToMachine" ] = "Его можно устанавливать только на лампы или машинки для стрижки семян!"
	zgo2.language[ "ClipperNeedsMotor" ] = "Сначала требуется модернизация двигателя!"
	zgo2.language[ "Weed Dealer" ] = "Торговец семянами"
	zgo2.language[ "Export Manager" ] = "Менеджер экспорта"
	zgo2.language[ "Cargo Info" ] = "Информация по товару"
	zgo2.language[ "Cargo Info Tooltip" ] = "Показывает, какой груз вам разрешено продавать здесь."
	zgo2.language[ "Request Pickup" ] = "Запрос на товар"
	zgo2.language[ "Request Pickup Tooltip" ] = "Отправляйте свои товары на глобальный рынок."
	zgo2.language[ "Marketplace" ] = "Рынок"
	zgo2.language[ "Marketplace Tooltip" ] = "Открыть карту рынка"
	zgo2.language[ "Buy Bongs" ] = "Купить бонг"
	zgo2.language[ "Buy Bongs Tooltip" ] = "Открывает магазин бонгов"
	zgo2.language[ "Quick Sell" ] = "Быстрая продажа"
	zgo2.language[ "Quick Sell Tooltip" ] = "Продавайте небольшое количество сорняков напрямую."
	zgo2.language[ "Bongs" ] = "Бонги"
	zgo2.language[ "Quick Sell Cooldown" ] = "Я не могу прямо сейчас, приходи позже!"
	zgo2.language[ "NoCargoToSell" ] = "[ Нет товара для продажи]"
	zgo2.language[ "Quick Sell Failed" ] = "Возвращайся, когда у тебя будет что-нибудь для меня!"
	zgo2.language[ "RequestPickup_failed" ] = "В настоящее время у меня нет ни одного свободного пункта, приходите позже!"
	zgo2.language[ "RequestPickup_failed02" ] = "Я уже назначил тебе точку отправки!"
	zgo2.language[ "RequestPickup_accepted" ] = "Доставьте ваш товар в указанное место, чтобы мои мулы могли его забрать!"
	zgo2.language[ "RequestPickup_completed" ] = "Ваш товар был успешно доставлен в $Location"
	zgo2.language[ "Drop" ] = "Сбросить"
	zgo2.language[ "Packer_NeedMoreWeed" ] = "Требуется больше семян!"
	zgo2.language[ "Plant Selection" ] = "Выбор растений"
	zgo2.language[ "Plant Editor" ] = "Редактор растений"
	zgo2.language[ "MoneyPer" ] = "Деньги за $Unit :"
	zgo2.language[ "Grow Stats" ] = "Увеличить статистику"
	zgo2.language[ "Water" ] = "Вода"
	zgo2.language[ "RequiereLightcolor" ] = "Требуется света"
	zgo2.language[ "Lightcolor" ] = "Цвет света"
	zgo2.language[ "Weed Stats" ] = "Статистика семян"
	zgo2.language[ "THC" ] = "THC"
	zgo2.language[ "Gradient" ] = "Градиент"
	zgo2.language[ "Dots" ] = "Точки"
	zgo2.language[ "ZickZack" ] = "Зикзак"
	zgo2.language[ "Sphere" ] = "Сфера"
	zgo2.language[ "Polygon" ] = "Полигон"
	zgo2.language[ "Pyramid" ] = "Пирамида"
	zgo2.language[ "Star" ] = "Звезда"
	zgo2.language[ "Stripes" ] = "Полосы"
	zgo2.language[ "Weave" ] = "Ткать"
	zgo2.language[ "Pot Selection" ] = "Выбор горшка"
	zgo2.language[ "Pot Editor" ] = "Редактор горшка"
	zgo2.language[ "Grow Boost" ] = "Увеличение роста"
	zgo2.language[ "Hose Connection" ] = "Соединение шланга"
	zgo2.language[ "Harvest Ready" ] = "Урожай готов"
	zgo2.language[ "Missing Light!" ] = "Мало света!"
	zgo2.language[ "Wrong Color!" ] = "Не правильный цвет!"
	zgo2.language[ "Overheat!" ] = "Перегрев!"
	zgo2.language[ "Is cramped!" ] = "Тесно!"
	zgo2.language[ "Missing Water!" ] = "Недостаёт воды!"
	zgo2.language[ "ConnectionLimitReached" ] = "Достигнут предел подключения!"
	zgo2.language[ "Plant" ] = "Растение"
	zgo2.language[ "PotMissingRack" ] = "Горшки сначала нужно поставить на стойку или в палатку!"
	zgo2.language[ "Seeds" ] = "Семяна"
	zgo2.language[ "Soil" ] = "Почва"
	zgo2.language[ "Jar Crate" ] = "Ящик для банок"
	zgo2.language[ "Drying Line" ] = "Сушильная линия"
	zgo2.language[ "Weed Clipper" ] = "Машинка для стрижки семян"
	zgo2.language[ "Weed Clipper - Motor" ] = "Машинка для стрижки семян - Мотор"
	zgo2.language[ "Weed Packer" ] = "Упаковщик семян"
	zgo2.language[ "Palette" ] = "Поддон"
	zgo2.language[ "Jar" ] = "Банка"
	zgo2.language[ "Transport Crate" ] = "Транспортный ящик"
	zgo2.language[ "Log Book" ] = "Журнал"
	zgo2.language[ "Water Pump" ] = "Водяной насос"
	zgo2.language[ "Battery" ] = "Батарея"
	zgo2.language[ "Fuel" ] = "Бензин"
	zgo2.language[ "Sodium Bulb" ] = "Натриевая колба"
	zgo2.language[ "No free socket found!" ] = "Свободных розеток не найдено!"
	zgo2.language[ "Place" ] = "Место"
	zgo2.language[ "Generator - Small" ] = "Генератор - Небольшой"
	zgo2.language[ "Generator - Large" ] = "Генератор - Большой"
	zgo2.language[ "Sodium - Small" ] = "Натрий - Маленький"
	zgo2.language[ "Sodium - Medium" ] = "Натрий - Средний"
	zgo2.language[ "Sodium - Big" ] = "Натрий - Большой"
	zgo2.language[ "LED - Small" ] = "Светодиод - Маленький"
	zgo2.language[ "LED - Medium" ] = "Светодиод - Средний"
	zgo2.language[ "LED - Big" ] = "Светодиод - Большой"
	zgo2.language[ "Tent - Sodium" ] = "Палатка - Натровая"
	zgo2.language[ "Tent - LED" ] = "Палатка - Светодиодная"
	zgo2.language[ "Rack" ] = "Стеллаж"
	zgo2.language[ "Tent - Small" ] = "Палатка - Маленькая"
	zgo2.language[ "Tent - Big" ] = "Палатка - Большая"
	zgo2.language[ "Watertank - Small" ] = "Резервуар для воды - Небольшой"
	zgo2.language[ "Watertank - Big" ] = "Резервуар для воды - Большой"

	-- 1.0.1
	zgo2.language[ "DryFirst" ] = "Ветку сорняка нужно сначала высушить!"

	-- 1.1.0
	zgo2.language[ "Remove" ] = "Remove"
	zgo2.language[ "DoobyTable" ] = "DoobyTable"

	-- 1.2.0
	zgo2.language["Spawnlimit"] = "Spawnlimit reached!"
	zgo2.language["DisplaySplicedPlantConfigs"] = "Display spliced plant configs"
	zgo2.language["Created by"] = "Created by"
	zgo2.language["InvalidPlantData"] = "This weed data does not exist anymore."
	zgo2.language["SplicerNotEnoughData"] = "Not enough weed data!"
	zgo2.language["InvalidName"] = "Invalid name!"
	zgo2.language["NameToShort"] = "Name to short!"
	zgo2.language["NameToLong"] = "Name to long!"
	zgo2.language["EnterPlantName"] = "Enter plant name"
	zgo2.language["Splice"] = "Splice"
	zgo2.language["Splicer"] = "Splicer"
	zgo2.language["Splicing"] = "Splicing"
	zgo2.language["ToomanyPlants"] = "Too many different plants exist at the moment!"
	zgo2.language["Tryagainlater"] = "Try again later."


	-- 1.2.1
	zgo2.language["Cooldown"] = "Cooldown"
	zgo2.language["Chooseposition"] = "Choose position"

	-- 1.3.0
	zgo2.language["Mixer"] = "Mixer"
	zgo2.language["Oven"] = "Oven"

	-- 1.3.7
	zgo2.language[ "Randomize Color" ] = "Randomize Color"

	-- 1.4.0
	zgo2.language[ "Backpack" ] = "Backpack"
	zgo2.language[ "Deletion" ] = "Deletion"
	zgo2.language[ "SeedLibary" ] = "SeedLibary"
	zgo2.language["seedlibary_reset_tooltip"] = "Manually resets the inactivity timer for all your spliced weed seeds which are stored in here."

	-- 1.4.1
	zgo2.language[ "Backpack_pickup_blocked" ] = "This entity class is being blocked!"
	zgo2.language[ "Backpack_pickup_notowner" ] = "You dont own this!"
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/languages/sh_tr.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.language = zgo2.language or {}

if zgo2.config.SelectedLanguage == "tr" then
	zgo2.language[ "Close" ] = "Kapat"
	zgo2.language[ "Back" ] = "Geri"
	zgo2.language[ "Delete" ] = "Sil"
	zgo2.language[ "Save" ] = "Kaydet"
	zgo2.language[ "Edit" ] = "Düzenlem"
	zgo2.language[ "confirm_delete" ] = "Silmek için emin misin?"
	zgo2.language[ "confirm_duplicate" ] = "Kopyalamak için emin misin?"
	zgo2.language[ "Duplicate" ] = "Kopyala"
	zgo2.language[ "ClipboardTooltip" ] = "Panoya kopyala"
	zgo2.language[ "Create" ] = "Oluşturmak"
	zgo2.language[ "Randomize" ] = "Rastgele"
	zgo2.language[ "Randomize Style" ] = "Stili Rastgele seç"
	zgo2.language[ "Randomizing" ] = "Rastgele seçiliyor..."
	zgo2.language[ "Price" ] = "Fiyat"
	zgo2.language[ "Capacity" ] = "Kapasite"
	zgo2.language[ "Name" ] = "İsim"
	zgo2.language[ "Rank Restriction" ] = "Rütbe Kısıtlaması"
	zgo2.language[ "Job Restriction" ] = "Mesleğin Kısıtlaması"
	zgo2.language[ "Basic" ] = "Temel"
	zgo2.language[ "Main" ] = "Ana"
	zgo2.language[ "Mesh" ] = "Ağ"
	zgo2.language[ "Color" ] = "Renk"
	zgo2.language[ "Image" ] = "Resim"
	zgo2.language[ "Shine" ] = "Parlaklık"
	zgo2.language[ "Exponent" ] = "Üs"
	zgo2.language[ "Boost" ] = "Boost"
	zgo2.language[ "Tint" ] = "Renk tonu"
	zgo2.language[ "Fresnel" ] = "Fresnel"
	zgo2.language[ "PositionX" ] = "KonumX"
	zgo2.language[ "PositionY" ] = "PozisyonY"
	zgo2.language[ "Scale" ] = "Ölçüsü"
	zgo2.language[ "Color01" ] = "Renk01"
	zgo2.language[ "Color02" ] = "Renk02"
	zgo2.language[ "Stat Editor" ] = "İstatistik düzenleyici"
	zgo2.language[ "Seed Editor" ] = "Tohum düzenleyici"
	zgo2.language[ "Effect Editor" ] = "Efekt düzenleyici"
	zgo2.language[ "Width" ] = "Genişlik"
	zgo2.language[ "Height" ] = "Yükseklik"
	zgo2.language[ "Style - Stem" ] = "Stil - Kök"
	zgo2.language[ "Style - Leaf01" ] = "Stil - Yaprak01"
	zgo2.language[ "Style - Leaf02" ] = "Stil - Yaprak02"
	zgo2.language[ "Style - Bud" ] = "Stil - Tomurcuk"
	zgo2.language[ "Style - Hair" ] = "Stil - Saç"
	zgo2.language[ "Title" ] = "Başlık"
	zgo2.language[ "Display" ] = "Görüntüle"
	zgo2.language[ "Imgur" ] = "Imgur"
	zgo2.language[ "ImgurID" ] = "ImgurID"
	zgo2.language[ "Texture" ] = "Doku"
	zgo2.language[ "Alpha" ] = "Alfa"
	zgo2.language[ "Spin - Speed" ] = "Spin - Hızı"
	zgo2.language[ "Spin - Step" ] = "Spin - Adım"
	zgo2.language[ "Blink - Interval" ] = "Blink - Aralık"
	zgo2.language[ "Blink - Min" ] = "Blink - Min"
	zgo2.language[ "Blink - Max" ] = "Blink - Maks"
	zgo2.language[ "Bounce - Interval" ] = "Sıçrama - Aralık"
	zgo2.language[ "Bounce - Min" ] = "Sıçrama - Min"
	zgo2.language[ "Bounce - Max" ] = "Sıçrama - Maks"
	zgo2.language[ "Warp (Normalmap Refraction)" ] = "Warp (Normal Harita Kırılması)"
	zgo2.language[ "Refraction" ] = "Refraksiyon"
	zgo2.language[ "Blur" ] = "Blur"
	zgo2.language[ "Bloom" ] = "Bloom"
	zgo2.language[ "Darken" ] = "Kararır"
	zgo2.language[ "Multiply" ] = "Sazanmak"
	zgo2.language[ "SizeX" ] = "BoyutX"
	zgo2.language[ "SizeY" ] = "BoyutY"
	zgo2.language[ "Passes" ] = "Geçer"
	zgo2.language[ "ColorMultiply" ] = "Renk çarpması"
	zgo2.language[ "Ranks" ] = "Rütbeler"
	zgo2.language[ "Jobs" ] = "Meslekler"
	zgo2.language[ "Add Item" ] = "Öğe eklemek"
	zgo2.language[ "Motion Blur" ] = "Motion Blur"
	zgo2.language[ "AddAlpha" ] = "AddAlpha"
	zgo2.language[ "DrawAlpha" ] = "DrawAlpha"
	zgo2.language[ "Delay" ] = "Gecikme"
	zgo2.language[ "Music File" ] = "Müzik Dosyası"
	zgo2.language[ "Music Libary" ] = "Müzik kütüphanesi"
	zgo2.language[ "Invalid File" ] = "Geçersiz dosya!"
	zgo2.language[ "Play" ] = "Oynat"
	zgo2.language[ "Stop" ] = "Dur"
	zgo2.language[ "BlendMode" ] = "KarışımModu"
	zgo2.language[ "ClipboardNotify" ] = "Veriler panoya kopyalandı!"
	zgo2.language[ "Yes" ] = "Evet"
	zgo2.language[ "No" ] = "Hayır"
	zgo2.language[ "Cached Images" ] = "Önbelleğe Alınmış Görüntüler"
	zgo2.language[ "Loading" ] = "Yükleniyor"
	zgo2.language[ "Audio" ] = "Ses"
	zgo2.language[ "Bong Selection" ] = "Bong Seçimi"
	zgo2.language[ "Bong Editor" ] = "Bong editörü"
	zgo2.language[ "Missing Weed" ] = "Kayıp Ot!"
	zgo2.language[ "Missing Jar" ] = "Kayıp Kavanoz!"
	zgo2.language[ "WrongWeedTypeJar" ] = "Kavanozda yanlış ot türü!"
	zgo2.language[ "WrongJob" ] = "Bunun için doğru meslekte değilsin!"
	zgo2.language[ "WrongRank" ] = "Bunun için doğru yetkiye sahip değilsin!"
	zgo2.language[ "StartPoint" ] = "Başlama noktası ayarla"
	zgo2.language[ "EndPoint" ] = "Başlama noktası ayarla"
	zgo2.language[ "Cancel" ] = "İptal"
	zgo2.language[ "Confirm" ] = "Onaylamak"
	zgo2.language[ "Connect" ] = "Bağlan"
	zgo2.language[ "Disconnect" ] = "Bağlantıyı kes"
	zgo2.language[ "Light Color" ] = "Açık renk"
	zgo2.language[ "Logbook" ] = "Seyir defteri"
	zgo2.language[ "Logbook_share_tooltip" ] = "Kayıt Defterini başka bir oyuncuyla paylaşın. (Onun günlük verileri Kayıt defteriniz eklenecektir)"
	zgo2.language[ "Logbook_reset_tooltip" ] = "Kayıtlı verilerinizi sıfırlayın."
	zgo2.language[ "Share" ] = "Paylaş"
	zgo2.language[ "Amount" ] = "Tutar"
	zgo2.language[ "Expenses" ] = "Masraflar"
	zgo2.language[ "Earnings" ] = "Kazanç"
	zgo2.language[ "Shipping Cost" ] = "Nakliye maliyeti"
	zgo2.language[ "Dryline Rope" ] = "Kuru Halat"
	zgo2.language[ "Choose Mule" ] = "Katır Seç"
	zgo2.language[ "Speed" ] = "Hız"
	zgo2.language[ "Spillage" ] = "Dökülme"
	zgo2.language[ "Choose" ] = "Seçmek"
	zgo2.language[ "NotEnoughMoney" ] = "Yeterli paran yok!"
	zgo2.language[ "Export" ] = "İhracat"
	zgo2.language[ "Export_tooltip" ] = "Seçilen katırı kullanarak otu farklı bir pazara ihraç edin."
	zgo2.language[ "Select Destination" ] = "Varış yerini seçin"
	zgo2.language[ "Start" ] = "Başla"
	zgo2.language[ "km" ] = "km"
	zgo2.language[ "Contracts" ] = "Sözleşmeler"
	zgo2.language[ "Fee" ] = "Ücret"
	zgo2.language[ "transfer_limit" ] = "Transfer sınırına ulaşıldı!"
	zgo2.language[ "no_selection" ] = "Hiçbir şey seçilmedi!"
	zgo2.language[ "invalid_cargo_destination" ] = "Kargonuz zaten burada!"
	zgo2.language[ "cargo_export_tooltip" ] = "Seçilen kargoyu farklı bir pazaryerine aktarın."
	zgo2.language[ "cargo_sell_tooltip" ] = "Seçilen kargoyu mevcut pazaryerinde sat."
	zgo2.language[ "Sell" ] = "Satmak"
	zgo2.language[ "NoCargo" ] = "[ Kargo Yok ]"
	zgo2.language[ "Select Amount" ] = "Tutarı Seç"
	zgo2.language[ "California" ] = "Kaliforniya"
	zgo2.language[ "Jamaica" ] = "Jamaika"
	zgo2.language[ "Amsterdam" ] = "Amsterdam"
	zgo2.language[ "Tokyo" ] = "Tokyo"
	zgo2.language[ "Sydney" ] = "Sidney"
	zgo2.language[ "Taiwan" ] = "Tayvan"
	zgo2.language[ "Tansania" ] = "Tansanya"
	zgo2.language[ "Chile" ] = "Şili"
	zgo2.language[ "Paris" ] = "Paris"
	zgo2.language[ "Kiev" ] = "Kiev"
	zgo2.language[ "Moscow" ] = "Moskova"
	zgo2.language[ "New York" ] = "New York"
	zgo2.language[ "Beijing" ] = "Pekin"
	zgo2.language[ "Grow Time" ] = "Büyüme Süresi"
	zgo2.language[ "Harvest Amount" ] = "Hasat Miktarı"
	zgo2.language[ "Speed Boost" ] = "Hız Boostu"
	zgo2.language[ "Harvest Boost" ] = "Hasılat Boostu"
	zgo2.language[ "Capacity" ] = "Kapasite"
	zgo2.language[ "RefillRate" ] = "YenilenmeHızı"
	zgo2.language[ "Fuel Capacity" ] = "Yakıt Kapasitesi"
	zgo2.language[ "PowerRate" ] = "EnerjiOranı"
	zgo2.language[ "Purchase" ] = "Satın AL"
	zgo2.language[ "PotsToRackRequierment" ] = "Saksılar bir çadıra veya bir rafa konmalı!"
	zgo2.language[ "LampsToTentRequierment" ] = "Bu lamba sadece bir çadıra konabilir!"
	zgo2.language[ "MotorToClipper" ] = "Bu sadece esrar kesiciye konabilir!"
	zgo2.language[ "BulbToSodiumLamp" ] = "Bu sadece sodyum lambalarına yerleştirilebilir!"
	zgo2.language[ "BatteryToMachine" ] = "Bu sadece ot kesici veya sodyum lambasına koyulabilir!"
	zgo2.language[ "ClipperNeedsMotor" ] = "Önce motoru geliştirmen lazım!"
	zgo2.language[ "Weed Dealer" ] = "Esrar Satıcısı"
	zgo2.language[ "Export Manager" ] = "İhracat Paneli"
	zgo2.language[ "Cargo Info" ] = "Kargo Bilgisi"
	zgo2.language[ "Cargo Info Tooltip" ] = "Burada hangi tür kargoyu satabieceğini gösteriyor."
	zgo2.language[ "Request Pickup" ] = "Teslim İsteği"
	zgo2.language[ "Request Pickup Tooltip" ] = "Mallarını dünyanın diğer ucuna kadar sat."
	zgo2.language[ "Marketplace" ] = "Market Alanı"
	zgo2.language[ "Marketplace Tooltip" ] = "Market alanı haritasını aç"
	zgo2.language[ "Buy Bongs" ] = "Bong Satın Al"
	zgo2.language[ "Buy Bongs Tooltip" ] = "Bong mağazasını açar"
	zgo2.language[ "Quick Sell" ] = "Hızlı Sat"
	zgo2.language[ "Quick Sell Tooltip" ] = "Küçük miktarda esrarı hızlıca sat."
	zgo2.language[ "Bongs" ] = "Bonglar"
	zgo2.language[ "Quick Sell Cooldown" ] = "Şu an müsait değilim, daha sonra gel!"
	zgo2.language[ "NoCargoToSell" ] = "[ Satacak kargo yok ]"
	zgo2.language[ "Quick Sell Failed" ] = "Benim için bişeyin olunca haber et!"
	zgo2.language[ "RequestPickup_failed" ] = "Şu an hiç müsait dağıtım noktası yok, daha sonra gel!"
	zgo2.language[ "RequestPickup_failed02" ] = "Zaten sana dağıtım noktası ayarladım!"
	zgo2.language[ "RequestPickup_accepted" ] = "İşaretli yere kargoyu bırak ve adamlarım alsın!"
	zgo2.language[ "RequestPickup_completed" ] = "Eşyaların $Location noktasına başarıyla ulaştı"
	zgo2.language[ "Drop" ] = "Bırak"
	zgo2.language[ "Packer_NeedMoreWeed" ] = "Daha fazla esrar gerekiyo!"
	zgo2.language[ "Plant Selection" ] = "Bitki Seçimi"
	zgo2.language[ "Plant Editor" ] = "Bitki Düzenleyicisi"
	zgo2.language[ "MoneyPer" ] = "$Unit başına para:"
	zgo2.language[ "Grow Stats" ] = "Büyüme İstatistikleri"
	zgo2.language[ "Water" ] = "Su"
	zgo2.language[ "RequiereLightcolor" ] = "Işık Rengi Gerek"
	zgo2.language[ "Lightcolor" ] = "Işık Rengi"
	zgo2.language[ "Weed Stats" ] = "Esrar İstatistiği"
	zgo2.language[ "THC" ] = "THC"
	zgo2.language[ "Gradient" ] = "Gradyan"
	zgo2.language[ "Dots" ] = "Noktalar"
	zgo2.language[ "ZickZack" ] = "ZikZak"
	zgo2.language[ "Sphere" ] = "Daire"
	zgo2.language[ "Polygon" ] = "Çokgen"
	zgo2.language[ "Pyramid" ] = "Piramid"
	zgo2.language[ "Star" ] = "Yıldız"
	zgo2.language[ "Stripes" ] = "Çizgiler"
	zgo2.language[ "Weave" ] = "Örgü"
	zgo2.language[ "Pot Selection" ] = "Saksı Seçeneği"
	zgo2.language[ "Pot Editor" ] = "Saksı Düzenleyicisi"
	zgo2.language[ "Grow Boost" ] = "Büyüme Boostu"
	zgo2.language[ "Hose Connection" ] = "Hortum Bağlantısı"
	zgo2.language[ "Harvest Ready" ] = "Hasılata Hazır"
	zgo2.language[ "Missing Light!" ] = "Işık Eksik!"
	zgo2.language[ "Wrong Color!" ] = "Yanlış Renk!"
	zgo2.language[ "Overheat!" ] = "Fazla Isındı!"
	zgo2.language[ "Is cramped!" ] = "Sıkışık!"
	zgo2.language[ "Missing Water!" ] = "Su Eksik!"
	zgo2.language[ "ConnectionLimitReached" ] = "Bağlantı limiti aşıldı!"
	zgo2.language[ "Plant" ] = "Bitki"
	zgo2.language[ "PotMissingRack" ] = "Saksı bir rafa veya çadıra konmalı!"
	zgo2.language[ "Seeds" ] = "Tohumlar"
	zgo2.language[ "Soil" ] = "Toprak"
	zgo2.language[ "Jar Crate" ] = "Kavanoz Kutusu"
	zgo2.language[ "Drying Line" ] = "Kurutma İpi"
	zgo2.language[ "Weed Clipper" ] = "Ot Kesici"
	zgo2.language[ "Weed Clipper - Motor" ] = "Ot Kesici- Motor"
	zgo2.language[ "Weed Packer" ] = "Ot Paketleyici"
	zgo2.language[ "Palette" ] = "Palet"
	zgo2.language[ "Jar" ] = "Kavanız"
	zgo2.language[ "Transport Crate" ] = "Taşıma Kutusu"
	zgo2.language[ "Log Book" ] = "Kayıt Defteri"
	zgo2.language[ "Water Pump" ] = "Su Pompası"
	zgo2.language[ "Battery" ] = "Pil"
	zgo2.language[ "Fuel" ] = "Yakıt"
	zgo2.language[ "Sodium Bulb" ] = "Sodyum Ampul"
	zgo2.language[ "No free socket found!" ] = "Boş soket yok!"
	zgo2.language[ "Place" ] = "Yerleştir"
	zgo2.language[ "Generator - Small" ] = "Küçük Jeneratör"
	zgo2.language[ "Generator - Large" ] = "Büyük Jeneratör"
	zgo2.language[ "Sodium - Small" ] = "Küçük Sodyum"
	zgo2.language[ "Sodium - Medium" ] = "Orta Sodyum"
	zgo2.language[ "Sodium - Big" ] = "Büyük Sodyum"
	zgo2.language[ "LED - Small" ] = "Küçük LED"
	zgo2.language[ "LED - Medium" ] = "Orta LED"
	zgo2.language[ "LED - Big" ] = "Büyük LED"
	zgo2.language[ "Tent - Sodium" ] = "Sodyum Çadırı"
	zgo2.language[ "Tent - LED" ] = "LED Çadırı"
	zgo2.language[ "Rack" ] = "Raf"
	zgo2.language[ "Tent - Small" ] = "Küçük Çadır"
	zgo2.language[ "Tent - Big" ] = "Büyük Çadır"
	zgo2.language[ "Watertank - Small" ] = "Küçük Su Deposu"
	zgo2.language[ "Watertank - Big" ] = "Büyük Su Deposu"

	-- 1.0.1
	zgo2.language[ "DryFirst" ] = "Esrar dalı ilk önce kurutulmalı!"

	-- 1.1.0
	zgo2.language[ "Remove" ] = "Remove"
	zgo2.language[ "DoobyTable" ] = "DoobyTable"

	-- 1.2.0
	zgo2.language["Spawnlimit"] = "Spawnlimit reached!"
	zgo2.language["DisplaySplicedPlantConfigs"] = "Display spliced plant configs"
	zgo2.language["Created by"] = "Created by"
	zgo2.language["InvalidPlantData"] = "This weed data does not exist anymore."
	zgo2.language["SplicerNotEnoughData"] = "Not enough weed data!"
	zgo2.language["InvalidName"] = "Invalid name!"
	zgo2.language["NameToShort"] = "Name to short!"
	zgo2.language["NameToLong"] = "Name to long!"
	zgo2.language["EnterPlantName"] = "Enter plant name"
	zgo2.language["Splice"] = "Splice"
	zgo2.language["Splicer"] = "Splicer"
	zgo2.language["Splicing"] = "Splicing"
	zgo2.language["ToomanyPlants"] = "Too many different plants exist at the moment!"
	zgo2.language["Tryagainlater"] = "Try again later."


	-- 1.2.1
	zgo2.language["Cooldown"] = "Cooldown"
	zgo2.language["Chooseposition"] = "Choose position"

	-- 1.3.0
	zgo2.language["Mixer"] = "Mixer"
	zgo2.language["Oven"] = "Oven"

	-- 1.3.7
	zgo2.language[ "Randomize Color" ] = "Randomize Color"

	-- 1.4.0
	zgo2.language[ "Backpack" ] = "Backpack"
	zgo2.language[ "Deletion" ] = "Deletion"
	zgo2.language[ "SeedLibary" ] = "SeedLibary"
	zgo2.language["seedlibary_reset_tooltip"] = "Manually resets the inactivity timer for all your spliced weed seeds which are stored in here."

	-- 1.4.1
	zgo2.language[ "Backpack_pickup_blocked" ] = "This entity class is being blocked!"
	zgo2.language[ "Backpack_pickup_notowner" ] = "You dont own this!"
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/logbook/cl_logbook_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Logbook = zgo2.Logbook or {}
zgo2.Logbook.List = zgo2.Logbook.List or {}

/*

	The logbook keeps track on the players earning / expenses

*/
net.Receive("zgo2.Logbook.Open", function(len, ply)
	zclib.Debug_Net("zgo2.Logbook.Open", len)
	zgo2.Logbook.List = {}
	local earnings = {}
	local expenses = {}
	local count = net.ReadUInt(32)

	for i = 1, count do
		local data = {
			name = net.ReadString(),
			money = net.ReadUInt(32),
			expense = net.ReadBool(),
			count = net.ReadUInt(32),
			class = net.ReadString()
		}

		table.insert(data.expense and expenses or earnings, data)
	end

	zgo2.Logbook.List = table.Add(zgo2.Logbook.List, expenses)
	zgo2.Logbook.List = table.Add(zgo2.Logbook.List, earnings)
	zgo2.Logbook.Open()
end)

function zgo2.Logbook.Open()
	zclib.vgui.Page(zgo2.language["Logbook"], function(main, top)
		main:SetSize(700 * zclib.wM, 900 * zclib.hM)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors[ "red01" ], function()
			main:Close()
		end, function() return false end, zgo2.language[ "Close" ])

		local seperator = zclib.vgui.AddSeperator(top)
		seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
		seperator:Dock(RIGHT)
		seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("share"), zclib.colors[ "blue02" ], function()
			zgo2.Logbook.ShareList()
		end, function() return false end, zgo2.language["Logbook_share_tooltip"])

		// Add a reset button for your log data
		zgo2.vgui.ImageButton(top, zclib.Materials.Get("refresh"), zclib.colors[ "red01" ], function()
			net.Start("zgo2.Logbook.Reset")
			net.SendToServer()
		end, function() return false end, zgo2.language["Logbook_reset_tooltip"])

		local content = vgui.Create("DPanel", main)
		content:Dock(FILL)
		content:DockMargin(50 * zclib.wM, 0 * zclib.hM, 50 * zclib.wM, 10 * zclib.hM)
		content.Paint = function(s, w, h) end
		content:InvalidateLayout(true)
		content:InvalidateParent(true)


		local list, scroll = zclib.vgui.List(content)
		list:DockMargin(10 * zclib.wM, 30 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		list:SetSpaceY(0)
		scroll:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		scroll.Paint = function(s, w, h)

		end

		scroll.PaintOver = function(s, w, h)

			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a100" ])

			draw.RoundedBox(5, 0, 0, w - 20 * zclib.wM, 27 * zclib.hM, zclib.colors["ui04"])

			draw.RoundedBox(0, w - 130 * zclib.wM, 0, 4 * zclib.wM, h, zclib.colors[ "black_a100" ])
			draw.RoundedBox(0, 310 * zclib.wM, 0, 4 * zclib.wM, h, zclib.colors[ "black_a100" ])

			draw.SimpleText(zgo2.language["Amount"], zclib.GetFont("zclib_font_small"), w / 2 - 15 * zclib.wM, 10 * zclib.hM, zclib.colors[ "text01" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
			draw.SimpleText(zgo2.language["Expenses"], zclib.GetFont("zclib_font_small"), w - 61 * zclib.wM, 10 * zclib.hM, zclib.colors[ "text01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			draw.SimpleText(zgo2.language["Earnings"], zclib.GetFont("zclib_font_small"), w - 140 * zclib.wM, 10 * zclib.hM, zclib.colors[ "text01" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		end

		local TotalEarning = 0
		local TotalExpense = 0

		for k, data in pairs(zgo2.Logbook.List) do
			local col = data.expense and zclib.colors[ "red01" ] or zclib.colors[ "green01" ]
			local money = zclib.Money.Display(data.money)

			if data.expense then
				money = "-" .. money
			else
				money = "+" .. money
			end

			local name = data.name

			if data.expense then
				TotalExpense = TotalExpense + data.money
			else
				TotalEarning = TotalEarning + data.money
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

			local itm = list:Add("DPanel")
			itm:SetSize(content:GetWide() - 35 * zclib.wM, 30 * zclib.hM)

			local CargoConfig = zgo2.Cargo.Get(data.class)

			local Amount = "x" .. data.count
			if data.count then
				if data.expense then
					Amount = "x" .. data.count
				else
					if CargoConfig and CargoConfig.DisplayAmount then
						Amount = CargoConfig.DisplayAmount(data.count)
					else
						Amount = "x" .. data.count
					end
				end
			end

			itm.Paint = function(s, w, h)
				draw.RoundedBox(5, 0, h - 2 * zclib.hM, w, 2 * zclib.hM, zclib.colors[ "black_a100" ])
				draw.SimpleText(Amount, zclib.GetFont("zclib_font_small"), 290 * zclib.wM, h / 2, zclib.colors[ "text01" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				draw.SimpleText(name, zclib.GetFont("zclib_font_small"), 0 * zclib.wM, h / 2, zclib.colors[ "text01" ], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(money, zclib.GetFont("zclib_font_small"), data.expense and w or w - 130 * zclib.wM, h / 2, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end

		local diff = zclib.Money.Display(TotalEarning - TotalExpense)
		local result_col = zclib.colors[ "text01" ]

		if TotalEarning - TotalExpense < 0 then
			result_col = zclib.colors[ "red01" ]
		else
			diff = "+" .. diff
			result_col = zclib.colors[ "green01" ]
		end

		TotalEarning = "+" .. zclib.Money.Display(TotalEarning)
		TotalExpense = "-" .. zclib.Money.Display(TotalExpense)

		local result = vgui.Create("DPanel", main)
		result:SetTall(40 * zclib.hM)
		result:Dock(BOTTOM)
		result:DockMargin(50 * zclib.wM, 0 * zclib.hM, 50 * zclib.wM, 10 * zclib.hM)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		result.Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a100" ])
			draw.SimpleText(diff, zclib.GetFont("zclib_font_medium"), 10 * zclib.wM, h / 2, result_col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(TotalExpense, zclib.GetFont("zclib_font_small"), w - 10 * zclib.wM, h / 2, zclib.colors[ "red01" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			draw.SimpleText(TotalEarning, zclib.GetFont("zclib_font_small"), w - 140 * zclib.wM, h / 2, zclib.colors[ "green01" ], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end)
end

function zgo2.Logbook.ShareList()
	zclib.vgui.Page(zgo2.language["Share"], function(main, top)
		main:SetSize(700 * zclib.wM, 900 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors[ "red01" ], function()
			main:Close()
		end, function() return false end, zgo2.language[ "Close" ])

		local seperator = zclib.vgui.AddSeperator(top)
		seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
		seperator:Dock(RIGHT)
		seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		zgo2.vgui.ImageButton(top, zclib.Materials.Get("back"), zclib.colors[ "orange01" ], function()
			zgo2.Logbook.Open()
		end, function() return false end, zgo2.language[ "Back" ])

		local content = vgui.Create("DPanel", main)
		content:Dock(FILL)
		content:DockMargin(50 * zclib.wM, 0 * zclib.hM, 50 * zclib.wM, 10 * zclib.hM)
		content.Paint = function(s, w, h) end
		content:InvalidateLayout(true)
		content:InvalidateParent(true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		local list, scroll = zclib.vgui.List(content)
		list:DockMargin(10 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		list:SetSpaceY(2)
		scroll:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		scroll.Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a100" ])
		end

		for _, pl in pairs(player.GetAll()) do
			if not IsValid(pl) then continue end

			// Dont display yourself
			if pl == LocalPlayer() then continue end

			local name = pl:Nick()
			local sid64 = pl:SteamID64()
			local CanAccess = zgo2.Logbook.Share[sid64] == true

			local itm = list:Add("DButton")
			itm:SetSize(content:GetWide() - 20 * zclib.wM, 30 * zclib.hM)
			itm:SetText("")
			itm.Paint = function(s, w, h)
				draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a100" ])
				draw.RoundedBox(5, 0, 0, 10 * zclib.wM, h, CanAccess and zclib.colors[ "green01" ] or zclib.colors[ "red01" ])

				draw.SimpleText(name, zclib.GetFont("zclib_font_small"), 15 * zclib.wM, h / 2, zclib.colors[ "text01" ], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

				if s:IsHovered() then
					draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "white_a15" ])
				end
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

			itm.DoClick = function()
				zclib.vgui.PlaySound("UI/buttonclick.wav")

				// Send a net message to the SERVER telling him you share/toggle your data with this player
				zgo2.Logbook.RequestShare(pl)
			end
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/logbook/sh_logbook.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Logbook = zgo2.Logbook or {}

// This keeps track who allows which player to share his logbook
zgo2.Logbook.Share = zgo2.Logbook.Share or {}

/*
	[SteamID64] = {
		[SteamID64] = true,
		[SteamID64] = true,
		[SteamID64] = true,
		[SteamID64] = true,
	}
*/

/*
	Returns all the player steamdid64 which share their data with you and which you also share your data with
*/
function zgo2.Logbook.GetShared(ply)
	local ply_steamid64 = ply:SteamID64()
	if not zgo2.Logbook.Share[ply_steamid64] then zgo2.Logbook.Share[ply_steamid64] = {} end

	// Get all the players which you share your and they share their data with.
	local SharedPlayers = {}
	for p_sid64,_ in pairs(zgo2.Logbook.Share[ply_steamid64]) do
		if not zgo2.Logbook.Share[p_sid64] then zgo2.Logbook.Share[p_sid64] = {} end

		// Does this player share his data with you?
		if zgo2.Logbook.Share[p_sid64][ply_steamid64] then
			SharedPlayers[p_sid64] = true
		end
	end
	return SharedPlayers
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

if CLIENT then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	/*
		Send a net message to the SERVER and let the SERVER ask the player if he wants to share his logbook data with you
	*/
	function zgo2.Logbook.RequestShare(target)
		net.Start("zgo2.Logbook.RequestShare")
		net.WriteEntity(target)
		net.SendToServer()
	end

	net.Receive("zgo2.Logbook.RequestShare", function(len,ply)

		zgo2.Logbook.Share = {}

		local count = net.ReadUInt(32)
		for i = 1, count do
			zgo2.Logbook.Share[ net.ReadString() ] = true
		end

		zgo2.Logbook.ShareList()
	end)
else
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	/*
		Called from the CLIENT to ask another player if he wants to share his logbook data with the caller
	*/
	util.AddNetworkString("zgo2.Logbook.RequestShare")
	net.Receive("zgo2.Logbook.RequestShare", function(len,ply)
	    zclib.Debug_Net("zgo2.Logbook.RequestShare", len)
	    if zclib.Player.Timeout(nil,ply) == true then return end

	    local target = net.ReadEntity()
		if not IsValid(target) then return end
		if not target:IsPlayer() then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		if ply == target then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		local ply_steamid64 = ply:SteamID64()
		if not ply_steamid64 then return end

		local target_steamid64 = target:SteamID64()
		if not target_steamid64 then return end

		if not zgo2.Logbook.Share[ply_steamid64] then zgo2.Logbook.Share[ply_steamid64] = {} end

		if zgo2.Logbook.Share[ply_steamid64][target_steamid64] then
			zgo2.Logbook.Share[ply_steamid64][target_steamid64] = nil
		else
			zgo2.Logbook.Share[ply_steamid64][target_steamid64] = true
		end

		net.Start("zgo2.Logbook.RequestShare")
		net.WriteUInt(table.Count(zgo2.Logbook.Share[ply_steamid64]),32)
		for k,_ in pairs(zgo2.Logbook.Share[ply_steamid64]) do
			net.WriteString(k)
		end
		net.Send(ply)
	end)

end
]=])
A("addons/gms_zero_weed/lua/","zgo2/marketplace/cargo/sh_zgo2.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/


/*
	Adds the weedblock entity as cargo
*/

zgo2.Cargo.Add("zgo2_weedblock",{

	// Does this cargo get reduced when transported
	HasSpillage = true,

	// Get the data we will use for the export from the entity
	// NOTE Once valid data got returned the entity will be removed
	GetData = function(ent)
		local id = ent:GetWeedID()
		if id <= 0 then return end
		return {"zgo2_weedblock",ent:GetWeedID(),zgo2.config.Packer.Capacity}
	end,

	// Returns all possible variations of this cargo type
	GetAll = function()
		local list = {}
		for k,v in pairs(zgo2.Plant.GetAll()) do table.insert(list,{"zgo2_weedblock",k,1000}) end
		return list
	end,

	// Can we merge this cargo with another cargo
	CanMerge = function(data01,data02)
		return data01[1] == data02[1] and data01[2] == data02[2]
	end,

	// Merge the cargo
	Merge = function(data01,data02)
		return {"zgo2_weedblock",data01[2],data01[3] + data02[3]}
	end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	// Get the display data which will be used for the Snapshoter system to generate a Thumbnail
	GetThumbnailData = function(cargo_data)
		if not cargo_data then return end
		local WeedData = zgo2.Plant.GetData(cargo_data[2])
		if not WeedData then return end
		return {
			class = "zgo2_weedblock",
			model = "models/zerochain/props_growop2/zgo2_weedblock.mdl",
			PlantID = WeedData.uniqueid,
		}
	end,

	// Can be used instead of the model image
	//GetIcon = Material("path/to/file.png","smooth"),

	// Whats the name of the cargo
	GetName = function(cargo_data)
		return zgo2.Plant.GetName(cargo_data[2])
	end,

	// Returns the name and any other info we want to display about the cargo
	GetFullName = function(cargo_data)
		return zgo2.Plant.GetName(cargo_data[2])
	end,

	// Sets the amount of the cargo
	SetAmount = function(cargo_data,val)
		cargo_data[3] = val
	end,

	// How much cargo amount do we have
	GetAmount = function(cargo_data)
		return cargo_data[3]
	end,

	// Display the cargo amount nice
	DisplayAmount = function(val)
		return val .. zgo2.config.UoM
	end,

	// Whats the default sell value of this cargo
	GetSellValue = function(cargo_data)
		return zgo2.Plant.GetSellValue(cargo_data[2])
	end,

	// How much does it cost to ship 1 unit of this cargo
	GetShippingCost = function(cargo_data)
		return 0.5
	end,

	// Gets called before the cargo is saved on the server and lets you modify it
	PreSave = function(cargo_data)
		// Convert the weed id to its uniqueid before saving
		return { "zgo2_weedblock",zgo2.Plant.GetID(cargo_data[2]),cargo_data[3] }
	end,

	// Called after the cargo_data has been loaded from the savefile
	PostLoad = function(cargo_data)
		local listid = zgo2.Plant.GetListID(cargo_data[2])

		// If the list id does not exist anymore then lets remove the cargo be returnings nothing
		if not listid then return nil end

		// Convert the weed id back to its list id
		return { "zgo2_weedblock", listid ,cargo_data[3] }
	end,

	// Mostly used by the contract system to get a random data set of this cargo for a contract
	GetRandom = function()
		return {"zgo2_weedblock",zgo2.Plant.GetRandomID(),math.random(10) * 1000}
	end,

	// Can be used to restrict who is allowed to sell this cargo type
	CanSell = function(cargo_data,ply)
		return zgo2.Player.IsWeedGrower(ply)
	end,

	// Can be used to restrict who is allowed todo this type of cargo contract
	// NOTE If the player cant sell the cargo then this check wont even be called.
	ContractCheck = function(contract_id,contract_data,cargo_data,ply)

		// Quick examble on how any weed contract worth more then 50000 can only be done by superadmins
		/*
			local Earnings = zgo2.Contracts.GetEarnings(contract_id,ply)
			if Earnings > 50000 and not ply:IsSuperAdmin() then return false end
		*/

		// In this examble only the ranks who can grow the weed can also accept contracts for it
		/*
			local WeedData = zgo2.Plant.GetData(cargo_data[2])
			if WeedData and WeedData.ranks and table.Count(WeedData.ranks) > 0 and not zclib.Player.RankCheck(ply, WeedData.ranks) then return false end
		*/

		return true
	end,
})

/*
zgo2.Cargo.Add("zgo2_jar", {
	HasSpillage = true,
	GetAll = function()
		local list = {}
		for k,v in pairs(zgo2.Plant.GetAll()) do table.insert(list,{"zgo2_jar",k,1000}) end
		return list
	end,
	GetData = function(ent)
		local id = ent:GetWeedID()
		if id <= 0 then return end

		return { "zgo2_jar", ent:GetWeedID(), ent:GetWeedAmount() }
	end,
	CanMerge = function(data01, data02) return data01[ 1 ] == data02[ 1 ] and data01[ 2 ] == data02[ 2 ] end,
	Merge = function(data01, data02)
		return { "zgo2_jar", data01[ 2 ], data01[ 3 ] + data02[ 3 ] }
	end,
	GetThumbnailData = function(cargo_data)
		if not cargo_data then return end
		local WeedData = zgo2.Plant.GetData(cargo_data[ 2 ])
		if not WeedData then return end

		return {
			class = "zgo2_jar",
			model = "models/zerochain/props_growop2/zgo2_jar.mdl",
			PlantID = WeedData.uniqueid,
		}
	end,
	GetName = function(cargo_data) return zgo2.Plant.GetName(cargo_data[ 2 ]) end,
	SetAmount = function(cargo_data, val)
		cargo_data[ 3 ] = val
	end,
	GetAmount = function(cargo_data) return cargo_data[ 3 ] end,
	DisplayAmount = function(val) return val .. zgo2.config.UoM end,
	GetSellValue = function(cargo_data) return zgo2.Plant.GetSellValue(cargo_data[ 2 ]) end,
	GetShippingCost = function(cargo_data) return 0.1 end,
	PreSave = function(cargo_data)return { "zgo2_jar", zgo2.Plant.GetID(cargo_data[ 2 ]), cargo_data[ 3 ] }
	end,
	PostLoad = function(cargo_data)
		local listid = zgo2.Plant.GetListID(cargo_data[ 2 ])
		if not listid then return nil end
		return { "zgo2_jar", listid, cargo_data[ 3 ] }
	end,
	GetRandom = function()
		return { "zgo2_jar", zgo2.Plant.GetRandomID(), math.random(10) * 1000 }
	end,
	CanSell = function(cargo_data,ply)
		return true
	end,
	ContractCheck = function(contract_id, contract_data, cargo_data, ply) return true end,
})
*/

hook.Add("zgo2_CargoPickUp_Overwrite","zgo2_CargoPickUp_Overwrite_zgo2",function(ent,ply,ExportCargo)

	if ent:GetClass() == "zgo2_palette" then

		local CargoConfig = zgo2.Cargo.Get("zgo2_weedblock")

		local AddedCargo = false

		for _,weed_id in pairs(ent.WeedList) do
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

			local CargoData = {"zgo2_weedblock",weed_id,zgo2.config.Packer.Capacity}

			if not zgo2.Cargo.CanSell(CargoData,ply) then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

			// Lets try to merge the data in to a existing cargo that matches according to the can merge function
			for id,dat in pairs(ExportCargo) do
				if CargoConfig.CanMerge(dat,CargoData) then
					ExportCargo[id] = CargoConfig.Merge(dat,CargoData)
					CargoData = nil
					AddedCargo = true
					break
				end
			end
			// Stop if we could successfully find and merge the data
			if not CargoData then continue end

			// Create new cargo data
			table.insert(ExportCargo,CargoData)
			AddedCargo = true
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		// Remove the palette
		if AddedCargo then ent:Remove() end

		return ExportCargo
	end
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/marketplace/cargo/sh_zmlab2.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/


/*
	Adds support for selling meth
*/
if not zmlab2 then return end

zgo2.Cargo.Add("zmlab2_item_crate", {

	// Does this cargo get reduced when transported
	HasSpillage = true,

	// Get the data we will use for the export from the entity
	// NOTE Once valid data got returned the entity will be removed
	GetData = function(ent)
		local id = ent:GetMethType()
		if id <= 0 then return end

		return { "zmlab2_item_crate", id, ent:GetMethAmount(), ent:GetMethQuality() }
	end,

	// Returns all possible variations of this cargo type
	GetAll = function()
		local list = {}
		for k, v in pairs(zmlab2.config.MethTypes) do
			table.insert(list, { "zmlab2_item_crate", k, 1000, 100 })
		end
		return list
	end,

	// Can we merge this cargo with another cargo
	CanMerge = function(data01, data02)
		return data01[ 1 ] == data02[ 1 ] and data01[ 2 ] == data02[ 2 ]
	end,

	// Merge the cargo
	Merge = function(data01, data02)
		local NewAmount = data01[ 3 ] + data02[ 3 ]
		local NewQuality = (data01[ 4 ] + data02[ 4 ]) / 2
		return { "zmlab2_item_crate", data01[ 2 ], NewAmount, NewQuality }
	end,

	// Get the display data which will be used for the Snapshoter system to generate a Thumbnail
	GetThumbnailData = function(cargo_data)
		if not cargo_data then return end

		return {
			class = "zmlab2_item_crate",
			model = "models/zerochain/props_methlab/zmlab2_crate.mdl",
			extraData = {
				meth_type = cargo_data[ 2 ],
				meth_amount = cargo_data[ 3 ],
				meth_qual = cargo_data[ 4 ],
			}
		}
	end,

	// Whats the name of the cargo
	GetName = function(cargo_data)
		return zmlab2.Meth.GetName(cargo_data[ 2 ])
	end,

	// Returns the name and any other info we want to display about the cargo
	GetFullName = function(cargo_data)
		return zmlab2.Meth.GetName(cargo_data[ 2 ]) .. " " .. cargo_data[ 4 ] .. "%"
	end,

	// Sets the amount of the cargo
	SetAmount = function(cargo_data, val)
		cargo_data[ 3 ] = val
	end,

	// How much cargo amount do we have
	GetAmount = function(cargo_data)
		return cargo_data[ 3 ]
	end,

	// Display the cargo amount nice
	DisplayAmount = function(val)
		return val .. zmlab2.config.UoM
	end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	// Whats the default sell value of this cargo
	GetSellValue = function(cargo_data)
		return zmlab2.Meth.GetValue(cargo_data[ 2 ], 1, cargo_data[ 4 ])
	end,

	// How much does it cost to ship 1 unit of this cargo
	GetShippingCost = function(cargo_data)
		return 0.7
	end,

	// Gets called before the cargo is saved on the server and lets you modify it
	PreSave = function(cargo_data)
		return { "zmlab2_item_crate", cargo_data[ 2 ], cargo_data[ 3 ], cargo_data[ 4 ] }
	end,

	// Called after the cargo_data has been loaded from the savefile
	PostLoad = function(cargo_data)
		return cargo_data
	end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	// Mostly used by the contract system to get a random data set of this cargo for a contract
	GetRandom = function()
		return { "zmlab2_item_crate", math.random(#zmlab2.config.MethTypes), math.random(10) * 1000 , 100 }
	end,

	// Can be used to restrict who is allowed to sell this cargo type
	CanSell = function(cargo_data,ply)
		return zmlab2.config.Jobs[ zclib.Player.GetJob(ply) ] == true
	end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	// Can be used to restrict who is allowed todo this type of cargo contract
	// NOTE If the player cant sell the cargo then this check wont even be called.
	ContractCheck = function(contract_id, contract_data, cargo_data, ply)
		return zmlab2.config.Jobs[ zclib.Player.GetJob(ply) ] == true
	end
})

hook.Add("zgo2_CargoPickUp_Overwrite","zgo2_CargoPickUp_Overwrite_zmlab2",function(ent,ply,ExportCargo)

	if ent:GetClass() == "zmlab2_item_palette" then

		local CargoConfig = zgo2.Cargo.Get("zmlab2_item_crate")

		local AddedCargo = false

		for _,data in pairs(ent.MethList) do
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

			local CargoData = {"zmlab2_item_crate",data.t,data.a,data.q}

			if not zgo2.Cargo.CanSell(CargoData,ply) then continue end

			// Lets try to merge the data in to a existing cargo that matches according to the can merge function
			for id,dat in pairs(ExportCargo) do
				if CargoConfig.CanMerge(dat,CargoData) then
					ExportCargo[id] = CargoConfig.Merge(dat,CargoData)
					CargoData = nil
					AddedCargo = true
					break
				end
			end
			// Stop if we could successfully find and merge the data
			if not CargoData then continue end

			// Create new cargo data
			table.insert(ExportCargo,CargoData)
			AddedCargo = true
		end

		// Remove the palette
		if AddedCargo then ent:Remove() end

		return ExportCargo
	end
end)

/*
	Bellow we setup some things up to make the meth crate render correct
*/

zclib.CacheModel("models/zerochain/props_methlab/zmlab2_crate.mdl")

zclib.Snapshoter.SetPath("zmlab2_item_crate", function(ItemData)
	if ItemData.extraData.meth_amount > 0 then
		return "zmlab2/crate/crate_" .. math.Round(ItemData.extraData.meth_type) .. "_" .. math.Clamp(5 - math.Round((5 / zmlab2.config.Crate.Capacity) * ItemData.extraData.meth_amount), 1, 5) .. "_" .. math.Round((3 / 100) * ItemData.extraData.meth_qual)
	end
end)

hook.Add("zclib_RenderProductImage", "zclib_RenderProductImage_ZerosMethlab2", function(cEnt, ItemData)
	if zmlab2 and ItemData.class == "zmlab2_item_crate" and ItemData.extraData and ItemData.extraData.meth_amount > 0 then
		local MethMat = zmlab2.Meth.GetMaterial(ItemData.extraData.meth_type, ItemData.extraData.meth_qual)

		if MethMat then
			cEnt:SetSubMaterial(0, "!" .. MethMat)
		end

		local cur_amount = ItemData.extraData.meth_amount
		local bg = math.Clamp(5 - math.Round((5 / zmlab2.config.Crate.Capacity) * cur_amount), 1, 5)
		cEnt:SetBodygroup(0, bg)
	end
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/marketplace/cl_marketplace.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Marketplace = zgo2.Marketplace or {}

/*

	The Marketplace manages which players has what weed in which Marketplace in the world
	Players can sell large amounts of weed from here

*/

/*
	Updates buy_rate of the marketplaces
*/
zgo2.Marketplace.LastUpdateRate = CurTime()
net.Receive("zgo2.Marketplace.UpdateRate", function(len,ply)
    zclib.Debug_Net("zgo2.Marketplace.UpdateRate", len)
	local MarketID = net.ReadUInt(10)
	local BuyRate = net.ReadUInt(10)

	zgo2.Marketplace.List[MarketID].buy_rate = BuyRate

	zgo2.Marketplace.LastUpdateRate = net.ReadUInt(32)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

/*
	Updates what cargo the player has in the specified marketplace
*/
net.Receive("zgo2.Marketplace.UpdateCargo", function(len,ply)
    zclib.Debug_Net("zgo2.Marketplace.UpdateCargo", len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	local id = net.ReadUInt(10)

	local dataLength = net.ReadUInt(16)
    local dataDecompressed = util.Decompress(net.ReadData(dataLength))
    local list = util.JSONToTable(dataDecompressed)

	zgo2.Marketplace.List[id].Cargo = list or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	hook.Run("zgo2.Marketplace.OnCargoUpdate",id)
end)

/*
	Adds a newly created transfer to the transfer list
*/
zgo2.Marketplace.Transfers = {
	/*
		[TransferID] = {StartID = NUMBER,DestinationID = NUMBER, WeedList = TABLE}
	*/
}
net.Receive("zgo2.Marketplace.SendCargo", function(len,ply)
    zclib.Debug_Net("zgo2.Marketplace.SendCargo", len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	local Ply64 = net.ReadString()
	local TransferID = net.ReadString()
	local StartID = net.ReadUInt(10)
	local DestinationID = net.ReadUInt(10)

	local TravelDuration = net.ReadUInt(32)
	local MuleID = net.ReadUInt(32)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	// SUNSET PERF 22/12/2026 : les transferts arrives n'etaient retires que carte ouverte
	for k, v in pairs(zgo2.Marketplace.Transfers) do
		if v.ArivalTime and CurTime() > v.ArivalTime then zgo2.Marketplace.Transfers[k] = nil end
	end

	local Transfer = {
		PlayerName = PlyName,
		Player64 = Ply64,
		MuleID = MuleID,
		StartID = StartID,
		DestinationID = DestinationID,
		TravelDuration = TravelDuration,
		TravelStart = CurTime(),
		// This will be used to auto remove the transfer item later
		ArivalTime = CurTime() + TravelDuration
	}

	zgo2.Marketplace.Transfers[TransferID] = Transfer

	// SUNSET PERF 22/12/2026 : avatar et nom Steam demandes au premier dessin de l'avion (carte ouverte, DrawPlane) et
	// plus chez tous les joueurs a chaque envoi
	Transfer.RequestPlayer = function()
		Transfer.RequestPlayer = nil
		zclib.Avatar.GetMaterial(Ply64, function(mat) Transfer.PlayerAvatar = mat end)
		steamworks.RequestPlayerInfo(Ply64, function(steamName) Transfer.PlayerName = steamName end)
	end

	hook.Run("zgo2.Marketplace.OnTransferCreated",TransferID)
end)
]=])

