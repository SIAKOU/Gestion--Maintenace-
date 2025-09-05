// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'dart:io';

class ImageViewer extends StatelessWidget {
  final String imageUrl;
  final String? heroTag;
  final bool allowZoom;

  const ImageViewer({
    super.key,
    required this.imageUrl,
    this.heroTag,
    this.allowZoom = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareImage(context),
          ),
        ],
      ),
      body: Center(
        child: Hero(
          tag: heroTag ?? imageUrl,
          child: allowZoom
              ? InteractiveViewer(
                  panEnabled: true,
                  scaleEnabled: true,
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: _buildImage(),
                )
              : _buildImage(),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.contain,
      placeholder: (context, url) => const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      ),
      errorWidget: (context, url, error) => Container(
        padding: const EdgeInsets.all(32),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.broken_image_outlined,
              size: 64,
              color: Colors.white54,
            ),
            SizedBox(height: 16),
            Text(
              'Impossible de charger l\'image',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _shareImage(BuildContext context) async {
    try {
      // Afficher un indicateur de chargement
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );

      // Télécharger l'image
      final response = await http.get(Uri.parse(imageUrl));
      
      if (response.statusCode == 200) {
        // Obtenir le répertoire temporaire
        final directory = await getTemporaryDirectory();
        final imagePath = '${directory.path}/shared_image_${DateTime.now().millisecondsSinceEpoch}.jpg';
        
        // Sauvegarder l'image temporairement
        final file = File(imagePath);
        await file.writeAsBytes(response.bodyBytes);
        
        // Fermer l'indicateur de chargement
        if (context.mounted) {
          Navigator.of(context).pop();
          
          // Partager l'image
          await Share.shareXFiles(
            [XFile(imagePath)],
            text: 'Image partagée depuis l\'application de maintenance',
            subject: 'Image de maintenance',
          );
          
          // Nettoyer le fichier temporaire après le partage
          Future.delayed(const Duration(seconds: 5), () {
            if (file.existsSync()) {
              file.deleteSync();
            }
          });
        }
      } else {
        throw Exception('Impossible de télécharger l\'image');
      }
    } catch (e) {
      // Fermer l'indicateur de chargement si ouvert
      if (context.mounted) {
        Navigator.of(context).pop();
        
        // Afficher une erreur
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du partage: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
