@extends('pages.layout')

@section('title')
Tirtir akoonkaaga
@endsection
@section('heading')
Tirtir akoonkaaga {{ $appName }}
@endsection
@section('lead')
{{ $appName }} waxaa daabaca Kulmiss. Waqti kasta waad tirtiri kartaa akoonkaaga iyo xogtaada.
@endsection

@section('content')
<div class="box">
    <h2>Gudaha app-ka</h2>
    <ol>
        <li>Fur {{ $appName }} oo gal.</li>
        <li>Tag <b>Habaynta</b>.</li>
        <li>Taabo <b>Tirtir akoonka</b> oo xaqiiji.</li>
    </ol>
</div>

<div class="box">
    <h2>App-ka la'aantiis</h2>
    Email u dir <a href="mailto:info@kulmiss.com?subject=Delete%20my%20{{ rawurlencode($appName) }}%20account">info@kulmiss.com</a>
    adigoo ka diraya email-ka aad ku gasho, oo naga codso inaan tirtirno akoonkaaga. Waxaan samayn doonnaa 7 maalmood gudahood, waxaana kuugu jawaabi doonnaa xaqiijin.
</div>

<div class="box">
    <h2>Waxa la tirtirayo</h2>
    <ul>
        <li>Boggaaga: magaca, sawirka iyo lambarka taleefanka.</li>
        <li>Xirmooyinkaaga, kaararka, sawirrada iyo qoraallada.</li>
        <li>Horumarkaaga waxbarasho, guulaha, like-yada iyo ogeysiisyada.</li>
        <li>Waqtiga {{ $appName }} Plus ee kuu hadhay, iyo taariikhda lacag-bixintaada.</li>
    </ul>
    Isla markiiba way dhacaysaa, dibna looma soo celin karo.
</div>
@endsection
