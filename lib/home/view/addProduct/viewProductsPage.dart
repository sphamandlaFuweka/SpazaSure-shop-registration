import 'package:spazasure/home/controller/addProductNotifier.dart';
import 'package:spazasure/home/view/addProduct/widgets/productCard.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:routemaster/routemaster.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewProductsPage extends ConsumerStatefulWidget {
  const ViewProductsPage({super.key});

  @override
  ConsumerState<ViewProductsPage> createState() => _ViewProductsPageState();
}

class _ViewProductsPageState extends ConsumerState<ViewProductsPage> {
  @override
  Widget build(BuildContext context) {
    // navigate to add meal page
    void navigateToAddProduct(BuildContext context) {
      Routemaster.of(context).push("/add-product");
    }

    final userId = Supabase.instance.client.auth.currentUser?.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          navigateToAddProduct(context);
        },
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: userId == null
          ? const Center(child: Text("No products yet."))
          : ref.watch(getProductsProvider(userId)).when(
                data: (data) {
                  return ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      final e = data[index];
                      return ProductCard(e: e);
                    },
                  );
                },
                error: (error, stackTrace) => Center(
                  child: Text("Error: $error"),
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
    );
  }
}
