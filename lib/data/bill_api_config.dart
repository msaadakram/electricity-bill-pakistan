/// Build-config values the original Android app compiled into `BuildConfig`.
///
/// The company lists and the bill inquiry base URL were stored encrypted so that
/// they could be pushed out with new builds while keeping the same opaque
/// payloads. They are decrypted at runtime with [BillCrypto].
abstract final class BillApiConfig {
  static const _checkUrl =
      'eSDeio4uFnNuq3zZrDmYtQ==:y2ZSg+/SRtcoqNhrQ/vQjY8YaXpBCt83bOPfaYvab80IAeIEK+pouWi9Rj3ee4V46'
      'IA8B8O6Tz5jZCBCnMO5Jg==';
  static const _wapdaCompanies =
      'cIL+i36dwkt3QQtayAglKA==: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'
      '2hNeFaqHTNqsVIFxqg+uvM+Z6X9MtK8miM=';
  static const _waterCompanies =
      'CWjJ4kGjPfLen/wBmNO6YQ==:t/FvE4QielmiAW+JTPmwI0Yu59stulzCSfiN7VO/5JKQCGEHOwAaE5NU5jF9caGsj'
      'Msuv0PUnHi5+N91nnOMfnsIcwsS8SDKl54ozup0iWodrjDBPGJfIehqaOY6quSGD+aOdvMqUpyGyla85f51CtM0Gpn'
      'igvqFcXYNZ1FRLAl0BSFkCeQWADdN5Oq8e4ZsHoU2pi5TnHAGzJLmx8qebtW22H5LZdEk58JmiUR/dKK610eOIKRWh'
      'MTR+dWuwRVZNsmOOo4ThabFDHBXcJbb1iu2MpDpDxSJKVWx95Ybc3EdZ3CDXH7WUlMDGPi0kuUYx/8kBLYYA2WdDel'
      'fKivjdaI9ERq2J2htAJIMtEzbuY0nRcEfegnoMB1Q7zndznSIb9FCWRVA3SRT5jXrs4/+3NIEX9R2DUtEOc+h603/f'
      'AY8AkDHwKa1gNYzAhl+HAc6JVnvVEXckEhBNtLbOMLOSfAi4hSLYqTrPdVekASErqQMwCMrwv+LJxEIocebqrqzd2i'
      'd4H8EqlmftcqsEMimz3K66IcrXv+LB/St4IfUl8iuMTpzUsprblmt9byE31T1vB2Kv3SYPPvbqhLXpWIm1yfEvqRTT'
      'fXoyHebmU01dHSDAM7iUxrWKVuTn55RJAKbMdV0FYPfqXC88lbb7Xx3V0ZWQ1np4RLO3CpJAPHxZRqAeCOK8n8xgog'
      'B27RvOP5BB3f7CNfgXx7/76Kl+L7UV6bvQGbiDlGiDXX96Gv23hRUFQKpom4k+pW73KG/5nFawzp7/bFTc7x+ny7ea'
      'Ln0oX3Eq6y4yR64SbWZ5tJ4sQM/XrW5ag45HaVrQ1OGSeGqOayD4dXuTJ0rnTXKzu7u3e1AnCiU31eyrQXe9eTy/Us'
      'UUmyJpmI0yVxNCev7kNWEkQ7PfPZcOqBLK8slr+AB5YJGf+Qhz88S53CYSqnG6hfC1HgnFI8BAUJEaPtZtA2FChthK'
      'Fw/mYct2WADjayKkZaSIt8tV6wp3hhCmUYMo6c9wBmlm2K6LYoSxFYsRkn9ZDqjoxb/K5PujEQK4f/DeOCMz4G1qZX'
      'OqPTMVcNArPugCrb0mV0HB0WWx05TpsMV6bwJyHzJQFOZ5zHRqGoSOUSNh4lzZzgws63BmDZoEqaGJyAMNxFHQRBpE'
      'mBwa218W3SMFfiSibb7gKTIcliHZ9Rhd1etdVW6+pDcwrEMNJcLAU8A9Qk90rVElmit0DR+it4NaI5BDeujgGfxsdU'
      '8kWKGSLYGq3YjxebmJHgeWVqg7kz4DpxGUZ9mBQkMdu3RA/QpquvUWrQdGFQiu9qNRUUtBxzjnsbLGOCGtVu+2NkmR'
      'LG4fLMBoitOh0UEkPh1/DYPKOFW+pmxQB9/7A340wXAULcDO8Ku5QX/s9g72dL7kXo6knYmj4Whbn0iSwCK';
  static const _internetCompanies =
      'R8D3Aph5UpK5m7qGan0+Jg==:tyy/CdqqM/2o7h7/MscRSBj6O4MuJkV+A+l7MY1ItFJvKGC6pbOZ574VO06rE/qGZ'
      '7UY7SP1iNCdh67duhHxQOkFMm5nO+uERJ1xMn+C9GmAzlkHzluAokuxAgrWTuzt2fPRxpmx26qGbwZ0HxFqo+R/H4/'
      'HuZ6YVVQVjdo17BU35MBwApFrp5nLUHN2myR06kAaUYuXoSMnbdZJVoUJySENFPSdKpuPMd1y+nzmnpbyazkUUprbY'
      '0O1Z9vnQBgLhL0562pKggA7tnbnC6i+EouuOn2ZcZmA+Eqqj0ecsGnkvtv7XmYr75yQiwLeFq23VKjMlOfCs3FQ/UQ'
      'J2ef254lW5rWIRD742qZ4a90XRD3d8Vesg41R8AVpaGClAH1CrbFoka0btvcA6PXbsFn9LrSmJRe6m5LaS9ip1mRJp'
      'lmSCPw7DkNdF0+LyQdwN4dAha8WyWZI9U4Og+1AmRGALUnyDqNmNgQEHSGvQmm04NlMRdT2s/q/QCYiE9T/8fCZGoD'
      'w19VVJm8r5f0a6Pp/YW6k4ythQIP8KXvFuNgOj+MHbT++qoCcLVStcVFDowXS';
  static const _encryptionKey = 'UyrstckBnm#lzx&Apw*897';

  /// Encrypted payload holding the base URL of the bill inquiry service.
  static const billInquiryBaseUrlPayload = _checkUrl;

  /// Encrypted payload holding the electricity companies payable from abroad.
  static const wapdaCompaniesPayload = _wapdaCompanies;

  /// Encrypted payload holding the water utility companies.
  static const waterCompaniesPayload = _waterCompanies;

  /// Encrypted payload holding the internet service companies.
  static const internetCompaniesPayload = _internetCompanies;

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
