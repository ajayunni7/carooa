import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/home/presentation/widgets/category_items.dart';
import 'package:caracess/features/home/presentation/widgets/home_carousel.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  final List<Map<String, String>> categories = const [
    {'label': 'Interior', 'image': 'assets/images/interior.png'},
    {'label': 'Exterior', 'image': 'assets/images/exterior.png'},
    {'label': 'Electronics', 'image': 'assets/images/electronics.png'},
    {'label': 'Cleaning', 'image': 'assets/images/cleaning.png'},
    {'label': 'Performance', 'image': 'assets/images/perfomance.png'},
  ];
  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.only(
            left: SizeConfig.width(16),
            right: SizeConfig.width(16),
          ),
          child: Column(
            children: [
              SizedBox(height: SizeConfig.width(42)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(Icons.person_2_outlined, color: AppColors.primary),

                  Row(
                    children: [
                      Icon(Icons.location_on, color: AppColors.primary),
                      SizedBox(width: SizeConfig.width(8)),
                      Icon(Icons.notifications, color: AppColors.primary),
                    ],
                  ),
                ],
              ),
              SizedBox(height: SizeConfig.width(42)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Categories', style: AppTextStyles.heading),
                  Text('See All', style: AppTextStyles.headingp),
                ],
              ),
              SizedBox(height: SizeConfig.width(10)),
              SizedBox(
                height: SizeConfig.width(82),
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
              SizedBox(height: SizeConfig.width(10)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Deals For You', style: AppTextStyles.heading),
                  Text('See All', style: AppTextStyles.headingp),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
