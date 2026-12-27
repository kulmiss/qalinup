<?php

// Xasuusinta waxbarashada maalinlaha ah (Soomaali). English: lang/en/reminders.php
// Koox kastaa waa inay leedahay tiro la mid ah tan English-ka.
// Placeholders: :name :app :streak :next :title :mastered :total :left

return [
    'friend' => 'saaxiib',

    // A streak about to break.
    'streak' => [
        ['icon' => '🔥', 'title' => 'Ha lumin :streak-da maalmood ee isku xigta, :name!', 'body' => '2 daqiiqo oo keliya maanta ayaa dabka sii shidaya. Kaararkaagu way ku sugayaan 👀'],
        ['icon' => '🔥', 'title' => ':streak maalmood oo isku xiga! Ka dhig :next', 'body' => 'Aad baad u socotaa, :name. Hal wareeg oo degdeg ah ayaa sii wadaya 💪'],
        ['icon' => '⏰', 'title' => ':streak-da maalmood waxay dhammaanaysaa saqda dhexe', 'body' => 'Ku badbaadi 1 daqiiqo oo dib-u-eegis ah, :name. Meel fog ayaad soo gaartay, ha joojin 🚀'],
    ],

    // Brand new, never studied.
    'new' => [
        ['icon' => '👋', 'title' => 'Ku soo dhawoow :app, :name!', 'body' => 'Dooro xirmo kasta oo rog dhowr kaar. Hal daqiiqo oo keliya ayay qaadanaysaa 🚀'],
        ['icon' => '✨', 'title' => 'Casharkaagii ugu horreeyay ayaa ku sugaya', 'body' => 'Si yar ku bilow: 5 kaar maanta, halyeyga imtixaanka berri 🎓'],
    ],

    // A set they were studying.
    'set' => [
        ['icon' => '📚', 'title' => '":title" ayaa ku xiisay!'],
        ['icon' => '🎯', 'title' => 'Maanta ma dhammaynaysaa ":title"?'],
    ],
    'set_progress' => 'Waxaad baratay :mastered ka mid ah :total kaar. :left ayaa kaa hadhay 💪',
    'set_resume'   => 'Ka sii wad meeshii aad ka joogsatay. Dhowr kaar oo keliya 👆',

    // Added after any message when today's goal isn't reached yet.
    'goal_left' => '🎯 :count kaar ayaa kaaga haray yoolka maanta.',

    // Fun everyday nudges.
    'daily' => [
        ['icon' => '🧠', 'title' => 'Maskaxdaada ayaa ku soo wacday…', 'body' => 'Waxay rabtaa jimicsi 5 daqiiqo ah, :name. Ma rogaysaa dhowr kaar? 💪'],
        ['icon' => '⚡', 'title' => '60 ilbiriqsi. Intaas oo keliya.', 'body' => 'Ciyaar Tartanka Xawaaraha oo arag inta aad saxdo ⏱️'],
        ['icon' => '🎯', 'title' => 'Hawsha maanta: 10 kaar', 'body' => 'Tallaabooyin yaryar maalin kasta = guul weyn maalinta imtixaanka 📈'],
        ['icon' => '🌙', 'title' => 'Intaadan seexan…', 'body' => 'Hadda dib u eeg 5 kaar. Maskaxdaadu way kaydinaysaa intaad hurudo 😴'],
        ['icon' => '🏆', 'title' => 'Liiska horyaallada wuu isbeddelayaa!', 'body' => 'Dad kale ayaa hadda ciyaaraya Isku aadi. Ma ka adkaan kartaa? 🥇'],
        ['icon' => '📖', 'title' => 'Imtixaanku ma sugo', 'body' => 'Laakiin cashar gaaban ayaa wax walba beddeli kara. Fur :app ✨'],
        ['icon' => '👀', 'title' => 'Dhegayso… :name', 'body' => 'Xirmooyin cusub ayaa maanta la wadaagay. Kaalay oo eeg 🔎'],
        ['icon' => '🚀', 'title' => 'Kor u kac 2 daqiiqo gudahood', 'body' => 'Wax yar oo maalin kasta la barto ayaa ka fiican hal mar oo la isku buuxiyo. Aan bilowno!'],
        ['icon' => '💡', 'title' => 'Ma ogtahay?', 'body' => 'Ardayda maalin kasta wax yar dib u eega aad bay wax badan u xasuustaan. Maanta isku day 🧠'],
        ['icon' => '🎮', 'title' => 'Wax baro, laakiin ka dhig ciyaar', 'body' => 'Isku aadi, Imtixaan ama Tartanka Xawaaraha. Mid dooro oo ku raaxayso 🎉'],
    ],
];
