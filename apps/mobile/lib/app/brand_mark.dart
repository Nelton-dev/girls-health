import 'package:material_ui/material_ui.dart';

/// Marca oficial da Girls Health (ícone quadrado aprovado).
///
/// O ficheiro é o original aprovado, apenas redimensionado por densidade.
/// Não recolorir, recortar nem redesenhar (ver docs/brand/approved/README.txt).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/brand/girls-health-app-icon-approved-1024.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Girls Health',
    );
  }
}
