import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Ancho máximo de las páginas.
const double kPageMaxWidth = 1200;

/// Etiqueta pequeña en caja normal (sustituye a las mayúsculas monoespaciadas).
class MonoLabel extends StatelessWidget {
  const MonoLabel(
    this.text, {
    this.color,
    this.size = 11,
    this.weight = FontWeight.w700,
    this.spacing = 0.3,
    this.align,
    this.upper = false,
    super.key,
  });

  final String text;
  final Color? color;
  final double size;
  final FontWeight weight;
  final double spacing;
  final TextAlign? align;
  final bool upper;

  @override
  Widget build(BuildContext context) => Text(
    upper ? text.toUpperCase() : text,
    textAlign: align,
    style: TextStyle(
      color: color ?? AppTheme.muted,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      height: 1.3,
    ),
  );
}

/// Regla horizontal suave.
class TechRule extends StatelessWidget {
  const TechRule({this.color, this.height = 1, super.key});

  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) =>
      Container(height: height, color: color ?? AppTheme.hairline);
}

/// Superficie redondeada con sombra suave.
class SurfacePanel extends StatelessWidget {
  const SurfacePanel({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.borderColor,
    this.radius = AppTheme.radiusCard,
    this.elevated = true,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final bool elevated;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color ?? AppTheme.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? AppTheme.hairline),
      boxShadow: elevated ? AppTheme.softShadow : null,
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: padding, child: child),
  );
}

enum TagTone { ok, warn, danger, neutral, accent, dark }

/// Pastilla de estado con punto de color.
class StatusTag extends StatelessWidget {
  const StatusTag(
    this.label, {
    this.tone = TagTone.neutral,
    this.uppercase = false,
    super.key,
  });

  final String label;
  final TagTone tone;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      TagTone.ok => (AppTheme.greenSoft, AppTheme.ok),
      TagTone.warn => (AppTheme.goldSoft, AppTheme.warn),
      TagTone.danger => (AppTheme.coralSoft, AppTheme.danger),
      TagTone.accent => (AppTheme.goldSoft, const Color(0xFF8A5A0B)),
      TagTone.dark => (AppTheme.raised, AppTheme.greenDark),
      TagTone.neutral => (AppTheme.raised, AppTheme.body),
    };
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final text = Text(
            uppercase ? label.toUpperCase() : label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
              height: 1.15,
            ),
          );
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              if (constraints.hasBoundedWidth) Flexible(child: text) else text,
            ],
          );
        },
      ),
    );
  }
}

/// Cabecera de panel con título y acción opcional.
class PanelHeader extends StatelessWidget {
  const PanelHeader({
    required this.kicker,
    required this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String kicker;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MonoLabel(kicker, color: AppTheme.green),
            const SizedBox(height: 6),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 12), trailing!],
    ],
  );
}

/// Encabezado de columna para tablas construidas con filas.
class ColumnLabel extends StatelessWidget {
  const ColumnLabel(this.text, {this.align = TextAlign.left, super.key});

  final String text;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    style: const TextStyle(
      color: AppTheme.muted,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
      height: 1.2,
    ),
  );
}

/// Marco de tabla redondeado con cabecera teñida.
class TechTable extends StatelessWidget {
  const TechTable({
    required this.head,
    required this.rows,
    this.footer,
    super.key,
  });

  final List<Widget> head;
  final List<Widget> rows;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      border: Border.all(color: AppTheme.hairline),
      boxShadow: AppTheme.softShadow,
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Container(
          color: AppTheme.raised,
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < head.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                head[i],
              ],
            ],
          ),
        ),
        ...rows,
        ?footer,
      ],
    ),
  );
}

/// Fila base con separador suave, hover y selección teñida.
class TableRowShell extends StatelessWidget {
  const TableRowShell({
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        color: selected ? AppTheme.greenSoft : Colors.transparent,
        border: const Border(bottom: BorderSide(color: AppTheme.hairline)),
      ),
      padding: padding,
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: AppTheme.greenSoft.withValues(alpha: .55),
        child: content,
      ),
    );
  }
}

/// Estado vacío consistente.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      border: Border.all(color: AppTheme.hairline),
      boxShadow: AppTheme.softShadow,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppTheme.greenSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 26, color: AppTheme.green),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (message != null) ...[
          const SizedBox(height: 5),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (action != null) ...[const SizedBox(height: 10), action!],
      ],
    ),
  );
}

class LoadingView extends StatelessWidget {
  const LoadingView({this.message = 'Cargando información', super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        const SizedBox(height: 16),
        MonoLabel(message),
      ],
    ),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: SurfacePanel(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppTheme.coralSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                color: AppTheme.danger,
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// AppBar con marca lateral, subtítulo y sin reglas duras.
AppBar techAppBar(
  BuildContext context, {
  required String title,
  String? kicker,
  List<Widget> actions = const [],
}) => AppBar(
  title: Row(
    children: [
      Container(
        width: 4,
        height: 34,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.green, AppTheme.gold],
          ),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (kicker != null)
              MonoLabel(kicker, color: AppTheme.green, size: 10.5),
            if (kicker != null) const SizedBox(height: 3),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
  actions: [...actions, const SizedBox(width: 10)],
);

/// Fondo con retícula técnica de plano.
class BlueprintGrid extends StatelessWidget {
  const BlueprintGrid({
    required this.child,
    this.cell = 28,
    this.color,
    super.key,
  });

  final Widget child;
  final double cell;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _GridPainter(
      cell: cell,
      color: color ?? AppTheme.hairline.withValues(alpha: .7),
    ),
    child: child,
  );
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.cell, required this.color});

  final double cell;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      oldDelegate.cell != cell || oldDelegate.color != color;
}

/// Barra de progreso redondeada.
class TechProgress extends StatelessWidget {
  const TechProgress({required this.value, this.height = 8, super.key});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(999),
    child: LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: height,
      backgroundColor: AppTheme.raised,
      color: AppTheme.green,
    ),
  );
}

/// Celda de indicador (KPI) tipo tarjeta.
class KpiTile extends StatelessWidget {
  const KpiTile({
    required this.label,
    required this.value,
    this.caption,
    this.accent = false,
    this.icon,
    super.key,
  });

  final String label;
  final String value;
  final String? caption;
  final bool accent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
    decoration: BoxDecoration(
      color: accent ? AppTheme.greenSoft : AppTheme.raised,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppTheme.hairline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accent ? AppTheme.green : AppTheme.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 15,
                  color: accent ? Colors.white : AppTheme.green,
                ),
              ),
              const SizedBox(width: 9),
            ],
            Expanded(
              child: MonoLabel(
                label,
                color: accent ? AppTheme.greenDark : AppTheme.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          value,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: 1.02,
            letterSpacing: -0.8,
            color: accent ? AppTheme.greenDark : AppTheme.ink,
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 4),
          Text(caption!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    ),
  );
}
