<!DOCTYPE html>
<html lang="so">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Xeerka Asturnaanta – {{ $appName }}</title>
    <meta name="description" content="Xeerka Asturnaanta – {{ $appName }}">
    <style>
        body { font-family: system-ui, sans-serif; padding: 16px; line-height: 1.5; }
        .box { border: 1px solid #ddd; border-radius: 14px; padding: 14px 16px; margin-bottom: 12px; }
        .box h3 { margin: 0 0 8px; }
        ul { margin: 0; padding-left: 20px; }
    </style>
</head>
<body>
<main>
    <h2 role="heading" aria-level="1">Xeerka Asturnaanta</h2>
    <p class="subtitle">La cusbooneysiiyay: 7 Oktoobar 2026. {{ $appName }} waxaa daabaca Kulmiss. Xeerkan wuxuu sharxayaa xogta uu app-ka {{ $appName }} ururiyo iyo sida aan u isticmaalno.</p>

    <div class="box">
        <h3 role="heading" aria-level="2">Waxa aan ururino</h3>
        <ul>
            <li><b>Xogta akoonka Google:</b> magacaaga, email-kaaga iyo sawirka bogga markaad ku gasho Google.</li>
            <li><b>Waxa aad samayso:</b> xirmooyinka kaararka, kaararka, sawirrada, qoraallada, mawduucyada, like-yada, waxa aad kaydsato iyo warbixinnada.</li>
            <li><b>Horumarka waxbarashada:</b> kaararka aad taqaan ama weli aad baranayso, iyo dhaqdhaqaaqaaga waxbarasho.</li>
            <li><b>Lambarka taleefanka:</b> haddii aad iibsato {{ $appName }} Plus, lambarka lacagta mobile-ka (EVC Plus, ZAAD ama SAHAL) ee aad ku bixiso.</li>
            <li><b>Diiwaanka lacag-bixinta:</b> qadarka, taariikhda iyo xaaladda lacag-bixinnadaada {{ $appName }} Plus. Marna ma aragno PIN-kaaga.</li>
            <li><b>Xogta qalabka:</b> token ogeysiis (si aan kuugu soo dirno ogeysiisyo), iyo warbixinnada cilladaha iyo tirakoobka isticmaalka ee aasaasiga ah oo maraya Firebase.</li>
        </ul>
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Sida aan u isticmaalno</h3>
        <ul>
            <li>Si aan u maamulno akoonkaaga oo aan u tusno xirmooyinkaaga, qoraalladaada iyo horumarkaaga.</li>
            <li>Si aan xirmooyinkaaga iyo qoraalladaada dadweynaha ugu tusno isticmaalayaasha kale, iyadoo loo eegayo cidda aad dooratay.</li>
            <li>Si aan u fulino lacag-bixinnada {{ $appName }} Plus.</li>
            <li>Si aan kuugu soo dirno ogeysiisyo, tusaale ahaan marka qof jeclaado qoraalkaaga.</li>
            <li>Si aan u hagaajino cilladaha, u wanaajino app-ka oo aan dib ugu eegno waxyaabaha la soo sheegay.</li>
        </ul>
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Cidda aan la wadaagno</h3>
        <ul>
            <li><b>Isticmaalayaasha kale:</b> magacaaga, sawirkaaga iyo wax kasta oo aad dadweynaha u furto.</li>
            <li><b>Google / Firebase:</b> gelitaanka, ogeysiisyada, warbixinnada cilladaha iyo tirakoobka.</li>
            <li><b>Shirkadda lacagta mobile-ka</b> (EVC Plus, ZAAD, SAHAL): lambarka taleefankaaga iyo qadarka lacagta, si loo fuliyo lacag-bixinta.</li>
        </ul>
        Xogtaada ma iibinno, mana tusinno xayaysiisyo dhinac saddexaad ah.
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Ammaanka</h3>
        Xogta oo dhan waxaa lagu diraa xiriirro sir ah (HTTPS) waxaana lagu kaydiyaa server-yo la sugay.
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Haynta iyo tirtirista xogtaada</h3>
        Xogtaada waan haynaa inta akoonkaagu jiro. Waqti kasta waad tirtiri kartaa akoonkaaga, Habaynta → Tirtir akoonka, ama eeg
        <a href="/delete-account?lang=so">ilays.kulmiss.com/delete-account</a>. Diiwaanka lacag-bixinta waxaa la hayaa inta sharcigu dalbado oo keliya.
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Carruurta</h3>
        {{ $appName }} waxaa loogu talagalay isticmaalayaasha 13 jir iyo ka weyn. Si ogaal ah xog ugama ururinno carruurta ka yar 13. Haddii aad aaminsan tahay in ilmo ka yar 13 uu isticmaalayo {{ $appName }}, nala soo xiriir waanan tirtiri doonnaa akoonka.
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Isbeddellada</h3>
        Xeerkan waan cusbooneysiin karnaa. Taariikhda kore ayaan beddeli doonnaa, isbeddellada muhiimka ahna app-ka ayaan kuugu sheegi doonnaa.
    </div>

    <p class="footer-note">Su'aalo? Noogu soo qor <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
    <p class="footer-note"><small>Haddii ay jiraan wax kala duwanaansho ah, nooca Ingiriisiga ayaa la raacayaa.</small></p>
</main>
</body>
</html>
