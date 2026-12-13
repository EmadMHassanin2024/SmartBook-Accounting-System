import 'package:flutter/material.dart';

class JournalEntryFormControllers {
  final TextEditingController refNo = TextEditingController();
  final TextEditingController description = TextEditingController();
  final TextEditingController debit = TextEditingController(text: '0.0');
  final TextEditingController credit = TextEditingController(text: '0.0');
  final TextEditingController lineDesc = TextEditingController();

  void resetLineInputs() {
    debit.text = '0.0';
    credit.text = '0.0';
    lineDesc.clear();
  }

  void resetHeaderInputs() {
    refNo.clear();
    description.clear();
  }

  void dispose() {
    refNo.dispose();
    description.dispose();
    debit.dispose();
    credit.dispose();
    lineDesc.dispose();
  }
}