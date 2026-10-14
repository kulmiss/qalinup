<?php

// Qoraallada email-ka (Soomaali). English: lang/en/emails.php
// Placeholders: :name :app :plan :date :amount :days

return [
    'hi'     => 'Salaan :name,',
    'friend' => 'saaxiib',
    'thanks' => 'Kooxda :app',

    'welcome' => [
        'subject' => 'Ku soo dhawoow :app, :name! 🎉',
        'heading' => 'Ku soo dhawoow :app!',
        'intro'   => 'Waxaad ku biirtay :app, habka ugu fudud ee aad imtixaannada ugu diyaar garoobi karto adigoo isticmaalaya kaararka iyo ciyaaro waxbarasho oo xiiso leh. Waa kuwan waxa aad samayn karto:',
        'points'  => [
            'Samee xirmooyin kaarar ah, ama baro xirmooyin ardayda kale sameeyeen.',
            'Ciyaar Isku aadi, Imtixaan iyo Tartanka Xawaaraha si aad dhaqso wax u xasuusato.',
            'Hel guulo oo kor u kac Liiska horyaallada.',
        ],
        'button'  => 'Bilow waxbarashada',
        'outro'   => 'Tallaabooyin yaryar oo maalin kasta ah ayaa farqi weyn ku samaynaya maalinta imtixaanka. Guul ayaan kuu rajaynaynaa!',
    ],

    'welcome_back' => [
        'subject' => 'Ku soo dhawoow mar kale, :name! 👋',
        'heading' => 'Waan ku faraxsanahay inaan mar kale ku aragno!',
        'intro'   => 'Waan ku xiisnay. Xirmooyinkaaga iyo horumarkaagu waa meeshii aad uga tagtay.',
        'points'  => [
            'Ka sii wad xirmadii aad baranaysay.',
            'Isku day Tartanka Xawaaraha oo 60 ilbiriqsi ah.',
            'Arag xirmooyinka cusub ee ardayda kale wadaageen.',
        ],
        'button'  => 'Sii wad waxbarashada',
        'outro'   => 'Dhowr daqiiqo maalintii ayaa ku filan. Sii wad!',
    ],

    'plus' => [
        'subject'     => 'Hadda waxaad tahay :app Plus 💎',
        'heading'     => 'Ku soo dhawoow :app Plus!',
        'intro'       => 'Waad ku mahadsan tahay taageeradaada, :name. Qorshahaaga :plan wuu shaqaynayaa ilaa :date.',
        'intro_short' => 'Waad ku mahadsan tahay taageeradaada, :name. Qorshahaaga :plan hadda wuu shaqaynayaa.',
        'points'      => [
            'Xayaysiis la\'aan, meel kasta oo app-ka ah.',
            'Ciyaar kasta oo waxbarasho si xad la\'aan ah u ciyaar.',
            'Billado Plus keliya leeyahay oo boggaaga ka muuqda.',
        ],
        'receipt'     => 'Lacag-bixin: :amount · :phone · Tixraac :reference',
        'button'      => 'Fur :app',
        'outro'       => 'Mar kasta oo aad cusbooneysiiso, waqtiga cusub waxaa lagu darayaa maalmaha kuu haray.',
    ],

    'inactive' => [
        'subject' => 'Kaararkaagu way ku xiiseen, :name 📚',
        'heading' => 'Muddo ayaad maqnayd!',
        'intro'   => 'Wax kuma aadan baran :app muddo :days maalmood ah. 5 daqiiqo oo keliya maanta ayaa ilaalinaysa waxaad baratay ilaa imtixaannada.',
        'points'  => [
            'Dib u eeg 10 kaar adigoo isticmaalaya Kaararka.',
            'Jabi waqtigaagii ugu fiicnaa ee Isku aadi.',
            'Sii wad maalmahaaga isku xiga ee waxbarashada.',
        ],
        'button'  => 'Wax baro 5 daqiiqo',
        'outro'   => 'Imtixaannadu dhaqso ayay yimaadaan. Wax yar maalin kasta ayaa ka fiican wax badan daqiiqada ugu dambaysa.',
    ],

    'footer'      => 'Email-kan waxaa laguu soo diray sababtoo ah waxaad leedahay akoon :app.',
    'unsubscribe' => 'Ma doonaysid xasuusintan? Ka bax',

    'unsubscribed' => [
        'title' => 'Waad ka baxday',
        'body'  => 'Mar dambe email-ada xasuusinta ah kaama heli doontid :app. Weli waxaad heli doontaa email-ada muhiimka ah ee ku saabsan akoonkaaga iyo lacag-bixinta.',
    ],
    // Bogga badhanka email-ka (/open), haddii app-ku iskiis u furmin.
    'open' => [
        'title'  => 'Fur :app',
        'body'   => ':app ayaa furmaya… Haddii uusan furmin, riix badhanka hoose.',
        'button' => 'Fur :app',
        'store'  => 'Ka soo deji :app Google Play',
    ],
];
