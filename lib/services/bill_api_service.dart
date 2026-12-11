import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/bill_api_config.dart';
import '../models/bill_detail.dart';
import '../utils/bill_crypto.dart';

/// Outcome of a bill inquiry request.
sealed class BillInquiryResult {
  const BillInquiryResult();
}

class BillInquirySuccess extends BillInquiryResult {
  const BillInquirySuccess(this.bill);

  final BillDetail bill;
}

class BillInquiryFailure extends BillInquiryResult {
  const BillInquiryFailure(this.message);

  final String message;
}

/// Talks to the HBLPay bill inquiry service used by the original app.
///
/// The service is called with the company code and the consumer reference
/// number and answers with the bill details for that consumer.
abstract class BillFetcher {
  const BillFetcher();

  Future<BillInquiryResult> fetchBill({
    required String companyCode,
    required String referenceNumber,
  });
}

class BillApiService implements BillFetcher {
  const BillApiService({http.Client? httpClient}) : _client = httpClient;

  final http.Client? _client;

  /// Base URL of the inquiry service plus the endpoint name.
  ///
  /// The payload shipped in the app is encrypted, so it is decrypted on first
  /// use and cached afterwards.
  static Uri? _billInquiryUri;

  static Uri? get billInquiryUri {
    if (_billInquiryUri != null) {
      return _billInquiryUri;
    }

    final baseUrl = BillCrypto.decrypt(
      BillApiConfig.billInquiryBaseUrlPayload,
      BillApiConfig.encryptionPassphrase,
    );
    if (baseUrl == null || baseUrl.isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(
      '${baseUrl.trim()}${BillApiConfig.inquiryEndpoint}'.replaceAll(
        RegExp(r'\s+'),
        '',
      ),
    );
    _billInquiryUri = uri;
    return uri;
  }

  @override
  Future<BillInquiryResult> fetchBill({
    required String companyCode,
    required String referenceNumber,
  }) async {
    final uri = billInquiryUri;
    if (uri == null) {
      return const BillInquiryFailure(_endpointUnavailableMessage);
    }

    try {
      final client = _client ?? http.Client();
      try {
        final response = await client
            .post(
              uri,
              headers: const {
                'Content-Type': 'application/x-www-form-urlencoded',
                'X-Requested-With': BillApiConfig.requestedWith,
              },
              body: Uri(
                queryParameters: {
                  BillApiConfig.companyCodeField: companyCode,
                  BillApiConfig.dealerCodeField: referenceNumber,
                },
              ).query,
            )
            .timeout(const Duration(seconds: 15));

        if (response.statusCode != 200) {
          return const BillInquiryFailure(_failedToLoadMessage);
        }

        return _parseResponse(response.body);
      } finally {
        if (_client == null) {
          client.close();
        }
      }
    } on Object {
      return const BillInquiryFailure(_failedToLoadMessage);
    }
  }

  BillInquiryResult _parseResponse(String body) {
    final Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(body) as Map<String, dynamic>;
    } on FormatException {
      return const BillInquiryFailure(_failedToLoadMessage);
    }

    // The service normally returns the code as a string, but some deployments
    // answer with a JSON number. Accept both so a successful bill is not
    // reported as malformed.
    final rawResponseCode = decoded['ResponseCode'];
    final responseCode = switch (rawResponseCode) {
      String value => value.trim(),
      num value => value == 0 ? '0' : value.toString(),
      _ => '',
    };
    if (responseCode.isEmpty) {
      return const BillInquiryFailure(_failedToLoadMessage);
    }
    if (responseCode != '0') {
      final description = decoded['ResponseDescription'];
      return BillInquiryFailure(
        description is String && description.isNotEmpty
            ? description
            : _failedToLoadMessage,
      );
    }

    final bills = decoded['Bills'];
    final billInfo = bills is Map<String, dynamic> ? bills['BillInfo'] : null;
    if (billInfo is! Map<String, dynamic>) {
      return const BillInquiryFailure(_failedToLoadMessage);
    }

    return BillInquirySuccess(BillDetail.fromBillInfo(billInfo));
  }

  static const _failedToLoadMessage = 'Failed to load bill';
  static const _endpointUnavailableMessage =
      'The bill service is unavailable right now. Please try again later.';
}
