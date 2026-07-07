import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'dart:ui';
import '../../directory/data/directory_repository.dart';

class MapScreen extends ConsumerStatefulWidget {
  final String? initialSearch;
  
  const MapScreen({super.key, this.initialSearch});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  late TextEditingController _searchController;
  String _searchQuery = '';
  String? _activeCategoryId; // null = all

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialSearch ?? '';
    _searchController = TextEditingController(text: _searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMarkerDetail(BuildContext context, DirectoryListing place, DirectoryCategory category) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: category.color.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(category.icon, color: category.color, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: category.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            category.name,
                            style: theme.textTheme.labelMedium?.copyWith(color: category.color),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on_rounded, size: 16, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      place.address,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                place.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              if (place.canDM)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: const Text('Send Encrypted DM'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      // Navigate to chat with this place/business
                      Navigator.of(context).pushNamed('/chat/${Uri.encodeComponent(place.name)}');
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context, List<DirectoryCategory> categories) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurface.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'Filter Map',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Expanded(
                  // constrain height to not cover whole screen
                  child: ListView(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      ListTile(
                        leading: Icon(
                          _activeCategoryId == null ? Icons.check_circle_rounded : Icons.circle_outlined,
                          color: _activeCategoryId == null ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.4),
                        ),
                        title: const Text('All Categories'),
                        onTap: () {
                          setState(() => _activeCategoryId = null);
                          setModalState(() {});
                          Navigator.pop(context);
                        },
                      ),
                      ...categories.map((cat) {
                        final isSelected = _activeCategoryId == cat.id;
                        return ListTile(
                          leading: Icon(
                            isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                            color: isSelected ? cat.color : theme.colorScheme.onSurface.withOpacity(0.4),
                          ),
                          title: Text(cat.name),
                          onTap: () {
                            setState(() => _activeCategoryId = cat.id);
                            setModalState(() {});
                            Navigator.pop(context);
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final repo = ref.watch(directoryProvider);
    final allCategories = repo.getCategories();
    final allListings = repo.getAllListings();

    // Apply filters
    final filteredListings = allListings.where((place) {
      final category = repo.getCategory(place.categoryId);
      final subcategory = category?.subcategories.where((s) => s.id == place.subcategoryId).firstOrNull;
      
      final matchesSearch = _searchQuery.isEmpty ||
          place.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (category != null && category.name.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          (subcategory != null && subcategory.name.toLowerCase().contains(_searchQuery.toLowerCase()));
          
      final matchesCategory = _activeCategoryId == null || place.categoryId == _activeCategoryId;
      
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: const LatLng(39.9526, -75.1652), // Philadelphia
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: isDark
                    ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                    : 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                userAgentPackageName: 'com.example.grassroutes',
              ),
              MarkerLayer(
                markers: filteredListings.map((place) {
                  final category = repo.getCategory(place.categoryId)!;
                  return _buildMarker(place, category);
                }).toList(),
              ),
            ],
          ),
          
          // Glassmorphism Search Bar
          Positioned(
            top: 60,
            left: 24,
            right: 24,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withOpacity(isDark ? 0.7 : 0.8),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.colorScheme.onSurface.withOpacity(0.05)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) => setState(() => _searchQuery = val),
                          decoration: InputDecoration(
                            hintText: 'Search listings or neighborhoods...',
                            hintStyle: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.5),
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showFilterSheet(context, allCategories),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _activeCategoryId != null
                                ? theme.colorScheme.primary.withOpacity(0.2)
                                : theme.colorScheme.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            size: 20,
                            color: _activeCategoryId != null
                                ? theme.colorScheme.primary
                                : theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Marker _buildMarker(DirectoryListing place, DirectoryCategory category) {
    return Marker(
      point: LatLng(place.lat, place.lng),
      width: 40,
      height: 40,
      child: GestureDetector(
        onTap: () => _showMarkerDetail(context, place, category),
        child: Container(
          decoration: BoxDecoration(
            color: category.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: category.color.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ],
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(category.icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
