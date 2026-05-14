import 'package:flutter_test/flutter_test.dart';
import 'package:ocr/parser/document_parser.dart'; // Tamari logic file no path

void main() {
  final parser = ParserLogic();

  group('Technical Assignment Unit Tests', () {

    // 1. Luhn Algorithm Test
    test('Luhn Validation Test', () {
      expect(parser.isValidCard("4532012345678910"), true); // Valid Card
      expect(parser.isValidCard("4532012345678912"), false); // Invalid Card
    });

    // 2. Card Parser Test
    test('Card Parser Extraction Test', () {
      String rawText = "Card Number: 1234 5678 1234 5670\nExpiry: 12/25\nName: PARTH DATTANI";
      var result = parser.parseCard(rawText);

      expect(result.cardNumber, "1234567812345670");
      expect(result.expiryDate, "12/25");
    });

    // 3. Passbook Parser Test
    test('Passbook Parser Extraction Test', () {
      String rawText = "Axis Bank\nA/c No: 1258978945622156\nIFSC: UTIB0000256\nHolder: HIRON ALI MOLLA";
      var result = parser.parsePassbook(rawText);

      expect(result.accountNumber, "1258978945622156");
      expect(result.ifscCode, "UTIB0000256");
    });
  });
}