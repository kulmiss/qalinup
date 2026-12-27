<!DOCTYPE html>
<html lang="so">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Nagu saabsan – {{ $appName }}</title>
    <meta name="description" content="Nagu saabsan – {{ $appName }}">
    <style>
        body { font-family: system-ui, sans-serif; padding: 16px; line-height: 1.5; }
        .box { border: 1px solid #ddd; border-radius: 14px; padding: 14px 16px; margin-bottom: 12px; }
        .box h3 { margin: 0 0 8px; }
        ul { margin: 0; padding-left: 20px; }
    </style>
</head>
<body>
<main>
    <h2 role="heading" aria-level="1">Ku saabsan {{ $appName }}</h2>
    <p class="subtitle">{{ $appName }} wuxuu ardayda ka caawiyaa inay si dhaqso ah wax u bartaan iyagoo isticmaalaya kaararka, imtixaanno iyo ciyaaro waxbarasho, waxaana loo sameeyay diyaar-garowga imtixaannada.</p>

    <div class="box">
        <h3 role="heading" aria-level="2">Waxa aad samayn karto</h3>
        <ul>
            <li>Samee xirmooyin kaarar ah oo qoraal iyo sawirro leh, ama baro xirmooyin dad kale sameeyeen.</li>
            <li>Ku tababar Kaararka, Imtixaan, Isku aadi, Run mise Been, Xusuus iyo Tartanka Xawaaraha.</li>
            <li>La soco horumarkaaga kaar kaar oo hel guulo.</li>
            <li>La wadaag qoraallo iyo xirmooyin ardayda kale.</li>
        </ul>
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Hadafkayaga</h3>
        Inaan waxbarashada ka dhigno mid fudud, xiiso leh oo arday kasta heli karo, si aad imtixaannada ugu gasho adigoo diyaar ah.
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Kuwa aan nahay</h3>
        {{ $appName }} waxaa sameeyay <b>Kulmiss</b>, koox dhisaysa app-yo waxbarasho oo loogu talagalay ardayda Soomaaliya. Waxaan sidoo kale Google Play ku daabacnaa app-yo waxbarasho oo kale oo bilaash ah.
    </div>

    <p class="footer-note">Su'aalo ama fikrado? Noogu soo qor <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
</main>
</body>
</html>
