{{-- Google Play button. No link while the app isn't on Google Play yet. --}}
@if ($storeUrl)
    <a class="btn store" href="{{ $storeUrl }}">Get it on Google Play</a>
@else
    <span class="btn store">Coming soon on Google Play</span>
@endif
