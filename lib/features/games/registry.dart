import '../../models/game_meta.dart';

const gamesRegistry = <GameMeta>[
  GameMeta(
    id: 'never',
    name: 'Jeg har aldrig',
    description:
        'Sig noget du aldrig har gjort – dem der har, tager en straf. Version uden points.',
    minPlayers: 2,
    maxPlayers: 20,
  ),
  GameMeta(
    id: 'categories',
    name: 'Kategorier',
    description:
        'Sig ting der passer i kategorien – hakker du, tager du straf.',
    minPlayers: 2,
    maxPlayers: 20,
  ),
  GameMeta(
    id: 'wheel',
    name: 'Drukhjul',
    description:
        'Tryk for at spinne hjulet og få en challenge eller et statement.',
    minPlayers: 1,
    maxPlayers: 20,
  ),
];
