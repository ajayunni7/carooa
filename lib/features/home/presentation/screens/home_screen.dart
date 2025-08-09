import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/home/presentation/widgets/category_items.dart';
import 'package:caracess/features/home/presentation/widgets/deal_product_card.dart';
import 'package:caracess/features/home/presentation/widgets/deals_for_you_list.dart';
import 'package:caracess/features/home/presentation/widgets/h_product_list.dart';
import 'package:caracess/features/home/presentation/widgets/home_carousel.dart';
import 'package:caracess/features/home/presentation/widgets/product_list_grid.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  HomeScreen({super.key});
  final List<Map<String, String>> categories = const [
    {'label': 'Interior', 'image': 'assets/images/interior.png'},
    {'label': 'Exterior', 'image': 'assets/images/exterior.png'},
    {'label': 'Electronics', 'image': 'assets/images/electronics.png'},
    {'label': 'Cleaning', 'image': 'assets/images/cleaning.png'},
    {'label': 'Performance', 'image': 'assets/images/perfomance.png'},
  ];
  final List<Map<String, String>> products = [
    {
      "image": "assets/images/fbp.png",
      "title": "Front Brake Pads",
      "subtitle": "Creta 2019–2023",
    },
    {
      "image": "assets/images/ledhead.png",
      "title": "LED Headlight",
      "subtitle": "Bulb H7 Type (Pair)",
    },
    {
      "image": "assets/images/af.png",
      "title": "Air Filter",
      "subtitle": "Hyundai Creta",
    },
    {
      "image": "assets/images/ts.png",
      "title": "Touch Screens",
      "subtitle": "9-inch display",
    },
    {
      "image": "assets/images/mi.png",
      "title": "Mirror Indicator",
      "subtitle": "Chrome Finish",
    },
    {
      "image": "assets/images/awf.png",
      "title": "All-Weather Floor",
      "subtitle": "Creta's floor profile",
    },
    // Add more...
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    SizeConfig.init(context);
    final auth = ref.watch(authProvider);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: SizeConfig.width(20)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Container(
                  //FirstPortion
                  height: SizeConfig.width(360),
                  color: AppColors.bgColor,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (auth.isAuthenticated) {
                                context.push('/profile-screen');
                              } else {
                                context.push('/login');
                              }
                            },
                            child: Icon(
                              color: AppColors.primary,
                              PhosphorIcons.user(),
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => context.push('/wishlist'),
                                child: Icon(
                                  color: AppColors.primary,
                                  PhosphorIcons.heart(),
                                ),
                              ),
                              SizedBox(width: SizeConfig.width(8)),
                              GestureDetector(
                                onTap: () => context.push('/notification'),
                                child: PhosphorIcon(
                                  color: AppColors.primary,
                                  PhosphorIcons.bell(),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: SizeConfig.width(20)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Categories', style: AppTextStyles.heading),
                          Text('See All', style: AppTextStyles.headingp),
                        ],
                      ),
                      SizedBox(height: SizeConfig.width(10)),
                      SizedBox(
                        height: SizeConfig.width(90),
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            return CategoryItem(
                              label: category['label']!,
                              imagePath: category['image']!,
                              onTap: () {
                                // Handle tap on category (filter, navigate, etc.)
                                print('Tapped on ${category['label']}');
                              },
                            );
                          },
                        ),
                      ),
                      SizedBox(height: SizeConfig.width(10)),
                      const HomeCarousel(),
                    ],
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Deals For You', style: AppTextStyles.heading),
                    Text('See All', style: AppTextStyles.headingp),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              // ✅ FIXED: Deals For You section
              Container(
                height: SizeConfig.width(220),
                padding: EdgeInsets.symmetric(vertical: 8),
                color: AppColors.bgColor,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.only(left: 14, right: 14),
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: EdgeInsets.only(right: index == 2 ? 0 : 12),
                      child: Material(
                        color: Colors.transparent,
                        child: DealProductCard(
                          imagePath: 'assets/images/steering.png',
                          title: 'ABC Steering wheel',
                          subtitle: 'ABC Steering wheel',
                          offerText: "50% off",
                          onAdd: () {},
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pickup Where You Left Off',
                      style: AppTextStyles.heading,
                    ),
                    Text('See All', style: AppTextStyles.headingp),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Container(
                //HorizontalList
                height: SizeConfig.width(300),
                color: AppColors.bgColor,
                child: HProductList(),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Smart Picks For Your Garage',
                      style: AppTextStyles.heading,
                    ),
                    Text('See All', style: AppTextStyles.headingp),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Container(
                //GridList
                height: SizeConfig.width(350),
                color: AppColors.bgColor,
                child: ProductGridList(products: products),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Big Savings', style: AppTextStyles.heading),
                    Text('See All', style: AppTextStyles.headingp),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              // ✅ FIXED: Big Savings section
              Container(
                height: SizeConfig.width(250),
                padding: EdgeInsets.symmetric(vertical: 8),
                color: AppColors.bgColor,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.only(left: 14, right: 14),
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: EdgeInsets.only(right: index == 2 ? 0 : 12),
                      child: Material(
                        color: Colors.transparent,
                        child: DealProductCard(
                          imagePath: 'assets/images/steering.png',
                          title: 'ABC Steering wheel',
                          subtitle: 'ABC Steering wheel',
                          offerText: "50% off",
                          onAdd: () {},
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: SizeConfig.width(20)),
            ],
          ),
        ),
      ),
    );
  }
}
