import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'page_provider.dart';

class MultilineTextLinkWidget extends StatelessWidget {
  final bool isMobile;
  final String title;
  final String subtitle;
  final String label;
  final String link;

  const MultilineTextLinkWidget({super.key, required this.title, required this.subtitle, required this.label, required this.link, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      alignment: Alignment.topLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: "$title ",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: subtitle,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Visibility(
            visible: isMobile,
            replacement:
          Row(
            spacing: 10.0,
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: _buildContent(context)
          ),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 0.0,
                children: _buildContent(context)
            ),
          )
        ],
      ),
    );
  }

  Future<void> openLink(String link) async {
    final Uri url = Uri.parse(link);

    if (kIsWeb) {
      //html.window.open(link, '_blank');
      await launchUrl(url, webOnlyWindowName: "_blank");
    } else {
      await launchUrl(url, webOnlyWindowName: "_blank");
    }
  }

  Future<void> onLink(BuildContext context) async {
    context.read<PageProvider>().setPage("Terms");
  }

  List<Widget> _buildContent(BuildContext context) {
    return [
      Text(
        label,
        style: TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontFamily: 'Berlin Type',
          fontWeight: FontWeight.w400,
        ),
      ),
      InkWell(
        onTap: () async {
          // openLink(link);
          onLink(context);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Mehr lesen',
              textAlign: TextAlign.start,
              style: TextStyle(
                color: Color(0xFF324FA3),
                fontSize: 16,
                fontFamily: 'Berlin Type', fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(width: 10.0,),
            Icon(Icons.arrow_forward, color: Color(0xFF324FA3),),
          ],
        ),
      ),
    ];
  }
}