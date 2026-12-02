import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

const isLocalPreview = bool.fromEnvironment('LEVART_LOCAL', defaultValue: true);
const baseUrl = kDebugMode || isLocalPreview ? 'http://10.0.2.2:8080' : 'https://levart-backend.ru/dev';

const blueColor = Color.fromRGBO(0, 206, 201, 1);
const darkBlueColors = Color.fromRGBO(13, 70, 123, 1);
const lightBlue = Color.fromRGBO(13, 110, 253, 1);
const black = Color.fromRGBO(27, 30, 40, 1);

const gradient = LinearGradient(
  colors: [Color.fromRGBO(13, 70, 123, 1), Color.fromRGBO(0, 253, 241, 1)],
);

const bgGradients = [
  'assets/gradient1.png',
  'assets/gradient2.png',
  'assets/gradient3.png',
  'assets/gradient4.png',
  'assets/gradient5.png',
];

final licenseUrl = Uri.parse(
    'https://docs.google.com/document/d/1rvxu4lzJ8UgmC4atdcBBSZGss86a7jJM/edit?usp=sharing&ouid=105999571275537440537&rtpof=true&sd=true');
