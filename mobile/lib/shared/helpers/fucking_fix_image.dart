String fuckingFixImage(String url) {
  final len = url.length - 1;
  final photoLink = '${url.substring(0, len).replaceAll('%', '')}M';
  return photoLink;
}
