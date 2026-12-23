-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_07b4f341f1d9.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/languages/sh_language_tr.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

RCD = RCD or {}
RCD.Language = RCD.Language or {}

RCD.Language["tr"] = {
    ["undefined"] = "tanımsız",
    ["adminMenuConfig"] = "YÖNETİCİ MENÜSÜ - YAPILANDIRMA",
    ["configureGroupsVehicles"] = "Grupları ve Araçları Yapılandır",
    ["groups"] = "GRUPLAR",
    ["vehicles"] = "ARAÇLAR",
    ["createGroup"] = "YENİ BİR GRUP OLUŞTUR",
    ["createVehicle"] = "YENİ BİR ARAÇ OLUŞTUR",
    ["dealerConfiguration"] = "BAYİ YAPILANDIRMASI",
    ["enterDealerName"] = "Bayi Adını Girin",
    ["groupsConfig"] = "Grupların Yapılandırması",
    ["newPlateforms"] = "YENİ BİR SPAWN PLATFORMU",
    ["deletePlateforms"] = "TÜM PLATFORMLARI SİL",
    ["deleteNPC"] = "NPC'Yİ SİL",
    ["saveInformations"] = "TÜM BİLGİLERİ KAYDET",
    ["configureGroups"] = "Grup Bilgilerini Yapılandır",
    ["rankAccess"] = "RÜTBE ERİŞİMİ",
    ["jobAccess"] = "MESLEK ERİŞİMİ",
    ["enterGroupName"] = "Grup Adını Girin",
    ["cancel"] = "İPTAL",
    ["validateCreateGroup"] = "ONAYLA VE GRUP OLUŞTUR",
    ["configureVehicleInformations"] = "Araç Bilgilerini Yapılandır",
    ["preview"] = "ÖNİZLEME",
    ["chooseVehicleClass"] = "Araç Sınıfını Seç...",
    ["chooseVehicleGroup"] = "Araç Grubunu Seç...",
    ["enterVehicleName"] = "Araç Adını Girin",
    ["enterVehiclePrice"] = "Araç Fiyatını Girin",
    ["vehicleView"] = "ARAÇ GÖRÜNÜMÜ",
    ["generalSettings"] = "GENEL AYARLAR",
    ["priceSettings"] = "FİYAT AYARLARI",
    ["validateCreateVehicle"] = "ONAYLA VE ARAÇ OLUŞTUR",
    ["configureAddon"] = "Eklenti Ayarlarını Yapılandır",
    ["beltConfig"] = "KEMER YAPILANDIRMASI",
    ["engineConfig"] = "MOTOR YAPILANDIRMASI",
    ["speedometerConfig"] = "HIZ GÖSTERGESİ YAPILANDIRMASI",
    ["driveConfig"] = "SÜRÜŞ YAPILANDIRMASI",
    ["configureCarDealers"] = "BAYİLERİ YAPILANDIR",
    ["validateSaveSettings"] = "ONAYLA VE AYARLARI KAYDET",
    ["underglow"] = "Araç Aydınlatması",
    ["skins"] = "Dermeler",
    ["bodygroups"] = "Gövde Seçenekleri",
    ["carDealer"] = "Bayi",
    ["spawnVehicle"] = "ARAÇ OLUŞTUR",
    ["bringBack"] = "GERİ GETİR",
    ["testVehicle"] = "ARAÇ TEST ET",
    ["customize"] = "ÖZELLEŞTİR (%s)",
    ["sell"] = "SAT",
    ["buyVehicle"] = "Satın Al",
    ["customizationTitle"] = "ÖZELLEŞTİRME",
    ["mainMenuTitle"] = "ANA MENÜ",
    ["modifyVehicle"] = "ARAÇNIZI ÖZELLEŞTİR",
    ["buySaleVehicles"] = "ARAÇ SATIN ALMA VE SATMA",
    ["vehicleOwned"] = "SAHİP OLUNAN ARAÇ",
    ["vehicleForSale"] = "SATILIK ARAÇ",
    ["allowed"] = "İZİN VERİLDİ",
    ["cantCustomizeVehicle"] = "Bu aracı özelleştiremezsiniz \n Bu rahatsızlık için özür dileriz",
    ["testDrive"] = "Sürüş Testi",
    ["testDriveEnd"] = "Sürüş testi %ss içinde sona eriyor",
    ["addonNotInstalled"] = "%s yüklenmedi",
    ["vehicleTooFar"] = "Araç çok uzakta, özelleştirelemez",
    ["customizeVehicleText"] = "Araç %s için özelleştirdiniz",
    ["invalidUsergroup"] = "Bunu yapmak için doğru kullanıcı grubuna sahip değilsiniz",
    ["invalidJob"] = "Bunu yapmak için doğru mesleğe sahip değilsiniz",
    ["cantAfford"] = "Bunu yapmak için yeterli paranız yok",
    ["buyVehicleText"] = "%s için %s ödediniz",
    ["cantReturnVehicle1"] = "Araç dışarıdayken aracınızı satamazsınız",
    ["sellVehicleText"] = "%s aracınızı %s fiyatına sattınız",
    ["testVehicleText"] = "Araç testini başlattınız, %ss süreniz var",
    ["vehicleAlreadyExited"] = "Bu araç zaten dışarıda",
    ["maxVehicleLimitReached"] = "Maksimum araç sayısına ulaştınız",
    ["canSpawnVehicle2"] = "Test sırasında bir araç çıkarabilirsiniz",
    ["noPlaceAvailable"] = "Mevcut bir yer yok, daha sonra tekrar deneyin",
    ["vehicleExitedText2"] = "%s aracınızı dışarı çıkardınız",
    ["returnAroundVehicles"] = "Araçları etrafınıza geri getirdiniz",
    ["noVehiclesAround"] = "Çevrenizde araç yok",
    ["vehicleTooFarText"] = "Araç çok uzakta, geri alınamaz",
    ["vehicleReturned2"] = "Araç geri alındı",
    ["npcTooFar"] = "Bu işlemi gerçekleştirmek için NPC'ye çok uzaksınız",
    ["npcNotOwnedVehicle"] = "Bu NPC bu araca sahip değil",
    ["cantExitVehicle2"] = "Araç durmadığı için araçtan çıkamazsınız",
    ["cantExitVehicle3"] = "Emniyet kemeri bağlı olduğu için araçtan çıkamazsınız",
    ["invalidGroupName"] = "Grup adı geçersiz",
    ["vehicleGroupEdited"] = "%s grubunu düzenlediniz",
    ["vehicleGroupCreated"] = "%s araç grubunu oluşturdunuz",
    ["invalidGroupVehicle"] = "Geçersiz araç grubu",
    ["vehicleGroupDeleted"] = "#%s araç grubunu sildiniz",
    ["invalidVehicleClass"] = "Araç sınıfı geçersiz",
    ["invalidVehicleName"] = "Araç adı geçersiz",
    ["invalidVehiclePrice"] = "Araç fiyatı geçersiz",
    ["vehicleEdited"] = "%s aracını düzenlediniz",
    ["vehicleCreated"] = "%s aracını oluşturdunuz",
    ["vehicleDeleted"] = "#%s aracını sildiniz",
    ["pnjUpdated"] = "%s NPC'sini güncellediniz",
    ["pnjDeleted"] = "#%s NPC'sini sildiniz",
    ["plateformEditMode"] = "Şu anda platformlarınızı yerleştirme düzeninde bulunuyorsunuz",
    ["beenSaved"] = "%s platform kaydettiniz",
    ["allPlateformsDeleted"] = "Sunucunuzdaki tüm platformları sildiniz",
    ["serverConfigurationUpdated"] = "Sunucu yapılandırmanızı güncellediniz",
    ["close"] = "Kapat",
    ["car"] = "Araba",
    ["returnButton"] = "Geri Dön",
    ["maxSpeed"] = "Maksimum Hız",
    ["horsePower"] = "Beygir Gücü",
    ["wheelsPerAxles"] = "Tekerlek Sayısı",
    ["posX"] = "Konum - X",
    ["angleX"] = "Açı - X",
    ["posY"] = "Konum - Y",
    ["AngleY"] = "Açı - Y",
    ["posZ"] = "Konum - Z",
    ["angleZ"] = "Açı - Z",
    ["fov"] = "FOV",
    ["useCustomNotification"] = "Özel bildirimleri kullan",
    ["enterIntoVehicle"] = "Araça Bin",
    ["currency"] = "Para Birimi",
    ["adminCommand"] = "Yönetici Komutu",
    ["maxVehicle"] = "Maksimum Araç",
    ["testTime"] = "Test Süresi",
    ["distanceToReturn"] = "Dönüş Mesafesi",
    ["underglowKey"] = "Neon Anahtarı",
    ["activateBelt"] = "Emniyet Kemeri Modülünü Etkinleştir",
    ["warningSound"] = "Uyarı Sesi",
    ["beltKey"] = "Kemer Anahtarı",
    ["activateEngine"] = "Motor Modülünü Etkinleştir",
    ["engineKey"] = "Motor Anahtarı",
    ["timeToLunchVehicle"] = "Araç Fırlatma Süresi",
    ["cantLeaveVehicleInMotion"] = "Hareket halindeki araçtan çıkamazsınız",
    ["activateSmallAccident"] = "Küçük Kazaları Etkinleştir",
    ["activateEjectionAccident"] = "Kurtarma Kazaları Etkinleştir",
    ["lowerSpeedToExit"] = "Çıkış için En Düşük Hız",
    ["minDamageSmallAccident"] = "Küçük Kaza İçin Minimum Hasar",
    ["minDamageEjectionAccident"] = "Kurtarma Kaza İçin Minimum Hasar",
    ["activateSpeedometer"] = "Hız Göstergesini Etkinleştir",
    ["activateSimfphysSpeedometer"] = "Simfphys Araçlar için Hız Göstergesini Etkinleştir",
    ["speedometerSize"] = "Hız Göstergesi Boyutu",
    ["count"] = "Sayım",
    ["space"] = "Boşluk",
    ["defaultSkin"] = "Varsayılan Cilt",
    ["choose"] = "Seç",
    ["skin"] = "Cilt",
    ["defaultColor"] = "Varsayılan Renk",
    ["chooseColor"] = "Bir Renk Seç",
    ["configureDefaultColor"] = "Varsayılan Rengi Yapılandır",
    ["setDefaultColor"] = "VARSAYILAN RENK OLARAK AYARLA",
    ["canModifyBodygroup"] = "Bodygroup'u Düzenleyebilir",
    ["canModifySkin"] = "Cilti Düzenleyebilir",
    ["canModifyColor"] = "Rengi Düzenleyebilir",
    ["canModifyUngerglow"] = "Neonu Düzenleyebilir",
    ["canTestVehicle"] = "Araç Testi Yapabilir",
    ["canBuyNitro"] = "Nitro Satın Alabilir",
    ["priceToChangeBodygroups"] = "Bodygroup Değiştirme Fiyatı",
    ["priceToChangeSkins"] = "Cilt Değiştirme Fiyatı",
    ["priceToChangeColors"] = "Renk Değiştirme Fiyatı",
    ["colors"] = "Renkler",
    ["nitro"] = "Nitro",
    ["priceToChangeUnderglow"] = "Neon Değiştirme Fiyatı",
    ["priceToBuyNitro"] = "Nitro Satın Alma Fiyatı",
    ["pourcentSell"] = "Satış İndirimi",
    ["noText"] = "Metin Yok",
    ["invalidText"] = "Geçersiz Metin",
    ["language"] = "Dil",
    ["speedUnit"] = "Hız Birimi",
    ["free"] = "ÜCRETSİZ",
    ["buyForFree"] = "ÜCRETSİZ SATIN AL",
    ["customizePrice"] = "Bu aracı özelleştirmek için yeterli paranız yok",
    ["notEnoughtMoney"] = "Bunu yapmak için yeterli paranız yok",
    ["rentVehc"] = "%s aracını %s fiyatına kiraladınız",
    ["cantSwitch"] = "Emniyet kemerini taktığınız için koltuk değiştiremezsiniz",
    ["canSellWithJob"] = "Bayi olarak görev yaparken araç kiralayabilir",
    ["brakePower"] = "Fren Gücü",
    ["modifyRentVehicle"] = "Araç bilgilerini değiştirdiniz",
    ["refundRentVehicle"] = "%s için geri ödeme aldınız",
    ["turnSpeed"] = "Dönüş Hızı",
    ["mass"] = "Ağırlık",
    ["owned"] = "SAHİPLİK",
    ["cardealerJobSettings"] = "BAYİ GÖREV AYARLARI",
    ["cardealerJobDiscount"] = "Oyuncu tarafından satılan araçlarda fiyat indirimi",
    ["minCommissionPrice"] = "Minimum Komisyon Fiyatı",
    ["maxCommissionPrice"] = "Maksimum Komisyon Fiyatı",
    ["alreadyBought"] = "Bu aracı zaten satın aldığınız için satın alamazsınız",
    ["notGoodTeam"] = "Bunu yapmak için uygun bir ekip üyesi değilsiniz",
    ["rentPrice"] = "Bayi için araç kiralama fiyatı",
    ["vcmodTransfert"] = "Tüm VCMOD verilerini aktar",
    ["wcdTransfert"] = "Tüm WCD verilerini aktar",
    ["advancedTransfert"] = "Tüm ACD verilerini aktar",
    ["modernTransfert"] = "MODERN verilerinin transferi",
    ["compatibilities"] = "UYUMLULUK AYARLARI",
    ["transfertStart"] = "Veri transferini başlattınız, biraz zaman alabilir...",
    ["alreadyTransfert"] = "Bu verileri zaten transfer ettiniz",
    ["problem"] = "Bir sorun oluştu, lütfen tekrar deneyin",
    ["invoiceOptions"] = "Seçenek(ler)",
    ["invoiceCarName"] = "Araba",
    ["invoiceOptionPrice"] = "Seçenek Fiyatı",
    ["invoiceTotalPrice"] = "Toplam Fiyat",
    ["sellerSignature"] = "Satıcı İmzası",
    ["buyerSignature"] = "Alıcı İmzası",
    ["invoice"] = "Fatura",
    ["seller"] = "Satıcı: %s",
    ["chooseSkin"] = "Bir Cilt Seç",
    ["chooseVehicle"] = "Bir Araç Seç",
    ["sign"] = "İmzala",
    ["print"] = "Yazdır",
    ["openAdminConfiguration"] = "YÖNETİCİ YAPILANDIRMASINI AÇ",
    ["selectVehicle"] = "Bir araç seçmelisiniz",
    ["noVehicles"] = "Özelleştirmek için bir aracınız yok",
    ["toolName"] = "NPC Yapılandırma",
    ["toolDesc"] = "NPC'yi yerleştirin ve yapılandırın",
    ["toolLeft1"] = "Platformları görüntülemek için sol tıklama yapın",
    ["toolLeft2"] = "NPC'yi oluşturmak veya düzenlemek için sol tıklayın",
    ["toolRight1"] = "En son yerleştirilen platformu silmek için sağ tıklayın",
    ["toolRight2"] = "Bir NPC'yi silmek için sağ tıklayın",
    ["toolReload1"] = "Platformlarınızı kaydetmek için YENİDEN YÜKLE'ye basın",
    ["toolReload2"] = "Tüm NPC'leri yeniden yüklemek için YENİDEN YÜKLE'ye basın",
    ["invoiceLimit"] = "Aynı anda en fazla fatura sayısına ulaştınız",
    ["stand"] = "STAND",
    ["pressE"] = "E tuşuna basın",
    ["yourCommission"] = "Sizin Komisyonunuz",
    ["rentVehicle"] = "Araç %s için kiralandı",
    ["saveRentInformation"] = "ÖZELLEŞTİR",
    ["startEngineProblem"] = "Araç motoru başlatma sorunu var",
    ["giveVehicle"] = "Araç %s adlı SteamID %s'ye verildi",
    ["areYouSure"] = "EMİN MİSİNİZ?",
    ["carDealerJobConfig"] = "Bayi Mesleği Adı",
    ["reset"] = "SIFIRLA",
    ["acceptedInvoice"] = "%s, aracı %s için %s fiyatına satın aldı",
    ["cantAcceptYourInvoice"] = "Kendi faturanızı kabul edemezsiniz",
    ["import"] = "İçe Aktar",
    ["standTitle"] = "SATICI",
    ["sellVehicle"] = "Araç Satışı",
    ["rentVehicleSpace"] = "Araç kiralamak için yeterli alanınız yok",
    ["nitroKey"] = "Nitro Tuşu",
    ["nitroSpeed"] = "Nitro Hız Çarpanı",
    ["minSpeedNitro"] = "Nitro'yu etkinleştirmek için minimum hız",
    ["cantSell"] = "Bu aracı satamazsınız",
    ["cantSellSetting"] = "Araç satışını devre dışı bırak",
    ["playersManagement"] = "Oyuncu Yönetimi",
    ["open"] = "Aç",
    ["searchDisconnected"] = "BAĞLANTI KESİLMİŞ OYUNCULAR",
    ["connectedPlayers"] = "BAĞLI OYUNCULAR",
    ["selectedPlayer"] = "SEÇİLEN OYUNCU",
    ["allVehicles"] = "TÜM ARAÇLAR",
    ["adminMenuPlayer"] = "YÖNETİCİ MENÜSÜ - OYUNCULAR",
    ["adminMenuPlayerDesc"] = "Oyuncuların satın aldığı araçları yönetin",
    ["modifiedInformation"] = "%s bilgilerini değiştirdiniz",
    ["searchSteamId2"] = "SteamID / SteamID64 ile ara",
    ["refreshList"] = "LİSTELERİ YENİLE",
    ["searchPlayer"] = "BİR OYUNCU ARA",
    ["savePlayerInfo"] = "OYUNCU BİLGİLERİNİ KAYDET",
    ["nitroConfig"] = "NİTRO AYARLARI",
    ["nitroDuration"] = "Nitro Süresi",
    ["nitroCooldowns"] = "Nitro Soğuma Süreleri",
    ["cooldownsNitroNotify"] = "Nitro'nuz hazır değil, bir sonraki kullanıma kadar %ss beklemeniz gerekiyor",
    ["alreadyRented"] = "Bu aracı zaten kiraladınız",
    ["sellVehicleRented"] = "%s, aracı %s fiyatına sattınız",
    ["boatSettingText"] = "Araç bir tekne mi?",
    ["disableBeltVehicle"] = "Bu araç için emniyet kemeri modülünü devre dışı bırak",
    ["disableEngineVehicle"] = "Bu araç için motor modülünü devre dışı bırak",
    ["defaultUnderglow"] = "Varsayılan Alt Aydınlatma",
    ["defaultBodygroups"] = "Varsayılan Gövde Grupları",
    ["chooseBodygroups"] = "Araç yapılandır",
    ["chooseUnderglow"] = "Alt Aydınlatma Seç",
    ["configuredefaultBodygroups"] = "Varsayılan Gövde Gruplarını Yapılandır",
    ["configuredefaultUnderglow"] = "Varsayılan Alt Aydınlatmayı Yapılandır",
    ["setDefaultBodygroups"] = "GÖVDE GRUPLARINI KAYDET",
    ["setDefaultUnderglow"] = "VARSAYILAN ALT AYDINLATMAYI KAYDET",
    ["usePrecacheModels"] = "Daha iyi performans için ön bellek modellerini kullan",
    ["serverName"] = "Sunucu Adı",
    ["cantTest"] = "Araç testi yapamazsınız",
    ["notPurchasable"] = "SATIN ALINAMAZ",
    ["cantBuy"] = "Araç satın alınamıyor",
    ["maxInvoice"] = "Aynı anda maksimum fatura sayısı",
    ["maxVehicles"] = "Maksimum Araçlar",
    ["configureMaxVehicles"] = "Maksimum Araçları Yapılandır",
    ["saveMaxVehicles"] = "SEÇENEKLERİ ONAYLA",
    ["noLoadHealth"] = "Araç sağlığını kaydetme",
    ["lockVehicle"] = "Araç spawn edilirken kilitli olsun",
    ["resellerTitle"] = "NPC SATICI",
    ["resellerConfigTitle"] = "SATICI YAPILANDIRMASI",
    ["resellerDesc"] = "Çalınan araçları satın alın ve para kazanın",
    ["resellerSell"] = "ARACI %s İÇİN SAT",
    ["insurancePourcentPrice"] = "Araç fiyatına göre sigorta fiyatı yüzdesi",
    ["insuranceSettings"] = "SİGORTA YAPILANDIRMASI",
    ["insuranceModuleActivated"] = "Sigorta sistemi kullan",
    ["removeVehicleInsurance"] = "Oyuncunun sigortası yoksa tahrip olan araçları kalıcı olarak sil",
    ["removeVehicleEverytime"] = "Her koşulda imha edilen araçları kalıcı olarak silin",
    ["payInsurance"] = "SİGORTA (%s)",
    ["insuredVehicle"] = "SİGORTALI ARAÇ",
    ["vehicleTooFarAction"] = "Araç bu işlemi gerçekleştirmek için çok uzak",
    ["insurancePrice"] = "Bu araç için sigorta ödemek için yeterli paranız yok",
    ["resellerDesc"] = "Satıcı adını ve modelini yapılandırın",
    ["resellPourcentPrice"] = "Araç fiyatına göre yeniden satış fiyatı yüzdesi",
    ["maxResellPrice"] = "Araçların maksimum yeniden satış fiyatı",
    ["maxInsurancePrice"] = "Araçların maksimum sigorta fiyatı",
    ["vehicleSpeedSell"] = "Araç satışı için aracın durması gerekiyor",
    ["soldStolenVehicle"] = "Araç %s fiyatına satıldı",
    ["cantSellOwnVehicle"] = "Kendi aracınızı satamazsınız",
    ["vehicleStolenRemove"] = "Araç çalındı ve bir sonraki sefere kalıcı olarak kaybolacak, sigorta satın alın",
    ["vehicleStolenNotRemove"] = "Araç çalındı",
    ["cantResellVehicle"] = "NPC satıcıya araç yeniden satma işlevini devre dışı bırak",
    ["noVehicleAround"] = "Çevrenizde araç yok",
    ["pourcentPriceSellVehicle"] = "Araç yeniden satış fiyatı yüzdesi (0 = varsayılan)",
    ["pourcentInsuranceVehicle"] = "Araç sigorta fiyatı yüzdesi (0 = varsayılan)",
    ["noPermission"] = "Bu işlemi yapma izniniz yok",
    ["garageDisabled"] = "Bu işlemi gerçekleştiremezsiniz çünkü bayi bir garaj değil",
    ["shopDisabled"] = "Bu işlemi gerçekleştiremezsiniz çünkü bayi bir mağaza değil",
    ["disableGarage"] = "Garajı devre dışı bırak",
    ["disableShop"] = "Mağazayı devre dışı bırak",
    ["timeWithInsurance"] = "Araç sigortasıyla çalındığında beklemek için süre",
    ["timeWithoutInsurance"] = "Araç sigortasız çalındığında beklemek için süre",
    ["timeToWaitNotify"] = "Araç çalındı, tekrar kullanılabilir olana kadar %s beklemeniz gerekiyor",
    ["someoneInVehicle"] = "Araçta biri var",
    ["distanceToSell"] = "Araç satışı için maksimum mesafe",
    ["timeToStoleNewVehicle"] = "Yeni bir araç çalabilmeniz için beklemek için süre",
    ["notifyToStoleNewVehicle"] = "Yeni bir araç çalabilmeniz için %s beklemeniz gerekiyor",
    ["vehicleDestroyed"] = "Bu işlemi gerçekleştiremezsiniz çünkü araç yok edildi",
    ["cantReturnVehicleDestroyed"] = "Araç yok edildiğinde geri dönüş yapamazsınız",
    ["removeVehicleStolen"] = "Oyuncunun sigortası yoksa çalınan araçları kalıcı olarak sil",
    ["noLoadFuel"] = "Araç yakıtını kaydetme",
    ["searchVehicle"] = "Araç arama",
	["searchBarActivate"] = "Araçları bulmak için arama çubuğunu etkinleştirin",
    ["disableLockVehicle"] = "Bu aracın otomatik kilidini devre dışı bırak",
    ["garageNoShop"] = "Npc üzerindeki garajı devre dışı bıraktığınızda satın alınabilir araçları göremezsiniz",
	["shopNoGarage"] = "Npc üzerindeki dükkanı devre dışı bıraktığınızda sahip olunan araçları göremezsiniz",
	["carDealerNotConfigured"] = "Araba Satıcısında mevcut araç yok",
    ["defaultNitro"] = "Varsayılan nitro",
	["hiçbiri"] = "Hiçbiri",
}
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/sh_advanced_config.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

RCD = RCD or {}
RCD.BaseButton = RCD.BaseButton or {}
RCD.SettingsButton = RCD.SettingsButton or {}

--[[ Vehicle blacklisted ]]
RCD.VehicleBlacklisted = {
    ["Seat_Airboat"] = true,
    ["Chair_Office2"] = true,
    ["Chair_Plastic"] = true,
    ["Seat_Jeep"] = true,
    ["Chair_Office1"] = true,
    ["Chair_Wood"] = true,
    ["prop_vehicle_prisoner_pod"] = true,
}

--[[ Default Settings toggle ]]
RCD.ToggleDefaultSettings = {
    ["owned"] = true,
    ["forSale"] = true,
    ["allowed"] = true,
}

--[[ All buttons on the main menu]]
RCD.BaseButton = {
    {
        ["name"] = "close",
        ["mat"] = RCD.Materials["icon_close"],
        ["func"] = function(panel)
            if not IsValid(panel) then return end
            
            panel:Remove()
        end,
    },
    {
        ["name"] = "paint",
        ["mat"] = RCD.Materials["icon_paint"],
        ["func"] = function(panel)
            if RCD.CountVehicleBought() <= 0 then RCD.Notification(5, RCD.GetSentence("noVehicles")) return end
            RCD.ReloadVehiclesList(true)
        end,
    },
    {
        ["name"] = "returnButton",
        ["mat"] = RCD.Materials["icon_leave"],
        ["func"] = function(panel)            
            net.Start("RCD:Main:Client")
                net.WriteUInt(6, 4)
            net.SendToServer()
        end,
    },
    {
        ["name"] = "car",
        ["mat"] = RCD.Materials["icon_car"],
        ["func"] = function(panel)
            RCD.ReloadVehiclesList(false)
        end,
    },
}

--[[ All sliders on the main menu ]]
RCD.SettingsSlider = {
    ["default"] = {
        {
            ["name"] = "maxSpeed",
            ["max"] = 300,
            ["func"] = function(tbl)
                return tbl["engine"] and tbl["engine"]["maxspeed"] or 0
            end,
        },
        {
            ["name"] = "horsePower",
            ["max"] = 800,
            ["func"] = function(tbl)    
                return tbl["engine"] and tbl["engine"]["horsepower"] or 0
            end,
        },
        {
            ["name"] = "wheelsPerAxles",
            ["max"] = 8,
            ["func"] = function(tbl)
    
                return tbl["wheelsperaxle"] or 0
            end,
        },
    },
    ["simfphys"] = {
        {
            ["name"] = "brakePower",
            ["max"] = 300,
            ["func"] = function(tbl)
                tbl["Members"] = tbl["Members"] or {}

                return tbl["Members"]["PeakTorque"] or 0
            end,
        },
        {
            ["name"] = "turnSpeed",
            ["max"] = 80,
            ["func"] = function(tbl)
                tbl["Members"] = tbl["Members"] or {}

                return tbl["Members"]["TurnSpeed"] or 0
            end,
        },
        {
            ["name"] = "mass",
            ["max"] = 5000,
            ["func"] = function(tbl)
                tbl["Members"] = tbl["Members"] or {}

                return tbl["Members"]["Mass"] or 0
            end,
        },
    }
}

--[[ All compatibilities options ]]
RCD.CompatibilitiesOptions = { 
    ["saveHealth"] = {
        ["type"] = "number",
        ["get"] = function(ent, vehicleId)
            local health = 100
            if not IsValid(ent) then return health end

            if not ent.IsSimfphyscar then
                if SVMOD and SVMOD:IsVehicle(ent) then
                    health = ent:SV_GetHealth()
                elseif VC && isfunction(ent.VC_getHealth) then
                    health = ent:VC_getHealth(true)
                end
            else
                health = ent:GetCurHealth()
            end

            return health
        end,
        ["set"] = function(ent, value, vehicleId)
            local noLoadHealth =  RCD.GetSetting("noLoadHealth", "boolean")
            if noLoadHealth then return end

            local health = (tonumber(value) or 100)
            if not IsValid(ent) then return health end
            
            if not isnumber(health) or health <= 10 then health = 100 end
            
            if not ent.IsSimfphyscar then
                if SVMOD and SVMOD:IsVehicle(ent) then
                    ent:SV_SetHealth(health)
                elseif VC && isfunction(ent.VC_getHealthMax) then
                    local maxHealth = (ent:VC_getHealthMax() or 100)
                    ent:VC_setHealth(maxHealth*((health or 100)/100))
                end
            else
                ent:SetCurHealth(health)
            end
        end,
    },
    ["saveFuel"] = {
        ["type"] = "number",
        ["get"] = function(ent, vehicleId)
            local fuel = 100
            if not IsValid(ent) then return fuel end

            if not ent.IsSimfphyscar then
                if SVMOD and SVMOD:IsVehicle(ent) then
                    fuel = ent:SV_GetFuel()
                elseif VC && isfunction(ent.VC_getHealth) then
                    fuel = ent:VC_fuelGet()
                end
            else
                fuel = ent:GetFuel() 
            end

            return fuel
        end,
        ["set"] = function(ent, value, vehicleId)
            local noLoadFuel =  RCD.GetSetting("noLoadFuel", "boolean")
            if noLoadFuel then return end

            local fuel = (tonumber(value) or 100)
            if not IsValid(ent) then return fuel end
                        
            if not ent.IsSimfphyscar then
                if SVMOD and SVMOD:IsVehicle(ent) then
                    ent:SV_SetFuel(fuel)
                elseif VC && isfunction(ent.VC_fuelSet) then
                    ent:VC_fuelSet(fuel)
                end
            else
                ent:SetFuel(fuel)
            end
        end,
    },
    ["insuranceWaitingTime"] = {
        ["type"] = "number",
        ["get"] = function(ent, vehicleId)
            return (ent.RCDWaitingTime or 0)
        end,
        ["set"] = function(ent, value, vehicleId) end,
    },
}

-- [[ A list of all list.Get(...) for vehicles ]]
RCD.VehiclesListNames = {
    "Vehicles",
    "simfphys_vehicles",
    "VJBASE_SPAWNABLE_NPC",
}

-- [[ A list of all list.Get(...) for entities ]]
RCD.VehiclesListFunction = {
    ["VJBASE_SPAWNABLE_NPC"] = function(tbl, listName)
        local entities = scripted_ents.GetList()
        
        for k, v in pairs(tbl) do
            if SERVER then
                local entTbl = entities[k] or {}
                local tblT = entTbl.t or {}

                local model = tblT.Model or ""

                if istable(model) then
                    model = model[1] or ""
                end

                v.Model = model
                RCD.SetVariablesWithoutEntities(k, model, nil, false)
            else
                v.Model = RCD.GetVariablesWithoutEntities(k) or ""
            end
        end

        if SERVER then
            RCD.SyncVariablesWithoutEntities(nil, nil)
        end

        return tbl
    end,
}

--[[ This is the default configuration ]]
RCD.DefaultSettings = RCD.DefaultSettings or {
    ["lang"] = "en",
    ["testTime"] = 60,
    ["distToReturn"] = 50000,
    ["activateNotification"] = true,
    ["adminCommand"] = "/rcd",
    ["engineKey"] = KEY_M,
    ["nitroKey"] = KEY_LSHIFT,
    ["nitroSpeed"] = 1,
    ["minSpeedNitro"] = 30,
    ["engineActivate"] = true,
    ["lockVehicle"] = true,
    ["engineTime"] = 2,
    ["serverName"] = "KOBRALOST",
    ["precacheModels"] = false,
    ["beltActivate"] = true,
    ["beltKey"] = KEY_G,
    ["underglowKey"] = KEY_F,
    ["beltWarningSound"] = true,
    ["unitChoose"] = "kmh",
    ["cantExitModule"] = true,
    ["exitKMH"] = 20,
    ["smallAccidentActivate"] = true,
    ["smallAccidentMinDamage"] = 20,
    ["ejectActivate"] = true,
    ["ejectMinDamage"] = 40,
    ["speedometerActivate"] = true,
    ["garageNoShop"] = true,
    ["shopNoGarage"] = true,
    ["speedometerPosX"] = 0.89,
    ["speedometerPosY"] = 0.95,
    ["speedometerCount"] = 8,
    ["speedometerSpace"] = 2.5,
    ["activateSimfphysSpeedometer"] = false,
    ["speedometerSize"] = 140,
    ["currency"] = "$",
    ["enterVehicle"] = true,
    ["generalPourcentSell"] = 50,
    ["carDealerJob"] = "Citizen",
    ["nitroDuration"] = 2,
    ["nitroCooldowns"] = 30,
    ["maxInvoice"] = 1,
    ["maxPlayerVehicles"] = {},
    ["insurancePourcentPrice"] = 5,
    ["resellPourcentPrice"] = 5,
    ["maxResellPrice"] = 100000,
    ["maxInsurancePrice"] = 100000,
    ["insuranceModuleActivated"] = false,
    ["removeVehicleInsurance"] = false,
    ["timeWithoutInsurance"] = 60,
    ["timeWithInsurance"] = 60,
    ["distanceToSell"] = 30000,
    ["timeToStoleNewVehicle"] = 60,
    ["cantReturnVehicleDestroyed"] = false,
    ["removeVehicleEverytime"] = false,
    ["noLoadHealth"] = false,
    ["noLoadFuel"] = false,
    ["removeVehicleStolen"] = false,
    ["searchBarActivate"] = false,
}

--[[ All things used on accordion, and other stuff ]] 
RCD.ParametersConfig = {
    ["vehiclePosition"] = {
        { --Line on the accordion
            { -- Number of params on the line
                ["class"] = "RCD:Slider", -- Panel to create on the right
                ["text"] = "posX", -- Text on the left
                ["sizeX"] = 0.14, -- Size X of the right panel
                ["sizeY"] = 0.05, -- Size Y of the right panel
                ["posX"] = 0.115, -- Pos X of the right panel
                ["posY"] = 0, -- Pos Y of the right panel
                ["func"] = function(pnl, panelLink, editVehicle) -- Function when the accordion is initialize
                    if IsValid(panelLink) then
                        local ent = panelLink.Entity
                        if not IsValid(ent) then return end

                        pnl:SetMinMax(-200, 200)

                        RCD.vehicleConfig = RCD.vehicleConfig or {}
                        RCD.vehicleConfig["vector"] = panelLink:GetLookAt()

                        pnl.OnValueChanged = function(pnl, number)
                            RCD.vehicleConfig["vector"][1] = number
                            local pos = Vector(RCD.vehicleConfig["vector"])

                            panelLink:SetLookAt(pos)
                        end

                        pnl.RCDLerp = RCD.vehicleConfig["vector"]
                        pnl.Think = function()
                            pnl.RCDLerp = LerpVector(FrameTime()*5, pnl.RCDLerp, RCD.vehicleConfig["vector"])

                            panelLink:SetLookAt(pnl.RCDLerp)
                        end
                        
                        if editVehicle && editVehicle["options"] && isvector(editVehicle["options"]["vector"]) then
                            RCD.vehicleConfig["vector"] = editVehicle["options"]["vector"]

                            pnl:SetValue(editVehicle["options"]["vector"][1])
                        end
                    end 
                end, 
            },
            {
                ["class"] = "RCD:Slider",
                ["text"] = "angleX",
                ["sizeX"] = 0.14,
                ["sizeY"] = 0.05,
                ["posX"] = 0.115,
                ["posY"] = 0,
                ["func"] = function(pnl, panelLink, editVehicle)
                    if IsValid(panelLink) then
                        local ent = panelLink.Entity
                        if not IsValid(ent) then return end

                        pnl:SetMinMax(-180, 180)

                        RCD.vehicleConfig = RCD.vehicleConfig or {}
                        RCD.vehicleConfig["angle"] = ent:GetAngles()

                        pnl.OnValueChanged = function(pnl, number)
                            RCD.vehicleConfig["angle"][1] = number

                            ent:SetAngles(RCD.vehicleConfig["angle"])
                        end

                        pnl.RCDLerp = ent:GetAngles()
                        pnl.Think = function()
                            pnl.RCDLerp = LerpAngle(FrameTime()*5, pnl.RCDLerp, RCD.vehicleConfig["angle"])

                            ent:SetAngles(pnl.RCDLerp)
                        end

                        if editVehicle && editVehicle["options"] && isangle(editVehicle["options"]["angle"]) then
                            RCD.vehicleConfig["angle"] = editVehicle["options"]["angle"]

                            pnl:SetValue(editVehicle["options"]["angle"][1])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:Slider",
                ["text"] = "posY",
                ["sizeX"] = 0.14,
                ["sizeY"] = 0.05,
                ["posX"] = 0.115,
                ["posY"] = 0,
                ["func"] = function(pnl, panelLink, editVehicle)
                    if IsValid(panelLink) then
                        pnl:SetMinMax(-200, 200)

                        pnl.OnValueChanged = function(pnl, number)
                            RCD.vehicleConfig["vector"][2] = number
                            local pos = Vector(RCD.vehicleConfig["vector"])

                            panelLink:SetLookAt(pos)
                        end

                        if editVehicle && editVehicle["options"] && isvector(editVehicle["options"]["vector"]) then
                            pnl:SetValue(editVehicle["options"]["vector"][2])
                        end
                    end
                end,
            },
            {
                ["class"] = "RCD:Slider",
                ["text"] = "AngleY",
                ["sizeX"] = 0.14,
                ["sizeY"] = 0.05,
                ["posX"] = 0.115,
                ["posY"] = 0,
                ["func"] = function(pnl, panelLink, editVehicle)
                    if IsValid(panelLink) then
                        local ent = panelLink.Entity
                        if not IsValid(ent) then return end

                        pnl:SetMinMax(-180, 180)

                        pnl.OnValueChanged = function(pnl, number)
                            RCD.vehicleConfig["angle"][2] = number
                            local ang = Angle(RCD.vehicleConfig["angle"])

                            ent:SetAngles(ang)
                        end

                        if editVehicle && editVehicle["options"] && isangle(editVehicle["options"]["angle"]) then
                            pnl:SetValue(editVehicle["options"]["angle"][2])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:Slider",
                ["text"] = "posZ",
                ["sizeX"] = 0.14,
                ["sizeY"] = 0.05,
                ["posX"] = 0.115,
                ["posY"] = 0,
                ["func"] = function(pnl, panelLink, editVehicle)
                    if IsValid(panelLink) then
                        pnl:SetMinMax(-200, 200)

                        local oldPos = panelLink:GetLookAt()

                        pnl.OnValueChanged = function(pnl, number)
                            RCD.vehicleConfig["vector"][3] = number
                            local pos = Vector(RCD.vehicleConfig["vector"])

                            panelLink:SetLookAt(pos)
                        end

                        if editVehicle && editVehicle["options"] && isvector(editVehicle["options"]["vector"]) then
                            pnl:SetValue(editVehicle["options"]["vector"][3])
                        end
                    end
                end,
            },
            {
                ["class"] = "RCD:Slider",
                ["text"] = "angleZ",
                ["sizeX"] = 0.14,
                ["sizeY"] = 0.05,
                ["posX"] = 0.115,
                ["posY"] = 0,
                ["func"] = function(pnl, panelLink, editVehicle)
                    if IsValid(panelLink) then
                        local ent = panelLink.Entity
                        if not IsValid(ent) then return end

                        pnl:SetMinMax(-180, 180)

                        pnl.OnValueChanged = function(pnl, number)
                            RCD.vehicleConfig["angle"][3] = number
                            local ang = Angle(RCD.vehicleConfig["angle"])

                            ent:SetAngles(ang)
                        end

                        if editVehicle && editVehicle["options"] && isangle(editVehicle["options"]["angle"]) then
                            pnl:SetValue(editVehicle["options"]["angle"][3])
                        end
                    end
                end,
            },
        },
        -- {
        --     {
        --         ["class"] = "RCD:Slider",
        --         ["text"] = "fov",
        --         ["sizeX"] = 0.14,
        --         ["sizeY"] = 0.05,
        --         ["posX"] = 0.382,
        --         ["posY"] = 0,
        --         ["func"] = function(pnl, panelLink, editVehicle)
        --             if IsValid(panelLink) then
        --                 local ent = panelLink.Entity
        --                 if not IsValid(ent) then return end

        --                 pnl:SetMinMax(-30, 30)
        --                 pnl:SetValue(0)

        --                 RCD.vehicleConfig["fov"] = 0
        --                 local oldFov = panelLink:GetFOV()

        --                 pnl.OnValueChanged = function(pnl, number)
        --                     RCD.vehicleConfig["fov"] = number
                            
        --                     panelLink:SetFOV(oldFov + RCD.vehicleConfig["fov"])
        --                 end

        --                 pnl.RCDLerp = RCD.vehicleConfig["fov"]
        --                 pnl.Think = function()
        --                     pnl.RCDLerp = Lerp(FrameTime()*5, pnl.RCDLerp, RCD.vehicleConfig["fov"])

        --                     panelLink:SetFOV(oldFov + pnl.RCDLerp)
        --                 end

        --                 if editVehicle && editVehicle["options"] && isnumber(editVehicle["options"]["fov"]) then
        --                     pnl:SetValue(editVehicle["options"]["fov"])
        --                 end
        --             end
        --         end,
        --     },
        -- },
        {
            {
                ["class"] = "RCD:Slider",
                ["text"] = "scale",
                ["sizeX"] = 0.14,
                ["sizeY"] = 0.05,
                ["posX"] = 0.382,
                ["posY"] = 0,
                ["func"] = function(pnl, panelLink, editVehicle)
                    if IsValid(panelLink) then
                        local ent = panelLink.Entity
                        if not IsValid(ent) then return end

                        pnl:SetMinMax(0, 1)
                        pnl:SetValue(1)

                        RCD.vehicleConfig["scale"] = 1

                        pnl.OnValueChanged = function(pnl, number)
                            RCD.vehicleConfig["scale"] = number
                            
                            panelLink.Entity:SetModelScale(RCD.vehicleConfig["scale"])
                        end

                        pnl.RCDLerp = RCD.vehicleConfig["scale"]
                        pnl.Think = function()
                            pnl.RCDLerp = Lerp(FrameTime()*5, pnl.RCDLerp, RCD.vehicleConfig["scale"])

                            panelLink.Entity:SetModelScale(pnl.RCDLerp)
                        end

                        if editVehicle && editVehicle["options"] && isnumber(editVehicle["options"]["scale"]) then
                            pnl:SetValue(editVehicle["options"]["scale"])
                        end
                    end
                end,
            },
        },
    },
    ["generalSettings"] = {
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "useCustomNotification",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    RCD.AdvancedConfiguration["settings"] = {}

                    pnl:SetActive(tobool(RCD.DefaultSettings["activateNotification"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["activateNotification"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "usePrecacheModels",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["precacheModels"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["precacheModels"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "garageNoShop",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["garageNoShop"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["garageNoShop"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "shopNoGarage",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["shopNoGarage"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["shopNoGarage"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "searchBarActivate",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["searchBarActivate"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["searchBarActivate"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "enterIntoVehicle",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["enterVehicle"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["enterVehicle"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "cantReturnVehicleDestroyed",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["cantReturnVehicleDestroyed"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["cantReturnVehicleDestroyed"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "lockVehicle",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["lockVehicle"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["lockVehicle"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "noLoadHealth",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["noLoadHealth"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["noLoadHealth"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "noLoadFuel",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["noLoadFuel"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["noLoadFuel"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "serverName",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["serverName"])

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["serverName"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "maxInvoice",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["maxInvoice"])

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["maxInvoice"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "DButton",
                ["text"] = "playersManagement",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetTextColor(RCD.Colors["white100"])
                    pnl:SetFont("RCD:Font:13")
                    
                    pnl.Paint = function(self, w, h)
                        pnl:SetText(RCD.GetSentence("open"))
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end

                    pnl.DoClick = function()
                        if IsValid(settingsMenu) then settingsMenu:Remove() end
                        RCD.ManagePlayers()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:DComboBox",
                ["text"] = "language",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)

                    for k,v in pairs(RCD.Language) do
                        pnl:AddChoice(k)
                    end

                    pnl:ChooseOption(RCD.DefaultSettings["lang"])

                    pnl.OnSelect = function(self, index, text, data)
                        RCD.AdvancedConfiguration["settings"]["lang"] = text
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:DComboBox",
                ["text"] = "speedUnit",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)

                    for k,v in pairs(RCD.UnitConvertion) do
                        pnl:AddChoice(k)
                    end

                    pnl:ChooseOption(RCD.DefaultSettings["unitChoose"])

                    pnl.OnSelect = function(self, index, text, data)
                        RCD.AdvancedConfiguration["settings"]["unitChoose"] = text
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:DComboBox",
                ["text"] = "carDealerJobConfig",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetText("Citizen")

                    for k,v in pairs(team.GetAllTeams()) do
                        pnl:AddChoice(v.Name)
                    end

                    pnl:ChooseOption(RCD.DefaultSettings["carDealerJob"])

                    pnl.OnSelect = function(self, index, text, data)
                        RCD.AdvancedConfiguration["settings"]["carDealerJob"] = text
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:DComboBox",
                ["text"] = "currency",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)

                    for k,v in pairs(RCD.Currencies) do
                        pnl:AddChoice(k)
                    end

                    pnl:ChooseOption(RCD.DefaultSettings["currency"])

                    pnl.OnSelect = function(self, index, text, data)
                        RCD.AdvancedConfiguration["settings"]["currency"] = text
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "adminCommand",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)

                    pnl:SetPlaceHolder(RCD.DefaultSettings["adminCommand"])

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["adminCommand"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "DButton",
                ["text"] = "maxVehicle",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetTextColor(RCD.Colors["white100"])
                    pnl:SetFont("RCD:Font:13")
                    
                    pnl.Paint = function(self, w, h)
                        pnl:SetText(RCD.GetSentence("open"))
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end

                    pnl.DoClick = function(self)
                        local maxVehicles = vgui.Create("DFrame")
                        maxVehicles:SetSize(RCD.ScrW*0.2, RCD.ScrH*0.43)
                        maxVehicles:SetDraggable(true)
                        maxVehicles:MakePopup()
                        maxVehicles:SetTitle("")
                        maxVehicles:ShowCloseButton(false)
                        maxVehicles:Center()
                        maxVehicles.Paint = function(self,w,h)
                            RCD.DrawBlur(self, 4) 
                    
                            draw.RoundedBox(0,0,0,w,h,RCD.Colors["blackpurple"])
                            draw.RoundedBox(0,w/2-RCD.ScrW*0.192/2,h*0.02,RCD.ScrW*0.192, RCD.ScrH*0.062,RCD.Colors["white20"])
                            
                            draw.DrawText(RCD.GetSentence("maxVehicles"), "RCD:Font:10", w*0.05, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
                            draw.DrawText(RCD.GetSentence("configureMaxVehicles"), "RCD:Font:11", w*0.05, h*0.09, RCD.Colors["white100"], TEXT_ALIGN_LEFT)
                        end
                        maxVehicles.OnFocusChanged = function(gained)
                            if not gained then
                                maxVehicles:Remove()
                            end
                        end

                        local scrollPanel = vgui.Create("RCD:DScroll", maxVehicles)
                        scrollPanel:SetSize(RCD.ScrW*0.192, RCD.ScrH*0.295)
                        scrollPanel:SetPos(RCD.ScrW*0.0049, RCD.ScrH*0.078)

                        local userTable = CAMI and CAMI.GetUsergroups() or {}
                        local saveTable = {}
                        for k,v in pairs(userTable) do
                            local rankMax = vgui.Create("DButton", scrollPanel)
                            rankMax:SetSize(0, RCD.ScrH*0.06)
                            rankMax:DockMargin(0,0,3,3)
                            rankMax:Dock(TOP)
                            rankMax:SetText("")
                            
                            rankMax.Paint = function(self, w, h)
                                draw.RoundedBox(5, 0, 0, w, h, RCD.Colors["white5"])
                                draw.SimpleText(k, "RCD:Font:13", w*0.05, h/2, RCD.Colors["white100"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                            end

                            local maxRank = vgui.Create("RCD:TextEntry", rankMax)
                            maxRank:SetSize(RCD.ScrH*0.08, RCD.ScrH*0.035)
                            maxRank:SetPos(RCD.ScrH*0.245, RCD.ScrH*0.015)
                            maxRank:SetRounded(6)
                            maxRank:SetPlaceHolder(1)

                            RCD.DefaultSettings["maxPlayerVehicles"] = RCD.DefaultSettings["maxPlayerVehicles"] or {}

                            local maxVehicles = 1

                            local settingsMaxVehicles = tonumber(RCD.DefaultSettings["maxPlayerVehicles"][k])
                            if isnumber(settingsMaxVehicles) then
                                maxVehicles = settingsMaxVehicles
                            end

                            if isnumber(maxVehicles) then
                                maxRank:SetPlaceHolder(maxVehicles)
                                saveTable[k] = maxVehicles
                            end

                            maxRank.entry.OnChange = function(self)
                                saveTable[k] = maxRank:GetText()
                            end
                        end
                        
                        local save = vgui.Create("RCD:SlideButton", maxVehicles)
                        save:SetSize(RCD.ScrW*0.192, RCD.ScrH*0.041)
                        save:SetPos(RCD.ScrW*0.005, RCD.ScrH*0.38)
                        save:SetText(RCD.GetSentence("saveMaxVehicles"))
                        save:SetFont("RCD:Font:12")
                        save:SetTextColor(RCD.Colors["white"])
                        save:InclineButton(0)
                        save.MinMaxLerp = {100, 200}
                        save:SetIconMaterial(nil)
                        save:SetButtonColor(RCD.Colors["purple"])
                        save.DoClick = function()
                            maxVehicles:Remove()
                            RCD.AdvancedConfiguration["settings"]["maxPlayerVehicles"] = saveTable
                        end

                        local closeLerp = 50
                        local close = vgui.Create("DButton", maxVehicles)
                        close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
                        close:SetPos(RCD.ScrW*0.175, RCD.ScrH*0.028)
                        close:SetText("")
                        close.Paint = function(self,w,h)
                            closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 84e90a8c49a6cc20013a6c91ac1f0df888213cf58c0015b4f8a5edb4ba00fca8
                    
                            surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
                            surface.SetMaterial(RCD.Materials["icon_close"])
                            surface.DrawTexturedRect(0, 0, w, h)
                        end
                        close.DoClick = function()
                            maxVehicles:Remove()
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "testTime",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["testTime"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["testTime"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "distanceToReturn",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["distToReturn"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["distToReturn"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "pourcentSell",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["generalPourcentSell"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["generalPourcentSell"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "DBinder",
                ["text"] = "underglowKey",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetText("KEY_"..input.GetKeyName(RCD.DefaultSettings["underglowKey"]):upper())
                    pnl:SetFont("RCD:Font:13")

                    pnl.OnChange = function(self, key)
                        self:SetText("KEY_"..input.GetKeyName(key):upper())
                        RCD.AdvancedConfiguration["settings"]["underglowKey"] = key
                    end

                    pnl.Paint = function(self, w, h)
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end
                    pnl:SetTextColor(RCD.Colors["white100"])
                end,
            },
        },
    },
    ["insuranceSettings"] = {
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "insuranceModuleActivated",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["insuranceModuleActivated"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["insuranceModuleActivated"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "removeVehicleInsurance",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["removeVehicleInsurance"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["removeVehicleInsurance"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "removeVehicleEverytime",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["removeVehicleEverytime"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["removeVehicleEverytime"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "removeVehicleStolen",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["removeVehicleStolen"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["removeVehicleStolen"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "distanceToSell",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["distanceToSell"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["distanceToSell"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "timeWithInsurance",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["timeWithInsurance"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["timeWithInsurance"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "timeWithoutInsurance",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["timeWithoutInsurance"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["timeWithoutInsurance"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "timeToStoleNewVehicle",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["timeToStoleNewVehicle"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["timeToStoleNewVehicle"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "insurancePourcentPrice",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["insurancePourcentPrice"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["insurancePourcentPrice"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "resellPourcentPrice",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["resellPourcentPrice"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["resellPourcentPrice"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "maxInsurancePrice",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["maxInsurancePrice"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["maxInsurancePrice"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "maxResellPrice",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["maxResellPrice"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["maxResellPrice"] = self:GetText()
                    end
                end,
            },
        },
    },
    ["nitroConfig"] = {
        {
            {
                ["class"] = "DBinder",
                ["text"] = "nitroKey",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetText("KEY_"..input.GetKeyName(RCD.DefaultSettings["nitroKey"]):upper())
                    pnl:SetFont("RCD:Font:13")
    
                    pnl.OnChange = function(self, key)
                        self:SetText("KEY_"..input.GetKeyName(key):upper())
                        RCD.AdvancedConfiguration["settings"]["nitroKey"] = key
                    end
    
                    pnl.Paint = function(self, w, h)
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end
                    pnl:SetTextColor(RCD.Colors["white100"])
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "nitroSpeed",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["nitroSpeed"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)
    
                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["nitroSpeed"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "minSpeedNitro",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["minSpeedNitro"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)
    
                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["minSpeedNitro"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "nitroDuration",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["nitroDuration"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)
    
                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["nitroDuration"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "nitroCooldowns",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["nitroCooldowns"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)
    
                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["nitroCooldowns"] = self:GetText()
                    end
                end,
            },
        },
    },
    ["beltConfig"] = {
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "activateBelt",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["beltActivate"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["beltActivate"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "warningSound",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["beltWarningSound"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["beltWarningSound"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "DBinder",
                ["text"] = "beltKey",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetText("KEY_"..input.GetKeyName(RCD.DefaultSettings["beltKey"]):upper())
                    pnl:SetFont("RCD:Font:13")

                    pnl.OnChange = function(self, key)
                        self:SetText("KEY_"..input.GetKeyName(key):upper())
                        RCD.AdvancedConfiguration["settings"]["beltKey"] = key
                    end

                    pnl.Paint = function(self, w, h)
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end
                    pnl:SetTextColor(RCD.Colors["white100"])
                end,
            },
        },
    },
    ["engineModule"] = {
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "activateEngine",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["engineActivate"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["engineActivate"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "DBinder",
                ["text"] = "engineKey",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetText("KEY_"..input.GetKeyName(RCD.DefaultSettings["engineKey"]):upper())
                    pnl:SetFont("RCD:Font:13")

                    pnl.OnChange = function(self, key)
                        self:SetText("KEY_"..input.GetKeyName(key):upper())
                        RCD.AdvancedConfiguration["settings"]["engineKey"] = key
                    end

                    pnl.Paint = function(self, w, h)
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end
                    pnl:SetTextColor(RCD.Colors["white100"])
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "timeToLunchVehicle",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["engineTime"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["engineTime"] = self:GetText()
                    end
                end,
            },
        },
    },
    ["driveModule"] = {
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "cantLeaveVehicleInMotion",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["cantExitModule"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["cantExitModule"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "activateSmallAccident",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["smallAccidentActivate"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["smallAccidentActivate"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "activateEjectionAccident",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["ejectActivate"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["ejectActivate"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "lowerSpeedToExit",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["exitKMH"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["exitKMH"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "minDamageSmallAccident",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["smallAccidentMinDamage"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 62b7440abd9cee197e0e6087b748ef8266a27118b45c36c949a7b37a23938c4f

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["smallAccidentMinDamage"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "minDamageEjectionAccident",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["ejectMinDamage"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["ejectMinDamage"] = self:GetText()
                    end
                end,
            },
        },
    },
    ["speedometerModule"] = {
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "activateSpeedometer",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["speedometerActivate"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["speedometerActivate"] = bChecked
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "speedometerSize",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["speedometerSize"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["speedometerSize"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "posX",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.199,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(math.Round(RCD.DefaultSettings["speedometerPosX"], 2))
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["speedometerPosX"] = self:GetText()
                    end
                end,
            },
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "posY",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.199,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(math.Round(RCD.DefaultSettings["speedometerPosY"], 2))
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["speedometerPosY"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "count",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.199,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["speedometerCount"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["speedometerCount"] = self:GetText()
                    end
                end,
            },
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "space",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.199,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetPlaceHolder(RCD.DefaultSettings["speedometerSpace"])
                    pnl:SetRounded(6)
                    pnl:SetNumeric(true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 84e90a8c49a6cc20013a6c91ac1f0df888213cf58c0015b4f8a5edb4ba00fca8

                    pnl.entry.OnChange = function(self)
                        RCD.AdvancedConfiguration["settings"]["speedometerSpace"] = self:GetText()
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "activateSimfphysSpeedometer",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(tobool(RCD.DefaultSettings["activateSimfphysSpeedometer"]))

                    pnl.OnChange = function(self, bChecked)
                        RCD.AdvancedConfiguration["settings"]["activateSimfphysSpeedometer"] = bChecked
                    end
                end,
            },
        },
    },
    ["vehicleSettings"] = {
        {
            {
                ["class"] = "RCD:DComboBox",
                ["text"] = "defaultSkin",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:Clear()
                    pnl:SetText(RCD.GetSentence("choose"))
                    pnl:SetRounded(6)

                    if IsValid(panelLink) then

                        local ent = panelLink.Entity
                        if not IsValid(ent) then return end

                        pnl:SetSortItems(false)
                        
                        for i=0, ent:SkinCount()-1 do
                            pnl:AddChoice(RCD.GetSentence("skin").." "..i, i)
                        end

                        pnl.OnSelect = function(panel, index, data)
                            local optionData = panel:GetOptionData(index)

                            RCD.vehicleConfig["skin"] = optionData
                            ent:SetSkin(optionData)
                        end

                        if editVehicle && editVehicle["options"] && isnumber(editVehicle["options"]["skin"]) then
                            RCD.vehicleConfig["skin"] = editVehicle["options"]["skin"]
                            ent:SetSkin(RCD.vehicleConfig["skin"])
                            pnl:SetText(RCD.GetSentence("skin").." "..RCD.vehicleConfig["skin"])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:DComboBox",
                ["text"] = "defaultNitro",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:Clear()
                    pnl:SetText(RCD.GetSentence("choose"))
                    pnl:SetRounded(6)

                    if IsValid(panelLink) then
                        local ent = panelLink.Entity
                        if not IsValid(ent) then return end

                        pnl:SetSortItems(false)
                        
                        for i=0, 3 do
                            pnl:AddChoice((i == 0 and RCD.GetSentence("none") or RCD.GetSentence("nitro").." "..i), i)
                        end

                        pnl.OnSelect = function(panel, index, data)
                            local optionData = panel:GetOptionData(index)

                            RCD.vehicleConfig["defaultNitro"] = optionData
                        end

                        if editVehicle && editVehicle["options"] && isnumber(editVehicle["options"]["defaultNitro"]) then
                            RCD.vehicleConfig["defaultNitro"] = editVehicle["options"]["defaultNitro"]

                            pnl:SetText((RCD.vehicleConfig["defaultNitro"] == 0 and RCD.GetSentence("none") or RCD.GetSentence("nitro").." "..RCD.vehicleConfig["defaultNitro"]))
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "DButton",
                ["text"] = "defaultColor",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    RCD.vehicleConfig["defaultColor"] = RCD.Colors["white"]
                    
                    if editVehicle && editVehicle["options"] && istable(editVehicle["options"]["defaultColor"]) then
                        RCD.vehicleConfig["defaultColor"] = editVehicle["options"]["defaultColor"]
                    end

                    timer.Simple(0, function()
                        if not IsValid(panelLink) then return end
                        panelLink:SetColor(RCD.vehicleConfig["defaultColor"])
                    end)

                    pnl:SetText("")
                    pnl.Paint = function(self,w,h)
                        RCD.DrawCircle(w/2, h/2, h/2, 0, 360, RCD.vehicleConfig["defaultColor"])
                    end
                    pnl.DoClick = function()
                        local chooseColor = vgui.Create("DFrame")
                        chooseColor:SetSize(RCD.ScrW*0.2, RCD.ScrH*0.43)
                        chooseColor:SetDraggable(true)
                        chooseColor:MakePopup()
                        chooseColor:SetTitle("")
                        chooseColor:ShowCloseButton(false)
                        chooseColor:Center()
                        chooseColor.Paint = function(self,w,h)
                            RCD.DrawBlur(self, 4) 
                    
                            draw.RoundedBox(0,0,0,w,h,RCD.Colors["blackpurple"])
                            draw.RoundedBox(0,w/2-RCD.ScrW*0.192/2,h*0.02,RCD.ScrW*0.192, RCD.ScrH*0.062,RCD.Colors["white20"])
                            
                            draw.DrawText(RCD.GetSentence("chooseColor"), "RCD:Font:10", w*0.05, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
                            draw.DrawText(RCD.GetSentence("configureDefaultColor"), "RCD:Font:11", w*0.05, h*0.09, RCD.Colors["white100"], TEXT_ALIGN_LEFT)
                        end
                        chooseColor.OnFocusChanged = function(gained)
                            if not gained then
                                chooseColor:Remove()
                            end
                        end

                        local defaultColor = vgui.Create("RCD:ColorPicker", chooseColor)
                        defaultColor:SetSize(RCD.ScrW*0.192, RCD.ScrH*0.33)
                        defaultColor:SetPos(RCD.ScrW*0.0049, RCD.ScrH*0.078)

                        defaultColor.colorCube.OnUserChanged = function(pnl)
                            local color = pnl:GetRGB()
                            panelLink:SetColor(color)

                            RCD.vehicleConfig["defaultColor"] = Color(color.r, color.g, color.b, color.a)
                        end

                        local choose = vgui.Create("RCD:SlideButton", chooseColor)
                        choose:SetSize(RCD.ScrW*0.192, RCD.ScrH*0.041)
                        choose:SetPos(RCD.ScrW*0.005, RCD.ScrH*0.38)
                        choose:SetText(RCD.GetSentence("setDefaultColor"))
                        choose:SetFont("RCD:Font:12")
                        choose:SetTextColor(RCD.Colors["white"])
                        choose:InclineButton(0)
                        choose.MinMaxLerp = {100, 200}
                        choose:SetIconMaterial(nil)
                        choose:SetButtonColor(RCD.Colors["purple"])
                        choose.DoClick = function()
                            RCD.vehicleConfig["defaultColor"] = defaultColor:GetColor()

                            panelLink:SetColor(RCD.vehicleConfig["defaultColor"])
                            chooseColor:Remove()
                        end

                        local closeLerp = 50
                        local close = vgui.Create("DButton", chooseColor)
                        close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
                        close:SetPos(RCD.ScrW*0.175, RCD.ScrH*0.028)
                        close:SetText("")
                        close.Paint = function(self,w,h)
                            closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))
                    
                            surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
                            surface.SetMaterial(RCD.Materials["icon_close"])
                            surface.DrawTexturedRect(0, 0, w, h)
                        end
                        close.DoClick = function()
                            chooseColor:Remove()
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "DButton",
                ["text"] = "defaultUnderglow",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    RCD.vehicleConfig["defaultUnderglow"] = RCD.Colors["white"]

                    if editVehicle && editVehicle["options"] && istable(editVehicle["options"]["defaultUnderglow"]) then
                        RCD.vehicleConfig["defaultUnderglow"] = editVehicle["options"]["defaultUnderglow"]
                    end

                    pnl:SetText("")
                    pnl.Paint = function(self,w,h)
                        RCD.DrawCircle(w/2, h/2, h/2, 0, 360, RCD.vehicleConfig["defaultUnderglow"])
                    end
                    pnl.DoClick = function()
                        local chooseUnderglow = vgui.Create("DFrame")
                        chooseUnderglow:SetSize(RCD.ScrW*0.2, RCD.ScrH*0.43)
                        chooseUnderglow:SetDraggable(true)
                        chooseUnderglow:MakePopup()
                        chooseUnderglow:SetTitle("")
                        chooseUnderglow:ShowCloseButton(false)
                        chooseUnderglow:Center()
                        chooseUnderglow.Paint = function(self,w,h)
                            RCD.DrawBlur(self, 4) 
                    
                            draw.RoundedBox(0,0,0,w,h,RCD.Colors["blackpurple"])
                            draw.RoundedBox(0,w/2-RCD.ScrW*0.192/2,h*0.02,RCD.ScrW*0.192, RCD.ScrH*0.062,RCD.Colors["white20"])
                            
                            draw.DrawText(RCD.GetSentence("chooseUnderglow"), "RCD:Font:10", w*0.05, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
                            draw.DrawText(RCD.GetSentence("configuredefaultUnderglow"), "RCD:Font:11", w*0.05, h*0.09, RCD.Colors["white100"], TEXT_ALIGN_LEFT)
                        end
                        chooseUnderglow.OnFocusChanged = function(gained)
                            if not gained then
                                chooseUnderglow:Remove()
                            end
                        end

                        local defaultUnderglow = vgui.Create("RCD:ColorPicker", chooseUnderglow)
                        defaultUnderglow:SetSize(RCD.ScrW*0.192, RCD.ScrH*0.33)
                        defaultUnderglow:SetPos(RCD.ScrW*0.0049, RCD.ScrH*0.078)

                        local choose = vgui.Create("RCD:SlideButton", chooseUnderglow)
                        choose:SetSize(RCD.ScrW*0.192, RCD.ScrH*0.041)
                        choose:SetPos(RCD.ScrW*0.005, RCD.ScrH*0.38)
                        choose:SetText(RCD.GetSentence("setDefaultUnderglow"))
                        choose:SetFont("RCD:Font:12")
                        choose:SetTextColor(RCD.Colors["white"])
                        choose:InclineButton(0)
                        choose.MinMaxLerp = {100, 200}
                        choose:SetIconMaterial(nil)
                        choose:SetButtonColor(RCD.Colors["purple"])
                        choose.DoClick = function()
                            RCD.vehicleConfig["defaultUnderglow"] = defaultUnderglow:GetColor()

                            chooseUnderglow:Remove()
                        end

                        local closeLerp = 50
                        local close = vgui.Create("DButton", chooseUnderglow)
                        close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
                        close:SetPos(RCD.ScrW*0.175, RCD.ScrH*0.028)
                        close:SetText("")
                        close.Paint = function(self,w,h)
                            closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))
                    
                            surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
                            surface.SetMaterial(RCD.Materials["icon_close"])
                            surface.DrawTexturedRect(0, 0, w, h)
                        end
                        close.DoClick = function()
                            chooseUnderglow:Remove()
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "DButton",
                ["text"] = "defaultBodygroups",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetText(RCD.GetSentence("choose"))
                    pnl:SetFont("RCD:Font:13")
                    pnl:SetTextColor(RCD.Colors["white100"])

                    pnl.Paint = function(self, w, h)
                        draw.RoundedBox(5, 0, 0, w, h, RCD.Colors["white5"])
                    end

                    RCD.vehicleConfig["defaultBodygroups"] = {}

                    if editVehicle && editVehicle["options"] && istable(editVehicle["options"]["defaultBodygroups"]) then
                        RCD.vehicleConfig["defaultBodygroups"] = editVehicle["options"]["defaultBodygroups"]
                    end

                    timer.Simple(0, function()
                        if IsValid(panelLink.Entity) then
                            for k,v in pairs(RCD.vehicleConfig["defaultBodygroups"]) do
                                if not isnumber(k) or not isnumber(v) then return end
                                panelLink.Entity:SetBodygroup(k, v)
                            end
                        end
                    end)
                                        
                    pnl.DoClick = function()
                        local chooseBodygroups = vgui.Create("DFrame")
                        chooseBodygroups:SetSize(RCD.ScrW*0.2, RCD.ScrH*0.43)
                        chooseBodygroups:SetDraggable(true)
                        chooseBodygroups:MakePopup()
                        chooseBodygroups:SetTitle("")
                        chooseBodygroups:ShowCloseButton(false)
                        chooseBodygroups:Center()
                        chooseBodygroups.Paint = function(self,w,h)
                            RCD.DrawBlur(self, 4) 
                    
                            draw.RoundedBox(0,0,0,w,h,RCD.Colors["blackpurple"])
                            draw.RoundedBox(0,w/2-RCD.ScrW*0.192/2,h*0.02,RCD.ScrW*0.192, RCD.ScrH*0.062,RCD.Colors["white20"])
                            
                            draw.DrawText(RCD.GetSentence("chooseBodygroups"), "RCD:Font:10", w*0.05, h*0.02, RCD.Colors["white"], TEXT_ALIGN_LEFT)
                            draw.DrawText(RCD.GetSentence("configuredefaultBodygroups"), "RCD:Font:11", w*0.05, h*0.09, RCD.Colors["white100"], TEXT_ALIGN_LEFT)
                        end
                        chooseBodygroups.OnFocusChanged = function(gained)
                            if not gained then
                                chooseBodygroups:Remove()
                            end
                        end

                        local dscrollPanel = vgui.Create("RCD:DScroll", chooseBodygroups)
                        dscrollPanel:SetSize(RCD.ScrW*0.192, RCD.ScrH*0.295)
                        dscrollPanel:SetPos(RCD.ScrW*0.0049, RCD.ScrH*0.078)

                        for k,v in pairs(panelLink.Entity:GetBodyGroups()) do
                            if v.name == "" or table.Count(v.submodels) <= 1 then continue end

                            local comboBox = vgui.Create("RCD:DComboBox", dscrollPanel)
                            comboBox:SetSize(0, RCD.ScrH*0.06)
                            comboBox:DockMargin(0,0,3,3)
                            comboBox:Dock(TOP)
                            comboBox:SetText(v.name)
                            comboBox:SetRounded(6)
                            
                            for _, subModel in pairs(v.submodels) do
                                comboBox:AddChoice(subModel, v.id)
                            end

                            comboBox.OnSelect = function(self, index, value, data)
                                index = index-1

                                panelLink.Entity:SetBodygroup(data, index)
                                RCD.vehicleConfig["defaultBodygroups"][data] = index
                            end
                        end

                        local choose = vgui.Create("RCD:SlideButton", chooseBodygroups)
                        choose:SetSize(RCD.ScrW*0.192, RCD.ScrH*0.041)
                        choose:SetPos(RCD.ScrW*0.005, RCD.ScrH*0.38)
                        choose:SetText(RCD.GetSentence("setDefaultBodygroups"))
                        choose:SetFont("RCD:Font:12")
                        choose:SetTextColor(RCD.Colors["white"])
                        choose:InclineButton(0)
                        choose.MinMaxLerp = {100, 200}
                        choose:SetIconMaterial(nil)
                        choose:SetButtonColor(RCD.Colors["purple"])
                        choose.DoClick = function()
                            chooseBodygroups:Remove()
                        end

                        local closeLerp = 50
                        local close = vgui.Create("DButton", chooseBodygroups)
                        close:SetSize(RCD.ScrH*0.026, RCD.ScrH*0.026)
                        close:SetPos(RCD.ScrW*0.175, RCD.ScrH*0.028)
                        close:SetText("")
                        close.Paint = function(self,w,h)
                            closeLerp = Lerp(FrameTime()*5, closeLerp, (close:IsHovered() and 50 or 100))
                    
                            surface.SetDrawColor(ColorAlpha(RCD.Colors["white100"], closeLerp))
                            surface.SetMaterial(RCD.Materials["icon_close"])
                            surface.DrawTexturedRect(0, 0, w, h)
                        end
                        close.DoClick = function()
                            chooseBodygroups:Remove()
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "cantResellVehicle",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(true)
                    RCD.vehicleConfig["cantResellVehicle"] = false

                    pnl.OnChange = function()
                        RCD.vehicleConfig["cantResellVehicle"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["cantResellVehicle"]) then
                        RCD.vehicleConfig["cantResellVehicle"] = editVehicle["options"]["cantResellVehicle"]

                        pnl:SetActive(RCD.vehicleConfig["cantResellVehicle"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "canModifyBodygroup",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(true)
                    RCD.vehicleConfig["canChangeBodygroup"] = true

                    pnl.OnChange = function()
                        RCD.vehicleConfig["canChangeBodygroup"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["canChangeBodygroup"]) then
                        RCD.vehicleConfig["canChangeBodygroup"] = editVehicle["options"]["canChangeBodygroup"]

                        pnl:SetActive(RCD.vehicleConfig["canChangeBodygroup"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "canModifySkin",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(true)
                    RCD.vehicleConfig["canChangeSkin"] = true

                    pnl.OnChange = function()
                        RCD.vehicleConfig["canChangeSkin"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["canChangeSkin"]) then
                        RCD.vehicleConfig["canChangeSkin"] = editVehicle["options"]["canChangeSkin"]

                        pnl:SetActive(RCD.vehicleConfig["canChangeSkin"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "canModifyColor",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(true)
                    RCD.vehicleConfig["canChangeColor"] = true

                    pnl.OnChange = function()
                        RCD.vehicleConfig["canChangeColor"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["canChangeColor"]) then
                        RCD.vehicleConfig["canChangeColor"] = editVehicle["options"]["canChangeColor"]

                        pnl:SetActive(RCD.vehicleConfig["canChangeColor"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "canModifyUngerglow",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(true)
                    RCD.vehicleConfig["canChangeUngerglow"] = true

                    pnl.OnChange = function()
                        RCD.vehicleConfig["canChangeUngerglow"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["canChangeUngerglow"]) then
                        RCD.vehicleConfig["canChangeUngerglow"] = editVehicle["options"]["canChangeUngerglow"]

                        pnl:SetActive(RCD.vehicleConfig["canChangeUngerglow"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "canTestVehicle",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(true)
                    RCD.vehicleConfig["canTestVehicle"] = true

                    pnl.OnChange = function()
                        RCD.vehicleConfig["canTestVehicle"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["canTestVehicle"]) then
                        RCD.vehicleConfig["canTestVehicle"] = editVehicle["options"]["canTestVehicle"]

                        pnl:SetActive(RCD.vehicleConfig["canTestVehicle"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "canBuyNitro",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl.OnChange = function()
                        RCD.vehicleConfig["canBuyNitro"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["canBuyNitro"]) then
                        RCD.vehicleConfig["canBuyNitro"] = editVehicle["options"]["canBuyNitro"]

                        pnl:SetActive(RCD.vehicleConfig["canBuyNitro"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "cantBuy",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(false)
                    RCD.vehicleConfig["cantBuyVehicle"] = false

                    pnl.OnChange = function()
                        RCD.vehicleConfig["cantBuyVehicle"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["cantBuyVehicle"]) then
                        RCD.vehicleConfig["cantBuyVehicle"] = editVehicle["options"]["cantBuyVehicle"]

                        pnl:SetActive(RCD.vehicleConfig["cantBuyVehicle"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "cantSellSetting",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl.OnChange = function()
                        RCD.vehicleConfig["cantSell"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["cantSell"]) then
                        RCD.vehicleConfig["cantSell"] = editVehicle["options"]["cantSell"]

                        pnl:SetActive(RCD.vehicleConfig["cantSell"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "boatSettingText",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl.OnChange = function()
                        RCD.vehicleConfig["isBoat"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["isBoat"]) then
                        RCD.vehicleConfig["isBoat"] = editVehicle["options"]["isBoat"]

                        pnl:SetActive(RCD.vehicleConfig["isBoat"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "disableBeltVehicle",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl.OnChange = function()
                        RCD.vehicleConfig["disableBeltVehicle"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["disableBeltVehicle"]) then
                        RCD.vehicleConfig["disableBeltVehicle"] = editVehicle["options"]["disableBeltVehicle"]

                        pnl:SetActive(RCD.vehicleConfig["disableBeltVehicle"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "disableEngineVehicle",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl.OnChange = function()
                        RCD.vehicleConfig["disableEngineVehicle"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["disableEngineVehicle"]) then
                        RCD.vehicleConfig["disableEngineVehicle"] = editVehicle["options"]["disableEngineVehicle"]

                        pnl:SetActive(RCD.vehicleConfig["disableEngineVehicle"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "disableLockVehicle",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl.OnChange = function()
                        RCD.vehicleConfig["disableLockVehicle"] = pnl:GetActive()
                    end

                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["disableLockVehicle"]) then
                        RCD.vehicleConfig["disableLockVehicle"] = editVehicle["options"]["disableLockVehicle"]

                        pnl:SetActive(RCD.vehicleConfig["disableLockVehicle"])
                    end
                end,
            },
        },
    },
    ["cardealerVehicles"] = {
        {
            {
                ["class"] = "RCD:CheckBox",
                ["text"] = "canSellWithJob",
                ["sizeX"] = 0.02,
                ["sizeY"] = 0.02,
                ["posX"] = 0.51,
                ["posY"] = 0.015,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetActive(false)
                    RCD.vehicleConfig["canSellWithJob"] = false
    
                    pnl.OnChange = function()
                        RCD.vehicleConfig["canSellWithJob"] = pnl:GetActive()
                    end
    
                    if editVehicle && editVehicle["options"] && isbool(editVehicle["options"]["canSellWithJob"]) then
                        RCD.vehicleConfig["canSellWithJob"] = editVehicle["options"]["canSellWithJob"]
    
                        pnl:SetActive(RCD.vehicleConfig["canSellWithJob"])
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "cardealerJobDiscount",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.468,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("80")
                    pnl:SetNumeric(true)

                    RCD.vehicleConfig["cardealerJobDiscount"] = 80

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["cardealerJobDiscount"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["cardealerJobDiscount"])

                        if isnumber(price) then
                            RCD.vehicleConfig["cardealerJobDiscount"] = price

                            pnl:SetText(RCD.vehicleConfig["cardealerJobDiscount"])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "rentPrice",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.468,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("10000")
                    pnl:SetNumeric(true)

                    RCD.vehicleConfig["rentPrice"] = 10000

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["rentPrice"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["rentPrice"])

                        if isnumber(price) then
                            RCD.vehicleConfig["rentPrice"] = price

                            pnl:SetText(RCD.vehicleConfig["rentPrice"])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "minCommissionPrice",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.2,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("0")
                    pnl:SetNumeric(true)

                    RCD.vehicleConfig["minCommissionPrice"] = 0

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["minCommissionPrice"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["minCommissionPrice"])

                        if isnumber(price) then
                            RCD.vehicleConfig["minCommissionPrice"] = price

                            pnl:SetText(RCD.vehicleConfig["minCommissionPrice"])
                        end
                    end
                end,
            },
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "maxCommissionPrice",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.2,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("1000")
                    pnl:SetNumeric(true)

                    RCD.vehicleConfig["maxCommissionPrice"] = 1000

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["maxCommissionPrice"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["maxCommissionPrice"])

                        if isnumber(price) then
                            RCD.vehicleConfig["maxCommissionPrice"] = price

                            pnl:SetText(RCD.vehicleConfig["maxCommissionPrice"])
                        end
                    end
                end,
            },
        },
    },
    ["customizationColors"] = {
        {
            {
                ["class"] = "RCD:ColorPicker",
                ["text"] = "",
                ["sizeX"] = 0.14,
                ["sizeY"] = 0.3,
                ["posX"] = 0,
                ["posY"] = 0.005,
                ["sizeYPanel"] = 0.328,
                ["disableBackgroundColor"] = true,
                ["func"] = function(pnl, vehicleModel, editVehicle, self)
                    RCD.customization = {}
                    RCD.ClientTable["priceCustomization"] = 0

                    pnl.colorCube.OnUserChanged = function(pnl)
                        local color = pnl:GetRGB()

                        vehicleModel.Vehicles[RCD.ClientTable["vehicleId"]].RCDColor = color
                        RCD.customization["vehicleColor"] = color

                        local oldCustomization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]
                        oldCustomization = oldCustomization["customization"] or {}
                        
                        local price = RCD.GetPriceCustomization(RCD.ClientTable["vehicleSelected"]["options"], oldCustomization, RCD.customization)
                        RCD.ClientTable["priceCustomization"] = price
                    end

                    local reset = vgui.Create("RCD:Button", self)
                    reset:SetSize(RCD.ScrW*0.142, RCD.ScrW*0.016)
                    reset:SetPos(RCD.ScrW*0.003, RCD.ScrH*0.335)
                    reset:SetIconMaterial(nil)
                    reset:SetValue(RCD.GetSentence("reset"))
                    reset:SetHoveredColor(RCD.Colors["white80"])
                    reset:SetBackgroundColor(RCD.Colors["purple"])
                    reset:SetTextAlignement(TEXT_ALIGN_CENTER)
                    reset.RCDMinMaxLerp = {60, 120}
                    reset.DoClick = function()
                        local oldCustomization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]
                        oldCustomization = oldCustomization["customization"] or {}

                        pnl:SetColor(oldCustomization["vehicleColor"])
                        RCD.customization["vehicleColor"] = oldCustomization["vehicleColor"]

                        local price = RCD.GetPriceCustomization(RCD.ClientTable["vehicleSelected"]["options"], oldCustomization, RCD.customization)
                        RCD.ClientTable["priceCustomization"] = price
                    end

                    if istable(RCD.ClientTable["vehiclesBought"]) && istable(RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]) then
                        local customization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]["customization"] or {}
                        if not istable(customization["vehicleColor"]) then return end

                        pnl:SetColor(customization["vehicleColor"])
                        RCD.customization["vehicleColor"] = customization["vehicleColor"]
                    end
                end,
            },
        }, 
    },
    ["customizationNitro"] = {
        {
            {
                ["class"] = "DPanel",
                ["text"] = "",
                ["sizeX"] = 0.145,
                ["sizeY"] = 0.3,
                ["posX"] = 0,
                ["posY"] = 0.0015,
                ["sizeYPanel"] = 0.3,
                ["disableBackgroundColor"] = true,
                ["func"] = function(pnl, vehicleModel, editVehicle, accordion)
                    RCD.customization = RCD.customization or {}

                    local scrollPanel = vgui.Create("RCD:DScroll", pnl)
                    scrollPanel:SetSize(RCD.ScrH*0.0195, RCD.ScrH*0.2)
                    scrollPanel:SetPos(0, RCD.ScrH*0.003)
                    scrollPanel:GetVBar():SetWide(0)
                    
                    local sizeY = 0
                    local options = RCD.ClientTable["vehicleSelected"]["options"] or {}

                    for i=1, 3 do
                        local nitroButton = vgui.Create("RCD:SlideButton", scrollPanel)
                        nitroButton:SetSize(RCD.ScrH*0.0195, RCD.ScrH*0.025)
                        nitroButton:SetText("")
                        nitroButton.MinMaxLerp = {100, 255}
                        nitroButton:SetIconMaterial(nil)
                        nitroButton:Dock(TOP)
                        nitroButton:DockMargin(0,0,0,2)
                        nitroButton:SetButtonColor(RCD.Colors["purple"])
                        nitroButton.PaintOver = function(self,w,h)
                            nitroButton.MinMaxLerp[2] = (RCD.customization["vehicleNitro"] == i) and 100 or 255

                            draw.SimpleText("Level "..i, "RCD:Font:21", w*0.05, h/2, RCD.Colors["white"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                            draw.SimpleText(RCD.formatMoney((options["priceNitro"] or 0)*i), "RCD:Font:21", w*0.95, h/2, RCD.Colors["white100"], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                        end
                        nitroButton.DoClick = function()
                            local oldCustomization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]
                            oldCustomization = oldCustomization["customization"] or {}

                            if (RCD.customization["vehicleNitro"] == i) then
                                RCD.customization["vehicleNitro"] = nil
                            else
                                RCD.customization["vehicleNitro"] = i
                            end
                            
                            local price = RCD.GetPriceCustomization(RCD.ClientTable["vehicleSelected"]["options"], oldCustomization, RCD.customization)
                            RCD.ClientTable["priceCustomization"] = price
                        end

                        sizeY = sizeY + nitroButton:GetTall() + RCD.ScrH*0.005
                    end

                    scrollPanel:SetSize(RCD.ScrW*0.142, sizeY)
                    accordion:SetSizeY(sizeY+RCD.ScrH*0.005, true, true)
                    
                    pnl.Paint = function() end

                    if istable(RCD.ClientTable["vehiclesBought"]) && istable(RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]) then
                        local customization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]["customization"] or {}
                        if not istable(customization["vehicleColor"]) then return end

                        RCD.customization["vehicleNitro"] = customization["vehicleNitro"]
                    end
                end,
            },
        },
    },
    ["customizationNeon"] = {
        {
            {
                ["class"] = "RCD:ColorPicker",
                ["text"] = "",
                ["sizeX"] = 0.14,
                ["sizeY"] = 0.3,
                ["posX"] = 0,
                ["posY"] = 0.005,
                ["sizeYPanel"] = 0.328,
                ["disableBackgroundColor"] = true,
                ["func"] = function(pnl, panelLink, editVehicle, self)
                    RCD.customization = RCD.customization or {}

                    pnl.colorCube.OnUserChanged = function(pnl, color)
                        RCD.customization["vehicleUnderglow"] = color

                        local oldCustomization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]
                        oldCustomization = oldCustomization["customization"] or {}
                        
                        local price = RCD.GetPriceCustomization(RCD.ClientTable["vehicleSelected"]["options"], oldCustomization, RCD.customization)
                        RCD.ClientTable["priceCustomization"] = price
                    end

                    local reset = vgui.Create("RCD:Button", self)
                    reset:SetSize(RCD.ScrW*0.142, RCD.ScrW*0.016)
                    reset:SetPos(RCD.ScrW*0.003, RCD.ScrH*0.335)
                    reset:SetIconMaterial(nil)
                    reset:SetValue(RCD.GetSentence("reset"))
                    reset:SetHoveredColor(RCD.Colors["white80"])
                    reset:SetBackgroundColor(RCD.Colors["purple"])
                    reset:SetTextAlignement(TEXT_ALIGN_CENTER)
                    reset.RCDMinMaxLerp = {60, 120}
                    reset.DoClick = function()
                        local oldCustomization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]
                        oldCustomization = oldCustomization["customization"] or {}

                        pnl:SetColor(oldCustomization["vehicleUnderglow"])
                        RCD.customization["vehicleUnderglow"] = oldCustomization["vehicleUnderglow"]

                        local price = RCD.GetPriceCustomization(RCD.ClientTable["vehicleSelected"]["options"], oldCustomization, RCD.customization)
                        RCD.ClientTable["priceCustomization"] = price
                    end

                    if istable(RCD.ClientTable["vehiclesBought"]) && istable(RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]) then
                        local customization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]["customization"] or {}
                        if not istable(customization["vehicleUnderglow"]) then return end
                        
                        pnl:SetColor(customization["vehicleUnderglow"])
                        RCD.customization["vehicleUnderglow"] = customization["vehicleUnderglow"]
                    end
                end,
            },
        },
    },
    ["customizationSkin"] = {
        {
            {
                ["class"] = "DPanel",
                ["text"] = "",
                ["sizeX"] = 0.145,
                ["sizeY"] = 0.3,
                ["posX"] = 0,
                ["posY"] = 0.0015,
                ["sizeYPanel"] = 0,
                ["disableBackgroundColor"] = true,
                ["func"] = function(pnl, vehicleModel, editVehicle, accordion)
                    RCD.customization = RCD.customization or {}

                    local ent = vehicleModel.Vehicles[RCD.ClientTable["vehicleId"]]
                    if not IsValid(ent) then accordion:Remove() end

                    local skinCount = ent:SkinCount()-1
                    if skinCount <= 0 then accordion:Remove() end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

                    local dIconLayout = vgui.Create("DIconLayout", pnl)
                    dIconLayout:SetSpaceX(RCD.ScrW*0.002)
                    dIconLayout:SetSpaceY(RCD.ScrH*0.005)
                
                    local sizeY, y = 0, 0                    
                    for i=0, skinCount do
                        local skinButton = vgui.Create("RCD:SlideButton", dIconLayout)
                        skinButton:SetSize(RCD.ScrH*0.0195, RCD.ScrH*0.0195)
                        skinButton:SetText("")
                        skinButton.MinMaxLerp = {100, 255}
                        skinButton:SetIconMaterial(nil)
                        skinButton:SetButtonColor(RCD.Colors["purple"])
                        skinButton.PaintOver = function(self,w,h)
                            skinButton.MinMaxLerp[2] = (RCD.customization["vehicleSkin"] == i) and 100 or 255

                            draw.SimpleText(i, "RCD:Font:21", w/2, h/2, RCD.Colors["white100"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        end
                        skinButton.DoClick = function()
                            ent:SetSkin(i)

                            RCD.customization["vehicleSkin"] = i

                            local oldCustomization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]
                            oldCustomization = oldCustomization["customization"] or {}
                            
                            local price = RCD.GetPriceCustomization(RCD.ClientTable["vehicleSelected"]["options"], oldCustomization, RCD.customization)
                            RCD.ClientTable["priceCustomization"] = price
                        end

                        if (i)%11 == 1 then
                            sizeY = sizeY + skinButton:GetTall() + RCD.ScrH*0.005
                        end
                    end

                    dIconLayout:SetSize(RCD.ScrW*0.142, sizeY)
                    accordion:SetSizeY(sizeY+RCD.ScrH*0.005, true, true)

                    pnl.Paint = function() end

                    local options = RCD.ClientTable["vehicleSelected"]["options"]

                    local customization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]["customization"] or {}
                    if istable(RCD.ClientTable["vehiclesBought"]) && istable(RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]) && isnumber(customization["vehicleSkin"]) then

                        RCD.customization["vehicleSkin"] = customization["vehicleSkin"] or 0
                    else
                        RCD.customization["vehicleSkin"] = (options["skin"] or 0)
                    end
                end,
            },
        }, 
    },
    ["customizationBodygroups"] = {
        {
            {
                ["class"] = "DPanel",
                ["text"] = "",
                ["sizeX"] = 0.145,
                ["sizeY"] = 0.8,
                ["posX"] = 0,
                ["posY"] = 0.0015,
                ["sizeYPanel"] = 0,
                ["disableBackgroundColor"] = true,
                ["func"] = function(pnl, vehicleModel, editVehicle, accordion)
                    RCD.customization = RCD.customization or {}

                    local ent = vehicleModel.Vehicles[RCD.ClientTable["vehicleId"]]
                    if not IsValid(ent) then accordion:Remove() end

                    local bodygroups = ent:GetBodyGroups()
                    if #bodygroups <= 1 then accordion:Remove() end

                    local scrollPanel = vgui.Create("RCD:DScroll", pnl)

                    local sizeY, count = 0, 0
                    for k,v in ipairs(bodygroups) do
                        if v.num <= 1 then continue end
                        if v.name == "" then continue end

                        local dLabel = vgui.Create("DLabel", scrollPanel)
                        dLabel:SetText(v.name:gsub("^%l", string.upper))
                        dLabel:SetFont("RCD:Font:21")
                        dLabel:Dock(TOP)

                        local dIconLayout = vgui.Create("DIconLayout", scrollPanel)
                        dIconLayout:SetSpaceX(RCD.ScrW*0.002)
                        dIconLayout:SetSpaceY(RCD.ScrH*0.005)
                        dIconLayout:Dock(TOP)
                        
                        for i=0, v.num-1 do
                            local bodygroupButton = vgui.Create("RCD:SlideButton", dIconLayout)
                            bodygroupButton:SetSize(RCD.ScrH*0.0195, RCD.ScrH*0.0195)
                            bodygroupButton:SetText("")
                            bodygroupButton.MinMaxLerp = {100, 255}
                            bodygroupButton:SetIconMaterial(nil)
                            bodygroupButton:SetButtonColor(RCD.Colors["purple"])
                            bodygroupButton.DoClick = function()
                                ent:SetBodygroup(v.id, i)
                                
                                RCD.customization["vehicleBodygroups"] = RCD.customization["vehicleBodygroups"] or {}
                                RCD.customization["vehicleBodygroups"][v.id] = i
                                
                                local oldCustomization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]
                                oldCustomization = oldCustomization["customization"] or {}

                                local price = RCD.GetPriceCustomization(RCD.ClientTable["vehicleSelected"]["options"], oldCustomization, RCD.customization)
                                RCD.ClientTable["priceCustomization"] = price
                            end
                            bodygroupButton.PaintOver = function(self,w,h)
                                RCD.customization["vehicleBodygroups"] = RCD.customization["vehicleBodygroups"] or {}
                                draw.SimpleText(i, "RCD:Font:21", w/2, h/2, RCD.Colors["white100"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                
                                bodygroupButton.MinMaxLerp[2] = (RCD.customization["vehicleBodygroups"][v.id] == i) and 100 or 255
                            end
                        end

                        local y = math.ceil(v.num/11)
                        sizeY = sizeY + y*RCD.ScrH*0.0195 + (y-1)*dIconLayout:GetSpaceY() + dLabel:GetTall()

                        count = count + 1
                    end

                    if istable(RCD.ClientTable["vehiclesBought"]) && istable(RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]) then
                        local oldCustomization = RCD.ClientTable["vehiclesBought"][RCD.ClientTable["vehicleId"]]
                        oldCustomization = oldCustomization["customization"] or {}

                        RCD.customization["vehicleBodygroups"] = table.Copy(oldCustomization["vehicleBodygroups"])
                    end

                    if count <= 0 then accordion:Remove() end
                    scrollPanel:SetSize(RCD.ScrW*0.142, sizeY)
                    accordion:SetSizeY(sizeY, true)

                    pnl.Paint = function() end
                end,
            },
        }, 
    },
    ["priceSettings"] = {
            -- ▼▼ Ligne "SunCoins" complète (2 widgets) ▼▼
{
    {   -- Checkbox "Achetable en SunCoins"
        ["class"] = "RCD:CheckBox",
        ["text"]  = "coinsEnabled",
        ["sizeX"] = 0.02, ["sizeY"] = 0.02,
        ["posX"]  = 0.20, ["posY"]  = 0.012,   -- <== important: layout 2 colonnes
        ["func"]  = function(pnl, panelLink, editVehicle)
            local initial = false
            if editVehicle and editVehicle["options"] and isbool(editVehicle["options"]["coinsEnabled"]) then
                initial = editVehicle["options"]["coinsEnabled"]
            end
            RCD.vehicleConfig["coinsEnabled"] = initial
            pnl:SetActive(initial)

            -- s'assurer que c'est interactif
            if pnl.SetEnabled then pnl:SetEnabled(true) end
            if pnl.SetMouseInputEnabled then pnl:SetMouseInputEnabled(true) end

            function pnl:OnChange(val)
                RCD.vehicleConfig["coinsEnabled"] = val and true or false
            end
        end,
    },
    {   -- Champ "Prix SunCoins"
        ["class"] = "RCD:TextEntry",
        ["text"]  = "coinsPrice",
        ["sizeX"] = 0.06, ["sizeY"] = 0.03,
        ["posX"]  = 0.20, ["posY"]  = 0.012,   -- <== important: layout 2 colonnes
        ["func"]  = function(pnl, panelLink, editVehicle)
            pnl:SetRounded(6)
            pnl:SetPlaceHolder("0")
            pnl:SetNumeric(true)

            local val = 0
            if editVehicle and editVehicle["options"] then
                val = tonumber(editVehicle["options"]["coinsPrice"] or 0) or 0
            end
            RCD.vehicleConfig["coinsPrice"] = val
            pnl:SetText(tostring(val))

            if pnl.SetEnabled then pnl:SetEnabled(true) end
            if pnl.SetMouseInputEnabled then pnl:SetMouseInputEnabled(true) end

            if pnl.entry then
                pnl.entry:SetEditable(true)
                pnl.entry:SetEnabled(true)
                pnl.entry:SetMouseInputEnabled(true)
                function pnl.entry:OnChange()
                    local n = tonumber(pnl:GetText()) or 0
                    RCD.vehicleConfig["coinsPrice"] = n
                end
            else
                function pnl:OnChange()
                    local n = tonumber(pnl:GetText()) or 0
                    RCD.vehicleConfig["coinsPrice"] = n
                end
            end
        end,
    },
},
-- ▲▲ Fin de la ligne "SunCoins" ▲▲


        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "pourcentInsuranceVehicle",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.468,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("0")
                    pnl:SetNumeric(true)

                    RCD.vehicleConfig["pourcentInsuranceVehicle"] = 0

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["pourcentInsuranceVehicle"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["pourcentInsuranceVehicle"])

                        if isnumber(price) then
                            RCD.vehicleConfig["pourcentInsuranceVehicle"] = price

                            pnl:SetText(RCD.vehicleConfig["pourcentInsuranceVehicle"])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "priceToChangeBodygroups",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.468,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("500")
                    pnl:SetNumeric(true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 62b7440abd9cee197e0e6087b748ef8266a27118b45c36c949a7b37a23938c4f

                    RCD.vehicleConfig["priceBodygroup"] = 500

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["priceBodygroup"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["priceBodygroup"])

                        if isnumber(price) then
                            RCD.vehicleConfig["priceBodygroup"] = price

                            pnl:SetText(RCD.vehicleConfig["priceBodygroup"])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "priceToChangeSkins",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.468,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("1000")
                    pnl:SetNumeric(true)

                    RCD.vehicleConfig["priceSkin"] = 1000

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["priceSkin"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["priceSkin"])

                        if isnumber(price) then
                            RCD.vehicleConfig["priceSkin"] = price

                            pnl:SetText(RCD.vehicleConfig["priceSkin"])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "priceToChangeColors",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.468,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("500")
                    pnl:SetNumeric(true)

                    RCD.vehicleConfig["priceColor"] = 500

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["priceColor"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["priceColor"])

                        if isnumber(price) then
                            RCD.vehicleConfig["priceColor"] = price

                            pnl:SetText(RCD.vehicleConfig["priceColor"])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "priceToChangeUnderglow",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.468,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("2000")
                    pnl:SetNumeric(true)

                    RCD.vehicleConfig["priceUnderglow"] = 2000

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["priceUnderglow"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["priceUnderglow"])

                        if isnumber(price) then
                            RCD.vehicleConfig["priceUnderglow"] = price

                            pnl:SetText(RCD.vehicleConfig["priceUnderglow"])
                        end
                    end
                end,
            },
        },
        {
            {
                ["class"] = "RCD:TextEntry",
                ["text"] = "priceToBuyNitro",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.468,
                ["posY"] = 0.012,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetRounded(6)
                    pnl:SetPlaceHolder("2000")
                    pnl:SetNumeric(true)

                    RCD.vehicleConfig["priceNitro"] = 2000

                    pnl.entry.OnChange = function()
                        RCD.vehicleConfig["priceNitro"] = pnl:GetText()
                    end

                    if editVehicle && editVehicle["options"] then
                        local price = tonumber(editVehicle["options"]["priceNitro"])

                        if isnumber(price) then
                            RCD.vehicleConfig["priceNitro"] = price

                            pnl:SetText(RCD.vehicleConfig["priceNitro"])
                        end
                    end
                end,
            },
        },
    }
}

function RCD.AddToConfigCompatibilities()
    local compatibilitesTable = {}
    
    if WCD then
        compatibilitesTable[#compatibilitesTable + 1] = {
            {
                ["class"] = "DButton",
                ["text"] = "wcdTransfert",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetTextColor(RCD.Colors["white100"])
                    pnl:SetFont("RCD:Font:13")
                    
                    pnl.Paint = function(self, w, h)
                        pnl:SetText(RCD.GetSentence("import"))
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end
                    
                    pnl.DoClick = function()
                        RunConsoleCommand("rcd_transfert_wcd")
                    end
                end,
            },
        }
    end

    if VC then
        compatibilitesTable[#compatibilitesTable + 1] = {
            {
                ["class"] = "DButton",
                ["text"] = "vcmodTransfert",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetTextColor(RCD.Colors["white100"])
                    pnl:SetFont("RCD:Font:13")
                    
                    pnl.Paint = function(self, w, h)
                        pnl:SetText(RCD.GetSentence("import"))
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end

                    pnl.DoClick = function()
                        RunConsoleCommand("rcd_transfert_vcmod")
                    end
                end,
            },
        }
    end

    if AdvCarDealer then
        compatibilitesTable[#compatibilitesTable + 1] = {
            {
                ["class"] = "DButton",
                ["text"] = "advancedTransfert",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetTextColor(RCD.Colors["white100"])
                    pnl:SetFont("RCD:Font:13")
                    
                    pnl.Paint = function(self, w, h)
                        pnl:SetText(RCD.GetSentence("import"))
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end

                    pnl.DoClick = function()
                        RunConsoleCommand("rcd_transfert_advanced")
                    end
                end,
            },
        }
    end

    if ModernCarDealer then
        compatibilitesTable[#compatibilitesTable + 1] = {
            {
                ["class"] = "DButton",
                ["text"] = "modernTransfert",
                ["sizeX"] = 0.06,
                ["sizeY"] = 0.03,
                ["posX"] = 0.466,
                ["posY"] = 0.01,
                ["func"] = function(pnl, panelLink, editVehicle)
                    pnl:SetTextColor(RCD.Colors["white100"])
                    pnl:SetFont("RCD:Font:13")
                    
                    pnl.Paint = function(self, w, h)
                        pnl:SetText(RCD.GetSentence("import"))
                        draw.RoundedBox(6, 0, 0, w, h, RCD.Colors["white5"])
                    end

                    pnl.DoClick = function()
                        RunConsoleCommand("rcd_transfert_modern")
                    end
                end,
            },
        }
    end

    RCD.ParametersConfig["compatibilities"] = compatibilitesTable
end

timer.Simple(1, function()
    RCD.AddToConfigCompatibilities()
end)

--[[ All tables used on the admin menu ]]
RCD.AdvancedConfiguration = RCD.AdvancedConfiguration or {
    ["groupsList"] = {},
    ["vehiclesList"] = {},
    ["plateforms"] = {},
    ["vehicleSpawned"] = {},
    ["settings"] = {},
}

--[[ List all type of value for the NW functions ]]
RCD.TypeNet = RCD.TypeNet or {
    ["Player"] = "Entity",
    ["Vector"] = "Vector",
    ["Angle"] = "Angle",
    ["Entity"] = "Entity",
    ["number"] = "Float",
    ["string"] = "String",
    ["table"] = "Table",
    ["boolean"] = "Bool",
}

--[[ List all constants values ]]
RCD.Constants = {
    ["vectorNPC"] = Vector(0, 0, 25),
    ["vectorSimfphys"] = Vector(0, 0, 20),
    ["vectorOrigin"] = Vector(0, 0, 0),
    ["angleOrigin"] = Angle(0, 0, 0),
    ["vectorShowcase"] = Vector(0, -100, 15),
    ["vectorCompatibilities"] = Vector(0,0,25),
    ["angleParams"] = Angle(0, -30, 0),
    ["vectorInvoice"] = Vector(0, 7, 0.4),
    ["angleWheel"] = Angle(0, 180, 0),
    ["angle90"] = Angle(0, 90, 0),
    ["vectorJob"] = Vector(0, -100, 0),
    ["vectorUnderglow"] = Vector(0, 0, 50),
}

--[[ All colors of the colorpicker ]]
RCD.ColorPaletteColors = {
    [1] = Color(255, 0, 0, 255),
    [2] = Color(255, 0, 97, 255),
    [3] = Color(255, 0, 192, 255),
    [4] = Color(128, 0, 255, 255),
    [5] = Color(23, 0, 255, 255),
    [6] = Color(0, 61, 255, 255),
    [7] = Color(0, 255, 255, 255),
    [8] = Color(0, 255, 158, 255),
    [9] = Color(0, 255, 61, 255),
    [10] = Color(27, 255, 0, 255),
    [11] = Color(0, 162, 255, 255),
    [12] = Color(128, 255, 0, 255),
    [13] = Color(226, 255, 0, 255),
    [14] = Color(255, 192, 0, 255),
    [15] = Color(255, 93, 0, 255),
    [16] = Color(128, 0, 0, 255),
    [17] = Color(128, 0, 95, 255),
    [18] = Color(61, 0, 128, 255),
    [19] = Color(0, 25, 128, 255),
    [20] = Color(0, 128, 128, 255),
    [21] = Color(0, 128, 25, 255),
    [22] = Color(61, 128, 0, 255),
    [23] = Color(128, 95, 0, 255),
    [24] = Color(128, 61, 61, 255),
    [25] = Color(128, 61, 111, 255),
    [26] = Color(95, 61, 128, 255),
    [27] = Color(61, 78, 128, 255),
    [28] = Color(61, 78, 128, 255),
    [29] = Color(61, 128,78, 255),
    [30] = Color(95, 128, 61, 255),
    [31] = Color(128, 111, 61, 255),
    [32] = Color(255, 128, 128, 255),
    [33] = Color(255, 128, 224, 255),
    [34] = Color(192, 128, 255, 255),
    [35] = Color(128, 160, 255, 255),
    [36] = Color(128, 255, 255, 255),
    [37] = Color(128, 255, 160, 255),
    [38] = Color(192, 255, 128, 255),
    [39] = Color(255, 224, 128, 255),
    [40] = Color(255, 255, 255, 255),
    [41] = Color(219, 219, 219, 255),
    [42] = Color(183, 183, 183, 255),
    [43] = Color(146, 146, 146, 255),
    [44] = Color(146, 146, 146, 255),
    [45] = Color(70, 70, 70, 255),
    [46] = Color(31, 31, 31, 255),
    [47] = Color(0, 0, 0, 255)
}
]=])
A("addons/gms_realistic_cardealer/lua/","realistic_cardealer/sh_config.lua",[=[
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.6.9 (stable)
*/

RCD = RCD or {}

--[[ If you use mysql you have to activate this and configure the mysql information and restart your server !! ]]
RCD.Mysql = false

--[[ Which rank can have access to the admin configuration ]]
RCD.AdminRank = {
    ["superadmin"] = true,
    ["founder"] = false,
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

RCD.StealJobs = {
    ["Voleur"] = true
}

--[[ SUNSET 02/10/2026 : rangement au garage et remorquage des vehicules en panne
     (server/sv_sunset_remorquage.lua) ]]
RCD.SunsetGarage = {
    -- Distance max (unites) entre le vehicule et le PNJ du garage pour le ranger, meme s'il est
    -- en panne : plus loin, il faut le ramener, le faire reparer (mecanicien, kit de reparation)
    -- ou attendre le remorquage. "distToReturn" du menu admin s'applique aussi s'il est plus petit.
    DistanceRangement = 1500,
    -- Vehicule en panne (0 %, il ne demarre plus) et pas repare : il disparait (remorque) au bout
    -- de ce delai, en secondes, et peut alors ressortir au concessionnaire.
    DelaiAvecMecano = 30 * 60,      -- au moins un mecanicien en service
    DelaiSansMecano = 10 * 60,      -- aucun mecanicien en service
    -- Metiers comptes comme mecaniciens (nom exact du metier DarkRP)
    MetiersMecano = {
        ["Mecanicien"] = true,
    },
}

--[[ Sound for each models ]]
RCD.AccidentModule = {
    ["modelSound"] = { 
        ["models/player/zelpa/male_01_extended.mdl"] = "male",
        ["models/player/zelpa/male_02_extended.mdl"] = "male",
        ["models/player/zelpa/female_01_extended.mdl"] = "female",
        ["models/player/zelpa/female_07_extended.mdl"] = "female",
    },
}

--[[ All colors used on the addon ]]
RCD.Colors = {
    ["black"] = Color(0, 0, 0),
    ["blackpurple"] = Color(23, 20, 35, 245),
    ["black18200"] = Color(18, 30, 42, 200),
    ["black18220"] = Color(18, 30, 42, 220),
    ["grey"] = Color(150, 150, 150),
    ["grey30"] = Color(150, 150, 150, 30),
    ["grey69"] = Color(69, 67, 79, 255),
    ["grey84"] = Color(84, 84, 88, 140),
    ["green97"] = Color(97, 181, 111),
    ["grey10010"] = Color(100, 100, 100, 10),
    ["grey10020"] = Color(100, 100, 100, 20),
    ["grey10050"] = Color(100, 100, 100, 50),
    ["grey134"] = Color(134, 119, 221, 20),
    ["grey187"] = Color(187, 178, -8, 108),
    ["notifycolor"] = Color(54, 140, 220),
    ["purple"] = Color(81, 56, 237),
    ["purple51"] = Color(84, 85, 165, 51),
    ["purple55"] = Color(55, 39, 134),
    ["purple84"] = Color(84, 86, 165),
    ["purple99"] = Color(99, 79, 210),
    ["purple120"] = Color(81, 56, 237, 100),
    ["red"] = Color(255, 0, 0, 255),
    ["red202"] = Color(202, 77, 68),
    ["speedoRed"] = Color(237, 56, 56),
    ["white"] = Color(248, 247, 252),
    ["white0"] = Color(255, 255, 255, 0),
    ["white2"] = Color(248, 247, 252, 2),
    ["white5"] = Color(248, 247, 252, 5),
    ["white20"] = Color(248, 247, 252, 10),
    ["white30"] = Color(248, 247, 252, 5),
    ["white80"] = Color(248, 247, 252, 80),
    ["white80248"] = Color(248, 247, 252, 80),
    ["white100"] = Color(248, 247, 252, 100),
    ["white120"] = Color(248, 247, 252, 120),
    ["white200"] = Color(248, 247, 252, 200),
    ["white200255"] = Color(200, 200, 200),
    ["white220"] = Color(255, 255, 255, 220),
    ["white250250"] = Color(250, 250, 250),
    ["white255200"] = Color(255, 255, 255, 200),
    ["white255"] = Color(255, 255, 255, 255),
    ["yellow"] = Color(183, 158, 55, 255),
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

RCD.UnitConvertion = {
    ["mph"] = 0.0568182, -- [[ Unit convertion to the mph ]]
    ["kmh"] = 0.09144, -- [[ Unit convertion to the kmh ]]
}

--[[ You can add more currency here ]]
RCD.Currencies = {
    ["$"] = function(money)
        return "$"..money
    end,
    ["€"] = function(money)
        return money.."€"
    end
}

--[[
    [vehicleId] = function(ply, vehcTable, vehicleId) -- If you put a star for the vehicleId all vehicle will be impacted 
        return false
    end
]]

RCD.CustomCheck = {
    -- ["*"] = function(ply, vehcTable, vehicleId) 
    --     vehicleId = tonumber(vehicleId)

    --     if MRS && isfunction(MRS.GetNWdata) then
    --         local group = MRS.GetNWdata(ply, "Group")
    --         local rank = MRS.GetNWdata(ply, "Rank")
    
    --         if not MRS.Ranks or not MRS.Ranks[group] or not MRS.Ranks[group].ranks then return end
    
    --         local rank_tbl = MRS.Ranks[group].ranks[rank]
    --         local name = rank_tbl["name"]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

    --         local rankAccepted = {
    --             ["Officier"] = true,
    --             ["Recruit"] = false,
    --         }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
    
    --         return rankAccepted[name]
    --     end
    -- end,
    -- [1] = function(ply, vehcTable, vehicleId)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92a5b9c8d5eedd14f055c620b3ac6527f3377b9ad3153a80c4693b96a3c2fe1a

    -- end,
}
]=])

