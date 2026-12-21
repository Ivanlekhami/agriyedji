import 'package:flutter/material.dart';
import 'crop_detail_screen.dart';
import 'package:renfort/models/crop_model.dart';
import '../data/crop_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Liste qui sera affichée et modifiée par la recherche
  List<Crop> _filteredCrops = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Au début, on affiche toutes les données locales
    _filteredCrops = tchadCropsData;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // FONCTION DE RECHERCHE
  void _runFilter(String enteredKeyword) {
    List<Crop> results = [];
    if (enteredKeyword.isEmpty) {
      results = tchadCropsData;
    } else {
      results = tchadCropsData
          .where(
            (crop) =>
                crop.title.toLowerCase().contains(
                  enteredKeyword.toLowerCase(),
                ) ||
                crop.category.toLowerCase().contains(
                  enteredKeyword.toLowerCase(),
                ),
          )
          .toList();
    }

    setState(() {
      _filteredCrops = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. BANNIÈRE AVEC CHAMP DE RECHERCHE
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F3612) : const Color(0xFF1B5E20),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Salam, Producteur !",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Optimisez vos récoltes avec des conseils adaptés au climat du Tchad.",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => _runFilter(value),
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText: "Rechercher une culture...",
                      hintStyle: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      border: InputBorder.none,
                      icon: const Icon(Icons.search, color: Color(0xFFE6AD12)),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                size: 20,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _runFilter('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(20, 25, 20, 10),
            child: Text(
              "Conseils Techniques",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                // Vert sauge lisible la nuit, vert forêt le jour
                color: isDark
                    ? const Color(0xFF81C784)
                    : const Color(0xFF1B5E20),
              ),
            ),
          ),

          // 2. LISTE DYNAMIQUE (IMAGES LOCALES)
          _filteredCrops.isNotEmpty
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _filteredCrops.length,
                  itemBuilder: (context, index) {
                    return _buildCropCard(context, _filteredCrops[index]);
                  },
                )
              : Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Text(
                      "Aucun résultat trouvé pour votre recherche.",
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey,
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // WIDGET DES CARTES (VERSION ASSETS)
  Widget _buildCropCard(BuildContext context, Crop crop) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      elevation: 0,
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: isDark ? Colors.grey[900] : Colors.grey[100],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            // UTILISATION DE IMAGE.ASSET POUR LE LOCAL
            child: Image.asset(
              crop.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.eco, color: Colors.green, size: 30),
            ),
          ),
        ),
        title: Text(
          crop.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          crop.subtitle,
          style: TextStyle(
            color: isDark ? Colors.grey[400] : Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: Color(0xFFE6AD12),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CropDetailScreen(crop: crop),
            ),
          );
        },
      ),
    );
  }
}
