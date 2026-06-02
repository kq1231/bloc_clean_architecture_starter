import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/injection_container.dart';
import '../../domain/entities/counter.dart';
import '../bloc/counter_cubit.dart';
import '../bloc/counter_state.dart';

/// The main counter page — demonstrates full Clean Architecture with BLoC.
///
/// Key pattern:
///   - `BlocBuilder` with `bloc:` parameter from get_it
///   - `sl<CounterCubit>()` for DI — never BlocProvider for creating cubits
///   - The cubit depends on use cases, not the repository directly
@RoutePage()
class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = sl<CounterCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Counter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: cubit.reset,
            tooltip: 'Reset',
          ),
        ],
      ),
      body: Center(
        child: BlocBuilder<CounterCubit, CounterState>(
          bloc: cubit,
          builder: (context, state) {
            return switch (state) {
              CounterInitial() => const Text('Press + to start'),
              CounterLoading() => const CircularProgressIndicator(),
              CounterLoaded(:final counter) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Current Count',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${counter.value}',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              CounterError(:final message) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: cubit.loadCounter,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
            };
          },
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'increment',
            onPressed: () {
              final state = cubit.state;
              final current = state is CounterLoaded ? state.counter : const Counter();
              cubit.increment(current);
            },
            tooltip: 'Increment',
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'decrement',
            onPressed: () {
              final state = cubit.state;
              final current = state is CounterLoaded ? state.counter : const Counter();
              cubit.decrement(current);
            },
            tooltip: 'Decrement',
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}