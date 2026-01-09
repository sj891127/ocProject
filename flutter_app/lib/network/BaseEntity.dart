
class  BaseEntity {
  int code;
  String message;
  Object data;

  // 构造函数
  BaseEntity({this.code,this.message,this.data});

  // 数据解析
  factory BaseEntity.fromJson(json){
      int code = json["code"];
      String message = json["message"];
      Object data = json["data"];
      return BaseEntity(code: code,message: message,data: data);
  }
}

class ErrorEntity{
  int code;
  String message;

  ErrorEntity({this.code,this.message});
}

