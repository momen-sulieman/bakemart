import 'package:bakemart/core/network/response_result.dart';
import 'package:bakemart/core/shared/models/storage_helper.dart';
import 'package:bakemart/core/shared/models/storage_item_model.dart';
import 'package:bakemart/core/shared/models/storage_model.dart';
import 'package:bakemart/features/home/tabs/market_tab/data/market_tab_repo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/shared/models/packing_model.dart';
import '../../../../../../core/shared/models/storage_process_model.dart';

part 'market_tab_state.dart';

class MarketTabCubit extends Cubit<MarketTabState> {
  final MarketTabRepo _repo;

  MarketTabCubit(this._repo) : super(MarketTabInitial()) {
    init();
  }

  List<StorageModel> allStorages = [
    StorageModel(
      branchId: "1",
      branchName: "october",
      branchNumber: 1,
      ownerId: "11",
      storageName: "Momen",
      storageLat: 29.9627969758573,
      storageLng: 30.9436719287647,
      items: [
        StorageItemModel(
          id: "",
          nameEn: "Fine flour",
          nameAr: "دقيق فاخر",
          cardNumber: 1,
          packings: [
            PackingModel(
              biggerUnit: 'sack',
              smallerUnit: 'g',
              quantity: 50000,
              smallPerBig: 1,
            ),
            PackingModel(
              biggerUnit: 'sack',
              smallerUnit: 'g',
              quantity: 25000,
              smallPerBig: 1,
            ),
            PackingModel(
              biggerUnit: 'pack',
              smallerUnit: 'g',
              quantity: 10000,
              smallPerBig: 1,
            ),
            PackingModel(
              biggerUnit: 'pack',
              smallerUnit: 'g',
              quantity: 5000,
              smallPerBig: 1,
            ),
            PackingModel(
              biggerUnit: 'pack',
              smallerUnit: 'g',
              quantity: 1000,
              smallPerBig: 1,
            ),
          ],
        ),
      ],
    ),
    StorageModel(
      branchId: "2",
      branchName: "october",
      branchNumber: 1,
      ownerId: "22",
      storageName: "lula",
      storageLat: 29.9627969758573,
      storageLng: 30.9436719287647,
    ),
    StorageModel(
      branchId: "3",
      branchName: "october",
      branchNumber: 1,
      ownerId: "33",
      storageName: "jido",
      storageLat: 29.9627969758573,
      storageLng: 30.9436719287647,
    ),
    StorageModel(
      branchId: "4",
      branchName: "october",
      branchNumber: 1,
      ownerId: "44",
      storageName: "ali",
      storageLat: 29.9627969758573,
      storageLng: 30.9436719287647,
    ),
    StorageModel(
      branchId: "5",
      branchName: "hrm",
      branchNumber: 1,
      ownerId: "44",
      storageName: "ali",
      storageLat: 29.9627969758573,
      storageLng: 30.9436719287647,
    ),
  ];
  List<StorageModel> myStorages = [
    StorageModel(
      branchId: "1",
      branchName: "october",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "2",
      branchName: "haram",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "3",
      branchName: "faisal",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "4",
      branchName: "dokki",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "5",
      branchName: "nasr",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "6",
      branchName: "heliopolis",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "7",
      branchName: "giza",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "8",
      branchName: "shubra",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "9",
      branchName: "dokki",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "10",
      branchName: "nasr",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "11",
      branchName: "heliopolis",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "12",
      branchName: "giza",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
    StorageModel(
      branchId: "13",
      branchName: "shubra",
      items: [
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "Flour",
        //   nameAr: "دقيق",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
        // StorageItemModel(
        //   id: '',
        //   cardNumber: 0,
        //   nameEn: "yeast",
        //   nameAr: "خميرة",
        //   quantity: [
        //     PackingModel(
        //         biggerUnit: "carton",
        //         smallerUnit: "pack",
        //         smallPerBig: 6,
        //         weight: 600,
        //         quantity: 2
        //     ),
        //     PackingModel(
        //         biggerUnit: "pack",
        //         smallerUnit: "sachet",
        //         smallPerBig: 20,
        //         weight: 100,
        //         quantity: 12
        //     ),
        //   ],
        //   packings: [
        //     PackingModel(
        //       biggerUnit: "carton",
        //       smallerUnit: "pack",
        //       smallPerBig: 6,
        //       weight: 600,
        //     ),
        //     PackingModel(
        //       biggerUnit: "pack",
        //       smallerUnit: "sachet",
        //       smallPerBig: 20,
        //       weight: 100,
        //     ),
        //   ],
        // ),
      ],
    ),
  ];
  List<StorageModel> editableMyStorages = [
    StorageModel(
      branchId: "",
      ownerId: "",
      storageName: "momen",
      branchName: "october",
      branchNumber: 1,
      storageLat: 29.9627969758573,
      storageLng: 30.9436719287647,
    ),
  ];
  List<StorageProcessModel> myStoragesRecords = [];
  List<StorageItemModel> allItems = [];
  String? myShopViewedBranch;
  bool viewSuppliers = true;
  bool editMode = false;
  bool storageUpdated = false;
  final Map<String, TextEditingController> _packingControllers = {};
  bool isUpdatingStorage = false;

  List<StorageModel> _copyStorages(List<StorageModel> source) => source
      .map((s) => s.copyWith(items: List<StorageItemModel>.of(s.items)))
      .toList();

  bool isItemSelected(String branchId, String itemId) {
    final StorageModel? storage = editableMyStorages
        .where((s) => s.branchId == branchId)
        .firstOrNull;
    return storage?.items.any((i) => i.id == itemId) ?? false;
  }

  void addItemToStorage(String branchId, StorageItemModel item) {
    final int index = editableMyStorages.indexWhere(
      (s) => s.branchId == branchId,
    );
    if (index == -1) return;
    final StorageModel storage = editableMyStorages[index];
    final List<StorageItemModel> items = List<StorageItemModel>.of(
      storage.items ?? [],
    );
    if (items.any((i) => i.id == item.id)) return;
    items.add(item);
    editableMyStorages[index] = storage.copyWith(items: items);
    checkUpdate();
  }

  void removeItemFromStorage(String branchId, String itemId) {
    final int index = editableMyStorages.indexWhere(
      (s) => s.branchId == branchId,
    );
    if (index == -1) return;
    final StorageModel storage = editableMyStorages[index];
    final List<StorageItemModel> items = List<StorageItemModel>.of(
      storage.items ?? [],
    );
    items.removeWhere((i) => i.id == itemId);
    editableMyStorages[index] = storage.copyWith(items: items);
    checkUpdate();
  }

  bool _sameItems(List<StorageModel> a, List<StorageModel> b) {
    if (a.length != b.length) return false;
    for (final StorageModel original in a) {
      final StorageModel? other = b
          .where((s) => s.branchId == original.branchId)
          .firstOrNull;
      if (other == null) return false;
      final Set<String> originalIds = (original.items ?? [])
          .map((i) => i.id)
          .toSet();
      final Set<String> otherIds = (other.items ?? []).map((i) => i.id).toSet();
      if (originalIds.length != otherIds.length ||
          !originalIds.containsAll(otherIds)) {
        return false;
      }
    }
    return true;
  }

  void checkUpdate() {
    storageUpdated = !_sameItems(myStorages, editableMyStorages);
    if (state is MarketTabSuccess) {
      emit(MarketTabEditUpdated());
    }
  }

  Future<void> updateStorages() async {
    isUpdatingStorage = true;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
    final updateResponse = await _repo.updateStorages(editableMyStorages);
    if (updateResponse is SuccessResponse<bool>) {
      final allStoragesResponse = await _repo.fetchStorages();
      if (allStoragesResponse is SuccessResponse<List<StorageModel>> &&
          allStoragesResponse.data.isNotEmpty) {
        allStorages = allStoragesResponse.data;
      }
      final myStoragesResponse = await _repo.fetchMyStorages();
      if (myStoragesResponse is SuccessResponse<List<StorageModel>> &&
          myStoragesResponse.data.isNotEmpty) {
        myStorages = myStoragesResponse.data;
      }
    }
    editableMyStorages = _copyStorages(myStorages);
    storageUpdated = false;
    isUpdatingStorage = false;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  Future<void> setEditMode(bool status) async {
    if (isUpdatingStorage) return;
    if (status) {
      editableMyStorages = _copyStorages(myStorages);
      storageUpdated = false;
      editMode = true;
      if (state is MarketTabSuccess) {
        emit(MarketTabSuccess());
      }
      return;
    }
    if (storageUpdated) {
      await updateStorages();
    }
    editMode = false;
    storageUpdated = false;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  TextEditingController packingControllerFor(String key) {
    return _packingControllers.putIfAbsent(key, () => TextEditingController());
  }

  final Map<String, ExpansibleController> _controllers = {};
  final Map<String, bool> _expandedGroups = {};

  ExpansibleController controllerFor(String title) {
    return _controllers.putIfAbsent(title, () => ExpansibleController());
  }

  bool isGroupExpanded(String title) => _expandedGroups[title] ?? true;

  bool get anyExpanded =>
      StorageHelper.groups.any((group) => isGroupExpanded(group.title));

  void groupExpansionChanged(String title, bool expanded) {
    _expandedGroups[title] = expanded;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  void toggleAll() {
    final bool shouldExpand = !anyExpanded;
    for (final group in StorageHelper.groups) {
      final controller = controllerFor(group.title);
      if (shouldExpand) {
        controller.expand();
      } else {
        controller.collapse();
      }
      _expandedGroups[group.title] = shouldExpand;
    }
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  Future<void> init() async {
    emit(MarketTabLoading());
    final allItemsResponse = await _repo.fetchAllItems();
    if (allItemsResponse is SuccessResponse<List<StorageItemModel>>) {
      allItems = allItemsResponse.data;
    } else {
      emit(MarketTabFailure("Fetching failed"));
    }
    final allStoragesResponse = await _repo.fetchStorages();
    if (allStoragesResponse is SuccessResponse<List<StorageModel>> &&
        allStoragesResponse.data.isNotEmpty) {
      allStorages = allStoragesResponse.data;
    } else {
      emit(MarketTabFailure("Fetching failed"));
    }
    final myStoragesResponse = await _repo.fetchMyStorages();
    if (myStoragesResponse is SuccessResponse<List<StorageModel>> &&
        myStoragesResponse.data.isNotEmpty) {
      myStorages = myStoragesResponse.data;
      editableMyStorages = _copyStorages(myStorages);
      final recordsResponse = await _repo.fetchMyStoragesRecords();
      if (recordsResponse is SuccessResponse<List<StorageProcessModel>> &&
          recordsResponse.data.isNotEmpty) {
        myStoragesRecords = recordsResponse.data;
      }
    }
    emit(MarketTabSuccess());
  }

  void switchView(int index) {
    if (index == 0) {
      viewSuppliers = true;
    } else {
      viewSuppliers = false;
    }
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  final Map<String, bool> _myShopExpandedGroups = {};

  bool isMyShopGroupExpanded(String title) =>
      _myShopExpandedGroups[title] ?? true;

  bool get myShopAnyExpanded =>
      StorageHelper.groups.any((group) => isMyShopGroupExpanded(group.title));

  void myShopGroupExpansionChanged(String title, bool expanded) {
    _myShopExpandedGroups[title] = expanded;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  void toggleAllMyShop() {
    final bool shouldExpand = !myShopAnyExpanded;
    for (final group in StorageHelper.groups) {
      _myShopExpandedGroups[group.title] = shouldExpand;
    }
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  StorageModel? get myShopStorage {
    if (myStorages.isEmpty) return null;
    return myStorages.firstWhere(
      (storage) => storage.branchId == myShopViewedBranch,
      orElse: () => myStorages.first,
    );
  }

  void myShopBranchChanged(String branchId) {
    myShopViewedBranch = branchId;
    if (state is MarketTabSuccess) {
      emit(MarketTabSuccess());
    }
  }

  @override
  Future<void> close() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final controller in _packingControllers.values) {
      controller.dispose();
    }
    return super.close();
  }
}
