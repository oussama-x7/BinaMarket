import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class WilayaPickerSheet extends StatefulWidget {
  final String currentWilayaLabel;
  final ValueChanged<String> onWilayaSelected;

  const WilayaPickerSheet({
    super.key,
    required this.currentWilayaLabel,
    required this.onWilayaSelected,
  });

  @override
  State<WilayaPickerSheet> createState() => _WilayaPickerSheetState();
}

class _WilayaPickerSheetState extends State<WilayaPickerSheet> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  late Wilaya _selectedWilaya;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedWilaya = algeriaWilayas.firstWhere(
      (w) => widget.currentWilayaLabel.startsWith(w.code),
      orElse: () => algeriaWilayas[42],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  List<Wilaya> get _filtredWilayas {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return algeriaWilayas;
    return algeriaWilayas.where((w) {
      return w.name.toLowerCase().contains(q) ||
          w.code.contains(q) ||
          w.region.toLowerCase().contains(q);
    }).toList();
  }

  void _selectWilaya(Wilaya wilaya, {bool moveMap = true}) {
    setState(() => _selectedWilaya = wilaya);
    if (moveMap) {
      _mapController.move(wilaya.center, 8.0);
    }
  }

  void _selectNearestWilaya(LatLng tappedPoint) {
    const distance = Distance();
    Wilaya nearest = algeriaWilayas.first;
    double minKm = double.infinity;

    for (final w in algeriaWilayas) {
      final km = distance.as(LengthUnit.Kilometer, tappedPoint, w.center);
      if (km < minKm) {
        minKm = km;
        nearest = w;
      }
    }
    _selectWilaya(nearest, moveMap: true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final filtered = _filtredWilayas;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Drag handle
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 12),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.wilayaPickerTitle,
                        style: textTheme.headlineMedium?.copyWith(
                          fontSize: 20,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        l10n.wilayaPickerSubtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 20,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Interactive OpenStreetMap
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 230,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _selectedWilaya.center,
                      initialZoom: 6.5,
                      minZoom: 4.5,
                      maxZoom: 14,
                      onTap: (_, point) => _selectNearestWilaya(point),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.binamarket.app',
                      ),
                      MarkerLayer(
                        markers: algeriaWilayas.map((w) {
                          final isSelected = w.code == _selectedWilaya.code;
                          return Marker(
                            point: w.center,
                            width: isSelected ? 40 : 18,
                            height: isSelected ? 40 : 18,
                            child: GestureDetector(
                              onTap: () => _selectWilaya(w),
                              child: isSelected
                                  ? const Icon(
                                      Icons.location_on,
                                      color: AppColors.terracotta,
                                      size: 38,
                                    )
                                  : Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.casbah.withValues(
                                          alpha: 0.75,
                                        ),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.white,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: l10n.wilayaPickerSearchHint,
                  prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                  filled: true,
                  fillColor: AppColors.surfaceLow,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Scrollable Wilaya list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final wilaya = filtered[index];
                  final isSelected = wilaya.code == _selectedWilaya.code;

                  return GestureDetector(
                    onTap: () => _selectWilaya(wilaya),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFFFDBCD)
                            : AppColors.surfaceLow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.terracotta
                                  : AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              wilaya.code,
                              style: textTheme.labelMedium?.copyWith(
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  wilaya.name,
                                  style: textTheme.headlineSmall?.copyWith(
                                    fontSize: 15,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                Text(
                                  wilaya.region,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.terracottaDeep,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Confirm button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    widget.onWilayaSelected(_selectedWilaya.displayLabel);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.casbah,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    l10n.wilayaPickerConfirm(_selectedWilaya.code, _selectedWilaya.name),
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
