import 'package:first/shared/models/country/country.dart';

import 'abstract_repository.dart';

class CountryRepository extends AbstractRepository {
  final response = <String, dynamic>{
    'data': [
      {
        "id": 1,
        "title": 'Россия',
        "image":
            'https://s3-alpha-sig.figma.com/img/aceb/693a/fb31e153cae18e1c9beb5bf7dd183c50?Expires=1687737600&Signature=cXaLcO8OkOykirvUlMdDIFMa5LCKCioJleOruqs8JMu~fjIERJM0WckZ7oh-aNyunQsQ9qdeVJiXrandAF7HgGSqZQ~eDStb1Tm2GG4dsg2CD13Vluj0NvT8TvhfvEO5FN5DfkNwsX-X6AEyMRXZXBCJSIRgYkrcEIu~4nQk-t4P4muNtzUCvE-No5ci~eMhuSDxVLQeySa3KuIkqyTnDgNSrlEcGKpUOmAX1IwxBfcOzyv9SJT46SrSGsQLe4iMpo~ybTsVn3p5dITfTtVPAOSg-4AuF0ETN-4dY696cjXLZHEsFOIuvYLayIFiWCwQA26T41mEKzdLFtjAE5Umww__&Key-Pair-Id=APKAQ4GOSFWCVNEHN3O4',
        "isActive": true
      },
      {
        "id": 2,
        "title": 'China',
        "image":
            'https://s3-alpha-sig.figma.com/img/aceb/693a/fb31e153cae18e1c9beb5bf7dd183c50?Expires=1686528000&Signature=L9ncjC~8rUTq9MbusolxMfZMetxXD-Scoug6~6R8VBDikvDOHTurmg56HrNoiDbG1u8YQDCd68bT7pHhVjJhsGHPWMM8WPUqPnqdqIqXbdKiVyOKmKf~b5-Akh8aItVYKcxaTQI8XqQumYQzWzhvONa6fOwTxeG8keClFgNNsbyJ5i6eccjHhXAI0GKyIsxX470Bqau59MwJ4FMTVOJOkUny86HS4OTPKJfF8apSBh2SnExwshUfeh4zsS0Z3sPWK16ocnRwulkDB7jwdWo7iEDx6tz15aGQyhJ4n7bRe6AvzhJWho8f1LXngTxjFnJq0T88D4qdwXmpkQ~MFcbCKA__&Key-Pair-Id=APKAQ4GOSFWCVNEHN3O4',
        "isActive": false
      },
      {
        "id": 3,
        "title": 'Japan',
        "image":
            'https://s3-alpha-sig.figma.com/img/aceb/693a/fb31e153cae18e1c9beb5bf7dd183c50?Expires=1686528000&Signature=L9ncjC~8rUTq9MbusolxMfZMetxXD-Scoug6~6R8VBDikvDOHTurmg56HrNoiDbG1u8YQDCd68bT7pHhVjJhsGHPWMM8WPUqPnqdqIqXbdKiVyOKmKf~b5-Akh8aItVYKcxaTQI8XqQumYQzWzhvONa6fOwTxeG8keClFgNNsbyJ5i6eccjHhXAI0GKyIsxX470Bqau59MwJ4FMTVOJOkUny86HS4OTPKJfF8apSBh2SnExwshUfeh4zsS0Z3sPWK16ocnRwulkDB7jwdWo7iEDx6tz15aGQyhJ4n7bRe6AvzhJWho8f1LXngTxjFnJq0T88D4qdwXmpkQ~MFcbCKA__&Key-Pair-Id=APKAQ4GOSFWCVNEHN3O4',
        "isActive": false
      },
    ]
  };

  CountryRepository();

  Future<List<Country>> getMany() async {
    try {
      //final response = await dio.get();
      await Future.delayed(const Duration(seconds: 2));
      final data = Country.parseList(response['data']);
      return data;
    } catch (ex) {
      rethrow;
    }
  }

  Future<Country> getOne(int id) async {
    try {
      //final response = await dio.get();
      await Future.delayed(const Duration(seconds: 2));
      final data = Country.fromJson((response['data'] as List<dynamic>)
          .firstWhere((element) => element['id'] == id));
      return data;
    } catch (ex) {
      rethrow;
    }
  }
}
