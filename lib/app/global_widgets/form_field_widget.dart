import 'package:flutter/material.dart';

import '../util/exports.dart';

class FormFieldWidget extends StatefulWidget {
  final String? text;
  final bool? isPassword;
  final bool? isVisiblePass;
  final void Function()? tapViewPass;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final bool? isError;
  final TextInputType? keyboardType;
  final bool? isGrey;
  final int? maxLength;
  final bool? readOnly;
  final int? minLines;
  final int? maxLines;
  final bool? isFormatter;
  final void Function(String)? onSubmitted;

  const FormFieldWidget({
    super.key,
    this.text,
    this.isPassword,
    this.tapViewPass,
    this.isVisiblePass,
    this.onChanged,
    this.controller,
    this.focusNode,
    this.validator,
    this.isError,
    this.keyboardType,
    this.isGrey,
    this.maxLength,
    this.readOnly,
    this.minLines,
    this.maxLines,
    this.isFormatter,
    this.onSubmitted,
  });

  @override
  State<FormFieldWidget> createState() => _FormFieldWidgetState();
}

class _FormFieldWidgetState extends State<FormFieldWidget> {
  @override
  Widget build(BuildContext context) {
    return (widget.isPassword ?? false)
        ? TextFormField(
          style: MyStyles.instance.redE11429_18W500,
          onChanged: widget.onChanged,
          controller: widget.controller,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          cursorErrorColor: MyColors.instance.white,
          obscureText: (widget.isVisiblePass ?? false) ? true : false,
          obscuringCharacter: '*',
          textAlign: TextAlign.start,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          cursorColor: MyColors.instance.redE11429,
          focusNode: widget.focusNode,
          keyboardType: widget.keyboardType,
          onFieldSubmitted: widget.onSubmitted,
          decoration: InputDecoration(
            contentPadding: MyMargins.instance.marginHorizontal20Vertical15,
            suffixIcon: GestureDetector(
              onTap: widget.tapViewPass,
              child:
                  (widget.isVisiblePass!)
                      ? Icon(
                        Icons.visibility_off,
                        color: MyColors.instance.redE11429,
                        size: 21,
                      )
                      : Icon(
                        Icons.visibility,
                        color: MyColors.instance.redE11429,
                        size: 21,
                      ),
            ),
            filled: true,
            isDense: true,
            fillColor: MyColors.instance.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(
                color: MyColors.instance.redE11429,
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(
                color: MyColors.instance.redE11429,
                width: 1.0,
              ),
            ),
            focusColor: MyColors.instance.white,
            hintText: widget.text ?? "",
            hintStyle: MyStyles.instance.redE11429_18W500,
            errorStyle: MyStyles.instance.redE11429_18W500,
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(
                color: MyColors.instance.redE11429,
                width: 1.0,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(
                color: MyColors.instance.redE11429,
                width: 1.0,
              ),
            ),
          ),
        )
        : TextFormField(
          style: MyStyles.instance.redE11429_18W500,
          onChanged: widget.onChanged,
          controller: widget.controller,
          readOnly: widget.readOnly ?? false,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          cursorErrorColor: MyColors.instance.white,
          textAlign: TextAlign.start,
          autocorrect: false,
          keyboardType: widget.keyboardType,
          minLines: widget.minLines,
          maxLines: widget.maxLines ?? 1,
          maxLength: widget.maxLength ?? 999999,
          cursorColor: MyColors.instance.redE11429,
          focusNode: widget.focusNode,
          onFieldSubmitted: widget.onSubmitted,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            counterText: "",
            contentPadding: MyMargins.instance.marginHorizontal20Vertical15,
            filled: true,
            isDense: true,
            fillColor:
                (widget.readOnly ?? false)
                    ? MyColors.instance.greyD9D9D9
                    : MyColors.instance.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(
                color: MyColors.instance.redE11429,
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(
                color: MyColors.instance.redE11429,
                width: 1.0,
              ),
            ),
            focusColor: MyColors.instance.redE11429,
            hintText: widget.text ?? "",
            hintStyle: MyStyles.instance.redE11429_18W500,
            errorStyle: MyStyles.instance.redE11429_18W500,
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(
                color: MyColors.instance.redE11429,
                width: 1.0,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(
                color: MyColors.instance.redE11429,
                width: 1.0,
              ),
            ),
          ),
        );
  }
}
