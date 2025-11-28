import 'package:flutter/material.dart';

import 'user.dart';

class GenderOptionWidget extends StatefulWidget {
  final String label;
  final Gender gender;
  final String placeholder;
  final Function(Gender) onChanged;

  const GenderOptionWidget({super.key, required this.label, required this.placeholder, required this.gender, required this.onChanged});

  @override
  State<GenderOptionWidget> createState() => _GenderOptionWidgetState();
}

class _GenderOptionWidgetState extends State<GenderOptionWidget> {
  Gender? gender = Gender.diverse;

  @override
  void initState() {
    super.initState();

    gender = widget.gender;
  }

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
          Text(
            widget.label,
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontFamily: 'Berlin Type',
              fontWeight: FontWeight.w700,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Row(
                  children: [
                    Radio<Gender>(
                      value: Gender.male,
                      groupValue: gender,
                      onChanged: (Gender? value) {
                        setState(() {
                          gender = value;
                        });
                        widget.onChanged(value!);
                      },
                    ),
                    Text(
                      "Herr",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ]),
              SizedBox(width:20.0),
              Row(
                  children: [
                    Radio<Gender>(
                      value: Gender.female,
                      groupValue: gender,
                      onChanged: (Gender? value) {
                        setState(() {
                          gender = value;
                        });
                        widget.onChanged(value!);
                      },
                    ),
                    Text(
                      "Frau",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ]),
              SizedBox(width:20.0),
              Row(
                  children: [
                    Radio<Gender>(
                      value: Gender.diverse,
                      groupValue: gender,
                      onChanged: (Gender? value) {
                        setState(() {
                          gender = value;
                        });
                        widget.onChanged(value!);
                      },
                    ),
                    Text(
                      "Divers",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontFamily: 'Berlin Type',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ]),

            ],
          ),

        ],
      ),
    );
  }
}