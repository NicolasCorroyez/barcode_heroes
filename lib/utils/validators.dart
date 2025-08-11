import 'constants.dart';

class GameValidators {
  static bool isValidBarcode(String barcode) {
    return barcode.trim().isNotEmpty;
  }

  static bool isBarcodeAlreadyScanned(
    String barcode,
    Set<String> scannedBarcodes,
  ) {
    return scannedBarcodes.contains(barcode);
  }

  static bool canCharacterPerformAction(
    int currentActionPoints,
    int actionCost,
  ) {
    return currentActionPoints >= actionCost;
  }

  static bool isQTESuccessful(double timing) {
    return timing >= GameConstants.qteSuccessZoneStart &&
        timing <= GameConstants.qteSuccessZoneEnd;
  }
}
