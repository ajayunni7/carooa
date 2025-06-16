import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/shared/widgets/grey_card.dart';
import 'package:caracess/shared/widgets/promo_carousel.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('AutoParts', style: TextStyle(color: Colors.white)),
        actions: const [
          Icon(Icons.shopping_cart, color: Colors.white),
          SizedBox(width: 12),
        ],
        leading: const Icon(Icons.menu, color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: SizeConfig.height(100),
              width: SizeConfig.screenWidth,
              color: Colors.black,
              child: Padding(
                padding: EdgeInsets.all(SizeConfig.width(20)),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Search parts, brands, models..",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey[200],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
            GreyCard(
              child: Column(
                children: [
                  const Text(
                    "Select the car maker, model and production date of your cr or find the needed parts by number plate",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {},
                          child: const Text(
                            "Search by car\n",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {},
                          child: const Text(
                            "Search by number \n plate",
                            style: TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            PromoCarousel(),
            SizedBox(height: SizeConfig.height(10)),
            Padding(
              padding: const EdgeInsets.only(right: 80),
              child: Text(
                'Why Choose Aftermarket Products',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            GreyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified),
                  SizedBox(height: SizeConfig.height(10)),
                  Text(
                    'Original Products',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: SizeConfig.height(10)),
                  Text(
                    'We offer original and aftermarket spare parts for reliable vehicle or machinery maintenance. Choose OEM for guaranteed fit or cost-effective alternatives that meet industry standards.',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
