import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:equatable/equatable.dart';

class CoinTransaction extends Equatable {
  final int amount;
  final String type;
  final String description;
  final DateTime timestamp;

  const CoinTransaction({
    required this.amount,
    required this.type,
    required this.description,
    required this.timestamp,
  });

  @override
  List<Object> get props => [amount, type, description, timestamp];

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'type': type,
    'description': description,
    'timestamp': timestamp.millisecondsSinceEpoch,
  };

  factory CoinTransaction.fromJson(Map<String, dynamic> json) {
    return CoinTransaction(
      amount: json['amount'] as int,
      type: json['type'] as String,
      description: json['description'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
    );
  }
}

class CoinsState extends Equatable {
  final int totalCoins;
  final List<CoinTransaction> transactions;

  const CoinsState({required this.totalCoins, this.transactions = const []});

  @override
  List<Object> get props => [totalCoins, transactions];

  Map<String, dynamic> toJson() => {
    'totalCoins': totalCoins,
    'transactions': transactions.map((t) => t.toJson()).toList(),
  };

  factory CoinsState.fromJson(Map<String, dynamic> json) {
    final transactionsList = json['transactions'] as List<dynamic>? ?? [];
    final transactions =
        transactionsList
            .map((t) => CoinTransaction.fromJson(t as Map<String, dynamic>))
            .toList();

    return CoinsState(
      totalCoins: json['totalCoins'] as int? ?? 0,
      transactions: transactions,
    );
  }

  CoinsState copyWith({int? totalCoins, List<CoinTransaction>? transactions}) {
    return CoinsState(
      totalCoins: totalCoins ?? this.totalCoins,
      transactions: transactions ?? this.transactions,
    );
  }
}

class CoinsCubit extends HydratedCubit<CoinsState> {
  CoinsCubit() : super(const CoinsState(totalCoins: 0));

  void addCoins(int amount, {String? source}) {
    if (amount <= 0) return;

    final newTotal = state.totalCoins + amount;
    final transaction = CoinTransaction(
      amount: amount,
      type: 'earned',
      description: source ?? 'Coins purchased',
      timestamp: DateTime.now(),
    );

    final newTransactions = [transaction, ...state.transactions];

    emit(state.copyWith(totalCoins: newTotal, transactions: newTransactions));
  }

  void spendCoins(int amount, {String? description}) {
    if (amount <= 0 || amount > state.totalCoins) return;

    final newTotal = state.totalCoins - amount;
    final transaction = CoinTransaction(
      amount: -amount,
      type: 'spent',
      description: description ?? 'Coins spent',
      timestamp: DateTime.now(),
    );

    final newTransactions = [transaction, ...state.transactions];

    emit(state.copyWith(totalCoins: newTotal, transactions: newTransactions));
  }

  @override
  CoinsState? fromJson(Map<String, dynamic> json) {
    try {
      return CoinsState.fromJson(json);
    } catch (e) {
      return const CoinsState(totalCoins: 0);
    }
  }

  @override
  Map<String, dynamic>? toJson(CoinsState state) {
    try {
      return state.toJson();
    } catch (e) {
      return null;
    }
  }
}
