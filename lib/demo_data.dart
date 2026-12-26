import 'models.dart';

/// Real material photos (free stock: Pexels / Unsplash direct URLs).
/// Har URL curl se check ki gayi hai: 200 + image/jpeg.
String _px(int id) =>
    'https://images.pexels.com/photos/$id/pexels-photo-$id.jpeg?auto=compress&cs=tinysrgb&w=800';

final String imgCement = _px(6473974);
final String imgCementBags = _px(29817952);
final String imgBricks = _px(33973793);
final String imgBricksWall = _px(15500197);
final String imgBuildingSite =
    _px(439416); // crane + building, Building Materials ke liye
final String imgSteel = _px(11891953); // saaf dikhne wala rebar bundle
final String imgSand = _px(4888564);
final String imgAggregate = _px(3979149);
final String imgPaint = _px(5799097); // paint tray + bucket close-up
final String imgPaintRoller = _px(221027); // brush close-up
final String imgPlaster = _px(6473974); // safed powder bag jaisi saaf photo
final String imgSwitch = _px(3615711);
final String imgElectrician = _px(3615711); // switch board close-up
final String imgPipes = _px(2310904);
final String imgPipesWall = _px(9658236);
final String imgTiles = _px(12340558); // tiles showroom stacks
final String imgBathroom = _px(6207818);
final String imgPlywood = _px(7479035);
final String imgLaminate = _px(6312078);
final String imgDrill = _px(5974382);
final String imgGrinder = _px(5272080);
final String imgBulb = _px(7425363);
final String imgBasin = _px(6781116);
final String imgHandle = _px(965878);
final String imgFan = _px(6926600);
final String imgCeilingFan = _px(7601158);
final String imgSealant =
    'https://commons.wikimedia.org/wiki/Special:FilePath/Caulking.jpg?width=800';
final String imgTileAdhesive = _px(11806477); // trowel se tile adhesive
final String imgWireSpool = _px(17264228); // cable/wire spool
final String imgGypsum =
    'https://commons.wikimedia.org/wiki/Special:FilePath/Gib%20board%20aka%20plasterboard%20tapered%20edges%2001.jpg?width=800';
final String imgPaintBucket =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/83/Paint_bucket_and_brush.jpg/960px-Paint_bucket_and_brush.jpg';
final String imgPrimerCan =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d9/Ripolin_snel_primer_tin_can%2C_pic1.JPG/960px-Ripolin_snel_primer_tin_can%2C_pic1.JPG';
final String imgPaintBrush = _px(221027); // brush se paint, saaf close-up
final String imgEpoxy =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5e/FiveMinEpoxy.jpg/960px-FiveMinEpoxy.jpg';
final String imgWoodGlue =
    'https://upload.wikimedia.org/wikipedia/commons/b/b9/Wood_glue.jpg';
final String imgMdf =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f2/MDF_Sample.jpg/960px-MDF_Sample.jpg';
final String imgScrews =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/Spijkers_%28Nails%29.jpg/960px-Spijkers_%28Nails%29.jpg';
final String imgShower =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2d/HK_TKO_%E5%B0%87%E8%BB%8D%E6%BE%B3_Tseung_Kwan_O_%E6%97%A5%E5%87%BA%E5%BA%B7%E5%9F%8E_Lohas_Park_FV_Malibu_%E4%BD%8F%E5%AE%85_bathroom_shower_head_May_2021_SS2_01.jpg/960px-HK_TKO_%E5%B0%87%E8%BB%8D%E6%BE%B3_Tseung_Kwan_O_%E6%97%A5%E5%87%BA%E5%BA%B7%E5%9F%8E_Lohas_Park_FV_Malibu_%E4%BD%8F%E5%AE%85_bathroom_shower_head_May_2021_SS2_01.jpg';
final String imgGeyser =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/Warmwatergeiser.jpg/960px-Warmwatergeiser.jpg';
final String imgAirCooler =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e2/Mini_air_cooler_and_red_cup.jpg/960px-Mini_air_cooler_and_red_cup.jpg';
final String imgFloodLight =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/24/Four_versions_of_a_floodlight_through_rain_on_a_window.jpg/960px-Four_versions_of_a_floodlight_through_rain_on_a_window.jpg';
final String imgHinge =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f0/Hinge_on_blue_dumpster.jpg/960px-Hinge_on_blue_dumpster.jpg';
final String imgHandleClose =
    'https://images.pexels.com/photos/965878/pexels-photo-965878.jpeg?auto=compress&cs=tinysrgb&fit=crop&h=700&w=700';

final List<Category> demoCategories = <Category>[
  Category(id: 'cement', name: 'Cement', imageUrl: imgCementBags),
  Category(id: 'bricks', name: 'Bricks', imageUrl: imgBricks),
  Category(id: 'steel', name: 'Steel', imageUrl: imgSteel),
  Category(id: 'sand', name: 'Sand', imageUrl: imgSand),
  Category(id: 'paint', name: 'Paint & Finishes', imageUrl: imgPaint),
  Category(
      id: 'electrical', name: 'Electricals & Wires', imageUrl: imgWireSpool),
  Category(id: 'plumbing', name: 'Plumbing', imageUrl: imgPipesWall),
  Category(id: 'tiles', name: 'Tiles', imageUrl: imgTiles),
  Category(
      id: 'building-materials',
      name: 'Building Materials',
      imageUrl: imgBuildingSite),
  Category(id: 'plywood', name: 'Plywood & Laminates', imageUrl: imgPlywood),
  Category(
      id: 'false-ceiling',
      name: 'False Ceiling & Drywall',
      imageUrl: imgGypsum),
  Category(id: 'adhesive', name: 'Adhesive & Sealants', imageUrl: imgSealant),
  Category(id: 'lights', name: 'Lights', imageUrl: imgBulb),
  Category(
      id: 'hardware', name: 'Hardware & Fittings', imageUrl: imgHandleClose),
  Category(id: 'sanitary', name: 'Sanitary & Bath', imageUrl: imgBasin),
  Category(
      id: 'waterproofing', name: 'Water Proofing', imageUrl: imgPaintRoller),
  Category(id: 'tools', name: 'Tools', imageUrl: imgDrill),
  Category(
      id: 'tile-chemical', name: 'Tile Chemical', imageUrl: imgTileAdhesive),
  Category(id: 'appliances', name: 'Home Appliances', imageUrl: imgFan),
];

final List<Supplier> demoSuppliers = <Supplier>[
  Supplier(
      id: 'sup1',
      name: 'Sharma Traders',
      rating: 4.6,
      reviews: 120,
      distanceKm: 1.2,
      openNow: true,
      verified: true,
      area: 'Lal Bazar',
      deliveryMins: 30,
      categories: <String>['Cement', 'Bricks', 'Steel', 'Sand'],
      imageUrl: imgCementBags,
      about:
          'Sharma Traders 15 saal se Lal Bazar mein cement, bricks aur steel supply kar raha hai. 30 minute express delivery available hai.'),
  Supplier(
      id: 'sup2',
      name: 'Gupta Hardware',
      rating: 4.5,
      reviews: 98,
      distanceKm: 2.1,
      openNow: true,
      verified: true,
      area: 'Lal Bazar',
      deliveryMins: 35,
      categories: <String>[
        'Paint & Finishes',
        'Electricals & Wires',
        'Plumbing',
        'Hardware & Fittings'
      ],
      imageUrl: imgHandle,
      about:
          'Gupta Hardware par paint, electrical, plumbing aur hardware ka poora samaan best price par milta hai.'),
  Supplier(
      id: 'sup3',
      name: 'Singh Building Mart',
      rating: 4.4,
      reviews: 76,
      distanceKm: 3.4,
      openNow: false,
      verified: true,
      area: 'Station Road',
      deliveryMins: 50,
      categories: <String>['Sand', 'Bricks', 'Cement', 'Steel'],
      imageUrl: imgSand,
      timing: 'Subah 9 baje - Raat 8 baje',
      about:
          'Bulk orders ke liye special rates. Sand aur aggregate specialist.'),
  Supplier(
      id: 'sup4',
      name: 'City Tiles & Sanitary',
      rating: 4.7,
      reviews: 143,
      distanceKm: 4.0,
      openNow: true,
      verified: true,
      area: 'Market Road',
      deliveryMins: 45,
      categories: <String>['Tiles', 'Sanitary & Bath', 'Tile Chemical'],
      imageUrl: imgTiles,
      about: 'Tiles, sanitary aur bathroom fittings ka bada showroom.'),
  Supplier(
      id: 'sup5',
      name: 'Apex Plywood House',
      rating: 4.8,
      reviews: 167,
      distanceKm: 0.8,
      openNow: true,
      verified: true,
      area: 'Lal Bazar',
      deliveryMins: 25,
      categories: <String>[
        'Plywood & Laminates',
        'Adhesive & Sealants',
        'Hardware & Fittings'
      ],
      imageUrl: imgPlywood,
      about:
          'BWP plywood, laminates aur carpentry material ka sabse bada stock, site tak same-day delivery.'),
  Supplier(
      id: 'sup6',
      name: 'Bright Lights Electricals',
      rating: 4.3,
      reviews: 64,
      distanceKm: 1.7,
      openNow: true,
      verified: true,
      area: 'Chowk Bazaar',
      deliveryMins: 30,
      categories: <String>['Electricals & Wires', 'Lights', 'Home Appliances'],
      imageUrl: imgBulb,
      about:
          'Wire, switch, MCB, LED lights aur fan - sab branded electrical samaan ek jagah.'),
  Supplier(
      id: 'sup7',
      name: 'FlowLine Plumbing Co.',
      rating: 4.6,
      reviews: 89,
      distanceKm: 2.6,
      openNow: true,
      verified: false,
      area: 'Station Road',
      deliveryMins: 40,
      categories: <String>['Plumbing', 'Sanitary & Bath', 'Water Proofing'],
      imageUrl: imgPipesWall,
      about:
          'CPVC/PVC pipes, fittings, taps aur sanitary ware ke specialist, plumber bhi book ho jata hai.'),
  Supplier(
      id: 'sup8',
      name: 'Metro Tools & Paints',
      rating: 4.2,
      reviews: 51,
      distanceKm: 5.2,
      openNow: false,
      verified: true,
      area: 'Industrial Area',
      deliveryMins: 60,
      categories: <String>[
        'Tools',
        'Paint & Finishes',
        'False Ceiling & Drywall'
      ],
      imageUrl: imgDrill,
      timing: 'Subah 10 baje - Raat 9 baje',
      about:
          'Power tools, paint aur false ceiling material - contractor rates par.'),
];

final List<Product> _baseProducts = <Product>[
  Product(
      id: 'p1',
      name: 'Premium Cement',
      categoryId: 'cement',
      categoryName: 'Cement',
      supplierId: 'sup1',
      supplierName: 'Sharma Traders',
      price: 360,
      mrp: 395,
      unit: 'bag',
      inStock: true,
      stock: 500,
      deliveryMins: 30,
      bestSeller: true,
      trending: true,
      description: '50 kg bag. High strength OPC cement.',
      imageUrl: imgCementBags,
      subcategoryId: 'cement-opc-cement',
      subcategoryName: 'OPC Cement'),
  Product(
      id: 'p2',
      name: 'Red Clay Bricks',
      categoryId: 'bricks',
      categoryName: 'Bricks',
      supplierId: 'sup1',
      supplierName: 'Sharma Traders',
      price: 7,
      mrp: 9,
      unit: 'piece',
      inStock: true,
      stock: 20000,
      deliveryMins: 30,
      bestSeller: true,
      trending: false,
      description: 'First class red clay bricks. Bulk quantity available.',
      imageUrl: imgBricks,
      subcategoryId: 'bricks-red-clay-bricks',
      subcategoryName: 'Red Clay Bricks'),
  Product(
      id: 'p3',
      name: 'TMT Steel Rebar',
      categoryId: 'steel',
      categoryName: 'Steel',
      supplierId: 'sup1',
      supplierName: 'Sharma Traders',
      price: 52,
      mrp: 60,
      unit: 'kg',
      inStock: true,
      stock: 5000,
      deliveryMins: 30,
      bestSeller: true,
      trending: true,
      description: 'Fe-550 TMT steel rebar, 8mm-25mm sizes.',
      imageUrl: imgSteel,
      subcategoryId: 'steel-tmt-steel',
      subcategoryName: 'TMT Steel'),
  Product(
      id: 'p4',
      name: 'UltraTech Cement',
      categoryId: 'cement',
      categoryName: 'Cement',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 360,
      mrp: 399,
      unit: 'bag',
      inStock: true,
      stock: 320,
      deliveryMins: 30,
      bestSeller: false,
      trending: true,
      description: '50 kg bag, trusted brand cement.',
      imageUrl: imgCement,
      subcategoryId: 'cement-ppc-cement',
      subcategoryName: 'PPC Cement'),
  Product(
      id: 'p5',
      name: 'River Sand',
      categoryId: 'sand',
      categoryName: 'Sand',
      supplierId: 'sup3',
      supplierName: 'Singh Building Mart',
      price: 1800,
      mrp: 2100,
      unit: 'ton',
      inStock: true,
      stock: 200,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Washed river sand, plaster aur concrete ke liye.',
      imageUrl: imgSand,
      subcategoryId: 'sand-river-sand',
      subcategoryName: 'River Sand'),
  Product(
      id: 'p6',
      name: 'Wall Paint - 20L',
      categoryId: 'paint',
      categoryName: 'Paint & Finishes',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 2450,
      mrp: 3200,
      unit: 'bucket',
      inStock: true,
      stock: 80,
      deliveryMins: 30,
      bestSeller: true,
      trending: true,
      description: 'Premium interior emulsion paint, 20 litre.',
      imageUrl: imgPaintBucket,
      subcategoryId: 'paint-interior-paint',
      subcategoryName: 'Interior Paint'),
  Product(
      id: 'p7',
      name: 'Copper Wire Roll',
      categoryId: 'electrical',
      categoryName: 'Electricals & Wires',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 1650,
      mrp: 1950,
      unit: 'roll',
      inStock: true,
      stock: 150,
      deliveryMins: 30,
      bestSeller: false,
      trending: true,
      description: '1.5 sq mm copper wire, 90 metre, ISI marked.',
      imageUrl: imgWireSpool,
      subcategoryId: 'electrical-wires-cables',
      subcategoryName: 'Wires & Cables'),
  Product(
      id: 'p8',
      name: 'PVC Pipe 4 inch',
      categoryId: 'plumbing',
      categoryName: 'Plumbing',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 420,
      mrp: 520,
      unit: 'piece',
      inStock: false,
      stock: 0,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Heavy duty PVC pipe, 3 metre length.',
      imageUrl: imgPipesWall,
      subcategoryId: 'plumbing-pipes-fittings',
      subcategoryName: 'Pipes & Fittings'),
  Product(
      id: 'p9',
      name: 'Floor Tiles 2x2 ft',
      categoryId: 'tiles',
      categoryName: 'Tiles',
      supplierId: 'sup4',
      supplierName: 'City Tiles & Sanitary',
      price: 48,
      mrp: 65,
      unit: 'sq ft',
      inStock: true,
      stock: 10000,
      deliveryMins: 30,
      bestSeller: true,
      trending: true,
      description: 'Glossy vitrified floor tiles, kai designs.',
      imageUrl: imgTiles,
      subcategoryId: 'tiles-floor-tiles',
      subcategoryName: 'Floor Tiles'),
  Product(
      id: 'p10',
      name: 'AAC Blocks',
      categoryId: 'bricks',
      categoryName: 'Bricks',
      supplierId: 'sup3',
      supplierName: 'Singh Building Mart',
      price: 55,
      mrp: 68,
      unit: 'piece',
      inStock: true,
      stock: 4000,
      deliveryMins: 30,
      bestSeller: false,
      trending: true,
      description: 'Lightweight AAC blocks, fast construction.',
      imageUrl: imgAggregate,
      subcategoryId: 'bricks-aac-blocks',
      subcategoryName: 'AAC Blocks'),
  Product(
      id: 'p11',
      name: 'MS Angle Steel',
      categoryId: 'steel',
      categoryName: 'Steel',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 58,
      mrp: 66,
      unit: 'kg',
      inStock: true,
      stock: 2500,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'MS angle for fabrication aur structure work.',
      imageUrl: imgSteel,
      subcategoryId: 'steel-ms-angle',
      subcategoryName: 'MS Angle'),
  Product(
      id: 'p12',
      name: 'Wall Putty 40kg',
      categoryId: 'paint',
      categoryName: 'Paint & Finishes',
      supplierId: 'sup4',
      supplierName: 'City Tiles & Sanitary',
      price: 950,
      mrp: 1150,
      unit: 'bag',
      inStock: true,
      stock: 200,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Smooth wall finish premium putty, 40 kg.',
      imageUrl: imgCement,
      subcategoryId: 'paint-wall-putty',
      subcategoryName: 'Wall Putty'),
  Product(
      id: 'p13',
      name: 'BWP Plywood 18mm',
      categoryId: 'plywood',
      categoryName: 'Plywood & Laminates',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 2850,
      mrp: 3400,
      unit: 'sheet',
      inStock: true,
      stock: 120,
      deliveryMins: 30,
      bestSeller: true,
      trending: true,
      description: 'Waterproof plywood sheet 8x4 ft, furniture ke liye.',
      imageUrl: imgPlywood,
      subcategoryId: 'plywood-bwp-plywood',
      subcategoryName: 'BWP Plywood'),
  Product(
      id: 'p14',
      name: 'Laminate Sheet',
      categoryId: 'plywood',
      categoryName: 'Plywood & Laminates',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 1450,
      mrp: 1800,
      unit: 'sheet',
      inStock: true,
      stock: 200,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Decorative laminate, kai colours available.',
      imageUrl: imgLaminate,
      subcategoryId: 'plywood-laminates',
      subcategoryName: 'Laminates'),
  Product(
      id: 'p15',
      name: 'Gypsum Board',
      categoryId: 'false-ceiling',
      categoryName: 'False Ceiling & Drywall',
      supplierId: 'sup4',
      supplierName: 'City Tiles & Sanitary',
      price: 620,
      mrp: 780,
      unit: 'sheet',
      inStock: true,
      stock: 300,
      deliveryMins: 30,
      bestSeller: false,
      trending: true,
      description: 'False ceiling gypsum board 6x4 ft.',
      imageUrl: imgGypsum,
      subcategoryId: 'false-ceiling-gypsum-board',
      subcategoryName: 'Gypsum Board'),
  Product(
      id: 'p16',
      name: 'POP Powder 25kg',
      categoryId: 'false-ceiling',
      categoryName: 'False Ceiling & Drywall',
      supplierId: 'sup4',
      supplierName: 'City Tiles & Sanitary',
      price: 380,
      mrp: 450,
      unit: 'bag',
      inStock: true,
      stock: 250,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Plaster of Paris, ceiling aur wall design ke liye.',
      imageUrl: imgCement,
      subcategoryId: 'false-ceiling-pop-powder',
      subcategoryName: 'POP Powder'),
  Product(
      id: 'p17',
      name: 'Tile Adhesive 20kg',
      categoryId: 'adhesive',
      categoryName: 'Adhesive & Sealants',
      supplierId: 'sup4',
      supplierName: 'City Tiles & Sanitary',
      price: 520,
      mrp: 650,
      unit: 'bag',
      inStock: true,
      stock: 400,
      deliveryMins: 30,
      bestSeller: true,
      trending: false,
      description: 'Strong tile adhesive, floor aur wall dono ke liye.',
      imageUrl: imgTileAdhesive,
      subcategoryId: 'adhesive-tile-adhesive',
      subcategoryName: 'Tile Adhesive'),
  Product(
      id: 'p18',
      name: 'Silicone Sealant',
      categoryId: 'adhesive',
      categoryName: 'Adhesive & Sealants',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 240,
      mrp: 320,
      unit: 'piece',
      inStock: true,
      stock: 500,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Waterproof silicone sealant tube.',
      imageUrl: imgSealant,
      subcategoryId: 'adhesive-silicone-sealant',
      subcategoryName: 'Silicone Sealant'),
  Product(
      id: 'p19',
      name: 'LED Panel Light 12W',
      categoryId: 'lights',
      categoryName: 'Lights',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 450,
      mrp: 699,
      unit: 'piece',
      inStock: true,
      stock: 600,
      deliveryMins: 30,
      bestSeller: true,
      trending: true,
      description: 'Bright LED panel light, false ceiling ke liye.',
      imageUrl: imgCeilingFan,
      subcategoryId: 'lights-panel-light',
      subcategoryName: 'Panel Light'),
  Product(
      id: 'p20',
      name: 'LED Bulb 9W (Pack of 4)',
      categoryId: 'lights',
      categoryName: 'Lights',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 320,
      mrp: 499,
      unit: 'pack',
      inStock: true,
      stock: 800,
      deliveryMins: 30,
      bestSeller: false,
      trending: true,
      description: 'Energy saving LED bulbs, 1 saal warranty.',
      imageUrl: imgBulb,
      subcategoryId: 'lights-led-bulb',
      subcategoryName: 'LED Bulb'),
  Product(
      id: 'p21',
      name: 'Door Handle Set',
      categoryId: 'hardware',
      categoryName: 'Hardware & Fittings',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 680,
      mrp: 899,
      unit: 'set',
      inStock: true,
      stock: 250,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Premium door handle with lock set.',
      imageUrl: imgHandle,
      subcategoryId: 'hardware-door-handles',
      subcategoryName: 'Door Handles'),
  Product(
      id: 'p22',
      name: 'Hinges (Pack of 6)',
      categoryId: 'hardware',
      categoryName: 'Hardware & Fittings',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 360,
      mrp: 480,
      unit: 'pack',
      inStock: true,
      stock: 400,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Stainless steel door hinges.',
      imageUrl: imgHinge,
      subcategoryId: 'hardware-hinges',
      subcategoryName: 'Hinges'),
  Product(
      id: 'p23',
      name: 'Wash Basin',
      categoryId: 'sanitary',
      categoryName: 'Sanitary & Bath',
      supplierId: 'sup4',
      supplierName: 'City Tiles & Sanitary',
      price: 1850,
      mrp: 2600,
      unit: 'piece',
      inStock: true,
      stock: 60,
      deliveryMins: 30,
      bestSeller: true,
      trending: false,
      description: 'Ceramic wash basin, glossy white finish.',
      imageUrl: imgBasin,
      subcategoryId: 'sanitary-wash-basin',
      subcategoryName: 'Wash Basin'),
  Product(
      id: 'p24',
      name: 'Western Commode',
      categoryId: 'sanitary',
      categoryName: 'Sanitary & Bath',
      supplierId: 'sup4',
      supplierName: 'City Tiles & Sanitary',
      price: 5200,
      mrp: 7500,
      unit: 'piece',
      inStock: true,
      stock: 35,
      deliveryMins: 30,
      bestSeller: false,
      trending: true,
      description: 'One-piece western commode, soft close seat.',
      imageUrl: imgBathroom,
      subcategoryId: 'sanitary-western-commode',
      subcategoryName: 'Western Commode'),
  Product(
      id: 'p25',
      name: 'Waterproofing Chemical 20L',
      categoryId: 'waterproofing',
      categoryName: 'Water Proofing',
      supplierId: 'sup1',
      supplierName: 'Sharma Traders',
      price: 2100,
      mrp: 2700,
      unit: 'bucket',
      inStock: true,
      stock: 90,
      deliveryMins: 30,
      bestSeller: false,
      trending: true,
      description: 'Terrace aur bathroom waterproofing coating.',
      imageUrl: imgPaintBucket,
      subcategoryId: 'waterproofing-terrace-coating',
      subcategoryName: 'Terrace Coating'),
  Product(
      id: 'p26',
      name: 'Dr. Fixit Type Repair Kit',
      categoryId: 'waterproofing',
      categoryName: 'Water Proofing',
      supplierId: 'sup1',
      supplierName: 'Sharma Traders',
      price: 850,
      mrp: 1050,
      unit: 'kit',
      inStock: false,
      stock: 0,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Crack repair aur leakage band karne ki kit.',
      imageUrl: imgEpoxy,
      subcategoryId: 'waterproofing-crack-repair',
      subcategoryName: 'Crack Repair'),
  Product(
      id: 'p27',
      name: 'Cordless Drill Machine',
      categoryId: 'tools',
      categoryName: 'Tools',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 2990,
      mrp: 4500,
      unit: 'piece',
      inStock: true,
      stock: 45,
      deliveryMins: 30,
      bestSeller: true,
      trending: true,
      description: '12V cordless drill, 2 battery ke saath.',
      imageUrl: imgDrill,
      subcategoryId: 'tools-drill-machine',
      subcategoryName: 'Drill Machine'),
  Product(
      id: 'p28',
      name: 'Angle Grinder',
      categoryId: 'tools',
      categoryName: 'Tools',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 1850,
      mrp: 2600,
      unit: 'piece',
      inStock: true,
      stock: 70,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Heavy duty angle grinder, cutting ke liye.',
      imageUrl: imgGrinder,
      subcategoryId: 'tools-angle-grinder',
      subcategoryName: 'Angle Grinder'),
  Product(
      id: 'p29',
      name: 'Tile Grout 1kg',
      categoryId: 'tile-chemical',
      categoryName: 'Tile Chemical',
      supplierId: 'sup4',
      supplierName: 'City Tiles & Sanitary',
      price: 180,
      mrp: 240,
      unit: 'pack',
      inStock: true,
      stock: 700,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Tile joints ke liye waterproof grout.',
      imageUrl: imgTileAdhesive,
      subcategoryId: 'tile-chemical-tile-grout',
      subcategoryName: 'Tile Grout'),
  Product(
      id: 'p30',
      name: 'Tile Spacer (Pack of 100)',
      categoryId: 'tile-chemical',
      categoryName: 'Tile Chemical',
      supplierId: 'sup4',
      supplierName: 'City Tiles & Sanitary',
      price: 120,
      mrp: 180,
      unit: 'pack',
      inStock: true,
      stock: 1000,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Barabar tile gap ke liye spacers.',
      imageUrl: imgTiles,
      subcategoryId: 'tile-chemical-tile-spacer',
      subcategoryName: 'Tile Spacer'),
  Product(
      id: 'p31',
      name: 'Ceiling Fan 1200mm',
      categoryId: 'appliances',
      categoryName: 'Home Appliances',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 1650,
      mrp: 2400,
      unit: 'piece',
      inStock: true,
      stock: 110,
      deliveryMins: 30,
      bestSeller: true,
      trending: true,
      description: 'High speed ceiling fan, 2 saal warranty.',
      imageUrl: imgCeilingFan,
      subcategoryId: 'appliances-ceiling-fan',
      subcategoryName: 'Ceiling Fan'),
  Product(
      id: 'p32',
      name: 'Exhaust Fan',
      categoryId: 'appliances',
      categoryName: 'Home Appliances',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 950,
      mrp: 1400,
      unit: 'piece',
      inStock: true,
      stock: 90,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Kitchen/bathroom exhaust fan.',
      imageUrl: imgFan,
      subcategoryId: 'appliances-exhaust-fan',
      subcategoryName: 'Exhaust Fan'),
  Product(
      id: 'p33',
      name: 'Coarse Aggregate 20mm',
      categoryId: 'sand',
      categoryName: 'Sand',
      supplierId: 'sup3',
      supplierName: 'Singh Building Mart',
      price: 1400,
      mrp: 1650,
      unit: 'ton',
      inStock: true,
      stock: 300,
      deliveryMins: 30,
      bestSeller: false,
      trending: false,
      description: 'Concrete ke liye 20mm aggregate (gitti).',
      imageUrl: imgAggregate,
      subcategoryId: 'sand-coarse-aggregate',
      subcategoryName: 'Coarse Aggregate'),
  Product(
      id: 'p34',
      name: 'CPVC Pipe 1 inch',
      categoryId: 'plumbing',
      categoryName: 'Plumbing',
      supplierId: 'sup2',
      supplierName: 'Gupta Hardware',
      price: 310,
      mrp: 390,
      unit: 'piece',
      inStock: true,
      stock: 350,
      deliveryMins: 30,
      bestSeller: false,
      trending: true,
      description: 'Hot aur cold water ke liye CPVC pipe.',
      imageUrl: imgPipes,
      subcategoryId: 'plumbing-pipes-fittings',
      subcategoryName: 'Pipes & Fittings'),
];

/// Har main category ki subcategories (category screen ke left rail ke liye).
String subCategoryId(String categoryId, String name) =>
    '$categoryId-${name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}';

final Map<String, List<List<String>>> _subCategoryData =
    <String, List<List<String>>>{
  'cement': <List<String>>[
    <String>['OPC Cement', imgCementBags],
    <String>['PPC Cement', imgCement],
    <String>['White Cement', imgPlaster],
    <String>['Wall Putty', imgCement],
    <String>['POP & Gypsum', imgGypsum],
  ],
  'bricks': <List<String>>[
    <String>['Red Clay Bricks', imgBricks],
    <String>['AAC Blocks', imgAggregate],
    <String>['Fly Ash Bricks', imgBricks],
    <String>['Concrete Blocks', imgBricksWall],
    <String>['Paver Blocks', imgAggregate],
  ],
  'steel': <List<String>>[
    <String>['TMT Steel', imgSteel],
    <String>['MS Angle', imgGrinder],
    <String>['Steel Pipe', imgPipes],
    <String>['Binding Wire', imgWireSpool],
    <String>['Steel Sheet', imgSteel],
  ],
  'sand': <List<String>>[
    <String>['River Sand', imgSand],
    <String>['M-Sand', imgAggregate],
    <String>['Coarse Aggregate', imgAggregate],
    <String>['Fine Aggregate', imgSand],
    <String>['Stone Dust', imgAggregate],
  ],
  'paint': <List<String>>[
    <String>['Interior Paint', imgPaintBucket],
    <String>['Exterior Paint', imgPaintBrush],
    <String>['Wall Putty', imgCement],
    <String>['Primer', imgPrimerCan],
    <String>['Enamel Paint', imgPaint],
  ],
  'electrical': <List<String>>[
    <String>['Wires & Cables', imgWireSpool],
    <String>['Switches & Sockets', imgSwitch],
    <String>['MCB & DB', imgWireSpool],
    <String>['Lighting', imgBulb],
    <String>['Motor & Pumps', imgPipes],
  ],
  'plumbing': <List<String>>[
    <String>['Pipes & Fittings', imgPipesWall],
    <String>['Taps & Faucets', imgBasin],
    <String>['WC & Bath', imgBathroom],
    <String>['Showers & Basins', imgShower],
    <String>['Valves & Accessories', imgPipes],
  ],
  'tiles': <List<String>>[
    <String>['Floor Tiles', imgTiles],
    <String>['Wall Tiles', imgTiles],
    <String>['Bathroom Tiles', imgBathroom],
    <String>['Kitchen Tiles', imgTiles],
    <String>['Marble & Granite', imgBathroom],
  ],
  'building-materials': <List<String>>[
    <String>['Cement', imgCementBags],
    <String>['Bricks & Blocks', imgBricks],
    <String>['Steel', imgSteel],
    <String>['Sand & Aggregate', imgSand],
    <String>['Wall Putty & POP', imgPlaster],
  ],
  'plywood': <List<String>>[
    <String>['BWP Plywood', imgPlywood],
    <String>['Laminates', imgLaminate],
    <String>['MDF Board', imgMdf],
    <String>['Veneer', imgLaminate],
    <String>['Block Board', imgLaminate],
  ],
  'false-ceiling': <List<String>>[
    <String>['Gypsum Board', imgGypsum],
    <String>['POP Powder', imgCement],
    <String>['Ceiling Tiles', imgGypsum],
    <String>['Grid & Channel', imgSteel],
    <String>['Drywall Accessories', imgHandle],
  ],
  'adhesive': <List<String>>[
    <String>['Tile Adhesive', imgTileAdhesive],
    <String>['Silicone Sealant', imgSealant],
    <String>['Wood Adhesive', imgWoodGlue],
    <String>['Epoxy', imgEpoxy],
    <String>['PU Foam', imgSealant],
  ],
  'lights': <List<String>>[
    <String>['LED Bulb', imgBulb],
    <String>['Panel Light', imgCeilingFan],
    <String>['Ceiling Light', imgBulb],
    <String>['Wall Light', imgSwitch],
    <String>['Flood Light', imgFloodLight],
  ],
  'hardware': <List<String>>[
    <String>['Door Handles', imgHandle],
    <String>['Hinges', imgHinge],
    <String>['Locks', imgHandleClose],
    <String>['Drawer Channels', imgLaminate],
    <String>['Screws & Nails', imgScrews],
  ],
  'sanitary': <List<String>>[
    <String>['Wash Basin', imgBasin],
    <String>['Western Commode', imgBathroom],
    <String>['Faucets', imgPipesWall],
    <String>['Shower Set', imgShower],
    <String>['Bathroom Accessories', imgBathroom],
  ],
  'waterproofing': <List<String>>[
    <String>['Terrace Coating', imgPaintBucket],
    <String>['Bathroom Waterproofing', imgBathroom],
    <String>['Crack Repair', imgPlaster],
    <String>['Damp Proof', imgPrimerCan],
    <String>['Membrane', imgAggregate],
  ],
  'tools': <List<String>>[
    <String>['Drill Machine', imgDrill],
    <String>['Angle Grinder', imgGrinder],
    <String>['Hand Tools', imgGrinder],
    <String>['Measuring Tools', imgScrews],
    <String>['Safety Gear', imgBuildingSite],
  ],
  'tile-chemical': <List<String>>[
    <String>['Tile Grout', imgTileAdhesive],
    <String>['Tile Spacer', imgTiles],
    <String>['Tile Adhesive', imgTileAdhesive],
    <String>['Tile Cleaner', imgTiles],
    <String>['Epoxy Grout', imgEpoxy],
  ],
  'appliances': <List<String>>[
    <String>['Ceiling Fan', imgFan],
    <String>['Exhaust Fan', imgCeilingFan],
    <String>['Water Heater', imgGeyser],
    <String>['Air Cooler', imgAirCooler],
    <String>['Kitchen Chimney', imgHandle],
  ],
};

final List<SubCategory> demoSubCategories = <SubCategory>[
  for (final MapEntry<String, List<List<String>>> e in _subCategoryData.entries)
    for (final List<String> sub in e.value)
      SubCategory(
        id: subCategoryId(e.key, sub[0]),
        name: sub[0],
        categoryId: e.key,
        imageUrl: sub[1],
      ),
];

List<SubCategory> subCategoriesOf(String categoryId) => demoSubCategories
    .where((SubCategory s) => s.categoryId == categoryId)
    .toList();

const Map<String, double> _basePrice = <String, double>{
  'cement': 350,
  'bricks': 9,
  'steel': 55,
  'sand': 1500,
  'paint': 1200,
  'electrical': 450,
  'plumbing': 380,
  'tiles': 55,
  'building-materials': 350,
  'plywood': 1800,
  'false-ceiling': 550,
  'adhesive': 320,
  'lights': 399,
  'hardware': 420,
  'sanitary': 1450,
  'waterproofing': 1100,
  'tools': 1290,
  'tile-chemical': 220,
  'appliances': 1590,
};
const Map<String, String> _baseUnit = <String, String>{
  'cement': 'bag',
  'bricks': 'piece',
  'steel': 'kg',
  'sand': 'ton',
  'paint': 'bucket',
  'electrical': 'piece',
  'plumbing': 'piece',
  'tiles': 'sq ft',
  'building-materials': 'bag',
  'plywood': 'sheet',
  'false-ceiling': 'sheet',
  'adhesive': 'pack',
  'lights': 'piece',
  'hardware': 'set',
  'sanitary': 'piece',
  'waterproofing': 'bucket',
  'tools': 'piece',
  'tile-chemical': 'pack',
  'appliances': 'piece',
};

/// Har subcategory mein kam se kam ek product ho, isliye demo catalog
/// ke baaki products yahan se bante hain (real photo ke saath).
List<Product> _generatedProducts() {
  final Set<String> covered =
      _baseProducts.map((Product p) => p.subcategoryId).toSet();
  final List<Product> out = <Product>[];
  int i = 0;
  for (final SubCategory sub in demoSubCategories) {
    if (covered.contains(sub.id)) continue;
    final Category cat =
        demoCategories.firstWhere((Category c) => c.id == sub.categoryId);
    final Supplier sup = demoSuppliers[i % demoSuppliers.length];
    final double price =
        (_basePrice[sub.categoryId] ?? 499) * (1 + (i % 4) * 0.15);
    out.add(Product(
      id: 'gen-${sub.id}',
      name: '${sub.name} - Premium',
      categoryId: cat.id,
      categoryName: cat.name,
      supplierId: sup.id,
      supplierName: sup.name,
      price: price.roundToDouble(),
      mrp: (price * 1.3).roundToDouble(),
      unit: _baseUnit[sub.categoryId] ?? 'piece',
      inStock: true,
      stock: 250,
      deliveryMins: 30,
      imageUrl: sub.imageUrl,
      subcategoryId: sub.id,
      subcategoryName: sub.name,
      description: '${sub.name} - Splyzo Store se, 30 minute delivery.',
    ));
    i++;
  }
  return out;
}

/// Advance UI: brand naam aur pack-size variants (2 options wala feature).
const Map<String, String> _brandByCategory = <String, String>{
  'cement': 'BuildPro',
  'bricks': 'KilnFresh',
  'steel': 'SteelMax',
  'sand': 'RiverPure',
  'paint': 'ColorNest',
  'electrical': 'VoltEdge',
  'plumbing': 'FlowFit',
  'tiles': 'TileCraft',
  'building-materials': 'BuildPro',
  'plywood': 'WoodCore',
  'false-ceiling': 'CeilPro',
  'adhesive': 'BondX',
  'lights': 'LumaLite',
  'hardware': 'GripPro',
  'sanitary': 'BathLine',
  'waterproofing': 'DryShield',
  'tools': 'ToolForce',
  'tile-chemical': 'TileCraft',
  'appliances': 'HomeEase',
};

ProductVariant _v(
        String id, String label, double price, double mrp, String unit) =>
    ProductVariant(id: id, label: label, price: price, mrp: mrp, unit: unit);

/// Kam se kam 15 demo products par 2-3 pack-size variants.
final Map<String, List<ProductVariant>> _variantsByProductId =
    <String, List<ProductVariant>>{
  'p1': <ProductVariant>[
    _v('25kg', '25 kg Bag', 195, 215, 'bag'),
    _v('50kg', '50 kg Bag', 360, 395, 'bag')
  ],
  'p2': <ProductVariant>[
    _v('100pcs', '100 Pieces', 680, 850, 'pack'),
    _v('500pcs', '500 Pieces', 3250, 4200, 'pack'),
    _v('1000pcs', '1000 Pieces', 6300, 8500, 'pack')
  ],
  'p3': <ProductVariant>[
    _v('8mm', '8 mm Rod', 50, 58, 'kg'),
    _v('12mm', '12 mm Rod', 52, 60, 'kg'),
    _v('16mm', '16 mm Rod', 54, 62, 'kg')
  ],
  'p4': <ProductVariant>[
    _v('25kg', '25 kg Bag', 195, 220, 'bag'),
    _v('50kg', '50 kg Bag', 360, 410, 'bag')
  ],
  'p5': <ProductVariant>[
    _v('500kg', '500 kg', 950, 1100, 'pack'),
    _v('1ton', '1 Ton', 1800, 2100, 'ton'),
    _v('5ton', '5 Ton', 8500, 10000, 'pack')
  ],
  'p6': <ProductVariant>[
    _v('1l', '1 Litre', 320, 420, 'tin'),
    _v('4l', '4 Litre', 890, 1150, 'bucket'),
    _v('20l', '20 Litre', 2450, 3200, 'bucket')
  ],
  'p7': <ProductVariant>[
    _v('45m', '45 m Roll', 950, 1250, 'roll'),
    _v('90m', '90 m Roll', 1650, 2100, 'roll')
  ],
  'p8': <ProductVariant>[
    _v('3inch', '3 inch Pipe', 340, 430, 'piece'),
    _v('4inch', '4 inch Pipe', 420, 540, 'piece'),
    _v('6inch', '6 inch Pipe', 690, 860, 'piece')
  ],
  'p9': <ProductVariant>[
    _v('box4', 'Box of 4 Tiles', 760, 980, 'box'),
    _v('box10', 'Box of 10 Tiles', 1800, 2350, 'box')
  ],
  'p10': <ProductVariant>[
    _v('50pcs', '50 Blocks', 2600, 3200, 'pack'),
    _v('100pcs', '100 Blocks', 5100, 6400, 'pack')
  ],
  'p12': <ProductVariant>[
    _v('20kg', '20 kg Bag', 520, 640, 'bag'),
    _v('40kg', '40 kg Bag', 950, 1180, 'bag')
  ],
  'p13': <ProductVariant>[
    _v('12mm', '12 mm Sheet', 2150, 2700, 'sheet'),
    _v('18mm', '18 mm Sheet', 2850, 3550, 'sheet')
  ],
  'p16': <ProductVariant>[
    _v('10kg', '10 kg Bag', 170, 220, 'bag'),
    _v('25kg', '25 kg Bag', 380, 470, 'bag')
  ],
  'p17': <ProductVariant>[
    _v('10kg', '10 kg Bag', 290, 370, 'bag'),
    _v('20kg', '20 kg Bag', 520, 660, 'bag')
  ],
  'p19': <ProductVariant>[
    _v('9w', '9 Watt', 340, 480, 'piece'),
    _v('12w', '12 Watt', 450, 620, 'piece'),
    _v('18w', '18 Watt', 620, 840, 'piece')
  ],
  'p20': <ProductVariant>[
    _v('pack2', 'Pack of 2', 180, 260, 'pack'),
    _v('pack4', 'Pack of 4', 320, 460, 'pack'),
    _v('pack10', 'Pack of 10', 720, 1050, 'pack')
  ],
  'p25': <ProductVariant>[
    _v('5l', '5 Litre', 620, 790, 'bucket'),
    _v('20l', '20 Litre', 2100, 2700, 'bucket')
  ],
  'p29': <ProductVariant>[
    _v('1kg', '1 kg Pack', 180, 240, 'pack'),
    _v('5kg', '5 kg Pack', 780, 1020, 'pack')
  ],
  'p33': <ProductVariant>[
    _v('500kg', '500 kg', 750, 900, 'pack'),
    _v('1ton', '1 Ton', 1400, 1650, 'ton')
  ],
  'p34': <ProductVariant>[
    _v('half', '1/2 inch Pipe', 165, 210, 'piece'),
    _v('1inch', '1 inch Pipe', 310, 390, 'piece'),
    _v('15inch', '1.5 inch Pipe', 455, 570, 'piece')
  ],
};

Product _withAdvance(Product p) {
  double dist = 0;
  for (final Supplier sup in demoSuppliers) {
    if (sup.id == p.supplierId) dist = sup.distanceKm;
  }
  return p.copyWith(
    brand: _brandByCategory[p.categoryId] ?? 'Splyzo Select',
    variants: _variantsByProductId[p.id] ?? p.variants,
    supplierDistanceKm: dist,
  );
}

final List<Product> demoProducts = <Product>[
  ..._baseProducts.map(_withAdvance),
  ..._generatedProducts().map(_withAdvance),
];

const List<ExpertService> demoServices = <ExpertService>[
  ExpertService(
      id: 'svc-plumber',
      name: 'Plumber',
      hindiName: 'Plumber - nal, pipe, leakage',
      visitCharge: 299,
      dayRate: 900,
      rating: 4.7,
      description: 'Leakage repair, nal fitting, bathroom plumbing.'),
  ExpertService(
      id: 'svc-electrician',
      name: 'Electrician',
      hindiName: 'Electrician - wiring, switch, fan',
      visitCharge: 249,
      dayRate: 850,
      rating: 4.8,
      description: 'Wiring, switch board, fan aur light fitting.'),
  ExpertService(
      id: 'svc-painter',
      name: 'Painter',
      hindiName: 'Painter - ghar ki painting',
      visitCharge: 199,
      dayRate: 800,
      rating: 4.6,
      description: 'Interior/exterior painting, putty aur primer.'),
  ExpertService(
      id: 'svc-mason',
      name: 'Mason (Raj Mistri)',
      hindiName: 'Raj Mistri - chunai, plaster',
      visitCharge: 349,
      dayRate: 1000,
      rating: 4.7,
      description: 'Brick work, plaster, flooring aur repair.'),
  ExpertService(
      id: 'svc-carpenter',
      name: 'Carpenter',
      hindiName: 'Carpenter - lakdi ka kaam',
      visitCharge: 299,
      dayRate: 950,
      rating: 4.6,
      description: 'Door, wardrobe, furniture repair aur fitting.'),
  ExpertService(
      id: 'svc-tile',
      name: 'Tile Mistri',
      hindiName: 'Tile Mistri - tile lagana',
      visitCharge: 299,
      dayRate: 900,
      rating: 4.8,
      description: 'Floor/wall tile fitting, grout aur finishing.'),
];

const List<OrderModel> demoOrders = <OrderModel>[
  OrderModel(
      id: 'SPZ-10248',
      title: 'Premium Cement + Red Clay Bricks',
      total: 1070,
      status: 'CONFIRMED',
      address: 'Lal Bazar',
      dateLabel: '23 Nov 2026',
      itemTypes: 2),
  OrderModel(
      id: 'SPZ-10197',
      title: 'TMT Steel Rebar',
      total: 2600,
      status: 'DELIVERED',
      address: 'Lal Bazar',
      dateLabel: 'Illustrative history',
      itemTypes: 1),
];
