<?php

namespace Database\Seeders;

use App\Models\SponsoredAd;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class SponsoredAdSeeder extends Seeder
{
    public function run(): void
    {
        $ads = [
            ['Hormuud Telecom',   'Internet aad u dhakhso badan',  'Ku xirmo 4G meel kasta oo Soomaaliya ah.',     'Iska diiwaangeli'],
            ['Somtel',            'Bundle cusub ardayda',           'Data badan qiimo jaban — gaar u ah ardayda.',  'Hel hadda'],
            ['Kulmiss Academy',   'Diyaargarow imtixaanka qaranka', "Casharro, su'aalo iyo imtixaanno tijaabo ah.", 'Bilow barashada'],
            ['Dahabshiil',        'Lacag dir si fudud',             'U dir lacag qoyskaaga daqiiqado gudahood.',    'Wax badan ogow'],
            ['Premier Bank',      'Akoon arday',                    'Fur akoon bilaash ah oo leh kaar debit.',      'Fur akoon'],
            ['Jaamacadda Hiigsi', 'Diiwaangelinta 2026 waa furan',  'Dooro kulliyadda aad jeceshahay maanta.',      'Codso hadda'],
        ];

        foreach ($ads as $i => [$advertiser, $title, $body, $cta]) {
            $n = $i + 1;

            SponsoredAd::create([
                'advertiser' => $advertiser,
                'logo'       => $this->save("https://picsum.photos/seed/logo{$n}/200/200", 'logos'),
                'title'      => $title,
                'body'       => $body,
                'image'      => $this->save("https://picsum.photos/seed/ad{$n}/800/450", 'images'),
                'cta_label'  => $cta,
                'url'        => 'https://kulmiss.com',
                'active'     => true,
                'priority'   => rand(0, 10),
                'starts_at'  => now()->subDay(),
                'ends_at'    => now()->addMonth(),
            ]);

            $this->command?->info("✓ {$advertiser}");
        }
    }

    private function save(string $url, string $folder): ?string
    {
        try {
            $res = Http::withoutVerifying()->timeout(30)->get($url);
            if (! $res->ok()) {
                return null;
            }
            $path = "sponsored_ads/{$folder}/" . Str::uuid() . '.jpg';
            Storage::disk('public')->put($path, $res->body());

            return $path;
        } catch (\Throwable $e) {
            $this->command?->warn("Image failed: {$url}");
            return null;
        }
    }
}
