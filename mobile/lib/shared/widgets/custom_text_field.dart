import 'package:first/shared/constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  final Function(String)? onChanged;
  final InputDecoration? decoration;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? label;
  final bool showMark;
  final TextEditingController? controller;
  final Widget prefixWidget;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;

  const CustomTextField(
      {super.key,
      this.onChanged,
      this.controller,
      this.decoration,
      this.validator,
      this.label,
      this.showMark = false,
      this.obscureText = false,
      this.keyboardType = TextInputType.text,
      this.prefixWidget = const SizedBox.shrink(),
      this.autofillHints,
      this.inputFormatters,
      this.maxLength});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Text(
            label!,
            style: const TextStyle(
              color: Color(0xFF1B1E28),
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              height: 1.33,
              letterSpacing: 0.50,
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Container(
            height: 48,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F6F8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                prefixWidget,
                Flexible(
                  child: TextField(
                    maxLength: maxLength,
                    autofillHints: autofillHints,
                    inputFormatters: inputFormatters,
                    style: const TextStyle(
                      color: Color(0xFF1B1E28),
                      fontSize: 16,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.30,
                    ),
                    controller: controller,
                    keyboardType: keyboardType,
                    obscureText: obscureText,
                    obscuringCharacter: '*',
                    cursorColor: darkBlueColors,
                    decoration: decoration?.copyWith(
                      suffixIcon: showMark
                          ? const Icon(
                              Icons.check,
                              color: Color.fromRGBO(13, 110, 253, 1),
                            )
                          : null,
                      border: InputBorder.none,
                      hintStyle: const TextStyle(
                        color: Color(0xFF7C838D),
                        fontSize: 16,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
