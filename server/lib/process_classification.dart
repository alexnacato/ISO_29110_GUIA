/// Separa procesos identificables de temas o apartados. La asignación del
/// Perfil Básico es una clasificación de la lista académica, no una auditoría.
String? processForItem(String partCode, String code, String section) {
  if (partCode == '29110-5-1-2' && code.startsWith('BAS-')) {
    final number = int.tryParse(code.substring(4));
    if (number != null && number >= 1 && number <= 47) {
      return number <= 20 || (number >= 41 && number <= 44)
          ? 'Gestión del proyecto'
          : 'Implementación de software';
    }
  }
  final clean = section.trim();
  if (clean == 'GP' || clean.startsWith('GP —')) return 'Gestión del proyecto';
  if (clean == 'IS' || clean.startsWith('IS —'))
    return 'Implementación de software';
  if (clean.startsWith('Proceso: ')) return clean.substring(9).trim();
  return null;
}
