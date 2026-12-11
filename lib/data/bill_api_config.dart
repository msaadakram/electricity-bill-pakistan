/// Build-config values the original Android app compiled into `BuildConfig`.
///
/// The bill inquiry base URL was stored encrypted in the original app and
/// is decrypted at runtime with [BillCrypto].
///
/// NOTE: the original app also shipped encrypted WAPDA/water/internet
/// company-list payloads. Those were removed here: production code never
/// decrypted them (the lists in `company_data.dart` are the single source
/// of truth), so keeping three more ciphertext blobs only created drift
/// risk and a false sense of secrecy around a hardcoded passphrase.
abstract final class BillApiConfig {
  static const _checkUrl =
      'eSDeio4uFnNuq3zZrDmYtQ==:y2ZSg+/SRtcoqNhrQ/vQjY8YaXpBCt83bOPfaYvab80IAeIEK+pouWi9Rj3ee4V46'
      'IA8B8O6Tz5jZCBCnMO5Jg==';
  static const _encryptionKey = 'UyrstckBnm#lzx&Apw*897';

  /// Encrypted payload holding the base URL of the bill inquiry service.
  static const billInquiryBaseUrlPayload = _checkUrl;

  /// Passphrase used for the PBKDF2 key derivation.
  static const encryptionPassphrase = _encryptionKey;

  /// Path appended to the decrypted base URL of the bill inquiry service.
  static const inquiryEndpoint = 'BillInquiry';

  /// Request body keys expected by the bill inquiry service.
  static const companyCodeField = 'CompanyCode';
  static const dealerCodeField = 'DealerCode';

  /// Value sent for the `X-Requested-With` header.
  static const requestedWith = 'XMLHttpRequest';
}
