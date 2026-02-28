import 'account.dart';

/// The presentation layer depends ONLY on this interface.
/// The data layer provides the concrete implementation.
/// Swap the implementation without touching a single widget.
abstract class IAccountsRepository {
  /// Live stream of all accounts, re-emits on any change
  Stream<List<Account>> watchAll();

  /// One-shot fetch of all accounts
  Future<List<Account>> getAll();

  /// Live stream of the currently active account (null if none set)
  Stream<Account?> watchActive();

  /// Add a new account
  Future<void> addAccount(Account account);

  /// Update an existing account's details
  Future<void> updateAccount(Account account);

  /// Delete an account — cascades to all its transactions
  Future<void> deleteAccount(String id);

  /// Switch the active account
  Future<void> setActiveAccount(String id);
}