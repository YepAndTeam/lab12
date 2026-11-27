import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Product extends Equatable {
  final String id, name;
  final int price; // Whole tenge
  const Product(this.id, this.name, this.price);
  @override
  List<Object> get props => [id, name, price];
}

const products = [
  Product('notebook', 'Grid notebook', 850),
  Product('pen', 'Gel pen', 350),
  Product('tote', 'Canvas tote', 3200),
  Product('bottle', 'Water bottle', 4500),
];

sealed class CartEvent {
  const CartEvent();
}

final class AddProductEvent extends CartEvent {
  final Product product;
  const AddProductEvent(this.product);
}

final class RemoveProductEvent extends CartEvent {
  final String productId;
  const RemoveProductEvent(this.productId);
}

final class ClearCartEvent extends CartEvent {
  const ClearCartEvent();
}

class CartState extends Equatable {
  final List<Product> items;
  CartState(Iterable<Product> items) : items = List.unmodifiable(items);
  int get count => items.length;
  int get totalPrice => items.fold(0, (sum, p) => sum + p.price);
  @override
  List<Object> get props => [items];
}

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartState([])) {
    on<AddProductEvent>(
      (event, emit) => emit(CartState([...state.items, event.product])),
    );
    on<RemoveProductEvent>((event, emit) {
      final index = state.items.indexWhere((p) => p.id == event.productId);
      if (index < 0) return;
      final remaining = state.items.toList()..removeAt(index);
      emit(CartState(remaining));
    });
    on<ClearCartEvent>((event, emit) => emit(CartState([])));
  }
}
