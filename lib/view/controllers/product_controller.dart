import 'package:azz/constants/dio_client.dart';
import 'package:azz/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductController extends GetxController{

  RxList<Product> productsList = <Product>[].obs;

  getProducts(BuildContext context) async{
    // newOrdersLoading.value = true;
    await DioClient().getAPI(
      'https://api.escuelajs.co/api/v1/products',

    ).then((result) async {
        productsList.clear();
        List<dynamic> data = result;
        // print('nnnnnnnnnnnn${data.length}');


        try{
          data.forEach((e){

            productsList.add(Product.fromJson(e));
            print("vvvvvvvvvvvv${productsList}");
          });

        }catch(e){
          print(',,,,,,,,,,,,,${e}');
        }




      // newOrdersLoading.value = false;
    }).catchError((e){
      // newOrdersLoading.value = false;
      // newOrderHasError.value = true;
      // ApiErrorHandler.handle(
      //   error: e,
      //   context: context,
      // );
      //

    });
  }

}