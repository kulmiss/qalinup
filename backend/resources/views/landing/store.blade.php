{{-- Google Play button. --}}
<a class="btn" href="{{ $storeUrl ?? config('app.play_store_url') }}">
    <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M5 3.6v16.8c0 .9 1 1.5 1.8 1l13.7-8.4c.8-.5.8-1.5 0-2L6.8 2.6C6 2.1 5 2.7 5 3.6Z"/></svg>
    {{ app()->getLocale() === 'so' ? 'Ka soo deji Google Play' : 'Get it on Google Play' }}
</a>
