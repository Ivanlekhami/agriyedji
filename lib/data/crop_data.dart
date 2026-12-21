import '../models/crop_model.dart';

final List<Crop> tchadCropsData = [
  // --- CÉRÉALES & VIVRIERS ---
  Crop(
    title: "Sorgho (Berbéré / Repiqué)",
    subtitle: "Zone Sahélienne & Sols Argileux (Karal)",
    category: "Céréales",
    description:
        "Culture de contre-saison fondamentale au Tchad. Repiquage en Octobre-Novembre dans les terres argileuses (Karal).",
    imageUrl: "assets/images/sorgho2.jpg",
    audioUrl: "audio/sorgho_conseil.wav",
  ),
  Crop(
    title: "Pénicillaire (Millet Pénicillaire)",
    subtitle: "Zone Sahélienne",
    category: "Céréales",
    description:
        "Excellente résistance à la sécheresse et aux sols pauvres. Semis dès les premières pluies (Juin).",
    imageUrl: "assets/images/mil1.jpg",
    audioUrl: "audio/millet_conseil.wav",
  ),
  Crop(
    title: "Culture du Maïs",
    subtitle: "Zone Soudanienne & Tropicale",
    category: "Céréales",
    description:
        "Exige un sol fertile et bien drainé. Semis en Juin-Juillet avec un apport azoté au sarclage.",
    imageUrl: "assets/images/mais.jpg",
    audioUrl: "audio/mais_conseil.wav",
  ),
  Crop(
    title: "Riziculture Pluviale & Bas-Fonds",
    subtitle: "Zone Soudanienne & Plaines Inondables",
    category: "Céréales",
    description:
        "Cultivé dans les plaines humides et bas-fonds. Semis/repiquage en Juillet avec désherbage régulier.",
    imageUrl: "assets/images/riz.png",
    audioUrl: "audio/riz_conseil.wav",
  ),
  Crop(
    title: "Blé Oasien",
    subtitle: "Zone Saharienne & Oasis (Borkou, Kanem)",
    category: "Céréales",
    description:
        "Céréale d'hiver cultivée sous le couvert des palmeraies. Semis en Novembre-Décembre, nécessite un sol bien irrigué.",
    imageUrl: "assets/images/ble.jpg",
    audioUrl: "audio/ble_conseil.wav",
  ),

  // --- OLÉAGINEUX & LÉGUMINEUSES ---
  Crop(
    title: "Culture de l'Arachide",
    subtitle: "Zone Soudanienne & Sud-Ouest",
    category: "Oléagineux",
    description:
        "Enrichit le sol en azote. Semis en Juin. Butter les plants pour favoriser la formation des gousses.",
    imageUrl: "assets/images/arachide.jpg",
    audioUrl: "audio/arachide_conseil.wav",
  ),
  Crop(
    title: "Sésame (Karkadjé)",
    subtitle: "Zone Sahélienne & Sahel-Soudanien",
    category: "Oléagineux",
    description:
        "Très prisé à l'exportation. Exige peu d'eau. Semis en Juillet sur sol bien préparé.",
    imageUrl: "assets/images/sesame_pachequeno.jpg",
    audioUrl: "audio/sesame_conseil.wav",
  ),
  Crop(
    title: "Niébé (Haricot / Kourou)",
    subtitle: "Toutes zones (Sahélienne & Soudanienne)",
    category: "Légumineuses",
    description:
        "Légume-grain résistant à la sécheresse. Idéal en association avec le sorgho ou le millet.",
    imageUrl: "assets/images/niebe1.jpg",
    audioUrl: "audio/niebe_conseil.wav",
  ),

  // --- MARAÎCHAGE ---
  Crop(
    title: "Oignon des Polders",
    subtitle: "Zone du Lac Tchad & Polders",
    category: "Maraîchage",
    description:
        "Repiquage en Novembre-Décembre. Nécessite un arrosage régulier et un traitement préventif contre le thrips.",
    imageUrl: "assets/images/oignon.jpg",
    audioUrl: "audio/oignon_conseil.wav",
  ),
  Crop(
    title: "Culture du Gombo",
    subtitle: "Toutes zones (Sahélienne & Soudanienne)",
    category: "Maraîchage",
    description:
        "Plante très rustique. Culture possible en saison des pluies ou en contre-saison irriguée.",
    imageUrl: "assets/images/gombo.jpg",
    audioUrl: "audio/gombo_conseil.wav",
  ),
  Crop(
    title: "Tomate de Contre-saison",
    subtitle: "Zone Sahélienne & Plaines Fluviales",
    category: "Maraîchage",
    description:
        "Semis en pépinière en Octobre. Nécessite un tuteurage et une surveillance contre le flétrissement bactérien.",
    imageUrl: "assets/images/tomate.png",
    audioUrl: "audio/tomate_conseil.wav",
  ),
  Crop(
    title: "Culture de l'Ail & Échalote",
    subtitle: "Zone Saharienne & Oasis",
    category: "Maraîchage",
    description:
        "Plante condimentaire très appréciée. Plantations des caïeux sous ombrage partiel de Novembre à Février.",
    imageUrl: "assets/images/ail.jpg",
    audioUrl: "audio/ail_conseil.wav",
  ),

  // --- ARBORICULTURE & ARBRES FRUITIERS ---
  Crop(
    title: "Palmier Dattier",
    subtitle: "Zone Saharienne & Oasis",
    category: "Arboriculture",
    description:
        "Culture reine des oasis du Nord. Pollinisation manuelle (Dokkar) de Février à Mars. Entretien régulier des touffes.",
    imageUrl: "assets/images/datte.jpg",
    audioUrl: "audio/datte_conseil.wav",
  ),
  Crop(
    title: "Manguiers & Agrumes",
    subtitle: "Zone Soudanienne & Tropicale",
    category: "Arboriculture",
    description:
        "Greffage conseillé pour améliorer le rendement. Taille d'entretien après la récolte de Mai-Juin.",
    imageUrl: "assets/images/mangue.jpg",
    audioUrl: "audio/mangue_conseil.wav",
  ),

  // --- ÉLEVAGE & PASTORALISME ---
  Crop(
    title: "Élevage Caprin & Ovin",
    subtitle: "Toutes zones du Tchad",
    category: "Élevage",
    description:
        "Suivi sanitaire indispensable : vaccination annuelle contre la PPR (Peste des Petits Ruminants) et déparasitage.",
    imageUrl: "assets/images/caprin.jpg",
    audioUrl: "audio/caprin_conseil.wav",
  ),
  Crop(
    title: "Élevage Bovin (Race Kouri & Zébu)",
    subtitle: "Zones Sahélienne, Lac Tchad & Soudanienne",
    category: "Élevage",
    description:
        "Suivi des couloirs de transhumance, complémentation en blocs nutritionnels pendant la saison sèche.",
    imageUrl: "assets/images/bovin.jpg",
    audioUrl: "audio/bovin_conseil.wav",
  ),
];
