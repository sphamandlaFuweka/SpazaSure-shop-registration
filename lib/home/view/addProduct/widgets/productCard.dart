
import 'package:spazasure/home/controller/addProductNotifier.dart';
import 'package:spazasure/models/product.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:routemaster/routemaster.dart';



class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.e});
  final ProductModel e;

  void navigateToMealEdit(BuildContext context) {
    Routemaster.of(context).push('/edit-product/${e.productID}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        final writer = ref.read(addProductProvider);
        writer.initial = e;
        navigateToMealEdit(context);
      },
      child: Row(children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            height: 100.0,
            width: 100.0,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.0),
              image: DecorationImage(
                image: NetworkImage(
                  e.productImage,
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.productName,
                style: const TextStyle(
                    fontSize: 17.5, fontWeight: FontWeight.w700)),
            const SizedBox(
              height: 2,
            ),
            Text(e.productSize,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w400)),
            const SizedBox(
              height: 2,
            ),
            Text(e.productPrice,
                style: const TextStyle(
                    fontSize: 16,
                    color: Color.fromARGB(255, 0, 0, 0),
                    fontWeight: FontWeight.w500)),
          ]),
        ),
      ]),
    );
  }
}