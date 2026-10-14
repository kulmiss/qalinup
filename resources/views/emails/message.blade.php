<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="color-scheme" content="light">
    <title>{{ $heading }}</title>
</head>
<body style="margin:0; padding:0; background:#F6F7FB; font-family:-apple-system, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color:#2E3856;">
    {{-- All emails use this one template. Texts: lang/{en,so}/emails.php --}}
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#F6F7FB; padding:24px 12px;">
        <tr>
            <td align="center">
                <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:560px;">

                    {{-- Brand --}}
                    <tr>
                        <td style="padding:8px 4px 18px; font-size:22px; font-weight:800; color:#4255FF;">
                            {{ $app }}
                        </td>
                    </tr>

                    {{-- Card --}}
                    <tr>
                        <td style="background:#FFFFFF; border-radius:18px; padding:32px 28px; box-shadow:0 2px 10px rgba(46,56,86,0.06);">
                            <h1 style="margin:0 0 18px; font-size:24px; line-height:1.3; color:#0A092D;">{{ $heading }}</h1>

                            <p style="margin:0 0 12px; font-size:16px; line-height:1.6;">{{ $hi }}</p>
                            <p style="margin:0 0 18px; font-size:16px; line-height:1.6;">{{ $intro }}</p>

                            @if (!empty($points))
                                <table role="presentation" cellpadding="0" cellspacing="0" style="margin:0 0 24px;">
                                    @foreach ($points as $point)
                                        <tr>
                                            <td valign="top" style="padding:4px 10px 4px 0; font-size:16px; color:#4255FF;">✓</td>
                                            <td style="padding:4px 0; font-size:15px; line-height:1.5;">{{ $point }}</td>
                                        </tr>
                                    @endforeach
                                </table>
                            @endif

                            <table role="presentation" cellpadding="0" cellspacing="0" style="margin:0 0 20px;">
                                <tr>
                                    <td style="border-radius:12px; background:#4255FF;">
                                        <a href="{{ $url }}" style="display:inline-block; padding:14px 26px; font-size:16px; font-weight:700; color:#FFFFFF; text-decoration:none; border-radius:12px;">{{ $button }}</a>
                                    </td>
                                </tr>
                            </table>

                            @if ($note)
                                <p style="margin:0 0 18px; font-size:13px; line-height:1.5; color:#8A8FA8;">{{ $note }}</p>
                            @endif

                            <p style="margin:0 0 18px; font-size:15px; line-height:1.6;">{{ $outro }}</p>
                            <p style="margin:0; font-size:15px; font-weight:700;">{{ $thanks }}</p>
                        </td>
                    </tr>

                    {{-- Footer --}}
                    <tr>
                        <td style="padding:18px 8px; font-size:12px; line-height:1.6; color:#8A8FA8; text-align:center;">
                            {{ $footer }}<br>
                            Kulmiss · <a href="mailto:info@kulmiss.com" style="color:#8A8FA8;">info@kulmiss.com</a>
                            @if ($unsubscribe)
                                <br><a href="{{ $unsubscribe }}" style="color:#8A8FA8;">{{ $unsubscribeText }}</a>
                            @endif
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</body>
</html>
