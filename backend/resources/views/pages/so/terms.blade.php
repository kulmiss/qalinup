@extends('pages.layout')

@section('title')
Shuruudaha Isticmaalka
@endsection
@section('heading')
Shuruudaha Isticmaalka
@endsection
@section('lead')
La cusbooneysiiyay: 7 Oktoobar 2026. Shuruudahan waxay khuseeyaan app-ka {{ $appName }}, oo uu daabaco Kulmiss. Markaad isticmaasho {{ $appName }} waxaad aqbashay shuruudahan.
@endsection

@section('content')
<div class="box">
    <h2>Akoonkaaga</h2>
    <ul>
        <li>Waa inaad jirtaa 13 sano ama ka weyn si aad u isticmaasho {{ $appName }}.</li>
        <li>Waxaad ku gashaa akoonkaaga Google, adiguna mas'uul ayaad ka tahay waxa ka dhaca akoonkaaga.</li>
        <li>Magacaaga hal mar ayaad beddeli kartaa. Lambarka taleefanka lacag-bixinta hal mar oo keliya ayaa la dejin karaa.</li>
    </ul>
</div>

<div class="box">
    <h2>Waxa aad samayso</h2>
    Adiga ayaa iska leh xirmooyinka, kaararka, sawirrada iyo qoraallada aad samayso. Markaad dadweynaha u furto ama aad link wadaagto, waxaad {{ $appName }} u oggolaanaysaa inuu tuso isticmaalayaasha kale. Waqti kasta waad wax ka beddeli kartaa ama tirtiri kartaa waxa aad samaysay.
</div>

<div class="box">
    <h2>Waxa aan la oggolayn</h2>
    <ul>
        <li>Qaawanaan, waxyaabo galmo, rabshad ama hadal nacayb.</li>
        <li>Xoog-sheegasho, dhibaataynta ama hanjabaad.</li>
        <li>Spam, khiyaano ama waxyaabo marin-habaabin ah.</li>
        <li>Waxyaabo aanad xaq u lahayn inaad wadaagto, sida imtixaanno la koobiyeeyay ama shaqada dad kale.</li>
        <li>Isku dayga in app-ka la jabsado, la culeyso ama si xun loo isticmaalo.</li>
    </ul>
    Isticmaal badhanka Report si aad noogu sheegto waxyaabaha jebinaya xeerarkan. Waxaan tirtiri karnaa waxyaabaha, waxaana joojin ama tirtiri karnaa akoonnada jebiya.
</div>

<div class="box">
    <h2>{{ $appName }} Plus</h2>
    <ul>
        <li>{{ $appName }} Plus waa qorshe lacag leh oo fura adeegyo dheeri ah.</li>
        <li>Waxaad ku bixisaa lacagta mobile-ka (EVC Plus, ZAAD ama SAHAL). Lacag-bixin kastaa waxay waqti ku dartaa intii kuu hadhay.</li>
        <li>{{ $appName }} Plus si toos ah iskuma cusbooneysiiyo.</li>
        <li>Lacagaha lama celiyo, marka laga reebo marka sharcigu dalbado ama marka lacag la bixiyay laakiin Plus aan la furin. Xaaladdaas nala soo xiriir.</li>
    </ul>
</div>

<div class="box">
    <h2>Adeegga</h2>
    Waxaan u shaqaynaa inaan {{ $appName }} ka dhigno mid shaqaynaya oo sax ah, laakiin waxaa la bixiyaa "sida uu yahay". Waxyaabaha waxbarashada waxaa sameeya isticmaalayaasha, sidaas darteed ma dammaanad qaadi karno inay sax yihiin. {{ $appName }} waa qalab waxbarasho, mana dammaanad qaado natiijada imtixaannada. Waqti kasta waan beddeli karnaa ama joojin karnaa adeegyada.
</div>

<div class="box">
    <h2>Joojinta akoonkaaga</h2>
    Waqti kasta waad tirtiri kartaa akoonkaaga, Habaynta → Tirtir akoonka. Eeg <a href="/delete-account?lang=so">ilays.kulmiss.com/delete-account</a>.
</div>

<div class="box">
    <h2>Asturnaanta</h2>
    Sida aan xogtaada u maareyno waxaa lagu sharxay <a href="/privacy?lang=so">Xeerka Asturnaanta</a>.
</div>

<div class="box">
    <h2>Isbeddellada</h2>
    Shuruudahan waan cusbooneysiin karnaa. Taariikhda kore ayaan beddeli doonnaa, isbeddellada muhiimka ahna app-ka ayaan kuugu sheegi doonnaa. Isticmaalka {{ $appName }} isbeddel kadib wuxuu ka dhigan yahay inaad aqbashay shuruudaha cusub.
</div>

<p class="footer-note">Su'aalo? Noogu soo qor <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
<p class="footer-note"><small>Haddii ay jiraan wax kala duwanaansho ah, nooca Ingiriisiga ayaa la raacayaa.</small></p>
@endsection
