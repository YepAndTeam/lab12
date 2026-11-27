import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth.dart';
import 'cart.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AuthCubit()),
      BlocProvider(create: (_) => CartBloc()),
    ],
    child: MaterialApp(
      title: 'Campus Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xff285c48)),
      home: const LoginScreen(),
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(), password = TextEditingController();
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() => context.read<AuthCubit>().login(email.text, password.text);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Campus Store')),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state is AuthError) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: Colors.red.shade800,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                } else if (state is AuthSuccess) {
                  ScaffoldMessenger.of(context).clearSnackBars();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const CatalogScreen(),
                    ),
                  );
                }
              },
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Student sign in',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  TextField(
                    controller: password,
                    obscureText: true,
                    onSubmitted: (_) => submit(),
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  const SizedBox(height: 24),
                  if (state is AuthLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    FilledButton(
                      onPressed: submit,
                      child: const Text('Sign in'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Catalog'),
      actions: [
        BlocBuilder<CartBloc, CartState>(
          builder: (context, state) => IconButton(
            tooltip: 'Open cart',
            icon: Badge(
              label: Text('${state.count}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const CartScreen())),
          ),
        ),
      ],
    ),
    body: ListView(
      children: [
        for (final p in products)
          ListTile(
            title: Text(p.name),
            subtitle: Text('${p.price} ₸'),
            trailing: OutlinedButton(
              onPressed: () => context.read<CartBloc>().add(AddProductEvent(p)),
              child: const Text('Add'),
            ),
          ),
      ],
    ),
  );
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<CartBloc, CartState>(
    builder: (context, state) => Scaffold(
      appBar: AppBar(title: Text('Cart (${state.count})')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: state.items.isEmpty
                  ? const Center(child: Text('Your cart is empty'))
                  : ListView.builder(
                      itemCount: state.count,
                      itemBuilder: (context, i) {
                        final p = state.items[i];
                        return ListTile(
                          title: Text(p.name),
                          subtitle: Text('${p.price} ₸'),
                          trailing: IconButton(
                            tooltip: 'Remove ${p.name}',
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () => context.read<CartBloc>().add(
                              RemoveProductEvent(p.id),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            ListTile(
              title: const Text('Total'),
              subtitle: Text('${state.totalPrice} ₸'),
              trailing: TextButton(
                onPressed: state.count == 0
                    ? null
                    : () =>
                          context.read<CartBloc>().add(const ClearCartEvent()),
                child: const Text('Clear All'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
