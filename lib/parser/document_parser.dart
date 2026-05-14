import '../model/bank_details_model.dart';
import '../model/card_detail_model.dart';

class ParserLogic {

  CardDetails parseCard(String rawText) {
    RegExp cardRegex = RegExp(r'\b(?:\d[ -]*?){13,19}\b');
    String? foundNumber = cardRegex.firstMatch(rawText)?.group(0)?.replaceAll(RegExp(r'\s+|-'), '');

    bool isValid = (foundNumber != null) ? isValidCard(foundNumber) : false;

    // Expiry Date extract karo (Formats: 12/25, 12-25, 1225) [cite: 41]
    RegExp expiryRegex = RegExp(r'\b(0[1-9]|1[0-2])[\/|-](2[4-9]|[3-9][0-9])\b');
    String? expiry = expiryRegex.firstMatch(rawText)?.group(0);

    return CardDetails(
      cardNumber: isValid ? foundNumber! : "Invalid Card",
      expiryDate: expiry ?? "Not Found",
    );
  }

  // 2. Luhn Algorithm
  bool isValidCard(String cardNumber) {
    int sum = 0;
    bool shouldDouble = false;

    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int digit = int.parse(cardNumber[i]);

      if (shouldDouble) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }

      sum += digit;
      shouldDouble = !shouldDouble;
    }
    return (sum % 10 == 0); // Valid if sum is multiple of 10
  }

  // 3. Passbook Parse
  BankDetails parsePassbook(String rawText) {
    String cleanText = rawText.toUpperCase();

    RegExp accRegex = RegExp(r'\d{9,18}');
    Iterable<RegExpMatch> matches = accRegex.allMatches(cleanText.replaceAll('O', '0'));
    String accNum = "Not Found";

    if (matches.isNotEmpty) {
      accNum = matches.map((m) => m.group(0)!).reduce((a, b) => a.length > b.length ? a : b);
    }

    // IFSC Code Pattern: 4 Alpha + 0 + 6 Alpha/Num)
    RegExp ifscRegex = RegExp(r'[A-Z]{4}0[A-Z0-9]{6}');
    String ifsc = ifscRegex.firstMatch(cleanText)?.group(0) ?? "Not Found";

    if (ifsc == "Not Found") {
      RegExp fuzzyIfsc = RegExp(r'[A-Z0-1]{4}[0O][A-Z0-9]{6}');
      var match = fuzzyIfsc.firstMatch(cleanText);
      if (match != null) {
        ifsc = match.group(0)!.replaceAll('O', '0').replaceAll('1', 'I');
      }
    }

    String name = "Not Found";
    List<String> lines = cleanText.split('\n');
    for (var line in lines) {
      if (line.contains("NAME") || line.contains("HOLDER")) {
        name = line.replaceAll(RegExp(r'NAME|HOLDER|ACCOUNT|:|CUSTOMER'), '').trim();
        break;
      }
    }

    return BankDetails(
      holderName: name,
      accountNumber: accNum,
      ifscCode: ifsc,
    );
  }
}
