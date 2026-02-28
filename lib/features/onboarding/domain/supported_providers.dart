import '../../accounts/domain/account.dart';

/// A supported bank or mobile money provider.
/// Add new entries here as you add new SMS parsers.
class SupportedProvider {
  const SupportedProvider({
    required this.name,
    required this.smsSenderId,
    required this.accountType,
    required this.numberLabel,
    required this.numberHint,
  });

  final String name;

  /// Comma-separated SMS sender IDs that map to this provider
  final String smsSenderId;

  final AccountType accountType;

  /// Label shown on the account number field e.g. "Account Number"
  final String numberLabel;

  /// Hint text for the input field
  final String numberHint;
}

/// Master list of all supported providers.
/// SMS parser registry uses the smsSenderId to route incoming messages.
const List<SupportedProvider> kSupportedProviders = [
  SupportedProvider(
    name: 'National Bank of Malawi',
    smsSenderId: '626626',
    accountType: AccountType.bank,
    numberLabel: 'Account Number',
    numberHint: 'e.g. 1007135544',
  ),
  SupportedProvider(
    name: 'Standard Bank',
    smsSenderId: 'STANBIC,STDBANK',
    accountType: AccountType.bank,
    numberLabel: 'Account Number',
    numberHint: 'e.g. 9100012345',
  ),
  SupportedProvider(
    name: 'FNB Malawi',
    smsSenderId: 'FNBMW,FNB',
    accountType: AccountType.bank,
    numberLabel: 'Account Number',
    numberHint: 'e.g. 10001234567',
  ),
  SupportedProvider(
    name: 'Airtel Money',
    smsSenderId: 'AIRTEL,AIRTELMW',
    accountType: AccountType.mobileMoney,
    numberLabel: 'Phone Number',
    numberHint: 'e.g. 0991234567',
  ),
  SupportedProvider(
    name: 'TNM Mpamba',
    smsSenderId: 'MPAMBA,TNM',
    accountType: AccountType.mobileMoney,
    numberLabel: 'Phone Number',
    numberHint: 'e.g. 0881234567',
  ),
];