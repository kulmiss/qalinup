<?php

return [
    // Must be set in .env (APP_API_KEY). No default: a missing key
    // blocks the API instead of accepting a well-known one.
    'key' => env('APP_API_KEY'),
];
