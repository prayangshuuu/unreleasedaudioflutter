class CurrencyModel {
  final String code;
  final String baseCurrency;
  final double? exchangeRate;

  CurrencyModel({required this.code, required this.baseCurrency, this.exchangeRate});

  factory CurrencyModel.fromJson(Map<String, dynamic> json) => CurrencyModel(
        code: json['code']?.toString() ?? '',
        baseCurrency: json['base_currency']?.toString() ?? '',
        exchangeRate: json['exchange_rate'] is num
            ? (json['exchange_rate'] as num).toDouble()
            : double.tryParse(json['exchange_rate']?.toString() ?? ''),
      );
}
