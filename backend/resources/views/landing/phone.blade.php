{{--
    One app screenshot in a phone frame. Pictures: public/landing/{shot}-light.webp
    and -dark.webp (640 wide, and 400 wide with -400), made by
    app/tool/landing_screenshots_test.dart.
    $now: visible right away, so load it first instead of when scrolled to.
--}}
@php
    $files = fn (string $mode) => "/landing/{$shot}-{$mode}-400.webp 400w, /landing/{$shot}-{$mode}.webp 640w";
    $sizes ??= '262px';
@endphp
<figure class="phone {{ $class ?? '' }}">
    <picture>
        <source data-dark media="(prefers-color-scheme: dark)" srcset="{{ $files('dark') }}" sizes="{{ $sizes }}">
        <img src="/landing/{{ $shot }}-light.webp" srcset="{{ $files('light') }}" sizes="{{ $sizes }}" alt="{{ $alt }}" width="640" height="1385" decoding="async" {!! ($now ?? false) ? 'fetchpriority="high"' : 'loading="lazy"' !!}>
    </picture>
</figure>
