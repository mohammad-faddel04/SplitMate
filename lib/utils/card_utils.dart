class CardUtils {
  static String formatCardNumber(String input) {
    input = input.replaceAll(" ", "");
    StringBuffer buffer = StringBuffer();

    for (int i = 0; i < input.length; i++) {
      buffer.write(input[i]);
      if ((i + 1) % 4 == 0 && i + 1 != input.length) {
        buffer.write(" ");
      }
    }
    return buffer.toString();
  }

  static bool isCardValid(String number) {
    return number.replaceAll(" ", "").length == 16;
  }

  static String formatExpiryDate(String input) {
    input = input.replaceAll("/", "");
    if (input.length > 2) {
      return "${input.substring(0, 2)}/${input.substring(2)}";
    }
    return input;
  }

  static bool isExpiryValid(String expiry) {
    if (expiry.length != 5) return false;

    final parts = expiry.split("/");
    int month = int.tryParse(parts[0]) ?? 0;
    int year = int.tryParse(parts[1]) ?? -1;

    return month >= 1 && month <= 12 && year >= 0;
  }
}
