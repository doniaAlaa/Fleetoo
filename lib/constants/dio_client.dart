import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:azz/constants/failer_handler.dart';
import 'package:dio/dio.dart';

class DioClient {
  static final DioClient _singleton = DioClient._internal();

  // Public factory constructor for singleton
  factory DioClient() => _singleton;
  late Dio _dio;


  // Private constructor for singleton
  DioClient._internal() {

    _dio = Dio(BaseOptions(
      // baseUrl: Urls.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      // headers:{
      //   'Authorization': 'Bearer YOUR_ACCESS_TOKEN',
      // }
    ));
    _initializeInterceptors();
  }




  // Initialize Interceptors
  void _initializeInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(

      onRequest: (options, handler) async{
        // final secureStorage = SecureStorageService();
        // String? accessToken = await secureStorage.read(userToken);
        // print('...........${accessToken}');
        // options.headers['Authorization'] = 'Bearer $accessToken';
        // // options.headers['Content-Type'] = 'application/json';
        // options.headers['Accept'] = 'application/json';

        print('Requesting: ${options.method} ${options.uri}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('Response Status:  ${response.statusCode}');
        print('Response :  ${response.data}');

        return handler.next(response);
      },
      onError: (DioException exception, handler) async {
        print(exception.message);
        final failure = _handleException(exception);

        return handler.reject(
          exception.copyWith(error: failure),
          // force rejection immediately
        );

        // _handleException(exception);
        // return handler.next(exception);
      },
    ));
  }

  // prevent the same request from being made repeatedly within a short timeframe. _debouncedRequest wraps the main request with a Timer, adding a slight delay.
  Timer? _debounceTimer;
  CancelToken? _cancelToken;

  // Future<dynamic> _debouncedRequest(Future<Response<dynamic>> Function() request) async {
  //   _debounceTimer?.cancel();
  //   _cancelToken?.cancel();
  //
  //   _cancelToken = CancelToken();
  //   Completer<dynamic> completer = Completer();
  //
  //   _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
  //     try {
  //       final response = await request();
  //       completer.complete(jsonDecode(response.toString()));
  //     } on DioException catch (e) {
  //       print(e);
  //       completer.complete(e.response != null ? jsonDecode(e.response.toString()) : null);
  //     } catch (e) {
  //       completer.complete(null);
  //     }
  //   });
  //
  //   return completer.future;
  // }

  Future<dynamic> _debouncedRequest(Future<Response<dynamic>> Function() request) async {
    _debounceTimer?.cancel();
    _cancelToken?.cancel();

    _cancelToken = CancelToken();
    Completer<dynamic> completer = Completer();

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      try {
        final response = await request();
        completer.complete(response.data);
      } on DioException catch (e) {
        completer.completeError(e); // Will be handled in UI
      } on SocketException catch (_) {
        // Host unreachable or no internet
        final exception = DioException(
          requestOptions: RequestOptions(path: ""),
          type: DioExceptionType.connectionError,
          error: Failure(
            title: "Network Error",
            message: "Couldn't connect to the server. Please check your internet or try again later.",
          ),
        );
        completer.completeError(exception);
      } catch (e) {
        completer.completeError(
          DioException(
            requestOptions: RequestOptions(path: ""),
            error: Failure(title: "Unexpected Error", message: e.toString()),
          ),
        );
      }
    });

    return completer.future;
  }

// Public GET method with debouncing
  @override
  Future<dynamic> getAPI(String path) async {
    // final secureStorage = SecureStorageService();

    // String? accessToken = await secureStorage.read(userToken);
    return await _debouncedRequest(() => _dio.get(
      path, cancelToken: _cancelToken,
      options: Options(
          headers: {
            // 'Authorization': 'Bearer $accessToken',
            // 'Content-Type': 'application/json',
            'Accept': 'application/json',


          }
      ),
    ));
  }

  @override
  Future<dynamic> postAPI(String path, dynamic data) async {
    // final secureStorage = SecureStorageService();
    // String? accessToken = await secureStorage.read(userToken);
    // print('token:::::$accessToken');
    return await _debouncedRequest(() => _dio.post(
        options: Options(
            headers: {
              // 'Authorization': 'Bearer $accessToken',
              // 'Content-Type': 'application/json',
              'Accept': 'application/json',


            }
        ),
        path, data: data, cancelToken: _cancelToken));
  }

  @override
  Future<dynamic> putAPI(String path, dynamic data) async {
    // final secureStorage = SecureStorageService();
    // String? accessToken = await secureStorage.read(userToken);
    // print('token:::::$accessToken');
    return await _debouncedRequest(() => _dio.put(
        options: Options(
            headers: {
              // 'Authorization': 'Bearer $accessToken',
              // 'Content-Type': 'application/json',
              'Accept': 'application/json',


            }
        ),
        path, data: data, cancelToken: _cancelToken));
  }

  @override
  Future<dynamic> deleteAPI(String path,) async {
    // final secureStorage = SecureStorageService();
    // String? accessToken = await secureStorage.read(userToken);
    // print('token:::::$accessToken');
    return await _debouncedRequest(() => _dio.delete(
        options: Options(
            headers: {
              // 'Authorization': 'Bearer $accessToken',
              'Accept': 'application/json',


            }
        ),
        path, cancelToken: _cancelToken));
  }

  // void _handleException(DioException exception) {
  //   print('STATUS CODE: ${exception.response?.statusCode}');
  //   if (exception.type == DioExceptionType.connectionTimeout) {
  //     print('Connection timeout occurred');
  //
  //   } else if (exception.type == DioExceptionType.receiveTimeout) {
  //     print('Receive timeout occurred');
  //   } else if (exception.response != null) {
  //     switch (exception.response?.statusCode) {
  //       case 400:
  //         print('Bad request: ${exception.response?.data}');
  //         break;
  //       case 401:
  //         print('Unauthorized: ${exception.response?.data}');
  //         break;
  //       case 403:
  //         print('Forbidden: ${exception.response?.data}');
  //         break;
  //       case 404:
  //         print('Not found: ${exception.response?.data}');
  //         break;
  //       case 500:
  //         print('Internal server error');
  //         break;
  //       default:
  //         print('Invalid status code: ${exception.response?.statusCode}');
  //     }
  //   } else {
  //     print('Unexpected error: ${exception.message}');
  //   }
  // }

  Failure _handleException(DioException exception) {
    if (exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.receiveTimeout ||
        exception.type == DioExceptionType.connectionError) {
      return Failure(title: "Connection Error", message: "Please check your internet connection.");
    }
    print(exception.response?.statusCode);
    if (exception.response != null) {
      switch (exception.response?.statusCode) {
        case 400:
          return Failure(title: "Bad Request", message: "The request was invalid.", code: 400);
        case 401:
        // return Failure(title: "Unauthorized", message: "Please login again.", code: 401);
          return Failure(title: "Unauthorized", message:exception.response!.data['message'], code: 401);
        case 403:
          return Failure(title: "Forbidden", message: "You don't have permission.", code: 403);
        case 422:
          return Failure(title: "Invalid Data", message: "${exception.response.toString()}", code: 422);
        case 404:
          return Failure(title: "Not Found", message: "The requested resource was not found.", code: 404);
        case 500:
          return Failure(title: "Server Error", message: "Something went wrong on the server.", code: 500);
      // return Failure(title: "Server Error", message: exception.response.toString(), code: 500);
        default:
          return Failure(title: "Error", message: "Unexpected error occurred.", code: exception.response?.statusCode);
      }
    }

    return Failure(title: "Error", message: exception.message ?? "Unknown error occurred");
  }








}





