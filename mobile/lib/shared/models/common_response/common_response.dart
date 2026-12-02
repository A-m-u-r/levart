class CommonResponse<T> {
  T? data;
  String? errorMessage;

  CommonResponse({this.data, errorMessage}) {
      if(errorMessage is String){
        this.errorMessage = errorMessage;
      } else if (errorMessage is List<String>){
        this.errorMessage = errorMessage.join('\n');
      }
  }

  factory CommonResponse.unknown() => CommonResponse(errorMessage: 'Unknown error');

}