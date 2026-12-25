import 'dart:async';

import 'package:quramy/models/check_record.dart';
import 'package:quramy/models/family_member.dart';
import 'package:quramy/models/product.dart';
import 'package:quramy/models/user_profile.dart';
import 'package:quramy/repositories/auth_repository.dart';
import 'package:quramy/repositories/family_repository.dart';
import 'package:quramy/repositories/history_repository.dart';
import 'package:quramy/repositories/product_repository.dart';
import 'package:quramy/repositories/profile_repository.dart';
import 'package:quramy/services/food_api.dart';
import 'package:quramy/services/push_service.dart';
import 'package:quramy/utils/app_failure.dart';

/// Замена Firestore в памяти: хранит значение и рассылает изменения.
class Memory<T> {
  Memory(this.value);

  T value;
  final _changes = StreamController<T>.broadcast();

  void set(T next) => _changes.add(value = next);

  Stream<T> watch() async* {
    yield value;
    yield* _changes.stream;
  }
}

class FakeAuth implements AuthRepository {
  final email = Memory<String?>(null);
  final accounts = <String, String>{};

  @override
  Stream<String?> get emailChanges => email.watch();

  @override
  Future<void> register(String email, String password) async {
    if (accounts.containsKey(email)) throw AppFailure.emailInUse;
    accounts[email] = password;
    this.email.set(email);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (accounts[email] != password) throw AppFailure.invalidCredentials;
    this.email.set(email);
  }

  @override
  Future<void> signOut() async => email.set(null);
}

class FakeProfile implements ProfileRepository {
  final data = Memory(const UserProfile());

  @override
  Stream<UserProfile> watch() => data.watch();

  @override
  Future<void> save(UserProfile profile) async => data.set(profile);
}

class FakeFamily implements FamilyRepository {
  FakeFamily([List<FamilyMember> initial = const []]) : data = Memory(initial);

  final Memory<List<FamilyMember>> data;
  AppFailure? failure;
  var _next = 0;

  @override
  Stream<List<FamilyMember>> watch() => data.watch();

  @override
  Future<List<FamilyMember>> getAll() async {
    if (failure != null) throw failure!;
    return data.value;
  }

  @override
  Future<void> save(FamilyMember m) async {
    if (failure != null) throw failure!;
    final saved = FamilyMember(
      id: m.id.isEmpty ? 'new${_next++}' : m.id,
      name: m.name,
      emoji: m.emoji,
      allergens: m.allergens,
      limits: m.limits,
      note: m.note,
    );
    data.set([
      for (final x in data.value)
        if (x.id != saved.id) x,
      saved,
    ]);
  }

  @override
  Future<void> delete(String id) async => data.set([
        for (final x in data.value)
          if (x.id != id) x,
      ]);
}

class FakeHistory implements HistoryRepository {
  FakeHistory([List<CheckRecord> initial = const []]) : data = Memory(initial);

  final Memory<List<CheckRecord>> data;
  AppFailure? failure;

  @override
  Stream<List<CheckRecord>> watch() => data.watch();

  @override
  Future<void> add(CheckRecord r) async {
    if (failure != null) throw failure!;
    data.set([
      CheckRecord(
        id: 'new${data.value.length}',
        barcode: r.barcode,
        productName: r.productName,
        level: r.level,
        checkedAt: r.checkedAt,
      ),
      ...data.value,
    ]);
  }

  @override
  Future<void> delete(String id) async => data.set([
        for (final x in data.value)
          if (x.id != id) x,
      ]);
}

/// Либо отвечает заготовленным, либо (с [api]) ходит в настоящий сервер.
class FakeProducts implements ProductRepository {
  FakeProducts({this.items = const {}, this.api});

  final Map<String, Product> items;
  final FoodApi? api;
  final own = <String, Product>{};
  AppFailure? failure;

  @override
  Future<Product?> find(String barcode) => guard(() async {
        if (failure != null) throw failure!;
        final known = own[barcode] ?? items[barcode];
        if (known != null || api == null) return known;
        return (await api!.getProduct(barcode)).product?.toProduct(barcode);
      });

  @override
  Future<void> saveOwn(Product product) async => own[product.barcode] = product;
}

class FakePush implements PushService {
  final foreground = StreamController<PushMessage>.broadcast();
  final opened = StreamController<PushMessage>.broadcast();
  bool started = false;

  @override
  Stream<PushMessage> get onForeground => foreground.stream;

  @override
  Stream<PushMessage> get onOpened => opened.stream;

  @override
  Future<PushMessage?> initialMessage() async => null;

  @override
  Future<void> start() async => started = true;

  @override
  Future<void> stop() async => started = false;
}
