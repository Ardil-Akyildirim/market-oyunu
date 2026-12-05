import 'package:material_ui/material_ui.dart';

// Ürün Türleri (Başlangıçta: Süt, Un, Yumurta -> Kademeli: Domates, Biber, Peynir...)
enum SimProductType {
  milk,      // Taze Süt (Başlangıçta Açık - Ahırdan)
  flour,     // Doğal Un (Başlangıçta Açık - Tarladan)
  egg,       // Köy Yumurtası (Başlangıçta Açık - Tavuk Çiftliğinden)
  tomato,    // Tarla Domatesi (Kademe 2 - Sonradan Açılır)
  pepper,    // Köy Biberi (Kademe 3 - Sonradan Açılır)
  cheese,    // Tulum Peyniri (Kademe 4 - Sonradan Açılır)
  apple,     // Amasya Elması (Kademe 5 - Sonradan Açılır)
  bread,     // Köy Ekmeği (Kademe 6 - Sonradan Açılır)
}

class SimProductDef {
  final SimProductType type;
  final String name;
  final String emoji;
  final Color primaryColor;
  final Color secondaryColor;
  final double orderCostPerItem;
  final double retailPrice;
  final int boxSize;

  const SimProductDef({
    required this.type,
    required this.name,
    required this.emoji,
    required this.primaryColor,
    required this.secondaryColor,
    required this.orderCostPerItem,
    required this.retailPrice,
    required this.boxSize,
  });

  /// Pixel icon token for UI strings, e.g. '{milk}' (see widgets/pixel_ui.dart).
  String get ico => '{${type.name}}';

  /// One short word for cramped UI (belt tiles, drag labels).
  String get short {
    switch (type) {
      case SimProductType.milk:
        return 'Milk';
      case SimProductType.flour:
        return 'Wheat';
      case SimProductType.egg:
        return 'Eggs';
      case SimProductType.tomato:
        return 'Tomato';
      case SimProductType.pepper:
        return 'Pepper';
      case SimProductType.cheese:
        return 'Cheese';
      case SimProductType.apple:
        return 'Apple';
      case SimProductType.bread:
        return 'Bread';
    }
  }

  double get boxCost => orderCostPerItem * boxSize;
  double get profitPerItem => retailPrice - orderCostPerItem;
}

final Map<SimProductType, SimProductDef> productCatalog = {
  SimProductType.milk: const SimProductDef(
    type: SimProductType.milk,
    name: 'Milk',
    emoji: '🥛',
    primaryColor: Color(0xFF0284C7),
    secondaryColor: Color(0xFFE0F2FE),
    orderCostPerItem: 10.0,
    retailPrice: 24.0,
    boxSize: 8,
  ),
  SimProductType.flour: const SimProductDef(
    type: SimProductType.flour,
    name: 'Wheat',
    emoji: '🌾',
    primaryColor: Color(0xFFD97706),
    secondaryColor: Color(0xFFFEF3C7),
    orderCostPerItem: 8.0,
    retailPrice: 20.0,
    boxSize: 10,
  ),
  SimProductType.egg: const SimProductDef(
    type: SimProductType.egg,
    name: 'Eggs',
    emoji: '🥚',
    primaryColor: Color(0xFFF59E0B),
    secondaryColor: Color(0xFFFEF3C7),
    orderCostPerItem: 4.0,
    retailPrice: 10.0,
    boxSize: 12,
  ),
  SimProductType.tomato: const SimProductDef(
    type: SimProductType.tomato,
    name: 'Tomato',
    emoji: '🍅',
    primaryColor: Color(0xFFEF4444),
    secondaryColor: Color(0xFFFEE2E2),
    orderCostPerItem: 12.0,
    retailPrice: 30.0,
    boxSize: 10,
  ),
  SimProductType.pepper: const SimProductDef(
    type: SimProductType.pepper,
    name: 'Pepper',
    emoji: '🌶️',
    primaryColor: Color(0xFF16A34A),
    secondaryColor: Color(0xFFDCFCE7),
    orderCostPerItem: 11.0,
    retailPrice: 28.0,
    boxSize: 10,
  ),
  SimProductType.cheese: const SimProductDef(
    type: SimProductType.cheese,
    name: 'Cheese',
    emoji: '🧀',
    primaryColor: Color(0xFFEAB308),
    secondaryColor: Color(0xFFFEF9C3),
    orderCostPerItem: 35.0,
    retailPrice: 80.0,
    boxSize: 6,
  ),
  SimProductType.apple: const SimProductDef(
    type: SimProductType.apple,
    name: 'Apple',
    emoji: '🍎',
    primaryColor: Color(0xFFDC2626),
    secondaryColor: Color(0xFFBBF7D0),
    orderCostPerItem: 14.0,
    retailPrice: 32.0,
    boxSize: 10,
  ),
  SimProductType.bread: const SimProductDef(
    type: SimProductType.bread,
    name: 'Bread',
    emoji: '🥖',
    primaryColor: Color(0xFFB45309),
    secondaryColor: Color(0xFFFED7AA),
    orderCostPerItem: 8.0,
    retailPrice: 18.0,
    boxSize: 8,
  ),
};

// Çiftlik Üretim Alanı Türleri (Arkada: Ahır, Tarla, Tavuk Çiftliği)
enum FarmZoneType {
  barn,   // İnek Ahırı (Süt Kovası ile içeri girip ineklerden süt sağılır)
  field,  // Bereketli Tarla (Tırpan ile içeri girip buğday/mahsul biçilir)
  coop,   // Tavuk Çiftliği (Yumurta Kovası ile içeri girip folluklardan yumurta toplanır)
}

// Çiftlik Ekipmanları (İnek Çiftliği için Süt Kovası, Un Tarlası için Çapa, Tavuk Çiftliği için Tavuk Kovası)
enum FarmToolType {
  milkBucket, // 🪣 Süt Kovası
  scythe,     // ⛏️ Çapa (Un Tarlası için)
  eggBucket,  // 🪣 Tavuk Kovası
}

extension FarmToolTypeExt on FarmToolType {
  String get name {
    switch (this) {
      case FarmToolType.milkBucket:
        return 'Milk Bucket';
      case FarmToolType.scythe:
        return 'Hoe';
      case FarmToolType.eggBucket:
        return 'Egg Bucket';
    }
  }

  String get ico {
    switch (this) {
      case FarmToolType.milkBucket:
        return '{milk_bucket}';
      case FarmToolType.scythe:
        return '{hoe}';
      case FarmToolType.eggBucket:
        return '{egg_bucket}';
    }
  }

  String get emoji {
    switch (this) {
      case FarmToolType.milkBucket:
        return '🪣';
      case FarmToolType.scythe:
        return '⛏️';
      case FarmToolType.eggBucket:
        return '🪣';
    }
  }

  String get actionVerb {
    switch (this) {
      case FarmToolType.milkBucket:
        return 'Milking with Milk Bucket';
      case FarmToolType.scythe:
        return 'Harvesting with Hoe';
      case FarmToolType.eggBucket:
        return 'Collecting Eggs with Egg Bucket';
    }
  }
}

// Çiftlik İçindeki Tekil Hasat / Sağım / Toplama Noktası (İnek, Buğday Öbeği, Folluk)
class FarmHarvestSpot {
  final String id;
  final int index;
  double x;
  double y;
  SimProductType productType;
  bool isReady;
  double regrowTimer;
  final double regrowDuration;
  double harvestProgress; // 0.0 -> 1.0 (tırpan sallarken / süt sağarken / yumurta toplarken)
  double justProducedTimer; // 1.0 -> 0.0 (yumurtlama / süt dolumu / başaklanma anı animasyonu)

  FarmHarvestSpot({
    required this.id,
    required this.index,
    required this.x,
    required this.y,
    required this.productType,
    this.isReady = true,
    this.regrowTimer = 0.0,
    this.regrowDuration = 6.5,
    this.harvestProgress = 0.0,
    this.justProducedTimer = 0.0,
  });
}

class FarmProducer {
  static const int maxFarmLevel = 4;

  final String id;
  final String name;
  final String emoji;
  final FarmZoneType zoneType;
  final Rect baseRect;
  final Rect baseSolidBuildingRect;
  Rect rect;
  Rect solidBuildingRect;
  double gateMinX;
  double gateMaxX;
  final double baseGateMinX;
  final double baseGateMaxX;
  final Offset toolStandPos;
  final FarmToolType requiredTool;
  final SimProductType primaryProduct;
  final List<FarmHarvestSpot> allSpots;
  List<FarmHarvestSpot> spots;
  int farmLevel;
  int readyBoxes;
  int maxBoxes;
  double productionTimer;
  final double productionDuration;
  bool isUnlocked;
  bool isHovered;
  bool isToolStandHovered;

  FarmProducer({
    required this.id,
    required this.name,
    required this.emoji,
    required this.zoneType,
    required Rect rect,
    required Rect solidBuildingRect,
    required this.gateMinX,
    required this.gateMaxX,
    required this.toolStandPos,
    required this.requiredTool,
    required this.primaryProduct,
    required List<FarmHarvestSpot> spots,
    this.farmLevel = 1,
    this.readyBoxes = 1,
    this.maxBoxes = 4,
    this.productionTimer = 0.0,
    this.productionDuration = 7.0,
    this.isUnlocked = true,
    this.isHovered = false,
    this.isToolStandHovered = false,
  })  : baseRect = rect,
        baseGateMinX = gateMinX,
        baseGateMaxX = gateMaxX,
        baseSolidBuildingRect = solidBuildingRect,
        rect = rect,
        solidBuildingRect = solidBuildingRect,
        allSpots = List<FarmHarvestSpot>.from(spots),
        spots = List<FarmHarvestSpot>.from(spots) {
    applyLevelGeometry();
  }

  int get farmCapacity => farmLevel * 4;
  bool get canExpandMore => farmLevel < maxFarmLevel;
  int get nextExpandStoreLevel => farmLevel; // Lv1->2 at Store Lv1, Lv2->3 at Lv2, Lv3->4 at Lv3

  double get nextExpandCost {
    switch (farmLevel) {
      case 1:
        return 180.0;
      case 2:
        return 360.0;
      case 3:
        return 600.0;
      default:
        return 0.0;
    }
  }

  void applyLevelGeometry() {
    final int lvl = farmLevel.clamp(1, maxFarmLevel);
    farmLevel = lvl;
    final double t = (lvl - 1) / (maxFarmLevel - 1); // 0.0 (Lv1) -> 1.0 (Lv4)

    // Lv1 starts compact; grows smoothly to baseRect at Lv4 (anchor top & centerX)
    const double minW = 240.0;
    final double minH = baseRect.height >= 280 ? 190.0 : 180.0;
    final double w = minW + (baseRect.width - minW) * t;
    final double h = minH + (baseRect.height - minH) * t;
    rect = Rect.fromLTWH(baseRect.center.dx - w / 2, baseRect.top, w, h);

    // Keep the gate inside the (smaller) low-level fence, same width as the original gate
    final double gateW = baseGateMaxX - baseGateMinX;
    final double gateC = ((baseGateMinX + baseGateMaxX) / 2)
        .clamp(rect.left + gateW / 2 + 24, rect.right - gateW / 2 - 24)
        .toDouble();
    gateMinX = gateC - gateW / 2;
    gateMaxX = gateC + gateW / 2;

    // Keep solidBuildingRect (windmill on left, coop on right) neatly inside rect
    if (baseSolidBuildingRect.isEmpty) {
      solidBuildingRect = Rect.zero;
    } else {
      final double scale = 0.62 + 0.38 * t;
      final double bw = baseSolidBuildingRect.width * scale;
      final double bh = baseSolidBuildingRect.height * scale;
      final bool isOnLeft = baseSolidBuildingRect.center.dx < baseRect.center.dx;
      final double bx = isOnLeft ? rect.left + 16 : rect.right - bw - 16;
      final double by = rect.top + (rect.height - bh) / 2;
      solidBuildingRect = Rect.fromLTWH(bx, by, bw, bh);
    }

    // Only `lvl` spots are active (1 -> 2 -> 3 -> 4, giving 4 -> 8 -> 12 -> 16 items)
    final int activeCount = lvl.clamp(1, allSpots.length);
    spots = allSpots.take(activeCount).toList();
    maxBoxes = activeCount * 4;

    // Compute usable interior area avoiding solidBuildingRect
    double usableLeft = rect.left + 32;
    double usableRight = rect.right - 32;
    if (!solidBuildingRect.isEmpty) {
      if (solidBuildingRect.center.dx < rect.center.dx) {
        usableLeft = solidBuildingRect.right + 28;
      } else {
        usableRight = solidBuildingRect.left - 28;
      }
    }
    final double usableTop = rect.top + 56;
    final double usableBottom = rect.bottom - 36;
    final double cx = (usableLeft + usableRight) / 2;
    final double cy = (usableTop + usableBottom) / 2;

    if (activeCount == 1) {
      spots[0].x = cx;
      spots[0].y = cy;
    } else if (activeCount == 2) {
      final double dx = (usableRight - usableLeft) * 0.26;
      spots[0].x = cx - dx;
      spots[0].y = cy;
      spots[1].x = cx + dx;
      spots[1].y = cy;
    } else if (activeCount == 3) {
      final double dx = (usableRight - usableLeft) * 0.27;
      final double dy = (usableBottom - usableTop) * 0.26;
      spots[0].x = cx - dx;
      spots[0].y = cy - dy;
      spots[1].x = cx + dx;
      spots[1].y = cy - dy;
      spots[2].x = cx;
      spots[2].y = cy + dy;
    } else {
      final double dx = (usableRight - usableLeft) * 0.27;
      final double dy = (usableBottom - usableTop) * 0.27;
      spots[0].x = cx - dx;
      spots[0].y = cy - dy;
      spots[1].x = cx + dx;
      spots[1].y = cy - dy;
      spots[2].x = cx - dx;
      spots[2].y = cy + dy;
      spots[3].x = cx + dx;
      spots[3].y = cy + dy;
    }
  }

  int get readySpotCount => spots.where((s) => s.isReady).length;
  Offset get gateCenter => Offset((gateMinX + gateMaxX) / 2, rect.top);
}

// Parçacık Efekti (Uçuşan paralar, duman, pırıltı)
class WorldParticle {
  double x;
  double y;
  double vx;
  double vy;
  double life;     // 1.0 -> 0.0
  final double maxLife;
  final String text;
  final Color color;
  final double size;

  WorldParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.text,
    required this.color,
    this.size = 14,
    this.maxLife = 1.0,
  }) : life = maxLife;
}

// Yerdeki Koli (3D Derinlikli Kutu)
class DeliveryBox {
  final String id;
  final SimProductType productType;
  int currentCount;
  final int maxCount;
  double x;
  double y;
  bool isHovered;

  DeliveryBox({
    required this.id,
    required this.productType,
    required this.currentCount,
    required this.maxCount,
    required this.x,
    required this.y,
    this.isHovered = false,
  });

  bool get isEmpty => currentCount <= 0;
  Rect get bounds => Rect.fromCenter(center: Offset(x, y), width: 44, height: 38);
}

// Reyon / Raf (3D İzometrik Derinlikli, Açılır Kapaklı & Kademeli Kilit Açma + Büyütme Destekli)
class StoreShelf {
  static const int maxShelfLevel = 3;

  final String id;
  final String name;
  final SimProductType assignedProduct;
  final Rect baseRect; // İlk orijinal raf konumu ve boyutu
  Rect rect; // Rafların konumu (seviye arttıkça merkezden büyür)
  int shelfLevel; // 1..4 arası raf büyüklük seviyesi
  int currentStock;
  int maxCapacity;
  bool isUnlocked;
  final double unlockCost;
  final int unlockDay;  // product becomes available at dawn of this day
  final int zoneLevel;  // store level (expansion) required before it can open
  bool isHovered;
  double doorOpenProgress; // 0.0 (kapalı) -> 1.0 (reyon kapısı / dolap kapağı açık)
  double lastPlacedBounceTimer; // 1.0 -> 0.0 (yeni dizilen ürünün zıplama efekti)
  double stockStepTimer; // Ürünleri rafa tekli tekli dizme zamanlayıcısı

  StoreShelf({
    required this.id,
    required this.name,
    required this.assignedProduct,
    required Rect rect,
    this.shelfLevel = 1,
    this.currentStock = 0,
    this.maxCapacity = 8,
    this.isUnlocked = true,
    this.unlockCost = 0.0,
    this.unlockDay = 1,
    this.zoneLevel = 1,
    this.isHovered = false,
    this.doorOpenProgress = 0.0,
    this.lastPlacedBounceTimer = 0.0,
    this.stockStepTimer = 0.0,
  })  : baseRect = rect,
        rect = rect {
    applyLevelGeometry();
  }

  /// Raf seviyesine göre temel kapasite (8 -> 12 -> 16).
  int get baseCapacityForLevel {
    switch (shelfLevel) {
      case 1:
        return 8;
      case 2:
        return 12;
      case 3:
      default:
        return 16;
    }
  }

  bool get canExpandMore => shelfLevel < maxShelfLevel;

  /// Bir sonraki raf seviyesi için gereken mağaza seviyesi.
  int get nextExpandStoreLevel => shelfLevel + 1;

  /// Bir sonraki raf seviyesi için gereken para.
  double get nextExpandCost {
    switch (shelfLevel) {
      case 1:
        return 250.0;
      case 2:
        return 500.0;
      default:
        return 0.0;
    }
  }

  void applyLevelGeometry() {
    final int lvl = shelfLevel.clamp(1, maxShelfLevel);
    shelfLevel = lvl;
    // Merkezden dengeli büyüme (koridorları kapatmadan)
    final double extraW = (lvl - 1) * 14.0; // Lv1: +0, Lv2: +14, Lv3: +28, Lv4: +42
    final double extraH = (lvl - 1) * 6.0;  // Lv1: +0, Lv2: +6,  Lv3: +12, Lv4: +18
    rect = Rect.fromCenter(
      center: baseRect.center,
      width: baseRect.width + extraW,
      height: baseRect.height + extraH,
    );
  }
}

// Rafa Tekli Tekli Dizilen veya Raftan Alınan Uçan Ürün Animasyonu
class ShelfFlyingItem {
  final SimProductType productType;
  final Offset startPos;
  final Offset endPos;
  double progress; // 0.0 -> 1.0
  final double duration;
  final bool isToShelf;

  ShelfFlyingItem({
    required this.productType,
    required this.startPos,
    required this.endPos,
    this.progress = 0.0,
    this.duration = 0.25,
    this.isToShelf = true,
  });
}

// Oyuncunun Taşıdığı Eşya (Koli, Çiftlikten Toplanan Kova/Sepet, Dolaptan Tek Tek Alınan Ürün veya Paketlenmiş Kurye Sipariş Paketi)
class CarriedBox {
  final SimProductType productType;
  int currentCount;
  final int maxCount;
  final bool isFromFarm;
  final bool isCourierPackage;
  final bool isPickedFromShelf;

  CarriedBox({
    required this.productType,
    required this.currentCount,
    required this.maxCount,
    this.isFromFarm = false,
    this.isCourierPackage = false,
    this.isPickedFromShelf = false,
  });

  String get containerName {
    if (isCourierPackage) {
      return 'Courier Order Package (${productCatalog[productType]!.name})';
    }
    if (isPickedFromShelf) {
      return 'Holding ${productCatalog[productType]!.name}';
    }
    if (!isFromFarm) return 'Product Box';
    switch (productType) {
      case SimProductType.milk:
        return 'Milk Bucket (Milk)';
      case SimProductType.egg:
        return 'Egg Bucket (Eggs)';
      case SimProductType.flour:
        return 'Harvested Wheat';
      case SimProductType.cheese:
        return 'Fresh Cheese';
      default:
        return 'Fresh Field Produce';
    }
  }

  String get containerEmoji {
    if (isCourierPackage) return '📦';
    if (isPickedFromShelf) return productCatalog[productType]!.emoji;
    if (!isFromFarm) return '📦';
    switch (productType) {
      case SimProductType.milk:
        return '🥛';
      case SimProductType.egg:
        return '🥚';
      case SimProductType.flour:
        return '🌾';
      case SimProductType.cheese:
        return '🧀';
      default:
        return '🧺';
    }
  }
}

// Müşteri Karakter Arketipleri (Farklı Görünüm, Hız ve Alışveriş Alışkanlıkları)
enum CustomerArchetype {
  regular, // 🛒 Mahalleli Müşteri
  grandma, // 👵 Tonton Nine / Dede (Bastonlu, yavaş yürür, un/süt/ekmek sever, +%20 bahşiş)
  athlete, // 🏃 Sporcu Genç (Kafa bantlı, çok hızlı yürür, süt/yumurta/elma alır)
  chef,    // 👨‍🍳 Gurme Aşçı / Şef (Beyaz aşçı şapkalı, bol malzeme alır, +%45 bahşiş)
  student, // 🎒 Üniversiteli Öğrenci (Sırt çantalı ve şapkalı, hızlı yürür)
  family,  // 👩‍👧 Kalabalık Aile (Çoklu alışveriş yapar, +%30 bonus)
  vip,     // 👑 VIP İş İnsanı / Gurme (Altın haleli, güneş gözlüklü, 2.2x ödeme)
}

// Müşteri State
enum CustomerState {
  walkingToEntrance,
  shopping,
  goingToCheckout,
  waitingAtCheckout,
  leavingHappy,
  leavingSad,
}

class SimCustomer {
  final String id;
  final String name;
  final String avatar;
  final CustomerArchetype archetype;
  final bool isVip;
  double x;
  double y;
  double walkAngle;
  CustomerState state;
  final List<SimProductType> shoppingList;
  final List<SimProductType> basket;
  int currentShoppingIndex;
  int checkoutIndex;
  int packedCount; // Kasada poşete paketlenen ürün sayısı
  SimProductType? baggingProduct; // Şu an poşetin içine doğru uçan ürün (animasyon için)
  double baggingAnimTimer; // 0.0 -> 1.0 poşete girme animasyonu ilerlemesi
  double waitTimer;
  double patience;          // seconds left while waiting at the register
  double maxPatience;
  double shelfGrabTimer; // Reyon kapısı açılırken müşterinin ürünü raftan alma animasyon süresi
  Offset? wpCache;
  double wpTimer = 0.0;
  double wpGx = 0.0;
  double wpGy = 0.0;
  double lastMoveX = 0.0;
  double lastMoveY = 0.0;
  double stuckTimer = 0.0;

  SimCustomer({
    required this.id,
    required this.name,
    required this.avatar,
    required this.x,
    required this.y,
    required this.shoppingList,
    this.archetype = CustomerArchetype.regular,
    this.isVip = false,
    this.checkoutIndex = 0,
    this.packedCount = 0,
    this.baggingProduct,
    this.baggingAnimTimer = 0.0,
    this.shelfGrabTimer = 0.0,
  })  : state = CustomerState.walkingToEntrance,
        basket = [],
        currentShoppingIndex = 0,
        waitTimer = 0.0,
        maxPatience = 40.0 + (id.hashCode % 15).abs().toDouble(),
        patience = 40.0 + (id.hashCode % 15).abs().toDouble(),
        walkAngle = 0.0;

  int get unpackedCount => (basket.length - packedCount).clamp(0, basket.length);
  bool get isFullyPacked => basket.isNotEmpty && packedCount >= basket.length;

  double get speedMultiplier {
    switch (archetype) {
      case CustomerArchetype.athlete:
        return 1.38;
      case CustomerArchetype.student:
        return 1.18;
      case CustomerArchetype.grandma:
        return 0.78;
      case CustomerArchetype.chef:
        return 1.08;
      default:
        return 1.0;
    }
  }

  double get bonusMultiplier {
    switch (archetype) {
      case CustomerArchetype.vip:
        return 2.2;
      case CustomerArchetype.chef:
        return 1.45;
      case CustomerArchetype.family:
        return 1.30;
      case CustomerArchetype.grandma:
        return 1.20;
      case CustomerArchetype.athlete:
        return 1.15;
      default:
        return 1.0;
    }
  }

  String get archetypeBadge {
    switch (archetype) {
      case CustomerArchetype.grandma:
        return '👵 Granny';
      case CustomerArchetype.athlete:
        return '🏃 Athlete';
      case CustomerArchetype.chef:
        return '👨‍🍳 Head Chef';
      case CustomerArchetype.student:
        return '🎒 Student';
      case CustomerArchetype.family:
        return '👩‍👧 Family';
      case CustomerArchetype.vip:
        return '👑 VIP';
      case CustomerArchetype.regular:
        return '🛒 Customer';
    }
  }
}

// Kurye Motoru Durumu
enum CourierState {
  away,
  arriving,
  waitingForOrder,
  departing,
}

// Acil Online Paket Siparişi (Getir / Hızlı Kurye Görevi)
class CourierOrder {
  final String id;
  final String customerName;
  final SimProductType productType;
  final int requiredQty;
  int deliveredQty;
  final double rewardAmount;
  double remainingTime;
  final double totalTime;

  CourierOrder({
    required this.id,
    required this.customerName,
    required this.productType,
    required this.requiredQty,
    this.deliveredQty = 0,
    required this.rewardAmount,
    required this.remainingTime,
    required this.totalTime,
  });

  bool get isCompleted => deliveredQty >= requiredQty;
  int get remainingQty => (requiredQty - deliveredQty).clamp(0, requiredQty);
  double get progress => (deliveredQty / requiredQty).clamp(0.0, 1.0);
  double get timeRatio => (remainingTime / totalTime).clamp(0.0, 1.0);
}

// Otomatik Reyon & Çiftlik Görevlisi (Stokçu Ali)
class RestockerWorker {
  static const int maxCarryTypes = 1; // one item type at a time

  double x;
  double y;
  List<CarriedBox> carriedBoxes;
  FarmToolType? equippedTool;
  double actionAnimTimer;
  String statusText;
  double walkTimer;

  RestockerWorker({
    this.x = 1140,
    this.y = 640,
    List<CarriedBox>? carriedBoxes,
    this.equippedTool,
    this.actionAnimTimer = 0.0,
    this.statusText = '📦 Checking the Shelves',
    this.walkTimer = 0.0,
  }) : carriedBoxes = carriedBoxes ?? [];

  CarriedBox? get carriedBox => carriedBoxes.isNotEmpty ? carriedBoxes.first : null;
  int get totalCarriedCount => carriedBoxes.fold(0, (s, b) => s + b.currentCount);
  bool hasProductType(SimProductType t) => carriedBoxes.any((b) => b.productType == t);
  void clearCarried() => carriedBoxes.clear();
}

// ===============================================================
// 🌙 DAY / NIGHT CYCLE & THIEVES
// ===============================================================
enum DayPhase { day, night }

enum ThiefState {
  sneaking, // walking in towards a shelf
  stealing, // grabbing items from the shelf
  fleeing,  // running for the door
  stunned,  // just got whacked with the stick
}

class Thief {
  final String id;
  double x;
  double y;
  ThiefState state;
  int hp;
  final int maxHp;
  final double speed;
  String? targetShelfId;
  SimProductType? loot;
  int carried;
  double stealTimer;
  double stunTimer;
  double hitFlash;   // 1.0 -> 0.0 (white flash after a hit)
  double knockX;
  double knockY;
  double walkAngle;
  double walkAnim;
  bool isBoss = false;
  int bossType = 0; // 0 Sneaky Sam, 1 Big Bruno, 2 Madame Shadow, 3 The Mega Boss
  int kind = 0; // 0 thief, 1 eldritch horror, 2 poltergeist, 3 cultist
  double phased = 0.0; // > 0: cannot be hit (Madame Shadow)
  double abilityTimer = 0.0;
  bool abilityDone = false;
  double atkCd = 0.0; // melee cooldown against the player
  bool fromBack = false; // sneaked in through the back door
  Offset? wpCache; // cached route point (see _moveThiefTowards)
  double wpTimer = 0;
  double wpGx = 0;
  double wpGy = 0;

  Thief({
    required this.id,
    required this.x,
    required this.y,
    required this.hp,
    required this.speed,
    this.state = ThiefState.sneaking,
    this.targetShelfId,
    this.loot,
    this.carried = 0,
    this.stealTimer = 0.0,
    this.stunTimer = 0.0,
    this.hitFlash = 0.0,
    this.knockX = 0.0,
    this.knockY = 0.0,
    this.walkAngle = 0.0,
    this.walkAnim = 0.0,
  }) : maxHp = hp;
}
