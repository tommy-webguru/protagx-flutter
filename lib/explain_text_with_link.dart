import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ExplainTextWithLink extends StatefulWidget {
  const ExplainTextWithLink({super.key});

  @override
  State<ExplainTextWithLink> createState() => ExplainTextWithLinkState();
}

class ExplainTextWithLinkState extends State<ExplainTextWithLink> {
  late final TapGestureRecognizer _linkRecognizer;

  @override
  void initState() {
    super.initState();
    _linkRecognizer = TapGestureRecognizer()
      ..onTap = () async {
        final uri = Uri.parse('https://stadtplatz.de');
        if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          // Optional: Snack bar as fallback
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Konnte den Link nicht öffnen.')),
            );
          }
        }
      };
  }

  @override
  void dispose() {
    _linkRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final baseStyle = TextStyle(
      color: Colors.black,
      fontSize: 16.0,
      fontFamily: 'Berlin Type',
      fontWeight: FontWeight.w400
    );

    return Text.rich(
        TextSpan(
          style: baseStyle,
          children: [
            const TextSpan(text: 'Beachte bitte: Die Preise auf '),
            TextSpan(
              text: 'Stadtplatz.de',
              style: baseStyle.copyWith(
                decoration: TextDecoration.underline,
                decorationThickness: 1.5,
              ),
              recognizer: _linkRecognizer,
            ),
            const TextSpan(
              text:
              ' geben die realen Kosten für Veranstaltungen auf dem Hardenbergplatz wieder, '
                  'inklusive einer Servicepauschale für die Institution, die den Buchungs- und Umsetzungsprozess bearbeitet. '
                  'Wenn du gemeinnützig bist oder eine gemeinwohlorientierte Veranstaltung planst, können wir dich möglicherweise '
                  'durch individuelle Preisreduktionen unterstützen.',
            ),
          ],
        ),
        textAlign: TextAlign.start,
        softWrap: true,
    );
  }
}
