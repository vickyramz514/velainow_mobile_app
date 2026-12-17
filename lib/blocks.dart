import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'design_system.dart';
import 'screen_catalog.dart';

class ScreenHeading extends StatelessWidget {
  const ScreenHeading(this.spec, {super.key, this.title, this.subtitle});
  final ScreenSpec spec;
  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final icon = spec.symbol;
    final illustration = spec.illustration;
    final detail = subtitle ?? spec.subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null && illustration != null) ...[
          FeatureArt(icon, large: true, tone: illustration),
          const SizedBox(height: 16),
        ],
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (spec.caption != null) ...[
                    Text(spec.caption!.toUpperCase(), style: Vela.label),
                    const SizedBox(height: 5),
                  ],
                  Text(title ?? spec.title, style: Vela.title),
                ],
              ),
            ),
            if (icon != null && illustration == null) ...[
              const SizedBox(width: 12),
              FeatureArt(icon),
            ],
          ],
        ),
        if (detail != null) ...[
          const SizedBox(height: 9),
          Text(detail, style: Vela.body),
        ],
      ],
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard(this.data, {super.key});
  final Info data;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = Vela.paint(data.tone);
    return Surface(
      color: background,
      border: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(data.icon, size: 19, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.title, style: Vela.cardTitle),
                const SizedBox(height: 4),
                Text(data.detail, style: Vela.body.copyWith(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MenuCard extends StatelessWidget {
  const MenuCard(this.data, {super.key, this.onTap});
  final Tile data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Surface(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          IconTile(data.icon, tone: data.tone),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.title, style: Vela.cardTitle),
                const SizedBox(height: 3),
                Text(data.detail, style: Vela.small),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 7),
            const Icon(
              Icons.chevron_right_rounded,
              color: Vela.purple,
              size: 19,
            ),
          ],
        ],
      ),
    );
  }
}

class DetailsCard extends StatelessWidget {
  const DetailsCard(this.data, {super.key});
  final Details data;

  Widget _fact(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Vela.purple, size: 15),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label.toUpperCase(),
                style: Vela.label.copyWith(fontSize: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(value, style: Vela.cardTitle),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Surface(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _fact(data.firstLabel, data.firstValue, data.firstIcon),
            ),
            const VerticalDivider(width: 21, thickness: 1, color: Vela.line),
            Expanded(
              child: _fact(data.secondLabel, data.secondValue, data.secondIcon),
            ),
          ],
        ),
      ),
    );
  }
}

class SpotlightCard extends StatelessWidget {
  const SpotlightCard(this.data, {super.key});
  final Spotlight data;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = Vela.paint(data.tone);
    final dark = data.tone == Tone.dark;
    return Surface(
      color: background,
      gradient: dark ? Vela.darkGradient : null,
      border: false,
      radius: 21,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data.caption != null) ...[
                  Text(
                    data.caption!.toUpperCase(),
                    style: Vela.label.copyWith(
                      color: dark ? Vela.lime : Vela.purple,
                    ),
                  ),
                  const SizedBox(height: 7),
                ],
                Text(
                  data.title,
                  style: Vela.title.copyWith(color: foreground, fontSize: 29),
                ),
                const SizedBox(height: 6),
                Text(
                  data.detail,
                  style: Vela.small.copyWith(
                    color: dark ? Vela.pale : Vela.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconTile(data.icon, tone: dark ? Tone.lime : Tone.violet, size: 42),
        ],
      ),
    );
  }
}

class FormCard extends StatelessWidget {
  const FormCard(
    this.data, {
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.validator,
  });
  final Field data;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Surface(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      child: Row(
        crossAxisAlignment: data.kind == FieldKind.multiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: IconTile(data.icon, size: 36, iconSize: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              initialValue: initialValue,
              onChanged: onChanged,
              validator: validator,
              keyboardType: switch (data.kind) {
                FieldKind.phone => TextInputType.phone,
                FieldKind.number => TextInputType.number,
                FieldKind.date => TextInputType.datetime,
                FieldKind.multiline => TextInputType.multiline,
                FieldKind.text => TextInputType.text,
              },
              inputFormatters: data.kind == FieldKind.number
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : null,
              minLines: data.kind == FieldKind.multiline ? 2 : 1,
              maxLines: data.kind == FieldKind.multiline ? 4 : 1,
              style: Vela.cardTitle.copyWith(fontSize: 14),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                labelText: data.label,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                labelStyle: Vela.small,
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineCard extends StatelessWidget {
  const TimelineCard(this.data, {super.key});
  final Timeline data;

  @override
  Widget build(BuildContext context) {
    return Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Application timeline', style: Vela.cardTitle),
          const SizedBox(height: 11),
          for (final (index, event) in data.events.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: [
                  IconTile(
                    index == 0 ? Icons.schedule_rounded : Icons.check_rounded,
                    size: 25,
                    iconSize: 14,
                    tone: index == 0 ? Tone.dark : Tone.violet,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      event.$1,
                      style: Vela.cardTitle.copyWith(fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(event.$2, style: Vela.small),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class StepStrip extends StatelessWidget {
  const StepStrip(this.active, {super.key});
  final int active;

  @override
  Widget build(BuildContext context) {
    const labels = ['Job details', 'Pay & schedule', 'Review'];
    return Row(
      children: [
        for (final (index, label) in labels.indexed)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconTile(
                        index < active
                            ? Icons.check_rounded
                            : Icons.circle_rounded,
                        size: 19,
                        iconSize: 10,
                        tone: index <= active ? Tone.dark : Tone.violet,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: index <= active ? Vela.purple : Vela.line,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(label, style: Vela.small.copyWith(fontSize: 10)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
