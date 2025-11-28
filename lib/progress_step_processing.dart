import 'package:flutter/material.dart';

import 'process_step.dart';

class ProgressStepProcessing extends StatelessWidget {
  final int activeStep;
  const ProgressStepProcessing({super.key, required this.activeStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        ProgressStep(left: true, right: false, checked: activeStep > 0, label: '1', description: 'Buchung angefragt', active: activeStep == 0,
            onClicked: () {
              // ToDo

            }),
        ProgressStep(left: false, right: false, checked: activeStep > 1, label: '2', description: 'Bearbeitung', active: activeStep == 1,
            onClicked: () {
              // ToDo

            }),
        ProgressStep(left: false, right: false, checked: activeStep > 2, label: '3', description: 'Rückmeldung', active: activeStep == 2,
            onClicked: () {
              // ToDo

            }),
        ProgressStep(left: false, right: false, checked: activeStep > 3, label: '4', description: 'Zahlung', active: activeStep == 3,
            onClicked: () {
              // ToDo

            }),
        ProgressStep(left: false, right: true, checked: activeStep > 4, label: '5', description: 'Bestätigung', active: activeStep >= 4,
            onClicked: () {
              // ToDo
            }),
      ],);
  }
}