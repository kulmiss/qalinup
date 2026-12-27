<!DOCTYPE html>
<html lang="so">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Tirtir akoonkaaga – {{ $appName }}</title>
    <meta name="description" content="Tirtir akoonkaaga – {{ $appName }}">
    <style>
        body { font-family: system-ui, sans-serif; padding: 16px; line-height: 1.5; max-width: 720px; margin: 0 auto; }
        .box { border: 1px solid #ddd; border-radius: 14px; padding: 14px 16px; margin-bottom: 12px; }
        .box h3 { margin: 0 0 8px; }
        ul, ol { margin: 0; padding-left: 20px; }
        .subtitle { color: #586380; }
    </style>
</head>
<body>
<main>
    <h2 role="heading" aria-level="1">Tirtir akoonkaaga {{ $appName }}</h2>
    <p class="subtitle">{{ $appName }} waxaa daabaca Kulmiss. Waqti kasta waad tirtiri kartaa akoonkaaga iyo xogtaada.</p>

    <div class="box">
        <h3 role="heading" aria-level="2">Gudaha app-ka</h3>
        <ol>
            <li>Fur {{ $appName }} oo gal.</li>
            <li>Tag <b>Habaynta</b>.</li>
            <li>Taabo <b>Tirtir akoonka</b> oo xaqiiji.</li>
        </ol>
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">App-ka la'aantiis</h3>
        Email u dir <a href="mailto:info@kulmiss.com?subject=Delete%20my%20{{ rawurlencode($appName) }}%20account">info@kulmiss.com</a>
        adigoo ka diraya email-ka aad ku gasho, oo naga codso inaan tirtirno akoonkaaga. Waxaan samayn doonnaa 7 maalmood gudahood, waxaana kuugu jawaabi doonnaa xaqiijin.
    </div>

    <div class="box">
        <h3 role="heading" aria-level="2">Waxa la tirtirayo</h3>
        <ul>
            <li>Boggaaga: magaca, sawirka iyo lambarka taleefanka.</li>
            <li>Xirmooyinkaaga, kaararka, sawirrada iyo qoraallada.</li>
            <li>Horumarkaaga waxbarasho, guulaha, like-yada iyo ogeysiisyada.</li>
            <li>Waqtiga {{ $appName }} Plus ee kuu hadhay, iyo taariikhda lacag-bixintaada.</li>
        </ul>
        Isla markiiba way dhacaysaa, dibna looma soo celin karo.
    </div>
</main>
</body>
</html>
