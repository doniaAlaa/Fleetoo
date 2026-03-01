import 'package:azz/view/controllers/product_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductScreens extends StatelessWidget {
  const ProductScreens({super.key});

  @override
  Widget build(BuildContext context) {

    ProductController controller = Get.put(ProductController());
    controller.getProducts(context);
    print('rrrrrr${controller.productsList.length}');
    return Scaffold(
      body: Obx((){
        return ListView.builder(
            shrinkWrap: true,
            itemCount: controller.productsList.length,
            itemBuilder: (context,index){
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.blueAccent),
                      borderRadius: BorderRadius.all(Radius.circular(10))
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(controller.productsList[index].title??'mm'),
                    )),
              );
            });
      })
    );
  }
}
