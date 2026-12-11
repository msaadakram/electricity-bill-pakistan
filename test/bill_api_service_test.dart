import 'dart:convert';

import 'package:billchecker/data/bill_api_config.dart';
import 'package:billchecker/models/bill_detail.dart';
import 'package:billchecker/services/bill_api_service.dart';
import 'package:billchecker/utils/bill_crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('BillApiService.billInquiryUri', () {
    test('is built from the decrypted base url and the endpoint', () {
      final uri = BillApiService.billInquiryUri;

      expect(uri, isNotNull);
      expect(
        uri.toString(),
        'https://www.hblpay.com/HBLPay/Payment/BillInquiry',
      );
    });

    test('decrypts the encoded base url payload', () {
      expect(
        BillCrypto.decrypt(
          BillApiConfig.billInquiryBaseUrlPayload,
          BillApiConfig.encryptionPassphrase,
        ),
        'https://www.hblpay.com/HBLPay/Payment/ ',
      );
      expect(
        BillCrypto.decrypt(
          BillApiConfig.billInquiryBaseUrlPayload,
          'wrong passphrase',
        ),
        isNull,
      );
    });
  });

  group('BillApiService.fetchBill', () {
    const companyCode = 'KESC0001';
    const referenceNumber = '1234567890';

    Future<BillInquiryResult> fetchWith(
      http.Client client, {
      String code = companyCode,
      String reference = referenceNumber,
    }) {
      return BillApiService(httpClient: client)
          .fetchBill(companyCode: code, referenceNumber: reference);
    }

    test(
      'posts the company and reference codes and returns the bill',
      () async {
        late http.Request captured;
        final result = await fetchWith(
          MockClient((request) async {
            captured = request;
            return http.Response(
              jsonEncode(<String, dynamic>{
                'ResponseCode': '0',
                'Bills': <String, dynamic>{
                  'BillInfo': <String, dynamic>{
                    'CompanyName': 'K-Electric',
                    'ConsumerNo': referenceNumber,
                    'ConsumerName':
                        'Consumer Name|Aisha Khan;Bill Status|UNPAID',
                    'BillStatus': 'UNPAID',
                    'BillingMonth': 'Feb 2026',
                    'DueDate': '25-03-2026',
                    'PayableAmount': '2450',
                  },
                },
              }),
              200,
            );
          }),
        );

        expect(captured.method, 'POST');
        expect(
          captured.url.toString(),
          'https://www.hblpay.com/HBLPay/Payment/BillInquiry',
        );
        expect(captured.headers['X-Requested-With'], 'XMLHttpRequest');
        expect(captured.body, 'CompanyCode=KESC0001&DealerCode=1234567890');

        expect(result, isA<BillInquirySuccess>());
        final bill = (result as BillInquirySuccess).bill;
        expect(bill.company, 'K-Electric');
        expect(bill.consumerName, 'Aisha Khan');
        expect(bill.totalPayable, '2450');
      },
    );

    test('accepts a numeric zero response code', () async {
      final result = await fetchWith(
        MockClient(
          (request) async => http.Response(
            jsonEncode(<String, dynamic>{
              'ResponseCode': 0,
              'Bills': <String, dynamic>{
                'BillInfo': <String, dynamic>{'CompanyName': 'K-Electric'},
              },
            }),
            200,
          ),
        ),
      );

      expect(result, isA<BillInquirySuccess>());
      expect((result as BillInquirySuccess).bill.company, 'K-Electric');
    });

    test('still reports a numeric failure response code', () async {
      final result = await fetchWith(
        MockClient(
          (request) async => http.Response(
            jsonEncode(<String, dynamic>{
              'ResponseCode': 10,
              'ResponseDescription': 'Invalid reference number',
            }),
            200,
          ),
        ),
      );

      expect(result, isA<BillInquiryFailure>());
      expect(
        (result as BillInquiryFailure).message,
        'Invalid reference number',
      );
    });

    test('url encodes the request values', () async {
      late String body;
      final result = await fetchWith(
        MockClient((request) async {
          body = request.body;
          return http.Response('{}', 200);
        }),
        code: 'Company Code&',
        reference: '1234 5678',
      );

      expect(body, 'CompanyCode=Company+Code%26&DealerCode=1234+5678');
      expect(result, isA<BillInquiryFailure>());
    });

    test('reports the response description when the service fails', () async {
      final result = await fetchWith(
        MockClient(
          (request) async => http.Response(
            jsonEncode(<String, dynamic>{
              'ResponseCode': '10',
              'ResponseDescription': 'Invalid reference number',
            }),
            200,
          ),
        ),
      );

      expect(result, isA<BillInquiryFailure>());
      expect(
        (result as BillInquiryFailure).message,
        'Invalid reference number',
      );
    });

    test('reports a generic failure for malformed or empty answers', () async {
      Future<BillInquiryResult> fetchFor(String body) =>
          fetchWith(MockClient((request) async => http.Response(body, 200)));

      expect(await fetchFor('not json'), isA<BillInquiryFailure>());
      expect(
        await fetchFor(jsonEncode(<String, dynamic>{'ResponseCode': null})),
        isA<BillInquiryFailure>(),
      );
      expect(
        await fetchFor(jsonEncode(<String, dynamic>{'ResponseCode': '0'})),
        isA<BillInquiryFailure>(),
      );
    });

    test('reports a failure for non 200 answers', () async {
      final result = await fetchWith(
        MockClient((request) async => http.Response('nope', 500)),
      );

      expect(result, isA<BillInquiryFailure>());
      expect((result as BillInquiryFailure).message, 'Failed to load bill');
    });

    test('reports a failure when the request cannot be completed', () async {
      final result = await fetchWith(
        MockClient((request) async => throw http.ClientException('offline')),
      );

      expect(result, isA<BillInquiryFailure>());
      expect((result as BillInquiryFailure).message, 'Failed to load bill');
    });

    test('can be used as the default fetcher of the bill detail screen', () {
      expect(const BillApiService(), isA<BillFetcher>());
      expect(BillStatusKind.values, hasLength(4));
    });
  });
}
