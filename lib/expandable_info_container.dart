import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'custom_rich_text.dart';

class ExpandableInfoContainer extends StatelessWidget {
  final bool hasPrefix;
  final String title;
  final String description;
  final bool isExpanded;
  final String link;
  final VoidCallback onClose;
  const ExpandableInfoContainer({super.key, required this.title, required this.description, required this.isExpanded, required this.onClose, this.link = "", required this.hasPrefix});

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: isExpanded
              ? Padding(
            padding: EdgeInsets.only(top: 20.0, bottom: 20.0),
              child: Stack(children: [
            Container(
              width: double.infinity,
              decoration: ShapeDecoration(
                color: Color(0xFFF2F2F2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Transparent close "x" button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, // Title left, "x" button right
                    children: [
                      Expanded(child: Container(padding: EdgeInsets.only(right: 40.0), child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: Color(0xFF191919),
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      )
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
              Visibility(
                visible: link.isNotEmpty,
                replacement: CustomRichText(
                  richTextData: CustomRichText.textTransformation(
                      context: context,
                      text:
                      hasPrefix ? "<b>Beschreibung:</b> $description" : description
                  ),
                ),
              child:
              InkWell(
                onTap: () async {
                  // openLink(link);
                  openLink(link);
                },
                child: CustomRichText(
                    richTextData: CustomRichText.textTransformation(
                      context: context,
                      text:
                      hasPrefix ? "<b>Beschreibung:</b> $description" : description
                    ),
                  )
              ),
              ),
                  Visibility(
                    visible: link.isNotEmpty,
                    child:  InkWell(
                    onTap: () async {
                      // openLink(link);
                      openLink(link);
                    },
                    child:
                    Padding(padding: EdgeInsets.only(top:10.0),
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
                    ),)
                ],
              ),
            ),
    Positioned(
    right: 0.0,
    top: 10.0,
    child:
    TextButton(
              onPressed: () {
                onClose();
              },
              style: TextButton.styleFrom(
                shape: const CircleBorder(),
                padding: EdgeInsets.zero,
                foregroundColor: Colors.black, // Icon/text color
              ),
              child: const Icon(Icons.close, size: 24),
            ),
    ),
          ],),)
              : const SizedBox(height: 20,),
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
}