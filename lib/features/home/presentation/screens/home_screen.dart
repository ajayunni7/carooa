import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/home/presentation/widgets/category_items.dart';
import 'package:caracess/features/home/presentation/widgets/deals_for_you_list.dart';
import 'package:caracess/features/home/presentation/widgets/h_product_list.dart';
import 'package:caracess/features/home/presentation/widgets/home_carousel.dart';
import 'package:caracess/features/home/presentation/widgets/product_list_grid.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Container(
                  color: AppColors.bgColor,
                  height: SizeConfig.width(350),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.person_2_outlined,
                            color: AppColors.primary,
                          ),
                          Row(
                            children: [
                              Icon(Icons.location_on, color: AppColors.primary),
                              SizedBox(width: SizeConfig.width(8)),
                              Icon(
                                Icons.notifications,
                                color: AppColors.primary,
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
              SizedBox(height: SizeConfig.width(5)),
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
              Padding(
                padding: EdgeInsets.only(left: SizeConfig.width(14)),
                child: Container(
                  color: AppColors.bgColor,
                  height: SizeConfig.width(240),
                  child: SizedBox(
                    height: SizeConfig.width(100),
                    child: DealsForYouList(),
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.width(20)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pickup Where You Left off',
                      style: AppTextStyles.heading,
                    ),
                    Text('See All', style: AppTextStyles.headingp),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Container(
                color: AppColors.bgColor,
                height: SizeConfig.width(200),
                child: HProductList(),
              ),
              Container(
                color: AppColors.bgColor,
                height: SizeConfig.width(200),
                child: ProductGridList(products: products),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
