import 'package:flutter/material.dart';
import 'design_system.dart';

class PassengerHome extends StatefulWidget {
  final VoidCallback? onOpenInbox;
  const PassengerHome({super.key, this.onOpenInbox});

  @override
  State<PassengerHome> createState() => _PassengerHomeState();
}

class _PassengerHomeState extends State<PassengerHome> {
  int selectedMode = 0;
  final modes = const [
    ('Eco Elétrico', '3 min • Mais rápido', 'R\$ 24,90', Icons.bolt),
    ('Comfort', '5 min • Híbrido espaçoso', 'R\$ 32,50', Icons.directions_car),
    (
      'e-Flash',
      '2 min • Agilidade urbana',
      'R\$ 12,00',
      Icons.electric_scooter,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final t = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(child: _header(context, dark)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Bom dia, Raul',
                style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Para onde você quer ir hoje?',
                style: t.bodyLarge?.copyWith(
                  color: colors.onSurface.withValues(alpha: .68),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(child: _bookingCard(context, dark)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(child: _mapCard(context, dark)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Modalidades de viagem',
                      style: t.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    'Ver todas (5)',
                    style: t.labelLarge?.copyWith(
                      color: EmoveTokens.deepGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 180,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: modes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) =>
                    _modeCard(context, index, dark),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Locais salvos',
                      style: t.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Adicionar local'),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: SliverToBoxAdapter(child: _savedLocations(context, dark)),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, bool dark) => Row(
    children: [
      Expanded(
        child: Image.asset(
          'assets/logo_oficial_transparente.png',
          alignment: Alignment.centerLeft,
          height: 36,
          fit: BoxFit.contain,
        ),
      ),
      IconButton(
        tooltip: 'Alternar tema',
        onPressed: () =>
            emoveThemeMode.value = dark ? ThemeMode.light : ThemeMode.dark,
        icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      ),
      Stack(
        children: [
          IconButton(
            tooltip: 'Notificações',
            onPressed: widget.onOpenInbox,
            icon: const Icon(Icons.notifications_none),
          ),
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: EmoveTokens.electricGreen,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(width: 4),
      CircleAvatar(
        backgroundColor: dark
            ? EmoveTokens.electricGreen
            : EmoveTokens.deepGreen,
        foregroundColor: dark ? EmoveTokens.deepGreen : Colors.white,
        child: const Text('RL', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    ],
  );

  Widget _bookingCard(BuildContext context, bool dark) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.onSurface.withValues(alpha: .08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .18 : .06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.my_location,
                color: EmoveTokens.electricGreen,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Origem atual',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: EmoveTokens.electricGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Av. Paulista, 1000 — Bela Vista',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              TextButton(onPressed: () {}, child: const Text('Alterar')),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 9),
            child: Container(
              height: 22,
              width: 1,
              color: colors.onSurface.withValues(alpha: .15),
            ),
          ),
          TextField(
            readOnly: true,
            onTap: () {},
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar endereço ou local...',
              suffixIcon: Icon(Icons.north_east),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.arrow_forward),
              label: const Text(
                'Pedir eMove',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: EmoveTokens.deepGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapCard(BuildContext context, bool dark) => Container(
    height: 190,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: dark ? const Color(0xFF17201C) : const Color(0xFFE9EEEB),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Stack(
      children: [
        CustomPaint(
          size: Size.infinite,
          painter: _MapPainter(dark: dark),
        ),
        Positioned(
          top: 14,
          right: 14,
          child: _statusPill(
            context,
            Icons.electric_car,
            '14 elétricos na área',
          ),
        ),
        Positioned(
          bottom: 14,
          left: 14,
          child: _statusPill(
            context,
            Icons.eco_outlined,
            '-1,8 kg CO₂ na rota',
          ),
        ),
        Positioned(
          bottom: 14,
          right: 14,
          child: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.surface,
            child: const Icon(Icons.my_location, color: EmoveTokens.deepGreen),
          ),
        ),
      ],
    ),
  );

  Widget _statusPill(BuildContext context, IconData icon, String text) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: EmoveTokens.electricGreen),
            const SizedBox(width: 6),
            Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );

  Widget _modeCard(BuildContext context, int index, bool dark) {
    final selected = index == selectedMode;
    final mode = modes[index];
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 190,
      child: InkWell(
        onTap: () => setState(() => selectedMode = index),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? EmoveTokens.electricGreen.withValues(alpha: dark ? .16 : .14)
                : colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? EmoveTokens.electricGreen
                  : colors.onSurface.withValues(alpha: .1),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    mode.$4,
                    color: selected
                        ? EmoveTokens.electricGreen
                        : colors.onSurface,
                  ),
                  const Spacer(),
                  if (selected)
                    const Icon(
                      Icons.check_circle,
                      color: EmoveTokens.electricGreen,
                      size: 20,
                    ),
                ],
              ),
              const Spacer(),
              Text(
                mode.$1,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                mode.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurface.withValues(alpha: .68),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                mode.$3,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _savedLocations(BuildContext context, bool dark) => Container(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .08),
      ),
    ),
    child: Column(
      children: const [
        _SavedRow(
          icon: Icons.home_outlined,
          title: 'Casa',
          address: 'Rua Oscar Freire, 1420',
          time: '8 min • Livre',
        ),
        _SavedRow(
          icon: Icons.business_outlined,
          title: 'Escritório',
          address: 'Av. Brig. Faria Lima, 3477',
          time: '16 min • Expresso',
        ),
        _SavedRow(
          icon: Icons.flight_outlined,
          title: 'Aeroporto de Congonhas',
          address: 'Terminal 2 • Embarque',
          time: '28 min',
        ),
      ],
    ),
  );
}

class _SavedRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String address;
  final String time;
  const _SavedRow({
    required this.icon,
    required this.title,
    required this.address,
    required this.time,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    leading: CircleAvatar(
      backgroundColor: EmoveTokens.lightSurfaceLow,
      foregroundColor: EmoveTokens.deepGreen,
      child: Icon(icon),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          time,
          style: const TextStyle(
            color: EmoveTokens.deepGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Icon(Icons.chevron_right, size: 20),
      ],
    ),
  );
}

class _MapPainter extends CustomPainter {
  final bool dark;
  const _MapPainter({required this.dark});
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = (dark ? Colors.white : EmoveTokens.deepGreen).withValues(
        alpha: dark ? .08 : .08,
      )
      ..strokeWidth = 2;
    for (var x = 0.0; x < size.width; x += 58) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final route = Paint()
      ..color = EmoveTokens.electricGreen
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(28, size.height * .72)
      ..cubicTo(
        size.width * .28,
        size.height * .78,
        size.width * .40,
        size.height * .25,
        size.width * .72,
        size.height * .42,
      )
      ..lineTo(size.width - 26, size.height * .28);
    canvas.drawPath(path, route);
    final pin = Paint()..color = EmoveTokens.deepGreen;
    canvas.drawCircle(const Offset(28, 136), 7, pin);
    canvas.drawCircle(Offset(size.width - 26, size.height * .28), 7, pin);
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.dark != dark;
}
