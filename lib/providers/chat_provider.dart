import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finguard/providers/transaction_provider.dart';
import 'package:finguard/services/ai_service.dart';

final aiServiceProvider = Provider<AiService>((ref) => AiService());

class ChatNotifier extends StateNotifier<AsyncValue<List<String>>> {
  ChatNotifier(this.ref) : super(const AsyncData([]));

  final Ref ref;

  Future<void> send(String prompt) async {
    final current = state.valueOrNull ?? [];
    state = AsyncData([...current, 'You: $prompt']);

    final transactions = ref.read(transactionsProvider).valueOrNull ?? [];
    final response = await ref.read(aiServiceProvider).askAssistant(prompt: prompt, transactions: transactions);
    state = AsyncData([...(state.valueOrNull ?? []), 'FinGuard AI: $response']);
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, AsyncValue<List<String>>>((ref) {
  return ChatNotifier(ref);
});
