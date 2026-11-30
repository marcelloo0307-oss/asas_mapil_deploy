import 'dart:io';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BakpaoImage extends StatelessWidget {
  final String? imageUrl;
  final String? productName;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final File? file;

  const BakpaoImage({
    super.key,
    this.imageUrl,
    this.productName,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.file,
  });

  String _getFallbackAsset() {
    final lower = '${imageUrl ?? ""} ${productName ?? ""}'.toLowerCase();
    if (lower.contains('cokelat') || lower.contains('chocolate')) {
      return 'assets/images/bakpao-cokelat.jpg';
    } else if (lower.contains('ayam') || lower.contains('chicken')) {
      return 'assets/images/bakpao-ayam.jpg';
    } else if (lower.contains('pandan')) {
      return 'assets/images/bakpao-pandan.jpg';
    } else if (lower.contains('keju') || lower.contains('cheese')) {
      return 'assets/images/bakpao-keju.jpg';
    } else if (lower.contains('daging') || lower.contains('beef') || lower.contains('sapi')) {
      return 'assets/images/bakpao-daging.jpg';
    }
    return 'assets/images/bakpao_hero.jpg';
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;

    if (file != null) {
      imageWidget = Image.file(
        file!,
        width: width,
        height: height,
        fit: fit,
      );
    } else {
      final fallbackAsset = _getFallbackAsset();
      final url = imageUrl;

      if (url != null && url.startsWith('assets/')) {
        imageWidget = Image.asset(
          url,
          width: width,
          height: height,
          fit: fit,
        );
      } else if (url != null && url.isNotEmpty && (url.startsWith('http://') || url.startsWith('https://') || url.contains('bakpao-1'))) {
        // Real dynamic upload from multer
        String fullUrl;
        if (url.startsWith('http://') || url.startsWith('https://')) {
          fullUrl = url;
        } else {
          final baseUrl = ApiService().baseUrl;
          final cleanPath = url.startsWith('/') ? url.substring(1) : url;
          fullUrl = '$baseUrl/$cleanPath';
        }

        imageWidget = Image.network(
          fullUrl,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return Image.asset(
              fallbackAsset,
              width: width,
              height: height,
              fit: fit,
            );
          },
        );
      } else {
        // Stock seeded image or fallback: loads directly and instantly from local asset!
        imageWidget = Image.asset(
          fallbackAsset,
          width: width,
          height: height,
          fit: fit,
        );
      }
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
