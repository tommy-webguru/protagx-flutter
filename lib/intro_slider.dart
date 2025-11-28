import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'application.dart';
import 'draft.dart';
import 'explain_widget.dart';
import 'location.dart';
import 'store.dart';

class IntroSlider extends StatefulWidget {
  final bool isMobile;
  final Function() onDone;
  final Function() onExit;
  const IntroSlider({super.key, required this.onDone, required this.isMobile, required this.onExit});

  @override
  State<IntroSlider> createState() => _IntroSliderState();
}

class _IntroSliderState extends State<IntroSlider> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool isLoading = false;
  bool buttonPushed = false;

  final List<_Slide> _slides = [
    _Slide(
      headline: "Schritt 1: Wähle Kategorie & Größe aus",
      description:
          "Markt, Kultur – oder Infoveranstaltung? Wähle Veranstaltungsart und -größe je nach Verfügbarkeit Klein, Mittel oder Groß.",
      src: "assets/images/had-vhp-howto-category.jpg",
    ),
    _Slide(
      headline: "Schritt 2: Datum und Uhrzeit bestimmen",
      description:
          "Entscheide dich für einen Veranstaltungszeitraum, indem du Datum und Zeit angibst.",
      src: "assets/images/had-vhp-howto-datetime.jpg",
    ),
    _Slide(
      headline: "Schritt 3: Buchungsanfrage abschicken",
      description:
          "Überprüfe deine Buchungsdetails und schicke die Anfrage ab. Unter ‚Meine Buchungen‘ kannst du jederzeit den Bearbeitungsstatus einsehen.",
      src: "assets/images/had-vhp-howto-booking.jpg",
    ),
  ];

  void _goToNext() {
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToStart() {
    if (_currentIndex > 0) {
      _pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _goToLastSlide(Store store, Draft draft) async {
    if (!store.hasLocations()) {
      setState(() {
        isLoading = true;
        buttonPushed = true;
      });
      Future.delayed(const Duration(seconds: 1), () async {
        await store.updateLocations();
        Location location = store.getLocation();
        Application application = draft.getDraft();
        if (location.id > 0 && application.location.id == 0) {
          application.setLocation(location);
        }

        if (mounted) {
          setState(() {
            isLoading = false;
          });
          if (store.hasLocations()) {
            await _pageController.animateToPage(
              _slides.length - 1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );

            Future.delayed(Duration(milliseconds: 500), () {
              widget.onExit();
            });
          }
        }
      });
    } else {
      await _pageController.animateToPage(
        _slides.length - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      Future.delayed(Duration(milliseconds: 500), () {
        widget.onExit();
      });
    }
  }

  Future <void> _goToHome(Store store, Draft draft) async {
    if (!store.hasLocations()) {
      setState(() {
        isLoading = true;
        buttonPushed = true;
      });
      Future.delayed(const Duration(seconds: 1), () async {
        await store.updateLocations();
        Location location = store.getLocation();
        Application application = draft.getDraft();
        if (location.id > 0 && application.location.id == 0) {
          application.setLocation(location);
        }

        if (mounted) {
          setState(() {
            isLoading = false;
          });
          if (store.hasLocations()) {
            widget.onDone();
          }
        }
      });
    } else {
      widget.onDone();
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentIndex == _slides.length - 1;
    final double buttonHeight = 48;
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF191919),
      side: const BorderSide(color: Color(0xFF13245B), width: 3.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      minimumSize: Size(120, buttonHeight),
      alignment: Alignment.center, // Ensure text is centered
    );
    final buttonStyleDone = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFF324fa3),
      foregroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFF13245B), width: 3.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      minimumSize: Size(120, buttonHeight),
      alignment: Alignment.center, // Ensure text is centered
    );
    final buttonStyleSkip = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFEFEFEF),
      foregroundColor: Color(0xFF666666),
      side: const BorderSide(color: Color(0xFF666666), width: 1.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      minimumSize: Size(120, 48),
      alignment: Alignment.center, // Ensure text is centered
    );

    var paddingHorizontal = widget.isMobile ? 30.0 : 60.0;

    return Consumer2<Store, Draft>(
        builder: (context, store, draft, child)
    {
      return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              color: Colors.white,
              // height: widget.isMobile ? 600.0 : 600.0,
              padding: EdgeInsets.only(top: 20.0,
                  bottom: 20.0,
                  left: paddingHorizontal,
                  right: paddingHorizontal),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  SizedBox(height: 20.0),
                  Text(
                    'Wie funktioniert das?',
                    style: TextStyle(
                      color: Color(0xFF191919),
                      fontSize: 27,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 10.0),
                  Text(
                    'Die Buchungsanfrage in 3 Schritten erklärt:',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: Color(0xFF191919),
                      fontSize: 16,
                      fontFamily: 'Berlin Type',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Visibility(
                      visible: !widget.isMobile, child: SizedBox(height: 10.0)),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: _onPageChanged,
                      itemCount: _slides.length,
                      itemBuilder: (context, index) {
                        final slide = _slides[index];
                        return ExplainWidget(
                          isMobile: widget.isMobile,
                          title: slide.headline,
                          content: slide.description,
                          src: slide.src,
                        );
                      },
                    ),
                  ),
                  Visibility(
                      visible: !widget.isMobile, child: SizedBox(height: 10.0)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 16),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentIndex == index ? Colors.blue : Color(
                              0xFF666666),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 20.0),
                  Row(
                    mainAxisAlignment: widget.isMobile
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        style: isLastPage ? buttonStyle : buttonStyleSkip,
                        onPressed: () {
                          isLastPage ? _goToStart() : _goToLastSlide(store, draft);
                        },
                        child: Baseline(
                          baseline: 20, // same as font size
                          baselineType: TextBaseline.alphabetic,
                          child: Text(
                            isLastPage ? 'Wiederholen' : 'Überspringen',
                            // 'restart' : 'skip',
                            style: TextStyle(
                              color: Color(0xFF191919),
                              fontSize: 20,
                              fontFamily: 'Berlin Type',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: isLastPage ? buttonStyleDone : buttonStyle,
                        onPressed: () {
                          isLastPage ? _goToHome(store, draft) : _goToNext();
                        },
                          child: Baseline(
                          baseline: 20, // same as font size
                          baselineType: TextBaseline.alphabetic,
                          child: Text(
                          isLastPage ? 'Fertig' : 'Weiter', //done' : 'next',
                          style: TextStyle(
                          color: isLastPage ? Colors.white : Color(
                          0xFF191919),
                          fontSize: 20,
                          fontFamily: 'Berlin Type',
                          fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                          ),
                          ),
                          ),
                          ],
                          ),
                          SizedBox(height: 20.0
                        ),
                ],
              ),
            ),
            if (isLoading || (!store.hasLocations() && buttonPushed)) ...[
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                  child: Container(
                    color: Colors.black.withAlpha(20),
                  ),
                ),
              ),
              Positioned(
                top: 200,
                left: 0,
                right: 0,
                child: Center(
                  child: isLoading ? SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      strokeWidth: 6.0,
                      color: Colors.white,
                    ),
                  ) : Image.asset('assets/images/wild_boars.png', fit: BoxFit.contain),
                ),
              )
            ],
          ]);
    });
  }
}

class _Slide {
  final String headline;
  final String src;
  final String description;

  const _Slide({
    required this.headline,
    required this.src,
    required this.description,
  });
}
