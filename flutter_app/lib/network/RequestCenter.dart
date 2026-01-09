import 'package:dio/dio.dart';
import 'NetworkConfig.dart';
import 'BaseEntity.dart';
import 'package:flutter/services.dart';

enum RequestMethod {
  Post,
  Get,
}

const RequestMethodValues = {
  RequestMethod.Get: "GET",
  RequestMethod.Post: "POST",
};

const String NativeMethodChannel = 'com.Pnlyy.AIPracticeToB/flutterNative';

class RequestCenter {
  static const methodChannel = const MethodChannel(NativeMethodChannel);
  factory RequestCenter() => _getInstance();
  static RequestCenter get instance => _getInstance();
  static RequestCenter _instance;
  RequestCenter._internal() {
    setup();
  }
  static RequestCenter _getInstance() {
    if (_instance == null) {
      _instance = new RequestCenter._internal();
    }
    return _instance;
  }

  void setup() {
    // 初始化
  }

  // 获取原生的值
  static Future<dynamic> invokeNativeMethod(String method) async {
    dynamic args;
    try{
      args = await methodChannel.invokeMethod(method);
      return args;
    }on PlatformException catch (e) {
      return null;
    }
  }

  // 网络请求默认为post
  Future<BaseEntity> request(path, Map<String, dynamic> parmeters, Function(BaseEntity dataEntity) success, Function(ErrorEntity errorEntity) error,
      {RequestMethod method}) async {
    // Map<String, dynamic> map = {
    // "userIP" : "116.231.61.238",
    // "accessUser" :"18800000852e61f336f45607e026edaba4397ea5683",
    // "clientType" : "0",
    // "uid" : "1252144943",
    // "version" :"4.1.0",
    // "Jwt-Token" :"eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyOGViMzU5ZC0xOTVlLTRiYzMtYTAxMS1jZTE1YjQwNWJiMGMiLCJpc3MiOiJhcHAtYXBpLXY2Iiwic3ViIjoiYXBwIiwiVXNlcklkIjoxMjUyMTQ0OTQzLCJ0dGxzIjo4NjcwMDAsIlVzZXJUeXBlIjoiMSIsImV4cCI6MTYxMjA2NTcyNCwibmJmIjoxNjExMTk4NzI0fQ.wg-1TpMSMiUclywZKiqkamFYsSUyd86QrCLgWm4HJI0",
    // "time":"1611225512",
    // "application" : "2",
    // "requestId" : "1611217362",
    // "token" : "6a0b0f48217a9912386834199577dc0d",
    // "role" : "0",
    // "device" : "2"
    // };
      var headers = await invokeNativeMethod("getRequestHeaders");
      // var headers = map;
      var env  = await invokeNativeMethod("getEnvironment");
      // var env = '2';
      if(headers == null || env == null){
        error(ErrorEntity(code: -1, message: "获取Native值为空"));
        return null;
      }
      var environmentType = int.parse(env.toString());
      String baseUrl = NetworkConfig.ServerDomain_Dev;
      switch (environmentType){
        case 1:baseUrl = NetworkConfig.ServerDomain_Online ;break;// 正式环境
        case 2:baseUrl = NetworkConfig.ServerDomain_Dev ;break;// 测试环境
        default: break;
      }
      try {
        RequestOptions options = RequestOptions(
          baseUrl: baseUrl,
          method: method == RequestMethod.Get
              ? RequestMethodValues[RequestMethod.Get]
              : RequestMethodValues[RequestMethod.Post],
          sendTimeout: 10000, //ms
          receiveTimeout: 10000, //ms
          connectTimeout: 10000,//ms
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
          headers: Map<String,dynamic>.from(headers),
        );
        Response response = await Dio()
            .request(path,data:parmeters,options: options);
        if (response != null) {

          BaseEntity entity = BaseEntity.fromJson(response.data);
          if (entity.code == 200) {
            success(entity);
          } else {
            error(ErrorEntity(code: entity.code, message: entity.message));
          }
          return entity;
        } else {
          error(ErrorEntity(code: -1, message: "未知错误"));
          return null;
        }
      } catch (e) {
        error(_getErrorMsg(e));
        return null;
      }
  }

  // 捕获异常的错误信息
  ErrorEntity _getErrorMsg(DioError error) {
    switch (error.type) {
      case DioErrorType.CANCEL:
        {
          return ErrorEntity(code: -1, message: "请求取消");
        }
        break;
      case DioErrorType.CONNECT_TIMEOUT:
        {
          return ErrorEntity(code: -1, message: "连接超时");
        }
        break;
      case DioErrorType.SEND_TIMEOUT:
        {
          return ErrorEntity(code: -1, message: "请求超时");
        }
        break;
      case DioErrorType.RECEIVE_TIMEOUT:
        {
          return ErrorEntity(code: -1, message: "响应超时");
        }
        break;
      case DioErrorType.RESPONSE:
        {
          try {
            int errCode = error.response.statusCode;
            String errorMsg = error.response.statusMessage;
            return ErrorEntity(code: errCode, message: errorMsg);
          } on Exception catch (_) {
            return ErrorEntity(code: -1, message: "未知错误");
          }
        }
        break;
      default:
        {
          return ErrorEntity(code: -1, message: "未知错误");
        }
    }
  }
}
