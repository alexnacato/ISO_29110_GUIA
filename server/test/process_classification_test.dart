import 'package:iso_29110_server/process_classification.dart';
import 'package:test/test.dart';

void main() {
  test(
    'separa procesos del Perfil Básico y no inventa procesos para temas',
    () {
      expect(
        processForItem('29110-5-1-2', 'BAS-01', 'Planificación'),
        'Gestión del proyecto',
      );
      expect(
        processForItem('29110-5-1-2', 'BAS-47', 'Entrega'),
        'Implementación de software',
      );
      expect(
        processForItem('29110-4-1', '4-01', 'Tema: ciclo de vida'),
        isNull,
      );
      expect(
        processForItem('29110-5-1-1', '01', 'GP — PM.01'),
        'Gestión del proyecto',
      );
    },
  );
}
