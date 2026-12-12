Map<String, dynamic> mealJson({Map<String, dynamic> overrides = const {}}) {
  return {
    'idMeal': '52772',
    'strMeal': 'Teriyaki Chicken Casserole',
    'strCategory': 'Chicken',
    'strArea': 'Japanese',
    'strInstructions':
        'Preheat oven to 350° F.\r\nCombine soy sauce and sugar in a pan.\r\nBake for 20 minutes.',
    'strMealThumb':
        'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg',
    'strTags': 'Meat,Casserole',
    'strYoutube': 'https://www.youtube.com/watch?v=4aZr5hZXP_s',
    'strIngredient1': 'soy sauce',
    'strIngredient2': 'water',
    'strIngredient3': 'brown sugar',
    for (var i = 4; i <= 20; i++) 'strIngredient$i': '',
    'strMeasure1': '3/4 cup',
    'strMeasure2': '1/2 cup',
    'strMeasure3': '1/4 cup',
    for (var i = 4; i <= 20; i++) 'strMeasure$i': '',
    'strSource': null,
    ...overrides,
  };
}

Map<String, dynamic> summaryJson(String id, String name) =>
    {'idMeal': id, 'strMeal': name, 'strMealThumb': 'https://img/$id.jpg'};
