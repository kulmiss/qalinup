@extends('pages.layout')

@section('title')
Caawimaad & Su'aalo
@endsection
@section('heading')
Caawimaad & Su'aalaha Badanaa La Is Weydiiyo
@endsection
@section('lead')
Jawaabo degdeg ah oo ku saabsan su'aalaha ugu badan.
@endsection

@section('content')
<details>
    <summary>Sideen u sameeyaa xirmo kaarar ah?</summary>
    <div class="faq-content">Taabo badhanka +, dooro "Xirmo kaarar", sii cinwaan oo ku dar ereyada iyo macnahooda. Kaararka sawirro ayaad sidoo kale ku dari kartaa.</div>
</details>

<details>
    <summary>Waa maxay hababka waxbarashadu?</summary>
    <div class="faq-content">Xirmo kasta waxaa lagu baran karaa Kaararka, Imtixaan, Isku aadi, Run mise Been, Xusuus iyo Tartanka Xawaaraha. Horumarkaaga waa la kaydiyaa kaar kaar.</div>
</details>

<details>
    <summary>Waa maxay {{ $appName }} Plus?</summary>
    <div class="faq-content">{{ $appName }} Plus wuxuu furaa adeegyo dheeri ah oo kaa caawiya inaad si dhaqso ah wax u barato. Waxaad ku bixisaa lacagta mobile-ka (EVC Plus, ZAAD ama SAHAL). Lacag-bixin kastaa waxay waqti ku dartaa intii kuu hadhay.</div>
</details>

<details>
    <summary>Maxaan u beddeli waayay lambarka taleefankayga?</summary>
    <div class="faq-content">Lambarka taleefankaagu wuxuu akoonkaaga ugu xiran yahay lacag-bixinta, sidaas darteed hal mar oo keliya ayaa la dejin karaa. Nala soo xiriir haddii aad caawimaad u baahan tahay.</div>
</details>

<details>
    <summary>Ma beddeli karaa magacayga?</summary>
    <div class="faq-content">Haa, hal mar, Habaynta → Magaca.</div>
</details>

<details>
    <summary>Sideen u tirtiraa akoonkayga?</summary>
    <div class="faq-content">Tag Habaynta oo taabo "Tirtir akoonka" xagga hoose. Tani waxay si joogto ah u tirtiraysaa boggaaga, xirmooyinkaaga, qoraalladaada iyo horumarkaaga.</div>
</details>

<p class="footer-note">Weli caawimaad ma u baahan tahay? Noogu soo qor <a href="mailto:info@kulmiss.com">info@kulmiss.com</a>.</p>
@endsection
