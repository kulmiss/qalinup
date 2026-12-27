{{--
    One app screenshot in a phone frame. Pictures: public/landing/{shot}-light.webp
    and -dark.webp, made by app/tool/landing_screenshots_test.dart.
    The browser only downloads the one that fits the page's theme (lazy + hidden).
--}}
<figure class="phone {{ $class ?? '' }}">
    <img class="on-light" src="{{ asset("landing/{$shot}-light.webp") }}" alt="{{ $alt }}" width="640" height="1385" loading="lazy" decoding="async">
    <img class="on-dark" src="{{ asset("landing/{$shot}-dark.webp") }}" alt="{{ $alt }}" width="640" height="1385" loading="lazy" decoding="async">
</figure>
