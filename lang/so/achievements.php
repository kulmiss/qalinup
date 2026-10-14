<?php

// Achievement titles/descriptions in Somali, by achievement key
// (same keys as database/seeders/AchievementSeeder.php).
// English comes from the database (edit in Nova). A key missing here
// shows the English text. "{app}" becomes the app name.

$a = fn (string $title, string $description) => ['title' => $title, 'description' => $description];

return [
    // Sets created
    'first_set'       => $a('Xirmadii Koowaad', 'Maktabad kasta oo weyn hal buug ayay ku bilaabataa. Samee xirmadaadii kaararka ee ugu horreysay!'),
    'sets_3'          => $a('Nidaamsan', 'Saddex xirmo kadib maadooyinkaagu way habaysmayaan. Samee 3 xirmo oo kaarar ah.'),
    'set_collector'   => $a('Ururiyaha Xirmooyinka', 'Khaanadahaagu si fiican ayay u buuxsamayaan! Samee 5 xirmo oo kaarar ah.'),
    'set_builder'     => $a('Dhisaha Xirmooyinka', 'Leben leben, xirmo xirmo. Samee 10 xirmo oo kaarar ah.'),
    'set_master'      => $a('Ustaadka Xirmooyinka', '25 xirmo? Buug-waxbarasho adigaa qoranaya. Samee 25 xirmo oo kaarar ah.'),
    'sets_50'         => $a('Maktabadle', 'Tan waxaad ku furi kartaa maktabad dugsi! Samee 50 xirmo oo kaarar ah.'),
    'sets_100'        => $a('Halyeyga Xirmooyinka', 'Qalcad aqoon ah oo adigu dhistay. Samee 100 xirmo oo kaarar ah.'),

    // Cards created
    'card_starter'    => $a('Bilowga Kaararka', 'Qalinku wuu diirsaday! Qor 10 kaar oo ku jira xirmooyinkaaga.'),
    'cards_25'        => $a('Qore Dhaqsa', 'Farahaagu way duulayaan. Qor 25 kaar.'),
    'card_crafter'    => $a('Farsamada Kaararka', 'Konton kaar, dhammaantood gacantaada lagu sameeyay. Qor 50 kaar.'),
    'card_century'    => $a('Boqol Kaar', 'Saddex god! Qor 100 kaar.'),
    'cards_250'       => $a('Warshadda Kaararka', 'Kaararka waxaad u samaynaysaa sida warshad. Qor 250 kaar.'),
    'card_legend'     => $a('Halyeyga Kaararka', 'Xataa macallimiintu wax bay kaa qoran lahaayeen. Qor 500 kaar.'),
    'cards_1000'      => $a('Kun Kaar', 'Kun kaar. Taasi waa kayd maskaxeed oo culus! Qor 1,000 kaar.'),
    'cards_2500'      => $a('Insaykloobiidiya', 'Waxaad qortay insaykloobiidiya dhan. Qor 2,500 kaar.'),

    // Posts
    'first_post'      => $a('Salaan', 'Salaan u dir ardayda kale! Bulshada la wadaag qoraalkaagii ugu horreeyay.'),
    'posts_5'         => $a('Hadal Badane', 'Wax baad sheegi lahayd, waana jecelnahay. Wadaag 5 qoraal.'),
    'regular_voice'   => $a('Cod Joogto ah', 'Dadku waxay bilaabeen inay magacaaga yaqaannaan. Wadaag 10 qoraal.'),
    'posts_25'        => $a('Sheekeeye', 'Qoraal kastaa sheeko ayuu sheegaa. Bulshada la wadaag 25 qoraal.'),
    'community_pillar'=> $a('Tiirka Bulshada', 'Bulshadu adiga ayay kugu tiirsan tahay. Wadaag 50 qoraal.'),
    'posts_100'       => $a('Codka {app}', 'Mid ka mid ah codadka ugu dheer (uguna fiican). Wadaag 100 qoraal.'),

    // Photos
    'snapshot'        => $a('Sawirkii Koowaad', 'Qoraal warqad ku qoran? Sawir ka qaad! Soo dhig sawirkaagii ugu horreeyay.'),
    'photos_5'        => $a('Qoraal Sawiran', 'Hal sawir wuxuu u dhigmaa kun kaar. Soo dhig 5 sawir.'),
    'photos_10'       => $a('Sawir-jecel', 'Klik, klik, klik! Soo dhig 10 sawir.'),
    'photos_25'       => $a('Bandhig Sawir', 'Qoraalladaadu waxay noqonayaan bandhig sawir. Soo dhig 25 sawir.'),
    'photos_50'       => $a('Sawir-qaade', 'Sawir-qaade xirfadle ah ayaad noqotay. Soo dhig 50 sawir.'),

    // Likes received
    'first_like'      => $a('Like-kii Koowaad', 'Qof ayaa jeclaaday waxaad wadaagtay! Hel like-kaagii ugu horreeyay.'),
    'likes_in_5'      => $a('La Arkay', 'Dadku way ku arkayaan. Hel 5 like qoraalladaada.'),
    'rising_star'     => $a('Xiddig Soo Baxaya', 'Xiddigtaadu way kor u kacaysaa. Hel 10 like qoraalladaada.'),
    'likes_in_25'     => $a('Caan', 'Qoraalladaadu aad bay u guuleysteen! Hel 25 like qoraalladaada.'),
    'fan_favourite'   => $a('Kan La Jecel Yahay', 'Hadda taageerayaal ayaad leedahay! Hel 50 like qoraalladaada.'),
    'crowd_favourite' => $a('Jecelka Dadweynaha', 'Dadweynihii way wada qayliyeen! Hel 100 like qoraalladaada.'),
    'likes_in_250'    => $a('Hormuud', 'Qof walba wuxuu rabaa inuu sidaada u qoro. Hel 250 like qoraalladaada.'),
    'likes_in_500'    => $a('Qof Caan ah', 'Ma naga saxiixi kartaa? Hel 500 like qoraalladaada.'),
    'likes_in_1000'   => $a('Halyey', 'Halyeyada waa la sameeyaa, laguma dhasho. Hel 1,000 like qoraalladaada.'),

    // Likes given
    'kind_heart'      => $a('Qalbi Naxariis', 'Jacayl yar meel fog ayuu gaaraa. Like u dhig qoraal qof kale markii ugu horreysay.'),
    'likes_out_10'    => $a('Dhiirrigeliye', 'Dhiirrigeli ardayda kale! Bixi 10 like.'),
    'cheerleader'     => $a('Taageere Firfircoon', 'Diyaar u ah taageerada! Bixi 25 like.'),
    'likes_out_50'    => $a('Saaxiib Wanaagsan', 'Saaxiibka qof walba u baahan yahay. Bixi 50 like.'),
    'super_supporter' => $a('Taageere Weyn', 'Taageeradaadu bulshada ayay socodsiisaa. Bixi 100 like.'),
    'likes_out_250'   => $a('Qalbi Weyn', 'Qalbigaagu aad buu u weyn yahay. Bixi 250 like.'),
    'likes_out_500'   => $a('Qalbi Dahab ah', 'Dahab saafi ah. Bixi 500 like oo faafi wanaagga.'),

    // Topics
    'topics_1'        => $a('Calaamadeeye', 'Dadka ka caawi inay shaqadaada helaan! Ku dar mawduuc sida #Bayoloji qoraal ama xirmo.'),
    'topics_3'        => $a('Xiise Badan', 'Xiisaha waa awood weyn. Isticmaal 3 mawduuc oo kala duwan qoraalladaada ama xirmooyinkaaga.'),
    'explorer'        => $a('Sahamiye', 'Maadooyin cusub ayaad sahaminaysaa. Isticmaal 5 mawduuc oo kala duwan.'),
    'topics_10'       => $a('Dhinac Walba', 'Wax walba in yar, dhammaantoodna waad ku fiican tahay. Isticmaal 10 mawduuc oo kala duwan.'),
    'topics_20'       => $a('Aqoon Badane', 'Maanta bayoloji, berri taariikh, kadibna xisaab. Isticmaal 20 mawduuc oo kala duwan.'),

    // Study sessions
    'study_1'         => $a('Casharkii Koowaad', 'Tallaabada koowaad ayaa ugu adag, adiguna waad qaaday! Dhammee casharkaagii ugu horreeyay.'),
    'study_5'         => $a('Diirsasho', 'Maskaxdaadu si fiican ayay u diirsanaysaa. Dhammee 5 cashar.'),
    'study_10'        => $a('Saaxiibka Waxbarashada', 'Na xisaabso saaxiibkaaga waxbarashada. Dhammee 10 cashar.'),
    'study_25'        => $a('Dadaal Badan', 'Dadaalka dhabta ah wuu muuqdaa. Dhammee 25 cashar.'),
    'study_50'        => $a('Shaqeeye Adag', 'Dadaalku wuxuu ka adkaadaa hibada marka hibadu aanay shaqayn. Dhammee 50 cashar.'),
    'study_100'       => $a('Aqoonyahan', 'Aqoonyahan dhab ah oo soo koraya. Dhammee 100 cashar.'),
    'study_250'       => $a('Buug-cune', 'Buugaagta ayaad quraac ka dhigataa. Dhammee 250 cashar.'),
    'study_500'       => $a('Caqli Weyn', 'Caqli sida guumaysta. Dhammee 500 cashar.'),

    // Cards studied
    'studied_50'      => $a('Akhriste Dhaqsa', 'Rog, rog, rog! Baro 50 kaar.'),
    'studied_100'     => $a('Orodyahanka Kaararka', 'Kaararka waad la tartamaysaa. Baro 100 kaar.'),
    'studied_500'     => $a('Marataonka Kaararka', 'Waa marataon, ma aha orod gaaban. Baro 500 kaar.'),
    'studied_1000'    => $a('Mashiinka Xusuusta', 'Xusuustaadu waxay u shaqaysaa sida mashiin. Baro 1,000 kaar.'),
    'studied_5000'    => $a('Qasriga Xusuusta', 'Qasri dhan ayaad maskaxdaada ka dhisatay. Baro 5,000 kaar.'),
    'studied_10000'   => $a('Lama Joojin Karo', 'Hadda waxba kuma joojin karaan. Baro 10,000 kaar.'),

    // Streaks
    'streak_2'        => $a('Mar Kale', 'Waad soo noqotay! Wax baro 2 maalmood oo isku xiga. Haddii aad maalin seegto, tirintu dib ayay u bilaabmaysaa.'),
    'streak_3'        => $a('Socod Wanaagsan', 'Saddex isku xiga, aad baad u socotaa! Wax baro 3 maalmood oo isku xiga.'),
    'streak_7'        => $a('Geesiga Toddobaadka', 'Toddobaad dhan oo aadan maalin seegin! Wax baro 7 maalmood oo isku xiga.'),
    'streak_14'       => $a('Laba Toddobaad', 'Laba toddobaad oo xoog leh oo weli ololaya. Wax baro 14 maalmood oo isku xiga.'),
    'streak_30'       => $a('Ustaadka Bisha', 'Bil dhan, maalin kasta. Wax baro 30 maalmood oo isku xiga.'),
    'streak_60'       => $a('Rabitaan Bir ah', 'Waxba ma jebin karaan rabitaankaaga. Wax baro 60 maalmood oo isku xiga.'),
    'streak_100'      => $a('Boqol Maalmood', '100 maalmood, eber marmarsiiyo. Wax baro 100 maalmood oo isku xiga.'),
    'streak_365'      => $a('Sannad Waxbarasho', 'Sannad dhan oo aadan hal maalin seegin. Halyey! Wax baro 365 maalmood oo isku xiga.'),

    // Study days (not in a row)
    'days_5'          => $a('Joogto', 'Uma baahna inay isku xigaan, kaliya sii imow. Wax baro 5 maalmood oo kala duwan.'),
    'days_10'         => $a('Caado Samaysmaysa', 'Caado ayaa samaysmaysa! Wax baro 10 maalmood oo kala duwan.'),
    'days_30'         => $a('Ballan-oofiye', 'Waad ka go\'an tahay, waana muuqataa. Wax baro 30 maalmood oo kala duwan.'),
    'days_50'         => $a('Isku Hibeeye', 'Waxbarashada ayaad isu hibaysay. Wax baro 50 maalmood oo kala duwan.'),
    'days_100'        => $a('Barte Nololeed', 'Waxbarashadu hadda waa qayb noloshaada ka mid ah. Wax baro 100 maalmood oo kala duwan.'),
    'days_200'        => $a('Weligiis Cagaar', 'Sida geed weligiis cagaar ah, marna ma joojiso koritaanka. Wax baro 200 maalmood oo kala duwan.'),

    // Sets studied
    'sets_studied_1'  => $a('Furitaanka Buugga', 'Fur xirmo oo bilow waxbarasho. Baro xirmadaadii ugu horreysay.'),
    'sets_studied_5'  => $a('Baadhe', 'Aqoon ma raadinaysaa? Baro 5 xirmo oo kala duwan.'),
    'sets_studied_10' => $a('Sahamiyaha Xirmooyinka', 'Xirmooyin badan, wax badan oo la barto. Baro 10 xirmo oo kala duwan.'),
    'sets_studied_25' => $a('Wax Badan Akhriyay', 'Wax badan ayaad akhriday, waadna ku faani kartaa. Baro 25 xirmo oo kala duwan.'),
    'sets_studied_50' => $a('Aqoon Doon', 'Mar walba wax dheeri ah ayaad u gaajaysan tahay. Baro 50 xirmo oo kala duwan.'),

    // Others' sets studied
    'borrowed_1'      => $a('Wada Barasho', 'Waxbarashadu way ka fiican tahay marka la wada barto. Baro xirmo qof kale sameeyay.'),
    'borrowed_5'      => $a('Ciyaartoy Koox', 'Ardayda wanaagsan midba midka kale ayuu wax ka bartaa. Baro 5 xirmo oo dad kale sameeyeen.'),
    'borrowed_10'     => $a('Goobaabin Waxbarasho', 'Ku soo dhawoow goobaabinta waxbarashada. Baro 10 xirmo oo dad kale sameeyeen.'),
    'borrowed_25'     => $a('Bulsho-barte', 'Bulshada oo dhan waa fasalkaaga. Baro 25 xirmo oo dad kale sameeyeen.'),

    // Your sets studied by others
    'helper_1'        => $a('Caawiye', 'Xirmadaadu qof ayay wax barisay! Hal qof ha barto mid ka mid ah xirmooyinkaaga.'),
    'helper_5'        => $a('Macallin', 'Wax barid fasal la\'aan. 5 qof ha bartaan xirmooyinkaaga.'),
    'helper_10'       => $a('Hage', 'Ardaydu way kugu dayanayaan. 10 qof ha bartaan xirmooyinkaaga.'),
    'helper_25'       => $a('Geesiga Fasalka', 'Geesi u ah fasalkaaga oo dhan. 25 qof ha bartaan xirmooyinkaaga.'),
    'helper_50'       => $a('Dhiirrigeliye Weyn', 'Dadka kale waxaad ku dhiirrigelisaa inay wax bartaan. 50 qof ha bartaan xirmooyinkaaga.'),
    'helper_100'      => $a('Ustaad', 'Waxaad mudatay magaca macallin. 100 qof ha bartaan xirmooyinkaaga.'),

    // Time of day & Friday
    'night_owl'       => $a('Guumays Habeen', 'Adduunku wuu hurdaa, laakiin maskaxdaadu way soo jeeddaa. Wax baro 11-ka habeennimo kadib.'),
    'night_owl_10'    => $a('Aqoonyahanka Saqda Dhexe', 'Xiddigaha ayaa kula jooga. Wax baro 11-ka habeennimo kadib, 10 jeer.'),
    'early_bird'      => $a('Shimbir Hore', 'Shimbirta hore ayaa qabsata kaararka! Wax baro inta u dhexaysa 5 iyo 7 subaxnimo.'),
    'early_bird_10'   => $a('Guulaystaha Fajriga', 'Fajriga u kac, kadibna toos buugaagta u aad. Wax baro inta u dhexaysa 5 iyo 7 subaxnimo, 10 jeer.'),
    'friday_1'        => $a('Barashada Jimcaha', 'Jimcahana ka dhig maalin waxbarasho. Wax baro maalin Jimce ah.'),
    'friday_10'       => $a('Jimce Joogto', 'Jimcayaashu waa maalmahaaga waxbarashada. Wax baro 10 Jimce oo kala duwan.'),

    // Membership & specials
    'member_30'       => $a('Hal Bil', 'Hambalyo bishaadii koowaad ee nala joogto! Xubin noqo 30 maalmood.'),
    'member_100'      => $a('Boqol Maalmood Kadib', '100 maalmood oo wadajir ah, weli waa la tirinayaa. Xubin noqo 100 maalmood.'),
    'member_365'      => $a('Sannad-guuro', 'Sannad dhan oo wada waxbarasho ah. Sannad-guuro wanaagsan! Xubin noqo 365 maalmood.'),
    'became_pro'      => $a('Noqday Pro', 'Waxbarashadaada si buuxda ayaad ugu go\'day! Ku biir {app} Plus.'),
    'big_set'         => $a('Culus', 'Weyn ka dhig ama iska daa! Samee hal xirmo oo leh 50 kaar ama ka badan.'),
];
