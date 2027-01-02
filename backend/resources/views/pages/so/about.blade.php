@extends('pages.layout')

@section('title')
Nagu saabsan
@endsection
@section('heading')
Ku saabsan {{ $appName }}
@endsection
@section('lead')
{{ $appName }} wuxuu ardayda ka caawiyaa inay si dhaqso ah wax u bartaan iyagoo isticmaalaya kaararka, imtixaanno iyo ciyaaro waxbarasho, waxaana loo sameeyay diyaar-garowga imtixaannada.
@endsection

@section('content')
<div class="box">
    <h2>Waxa aad samayn karto</h2>
    <ul>
        <li>Samee xirmooyin kaarar ah oo qoraal iyo sawirro leh, ama baro xirmooyin dad kale sameeyeen.</li>
        <li>Ku tababar Kaararka, Imtixaan, Isku aadi, Run mise Been, Xusuus iyo Tartanka Xawaaraha.</li>
        <li>La soco horumarkaaga kaar kaar oo hel guulo.</li>
        <li>La wadaag qoraallo iyo xirmooyin ardayda kale.</li>
    </ul>
</div>

<div class="box">
    <h2>Hadafkayaga</h2>
    Inaan waxbarashada ka dhigno mid fudud, xiiso leh oo arday kasta heli karo, si aad imtixaannada ugu gasho adigoo diyaar ah.
</div>

<div class="box">
    <h2>Kuwa aan nahay</h2>
    {{ $appName }} waxaa sameeyay <b>Kulmiss</b>, koox dhisaysa app-yo waxbarasho oo loogu talagalay ardayda Soomaaliya. Waxaan sidoo kale Google Play ku daabacnaa app-yo waxbarasho oo kale oo bilaash ah.
</div>

<p class="footer-note">Su'aalo ama fikrado? Noogu soo qor <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
@endsection
