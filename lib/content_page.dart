import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_html/src/style.dart' as style;
import 'package:provider/provider.dart';

import 'content.dart' as vhp;
import 'draft.dart';
import 'event_type.dart';
import 'http_client_service.dart';
import 'page_provider.dart';
import 'scroll_container.dart';
import 'store.dart';

class ContentPage extends StatelessWidget {
  final String tenantId;
  final bool isMobile;
  final String query;

  const ContentPage({
    super.key,
    required this.query,
    required this.isMobile,
    required this.tenantId,
  });

  @override
  Widget build(BuildContext context) {
    var paddingHorizontal = isMobile ? 20.0 : 60.0;

    return ScrollContainer(
      bottomSpacer: 0.0,
      child: Padding(
        padding: EdgeInsets.only(
          left: paddingHorizontal,
          top: 10.0,
          right: paddingHorizontal,
          bottom: 40.0,
        ),
        child: FutureBuilder<vhp.Content>(
          future: HttpClientService().fetchContent(query, tenantId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(strokeWidth: 8.0),
                ),
              );
            } else if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            } else if (snapshot.hasData) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.0),
                  Row(
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          fixedSize: Size(50.0, 50.0),
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: Colors.black),
                          ),
                        ),
                        onPressed: () {
                          onPageBack(context);
                        },
                        child: Image.asset(
                          'assets/images/arrow_left_20_20.png',
                        ),
                      ),
                      SizedBox(width: 20.0),
                      Text(
                        snapshot.data!.headline,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.0),
                  Html(
                    data: snapshot.data!.body.replaceAll('\\', ''),
                    style: {
                      'body': Style(
                        padding: HtmlPaddings.zero,
                        margin: Margins.zero,
                      ),
                      'h1': style.Style(
                        color: Color(0xFF191919),
                        fontSize: FontSize(24),
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                      'h2': style.Style(
                        color: Color(0xFF191919),
                        fontSize: FontSize(20),
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                      'h3': style.Style(
                        color: Color(0xFF191919),
                        fontSize: FontSize(16),
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                      'a': style.Style(
                        color: Color(0xFF324FA3),
                        fontSize: FontSize(16),
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                      'p': style.Style(
                        color: Color(0xFF191919),
                        fontSize: FontSize(16),
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                      "ul": Style(
                        padding: HtmlPaddings.only(left: 10.0),
                        margin: Margins.zero,
                      ),
                      "li": Style(
                        color: Color(0xFF191919),
                        fontSize: FontSize(16),
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w400,
                      ),
                    },
                  ),
                  SizedBox(height: 40.0),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      fixedSize: Size.fromHeight(50.0),
                      foregroundColor: Colors.black,
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                        side: BorderSide(color: Colors.black),
                      ),
                    ),
                    onPressed: () {
                      if (query.compareTo("terms") == 0) {
                        onAcceptTerms(context, true);
                      }
                      if (query.compareTo("rules") == 0) {
                        onAcceptRules(context, true);
                      }
                      onPageBack(context);
                    },
                    child: Text(
                      "Zurück".toUpperCase(),
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  /// flutter bug IntrinsicHeight widget
                  /// can't calculate correct height for longer content
                  SizedBox(height: 400.0),
                ],
              );
            } else {
              return Center(
                child: Text(
                  'No data',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Berlin Type',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  void onPageBack(BuildContext context) {
    Draft draft = context.read<Draft>();
    if (draft.getDraft().eventType == EventType.none) {
      context.read<PageProvider>().setPage("Vorgang Bearbeiten");
    } else {
      context.read<PageProvider>().setPage("Buchung Bearbeiten");
    }
  }

  Future<void> onAcceptTerms(BuildContext context, bool isChecked) async {
    context.read<Store>().updateAcceptTerms(isChecked);
  }

  Future<void> onAcceptRules(BuildContext context, bool isChecked) async {
    context.read<Store>().updateAcceptRules(isChecked);
  }
}
