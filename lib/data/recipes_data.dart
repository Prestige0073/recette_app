import '../models/recipe.dart';

// Static dataset grouped by category. Ready to be replaced by API later.
final Map<String, List<Recipe>> recipesByCategory = {
  'Plats traditionnels': [
    const Recipe(
      id: 'r1',
      title: 'Poulet Yassa',
      category: 'Plats traditionnels',
      image: 'assets/images/b1.jpg',
      rating: 4.6,
      minutes: 45,
      description: 'Poulet mariné aux oignons et citron.',
      ingredients: [
        '1 poulet',
        '4 oignons',
        'jus de 2 citrons',
        'huile, sel, poivre',
      ],
      steps: [
        'Mariner le poulet',
        'Faire revenir les oignons',
        'Cuire doucement jusqu\'à cuisson complète',
      ],
      authorInitial: 'A',
    ),
    const Recipe(
      id: 'r2',
      title: 'Mafé du chef',
      category: 'Plats traditionnels',
      image: 'assets/images/b3.jpg',
      minutes: 60,
      description: 'Ragoût à base de pâte d\'arachide.',
      ingredients: ['Viande', 'Tomates', 'Pâte d\'arachide'],
      steps: ['Préparer la sauce', 'Ajouter la viande', 'Laisser mijoter'],
      authorInitial: 'C',
    ),
  ],
  'Épicés': [
    const Recipe(
      id: 'r3',
      title: 'Brochettes épicées',
      category: 'Épicés',
      image: 'assets/images/b2.jpg',
      minutes: 25,
      description: 'Brochettes relevées pour apéritif ou repas.',
      ingredients: ['Viande', 'Épices', 'Huile'],
      steps: ['Assaisonner', 'Griller'],
      authorInitial: 'B',
    ),
  ],
  'Végétarien': [
    const Recipe(
      id: 'r4',
      title: 'Riz aux légumes',
      category: 'Végétarien',
      image: 'assets/images/b1.jpg',
      minutes: 30,
      description: 'Riz riche en légumes de saison.',
      ingredients: ['Riz', 'Légumes', 'Épices'],
      steps: ['Cuire le riz', 'Sauter les légumes', 'Mélanger'],
      authorInitial: 'V',
    ),
  ],
};
