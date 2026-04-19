import 'package:dio/dio.dart';

class ApiService {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: "http://192.168.0.136:5000",
    ),
  );

  static Future<List<dynamic>> getProducts() async {
    var res = await dio.get("/products");
    return res.data;
  }

  static Future postOrder(Map data) async {
    return await dio.post("/orders", data: data);
  }
}