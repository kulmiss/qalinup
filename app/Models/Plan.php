<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Lang;

class Plan extends Model
{
    protected $fillable = ['name', 'price', 'days', 'trial_days', 'is_active'];

    protected $casts = ['is_active' => 'boolean'];

    /**
     * Name in the current language: "Monthly" → "Bishii" from lang/so.json.
     * Nova (English) always shows the name as typed.
     */
    protected function name(): Attribute
    {
        return Attribute::get(function ($value) {
            $value = (string) $value;
            if (app()->getLocale() === 'en' || $value === '' || !Lang::has($value, null, false)) {
                return $value;
            }

            $line = __($value);

            return is_string($line) ? $line : $value;
        });
    }
}
