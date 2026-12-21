import '../models/faq_model.dart';

final List<FAQ> tchadFAQData = [
  FAQ(
    date: "Mai 2026",
    location: "Bessada / Mandoul",
    question:
        "Peut-on faire pousser de l'ail pendant la saison pluvieuse et quels intrants utiliser ?",
    answer:
        "L'ail se cultive uniquement en saison sèche fraîche. Il nécessite de la matière organique bien décomposée ou compostée à chaud (20 à 30 t/ha). Côté engrais, appliquez du NPK de manière fractionnée : 30 kg/1000m² en fond, puis 10 kg au stade 2-3 feuilles et 10 kg un mois plus tard.",
    category: "Maraîchage",
  ),

  FAQ(
    date: "Avril 2026",
    location: "Ninga / Tandjilé",
    question:
        "Avec quel produit traiter les semences de niébé et mil avant semis ?",
    answer:
        "Utilisez un insecticide-fongicide homologué au Niger (ex: Calthio C, Calthio I 350, Apron star, Caïman Rouge, Momtaz) en respectant les doses indiquées sur le sachet, par exemple un sachet de Calthio pour 5 kg de semences.",
    category: "Intrants / Cultures pluviales",
  ),

  FAQ(
    date: "Avril 2026",
    location: "Kol / Mandoul",
    question: "Mon céleri jaunit à cause de la chaleur, comment le sauver ?",
    answer:
        "Le céleri et le persil tolèrent mal les fortes chaleurs. Il est indispensable d'installer les planches sous un ombrage (sous un arbre ou sous un hangar aménagé) pour protéger et essayer de récupérer la culture à ce stade.",
    category: "Maraîchage",
  ),

  FAQ(
    date: "Mai 2026",
    location: "Dono-manga / Tandjilé",
    question:
        "Quelle est l'importance de la rotation des cultures contre les nématodes de la tomate ?",
    answer:
        "La rotation gère la fertilité et les bio-agresseurs. En zone infestée, observez un vide de 3 ans sans solanacées (tomate, pomme de terre, poivron, piment, aubergine) et cultivez à la place du maïs, de l'arachide, du sésame ou de l'oignon.",
    category: "Maraîchage / Protection des cultures",
  ),

  FAQ(
    date: "Mai 2026",
    location: "Guidari / Tandjilé",
    question:
        "Des chenilles attaquent mes feuilles de moringa sur près d'un hectare. Comment traiter ?",
    answer:
        "Si l'attaque débute, appliquez un biopesticide tous les 5 jours. Si elle persiste ou s'intensifie, utilisez un produit commercial homologué contenant de l'émamectine, de la lambda-cyhalothrine ou de la cyperméthrine.",
    category: "Maraîchage / Protection des cultures",
  ),

  FAQ(
    date: "Mai 2026",
    location: "Dantiandou / Tillabéri",
    question:
        "Comment traiter des chenilles sur du moringa cultivé dans une cour de 300 m² ?",
    answer:
        "Appliquez un cocktail bio (neem, tabac, piment) une fois par semaine. Effectuez ensuite un sarclo-binage pour déloger les chenilles et lâchez des poules dans la parcelle : elles consommeront tous les insectes tombés ou sortant du sol.",
    category: "Maraîchage / Protection des cultures",
  ),

  FAQ(
    date: "Mai 2026",
    location: "Goundi / Mandoul",
    question:
        "Existe-t-il un produit homologué pour soigner les nodules provoqués par les nématodes sur les racines de tomates/poivrons ?",
    answer:
        "Aucun produit chimique n'est homologué. Il faut éliminer les vers par inanition ou destruction physique : arrachez et brûlez les racines en fin de culture, incorporez beaucoup de matière organique, et pratiquez la rotation (ex: arachide en culture pure). Sur petite surface, traitez le sol avec des feuilles de neem séchées ou de la poudre de graines de neem.",
    category: "Maraîchage / Protection des cultures",
  ),

  FAQ(
    date: "Mai 2026",
    location: "Ichirmaoua / Zinder",
    question:
        "Quel produit chimique utiliser contre une attaque de nématodes sur poivron et piment ?",
    answer:
        "Il n'existe pas de traitement chimique. Si des plants meurent, arrachez-les aussitôt avec le maximum de racines et brûlez-les. Changez de culture au cycle suivant (éviter les plantes sensibles), enrichissez le sol en matière organique, ou intégrez de l'arachide en saison des pluies. Le neem (feuilles séchées ou poudre de graines) aide sur de petites surfaces.",
    category: "Maraîchage / Protection des cultures",
  ),

  FAQ(
    date: "Mai 2020",
    location: "Koumra / Mandoul",
    question:
        "Mes manguiers subissent des attaques d'animaux, un manque d'eau et de la gommose sur les plaies. Que faire ?",
    answer:
        "Le stress hydrique et les blessures favorisent la gommose. Pour un manguier adulte, taillez les branches atteintes 15 cm sous le front d'attaque, badigeonnez la plaie avec un fongicide et appliquez de la bouillie bordelaise (produit à base de cuivre) sur le tronc deux fois par an. Les jeunes arbres stressés sont souvent irrécupérables ; il vaut mieux replanter en veillant au suivi.",
    category: "Arboriculture",
  ),

  FAQ(
    date: "Mai 2026",
    location: "Misseré / Tandjilé",
    question:
        "Comment réussir le repiquage du moringa pendant la saison sèche ?",
    answer:
        "Il faut creuser des poquets d'au moins 30 à 40 cm de profondeur, bien les fumer avec du fumier décomposé, et arroser copieusement avant et après la plantation. Un ombrage temporaire et un paillage au sol aideront à maintenir l'humidité.",
    category: "Arboriculture / Maraîchage",
  ),

  FAQ(
    date: "Avril 2026",
    location: "Gabri-Ngolo / Tandjilé",
    question:
        "Les feuilles de mes plants de piment s'enroulent et jaunissent. De quoi s'agit-il ?",
    answer:
        "C'est généralement une attaque de pucerons ou d'acariens, souvent accentuée par la chaleur. Appliquez un traitement à base d'huile de neem ou un produit homologué spécifique, tout en maintenant une irrigation régulière.",
    category: "Maraîchage",
  ),

  FAQ(
    date: "Juin 2026",
    location: "Gama / Tandjilé",
    question:
        "Peut-on associer la culture du gombo avec celle dele niébé pendant l'hivernage ?",
    answer:
        "Oui, c'est une excellente association. Le niébé couvre bien le sol, limite les mauvaises herbes et fixe l'azote, ce qui profite directement au développement et à la productivité du gombo.",
    category: "Cultures pluviales",
  ),

  FAQ(
    date: "Mai 2026",
    location: "Koro / Tandjilé",
    question:
        "Quelle quantité de fumier faut-il apporter pour préparer une planche de oignon ?",
    answer:
        "Il est recommandé d'apporter environ 2 à 3 paniers de fumier bien décomposé par mètre carré (soit environ 20 à 30 kg pour une planche standard de 10m²), à bien incorporer au sol lors du labour de préparation.",
    category: "Maraîchage / Fertilisation",
  ),

  FAQ(
    date: "Mai 2026",
    location: "Mouroumgoulaye / Mandoul",
    question: "Pourquoi mes oignons montent-ils en fleurs prématurément ?",
    answer:
        "La montaison précoce est souvent causée par des variations brutales de température (coups de froid suivis de fortes chaleurs) ou par l'utilisation de plants trop âgés lors du repiquage.",
    category: "Maraîchage",
  ),

  FAQ(
    date: "Mai 2026",
    location: "Koumra / Mandoul",
    question: "Comment lutter contre la pourriture du collet sur la tomate ?",
    answer:
        "Évitez les excès d'eau au pied des plantes et le contact direct de l'eau d'arrosage avec la tige. Pratiquez le tuteurage pour surélever le feuillage et appliquez un fongicide naturel ou homologué si la maladie persiste.",
    category: "Maraîchage",
  ),

  FAQ(
    date: "Avril 2026",
    location: "Bessada / Mandoul",
    question:
        "Est-il possible d'utiliser les semences issues de ma propre récolte de sorgho ?",
    answer:
        "Oui, c'est possible et courant. Cependant, choisissez les plus beaux épis sur des plants sains. Vérifiez qu'ils n'ont aucune trace de maladie ou d'attaque d'insectes. Stockez-les impérativement au sec.",
    category: "Semences",
  ),
  FAQ(
    date: "Avril 2026",
    location: "Dieyei / Mandoul",
    question:
        "Mes tomates présentent des taches blanches sur le côté. Que faire ?",
    answer:
        "C'est souvent le 'coup de soleil' dû à une exposition brutale. Assurez-vous que le feuillage protège bien les fruits ou installez un léger ombrage. Vérifiez aussi l'irrigation régulière.",
    category: "Maraîchage",
  ),
  FAQ(
    date: "Avril 2026",
    location: "Dormon / Tandjilé",
    question:
        "Quel traitement préventif utiliser contre les insectes sur une parcelle de tomate, poivron et moringa en période de chaleur ?",
    answer:
        "Appliquez un cocktail bio (neem, piment, tabac) chaque semaine, désherbez régulièrement et surveillez attentivement l'apparition des premiers ravageurs.",
    category: "Maraîchage",
  ),
  FAQ(
    date: "Mars 2026",
    location: "Kemkada / Mandoul",
    question: "Pourquoi et quand utiliser l'engrais liquide ?",
    answer:
        "Au Niger, on trouve des engrais liquides (apport direct de minéraux par les feuilles ou le goutte-à-goutte) et des biostimulants. Plus chers en pulvérisation, ils servent de coup de fouet pour stimuler la plante ou maximiser la production lors de périodes clés comme la floraison. Ils ne remplacent pas la fertilisation de fond.",
    category: "Intrants / Fertilisation",
  ),
  FAQ(
    date: "Mars 2026",
    location: "Sategui / Tandjilé",
    question:
        "Mes plants de laitue flétrissent à cause de la chaleur après le repiquage. Comment y remédier ?",
    answer:
        "Repiquez exclusivement le soir, arrosez au fur et à mesure et prélevez de préférence les plants avec une motte de terre. Évitez de trop serrer en pépinière et installez un cadre en bois ombragé au-dessus des planches les deux premiers jours.",
    category: "Maraîchage",
  ),
  FAQ(
    date: "Février 2026",
    location: "Dieyei / Mandoul",
    question: "Des chenilles attaquent les fruits de ma courge. Que faire ?",
    answer:
        "Ce sont des asticots de la mouche des fruits. Retirez les fruits touchés et donnez-les aux animaux pour stopper le cycle. Un insecticide homologué peut être appliqué de manière localisée uniquement sur le fruit dès sa formation pour dissuader la ponte.",
    category: "Maraîchage",
  ),
  FAQ(
    date: "Février 2026",
    location: "Kol / Mandoul",
    question: "Existe-t-il un produit spécifique pour conserver l'oignon ?",
    answer:
        "Il n'y a pas de produit chimique spécifique. La conservation repose sur la propreté rigoureuse du local (nettoyage dès la sortie pour éliminer le rudu), le tri de bulbes sains (sans blessures ni maladies) et une bonne ventilation. Attention : les oignons cultivés avec un excès d'urée se conservent moins bien.",
    category: "Maraîchage / Conservation",
  ),
  FAQ(
    date: "Janvier 2026",
    location: "Péni / Mandoul",
    question:
        "Quelles cultures maraîchères réussissent le mieux pendant l'hivernage ?",
    answer:
        "En dehors de l'ail et de la pomme de terre, la plupart des cultures fonctionnent si l'on choisit des variétés adaptées aux fortes pluies notamment pour la tomate et le chou.",
    category: "Maraîchage",
  ),
  FAQ(
    date: "Janvier 2026",
    location: "Ngamongo / Tandjilé",
    question:
        "Entre le compost et l'engrais chimique, quel est le meilleur choix ?",
    answer:
        "Pour obtenir un oignon de bonne conservation, privilégiez le compost. En revanche, pour produire de gros bulbes (qui se conservent aussi), associez un apport de NPK au compost.",
    category: "Intrants / Maraîchage",
  ),
  FAQ(
    date: "Janvier 2026",
    location: "Dono-manga / Tandjilé",
    question: "Est-ce qu'il existe un traitement préventif pour l'oignon ?",
    answer:
        "En préventif, appliquez un cocktail biopesticide (feuilles de neem, piment, tabac) tous les 5 jours. En cas de forte attaque locale, utilisez un produit chimique homologué en respectant les doses, et veillez à changer de matière active après deux traitements consécutifs.",
    category: "Maraîchage",
  ),
];
